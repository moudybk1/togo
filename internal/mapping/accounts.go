package mapping

import (
	"fmt"
	"slices"
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/idl"
	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

// knownPrograms are addresses that never hold a program's own data.
var knownPrograms = map[string]string{
	"11111111111111111111111111111111":             "system",
	"TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA":  "token",
	"TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb":  "token",
	"ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL": "associated token",
	"metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s":  "token metadata",
	"MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr":  "memo",
	"BPFLoaderUpgradeab1e11111111111111111111111":  "loader",
	"ComputeBudget111111111111111111111111111111":  "compute budget",
}

// node is an account of an instruction during analysis.
type node struct {
	src   *idl.Account
	path  string // with group names
	scope *group
	typ   string // account type, or ""
	acc   *ir.Account

	program   bool // dropped: a program or sysvar
	ata       bool // associated token account
	relatedTo bool // some account declares a relation to it
	nested    bool // a seed reads one of its fields

	state int // 0 new, 1 resolving, 2 done
	ok    bool
}

// group is a scope of account names: an instruction or a named group in it.
type group struct {
	outer *group
	nodes map[string]*node
}

func (g *group) find(name string) *node {
	for ; g != nil; g = g.outer {
		if n := g.nodes[name]; n != nil {
			return n
		}
	}
	return nil
}

// collect flattens groups and classifies every account.
func (m *Mapper) collect(ix *idl.Instruction) []*node {
	var all []*node
	var walk func(accounts []idl.Account, prefix string, outer *group)
	walk = func(accounts []idl.Account, prefix string, outer *group) {
		g := &group{outer: outer, nodes: map[string]*node{}}
		for i := range accounts {
			a := &accounts[i]
			if a.Accounts != nil {
				continue
			}
			n := &node{src: a, path: prefix + a.Name, scope: g}
			g.nodes[a.Name] = n
			all = append(all, n)
		}
		for i := range accounts {
			if accounts[i].Accounts != nil {
				walk(accounts[i].Accounts, prefix+accounts[i].Name+"_", g)
			}
		}
	}
	walk(ix.Accounts, "", nil)

	hints := map[*node]string{}
	for _, n := range all {
		n.program = m.isProgram(n.src)
		for _, r := range n.src.Relations {
			if y := n.scope.find(r); y != nil {
				y.relatedTo = true
			}
		}
		if n.src.PDA == nil {
			continue
		}
		if p := n.src.PDA.Program; p != nil {
			n.ata = p.Kind == "const" && slices.Equal(p.Value, ataProgram)
		}
		for _, s := range n.src.PDA.Seeds {
			root, _, isField := strings.Cut(s.Path, ".")
			if s.Kind != "account" || !isField {
				continue
			}
			if y := n.scope.find(root); y != nil {
				y.nested = true
				if m.types.account[s.Account] {
					hints[y] = s.Account
				}
			}
		}
	}

	signers := 0
	for _, n := range all {
		if n.src.Signer && !n.program {
			signers++
		}
	}
	for _, n := range all {
		if n.program || n.ata {
			continue
		}
		if t, ok := m.opts.accountType(ix.Name, n.path); ok {
			n.typ = t
			continue
		}
		n.typ = hints[n]
		if n.typ == "" {
			n.typ = m.typeByName[strings.ToLower(safety.Pascal(n.src.Name))]
		}
		// A lone signer is the caller, whatever its name. With another signer
		// around to pay, a typed signer is a new account signing with its own key.
		if n.src.Signer && (signers < 2 || !n.src.Writable || n.src.PDA != nil) {
			n.typ = ""
		}
	}
	return all
}

// ataProgram is the associated token program id, as it appears in pda.program.
var ataProgram = []byte{140, 151, 37, 143, 78, 36, 137, 241, 187, 61, 16, 41, 20, 142, 13, 131, 11, 90, 19, 153, 218, 255, 16, 132, 4, 142, 123, 216, 219, 233, 248, 89}

func (m *Mapper) isProgram(a *idl.Account) bool {
	if a.Signer {
		return false
	}
	if a.Address != "" {
		_, known := knownPrograms[a.Address]
		if known || a.Address == m.doc.Address || strings.HasPrefix(a.Address, "Sysvar") {
			return true
		}
	}
	name := strings.ToLower(a.Name)
	switch name {
	case "program", "program_data", "event_authority", "rent", "clock", "instructions", "instructions_sysvar", "instruction_sysvar", "sysvar_instructions":
		return a.Writable == false
	}
	return strings.HasSuffix(name, "_program") && !a.Writable && a.PDA == nil
}

// inferInit decides which accounts are created by which instruction. An IDL
// does not record init, so the choice is reported and can be overridden.
func (m *Mapper) inferInit(all map[*idl.Instruction][]*node) map[*node]bool {
	type candidate struct {
		ix *idl.Instruction
		n  *node
	}
	perIx := map[*idl.Instruction]map[string]int{}
	byType := map[string][]candidate{}
	var order []string
	for i := range m.doc.Instructions {
		ix := &m.doc.Instructions[i]
		perIx[ix] = map[string]int{}
		system := false
		for _, n := range all[ix] {
			system = system || n.src.Address == "11111111111111111111111111111111" || n.src.Name == "system_program"
		}
		for _, n := range all[ix] {
			keyed := n.src.PDA != nil || n.src.Signer
			if !system || n.typ == "" || !n.src.Writable || !keyed || n.relatedTo || n.nested || len(n.src.Relations) > 0 {
				continue
			}
			if byType[n.typ] == nil {
				order = append(order, n.typ)
			}
			byType[n.typ] = append(byType[n.typ], candidate{ix, n})
			perIx[ix][n.typ]++
		}
	}
	init := map[*node]bool{}
	for _, typ := range order {
		cands := byType[typ]
		keep := func(pred func(candidate) bool) {
			var out []candidate
			for _, c := range cands {
				if pred(c) {
					out = append(out, c)
				}
			}
			if len(out) > 0 {
				cands = out
			}
		}
		// A type created by an instruction of its own is not created by another
		// one that merely updates it next to a new account.
		keep(func(c candidate) bool { return len(perIx[c.ix]) == 1 })
		keep(func(c candidate) bool { return c.n.src.Signer || creates(c.ix.Name) })
		if len(cands) > 1 && !slices.ContainsFunc(cands, func(c candidate) bool { return c.n.src.Signer || creates(c.ix.Name) }) {
			cands = nil // no evidence either way: treat as existing accounts
		}
		for _, c := range cands {
			init[c.n] = true
		}
	}
	for i := range m.doc.Instructions {
		ix := &m.doc.Instructions[i]
		for _, n := range all[ix] {
			if v, ok := m.opts.init(ix.Name, n.path); ok && n.typ != "" {
				init[n] = v && n.src.Writable
			}
		}
	}
	return init
}

// creates reports whether an instruction name starts with a creating verb.
func creates(name string) bool {
	first, _, _ := strings.Cut(strings.ToLower(name), "_")
	switch first {
	case "init", "initialize", "initialise", "create", "open", "register", "new", "make", "add", "start", "setup", "launch", "mint", "issue":
		return true
	}
	return false
}

// resolve builds the ir.Account of n after the ones it depends on, and reports
// whether a seed or a relation can refer to it.
func (b *builder) resolve(n *node) bool {
	if n.state == 2 {
		return n.ok
	}
	if n.state == 1 {
		return false // the account depends on itself
	}
	n.state = 1
	defer func() { n.state = 2 }()

	a := &ir.Account{IDLName: n.src.Name, Path: n.path, Writable: n.src.Writable, Optional: n.src.Optional}
	label := safety.CleanLine(n.path)
	base := safety.Camel(n.path)
	if p := b.otherProgram(n); p != "" {
		what := "PDA of another program, " + p + ": on Gno that data lives in the program's own realm, so import it instead"
		a.Todos = append(a.Todos, label+": "+what)
		b.note(ir.Todo, "%s: %s", label, what)
	}
	switch {
	case n.program:
		b.m.prog.Warn("W005", fmt.Sprintf("program account %q dropped", label))
		b.note(ir.Info, "%s: dropped (%s)", label, dropReason(n.src))
		n.ok = true
		return true

	case n.ata:
		b.note(ir.Todo, "%s: associated token account dropped; hold the balance in a GRC20 token instead", label)
		b.token = true
		return false

	case n.src.Signer && n.typ == "":
		a.Kind = ir.Caller
		a.Var = b.scope.Take(base, "Account")
		a.Optional = false
		if len(b.ix.Callers) > 0 {
			b.m.prog.Warn("W003", fmt.Sprintf("account %q: second signer not supported; TODO added", label))
			a.Todos = append(a.Todos, "second signer: a Gno transaction has one caller, so it must be the same address as "+b.ix.Callers[0].Var)
			b.note(ir.Todo, "%s: second signer; a Gno transaction has one caller, so this is the caller too", label)
		} else {
			b.note(ir.Done, "%s: signer, checked with cur.Previous()", label)
		}
		if n.src.Optional {
			what := "optional signer: on Solana it may be absent, here it is always the caller, so its presence proves nothing"
			a.Todos = append(a.Todos, what)
			b.note(ir.Todo, "%s: %s", label, what)
		}
		if n.src.PDA != nil {
			what := "SECURITY: on Solana only the program that owns this PDA can sign for it, here any address may call; require the address of the realm that may"
			a.Todos = append(a.Todos, what)
			b.note(ir.Todo, "%s: %s", label, what)
		}
		if n.src.Address != "" {
			b.fixAddress(a, n)
		}
		b.ix.Callers = append(b.ix.Callers, a)
		n.acc, n.ok = a, true
		return true

	case n.typ != "":
		return b.stored(n, a, label, base)

	case n.src.PDA != nil:
		seeds, problem := b.seeds(n)
		if problem != "" {
			b.note(ir.Todo, "%s: PDA without a known account type, and %s", label, problem)
			b.suggestType(n, label)
			return false
		}
		a.Kind, a.Seeds = ir.Derived, seeds
		a.KeyVar = b.scope.Take(base+"Key", "Account")
		if hint := b.suggestType(n, label); hint != "" {
			a.Todos = append(a.Todos, label+": "+hint)
		} else {
			b.note(ir.Info, "%s: PDA without a known account type; only its key is kept (a realm signs as itself, it needs no PDA for that)", label)
		}

	case n.src.Address != "":
		a.Kind = ir.Fixed
		a.Var = b.scope.Take(base, "Account")
		b.fixAddress(a, n)

	default:
		a.Kind = ir.Plain
		a.Param = b.param(base, "string", b.samples.address()+".String()")
		a.Var = b.scope.Take(a.Param+"Address", "Account")
		if a.Related = len(n.src.Relations) > 0; a.Related {
			b.note(ir.Info, "%s: address parameter, verified by has_one where listed", label)
		} else {
			b.note(ir.Info, "%s: address parameter that nothing verifies", label)
		}
		if hint := b.suggestType(n, label); hint != "" {
			a.Todos = append(a.Todos, label+": "+hint)
		}
	}
	b.ix.Accounts = append(b.ix.Accounts, a)
	n.acc, n.ok = a, true
	return true
}

// otherProgram names the program that owns the PDA n, or returns "" when it is
// the one being converted or n is no PDA of interest.
func (b *builder) otherProgram(n *node) string {
	if n.program || n.ata || n.src.PDA == nil || n.src.PDA.Program == nil || n.src.Signer && n.typ == "" {
		return ""
	}
	p := n.src.PDA.Program
	address := ""
	if p.Kind == "const" {
		address = safety.Base58(p.Value)
	} else if y := n.scope.find(p.Path); p.Kind == "account" && y != nil {
		address = y.src.Address
	}
	switch {
	case address == b.m.doc.Address && address != "":
		return ""
	case address == "":
		return safety.CleanLine(p.Path)
	case knownPrograms[address] != "":
		return knownPrograms[address] + " (" + address + ")"
	}
	return safety.CleanLine(address)
}

func dropReason(a *idl.Account) string {
	switch {
	case a.Address == "11111111111111111111111111111111" || a.Name == "system_program":
		return "no Gno equivalent; the storage deposit is automatic"
	case strings.HasPrefix(a.Address, "Sysvar") || a.Name == "rent" || a.Name == "clock":
		return "sysvar; use runtime.ChainHeight or time.Now"
	}
	return "programs are imported on Gno, not passed as accounts"
}

func (b *builder) fixAddress(a *ir.Account, n *node) {
	label := safety.CleanLine(n.path)
	if safety.ValidAddress(n.src.Address) {
		a.Address = n.src.Address
		b.note(ir.Done, "%s: fixed address %s", label, a.Address)
		return
	}
	a.Solana = safety.CleanLine(n.src.Address)
	what := "fixed Solana address " + a.Solana + " has no Gno equivalent; set the g1 address"
	if a.Kind == ir.Caller {
		what += ", until then every call is refused"
	}
	a.Todos = append(a.Todos, what)
	b.note(ir.Todo, "%s: %s", label, what)
}

func (b *builder) stored(n *node, a *ir.Account, label, base string) bool {
	a.Kind, a.Store = ir.Stored, b.m.stores[n.typ]
	a.Init = b.m.init[n]

	// Resolve has_one targets first: their addresses are then known when this
	// account is loaded and checked.
	var related []*node
	for _, x := range b.nodes {
		if x != n && slices.ContainsFunc(x.src.Relations, func(r string) bool { return x.scope.find(r) == n }) {
			related = append(related, x)
			if !b.dependsOn(x, n, map[*node]bool{}) {
				b.resolve(x)
			}
		}
	}

	byKey := true
	switch {
	case n.src.PDA == nil && n.src.Address != "":
		a.Seeds = []ir.Expr{{Code: strconv.Quote(safety.CleanLine(n.src.Address))}}
		byKey = false
		b.note(ir.Info, "%s: fixed Solana address %s, used as its store key", label, safety.CleanLine(n.src.Address))
	case n.src.PDA != nil:
		seeds, problem := b.seeds(n)
		if problem == "" {
			a.Seeds, byKey = seeds, false
			b.note(ir.Done, "%s: PDA seeds %s -> togokit.Seeds", label, describeSeeds(n.src.PDA.Seeds))
		} else {
			a.Todos = append(a.Todos, "PDA seeds not converted: "+problem)
			b.note(ir.Todo, "%s: PDA seeds %s not converted (%s); the caller passes the key", label, describeSeeds(n.src.PDA.Seeds), problem)
		}
	default:
		b.note(ir.Info, "%s: no PDA; the caller passes the key of a %s", label, a.Store.Type.Name)
	}
	if n.src.PDA != nil && n.src.Address != "" {
		what := "the IDL also fixes its Solana address, " + safety.CleanLine(n.src.Address) + "; that is not checked"
		a.Todos = append(a.Todos, label+": "+what)
		b.note(ir.Todo, "%s: %s", label, what)
	}
	// A new account signs with a throwaway key, so only existing ones matter.
	if n.src.Signer && !a.Init {
		what := "SECURITY: this account signs on Solana and nothing here checks that; require the caller to be who may use it"
		if a.Signs = byKey; a.Signs {
			what = "this account signs on Solana; a Gno transaction has one caller, so only an entry stored under the caller's address is accepted. To allow more, check a field of the entry instead"
		}
		a.Todos = append(a.Todos, label+": "+what)
		b.note(ir.Todo, "%s: %s", label, what)
	}
	if a.Optional {
		a.KeyVar = b.param(base+"Key", "string", `""`)
	} else if a.Signs {
		a.KeyVar = b.param(base+"Key", "string", b.callerSample())
	} else if byKey {
		a.KeyVar = b.param(base+"Key", "string", b.samples.scalar(&ir.Type{Kind: ir.String}))
	} else {
		a.KeyVar = b.scope.Take(base+"Key", "Account")
	}
	if a.Optional {
		b.note(ir.Info, "%s: optional; an empty %s means it is absent", label, a.KeyVar)
	}
	a.Var = b.scope.Take(base, "Account")

	switch {
	case a.Init:
		b.note(ir.Done, "%s: init -> MustNotExist (inferred: an IDL does not record init)", label)
	case a.Writable:
		b.note(ir.Done, "%s: mut -> MustGet, stored back", label)
	default:
		b.note(ir.Done, "%s: read-only -> MustGet, used as a copy", label)
	}
	if safety.Pascal(n.src.Name) != n.typ {
		b.note(ir.Info, "%s: account type %s", label, safety.CleanLine(n.typ))
	}

	b.ix.Accounts = append(b.ix.Accounts, a)
	n.acc, n.ok, n.state = a, true, 2
	for _, x := range related {
		late := x.state == 0
		b.resolve(x)
		other := safety.CleanLine(x.src.Name)
		field := a.Store.Type.Field(x.src.Name)
		switch {
		case a.Init:
			b.note(ir.Info, "%s: has_one = %s needs no check on a new account; store that address in it", label, other)
		case !x.ok || x.acc == nil:
			a.Todos = append(a.Todos, fmt.Sprintf("has_one = %s not checked: that account was not converted", other))
			b.note(ir.Todo, "%s: has_one = %s not checked, because %s was not converted", label, other, other)
		case field == nil || field.Type == nil || field.Type.Kind != ir.Address:
			a.Todos = append(a.Todos, fmt.Sprintf("has_one = %s not checked: no pubkey field of that name", other))
			b.note(ir.Todo, "%s: has_one = %s not checked, because %s has no pubkey field %s", label, other, a.Store.Type.Name, other)
		default:
			check := ir.Check{Owner: a, Field: field, Other: x.acc}
			if late {
				b.ix.Checks = append(b.ix.Checks, check)
			} else {
				a.Checks = append(a.Checks, check)
			}
			b.note(ir.Done, "%s: has_one = %s -> togokit.RequireEq", label, other)
			if k := x.acc.Kind; k == ir.Stored || k == ir.Derived {
				b.note(ir.Info, "%s.%s holds the store key of %s, which stands in for its Solana address", label, field.Name, other)
			}
		}
	}
	return true
}

// callerSample returns the address the generated test calls from, as a string.
func (b *builder) callerSample() string {
	sample := "string(caller)"
	for _, c := range b.ix.Callers {
		if c.Address != "" {
			sample = strconv.Quote(c.Address)
		}
	}
	return sample
}

// lostRelations reports has_one constraints on accounts without known data:
// there is no field to compare, so the check cannot be generated.
func (b *builder) lostRelations() {
	for _, x := range b.nodes {
		for _, r := range x.src.Relations {
			if y := x.scope.find(r); y == nil || y.acc == nil || y.acc.Kind != ir.Stored {
				other, owner := safety.CleanLine(x.src.Name), r
				if y != nil {
					owner = y.path
				}
				owner = safety.CleanLine(owner)
				b.todo("SECURITY: has_one = %s on %s is not checked, because the account type of %s is unknown; set it under [accounts] in togo.toml", other, owner, owner)
			}
		}
	}
}

// dependsOn reports whether the key of x is built, directly or not, from n.
func (b *builder) dependsOn(x, n *node, seen map[*node]bool) bool {
	if x.src.PDA == nil || seen[x] {
		return false
	}
	seen[x] = true
	for _, s := range x.src.PDA.Seeds {
		if s.Kind != "account" {
			continue
		}
		root, _, _ := strings.Cut(s.Path, ".")
		if y := x.scope.find(root); y == n || y != nil && b.dependsOn(y, n, seen) {
			return true
		}
	}
	return false
}

// suggestType points at an account type whose name ends like the account's, and
// returns the hint, or "".
func (b *builder) suggestType(n *node, label string) string {
	name := strings.ToLower(safety.Pascal(n.src.Name))
	var found []string
	for _, s := range b.m.prog.Stores {
		if len(name) > 3 && strings.HasSuffix(strings.ToLower(safety.Pascal(s.Type.IDLName)), name) {
			found = append(found, s.Type.IDLName)
		}
	}
	if _, set := b.m.opts.accountType(b.ix.IDLName, n.path); set || len(found) != 1 {
		return ""
	}
	typ := safety.CleanLine(found[0])
	hint := fmt.Sprintf("looks like a %s, but the IDL does not say so; add %s = %q under [accounts] in togo.toml and generate again", typ, strconv.Quote(label), typ)
	b.note(ir.Todo, "%s: %s", label, hint)
	return hint
}

// seeds converts the PDA seeds of n, or explains why it cannot.
func (b *builder) seeds(n *node) (out []ir.Expr, problem string) {
	for _, s := range n.src.PDA.Seeds {
		root, rest, isField := strings.Cut(s.Path, ".")
		switch s.Kind {
		case "const":
			lit := strconv.Quote(string(s.Value))
			if !safety.Printable(s.Value) {
				lit = strconv.Quote(fmt.Sprintf("%x", []byte(s.Value)))
			}
			out = append(out, ir.Expr{Code: lit})

		case "arg":
			var arg *ir.Arg
			for _, a := range b.ix.Args {
				if a.IDLName == root {
					arg = a
				}
			}
			if arg == nil || arg.Type == nil {
				return nil, "argument " + safety.CleanLine(root) + " is not supported"
			}
			e, ok := fieldExpr(arg.Expr, arg.Type, rest)
			if !ok {
				return nil, "seed " + safety.CleanLine(s.Path) + " cannot be read from the arguments"
			}
			out = append(out, e)

		case "account":
			y := n.scope.find(root)
			if y == n {
				return nil, "seed " + safety.CleanLine(s.Path) + " is stored in the account itself"
			}
			if !b.resolve(y) {
				return nil, "seed " + safety.CleanLine(s.Path) + " refers to an account that was not converted"
			}
			switch {
			case y.program && !isField:
				out = append(out, ir.Expr{Code: strconv.Quote(safety.CleanLine(y.src.Name))})
			case y.acc == nil || y.acc.Optional || y.acc.Solana != "":
				return nil, "seed " + safety.CleanLine(s.Path) + " refers to an account that may be absent or unknown"
			case !isField && (y.acc.Kind == ir.Stored || y.acc.Kind == ir.Derived):
				out = append(out, y.acc.ID())
			case !isField:
				out = append(out, ir.Expr{Code: y.acc.Var, Uses: []string{y.acc.Var}})
			case y.acc.Kind != ir.Stored || y.acc.Init:
				return nil, "seed " + safety.CleanLine(s.Path) + " reads a field of an account without known data"
			default:
				e, ok := fieldExpr(y.acc.Var, &ir.Type{Kind: ir.Defined, Def: y.acc.Store.Type}, rest)
				if !ok {
					return nil, "seed " + safety.CleanLine(s.Path) + " reads a field that is not supported"
				}
				out = append(out, e)
			}
		}
	}
	return out, ""
}

// fieldExpr follows a dotted path from a value and returns it as a seed.
func fieldExpr(expr string, t *ir.Type, path string) (ir.Expr, bool) {
	use := []string{expr}
	for path != "" {
		var name string
		name, path, _ = strings.Cut(path, ".")
		if t.Kind != ir.Defined || t.Def.Enum {
			return ir.Expr{}, false
		}
		f := t.Def.Field(name)
		if f == nil || f.Type == nil {
			return ir.Expr{}, false
		}
		expr, t = expr+"."+f.Name, f.Type
	}
	switch {
	case t.Kind <= ir.Address && t.Kind != ir.Float:
	case t.IsEnum():
		expr = "uint8(" + expr + ")"
	case t.IsByteArray():
		expr += "[:]"
	default:
		return ir.Expr{}, false
	}
	return ir.Expr{Code: expr, Uses: use}, true
}

func describeSeeds(seeds []idl.Seed) string {
	var parts []string
	for _, s := range seeds {
		switch {
		case s.Kind != "const":
			parts = append(parts, safety.CleanLine(s.Path))
		case safety.Printable(s.Value):
			parts = append(parts, strconv.Quote(string(s.Value)))
		default:
			parts = append(parts, fmt.Sprintf("0x%x", []byte(s.Value)))
		}
	}
	return "[" + strings.Join(parts, ", ") + "]"
}
