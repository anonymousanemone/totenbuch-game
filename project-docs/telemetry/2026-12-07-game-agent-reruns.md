# Game-agent reruns and cost recovery, 2026-12-07

Four CLI runs of the `game-agent` (outer `claude-haiku-5-5`, subagent `claude-sonnet-5-5`, `--max-budget-usd 1.00`), plus recovered costs for the two Dec 6 runs that errored without one. P02 is the Dec 5 web playtester (the traces are still named `robin-totenbuch-trace-*`).

## Runs

| Run | Agent version | Notes | Cost | Wall time | CLI result | Validator |
|---|---|---|---|---|---|---|
| P01 v3, Dec 6, with notes | v3 `12fbc87` | yes | USD 1.023 (recovered) | n/a | errored, no cost | 7 flags, not inspected |
| P02 v2, Dec 6, earlier no-notes rerun | v2 `0d7a527` | no | USD 0.796 (recovered) | n/a | errored, no cost | n/a |
| [P02 v2, Dec 7, rerun](2026-12-07-p02-alpha-1.0-v2-no-notes-rerun-game-agent-report.md) | v2 `0d7a527` (worktree) | no | USD 1.023 | 317 s | errored after the report was saved | 3 flags, all false matches |
| [P01 v3, Dec 7, with notes](2026-12-07-p01-v3-with-notes-rerun-game-agent-report.md) | v3 `12fbc87` | yes | USD 1.038 | 328 s | errored after the report was saved | 7 flags, all false matches |
| [P01 v3, Dec 7, no notes](2026-12-07-p01-v3-no-notes-game-agent-report.md) | v3 `12fbc87` | no | USD 1.040 | 310 s | errored after the report was saved | 6 flags, all false matches |
| [P01 v1, Dec 7, no notes](2026-12-07-p01-v1-no-notes-game-agent-report.md) | v1 `51719a8` (worktree) | no | USD 0.744 | 385 s | success | 5 flags, all false matches |

Each Dec 7 run keeps its prompt, scripted summary, empty `run.json` and `stderr.txt` under `2026-12-07-<run>-*`. With notes, the prompt pasted the eight live-observer bullets from the Nov 29 Playtest Log entry and told the agent not to read the log itself.

**Why they errored.** Every run ended with `Error: No messages returned from query` and an empty JSON result, after the report had been written. The recovered costs are all just over USD 1.00, so the budget cap ended the session before the CLI could return its summary. Going over the cap is accepted.

**How costs were recovered.** Summed the deduplicated assistant-message token usage in each CLI session transcript and its subagent transcripts, priced per model (input, output, cache read, cache write). The prices were fitted to the runs that did record a cost and reproduce them exactly: USD 0.640 (Dec 5), 0.723, 0.720 and 0.756 (Dec 6). Transcripts: `017be342`, `2727f63c`, `320ad69e`, `a3368dbf` (fit); `2f45ca20`, `79924df5`, `7191d674`, `be79cb23`, `fb23d176` (recovered).

**Validator flags.** `tools/check_report.py` reads the first count within 120 characters after a puzzle id. Every Dec 7 flag is one of three false matches, and none disagrees with the trace:
- a list of puzzles followed by one puzzle's count ("E31, E33 … fell in two to five tries. E32 took 12 attempts");
- a partial count: 13 E39 failures before P01 switched to E40, or 26 E37 attempts after P02 returned;
- a sum across groups: 19 E39 attempts = 17 player + 2 author.

## Old P01 report (Nov 29) against the new one with notes (Dec 7)

The old report is [Nov 29, Sonnet, live](2026-11-29-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e-game-agent-sonnet-report.md), 1,654 words. The new one is the v3 with-notes rerun, 3,599 words.

- **Same conclusions.**
  - E39 (Apep) is the top issue: 17 player failures, then the author's takeover.
  - The trace cannot tell a guidance problem from an execution problem, so both reports ask for per-wave logging.
  - The 237.6 s Offerings attempt is logged `quit` after `rite_complete`.
  - Dangers opened with a 269 s idle gap.
  - The Hint button was never used in Dangers.
- **New report adds.**
  - A run-basis section: dirty tree, `unlock_all`, and levels restored from the author's own save.
  - The priest used as the main guide at the table (28 clicks).
  - The Bulls press-release pattern on the plumes.
  - A walking-speed analysis behind P01's sprint request.
  - The journal was never opened.
  - A ranked issue table with what would separate causes.
  - Eight questions for the next playtest.
- **Old report's gaps, closed.** The old report said it had not read attempts 12–60 and guessed the hint ladder repeated. The new one reads every attempt through `trace_moments.py` and checks the hint text in `puzzles.json`.
- **Trade-off.** The new report is about twice as long and costs about USD 1.04. The old one cost USD 0.294 (a Haiku outer session and the Sonnet subagent) under a USD 0.25 cap, and was stopped after the report was written; its Write was denied, so the text was recovered from the run record ([evaluation](2026-11-29-game-agent-sonnet-evaluation.md)).

## P01 with notes against without notes (both Dec 7, v3)

- **Both found** E39 as the top issue, the Offerings `quit` defect, the tight Bulls drop zone and the unused Dangers Hint.
- **Only with notes:**
  - It knew which results were coached (Standards, the goose, E40, the snakes) and set them aside as confounded.
  - It knew the restored levels came from the author's save.
  - It connected the walking speeds to P01's sprint request.
- **Only without notes:**
  - It flagged the session as a possible replay, not a first exposure, and asked.
  - It counted E40 as the player's own win.
  - It found two logging gaps: the `ankh38`/`sail38` click burst, and the unlogged [shift] (heka) modifier in E32.
- **Cost:** the same (USD 1.038 and 1.040). The notes changed what the agent could attribute, not what it found in the trace.

## Dec 6 validator flags, checked

Every flag on the Dec 5 and Dec 6 reports is a false match of the same three kinds: Dec 5 v1 (1), Dec 6 v1 no notes (1), Dec 6 v2 (2), Dec 6 v3 with notes (2), Dec 6 P01 v3 with notes (7). Examples: "0 wins" read as an attempt count, "5 quits at offerings" after `e37`, "59 took 29 attempts" after `e39`.

## P01 v1 without notes (Dec 7)

Run from a checkout of `51719a8` with the later runs' question text; its shell was limited to `trace_summary.py`, as the v1 definition says. It found Apep as the top issue (17 failures), that the first dodge came about 58 s into E39, that Hint was never used in Dangers, and that the Offerings `quit` came 4 s after the table was complete. It noted the restored save, `unlock_all` and the dirty tree. Against v3 without notes (USD 1.040) it cost USD 0.744 and was shorter (2,806 words against 3,783); it did not raise the replay question or the two logging gaps.

## P02 v2 rerun

The rerun reached the same ranking as the Dec 6 v2 report:
1. E37 (32 attempts)
2. the E38/E39 ankh path
3. Offerings
4. Standards
5. Survival 59's caption clicks

It quoted the `life_clue` text from `puzzles.json` but did not find the logged Apep assist (`automatic_assist`, `dangers.life_clue`, file 2 T:1131). Only the interactive Dec 5 report found it; the Dec 6 v3 report with notes says no life clue was seen, which the trace contradicts.
