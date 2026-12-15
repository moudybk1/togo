package anchor_external

import (
	"encoding/hex"
	"strconv"
	"strings"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/anchor_external/v1"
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
	s := "# External\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "Created with Anchor\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[AccountWithGenericField](" + togokit.PageLink(pkgPath, "accountWithGenericFields") + ")", strconv.Itoa(accountWithGenericFields.Size())},
		{"[MyAccount](" + togokit.PageLink(pkgPath, "myAccounts") + ")", strconv.Itoa(myAccounts.Size())},
		{"[PackedAccount](" + togokit.PageLink(pkgPath, "packedAccounts") + ")", strconv.Itoa(packedAccounts.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"Init", "", "[Call](" + togokit.TxLink(pkgPath, "Init") + ")"},
		{"TestCompilationDataAsParameterName", "data", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationDataAsParameterName") + ")"},
		{"TestCompilationDefinedTypeParam", "myAccountField", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationDefinedTypeParam") + ")"},
		{"TestCompilationEmptyComposite", "", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationEmptyComposite") + ")"},
		{"TestCompilationGenericTypes", "accountWithGenericFieldKey", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationGenericTypes") + ")"},
		{"TestCompilationInitializeWithToken2022", "", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationInitializeWithToken2022") + ")"},
		{"TestCompilationNoAccounts", "", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationNoAccounts") + ")"},
		{"TestCompilationOnlyEmptyComposite", "", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationOnlyEmptyComposite") + ")"},
		{"TestCompilationPackedAccount", "packedAccountKey", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationPackedAccount") + ")"},
		{"TestCompilationReturnType", "", "[Call](" + togokit.TxLink(pkgPath, "TestCompilationReturnType") + ")"},
		{"Update", "value", "[Call](" + togokit.TxLink(pkgPath, "Update") + ")"},
		{"UpdateComposite", "value", "[Call](" + togokit.TxLink(pkgPath, "UpdateComposite") + ")"},
		{"UpdateNonInstructionComposite", "value", "[Call](" + togokit.TxLink(pkgPath, "UpdateNonInstructionComposite") + ")"},
		{"UpdateNonInstructionComposite2", "value", "[Call](" + togokit.TxLink(pkgPath, "UpdateNonInstructionComposite2") + ")"},
		{"UpdateWithOptional", "value, optionalAccount", "[Call](" + togokit.TxLink(pkgPath, "UpdateWithOptional") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "accountWithGenericFields":
		return accountWithGenericFields
	case "myAccounts":
		return myAccounts
	case "packedAccounts":
		return packedAccounts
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
	case "accountWithGenericFields":
		s += "- [TestCompilationGenericTypes](" + togokit.TxLink(pkgPath, "TestCompilationGenericTypes", "accountWithGenericFieldKey", key) + ")\n"
	case "myAccounts":
		s += "- [Update](" + togokit.TxLink(pkgPath, "Update") + ")\n"
		s += "- [UpdateComposite](" + togokit.TxLink(pkgPath, "UpdateComposite") + ")\n"
		s += "- [UpdateNonInstructionComposite](" + togokit.TxLink(pkgPath, "UpdateNonInstructionComposite") + ")\n"
		s += "- [UpdateNonInstructionComposite2](" + togokit.TxLink(pkgPath, "UpdateNonInstructionComposite2") + ")\n"
		s += "- [UpdateWithOptional](" + togokit.TxLink(pkgPath, "UpdateWithOptional") + ")\n"
	case "packedAccounts":
		s += "- [TestCompilationPackedAccount](" + togokit.TxLink(pkgPath, "TestCompilationPackedAccount", "packedAccountKey", key) + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `external` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `Externa111111111111111111111111111111111111`\n- IDL version: `0.1.0`\n- IDL sha256: `62817eda159e0597c7b8b5249b63da0aa6778ae6b812aedf6926e7d9ec561dd6`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *AccountWithGenericField) rows() [][]string {
	var rows [][]string
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *MyAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"field", strconv.FormatUint(uint64(a.Field), 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *PackedAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"a", hex.EncodeToString(a.A[:])})
	{
		s := ""
		s += "["
		for i1, v1 := range a.B {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatUint(uint64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"b", togokit.Escape(s)})
	}
	return rows
}
