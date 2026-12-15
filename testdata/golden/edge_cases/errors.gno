package edge_cases

import (
	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrRender              = togokit.NewError(6000, "Render", "say \"hi\"x`\" */} func init() { panic(\"pwned\") } //")
	ErrXFuncInitPanicPwned = togokit.NewError(6001, "x`\" */} func init() { panic(\"pwned\") } //", "")
	ErrType                = togokit.NewError(6002, "type", "")
	ErrHuge                = togokit.NewError(4294967295, "Huge", "%s %d")
)
