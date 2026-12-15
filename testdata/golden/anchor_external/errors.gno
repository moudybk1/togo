package anchor_external

import (
	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrDefault    = togokit.NewError(6000, "Default", "")
	ErrWithOffset = togokit.NewError(6500, "WithOffset", "")
	ErrWithMsg    = togokit.NewError(6501, "WithMsg", "Custom msg")
)
