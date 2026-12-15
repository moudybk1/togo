package seeds

import (
	"slices"
	"testing"
)

// TestVectors uses the vectors of gno/p/togokit/togokit_test.gno.
func TestVectors(t *testing.T) {
	for _, v := range []struct {
		parts []any
		want  string
	}{
		{nil, ""},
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
	} {
		got, err := Key(v.parts...)
		if err != nil || got != v.want {
			t.Errorf("Key(%v) = %q, %v; want %q", v.parts, got, err, v.want)
		}
	}
	if _, err := Key(1.5); err == nil {
		t.Error("Key accepted a float")
	}
}

// FuzzKey checks that a key determines its parts, so two different seed lists
// never share a key.
func FuzzKey(f *testing.F) {
	f.Add("ab", "c", "")
	f.Add("1:a", "0:", "11:x")
	f.Fuzz(func(t *testing.T, a, b, c string) {
		key, err := Key(a, b, c)
		if err != nil {
			t.Fatal(err)
		}
		parts, err := Split(key)
		if err != nil || !slices.Equal(parts, []string{a, b, c}) {
			t.Fatalf("Split(%q) = %q, %v", key, parts, err)
		}
	})
}
