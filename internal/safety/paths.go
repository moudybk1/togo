package safety

import (
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

var (
	packageRE   = regexp.MustCompile(`^[a-z][a-z0-9_]{1,63}$`)
	versionRE   = regexp.MustCompile(`^v(0|[1-9][0-9]{0,3})$`)
	namespaceRE = regexp.MustCompile(`^[a-z][a-z0-9_-]{1,63}$`)
	kitRE       = regexp.MustCompile(`^gno\.land/p/[a-z0-9][a-z0-9_-]*(/[a-z0-9][a-z0-9_-]*)*/togokit(/v(0|[1-9][0-9]{0,3}))?$`)
	addressRE   = regexp.MustCompile(`^g1[02-9ac-hj-np-z]{38}$`)
)

// ValidPackage reports whether name can be a Gno package name.
func ValidPackage(name string) bool {
	return packageRE.MatchString(name) && !IsReserved(name) && !strings.HasSuffix(name, "_test") && !strings.HasSuffix(name, "_filetest")
}

// ValidVersion reports whether v is a version path segment such as v1.
func ValidVersion(v string) bool { return versionRE.MatchString(v) }

// ValidKitPath reports whether p is an import path of togokit.
func ValidKitPath(p string) bool { return len(p) <= 256 && kitRE.MatchString(p) }

// ValidNamespace reports whether ns is a g1 address with a correct checksum,
// or looks like a registered namespace.
func ValidNamespace(ns string) bool {
	if strings.HasPrefix(ns, "g1") && len(ns) >= 30 {
		return ValidAddress(ns)
	}
	return namespaceRE.MatchString(ns)
}

// ValidAddress reports whether s is a g1 address with a correct bech32 checksum.
func ValidAddress(s string) bool {
	if !addressRE.MatchString(s) {
		return false
	}
	const charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l"
	gen := [5]uint32{0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3}
	chk := uint32(1)
	step := func(v uint32) {
		top := chk >> 25
		chk = (chk&0x1ffffff)<<5 ^ v
		for i, g := range gen {
			if top>>i&1 == 1 {
				chk ^= g
			}
		}
	}
	step('g' >> 5)
	step(0)
	step('g' & 31)
	for _, c := range s[2:] {
		step(uint32(strings.IndexRune(charset, c)))
	}
	return chk == 1
}

// ErrUnsafePath marks output paths that leave the project folder.
var ErrUnsafePath = errors.New("unsafe output path")

// Resolve returns the absolute path of rel under root. It fails when rel leaves
// root or passes through a symbolic link.
func Resolve(root, rel string) (string, error) {
	unsafe := fmt.Errorf("%w: out: path %q resolves outside the project folder", ErrUnsafePath, rel)
	if rel == "" || !filepath.IsLocal(rel) {
		return "", unsafe
	}
	path := root
	for _, part := range strings.Split(filepath.Clean(rel), string(filepath.Separator)) {
		path = filepath.Join(path, part)
		info, err := os.Lstat(path)
		if errors.Is(err, fs.ErrNotExist) {
			continue
		}
		if err != nil {
			return "", err
		}
		if info.Mode()&fs.ModeSymlink != 0 {
			return "", unsafe
		}
	}
	return filepath.Join(root, filepath.Clean(rel)), nil
}
