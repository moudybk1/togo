package edge_cases

import (
	"encoding/hex"
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// GetVaultAccount returns the VaultAccount stored under key as JSON, or "null" when there is none.
func GetVaultAccount(key string) string {
	v, ok := vaultAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*VaultAccount).json()
}

// GetItem returns the Item stored under key as JSON, or "null" when there is none.
func GetItem(key string) string {
	v, ok := items.Get(key)
	if !ok {
		return "null"
	}
	return v.(*Item).json()
}

// GetKeyed returns the Keyed stored under key as JSON, or "null" when there is none.
func GetKeyed(key string) string {
	v, ok := keyeds.Get(key)
	if !ok {
		return "null"
	}
	return v.(*Keyed).json()
}

// GetRecursive returns the Recursive stored under key as JSON, or "null" when there is none.
func GetRecursive(key string) string {
	v, ok := recursives.Get(key)
	if !ok {
		return "null"
	}
	return v.(*Recursive).json()
}

func (a *VaultAccount) json() string {
	s := "{"
	s += "\"owner\":"
	s += togokit.JSONString(string(a.Owner))
	s += ",\"authority\":"
	s += togokit.JSONString(string(a.Authority))
	s += ",\"item\":"
	s += togokit.JSONString(string(a.Item))
	s += ",\"type\":"
	s += strconv.FormatUint(uint64(a.Type), 10)
	s += ",\"json\":"
	s += togokit.JSONString(a.Json)
	s += ",\"rows\":"
	s += strconv.FormatUint(uint64(a.Rows), 10)
	return s + "}"
}

func (a *Item) json() string {
	s := "{"
	s += "\"id\":"
	s += togokit.JSONString(strconv.FormatUint(a.Id, 10))
	s += ",\"side\":"
	s += togokit.JSONString(a.Side.String())
	s += ",\"tags\":"
	s += "["
	for i1, v1 := range a.Tags {
		if i1 > 0 {
			s += ","
		}
		if v1 == nil {
			s += "null"
		} else {
			s += togokit.JSONString((*v1))
		}
	}
	s += "]"
	s += ",\"grid\":"
	s += "["
	for i1, v1 := range a.Grid {
		if i1 > 0 {
			s += ","
		}
		s += "["
		for i2, v2 := range v1 {
			if i2 > 0 {
				s += ","
			}
			s += strconv.FormatUint(uint64(v2), 10)
		}
		s += "]"
	}
	s += "]"
	s += ",\"inner\":"
	if a.Inner == nil {
		s += "null"
	} else {
		s += (*a.Inner).json()
	}
	s += ",\"hash\":"
	s += togokit.JSONString(hex.EncodeToString(a.Hash[:]))
	s += ",\"hashes\":"
	s += "["
	for i1, v1 := range a.Hashes {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(hex.EncodeToString(v1[:]))
	}
	s += "]"
	return s + "}"
}

func (a *Inner) json() string {
	s := "{"
	s += "\"id\":"
	s += togokit.JSONString(strconv.FormatUint(a.Id, 10))
	s += ",\"alias\":"
	if a.Alias == nil {
		s += "null"
	} else {
		s += strconv.FormatUint(uint64((*a.Alias)), 10)
	}
	return s + "}"
}

func (a *Keyed) json() string {
	s := "{"
	s += "\"a_bool\":"
	s += strconv.FormatBool(a.ABool)
	s += ",\"a_u8\":"
	s += strconv.FormatUint(uint64(a.AU8), 10)
	s += ",\"a_i8\":"
	s += strconv.FormatInt(int64(a.AI8), 10)
	s += ",\"a_u16\":"
	s += strconv.FormatUint(uint64(a.AU16), 10)
	s += ",\"a_i16\":"
	s += strconv.FormatInt(int64(a.AI16), 10)
	s += ",\"a_u32\":"
	s += strconv.FormatUint(uint64(a.AU32), 10)
	s += ",\"a_i32\":"
	s += strconv.FormatInt(int64(a.AI32), 10)
	s += ",\"a_u64\":"
	s += togokit.JSONString(strconv.FormatUint(a.AU64, 10))
	s += ",\"a_i64\":"
	s += togokit.JSONString(strconv.FormatInt(a.AI64, 10))
	s += ",\"a_f32\":"
	s += strconv.FormatFloat(float64(a.AF32), 'g', -1, 32)
	s += ",\"a_f64\":"
	s += strconv.FormatFloat(a.AF64, 'g', -1, 64)
	s += ",\"a_string\":"
	s += togokit.JSONString(a.AString)
	s += ",\"a_bytes\":"
	s += togokit.JSONString(hex.EncodeToString(a.ABytes))
	s += ",\"a_pubkey\":"
	s += togokit.JSONString(string(a.APubkey))
	s += ",\"o_bool\":"
	if a.OBool == nil {
		s += "null"
	} else {
		s += strconv.FormatBool((*a.OBool))
	}
	s += ",\"o_u8\":"
	if a.OU8 == nil {
		s += "null"
	} else {
		s += strconv.FormatUint(uint64((*a.OU8)), 10)
	}
	s += ",\"o_i8\":"
	if a.OI8 == nil {
		s += "null"
	} else {
		s += strconv.FormatInt(int64((*a.OI8)), 10)
	}
	s += ",\"o_u16\":"
	if a.OU16 == nil {
		s += "null"
	} else {
		s += strconv.FormatUint(uint64((*a.OU16)), 10)
	}
	s += ",\"o_i16\":"
	if a.OI16 == nil {
		s += "null"
	} else {
		s += strconv.FormatInt(int64((*a.OI16)), 10)
	}
	s += ",\"o_u32\":"
	if a.OU32 == nil {
		s += "null"
	} else {
		s += strconv.FormatUint(uint64((*a.OU32)), 10)
	}
	s += ",\"o_i32\":"
	if a.OI32 == nil {
		s += "null"
	} else {
		s += strconv.FormatInt(int64((*a.OI32)), 10)
	}
	s += ",\"o_u64\":"
	if a.OU64 == nil {
		s += "null"
	} else {
		s += togokit.JSONString(strconv.FormatUint((*a.OU64), 10))
	}
	s += ",\"o_i64\":"
	if a.OI64 == nil {
		s += "null"
	} else {
		s += togokit.JSONString(strconv.FormatInt((*a.OI64), 10))
	}
	s += ",\"o_f32\":"
	if a.OF32 == nil {
		s += "null"
	} else {
		s += strconv.FormatFloat(float64((*a.OF32)), 'g', -1, 32)
	}
	s += ",\"o_f64\":"
	if a.OF64 == nil {
		s += "null"
	} else {
		s += strconv.FormatFloat((*a.OF64), 'g', -1, 64)
	}
	s += ",\"o_string\":"
	if a.OString == nil {
		s += "null"
	} else {
		s += togokit.JSONString((*a.OString))
	}
	s += ",\"o_bytes\":"
	if a.OBytes == nil {
		s += "null"
	} else {
		s += togokit.JSONString(hex.EncodeToString((*a.OBytes)))
	}
	s += ",\"o_pubkey\":"
	if a.OPubkey == nil {
		s += "null"
	} else {
		s += togokit.JSONString(string((*a.OPubkey)))
	}
	s += ",\"v_bool\":"
	s += "["
	for i1, v1 := range a.VBool {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatBool(v1)
	}
	s += "]"
	s += ",\"v_u8\":"
	s += togokit.JSONString(hex.EncodeToString(a.VU8))
	s += ",\"v_i8\":"
	s += "["
	for i1, v1 := range a.VI8 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatInt(int64(v1), 10)
	}
	s += "]"
	s += ",\"v_u16\":"
	s += "["
	for i1, v1 := range a.VU16 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatUint(uint64(v1), 10)
	}
	s += "]"
	s += ",\"v_i16\":"
	s += "["
	for i1, v1 := range a.VI16 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatInt(int64(v1), 10)
	}
	s += "]"
	s += ",\"v_u32\":"
	s += "["
	for i1, v1 := range a.VU32 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatUint(uint64(v1), 10)
	}
	s += "]"
	s += ",\"v_i32\":"
	s += "["
	for i1, v1 := range a.VI32 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatInt(int64(v1), 10)
	}
	s += "]"
	s += ",\"v_u64\":"
	s += "["
	for i1, v1 := range a.VU64 {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatUint(v1, 10))
	}
	s += "]"
	s += ",\"v_i64\":"
	s += "["
	for i1, v1 := range a.VI64 {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(strconv.FormatInt(v1, 10))
	}
	s += "]"
	s += ",\"v_f32\":"
	s += "["
	for i1, v1 := range a.VF32 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatFloat(float64(v1), 'g', -1, 32)
	}
	s += "]"
	s += ",\"v_f64\":"
	s += "["
	for i1, v1 := range a.VF64 {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatFloat(v1, 'g', -1, 64)
	}
	s += "]"
	s += ",\"v_string\":"
	s += "["
	for i1, v1 := range a.VString {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(v1)
	}
	s += "]"
	s += ",\"v_bytes\":"
	s += "["
	for i1, v1 := range a.VBytes {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(hex.EncodeToString(v1))
	}
	s += "]"
	s += ",\"v_pubkey\":"
	s += "["
	for i1, v1 := range a.VPubkey {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(string(v1))
	}
	s += "]"
	return s + "}"
}

func (a *Recursive) json() string {
	s := "{"
	s += "\"children\":"
	s += "["
	for i1, v1 := range a.Children {
		if i1 > 0 {
			s += ","
		}
		s += v1.json()
	}
	s += "]"
	s += ",\"parent\":"
	if a.Parent == nil {
		s += "null"
	} else {
		s += (*a.Parent).json()
	}
	s += ",\"a-b\":"
	s += strconv.FormatUint(uint64(a.AB), 10)
	s += ",\"a_b\":"
	s += strconv.FormatUint(uint64(a.AB2), 10)
	s += ",\"aB\":"
	s += strconv.FormatUint(uint64(a.AB3), 10)
	return s + "}"
}

func (a *Params) json() string {
	s := "{"
	s += "\"inner\":"
	s += a.Inner.json()
	s += ",\"side\":"
	s += togokit.JSONString(a.Side.String())
	s += ",\"hash\":"
	s += togokit.JSONString(hex.EncodeToString(a.Hash))
	s += ",\"list\":"
	s += "["
	for i1, v1 := range a.List {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatInt(int64(v1), 10)
	}
	s += "]"
	return s + "}"
}

func (a *Wide) json() string {
	s := "{"
	s += "\"f0\":"
	s += strconv.FormatUint(uint64(a.F0), 10)
	s += ",\"f1\":"
	s += strconv.FormatUint(uint64(a.F1), 10)
	s += ",\"f2\":"
	s += strconv.FormatUint(uint64(a.F2), 10)
	s += ",\"f3\":"
	s += strconv.FormatUint(uint64(a.F3), 10)
	s += ",\"f4\":"
	s += strconv.FormatUint(uint64(a.F4), 10)
	s += ",\"f5\":"
	s += strconv.FormatUint(uint64(a.F5), 10)
	s += ",\"f6\":"
	s += strconv.FormatUint(uint64(a.F6), 10)
	s += ",\"f7\":"
	s += strconv.FormatUint(uint64(a.F7), 10)
	s += ",\"f8\":"
	s += strconv.FormatUint(uint64(a.F8), 10)
	s += ",\"f9\":"
	s += strconv.FormatUint(uint64(a.F9), 10)
	s += ",\"f10\":"
	s += strconv.FormatUint(uint64(a.F10), 10)
	s += ",\"f11\":"
	s += strconv.FormatUint(uint64(a.F11), 10)
	s += ",\"f12\":"
	s += strconv.FormatUint(uint64(a.F12), 10)
	s += ",\"f13\":"
	s += strconv.FormatUint(uint64(a.F13), 10)
	s += ",\"f14\":"
	s += strconv.FormatUint(uint64(a.F14), 10)
	s += ",\"f15\":"
	s += strconv.FormatUint(uint64(a.F15), 10)
	s += ",\"f16\":"
	s += strconv.FormatUint(uint64(a.F16), 10)
	s += ",\"f17\":"
	s += strconv.FormatUint(uint64(a.F17), 10)
	s += ",\"f18\":"
	s += strconv.FormatUint(uint64(a.F18), 10)
	s += ",\"f19\":"
	s += strconv.FormatUint(uint64(a.F19), 10)
	s += ",\"f20\":"
	s += strconv.FormatUint(uint64(a.F20), 10)
	s += ",\"f21\":"
	s += strconv.FormatUint(uint64(a.F21), 10)
	s += ",\"f22\":"
	s += strconv.FormatUint(uint64(a.F22), 10)
	s += ",\"f23\":"
	s += strconv.FormatUint(uint64(a.F23), 10)
	s += ",\"f24\":"
	s += strconv.FormatUint(uint64(a.F24), 10)
	s += ",\"f25\":"
	s += strconv.FormatUint(uint64(a.F25), 10)
	s += ",\"f26\":"
	s += strconv.FormatUint(uint64(a.F26), 10)
	s += ",\"f27\":"
	s += strconv.FormatUint(uint64(a.F27), 10)
	s += ",\"f28\":"
	s += strconv.FormatUint(uint64(a.F28), 10)
	s += ",\"f29\":"
	s += strconv.FormatUint(uint64(a.F29), 10)
	s += ",\"f30\":"
	s += strconv.FormatUint(uint64(a.F30), 10)
	s += ",\"f31\":"
	s += strconv.FormatUint(uint64(a.F31), 10)
	s += ",\"f32\":"
	s += strconv.FormatUint(uint64(a.F32), 10)
	s += ",\"f33\":"
	s += strconv.FormatUint(uint64(a.F33), 10)
	s += ",\"f34\":"
	s += strconv.FormatUint(uint64(a.F34), 10)
	s += ",\"f35\":"
	s += strconv.FormatUint(uint64(a.F35), 10)
	s += ",\"f36\":"
	s += strconv.FormatUint(uint64(a.F36), 10)
	s += ",\"f37\":"
	s += strconv.FormatUint(uint64(a.F37), 10)
	s += ",\"f38\":"
	s += strconv.FormatUint(uint64(a.F38), 10)
	s += ",\"f39\":"
	s += strconv.FormatUint(uint64(a.F39), 10)
	s += ",\"f40\":"
	s += strconv.FormatUint(uint64(a.F40), 10)
	s += ",\"f41\":"
	s += strconv.FormatUint(uint64(a.F41), 10)
	s += ",\"f42\":"
	s += strconv.FormatUint(uint64(a.F42), 10)
	s += ",\"f43\":"
	s += strconv.FormatUint(uint64(a.F43), 10)
	s += ",\"f44\":"
	s += strconv.FormatUint(uint64(a.F44), 10)
	s += ",\"f45\":"
	s += strconv.FormatUint(uint64(a.F45), 10)
	s += ",\"f46\":"
	s += strconv.FormatUint(uint64(a.F46), 10)
	s += ",\"f47\":"
	s += strconv.FormatUint(uint64(a.F47), 10)
	s += ",\"f48\":"
	s += strconv.FormatUint(uint64(a.F48), 10)
	s += ",\"f49\":"
	s += strconv.FormatUint(uint64(a.F49), 10)
	s += ",\"f50\":"
	s += strconv.FormatUint(uint64(a.F50), 10)
	s += ",\"f51\":"
	s += strconv.FormatUint(uint64(a.F51), 10)
	s += ",\"f52\":"
	s += strconv.FormatUint(uint64(a.F52), 10)
	s += ",\"f53\":"
	s += strconv.FormatUint(uint64(a.F53), 10)
	s += ",\"f54\":"
	s += strconv.FormatUint(uint64(a.F54), 10)
	s += ",\"f55\":"
	s += strconv.FormatUint(uint64(a.F55), 10)
	s += ",\"f56\":"
	s += strconv.FormatUint(uint64(a.F56), 10)
	s += ",\"f57\":"
	s += strconv.FormatUint(uint64(a.F57), 10)
	s += ",\"f58\":"
	s += strconv.FormatUint(uint64(a.F58), 10)
	s += ",\"f59\":"
	s += strconv.FormatUint(uint64(a.F59), 10)
	s += ",\"f60\":"
	s += strconv.FormatUint(uint64(a.F60), 10)
	s += ",\"f61\":"
	s += strconv.FormatUint(uint64(a.F61), 10)
	s += ",\"f62\":"
	s += strconv.FormatUint(uint64(a.F62), 10)
	s += ",\"f63\":"
	s += strconv.FormatUint(uint64(a.F63), 10)
	s += ",\"f64\":"
	s += strconv.FormatUint(uint64(a.F64), 10)
	s += ",\"f65\":"
	s += strconv.FormatUint(uint64(a.F65), 10)
	s += ",\"f66\":"
	s += strconv.FormatUint(uint64(a.F66), 10)
	s += ",\"f67\":"
	s += strconv.FormatUint(uint64(a.F67), 10)
	s += ",\"f68\":"
	s += strconv.FormatUint(uint64(a.F68), 10)
	s += ",\"f69\":"
	s += strconv.FormatUint(uint64(a.F69), 10)
	return s + "}"
}

func (a *Pair) json() string {
	s := "{"
	s += "\"0\":"
	s += togokit.JSONString(strconv.FormatUint(a.Field0, 10))
	s += ",\"1\":"
	s += togokit.JSONString(hex.EncodeToString(a.Field1))
	return s + "}"
}

func (a *Unit) json() string {
	s := "{"
	return s + "}"
}
