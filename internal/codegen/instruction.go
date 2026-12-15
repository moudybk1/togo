package codegen

import (
	"fmt"
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

// body prints the statements of an instruction, or of its test, and tracks
// which local variables nothing reads.
type body struct {
	*file
	locals []string
	used   map[string]bool
}

func (b *body) declare(name string) { b.locals = append(b.locals, name) }

func (b *body) use(names ...string) {
	for _, n := range names {
		// Uses may hold an expression on a local, such as Side(side).
		for _, id := range strings.FieldsFunc(n, func(r rune) bool { return !isIdent(r) }) {
			b.used[id] = true
		}
	}
}

func isIdent(r rune) bool {
	return r == '_' || r >= '0' && r <= '9' || r >= 'a' && r <= 'z' || r >= 'A' && r <= 'Z'
}

// blanks assigns unread locals to _, because Gno refuses unused variables.
func (b *body) blanks() {
	for _, n := range b.locals {
		if !b.used[n] {
			b.p("_ = %s", n)
		}
	}
}

func (b *body) todos(texts []string) {
	for _, t := range texts {
		b.p("// TODO(togo): %s", t)
	}
}

func (b *body) steps(ix *ir.Instruction) {
	for _, a := range ix.Args {
		for _, s := range a.Steps {
			b.declare(s.Local)
			b.use(s.Uses...)
			b.p("%s", s.Code)
		}
	}
}

func seedsCall(a *ir.Account) (code string, uses []string) {
	var parts []string
	for _, s := range a.Seeds {
		parts = append(parts, s.Code)
		uses = append(uses, s.Uses...)
	}
	return "togokit.Seeds(" + strings.Join(parts, ", ") + ")", uses
}

func (b *body) check(c ir.Check) {
	id := c.Other.ID()
	b.use(c.Owner.Var)
	b.use(id.Uses...)
	line := fmt.Sprintf("togokit.RequireEq(string(%s.%s), %s, %s)", c.Owner.Var, c.Field.Name, id.Code,
		strconv.Quote("has_one: "+safety.CleanLine(c.Other.IDLName)))
	if c.Owner.Optional {
		line = "if " + c.Owner.Var + " != nil {\n" + line + "\n}"
	}
	b.p("%s", line)
}

func (g *generator) instruction(f *file, ix *ir.Instruction) {
	b := &body{file: f, used: map[string]bool{}}
	var params []string
	for _, p := range ix.Params {
		params = append(params, ", "+p.Name+" "+p.Type)
	}
	name := strconv.Quote(safety.CleanLine(ix.IDLName))
	b.p("// %s is the Anchor instruction %s.", ix.Name, name)
	if len(ix.Docs) > 0 {
		b.p("//")
		b.docs(ix.Docs)
	}
	if ix.MsgRun {
		b.p("//\n// Some parameters cannot be typed into gnoweb: call it with gnokey maketx run.")
	}
	result := ""
	if ix.Returns != nil {
		result = " (result " + ix.Returns.Gno() + ")"
	}
	b.p("func %s(cur realm%s)%s {", ix.Name, strings.Join(params, ""), result)
	b.p("// togo: instruction %s, line %d of the IDL", name, ix.Line)

	for i, a := range ix.Callers {
		b.todos(a.Todos)
		b.declare(a.Var)
		if i == 0 {
			b.p("%s := togokit.Caller(0, cur)", a.Var)
		} else {
			b.use(ix.Callers[0].Var)
			b.p("%s := %s", a.Var, ix.Callers[0].Var)
		}
		if a.Address != "" || a.Solana != "" {
			b.p("togokit.RequireSigner(0, cur, address(%s), %s)", strconv.Quote(a.Address), strconv.Quote(safety.CleanLine(a.Path)))
		}
	}
	b.steps(ix)
	if len(ix.Accounts) > 0 {
		b.p("")
	}
	for _, a := range ix.Accounts {
		b.load(a)
	}
	for _, c := range ix.Checks {
		b.check(c)
	}

	b.p("")
	b.todos(ix.Todos)
	b.p("// TODO(togo): logic from %s", safety.CleanLine(ix.IDLName))
	for _, a := range ix.Accounts {
		if a.Kind == ir.Stored && a.Writable {
			b.use(a.KeyVar, a.Var)
		}
	}
	b.blanks()

	first := true
	for _, a := range ix.Accounts {
		if a.Kind != ir.Stored || !a.Writable {
			continue
		}
		if first {
			b.p("")
			first = false
		}
		var when []string
		if a.Optional {
			when = append(when, a.Var+" != nil")
		}
		note := ""
		if !a.Init {
			when = append(when, fmt.Sprintf("%s.Has(%s)", a.Store.Var, a.KeyVar))
			note = " // unless the logic closed it with Remove"
		}
		set := fmt.Sprintf("%s.Set(%s, %s)", a.Store.Var, a.KeyVar, a.Var)
		if len(when) > 0 {
			set = "if " + strings.Join(when, " && ") + " {" + note + "\n" + set + "\n}"
		}
		b.p("%s", set)
	}
	if ix.Returns != nil {
		b.p("return result")
	}
	b.p("}\n")
}

// signs checks that an account which signs on Solana is the caller's own.
func (b *body) signs(a *ir.Account) {
	if a.Signs {
		b.p("togokit.RequireSigner(0, cur, address(%s), %s)", a.KeyVar, strconv.Quote(safety.CleanLine(a.Path)))
	}
}

// load prints how an account is found, checked and bound to its variable.
func (b *body) load(a *ir.Account) {
	b.todos(a.Todos)
	switch a.Kind {
	case ir.Fixed:
		b.declare(a.Var)
		b.p("%s := address(%s)", a.Var, strconv.Quote(a.Address))
		return
	case ir.Plain:
		b.declare(a.Var)
		if a.Optional {
			b.p("var %s address // empty when %s is empty\nif %s != \"\" {\n%s = togokit.ParseAddress(%s, %s)\n}",
				a.Var, a.Param, a.Param, a.Var, a.Param, strconv.Quote(a.Param))
			return
		}
		note := " // not verified: anyone can type any address"
		if a.Related {
			note = ""
		}
		b.p("%s := togokit.ParseAddress(%s, %s)%s", a.Var, a.Param, strconv.Quote(a.Param), note)
		return
	case ir.Derived:
		call, uses := seedsCall(a)
		b.declare(a.KeyVar)
		b.use(uses...)
		b.p("%s := %s", a.KeyVar, call)
		return
	}

	store, typ := a.Store.Var, a.Store.Type.Name
	b.declare(a.Var)
	b.use(a.KeyVar)
	if a.Optional {
		b.p("var %s *%s // nil when %s is empty\nif %s != \"\" {", a.Var, typ, a.KeyVar, a.KeyVar)
		if a.Seeds != nil {
			call, uses := seedsCall(a)
			b.use(uses...)
			b.p("togokit.RequireEq(%s, %s, %s)", a.KeyVar, call, strconv.Quote("seeds: "+safety.CleanLine(a.Path)))
		}
		b.signs(a)
		switch {
		case a.Init:
			b.p("%s.MustNotExist(%s) // init\n%s = &%s{}", store, a.KeyVar, a.Var, typ)
		case a.Writable:
			b.p("%s = %s.MustGet(%s).(*%s)", a.Var, store, a.KeyVar, typ)
		default:
			b.p("readOnly := *%s.MustGet(%s).(*%s) // a copy\n%s = &readOnly", store, a.KeyVar, typ, a.Var)
		}
		b.p("}")
	} else {
		if a.Seeds != nil {
			call, uses := seedsCall(a)
			b.use(uses...)
			b.p("%s := %s", a.KeyVar, call)
		}
		b.signs(a)
		switch {
		case a.Init:
			b.p("%s.MustNotExist(%s) // init\n%s := &%s{}", store, a.KeyVar, a.Var, typ)
		case a.Writable:
			b.p("%s := %s.MustGet(%s).(*%s)", a.Var, store, a.KeyVar, typ)
		default:
			b.p("%s := *%s.MustGet(%s).(*%s) // read-only: a copy", a.Var, store, a.KeyVar, typ)
		}
	}
	for _, c := range a.Checks {
		b.check(c)
	}
}
