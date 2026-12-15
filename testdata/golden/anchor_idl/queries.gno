package anchor_idl

import (
	"encoding/hex"
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// GetAccountAndEventFieldAccount returns the AccountAndEventFieldAccount stored under key as JSON, or "null" when there is none.
func GetAccountAndEventFieldAccount(key string) string {
	v, ok := accountAndEventFieldAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*AccountAndEventFieldAccount).json()
}

// GetAccountWithExternalField returns the AccountWithExternalField stored under key as JSON, or "null" when there is none.
func GetAccountWithExternalField(key string) string {
	v, ok := accountWithExternalFields.Get(key)
	if !ok {
		return "null"
	}
	return v.(*AccountWithExternalField).json()
}

// GetAccountWithNonAnchorExternalField returns the AccountWithNonAnchorExternalField stored under key as JSON, or "null" when there is none.
func GetAccountWithNonAnchorExternalField(key string) string {
	v, ok := accountWithNonAnchorExternalFields.Get(key)
	if !ok {
		return "null"
	}
	return v.(*AccountWithNonAnchorExternalField).json()
}

// GetAliasAccount returns the AliasAccount stored under key as JSON, or "null" when there is none.
func GetAliasAccount(key string) string {
	v, ok := aliasAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*AliasAccount).json()
}

// GetBoxedAccount returns the BoxedAccount stored under key as JSON, or "null" when there is none.
func GetBoxedAccount(key string) string {
	v, ok := boxedAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*BoxedAccount).json()
}

// GetEnumAccount returns the EnumAccount stored under key as JSON, or "null" when there is none.
func GetEnumAccount(key string) string {
	v, ok := enumAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*EnumAccount).json()
}

// GetFullPathAccount returns the FullPathAccount stored under key as JSON, or "null" when there is none.
func GetFullPathAccount(key string) string {
	v, ok := fullPathAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*FullPathAccount).json()
}

// GetGenericAccount returns the GenericAccount stored under key as JSON, or "null" when there is none.
func GetGenericAccount(key string) string {
	v, ok := genericAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*GenericAccount).json()
}

// GetGenericAccountCustomStruct returns the GenericAccountCustomStruct stored under key as JSON, or "null" when there is none.
func GetGenericAccountCustomStruct(key string) string {
	v, ok := genericAccountCustomStructs.Get(key)
	if !ok {
		return "null"
	}
	return v.(*GenericAccountCustomStruct).json()
}

// GetPrimitiveAccount returns the PrimitiveAccount stored under key as JSON, or "null" when there is none.
func GetPrimitiveAccount(key string) string {
	v, ok := primitiveAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*PrimitiveAccount).json()
}

// GetSimpleAccount returns the SimpleAccount stored under key as JSON, or "null" when there is none.
func GetSimpleAccount(key string) string {
	v, ok := simpleAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*SimpleAccount).json()
}

// GetStructAccount returns the StructAccount stored under key as JSON, or "null" when there is none.
func GetStructAccount(key string) string {
	v, ok := structAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*StructAccount).json()
}

// GetUnsizedAccount returns the UnsizedAccount stored under key as JSON, or "null" when there is none.
func GetUnsizedAccount(key string) string {
	v, ok := unsizedAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*UnsizedAccount).json()
}

// GetZcAccount returns the ZcAccount stored under key as JSON, or "null" when there is none.
func GetZcAccount(key string) string {
	v, ok := zcAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*ZcAccount).json()
}

// GetZcUnsafeAccount returns the ZcUnsafeAccount stored under key as JSON, or "null" when there is none.
func GetZcUnsafeAccount(key string) string {
	v, ok := zcUnsafeAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*ZcUnsafeAccount).json()
}

func (a *AccountAndEventFieldAccount) json() string {
	s := "{"
	s += "\"simple_account\":"
	s += a.SimpleAccount.json()
	s += ",\"simple_event\":"
	s += a.SimpleEvent.json()
	return s + "}"
}

func (a *SimpleAccount) json() string {
	s := "{"
	s += "\"field_name\":"
	s += strconv.FormatUint(uint64(a.FieldName), 10)
	return s + "}"
}

func (a *SimpleEvent) json() string {
	s := "{"
	s += "\"field_name\":"
	s += strconv.FormatUint(uint64(a.FieldName), 10)
	return s + "}"
}

func (a *AccountWithExternalField) json() string {
	s := "{"
	s += "\"my_struct\":"
	s += a.MyStruct.json()
	return s + "}"
}

func (a *MyStruct) json() string {
	s := "{"
	s += "\"some_field\":"
	s += strconv.FormatUint(uint64(a.SomeField), 10)
	return s + "}"
}

func (a *AccountWithNonAnchorExternalField) json() string {
	s := "{"
	s += "\"feature\":"
	s += a.Feature.json()
	return s + "}"
}

func (a *Feature) json() string {
	s := "{"
	s += "\"activated_at\":"
	if a.ActivatedAt == nil {
		s += "null"
	} else {
		s += togokit.JSONString(strconv.FormatUint((*a.ActivatedAt), 10))
	}
	return s + "}"
}

func (a *AliasAccount) json() string {
	s := "{"
	s += "\"alias_u8\":"
	s += strconv.FormatUint(uint64(a.AliasU8), 10)
	s += ",\"alias_u8_array\":"
	s += togokit.JSONString(hex.EncodeToString(a.AliasU8Array[:]))
	s += ",\"alias_struct\":"
	s += a.AliasStruct.json()
	s += ",\"alias_vec_string\":"
	s += "["
	for i1, v1 := range a.AliasVecString {
		if i1 > 0 {
			s += ","
		}
		s += togokit.JSONString(v1)
	}
	s += "]"
	s += ",\"alias_option_vec_pubkey\":"
	s += "["
	for i1, v1 := range a.AliasOptionVecPubkey {
		if i1 > 0 {
			s += ","
		}
		if v1 == nil {
			s += "null"
		} else {
			s += togokit.JSONString(string((*v1)))
		}
	}
	s += "]"
	s += ",\"alias_generic_const\":"
	s += "["
	for i1, v1 := range a.AliasGenericConst {
		if i1 > 0 {
			s += ","
		}
		s += strconv.FormatUint(uint64(v1), 10)
	}
	s += "]"
	s += ",\"alias_multiple_generics_mixed\":"
	s += "["
	for i1, v1 := range a.AliasMultipleGenericsMixed {
		if i1 > 0 {
			s += ","
		}
		s += "["
		for i2, v2 := range v1 {
			if i2 > 0 {
				s += ","
			}
			s += strconv.FormatBool(v2)
		}
		s += "]"
	}
	s += "]"
	s += ",\"alias_external\":"
	s += togokit.JSONString(strconv.FormatInt(a.AliasExternal, 10))
	return s + "}"
}

func (a *IdlNamedStruct) json() string {
	s := "{"
	s += "\"u8\":"
	s += strconv.FormatUint(uint64(a.U8), 10)
	s += ",\"u16\":"
	s += strconv.FormatUint(uint64(a.U16), 10)
	s += ",\"u32\":"
	s += strconv.FormatUint(uint64(a.U32), 10)
	s += ",\"u64\":"
	s += togokit.JSONString(strconv.FormatUint(a.U64, 10))
	return s + "}"
}

func (a *BoxedAccount) json() string {
	s := "{"
	s += "\"u8\":"
	s += strconv.FormatUint(uint64(a.U8), 10)
	s += ",\"u8_array\":"
	s += togokit.JSONString(hex.EncodeToString(a.U8Array[:]))
	s += ",\"defined\":"
	s += a.Defined.json()
	s += ",\"external\":"
	s += a.External.json()
	s += ",\"external_non_anchor\":"
	s += a.ExternalNonAnchor.json()
	return s + "}"
}

func (a *EnumAccount) json() string {
	s := "{"
	return s + "}"
}

func (a *FullPathAccount) json() string {
	s := "{"
	s += "\"named_struct\":"
	s += a.NamedStruct.json()
	s += ",\"some_module_named_struct\":"
	s += a.SomeModuleNamedStruct.json()
	return s + "}"
}

func (a *IdlSomeModuleNamedStruct) json() string {
	s := "{"
	s += "\"data\":"
	s += strconv.FormatUint(uint64(a.Data), 10)
	return s + "}"
}

func (a *GenericAccount) json() string {
	s := "{"
	return s + "}"
}

func (a *GenericAccountCustomStruct) json() string {
	s := "{"
	return s + "}"
}

func (a *PrimitiveAccount) json() string {
	s := "{"
	s += "\"bool\":"
	s += strconv.FormatBool(a.Bool)
	s += ",\"i8\":"
	s += strconv.FormatInt(int64(a.I8), 10)
	s += ",\"i16\":"
	s += strconv.FormatInt(int64(a.I16), 10)
	s += ",\"i32\":"
	s += strconv.FormatInt(int64(a.I32), 10)
	s += ",\"i64\":"
	s += togokit.JSONString(strconv.FormatInt(a.I64, 10))
	s += ",\"u8\":"
	s += strconv.FormatUint(uint64(a.U8), 10)
	s += ",\"u16\":"
	s += strconv.FormatUint(uint64(a.U16), 10)
	s += ",\"u32\":"
	s += strconv.FormatUint(uint64(a.U32), 10)
	s += ",\"u64\":"
	s += togokit.JSONString(strconv.FormatUint(a.U64, 10))
	s += ",\"f32\":"
	s += strconv.FormatFloat(float64(a.F32), 'g', -1, 32)
	s += ",\"f64\":"
	s += strconv.FormatFloat(a.F64, 'g', -1, 64)
	s += ",\"pubkey\":"
	s += togokit.JSONString(string(a.Pubkey))
	return s + "}"
}

func (a *StructAccount) json() string {
	s := "{"
	s += "\"unit\":"
	s += a.Unit.json()
	s += ",\"named\":"
	s += a.Named.json()
	s += ",\"tuple\":"
	s += a.Tuple.json()
	return s + "}"
}

func (a *UnitStruct) json() string {
	s := "{"
	return s + "}"
}

func (a *TupleStruct) json() string {
	s := "{"
	s += "\"0\":"
	s += togokit.JSONString(strconv.FormatUint(a.Field0, 10))
	s += ",\"1\":"
	s += togokit.JSONString(a.Field1)
	return s + "}"
}

func (a *UnsizedAccount) json() string {
	s := "{"
	s += "\"string\":"
	s += togokit.JSONString(a.String)
	s += ",\"bytes\":"
	s += togokit.JSONString(hex.EncodeToString(a.Bytes))
	return s + "}"
}

func (a *ZcAccount) json() string {
	s := "{"
	return s + "}"
}

func (a *ZcUnsafeAccount) json() string {
	s := "{"
	return s + "}"
}

func (a *NonZeroFields) json() string {
	s := "{"
	s += "\"non_zero_u8\":"
	s += strconv.FormatUint(uint64(a.NonZeroU8), 10)
	s += ",\"non_zero_i64\":"
	s += togokit.JSONString(strconv.FormatInt(a.NonZeroI64, 10))
	s += ",\"option_non_zero_u32\":"
	if a.OptionNonZeroU32 == nil {
		s += "null"
	} else {
		s += strconv.FormatUint(uint64((*a.OptionNonZeroU32)), 10)
	}
	return s + "}"
}
