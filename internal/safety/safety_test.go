package safety

import (
	"errors"
	"go/token"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"unicode"
)

func TestNames(t *testing.T) {
	for _, c := range []struct{ in, pascal, camel string }{
		{"poll_id", "PollId", "pollId"},
		{"Poll", "Poll", "poll"},
		{"NFTMint", "NFTMint", "nftMint"},
		{"MAX_LEN", "MaxLen", "maxLen"},
		{"my::mod::Type", "MyModType", "myModType"},
		{"type", "Type", "type_"},
		{"realm", "Realm", "realm_"},
		{"address", "Address", "address_"},
		{"cross", "Cross", "cross_"},
		{"init", "Init", "init_"},
		{"1st", "N1st", "n1st"},
		{"", "X", "x"},
		{"日本", "X", "x"},
		{"a`b\"\n*/c", "ABC", "abc"},
	} {
		if got := Pascal(c.in); got != c.pascal {
			t.Errorf("Pascal(%q) = %q, want %q", c.in, got, c.pascal)
		}
		if got := Camel(c.in); got != c.camel {
			t.Errorf("Camel(%q) = %q, want %q", c.in, got, c.camel)
		}
	}
}

func FuzzNames(f *testing.F) {
	for _, s := range []string{"poll_id", "type", "`*/\n", "é1", "_", "９x"} {
		f.Add(s)
	}
	f.Fuzz(func(t *testing.T, s string) {
		for _, id := range []string{Pascal(s), Camel(s)} {
			if !token.IsIdentifier(id) || IsReserved(id) {
				t.Errorf("%q became %q", s, id)
			}
			for _, r := range id {
				if r > unicode.MaxASCII {
					t.Errorf("%q became %q", s, id)
				}
			}
		}
		for _, line := range append(CleanLines(s), CleanLine(s)) {
			if strings.ContainsFunc(line, func(r rune) bool { return isBreak(r) || unicode.IsControl(r) }) {
				t.Errorf("%q kept a break in %q", s, line)
			}
		}
	})
}

func TestScope(t *testing.T) {
	outer := NewScope(nil, "vault")
	s := NewScope(outer)
	for _, want := range []string{"vaultKey", "vaultKey2", "vaultKey3"} {
		if got := s.Take("vault", "Key"); got != want {
			t.Errorf("Take = %q, want %q", got, want)
		}
	}
	if a, b := s.Take("x", ""), s.Take("x", ""); a != "x" || b != "x2" {
		t.Errorf("Take without a suffix = %q, %q", a, b)
	}
}

func TestValidAddress(t *testing.T) {
	const good = "g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"
	if !ValidAddress(good) {
		t.Error("a valid address was refused")
	}
	for _, bad := range []string{"", "g1", "g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf4", strings.ToUpper(good), good + "q", "11111111111111111111111111111111"} {
		if ValidAddress(bad) || ValidNamespace(bad) && len(bad) > 30 {
			t.Errorf("%q was accepted", bad)
		}
	}
}

func TestValidators(t *testing.T) {
	for name, want := range map[string]bool{
		"voting": true, "a1_b": true, "x": false, "../../etc": false, "a/b": false, "Voting": false, "1a": false,
		"func": false, "realm": false, "x_test": false, "x_filetest": false, "": false, strings.Repeat("a", 65): false,
	} {
		if ValidPackage(name) != want {
			t.Errorf("ValidPackage(%q) = %v", name, !want)
		}
	}
	for v, want := range map[string]bool{"v1": true, "v0": true, "v01": false, "1": false, "v": false, "v1/../..": false} {
		if ValidVersion(v) != want {
			t.Errorf("ValidVersion(%q) = %v", v, !want)
		}
	}
	for p, want := range map[string]bool{
		"gno.land/p/abc/togokit/v0": true, "gno.land/p/abc/togokit": true, "gno.land/r/abc/togokit/v0": false,
		"gno.land/p/abc/other/v0": false, "gno.land/p/a\"b/togokit": false, "evil.land/p/abc/togokit/v0": false,
	} {
		if ValidKitPath(p) != want {
			t.Errorf("ValidKitPath(%q) = %v", p, !want)
		}
	}
}

func TestResolve(t *testing.T) {
	root := t.TempDir()
	outside := t.TempDir()
	if err := os.Symlink(outside, filepath.Join(root, "link")); err != nil {
		t.Fatal(err)
	}
	if got, err := Resolve(root, "gno/r/x"); err != nil || got != filepath.Join(root, "gno/r/x") {
		t.Errorf("Resolve = %q, %v", got, err)
	}
	for _, bad := range []string{"", "../x", "/etc", "a/../../x", "link", "link/x"} {
		if _, err := Resolve(root, bad); !errors.Is(err, ErrUnsafePath) {
			t.Errorf("Resolve(%q) = %v", bad, err)
		}
	}
}

func TestBase58(t *testing.T) {
	for want, b := range map[string][]byte{
		"":                                 nil,
		"11111111111111111111111111111111": make([]byte, 32),
		"ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL": {140, 151, 37, 143, 78, 36, 137, 241, 187, 61, 16, 41, 20, 142, 13, 131, 11, 90, 19, 153, 218, 255, 16, 132, 4, 142, 123, 216, 219, 233, 248, 89},
	} {
		if got := Base58(b); got != want {
			t.Errorf("Base58(%v) = %q, want %q", b, got, want)
		}
	}
}
