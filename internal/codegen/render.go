package codegen

import (
	"strconv"
	"strings"

	"github.com/moudybk1/togo/internal/ir"
	"github.com/moudybk1/togo/internal/safety"
)

func (g *generator) render(f *file) {
	p := g.p
	f.p("const (\npkgPath = %s", strconv.Quote(p.PkgPath))
	if len(p.Stores) > 0 {
		f.p("pageSize = %d", p.PageSize)
	}
	f.p(")\n")

	f.p("// Render serves the gnoweb pages: \"\" is the index, \"<store>\" lists entries,\n// \"<store>/<key>\" shows one, and \"about\" tells where the realm comes from.")
	f.p("func Render(path string) string {")
	if len(p.Stores) > 0 {
		f.p("route, page := togokit.SplitPage(path)")
	} else {
		f.p("route, _ := togokit.SplitPage(path)")
	}
	f.p("switch route {\ncase \"\":\nreturn renderIndex()\ncase \"about\":\nreturn renderAbout()\n}")
	if len(p.Stores) > 0 {
		f.p(`// A key may contain any character, so it is cut from the whole path.
		if i := strings.Index(path, "/"); i >= 0 {
			if store := storeByRoute(path[:i]); store != nil {
				return renderEntry(path[:i], togokit.UnescapePath(path[i+1:]), store)
			}
		} else if store := storeByRoute(route); store != nil {
			return renderStore(route, page, store)
		}`)
	}
	f.p("return \"# Not found\\n\\n[Back to the index](\" + togokit.PageLink(pkgPath, \"\") + \")\\n\"\n}\n")

	g.renderIndex(f)
	if len(p.Stores) > 0 {
		g.renderStores(f)
	}

	about := "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program " + safety.MarkdownCode(p.Name) +
		" by [TOGO](" + RepoURL + ") v" + g.opts.Version + ".\n\n"
	if p.Address != "" {
		about += "- Solana program: " + safety.MarkdownCode(p.Address) + "\n"
	}
	about += "- IDL version: " + safety.MarkdownCode(p.Version) + "\n- IDL sha256: " + safety.MarkdownCode(p.IDLSHA256) +
		"\n- Everything stored here is public, and the code is unaudited\n\n"
	f.p("func renderAbout() string {\nreturn %s + \"[Back to the index](\" + togokit.PageLink(pkgPath, \"\") + \")\\n\"\n}\n", strconv.Quote(about))

	for _, s := range p.Stores {
		f.p("// rows lists the fields of the entry for its Render page.\nfunc (a *%s) rows() [][]string {\nvar rows [][]string", s.Type.Name)
		for _, field := range s.Type.Fields {
			if field.Type == nil {
				continue
			}
			label := strconv.Quote(safety.MarkdownText(field.IDLName))
			if value, ok := scalar(field.Type, "a."+field.Name); ok {
				if field.Type.Kind == ir.String {
					value = "togokit.Escape(" + value + ")"
				} else if field.Type.IsEnum() {
					value = "togokit.Escape(" + value + ")"
				}
				f.p("rows = append(rows, []string{%s, %s})", label, value)
				continue
			}
			f.p("{\ns := \"\"")
			f.json(field.Type, "a."+field.Name, 1)
			f.p("rows = append(rows, []string{%s, togokit.Escape(s)})\n}", label)
		}
		f.p("return rows\n}\n")
	}
}

func (g *generator) renderIndex(f *file) {
	p := g.p
	f.p("func renderIndex() string {")
	f.p("s := %s", strconv.Quote("# "+safety.MarkdownText(p.Title)+"\n\n"))
	f.p("if togoUnfinished {\ns += \"> **Incomplete logic:** some instructions of this realm have no logic yet.\\n\\n\"\n}")
	if p.Description != "" {
		f.p("s += %s", strconv.Quote(safety.MarkdownText(p.Description)+"\n\n"))
	}
	if len(p.Stores) > 0 {
		f.p("s += \"## Accounts\\n\\n\" + togokit.Table([]string{\"Store\", \"Entries\"}, [][]string{")
		for _, st := range p.Stores {
			f.p("{\"[%s](\" + togokit.PageLink(pkgPath, %s) + \")\", strconv.Itoa(%s.Size())},", st.Type.Name, strconv.Quote(st.Var), st.Var)
		}
		f.p("}) + \"\\n\"")
	}
	if len(p.Instructions) > 0 {
		f.p("s += \"## Instructions\\n\\n\" + togokit.Table([]string{\"Function\", \"Parameters\", \"\"}, [][]string{")
		for _, ix := range p.Instructions {
			var params []string
			for _, prm := range ix.Params {
				params = append(params, safety.MarkdownText(prm.Name))
			}
			action := "\"[Call](\" + togokit.TxLink(pkgPath, " + strconv.Quote(ix.Name) + ") + \")\""
			if ix.MsgRun {
				action = "\"maketx run only\""
			}
			f.p("{%s, %s, %s},", strconv.Quote(ix.Name), strconv.Quote(strings.Join(params, ", ")), action)
		}
		f.p("}) + \"\\n\"")
	}
	f.p("return s + \"[About](\" + togokit.PageLink(pkgPath, \"about\") + \")\\n\"\n}\n")
}

func (g *generator) renderStores(f *file) {
	p := g.p
	f.p("// entry is what every account type offers to Render.\ntype entry interface {\nrows() [][]string\n}\n")
	f.p("func storeByRoute(route string) *togokit.Store {\nswitch route {")
	for _, s := range p.Stores {
		f.p("case %s:\nreturn %s", strconv.Quote(s.Var), s.Var)
	}
	f.p("}\nreturn nil\n}\n")

	f.p(`func renderStore(route string, page int, store *togokit.Store) string {
		s := "# " + route + "\n\n"
		store.Page((page-1)*pageSize, pageSize, func(key string, v any) bool {
			s += "- [" + togokit.Escape(key) + "](" + togokit.PageLink(pkgPath, route+"/"+togokit.EscapePath(key)) + ")\n"
			return false
		})
		if store.Size() == 0 {
			s += "No entries yet.\n"
		}
		s += "\n" + togokit.Pager(pkgPath, route, page, pageSize, store.Size())
		return s + "\n[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
	}
`)

	f.p(`func renderEntry(route, key string, store *togokit.Store) string {
		v, ok := store.Get(key)
		if !ok {
			return "# Not found\n\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
		}
		s := "# " + togokit.Escape(key) + "\n\n"
		s += togokit.Table([]string{"Field", "Value"}, v.(entry).rows()) + "\n"
		switch route {`)
	for _, st := range p.Stores {
		var lines []string
		for _, ix := range p.Instructions {
			if ix.MsgRun {
				continue
			}
			for _, a := range ix.Accounts {
				if a.Store != st || a.Init {
					continue
				}
				args := strconv.Quote(ix.Name)
				for _, prm := range ix.Params {
					if prm.Name == a.KeyVar {
						args += ", " + strconv.Quote(prm.Name) + ", key"
					}
				}
				lines = append(lines, "s += \"- ["+ix.Name+"](\" + togokit.TxLink(pkgPath, "+args+") + \")\\n\"")
				break
			}
		}
		if len(lines) > 0 {
			f.p("case %s:\n%s", strconv.Quote(st.Var), strings.Join(lines, "\n"))
		}
	}
	f.p(`}
		return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
	}
`)
}
