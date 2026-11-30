package spellcask

import (
	"strings"
	"unicode"

	"gno.land/p/nt/ufmt/v0"

	"gno.land/p/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/hive/v1"
)

// Play submits one or more words separated by spaces or commas for today's puzzle.
// Valid new words are scored and kept. Invalid or repeated words are listed in the
// returned message and do not abort the call. It panics only when no word scored,
// so a wasted transaction is rolled back.
func Play(cur realm, words string) string {
	caller := cur.Previous()
	// A realm calling Play would pool every player behind its one address.
	// IsUser accepts a direct call and a MsgRun script, which runs as its signer.
	if !caller.IsUser() {
		panic("Play must be signed by the player; calls from another realm are refused")
	}
	who := caller.Address()
	moves := parseWords(words)
	day := today()
	puzzle := hive.ForDay(day)

	// Work on a copy, so a move that scores nothing leaves no trace.
	before := entryOf(who, day)
	var e entry
	if before != nil {
		e = *before
	}
	gained, scored := 0, 0
	var rejected, pangrams []string
	for _, w := range moves {
		if e.has(w) {
			rejected = append(rejected, w+" was already found")
			continue
		}
		points, pangram, err := hive.Check(puzzle, w)
		if err != nil {
			rejected = append(rejected, w+" "+err.Error())
			continue
		}
		e.add(w, points, pangram)
		if pangram {
			pangrams = append(pangrams, w)
		}
		gained += points
		scored++
	}
	if scored == 0 {
		panic("nothing scored: " + listed(rejected, "no words given"))
	}

	record(who, day, e, pangrams)

	msg := ufmt.Sprintf("+%d point%s for %d word%s. Today: %d of %d words, %d/%d points, %s.",
		gained, plural(gained), scored, plural(scored), e.count(), puzzle.Words, e.score, puzzle.MaxScore,
		hive.RankOf(e.score, puzzle.MaxScore).Name)
	if len(rejected) > 0 {
		msg += " Not scored: " + listed(rejected, "") + "."
	}
	return msg
}

// maxWords caps one move, so a single call stays cheap and its reply short.
const maxWords = 64

// maxListed caps how many refused words a reply names.
const maxListed = 10

// parseWords splits a move into distinct lowercase words. Any whitespace or
// punctuation separates words, so pasted lists and sentences work. It panics
// on a move longer than maxWords, before any state is read or written.
func parseWords(s string) []string {
	tokens := strings.FieldsFunc(strings.ToLower(s), isSeparator)
	if len(tokens) > maxWords {
		panic(ufmt.Sprintf("too many words: %d given, a move takes at most %d", len(tokens), maxWords))
	}
	seen := map[string]bool{}
	var words []string
	for _, w := range tokens {
		if !seen[w] {
			seen[w] = true
			words = append(words, w)
		}
	}
	return words
}

func isSeparator(r rune) bool { return unicode.IsSpace(r) || unicode.IsPunct(r) }

// listed joins refusal reasons, naming at most maxListed of them.
func listed(parts []string, empty string) string {
	if len(parts) == 0 {
		return empty
	}
	if len(parts) > maxListed {
		return strings.Join(parts[:maxListed], "; ") + ufmt.Sprintf("; and %d more", len(parts)-maxListed)
	}
	return strings.Join(parts, "; ")
}
