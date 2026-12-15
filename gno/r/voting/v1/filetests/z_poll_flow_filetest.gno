// PKGPATH: gno.land/r/test/pollflow
package pollflow

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1"
)

// One poll, two candidates, two votes from two addresses, one double vote.
func main(cur realm) {
	alice := testutils.TestAddress("alice")
	bob := testutils.TestAddress("bob")

	testing.SetRealm(testing.NewUserRealm(alice))
	voting.InitializePoll(cross(cur), 1, "Which program should we port next?", 0, 253402300799)
	voting.AddCandidate(cross(cur), 1, "Escrow")
	voting.AddCandidate(cross(cur), 1, "Staking")
	voting.Vote(cross(cur), 1, "Escrow")

	testing.SetRealm(testing.NewUserRealm(bob))
	voting.Vote(cross(cur), 1, "Staking")
	println(revive(func() { voting.Vote(cross(cur), 1, "Escrow") }))

	println(voting.GetResults(1))
	println(voting.Render("polls/1"))
}

// Output:
// AlreadyVoted (6001): This address already voted in this poll
// [{"name":"Escrow","votes":"1"},{"name":"Staking","votes":"1"}]
// # Which program should we port next?
//
// **Open** · from 1970-01-01 00:00 UTC to 9999-12-31 23:59 UTC
//
// | Candidate | Votes | Share |  |
// | --- | --- | --- | --- |
// | Escrow | 1 | 50% | [Vote](/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1$help&func=Vote&candidate=Escrow&pollId=1) |
// | Staking | 1 | 50% | [Vote](/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1$help&func=Vote&candidate=Staking&pollId=1) |
//
// Poll 1, created by g1v9kxjcm9ta047h6lta047h6lta047h6lzd40gh
//
// [Add a candidate](/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1$help&func=AddCandidate&pollId=1) (poll creator only) · [All polls](/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1)

// Events:
// [
//   {
//     "type": "PollCreated",
//     "attrs": [
//       {
//         "key": "poll_id",
//         "value": "1"
//       },
//       {
//         "key": "authority",
//         "value": "g1v9kxjcm9ta047h6lta047h6lta047h6lzd40gh"
//       },
//       {
//         "key": "end",
//         "value": "253402300799"
//       }
//     ],
//     "pkg_path": "gno.land/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1"
//   },
//   {
//     "type": "CandidateAdded",
//     "attrs": [
//       {
//         "key": "poll_id",
//         "value": "1"
//       },
//       {
//         "key": "name",
//         "value": "Escrow"
//       }
//     ],
//     "pkg_path": "gno.land/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1"
//   },
//   {
//     "type": "CandidateAdded",
//     "attrs": [
//       {
//         "key": "poll_id",
//         "value": "1"
//       },
//       {
//         "key": "name",
//         "value": "Staking"
//       }
//     ],
//     "pkg_path": "gno.land/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1"
//   },
//   {
//     "type": "VoteCast",
//     "attrs": [
//       {
//         "key": "poll_id",
//         "value": "1"
//       },
//       {
//         "key": "candidate",
//         "value": "Escrow"
//       },
//       {
//         "key": "voter",
//         "value": "g1v9kxjcm9ta047h6lta047h6lta047h6lzd40gh"
//       }
//     ],
//     "pkg_path": "gno.land/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1"
//   },
//   {
//     "type": "VoteCast",
//     "attrs": [
//       {
//         "key": "poll_id",
//         "value": "1"
//       },
//       {
//         "key": "candidate",
//         "value": "Staking"
//       },
//       {
//         "key": "voter",
//         "value": "g1vfhkyh6lta047h6lta047h6lta047h6l03vdhu"
//       }
//     ],
//     "pkg_path": "gno.land/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/voting/v1"
//   }
// ]
