package voting

import (
	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrPollNotActive = togokit.NewError(6000, "PollNotActive", "Poll is not active")
)
