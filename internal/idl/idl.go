// Package idl reads and validates Anchor IDLs in the 0.30+ format
// (https://docs.rs/anchor-lang-idl-spec).
package idl

import (
	"bytes"
	"encoding/json"
	"fmt"
	"strings"
)

// IDL is an Anchor program interface.
type IDL struct {
	Address      string        `json:"address"`
	Metadata     Metadata      `json:"metadata"`
	Docs         []string      `json:"docs"`
	Instructions []Instruction `json:"instructions"`
	Accounts     []Named       `json:"accounts"`
	Events       []Named       `json:"events"`
	Errors       []ErrorCode   `json:"errors"`
	Types        []TypeDef     `json:"types"`
	Constants    []Constant    `json:"constants"`

	SHA256 string `json:"-"`
}

// Metadata describes the program.
type Metadata struct {
	Name        string `json:"name"`
	Version     string `json:"version"`
	Spec        string `json:"spec"`
	Description string `json:"description"`
}

// Named is an entry of "accounts" or "events"; its fields are in "types".
type Named struct {
	Name string `json:"name"`
}

// Instruction is one program entry point.
type Instruction struct {
	Name     string    `json:"name"`
	Docs     []string  `json:"docs"`
	Accounts []Account `json:"accounts"`
	Args     []Field   `json:"args"`
	Returns  *Type     `json:"returns"`

	Line int `json:"-"` // line in the IDL file
}

// Account is an account an instruction receives, or, when Accounts is set, a
// named group of them.
type Account struct {
	Name      string    `json:"name"`
	Docs      []string  `json:"docs"`
	Writable  bool      `json:"writable"`
	Signer    bool      `json:"signer"`
	Optional  bool      `json:"optional"`
	Address   string    `json:"address"`
	PDA       *PDA      `json:"pda"`
	Relations []string  `json:"relations"`
	Accounts  []Account `json:"accounts"`
}

// PDA lists the seeds of a program derived address.
type PDA struct {
	Seeds   []Seed `json:"seeds"`
	Program *Seed  `json:"program"`
}

// Seed is one PDA seed: const (Value), arg (Path) or account (Path, Account).
type Seed struct {
	Kind    string    `json:"kind"`
	Value   ByteArray `json:"value"`
	Path    string    `json:"path"`
	Account string    `json:"account"`
}

// ByteArray is a JSON array of numbers from 0 to 255.
type ByteArray []byte

// UnmarshalJSON implements json.Unmarshaler.
func (b *ByteArray) UnmarshalJSON(data []byte) error {
	var nums []uint8
	var wide []uint16 // encoding/json reads []uint8 as base64
	if err := json.Unmarshal(data, &wide); err != nil {
		return err
	}
	for _, n := range wide {
		if n > 255 {
			return fmt.Errorf("byte %d is out of range", n)
		}
		nums = append(nums, uint8(n))
	}
	*b = nums
	return nil
}

// ErrorCode is a program error.
type ErrorCode struct {
	Code uint32 `json:"code"`
	Name string `json:"name"`
	Msg  string `json:"msg"`
}

// Constant is a program constant; Value is Rust source text.
type Constant struct {
	Name  string   `json:"name"`
	Docs  []string `json:"docs"`
	Type  Type     `json:"type"`
	Value string   `json:"value"`
}

// Field is a named value. Fields of tuple structs have no name.
type Field struct {
	Name string   `json:"name"`
	Docs []string `json:"docs"`
	Type Type     `json:"type"`
}

// Type is an IDL type. Exactly one of Prim, Option, Vec, Array, Defined,
// Generic and Unknown is set.
type Type struct {
	Prim    string // bool, u8, ..., string, bytes, pubkey
	Option  *Type
	Vec     *Type
	Array   *Type
	Len     int    // of Array; -1 when the length is a generic
	Defined string // name in "types"
	HasArgs bool   // Defined is used with generic arguments
	Generic string
	Unknown string // a shape this version does not know
}

// UnmarshalJSON implements json.Unmarshaler.
func (t *Type) UnmarshalJSON(data []byte) error {
	*t = Type{}
	if len(data) > 0 && data[0] == '"' {
		return json.Unmarshal(data, &t.Prim)
	}
	var obj map[string]json.RawMessage
	if err := json.Unmarshal(data, &obj); err != nil {
		return fmt.Errorf("type must be a string or an object")
	}
	if len(obj) != 1 {
		return fmt.Errorf("type object must have exactly one key")
	}
	for key, raw := range obj {
		switch key {
		case "option":
			t.Option = &Type{}
			return json.Unmarshal(raw, t.Option)
		case "vec":
			t.Vec = &Type{}
			return json.Unmarshal(raw, t.Vec)
		case "array":
			var parts []json.RawMessage
			if err := json.Unmarshal(raw, &parts); err != nil || len(parts) != 2 {
				return fmt.Errorf("array type must be [type, length]")
			}
			t.Array, t.Len = &Type{}, -1
			if err := json.Unmarshal(parts[0], t.Array); err != nil {
				return err
			}
			if bytes.HasPrefix(parts[1], []byte("{")) {
				return nil // generic length
			}
			if err := json.Unmarshal(parts[1], &t.Len); err != nil || t.Len < 0 {
				return fmt.Errorf("array length must be a non-negative integer")
			}
			return nil
		case "defined":
			var def struct {
				Name     string            `json:"name"`
				Generics []json.RawMessage `json:"generics"`
			}
			if err := json.Unmarshal(raw, &def); err != nil || def.Name == "" {
				return fmt.Errorf("defined type must have a name")
			}
			t.Defined, t.HasArgs = def.Name, len(def.Generics) > 0
			return nil
		case "generic":
			return json.Unmarshal(raw, &t.Generic)
		default:
			t.Unknown = key
		}
	}
	return nil
}

// String formats the type the way Rust would.
func (t Type) String() string {
	switch {
	case t.Option != nil:
		return "Option<" + t.Option.String() + ">"
	case t.Vec != nil:
		return "Vec<" + t.Vec.String() + ">"
	case t.Array != nil:
		n := "N"
		if t.Len >= 0 {
			n = fmt.Sprint(t.Len)
		}
		return "[" + t.Array.String() + "; " + n + "]"
	case t.Defined != "":
		return t.Defined
	case t.Generic != "":
		return t.Generic
	case t.Unknown != "":
		return t.Unknown
	}
	return t.Prim
}

// TypeDef is an entry of "types".
type TypeDef struct {
	Name     string            `json:"name"`
	Docs     []string          `json:"docs"`
	Generics []json.RawMessage `json:"generics"`
	Type     TypeBody          `json:"type"`
}

// TypeBody is the definition of a struct, an enum or an alias.
type TypeBody struct {
	Kind     string    `json:"kind"` // struct, enum or type
	Fields   Fields    `json:"fields"`
	Variants []Variant `json:"variants"`
	Alias    *Type     `json:"alias"`
}

// Variant is an enum variant; Fields is empty for a unit variant.
type Variant struct {
	Name   string `json:"name"`
	Fields Fields `json:"fields"`
}

// Fields are named fields, or the types of a tuple, named 0, 1 and so on.
type Fields []Field

// UnmarshalJSON implements json.Unmarshaler.
func (f *Fields) UnmarshalJSON(data []byte) error {
	var raws []json.RawMessage
	if err := json.Unmarshal(data, &raws); err != nil {
		return err
	}
	*f = nil
	for i, raw := range raws {
		var named struct {
			Name *string `json:"name"`
		}
		if json.Unmarshal(raw, &named) == nil && named.Name != nil {
			var field Field
			if err := json.Unmarshal(raw, &field); err != nil {
				return err
			}
			*f = append(*f, field)
			continue
		}
		var t Type
		if err := json.Unmarshal(raw, &t); err != nil {
			return err
		}
		*f = append(*f, Field{Name: fmt.Sprint(i), Type: t})
	}
	return nil
}

// Error is a problem with the input, with a code from the error catalog.
type Error struct {
	Code string
	Msg  string
}

func (e *Error) Error() string { return e.Msg }

func fail(code, format string, args ...any) error {
	return &Error{Code: code, Msg: "idl: " + strings.TrimSpace(fmt.Sprintf(format, args...))}
}
