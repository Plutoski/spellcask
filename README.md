<p align="center"><img src="assets/spellcask-logo.jpg" alt="Spellcask: one hive a day, on Gno.land" width="640"></p>

# Spellcask

[![tests](https://github.com/Plutoski/spellcask/actions/workflows/test.yml/badge.svg)](https://github.com/Plutoski/spellcask/actions/workflows/test.yml)

**A daily seven-letter word puzzle that lives entirely in a Gno.land realm.** Every guess is a transaction, every score is chain state, and the page you play on is drawn by the realm itself. There is no backend.

| | |
|---|---|
| ▶ **Play it live** (Onyx testnet) | https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4 |
| Demo video | [Watch the 100-second demo on YouTube](https://youtu.be/LLFI8Q6QGGE) |
| Brewery video | [Watch the one-minute Brewery demo on YouTube](https://youtu.be/Z-QHJg_PoU4) |
| Network | Gno.land Onyx testnet (`onyx-1`), Gno v1.8.0-rc.1 |
| Status | Live on testnet. Not on mainnet yet. No money at stake. |
| Tests | `gno test ./...` and `gno lint` run in CI on every push |

Built for the [Gnome Tavern hackathon](https://dorahacks.io/hackathon/gnome-tavern/detail).

<img src="assets/spellcask-v4.png" alt="Spellcask main page on Onyx: a hive of seven letters with the copper center letter, the day's counts and How to play" width="720">

_The live main page on the Onyx testnet, puzzle #1, as the realm renders it._

## Why

Everything on a public chain is readable, so a game with a hidden answer leaks it. A guessing game like Wordle cannot keep its secret on chain.

Spellcask is built so it has nothing to hide. Each day shows seven letters, one in the center. You find English words of four or more letters that use the center letter and only those seven letters. The word list and the rules are public code. The challenge is finding the words, not guessing a secret. That makes it a game a public chain can host honestly.

## Check it in 30 seconds, no wallet needed

1. Open the [live game](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4): the hive, counts and board are drawn by the realm's `Render`.
2. Open [puzzle #1's page](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:day/1) (or any `:day/<n>` before today's number): the letters, the board, the first finders and the full answer list.
3. Open the [rules package source](https://onyx.testnets.gno.land/p/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/hive/v1$source&file=check.gno): `rules` is the ordered table that judges every word.
4. From a terminal: `gnokey query vm/qrender --data "gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:" -remote https://rpc.onyx.testnets.gno.land:443`

## Played on Onyx

Three wallets played puzzle #1 on 2026-11-30, and play continued on puzzle #2 on 2026-12-01. Each hash opens the transaction from the Onyx RPC. Each player link opens that player's page as the realm renders it.

| Block | Player | Words sent | Result | Gas used | Transaction |
|---|---|---|---|---|---|
| 1531552 | [g1cx7y…4e5y](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:player/g1cx7y6gasl62w9ufrq82jpe54scfxgsra8e4e5y) | `glue gene genuinely` | 18 points, first pangram of the day | 14,771,295 | [`BA19F622…EB127E`](https://rpc.onyx.testnets.gno.land/tx?hash=0xBA19F622EEA189D02171DD5F59239EFF3006F6B742F038744858CA59B8EB127E) |
| 1531565 | [g1wu40…yl38](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:player/g1wu40lfve29tzyhvl974yfagc5vrkefnxpkyl38) | `lung lunge lying` | 11 points | 15,260,424 | [`B00CC7AA…4F23DC`](https://rpc.onyx.testnets.gno.land/tx?hash=0xB00CC7AA73DA634301F681FD8D58AFF89A7823D95C003BAE15C34CBDCA4F23DC) |
| 1531574 | [g1lcp9…mkxt](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:player/g1lcp94qxhd28gqt7hl29sndk0xc46nxdw84mkxt) | `gill ginny giggle` | 12 points | 15,906,008 | [`26402C27…579B3A`](https://rpc.onyx.testnets.gno.land/tx?hash=0x26402C27B4C67E8DA84CBC1E1E4A4398C83DD5C5414323EDE4BA3F1BA2579B3A) |
| 1531816 | [g1lcp9…mkxt](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:player/g1lcp94qxhd28gqt7hl29sndk0xc46nxdw84mkxt) | `genuinely glee` | +17 (pangram 9 + 7 bonus, glee 1): 29 points, rank Regular | 15,663,238 | [`3B13D9E2…1AF694`](https://rpc.onyx.testnets.gno.land/tx?hash=0x3B13D9E2D97D0E148D6375720AC5B19D6CB74BCE313407822975E069671AF694) |
| 1546131 | [g1lcp9…mkxt](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:player/g1lcp94qxhd28gqt7hl29sndk0xc46nxdw84mkxt) | `ache chic hair hear harm` (puzzle #2) | 5 points; streak 2 | 16,637,837 | [`F004F3A9…E5E186`](https://rpc.onyx.testnets.gno.land/tx?hash=0xF004F3A920F08D2922BB13974440C423EB1979CC89050C8DF4B5958690E5E186) |
| 1546155 | [g1lcp9…mkxt](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:player/g1lcp94qxhd28gqt7hl29sndk0xc46nxdw84mkxt) | `ache chic hair hear harm chair charm chime` (puzzle #2) | +15 for the three new words, 20 points; the five repeats score nothing | 17,718,696 | [`48C07E5C…5095EC`](https://rpc.onyx.testnets.gno.land/tx?hash=0x48C07E5C843DEAE1EF6BD05F08A04641E7E389C5EF6A29459FF2C3A24D5095EC) |

The [puzzle #1 page](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4:day/1) shows that day's final board and full answer list, drawn by `Render`.

## Play in one minute

1. Install the [Adena](https://adena.app) extension in Chrome and switch it to the Onyx testnet.
2. Get free test GNOT at [faucet.gno.land](https://faucet.gno.land).
3. Open the live game and click **Play today's puzzle**.
4. Type up to 64 words in the **words** box, separated by spaces, commas or new lines, and press **Execute**. Adena opens with your words filled in. Approve.
5. Reload the page. You are on the board with your rank. Click your name for your progress, streak and a share line.

How words are judged (today's letters are on the live page; the examples use puzzle #1: center **G**, outer E I L N U Y):

| You type | Result |
|---|---|
| `glue gene genuinely` | +18. "genuinely" uses all seven letters, a pangram: 9 points + 7 bonus. |
| `banana` | Not scored: uses a letter that is not in the hive. |
| `glue` again | Not scored: already found. |
| `gel` | Not scored: too short (4 letters minimum). |
| `lily` | Not scored: missing the center letter. |

If **no** word in a move scores, the move fails in Adena's simulation and is refused before you sign, so it costs nothing. If some words score and others do not, the move goes through and the reply lists the words that did not count.

Playing is tested with the Adena Chrome extension on a computer. Adena's mobile app is still in development, so phones can view every page but not sign moves yet.

## What was built

Four packages, each with one job. Two are pure packages that the two realms share unchanged.

| Package | Job | State |
|---|---|---|
| [`p/.../wordlist/v1`](gno.land/p/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/wordlist/v1) | 10,530 accepted words in one sorted constant. `Has(word)` is a binary search over byte offsets. Any Gno game can import it. | none |
| [`p/.../hive/v1`](gno.land/p/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/hive/v1) | The rules as pure functions: the 365-day puzzle schedule, `Check` (an ordered rule table that returns the first rule a word breaks), scoring and the rank table. | none |
| [`r/.../spellcask/v4`](gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/spellcask/v4) | The game: `Play(words)`, today's top 10, streaks, first finders, and `Render`, which draws the SVG hive and every page. | avl trees |
| [`r/.../brewery/v1`](gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/brewery/v1) | Player-made hives: `Brew(center, outer)` counts a new hive's words with `wordlist/v1` and `hive/v1`, `Play(brew, words)` scores them by the same rules, and `Tip(brew)` forwards attached GNOT to the brewer. | avl trees |

```text
Adena ──signs──▶ spellcask/v4.Play ──checks──▶ hive/v1.Check ──looks up──▶ wordlist/v1.Has
                        │
                        └── Render ──▶ gnoweb page (hive SVG, board, day pages, player pages)

Adena ──signs──▶ brewery/v1.Brew ──counts with──▶ wordlist/v1.Each + hive/v1.Check
Adena ──signs──▶ brewery/v1.Play ──checks──▶ hive/v1.Check ──looks up──▶ wordlist/v1.Has
Adena ──signs──▶ brewery/v1.Tip (+ugnot) ──banker──▶ the brewer's address
```

Design points a reviewer can check in the code:

- **No admin key, no owner function.** Nobody, including the author, can change a puzzle, a score or a word after deploy.
- **Only players count.** `Play` accepts calls signed by a user (a direct call or a `MsgRun` script); a call coming from another realm is refused, so a proxy contract cannot pool players into one board row.
- **Validate, then write.** A move that scores nothing writes no state. Moves are capped at 2,048 bytes and 64 words before any splitting work, so an oversized move fails cheaply.
- **No spoilers.** Today's words never appear on any page. Player pages show "N of M words found" and points to the next rank; a day's answers appear only once the day is over.
- **Bounded pages.** Render work does not grow with the number of players: the board keeps a top 10 and the day page keeps counters.
- **Time from the chain.** The day comes from block time. Day 0 is the deploy day. Past days are frozen because only today's state is ever written.

Each day's letters come from a schedule generated offline by [`tools/gen.py`](tools/gen.py) with a fixed seed; rerunning it reproduces both data files exactly. Every puzzle has 20 to 50 answers and at least one pangram. Tests rescan the word list to prove the stored totals and the day pages' answer lists.

### The Brewery: other realms building on the packages

[`brewery/v1`](https://onyx.testnets.gno.land/r/g1wkfkpkx3vtm3zxek4h959m6hgp4nuzursulalw/brewery/v1) is a second realm that imports `wordlist/v1` and `hive/v1` exactly as the daily game does, without changing them. It shows the packages are building blocks, not just parts of one game.

▶ [Watch the one-minute Brewery demo](https://youtu.be/Z-QHJg_PoU4): brewing a hive, the board, a tip and a refused duplicate, all on Onyx.

- **Brew.** A player picks a center letter and six others. The realm walks the word list once, judging each candidate with `hive.Check`, and stores the hive with its word count, pangrams and max score. A hive needs at least 10 words and a pangram, the same bar as the daily puzzles. Each hive can be brewed once, and each player can brew once per UTC day.
- **Play.** Any other player plays a brew by its number, with the daily game's rules, caps and refusals. A brewer cannot play their own hive.
- **Tip.** GNOT attached to `Tip` goes straight to the brewer through the realm banker. The realm keeps nothing, so no funds sit in it. Only a direct call from a wallet can tip: scripts and other realms are refused, because in a `MsgRun` script the attached coins never reach the realm.

Filetests check the tip path end to end (2.5 GNOT attached to a tip reaches the brewer and the realm's balance stays at 0), refuse a script that tries to tip with coins it never sent, and show that a crafted page path cannot inject links into the brewery's pages.

### Why Gno.land

- **The rules are readable code.** Anyone can open the Source tab and check how a word is judged before playing.
- **The realm is the app.** `Render` draws every page in gnoweb. There is no server, database or frontend to trust or keep running.
- **Moves are signed transactions.** A score on the board is chain state written by the player's own wallet.
- **Shared building blocks.** The word list is a package any realm can import; the rules package can serve other word games.

## Measured costs

Deploy gas is from the real Onyx deploys on 2026-11-30, as reported by gnokey. First-move gas is from the first three Onyx plays above. The other play and Render figures are from a local gnodev chain on the same Gno version.

| Operation | Gas | Storage |
|---|---|---|
| Deploy `wordlist/v1` (Onyx) | 106,653,953 | about 8.3 GNOT |
| Deploy `hive/v1` (Onyx) | 20,869,102 | about 3.2 GNOT |
| Deploy the game realm v4 (local) | about 76,400,000 | 38,722 bytes |
| A new player's first move (Onyx, first 3 plays) | 14.8M to 15.9M | about 3,700 bytes (v3: 8,500) |
| A repeat move (local) | about 14.4M | 25 bytes |
| The largest legal move, 2,048 bytes (local) | about 38.3M | |
| An oversized 15 KB move, refused (local) | about 3.7M | none |
| Render today's page (local) | about 50M | |
| Render a past day with all its answers (local) | about 311M | |

## Real vs simplified

| Piece | Status |
|---|---|
| Word checking, scoring, ranks, streaks, top 10, first finders | Real, on Onyx testnet |
| Wallet signing | Real, through Adena with gnoweb's function form |
| Brewery tips | Real ugnot moved by the realm banker to the brewer. Testnet GNOT has no market value. |
| Usernames on the board | Real: a registered `r/sys/users` name, else a short address |
| Puzzle schedule | 365 puzzles, then repeats. Puzzle numbers keep counting. |
| Mainnet | Not deployed yet |
| Phones | View only until Adena's mobile app ships |
| Fair play | Honor system. Every answer is derivable from public data, so a solver script can find every word. No money is at stake. |
| Player history | A player's page shows today and their streak; past days' words are not stored per player |

## Versions

Deployed Gno packages cannot be changed, so fixes ship as new paths. `wordlist/v1` and `hive/v1` are unchanged and shared by every version.

- `spellcask/v1`: first deploy. Its Play link opened Adena before the player had typed any words.
- `spellcask/v2`: Play opens gnoweb's function form, so words are filled in before Adena appears.
- `spellcask/v3`: a How to play section on the main page.
- `brewery/v1`: a second realm for player-made hives, built on the same two packages.
- `spellcask/v4`: **current.** Fixes from an adversarial review: no spoilers on player pages, past-day answers, any whitespace or punctuation between words, size caps, user-only plays, 56% less storage per new player, bounded day pages, tied places, first finders, and links back on every page.

## Run and test locally

```sh
# Gno v1.8.0-rc.1 tools: https://github.com/gnolang/gno/releases/tag/v1.8.0-rc.1
export GNOROOT=/path/to/a/gno/checkout/at/v1.8.0-rc.1
python3 tools/seedcache.py "$GNOROOT/examples" "$(gno env GNOHOME)/pkg/mod"   # optional: seeds the module cache so tests run offline
gno test ./...
gno lint ./...
```

To deploy under your own address: `sh tools/deploy.sh <gnokey key name> https://rpc.onyx.testnets.gno.land:443 onyx-1`. The script rewrites package paths to the key's address, checks the key can pay each deposit, skips packages that are already live, and waits for Onyx's package approval.

## Project layout

```text
gno.land/p/<addr>/wordlist/v1   word list package (words.gno is generated)
gno.land/p/<addr>/hive/v1       rules package (schedule.gno is generated)
gno.land/r/<addr>/spellcask/v4  the game realm
gno.land/r/<addr>/brewery/v1    player-made hives and tips, on the same packages
tools/gen.py                    generates words.gno and schedule.gno
tools/deploy.sh                 idempotent deploy to any Gno chain
tools/setaddr.sh                rewrites package paths to a deployer address
tools/seedcache.py              seeds gno's module cache for offline tests and CI
.github/workflows/test.yml      CI: gno test and gno lint at the pinned Gno release
```

## Credits

- Word list: [`popular.txt`](https://github.com/dolph/dictionary) by Dolph Mathews, the common words found in both the public-domain ENABLE list and Wiktionary's word frequency lists. Filtered to words of 4+ letters with no S and at most seven distinct letters.
- Scoring follows the familiar daily-bee rules: 4 letters = 1 point, longer words 1 point per letter, pangrams +7.
- Built by AJ ([@Plutoski](https://github.com/Plutoski)).

MIT licensed. See [LICENSE](LICENSE).
