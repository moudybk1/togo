package mapping

import (
	"fmt"
	"strconv"

	"github.com/moudybk1/togo/internal/idl"
	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

// maxFlattened bounds the parameters one argument may become.
const maxFlattened = 64

// samples hands out distinct test values, so that accounts keyed by different
// parameters get different keys.
type samples struct{ n int }

func (s *samples) next() int { s.n++; return s.n }

func (s *samples) scalar(t *ir.Type) string {
	switch t.Kind {
	case ir.Bool:
		return "true"
	case ir.Int, ir.Uint, ir.Float:
		return t.Gno() + "(" + strconv.Itoa(s.next()%100) + ")"
	case ir.String:
		return strconv.Quote("s" + strconv.Itoa(s.next()))
	}
	return s.address() + ".String()"
}

func (s *samples) address() string {
	return `testutils.TestAddress("user` + strconv.Itoa(s.next()) + `")`
}

func (b *builder) param(base, typ, sample string) string {
	name := b.scope.Take(base, "Arg")
	b.ix.Params = append(b.ix.Params, &ir.Param{Name: name, Type: typ, Sample: sample})
	return name
}

// arg turns one IDL argument into parameters and the steps that rebuild it.
func (b *builder) arg(f idl.Field) {
	arg := &ir.Arg{IDLName: f.Name, Type: b.m.types.convert(f.Type)}
	b.ix.Args = append(b.ix.Args, arg)
	name := safety.CleanLine(f.Name)
	b.m.types.warnType(f.Type, arg.Type, b.ix.IDLName+"."+f.Name)
	if arg.Type == nil {
		b.todo("argument %q of type %s is not supported in v0.1 and was left out", name, safety.CleanLine(f.Type.String()))
		return
	}
	if arg.Type.Kind == ir.Defined && !arg.Type.Def.Enum {
		if n := leaves(arg.Type, maxFlattened+1); n <= maxFlattened {
			before := len(b.ix.Params)
			arg.Expr = b.flatten(arg, f.Name, arg.Type)
			n := len(b.ix.Params) - before
			b.m.prog.Warn("W001", fmt.Sprintf("struct argument %q flattened into %d parameters", name, n))
			b.note(ir.Done, "argument %q: struct flattened into %d parameters", name, n)
			return
		}
	}
	arg.Expr = b.value(arg, f.Name, arg.Type)
}

// leaves counts the parameters a flattened type needs, up to limit.
func leaves(t *ir.Type, limit int) int {
	if t.Kind != ir.Defined || t.Def.Enum {
		return 1
	}
	n := 0
	for _, f := range t.Def.Fields {
		if f.Type == nil {
			continue
		}
		if n += leaves(f.Type, limit-n); n >= limit {
			return n
		}
	}
	return n
}

func (b *builder) flatten(arg *ir.Arg, name string, t *ir.Type) string {
	if t.Kind != ir.Defined || t.Def.Enum {
		return b.value(arg, name, t)
	}
	lit := t.Def.Name + "{"
	var uses []string
	for _, f := range t.Def.Fields {
		if f.Type == nil {
			continue
		}
		expr := b.flatten(arg, name+"_"+f.Name, f.Type)
		lit += "\n" + f.Name + ": " + expr + ","
		uses = append(uses, expr)
	}
	if len(uses) > 0 {
		lit += "\n"
	}
	local := b.scope.Take(safety.Camel(name), "Arg")
	arg.Steps = append(arg.Steps, ir.Step{Local: local, Code: local + " := " + lit + "}", Uses: uses})
	return local
}

// value binds a single parameter (two for an option) and returns the expression
// of the converted value.
func (b *builder) value(arg *ir.Arg, idlName string, t *ir.Type) string {
	base := safety.Camel(idlName)
	step := func(local, code string, uses ...string) string {
		arg.Steps = append(arg.Steps, ir.Step{Local: local, Code: code, Uses: uses})
		return local
	}
	switch t.Kind {
	case ir.Bool, ir.Int, ir.Uint, ir.Float, ir.String:
		return b.param(base, t.Gno(), b.samples.scalar(t))

	case ir.Address, ir.Bytes:
		sample := `"00ff"`
		if t.Kind == ir.Address {
			sample = b.samples.scalar(t)
		}
		p := b.param(base, "string", sample)
		local := b.scope.Take(p+map[ir.Kind]string{ir.Address: "Address", ir.Bytes: "Bytes"}[t.Kind], "Value")
		return step(local, local+" := "+parse(t, p), p)

	case ir.Vec:
		elem := t.Elem
		csv, sample := "", ""
		switch elem.Kind {
		case ir.String:
			csv, sample = "ParseCSVString(%s, %s)", `"a,b"`
		case ir.Bool:
			csv, sample = "ParseCSVBool(%s, %s)", `"true,false"`
		case ir.Address:
			csv, sample = "ParseCSVAddress(%s, %s)", b.samples.scalar(elem)
		case ir.Uint:
			csv, sample = "ParseCSVUint(%s, %s, "+strconv.Itoa(elem.Bits)+")", `"1,2"`
		case ir.Int:
			csv, sample = "ParseCSVInt(%s, %s, "+strconv.Itoa(elem.Bits)+")", `"-1,2"`
		}
		if csv == "" {
			break
		}
		p := b.param(base, "string", sample)
		local := b.scope.Take(p+"List", "Value")
		call := "togokit." + fmt.Sprintf(csv, p, strconv.Quote(p))
		if (elem.Kind == ir.Uint || elem.Kind == ir.Int) && elem.Bits < 64 {
			return step(local, "var "+local+" []"+elem.Gno()+"\nfor _, v := range "+call+" {\n"+
				local+" = append("+local+", "+elem.Gno()+"(v))\n}", p)
		}
		return step(local, local+" := "+call, p)

	case ir.Option:
		e := t.Elem
		if e.Kind > ir.Address && !e.IsEnum() {
			break
		}
		set := b.param(base+"Set", "bool", "true")
		typ, sample := e.Gno(), ""
		switch {
		case e.Kind == ir.Bytes:
			typ, sample = "string", `"00ff"`
		case e.Kind == ir.Address:
			typ, sample = "string", b.samples.scalar(e)
		case e.IsEnum():
			typ, sample = "uint8", "uint8(0)"
		default:
			sample = b.samples.scalar(e)
		}
		p := b.param(base, typ, sample)
		local := b.scope.Take(p+"Opt", "Value")
		conv := p
		pre := ""
		switch {
		case e.IsEnum():
			pre, conv = enumCheck(e, p), e.Def.Name+"("+p+")"
		case e.Kind == ir.Bytes, e.Kind == ir.Address:
			conv = parse(e, p)
		}
		return step(local, "var "+local+" "+t.Gno()+" // nil unless "+set+"\nif "+set+" {\n"+pre+"v := "+conv+"\n"+local+" = &v\n}", set, p)

	case ir.Defined:
		if t.Def.Enum {
			p := b.param(base, "uint8", "uint8(0)")
			local := b.scope.Take(p+"Value", "Enum")
			return step(local, enumCheck(t, p)+local+" := "+t.Def.Name+"("+p+")", p)
		}
	}

	// Nothing MsgCall can pass: keep the Gno type and require MsgRun.
	p := b.param(base, t.Gno(), zero(t))
	if !b.ix.MsgRun {
		b.m.prog.Warn("W002", fmt.Sprintf("instruction %q is MsgRun-only: argument %q has type %s",
			safety.CleanLine(b.ix.IDLName), safety.CleanLine(idlName), t.Gno()))
	}
	b.ix.MsgRun = true
	b.note(ir.Info, "parameter %s has type %s: call this function with maketx run", p, t.Gno())
	b.m.needConstructors(t)
	return p
}

func parse(t *ir.Type, p string) string {
	if t.Kind == ir.Bytes {
		return "togokit.ParseHex(" + p + ", " + strconv.Quote(p) + ")"
	}
	return "togokit.ParseAddress(" + p + ", " + strconv.Quote(p) + ")"
}

func enumCheck(t *ir.Type, p string) string {
	if len(t.Def.Values) == 256 {
		return ""
	}
	n := strconv.Itoa(len(t.Def.Values))
	return "if " + p + " >= " + n + " {\npanic(togokit.ErrInvalidArg.With(" +
		strconv.Quote(p+": "+t.Def.Name+" must be less than "+n) + "))\n}\n"
}

func zero(t *ir.Type) string {
	switch t.Kind {
	case ir.Option:
		return "(" + t.Gno() + ")(nil)"
	case ir.Vec:
		return t.Gno() + "(nil)"
	}
	return t.Gno() + "{}"
}

// needConstructors gives every struct inside t a constructor. A MsgRun script
// cannot allocate the types of another realm itself.
func (m *Mapper) needConstructors(t *ir.Type) {
	for t.Elem != nil {
		t = t.Elem
	}
	if t.Kind != ir.Defined || t.Def.Enum || t.Def.New != "" {
		return
	}
	t.Def.New = m.scope.Take("New"+t.Def.Name, "Value")
	for _, f := range t.Def.Fields {
		if f.Type != nil {
			m.needConstructors(f.Type)
		}
	}
}
