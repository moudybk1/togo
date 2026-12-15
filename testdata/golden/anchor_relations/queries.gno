package anchor_relations

import (
	"strconv"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

// GetMyAccount returns the MyAccount stored under key as JSON, or "null" when there is none.
func GetMyAccount(key string) string {
	v, ok := myAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*MyAccount).json()
}

func (a *MyAccount) json() string {
	s := "{"
	s += "\"my_account\":"
	s += togokit.JSONString(string(a.MyAccount))
	s += ",\"bump\":"
	s += strconv.FormatUint(uint64(a.Bump), 10)
	return s + "}"
}
