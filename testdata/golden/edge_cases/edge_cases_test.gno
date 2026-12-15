package edge_cases

import (
	"strings"
	"testing"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

var (
	caller   = testutils.TestAddress("caller")
	stranger = testutils.TestAddress("stranger")
)

func resetStores() {
	vaultAccounts = togokit.NewStore()
	items = togokit.NewStore()
	keyeds = togokit.NewStore()
	recursives = togokit.NewStore()
}

func TestCreateVault(cur realm, t *testing.T) {
	resetStores()
	amount := uint64(1)
	authority := caller

	// The accounts the instruction expects to find.
	vaultKey := togokit.Seeds("vault", authority)

	testing.SetRealm(testing.NewUserRealm(caller))
	CreateVault(cross(cur), amount)
	uassert.True(t, vaultAccounts.Has(vaultKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { CreateVault(cross(cur), amount) })
}

func TestVault(cur realm, t *testing.T) {
	resetStores()
	authority := caller

	// The accounts the instruction expects to find.
	vaultKey := togokit.Seeds("vault", authority)
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	vault.Authority = authority

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { Vault(cross(cur)) })

	testing.SetRealm(testing.NewUserRealm(caller))
	Vault(cross(cur))
	uassert.True(t, vaultAccounts.Has(vaultKey))
}

func TestAllTypes(cur realm, t *testing.T) {
	resetStores()
	aBool := true
	au8 := uint8(1)
	ai8 := int8(2)
	au16 := uint16(3)
	ai16 := int16(4)
	au32 := uint32(5)
	ai32 := int32(6)
	au64 := uint64(7)
	ai64 := int64(8)
	af32 := float32(9)
	af64 := float64(10)
	aString := "s11"
	aBytes := "00ff"
	aPubkey := testutils.TestAddress("user12").String()
	oBoolSet := true
	oBool := true
	ou8Set := true
	ou8 := uint8(13)
	oi8Set := true
	oi8 := int8(14)
	ou16Set := true
	ou16 := uint16(15)
	oi16Set := true
	oi16 := int16(16)
	ou32Set := true
	ou32 := uint32(17)
	oi32Set := true
	oi32 := int32(18)
	ou64Set := true
	ou64 := uint64(19)
	oi64Set := true
	oi64 := int64(20)
	of32Set := true
	of32 := float32(21)
	of64Set := true
	of64 := float64(22)
	oStringSet := true
	oString := "s23"
	oBytesSet := true
	oBytes := "00ff"
	oPubkeySet := true
	oPubkey := testutils.TestAddress("user24").String()
	vBool := "true,false"
	vu8 := "00ff"
	vi8 := "-1,2"
	vu16 := "1,2"
	vi16 := "-1,2"
	vu32 := "1,2"
	vi32 := "-1,2"
	vu64 := "1,2"
	vi64 := "-1,2"
	vf32 := []float32(nil)
	vf64 := []float64(nil)
	vString := "a,b"
	vBytes := [][]byte(nil)
	vPubkey := testutils.TestAddress("user25").String()
	authority := caller
	aBytesBytes := togokit.ParseHex(aBytes, "aBytes")
	aPubkeyAddress := togokit.ParseAddress(aPubkey, "aPubkey")
	var oBoolOpt *bool // nil unless oBoolSet
	if oBoolSet {
		v := oBool
		oBoolOpt = &v
	}
	var ou8Opt *uint8 // nil unless ou8Set
	if ou8Set {
		v := ou8
		ou8Opt = &v
	}
	var oi8Opt *int8 // nil unless oi8Set
	if oi8Set {
		v := oi8
		oi8Opt = &v
	}
	var ou16Opt *uint16 // nil unless ou16Set
	if ou16Set {
		v := ou16
		ou16Opt = &v
	}
	var oi16Opt *int16 // nil unless oi16Set
	if oi16Set {
		v := oi16
		oi16Opt = &v
	}
	var ou32Opt *uint32 // nil unless ou32Set
	if ou32Set {
		v := ou32
		ou32Opt = &v
	}
	var oi32Opt *int32 // nil unless oi32Set
	if oi32Set {
		v := oi32
		oi32Opt = &v
	}
	var ou64Opt *uint64 // nil unless ou64Set
	if ou64Set {
		v := ou64
		ou64Opt = &v
	}
	var oi64Opt *int64 // nil unless oi64Set
	if oi64Set {
		v := oi64
		oi64Opt = &v
	}
	var of32Opt *float32 // nil unless of32Set
	if of32Set {
		v := of32
		of32Opt = &v
	}
	var of64Opt *float64 // nil unless of64Set
	if of64Set {
		v := of64
		of64Opt = &v
	}
	var oStringOpt *string // nil unless oStringSet
	if oStringSet {
		v := oString
		oStringOpt = &v
	}
	var oBytesOpt *[]byte // nil unless oBytesSet
	if oBytesSet {
		v := togokit.ParseHex(oBytes, "oBytes")
		oBytesOpt = &v
	}
	var oPubkeyOpt *address // nil unless oPubkeySet
	if oPubkeySet {
		v := togokit.ParseAddress(oPubkey, "oPubkey")
		oPubkeyOpt = &v
	}
	vBoolList := togokit.ParseCSVBool(vBool, "vBool")
	vu8Bytes := togokit.ParseHex(vu8, "vu8")
	var vi8List []int8
	for _, v := range togokit.ParseCSVInt(vi8, "vi8", 8) {
		vi8List = append(vi8List, int8(v))
	}
	var vu16List []uint16
	for _, v := range togokit.ParseCSVUint(vu16, "vu16", 16) {
		vu16List = append(vu16List, uint16(v))
	}
	var vi16List []int16
	for _, v := range togokit.ParseCSVInt(vi16, "vi16", 16) {
		vi16List = append(vi16List, int16(v))
	}
	var vu32List []uint32
	for _, v := range togokit.ParseCSVUint(vu32, "vu32", 32) {
		vu32List = append(vu32List, uint32(v))
	}
	var vi32List []int32
	for _, v := range togokit.ParseCSVInt(vi32, "vi32", 32) {
		vi32List = append(vi32List, int32(v))
	}
	vu64List := togokit.ParseCSVUint(vu64, "vu64", 64)
	vi64List := togokit.ParseCSVInt(vi64, "vi64", 64)
	vStringList := togokit.ParseCSVString(vString, "vString")
	vPubkeyList := togokit.ParseCSVAddress(vPubkey, "vPubkey")
	_ = authority
	_ = aBytesBytes
	_ = aPubkeyAddress
	_ = oBoolOpt
	_ = ou8Opt
	_ = oi8Opt
	_ = ou16Opt
	_ = oi16Opt
	_ = ou32Opt
	_ = oi32Opt
	_ = ou64Opt
	_ = oi64Opt
	_ = of32Opt
	_ = of64Opt
	_ = oStringOpt
	_ = oBytesOpt
	_ = oPubkeyOpt
	_ = vBoolList
	_ = vu8Bytes
	_ = vi8List
	_ = vu16List
	_ = vi16List
	_ = vu32List
	_ = vi32List
	_ = vu64List
	_ = vi64List
	_ = vStringList
	_ = vPubkeyList

	testing.SetRealm(testing.NewUserRealm(caller))
	AllTypes(cross(cur), aBool, au8, ai8, au16, ai16, au32, ai32, au64, ai64, af32, af64, aString, aBytes, aPubkey, oBoolSet, oBool, ou8Set, ou8, oi8Set, oi8, ou16Set, ou16, oi16Set, oi16, ou32Set, ou32, oi32Set, oi32, ou64Set, ou64, oi64Set, oi64, of32Set, of32, of64Set, of64, oStringSet, oString, oBytesSet, oBytes, oPubkeySet, oPubkey, vBool, vu8, vi8, vu16, vi16, vu32, vi32, vu64, vi64, vf32, vf64, vString, vBytes, vPubkey)
}

func TestType(cur realm, t *testing.T) {
	resetStores()
	address_ := testutils.TestAddress("user1").String()
	range_ := uint8(2)
	cur_ := "s3"
	string_ := "s4"
	togokitArg := uint64(5)
	strconvArg := true
	len_ := int8(6)
	vArg := "00ff"
	tArg := uint16(7)
	iArg := int64(8)
	resultArg := true
	vaults := uint32(9)
	realm_ := testutils.TestAddress("user10").String()
	cross_ := testutils.TestAddress("user11").String()
	func_ := caller
	address_Address := togokit.ParseAddress(address_, "address_")
	vArgBytes := togokit.ParseHex(vArg, "vArg")

	// The accounts the instruction expects to find.
	realm_Address := address(realm_)
	cross_Address := address(cross_)
	_ = func_
	_ = address_Address
	_ = vArgBytes
	_ = realm_Address
	_ = cross_Address

	testing.SetRealm(testing.NewUserRealm(caller))
	Type(cross(cur), address_, range_, cur_, string_, togokitArg, strconvArg, len_, vArg, tArg, iArg, resultArg, vaults, realm_, cross_)
}

func TestXFuncInitPanicPwned(cur realm, t *testing.T) {
	resetStores()
	xFuncInitPanicPwned := "s1"
	n := uint8(2)
	n1st := uint8(3)
	x := uint8(4)
	xFuncInitPanicPwnedAccount := caller
	_ = xFuncInitPanicPwnedAccount

	testing.SetRealm(testing.NewUserRealm(caller))
	XFuncInitPanicPwned(cross(cur), xFuncInitPanicPwned, n, n1st, x)
}

func TestRenderInstructionFunc(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	RenderInstruction(cross(cur))
}

func TestTestRenderInstruction(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	TestRenderInstruction(cross(cur))
}

func TestMain(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	Main(cross(cur))
}

func TestNewItem(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	NewItem(cross(cur))
}

func TestGetVault(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	GetVault(cross(cur))
}

func TestCaller(cur realm, t *testing.T) {
	resetStores()
	strangerArg := uint8(1)
	callerAccount := caller
	_ = callerAccount

	testing.SetRealm(testing.NewUserRealm(caller))
	Caller(cross(cur), strangerArg)
}

func TestNestedArgs(cur realm, t *testing.T) {
	resetStores()
	paramsInnerId := uint64(1)
	paramsInnerAliasSet := true
	paramsInnerAlias := uint32(2)
	paramsSide := uint8(0)
	paramsHash := "00ff"
	paramsList := "-1,2"
	tag := [4]uint8{}
	authority := caller
	var paramsInnerAliasOpt *uint32 // nil unless paramsInnerAliasSet
	if paramsInnerAliasSet {
		v := paramsInnerAlias
		paramsInnerAliasOpt = &v
	}
	paramsInner := Inner{
		Id:    paramsInnerId,
		Alias: paramsInnerAliasOpt,
	}
	if paramsSide >= 4 {
		panic(togokit.ErrInvalidArg.With("paramsSide: Side must be less than 4"))
	}
	paramsSideValue := Side(paramsSide)
	paramsHashBytes := togokit.ParseHex(paramsHash, "paramsHash")
	var paramsListList []int16
	for _, v := range togokit.ParseCSVInt(paramsList, "paramsList", 16) {
		paramsListList = append(paramsListList, int16(v))
	}
	params := Params{
		Inner: paramsInner,
		Side:  paramsSideValue,
		Hash:  paramsHashBytes,
		List:  paramsListList,
	}

	// The accounts the instruction expects to find.
	itemKey := togokit.Seeds(params.Inner.Id, uint8(params.Side), params.Hash, tag[:])
	item := &Item{}
	items.Set(itemKey, item)
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	NestedArgs(cross(cur), paramsInnerId, paramsInnerAliasSet, paramsInnerAlias, paramsSide, paramsHash, paramsList, tag)
	uassert.True(t, items.Has(itemKey))
}

func TestStructLists(cur realm, t *testing.T) {
	resetStores()
	itemsArg := []Item(nil)
	maybe := (*Inner)(nil)
	grid := [3][2]uint16{}
	wide := Wide{}
	authority := caller
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	StructLists(cross(cur), itemsArg, maybe, grid, wide)
}

func TestUnsupported(cur realm, t *testing.T) {
	resetStores()
	ok := uint8(1)
	authority := caller
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	Unsupported(cross(cur), ok)
}

func TestFixed(cur realm, t *testing.T) {
	resetStores()

	// Refused for everyone until the g1 address of the signer is set.
	testing.SetRealm(testing.NewUserRealm(caller))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { Fixed(cross(cur)) })
}

func TestFixedGno(cur realm, t *testing.T) {
	resetStores()
	admin := address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5")
	_ = admin

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { FixedGno(cross(cur)) })

	testing.SetRealm(testing.NewUserRealm(address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5")))
	FixedGno(cross(cur))
}

func TestTransfer(cur realm, t *testing.T) {
	resetStores()
	fromKey := "s1"
	from := testutils.TestAddress("user2").String()
	to := testutils.TestAddress("user3").String()
	payer := caller
	owner := caller

	// The accounts the instruction expects to find.
	fromAddress := address(from)
	toAddress := address(to)
	_ = payer
	_ = owner
	_ = fromAddress
	_ = toAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	Transfer(cross(cur), fromKey, from, to)
}

func TestGroups(cur realm, t *testing.T) {
	resetStores()
	vaultKey := ""
	commonAuthority := caller

	// The accounts the instruction expects to find.
	commonVaultKey := togokit.Seeds("ff00", commonAuthority)
	commonVault := &VaultAccount{}
	vaultAccounts.Set(commonVaultKey, commonVault)
	commonVault.Authority = commonAuthority
	commonDeepVaultKey := togokit.Seeds(commonAuthority)
	commonDeepVault := &VaultAccount{}
	vaultAccounts.Set(commonDeepVaultKey, commonDeepVault)

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { Groups(cross(cur), vaultKey) })

	testing.SetRealm(testing.NewUserRealm(caller))
	Groups(cross(cur), vaultKey)
	uassert.True(t, vaultAccounts.Has(commonDeepVaultKey))
}

func TestSelfSeed(cur realm, t *testing.T) {
	resetStores()
	vaultKey := "s1"
	authority := caller

	// The accounts the instruction expects to find.
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	itemKey := togokit.Seeds(vaultKey, vault.Owner)
	item := &Item{}
	items.Set(itemKey, item)
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	SelfSeed(cross(cur), vaultKey)
	uassert.True(t, vaultAccounts.Has(vaultKey))
}

func TestCycle(cur realm, t *testing.T) {
	resetStores()
	itemKey := "s1"

	// The accounts the instruction expects to find.
	item := &Item{}
	items.Set(itemKey, item)
	vaultKey := togokit.Seeds(itemKey)
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)

	testing.SetRealm(testing.NewUserRealm(caller))
	Cycle(cross(cur), itemKey)
}

func TestChildOf(cur realm, t *testing.T) {
	resetStores()
	missing := testutils.TestAddress("user1").String()

	// The accounts the instruction expects to find.
	missingAddress := address(missing)
	vaultKey := togokit.Seeds("A")
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	itemKey := togokit.Seeds(vaultKey)
	item := &Item{}
	items.Set(itemKey, item)
	vault.Item = address(itemKey)
	_ = missingAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	ChildOf(cross(cur), missing)
}

func TestSignedVault(cur realm, t *testing.T) {
	resetStores()
	vaultKey := string(caller)
	authority := caller

	// The accounts the instruction expects to find.
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	_ = authority

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { SignedVault(cross(cur), vaultKey) })

	testing.SetRealm(testing.NewUserRealm(caller))
	SignedVault(cross(cur), vaultKey)
	uassert.True(t, vaultAccounts.Has(vaultKey))
}

func TestOptionalSigner(cur realm, t *testing.T) {
	resetStores()
	vaultKey := "s1"
	delegate := caller

	// The accounts the instruction expects to find.
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	_ = delegate

	testing.SetRealm(testing.NewUserRealm(caller))
	OptionalSigner(cross(cur), vaultKey)
	uassert.True(t, vaultAccounts.Has(vaultKey))
}

func TestPdaSigner(cur realm, t *testing.T) {
	resetStores()
	router := caller
	_ = router

	testing.SetRealm(testing.NewUserRealm(caller))
	PdaSigner(cross(cur))
}

func TestForeignPda(cur realm, t *testing.T) {
	resetStores()
	authority := caller

	// The accounts the instruction expects to find.
	vaultKey := togokit.Seeds("vault", authority)
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	ticketKey := togokit.Seeds("ticket")
	_ = ticketKey

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { ForeignPda(cross(cur)) })

	testing.SetRealm(testing.NewUserRealm(caller))
	ForeignPda(cross(cur))
	uassert.True(t, vaultAccounts.Has(vaultKey))
}

func TestFixedVault(cur realm, t *testing.T) {
	resetStores()
	authority := caller

	// The accounts the instruction expects to find.
	vaultKey := togokit.Seeds("So11111111111111111111111111111111111111112")
	vault := &VaultAccount{}
	vaultAccounts.Set(vaultKey, vault)
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	FixedVault(cross(cur))
	uassert.True(t, vaultAccounts.Has(vaultKey))
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# EdgeCases\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	vaultAccounts.Set(key, &VaultAccount{})
	uassert.True(t, strings.Contains(Render("vaultAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("vaultAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetVaultAccount(key), "{"))
	uassert.Equal(t, "null", GetVaultAccount("missing"))

	items.Set(key, &Item{})
	uassert.True(t, strings.Contains(Render("items"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("items/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetItem(key), "{"))
	uassert.Equal(t, "null", GetItem("missing"))

	keyeds.Set(key, &Keyed{})
	uassert.True(t, strings.Contains(Render("keyeds"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("keyeds/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetKeyed(key), "{"))
	uassert.Equal(t, "null", GetKeyed("missing"))

	recursives.Set(key, &Recursive{})
	uassert.True(t, strings.Contains(Render("recursives"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("recursives/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetRecursive(key), "{"))
	uassert.Equal(t, "null", GetRecursive("missing"))
}
