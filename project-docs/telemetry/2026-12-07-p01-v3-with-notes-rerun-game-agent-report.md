# Playtest report: P01, run faec2d6d-b8ba-48a3-a4ba-f3981d1c633e (with observer notes)

Analyst model: Sonnet 5.5 (claude-sonnet-5-5). No subagents were spawned. Trace citations are T:<line> in `project-docs/telemetry/playtraces/p01-totenbuch-trace-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl`. "Observed" means a trace line or data file shows it. "Interpretation" is my reading and may be wrong.

## 1. Run basis

- **Run and build.** Run `faec2d6d-...`, trace format 1, commit `96d6883...` with uncommitted changes ("dirty", T:1). `unlock_all` is true (T:1), so the debug build had every level selectable. The `restored` list (prologue, doors, procession, dangers) comes from the author's own save, not from P01's progress (observer account).
- **Completeness.** The session ends with `window_close` (T:1583-1584), so there is a terminal event. P01 and the author both finished Procession (T:793) and Dangers (T:1580). Survival was opened (T:1582) and left 105 s later with no events. The 98 s before the first click (T:1-2) and the 269 s between Dangers `visit_open` and the first click (T:795-796) are unexplained and have no events inside them.
- **Diagnostic only?** No. There are no development arguments (`dev_args` false). The trace records no debug shortcuts. The build ran from a dirty tree with six pre-session edits and was not the committed 2564abd (observer account).
- **Who played.** The summary labels attempts 61 and 62 as author takeover (T:1549-1579). I report them separately. P01's attempts are 1-60.
- **Consent and notes.** Consent was verbal, from the observer account. The trace cannot show it. I did not read the playtest log, as instructed. The observer notes are the account the author supplied, and I treat them as the author's recollection.
- **Coaching.** The author coached in Standards, in the goose step of Offerings, at the start of Haul, during table assembly, on the ass's head and when to spear it (E40), and on the snake order. The times are unrecorded. Every result in those puzzles is therefore partly the game's guidance and partly the author's.

## 2. The session in a paragraph

P01 played about 46 minutes of trace time (T:1-1584). Procession took about 17 minutes (104-1125 s). Dangers took about 26 minutes (1125-2693 s), of which 269 s sat idle on the opening screen. In Procession, Haul, Water and Opening of the Mouth were won on the first attempt. Bulls took a second attempt. Standards and the Offerings table took the effort: 237 s on the table and 104 s on the second Standards attempt, which needed the Hint button four times. The goose step was abandoned and finished 5.5 minutes later. In Dangers, E31, E33, E36, E37, E40 and E41 fell in two to five tries. E32 took 12 attempts and E35 took 7, both with failures only a few seconds long and retries about 8-10 s apart. Apep (E39) took 17 of P01's attempts (T:1181-1547). P01 left it once after attempt 51 to do E40 and E41, then came back, and the author took over (T:1549-1579). The most probable frustration is at E39. It shows as persistence, not as click bursts. Procession's long walks, which P01 asked to shorten, are a second, weaker drag.

## 3. Moments that explain the session

### 3.1 Apep (E39): 17 failed attempts, then an author win (highest priority)

**Observed.**
- P01's 17 attempts are T:1174-1181 (attempt 39) through attempt 51 (T:1411), then a detour, then 57-60 (T:1485, 1498, 1524, 1547). Active time totals 348 s. Each attempt lasted 8-56 s.
- Attempts 39-41 contain thrusts only (T:1176-1180, 1187-1193, 1200-1202). The first `dodge`/`advance` appears in attempt 42 (T:1209-1210).
- From attempt 42 on, every `dodge` is followed by exactly one `advance`.
- Attempt 45 is the longest (56.5 s, T:1261-1298): 14 dodge/advance pairs and 7 thrusts. Hops lasted 5.6, 4.5, 4.6, 7.9 s and so on (T:1266-1267, 1270-1271, 1283-1284).
- Attempt 60 (T:1526-1547) held a hop for 7.3 s (T:1535-1536) and then 14.6 s (T:1541-1542), and thrust within 0.1-0.4 s of each return.
- `trace_moments.py` gives median duration 13.1 s (first half) then 21.2 s (second half) and median input gap 1.3 s then 0.8 s.
- Retries come 4-10 s after each failure. There are no sub-second restarts and no click bursts near E39. The only two bursts in the trace are `ankh38`/`sail38` (T:1161-1170) and `mouth_adze` (T:677-681).
- Before attempts 39-43, P01 clicked the `e39` figure (T:1171, 1182, 1195, 1204, 1220). No `e39` description appears after T:1221. The `e39` description reads "Apep saunters leglessly across the road." and carries no rule.
- There is no hint request anywhere in Dangers (hint requests are all T:509-535, in Procession).
- After attempt 51, P01 moved to E40 (T:1412) and E41 (T:1436), won both, and returned to E39 (attempt 57, T:1476-1485). Attempts 57 and 58 were thrust-heavy again (5 thrusts, 1 dodge each, 10 and 12 s).
- The author's attempt 61 (T:1549-1566) failed in 22.6 s with holds of 5.0 s and 4.0 s (T:1557-1558, 1560-1561). The author's attempt 62 (T:1568-1579) won in 7.4 s with 3 dodge/advance pairs and 3 thrusts. Its hops were 0.4, 0.3 and 0.9 s (T:1570-1576). That is the shortest and lowest-thrust E39 attempt in the session.

**Why it may have happened (ranked).**
1. **Execution and timing problem on a narrow window, with a legible rule.**
   - For: P01 found the dodge by attempt 42 and used it consistently. Late attempts last longer, and their inputs are faster. The failures cluster in the same 8-56 s range with no step change. The author, who knows the rules, lost attempt 61 in the same slow-hop style as P01 and then won with a different rhythm. The author's judgement is that the fight needs slowing down or a wider hit area (observer account).
   - Against: the trace logs no wave size, hit or miss, so this is not confirmed. A 3-thrust win could also be a lighter wave sequence.
   - I would expect: failing late attempts to contain some correct dodges and thrusts that still miss by a small margin. Per-wave logging would show this directly.
2. **Comprehension gap about big and small waves, not yet fixed by attempt 42.**
   - For: attempts 39-41 never dodged, even though the instructions in `puzzles.json` name the `[→]` hop. The descriptions P01 re-read (T:1172-1221) carry no rule. The Hint button was never used in Dangers. The only E39 hint is one `interpret` line, "Not every wave warrants a thrust. Dodge on big waves."
   - Against: P01 started dodging in attempt 42 without a logged hint. The author's coaching did not touch E39 (observer account).
3. **Interference from E40/E41 after the detour.**
   - For: attempts 57-58 look like attempts 39-41, thrust-heavy with one dodge, directly after two thrust-only fights.
   - Against: attempts 59-60 return to dodge-heavy play within two tries. This is weak and probably small.

**Frustration.** Yes, moderate (a guess from persistence, the detour at attempt 51, and the author's report that it was too hard). Not extreme: nothing fast or frantic, and P01 kept re-entering at a steady pace.

**What it says about the game.** Difficulty and ramp, with a possible mismatch between a rhythm fight and a puzzle-like "dodge on big waves" rule, plus no nudge from the game. Confidence in "too hard as shipped" is medium-high. Confidence in the specific cause (window width, wave legibility or speed) is low. The sail/ankh choice in E38 may also matter: the last click before E39 was on `sail38` (T:1170), and `dangers.breath_clue` says taking a breath could help. I cannot tell from the trace whether the sail was held or what it changes.

**How to check.** Log per wave: id, size (big or small), player action, result and feedback key shown. Also log the number of bites, whether the sail or ankh was held, and when a Hint was available. Then replay with a second player on a build with a slower or wider window.

### 3.2 Offerings table: 237 s with a helper used as the main guide

**Observed.**
- Attempt 5 (T:172-431) ran 237.6 s with 104 puzzle clicks. The lector priest (`lector_priest`) was clicked 28 times in T:174-423, first 4.6 s after the attempt opened (T:174). The other 3 of the 31 `lector_priest` clicks are T:445, 447 and 718.
- From about T:322, a priest click comes before nearly every placement. There are 25 placements in the attempt.
- P01 first moved most pieces onto the shelf (about 25 parks between T:183 and T:264), 76 s after the first priest click.
- The first placement is `t04` at T:280, 93 s after open. Before it, `t04` was dropped on the floor three times (T:268, 271, 274). Those drops landed 100-170 px left of and above the final spot (T:280). `t03` repeats this: a floor drop at T:284, then a placement at T:293 about 140 px from it.
- The table finished at T:430 (`rite_complete`), and the attempt is then logged as `quit` (T:431).
- After that, 25 placements took 140 s, about 5 s each.

**Why it may have happened (ranked).**
1. **The target was not visible, the hint said which piece but not where.** This matches the author's observation (P01 did not see the faint mark). The floor drops land beside the final spot. For: the priest click per piece, and the repeated near-misses. Against: the faint mark may have been visible and ignored; the trace cannot show the screen.
2. **Sort-first strategy took time and was not needed.** The instructions mention the shelf, and P01 shelved nearly everything at the start. Plausible, but I cannot rank it above (1).
3. **Round loaves look alike.** The author reports confusion. The trace has no evidence of wrong-piece drops except possible floor drops.

**Frustration.** Unclear to mild. There were no bursts and the later pace was steady, but the first piece took four tries and P01 left once and returned.

**What it says about the game.** Target legibility (the faint mark), and the helper gave the "which" without the "where". The helper works as a step-by-step guide. Confidence medium. The `quit` label on the successful table phase (T:430-431) is a logging ambiguity: reading "quit" as walk-away would be wrong here.

**How to check.** Add a log event for the shown feedback line and for any highlight. Ask P01 what the faint mark looked like on their screen.

### 3.3 Goose step: left, then solved in 10 s after 5.5 minutes

**Observed.** Attempt 6 (T:434-452, 21 s): P01 picked up the goose, dropped it on the floor (T:438), parked it on the shelf (T:441), dropped it again (T:444), then read `lector_priest` twice (T:446, 448), `offering_table` (T:449) and `man_with_a_water_jar` (T:451) and quit (T:452). Attempt 10 (T:708-717) began 5.5 minutes later (936 s against 603 s). It had one floor drop (T:712), then one drag held 7.9 s (T:714-715) ending on `goose_man`.

**Why it may have happened.**
1. **P01 treated the goose as a table piece.** The shelf and floor drops fit this. The goose step's instruction text ("He hands you the loaf...") and the hint (the man "holding something odd") are in `puzzles.json`, but I cannot say whether P01 saw them.
2. **The author's coaching in the goose step (observer account) made the second attempt easy.** I cannot place it in time. If the coaching came between attempts, the 10 s win says nothing about the guidance.
3. **Insight from the walk.** Possible. Nothing in T:453-707 touches the goose or its man.

**Frustration.** Unclear. Leaving it for other puzzles can be a break or a stuck state.

**Implication.** Guidance for the goose step, and sequencing. Low confidence because of the coaching.

### 3.4 Standards: clue 5,000 px from the poles, Hint used as a lookup

**Observed.**
- Attempt 2 (T:47-50) opened `pole7` and quit after 8.1 s with no inputs. P01 then walked far right and back (T:51-53, x 11069 → 14402 → 10970), clicked three bearers (T:54-59) and went on to Bulls.
- Attempt 7 (T:462-545, 103.9 s) came after P01 clicked `lector_with_plumes` three times (T:453, 456, 458), about 10 s apart. The position sample at T:455 shows x = 4443, and the first poles are around x = 9300-10400.
- During placement, P01 pressed Hint four times (T:508, 511, 526, 533). The first delivered step 0 (T:510). The next three delivered step 1 (T:513, 528, 535), the list "Jackal, ibis, falcon, bull, vulture, placenta, plumes, falcon". The last two pressings came between placements. P01 placed 14 pieces, with 3 restored.

**Interpretation.** The clue sits far from the poles, so the Hint button became a nearby copy of the order. Hint ladders are not meant to repeat, but step 1 repeated and was useful. P01 had clicked the lector before any hint, so either P01 or the author found it first (the author coached here). Frustration: no. The cost is the memory and walking load of the order. Confidence medium.

### 3.5 Bulls: repeated press-release on the plumes, one narrow target

**Observed.** In attempt 4 (T:99-167), the plumes were pressed and released in place 8 times (T:119-150, drags of 0.1-0.2 s with zero distance, all `restored`). Then two real drags (T:153-162) were `restored` on target `sacrifice`, the last ending at (7759, 335). The winning drag (T:165-166) ended at (7757, 306) on `plumed_ox`. Attempt 3 (T:61-97) was a 33 s exploration, quit and reopened 3.2 s later (T:98).

**Interpretation.** The zero-distance presses fit an expectation that a click picks something up. The two misses and the hit differ by about 30 px in y, which suggests a small drop zone on the ox's head. Frustration: no. Calf clicks (T:65-111) are logged but the calf turn is not visibly logged, so I cannot show how the calf was solved. Confidence medium-low.

### 3.6 E32 and E35: failures in a similar pattern, no stuck state

**Observed.** E32 had 11 failures (attempts 12-22, T:826-961), each 6-17 s, with retries about 8-10 s apart, then a win (T:984). E35 had 6 failures (T:1010-1072) with median gaps rising from 2.0 s to 2.8 s, then a win (T:1089, 43 s). E37 took 5 attempts (T:1113-1152). E32 and E37 are the levels with the Heka and snake clues, which the author says P01 worked out (observer account, with coaching on the snake order).

**Interpretation.** Gradual improvement fits execution learning more than a sudden insight. The slower inputs in E35 suggest a more careful pace. Frustration: unclear to mild.

## 4. Patterns across the session

- **Kind of player (interpretation).** An engaged reader and clicker who explores by clicking everything: eight descriptions before the first Haul (T:9-25) and a 14.2 s wait on the Haul instructions (T:27-29). P01 uses in-world helpers (the priest) as help, and uses the Hint button as a reference list. P01 persists through failures at a steady pace, and takes breaks by switching puzzles (goose, E39). P01 does not open the journal: the trace has no journal events and `trace_moments.py` shows 0 journal opens throughout.
- **Information use.** Reading is heavy in Procession and light in Dangers (0-2 descriptions before most fights). In Dangers the wait before the fight starts is a constant 0.7-0.9 s on every attempt (2.5 s once), so it says nothing about reading the instructions.
- **Mental model (interpretation).** Click to pick up (Bulls). Shelf everything first (Offerings). Dodge only after a few failed thrusts (E39).
- **Cue discovery.** The priest was found within 5 s. The faint mark was missed (observer). The lector with plumes was found before any hint.
- **Help-seeking.** The Hint button was used four times in Standards and zero times in Dangers. I could not establish from the JSON whether the button is active inside the Dangers minigame view. If it is, the E39 ladder has one `interpret` line and no `act` line.
- **Transfer.** Attempts 57-58 suggest some interference from the thrust-only E40 and E41 fights.
- **Frustration through the session.** No fast bursts and no instant restarts appear anywhere. Retry gaps were steady (4-10 s). The late attempts at E39 were longer and more varied than the early ones, so effort did not fall away.
- **Pacing.** Procession was mostly one-shot wins on the timing games and slow on the dragging games. Dangers was steadier but heavy on repeated fights. The 269 s idle at the start of Dangers (T:795-796) is unexplained.
- **Travel and the sprint suggestion.** `procession.start` and `procession.sprint` already tell the player to double-tap and hold to sprint. P01 still asked for a sprint. Position samples show a constant ~495 px/s in two consecutive 10 s samples (T:765-767, x 10696 → 5746 → 802). Other legs average 190-330 px/s (for example T:455-460, 4443 → 8287 in 20 s). The level spans about 14,400 px, so a full crossing at 495 px/s is about 28 s and 50-70 s at the slower pace. The stand and sun were collected near x = 11,000-13,000 and carried to Ra at x ≈ 600 (T:760-775). Interpretation: either P01 did not know or find the sprint, or sprint is too slow for the length. I cannot tell which 495 px/s is, since the trace has no sprint event. Check: log sprint state and ask whether P01 saw the message.
- **Defects and ambiguities.**
  - Attempt 5 ends as `quit` after `rite_complete` (T:430-431).
  - The constant 0.8 s wait in Dangers.
  - No wave-level or calf-turn logging.
  - No `rite_complete` events for Dangers (it uses `level_finish` at T:1580).
- **Effect of coaching on the trace.** Coaching times are unrecorded, so I cannot separate P01's own learning from the author's help. A quick win (goose, E40) after coaching is not evidence about the game text. The failing, uncoached stretch at E39 is the cleanest signal in the session.

## 5. Likely game issues

| Priority | Issue | Kind | Evidence | Confidence | Follow-up and what would separate causes |
|---|---|---|---|---|---|
| 1 | Apep needs too many tries | Difficulty, execution, or rule legibility | T:1174-1547 (17 attempts); author win T:1568-1579 | Medium-high that it is hard, low on cause | Per-wave log. If big waves are dodged correctly and thrusts still miss, it is execution (widen window or slow). If big waves are thrusted, it is guidance (add an `act` hint, show wave size). |
| 2 | Offerings target not visible | Cue hard to see; helper says which, not where | T:174-423, T:268-293 | Medium | Screen recording, or ask P01. Check the faint mark's contrast. |
| 3 | Standards clue far from poles; hint used as a list | Guidance placement | T:453-459, T:508-535 | Medium | Observe whether the order is remembered without the Hint. |
| 4 | Goose step | Guidance or coaching confound | T:434-452, 708-717 | Low | Replay without coaching. |
| 5 | Travel length, sprint not used or not found | Pacing, discoverability | T:765-767, `procession.start` | Low-medium | Log sprint and ask whether the message was seen. |
| 6 | Bulls plumes target and click-to-pick expectation | Input, target size | T:119-166 | Medium-low | Check the drop zone around the ox's head. |
| 7 | Logging gaps and ambiguous outcomes | Telemetry | T:431, no wave or calf data | High | Add fields before the next session. |

## 6. Questions for the next playtest

1. At Apep, which waves looked big to you, and how did you tell? What did you think failing meant?
2. Did you take the sail or the ankh before Apep, and did it change anything?
3. Did you read the instruction screens in Dangers, or press [enter] straight away?
4. Offerings: what did you see where a piece goes? What did the lector tell you?
5. Did you see the sprint message? Why did you want a sprint button?
6. Goose step: when did you realise the goose goes to the man? Was that your own idea?
7. Would you open the journal? Did you know it existed?
8. Events the game should log: per-wave result, feedback key shown, hint button availability per puzzle, sprint state, calf turn, and when coaching starts (a manual marker).

## 7. Limits of the evidence

- One player, one session. This is not a trend.
- The trace cannot show wave hits at E39 (thrust counts are not successes), what was on screen, which feedback text appeared, or what P01 understood. A description event is a click, not proof of reading.
- The coaching times are unrecorded. Results in Standards, the goose step, E40 and the snakes are confounded.
- The save, the debug build and the dirty tree mean the build differs from the committed one. The author's 61 and 62 are two attempts and show nothing about P01's skill.
- I did not read game scripts, the playtest log, the decision log, other reports or Notion. I read the trace, `procession/puzzles.json`, `dangers/puzzles.json`, and the `procession` and `dangers` registry entries I grepped.
- I count some things by hand: priest clicks (28) by a Grep over the listed lines, and hop durations by differencing `elapsed_ms` in the lines cited.

## 8. Scripted baseline and what I added

`trace_summary.py` supplied the run label, the 62-attempt list and its author-takeover labels, the four hint events and the visit table. `trace_moments.py` supplied the per-attempt control counts, the E39 trends, the burst and idle tables and the reading-before-first-attempt counts. It does not accept `--author-attempt`; my first call with those flags failed and I re-ran it without them, so author attempts are marked from the summary and the task text. I added the readings of the E39 hop pattern, the priest-as-guide sequence, the Bulls press-release pattern, the position-sample speeds, the hypotheses and the questions. I could not support any claim about what P01 thought, what the screen showed, or whether sprint was used.
