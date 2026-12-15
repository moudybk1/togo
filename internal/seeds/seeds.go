// Package seeds mirrors togokit.Seeds in Go, so that the key encoding can be
// fuzzed and off-chain tools can compute store keys.
package seeds

import (
	"encoding/hex"
	"fmt"
	"strconv"
)

// Key builds a store key: every part is written as "<byte length>:<value>".
func Key(parts ...any) (string, error) {
	key := ""
	for _, part := range parts {
		var s string
		switch v := part.(type) {
		case string:
			s = v
		case []byte:
			s = hex.EncodeToString(v)
		case bool, int, int8, int16, int32, int64, uint, uint8, uint16, uint32, uint64:
			s = fmt.Sprint(v)
		default:
			return "", fmt.Errorf("unsupported seed type %T", part)
		}
		key += strconv.Itoa(len(s)) + ":" + s
	}
	return key, nil
}

// Split undoes Key, returning the text of every part.
func Split(key string) ([]string, error) {
	var parts []string
	for key != "" {
		i := 0
		for i < len(key) && key[i] >= '0' && key[i] <= '9' {
			i++
		}
		n, err := strconv.Atoi(key[:i])
		if err != nil || i == len(key) || key[i] != ':' || len(key)-i-1 < n || strconv.Itoa(n) != key[:i] {
			return nil, fmt.Errorf("malformed key %q", key)
		}
		parts = append(parts, key[i+1:i+1+n])
		key = key[i+1+n:]
	}
	return parts, nil
}
