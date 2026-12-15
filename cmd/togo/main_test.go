package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

var update = flag.Bool("update", false, "rewrite testdata/golden")

const testNS = "g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"

var repo = func() string {
	dir, err := filepath.Abs("../..")
	if err != nil {
		panic(err)
	}
	return dir
}()

func corpus(name string) string { return filepath.Join(repo, "testdata/idl", name+".json") }

// togo runs the command in dir.
func togo(t *testing.T, dir, stdin string, args ...string) (code int, stdout, stderr string) {
	t.Helper()
	t.Chdir(dir)
	var out, errOut bytes.Buffer
	code = run(args, strings.NewReader(stdin), &out, &errOut)
	return code, out.String(), errOut.String()
}

func read(t *testing.T, parts ...string) string {
	t.Helper()
	data, err := os.ReadFile(filepath.Join(parts...))
	if err != nil {
		t.Fatal(err)
	}
	return string(data)
}

// tree returns every file under dir by relative path.
func tree(t *testing.T, dir string) map[string]string {
	t.Helper()
	files := map[string]string{}
	err := filepath.WalkDir(dir, func(path string, d os.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		rel, _ := filepath.Rel(dir, path)
		files[filepath.ToSlash(rel)] = read(t, path)
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	return files
}

// TestGolden compares the output for every corpus IDL byte for byte. The gno
// CI job lints and tests the same files.
func TestGolden(t *testing.T) {
	idls, _ := filepath.Glob(filepath.Join(repo, "testdata/idl/*.json"))
	if len(idls) == 0 {
		t.Fatal("empty corpus")
	}
	for _, path := range idls {
		name := strings.TrimSuffix(filepath.Base(path), ".json")
		t.Run(name, func(t *testing.T) {
			dir := t.TempDir()
			code, _, stderr := togo(t, dir, "", "gen", "--idl", path, "--ns", "golden", "--package", name)
			if code != 0 || stderr != "" {
				t.Fatalf("exit %d: %s", code, stderr)
			}
			got := tree(t, filepath.Join(dir, "gno/r", name, "v1"))
			golden := filepath.Join(repo, "testdata/golden", name)
			if *update {
				if err := os.RemoveAll(golden); err != nil {
					t.Fatal(err)
				}
				if err := os.CopyFS(golden, os.DirFS(filepath.Join(dir, "gno/r", name, "v1"))); err != nil {
					t.Fatal(err)
				}
			}
			want := tree(t, golden)
			for file := range want {
				if _, ok := got[file]; !ok {
					t.Errorf("%s is no longer generated", file)
				}
			}
			for file, data := range got {
				if data != want[file] {
					t.Errorf("%s differs from testdata/golden; review the change, then run go test ./cmd/togo -update", file)
				}
			}
		})
	}
}

func TestDeterministic(t *testing.T) {
	for i, want := 0, map[string]string(nil); i < 5; i++ {
		dir := t.TempDir()
		if code, _, stderr := togo(t, dir, "", "gen", "--idl", corpus("amm_v3"), "--ns", testNS); code != 0 {
			t.Fatal(stderr)
		}
		got := tree(t, dir)
		if want == nil {
			want = got
		}
		for file := range want {
			if got[file] != want[file] {
				t.Errorf("%s changed between runs", file)
			}
		}
	}
}

func TestExitCodes(t *testing.T) {
	voting := corpus("voting")
	for _, c := range []struct {
		name string
		args []string
		code int
		msg  string
	}{
		{"legacy", []string{"gen", "--idl", filepath.Join(repo, "testdata/invalid/legacy.json"), "--ns", testNS}, 2, "error E001: idl: legacy format detected (isMut/isSigner); run anchor idl convert"},
		{"no namespace", []string{"gen", "--idl", voting}, 2, "error E007: config: --ns is required"},
		{"mistyped address", []string{"gen", "--idl", voting, "--ns", testNS[:39] + "q"}, 2, "error E007"},
		{"namespace injection", []string{"gen", "--idl", voting, "--ns", "a\"\nb"}, 2, "error E007"},
		{"package traversal", []string{"gen", "--idl", voting, "--ns", testNS, "--package", "../../etc"}, 2, "error E008"},
		{"version traversal", []string{"gen", "--idl", voting, "--ns", testNS, "--version", "../x"}, 2, "error E008"},
		{"out traversal", []string{"gen", "--idl", voting, "--ns", testNS, "--out", "../x"}, 4, `error E010: out: path`},
		{"absolute out", []string{"gen", "--idl", voting, "--ns", testNS, "--out", "/nowhere/x"}, 4, "error E010"},
		{"no IDL", []string{"gen", "--ns", testNS}, 2, "--idl is required"},
		{"missing file", []string{"gen", "--idl", "nope.json", "--ns", testNS}, 2, "error E012"},
		{"unknown flag", []string{"gen", "--nope"}, 2, "nope"},
		{"stray argument", []string{"gen", "voting.json"}, 2, "unexpected argument"},
		{"unknown command", []string{"port"}, 2, "unknown command"},
		{"no command", nil, 2, "Usage"},
		{"check", []string{"check", "--idl", voting, "--ns", testNS}, 0, ""},
		{"version", []string{"version"}, 0, ""},
		{"help", []string{"help"}, 0, ""},
		{"flag help", []string{"gen", "-h"}, 0, ""},
	} {
		dir := t.TempDir()
		code, _, stderr := togo(t, dir, "", c.args...)
		if code != c.code || !strings.Contains(stderr, c.msg) {
			t.Errorf("%s: exit %d, %q; want %d, %q", c.name, code, stderr, c.code, c.msg)
		}
		if files := tree(t, dir); len(files) > 0 {
			t.Errorf("%s: wrote %d files", c.name, len(files))
		}
	}
}

func TestSymlinkedOutputIsRefused(t *testing.T) {
	dir, outside := t.TempDir(), t.TempDir()
	if err := os.Symlink(outside, filepath.Join(dir, "gno")); err != nil {
		t.Fatal(err)
	}
	if code, _, stderr := togo(t, dir, "", "gen", "--idl", corpus("voting"), "--ns", testNS); code != 4 {
		t.Errorf("exit %d: %s", code, stderr)
	}
	if len(tree(t, outside)) > 0 {
		t.Error("wrote through the link")
	}
}

func TestHandEditedFiles(t *testing.T) {
	dir := t.TempDir()
	gen := func(args ...string) (int, string) {
		code, _, stderr := togo(t, dir, "", append([]string{"gen", "--idl", corpus("voting"), "--ns", testNS}, args...)...)
		return code, stderr
	}
	if code, msg := gen(); code != 0 {
		t.Fatal(msg)
	}
	if code, msg := gen(); code != 0 {
		t.Fatalf("a second run failed: %s", msg)
	}
	realm := filepath.Join(dir, "gno/r/voting/v1")
	file := filepath.Join(realm, "voting.gno")
	original := read(t, file)
	if err := os.WriteFile(file, []byte(original+"\n// mine\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	before := tree(t, dir)
	code, msg := gen("--version", "v1")
	if code != 3 || !strings.Contains(msg, `error E009: out: "gno/r/voting/v1/voting.gno" was edited by hand; rerun with --force to overwrite`) {
		t.Errorf("exit %d: %s", code, msg)
	}
	for f, data := range tree(t, dir) {
		if before[f] != data {
			t.Errorf("%s changed although the run was refused", f)
		}
	}
	if code, msg := gen("--version", "v2"); code != 0 {
		t.Errorf("another version must not be blocked: %s", msg)
	}
	if code, msg := gen("--force"); code != 0 || read(t, file) != original {
		t.Errorf("--force: exit %d: %s", code, msg)
	}

	// A file TOGO never wrote is manual work too.
	notes := filepath.Join(realm, "render.gno")
	if code, msg := gen("--no-render"); code != 0 {
		t.Fatal(msg)
	}
	if _, err := os.Stat(notes); !os.IsNotExist(err) {
		t.Error("--no-render left the old render.gno behind")
	}
	if err := os.WriteFile(notes, []byte("package voting\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	if code, _ := gen(); code != 3 {
		t.Errorf("exit %d for an unknown file", code)
	}
}

func TestJSONReport(t *testing.T) {
	code, out, stderr := togo(t, t.TempDir(), "", "check", "--json", "--idl", corpus("voting"), "--ns", testNS)
	if code != 0 {
		t.Fatal(stderr)
	}
	var r struct {
		Program, PkgPath string
		Instructions     []struct {
			Name, Func string
			MsgCall    bool
			Todos      int
			Checks     []string
		}
		Warnings, Files []string
	}
	dec := json.NewDecoder(strings.NewReader(out))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&r); err != nil {
		t.Fatal(err)
	}
	if r.Program != "voting" || r.PkgPath != "gno.land/r/"+testNS+"/voting/v1" || len(r.Instructions) != 3 || len(r.Files) != 8 {
		t.Errorf("unexpected report: %s", out)
	}
	add := r.Instructions[0]
	if add.Func != "AddCandidate" || !add.MsgCall || add.Todos != 1 || strings.Join(add.Checks, " ") != "signer pda has_one init" {
		t.Errorf("unexpected instruction: %+v", add)
	}
}

func TestInitThenGen(t *testing.T) {
	dir := t.TempDir()
	if err := os.MkdirAll(filepath.Join(dir, "target/idl"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "target/idl/flume_router.json"), []byte(read(t, corpus("flume_router"))), 0o644); err != nil {
		t.Fatal(err)
	}
	// Accept the detected IDL, type the address, accept the package name.
	if code, _, stderr := togo(t, dir, "\n"+testNS+"\n\n", "init"); code != 0 {
		t.Fatal(stderr)
	}
	if code, _, _ := togo(t, dir, "", "init", "--ns", testNS); code != 2 {
		t.Error("init replaced an existing config")
	}
	config := read(t, dir, "togo.toml")
	config += "\n[accounts]\ntelemetry = \"FlumeTelemetry\"\n\n[init]\n\"create_flume_market.telemetry\" = true\n"
	if err := os.WriteFile(filepath.Join(dir, "togo.toml"), []byte(config), 0o644); err != nil {
		t.Fatal(err)
	}
	if code, _, stderr := togo(t, dir, "", "gen"); code != 0 {
		t.Fatal(stderr)
	}
	code := read(t, dir, "gno/r/flume_router/v1/flume_router.gno")
	for _, want := range []string{
		"flumeTelemetries.MustNotExist(telemetryKey) // init",
		"telemetry := flumeTelemetries.MustGet(telemetryKey).(*FlumeTelemetry)",
		`telemetryKey := togokit.Seeds("telemetry", flumeConfig.Market)`,
	} {
		if !strings.Contains(code, want) {
			t.Errorf("missing %q", want)
		}
	}

	for _, bad := range []string{
		"nonsense = 1\n", "idl = [\n", "[accounts]\nx = \"Nope\"\n",
		// Typos must not leave a wrong guess in place.
		"[accounts]\ntelemetri = \"FlumeTelemetry\"\n",
		"[accounts]\n\"create_flume_markt.telemetry\" = \"FlumeTelemetry\"\n",
		"[init]\n\"create_flume_market.telemetry\" = true\n", // no known type without [accounts]
	} {
		if err := os.WriteFile(filepath.Join(dir, "togo.toml"), []byte(bad), 0o644); err != nil {
			t.Fatal(err)
		}
		if code, _, stderr := togo(t, dir, "", "gen", "--idl", "target/idl/flume_router.json", "--ns", testNS); code != 2 {
			t.Errorf("config %q: exit %d: %s", bad, code, stderr)
		}
	}
}

// TestNothingIsInjected looks for the payload of edge_cases.json outside
// comments and string literals.
func TestNothingIsInjected(t *testing.T) {
	files, _ := filepath.Glob(filepath.Join(repo, "testdata/golden/edge_cases/*.gno"))
	if len(files) == 0 {
		t.Fatal("no golden files")
	}
	for _, file := range files {
		for i, line := range strings.Split(read(t, file), "\n") {
			at := strings.Index(line, "pwned")
			if at < 0 {
				continue
			}
			before := line[:at]
			inComment := strings.Contains(before, "//")
			inString := strings.Contains(before, `panic(\"`)
			if !inComment && !inString {
				t.Errorf("%s:%d: %s", filepath.Base(file), i+1, line)
			}
		}
	}
}

func TestSpeed(t *testing.T) {
	start := time.Now()
	if code, _, stderr := togo(t, t.TempDir(), "", "gen", "--idl", corpus("amm_v3"), "--ns", testNS); code != 0 {
		t.Fatal(stderr)
	}
	if d := time.Since(start); d > 2*time.Second {
		t.Errorf("25 instructions took %v", d)
	}
}
