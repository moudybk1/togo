package anchor_generics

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
	genericAccounts = togokit.NewStore()
}

func TestGeneric(cur realm, t *testing.T) {
	resetStores()
	genericAcc := testutils.TestAddress("user1").String()
	payer := caller

	// The accounts the instruction expects to find.
	genericAccAddress := address(genericAcc)
	_ = payer
	_ = genericAccAddress

	testing.SetRealm(testing.NewUserRealm(caller))
	Generic(cross(cur), genericAcc)
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# Generics\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	genericAccounts.Set(key, &GenericAccount{})
	uassert.True(t, strings.Contains(Render("genericAccounts"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("genericAccounts/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetGenericAccount(key), "{"))
	uassert.Equal(t, "null", GetGenericAccount("missing"))
}
