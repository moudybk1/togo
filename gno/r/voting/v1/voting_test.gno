package voting

import (
	"chain/runtime"
	"strconv"
	"strings"
	"testing"
	"time"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

var (
	alice = testutils.TestAddress("alice") // poll creator
	bob   = testutils.TestAddress("bob")
	carol = testutils.TestAddress("carol")
)

const maxU64 = uint64(18446744073709551615)

// reset clears the realm so that tests do not depend on each other.
func reset() {
	polls = togokit.NewStore()
	candidates = togokit.NewStore()
	receipts = togokit.NewStore()
}

// setTime moves the block time to the given unix second. Set the caller again
// afterwards, in the test body: testing.SetRealm only affects its own caller's
// frame, so a helper cannot do both.
func setTime(unix int64) {
	ctx := testing.GetContext()
	ctx.Time = time.Unix(unix, 0)
	testing.SetContext(ctx)
}

func TestInitializePoll(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, "Best chain?", 1000, 2000)

	p := polls.MustGet("4:poll1:7").(*Poll)
	uassert.Equal(t, uint64(7), p.Id)
	uassert.Equal(t, "Best chain?", p.Description)
	uassert.Equal(t, int64(1000), p.Start)
	uassert.Equal(t, int64(2000), p.End)
	uassert.Equal(t, uint64(0), p.CandidateCount)
	uassert.Equal(t, alice.String(), p.Authority.String())

	testing.SetRealm(testing.NewUserRealm(bob))
	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { InitializePoll(cross(cur), 7, "Mine now", 1, 2) })
	uassert.Equal(t, alice.String(), polls.MustGet("4:poll1:7").(*Poll).Authority.String())
}

func TestInitializePollInvalid(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))
	cases := []struct {
		description string
		start, end  int64
		want        string
	}{
		{"x", 2000, 1000, "InvalidArg (104): end: must be after start"},
		{"x", 1000, 1000, "InvalidArg (104): end: must be after start"},
		{"x", -1, 1000, "InvalidArg (104): start, end: must be unix seconds before year 10000"},
		{"x", 0, 9223372036854775807, "InvalidArg (104): start, end: must be unix seconds before year 10000"},
		{"", 1000, 2000, "InvalidArg (104): description: must not be empty"},
		{strings.Repeat("é", 281), 1000, 2000, "InvalidArg (104): description: longer than 280 characters"},
	}
	for _, c := range cases {
		c := c
		uassert.AbortsWithMessage(t, cur, c.want, func() { InitializePoll(cross(cur), 1, c.description, c.start, c.end) })
	}
	uassert.Equal(t, 0, polls.Size())
	InitializePoll(cross(cur), 1, strings.Repeat("é", 280), 1000, 2000)
}

func TestAddCandidate(cur realm, t *testing.T) {
	reset()
	setTime(500)
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, "Q", 1000, 2000)
	AddCandidate(cross(cur), 7, "Ada")
	AddCandidate(cross(cur), 7, "Bob")
	uassert.Equal(t, uint64(2), polls.MustGet("4:poll1:7").(*Poll).CandidateCount)
	uassert.Equal(t, "Ada", candidates.MustGet("1:73:Ada").(*Candidate).Name)

	uassert.AbortsContains(t, cur, "AccountExists (101)", func() { AddCandidate(cross(cur), 7, "Ada") })
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { AddCandidate(cross(cur), 8, "Ada") })
	uassert.AbortsContains(t, cur, "name: must not be empty", func() { AddCandidate(cross(cur), 7, "") })
	uassert.AbortsContains(t, cur, "name: longer than 64", func() { AddCandidate(cross(cur), 7, strings.Repeat("x", 65)) })

	testing.SetRealm(testing.NewUserRealm(bob))
	uassert.AbortsWithMessage(t, cur, "Unauthorized (100): has_one: authority", func() { AddCandidate(cross(cur), 7, "Eve") })
	uassert.Equal(t, 2, candidates.Size())

	setTime(2001)
	testing.SetRealm(testing.NewUserRealm(alice))
	uassert.AbortsContains(t, cur, "PollNotActive (6000)", func() { AddCandidate(cross(cur), 7, "Late") })
}

func TestVote(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, "Q", 1000, 2000)
	setTime(1500)
	testing.SetRealm(testing.NewUserRealm(alice))
	AddCandidate(cross(cur), 7, "Ada")
	AddCandidate(cross(cur), 7, "Bob")

	testing.SetRealm(testing.NewUserRealm(bob))
	Vote(cross(cur), 7, "Ada")
	uassert.Equal(t, uint64(1), candidates.MustGet("1:73:Ada").(*Candidate).Votes)
	r := receipts.MustGet(togokit.Seeds("vote", uint64(7), bob)).(*VoteReceipt)
	uassert.Equal(t, "Ada", r.Candidate)
	uassert.Equal(t, bob.String(), r.Voter.String())
	uassert.Equal(t, runtime.ChainHeight(), r.Height)
	uassert.True(t, HasVoted(7, bob))
	uassert.False(t, HasVoted(7, carol))

	// A second vote fails, for the same candidate or another one.
	uassert.AbortsContains(t, cur, "AlreadyVoted (6001)", func() { Vote(cross(cur), 7, "Ada") })
	uassert.AbortsContains(t, cur, "AlreadyVoted (6001)", func() { Vote(cross(cur), 7, "Bob") })

	testing.SetRealm(testing.NewUserRealm(carol))
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { Vote(cross(cur), 7, "Nobody") })
	uassert.AbortsContains(t, cur, "AccountNotFound (102)", func() { Vote(cross(cur), 8, "Ada") })
	Vote(cross(cur), 7, "Ada")
	uassert.Equal(t, uint64(2), candidates.MustGet("1:73:Ada").(*Candidate).Votes)
	uassert.Equal(t, uint64(0), candidates.MustGet("1:73:Bob").(*Candidate).Votes)
	uassert.Equal(t, 2, receipts.Size())
}

func TestVoteWindow(cur realm, t *testing.T) {
	reset()
	setTime(0)
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, "Q", 1000, 2000)
	AddCandidate(cross(cur), 7, "Ada")
	for _, now := range []int64{999, 2001} {
		setTime(now)
		testing.SetRealm(testing.NewUserRealm(alice))
		uassert.AbortsContains(t, cur, "PollNotActive (6000)", func() { Vote(cross(cur), 7, "Ada") })
	}
	setTime(1000) // first second of the window
	testing.SetRealm(testing.NewUserRealm(alice))
	Vote(cross(cur), 7, "Ada")
	setTime(2000) // last second of the window
	testing.SetRealm(testing.NewUserRealm(bob))
	Vote(cross(cur), 7, "Ada")
	uassert.Equal(t, uint64(2), candidates.MustGet("1:73:Ada").(*Candidate).Votes)
}

func TestVoteOverflow(cur realm, t *testing.T) {
	reset()
	polls.Set("4:poll1:7", &Poll{Id: 7, Start: 0, End: maxTime, Authority: alice})
	candidates.Set("1:73:Ada", &Candidate{PollId: 7, Name: "Ada", Votes: maxU64})
	testing.SetRealm(testing.NewUserRealm(bob))
	uassert.AbortsContains(t, cur, "Overflow (105)", func() { Vote(cross(cur), 7, "Ada") })
	uassert.False(t, HasVoted(7, bob))
}

// A realm that calls Vote votes as itself, never as the user behind it.
func TestVoteFromRealm(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, "Q", 0, maxTime)
	AddCandidate(cross(cur), 7, "Ada")
	proxy := testing.NewCodeRealm("gno.land/r/evil/proxy")
	testing.SetRealm(proxy)
	Vote(cross(cur), 7, "Ada")
	uassert.True(t, HasVoted(7, proxy.Address()))
	uassert.False(t, HasVoted(7, alice))
}

func TestQueries(cur realm, t *testing.T) {
	reset()
	uassert.Equal(t, "null", GetPoll(7))
	uassert.Equal(t, "[]", GetResults(7))
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, `Say "hi"`, 0, maxTime)
	AddCandidate(cross(cur), 7, "Ada")
	Vote(cross(cur), 7, "Ada")
	uassert.Equal(t, `{"id":"7","description":"Say \"hi\"","start":0,"end":253402300799,"candidate_count":"1","authority":"`+alice.String()+`"}`, GetPoll(7))
	uassert.Equal(t, `[{"name":"Ada","votes":"1"}]`, GetResults(7))
}

func TestRenderIndex(cur realm, t *testing.T) {
	reset()
	setTime(1000)
	uassert.True(t, strings.Contains(Render(""), "No polls yet."))
	uassert.True(t, strings.Contains(Render(""), "func=InitializePoll&end=605800&pollId=1&start=1000"), Render(""))
	testing.SetRealm(testing.NewUserRealm(alice))
	for i := uint64(1); i <= 25; i++ {
		InitializePoll(cross(cur), i, "Question "+strconv.FormatUint(i, 10), 0, maxTime)
	}
	first := Render("")
	uassert.True(t, strings.Contains(first, "&pollId=26&"), "suggests a free id")
	uassert.Equal(t, 20, strings.Count(first, "[Question "))
	uassert.True(t, strings.Contains(first, "?page=2"), "links to the next page")
	uassert.False(t, strings.Contains(first, "Incomplete logic"))
	second := Render("?page=2")
	uassert.Equal(t, 5, strings.Count(second, "[Question "))
	uassert.Equal(t, 0, strings.Count(Render("?page=99"), "[Question "))
}

func TestRenderPoll(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 7, "Pick | one\n# now", 0, maxTime)
	AddCandidate(cross(cur), 7, "A&b=[x](y)")
	Vote(cross(cur), 7, "A&b=[x](y)")
	page := Render("polls/7")
	uassert.True(t, strings.HasPrefix(page, "# Pick \\| one \\# now\n"), page)
	uassert.True(t, strings.Contains(page, "func=Vote&candidate=A%26b%3D%5Bx%5D%28y%29&pollId=7"), page)
	uassert.True(t, strings.Contains(page, "| 1 | 100% |"), page)

	for _, path := range []string{"polls/8", "polls/x", "polls/", "nope", "polls/-1"} {
		uassert.True(t, strings.HasPrefix(Render(path), "# Not found"), path)
	}
	uassert.True(t, strings.Contains(Render("about"), "TOGO"))

	setTime(1500)
	testing.SetRealm(testing.NewUserRealm(alice))
	InitializePoll(cross(cur), 9, "Short", 1000, 2000)
	AddCandidate(cross(cur), 9, "Ada")
	for _, c := range []struct {
		now     int64
		status  string
		canVote bool
	}{{999, "Not started", false}, {1500, "Open", true}, {2001, "Ended", false}} {
		setTime(c.now)
		page := Render("polls/9")
		uassert.True(t, strings.Contains(page, "**"+c.status+"**"), page)
		uassert.Equal(t, c.canVote, strings.Contains(page, "func=Vote"), page)
	}
}
