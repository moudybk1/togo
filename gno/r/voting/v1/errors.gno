package voting

import "gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"

var (
	// From the IDL.
	ErrPollNotActive = togokit.NewError(6000, "PollNotActive", "Poll is not active")

	// Added during the port.
	ErrAlreadyVoted = togokit.NewError(6001, "AlreadyVoted", "This address already voted in this poll")
)
