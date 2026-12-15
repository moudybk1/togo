package anchor_idl

import (
	"encoding/hex"
	"strconv"
	"strings"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/anchor_idl/v1"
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
	s := "# Idl\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "Created with Anchor\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[AccountAndEventFieldAccount](" + togokit.PageLink(pkgPath, "accountAndEventFieldAccounts") + ")", strconv.Itoa(accountAndEventFieldAccounts.Size())},
		{"[AccountWithExternalField](" + togokit.PageLink(pkgPath, "accountWithExternalFields") + ")", strconv.Itoa(accountWithExternalFields.Size())},
		{"[AccountWithNonAnchorExternalField](" + togokit.PageLink(pkgPath, "accountWithNonAnchorExternalFields") + ")", strconv.Itoa(accountWithNonAnchorExternalFields.Size())},
		{"[AliasAccount](" + togokit.PageLink(pkgPath, "aliasAccounts") + ")", strconv.Itoa(aliasAccounts.Size())},
		{"[BoxedAccount](" + togokit.PageLink(pkgPath, "boxedAccounts") + ")", strconv.Itoa(boxedAccounts.Size())},
		{"[EnumAccount](" + togokit.PageLink(pkgPath, "enumAccounts") + ")", strconv.Itoa(enumAccounts.Size())},
		{"[FullPathAccount](" + togokit.PageLink(pkgPath, "fullPathAccounts") + ")", strconv.Itoa(fullPathAccounts.Size())},
		{"[GenericAccount](" + togokit.PageLink(pkgPath, "genericAccounts") + ")", strconv.Itoa(genericAccounts.Size())},
		{"[GenericAccountCustomStruct](" + togokit.PageLink(pkgPath, "genericAccountCustomStructs") + ")", strconv.Itoa(genericAccountCustomStructs.Size())},
		{"[PrimitiveAccount](" + togokit.PageLink(pkgPath, "primitiveAccounts") + ")", strconv.Itoa(primitiveAccounts.Size())},
		{"[SimpleAccount](" + togokit.PageLink(pkgPath, "simpleAccounts") + ")", strconv.Itoa(simpleAccounts.Size())},
		{"[StructAccount](" + togokit.PageLink(pkgPath, "structAccounts") + ")", strconv.Itoa(structAccounts.Size())},
		{"[UnsizedAccount](" + togokit.PageLink(pkgPath, "unsizedAccounts") + ")", strconv.Itoa(unsizedAccounts.Size())},
		{"[ZcAccount](" + togokit.PageLink(pkgPath, "zcAccounts") + ")", strconv.Itoa(zcAccounts.Size())},
		{"[ZcUnsafeAccount](" + togokit.PageLink(pkgPath, "zcUnsafeAccounts") + ")", strconv.Itoa(zcUnsafeAccounts.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"AccountAndEventArgAndField", "accountSimpleAccountFieldName, accountSimpleEventFieldName, accountArg", "[Call](" + togokit.TxLink(pkgPath, "AccountAndEventArgAndField") + ")"},
		{"Boxed", "u8, u8Array, definedU8, definedU16, definedU32, definedU64, externalSomeField, externalNonAnchorActivatedAtSet, externalNonAnchorActivatedAt, account", "maketx run only"},
		{"Empty", "", "[Call](" + togokit.TxLink(pkgPath, "Empty") + ")"},
		{"Enm", "account", "[Call](" + togokit.TxLink(pkgPath, "Enm") + ")"},
		{"External", "myStructSomeField, account", "[Call](" + togokit.TxLink(pkgPath, "External") + ")"},
		{"ExternalNonAnchor", "featureActivatedAtSet, featureActivatedAt, account", "[Call](" + togokit.TxLink(pkgPath, "ExternalNonAnchor") + ")"},
		{"FullPath", "namedStructU8, namedStructU16, namedStructU32, namedStructU64, someModuleNamedStructData, account", "[Call](" + togokit.TxLink(pkgPath, "FullPath") + ")"},
		{"Generic", "", "[Call](" + togokit.TxLink(pkgPath, "Generic") + ")"},
		{"GenericCustomStruct", "", "[Call](" + togokit.TxLink(pkgPath, "GenericCustomStruct") + ")"},
		{"NoCaseConversion", "fieldName", "[Call](" + togokit.TxLink(pkgPath, "NoCaseConversion") + ")"},
		{"NonZeroTypes", "nonZeroU8, nonZeroI64, fieldsNonZeroU8, fieldsNonZeroI64, fieldsOptionNonZeroU32Set, fieldsOptionNonZeroU32", "[Call](" + togokit.TxLink(pkgPath, "NonZeroTypes") + ")"},
		{"PrimitiveTypes", "bool\\_, i8, i16, i32, i64, u8, u16, u32, u64, f32, f64, pubkey, account", "[Call](" + togokit.TxLink(pkgPath, "PrimitiveTypes") + ")"},
		{"ReturnType", "", "[Call](" + togokit.TxLink(pkgPath, "ReturnType") + ")"},
		{"Strct", "namedU8, namedU16, namedU32, namedU64, tupleField0, tupleField1, account", "[Call](" + togokit.TxLink(pkgPath, "Strct") + ")"},
		{"TestCompilation", "account, zcAccountKey, zcUnsafeAccountKey, external, tokenAccount, mintAccount, tokenInterfaceAccount, mintInterfaceAccount, tokenInterface, compositeAccount", "[Call](" + togokit.TxLink(pkgPath, "TestCompilation") + ")"},
		{"TypeAlias", "aliasU8, aliasU8Array, aliasStructU8, aliasStructU16, aliasStructU32, aliasStructU64, aliasVecString, aliasOptionVecPubkey, aliasGenericConst, aliasMultipleGenericsMixed, aliasExternal, account", "maketx run only"},
		{"UnsizedTypes", "string\\_, bytes, account", "[Call](" + togokit.TxLink(pkgPath, "UnsizedTypes") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "accountAndEventFieldAccounts":
		return accountAndEventFieldAccounts
	case "accountWithExternalFields":
		return accountWithExternalFields
	case "accountWithNonAnchorExternalFields":
		return accountWithNonAnchorExternalFields
	case "aliasAccounts":
		return aliasAccounts
	case "boxedAccounts":
		return boxedAccounts
	case "enumAccounts":
		return enumAccounts
	case "fullPathAccounts":
		return fullPathAccounts
	case "genericAccounts":
		return genericAccounts
	case "genericAccountCustomStructs":
		return genericAccountCustomStructs
	case "primitiveAccounts":
		return primitiveAccounts
	case "simpleAccounts":
		return simpleAccounts
	case "structAccounts":
		return structAccounts
	case "unsizedAccounts":
		return unsizedAccounts
	case "zcAccounts":
		return zcAccounts
	case "zcUnsafeAccounts":
		return zcUnsafeAccounts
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
	case "zcAccounts":
		s += "- [TestCompilation](" + togokit.TxLink(pkgPath, "TestCompilation", "zcAccountKey", key) + ")\n"
	case "zcUnsafeAccounts":
		s += "- [TestCompilation](" + togokit.TxLink(pkgPath, "TestCompilation", "zcUnsafeAccountKey", key) + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `idl` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `id11111111111111111111111111111111111111111`\n- IDL version: `0.1.0`\n- IDL sha256: `080013e621cd864846a200229870310e3ccb8ada9d1cc45fb82fc79c1ad85e62`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *AccountAndEventFieldAccount) rows() [][]string {
	var rows [][]string
	{
		s := ""
		s += a.SimpleAccount.json()
		rows = append(rows, []string{"simple\\_account", togokit.Escape(s)})
	}
	{
		s := ""
		s += a.SimpleEvent.json()
		rows = append(rows, []string{"simple\\_event", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *AccountWithExternalField) rows() [][]string {
	var rows [][]string
	{
		s := ""
		s += a.MyStruct.json()
		rows = append(rows, []string{"my\\_struct", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *AccountWithNonAnchorExternalField) rows() [][]string {
	var rows [][]string
	{
		s := ""
		s += a.Feature.json()
		rows = append(rows, []string{"feature", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *AliasAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"alias\\_u8", strconv.FormatUint(uint64(a.AliasU8), 10)})
	rows = append(rows, []string{"alias\\_u8\\_array", hex.EncodeToString(a.AliasU8Array[:])})
	{
		s := ""
		s += a.AliasStruct.json()
		rows = append(rows, []string{"alias\\_struct", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.AliasVecString {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(v1)
		}
		s += "]"
		rows = append(rows, []string{"alias\\_vec\\_string", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.AliasOptionVecPubkey {
			if i1 > 0 {
				s += ","
			}
			if v1 == nil {
				s += "null"
			} else {
				s += togokit.JSONString(string((*v1)))
			}
		}
		s += "]"
		rows = append(rows, []string{"alias\\_option\\_vec\\_pubkey", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.AliasGenericConst {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatUint(uint64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"alias\\_generic\\_const", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.AliasMultipleGenericsMixed {
			if i1 > 0 {
				s += ","
			}
			s += "["
			for i2, v2 := range v1 {
				if i2 > 0 {
					s += ","
				}
				s += strconv.FormatBool(v2)
			}
			s += "]"
		}
		s += "]"
		rows = append(rows, []string{"alias\\_multiple\\_generics\\_mixed", togokit.Escape(s)})
	}
	rows = append(rows, []string{"alias\\_external", strconv.FormatInt(a.AliasExternal, 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *BoxedAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"u8", strconv.FormatUint(uint64(a.U8), 10)})
	rows = append(rows, []string{"u8\\_array", hex.EncodeToString(a.U8Array[:])})
	{
		s := ""
		s += a.Defined.json()
		rows = append(rows, []string{"defined", togokit.Escape(s)})
	}
	{
		s := ""
		s += a.External.json()
		rows = append(rows, []string{"external", togokit.Escape(s)})
	}
	{
		s := ""
		s += a.ExternalNonAnchor.json()
		rows = append(rows, []string{"external\\_non\\_anchor", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *EnumAccount) rows() [][]string {
	var rows [][]string
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *FullPathAccount) rows() [][]string {
	var rows [][]string
	{
		s := ""
		s += a.NamedStruct.json()
		rows = append(rows, []string{"named\\_struct", togokit.Escape(s)})
	}
	{
		s := ""
		s += a.SomeModuleNamedStruct.json()
		rows = append(rows, []string{"some\\_module\\_named\\_struct", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *GenericAccount) rows() [][]string {
	var rows [][]string
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *GenericAccountCustomStruct) rows() [][]string {
	var rows [][]string
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *PrimitiveAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"bool", strconv.FormatBool(a.Bool)})
	rows = append(rows, []string{"i8", strconv.FormatInt(int64(a.I8), 10)})
	rows = append(rows, []string{"i16", strconv.FormatInt(int64(a.I16), 10)})
	rows = append(rows, []string{"i32", strconv.FormatInt(int64(a.I32), 10)})
	rows = append(rows, []string{"i64", strconv.FormatInt(a.I64, 10)})
	rows = append(rows, []string{"u8", strconv.FormatUint(uint64(a.U8), 10)})
	rows = append(rows, []string{"u16", strconv.FormatUint(uint64(a.U16), 10)})
	rows = append(rows, []string{"u32", strconv.FormatUint(uint64(a.U32), 10)})
	rows = append(rows, []string{"u64", strconv.FormatUint(a.U64, 10)})
	rows = append(rows, []string{"f32", strconv.FormatFloat(float64(a.F32), 'g', -1, 32)})
	rows = append(rows, []string{"f64", strconv.FormatFloat(a.F64, 'g', -1, 64)})
	rows = append(rows, []string{"pubkey", string(a.Pubkey)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *SimpleAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"field\\_name", strconv.FormatUint(uint64(a.FieldName), 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *StructAccount) rows() [][]string {
	var rows [][]string
	{
		s := ""
		s += a.Unit.json()
		rows = append(rows, []string{"unit", togokit.Escape(s)})
	}
	{
		s := ""
		s += a.Named.json()
		rows = append(rows, []string{"named", togokit.Escape(s)})
	}
	{
		s := ""
		s += a.Tuple.json()
		rows = append(rows, []string{"tuple", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *UnsizedAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"string", togokit.Escape(a.String)})
	rows = append(rows, []string{"bytes", hex.EncodeToString(a.Bytes)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *ZcAccount) rows() [][]string {
	var rows [][]string
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *ZcUnsafeAccount) rows() [][]string {
	var rows [][]string
	return rows
}
