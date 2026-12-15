package voting

import (
	"strconv"
	"strings"

	"gno.land/p/g1hk6d0z97e9s0n2mknqxtuh4pq48d2a3shqu673/togokit/v0"
)

const (
	pkgPath  = "gno.land/r/golden/voting/v1"
	pageSize = 20
)

// Render serves the gnoweb pages: "" is the index, "<store>" lists entries,
// "<store>/<key>" shows one, and "about" tells where the realm comes from.
func Render(path string) string {
	route, page := togokit.SplitPage(path)
	switch route {
	case "":
		return renderIndex()
	case "about":
		return renderAbout()
	}
	// A key may contain any character, so it is cut from the whole path.
	if i := strings.Index(path, "/"); i >= 0 {
		if store := storeByRoute(path[:i]); store != nil {
			return renderEntry(path[:i], togokit.UnescapePath(path[i+1:]), store)
		}
	} else if store := storeByRoute(route); store != nil {
		return renderStore(route, page, store)
	}
	return "# Not found\n\n[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

func renderIndex() string {
	s := "# Voting\n\n"
	if togoUnfinished {
		s += "> **Incomplete logic:** some instructions of this realm have no logic yet.\n\n"
	}
	s += "On-chain polls: the example program ported by TOGO\n\n"
	s += "## Accounts\n\n" + togokit.Table([]string{"Store", "Entries"}, [][]string{
		{"[Candidate](" + togokit.PageLink(pkgPath, "candidates") + ")", strconv.Itoa(candidates.Size())},
		{"[Poll](" + togokit.PageLink(pkgPath, "polls") + ")", strconv.Itoa(polls.Size())},
	}) + "\n"
	s += "## Instructions\n\n" + togokit.Table([]string{"Function", "Parameters", ""}, [][]string{
		{"AddCandidate", "pollId, name", "[Call](" + togokit.TxLink(pkgPath, "AddCandidate") + ")"},
		{"InitializePoll", "pollId, description, start, end", "[Call](" + togokit.TxLink(pkgPath, "InitializePoll") + ")"},
		{"Vote", "pollId, candidateName", "[Call](" + togokit.TxLink(pkgPath, "Vote") + ")"},
	}) + "\n"
	return s + "[About](" + togokit.PageLink(pkgPath, "about") + ")\n"
}

// entry is what every account type offers to Render.
type entry interface {
	rows() [][]string
}

func storeByRoute(route string) *togokit.Store {
	switch route {
	case "candidates":
		return candidates
	case "polls":
		return polls
	}
	return nil
}

func renderStore(route string, page int, store *togokit.Store) string {
	s := "# " + route + "\n\n"
	store.Page((page-1)*pageSize, pageSize, func(key string, v any) bool {
		s += "- [" + togokit.Escape(key) + "](" + togokit.PageLink(pkgPath, route+"/"+togokit.EscapePath(key)) + ")\n"
		return false
	})
	if store.Size() == 0 {
		s += "No entries yet.\n"
	}
	s += "\n" + togokit.Pager(pkgPath, route, page, pageSize, store.Size())
	return s + "\n[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

func renderEntry(route, key string, store *togokit.Store) string {
	v, ok := store.Get(key)
	if !ok {
		return "# Not found\n\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
	}
	s := "# " + togokit.Escape(key) + "\n\n"
	s += togokit.Table([]string{"Field", "Value"}, v.(entry).rows()) + "\n"
	switch route {
	case "candidates":
		s += "- [Vote](" + togokit.TxLink(pkgPath, "Vote") + ")\n"
	case "polls":
		s += "- [AddCandidate](" + togokit.TxLink(pkgPath, "AddCandidate") + ")\n"
		s += "- [Vote](" + togokit.TxLink(pkgPath, "Vote") + ")\n"
	}
	return s + "\n[All " + route + "](" + togokit.PageLink(pkgPath, route) + ")\n"
}

func renderAbout() string {
	return "# About\n\nThis realm was generated from the IDL of the Anchor (Solana) program `voting` by [TOGO](https://github.com/moudybk1/togo) v0.1.0.\n\n- Solana program: `Amwjwj86SPfXv2adnpWwgxJ3apGBYNVY4XWMBVRZLYbF`\n- IDL version: `0.1.0`\n- IDL sha256: `3b2bfc9866e450ea6233b8acc74c07cdbff2320887090156b97882c0b448f1b5`\n- Everything stored here is public, and the code is unaudited\n\n" + "[Back to the index](" + togokit.PageLink(pkgPath, "") + ")\n"
}

// rows lists the fields of the entry for its Render page.
func (a *Candidate) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"poll\\_id", strconv.FormatUint(a.PollId, 10)})
	rows = append(rows, []string{"name", togokit.Escape(a.Name)})
	rows = append(rows, []string{"votes", strconv.FormatUint(a.Votes, 10)})
	return rows
}

// rows lists the fields of the entry for its Render page.
func (a *Poll) rows() [][]string {
	var rows [][]string
	rows = append(rows, []string{"id", strconv.FormatUint(a.Id, 10)})
	rows = append(rows, []string{"description", togokit.Escape(a.Description)})
	rows = append(rows, []string{"start", strconv.FormatUint(a.Start, 10)})
	rows = append(rows, []string{"end", strconv.FormatUint(a.End, 10)})
	rows = append(rows, []string{"candidate\\_count", strconv.FormatUint(a.CandidateCount, 10)})
	rows = append(rows, []string{"authority", string(a.Authority)})
	return rows
}
