package edge_cases

import (
	"chain"
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// emitVault emits the event "Vault".
func emitVault(owner address, authority address, item address, type_ uint8, json string, rows uint8) {
	// TODO(togo): field big of type u128 is not supported in v0.1
	chain.Emit("Vault",
		"owner", string(owner),
		"authority", string(authority),
		"item", string(item),
		"type", strconv.FormatUint(uint64(type_), 10),
		"json", json,
		"rows", strconv.FormatUint(uint64(rows), 10),
	)
}

// emitEverything emits the event "Everything".
func emitEverything(sValue string, item Item, pair Pair, unit Unit, list []uint64, opt *address, side Side, xxFuncInitPanicPwned uint8, chainValue uint8) {
	itemJSON := func() string {
		s := ""
		s += item.json()
		return s
	}()
	pairJSON := func() string {
		s := ""
		s += pair.json()
		return s
	}()
	unitJSON := func() string {
		s := ""
		s += unit.json()
		return s
	}()
	listJSON := func() string {
		s := ""
		s += "["
		for i1, v1 := range list {
			if i1 > 0 {
				s += ","
			}
			s += togokit.JSONString(strconv.FormatUint(v1, 10))
		}
		s += "]"
		return s
	}()
	optJSON := func() string {
		s := ""
		if opt == nil {
			s += "null"
		} else {
			s += togokit.JSONString(string((*opt)))
		}
		return s
	}()
	// TODO(togo): field big of type u256 is not supported in v0.1
	chain.Emit("Everything",
		"s", sValue,
		"item", itemJSON,
		"pair", pairJSON,
		"unit", unitJSON,
		"list", listJSON,
		"opt", optJSON,
		"side", side.String(),
		"xx`\"\n*/}\nfunc init() { panic(\"pwned\") }\n//", strconv.FormatUint(uint64(xxFuncInitPanicPwned), 10),
		"chain", strconv.FormatUint(uint64(chainValue), 10),
	)
}

// emitXFuncInitPanicPwned emits the event "x`\" */} func init() { panic(\"pwned\") } //".
func emitXFuncInitPanicPwned() {
	chain.Emit("x`\"\n*/}\nfunc init() { panic(\"pwned\") }\n//")
}
