package spellcask

import (
	"strconv"
	"strings"

	"gno.land/p/moul/txlink/v0"
	"gno.land/p/nt/svg/v0"
	"gno.land/p/nt/ufmt/v0"

	"gno.land/p/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/hive/v1"
)

const home = "/r/g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5/spellcask/v1"

// Render serves "" (today), "player/<addr>", "day/<puzzle number>" and "rules".
func Render(path string) string {
	kind, arg, _ := strings.Cut(path, "/")
	switch {
	case path == "":
		return renderToday()
	case path == "rules":
		return renderRules()
	case kind == "player":
		return renderPlayer(address(arg))
	case kind == "day":
		return renderDay(arg)
	}
	return "# Not found\n\n[Back to today](" + home + ")"
}

func renderToday() string {
	day := today()
	b := viewBoard(day)
	out := ufmt.Sprintf("# Spellcask #%d\n\n%s\n\n", b.Puzzle.Number, hiveSVG(b.Puzzle))
	out += ufmt.Sprintf("**%d words** (%d pangram%s) - max score **%d** - **%d players** today\n\n",
		b.Puzzle.Words, b.Puzzle.Pangrams, plural(b.Puzzle.Pangrams), b.Puzzle.MaxScore, b.entries.Size())
	out += "[Play](" + txlink.NewLink("Play").AddArgs("words", "").URL() + ") - [Rules](" + home + ":rules)\n\n"
	return out + "## Top 10\n\n" + boardTable(b, 10)
}

func renderRules() string {
	out := "# Spellcask rules\n\nFind words of four letters or more that use the center letter and only the seven letters in the hive. " +
		"Letters can repeat. There is no letter S.\n\n" +
		"- 4 letters: 1 point. Longer words: 1 point per letter.\n" +
		"- A pangram uses all seven letters and earns 7 extra points.\n" +
		"- One puzzle a day (UTC). Play on consecutive days to build a streak.\n\n## Ranks\n\n"
	for _, r := range hive.Ranks() {
		out += ufmt.Sprintf("- %s: %d%% of the max score\n", r.Name, r.MinPercent)
	}
	return out + "\n[Back to today](" + home + ")"
}

func renderPlayer(who address) string {
	if !who.IsValid() {
		return "# Unknown player\n\nThat is not a valid address."
	}
	day := today()
	b := viewBoard(day)
	e, p := b.entryOf(who), playerOf(who)
	if e == nil {
		return "# " + shortAddr(who) + "\n\nNo words found today yet. [Play](" + home + ")"
	}
	rank := hive.RankOf(e.Score, b.Puzzle.MaxScore)
	out := ufmt.Sprintf("# %s\n\n**%d points** - %s - streak %d (best %d)\n\n",
		shortAddr(who), e.Score, rank.Name, p.streakOn(day), p.BestStreak)
	out += "Words today: " + strings.Join(e.Words, ", ") + "\n\n"
	return out + "Share: `" + shareLine(b, e, p.streakOn(day)) + "`"
}

func renderDay(arg string) string {
	n, err := strconv.Atoi(arg)
	if err != nil || n < 1 {
		return "# Not found\n\nUse day/<puzzle number>."
	}
	b := boardOf(n - 1)
	if b == nil {
		return ufmt.Sprintf("# Spellcask #%d\n\nNobody played this day.", n)
	}
	out := ufmt.Sprintf("# Spellcask #%d\n\n%d players - max score %d\n\n## Board\n\n", n, b.entries.Size(), b.Puzzle.MaxScore)
	out += boardTable(b, 10) + "\n## Pangram finders\n\n"
	found := false
	b.entries.Iterate("", "", func(addr string, v any) bool {
		if e := v.(*entry); e.Pangrams > 0 {
			out += ufmt.Sprintf("- %s (%d)\n", shortAddr(address(addr)), e.Pangrams)
			found = true
		}
		return false
	})
	if !found {
		out += "Nobody found one.\n"
	}
	return out
}

// shareLine shows progress without revealing words.
func shareLine(b *dayBoard, e *entry, streak int) string {
	return ufmt.Sprintf("Spellcask #%d · %s · %d pts · %d pangram%s · streak %d",
		b.Puzzle.Number, hive.RankOf(e.Score, b.Puzzle.MaxScore).Name, e.Score, e.Pangrams, plural(e.Pangrams), streak)
}

func plural(n int) string {
	if n == 1 {
		return ""
	}
	return "s"
}

func boardTable(b *dayBoard, n int) string {
	if b.entries.Size() == 0 {
		return "Nobody has scored yet. Be the first.\n"
	}
	out := "| # | Player | Score | Rank | Pangrams |\n|---|---|---|---|---|\n"
	b.top(n, func(place int, who address, e *entry) {
		out += ufmt.Sprintf("| %d | [%s](%s:player/%s) | %d | %s | %d |\n", place, shortAddr(who), home, who,
			e.Score, hive.RankOf(e.Score, b.Puzzle.MaxScore).Name, e.Pangrams)
	})
	return out
}

func shortAddr(a address) string {
	s := a.String()
	if len(s) <= 13 {
		return s
	}
	return s[:6] + "..." + s[len(s)-4:]
}

// hiveSVG draws the seven letters as hexagons, center letter highlighted.
func hiveSVG(p hive.Puzzle) string {
	cell := [7][2]int{{0, 0}, {72, 0}, {36, 62}, {-36, 62}, {-72, 0}, {-36, -62}, {36, -62}}
	c := svg.NewCanvas(300, 280).WithViewBox(0, 0, 300, 280)
	for i, l := range strings.ToUpper(p.Letters()) {
		x, y := 150+cell[i][0], 140+cell[i][1]
		fill := "#f3e3c0"
		if i == 0 {
			fill = "#e8a33d"
		}
		c.Append(svg.NewPolygon(hexPoints(x, y), fill))
		t := svg.NewText(x, y+10, string(l), "#3b2a1a")
		t.Attr.Style = "text-anchor:middle;font:bold 28px sans-serif"
		c.Append(t)
	}
	return c.Render("Hive: center letter " + strings.ToUpper(string(p.Center)) + ", outer letters " + strings.ToUpper(p.Outer))
}

func hexPoints(x, y int) string {
	pts := [6][2]int{{0, -40}, {35, -20}, {35, 20}, {0, 40}, {-35, 20}, {-35, -20}}
	s := ""
	for _, d := range pts {
		s += ufmt.Sprintf("%d,%d ", x+d[0], y+d[1])
	}
	return strings.TrimSpace(s)
}
