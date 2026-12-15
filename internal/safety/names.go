// Package safety turns untrusted IDL text into identifiers, comments and paths
// that cannot inject code or escape the output folder.
package safety

import (
	"math/big"
	"slices"
	"strconv"
	"strings"
	"unicode"
	"unicode/utf8"
)

// reserved lists Go keywords, predeclared identifiers and Gno builtins.
var reserved = set(`break case chan const continue default defer else fallthrough for func go goto if import
interface map package range return select struct switch type var
any append bool byte cap clear close comparable complex complex64 complex128 copy delete error false
float32 float64 imag int int8 int16 int32 int64 iota len make max min new nil panic print println real
recover rune string true uint uint8 uint16 uint32 uint64 uintptr init main
address realm cross cur revive istypednil bigint bigdec typeval attach gnocoin gnocoins`)

func set(words string) map[string]bool {
	m := map[string]bool{}
	for _, w := range strings.Fields(words) {
		m[w] = true
	}
	return m
}

// IsReserved reports whether name cannot be used as an identifier.
func IsReserved(name string) bool { return reserved[name] }

// words splits a name on everything but ASCII letters and digits.
func words(name string) []string {
	return strings.FieldsFunc(name, func(r rune) bool {
		return r >= utf8.RuneSelf || !unicode.IsLetter(r) && !unicode.IsDigit(r)
	})
}

// Pascal converts an IDL name to an exported identifier: poll_id -> PollId,
// MAX_LEN -> MaxLen, my::Type -> MyType.
func Pascal(name string) string {
	ws := words(name)
	screaming := name == strings.ToUpper(name)
	var sb strings.Builder
	for _, w := range ws {
		rest := w[1:]
		if screaming {
			rest = strings.ToLower(rest)
		}
		sb.WriteString(strings.ToUpper(w[:1]) + rest)
	}
	s := sb.String()
	if s == "" {
		return "X"
	}
	if s[0] >= '0' && s[0] <= '9' {
		s = "N" + s
	}
	return s
}

// Camel converts an IDL name to an unexported identifier: poll_id -> pollId,
// NFTMint -> nftMint. Reserved names get a trailing underscore.
func Camel(name string) string {
	s := Pascal(name)
	n := 0
	for n < len(s) && s[n] >= 'A' && s[n] <= 'Z' {
		n++
	}
	if n > 1 && n < len(s) && s[n] >= 'a' && s[n] <= 'z' {
		n-- // the last capital starts the next word
	}
	s = strings.ToLower(s[:n]) + s[n:]
	if IsReserved(s) {
		s += "_"
	}
	return s
}

// PackageName derives a default Gno package name from a program name.
func PackageName(name string) string {
	s := strings.ToLower(strings.Join(words(name), "_"))
	if s != "" && s[0] >= '0' && s[0] <= '9' {
		s = "p" + s
	}
	if len(s) > 64 {
		s = s[:64]
	}
	return s
}

// Scope hands out unique identifiers.
type Scope struct {
	parent *Scope
	used   map[string]bool
}

// NewScope returns an empty scope whose names also avoid those of parent.
func NewScope(parent *Scope, names ...string) *Scope {
	s := &Scope{parent: parent, used: map[string]bool{}}
	for _, n := range names {
		s.used[n] = true
	}
	return s
}

func (s *Scope) taken(name string) bool {
	for p := s; p != nil; p = p.parent {
		if p.used[name] {
			return true
		}
	}
	return IsReserved(name)
}

// Take reserves and returns name, or the first free one of name+suffix and
// name+suffix+"2", "3" and so on.
func (s *Scope) Take(name, suffix string) string {
	try := name
	for i := 1; s.taken(try); i++ {
		try = name + suffix
		if i > 1 {
			try += strconv.Itoa(i)
		}
		if suffix == "" && i == 1 {
			continue
		}
	}
	s.used[try] = true
	return try
}

// CleanLines splits text into lines without control or invisible characters,
// ready to be written after "// ".
func CleanLines(docs ...string) []string {
	var out []string
	for _, d := range docs {
		for _, line := range strings.FieldsFunc(d, isBreak) {
			out = append(out, CleanLine(line))
		}
	}
	return out
}

func isBreak(r rune) bool {
	return r == '\n' || r == '\r' || r == '\v' || r == '\f' || r == 0x85 || r == 0x2028 || r == 0x2029
}

// CleanLine returns s as a single line without control or format characters.
func CleanLine(s string) string {
	s = strings.ToValidUTF8(s, "")
	s = strings.Map(func(r rune) rune {
		if isBreak(r) || r == '\t' {
			return ' '
		}
		if unicode.IsControl(r) || unicode.Is(unicode.Cf, r) {
			return -1
		}
		return r
	}, s)
	return strings.TrimSpace(s)
}

// MarkdownText returns s as one line without working markup or HTML. Round
// brackets and > stay readable: alone they do nothing inside a line.
func MarkdownText(s string) string {
	var sb strings.Builder
	for _, r := range CleanLine(s) {
		if strings.ContainsRune("\\`*_[]<#|~", r) {
			sb.WriteByte('\\')
		}
		sb.WriteRune(r)
	}
	return sb.String()
}

// MarkdownCode returns s as an inline code span.
func MarkdownCode(s string) string {
	return "`" + strings.ReplaceAll(CleanLine(s), "`", "'") + "`"
}

// Base58 encodes b the way Solana writes addresses.
func Base58(b []byte) string {
	const alphabet = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"
	var out []byte
	for n, r, base := new(big.Int).SetBytes(b), new(big.Int), big.NewInt(58); n.Sign() > 0; {
		n.DivMod(n, base, r)
		out = append(out, alphabet[r.Int64()])
	}
	for i := 0; i < len(b) && b[i] == 0; i++ {
		out = append(out, '1')
	}
	slices.Reverse(out)
	return string(out)
}

// Printable reports whether b is valid UTF-8 made of printable characters.
func Printable(b []byte) bool {
	if !utf8.Valid(b) {
		return false
	}
	for _, r := range string(b) {
		if !unicode.IsPrint(r) {
			return false
		}
	}
	return true
}
