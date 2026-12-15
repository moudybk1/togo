// Package project reads togo.toml and writes generated files without losing
// manual work or leaving the project folder.
package project

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"github.com/BurntSushi/toml"

	"github.com/moudybk1/togo/internal/codegen"
	"github.com/moudybk1/togo/internal/safety"
)

// ConfigName is the config file in the project folder.
const ConfigName = "togo.toml"

// Config is togo.toml.
type Config struct {
	IDL       string `toml:"idl"`
	Namespace string `toml:"namespace"`
	Package   string `toml:"package"`
	Version   string `toml:"version"`
	Out       string `toml:"out"`
	Gno       string `toml:"gno"`
	Kit       string `toml:"togokit"`
	Render    struct {
		Title    string `toml:"title"`
		PageSize int    `toml:"page_size"`
	} `toml:"render"`
	Accounts map[string]string `toml:"accounts"`
	Init     map[string]bool   `toml:"init"`
}

// LoadConfig reads togo.toml in dir. A missing file is an empty config.
func LoadConfig(dir string) (Config, error) {
	var c Config
	md, err := toml.DecodeFile(filepath.Join(dir, ConfigName), &c)
	if errors.Is(err, fs.ErrNotExist) {
		return c, nil
	}
	if err != nil {
		return c, fmt.Errorf("config: %w", err)
	}
	if extra := md.Undecoded(); len(extra) > 0 {
		return c, fmt.Errorf("config: unknown key %q in %s", extra[0].String(), ConfigName)
	}
	return c, nil
}

// Manifest records the hash of every generated file.
type Manifest struct {
	Togo      string            `json:"togo"`
	IDLSHA256 string            `json:"idl_sha256"`
	Files     map[string]string `json:"files"`
}

const manifestPath = ".togo/manifest.json"

// ErrEdited marks a refusal to overwrite manual changes.
var ErrEdited = errors.New("hand-edited file")

func hash(data []byte) string {
	sum := sha256.Sum256(data)
	return hex.EncodeToString(sum[:])
}

func loadManifest(root string) (Manifest, error) {
	m := Manifest{Files: map[string]string{}}
	path, err := safety.Resolve(root, manifestPath)
	if err != nil {
		return m, err
	}
	data, err := os.ReadFile(path)
	if errors.Is(err, fs.ErrNotExist) {
		return m, nil
	}
	if err != nil {
		return m, err
	}
	if err := json.Unmarshal(data, &m); err != nil {
		return m, fmt.Errorf("%s is damaged: %w", manifestPath, err)
	}
	if m.Files == nil {
		m.Files = map[string]string{}
	}
	return m, nil
}

// Write stores files under root/dir and updates the manifest. Nothing is
// written when any file would leave the project or lose manual changes, unless
// force allows the latter. Files of an earlier run that are no longer generated
// are removed.
func Write(root, dir string, files []codegen.File, togoVersion, idlHash string, force bool) error {
	manifest, err := loadManifest(root)
	if err != nil {
		return err
	}
	prefix := filepath.ToSlash(filepath.Clean(dir)) + "/"
	type target struct {
		key, path string
		data      []byte // nil: remove
	}
	var targets []target
	fresh := map[string]bool{}
	for _, f := range files {
		key := prefix + f.Name
		fresh[key] = true
		targets = append(targets, target{key: key, data: f.Data})
	}
	var old []string
	for key := range manifest.Files {
		if rest, ok := strings.CutPrefix(key, prefix); ok && !strings.Contains(rest, "/") && !fresh[key] {
			old = append(old, key)
		}
	}
	sort.Strings(old)
	for _, key := range old {
		targets = append(targets, target{key: key})
	}
	for i := range targets {
		t := &targets[i]
		if t.path, err = safety.Resolve(root, filepath.FromSlash(t.key)); err != nil {
			return err
		}
		current, err := os.ReadFile(t.path)
		if errors.Is(err, fs.ErrNotExist) {
			continue
		}
		if err != nil {
			return err
		}
		if h := hash(current); !force && h != manifest.Files[t.key] && (t.data == nil || h != hash(t.data)) {
			return fmt.Errorf("%w: out: %q was edited by hand; rerun with --force to overwrite", ErrEdited, t.key)
		}
	}
	manifestFile, err := safety.Resolve(root, manifestPath)
	if err != nil {
		return err
	}
	for _, t := range targets {
		if t.data == nil {
			if err := os.Remove(t.path); err != nil && !errors.Is(err, fs.ErrNotExist) {
				return err
			}
			delete(manifest.Files, t.key)
			continue
		}
		if err := writeFile(t.path, t.data); err != nil {
			return err
		}
		manifest.Files[t.key] = hash(t.data)
	}
	manifest.Togo, manifest.IDLSHA256 = togoVersion, idlHash
	data, err := json.MarshalIndent(manifest, "", "  ")
	if err != nil {
		return err
	}
	return writeFile(manifestFile, append(data, '\n'))
}

// writeFile replaces path in one step, so an interrupted run leaves no
// half-written file.
func writeFile(path string, data []byte) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(filepath.Dir(path), ".togo-*")
	if err != nil {
		return err
	}
	defer os.Remove(tmp.Name())
	if _, err = tmp.Write(data); err == nil {
		err = tmp.Chmod(0o644)
	}
	if cerr := tmp.Close(); err == nil {
		err = cerr
	}
	if err != nil {
		return err
	}
	return os.Rename(tmp.Name(), path)
}
