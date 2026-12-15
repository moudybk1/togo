package anchor_external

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
	accountWithGenericFields = togokit.NewStore()
	myAccounts = togokit.NewStore()
	packedAccounts = togokit.NewStore()
}

func TestInit(cur realm, t *testing.T) {
	resetStores()
	authority := caller

	// The accounts the instruction expects to find.
	myAccountKey := togokit.Seeds(authority)

	testing.SetRealm(testing.NewUserRealm(caller))
	Init(cross(cur))
	uassert.True(t, myAccounts.Has(myAccountKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { Init(cross(cur)) })
}

func TestTestCompilationDataAsParameterName(cur realm, t *testing.T) {
	resetStores()
	data := "00ff"
	signer := caller
	dataBytes := togokit.ParseHex(data, "data")
	_ = signer
	_ = dataBytes

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationDataAsParameterName(cross(cur), data)
}

func TestTestCompilationDefinedTypeParam(cur realm, t *testing.T) {
	resetStores()
	myAccountField := uint32(1)
	signer := caller
	myAccount := MyAccount{
		Field: myAccountField,
	}
	_ = signer
	_ = myAccount

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationDefinedTypeParam(cross(cur), myAccountField)
}

func TestTestCompilationEmptyComposite(cur realm, t *testing.T) {
	resetStores()
	signer := caller
	_ = signer

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationEmptyComposite(cross(cur))
}

func TestTestCompilationGenericTypes(cur realm, t *testing.T) {
	resetStores()
	accountWithGenericFieldKey := "s1"

	// The accounts the instruction expects to find.
	accountWithGenericField := &AccountWithGenericField{}
	accountWithGenericFields.Set(accountWithGenericFieldKey, accountWithGenericField)

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationGenericTypes(cross(cur), accountWithGenericFieldKey)
}

func TestTestCompilationInitializeWithToken2022(cur realm, t *testing.T) {
	resetStores()
	signer := caller
	_ = signer

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationInitializeWithToken2022(cross(cur))
}

func TestTestCompilationNoAccounts(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationNoAccounts(cross(cur))
}

func TestTestCompilationOnlyEmptyComposite(cur realm, t *testing.T) {
	resetStores()

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationOnlyEmptyComposite(cross(cur))
}

func TestTestCompilationPackedAccount(cur realm, t *testing.T) {
	resetStores()
	packedAccountKey := "s1"

	// The accounts the instruction expects to find.
	packedAccount := &PackedAccount{}
	packedAccounts.Set(packedAccountKey, packedAccount)

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationPackedAccount(cross(cur), packedAccountKey)
}

func TestTestCompilationReturnType(cur realm, t *testing.T) {
	resetStores()
	signer := caller
	_ = signer

	testing.SetRealm(testing.NewUserRealm(caller))
	TestCompilationReturnType(cross(cur))
}

func TestUpdate(cur realm, t *testing.T) {
	resetStores()
	value := uint32(1)
	authority := caller

	// The accounts the instruction expects to find.
	myAccountKey := togokit.Seeds(authority)
	myAccount := &MyAccount{}
	myAccounts.Set(myAccountKey, myAccount)

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { Update(cross(cur), value) })

	testing.SetRealm(testing.NewUserRealm(caller))
	Update(cross(cur), value)
	uassert.True(t, myAccounts.Has(myAccountKey))
}

func TestUpdateComposite(cur realm, t *testing.T) {
	resetStores()
	value := uint32(1)
	updateAuthority := caller

	// The accounts the instruction expects to find.
	updateMyAccountKey := togokit.Seeds(updateAuthority)
	updateMyAccount := &MyAccount{}
	myAccounts.Set(updateMyAccountKey, updateMyAccount)

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { UpdateComposite(cross(cur), value) })

	testing.SetRealm(testing.NewUserRealm(caller))
	UpdateComposite(cross(cur), value)
	uassert.True(t, myAccounts.Has(updateMyAccountKey))
}

func TestUpdateNonInstructionComposite(cur realm, t *testing.T) {
	resetStores()
	value := uint32(1)
	nonInstructionUpdateAuthority := caller

	// The accounts the instruction expects to find.
	nonInstructionUpdateMyAccountKey := togokit.Seeds(nonInstructionUpdateAuthority)
	nonInstructionUpdateMyAccount := &MyAccount{}
	myAccounts.Set(nonInstructionUpdateMyAccountKey, nonInstructionUpdateMyAccount)

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { UpdateNonInstructionComposite(cross(cur), value) })

	testing.SetRealm(testing.NewUserRealm(caller))
	UpdateNonInstructionComposite(cross(cur), value)
	uassert.True(t, myAccounts.Has(nonInstructionUpdateMyAccountKey))
}

func TestUpdateNonInstructionComposite2(cur realm, t *testing.T) {
	resetStores()
	value := uint32(1)
	nonInstructionUpdateWithDifferentIdentAuthority := caller

	// The accounts the instruction expects to find.
	nonInstructionUpdateWithDifferentIdentMyAccountKey := togokit.Seeds(nonInstructionUpdateWithDifferentIdentAuthority)
	nonInstructionUpdateWithDifferentIdentMyAccount := &MyAccount{}
	myAccounts.Set(nonInstructionUpdateWithDifferentIdentMyAccountKey, nonInstructionUpdateWithDifferentIdentMyAccount)

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { UpdateNonInstructionComposite2(cross(cur), value) })

	testing.SetRealm(testing.NewUserRealm(caller))
	UpdateNonInstructionComposite2(cross(cur), value)
	uassert.True(t, myAccounts.Has(nonInstructionUpdateWithDifferentIdentMyAccountKey))
}

func TestUpdateWithOptional(cur realm, t *testing.T) {
	resetStores()
	value := uint32(1)
	optionalAccount := testutils.TestAddress("user2").String()
	authority := caller

	// The accounts the instruction expects to find.
	myAccountKey := togokit.Seeds(authority)
	myAccount := &MyAccount{}
	myAccounts.Set(myAccountKey, myAccount)
	optionalAccountAddress := address(optionalAccount)
	_ = optionalAccountAddress

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { UpdateWithOptional(cross(cur), value, optionalAccount) })

	testing.SetRealm(testing.NewUserRealm(caller))
	UpdateWithOptional(cross(cur), value, optionalAccount)
	uassert.True(t, myAccounts.Has(myAccountKey))
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# External\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	accountWithGenericFields.Set(key, &AccountWithGenericField{})
	uassert.True(t, strings.Contains(Render("accountWithGenericFields"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("accountWithGenericFields/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetAccountWithGenericField(key), "{"))
	uassert.Equal(t, "null", GetAccountWithGenericField("missing"))

	myAccounts.Set(key, &MyAccount{})
	uassert.True(t, strings.Contains(Render("myAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("myAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetMyAccount(key), "{"))
	uassert.Equal(t, "null", GetMyAccount("missing"))

	packedAccounts.Set(key, &PackedAccount{})
	uassert.True(t, strings.Contains(Render("packedAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("packedAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetPackedAccount(key), "{"))
	uassert.Equal(t, "null", GetPackedAccount("missing"))
}
