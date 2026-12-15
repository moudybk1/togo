// Package ir is TOGO's model of a Gno realm: what the mapping rules decide and
// the code generator prints. Every name in it is already a safe identifier.
package ir

import "strconv"

// Program is one realm.
type Program struct {
	Name, Version, Spec, Address, Description string
	IDLSHA256                                 string

	Package  string // Gno package name
	PkgPath  string // gno.land/r/<ns>/<package>/<version>
	KitPath  string // import path of togokit
	Title    string
	PageSize int

	Types        []*TypeDef // structs and enums to declare
	Stores       []*Store   // one per account type
	Instructions []*Instruction
	Events       []*Event
	Errors       []*ErrorCode
	Constants    []*Constant

	Warnings []Warning
	Notes    []Note // report lines that belong to no instruction
}

// Warn records a warning from the catalog.
func (p *Program) Warn(code, msg string) {
	p.Warnings = append(p.Warnings, Warning{Code: code, Msg: msg})
}

// Warning is a non-fatal finding, such as W001.
type Warning struct{ Code, Msg string }

// Mark says what happened to one element of the IDL.
type Mark string

const (
	Done Mark = "x" // converted
	Todo Mark = " " // left to the developer
	Info Mark = "i" // nothing to do, but worth knowing
)

// Note is a line of the migration report.
type Note struct {
	Mark Mark
	Text string
}

// Kind classifies a Type.
type Kind int

// The kinds of Type.
const (
	Bool Kind = iota
	Int
	Uint
	Float
	String
	Bytes
	Address
	Option
	Vec
	Array
	Defined
)

// Type is a Gno type.
type Type struct {
	Kind Kind
	Bits int      // Int, Uint, Float
	Elem *Type    // Option, Vec, Array
	Len  int      // Array
	Def  *TypeDef // Defined
}

// Gno returns the type as Gno source.
func (t *Type) Gno() string {
	switch t.Kind {
	case Bool:
		return "bool"
	case Int:
		return "int" + strconv.Itoa(t.Bits)
	case Uint:
		return "uint" + strconv.Itoa(t.Bits)
	case Float:
		return "float" + strconv.Itoa(t.Bits)
	case String:
		return "string"
	case Bytes:
		return "[]byte"
	case Address:
		return "address"
	case Option:
		return "*" + t.Elem.Gno()
	case Vec:
		return "[]" + t.Elem.Gno()
	case Array:
		return "[" + strconv.Itoa(t.Len) + "]" + t.Elem.Gno()
	}
	return t.Def.Name
}

// IsEnum reports whether t is a unit enum.
func (t *Type) IsEnum() bool { return t.Kind == Defined && t.Def.Enum }

// IsByteArray reports whether t is a fixed array of bytes.
func (t *Type) IsByteArray() bool {
	return t.Kind == Array && t.Elem.Kind == Uint && t.Elem.Bits == 8
}

// TypeDef is a struct or a unit enum.
type TypeDef struct {
	IDLName string
	Name    string
	Docs    []string
	Enum    bool
	Fields  []*Field // struct fields, in IDL order
	Values  []*Value // enum constants

	New string // constructor name, when a MsgRun script must build the struct
}

// Field returns the field with the given IDL name, or nil.
func (d *TypeDef) Field(idlName string) *Field {
	for _, f := range d.Fields {
		if f.IDLName == idlName {
			return f
		}
	}
	return nil
}

// Field is a struct field. Type is nil when the IDL type is not supported; the
// field is then left out of the struct and marked as a TODO.
type Field struct {
	IDLName string
	Name    string
	Docs    []string
	Type    *Type
	IDLType string
}

// Value is an enum constant.
type Value struct{ IDLName, Name string }

// Store holds the entries of one account type.
type Store struct {
	Var    string // package variable, also the Render route
	Type   *TypeDef
	Getter string // query function
}

// Param is a parameter of an instruction function.
type Param struct {
	Name   string
	Type   string // Gno source
	Sample string // Gno expression of a valid value, for tests
}

// Instruction is one crossing function.
type Instruction struct {
	IDLName string
	Name    string
	Docs    []string
	Line    int // in the IDL file

	Params  []*Param
	Args    []*Arg
	Callers []*Account // signers, all bound to the caller
	// Accounts are the other accounts, each after the ones it depends on.
	Accounts []*Account
	Checks   []Check // relations that need every account loaded first
	Returns  *Type

	MsgRun bool // some parameter has a type MsgCall cannot pass
	Notes  []Note
	Todos  []string // TODO(togo) comments that belong to no account

	Scope interface {
		Take(name, suffix string) string
	} // names local to the function
	Test string // name of its test function
}

// Todo counts the open items of the instruction, its logic included.
func (ix *Instruction) Todo() int {
	n := 0
	for _, note := range ix.Notes {
		if note.Mark == Todo {
			n++
		}
	}
	return n
}

// Arg is an instruction argument rebuilt from one or more parameters.
type Arg struct {
	IDLName string
	Type    *Type // nil when not supported
	Steps   []Step
	Expr    string // Gno expression of the value
}

// Step is a piece of parameter conversion that declares a local variable.
type Step struct {
	Local string // declared variable
	Code  string // statements, newline separated
	Uses  []string
}

// AccountKind says how an account is represented.
type AccountKind int

const (
	// Caller is a signer: the address calling the function.
	Caller AccountKind = iota
	// Stored is an account with data, kept in a store.
	Stored
	// Plain is an account without known data: just an address.
	Plain
	// Derived is a PDA without known data. Only its key matters.
	Derived
	// Fixed is an account whose address the IDL fixes.
	Fixed
)

// Account is an account of an instruction.
type Account struct {
	IDLName string // name inside its group
	Path    string // full name, with group names
	Kind    AccountKind

	Var string // local variable: an address, or a pointer to the entry

	Store    *Store // Stored
	KeyVar   string // Stored and Derived: variable or parameter with the store key
	Seeds    []Expr // how to build the key; nil when KeyVar is a parameter
	Init     bool
	Writable bool
	Optional bool
	Signs    bool // the account itself must sign: its key must be the caller's address

	Param   string // Plain: parameter holding the address
	Related bool   // some has_one check verifies the address

	Address string // Fixed, and Caller with a fixed address: g1 address, or ""
	Solana  string // the base58 address that Address could not be taken from

	Checks []Check  // relations to verify once this account is loaded
	Todos  []string // TODO(togo) comments
}

// ID returns the expression that identifies the account: its address, or the
// store key that stands in for one.
func (a *Account) ID() Expr {
	switch a.Kind {
	case Stored, Derived:
		return Expr{Code: a.KeyVar, Uses: []string{a.KeyVar}}
	}
	return Expr{Code: "string(" + a.Var + ")", Uses: []string{a.Var}}
}

// Expr is a Gno expression and the local variables it reads.
type Expr struct {
	Code string
	Uses []string
}

// Check is a has_one constraint: Field of Owner equals Other's ID.
type Check struct {
	Owner *Account
	Field *Field
	Other *Account
}

// Event becomes an emit function.
type Event struct {
	IDLName string
	Func    string
	Fields  []*Field
}

// ErrorCode becomes a package variable.
type ErrorCode struct {
	Code     uint32
	Name     string // original name
	Var, Msg string
}

// Constant becomes a Gno constant, or a TODO comment when Value is "".
type Constant struct {
	IDLName string
	Name    string
	Docs    []string
	Type    string // "" for an untyped constant
	Value   string // Gno literal
	Note    string
	IDLType string
	Raw     string
}
