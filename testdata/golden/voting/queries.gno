package voting

import (
	"strconv"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

// GetCandidate returns the Candidate stored under key as JSON, or "null" when there is none.
func GetCandidate(key string) string {
	v, ok := candidates.Get(key)
	if !ok {
		return "null"
	}
	return v.(*Candidate).json()
}

// GetPoll returns the Poll stored under key as JSON, or "null" when there is none.
func GetPoll(key string) string {
	v, ok := polls.Get(key)
	if !ok {
		return "null"
	}
	return v.(*Poll).json()
}

func (a *Candidate) json() string {
	s := "{"
	s += "\"poll_id\":"
	s += togokit.JSONString(strconv.FormatUint(a.PollId, 10))
	s += ",\"name\":"
	s += togokit.JSONString(a.Name)
	s += ",\"votes\":"
	s += togokit.JSONString(strconv.FormatUint(a.Votes, 10))
	return s + "}"
}

func (a *Poll) json() string {
	s := "{"
	s += "\"id\":"
	s += togokit.JSONString(strconv.FormatUint(a.Id, 10))
	s += ",\"description\":"
	s += togokit.JSONString(a.Description)
	s += ",\"start\":"
	s += togokit.JSONString(strconv.FormatUint(a.Start, 10))
	s += ",\"end\":"
	s += togokit.JSONString(strconv.FormatUint(a.End, 10))
	s += ",\"candidate_count\":"
	s += togokit.JSONString(strconv.FormatUint(a.CandidateCount, 10))
	s += ",\"authority\":"
	s += togokit.JSONString(string(a.Authority))
	return s + "}"
}
