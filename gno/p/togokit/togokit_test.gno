package togokit

import (
	"net/url"
	"strings"
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

// seedVector is mirrored by internal/seeds/seeds_test.go: both languages must
// produce the same key.
var seedVectors = []struct {
	parts []any
	want  string
}{
	{[]any{}, ""},
	{[]any{""}, "0:"},
	{[]any{"poll", uint64(7)}, "4:poll1:7"},
	{[]any{uint64(7), "Ada"}, "1:73:Ada"},
	{[]any{"ab", "c"}, "2:ab1:c"},
	{[]any{"a", "bc"}, "1:a2:bc"},
	{[]any{[]byte{0x00, 0xff}}, "4:00ff"},
	{[]any{true, false}, "4:true5:false"},
	{[]any{int8(-128), int16(-3), int32(4), int64(-5), int(6)}, "4:-1282:-31:42:-51:6"},
	{[]any{uint8(255), uint16(1), uint32(2), uint(3)}, "3:2551:11:21:3"},
	{[]any{uint64(18446744073709551615)}, "20:18446744073709551615"},
	{[]any{"é"}, "2:é"},
}

func TestSeedsVectors(t *testing.T) {
	for _, v := range seedVectors {
		uassert.Equal(t, v.want, Seeds(v.parts...))
		uassert.Equal(t, v.want, Seeds(v.parts...), "same input, same key")
	}
	a := testutils.TestAddress("alice")
	uassert.Equal(t, "40:"+a.String(), Seeds(a))
}

func TestSeedsNoCollision(t *testing.T) {
	uassert.NotEqual(t, Seeds("ab", "c"), Seeds("a", "bc"))
	parts := []string{"", "a", "1:a", "0:", "1:", ":", "a1:a", "11:a"}
	seen := map[string]string{}
	for _, x := range parts {
		for _, y := range parts {
			key, id := Seeds(x, y), x+"|"+y
			if other, dup := seen[key]; dup {
				t.Errorf("%q and %q share key %q", id, other, key)
			}
			seen[key] = id
		}
	}
}

func TestSeedsUnsupported(cur realm, t *testing.T) {
	uassert.PanicsContains(t, cur, "InvalidArg (104)", func() { Seeds(1.5) })
	uassert.PanicsContains(t, cur, "InvalidArg (104)", func() { Seeds(nil) })
}

func TestStore(cur realm, t *testing.T) {
	s := NewStore()
	uassert.Equal(t, 0, s.Size())
	uassert.False(t, s.Has("k"))
	_, ok := s.Get("k")
	uassert.False(t, ok)
	uassert.False(t, s.Remove("k"))
	uassert.PanicsWithMessage(t, cur, "AccountNotFound (102): no account for these seeds", func() { s.MustGet("k") })
	s.MustNotExist("k")

	s.Set("k", 1)
	uassert.True(t, s.Has("k"))
	uassert.Equal(t, 1, s.MustGet("k").(int))
	uassert.PanicsWithMessage(t, cur, "AccountExists (101): account already exists for these seeds", func() { s.MustNotExist("k") })

	s.Set("k", 2)
	v, ok := s.Get("k")
	uassert.True(t, ok)
	uassert.Equal(t, 2, v.(int))
	uassert.Equal(t, 1, s.Size())
	uassert.True(t, s.Remove("k"))
	uassert.Equal(t, 0, s.Size())
}

func TestIterateByPrefix(t *testing.T) {
	s := NewStore()
	for _, poll := range []uint64{6, 7, 8, 77} {
		for _, name := range []string{"Ada", "Bob"} {
			s.Set(Seeds(poll, name), name)
		}
	}
	var keys []string
	s.IterateByPrefix(Seeds(uint64(7)), func(key string, v any) bool {
		keys = append(keys, key)
		return false
	})
	uassert.Equal(t, "1:73:Ada,1:73:Bob", strings.Join(keys, ","))

	n := 0
	s.IterateByPrefix("", func(key string, v any) bool { n++; return n == 3 })
	uassert.Equal(t, 3, n, "fn stops the walk")
}

func TestIterateByPrefixBounds(t *testing.T) {
	s := NewStore()
	for _, k := range []string{"a", "a\xff", "a\xff\xff", "b", "\xff", "\xff\xff"} {
		s.Set(k, k)
	}
	cases := []struct {
		prefix string
		want   int
	}{{"", 6}, {"a", 3}, {"a\xff", 2}, {"b", 1}, {"c", 0}, {"\xff", 2}, {"\xff\xff", 1}}
	for _, c := range cases {
		n := 0
		s.IterateByPrefix(c.prefix, func(key string, v any) bool { n++; return false })
		uassert.Equal(t, c.want, n, c.prefix)
	}
}

func TestPage(t *testing.T) {
	s := NewStore()
	for i := 0; i < 25; i++ {
		s.Set(Seeds(i), i)
	}
	count := func(offset, limit int) int {
		n := 0
		s.Page(offset, limit, func(key string, v any) bool { n++; return false })
		return n
	}
	uassert.Equal(t, 20, count(0, 20))
	uassert.Equal(t, 5, count(20, 20))
	uassert.Equal(t, 0, count(25, 20))
	uassert.Equal(t, 0, count(-1, 20))
	uassert.Equal(t, 0, count(0, 0))
	uassert.Equal(t, 0, count(0, -5))
}

// TestStoreModel runs a long mix of writes and removals, enough to split and
// merge tree nodes many times, and compares the store with a plain map.
func TestStoreModel(t *testing.T) {
	const keys = 120
	s := NewStore()
	model := map[int]int{}
	rnd := uint32(1)
	for step := 0; step < 900; step++ {
		rnd = rnd*1103515245 + 12345
		k := int(rnd>>16) % keys
		key := Seeds("k", uint8(k))
		// Mostly grow first, mostly shrink later.
		if grow := rnd>>8&7 < 5; grow == (step < 500) {
			s.Set(key, step)
			model[k] = step
		} else {
			_, had := model[k]
			if s.Remove(key) != had {
				t.Fatalf("step %d: Remove(%q) disagrees with the model", step, key)
			}
			delete(model, k)
		}
		if s.Size() != len(model) {
			t.Fatalf("step %d: size %d, want %d", step, s.Size(), len(model))
		}
		if step%90 != 0 && step != 899 {
			continue
		}
		for k := 0; k < keys; k++ {
			v, ok := s.Get(Seeds("k", uint8(k)))
			want, had := model[k]
			if ok != had || ok && v.(int) != want {
				t.Fatalf("step %d: Get(%d) = %v, %t; want %d, %t", step, k, v, ok, want, had)
			}
		}
		// Pages and a prefix walk both return every entry once, in key order.
		var paged, walked []string
		for offset := 0; offset < s.Size(); offset += 7 {
			s.Page(offset, 7, func(key string, v any) bool { paged = append(paged, key); return false })
		}
		s.IterateByPrefix(Seeds("k"), func(key string, v any) bool { walked = append(walked, key); return false })
		uassert.Equal(t, len(model), len(paged))
		uassert.Equal(t, strings.Join(paged, "|"), strings.Join(walked, "|"))
		for i := 1; i < len(paged); i++ {
			if paged[i-1] >= paged[i] {
				t.Fatalf("step %d: %q is not before %q", step, paged[i-1], paged[i])
			}
		}
	}
	for k := 0; k < keys; k++ {
		_, had := model[k]
		uassert.Equal(t, had, s.Remove(Seeds("k", uint8(k))))
	}
	uassert.Equal(t, 0, s.Size())
	s.Set("again", 1)
	uassert.Equal(t, 1, s.MustGet("again").(int))
}

func TestRequireEq(cur realm, t *testing.T) {
	RequireEq("a", "a", "has_one: authority")
	uassert.PanicsWithMessage(t, cur, "Unauthorized (100): has_one: authority", func() {
		RequireEq("a", "b", "has_one: authority")
	})
}

func TestParseAddress(cur realm, t *testing.T) {
	a := testutils.TestAddress("alice")
	uassert.Equal(t, a.String(), ParseAddress(a.String(), "to").String())
	bad := []string{"", "g1", "alice", a.String()[:39], a.String() + "q", strings.ToUpper(a.String()[:2]) + a.String()[2:]}
	for _, s := range bad {
		s := s
		uassert.PanicsWithMessage(t, cur, "InvalidAddress (103): to: not a valid g1 address", func() { ParseAddress(s, "to") }, s)
	}
}

func TestParseHex(cur realm, t *testing.T) {
	uassert.Equal(t, "\x00\xff", string(ParseHex("00FF", "data")))
	uassert.Equal(t, 0, len(ParseHex("", "data")))
	for _, s := range []string{"0", "zz", "0x00"} {
		s := s
		uassert.PanicsWithMessage(t, cur, "InvalidArg (104): data: not valid hex", func() { ParseHex(s, "data") })
	}
}

func TestParseCSV(cur realm, t *testing.T) {
	uassert.Equal(t, 0, len(ParseCSVString("", "x")))
	uassert.Equal(t, "a| b", strings.Join(ParseCSVString("a, b", "x"), "|"))

	u := ParseCSVUint("1, 2,18446744073709551615", "x", 64)
	uassert.Equal(t, 3, len(u))
	uassert.Equal(t, uint64(18446744073709551615), u[2])
	uassert.Equal(t, 0, len(ParseCSVUint("", "x", 64)))
	for _, s := range []string{"-1", "a", "1,,2", "18446744073709551616"} {
		s := s
		uassert.PanicsContains(t, cur, "InvalidArg (104): x: every item", func() { ParseCSVUint(s, "x", 64) })
	}
	uassert.PanicsContains(t, cur, "8-bit unsigned", func() { ParseCSVUint("256", "x", 8) })

	i := ParseCSVInt("-128,127", "x", 8)
	uassert.Equal(t, int64(-128), i[0])
	uassert.PanicsContains(t, cur, "8-bit integer", func() { ParseCSVInt("128", "x", 8) })

	b := ParseCSVBool("true, false", "x")
	uassert.True(t, b[0])
	uassert.False(t, b[1])
	uassert.PanicsContains(t, cur, "true or false", func() { ParseCSVBool("yes", "x") })

	a := testutils.TestAddress("alice")
	uassert.Equal(t, 2, len(ParseCSVAddress(a.String()+","+a.String(), "x")))
	uassert.PanicsContains(t, cur, "InvalidAddress (103)", func() { ParseCSVAddress("g1,g2", "x") })
}

func TestRequireMaxLen(cur realm, t *testing.T) {
	RequireMaxLen("ééé", 3, "name")
	uassert.PanicsWithMessage(t, cur, "InvalidArg (104): name: longer than 3 characters", func() { RequireMaxLen("abcd", 3, "name") })
}

func TestCheckedMath(cur realm, t *testing.T) {
	const max = uint64(18446744073709551615)
	uassert.Equal(t, max, AddU64(max-1, 1))
	uassert.Equal(t, uint64(0), SubU64(5, 5))
	uassert.PanicsContains(t, cur, "Overflow (105)", func() { AddU64(max, 1) })
	uassert.PanicsContains(t, cur, "Overflow (105)", func() { SubU64(1, 2) })
}

func TestErrors(t *testing.T) {
	uassert.Equal(t, "AlreadyVoted (6001): one vote per address", NewError(6001, "AlreadyVoted", "one vote per address").Error())
	for code, want := range map[Code]string{
		ErrUnauthorized:    "Unauthorized (100): caller is not the expected signer",
		ErrAccountExists:   "AccountExists (101): account already exists for these seeds",
		ErrAccountNotFound: "AccountNotFound (102): no account for these seeds",
		ErrInvalidAddress:  "InvalidAddress (103): not a valid g1 address",
		ErrInvalidArg:      "InvalidArg (104): malformed or out of range",
		ErrOverflow:        "Overflow (105): arithmetic overflow or underflow",
		Code(199):          "Unknown (199): unknown error",
	} {
		uassert.Equal(t, want, code.Err().Error())
	}
	uassert.Equal(t, "Overflow (105): votes", ErrOverflow.With("votes").Error())
}

func TestTxLink(t *testing.T) {
	uassert.Equal(t, "/r/me/voting/v1$help&func=Vote&candidate=A%26b%3Dc&pollId=7",
		TxLink("gno.land/r/me/voting/v1", "Vote", "pollId", "7", "candidate", "A&b=c"))
	uassert.Equal(t, "/r/me/voting/v1$help&func=Vote", TxLink("gno.land/r/me/voting/v1", "Vote"))
}

func TestPageLink(t *testing.T) {
	uassert.Equal(t, "/r/me/voting/v1", PageLink("gno.land/r/me/voting/v1", ""))
	uassert.Equal(t, "/r/me/voting/v1:polls", PageLink("gno.land/r/me/voting/v1", "polls"))
}

func TestEscapePath(t *testing.T) {
	uassert.Equal(t, "4%3Apoll1%3A7%2F%253F%24%C3%A9", EscapePath("4:poll1:7/?$é"))
	for _, key := range []string{"", "4:poll1:7", "a/b?page=2&c$d", "%", "%3F", "%25?%253F", "é ?", "100%?"} {
		// What gnoweb does between the link and Render.
		received, err := url.PathUnescape(EscapePath(key))
		uassert.NoError(t, err)
		received = strings.ReplaceAll(received, "?", "%3F")
		uassert.Equal(t, key, UnescapePath(received))
	}
}

func TestEscape(t *testing.T) {
	uassert.Equal(t, "plain text", Escape("plain text"))
	uassert.Equal(t, "\\[x\\]\\(javascript:1\\)", Escape("[x](javascript:1)"))
	for _, hostile := range []string{"a\n# b", "a\r\nb", "a | b", "<script>", "`x`", "a b", "a‮b"} {
		out := Escape(hostile)
		uassert.False(t, strings.ContainsAny(out, "\n\r ‮"), "no breaks left in "+out)
		for i := 0; i < len(out); i++ {
			if strings.IndexByte("|<`#", out[i]) >= 0 {
				uassert.True(t, i > 0 && out[i-1] == '\\', "unescaped markup in "+out)
			}
		}
	}
}

func TestTable(t *testing.T) {
	uassert.Equal(t, "", Table(nil, nil))
	uassert.Equal(t, "| A | B |\n| --- | --- |\n| 1 | 2 |\n| x y |  |\n",
		Table([]string{"A", "B"}, [][]string{{"1", "2", "dropped"}, {"x\ny"}}))
}

func TestSplitPage(t *testing.T) {
	cases := []struct {
		path, route string
		page        int
	}{
		{"", "", 1},
		{"polls", "polls", 1},
		{"polls?page=2", "polls", 2},
		{"?page=3", "", 3},
		{"polls?x=1&page=4", "polls", 4},
		{"polls?page=0", "polls", 1},
		{"polls?page=-2", "polls", 1},
		{"polls?page=abc", "polls", 1},
		{"polls?page=99999999999999999999", "polls", 1},
	}
	for _, c := range cases {
		route, page := SplitPage(c.path)
		uassert.Equal(t, c.route, route, c.path)
		uassert.Equal(t, c.page, page, c.path)
	}
}

func TestPager(t *testing.T) {
	const pkg = "gno.land/r/me/app"
	uassert.Equal(t, "", Pager(pkg, "polls", 1, 20, 20))
	uassert.Equal(t, "Page 1 of 2 · [Next →](/r/me/app:polls?page=2)\n", Pager(pkg, "polls", 1, 20, 25))
	uassert.Equal(t, "[← Previous](/r/me/app:polls?page=1) · Page 2 of 2\n", Pager(pkg, "polls", 2, 20, 25))
	uassert.Equal(t, "[← Previous](/r/me/app:polls?page=2) · Page 9 of 2\n", Pager(pkg, "polls", 9, 20, 25))
}

func TestJSONString(t *testing.T) {
	uassert.Equal(t, `"a\"b\\c\n\r\t\u0001é"`, JSONString("a\"b\\c\n\r\t\x01é"))
}
