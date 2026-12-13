# Totenbuch Playtest Log

**Status:** G4 Update, 2026-12-12. Four sessions with external players: P01 (Nov 29), P01.5 (Nov 30), P02 (Robin, Dec 5) and P03 (Dec 11). All four are different people: P01.5 was not P01, P02 had never played before Dec 5, and P03 was new. So four distinct external players appear across G2 to G4. The [revised encounter](#revised-encounter-survival-59) is Survival 59. The [release playtest](#december-11-2026--release-playtest-of-gold) is P03's run of Gold, with its [triage](#release-triage).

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
  - **Planned on Nov 30, built before Gold.** The stela's new pattern now has its own description: "a stand, with the sun disc and a lotus bending over it. This is an offering stand for a god." The pattern is drawn in plain ink, no longer faint. Apep now teaches dodging: it warns of a big wave, says to hop back with [→], and explains a bite from one (`lesson_large`, `lesson_bite`, `dodged` in `godot/assets/dangers/puzzles.json`). E39's three caption loops flash with the wave that is coming ([handoff](../agent-team/handoffs/2026-12-01-tech-to-qa-e39.md)). The adze instruction names it: "Line up the tip of the adze, the hooked tool, and click to carve."
- **Trace.** Run `faec2d6d-b8ba-48a3-a4ba-f3981d1c633e`, 1,584 events, closed normally. Procession and Dangers each recorded a finish, followed by entry into Survival (lines 793, 1580 and 1582).
- **Observations.** The player opened figure descriptions before the first puzzle action in Procession and Dangers. Four Hint presses delivered four Standards sorting hints before the solve (lines 509–545).
- **Manually added observer note.** The external player tried E39 (Apep) 17 times without winning. The author took over because the fight was too hard, lost once, and won the final attempt. Keep all attempts in the timeline. Trace attempt IDs `61` and `62` are the author’s (lines 1549–1579). The trace records thrust inputs. It does not show how many waves the external player successfully pressed before losing progress.
- **Interpretation and remaining questions.** P01 inspected figures and still used the Standards hints. The trace shows when hints were used. It leaves these open:
  - **Offerings.** The table took 237.6 seconds, with 26 drops, 25 parks and 25 placements (lines 172–429). The table was complete at line 430, and the attempt was logged as a quit at line 431. The goose step then took two attempts. The first quit after 21.4 seconds with two floor drops and one shelf park (lines 434–452), and the second placed the goose in 10.3 seconds (lines 708–717). The trace does not show what P01 understood in between.
  - **Standards.** Four hints came before the win (lines 509–545). It is unknown whether P01 needed them.
  - **Dangers fights.** E32 took 11 failures before the win, E35 took 6, and E39 took 17 without a win. The trace does not show whether the obstacle was understanding the cue or executing the move. The author made E39 easier without waiting for that answer, so the next playtest checks the result and not the cause.
- **Change and verification.** Hold the second press of a same-arrow double tap to sprint through the scroll. For Apep (E39), the author lowered the final wave speed in the easier fight and the hit area grew by 2 plate px across. The E40 snake's head was made obvious (done 2026-12-04); the Offerings placement marks and breads were left as they are (accepted minor defect). The [Tech Lead to QA handoff](../agent-team/handoffs/2026-11-29-tech-to-qa-playtest.md) lists the tests. `script_regressions` (sprint input and the target edge), `walk_regressions` and the Dangers autotest passed on 2026-11-29. Later players: on Dec 5, P02 won the easier Apep on the fifth attempt (7.5 s win). On Dec 11, P03 won it on the eighth, after 7 losses, and said the instructions were unclear (see the [triage](#release-triage)).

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

## November 30, 2026 · Web playtest of the G2/G3 prototype

- **Participant and consent.** External player P01.5, not P01, who agreed to the recording.
- **Build.** The web review build at `5d3de5a` (tag `g2-g3-prototype`), clean tree, trace format 1. Run `79d1039cea86c6de3303caeb`, 2,757 s, ended by Download trace.
- **Procedure.** Procession to its finish, then a short visit to Dangers. The author gave small amounts of coaching; what and when is not recorded. The player was away for 1,097 s during Water (lines 518–520), so that gap is not game time.
- **What the trace shows.** Procession finished (line 791). 15 attempts: Standards, Bulls and Offerings each took 4 attempts (3 quits, then a win); the longest Offerings attempt was 254 s. 14 Hint presses, all after line 610: goose 1, Bulls 3, Opening of the Mouth 4, Offering stand 6. 10 descriptions were opened before the first puzzle action.
- **Author's notes.** Recorded on the tracker page [Second playtest completed](https://app.notion.com/p/42867ab14ecf8158a8ffefb0c207402d). Among them: pressing Space to start hauling is not obvious; the goose bearer's empty arms are missed (both players so far); remaining tasks are hard to find (the lotus and the adze); clicking Ra should say which items are missing. The Ra note is an accepted Gold defect.

## December 5, 2026 · Web playtest of alpha 1.0

- **Test question.** Can a player who has not seen the game play it from the Prologue to the Survival ending without coaching? This was the uncoached external playtest the Beta check needs.
- **Participant and consent.** External player with code `robin`. The author asked for consent verbally and the player agreed. The player confirmed it by clicking "record playtrace" in the game and emailed the trace files to the author.
- **Prior exposure.** None: P02 had not played the game before.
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

## Revised encounter: Survival 59

| Step | Evidence |
|---|---|
| Finding (Dec 5, P02, alpha 1.0 `592746a`) | P02's clicks meant for the six water lines landed on the caption and the tree. The author gave three spoken hints, as if Hint had been pressed, because the puzzle had no hint phases. |
| Change (Dec 6, `3dce6c4`, `2a09ca3`) | The water lines blink while unsolved. Clicking the tree plays their order, and clicking a water line opens a close view for entering the sequence. Clicks off the lines are ignored in that view, and a wrong line returns the player to walking. |
| Test (Dec 11, P03, Gold `122b095`) | P03 clicked the tree twice to hear the order. Every click inside the close view landed on a water line, with none on the caption or tree. Solved on the fifth attempt (4 wrong lines, each 1–3 s) with no Hint press and no help, about 50 s after first opening it (trace lines 3486–3557). |

The change fixed the misdirected clicks. P03 still needed four tries to get the order right, so the order may be hard to hold in memory. One player cannot show whether that is a defect.

## December 11, 2026 · Release playtest of Gold

- **Test question.** Can a new player run the Gold build from its deployed link and play from the Prologue to the Survival ending without help? Where do they stall?
- **Participant and consent.** External player P03, new to the game and not an earlier participant. Agreed to the recording, and started it with Record session.
- **Build.** Gold, the itch.io web build at [anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game), commit `122b095` (tag `gold-1.0`), clean tree, Godot 4.7.2, no development arguments, no debug use. Trace format 2.
- **Procedure.** One uncoached session from 22:17 local (03:17:23 UTC Dec 12), 98.5 minutes, with a 43-minute break at the Survival intro, so about 55 minutes of play. The browser's save already held all four levels restored, so P03 started each level with Play again. The author took notes. Run `2b2b24c3d74f51279c285a39` (3,840 rows, SHA-256 `daeac53139ae7251fefb780c896ebe275a001abdc23e12b6386a1c31b08ec9ea`).
- **What the player did (trace).** Finished all four levels: Prologue (line 438), Procession (1655), Dangers (3140) and Survival with its water ending (3833–3837). 74 attempts. The hardest were Dangers e37, the Merety snakes (10 losses, then a win), e39, Apep (7 losses, then a win), and the Procession Offerings (4 attempts, the longest 217.6 s). Hint presses: Prologue 11 (5 answered), Procession 21, Dangers 0, Survival 6. 8 descriptions were opened before the first Prologue action and 14 before the first Procession action.
- **Author's notes.** Verbatim on the tracker page [Gold playtest completed](https://app.notion.com/p/43567ab14ecf81e8bb2afc4d2400d646). Each note is a row in the triage below.

### Release triage

Severity follows the playtest-agent scale: *stuck* (cannot go on), *confused* (does not know what to do), *friction* (knows but it is slow or awkward), *note* (no effect on progress). A release playtest is judged by what each problem did to the player, so it uses this scale; QA's blocker-to-cosmetic scale is for defects found in builds. No problem stopped P03 finishing a level. Gold was fixed at the build P03 played, so every problem is accepted for Gold and stays open in the tracker. "Verified" means the problem was checked on Gold `122b095`. Owners are the roles in the [Configuration Document](configuration.md#2-role-coverage-map): Narrative and Audio, Design Lead and Producer are the student; Tech Lead is the agent the student directs.

| # | Problem (source) | Severity | Reproduction on `122b095` | Owner | Verification result |
|---|---|---|---|---|---|
| 1 | Hint answers nothing in the Prologue's second stage, 151c (notes; trace) | confused | Prologue 151c: press Hint before or during the signs puzzle | Narrative and Audio | Reproduced: 6 presses with no answer (lines 95–164). `prologue.signs` has an empty hint ladder (`"hints": {"phases": {}}`) in `godot/assets/prologue/puzzles.json` |
| 2 | Unclear which hand the vase is dragged to (notes) | friction | Prologue jar step: drag the jar toward the figure | Design Lead | Observed by the author only; P03 won the jar step in 15.0 s (line 277) |
| 3 | Find lines answer Hint before a minigame is entered; the step hints appear only inside it (notes; trace) | confused | Procession: stand by the Standards without starting and press Hint, then start Standards and press Hint | Tech Lead | Reproduced: 3 Find answers, then 3 `sort` hints (lines 559–583); the same in Bulls (lines 998–1030) |
| 4 | P03 clicked the lector priest repeatedly for his squeaky sound and liked it (notes) | note | Procession: click the lector priest repeatedly | none | No action |
| 5 | Bull puzzle text does not change when part of it is done (notes) | confused | Procession Bulls: finish one step and look at the line shown | Narrative and Audio | Observed by the author; 5 attempts and 8 Hint answers in Bulls (lines 846–1034) |
| 6 | Offering table: a round bread would not move out, because the small breads count as one kind (notes) | friction | Procession Offerings: place a lower round bread, then try to drag it to another slot | Tech Lead | Observed by the author; the longest Offerings attempt was 217.6 s (line 1450) |
| 7 | The goose bearer's crying plays outside the table minigame (notes) | friction | Procession: take the goose from the bearer, leave the table game, and listen anywhere in the level | Tech Lead | Confirmed in code: while his arms are empty, `godot/scripts/procession/goose_bearer.gd` plays `procession.goose.cry` every 4–7 s (`CRY_EVERY`), wherever the player is |
| 8 | Signs that flashed before a Dangers fight stop flashing once it begins (notes) | note | Dangers: enter any fight whose signs were flashing | Design Lead | Observed by the author (the note is marked "(?)") |
| 9 | Merety snakes: P03 did not see that the signs above tell what is coming (notes; trace) | confused | Dangers e37: begin and lose without looking at the signs | Design Lead | Reproduced: 10 losses before the win (lines 2349–2613) |
| 10 | Apep: P03 did not know to strike the red at the wave's peak; the red should move with the wave (notes; trace) | confused | Dangers e39: begin and watch where the red sits as the waves pass | Design Lead | Reproduced: 7 losses before the win (lines 2727–2992) |
| 11 | Survival descriptions leave things to be desired (notes) | note | Survival: click the figures and captions | Narrative and Audio | Observed by the author |
| 12 | After every Survival minigame is won, Hint repeats only the general walking line while the last sail is still to find (trace) | confused | Survival: win every minigame, leave one sail unplaced, press Hint | Narrative and Audio | Reproduced: 6 presses, all `survival.explore` (lines 3784–3807) |

The [accepted defects](plan.md#gold-status) list these with the earlier ones.

### Game-agent on the release playtest

The game-agent (v3, `claude-sonnet-5-5`) analysed P03's trace with the playtest-log entry above. It cost USD 0.975 under the USD 1.00 cap, took 261 s, and passed validation. The subagent could not write the file itself, so the dispatching session saved the report it returned. [Report](telemetry/2026-12-12-p03-gold-1.0-game-agent-report.md) · [scripted baseline](telemetry/2026-12-12-p03-gold-1.0-summary.txt)

The baseline lists the same 74 attempts, outcomes, durations and Hint counts. The agent added what the script cannot judge:

- **e37 cause.** It ranked "the sign cue was never read" above timing. P03 opened no hint and no snake description before or during the 10 losses, and the winning attempt looks like the failures. It also proposed a check: log which sign flashed and whether Hint is enabled in fights.
- **Apep.** The first attempt had 32 thrusts and later ones 3 to 9, which reads as mashing that turned into timing. It also noted that the e39 hint never says when to strike.
- **Offerings.** It read the goose as treated as an obstacle (moved aside three times) and found 29 topples. The help P03 used was the lector priest, clicked 28 times.
- **Standards.** P03's first standards "drags" were clicks released in place, against an instruction to drag. P03 won once they opened the Journal before each placement.
- **Bulls.** The calf's sideways drag was not carried over from the Prologue flip, which P03 did in 0.7 s.

The agent's top follow-up (e37 and e39 guidance against execution) and its questions for the next player are in the report. The author reviews them; no game change has been made from them. A forced-timeout run on the same trace (`--timeout 5`) published the baseline labelled BASELINE ONLY, as designed. [Fallback report](telemetry/2026-12-12-p03-gold-1.0-forced-timeout-game-agent-report.md)
