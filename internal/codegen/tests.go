package codegen

import (
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

func (g *generator) tests(f *file) {
	p := g.p
	if len(p.Instructions) > 0 {
		f.p("var (\ncaller = testutils.TestAddress(\"caller\")\nstranger = testutils.TestAddress(\"stranger\")\n)\n")
	}
	if len(p.Stores) > 0 {
		f.p("func resetStores() {")
		for _, s := range p.Stores {
			f.p("%s = togokit.NewStore()", s.Var)
		}
		f.p("}\n")
	}
	for _, ix := range p.Instructions {
		g.test(f, ix)
	}
	if g.opts.NoRender {
		if len(p.Instructions) == 0 {
			f.p("func TestRender(t *testing.T) {}")
		}
		return
	}
	f.p("func TestRender(t *testing.T) {")
	if len(p.Stores) > 0 {
		f.p("resetStores()")
	}
	f.p("uassert.True(t, strings.HasPrefix(Render(\"\"), %s))", strconv.Quote("# "+safety.MarkdownText(p.Title)+"\n"))
	f.p("uassert.True(t, strings.HasPrefix(Render(\"about\"), \"# About\"))")
	f.p("uassert.True(t, strings.HasPrefix(Render(\"no/such/page\"), \"# Not found\"))")
	if len(p.Stores) > 0 {
		f.p("const key = \"a/b?c&d$e|f\" // keys may hold any character")
	}
	for _, s := range p.Stores {
		f.p("\n%s.Set(key, &%s{})", s.Var, s.Type.Name)
		f.p("uassert.True(t, strings.Contains(Render(%s), \"a%%2Fb%%253Fc%%26d%%24e%%7Cf\"))", strconv.Quote(s.Var))
		f.p("uassert.True(t, strings.Contains(Render(%s), \"| Field | Value |\"))", strconv.Quote(s.Var+"/a/b%3Fc&d$e|f"))
		f.p("uassert.True(t, strings.HasPrefix(%s(key), \"{\"))", s.Getter)
		f.p("uassert.Equal(t, \"null\", %s(\"missing\"))", s.Getter)
	}
	f.p("}")
}

// test prints a test that prepares the accounts an instruction expects, then
// checks that it accepts the right caller, refuses another one, and cannot
// create the same account twice.
func (g *generator) test(f *file, ix *ir.Instruction) {
	b := &body{file: f, used: map[string]bool{}}
	b.p("func %s(cur realm, t *testing.T) {", ix.Test)
	if len(g.p.Stores) > 0 {
		b.p("resetStores()")
	}
	signer, refused := "caller", false
	for _, a := range ix.Callers {
		refused = refused || a.Solana != ""
		if a.Address != "" {
			signer = "address(" + strconv.Quote(a.Address) + ")"
		}
	}
	for _, p := range ix.Params {
		b.p("%s := %s", p.Name, p.Sample)
	}
	call := ix.Name + "(cross(cur)"
	for _, p := range ix.Params {
		call += ", " + p.Name
	}
	call += ")"

	if refused {
		b.p("\n// Refused for everyone until the g1 address of the signer is set.")
		b.p("testing.SetRealm(testing.NewUserRealm(%s))", signer)
		b.p("uassert.AbortsContains(t, cur, \"Unauthorized (100)\", func() { %s })\n}\n", call)
		return
	}

	for _, a := range ix.Callers {
		b.declare(a.Var)
		b.p("%s := %s", a.Var, signer)
	}
	b.steps(ix)
	if len(ix.Accounts) > 0 {
		b.p("\n// The accounts the instruction expects to find.")
	}
	var created []*ir.Account
	for _, a := range ix.Accounts {
		g.setup(b, a)
		if a.Kind == ir.Stored && a.Init && !a.Optional {
			created = append(created, a)
		}
	}
	for _, c := range ix.Checks {
		b.relate(c)
	}
	var want []*ir.Account
	for _, a := range ix.Accounts {
		if a.Kind == ir.Stored && !a.Optional && (a.Init || a.Writable) {
			want = append(want, a)
			b.use(a.KeyVar)
		}
	}
	b.blanks()

	if expect := strangerFails(ix); expect != "" {
		b.p("\n// Another address is refused.")
		b.p("testing.SetRealm(testing.NewUserRealm(stranger))")
		b.p("uassert.AbortsContains(t, cur, %s, func() { %s })", strconv.Quote(expect), call)
	}
	b.p("\ntesting.SetRealm(testing.NewUserRealm(%s))", signer)
	b.p("%s", call)
	for _, a := range want {
		b.p("uassert.True(t, %s.Has(%s))", a.Store.Var, a.KeyVar)
	}
	if len(created) > 0 {
		b.p("\n// The same account cannot be created twice.")
		b.p("uassert.AbortsContains(t, cur, \"AccountExists (101)\", func() { %s })", call)
	}
	b.p("}\n")
}

// setup prints the state an account needs before the call.
func (g *generator) setup(b *body, a *ir.Account) {
	switch a.Kind {
	case ir.Fixed:
		b.declare(a.Var)
		b.p("%s := address(%s)", a.Var, strconv.Quote(a.Address))
	case ir.Plain:
		b.declare(a.Var)
		b.p("%s := address(%s)", a.Var, a.Param)
	case ir.Derived:
		call, uses := seedsCall(a)
		b.declare(a.KeyVar)
		b.use(uses...)
		b.p("%s := %s", a.KeyVar, call)
	case ir.Stored:
		if a.Optional {
			return // left out of the call
		}
		if a.Seeds != nil {
			call, uses := seedsCall(a)
			b.declare(a.KeyVar)
			b.use(uses...)
			b.p("%s := %s", a.KeyVar, call)
		}
		if a.Init {
			return
		}
		b.use(a.KeyVar, a.Var)
		b.p("%s := &%s{}\n%s.Set(%s, %s)", a.Var, a.Store.Type.Name, a.Store.Var, a.KeyVar, a.Var)
		for _, c := range a.Checks {
			b.relate(c)
		}
	}
}

// relate makes a has_one constraint hold.
func (b *body) relate(c ir.Check) {
	if c.Owner.Optional || c.Owner.Init || c.Other.Kind == ir.Stored && c.Other.Optional {
		return
	}
	value := c.Other.Var
	if c.Other.Kind == ir.Stored || c.Other.Kind == ir.Derived {
		value = "address(" + c.Other.KeyVar + ")"
	}
	b.use(c.Owner.Var, value)
	b.p("%s.%s = %s", c.Owner.Var, c.Field.Name, value)
}

// strangerFails returns the error another caller must get, or "" when the IDL
// lets anyone call. It follows the order of the generated checks.
func strangerFails(ix *ir.Instruction) string {
	fromCaller := map[string]bool{}
	for _, a := range ix.Callers {
		if a.Address != "" {
			return "Unauthorized (100)"
		}
		fromCaller[a.Var] = true
	}
	fails := func(checks []ir.Check) bool {
		for _, c := range checks {
			id := c.Other.ID()
			if !c.Owner.Optional && !c.Owner.Init && fromCaller[id.Uses[0]] {
				return true
			}
		}
		return false
	}
	for _, a := range ix.Accounts {
		for _, s := range a.Seeds {
			for _, u := range s.Uses {
				if fromCaller[strings.SplitN(u, ".", 2)[0]] {
					fromCaller[a.KeyVar] = true
				}
			}
		}
		if a.Kind != ir.Stored || a.Optional {
			continue
		}
		if a.Signs {
			return "Unauthorized (100)"
		}
		if fromCaller[a.KeyVar] && !a.Init {
			return "AccountNotFound (102)"
		}
		if fails(a.Checks) {
			return "Unauthorized (100)"
		}
	}
	if fails(ix.Checks) {
		return "Unauthorized (100)"
	}
	return ""
}
