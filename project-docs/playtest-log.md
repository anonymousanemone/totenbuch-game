# Totenbuch Playtest Log

**Status:** G5 update, 2026-12-18. Five external playtests and one developer run of Totenbuch. All participants gave verbal consent for recording. The external playtests and developer run span eight trace files because P02's session was recorded in three parts. It also records three classmates' Gold builds that I played from their deployed links (below).

## What the game-agent added on P04

The game-agent read P04's trace twice, once with no notes and once with three behaviour notes. Both runs ranked the same Apep hint-routing gap first, with trace lines for every claim. Details are in the two tables under the December 17 session below.

**What it brought that was not in the author's notes.** It proposed 13 issues or fixes beyond the author's notes and follow-ups. Of those:

- **Three new Notion tasks.** [Procession goose hint: add rungs](https://app.notion.com/p/43a67ab14ecf81af850bccd8d3347f64) (To do), from the goose hint that gave the same line six times (lines 936–1067). [Prologue beards hint: name the lion bier earlier](https://app.notion.com/p/43a67ab14ecf816ab773e14d8e0e8b43) (Backlog), because the bier is named only in the fourth hint (line 369). [Survival Hint: probing a puzzle's Find line logs a delivery](https://app.notion.com/p/43a67ab14ecf81819ce6fa60891bfbcd) (To do), an unforeseen error: one Hint press logged five deliveries (lines 3599–3605). P04's trace has 43 requests and 50 deliveries.
- **One Survival doc note.** The trace logs the space bar as clicks on the 45 sign, so it is not patched.
- **Four findings kept as design insights.** The e38 line may read as flavour, not a choice (lines 2345–2349, 2828). The "hands full" refusal clashes with later carrying (lines 408, 890, 1087–1095), tabled. The sail hints do not say where the sails are (lines 4242–4452). The offering support order and the shelf instructions may be unclear (lines 543–787).
- **The rest.** One was already fixed (the endless Apep attempt), three were set aside as unnecessary, intended or irrelevant, and one speculative claim was dropped.

Some of the P04 findings came from P04 playing hastily and will not be fixed.

**Efficacy.** With no notes, the agent still found most of the issues the author flagged that a trace can show: 6 of 7.

| Author's flagged issue (trace-visible) | No-notes run |
|---|---|
| Hint does not mention the breath bearer at Apep | Found: the Hint never reached the breath phase (lines 2415–2424, 2764–2798) |
| P04 kept retrying after the in-fight breath clue | Found: eight more losses, no click on e38 or a sign (lines 2480, 2499–2761) |
| Six identical Hint answers before the goose | Found (lines 936–1067, goose placed 1074) |
| Endless attempt exited with the ankh | Found (lines 2837–3133) |
| Took the breath sign and won the next fight | Found (lines 3135, 3147–3164) |
| Frequent hint user | Found: 43 requests (lines 38–4399) |
| About 110 seconds near the first swap | Missed (lines 55–98); the with-notes run found it unprompted |

The other 11 of the 18 items the author flagged are not things a trace records: visual, audio, masking and text-wording bugs, the Esc interruption, and two verbal remarks (the walk-left confusion at the end and the carrying question).

**Non-visual issues.** With no notes, the agent still found a good number of the author's non-visual issues: 4 of 9. The count leaves out the visual bugs (darker figures, lector heads, masks, the Spell 50 screenshot), the player's remarks (the walk-left confusion, the carrying question) and context (frequent hint use, the breath-sign win).

| Author's non-visual issue | No-notes run |
|---|---|
| Hint does not mention the breath bearer at Apep | Found: the Hint never reached the breath phase (lines 2415–2424, 2764–2798) |
| "Take a breath" line should come on exiting the fight; P04 kept retrying after the in-fight clue | Found: eight more losses and no click on e38 or a sign (lines 2480, 2499–2761) |
| Six identical Hint answers before the goose | Found (lines 936–1067, goose placed at 1074) |
| Endless attempt exited with the ankh | Found (lines 2837–3133) |
| About 110 seconds near the first swap | Missed (lines 55–98); the with-notes run found it without being told |
| Prologue 151a: message when running left | Not reported |
| Goose bearer cries too often | Not reported; a trace has no audio event |
| Small table description too long | Not reported |
| Esc interruption | Not reported |

The with-notes run, given only three behaviour notes, also tied the carrying question to the "hands full" refusals (lines 408, 890).

**Limits.** It cannot see art, audio or masks, and its causes are interpretations. This is one player, and the author wrote the notes and judged the proposals. The validator flagged only false matches, but the reports contain small miscounts (the no-notes report says 13 Hint presses at Apep; the trace has 9).

| Session | Build | Play covered by the trace | Notion record |
|---|---|---|---|
| P01 · Nov 29 | Desktop debug `96d6883`, dirty tree | Procession and Dangers. The author took over for the last two Apep attempts. | [Playtest completed](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a) |
| P01.5 · Nov 30 | Web review `5d3de5a` | Procession. Dangers opened before the player returned to the menu. | [Second playtest completed](https://app.notion.com/p/42867ab14ecf8158a8ffefb0c207402d) |
| P02 · Dec 5 | Alpha 1.0 web `592746a` | Prologue, Procession, Dangers and Survival to its ending. | [silent playtest of alpha 1.0](https://app.notion.com/p/42d67ab14ecf80c9a7e7c273edc112ea) |
| P02.5 · Dec 7 | Gold web build commit `122b095` | The author's own end-to-end run. | — |
| P03 · Dec 11 | Gold web build commit `122b095` | Prologue, Procession, Dangers and Survival to its ending. | [Gold playtest completed](https://app.notion.com/p/43567ab14ecf81e8bb2afc4d2400d646) |
| P04 · Dec 17 | Post-Gold web patch `96716e3` | Prologue, Procession, Dangers and Survival to its ending. | [Playtest P04](https://app.notion.com/p/43a67ab14ecf80d79adad2e8fa539f26) |

The linked JSONL files are stored in the local checkout. The saved reports and scripted summaries are tracked in the repository.

## November 29, 2026 · Desktop playtest

- **Test question.** The GDD asks whether a player who inspects figures before acting can solve puzzles without hints. The trace can show the order of recorded actions and Hint use.
- **Participant and consent.** External player P01 gave verbal consent before recording began.
- **Prior exposure.** P01 took part in earlier playtests about two weeks before, around the midterm, and never played through fully. P01 knew that the game asks the player to read and solve puzzles. P01 had not played most of the individual puzzles, especially Procession's, and had played two Dangers levels, the two crocodile levels.
- **Build and configuration.** Godot 4.7.2 desktop debug, commit `96d688390d0acb19c1a85974f182e63a43cb7fcf` plus uncommitted changes. Trace format 1, all levels selectable, and a save carried over from the author's testing. The trace records no debug shortcuts.
- **Procedure.** P01 played the desktop build with trace logging enabled. The author took over during E39 for the final two attempts. The author's notes of P01's comments and of the session are quoted word for word in the tracker entry [Playtest completed](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a).
- **What P01 said.** P01 suggested a sprint function, especially for Procession, where travelling took long toward the end.
- **Coaching (author's account).** The author gave brief help in Standards, the stand, sun disc and lotus puzzle, the goose step, Haul and the offerings table. In Dangers the author explained where and when to spear the Eater of the Ass (E40) and said that the snakes attack in the order they appear on screen. The author reports that P01 then worked out the crocodile Heka clue and the two-snakes clue.
- **Observations from the author (not in the trace).** In Offerings, P01 did not see the faint mark showing where each bread piece goes. P01 knew which piece to look for but not where to put it, struggled for a while, and had to press a few times. The four round breads share one shape and are hard to tell apart, which caused some confusion. In the Eater of the Ass fight, the ass's head was not obvious. P01 needed to be told which end it is and when to spear it. Apep (E39) took many tries. The author judges it needs to be easier, by slowing it down, widening the hit area, or both.
- **Author's reading, 2026-11-30 (not in the trace).** The author's own interpretation, added after the session.
  - **Looking before acting.** P01 read descriptions before acting and solved several puzzles without help. The author's notes also say P01 spotted the two snakes unaided. The author reads the stalls as possible gaps in the instructions. The design aim is that every puzzle can be solved without pressing Hint.
  - **Standards.** P01 found the clue and pressed Hint four times. The author read this as difficulty holding the order in memory.
  - **Offerings.** With several cues on screen at once (where a piece goes, what comes next), P01 was sometimes distracted.
  - **Pace.** Moving back and forth along the scroll was slow, most of all at the end while gathering the objects. P01 asked for the sprint.
  - **Instruction gaps found.** In Procession P01 noticed that the stela had changed and now showed the lotus-stand pattern, but did not realise a stand had to be placed; the author had to point out that P01 had seen it before. The goose was forgotten and hard to understand (lower priority). Pressing Space was not obvious in Haul and in the first crocodile level. In Opening of the Mouth there was no clear clue, apart from Hint, that the adze is the tool to click; the table of implements only says they are all there. In Apep the dodge is not taught clearly. For Apep this is the author's reading: the trace cannot separate it from execution.
  - **Changes built before Gold.** The stela's new pattern gained a description of the stand, disc and lotus. Apep gained large-wave and dodge feedback, and the three caption loops flash with the coming wave ([handoff](../agent-team/handoffs/2026-12-01-tech-to-qa-e39.md)). The carving instruction describes the adze as the hooked tool.
- **Trace.** Run `faec2d6d-b8ba-48a3-a4ba-f3981d1c633e` began at 02:54:16 UTC on Nov 30 and closed after 46.7 minutes and 1,584 events. There were 62 attempts, including the author's two. Procession and Dangers each recorded a finish (lines 793 and 1580). Survival opened on progression, followed by window close without a puzzle attempt (lines 1582–1584).
- **Observations.** The player opened figure descriptions before the first puzzle action in Procession and Dangers. Four Hint presses delivered four Standards sorting hints before the solve (lines 509–545).
- **Apep takeover.** P01 tried E39 17 times without winning. The author then lost once and won once, in attempts `61` and `62` (lines 1549–1579).
- **Interpretation and remaining questions.** P01 inspected figures and still used the Standards hints. The trace shows when hints were used. It leaves these open:
  - **Offerings.** The table took 237.6 seconds, with 26 drops, 25 parks and 25 placements (lines 172–429). The table was complete at line 430, and the attempt was logged as a quit at line 431. The goose step then took two attempts. The first quit after 21.4 seconds with two floor drops and one shelf park (lines 434–452), and the second placed the goose in 10.3 seconds (lines 708–717). The trace does not show what P01 understood in between.
  - **Standards.** Four hints came before the win (lines 509–545). It is unknown whether P01 needed them.
  - **Dangers fights.** E32 took 11 failures before the win, E35 took 6, and E39 took 17 without a win. The trace does not show whether the obstacle was understanding the cue or executing the move. The author made E39 easier without waiting for that answer, so the next playtest checks the result and not the cause.
- **Change and verification.** Hold the second press of a same-arrow double tap to sprint through the scroll. For Apep (E39), the author lowered the final wave speed in the easier fight and the hit area grew by 2 plate px across. The E40 snake's head was made obvious (done 2026-12-04); the Offerings placement marks and breads were left as they are (accepted minor defect). The [Tech Lead to QA handoff](../agent-team/handoffs/2026-11-29-tech-to-qa-playtest.md) lists the tests. `script_regressions` (sprint input and the target edge), `walk_regressions` and the Dangers autotest passed on 2026-11-29. Later players: on Dec 5, P02 won the easier Apep on the fifth attempt (7.5 s win). On Dec 11, P03 won it on the eighth, after 7 losses, and said the instructions were unclear (see the [triage](#release-triage)).

The [tracker entry](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a) records the takeover. The [raw trace](telemetry/playtraces/p01-totenbuch-trace-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl) lives in the local checkout and is Git-ignored.

### Deterministic baseline

The [saved baseline](telemetry/2026-11-29-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e-summary.txt) reports attempt outcomes, durations, visit outcomes, descriptions and hints with trace line numbers. Lines 66 and 78 give the external player and author E39 counts. Lines 84–89 give the Standards Hint counts and deliveries.

The source JSONL has SHA-256 `87de2fd8c94fad8981547260c6e35c3d1149b9c1aabdf57329a372a0d0ef7750`. From the repository root, run this to reproduce the saved output.

```bash
cd project-docs/telemetry/playtraces
python3 ../../../tools/trace_summary.py \
  p01-totenbuch-trace-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl \
  --author-attempt faec2d6d-b8ba-48a3-a4ba-f3981d1c633e:61 \
  --author-attempt faec2d6d-b8ba-48a3-a4ba-f3981d1c633e:62
```

### Related agent evaluation

The `game-agent` (Claude Sonnet 5.5) analyzed the recorded session after play. The evaluation links the exact prompt and report, documents the budget and cost, and checks the agent's claims against the baseline and trace. [G2/G3 live agent evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md)

## November 30, 2026 · Web playtest of the G2/G3 prototype

- **Review question.** Where does a second player need help finding the next Procession rite or working out what to do once it opens?
- **Participant and consent.** External player P01.5 gave verbal consent to record.
- **Build and configuration.** Web review build `5d3de5ab380d0af443fefa8768d168fdc5fa0ea9`, clean tree, Godot 4.7.2, trace format 1, no development arguments or restored levels. Run `79d1039cea86c6de3303caeb` started at 14:38:54 UTC and ended by Download trace after 46.0 minutes and 798 events. [Trace](telemetry/playtraces/p01.5-totenbuch-trace-79d1039cea86c6de3303caeb.jsonl)
- **Procedure.** P01.5 played Procession with brief coaching. The player was away for 1,097 s during Water (lines 518–520). After finishing Procession they opened Dangers and returned to the menu before any attempt (lines 791–798).
- **What the trace shows.** Procession finished (line 791). 15 attempts: Standards, Bulls and Offerings each took 4 attempts (3 quits, then a win); the longest Offerings attempt was 254 s. 14 Hint presses, all after line 610: goose 1, Bulls 3, Opening of the Mouth 4, Offering stand 6. 10 descriptions were opened before the first puzzle action.
- **Author's notes.** Recorded on the tracker page [Second playtest completed](https://app.notion.com/p/42867ab14ecf8158a8ffefb0c207402d). Among them: pressing Space to start hauling is not obvious; the goose bearer's empty arms are missed (both players so far); remaining tasks are hard to find (the lotus and the adze); clicking Ra should say which items are missing. The Ra note is an accepted Gold defect.
- **Changes and later evidence.** The carving instruction gained the hooked-tool description, and Gold plays a cry when the bearer's arms are empty. P03 and P04 still spent time on the goose step. P04's run records six deliveries of the same goose hint before the first goose click.

## December 5, 2026 · Web playtest of alpha 1.0

- **Test question.** Can a player who has not seen the game reach the Survival ending in an uncoached session?
- **Participant and consent.** External player P02 gave verbal consent to record. The trace filenames use the code `robin`.
- **Prior exposure.** None: P02 had not played the game before.
- **Build and configuration.** The alpha 1.0 web build from itch.io at `592746abf4138607cb10d825ca151620d95ec9f9`, clean tree, Godot 4.7.2, no development arguments, trace format 1. P02 played in their own browser on their own computer.
- **Procedure.** P02 finished the game uncoached. At Survival 59, a bug caused Hint to return the generic exploration line. The author supplied the puzzle hint aloud on each of P02's three presses, substituting for the intended in-game hint (part 3, lines 632–633, 660–661 and 663–664). Reloads split the run into three recordings, each ending with Download trace. Their combined 97.4 minutes include 120 attempts.
  - [Part 1](telemetry/playtraces/p02-totenbuch-trace-c5c0bf6e42d715724e9bd6a2.jsonl) began at 16:34:05 UTC and lasted 37.0 min. Started without restored levels and finished Prologue (line 194) and Procession (1393). P02 restarted Procession at line 818.
  - [Part 2](telemetry/playtraces/p02-totenbuch-trace-d02901109ef3c4f0096a16d7.jsonl) began at 17:11:17 UTC and lasted 40.8 min. Resumed with Prologue and Procession restored, then finished Dangers (line 1709).
  - [Part 3](telemetry/playtraces/p02-totenbuch-trace-dc4734b4c0ecc65c10b23937.jsonl) began at 17:52:13 UTC and lasted 19.5 min. Resumed with the first three levels restored and finished Survival (lines 844–846).
- **What the trace shows.** At the offerings table, P02 rebuilt it after the restart and repeatedly asked the lector priest for the next placement. In Dangers, the Merety snakes took 32 attempts and Apep took five, including a 321 s endless attempt. The final Apep attempt won in 7.5 s. All three in-game Hint presses were in Survival and returned the general exploration line.
- **What the player said, and the author's notes.** These are on the tracker page [silent playtest of alpha 1.0](https://app.notion.com/p/42d67ab14ecf80c9a7e7c273edc112ea), together with the trace files, the game-agent report and what the traces show click by click.
- **Restart.** The palm frond on the Procession offering table fell off the screen, and the player restarted the level. This is in the author's notes; the trace shows only the restart click.
- **Findings turned into tasks.** In Totenbuch Tasks:
  - Procession: the palm frond can leave the screen.
  - Survival 59: clicks meant for the water lines land on the caption and the tree.
  - Survival: the Hint ladders are empty.
  - Prologue: a click skips the sprint tutorial.
- **Trace analysis.** The [game-agent report](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md) and the [scripted summary](telemetry/2026-12-05-robin-alpha-1.0-cli-summary.txt) read the three files as one session.
- **Outcomes recorded 2026-12-06.** The palm frond is recovered by `offering_table.gd` and the Prologue sprint tutorial no longer ends on a click (both in the tracker, 2026-12-05). Survival's Hint ladders are written (`87a15d8`); the Hint button greys out in minigames with no hints. The Eater of the Ass instruction line now reads "Spear the snake when its head is fully raised and don't strike the donkey" (`7c03e8a`). The Apep stab-count and nudge tasks were closed. The [game-agent run](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md) cost USD 0.640 in 230 s.
- **Survival 59 follow-up.** The six water lines now blink while unsolved. Clicking the tree plays their order, and clicking a water line opens a close view for entering the sequence. Clicks off the lines are ignored in that view, and a wrong line returns the player to walking (`3dce6c4`, `2a09ca3`).

## Revised encounter: Survival 59

| Step | Evidence |
|---|---|
| Finding (Dec 5, P02, alpha 1.0 `592746a`) | P02's clicks meant for the six water lines landed on the caption and the tree. Each of three Hint presses returned generic exploration text. The author gave the intended puzzle hint aloud in response to each press. |
| Change (Dec 6, `3dce6c4`, `2a09ca3`) | The water lines blink while unsolved. Clicking the tree plays their order, and clicking a water line opens a close view for entering the sequence. Clicks off the lines are ignored in that view, and a wrong line returns the player to walking. |
| Test (Dec 11, P03, Gold `122b095`) | P03 clicked the tree twice to hear the order. Every click inside the close view landed on a water line, with none on the caption or tree. Solved on the fifth attempt (4 wrong lines, each 1–3 s) with no Hint press and no help, about 50 s after first opening it (trace lines 3486–3557). |

P03 still entered four wrong lines before getting the sequence right. The close view kept all five attempts on the water lines.

## December 7, 2026 · Developer web run

- **Participant and consent.** P02.5 is the author playing and recording their own run with consent.
- **Build and configuration.** Commit `122b0954275f2b6d604b3ea650e2259c42adcb2b`, the build commit later used for Gold. Clean tree, Godot 4.7.2, trace format 2, no development arguments or restored levels.
- **What the trace shows.** Run `2b2a88d70a137196ac985389` began at 7:34 p.m. Eastern (00:34:16 UTC on Dec 8) and ended by Download trace after 16.5 minutes and 1,223 events. The author finished Prologue (line 165), Procession (519), Dangers (934) and Survival (1216–1220). There were 34 attempts and one Hint request during the Prologue tutorial. The longest attempt was the successful offerings table at 110.1 s (lines 237–398). Dangers e36 and Survival 53 and 59 each took one retry (lines 769–800, 1075–1102 and 1194–1208). [Trace](telemetry/playtraces/p02.5-totenbuch-trace-2b2a88d70a137196ac985389.jsonl) · [Scripted summary](telemetry/2026-12-18-p02.5-v3-no-notes-summary.txt)
- **Verification.** This run confirms that the author could finish all four levels from a fresh start on `122b095`. The external runs show how players unfamiliar with the build handled its clues.

## December 11, 2026 · Release playtest of Gold

- **Test question.** Can a new player run the Gold build from its deployed link and play from the Prologue to the Survival ending without help? Where do they stall?
- **Participant and consent.** External player P03, new to the game, gave verbal consent and started the recording with Record session.
- **Build and configuration.** Gold itch.io web build at `122b0954275f2b6d604b3ea650e2259c42adcb2b`, archived under `gold-1.0`. Clean tree, Godot 4.7.2, trace format 2, no development arguments or debug use. The header lists all four levels as restored at launch. The recording still contains a complete visit and finish for each level.
- **Procedure.** One uncoached session from 22:17 local (03:17:23 UTC Dec 12), 98.5 minutes, with a 43-minute break at the Survival intro, so about 55 minutes of play. The author took notes. Run `2b2b24c3d74f51279c285a39` (3,840 events, SHA-256 `daeac53139ae7251fefb780c896ebe275a001abdc23e12b6386a1c31b08ec9ea`). [Trace](telemetry/playtraces/p03-totenbuch-trace-2b2b24c3d74f51279c285a39.jsonl)
- **What the player did (trace).** Finished all four levels: Prologue (line 438), Procession (1655), Dangers (3140) and Survival with its water ending (3833–3837). 74 attempts. The hardest were Dangers e37, the Merety snakes (10 losses, then a win), e39, Apep (7 losses, then a win), and the Procession Offerings (4 attempts, the longest 217.6 s). Hint presses: Prologue 11 (5 answered), Procession 21, Dangers 0, Survival 6. 8 descriptions were opened before the first Prologue action and 14 before the first Procession action.
- **Author's notes.** Verbatim on the tracker page [Gold playtest completed](https://app.notion.com/p/43567ab14ecf81e8bb2afc4d2400d646). Each note is a row in the triage below.

### Release triage

Severity reflects the player's experience: *confused* (does not know what to do), *friction* (knows but it is slow or awkward), and *note* (no effect on progress). P03 finished every level. The table records the findings as of Gold `122b095`. See the [post-Gold web patch entry](#december-17-2026--web-patch-playtest) for later evidence.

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

The [accepted defects](plan.md#gold-status) record the Gold disposition. After Gold, `8db04da` widened the jar drop area, changed how a bread is released over a filled slot, limited where the bearer's cry plays, updated the ox descriptions when the plumes are restored, moved Apep's red mark onto the medium wave's crest and added sail search hints after the last minigame. The [QA handoff](../agent-team/handoffs/2026-12-16-tech-to-qa-small-fixes-batch.md) records the regression and autotest results from the fix batch. P04 tested a later build that included these changes.

### Game-agent on the release playtest

The game-agent (v3, `claude-sonnet-5-5`) analysed P03's trace with the playtest-log entry above. It cost USD 0.975 under the USD 1.00 cap, took 261 s, and passed validation. The subagent could not write the file itself, so the dispatching session saved the report it returned. [Report](telemetry/2026-12-12-p03-gold-1.0-game-agent-report.md) · [scripted baseline](telemetry/2026-12-12-p03-gold-1.0-summary.txt)

The baseline lists the same 74 attempts, outcomes, durations and Hint counts. The agent added what the script cannot judge:

- **e37 cause.** It ranked "the sign cue was never read" above timing. P03 opened no hint and no snake description before or during the 10 losses, and the winning attempt looks like the failures.
- **Apep.** The first attempt had 32 thrusts and later ones 3 to 9, which reads as mashing that turned into timing. It also noted that the e39 hint never says when to strike.
- **Offerings.** It read the goose as treated as an obstacle (moved aside three times) and found 29 topples. The help P03 used was the lector priest, clicked 28 times.
- **Standards.** P03's first standards "drags" were clicks released in place, against an instruction to drag. P03 won once they opened the Journal before each placement.
- **Bulls.** The calf's sideways drag was not carried over from the Prologue flip, which P03 did in 0.7 s.

A forced-timeout run on the same trace (`--timeout 5`) published the baseline labelled BASELINE ONLY. [Fallback report](telemetry/2026-12-12-p03-gold-1.0-forced-timeout-game-agent-report.md)

### Fixes found by the game-agent and done to improve the player experience

The game-agent's reports on P02 and P03 raised points that the author's notes for those sessions do not contain. Six of them led to fixes that improve the player's experience or the evidence about it. Each entry gives what the trace shows, the tracker row, the fix and where a later trace shows it working. Trace lines are file lines; `T3` is P02's part 3.

1. **Survival 59: clicks meant for the water lines landed on the caption and the tree.**
   - **Trace.** In P02's [part 3](telemetry/playtraces/p02-totenbuch-trace-dc4734b4c0ecc65c10b23937.jsonl), lines 629–838, 12 clicks hit the water lines, 51 hit `spell59_caption_1071` and 15 hit `spell59_tree`. The [game-agent report](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md) counts 68 and 21 over the whole scene. The notes only say the yellow was hard to see.
   - **Tracker.** [Decide how Survival 59 zooms in so clicks meant for the water lines stop landing on the caption and the tree](https://app.notion.com/p/42d67ab14ecf812cbf0ac9a97bf616a2), done 2026-12-06.
   - **Fix.** [`3dce6c4`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/3dce6c4), [`2a09ca3`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/2a09ca3) and [`aa0291a`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/aa0291a). The tree plays the order of the six lines, and clicking a line opens a close view.
   - **Later trace.** In P03's [trace](telemetry/playtraces/p03-totenbuch-trace-2b2b24c3d74f51279c285a39.jsonl), every click inside the five Survival 59 attempts is on a water line (attempts at lines 3487–3493, 3497–3502, 3512–3520, 3534–3543 and 3547–3557). The fifth attempt clicked all six lines in order (3551–3556) and won. The caption and tree clicks at lines 3505–3531 fall between attempts.

2. **Survival: after every minigame was won, Hint gave only the walking line while a sail was still to find.**
   - **Trace.** P03's six Hint presses at lines 3785, 3789, 3793, 3797, 3801 and 3805 each returned `survival.explore` (3786–3806). This is triage row 12; the finding came from the trace, not the notes.
   - **Tracker.** [Survival: Hint gives the sails' find ladder, not the walking line, when a sail is still to find after every minigame is won](https://app.notion.com/p/43867ab14ecf816caa17cb0dd1052bbd), done 2026-12-16.
   - **Fix.** [`8db04da`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/8db04da), with a new case in `survival_fixes_regressions`.
   - **Later trace.** P04 played build `96716e3`, which includes the fix. Its Survival Hint presses delivered the `survival.sails` ladder in order: step 0 at line 3897, step 1 at 3903 and step 2 at 3918, then step 2 again at 4159, 4187, 4236 and 4400 ([trace](telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl)). The text at step 2 is "Click a sail sign in the text to take its sail."

3. **The P02 trace could not show which feedback line the player saw, whether the Hint button was enabled, or where they clicked.**
   - **Trace.** The game-agent's P02 report lists these as limits of the evidence. P02's trace is format 1. Its scripted summary also printed blank hint lines ("Hint delivered for , phase") for T3 lines 633, 661 and 664.
   - **Tracker.** [Playtrace: record what each action did, why each attempt ended, each line shown, the Hint button's state and click positions](https://app.notion.com/p/42f67ab14ecf81929462c79bbc9e8bc1), done 2026-12-06.
   - **Fix.** [`7c162d9`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/7c162d9) adds trace format 2 (`message`, `hint_button` and `puzzle_result` events, with click positions) and a fix to `tools/trace_summary.py`.
   - **Later trace.** P03's trace is format 2. At lines 320–321 it records the Hint button enabled and then disabled in the Prologue balance game, and it logs the feedback lines the game-agent cites (for example lines 2337 and 2343). Its [scripted summary](telemetry/2026-12-12-p03-gold-1.0-summary.txt) names the puzzle in each hint line, such as "Hint delivered for prologue.swap, phase swap" (trace lines 46, 64 and 81).

4. **Apep: the "maybe life is not the way" clue fired during P02's long fight, but the player missed it.**
   - **Trace.** In P02's [part 2](telemetry/playtraces/p02-totenbuch-trace-d02901109ef3c4f0096a16d7.jsonl), the `dangers.life_clue` assist fired at line 1131, 60 s into the attempt that ran 321 s and ended as an endless quit at line 1450. The notes record that no such line appeared, so the trace corrects them.
   - **Tracker.** [Apep: the "maybe life is not the way" nudge never showed during a long losing fight with the ankh](https://app.notion.com/p/42d67ab14ecf811a9003e10f5a69621d), done 2026-12-05.
   - **Fix.** The clue is said again every 60 s of endless fighting, and on leaving an endless fight once it has been given (the tracker row names `life_mode_regressions` and the Dangers autotest). [`918228f`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/918228f) on Dec 17 added a test case to `life_mode_regressions.gd` and a breath hint ladder.
   - **Later trace.** In P04's [trace](telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl), the endless attempt went live at line 2840. The clue fired 60.0 s later at line 2953, and again at line 3133 when the player left it at line 3132. P04 kept retrying Apep afterwards (lines 2349–3164). The author reads that as player behavior, not a failure to understand the clue, so it is a separate issue from this fix.

5. **Standards: the hint ladder ran out of steps and repeated its last one.**
   - **Trace.** In P03's [trace](telemetry/playtraces/p03-totenbuch-trace-2b2b24c3d74f51279c285a39.jsonl), three Hint presses before the minigame returned the find line (lines 559, 563 and 567). Inside it, step 0 came at line 575, step 1 at line 579, and step 1 again at line 583, because the ladder had two steps.
   - **Tracker.** No tracker row; the change is in the commit.
   - **Fix.** [`52deea4`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/52deea4) rewrote the ladder in three steps: notice ("The answer may not be immediately present. Look ahead for clues."), interpret (the lector with plumes "knows a lot") and act (the order of the standard bearers).
   - **Later trace.** In P04's [trace](telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl), the Standards Hint at line 498 delivered step 0 with the new text. P04 pressed it once, so it does not show the later steps.

6. **Apep: P03's first attempt was mashing, and the red mark did not show when to strike.**
   - **Trace.** P03's first Apep attempt (attempt 51, lines 2645–2727) logged 32 thrusts, and later attempts 3 to 9. The [game-agent report](telemetry/2026-12-12-p03-gold-1.0-game-agent-report.md) reads this as mashing that turned into timing. The author's note asked for the red to move with the wave.
   - **Timeline.** The dodge lesson wave was already in the build P03 played (added Dec 5 in `246a21a`), so it did not prevent the mashing. The red mark was fixed on his body at the neck.
   - **Tracker.** [Apep (E39): the red mark rides on the crest of every medium wave instead of staying fixed at his neck](https://app.notion.com/p/43867ab14ecf8128b320ebb719724968), done 2026-12-16.
   - **Fix.** [`8db04da`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/8db04da): each medium wave carries the red mark on its crest, and small and large waves get none. The hint text is unchanged.
   - **Later trace.** P04 played a build with the fix. It still lost Apep 14 times before an endless attempt, so this entry records the fix, not a drop in losses ([trace](telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl), lines 2371–3132).

## December 17, 2026 · Web patch playtest

- **Hypotheses for reviewing the run.** A player can still finish the post-Gold build from the Prologue through Survival. If the Dangers hints communicate the breath sign's purpose, a player who sees the clue will try the sign before repeatedly restarting Apep. 
- **Participant and consent.** External player P04 gave verbal consent to record.
- **Build and configuration.** `Totenbuch-review-web.zip` from commit [`96716e3`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/96716e3fb7b55aa7204cf4374cf05c9d5d2495e3). Both the archive's launcher and the trace header embed this commit. The trace records Godot 4.7.2, web play, a clean tree, no development arguments, no restored levels at launch and trace format 2.
- **Session.** Run `bd4ffcfa1485415189ce64bc` started at 7:10 p.m. Eastern (00:10:17 UTC on Dec 18) and ended by Download trace after 79 minutes and 4,506 events. The trace records 85 attempts, 43 Hint requests, all four level completions and the Survival ending (lines 397, 1156, 3272 and 4499–4506). [Trace](telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl) · [Observer notes](https://app.notion.com/p/43a67ab14ecf80d79adad2e8fa539f26) · [Scripted summary](telemetry/2026-12-18-p04-v3-no-notes-summary.txt)

- After the first swap, P04 stayed in the area for about 110 seconds, opened Pause twice and pressed Hint once before reaching the next scene (trace lines 52–100). The observer also noted uncertainty about walking left after completing a game.
- At Apep, the breath clue appeared during the fifth attempt. P04 kept retrying, later picked up the ankh and exited an endless attempt. After the life clue, they clicked the breath sign and won the next attempt they started (lines 2349–3164).
- P04 received six identical Hint answers before clicking the goose (lines 936–1068). The observer flagged the frequency of the bearer's cry and the length of the low-table description.
- A clicked Prologue figure darkened in the observer's screenshot. The observer also flagged crocodile, bearer and donkey masks in Dangers.

The repeated Apep attempts after the in-fight clue suggest that the clue's timing or wording made the connection to the breath sign hard to act on. The observer also noted a question about carrying capacity, a brief Esc interruption that recovered, a lector-priest line about the Standards and a Spell 50 execution screenshot.

### P04 follow-up

From the [Playtest P04 to-do list](https://app.notion.com/p/43a67ab14ecf80d79adad2e8fa539f26).

- Prologue 151a.
  - Before the puzzle is complete, say that the player hasn't fixed what's wrong yet when they run to the left.
  - After the puzzle is complete, say that they may proceed to the left.
- Investigate why some opaque Prologue figures appear darker.
- Reduce how often the Procession goose bearer cries. Keep the crying animation as it is.
- Use standard heads when the lector priest talks about the Standards.
- Shorten the small table's description.
- Address the masking and opacity of the crocodiles in Dangers 31 and 32.
- Show the “take a breath” message on exiting the fight once the clue is triggered. P04 kept fighting after it appeared during play.
- Have Hint mention the breath bearer in the last three Dangers fights after the player passes him.
- Investigate the brief interruption after Esc. Play recovered during the session.
- Review the Dangers masks on the donkey and other figures.
- Review the Spell 50 execution issue shown in the Notion screenshot.

### Game-agent proposals for P04 that do not overlap the author's notes

Possible issues and fixes the game-agent proposed from P04's trace that are not in the observer notes or the follow-up list above. Two runs read the same trace, one without notes and one with the three behaviour notes; both passed `check_report.py` apart from false-match flags. Every line number was checked against the trace. The agent's causes are interpretations, and the last column is the author's response (a speculative e37 proposal was dropped, so the rows run 1 to 13). [No-notes report](telemetry/2026-12-18-p04-v3-no-notes-game-agent-report.md) · [with-notes report](telemetry/2026-12-18-p04-v3-with-notes-game-agent-report.md)

| # | Run | Possible issue and proposed fix | Trace lines | Author response |
|---|---|---|---|---|
| 1 | No notes | The e38 line "To the left, the man grants you entry." may read as flavour, so the sign choice is not seen as part of e39. P04 clicked e38 once, opened e39 eight seconds later, and did not touch e38 or a sign again until after the 13th loss. Fix: reword e38 to point at the signs. | 2345–2349, 2481–2813 (no e38 or sign click), 2828 | Makes sense, good reasoning. But P04 is the only playtester who did not realise to pick things up. |
| 2 | No notes | The held sign is not logged. `attempt_open` carries only the attempt id and puzzle, so which sign P04 held in each Apep attempt is only inferred from the pick clicks (breath, ankh, breath, ankh). Fix: log the held sign at attempt start. | 2828–2835, 2837 | Unnecessary: the sign held is the one last clicked. |
| 3 | No notes | The endless Apep attempt gives no cue and no way out. P04 thrust 172 times over 117.5 s with the last results all `hurt`, and left by choice. Fix: show a cue at fight start, and consider ending the attempt. | 2837–3132, 2953, 3133 | Fixed: more hint lines say that life may not be the sign to take. |
| 4 | No notes | The goose hint has one rung. The same line came six times before P04 clicked the goose. Fix: add rungs naming where the goose is and what to drag. | 936, 941, 945, 1014, 1024, 1067; goose placed 1074 | Make this fix. [Added to Notion](https://app.notion.com/p/43a67ab14ecf81af850bccd8d3347f64). |
| 5 | No notes | Offering pieces pressed and released without a drag give no feedback. Five pieces were released within 0.1 s at the press point, each `dropped` onto the floor. | 587–605 | Intended behaviour; fine. |
| 6 | No notes | Survival 45 logs only mouse clicks: 61 and 198 clicks on the mummy, no `puzzle_action`, and the trace has no key event type. Fix: log space presses, or confirm P04 clicked. | 3296–3362, 3376–3579 | Fine, a logging quirk: every logged click on the mummy was the space bar. Not patching; noted in the Survival doc in Notion. |
| 7 | No notes | One Hint request with no puzzle open produced five deliveries (survival 50, 52, 53, 57, 50) and one message. Cause, read from the code: Survival's Hint calls `find()` on every unfinished puzzle only to see which have a Find line, and `find()` logs a delivery each time (`survival.gd` 909, `puzzles.gd` 31). Nothing the player sees is wrong, and no ladder step is skipped. Fix: probe without logging, and test that one press logs one delivery. | 3599–3605; the same at 3724–3728 and 3941–3943 | Unforeseen error. [Added to Notion as a to-do](https://app.notion.com/p/43a67ab14ecf81819ce6fa60891bfbcd). |
| 8 | Both | A Hint press with no puzzle open prints nothing in the Prologue. Fix: show a "nothing to hint" line. | 79–89 | Same as row 7: related, noted in the same [Notion to-do](https://app.notion.com/p/43a67ab14ecf81819ce6fa60891bfbcd). |
| 9 | With notes | The beards ladder names the lion bier only on its fourth hint, 138 s after the first; P04 picked a beard one line later. Fix: name the place earlier. | 261, 350, 363, 367, 369–370 | Noted. [Added to Notion](https://app.notion.com/p/43a67ab14ecf816ab773e14d8e0e8b43). |
| 10 | With notes | "You wouldn't want your hands full right now." clashes with later play: P04 then picked up the lotus, sun disc and offering stand with no refusal and no drop. Fix: reword the refusal. This is the wording behind the observer's carrying question. | 408, 420, 890, 903; 1087, 1090, 1095 | Potentially confusing and useful, but tabled: the worst case is that the player makes more trips. |
| 11 | With notes | The sail signs in the text may be hard to hit: bursts of caption clicks with no puzzle action before a sail was taken. Fix: log click distance to the nearest sign (a visibility cause is a guess). | 4242–4272, 4323–4337, 4428–4452, 4488 | Hard to find, not hard to hit. Useful: the hints do not say where sails may be, for a player who knows how to take them but not where. |
| 12 | With notes | Standards pieces pressed and released at once are read as drags and restored (three of four). Fix: check the press-and-drag threshold. | 477–487 | Irrelevant. |
| 13 | With notes | The lector priest was used as a step oracle: 31 clicks in one attempt. The report adds that the instructions do not state the order rule; that part was not checked against the puzzle text. | 543–787 | Oracle use is intended. It points to possible confusion about the support order, and the shelf instructions may not be obvious either. |

### Author's P04 notes the no-notes game-agent run also found

The no-notes run was given no observer notes. These are the author's own P04 observations it reached from the trace alone. [Report](telemetry/2026-12-18-p04-v3-no-notes-game-agent-report.md)

| # | Author's note | What the no-notes run found | Trace lines |
|---|---|---|---|
| 1 | Hint should mention the breath bearer in the last Dangers fights | At Apep the Hint never reached the breath phase. It gave "Click the creature to fight it." and, seven times, "Not every wave warrants a thrust. Dodge on big waves." | 2415–2424, 2764–2798 |
| 2 | The "take a breath" line should appear on exiting the fight; P04 kept retrying after the in-fight clue | The breath clue fired in attempt 54 and was ignored: eight more losses (attempts 55–62), with no click on e38 or a sign from line 2481 to 2813 | 2480–2481, 2499–2761 |
| 3 | P04 exited an endless attempt with the ankh | 172 thrusts in 117.5 s, ended by the player leaving; the life clue fired twice | 2837–3133 |
| 4 | P04 took the breath sign and won the next fight; did the Apep clue lead them to it? | The breath-sign click came two lines after the life clue (3133, 3135); the win took 7 actions in 14.8 s. The in-fight clue did not lead them there | 3133–3135, 3147–3164 |
| 5 | Six identical Hint answers before the goose | The same six lines, then the goose clicked and placed | 936, 941, 945, 1014, 1024, 1067; 1068, 1074 |
| 6 | Frequent hint user | 43 Hint requests in 79 minutes | `hint_request` events, lines 38–4399 |

The run did not report the notes the trace cannot show (darker figures, the crying noise, lector heads, table text, masks, the Spell 50 screenshot), the Esc interruption or the end-of-game walk-left note. It also missed the 110 seconds near the first swap, which the with-notes run found without being told about it (lines 55–98).

## Classmates' Gold builds I played

I played these three Gold builds from the links in each classmate's Gold post and posted feedback on the course discussion on Dec 17. The build identifiers below come from those posts. Each entry gives what happened in my play first, then my reading of it.

### Torchbearer's Descent

- **Build.** v1.0.0-gold, configuration 1.0.0-gold, tag `gold` at `af44916`. [Play](https://torchbearers-descent.vercel.app/) · [Repository at `gold`](https://github.com/columbia-university-ai-games/final-ghanikhalid/tree/gold) · [Recording](https://www.youtube.com/watch?v=BcGqyBqci24).
- **What happened.** I played with the live model and with the fallback. In live-model play the game seemed to freeze when I kept moving, and it took a few turns before I noticed that a corner of the screen showed a cooldown timer. The post says that after a live hunter call the log counts down STAMINA DEPLETED for 5 seconds and movement waits.
- **My reading.** The urgency is a large part of what makes the game exciting, and the live play lost it during the wait. I suggested a shorter cooldown, or a side task or something visually interesting during the 5 seconds. I liked the graphics and the payoff of the torch against the door-spike tool.
- **Posted.** Dec 17, 1:37 a.m.

### Last Alibi

- **Build.** v0.9.3, tag `gold`. [Play](https://last-alibi-nc3244.pristineadage3.chatgpt.site/) · [Repository at `gold`](https://github.com/columbia-university-ai-games/final-nc3244/tree/gold) · [Recording](https://youtu.be/Xl2bHIrnlaQ) · [Final CI run on the Gold commit](https://github.com/columbia-university-ai-games/final-nc3244/actions/runs/48828228305).
- **What happened.** I played the first level on Easy. I questioned suspects for their alibis and reviewed the video footage before accusing someone, and I guessed correctly with 20 seconds to spare. The tutorial appeared in a modal box, apart from the game screen, and did not show where the buttons were in the interface.
- **My reading.** Accusing for the wrong reasons losing, as accusing the wrong person does, made sense to me. I would rather the tutorial were part of the first level, highlighting or requiring the buttons, with an opt-out in a corner. I enjoyed it once I had the hang of it.
- **Posted.** Dec 17, 1:25 a.m.

### Line Battler

- **Build.** The post gives no version or tag, only the repository's `main` and the design document. [Play](https://divine-unit-c2dd.zw3144.workers.dev/) · [Repository](https://github.com/columbia-university-ai-games/final-tony-wang-zh) · [Recording](https://youtu.be/jtGVI3Uzctg) · [Design document](https://github.com/columbia-university-ai-games/final-tony-wang-zh/blob/main/docs/v2/game_design_doc_diff_V2_diff.md).
- **What happened.** The tutorial taught several strategies, including the difference between a line and a column. I stalled for quite a while on level 4. It was the first level without guidance, and it expected me to combine strategies taught earlier. I worked it out in the end. When I replayed level 4, avoiding my enemies entirely sometimes counted as a win. The battle text differed between a stalled battle and a won one.
- **My reading.** I would have liked to learn one strategy, use it in a few levels in different ways, and only then learn the next. Winning by stalling felt a little cheap. I suggested clearer visual ratings of how a battle went, since only the text distinguished the outcomes. I said I would approve it for Gold.
- **Posted.** Dec 17, 12:33 a.m.

## Classmate playtests and feedback

This is the showcase feedback on Totenbuch: C01 and C02 are classmates who played my game and posted their responses.

### C01

> I playtested your game in class on Monday, and hopefully the observations on the onboarding part were useful! I really enjoyed playing it, so I continued playing it a little bit after class. I actually soon passed the timing bar minigame, where I got stuck in class. I might consider adding adjustable difficulty for the minigames that are more challenging on technique instead of puzzle solving, but it's also OK to keep it the way it is since I think most of them are challenging but still playable for me.
>
> The puzzle solving feels very enjoyable once I got pass the first two "rooms" and got a sense of the logic. I like how answers can be found by going back and forth through the funeral, and the journal was really helpful in this process. Overall, I like the creativity very much, just feel it's a bit hard to get started on the first few puzzle. If the hint system can work as desired, I'm sure it would be helpful!

### C02

> I love that you built this from the Lepsius plates, it feels amazing! The graphics and having the journal show the original drawing next to your scene is very aesthetic too! :)
>
> When playing, I got stuck on the first puzzle a bit. Both mummiforms say "Oddly, it faces away from Anubis," so I assumed I had to turn them around, and I kept clicking and dragging one in place trying to rotate it. So I only understood after the hint told me they're standing on the wrong sides and I should drag one onto the other to swap them. Which is a clever thing to fix, but "faces away" made me think about which way they point instead of where they stand. Something to think about is potentially earlier in the game having the descriptions have words that subtly indicate things like "position" instead of like orientation something like "it stands on the wrong side of Anubis." I am suggesting that because I think what people read initially/their understanding of the puzzle will sort of drive their gameplay. I am curious to see your playtesters' initial reaction to these puzzles as well when they first read vs. when they actually play the game. That could help give an approximation of how the subtlety in language for how people interpret the text leads to their first attempts at solving a puzzle in the game. But that is very subtle and minimal, and the hint was very helpful regardless.

### Distilled todos

- Check that useful hints are available in the first two rooms and that they help new players work out the first few moves. (C01) - fixed
- Consider an optional difficulty setting for timing and other technique-heavy minigames. Use the timing-bar minigame as the first case to evaluate. (C01) - decision from 3 external playtesters (one not documented, casual play), usually no issue with skill games. will consider for future dev, but deprioritized
- Revise the first mummiform clue to cue position relative to Anubis. Wording such as “it stands on the wrong side of Anubis” would point toward swapping the figures. (C02) - fixed
- In a fresh playtest, ask what players think the first clue means after reading it, then record their first move. Check whether the wording leads them to try a swap or a rotation. (C02) - after g4, p04 swapped them without prompting from me
