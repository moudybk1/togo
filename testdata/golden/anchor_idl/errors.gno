package anchor_idl

import (
	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrSomeError       = togokit.NewError(500000, "SomeError", "Example error.")
	ErrOtherError      = togokit.NewError(500001, "OtherError", "Another error.")
	ErrErrorWithoutMsg = togokit.NewError(500002, "ErrorWithoutMsg", "")
	ErrWithDiscrim     = togokit.NewError(500500, "WithDiscrim", "")
)
