# Totenbuch Playtest Log

**Status:** Initial (G2/G3).

## November 29, 2026 · Desktop playtest

- **Test question.** The GDD asks whether a player who inspects figures before acting can solve puzzles without hints. The trace can show the order of recorded actions and Hint use.
- **Participant and consent.** External player P01. Before the run, the author asked for consent verbally and told the player the session would be recorded. P01 agreed verbally.
- **Prior exposure.** P01 took part in earlier playtests about two weeks before, around the midterm, and never played through fully. P01 knew that the game asks the player to read and solve puzzles. P01 had not played most of the individual puzzles, especially Procession's, and had played two Dangers levels, the two crocodile levels.
- **Build and configuration.** Godot 4.7.2 desktop debug, commit `96d688390d0acb19c1a85974f182e63a43cb7fcf` plus uncommitted changes. Trace format 1. The save came from the author's own testing, so its restored levels do not reflect P01's progress. The debug build made all levels selectable. The trace records no debug shortcuts. The build is commit `96d6883` with uncommitted changes. Six of its files were edited at 21:47–21:51, before the trace started at 21:54 local, and are unchanged in commit `2564abd`: `procession/puzzles.json`, `dangers/puzzles.json`, `puzzles.gd`, `procession.gd`, `levels.json` and `debug_menu.gd`. Commit `2564abd` (23:10) also holds ten gameplay files edited after the session ended, among them `dangers.gd`, `two_snakes.gd`, `scroll.gd`, `menu.gd` and `messages.json`. It is therefore not the played build.
- **Procedure.** P01 played the desktop build with trace logging enabled. The author took over during E39 for the final two attempts. The author's notes of P01's comments and of the session are quoted word for word in the tracker entry [Playtest completed](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a).
- **What P01 said.** P01 suggested a sprint function, especially for Procession, where travelling took long toward the end.
- **Coaching (author's account after the session; the trace does not show it).** The author gave a small amount of coaching in Standards, the stand, sun disc and lotus puzzle, and in the goose step of Offerings. The author also gave brief extra instructions at the start of Haul and during assembly of the offerings table. In Dangers, the author told P01 which end of the ass is its head and that it must be speared when it rises (the Eater of the Ass, E40). The times are unrecorded.
- **Observations from the author (not in the trace).** In Offerings, P01 did not see the faint mark showing where each bread piece goes. P01 knew which piece to look for but not where to put it, struggled for a while, and had to press a few times. The four round breads share one shape and are hard to tell apart, which caused some confusion. In the Eater of the Ass fight, the ass's head was not obvious. P01 needed to be told which end it is and when to spear it. Apep (E39) took many tries. The author judges it needs to be easier, by slowing it down, widening the hit area, or both.
- **Trace.** Run `faec2d6d-b8ba-48a3-a4ba-f3981d1c633e`, 1,584 events, closed normally. Procession and Dangers each recorded a finish, followed by entry into Survival (lines 793, 1580 and 1582).
- **Observations.** The player opened figure descriptions before the first puzzle action in Procession and Dangers. Four Hint presses delivered four Standards sorting hints before the solve (lines 509–545).
- **Manually added observer note.** The external player tried E39 (Apep) 17 times without winning. The author took over because the fight was too hard, lost once, and won the final attempt. Keep all attempts in the timeline. Trace attempt IDs `61` and `62` are the author’s (lines 1549–1579). The trace records thrust inputs. It does not show how many waves the external player successfully pressed before losing progress.
- **Interpretation and remaining questions.** P01 inspected figures and still used the Standards hints. The trace shows when hints were used. It leaves these open:
  - **Offerings.** The table took 237.6 seconds, with 26 drops, 25 parks and 25 placements (lines 172–429). The table was complete at line 430, and the attempt was logged as a quit at line 431. The goose step then took two attempts. The first quit after 21.4 seconds with two floor drops and one shelf park (lines 434–452), and the second placed the goose in 10.3 seconds (lines 708–717). The trace does not show what P01 understood in between.
  - **Standards.** Four hints came before the win (lines 509–545). It is unknown whether P01 needed them.
  - **Dangers fights.** E32 took 11 failures before the win, E35 took 6, and E39 took 17 without a win. The trace does not show whether the obstacle was understanding the cue or executing the move. The author made E39 easier without waiting for that answer, so the next playtest checks the result and not the cause.
- **Change and verification.** Hold the second press of a same-arrow double tap to sprint through the scroll. For Apep (E39), the author lowered the final wave speed in the easier fight and the hit area grew by 2 plate px across. The Offerings placement marks and breads and the E40 ass’s head remain open. The [Tech Lead to QA handoff](../agent-team/handoffs/2026-11-29-tech-to-qa-playtest.md) lists the tests. `script_regressions` (sprint input and the target edge), `walk_regressions` and the Dangers autotest passed on 2026-11-29. Neither change has been played by a person yet. The second external playtest, without coaching, is pending.

The [tracker entry](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a) records the takeover. The [raw trace](telemetry/playtraces/faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl) lives in the local checkout and is Git-ignored.

### Deterministic baseline

The [saved baseline](telemetry/2026-11-29-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e-summary.txt) reports attempt outcomes, durations, visit outcomes, descriptions and hints with trace line numbers. Lines 66 and 78 give the external player and author E39 counts. Lines 84–89 give the Standards Hint counts and deliveries.

The source JSONL has SHA-256 `87de2fd8c94fad8981547260c6e35c3d1149b9c1aabdf57329a372a0d0ef7750`. From the repository root, run this to reproduce the saved output.

```bash
cd project-docs/telemetry/playtraces
python3 ../../../tools/trace_summary.py \
  faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl \
  --author-attempt faec2d6d-b8ba-48a3-a4ba-f3981d1c633e:61 \
  --author-attempt faec2d6d-b8ba-48a3-a4ba-f3981d1c633e:62
```

### Related agent evaluation

The `game-agent` (Claude Sonnet 5.5) analyzed the recorded session after play. The evaluation links the exact prompt and report, documents the budget and cost, and checks the agent's claims against the baseline and trace. [G2/G3 live agent evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md)
