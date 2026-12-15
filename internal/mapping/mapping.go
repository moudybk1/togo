// Package mapping applies TOGO's conversion rules to an Anchor IDL. What has no
// rule becomes a TODO in the result, never a silent guess.
package mapping

import (
	"fmt"
	"maps"
	"math/big"
	"regexp"
	"slices"
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/idl"
	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

// Options are the choices the IDL cannot answer.
type Options struct {
	Namespace string
	Package   string
	Version   string
	KitPath   string
	Title     string
	PageSize  int
	// Accounts gives the account type of an instruction account, by "account"
	// or "instruction.account". An empty type means a plain address.
	Accounts map[string]string
	// Init says whether an instruction creates an account, by the same keys.
	Init map[string]bool
}

func (o *Options) accountType(ix, account string) (string, bool) {
	if t, ok := o.Accounts[ix+"."+account]; ok {
		return t, true
	}
	t, ok := o.Accounts[account]
	return t, ok
}

func (o *Options) init(ix, account string) (bool, bool) {
	if v, ok := o.Init[ix+"."+account]; ok {
		return v, true
	}
	v, ok := o.Init[account]
	return v, ok
}

// Mapper converts one IDL.
type Mapper struct {
	doc   *idl.IDL
	opts  *Options
	prog  *ir.Program
	scope *safety.Scope // package-level names
	types *typeMapper

	typeByName map[string]string // lowercase Pascal name -> account type
	stores     map[string]*ir.Store
	init       map[*node]bool
}

// packageNames are declared or imported by every generated realm.
var packageNames = []string{
	"Render", "togoUnfinished", "pkgPath", "pageSize", "renderIndex", "renderStore", "renderEntry", "renderAbout",
	"storeByRoute", "entry", "resetStores", "caller", "stranger", "about", "TestRender",
	"togokit", "strconv", "strings", "chain", "hex", "testing", "testutils", "uassert", "runtime", "time",
}

// Map converts doc. The error, if any, is about opts.
func Map(doc *idl.IDL, opts Options) (*ir.Program, error) {
	p := &ir.Program{
		Name: safety.CleanLine(doc.Metadata.Name), Version: safety.CleanLine(doc.Metadata.Version),
		Spec: safety.CleanLine(doc.Metadata.Spec), Address: safety.CleanLine(doc.Address),
		Description: safety.CleanLine(doc.Metadata.Description), IDLSHA256: doc.SHA256,
		Package: opts.Package, KitPath: opts.KitPath, Title: safety.CleanLine(opts.Title), PageSize: opts.PageSize,
		PkgPath: "gno.land/r/" + opts.Namespace + "/" + opts.Package + "/" + opts.Version,
	}
	if p.Title == "" {
		p.Title = safety.Pascal(doc.Metadata.Name)
	}
	if p.PageSize <= 0 {
		p.PageSize = 20
	}
	m := &Mapper{
		doc: doc, opts: &opts, prog: p, scope: safety.NewScope(nil, packageNames...),
		typeByName: map[string]string{}, stores: map[string]*ir.Store{},
	}
	m.types = newTypeMapper(doc, m.scope, p)
	for key, typ := range opts.Accounts {
		if typ != "" && !m.types.account[typ] {
			return nil, fmt.Errorf("config: [accounts] %q: the IDL has no account type %q", key, typ)
		}
	}

	// Functions are the public API, so they get their names first.
	for i := range doc.Instructions {
		src := &doc.Instructions[i]
		ix := &ir.Instruction{IDLName: src.Name, Docs: src.Docs, Line: src.Line}
		ix.Name = m.scope.Take(safety.Pascal(src.Name), "Instruction")
		p.Instructions = append(p.Instructions, ix)
	}
	m.accountTypes()
	all := map[*idl.Instruction][]*node{}
	for i := range doc.Instructions {
		all[&doc.Instructions[i]] = m.collect(&doc.Instructions[i])
	}
	m.init = m.inferInit(all)
	if err := m.checkOverrides(all); err != nil {
		return nil, err
	}
	for i := range doc.Instructions {
		m.instruction(&doc.Instructions[i], p.Instructions[i], all[&doc.Instructions[i]])
	}
	for _, e := range doc.Events {
		m.event(e.Name)
	}
	for _, e := range doc.Errors {
		name := safety.CleanLine(e.Name)
		msg := safety.CleanLine(e.Msg)
		p.Errors = append(p.Errors, &ir.ErrorCode{Code: e.Code, Name: name, Msg: msg, Var: m.scope.Take("Err"+safety.Pascal(e.Name), "Code")})
	}
	for _, c := range doc.Constants {
		m.constant(c)
	}
	for _, ix := range p.Instructions {
		ix.Test = m.scope.Take("Test"+ix.Name, "Func")
	}
	return p, nil
}

// checkOverrides refuses keys of [accounts] and [init] that match nothing. A
// typo would otherwise leave the wrong guess in place without a word.
func (m *Mapper) checkOverrides(all map[*idl.Instruction][]*node) error {
	typed, writable := map[string]bool{}, map[string]bool{}
	for ix, nodes := range all {
		for _, n := range nodes {
			if n.program || n.ata {
				continue
			}
			typed[n.path], typed[ix.Name+"."+n.path] = true, true
			if n.typ != "" && n.src.Writable {
				writable[n.path], writable[ix.Name+"."+n.path] = true, true
			}
		}
	}
	for _, key := range slices.Sorted(maps.Keys(m.opts.Accounts)) {
		if !typed[key] {
			return fmt.Errorf("config: [accounts] %q matches no account that can hold data; write \"account\" or \"instruction.account\" as in the IDL", key)
		}
	}
	for _, key := range slices.Sorted(maps.Keys(m.opts.Init)) {
		if !writable[key] {
			return fmt.Errorf("config: [init] %q matches no writable account with a known type; write \"account\" or \"instruction.account\" as in the IDL", key)
		}
	}
	return nil
}

func (m *Mapper) accountTypes() {
	for _, a := range m.doc.Accounts {
		def := m.types.define(a.Name)
		if def == nil || def.Enum {
			m.prog.Warn("W004", "type \""+safety.CleanLine(a.Name)+"\" not supported in v0.1; TODO added")
			m.prog.Notes = append(m.prog.Notes, ir.Note{Mark: ir.Todo, Text: "account type " + safety.CleanLine(a.Name) + " is generic or an enum: write it by hand"})
			delete(m.types.account, a.Name)
			continue
		}
		s := &ir.Store{Type: def}
		s.Var = m.scope.Take(plural(safety.Camel(def.Name)), "Store")
		s.Getter = m.scope.Take("Get"+def.Name, "Entry")
		m.stores[a.Name] = s
		m.prog.Stores = append(m.prog.Stores, s)
		key := strings.ToLower(safety.Pascal(a.Name))
		if _, dup := m.typeByName[key]; !dup {
			m.typeByName[key] = a.Name
		}
	}
}

func plural(s string) string {
	s = strings.TrimSuffix(s, "_")
	switch {
	case strings.HasSuffix(s, "s"), strings.HasSuffix(s, "x"), strings.HasSuffix(s, "ch"), strings.HasSuffix(s, "sh"):
		return s + "es"
	case strings.HasSuffix(s, "y") && len(s) > 1 && !strings.ContainsRune("aeiou", rune(s[len(s)-2])):
		return s[:len(s)-1] + "ies"
	}
	return s + "s"
}

// builder converts one instruction.
type builder struct {
	m       *Mapper
	ix      *ir.Instruction
	nodes   []*node
	scope   *safety.Scope
	samples samples
	token   bool
}

func (b *builder) note(mark ir.Mark, format string, args ...any) {
	b.ix.Notes = append(b.ix.Notes, ir.Note{Mark: mark, Text: fmt.Sprintf(format, args...)})
}

// todo records an open item that is also a comment in the code.
func (b *builder) todo(format string, args ...any) {
	text := fmt.Sprintf(format, args...)
	b.ix.Todos = append(b.ix.Todos, text)
	b.note(ir.Todo, "%s", text)
}

func (m *Mapper) instruction(src *idl.Instruction, ix *ir.Instruction, nodes []*node) {
	// v, i and readOnly are used inside generated blocks, t by the tests.
	b := &builder{m: m, ix: ix, nodes: nodes, scope: safety.NewScope(m.scope, "v", "i", "t", "result", "readOnly")}
	ix.Scope = b.scope
	for _, f := range src.Args {
		b.arg(f)
	}
	for _, n := range nodes { // callers first: they have no dependencies
		if n.src.Signer && n.typ == "" && !n.program {
			b.resolve(n)
		}
	}
	for _, n := range nodes {
		b.resolve(n)
	}
	b.lostRelations()
	for _, n := range nodes {
		b.token = b.token || strings.HasPrefix(n.src.Name, "token_program") || knownPrograms[n.src.Address] == "token"
	}
	if b.token {
		b.todo("this instruction uses the token program: move balances with a GRC20 token")
	}
	if src.Returns != nil {
		ix.Returns = m.types.convert(*src.Returns)
		if ix.Returns == nil {
			b.todo("return value of type %s is not supported in v0.1", safety.CleanLine(src.Returns.String()))
		} else {
			m.needConstructors(ix.Returns)
		}
	}
	b.callerNote()
	b.note(ir.Todo, "instruction logic: TODO(togo) in %s.gno", mainFile(m.prog.Package))
}

// callerNote warns when nothing in the IDL restricts who may call.
func (b *builder) callerNote() {
	if slices.ContainsFunc(b.ix.Accounts, func(a *ir.Account) bool { return a.Signs }) {
		return
	}
	if len(b.ix.Callers) == 0 {
		b.note(ir.Info, "no signer in the IDL: anyone may call this function")
		return
	}
	bound := map[string]bool{}
	for _, a := range b.ix.Accounts {
		for _, s := range a.Seeds {
			for _, u := range s.Uses {
				bound[u] = true
			}
		}
		for _, c := range a.Checks {
			bound[c.Other.Var] = true
		}
	}
	for _, c := range b.ix.Callers {
		if bound[c.Var] || c.Address != "" || c.Solana != "" {
			return
		}
	}
	b.note(ir.Info, "the IDL ties the signer to no account, so any address may call this function")
}

func mainFile(pkg string) string {
	switch pkg {
	case "errors", "events", "render", "queries":
		return pkg + "_program"
	}
	return pkg
}

// MainFile returns the base name of the file holding the instructions.
func MainFile(p *ir.Program) string { return mainFile(p.Package) }

func (m *Mapper) event(name string) {
	src := m.types.idl[name]
	e := &ir.Event{IDLName: name, Func: m.scope.Take("emit"+safety.Pascal(name), "Event")}
	names := safety.NewScope(m.scope, "s", "v", "i")
	if src.Type.Kind != "struct" || len(src.Generics) > 0 {
		m.prog.Warn("W004", "type \""+safety.CleanLine(name)+"\" not supported in v0.1; TODO added")
		m.prog.Notes = append(m.prog.Notes, ir.Note{Mark: ir.Todo, Text: "event " + safety.CleanLine(name) + ": its fields are not a plain struct"})
		m.prog.Events = append(m.prog.Events, e)
		return
	}
	for _, f := range src.Type.Fields {
		base := safety.Camel(f.Name)
		field := &ir.Field{IDLName: f.Name, Name: names.Take(base, "Value"), Docs: f.Docs, Type: m.types.convert(f.Type), IDLType: f.Type.String()}
		e.Fields = append(e.Fields, field)
		m.types.warnType(f.Type, field.Type, name+"."+f.Name)
	}
	m.prog.Events = append(m.prog.Events, e)
}

var numberRE = regexp.MustCompile(`^-?[0-9][0-9_]*$`)

func (m *Mapper) constant(src idl.Constant) {
	c := &ir.Constant{IDLName: src.Name, Docs: src.Docs, IDLType: src.Type.String(), Raw: src.Value}
	c.Name = m.scope.Take(safety.Pascal(src.Name), "Const")
	m.prog.Constants = append(m.prog.Constants, c)
	t := m.types.convert(src.Type)
	value := strings.TrimSpace(src.Value)
	if t != nil {
		switch t.Kind {
		case ir.Bool:
			if value == "true" || value == "false" {
				c.Type, c.Value = "bool", value
			}
		case ir.Int, ir.Uint:
			if numberRE.MatchString(value) && len(value) < 64 {
				n, ok := new(big.Int).SetString(strings.ReplaceAll(value, "_", ""), 10)
				fits := ok && (t.Kind == ir.Uint && n.Sign() >= 0 && n.BitLen() <= t.Bits ||
					t.Kind == ir.Int && (n.BitLen() < t.Bits || n.Sign() < 0 && new(big.Int).Add(n, big.NewInt(1)).BitLen() < t.Bits))
				if fits {
					c.Type, c.Value = t.Gno(), n.String()
				}
			}
		case ir.Float:
			if f, err := strconv.ParseFloat(strings.ReplaceAll(value, "_", ""), t.Bits); err == nil && f == f && f-f == 0 {
				c.Type, c.Value = t.Gno(), strconv.FormatFloat(f, 'g', -1, t.Bits)
			}
		case ir.String:
			if s, err := strconv.Unquote(value); err == nil && strings.HasPrefix(value, `"`) {
				c.Type, c.Value = "string", strconv.Quote(s)
			}
		case ir.Bytes, ir.Array:
			if b, ok := byteList(value); ok && (t.Kind == ir.Bytes || t.IsByteArray()) {
				c.Type, c.Value, c.Note = "string", strconv.Quote(fmt.Sprintf("%x", b)), "bytes, as hex"
				if len(b) > 0 && safety.Printable(b) {
					c.Value, c.Note = strconv.Quote(string(b)), "bytes, as text"
				}
			}
		}
	}
	if c.Value == "" {
		m.prog.Warn("W004", "type \""+safety.CleanLine(c.IDLType)+"\" not supported in v0.1; TODO added (constant "+safety.CleanLine(src.Name)+")")
		m.prog.Notes = append(m.prog.Notes, ir.Note{Mark: ir.Todo, Text: "constant " + safety.CleanLine(src.Name) + " of type " + safety.CleanLine(c.IDLType) + ": write it by hand"})
	}
}

// byteList parses the text of a Rust byte array such as [1, 2, 3].
func byteList(s string) ([]byte, bool) {
	inner, ok := strings.CutPrefix(s, "[")
	inner, ok2 := strings.CutSuffix(inner, "]")
	if !ok || !ok2 {
		return nil, false
	}
	var out []byte
	for _, item := range strings.Split(inner, ",") {
		item = strings.TrimSpace(item)
		if item == "" {
			continue
		}
		n, err := strconv.ParseUint(item, 10, 8)
		if err != nil {
			return nil, false
		}
		out = append(out, byte(n))
	}
	return out, true
}
