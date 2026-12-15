package idl

import "strings"

func (d *IDL) validate() error {
	if len(d.Instructions) > MaxInstructions {
		return fail("E011", "more than %d instructions", MaxInstructions)
	}
	types := map[string]*TypeDef{}
	for i := range d.Types {
		t := &d.Types[i]
		if t.Name == "" {
			return fail("E012", "a type has no name")
		}
		if types[t.Name] != nil {
			return fail("E006", "duplicate name %q", t.Name)
		}
		types[t.Name] = t
	}
	v := &validator{types: types, depth: map[string]int{}}

	for i := range d.Types {
		t := &d.Types[i]
		switch t.Type.Kind {
		case "struct":
			if err := v.fields(t.Name, t.Type.Fields); err != nil {
				return err
			}
		case "enum":
			seen := names{}
			for _, variant := range t.Type.Variants {
				if err := seen.add(variant.Name); err != nil {
					return err
				}
				if err := v.fields(t.Name+"."+variant.Name, variant.Fields); err != nil {
					return err
				}
			}
		case "type":
			if t.Type.Alias == nil {
				return fail("E012", "type %q has no alias", t.Name)
			}
			if err := v.check(*t.Type.Alias, t.Name); err != nil {
				return err
			}
		default:
			return fail("E012", "type %q has unknown kind %q", t.Name, t.Type.Kind)
		}
	}
	for i := range d.Types {
		if _, err := v.defDepth(d.Types[i].Name, map[string]bool{}); err != nil {
			return err
		}
	}

	seen := names{}
	for i := range d.Instructions {
		ix := &d.Instructions[i]
		if err := seen.add(ix.Name); err != nil {
			return err
		}
		if err := v.fields(ix.Name, ix.Args); err != nil {
			return err
		}
		if ix.Returns != nil {
			if err := v.check(*ix.Returns, ix.Name+".returns"); err != nil {
				return err
			}
		}
		args := map[string]bool{}
		for _, a := range ix.Args {
			args[a.Name] = true
		}
		if err := checkAccounts(ix.Accounts, args, nil); err != nil {
			return err
		}
	}

	for _, list := range []struct {
		section string
		entries []Named
	}{{"accounts", d.Accounts}, {"events", d.Events}} {
		seen := names{}
		for _, e := range list.entries {
			if err := seen.add(e.Name); err != nil {
				return err
			}
			if types[e.Name] == nil {
				return fail("E004", "type %q referenced by %q is not defined", e.Name, list.section+"."+e.Name)
			}
		}
	}
	seen = names{}
	for _, e := range d.Errors {
		if err := seen.add(e.Name); err != nil {
			return err
		}
	}
	seen = names{}
	for _, c := range d.Constants {
		if err := seen.add(c.Name); err != nil {
			return err
		}
		if err := v.check(c.Type, c.Name); err != nil {
			return err
		}
	}
	return nil
}

type names map[string]bool

func (n names) add(name string) error {
	if name == "" {
		return fail("E012", "an entry has no name")
	}
	if n[name] {
		return fail("E006", "duplicate name %q", name)
	}
	n[name] = true
	return nil
}

type validator struct {
	types map[string]*TypeDef
	depth map[string]int // levels of each checked type definition
}

func (v *validator) fields(owner string, fields []Field) error {
	seen := names{}
	for _, f := range fields {
		if err := seen.add(f.Name); err != nil {
			return err
		}
		if err := v.check(f.Type, owner+"."+f.Name); err != nil {
			return err
		}
	}
	return nil
}

// check verifies that t is well formed and refers only to defined types.
func (v *validator) check(t Type, owner string) error {
	for level := 1; ; level++ {
		if level > MaxTypeDepth {
			return fail("E003", "type nesting deeper than %d levels", MaxTypeDepth)
		}
		switch {
		case t.Option != nil:
			t = *t.Option
		case t.Vec != nil:
			t = *t.Vec
		case t.Array != nil:
			t = *t.Array
		case t.Defined != "":
			if v.types[t.Defined] == nil {
				return fail("E004", "type %q referenced by %q is not defined", t.Defined, owner)
			}
			return nil
		case t.Prim == "" && t.Generic == "" && t.Unknown == "":
			return fail("E012", "%q has an empty type", owner)
		default:
			return nil
		}
	}
}

// defDepth returns how many levels of types are embedded by value in the named
// type. A type that contains itself by value has no finite depth.
func (v *validator) defDepth(name string, visiting map[string]bool) (int, error) {
	if d, ok := v.depth[name]; ok {
		return d, nil
	}
	if visiting[name] || len(visiting) > MaxTypeDepth {
		return 0, fail("E003", "type nesting deeper than %d levels", MaxTypeDepth)
	}
	visiting[name] = true
	defer delete(visiting, name)

	body := v.types[name].Type
	var embedded []Type
	for _, f := range body.Fields {
		embedded = append(embedded, f.Type)
	}
	for _, variant := range body.Variants {
		for _, f := range variant.Fields {
			embedded = append(embedded, f.Type)
		}
	}
	if body.Alias != nil {
		embedded = append(embedded, *body.Alias)
	}
	deepest := 0
	for _, t := range embedded {
		d, indirect := 0, false
		for {
			switch {
			case t.Option != nil:
				t, indirect = *t.Option, true
			case t.Vec != nil:
				t, indirect = *t.Vec, true
			case t.Array != nil:
				t = *t.Array
			default:
				goto leaf
			}
			d++
		}
	leaf:
		// An alias has no indirection of its own, so it may not refer to itself.
		if t.Defined != "" && (!indirect || body.Alias != nil) {
			sub, err := v.defDepth(t.Defined, visiting)
			if err != nil {
				return 0, err
			}
			d += sub
		}
		deepest = max(deepest, d)
	}
	if deepest+1 > MaxTypeDepth {
		return 0, fail("E003", "type nesting deeper than %d levels", MaxTypeDepth)
	}
	v.depth[name] = deepest + 1
	return deepest + 1, nil
}

// checkAccounts verifies names, seeds and relations. outer holds the accounts
// visible from enclosing groups.
func checkAccounts(accounts []Account, args map[string]bool, outer map[string]bool) error {
	seen := names{}
	visible := map[string]bool{}
	for name := range outer {
		visible[name] = true
	}
	for _, a := range accounts {
		if err := seen.add(a.Name); err != nil {
			return err
		}
		visible[a.Name] = true
	}
	for _, a := range accounts {
		if a.Accounts != nil {
			if err := checkAccounts(a.Accounts, args, visible); err != nil {
				return err
			}
			continue
		}
		for _, r := range a.Relations {
			if !visible[r] {
				return fail("E005", "relation %q of account %q matches no account", r, a.Name)
			}
		}
		if a.PDA == nil {
			continue
		}
		for _, s := range a.PDA.Seeds {
			root, _, _ := strings.Cut(s.Path, ".")
			switch s.Kind {
			case "const":
			case "arg":
				if !args[root] {
					return fail("E005", "seed path %q in account %q matches no argument or account", s.Path, a.Name)
				}
			case "account":
				if !visible[root] {
					return fail("E005", "seed path %q in account %q matches no argument or account", s.Path, a.Name)
				}
			default:
				return fail("E012", "account %q has a seed of unknown kind %q", a.Name, s.Kind)
			}
		}
	}
	return nil
}
