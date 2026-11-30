# Spellcask

**A daily seven-letter word puzzle that lives entirely in a Gno.land realm.** Every guess is a transaction, every score is chain state, and the page you play on is drawn by the realm itself. There is no backend.

| | |
|---|---|
| ▶ **Play it live** (Onyx testnet) | https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v3 |
| 🎬 Demo video | _link added at submission_ |
| Network | Gno.land Onyx testnet (`onyx-1`), Gno v1.8.0-rc.1 |
| Status | Live on testnet. Not on mainnet yet. No money at stake. |
| Tests | 37 passing (`gno test ./...`), `gno lint` clean |

Built for the [Gnome Tavern hackathon](https://dorahacks.io/hackathon/gnome-tavern/detail).

## Why

Most games on a public chain have a problem: everything on chain is readable, so any hidden answer leaks. A guessing game like Wordle cannot keep its secret.

Spellcask is built so it has nothing to hide. Each day shows seven letters, one in the center. You find English words of four or more letters that use the center letter and only those seven letters. The word list and the rules are public code. The challenge is finding the words, not guessing a secret. That makes it a game a public chain can host honestly.

## Try it in one minute

1. Install the [Adena](https://adena.app) extension in Chrome and switch it to the Onyx testnet.
2. Get free test GNOT at [faucet.gno.land](https://faucet.gno.land).
3. Open the [live game](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v3) and click **Play today's puzzle**.
4. Type one or more words in the **words** box, separated by spaces, and press **Execute**. Adena opens with your words filled in. Approve.
5. Reload the page. You are on the board, with your rank. Click your name for your words, streak and a share line.

Words that do not count are refused **before you sign**, with a reason, so you never pay for a move that scores nothing:

| You type | Result |
|---|---|
| `glue gene genuinely` (puzzle #1: center G, outer EILNUY) | +18 points. "genuinely" uses all seven letters, a pangram, worth 9 + 7 bonus. |
| `banana` | Refused: uses a letter that is not in the hive. |
| `glue` again | Refused: already found. |
| `gel` | Refused: too short (4 letters minimum). |
| `lily` | Refused: missing the center letter. |

Playing needs Chrome with Adena on a computer. Adena is a browser extension and has no iPhone app, so phones can view the puzzle, the board and player pages but cannot sign moves.

## What was built

Three packages, each with one job.

| Package | Job | State |
|---|---|---|
| [`p/.../wordlist/v1`](gno.land/p/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/wordlist/v1) | 10,530 accepted words in one sorted constant. `Has(word)` is a binary search over byte offsets. Any Gno game can import it. | none |
| [`p/.../hive/v1`](gno.land/p/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/hive/v1) | The rules as pure functions: the 365-day puzzle schedule, `Check` (an ordered rule table that returns the first rule a word breaks), scoring, and the rank table. | none |
| [`r/.../spellcask/v3`](gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v3) | The game: `Play(words)`, per-day boards, per-player streaks, the leaderboard, and `Render`, which draws the SVG hive and every page. | avl trees |

The day comes from block time. Day 0 is the deploy day. Only today's board is ever written, so past days are frozen by construction.

There is **no admin key and no owner function**. Nobody, including the author, can change a puzzle, a score or a word after deploy.

Each day's letters come from a schedule generated offline by [`tools/gen.py`](tools/gen.py) with a fixed seed. Every puzzle in it has 20 to 50 answers and at least one pangram. The schedule stores each puzzle's maximum score, word count and pangram count, and a test rescans the word list for 7 of the 365 puzzles to prove those numbers match.

### Why Gno.land

- **The rules are readable code.** Anyone can open the realm's Source tab and check how a word is judged before they play.
- **The realm is the app.** `Render` draws the page in gnoweb, including the hive as an SVG image. There is no server, database or frontend to trust or keep running.
- **Moves are signed transactions.** A score on the board is chain state written by the player's own wallet.
- **Shared building blocks.** The word list is a package other realms can import; the rules package can be reused for other word games.

## Measured costs

From the real deploy to Onyx on 2026-11-30, as reported by `gnokey`:

| Operation | Gas used (Onyx, gnokey) | Storage deposit (measured on local gnodev) |
|---|---|---|
| Deploy `wordlist/v1` | 106,653,953 | about 8.3 GNOT |
| Deploy `hive/v1` | 20,869,102 | about 3.2 GNOT |
| Deploy the game realm (v2) | 35,035,420 | about 2.6 GNOT |
| `Play`, first move of the day (local gnodev) | about 14,000,000 | about 8.9 KB |
| `Play`, a later move (local gnodev) | about 14,900,000 | about 100 bytes |

A single word lookup costs about 230,000 gas. Full tables are in [docs/design.md](docs/design.md).

## Real vs simplified

| Piece | Status |
|---|---|
| Word checking, scoring, ranks, streaks, leaderboard | Real, on Onyx testnet |
| Wallet signing | Real, through Adena with gnoweb's function form |
| Usernames on the board | Real: shows a registered `r/sys/users` name, else a short address |
| Puzzle schedule | 365 puzzles, then repeats. Puzzle numbers keep counting. |
| Mainnet | Not deployed yet |
| Phones | View only (no mobile Gno wallet exists) |
| Fair play | Not enforced. All answers are derivable from public data, so a solver bot can find every word. No money is at stake, so the board is for fun. |
| Answers for past days | Not shown yet |

## Versions

Deployed Gno packages cannot be changed, so fixes ship as new paths.

- `spellcask/v1`: first deploy. Its Play link opened Adena before the player had typed any words.
- `spellcask/v2`: Play opens gnoweb's function form instead, so words are filled in before Adena appears.
- `spellcask/v3`: adds a "How to play" section to the main page. **This is the current version.**

`wordlist/v1` and `hive/v1` are unchanged and shared by all three.

## Run and test locally

```sh
# Gno v1.8.0-rc.1 tools: https://github.com/gnolang/gno/releases/tag/v1.8.0-rc.1
gno test ./...
gno lint ./...
```

To deploy under your own address: `sh tools/deploy.sh <gnokey key name> https://rpc.onyx.testnets.gno.land:443 onyx-1`. The script rewrites package paths to the key's address, skips packages that are already live, and waits for Onyx's package approval. A step-by-step guide for macOS is in [docs/deploy-mac.md](docs/deploy-mac.md).

## Project layout

```text
gno.land/p/<addr>/wordlist/v1   word list package (words.gno is generated)
gno.land/p/<addr>/hive/v1       rules package (schedule.gno is generated)
gno.land/r/<addr>/spellcask/v3  the game realm
tools/gen.py                    generates words.gno and schedule.gno
tools/deploy.sh                 idempotent deploy to any Gno chain
tools/setaddr.sh                rewrites package paths to a deployer address
docs/design.md                  design, measurements and every accepted change
```

## Credits

- Word list: [`popular.txt`](https://github.com/dolph/dictionary) by Dolph Mathews, the common words found in both the public-domain ENABLE list and Wiktionary's word frequency lists. Filtered to words of 4+ letters with no S and at most seven distinct letters.
- Scoring follows the familiar daily-bee rules: 4 letters = 1 point, longer words 1 point per letter, pangrams +7.
- Built by AJ ([@Plutoski](https://github.com/Plutoski)) with Claude.

MIT licensed. See [LICENSE](LICENSE).
