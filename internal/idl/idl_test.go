package idl

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func code(err error) string {
	var e *Error
	if errors.As(err, &e) {
		return e.Code
	}
	return fmt.Sprint(err)
}

// doc wraps instructions and extra top-level keys into an IDL.
func doc(instructions, extra string) string {
	return `{"address":"X","metadata":{"name":"p","version":"0.1.0","spec":"0.1.0"},"instructions":[` + instructions + `]` + extra + `}`
}

func TestCorpusParses(t *testing.T) {
	files, _ := filepath.Glob("../../testdata/idl/*.json")
	if len(files) < 9 {
		t.Fatalf("corpus has only %d files", len(files))
	}
	for _, f := range files {
		if _, err := ReadFile(f); err != nil {
			t.Errorf("%s: %v", f, err)
		}
	}
}

func TestErrors(t *testing.T) {
	ix := func(accounts, args string) string {
		return `{"name":"go","accounts":[` + accounts + `],"args":[` + args + `]}`
	}
	nested := func(n int) string { return strings.Repeat(`{"vec":`, n) + `"u8"` + strings.Repeat(`}`, n) }
	many := strings.TrimSuffix(strings.Repeat(`{"name":"i%d","accounts":[],"args":[]},`, MaxInstructions+1), ",")
	var nums []any
	for i := 0; i <= MaxInstructions; i++ {
		nums = append(nums, i)
	}
	chain := ""
	for i := 0; i < 40; i++ {
		chain += fmt.Sprintf(`{"name":"T%d","type":{"kind":"struct","fields":[{"name":"x","type":{"defined":{"name":"T%d"}}}]}},`, i, i+1)
	}
	chain += `{"name":"T40","type":{"kind":"struct","fields":[]}}`

	for _, c := range []struct{ name, in, code, msg string }{
		{"legacy", `{"version":"0.1.0","name":"p","instructions":[{"name":"a","accounts":[{"name":"x","isMut":true,"isSigner":false}],"args":[]}]}`, "E001", "idl: legacy format detected (isMut/isSigner); run anchor idl convert"},
		{"too large", strings.Repeat(" ", MaxSize+1), "E002", "idl: file larger than 5 MB"},
		{"deep type", doc(ix("", `{"name":"a","type":`+nested(33)+`}`), ""), "E003", "idl: type nesting deeper than 32 levels"},
		{"very deep JSON", doc(ix("", `{"name":"a","type":`+nested(100000)+`}`), ""), "E003", ""},
		{"deep definitions", doc("", `,"types":[`+chain+`]`), "E003", ""},
		{"type containing itself", doc("", `,"types":[{"name":"A","type":{"kind":"struct","fields":[{"name":"a","type":{"array":[{"defined":{"name":"A"}},2]}}]}}]`), "E003", ""},
		{"alias of itself", doc("", `,"types":[{"name":"A","type":{"kind":"type","alias":{"vec":{"defined":{"name":"A"}}}}}]`), "E003", ""},
		{"undefined type", doc(ix("", `{"name":"a","type":{"defined":{"name":"Nope"}}}`), ""), "E004", `idl: type "Nope" referenced by "go.a" is not defined`},
		{"undefined account type", doc("", `,"accounts":[{"name":"Vault"}]`), "E004", ""},
		{"unknown arg seed", doc(ix(`{"name":"v","pda":{"seeds":[{"kind":"arg","path":"nope"}]}}`, ""), ""), "E005", `idl: seed path "nope" in account "v" matches no argument or account`},
		{"unknown account seed", doc(ix(`{"name":"v","pda":{"seeds":[{"kind":"account","path":"nope.x"}]}}`, ""), ""), "E005", ""},
		{"unknown relation", doc(ix(`{"name":"v","relations":["nope"]}`, ""), ""), "E005", ""},
		{"duplicate instruction", doc(ix("", "")+","+ix("", ""), ""), "E006", `idl: duplicate name "go"`},
		{"duplicate argument", doc(ix("", `{"name":"a","type":"u8"},{"name":"a","type":"u8"}`), ""), "E006", ""},
		{"too many instructions", doc(fmt.Sprintf(many, nums...), ""), "E011", ""},
		{"not JSON", `{"a":`, "E012", ""},
		{"two documents", doc("", "") + "{}", "E012", ""},
		{"not an IDL", `{"name":"package.json"}`, "E012", "idl: not an Anchor 0.30+ IDL: metadata.spec is missing"},
		{"empty", ``, "E012", ""},
		{"bad seed byte", doc(ix(`{"name":"v","pda":{"seeds":[{"kind":"const","value":[300]}]}}`, ""), ""), "E012", ""},
		{"bad array length", doc(ix("", `{"name":"a","type":{"array":["u8",-1]}}`), ""), "E012", ""},
		{"nameless instruction", doc(`{"name":"","accounts":[],"args":[]}`, ""), "E012", ""},
	} {
		_, err := Parse([]byte(c.in))
		if code(err) != c.code {
			t.Errorf("%s: error %v, want %s", c.name, err, c.code)
		} else if c.msg != "" && err.Error() != c.msg {
			t.Errorf("%s: message %q, want %q", c.name, err, c.msg)
		}
	}
	if _, err := ReadFile("nope.json"); code(err) != "E012" {
		t.Errorf("missing file: %v", err)
	}
	if _, err := ReadFile("../../testdata/invalid/legacy.json"); code(err) != "E001" {
		t.Errorf("legacy.json: %v", err)
	}
}

func TestDepthLimitIsExact(t *testing.T) {
	in := doc(`{"name":"go","accounts":[],"args":[{"name":"a","type":`+strings.Repeat(`{"vec":`, 31)+`"u8"`+strings.Repeat(`}`, 31)+`}]}`, "")
	if _, err := Parse([]byte(in)); err != nil {
		t.Errorf("32 levels were refused: %v", err)
	}
}

func TestRecursionThroughVecIsFine(t *testing.T) {
	in := doc("", `,"types":[{"name":"A","type":{"kind":"struct","fields":[{"name":"kids","type":{"vec":{"defined":{"name":"A"}}}}]}}]`)
	if _, err := Parse([]byte(in)); err != nil {
		t.Error(err)
	}
}

func TestLines(t *testing.T) {
	data, err := os.ReadFile("../../testdata/idl/voting.json")
	if err != nil {
		t.Fatal(err)
	}
	d, err := Parse(data)
	if err != nil {
		t.Fatal(err)
	}
	lines := strings.Split(string(data), "\n")
	for _, ix := range d.Instructions {
		if got := strings.TrimSpace(lines[ix.Line-1]); got != "{" {
			t.Errorf("%s: line %d is %q", ix.Name, ix.Line, got)
		}
		if got := strings.TrimSpace(lines[ix.Line]); got != `"name": "`+ix.Name+`",` {
			t.Errorf("%s: line %d is %q", ix.Name, ix.Line+1, got)
		}
	}
}

func FuzzParse(f *testing.F) {
	files, _ := filepath.Glob("../../testdata/idl/*.json")
	for _, file := range files {
		if data, err := os.ReadFile(file); err == nil && len(data) < 40000 {
			f.Add(data)
		}
	}
	f.Add([]byte(doc("", "")))
	f.Fuzz(func(t *testing.T, data []byte) {
		d, err := Parse(data)
		if err == nil && d == nil {
			t.Error("no result and no error")
		}
	})
}
