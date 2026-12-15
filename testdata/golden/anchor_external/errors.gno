package anchor_external

import (
	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrDefault    = togokit.NewError(6000, "Default", "")
	ErrWithOffset = togokit.NewError(6500, "WithOffset", "")
	ErrWithMsg    = togokit.NewError(6501, "WithMsg", "Custom msg")
)
