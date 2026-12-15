package mapping

import (
	"github.com/moudybk1/togo/internal/idl"
	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

// typeMapper converts IDL types, declaring each supported definition once.
type typeMapper struct {
	idl     map[string]*idl.TypeDef
	account map[string]bool
	scope   *safety.Scope
	prog    *ir.Program

	defs      map[string]*ir.TypeDef // nil entry: not supported
	supported map[string]bool
	visiting  map[string]bool
}

func newTypeMapper(doc *idl.IDL, scope *safety.Scope, prog *ir.Program) *typeMapper {
	m := &typeMapper{
		idl: map[string]*idl.TypeDef{}, account: map[string]bool{}, scope: scope, prog: prog,
		defs: map[string]*ir.TypeDef{}, supported: map[string]bool{}, visiting: map[string]bool{},
	}
	for i := range doc.Types {
		m.idl[doc.Types[i].Name] = &doc.Types[i]
	}
	for _, a := range doc.Accounts {
		m.account[a.Name] = true
	}
	return m
}

var prims = map[string]ir.Type{
	"bool": {Kind: ir.Bool}, "string": {Kind: ir.String}, "bytes": {Kind: ir.Bytes}, "pubkey": {Kind: ir.Address},
	"u8": {Kind: ir.Uint, Bits: 8}, "u16": {Kind: ir.Uint, Bits: 16}, "u32": {Kind: ir.Uint, Bits: 32}, "u64": {Kind: ir.Uint, Bits: 64},
	"i8": {Kind: ir.Int, Bits: 8}, "i16": {Kind: ir.Int, Bits: 16}, "i32": {Kind: ir.Int, Bits: 32}, "i64": {Kind: ir.Int, Bits: 64},
	"f32": {Kind: ir.Float, Bits: 32}, "f64": {Kind: ir.Float, Bits: 64},
}

// convert returns the Gno type of t, or nil when it is not supported in v0.1.
func (m *typeMapper) convert(t idl.Type) *ir.Type {
	wrap := func(kind ir.Kind, elem idl.Type, n int) *ir.Type {
		e := m.convert(elem)
		if e == nil {
			return nil
		}
		return &ir.Type{Kind: kind, Elem: e, Len: n}
	}
	switch {
	case t.Option != nil:
		return wrap(ir.Option, *t.Option, 0)
	case t.Vec != nil:
		if t.Vec.Prim == "u8" {
			return &ir.Type{Kind: ir.Bytes}
		}
		return wrap(ir.Vec, *t.Vec, 0)
	case t.Array != nil:
		// The bound keeps hostile lengths from allocating gigabytes; a Solana
		// account holds at most 10 MiB.
		const maxElements = 10 << 20
		total := 1
		for a := &t; a.Array != nil; a = a.Array {
			if a.Len < 0 || a.Len > maxElements || total*max(a.Len, 1) > maxElements {
				return nil
			}
			total *= max(a.Len, 1)
		}
		return wrap(ir.Array, *t.Array, t.Len)
	case t.Defined != "":
		return m.defined(t)
	}
	if p, ok := prims[t.Prim]; ok {
		return &p
	}
	return nil
}

func (m *typeMapper) defined(t idl.Type) *ir.Type {
	def := m.idl[t.Defined]
	if t.HasArgs || len(def.Generics) > 0 {
		return nil
	}
	if def.Type.Kind == "type" {
		return m.convert(*def.Type.Alias) // the parser rejects alias cycles
	}
	if d := m.define(t.Defined); d != nil {
		return &ir.Type{Kind: ir.Defined, Def: d}
	}
	return nil
}

// define declares the named struct or unit enum, or returns nil when it is a
// generic, an enum with data or an alias.
func (m *typeMapper) define(name string) *ir.TypeDef {
	if d, done := m.defs[name]; done {
		return d
	}
	src := m.idl[name]
	m.defs[name] = nil
	if len(src.Generics) > 0 || src.Type.Kind == "type" {
		return nil
	}
	suffix := "Type"
	if m.account[name] {
		suffix = "Account"
	}
	d := &ir.TypeDef{IDLName: name, Docs: src.Docs}
	if src.Type.Kind == "enum" {
		for _, v := range src.Type.Variants {
			if len(v.Fields) > 0 {
				return nil
			}
		}
		if n := len(src.Type.Variants); n == 0 || n > 256 {
			return nil
		}
		d.Enum = true
		d.Name = m.scope.Take(safety.Pascal(name), suffix)
		for _, v := range src.Type.Variants {
			d.Values = append(d.Values, &ir.Value{IDLName: v.Name, Name: m.scope.Take(d.Name+safety.Pascal(v.Name), "Value")})
		}
		m.defs[name] = d
		m.prog.Types = append(m.prog.Types, d)
		return d
	}
	d.Name = m.scope.Take(safety.Pascal(name), suffix)
	m.defs[name] = d // before the fields: a type may refer to itself through a vec
	m.prog.Types = append(m.prog.Types, d)
	names := safety.NewScope(nil)
	for _, f := range src.Type.Fields {
		base := safety.Pascal(f.Name)
		if f.Name != "" && f.Name[0] >= '0' && f.Name[0] <= '9' {
			base = "Field" + f.Name // tuple struct
			base = safety.Pascal(base)
		}
		field := &ir.Field{IDLName: f.Name, Name: names.Take(base, ""), Docs: f.Docs, Type: m.convert(f.Type), IDLType: f.Type.String()}
		d.Fields = append(d.Fields, field)
		m.warnType(f.Type, field.Type, name+"."+f.Name)
	}
	return d
}

// warnType reports an unsupported or risky type.
func (m *typeMapper) warnType(src idl.Type, t *ir.Type, where string) {
	if t == nil {
		m.prog.Warn("W004", "type \""+safety.CleanLine(src.String())+"\" not supported in v0.1; TODO added (at "+safety.CleanLine(where)+")")
		return
	}
	for t.Elem != nil {
		t = t.Elem
	}
	if t.Kind == ir.Float {
		m.prog.Warn("W008", "\""+safety.CleanLine(where)+"\" is a floating-point number; prefer integers for amounts")
	}
}
