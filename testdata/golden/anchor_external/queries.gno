package anchor_external

import (
	"encoding/hex"
	"strconv"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

// GetAccountWithGenericField returns the AccountWithGenericField stored under key as JSON, or "null" when there is none.
func GetAccountWithGenericField(key string) string {
	v, ok := accountWithGenericFields.Get(key)
	if !ok {
		return "null"
	}
	return v.(*AccountWithGenericField).json()
}

// GetMyAccount returns the MyAccount stored under key as JSON, or "null" when there is none.
func GetMyAccount(key string) string {
	v, ok := myAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*MyAccount).json()
}

// GetPackedAccount returns the PackedAccount stored under key as JSON, or "null" when there is none.
func GetPackedAccount(key string) string {
	v, ok := packedAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*PackedAccount).json()
}

func (a *AccountWithGenericField) json() string {
	s := "{"
	return s + "}"
}

func (a *MyAccount) json() string {
	s := "{"
	s += "\"field\":"
	s += strconv.FormatUint(uint64(a.Field), 10)
	return s + "}"
}

func (a *PackedAccount) json() string {
	s := "{"
	s += "\"a\":"
	s += togokit.JSONString(hex.EncodeToString(a.A[:]))
	s += ",\"b\":"
	s += "["
	for i1, v1 := range a.B {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatUint(uint64(v1), 10)
	}
	s += "]"
	return s + "}"
}
