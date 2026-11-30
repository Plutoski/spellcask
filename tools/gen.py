#!/usr/bin/env python3
"""Generate words.gno and schedule.gno from data/popular.txt.

Deterministic (fixed seed) and rerunnable:  python3 tools/gen.py
Writes into gno.land/p/<addr>/{wordlist,hive}/v1, wherever setaddr.sh left them.
"""
import glob, itertools, os, random, re, sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SEED, PUZZLES, MIN_WORDS, MAX_WORDS = 20261130, 365, 20, 50


def points(w):
    base = 1 if len(w) == 4 else len(w)
    return base + (7 if len(set(w)) == 7 else 0)


def pkgdir(name):
    hits = glob.glob(os.path.join(ROOT, "gno.land", "p", "*", name, "v1"))
    if len(hits) != 1:
        sys.exit(f"want exactly one gno.land/p/*/{name}/v1, found {hits}")
    return hits[0]


def load():
    src = (w.strip() for w in open(os.path.join(ROOT, "data", "popular.txt")))
    return sorted({w for w in src
                   if re.fullmatch("[a-z]{4,}", w) and "s" not in w and len(set(w)) <= 7})


def puzzles(words):
    """Every (center, letters) puzzle with MIN..MAX answers, as sorted tuples."""
    byset = defaultdict(list)
    for w in words:
        byset[frozenset(w)].append(w)
    out = []
    for letters in sorted({s for s in byset if len(s) == 7}, key=sorted):
        inside = [w for s, ws in byset.items() if s <= letters for w in ws]
        for c in sorted(letters):
            ans = [w for w in inside if c in w]
            pan = sum(1 for w in ans if len(set(w)) == 7)
            if MIN_WORDS <= len(ans) <= MAX_WORDS and pan <= 9:
                score = sum(points(w) for w in ans)
                assert score <= 999
                out.append((c, "".join(sorted(letters - {c})), score, len(ans), pan))
    return out


def raw(name, doc, body):
    return f"package {name}\n\n// {doc}\nconst {body[0]} = `\n{body[1]}`\n"


def main():
    words = load()
    wl = raw("wordlist", "list holds the accepted words, sorted, one per line.\n"
             "// It starts with a newline so every word is delimited on both sides.",
             ("list", "\n".join(words) + "\n"))
    wl += f"\n// count is the number of words in list.\nconst count = {len(words)}\n"
    open(os.path.join(pkgdir("wordlist"), "words.gno"), "w").write(wl)

    pool = puzzles(words)
    picked = random.Random(SEED).sample(pool, PUZZLES)
    recs = "".join(f"{c}{o}{s:03d}{n:02d}{p}\n" for c, o, s, n, p in picked)
    sched = raw("hive", "schedule holds one 14-byte record per puzzle: center, six outer\n"
                "// letters, max score (3 digits), words (2), pangrams (1), newline.\n"
                "// It starts with a newline, like the word list.", ("schedule", recs))
    open(os.path.join(pkgdir("hive"), "schedule.gno"), "w").write(sched)
    print(f"{len(words)} words, {len(pool)} candidate puzzles, {len(picked)} scheduled")


main()
