package voting

import (
	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
)

// Errors of the program, with their Anchor codes. Use them with panic.
var (
	ErrPollNotActive = togokit.NewError(6000, "PollNotActive", "Poll is not active")
)
