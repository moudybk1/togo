// Command togo turns an Anchor IDL into a Gno realm.
package main

import (
	"bufio"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"regexp"
	"runtime/debug"
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/codegen"
	"github.com/moudybk1/togo/internal/idl"
	"github.com/moudybk1/togo/internal/mapping"
	"github.com/moudybk1/togo/internal/project"
	"github.com/moudybk1/togo/internal/report"
	"github.com/moudybk1/togo/internal/safety"
)

// version is set by the release build.
var version = "0.1.0"

const (
	gnoVersion = "0.9"    // gno field of gnomod.toml
	gnoRelease = "v1.9.0" // chain release TOGO is tested against

	// defaultKit is the official release of togokit.
	defaultKit = "gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// Exit codes.
const (
	exitOK = iota
	exitInternal
	exitInput
	exitEdited
	exitUnsafe
)

const usage = `togo brings an Anchor program to Gno.land: it reads the IDL and writes a realm.

Usage:
  togo init      create togo.toml
  togo gen       write the realm, its tests and the migration report
  togo check     print the report without writing anything
  togo version   print the TOGO version and the Gno version it targets

Run "togo <command> -h" for the flags.
`

func main() {
	os.Exit(run(os.Args[1:], os.Stdin, os.Stdout, os.Stderr))
}

// inputError is a problem the user can fix; it exits with code 2.
type inputError struct {
	code string
	msg  string
}

func (e *inputError) Error() string { return e.msg }

func run(args []string, stdin io.Reader, stdout, stderr io.Writer) (code int) {
	defer func() {
		if r := recover(); r != nil {
			fmt.Fprintf(stderr, "internal error: %v\nPlease report it with the IDL at %s/issues\n%s", r, codegen.RepoURL, debug.Stack())
			code = exitInternal
		}
	}()
	if len(args) == 0 {
		fmt.Fprint(stderr, usage)
		return exitInput
	}
	var err error
	switch args[0] {
	case "init":
		err = cmdInit(args[1:], stdin, stdout, stderr)
	case "gen":
		err = cmdGen(args[1:], stdout, stderr, true)
	case "check":
		err = cmdGen(args[1:], stdout, stderr, false)
	case "version", "--version", "-v":
		fmt.Fprintf(stdout, "togo v%s (Gno %s, gnomod %s)\n", version, gnoRelease, gnoVersion)
	case "help", "--help", "-h":
		fmt.Fprint(stdout, usage)
	default:
		err = &inputError{msg: fmt.Sprintf("unknown command %q; run togo help", args[0])}
	}
	if err == nil || errors.Is(err, flag.ErrHelp) {
		return exitOK
	}

	var input *inputError
	var idlErr *idl.Error
	switch {
	case errors.As(err, &idlErr):
		fmt.Fprintf(stderr, "error %s: %s\n", idlErr.Code, idlErr.Msg)
		return exitInput
	case errors.As(err, &input):
		if input.code != "" {
			fmt.Fprintf(stderr, "error %s: %s\n", input.code, input.msg)
		} else {
			fmt.Fprintf(stderr, "error: %s\n", input.msg)
		}
		return exitInput
	case errors.Is(err, project.ErrEdited):
		fmt.Fprintf(stderr, "error E009: %s\n", strings.TrimPrefix(err.Error(), project.ErrEdited.Error()+": "))
		return exitEdited
	case errors.Is(err, safety.ErrUnsafePath):
		fmt.Fprintf(stderr, "error E010: %s\n", strings.TrimPrefix(err.Error(), safety.ErrUnsafePath.Error()+": "))
		return exitUnsafe
	}
	fmt.Fprintf(stderr, "error: %v\n", err)
	return exitInternal
}

// settings merges togo.toml with the flags; flags win.
type settings struct {
	project.Config
	noRender, noTests, force, json bool
}

func newFlags(name string, stderr io.Writer, c *project.Config) *flag.FlagSet {
	fs := flag.NewFlagSet("togo "+name, flag.ContinueOnError)
	fs.SetOutput(stderr)
	fs.StringVar(&c.IDL, "idl", c.IDL, "path to the IDL `file`, such as target/idl/voting.json")
	fs.StringVar(&c.Namespace, "ns", c.Namespace, "your g1 `address` or registered namespace")
	fs.StringVar(&c.Package, "package", c.Package, "Gno package `name` (default: the program name)")
	fs.StringVar(&c.Version, "version", c.Version, "version segment of the realm path")
	fs.StringVar(&c.Out, "out", c.Out, "output `folder`, inside the project")
	fs.StringVar(&c.Kit, "togokit", c.Kit, "import `path` of togokit")
	return fs
}

func parseFlags(fs *flag.FlagSet, args []string) error {
	if err := fs.Parse(args); err != nil {
		if errors.Is(err, flag.ErrHelp) {
			return err
		}
		return &inputError{msg: err.Error()}
	}
	if fs.NArg() > 0 {
		return &inputError{msg: fmt.Sprintf("unexpected argument %q", fs.Arg(0))}
	}
	return nil
}

func withDefaults(c project.Config) project.Config {
	set := func(s *string, v string) {
		if *s == "" {
			*s = v
		}
	}
	set(&c.Version, "v1")
	set(&c.Out, "gno")
	set(&c.Gno, gnoVersion)
	set(&c.Kit, defaultKit)
	return c
}

func cmdGen(args []string, stdout, stderr io.Writer, write bool) error {
	root, err := os.Getwd()
	if err != nil {
		return err
	}
	cfg, err := project.LoadConfig(root)
	if err != nil {
		return &inputError{msg: err.Error()}
	}
	s := settings{Config: withDefaults(cfg)}
	name := "gen"
	if !write {
		name = "check"
	}
	fs := newFlags(name, stderr, &s.Config)
	fs.BoolVar(&s.noRender, "no-render", false, "skip render.gno")
	fs.BoolVar(&s.noTests, "no-tests", false, "skip the test file")
	fs.BoolVar(&s.force, "force", false, "overwrite files edited by hand")
	fs.BoolVar(&s.json, "json", false, "print the report as JSON")
	if err := parseFlags(fs, args); err != nil {
		return err
	}

	if s.IDL == "" {
		return &inputError{msg: "config: --idl is required (path to the IDL, such as target/idl/voting.json)"}
	}
	doc, err := idl.ReadFile(s.IDL)
	if err != nil {
		return err
	}
	if s.Package == "" {
		s.Package = safety.PackageName(doc.Metadata.Name)
	}
	if err := validate(&s.Config); err != nil {
		return err
	}

	prog, err := mapping.Map(doc, mapping.Options{
		Namespace: s.Namespace, Package: s.Package, Version: s.Version, KitPath: s.Kit,
		Title: s.Render.Title, PageSize: s.Render.PageSize, Accounts: s.Accounts, Init: s.Init,
	})
	if err != nil {
		return &inputError{msg: err.Error()}
	}
	files, err := codegen.Generate(prog, codegen.Options{Version: version, Gno: s.Gno, NoRender: s.noRender, NoTests: s.noTests})
	if err != nil {
		return err
	}
	files = append(files, codegen.File{Name: "MIGRATION.md", Data: report.Markdown(prog, version)})

	dir := filepath.Join(s.Out, "r", s.Package, s.Version)
	if write {
		if filepath.IsAbs(s.Out) {
			rel, err := filepath.Rel(root, dir)
			if err != nil {
				rel = dir
			}
			dir = rel
		}
		if err := project.Write(root, dir, files, version, prog.IDLSHA256, s.force); err != nil {
			return err
		}
	}
	if s.json {
		out, err := report.JSON(prog, files)
		if err != nil {
			return err
		}
		_, err = stdout.Write(out)
		return err
	}
	fmt.Fprint(stdout, report.Summary(prog, useColor(stdout)))
	if !write {
		fmt.Fprintf(stdout, "nothing written; run togo gen to create %s\n", filepath.ToSlash(dir))
		return nil
	}
	fmt.Fprintf(stdout, "written: %s (%d files)\n", filepath.ToSlash(dir), len(files))
	// From inside the folder, gno needs no gnowork.toml at the project root.
	next := "gno test ."
	if s.noTests {
		next = "gno lint ."
	}
	fmt.Fprintf(stdout, "next: cd %s && %s\n", filepath.ToSlash(dir), next)
	return nil
}

var gnoFieldRE = regexp.MustCompile(`^[0-9]+\.[0-9]+(\.[0-9]+)?$`)

func validate(c *project.Config) error {
	switch {
	case c.Namespace == "":
		return &inputError{"E007", "config: --ns is required (g1 address or registered namespace)"}
	case !safety.ValidNamespace(c.Namespace):
		return &inputError{"E007", fmt.Sprintf("config: --ns %q is not a valid g1 address or namespace; check it for typos", c.Namespace)}
	case !safety.ValidPackage(c.Package):
		return &inputError{"E008", fmt.Sprintf("package: name %q must match ^[a-z][a-z0-9_]{1,63}$ and not be a reserved word", c.Package)}
	case !safety.ValidVersion(c.Version):
		return &inputError{"E008", fmt.Sprintf("config: --version %q must look like v1", c.Version)}
	case !safety.ValidKitPath(c.Kit):
		return &inputError{"E008", fmt.Sprintf("config: --togokit %q must look like gno.land/p/<ns>/togokit/v0", c.Kit)}
	case !gnoFieldRE.MatchString(c.Gno):
		return &inputError{"E008", fmt.Sprintf("config: gno %q must look like 0.9", c.Gno)}
	case c.Render.PageSize < 0 || c.Render.PageSize > 100:
		return &inputError{"E008", "config: page_size must be between 1 and 100"}
	}
	return nil
}

func useColor(w io.Writer) bool {
	f, ok := w.(*os.File)
	if !ok || os.Getenv("NO_COLOR") != "" || os.Getenv("TERM") == "dumb" {
		return false
	}
	info, err := f.Stat()
	return err == nil && info.Mode()&os.ModeCharDevice != 0
}

func cmdInit(args []string, stdin io.Reader, stdout, stderr io.Writer) error {
	var c project.Config
	fs := newFlags("init", stderr, &c)
	fs.StringVar(&c.Render.Title, "title", "", "title of the Render page")
	force := fs.Bool("force", false, "replace an existing "+project.ConfigName)
	if err := parseFlags(fs, args); err != nil {
		return err
	}
	if _, err := os.Lstat(project.ConfigName); err == nil && !*force {
		return &inputError{msg: project.ConfigName + " already exists; pass --force to replace it"}
	}

	in := bufio.NewReader(stdin)
	ask := func(question, def string, value *string) {
		if *value != "" {
			return
		}
		if def != "" {
			question += " [" + def + "]"
		}
		fmt.Fprintf(stdout, "%s: ", question)
		line, _ := in.ReadString('\n')
		if *value = strings.TrimSpace(line); *value == "" {
			*value = def
		}
	}
	guess := ""
	if found, _ := filepath.Glob("target/idl/*.json"); len(found) == 1 {
		guess = filepath.ToSlash(found[0])
	}
	ask("IDL file", guess, &c.IDL)
	if c.IDL == "" {
		return &inputError{msg: "config: --idl is required (path to the IDL, such as target/idl/voting.json)"}
	}
	doc, err := idl.ReadFile(c.IDL)
	if err != nil {
		return err
	}
	ask("Your g1 address or namespace", "", &c.Namespace)
	ask("Package name", safety.PackageName(doc.Metadata.Name), &c.Package)
	c = withDefaults(c)
	if c.Render.Title == "" {
		c.Render.Title = safety.Pascal(doc.Metadata.Name)
	}
	if err := validate(&c); err != nil {
		return err
	}
	q := strconv.Quote
	text := `# created by "togo init"
idl        = ` + q(filepath.ToSlash(c.IDL)) + `
namespace  = ` + q(c.Namespace) + ` # g1 address or registered namespace
package    = ` + q(c.Package) + ` # package name
version    = ` + q(c.Version) + ` # last path segment: gno.land/r/` + c.Namespace + "/" + c.Package + "/" + c.Version + `
out        = ` + q(filepath.ToSlash(c.Out)) + ` # output folder
gno        = ` + q(c.Gno) + ` # gno field of gnomod.toml
togokit    = ` + q(c.Kit) + `

[render]
title      = ` + q(safety.CleanLine(c.Render.Title)) + `
page_size  = 20

# An IDL does not record account types or init. Correct a wrong guess here, for
# one instruction ("deposit.vault") or for all of them ("vault").
#
# [accounts]
# "vault" = "UserVault" # account type; "" means a plain address
#
# [init]
# "deposit.vault" = false
`
	if err := os.WriteFile(project.ConfigName, []byte(text), 0o644); err != nil {
		return err
	}
	fmt.Fprintf(stdout, "written: %s\nnext: togo gen\n", project.ConfigName)
	return nil
}
