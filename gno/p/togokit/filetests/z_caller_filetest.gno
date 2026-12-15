// PKGPATH: gno.land/r/test/caller
package caller

import (
	"testing"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
	"gno.land/p/nt/testutils/v0"
)

var (
	alice = testutils.TestAddress("alice")
	bob   = testutils.TestAddress("bob")
)

func OnlyAlice(cur realm) address {
	togokit.RequireSigner(0, cur, alice, "authority")
	return togokit.Caller(0, cur)
}

// Spoof hands togokit a realm value that is not the current one.
func Spoof(cur realm) address {
	return togokit.Caller(0, cur.Previous())
}

func main(cur realm) {
	testing.SetRealm(testing.NewUserRealm(alice))
	println(OnlyAlice(cross(cur)) == alice)

	testing.SetRealm(testing.NewUserRealm(bob))
	println(revive(func() { OnlyAlice(cross(cur)) }))
	println(revive(func() { Spoof(cross(cur)) }))
}

// Output:
// true
// Unauthorized (100): unauthorized: authority
// Unauthorized (100): realm value is not the current one
