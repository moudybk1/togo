package anchor_relations

import (
	"strconv"
	"strings"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/anchor_relations/v1"
	pageSize = 20
)

// Render serves the gnoweb pages: "" is the index, "<store>" lists entries,
// "<store>/<key>" shows one, and "about" tells where the realm comes from.
func Render(path string) string {
	route, page := togokit.SplitPage(path)
	switch route {
	case "":
		return renderIndex()
	case "about":
		return renderAbout()
	}
	// A key may contain any character, so it is cut from the whole path.
	if i := strings.Index(path, "/"); i >= 0 {
		if store := storeByRoute(path[:i]); store != nil {
			return renderEntry(path[:i], togokit.UnescapePath(path[i+1:]), store)
		}
	} else if store := storeByRoute(route); store != nil {
		return renderStore(route, page, store)
	}
	return "# Not found\n\n[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

func renderIndex() string {
	s := "# RelationsDerivation\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "Created with Anchor\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[MyAccount](" + togokit.PageLink(pkgPath, "myAccounts") + ")", strconv.Itoa(myAccounts.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"InitBase", "", "[Call](" + togokit.TxLink(pkgPath, "InitBase") + ")"},
		{"TestRelation", "myAccountKey, nestedMyAccountKey", "[Call](" + togokit.TxLink(pkgPath, "TestRelation") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "myAccounts":
		return myAccounts
	}
	return nil
}

func renderStore(route string, page int, store *togokit.Store) string {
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

func renderEntry(route, key string, store *togokit.Store) string {
	v, ok := store.Get(key)
	if !ok {
		return "# Not found\n\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
	}
	s := "# " + togokit.Escape(key) + "\n\n"
	s += togokit.Table([]string{"Field", "Value"}, v.(entry).rows()) + "\n"
	switch route {
	case "myAccounts":
		s += "- [TestRelation](" + togokit.TxLink(pkgPath, "TestRelation", "myAccountKey", key) + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `relations_derivation` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `Re1ationsDerivation111111111111111111111111`\n- IDL version: `0.1.0`\n- IDL sha256: `d5b88e154fba331ccd4427ba406612f7262d917382283e701315e989fa985406`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *MyAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"my\\_account", string(a.MyAccount)})
	rows = append(rows, []string{"bump", strconv.FormatUint(uint64(a.Bump), 10)})
	return rows
}
