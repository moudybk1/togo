package codegen

import (
	"fmt"
	"go/ast"
	"go/format"
	"go/parser"
	"go/token"
	"sort"
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

// file collects Gno source. Gno shares Go's syntax, so every file is parsed and
// formatted with the Go toolchain: output that is not valid code is an error,
// never a file.
type file struct {
	sb strings.Builder
}

func (f *file) p(format string, args ...any) {
	fmt.Fprintf(&f.sb, format+"\n", args...)
}

// docs writes IDL documentation as line comments.
func (f *file) docs(docs []string) {
	for _, line := range safety.CleanLines(docs...) {
		f.p("%s", strings.TrimSpace("// "+line))
	}
}

// imports maps the package names generated code uses to their paths.
func imports(kit string) map[string]string {
	return map[string]string{
		"togokit": kit, "strconv": "strconv", "strings": "strings", "chain": "chain", "hex": "encoding/hex",
		"testing": "testing", "testutils": "gno.land/p/nt/testutils/v0", "uassert": "gno.land/p/nt/uassert/v0",
	}
}

// source returns the finished file with its package clause and the imports it
// needs.
func (f *file) source(pkg, kit, header string) ([]byte, error) {
	body := f.sb.String()
	src := "package " + pkg + "\n\n" + body
	parsed, err := parser.ParseFile(token.NewFileSet(), "", src, 0)
	if err != nil {
		return nil, fmt.Errorf("generated code does not parse: %w", err)
	}
	known := imports(kit)
	used := map[string]bool{}
	ast.Inspect(parsed, func(n ast.Node) bool {
		if sel, ok := n.(*ast.SelectorExpr); ok {
			if id, ok := sel.X.(*ast.Ident); ok && known[id.Name] != "" {
				used[known[id.Name]] = true
			}
		}
		return true
	})
	var std, ext []string
	for path := range used {
		if strings.HasPrefix(path, "gno.land/") {
			ext = append(ext, path)
		} else {
			std = append(std, path)
		}
	}
	sort.Strings(std)
	sort.Strings(ext)
	var sb strings.Builder
	sb.WriteString(header)
	sb.WriteString("package " + pkg + "\n\n")
	if n := len(std) + len(ext); n > 0 {
		sb.WriteString("import (\n")
		for _, p := range std {
			sb.WriteString(strconv.Quote(p) + "\n")
		}
		if len(std) > 0 && len(ext) > 0 {
			sb.WriteString("\n")
		}
		for _, p := range ext {
			sb.WriteString(strconv.Quote(p) + "\n")
		}
		sb.WriteString(")\n\n")
	}
	sb.WriteString(body)
	return format.Source([]byte(sb.String()))
}

// scalar returns an expression of type string for a value that needs no loop,
// or false. Strings are returned as they are.
func scalar(t *ir.Type, x string) (string, bool) {
	wide := func(typ string) string {
		if t.Bits == 64 {
			return x
		}
		return typ + "(" + x + ")"
	}
	switch {
	case t.Kind == ir.Bool:
		return "strconv.FormatBool(" + x + ")", true
	case t.Kind == ir.Int:
		return "strconv.FormatInt(" + wide("int64") + ", 10)", true
	case t.Kind == ir.Uint:
		return "strconv.FormatUint(" + wide("uint64") + ", 10)", true
	case t.Kind == ir.Float:
		return "strconv.FormatFloat(" + wide("float64") + ", 'g', -1, " + strconv.Itoa(t.Bits) + ")", true
	case t.Kind == ir.String:
		return x, true
	case t.Kind == ir.Address:
		return "string(" + x + ")", true
	case t.Kind == ir.Bytes:
		return "hex.EncodeToString(" + x + ")", true
	case t.IsByteArray():
		return "hex.EncodeToString(" + x + "[:])", true
	case t.IsEnum():
		return x + ".String()", true
	}
	return "", false
}

// json writes statements that append x, as JSON, to the string variable s.
// 64-bit integers become strings: JSON readers such as JavaScript cannot hold
// them exactly.
func (f *file) json(t *ir.Type, x string, depth int) {
	if str, ok := scalar(t, x); ok {
		quoted := t.Kind == ir.String || t.Kind == ir.Address || t.Kind == ir.Bytes || t.Kind == ir.Array || t.Kind == ir.Defined
		if quoted || (t.Kind == ir.Int || t.Kind == ir.Uint) && t.Bits == 64 {
			str = "togokit.JSONString(" + str + ")"
		}
		f.p("s += %s", str)
		return
	}
	switch t.Kind {
	case ir.Option:
		f.p("if %s == nil {\ns += \"null\"\n} else {", x)
		f.json(t.Elem, "(*"+x+")", depth)
		f.p("}")
	case ir.Vec, ir.Array:
		i, v := "i"+strconv.Itoa(depth), "v"+strconv.Itoa(depth)
		f.p("s += \"[\"\nfor %s, %s := range %s {\nif %s > 0 {\ns += \",\"\n}", i, v, x, i)
		f.json(t.Elem, v, depth+1)
		f.p("}\ns += \"]\"")
	default:
		f.p("s += %s.json()", x)
	}
}
