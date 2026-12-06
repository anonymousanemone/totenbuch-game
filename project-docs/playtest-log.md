# Totenbuch Playtest Log

**Status:** Update, with the December 5 external web playtest and its follow-up fixes.

## November 29, 2026 · Desktop playtest

- **Test question.** The GDD asks whether a player who inspects figures before acting can solve puzzles without hints. The trace can show the order of recorded actions and Hint use.
- **Participant and consent.** External player P01. Before the run, the author asked for consent verbally and told the player the session would be recorded. P01 agreed verbally.
- **Prior exposure.** P01 took part in earlier playtests about two weeks before, around the midterm, and never played through fully. P01 knew that the game asks the player to read and solve puzzles. P01 had not played most of the individual puzzles, especially Procession's, and had played two Dangers levels, the two crocodile levels.
- **Build and configuration.** Godot 4.7.2 desktop debug, commit `96d688390d0acb19c1a85974f182e63a43cb7fcf` plus uncommitted changes. Trace format 1. The save came from the author's own testing, so its restored levels do not reflect P01's progress. The debug build made all levels selectable. The trace records no debug shortcuts. The build is commit `96d6883` with uncommitted changes. Six of its files were edited at 21:47–21:51, before the trace started at 21:54 local, and are unchanged in commit `2564abd`: `procession/puzzles.json`, `dangers/puzzles.json`, `puzzles.gd`, `procession.gd`, `levels.json` and `debug_menu.gd`. Commit `2564abd` (23:10) also holds ten gameplay files edited after the session ended, among them `dangers.gd`, `two_snakes.gd`, `scroll.gd`, `menu.gd` and `messages.json`. It is therefore not the played build.
- **Procedure.** P01 played the desktop build with trace logging enabled. The author took over during E39 for the final two attempts. The author's notes of P01's comments and of the session are quoted word for word in the tracker entry [Playtest completed](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a).
- **What P01 said.** P01 suggested a sprint function, especially for Procession, where travelling took long toward the end.
- **Coaching (author's account after the session; the trace does not show it).** The author gave a small amount of coaching in Standards, the stand, sun disc and lotus puzzle, and in the goose step of Offerings. The author also gave brief extra instructions at the start of Haul and during assembly of the offerings table. In Dangers, the author told P01 which end of the ass is its head and that it must be speared when it rises (the Eater of the Ass, E40). The author also told P01 that the snakes attack in the order they appear on the screen (the large view of the snakes with wiggling tails). After that P01 worked out the Heka clue in the crocodile level and the two-snakes clue without trouble. The times are unrecorded.
- **Observations from the author (not in the trace).** In Offerings, P01 did not see the faint mark showing where each bread piece goes. P01 knew which piece to look for but not where to put it, struggled for a while, and had to press a few times. The four round breads share one shape and are hard to tell apart, which caused some confusion. In the Eater of the Ass fight, the ass's head was not obvious. P01 needed to be told which end it is and when to spear it. Apep (E39) took many tries. The author judges it needs to be easier, by slowing it down, widening the hit area, or both.
- **Author's reading, 2026-11-30 (not in the trace).** The author's own interpretation, added after the session.
  - **Looking before acting.** P01 read descriptions before acting, solved most puzzles without help, and spotted the double snakes in Dangers unaided. The author reads the places where P01 stalled as gaps in the instructions more than in the player. The aim is that every puzzle can be solved without pressing Hint.
  - **Standards.** P01 found the clue but was too impatient to memorize the order, which the author reads as the reason for the four Hint presses. Journals would help memorization. The author put them out of scope for G3: they add decisions and issues that take away from the gameplay, and memorization is so far limited to Standards.
  - **Offerings.** With several cues on screen at once (where a piece goes, what comes next), P01 was sometimes distracted.
  - **Pace.** Moving back and forth along the scroll was slow, most of all at the end while gathering the objects. P01 asked for the sprint.
  - **Instruction gaps found.** In Procession P01 noticed that the stela had changed and now showed the lotus-stand pattern, but did not realise a stand had to be placed; the author had to point out that P01 had seen it before. The goose was forgotten and hard to understand (lower priority). Pressing Space was not obvious in Haul and in the first crocodile level. In Opening of the Mouth there was no clear clue, apart from Hint, that the adze is the tool to click; the table of implements only says they are all there. In Apep the dodge is not taught clearly. For Apep this is the author's reading: the trace cannot separate it from execution.
  - **Planned, not built.** A description on the new lotus-stand ink imprint: clicking it tells the player to place an offering stand that looks like it in front of Ra. A longer Apep tutorial that teaches dodging as well as pressing the middle wave down. Snake loops in the captions that show which size of wave is coming. A clearer cue for the adze.
- **Trace.** Run `faec2d6d-b8ba-48a3-a4ba-f3981d1c633e`, 1,584 events, closed normally. Procession and Dangers each recorded a finish, followed by entry into Survival (lines 793, 1580 and 1582).
- **Observations.** The player opened figure descriptions before the first puzzle action in Procession and Dangers. Four Hint presses delivered four Standards sorting hints before the solve (lines 509–545).
- **Manually added observer note.** The external player tried E39 (Apep) 17 times without winning. The author took over because the fight was too hard, lost once, and won the final attempt. Keep all attempts in the timeline. Trace attempt IDs `61` and `62` are the author’s (lines 1549–1579). The trace records thrust inputs. It does not show how many waves the external player successfully pressed before losing progress.
- **Interpretation and remaining questions.** P01 inspected figures and still used the Standards hints. The trace shows when hints were used. It leaves these open:
  - **Offerings.** The table took 237.6 seconds, with 26 drops, 25 parks and 25 placements (lines 172–429). The table was complete at line 430, and the attempt was logged as a quit at line 431. The goose step then took two attempts. The first quit after 21.4 seconds with two floor drops and one shelf park (lines 434–452), and the second placed the goose in 10.3 seconds (lines 708–717). The trace does not show what P01 understood in between.
  - **Standards.** Four hints came before the win (lines 509–545). It is unknown whether P01 needed them.
  - **Dangers fights.** E32 took 11 failures before the win, E35 took 6, and E39 took 17 without a win. The trace does not show whether the obstacle was understanding the cue or executing the move. The author made E39 easier without waiting for that answer, so the next playtest checks the result and not the cause.
- **Change and verification.** Hold the second press of a same-arrow double tap to sprint through the scroll. For Apep (E39), the author lowered the final wave speed in the easier fight and the hit area grew by 2 plate px across. The E40 snake's head was made obvious (done 2026-12-04); the Offerings placement marks and breads were left as they are (accepted minor defect). The [Tech Lead to QA handoff](../agent-team/handoffs/2026-11-29-tech-to-qa-playtest.md) lists the tests. `script_regressions` (sprint input and the target edge), `walk_regressions` and the Dangers autotest passed on 2026-11-29. Neither change has been played by a person yet. The second external playtest, without coaching, is pending.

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

## December 5, 2026 · Web playtest of alpha 1.0

- **Test question.** Can a player who has not seen the game play it from the Prologue to the Survival ending without coaching? This was the uncoached external playtest the Beta check needs.
- **Participant and consent.** External player with code `robin`. The author asked for consent verbally and the player agreed. The player confirmed it by clicking "record playtrace" in the game and emailed the trace files to the author.
- **Prior exposure.** Not recorded.
- **Build and configuration.** The alpha 1.0 web build from itch.io, at commit `592746abf4138607cb10d825ca151620d95ec9f9` of the course repository (it is not in this checkout), clean tree, Godot 4.7.2, no development arguments. Trace format 1. The player used their own browser on their own computer, which also meets the Beta check that the export runs on a second machine.
- **Procedure.** The player played the whole game in one silent session, with three spoken hints at Survival 59 as noted below. The page was reloaded between levels, so the session is recorded as three trace files. Each one resumes from saved progress and ends with Download trace:
  - `c5c0bf6e42d715724e9bd6a2`, started 16:34:05 UTC, 37.0 min: Prologue and Procession (Procession restarted once, line 818).
  - `d02901109ef3c4f0096a16d7`, started 17:11:17 UTC, 40.8 min: Dangers.
  - `dc4734b4c0ecc65c10b23937`, started 17:52:13 UTC, 19.5 min: Survival, to its ending.
- **What the player said, and the author's notes.** These are on the tracker page [silent playtest of alpha 1.0](https://app.notion.com/p/42d67ab14ecf80c9a7e7c273edc112ea), together with the trace files, the game-agent report and what the traces show click by click.
- **Restart.** The palm frond on the Procession offering table fell off the screen, and the player restarted the level. This is in the author's notes; the trace shows only the restart click.
- **Findings turned into tasks.** In Totenbuch Tasks:
  - Procession: the palm frond can leave the screen.
  - Survival 59: clicks meant for the water lines land on the caption and the tree.
  - Survival: the Hint ladders are empty.
  - Prologue: a click skips the sprint tutorial.
- **Trace analysis.** The [game-agent report](telemetry/2026-12-05-robin-alpha-1.0-game-agent-report.md) and the [scripted summary](telemetry/2026-12-05-robin-alpha-1.0-summary.txt) read the three files as one session.
- **Outcomes recorded 2026-12-06.** The palm frond is recovered by `offering_table.gd` and the Prologue sprint tutorial no longer ends on a click (both in the tracker, 2026-12-05). Survival's Hint ladders are written (`87a15d8`); the Hint button greys out in minigames with no hints. The Eater of the Ass instruction line now reads "Spear the snake when its head is fully raised and don't strike the donkey" (`7c03e8a`). The Apep stab-count and nudge tasks were closed. The [game-agent run](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md) cost USD 0.640 in 230 s.
- **Survival 59 follow-up.** The six water lines now blink while unsolved. Clicking the tree plays their order, and clicking a water line opens a close view for entering the sequence. Clicks off the lines are ignored in that view, and a wrong line returns the player to walking (`3dce6c4`, `2a09ca3`).
- **Helper moment.** The author's notes record three spoken hints at Survival 59, given as if the Hint button had been pressed because that puzzle had no hint phases. The session is otherwise uncoached.
