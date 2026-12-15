package codegen_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/moudybk1/togo/internal/codegen"
	"github.com/moudybk1/togo/internal/idl"
	"github.com/moudybk1/togo/internal/mapping"
	"github.com/moudybk1/togo/internal/report"
)

// FuzzGenerate checks that every IDL the parser accepts becomes valid source:
// Generate fails when the Go parser rejects a file.
func FuzzGenerate(f *testing.F) {
	files, _ := filepath.Glob("../../testdata/idl/*.json")
	for _, file := range files {
		if data, err := os.ReadFile(file); err == nil && len(data) < 40000 {
			f.Add(data)
		}
	}
	f.Fuzz(func(t *testing.T, data []byte) {
		doc, err := idl.Parse(data)
		if err != nil {
			return
		}
		p, err := mapping.Map(doc, mapping.Options{Namespace: "test", Package: "fuzz", Version: "v1", KitPath: "gno.land/p/test/togokit/v0"})
		if err != nil {
			t.Fatal(err)
		}
		if _, err := codegen.Generate(p, codegen.Options{Version: "0", Gno: "0.9"}); err != nil {
			t.Fatal(err)
		}
		report.Markdown(p, "0")
		report.Summary(p, true)
	})
}
