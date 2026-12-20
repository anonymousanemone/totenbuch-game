# Playtest report: P01, run faec2d6d-b8ba-48a3-a4ba-f3981d1c633e (with observer notes)

Analysed by Sonnet 5.5 (claude-sonnet-5-5). No subagents were used. Citations are `T:<line>` in `project-docs/telemetry/playtraces/p01-totenbuch-trace-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl`. **Observed** means a trace line or data file shows it. **Interpretation** is my reading and may be wrong. Frustration guesses are inferred from behaviour only.

## 1. Run basis

- **Run.** Build `96d6883...`, tree dirty (T:1). Started 2026-11-30T02:54Z, which matches the author's "November 29" in local time. Terminal event `window_close` (T:1584). Session length 2799 s (46.7 min) on the trace clock.
- **Debug build.** `unlock_all: true` (T:1) matches the notes ("all levels selectable"). `dev_args` is false. `restored` lists prologue, doors, procession, dangers, so P01's progress was not the save's (notes confirm).
- **Visits.** Procession 17.0 min (T:5-794), Dangers 26.1 min (T:795-1581), Survival 105 s with no events before the window closed (T:1582-1583).
- **Players.** P01 made attempts 1-60. The author made attempts 61 and 62 (T:1549-1579), passed with `--author-attempt`. Those two are reported separately.
- **Notes.** The author's observer notes were supplied and are treated as the observer account. Consent was verbal, which is not in the trace. Coaching times are unrecorded in the trace.
- **Data files.** Current `puzzles.json` and `registry.json` describe today's game, not what P01 saw. The author says Apep, sprint and the ass head changed afterwards. I did not read game scripts, the Playtest Log, the decision log, or other reports.

## 2. The session in a paragraph

P01 moved fluently through Procession. The haul, water and mouth-opening games were won first try, and the bulls game on the second attempt. Friction came from the bulls plumes (11 taps before a real drag), the offerings table (about 4 minutes in one attempt) and the standards (four Hint presses). Dangers was a long loop of fail, re-click the creature, retry. That loop ran 11 failures on the crocodile level (e32), 6 on the small snakes (e35), 4 on the Merety snakes (e37), and 17 on Apep (e39) without a win. P01 left Apep once (T:1411 to T:1412) to win e40 and e41, then returned for four more failed attempts. The author took over at attempt 61 (failed) and 62 (won in 7.4 s, T:1568-1579). The most probable frustration is on Apep, as persistence rather than anger. There were no click bursts in any fight, no Esc quits in Dangers, and attempts got longer, not shorter.

## 3. Moments that explain the session

### 3.1 Apep (E39): 17 external attempts, 0 wins (T:1174-1547)

**Observed.**
- P01's attempts total 348 s. They last 8.2-56.5 s, median 13.1 s early and 21.2 s late (trace_moments).
- Attempts 39-41 contain only thrust (T:1176-1180, 1187-1193, 1200-1202). The first `dodge` plus `advance` pair is at the very start of attempt 42 (T:1209-1210), 0.5 s after live.
- In every attempt except 59, dodge and advance counts are equal. Attempt 59 ends on a dodge (T:1523).
- The gap between a dodge and its advance can reach 5-8 s (T:1266-1267, 1283-1284, 1396-1397).
- Attempts 45, 46, 50 and 51 have dodge counts at or above the thrust counts (summary: 45 had dodge 14, thrust 7).
- Attempt 47 reverted to thrust-only (3 thrusts, 8.3 s, T:1324-1329).
- Retries take 3-4 s: attempt end, click `e39`, click `spear39`. For example T:1259 to T:1260 and T:1298 to T:1299.
- In attempts 57-60 P01 opened with dodge plus advance within about 1-2 s of going live (T:1478, 1491, 1502, 1528).
- The author's attempt 61 failed (5 thrust, 5 dodge, 5 advance, T:1549-1566). Attempt 62 won in 7.4 s with 3 dodge, 3 advance and 3 thrust (T:1568-1579). The thrusts landed 3.0, 4.9 and 6.2 s after live. The same three-hit rule produced a win at the start-of-fight pace the player did not reach.
- The trace gives no failure reason, hit count or bite count for any attempt.

**Why it may have happened.**
1. **Timing and execution difficulty, with the hit window too narrow or the wave too fast.** I would bet on this one.
   - For: the author judged the fight too hard. The author lost attempt 61 and won 62. P01's thrust counts (3-9 per attempt) show P01 attacked regularly without landing the three net hits. Attempt lengths and input pace rose, which is gradual adaptation, not insight.
   - Against: an informed author won once in two tries, so it is beatable. n=2 is thin.
   - What would settle it: a log of each wave (size, whether a thrust was in the window, hit or miss).
2. **Late discovery of the hop mechanic, or confusion about when to use it.**
   - For: no dodge in attempts 39-41, then dodge from attempt 42. Over-use afterwards (dodge at or above thrust in 45, 46, 50, 51). Long waits between hop back and hop forward. Hopping back leaves the spear out of reach, so hopping on every wave can cut thrust chances (Interpretation).
   - Against: the author's note says the e39 fix was a slower or wider fight, not a missing control. The "dodge" event might also be logged when P01 pressed the key early for other reasons.
   - Unknown: whether the instruction screen P01 saw named the hop keys. Today's text does (`puzzles.json` line 184). The trace's 0.8 s "wait" in every Dangers attempt (see 7) cannot show reading.
   - What would settle it: ask P01 when they first knew about hopping, and whether the author said anything between attempts 41 and 42. The gap before attempt 42 is 8 s (T:1203 to T:1204 is 8.0 s on the clock, then the description click), too short for much talk.
3. **Fatigue after a long Dangers run.** Apep came after about 14 min of fights and 40+ attempts. Evidence for: attempts 57-58 fail in 10-12 s with the same simple pattern. Against: attempts 59-60 are long (26 s, 40 s) and varied, so P01 had not stopped trying.

**Frustration.** Probably yes, mild, and worn down more than angry. Evidence: 17 failures, the detour away at T:1412, brief double or triple spacebar taps at the end of attempts (T:1234-1236 at about 0.4 s spacing, T:1272-1273). No Esc, no click bursts, and the 3-4 s turnaround means P01 was still choosing to try again.

**What it may say about the game.** Difficulty and ramp: the fight needs a hop-or-thrust judgement on top of timing, and it comes last in a long run. Feedback is also missing from the trace, so a reader cannot tell what P01 saw after a miss. The hint ladder for e39 has a single `interpret` step in today's file (`puzzles.json` lines 205-212). There were no Hint requests in Dangers. Confidence moderate; the author's own assessment points the same way.

**Did anything nudge P01 during the failing stretch?** Observed: no Hint request, no journal open, no description beyond the creature re-click (T:1172, 1183, 1196, 1205, 1221, 1331, 1346, 1487). Whether a Hint button was available in the Dangers HUD I could not establish from the JSON, so I cannot say the game withheld one.

**How to check.** Log wave size, thrust-in-window and bite cause per attempt. Record the Apep instruction text shown. Ask P01 what the hop felt for.

### 3.2 Offerings table: one 237.6 s attempt (T:172-431)

**Observed.**
- Attempt 5 opened at T:172. P01 clicked `lector_priest` (the offerings helper) within about 4 s (T:174). The next 70 s is a sorting phase: about 22 pieces were dragged straight to the shelf, with `dropped` and `parked` results (T:175-264).
- The first placement is at T:280, 93 s after opening.
- From T:265 onward the trace shows a tight loop: click `lector_priest`, then place one piece about 2-4 s later (T:265-423). I count about 28 `lector_priest` clicks by hand from the grep. From T:293 to T:429, 22 more pieces are placed at roughly 5-6 s each.
- Several drags are zero-distance taps with result `dropped`, for example `t17` three times in 0.8 s (T:253-263) and `t16` (T:190-194).
- `rite_complete` for offerings fires at T:430, and the attempt ends 4.3 s later as `quit` (T:431).
- The goose step is attempt 6: `goose` is dropped, parked on the shelf, then dropped back (T:436-444). The attempt ends as `quit` at T:452, 21 s in. Attempt 10 wins in 10.3 s (T:708-717). That drag is held 7.9 s (T:711-715).

**Why it may have happened.** The author's note says P01 did not see the faint placement marks, knew which piece but not where, and confused the four round breads.
1. **Placement target not visible, so the helper became the primary tool.**
   - For: the sorting phase (shelving without placing), then the loop of clicking the priest before each placement. The notes name the faint marks as unseen.
   - Against: the first priest click at T:174 shows P01 knew the helper existed at once. So P01 may have first tried to sort the pieces visually before relying on the helper.
2. **Shelving as a way to clear clutter and identify the pieces.** The round breads look alike (notes). Shelving 22 pieces first fits "tidying to see". The shelf is described in the instructions (`puzzles.json` line 66).
3. **Coached.** The notes say coaching occurred in the goose step and during table assembly. The trace cannot place it. The long hold of the goose (T:711-715) fits being told where it goes.

**Frustration.** Unclear to mild. The 76 s sorting phase between the first and second priest click (T:174 to T:265) suggests effort without a plan, but the clicks never speed up into bursts.

**What it may say.** Cue legibility (placement mark too faint) rather than comprehension, since the helper worked once used. Also a defect candidate: the table rite completed (T:430) but the attempt is labelled `quit`, so the summary's only "win" for `procession.offerings` is the goose step (T:717). Confidence high on the labelling, moderate on the cause.

**How to check.** Ask what P01 thought the priest click did. Record the priest's reply in the trace. Compare placement marks at normal and dark display brightness.

### 3.3 Standards: first attempt quit in 8 s, second solved with four Hints (T:48-50, 462-545)

**Observed.**
- Attempt 2 opened from `pole7` at T:47 with no inputs and quit in 8.1 s (T:50). P01 then walked, with position samples at x = 11069, 14402, 10970 (T:51-53), and went on to the bulls.
- Before attempt 7, P01 clicked `lector_with_plumes` three times (T:453-459).
- In attempt 7, 14 placements and 3 `restored` (summary). Placements include moves of one standard to two poles (`emb_e8` to `pole4` then `pole3`, T:491 and T:495).
- Four Hint clicks (T:508, 511, 526, 533) delivered step 0, then step 1 three times (T:510, 513, 528, 535). The step 1 repeats came between placements (T:532, 539).
- After the last Hint the standards are placed in order, `emb_e3` to `emb_e7` onto poles 3-7 (T:521-543), and the rite completes at T:544, 7 s after the last Hint.

**Why it may have happened.**
1. **Hint step 1 was a reference list that P01 re-read while placing.** For: three identical deliveries between placements, and a win 7 s after the last. Against: today's ladder text (`puzzles.json` lines 52-61) may differ from P01's build.
2. **Step 0 added nothing new.** P01 had already clicked the lector three times before attempt 7 (T:453-459), so step 0 ("click the lector") repeated what P01 knew. P01 pressed Hint again 6 s later (T:511). Interpretation.
3. **Coaching.** The notes say there was some coaching in Standards. A Hint press cannot be told from an author press in the trace.

**What it may say.** The hint ladder worked, but the final step gives the full answer, and two of its three steps were not needed in order. P01 did not use the journal (no journal event anywhere in the trace; I grepped for "journal"). Hint 4 times and "no journal" suggests the journal was not seen as a reference during the puzzle. Confidence moderate.

### 3.4 Bulls plumes: 11 taps before the first real drag (T:119-166)

**Observed.** P01 pressed `plumes` and released at once 11 times in 8 s, each with `result: restored` and near-zero movement (T:121-154). Every press also showed the `sacrifice` description (e.g. T:120). The 12th and 13th drags travelled to (7269, 95) and (7760, 335), both `restored` (T:158, T:162). The 14th dropped on `plumed_ox` at (7758, 306) and placed (T:166).

**Why it may have happened.**
1. **Expected a click to pick up or act, not press-drag-release.** For: the taps are about 0.1-0.2 s long (T:121-122, 125-126), and the player was clicking pieces (`calf`) earlier. Against: P01 had dragged nothing before this point, so the other drag games gave no prior.
2. **Reading the description by tapping.** Each press produced the `sacrifice` description, so P01 may have been re-reading it.
3. **The near-miss in the 13th drag (about 29 px off in y)** is execution, not misunderstanding.

**Frustration.** Unclear; the 0.5-0.6 s spacing suggests testing, not anger.

**Gap.** The calf gesture has no drag or action event in the trace (only `calf` clicks, T:65-95, 103-111), though the win at T:167 needs it. The trace cannot show how it was done.

### 3.5 Crocodile (e32) and snake levels (e35, e37)

**Observed.**
- **e32.** 12 attempts, 11 failures, 138 s total. Early ones last 5.9-9.8 s, then 13-21 s (trace_moments medians 9.0 s then 14.8 s). P01 clicked `e32` before nearly every attempt (T:817, 828, 839, 852, 866, 888, 897, 920) and the marker `heka_e32_hekat` and `caption_e32` before the first (T:818-820).
- **e31.** Won first try in 37.8 s (T:815). P01 clicked `heka_e31_hekat` first (T:797).
- **e35.** 7 attempts, 6 failures, 182 s. Attempts lengthen, 15 s to 43 s, and gaps between thrusts rise from 2.0 s to 2.8 s median. P01 did e33, e35, e33 (win), e35 in that order (T:998, 1010, 1023): one failure on e33, a switch to e35, then back.
- **e37.** 5 attempts, 4 failures, win at T:1152 after one-thrust and short attempts (T:1132-1135).
- No Hint request in Dangers (grep for `hint` HUD clicks matched only T:508-533).

**Why it may have happened.**
- **e32.** Hypotheses: (a) P01 had to infer a Heka rule, and the shift key is not logged, so use of it cannot be seen; (b) P01 first fought the red crocodiles with plain thrusts. Against (b): the marker click before attempt 1 shows P01 noticed the cue. The author's note says P01 "worked out the Heka clue in the crocodile level without trouble". The trace qualifies this: it took 11 failed attempts and 138 s. Also, the crocodile levels came before all snake levels, so the snake-order coaching that the note says came before the Heka insight cannot have come between them, unless the coaching was earlier. A candidate is the 268.9 s pause at the start of Dangers (T:795-796, avatar still), which fits a briefing. This is a guess.
- **e35 lengthening.** The longer gaps between thrusts look like learning to wait for the timing, not like giving up. Gradual improvement, not sudden insight, until the win.
- **e33/e35 switch.** Plausibly a break from a stuck fight. Interpretation.

**Frustration.** Unclear to mild on e32 (instant 3-4 s retries over 11 attempts, but no bursts).

### 3.6 Pause at the start of Dangers and at the end (T:795-796, T:1582-1583)

**Observed.** 268.9 s between `visit_open` for Dangers and the first click `enter`, avatar still. 98.4 s at the very start before the first click (T:1-2). 105 s in Survival with no events (T:1582-1583).

**Why.** Reading the intro, a conversation with the author (coaching or feedback), or an interruption. I would bet on conversation at the Dangers start, because it was long, still, and at a level boundary. The trace cannot say. A pause on the Survival screen before the window closed fits the end of the session.

### 3.7 Eater of the Ass (e40) and the sheaf (e41)

**Observed.** e40: failure, failure, win (T:1417, 1426, 1435). In attempts 52 and 53 the gaps between thrusts are 4.5 s and 3.0 s median (about 9 s before the first thrust of attempt 53, T:1422-1423). Attempt 54 won with 5 thrusts about 2.3 s apart. e41: one failure with `aim` x14 and `thrust` x6, then a win with 5 thrusts and 2 aims (T:1459, 1474).

**Qualify the notes.** The note says P01 needed to be told which end is the head. The trace is consistent with a wait-and-watch first attempt, but also with plain exploration, and the 3-6 s between attempts leaves little room for a conversation unless it happened during play. Coaching time is unknown. e40 and e41 fell in 3 attempts and 2, which suggests they are not the main difficulty.

## 4. Patterns across the session

- **Kind of player.** Observed: persistent, methodical. Clicks creatures and captions before fights, retries within 3-4 s, accepts help (Hint, in-world priest) and stays in the puzzle until it falls. Interpretation: keen on looking and reading in the walk-and-read levels (8 descriptions before the first puzzle, T:9-25), more action-hesitant in timing fights. They had played two crocodile levels before, so e31 and e32 were not new.
- **Information use.** Descriptions were read mostly before first attempts and after failures (the re-click of the creature before most retries). Journal: no events. Hints: 4, all in Standards, 0 in Dangers.
- **Mental model.** Brute force in the offerings sort and the standards (placing on several poles before the Hint), and "fight until it falls" in Dangers. A rule learned in one place was reused: the priest-click loop in offerings.
- **Cue discovery.** Found at once: `lector_priest`, creature markers, `heka_e31_hekat`, `heka_e32_hekat`. Found late or not at all: the faint placement marks (notes). Hopping in Apep (attempt 42).
- **Input and targeting.** Plumes taps (3.4), zero-distance drops in offerings, one 29 px near-miss. Controls differ between minigames (drag, hold-space, key combinations), and the fights log only a subset of keys.
- **Sequencing.** Standards entered too early (attempt 2). Bulls before offerings, e33/e35 interleaved, e39 left for e40/e41 and resumed.
- **Walking and pace.** Position samples show about 495 px/s (hand-computed from T:765-767: 10696 to 5746 to 802 in about 10 s each). Crossing the level (x about 600 to 14400) takes about 30 s, and the trace shows several long crossings (T:1058-1090 is about 32 s). This supports the sprint request. Whether P01 knew about a sprint cannot be told (no sprint event).
- **Breaks.** The 268.9 s and 98.4 s pauses above; otherwise the longest gaps are 37 s (T:50-54) and 31.7 s (T:764-768), both with the avatar moving.
- **Cost of failure.** Dangers retries are cheap (3-4 s). The offerings quit mislabelling (T:431) and the standards quit (T:50) cost no replayed work in the trace. No restarts, reloads or menu use.
- **Transfer.** Using the lector helper in offerings after learning it in the first click is the only clear transfer. Dodge discovery in Apep did not carry from any earlier fight.

## 5. Likely game issues

| # | Issue | Kind | Evidence | Confidence | Follow-up |
|---|---|---|---|---|---|
| 1 | Apep too hard for a first-time player: no external win in 17 attempts, author won 1 of 2 | Difficulty / execution | T:1174-1579 | Moderate-high | Log wave size, hit window and miss reason. Retest after the easier Apep. To split guidance from execution: if the player hops and thrusts at sensible moments and still misses, it is execution. If they thrust on large waves or never hop, it is guidance |
| 2 | Hop controls found only at attempt 42; heavy dodge use afterwards | Guidance (control discovery) | T:1176-1209, 1263-1411 | Moderate | Ask when they learned of the hop. Show the control line in the fight |
| 3 | Offerings placement mark not seen; helper carried the whole rite | Cue legibility | T:174-429; notes | Moderate-high | Strengthen the mark, then compare the sorting phase length |
| 4 | Table rite completes but the attempt is logged `quit`; goose step counts as the only "win" | Possible logging defect | T:430-431, 717 | High on labelling | Check outcome attribution for multi-rite puzzles |
| 5 | Plumes: 11 taps before a drag | Input convention not signalled | T:121-154 | Moderate | Hint or glow on press-drag. Ask what P01 expected a click to do |
| 6 | No sprint; about 30 s level crossings | Pacing | T:765-767, notes | Moderate-high | Retest with sprint; log sprint use |
| 7 | Dangers fights log no failure reason, no feedback key shown, no Heka (shift) use, no move or turn keys | Telemetry gap | whole Dangers visit | High | Log feedback keys, shift, turn and move |
| 8 | Standards hint step 0 repeated what the player had done; step 1 reused as a reference list | Guidance | T:453-459, 508-535 | Moderate | Review the step order, offer a journal pointer |
| 9 | e32 took 11 failures to pass | Difficulty or guidance | T:826-984 | Moderate | Log shift use to separate "found Heka" from "outlasted" |

**Highest-priority follow-up.** Apep (issue 1, with 2). Add per-wave logging, then run it with an unfamiliar player and the author staying silent. A guidance problem looks like thrusts on large waves, no hops, or a hop discovered late. An execution problem looks like hops and thrusts used sensibly, thrusts within about a quarter second of the window, and hits missing anyway.

## 6. Questions for the next playtest

1. When did you first know you could hop back in Apep, and how?
2. In Apep, how did you decide whether to thrust or hop? What did you see just before a miss?
3. What did you expect clicking the plumes would do (T:121-154)?
4. In offerings, what did clicking the priest tell you? Did you see any marks on the table?
5. Which feedback lines on screen did you read when a fight ended?
6. During the 4.5 min before the first Dangers fight, what were you doing, and who said what?
7. Did you know about holding shift for the red crocodiles, and when did you find it?
8. Which parts felt too slow (walking) or too quick?

**Events to add.** `feedback_shown` with key, wave result per thrust in e39, `shift` and turn and move key use, sprint use, the outcome for a rite that completes inside an attempt, a `coach_note` marker the author can press, and the instruction text version shown.

## 7. Limits of the evidence

- One player, one session. Not a trend.
- Thrust counts cannot establish wave hits (summary limit).
- The "wait before live" of 0.8 s is the same in every Dangers attempt to within a few ms (for example T:822-823, 830-831, 1174-1175). That is too uniform for a human key press, so it cannot show instruction reading. The 14.2 s wait on the haul (T:27-29) is the only real wait.
- A description event is a click, not proof of reading. Level finish and elapsed time cannot show first exposure.
- Coaching times are unrecorded. I cannot tell whether a given Hint press or pause was player or author. The journal had no events in the whole trace, but I did not check whether the journal button was reachable in each visit.
- I could not confirm from the JSON that a Hint button existed in the Dangers HUD.
- e38 (ankh and sail): 10 alternating clicks in 3.5 s (T:1161-1170, at about 0.4 s spacing, trace_moments burst). The trace does not say which item was taken, so I cannot say whether this was dithering, testing or irritation. I list it as unknown.
- Not read: game scripts, other telemetry, the Playtest Log, the decision log, Notion.

## 8. What the baseline gave, and what I add

`trace_summary.py` (with `--author-attempt` 61 and 62) and `trace_moments.py` supplied attempt counts, durations, controls, drag results, bursts, idle gaps and reading before first attempts. I added the reading of lines around each moment, the hypotheses, and the comparison with the notes. I hand-computed the walking speed from position samples and the `lector_priest` click count. I did not support any claim about which feedback text appeared, the player's use of shift, or what the coaching said.
