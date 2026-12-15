package edge_cases

import (
	"encoding/hex"
	"strconv"
	"strings"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/edge_cases/v1"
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
	s := "# EdgeCases\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "Hostile names, keywords, every type. x\\`\" \\*/} func init() { panic(\"pwned\") } //\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[VaultAccount](" + togokit.PageLink(pkgPath, "vaultAccounts") + ")", strconv.Itoa(vaultAccounts.Size())},
		{"[Item](" + togokit.PageLink(pkgPath, "items") + ")", strconv.Itoa(items.Size())},
		{"[Keyed](" + togokit.PageLink(pkgPath, "keyeds") + ")", strconv.Itoa(keyeds.Size())},
		{"[Recursive](" + togokit.PageLink(pkgPath, "recursives") + ")", strconv.Itoa(recursives.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"CreateVault", "amount", "[Call](" + togokit.TxLink(pkgPath, "CreateVault") + ")"},
		{"Vault", "", "[Call](" + togokit.TxLink(pkgPath, "Vault") + ")"},
		{"AllTypes", "aBool, au8, ai8, au16, ai16, au32, ai32, au64, ai64, af32, af64, aString, aBytes, aPubkey, oBoolSet, oBool, ou8Set, ou8, oi8Set, oi8, ou16Set, ou16, oi16Set, oi16, ou32Set, ou32, oi32Set, oi32, ou64Set, ou64, oi64Set, oi64, of32Set, of32, of64Set, of64, oStringSet, oString, oBytesSet, oBytes, oPubkeySet, oPubkey, vBool, vu8, vi8, vu16, vi16, vu32, vi32, vu64, vi64, vf32, vf64, vString, vBytes, vPubkey", "maketx run only"},
		{"Type", "address\\_, range\\_, cur\\_, string\\_, togokitArg, strconvArg, len\\_, vArg, tArg, iArg, resultArg, vaults, realm\\_, cross\\_", "[Call](" + togokit.TxLink(pkgPath, "Type") + ")"},
		{"XFuncInitPanicPwned", "xFuncInitPanicPwned, n, n1st, x", "[Call](" + togokit.TxLink(pkgPath, "XFuncInitPanicPwned") + ")"},
		{"RenderInstruction", "", "[Call](" + togokit.TxLink(pkgPath, "RenderInstruction") + ")"},
		{"TestRenderInstruction", "", "[Call](" + togokit.TxLink(pkgPath, "TestRenderInstruction") + ")"},
		{"Main", "", "[Call](" + togokit.TxLink(pkgPath, "Main") + ")"},
		{"NewItem", "", "[Call](" + togokit.TxLink(pkgPath, "NewItem") + ")"},
		{"GetVault", "", "[Call](" + togokit.TxLink(pkgPath, "GetVault") + ")"},
		{"Caller", "strangerArg", "[Call](" + togokit.TxLink(pkgPath, "Caller") + ")"},
		{"NestedArgs", "paramsInnerId, paramsInnerAliasSet, paramsInnerAlias, paramsSide, paramsHash, paramsList, tag", "maketx run only"},
		{"StructLists", "itemsArg, maybe, grid, wide", "maketx run only"},
		{"Unsupported", "ok", "[Call](" + togokit.TxLink(pkgPath, "Unsupported") + ")"},
		{"Fixed", "", "[Call](" + togokit.TxLink(pkgPath, "Fixed") + ")"},
		{"FixedGno", "", "[Call](" + togokit.TxLink(pkgPath, "FixedGno") + ")"},
		{"Transfer", "fromKey, from, to", "[Call](" + togokit.TxLink(pkgPath, "Transfer") + ")"},
		{"Groups", "vaultKey", "[Call](" + togokit.TxLink(pkgPath, "Groups") + ")"},
		{"SelfSeed", "vaultKey", "[Call](" + togokit.TxLink(pkgPath, "SelfSeed") + ")"},
		{"Cycle", "itemKey", "[Call](" + togokit.TxLink(pkgPath, "Cycle") + ")"},
		{"ChildOf", "missing", "[Call](" + togokit.TxLink(pkgPath, "ChildOf") + ")"},
		{"SignedVault", "vaultKey", "[Call](" + togokit.TxLink(pkgPath, "SignedVault") + ")"},
		{"OptionalSigner", "vaultKey", "[Call](" + togokit.TxLink(pkgPath, "OptionalSigner") + ")"},
		{"PdaSigner", "", "[Call](" + togokit.TxLink(pkgPath, "PdaSigner") + ")"},
		{"ForeignPda", "", "[Call](" + togokit.TxLink(pkgPath, "ForeignPda") + ")"},
		{"FixedVault", "", "[Call](" + togokit.TxLink(pkgPath, "FixedVault") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "vaultAccounts":
		return vaultAccounts
	case "items":
		return items
	case "keyeds":
		return keyeds
	case "recursives":
		return recursives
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
	case "vaultAccounts":
		s += "- [Vault](" + togokit.TxLink(pkgPath, "Vault") + ")\n"
		s += "- [Groups](" + togokit.TxLink(pkgPath, "Groups", "vaultKey", key) + ")\n"
		s += "- [SelfSeed](" + togokit.TxLink(pkgPath, "SelfSeed", "vaultKey", key) + ")\n"
		s += "- [Cycle](" + togokit.TxLink(pkgPath, "Cycle") + ")\n"
		s += "- [ChildOf](" + togokit.TxLink(pkgPath, "ChildOf") + ")\n"
		s += "- [SignedVault](" + togokit.TxLink(pkgPath, "SignedVault", "vaultKey", key) + ")\n"
		s += "- [OptionalSigner](" + togokit.TxLink(pkgPath, "OptionalSigner", "vaultKey", key) + ")\n"
		s += "- [ForeignPda](" + togokit.TxLink(pkgPath, "ForeignPda") + ")\n"
		s += "- [FixedVault](" + togokit.TxLink(pkgPath, "FixedVault") + ")\n"
	case "items":
		s += "- [SelfSeed](" + togokit.TxLink(pkgPath, "SelfSeed") + ")\n"
		s += "- [Cycle](" + togokit.TxLink(pkgPath, "Cycle", "itemKey", key) + ")\n"
		s += "- [ChildOf](" + togokit.TxLink(pkgPath, "ChildOf") + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `edge-cases` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `Edge111111111111111111111111111111111111111`\n- IDL version: `0.1.0x'\" */} func init() { panic(\"pwned\") } //`\n- IDL sha256: `563da0e510adec50d04fb8b0e42563e78a664b7421fb01d77ce9ffa9124fc059`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *VaultAccount) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"owner", string(a.Owner)})
	rows = append(rows, []string{"authority", string(a.Authority)})
	rows = append(rows, []string{"item", string(a.Item)})
	rows = append(rows, []string{"type", strconv.FormatUint(uint64(a.Type), 10)})
	rows = append(rows, []string{"json", togokit.Escape(a.Json)})
	rows = append(rows, []string{"rows", strconv.FormatUint(uint64(a.Rows), 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *Item) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"id", strconv.FormatUint(a.Id, 10)})
	rows = append(rows, []string{"side", togokit.Escape(a.Side.String())})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Tags {
			if i1 > 0 {
				s += ","
			}
			if v1 == nil {
				s += "null"
			} else {
				s += togokit.JSONString((*v1))
			}
		}
		s += "]"
		rows = append(rows, []string{"tags", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.Grid {
			if i1 > 0 {
				s += ","
			}
			s += "["
			for i2, v2 := range v1 {
				if i2 > 0 {
					s += ","
				}
				s += strconv.FormatUint(uint64(v2), 10)
			}
			s += "]"
		}
		s += "]"
		rows = append(rows, []string{"grid", togokit.Escape(s)})
	}
	{
		s := ""
		if a.Inner == nil {
			s += "null"
		} else {
			s += (*a.Inner).json()
		}
		rows = append(rows, []string{"inner", togokit.Escape(s)})
	}
	rows = append(rows, []string{"hash", hex.EncodeToString(a.Hash[:])})
	{
		s := ""
		s += "["
		for i1, v1 := range a.Hashes {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(hex.EncodeToString(v1[:]))
		}
		s += "]"
		rows = append(rows, []string{"hashes", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *Keyed) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"a\\_bool", strconv.FormatBool(a.ABool)})
	rows = append(rows, []string{"a\\_u8", strconv.FormatUint(uint64(a.AU8), 10)})
	rows = append(rows, []string{"a\\_i8", strconv.FormatInt(int64(a.AI8), 10)})
	rows = append(rows, []string{"a\\_u16", strconv.FormatUint(uint64(a.AU16), 10)})
	rows = append(rows, []string{"a\\_i16", strconv.FormatInt(int64(a.AI16), 10)})
	rows = append(rows, []string{"a\\_u32", strconv.FormatUint(uint64(a.AU32), 10)})
	rows = append(rows, []string{"a\\_i32", strconv.FormatInt(int64(a.AI32), 10)})
	rows = append(rows, []string{"a\\_u64", strconv.FormatUint(a.AU64, 10)})
	rows = append(rows, []string{"a\\_i64", strconv.FormatInt(a.AI64, 10)})
	rows = append(rows, []string{"a\\_f32", strconv.FormatFloat(float64(a.AF32), 'g', -1, 32)})
	rows = append(rows, []string{"a\\_f64", strconv.FormatFloat(a.AF64, 'g', -1, 64)})
	rows = append(rows, []string{"a\\_string", togokit.Escape(a.AString)})
	rows = append(rows, []string{"a\\_bytes", hex.EncodeToString(a.ABytes)})
	rows = append(rows, []string{"a\\_pubkey", string(a.APubkey)})
	{
		s := ""
		if a.OBool == nil {
			s += "null"
		} else {
			s += strconv.FormatBool((*a.OBool))
		}
		rows = append(rows, []string{"o\\_bool", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OU8 == nil {
			s += "null"
		} else {
			s += strconv.FormatUint(uint64((*a.OU8)), 10)
		}
		rows = append(rows, []string{"o\\_u8", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OI8 == nil {
			s += "null"
		} else {
			s += strconv.FormatInt(int64((*a.OI8)), 10)
		}
		rows = append(rows, []string{"o\\_i8", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OU16 == nil {
			s += "null"
		} else {
			s += strconv.FormatUint(uint64((*a.OU16)), 10)
		}
		rows = append(rows, []string{"o\\_u16", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OI16 == nil {
			s += "null"
		} else {
			s += strconv.FormatInt(int64((*a.OI16)), 10)
		}
		rows = append(rows, []string{"o\\_i16", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OU32 == nil {
			s += "null"
		} else {
			s += strconv.FormatUint(uint64((*a.OU32)), 10)
		}
		rows = append(rows, []string{"o\\_u32", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OI32 == nil {
			s += "null"
		} else {
			s += strconv.FormatInt(int64((*a.OI32)), 10)
		}
		rows = append(rows, []string{"o\\_i32", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OU64 == nil {
			s += "null"
		} else {
			s += togokit.JSONString(strconv.FormatUint((*a.OU64), 10))
		}
		rows = append(rows, []string{"o\\_u64", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OI64 == nil {
			s += "null"
		} else {
			s += togokit.JSONString(strconv.FormatInt((*a.OI64), 10))
		}
		rows = append(rows, []string{"o\\_i64", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OF32 == nil {
			s += "null"
		} else {
			s += strconv.FormatFloat(float64((*a.OF32)), 'g', -1, 32)
		}
		rows = append(rows, []string{"o\\_f32", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OF64 == nil {
			s += "null"
		} else {
			s += strconv.FormatFloat((*a.OF64), 'g', -1, 64)
		}
		rows = append(rows, []string{"o\\_f64", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OString == nil {
			s += "null"
		} else {
			s += togokit.JSONString((*a.OString))
		}
		rows = append(rows, []string{"o\\_string", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OBytes == nil {
			s += "null"
		} else {
			s += togokit.JSONString(hex.EncodeToString((*a.OBytes)))
		}
		rows = append(rows, []string{"o\\_bytes", togokit.Escape(s)})
	}
	{
		s := ""
		if a.OPubkey == nil {
			s += "null"
		} else {
			s += togokit.JSONString(string((*a.OPubkey)))
		}
		rows = append(rows, []string{"o\\_pubkey", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VBool {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatBool(v1)
		}
		s += "]"
		rows = append(rows, []string{"v\\_bool", togokit.Escape(s)})
	}
	rows = append(rows, []string{"v\\_u8", hex.EncodeToString(a.VU8)})
	{
		s := ""
		s += "["
		for i1, v1 := range a.VI8 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatInt(int64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"v\\_i8", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VU16 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatUint(uint64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"v\\_u16", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VI16 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatInt(int64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"v\\_i16", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VU32 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatUint(uint64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"v\\_u32", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VI32 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatInt(int64(v1), 10)
		}
		s += "]"
		rows = append(rows, []string{"v\\_i32", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VU64 {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"v\\_u64", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VI64 {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatInt(v1, 10))
		}
		s += "]"
		rows = append(rows, []string{"v\\_i64", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VF32 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatFloat(float64(v1), 'g', -1, 32)
		}
		s += "]"
		rows = append(rows, []string{"v\\_f32", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VF64 {
			if i1 > 0 {
				s += ","
			}
			s += strconv.FormatFloat(v1, 'g', -1, 64)
		}
		s += "]"
		rows = append(rows, []string{"v\\_f64", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VString {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(v1)
		}
		s += "]"
		rows = append(rows, []string{"v\\_string", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VBytes {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(hex.EncodeToString(v1))
		}
		s += "]"
		rows = append(rows, []string{"v\\_bytes", togokit.Escape(s)})
	}
	{
		s := ""
		s += "["
		for i1, v1 := range a.VPubkey {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(string(v1))
		}
		s += "]"
		rows = append(rows, []string{"v\\_pubkey", togokit.Escape(s)})
	}
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *Recursive) rows() [][]string {
	var rows [][]string
	{
		s := ""
		s += "["
		for i1, v1 := range a.Children {
			if i1 > 0 {
				s += ","
			}
			s += v1.json()
		}
		s += "]"
		rows = append(rows, []string{"children", togokit.Escape(s)})
	}
	{
		s := ""
		if a.Parent == nil {
			s += "null"
		} else {
			s += (*a.Parent).json()
		}
		rows = append(rows, []string{"parent", togokit.Escape(s)})
	}
	rows = append(rows, []string{"a-b", strconv.FormatUint(uint64(a.AB), 10)})
	rows = append(rows, []string{"a\\_b", strconv.FormatUint(uint64(a.AB2), 10)})
	rows = append(rows, []string{"aB", strconv.FormatUint(uint64(a.AB3), 10)})
	return rows
}
