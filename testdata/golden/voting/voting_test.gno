package voting

import (
	"strings"
	"testing"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/togokit/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

var (
	caller   = testutils.TestAddress("caller")
	stranger = testutils.TestAddress("stranger")
)

func resetStores() {
	candidates = togokit.NewStore()
	polls = togokit.NewStore()
}

func TestAddCandidate(cur realm, t *testing.T) {
	resetStores()
	pollId := uint64(1)
	name := "s2"
	authority := caller

	// The accounts the instruction expects to find.
	pollKey := togokit.Seeds("poll", pollId)
	poll := &Poll{}
	polls.Set(pollKey, poll)
	poll.Authority = authority
	candidateKey := togokit.Seeds(pollId, name)

	// Another address is refused.
	testing.SetRealm(testing.NewUserRealm(stranger))
	uassert.AbortsContains(t, cur, "Unauthorized (100)", func() { AddCandidate(cross(cur), pollId, name) })

	testing.SetRealm(testing.NewUserRealm(caller))
	AddCandidate(cross(cur), pollId, name)
	uassert.True(t, polls.Has(pollKey))
	uassert.True(t, candidates.Has(candidateKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { AddCandidate(cross(cur), pollId, name) })
}

func TestInitializePoll(cur realm, t *testing.T) {
	resetStores()
	pollId := uint64(1)
	description := "s2"
	start := uint64(3)
	end := uint64(4)
	authority := caller

	// The accounts the instruction expects to find.
	pollKey := togokit.Seeds("poll", pollId)
	_ = authority

	testing.SetRealm(testing.NewUserRealm(caller))
	InitializePoll(cross(cur), pollId, description, start, end)
	uassert.True(t, polls.Has(pollKey))

	// The same account cannot be created twice.
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { InitializePoll(cross(cur), pollId, description, start, end) })
}

func TestVote(cur realm, t *testing.T) {
	resetStores()
	pollId := uint64(1)
	candidateName := "s2"
	voter := caller

	// The accounts the instruction expects to find.
	pollKey := togokit.Seeds("poll", pollId)
	poll := &Poll{}
	polls.Set(pollKey, poll)
	candidateKey := togokit.Seeds(pollId, candidateName)
	candidate := &Candidate{}
	candidates.Set(candidateKey, candidate)
	_ = voter

	testing.SetRealm(testing.NewUserRealm(caller))
	Vote(cross(cur), pollId, candidateName)
	uassert.True(t, candidates.Has(candidateKey))
}

func TestRender(t *testing.T) {
	resetStores()
	uassert.True(t, strings.HasPrefix(Render(""), "# Voting\n"))
	uassert.True(t, strings.HasPrefix(Render("about"), "# About"))
	uassert.True(t, strings.HasPrefix(Render("no/such/page"), "# Not found"))
	const key = "a/b?c&d$e|f" // keys may hold any character

	candidates.Set(key, &Candidate{})
	uassert.True(t, strings.Contains(Render("candidates"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("candidates/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetCandidate(key), "{"))
	uassert.Equal(t, "null", GetCandidate("missing"))

	polls.Set(key, &Poll{})
	uassert.True(t, strings.Contains(Render("polls"), "a%2Fb%253Fc%26d%24e%7Cf"))
	uassert.True(t, strings.Contains(Render("polls/a/b%3Fc&d$e|f"), "| Field | Value |"))
	uassert.True(t, strings.HasPrefix(GetPoll(key), "{"))
	uassert.Equal(t, "null", GetPoll("missing"))
}
