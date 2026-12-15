package counter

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
	counters = togokit.NewStore()
}

func TestIncrement(cur realm, t *testing.T) {
	resetStores()
	counterKey := "s1"
	authority := caller

	// The accounts the instruction expects to find.
	counter := &Counter{}
	counters.Set(counterKey, counter)
	counter.Authority = authority

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { Increment(cross(cur), counterKey) })

	testing.SetRealm(testing.NewUserRealm(caller))
	Increment(cross(cur), counterKey)
	uassert.True(t, counters.Has(counterKey))
}

func TestInitialize(cur realm, t *testing.T) {
	resetStores()
	counterKey := "s1"
	authority := caller

	// The accounts the instruction expects to find.
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	Initialize(cross(cur), counterKey)
	uassert.True(t, counters.Has(counterKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { Initialize(cross(cur), counterKey) })
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# Counter\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	counters.Set(key, &Counter{})
	uassert.True(t, strings.Contains(Render("counters"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("counters/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetCounter(key), "{"))
	uassert.Equal(t, "null", GetCounter("missing"))
}
