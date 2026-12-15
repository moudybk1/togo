package anchor_idl

import (
	"strings"
	"testing"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

var (
	caller   = testutils.TestAddress("caller")
	stranger = testutils.TestAddress("stranger")
)

func resetStores() {
	accountAndEventFieldAccounts = togokit.NewStore()
	accountWithExternalFields = togokit.NewStore()
	accountWithNonAnchorExternalFields = togokit.NewStore()
	aliasAccounts = togokit.NewStore()
	boxedAccounts = togokit.NewStore()
	enumAccounts = togokit.NewStore()
	fullPathAccounts = togokit.NewStore()
	genericAccounts = togokit.NewStore()
	genericAccountCustomStructs = togokit.NewStore()
	primitiveAccounts = togokit.NewStore()
	simpleAccounts = togokit.NewStore()
	structAccounts = togokit.NewStore()
	unsizedAccounts = togokit.NewStore()
	zcAccounts = togokit.NewStore()
	zcUnsafeAccounts = togokit.NewStore()
}

func TestAccountAndEventArgAndField(cur realm, t *testing.T) {
	resetStores()
	accountSimpleAccountFieldName := uint8(1)
	accountSimpleEventFieldName := uint8(2)
	accountArg := testutils.TestAddress("user3").String()
	accountSimpleAccount := SimpleAccount{
		FieldName: accountSimpleAccountFieldName,
	}
	accountSimpleEvent := SimpleEvent{
		FieldName: accountSimpleEventFieldName,
	}
	account := AccountAndEventFieldAccount{
		SimpleAccount: accountSimpleAccount,
		SimpleEvent:   accountSimpleEvent,
	}

	// The accounts the instruction expects to find.
	accountArgAddress := address(accountArg)
	_ = account
	_ = accountArgAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	AccountAndEventArgAndField(cross(cur), accountSimpleAccountFieldName, accountSimpleEventFieldName, accountArg)
}

func TestBoxed(cur realm, t *testing.T) {
	resetStores()
	u8 := uint8(1)
	u8Array := [8]uint8{}
	definedU8 := uint8(2)
	definedU16 := uint16(3)
	definedU32 := uint32(4)
	definedU64 := uint64(5)
	externalSomeField := uint8(6)
	externalNonAnchorActivatedAtSet := true
	externalNonAnchorActivatedAt := uint64(7)
	account := testutils.TestAddress("user8").String()
	defined := IdlNamedStruct{
		U8:  definedU8,
		U16: definedU16,
		U32: definedU32,
		U64: definedU64,
	}
	external := MyStruct{
		SomeField: externalSomeField,
	}
	var externalNonAnchorActivatedAtOpt *uint64 // nil unless externalNonAnchorActivatedAtSet
	if externalNonAnchorActivatedAtSet {
		v := externalNonAnchorActivatedAt
		externalNonAnchorActivatedAtOpt = &v
	}
	externalNonAnchor := Feature{
		ActivatedAt: externalNonAnchorActivatedAtOpt,
	}

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = defined
	_ = external
	_ = externalNonAnchor
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	Boxed(cross(cur), u8, u8Array, definedU8, definedU16, definedU32, definedU64, externalSomeField, externalNonAnchorActivatedAtSet, externalNonAnchorActivatedAt, account)
}

func TestEmpty(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	Empty(cross(cur))
}

func TestEnm(cur realm, t *testing.T) {
	resetStores()
	account := testutils.TestAddress("user1").String()

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	Enm(cross(cur), account)
}

func TestExternal(cur realm, t *testing.T) {
	resetStores()
	myStructSomeField := uint8(1)
	account := testutils.TestAddress("user2").String()
	myStruct := MyStruct{
		SomeField: myStructSomeField,
	}

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = myStruct
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	External(cross(cur), myStructSomeField, account)
}

func TestExternalNonAnchor(cur realm, t *testing.T) {
	resetStores()
	featureActivatedAtSet := true
	featureActivatedAt := uint64(1)
	account := testutils.TestAddress("user2").String()
	var featureActivatedAtOpt *uint64 // nil unless featureActivatedAtSet
	if featureActivatedAtSet {
		v := featureActivatedAt
		featureActivatedAtOpt = &v
	}
	feature := Feature{
		ActivatedAt: featureActivatedAtOpt,
	}

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = feature
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	ExternalNonAnchor(cross(cur), featureActivatedAtSet, featureActivatedAt, account)
}

func TestFullPath(cur realm, t *testing.T) {
	resetStores()
	namedStructU8 := uint8(1)
	namedStructU16 := uint16(2)
	namedStructU32 := uint32(3)
	namedStructU64 := uint64(4)
	someModuleNamedStructData := uint8(5)
	account := testutils.TestAddress("user6").String()
	namedStruct := IdlNamedStruct{
		U8:  namedStructU8,
		U16: namedStructU16,
		U32: namedStructU32,
		U64: namedStructU64,
	}
	someModuleNamedStruct := IdlSomeModuleNamedStruct{
		Data: someModuleNamedStructData,
	}

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = namedStruct
	_ = someModuleNamedStruct
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	FullPath(cross(cur), namedStructU8, namedStructU16, namedStructU32, namedStructU64, someModuleNamedStructData, account)
}

func TestGeneric(cur realm, t *testing.T) {
	resetStores()
	signer := caller

	// The accounts the instruction expects to find.
	myAccountKey := togokit.Seeds("generic", signer)
	_ = myAccountKey

	testing.SetRealm(testing.NewUserRealm(caller))
	Generic(cross(cur))
}

func TestGenericCustomStruct(cur realm, t *testing.T) {
	resetStores()
	signer := caller

	// The accounts the instruction expects to find.
	myAccountKey := togokit.Seeds("genericCustomStruct", signer)
	_ = myAccountKey

	testing.SetRealm(testing.NewUserRealm(caller))
	GenericCustomStruct(cross(cur))
}

func TestNoCaseConversion(cur realm, t *testing.T) {
	resetStores()
	fieldName := uint8(1)
	caseConversionAccount := caller
	payer := caller
	_ = caseConversionAccount
	_ = payer

	testing.SetRealm(testing.NewUserRealm(caller))
	NoCaseConversion(cross(cur), fieldName)
}

func TestNonZeroTypes(cur realm, t *testing.T) {
	resetStores()
	nonZeroU8 := uint8(1)
	nonZeroI64 := int64(2)
	fieldsNonZeroU8 := uint8(3)
	fieldsNonZeroI64 := int64(4)
	fieldsOptionNonZeroU32Set := true
	fieldsOptionNonZeroU32 := uint32(5)
	var fieldsOptionNonZeroU32Opt *uint32 // nil unless fieldsOptionNonZeroU32Set
	if fieldsOptionNonZeroU32Set {
		v := fieldsOptionNonZeroU32
		fieldsOptionNonZeroU32Opt = &v
	}
	fields := NonZeroFields{
		NonZeroU8:        fieldsNonZeroU8,
		NonZeroI64:       fieldsNonZeroI64,
		OptionNonZeroU32: fieldsOptionNonZeroU32Opt,
	}
	_ = fields

	testing.SetRealm(testing.NewUserRealm(caller))
	NonZeroTypes(cross(cur), nonZeroU8, nonZeroI64, fieldsNonZeroU8, fieldsNonZeroI64, fieldsOptionNonZeroU32Set, fieldsOptionNonZeroU32)
}

func TestPrimitiveTypes(cur realm, t *testing.T) {
	resetStores()
	bool_ := true
	i8 := int8(1)
	i16 := int16(2)
	i32 := int32(3)
	i64 := int64(4)
	u8 := uint8(5)
	u16 := uint16(6)
	u32 := uint32(7)
	u64 := uint64(8)
	f32 := float32(9)
	f64 := float64(10)
	pubkey := testutils.TestAddress("user11").String()
	account := testutils.TestAddress("user12").String()
	pubkeyAddress := togokit.ParseAddress(pubkey, "pubkey")

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = pubkeyAddress
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	PrimitiveTypes(cross(cur), bool_, i8, i16, i32, i64, u8, u16, u32, u64, f32, f64, pubkey, account)
}

func TestReturnType(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	ReturnType(cross(cur))
}

func TestStrct(cur realm, t *testing.T) {
	resetStores()
	namedU8 := uint8(1)
	namedU16 := uint16(2)
	namedU32 := uint32(3)
	namedU64 := uint64(4)
	tupleField0 := uint64(5)
	tupleField1 := "s6"
	account := testutils.TestAddress("user7").String()
	unit := UnitStruct{}
	named := IdlNamedStruct{
		U8:  namedU8,
		U16: namedU16,
		U32: namedU32,
		U64: namedU64,
	}
	tuple := TupleStruct{
		Field0: tupleField0,
		Field1: tupleField1,
	}

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = unit
	_ = named
	_ = tuple
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	Strct(cross(cur), namedU8, namedU16, namedU32, namedU64, tupleField0, tupleField1, account)
}

func TestTestCompilation(cur realm, t *testing.T) {
	resetStores()
	account := testutils.TestAddress("user1").String()
	zcAccountKey := "s2"
	zcUnsafeAccountKey := "s3"
	external := testutils.TestAddress("user4").String()
	tokenAccount := testutils.TestAddress("user5").String()
	mintAccount := testutils.TestAddress("user6").String()
	tokenInterfaceAccount := testutils.TestAddress("user7").String()
	mintInterfaceAccount := testutils.TestAddress("user8").String()
	tokenInterface := testutils.TestAddress("user9").String()
	compositeAccount := testutils.TestAddress("user10").String()

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	zcAccount := &ZcAccount{}
	zcAccounts.Set(zcAccountKey, zcAccount)
	zcUnsafeAccount := &ZcUnsafeAccount{}
	zcUnsafeAccounts.Set(zcUnsafeAccountKey, zcUnsafeAccount)
	externalAddress := address(external)
	tokenAccountAddress := address(tokenAccount)
	mintAccountAddress := address(mintAccount)
	tokenInterfaceAccountAddress := address(tokenInterfaceAccount)
	mintInterfaceAccountAddress := address(mintInterfaceAccount)
	tokenInterfaceAddress := address(tokenInterface)
	compositeAccountAddress := address(compositeAccount)
	_ = accountAddress
	_ = externalAddress
	_ = tokenAccountAddress
	_ = mintAccountAddress
	_ = tokenInterfaceAccountAddress
	_ = mintInterfaceAccountAddress
	_ = tokenInterfaceAddress
	_ = compositeAccountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilation(cross(cur), account, zcAccountKey, zcUnsafeAccountKey, external, tokenAccount, mintAccount, tokenInterfaceAccount, mintInterfaceAccount, tokenInterface, compositeAccount)
}

func TestTypeAlias(cur realm, t *testing.T) {
	resetStores()
	aliasU8 := uint8(1)
	aliasU8Array := [8]uint8{}
	aliasStructU8 := uint8(2)
	aliasStructU16 := uint16(3)
	aliasStructU32 := uint32(4)
	aliasStructU64 := uint64(5)
	aliasVecString := "a,b"
	aliasOptionVecPubkey := []*address(nil)
	aliasGenericConst := [4]uint32{}
	aliasMultipleGenericsMixed := [][2]bool(nil)
	aliasExternal := int64(6)
	account := testutils.TestAddress("user7").String()
	aliasStruct := IdlNamedStruct{
		U8:  aliasStructU8,
		U16: aliasStructU16,
		U32: aliasStructU32,
		U64: aliasStructU64,
	}
	aliasVecStringList := togokit.ParseCSVString(aliasVecString, "aliasVecString")

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = aliasStruct
	_ = aliasVecStringList
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	TypeAlias(cross(cur), aliasU8, aliasU8Array, aliasStructU8, aliasStructU16, aliasStructU32, aliasStructU64, aliasVecString, aliasOptionVecPubkey, aliasGenericConst, aliasMultipleGenericsMixed, aliasExternal, account)
}

func TestUnsizedTypes(cur realm, t *testing.T) {
	resetStores()
	string_ := "s1"
	bytes := "00ff"
	account := testutils.TestAddress("user2").String()
	bytesBytes := togokit.ParseHex(bytes, "bytes")

	// The accounts the instruction expects to find.
	accountAddress := address(account)
	_ = bytesBytes
	_ = accountAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	UnsizedTypes(cross(cur), string_, bytes, account)
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# Idl\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	accountAndEventFieldAccounts.Set(key, &AccountAndEventFieldAccount{})
	uassert.True(t, strings.Contains(Render("accountAndEventFieldAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("accountAndEventFieldAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetAccountAndEventFieldAccount(key), "{"))
	uassert.Equal(t, "null", GetAccountAndEventFieldAccount("missing"))

	accountWithExternalFields.Set(key, &AccountWithExternalField{})
	uassert.True(t, strings.Contains(Render("accountWithExternalFields"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("accountWithExternalFields/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetAccountWithExternalField(key), "{"))
	uassert.Equal(t, "null", GetAccountWithExternalField("missing"))

	accountWithNonAnchorExternalFields.Set(key, &AccountWithNonAnchorExternalField{})
	uassert.True(t, strings.Contains(Render("accountWithNonAnchorExternalFields"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("accountWithNonAnchorExternalFields/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetAccountWithNonAnchorExternalField(key), "{"))
	uassert.Equal(t, "null", GetAccountWithNonAnchorExternalField("missing"))

	aliasAccounts.Set(key, &AliasAccount{})
	uassert.True(t, strings.Contains(Render("aliasAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("aliasAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetAliasAccount(key), "{"))
	uassert.Equal(t, "null", GetAliasAccount("missing"))

	boxedAccounts.Set(key, &BoxedAccount{})
	uassert.True(t, strings.Contains(Render("boxedAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("boxedAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetBoxedAccount(key), "{"))
	uassert.Equal(t, "null", GetBoxedAccount("missing"))

	enumAccounts.Set(key, &EnumAccount{})
	uassert.True(t, strings.Contains(Render("enumAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("enumAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetEnumAccount(key), "{"))
	uassert.Equal(t, "null", GetEnumAccount("missing"))

	fullPathAccounts.Set(key, &FullPathAccount{})
	uassert.True(t, strings.Contains(Render("fullPathAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("fullPathAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetFullPathAccount(key), "{"))
	uassert.Equal(t, "null", GetFullPathAccount("missing"))

	genericAccounts.Set(key, &GenericAccount{})
	uassert.True(t, strings.Contains(Render("genericAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("genericAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetGenericAccount(key), "{"))
	uassert.Equal(t, "null", GetGenericAccount("missing"))

	genericAccountCustomStructs.Set(key, &GenericAccountCustomStruct{})
	uassert.True(t, strings.Contains(Render("genericAccountCustomStructs"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("genericAccountCustomStructs/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetGenericAccountCustomStruct(key), "{"))
	uassert.Equal(t, "null", GetGenericAccountCustomStruct("missing"))

	primitiveAccounts.Set(key, &PrimitiveAccount{})
	uassert.True(t, strings.Contains(Render("primitiveAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("primitiveAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetPrimitiveAccount(key), "{"))
	uassert.Equal(t, "null", GetPrimitiveAccount("missing"))

	simpleAccounts.Set(key, &SimpleAccount{})
	uassert.True(t, strings.Contains(Render("simpleAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("simpleAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetSimpleAccount(key), "{"))
	uassert.Equal(t, "null", GetSimpleAccount("missing"))

	structAccounts.Set(key, &StructAccount{})
	uassert.True(t, strings.Contains(Render("structAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("structAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetStructAccount(key), "{"))
	uassert.Equal(t, "null", GetStructAccount("missing"))

	unsizedAccounts.Set(key, &UnsizedAccount{})
	uassert.True(t, strings.Contains(Render("unsizedAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("unsizedAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetUnsizedAccount(key), "{"))
	uassert.Equal(t, "null", GetUnsizedAccount("missing"))

	zcAccounts.Set(key, &ZcAccount{})
	uassert.True(t, strings.Contains(Render("zcAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("zcAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetZcAccount(key), "{"))
	uassert.Equal(t, "null", GetZcAccount("missing"))

	zcUnsafeAccounts.Set(key, &ZcUnsafeAccount{})
	uassert.True(t, strings.Contains(Render("zcUnsafeAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("zcUnsafeAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetZcUnsafeAccount(key), "{"))
	uassert.Equal(t, "null", GetZcUnsafeAccount("missing"))
}
