# Playtest report: run faec2d6d-b8ba-48a3-a4ba-f3981d1c633e (no observer notes)

Trace T = `project-docs/telemetry/playtraces/p01-totenbuch-trace-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl`. Citations are T:<line>. "Observed" means a trace line or JSON entry shows it. "Interpretation" means my reading, which may be wrong. Written by one agent, model Sonnet 5.5 (claude-sonnet-5-5). I used no subagents.

## 1. Run basis

- **Run and build.** Run faec2d6d, commit 96d6883 (tree dirty), started 2026-11-30T02:54:16Z (T:1). The single file ends in `window_close` (T:1584). It is complete, and the session lasted about 46.7 min (2,799 s).
- **Header flags.** `dev_args:false`, but `unlock_all:true`. `restored` lists prologue, doors, procession and dangers (T:1). Both finishes carry `newly_restored:false` (T:793, T:1580). Observed: these levels were already restored before this session, so the trace cannot establish first exposure. Treat it as a replay or an unlock-all session.
- **Observer notes.** There are none. Consent, coaching, number of players and any handoff are undocumented and unknown. I did not read `playtest-log.md`, the decision log or earlier reports.
- **Author attempts.** The student names attempts 61 and 62 as the author's. Nothing in the trace marks a handoff, so I take this from the student. `tools/trace_moments.py` in this repo rejected `--author-attempt` ("unrecognized arguments"). I ran it without the flag and split the author attempts out by hand.
  - Attempts 1-60 are called "the player" below. I cannot confirm they are one external person.
  - Attempts 61-62 are the author's.
- **Data read.** `dangers/puzzles.json`, `dangers/registry.json` (the e31, e32, e37, e39, e40 and e41 entries), `procession/puzzles.json` (the standards and offerings hint ladders) and `layers.json` (only for the `heka_e3x_hekat` names). I did not read scripts.

## 2. The session in a paragraph

The Procession (T:5-794, about 17 min) flowed. The player read before acting, left the standards puzzle after 8 s with no guess (T:48-50), gathered the clue elsewhere, and came back and solved it with the hint ladder. Dangers (T:795-1581, about 26 min) was mostly retry loops. e32 took 11 failures, e35 took 6 and e39 took 13. After 13 failures at e39 the player switched to e40 and e41, won both, and returned. The player never beat e39: 17 failures, none won. The author then failed once (attempt 61, T:1566) and won in 7.4 s with 3 thrusts (attempt 62, T:1579). The most likely frustration point is e39 attempts 44-51 (T:1259-1411). There, retries shortened to about 3.5-4 s and the description re-reads stopped. A level-open idle gap of 268.9 s (T:795-796) and a 105 s idle on the Survival screen before the window closed (T:1582-1583) are most likely breaks, not play.

## 3. Moments that explain the session

### A. dangers e39 (Apep): 19 attempts, 18 failures. The player took 17 failures with no win, then the author failed once and won once (T:1174-1579)

**Observed.**
- Attempts 39-41 used only `thrust` (T:1176-1180, T:1187-1193, T:1200-1202). Duration was 8-13 s.
- Attempt 42 was the first with `dodge` and `advance`, 0.5 s after live (T:1209-1210), right after an `e39` description click (T:1204-1205).
- Controls then paired up. Dodge count equalled advance count in attempts 44, 45, 46, 49, 50, 51, 60 and 61 (summary rows). Attempt 59 had 8 dodges against 7 advances.
- Attempts with hops ran longer: 28.8 s (T:1259) and 56.5 s (T:1298, the longest). The thrust-only attempts 39-41 and 47 ended in 8-13 s with 3-7 thrusts. Attempt 47 reverted to thrust-only, 3 thrusts, 8.3 s (T:1324-1329), straight after the 25 s hopping attempt 46.
- Thrusts in thrust-only attempts fell about 2.0-2.5 s apart (T:1176-1180, T:1326-1328, T:1480-1484, T:1493-1497).
- Descriptions of `e39` were clicked before attempts 40, 41, 42, 43, 48, 49 and 58 (T:1182, 1195, 1204, 1220, 1330, 1345, 1486). They were not clicked before 44-47 or 50-51. The registry text is flavour only: "Apep saunters leglessly across the road." (`registry.json` e39).
- The gap from attempt end to the next spear click shrank from 5-10 s (attempts 39-42) to 3.5-4.4 s (attempts 43-51, and 60 to 61).
- After attempt 51 the player left for e40 (T:1412) and e41 (T:1436), won both, and returned at T:1475. No hint was requested anywhere in Dangers (`hint_request` count 0 for visit 2; Grep for `"target":"hint"` finds hits only at T:508, 511, 526, 533).
- Author attempts:
  - Attempt 61 is a 22.6 s failure with 5 thrust, 5 dodge and 5 advance (T:1549-1566).
  - It is followed by a 19.2 s gap (T:1566 to T:1567), the longest between-attempt gap in the e39 run. The usual gap was 3.5-4.4 s.
  - Attempt 62 is a win in 7.4 s with 3 dodge, 3 advance and 3 thrust. It opened with two dodge/advance pairs 0.3-0.4 s apart (T:1570-1573), then thrust, a dodge/advance pair, and two more thrusts (T:1574-1578).
  - It was the shortest e39 attempt and had the fewest thrusts of any e39 attempt that lasted over 10 s.

**Why it may have happened (ranked).**
1. **Timing is hard to learn, and the main problem is wave discrimination.** Interpretation: the player must tell which waves to press and which to dodge, and the game shows this only through feedback during the fight (`large_wave`, `lesson_large`, `lesson_bite`, `dodged`, `advanced` in `puzzles.json`).
   - For: attempts without hops died fast. The player added hops only after three failures. Hopping lengthened attempts but did not win. Thrusts in the thrust-only runs came at a steady ~2 s, which looks like a guessed rhythm. The only hint rung says "Not every wave warrants a thrust. Dodge on big waves." (`puzzles.json` e39 `fight`), and it was never requested.
   - Against: the trace has no wave or feedback events, so I cannot see which wave was misjudged.
   - If true: attempt length and hop count should keep rising with success only when hops land on big waves. The author's win with 3 thrusts would then be 3 correct presses.
2. **Over-hopping, or hopping too late.** Interpretation: the feedback `advanced` ("You gave ground for nothing: Apep slides nearer") and `dodged` suggest hopping has a cost. Dodge and advance came as a fixed pair in nearly every attempt, sometimes with a long gap (for example T:1355-1356, 9 s).
   - For: the player alternated between thrust-only (attempts 47, 57, 58) and heavy hopping.
   - Against: no feedback key is logged.
3. **The win condition is smaller than the player assumed, or has a hidden state.** The author won with 3 thrusts and 7.4 s, shorter than any player attempt. If the win needs a short run of correct presses, the player's long attempts (up to 9 thrusts) may have been mostly misses.
   - I cannot read the win condition from the JSON. The trace cannot confirm any wave hit.
   - Log `life_score` ("Waves pressed back %d times") per attempt to settle this.

**Frustration.** Interpretation: probably yes in attempts 44-51. Retries were the fastest of the session (3.5-4.4 s), description reading stopped for four attempts in a row, and the player left e39 for e40 after 13 failures.
- Against frustration: attempt length grew, so the effort was real engagement. The median gap between puzzle inputs fell from 1.3 to 0.8 s (`trace_moments.py`), which shows activity, not necessarily anger.
- No click burst occurred at e39. The retry loop was calm, not mashing.

**What it may say about the game.** The difficulty ramp is steep, and it is a feedback or legibility issue more than a comprehension issue. The instructions state the controls ("[→] to hop back and [←] to hop forward"), but nothing tells the player how to recognise a big wave in advance. Confidence: medium. The single-rung hint ladder (`interpret` only) offers no `notice` or `act` rung, unlike e37, which has three rungs. The hint is available only if the button works during a fight, which I could not check without reading scripts.

**Author attempts, kept separate.** If the author is the one who knows the pattern, attempt 61's failure shows even a knowledgeable player fails on this puzzle. The win in attempt 62 had the same shape as the player's hopping attempts (early dodge/advance pairs, then thrusts), only shorter and with fewer hops. That suggests the player was close to the right behaviour but not precise enough: an execution gap, not a comprehension gap. This is an interpretation, because the author's attempts are two data points.

**How to check.**
- Log the feedback key shown and `life_score` per attempt.
- Log wave type and hit or miss per thrust and hop.
- Ask the player what they thought the hop was for.

### B. dangers e32 (crocodiles from both sides): 11 failures, then a win (T:826-984)

**Observed.**
- The player clicked `heka_e31_hekat` (T:797) and `heka_e32_hekat` (T:818) once each before fighting, and clicked `caption_e32` (T:819).
- Attempts 12-22 failed in 6-17 s with 2-16 thrusts. Median duration rose from 9.0 s to 14.8 s (`trace_moments.py`). Attempt 23 won in 21.6 s with 17 thrusts (T:965-984).
- The player clicked `e32` between every failure (T:827, 838, 851, 865, 878, 887, 896, 901, 919, 936, 944, 962).
- The only control logged is `thrust`, so I cannot see whether `[shift]` (magic on red crocodiles) was used.
- The instructions for e32 do not mention `[shift]`. The `dangers.heka_controls` message does. The heka hint ladder (`notice`, `interpret`, `act`) exists and was never used.

**Why it may have happened.**
1. **Gradual execution improvement.** Interpretation: duration and thrust counts rose slowly, with no abrupt change at the win. Likely.
2. **Late discovery of the heka rule.** Interpretation: possible, since the win followed the longest attempts. The trace cannot separate this from (1) because the shift modifier is not logged.
3. **Re-reading `e32` gave no help.** Observed: the registry text is "The crocodiles eye you covetously, eager for a meal." There is no rule in it.

**Frustration.** Unclear. Retry gaps were 8-20 s, slower than at e39, so the player was probably thinking, not mashing.

**What it may say about the game.** Missing log (the shift modifier), and a rule that the instructions never state. Confidence: medium-low.

**How to check.** Log whether shift was held per thrust, and which feedback key appeared (`red_crocodile`, `heka_on_normal_crocodile`, `crocodile_escaped`).

### C. dangers e35 (snakes from both sides): 6 failures, then a win (T:1010-1089)

- **Observed.** Durations were 16.6, 19.3, 27.8, 15.2, 34.0, 25.3 and then 43.4 s for the win. The median gap between inputs rose from 2.0 s to 2.8 s (`trace_moments.py`).
- **Interpretation.** The player slowed down and acted more deliberately, and the win came from patience (watching for the snake), not speed. Frustration: unclear to low.
- **Sequencing.** The player opened e35 straight after an e33 failure (T:998-1010), then went back to win e33 (T:1023), then returned to e35. This looks like leaving one fight for another as a short break.

### D. procession standards, left after 8 s, then solved with the hint ladder (T:47-50, T:453-545)

**Observed.**
- Attempt 2 opened and ended in 8 s with no drag (T:48-50). The player then wandered (position samples jump between x≈11,000 and x≈14,400, T:51-53) and moved on to the bulls.
- Later the player clicked `lector_with_plumes` three times (T:453, 456, 458), which the hint ladder names as the clue ("Click him and watch"). Attempt 7 followed (T:462).
- The first hint request came about 64 s into attempt 7, after 11 drags (T:509). Four requests delivered step 0, then step 1 three times (T:510, 513, 528, 535).
- Attempt 7 won in 103.9 s (T:545).

**Interpretation.**
- The standards instruction ("Drag each standard to its rightful place") gives no ordering rule. Leaving without a guess shows a player who looks for the clue first, not one who tries every piece.
- Hint step 0 repeated what the player had already done. The ladder topped out at step 1, which probably explains why the later requests returned the same text. The player used the last rung as a reference for the order.
- Frustration: no.
- Guidance is adequate here, but the first rung adds nothing for someone who has already watched the lector. This is a confidence-medium design observation.

### E. procession offerings: 237.6 s, 104 puzzle clicks, 26 drops to the floor (T:172-431)

**Observed.**
- The player first moved about 20 pieces to the shelf (T:183-264), then used `lector_priest` as a step-by-step guide. There are 28 clicks on `lector_priest` in attempt 5 (31 in the whole trace), usually followed by a placement.
- Several pieces fell to the floor repeatedly before being placed. For example `t09` was dropped 6 times in a row (T:297-312), then placed (T:315). The instructions say "An offering falls if its support is missing" (`puzzles.json` offerings).
- `rite_complete procession.offerings` fires at T:430, and `attempt_end` follows at T:431 with outcome `quit`.

**Interpretation.**
- The helper was used as help, not as a distraction, and the approach converged. Long time here is thorough, not stuck. Frustration: low.
- The `quit` label on a completed attempt means the per-puzzle counts understate wins. Treat attempt 5 as a success. This is a likely logging quirk, with medium confidence.

### F. procession bulls, `plumes` clicked ten times without moving, then placed (T:119-166)

**Observed.**
- Twelve press-and-release events on `plumes` had zero or tiny movement and all returned `restored` (T:121-154).
- Two longer drags ended on `sacrifice` and were `restored` (T:158, T:162; end x≈7,270 and 7,760).
- The winning drag ended at (7,757, 306) and was `placed` on `plumed_ox` (T:166). The failed drag at T:162 ended at (7,760, 335), only about 30 px lower.

**Interpretation.**
- Early on the player seems to have clicked the plumes expecting a pick-up or a response, not dragging. This is a mental-model mismatch (click versus drag), which the `restored` snap-back did not explain.
- The 30 px difference between failure and success suggests a small or tight drop zone on the ox. Execution or targeting, not comprehension.
- Frustration: unclear. The clicks are fast (0.3-0.6 s apart) but it is a short stretch.
- Check: log the drop target's bounds, and ask whether the player knew to drag.

### G. e38 `ankh38`/`sail38` alternate clicking (T:1153-1170)

**Observed.** There are 14 alternating clicks, with the gaps shrinking from about 1.5 s to 0.3 s. This is the only click burst of 5 or more in Dangers (`trace_moments.py`: 10 clicks in 3.5 s).

**Interpretation.**
- Testing what happens versus impatience. I cannot tell which.
- The trace does not show whether the gate opened or what text appeared, so I cannot say whether the player knew they had succeeded.
- The text of `dangers.life_clue` and `dangers.breath_clue` shows the game gives clues for this choice, but the trace does not log which was shown.
- Frustration: unclear. This is the best candidate for mild impatience in the session.
- Check: log the message shown.

## 4. Patterns across the session

- **Kind of player (Interpretation).** A careful reader in the Procession. In `trace_moments.py`, the first attempt at haul came after 8 descriptions, bulls after 3 and water after 10. The player went for clues first, used the hint button when stuck (4 requests), and used the in-world helper at the offerings. In Dangers the same player switched to trial-and-error retry loops, which fits real-time fights with no clue to look up. The player also leaves a stuck puzzle for another (standards to bulls, e33 to e35, e39 to e40) and comes back. That is a sensible recovery strategy.
- **Morale, early versus late (Interpretation).** Early on, thinking time between attempts was long (e32 8-20 s). In the longest losing stretch (e39 attempts 43-51), retries were 3.5-4.4 s and description reading stopped. After the e40/e41 detour the player was back to reading (T:1486).
- **Information use.**
  - Descriptions were often read after failing (e32 and e39 re-reads, e37 re-reads at T:1114-1119). The registry descriptions for e32 and e39 are flavour only, so the re-reads were probably not useful. Observed for the text, interpretation for the intent.
  - The journal was never opened (Grep for journal events and targets: none; `trace_moments.py` reports 0 journal opens). The journal does not appear to be used as a reference in this session.
- **Help-seeking.** Hint button used four times in procession standards (T:508-535). Zero in Dangers across 52 attempts, including 18 e39 failures. I cannot tell whether the button was available during fights, so absence is not a finding yet. The in-world helper `lector_priest` was used heavily.
- **Instruction reading.** The "waited before live" figure is 0.7-0.9 s in nearly every Dangers attempt, so it cannot measure whether the instruction was read there. Only haul (14.2 s) and attempt 24 (2.5 s) differ.
- **Cost of failure.** Failure in Dangers costs about 4-5 s to re-enter. No work is lost, because the spear click re-opens the fight. This is cheap, which supports a retry-heavy style and also makes the lack of nudges from the game noticeable: 17 failed e39 attempts passed with no change in what the game offered.
- **Learning curve.** e32 and e35 show gradual lengthening (execution). e37 went 8.0, 14.7, 7.6, 11.4 and then a 20.4 s win (T:1113-1152) with fewer thrusts than the failures needed, which looks like a timing insight. e39 is not resolved for the player.
- **Transfer.** The player hopped (dodge/advance) in e39 after three failures, but the controls were stated in the instruction. I cannot tell whether the player read it.
- **Breaks.** A 98 s gap before the first click (T:1-2), 268.9 s at the Dangers level open (T:795-796), and 105 s on the Survival screen before the window closed (T:1582-1583). The avatar stayed put. Most plausible: real-world breaks or reading a level screen. A 269 s gap cannot be reading one sentence ("In the netherworld, crocodiles, snakes and insects threaten...").
- **Level end.** The player was in Survival for 105 s with no events and then closed the window. I cannot tell whether this was a stop after a long session, a stuck screen or an unreadable intro.

## 5. Likely game issues

| Issue | Kind | Evidence | Confidence | Follow-up |
|---|---|---|---|---|
| e39 is very hard to learn: 17 failures by the player, win only by the author | difficulty and feedback legibility | T:1174-1579; single-rung hint in `puzzles.json` | medium | Log wave type and result per press, feedback key shown, and `life_score`. Ask what the hop is for. Separate guidance (player misreads waves) from execution (player misses timing) by checking whether hops land on big waves. |
| Dangers hint never used across 52 attempts | guidance or availability unknown | zero hint events in T:795-1581; button used in procession | low | Confirm the button is available in fights. Ask the player if they noticed it. |
| e32/e39 descriptions give no rule, yet were re-read after failures | guidance misplaced | `registry.json` e32, e39; T:827-962, T:1182-1346 | medium | Consider whether failing re-reads should surface a clue, or whether the clue belongs in the feedback line. |
| Shift (heka) modifier not logged, not in e31/e32 instructions | missing log, guidance | controls only `thrust`; `puzzles.json` e31/e32 instructions | medium-low | Log shift per thrust. |
| `quit` outcome on a completed offerings attempt | log defect | T:430-431 | medium | Check how the outcome is set when the rite completes and the player leaves. |
| Bulls drop zone on the ox is tight (30 px between fail and win) | target or input | T:162, T:166 | low-medium | Log drop target bounds. |
| Click-versus-drag expectation on `plumes` | mental model | T:121-154 | low-medium | Ask the player. |
| Standards hint step 0 repeats what the player already did | guidance | T:453-459, T:510 | low | Consider skipping rungs the player has completed. |
| e38 burst, outcome not logged | missing log | T:1161-1170 | low | Log message shown. |

Highest priority: e39, since it produced the longest losing stretch and the only unresolved difficulty.

## 6. Questions for the next playtest

- Was this player seeing these levels for the first time? (The header shows they were already restored.)
- In e39, how did you decide whether a wave was safe to press? Did you notice the hop feedback text?
- Did you see the Hint button during the Dangers fights? Did you try it?
- What did you try to do at the ankh and sail (T:1153-1170)? What text did you see?
- Did you know `[shift]` was a control in e32? When did you find out?
- What were you doing during the 269 s before the Dangers level opened?
- Did you click the plumes expecting them to follow your pointer?
- Events to add: feedback key shown, wave type and hit or miss per thrust and hop, shift state per thrust, message shown at e38, and rite completion marking an attempt `win`.

## 7. Limits of the evidence

- One session and one player (or two, if the author's attempts are counted separately). I cannot confirm the identity of anyone playing.
- No observer notes, so no consent, coaching or handoff information. The author attempts come from the student, not the trace.
- The trace does not carry what was on screen or what feedback text appeared. Thrust counts cannot establish wave hits.
- A description event is a click, not proof of reading.
- Duration alone does not show a stall. "Waited" is almost constant (about 0.8 s) in Dangers.
- The restored list and `newly_restored:false` mean I cannot say what was new to the player.
- I did not read game scripts, the Playtest Log, the decision log, earlier reports or Notion. I did not read the whole trace line by line. I skimmed T:233-254, T:330-394, T:552-695 and T:826-1089 mostly by Grep and the scripted summaries, so some Procession drags and Dangers e32-e35 details are from counts, not line reading. I did not read survival data files, or the prologue or doors levels.
- Some counts (dodge/advance pairs, e39 gap changes) I calculated by hand from the line timestamps and checked against `trace_moments.py` rows. The 19.2 s gap and the 3.5-4.4 s gaps are my own arithmetic on `elapsed_ms`.

## 8. What the scripted baseline gives, and what I add

`tools/trace_summary.py` gave the attempt list, hint requests and visit boundaries. `tools/trace_moments.py` gave waiting time, controls, burst and idle-gap counts, per-puzzle trends and reading before first attempts. I added the readings of why: the e39 control pattern (thrust-only, then paired hops), the e32 and e39 description re-reads against the registry text, the standards hint ladder against the repeated step 1, the bulls drag near-miss, and the author-attempt split. I could not support the following: any claim about wave hits or feedback shown, whether the Hint button was available in fights, why the 269 s gap happened, whether e38 resolved, and the cause of the author's quick win.
