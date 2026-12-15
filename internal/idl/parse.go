package idl

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"io"
	"os"
	"strings"
)

// Limits that keep a hostile IDL from exhausting the machine.
const (
	MaxSize         = 5 << 20
	MaxTypeDepth    = 32
	MaxInstructions = 512

	// maxNesting bounds raw JSON nesting: every type level uses at most two
	// JSON levels, and the rest of the format fits well within 36 more.
	maxNesting = 2*MaxTypeDepth + 36
)

// ReadFile reads and parses the IDL at path.
func ReadFile(path string) (*IDL, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, fail("E012", "%v", err)
	}
	defer f.Close()
	data, err := io.ReadAll(io.LimitReader(f, MaxSize+1))
	if err != nil {
		return nil, fail("E012", "%v", err)
	}
	return Parse(data)
}

// Parse decodes and validates an IDL.
func Parse(data []byte) (*IDL, error) {
	if len(data) > MaxSize {
		return nil, fail("E002", "file larger than 5 MB")
	}
	if tooDeep(data) {
		return nil, fail("E003", "type nesting deeper than %d levels", MaxTypeDepth)
	}
	var probe struct {
		Version  json.RawMessage `json:"version"`
		Name     json.RawMessage `json:"name"`
		Metadata *struct {
			Spec string `json:"spec"`
		} `json:"metadata"`
		Instructions json.RawMessage `json:"instructions"`
	}
	if err := json.Unmarshal(data, &probe); err != nil {
		return nil, fail("E012", "not valid JSON: %v", err)
	}
	if probe.Metadata == nil || probe.Metadata.Spec == "" {
		if probe.Version != nil || bytes.Contains(probe.Instructions, []byte(`"isMut"`)) || bytes.Contains(probe.Instructions, []byte(`"isSigner"`)) {
			return nil, fail("E001", "legacy format detected (isMut/isSigner); run anchor idl convert")
		}
		return nil, fail("E012", "not an Anchor 0.30+ IDL: metadata.spec is missing")
	}
	var out IDL
	if err := json.Unmarshal(data, &out); err != nil {
		var typeErr *json.UnmarshalTypeError
		if errors.As(err, &typeErr) {
			return nil, fail("E012", "unexpected %s at %q", typeErr.Value, typeErr.Field)
		}
		return nil, fail("E012", "%v", err)
	}
	sum := sha256.Sum256(data)
	out.SHA256 = hex.EncodeToString(sum[:])
	for i, line := range instructionLines(data) {
		if i < len(out.Instructions) {
			out.Instructions[i].Line = line
		}
	}
	if err := out.validate(); err != nil {
		return nil, err
	}
	return &out, nil
}

func tooDeep(data []byte) bool {
	depth, inString := 0, false
	for i := 0; i < len(data); i++ {
		switch c := data[i]; {
		case inString && c == '\\':
			i++
		case c == '"':
			inString = !inString
		case inString:
		case c == '{' || c == '[':
			if depth++; depth > maxNesting {
				return true
			}
		case c == '}' || c == ']':
			depth--
		}
	}
	return false
}

// instructionLines returns the line each element of "instructions" starts on.
func instructionLines(data []byte) []int {
	dec := json.NewDecoder(bytes.NewReader(data))
	if _, err := dec.Token(); err != nil {
		return nil
	}
	for dec.More() {
		key, err := dec.Token()
		if err != nil {
			return nil
		}
		if key != "instructions" {
			var skip json.RawMessage
			if dec.Decode(&skip) != nil {
				return nil
			}
			continue
		}
		if _, err := dec.Token(); err != nil {
			return nil
		}
		var lines []int
		line, pos := 1, 0
		for dec.More() {
			start := int(dec.InputOffset())
			start += strings.IndexByte(string(data[start:]), '{')
			line += bytes.Count(data[pos:start], []byte("\n"))
			pos = start
			lines = append(lines, line)
			var skip json.RawMessage
			if dec.Decode(&skip) != nil {
				return lines
			}
		}
		return lines
	}
	return nil
}
