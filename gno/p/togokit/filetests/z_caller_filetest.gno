// PKGPATH: gno.land/r/test/caller
package caller

import (
	"testing"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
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
