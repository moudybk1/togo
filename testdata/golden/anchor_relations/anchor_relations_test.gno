package anchor_relations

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
	myAccounts = togokit.NewStore()
}

func TestInitBase(cur realm, t *testing.T) {
	resetStores()
	myAccount := caller

	// The accounts the instruction expects to find.
	accountKey := togokit.Seeds("seed")
	_ = myAccount
	_ = accountKey

	testing.SetRealm(testing.NewUserRealm(caller))
	InitBase(cross(cur))
}

func TestTestRelation(cur realm, t *testing.T) {
	resetStores()
	myAccountKey := "s1"
	nestedMyAccountKey := "s2"

	// The accounts the instruction expects to find.
	myAccount := &MyAccount{}
	myAccounts.Set(myAccountKey, myAccount)
	accountKey := togokit.Seeds("seed")
	nestedMyAccount := &MyAccount{}
	myAccounts.Set(nestedMyAccountKey, nestedMyAccount)
	nestedAccountKey := togokit.Seeds("seed")
	_ = accountKey
	_ = nestedAccountKey

	testing.SetRealm(testing.NewUserRealm(caller))
	TestRelation(cross(cur), myAccountKey, nestedMyAccountKey)
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# RelationsDerivation\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	myAccounts.Set(key, &MyAccount{})
	uassert.True(t, strings.Contains(Render("myAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("myAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetMyAccount(key), "{"))
	uassert.Equal(t, "null", GetMyAccount("missing"))
}
