package counter

import (
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// GetCounter returns the Counter stored under key as JSON, or "null" when there is none.
func GetCounter(key string) string {
	v, ok := counters.Get(key)
	if !ok {
		return "null"
	}
	return v.(*Counter).json()
}

func (a *Counter) json() string {
	s := "{"
	s += "\"authority\":"
	s += togokit.JSONString(string(a.Authority))
	s += ",\"count\":"
	s += togokit.JSONString(strconv.FormatUint(a.Count, 10))
	return s + "}"
}
