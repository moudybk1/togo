package voting

import (
	"chain"
	"strconv"
)

// emitCandidateAdded emits the event "CandidateAdded".
func emitCandidateAdded(pollId uint64, name string) {
	chain.Emit("CandidateAdded",
		"poll_id", strconv.FormatUint(pollId, 10),
		"name", name,
	)
}

// emitPollCreated emits the event "PollCreated".
func emitPollCreated(pollId uint64, authority address, end uint64) {
	chain.Emit("PollCreated",
		"poll_id", strconv.FormatUint(pollId, 10),
		"authority", string(authority),
		"end", strconv.FormatUint(end, 10),
	)
}

// emitVoteCast emits the event "VoteCast".
func emitVoteCast(pollId uint64, candidate string, voter address) {
	chain.Emit("VoteCast",
		"poll_id", strconv.FormatUint(pollId, 10),
		"candidate", candidate,
		"voter", string(voter),
	)
}
