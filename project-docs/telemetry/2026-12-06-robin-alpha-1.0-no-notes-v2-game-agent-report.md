# Playtest report: Robin session, alpha 1.0, no observer notes (v2)

Model: Sonnet 5.5 (claude-sonnet-5-5). No subagents were used.
Citation form: T1 = `robin-totenbuch-trace-c5c0bf6e42d715724e9bd6a2.jsonl`, T2 = `...d02901109ef3c4f0096a16d7.jsonl`, T3 = `...dc4734b4c0ecc65c10b23937.jsonl`, then `:line`. "Observed" means a trace line or data file shows it. "Interpretation" is my reading and may be wrong.

## 1. Run basis

- **Runs.** Three traces, one build (`592746abf...`, clean tree, web launch, no dev args). The first covers Prologue then Procession then the start of Dangers (T1:1-1403). The second covers Dangers then the start of Survival (T2:1-1732). The third covers Survival (T3:1-849).
- **Chaining.** Observed: each header's `restored` list grows (`[]`, then prologue and procession, then those plus dangers). The start times are 16:34:05Z, 17:11:17Z and 17:52:13Z, and each trace ends about when the next begins. Interpretation: one continuous sitting of about 98 minutes, with the page reloaded between levels. The reload is not recorded as a cause.
- **Completeness.** All three end with `terminal: download` (T1:1403, T2:1732, T3:849). Prologue, Procession, Dangers and Survival each have a `level_finish` (T1:194, T1:1393, T2:1709, T3:846). This is a complete play-through, not diagnostic.
- **Unknown.** Consent, coaching, who played, why anyone restarted or reloaded, and prior exposure are all unknown. There are no observer notes, no author attempts, and no summary `--author-attempt` flags. Player is assumed to be one person; the traces do not say.

## 2. The session in a paragraph

The Prologue went briskly (9 rites, one failed Balance round, T1:92). Procession was where the session dragged: Offerings took six attempts, and the first five were quits. The player then pressed Restart after a 256 s attempt (T1:818) and rebuilt the table in another 245 s. Standards stalled early (T1:349) and was solved in 20 s only after the Offerings win. Dangers was the long grind. Snake e37 took 32 attempts, and Apep e39 included a 321 s endless attempt. Survival went smoothly except spell 59. That water-line puzzle took about 8 minutes, produced 17 zero-length attempts, and drew 3 Hint presses that all returned the same generic walking tip. The player was probably most engaged in the reading-heavy walks (21 descriptions before the first Procession action, 31 in Survival). They were probably most frustrated at e37, e39 and 59, though the pace data shows persistence more than anger.

## 3. Moments that explain the session

### 3.1 Dangers e37, 31 failures then a win (T2:339-1012; summary rows attempts 12-51)

**Observed.**
- 32 attempts, each 11-22 s (median 12.8 s early, 15.2 s late).
- The wait before live fell from 6.2 s to 1-3 s, so retries were near-instant (moments rows attempts 12-51).
- Controls per attempt stayed at about 3-7 thrusts and 1-3 turns.
- No hint request and no journal open in the whole Dangers visit (T2:3-1710). Before the first e37 attempt there were 0 descriptions (moments, T2:323-324).
- Thrust timing differs between a failing and the winning attempt. In attempt 50 thrusts land 0.4 s apart (T2:998-999, `elapsed` 1461309 then 1461701). In the winning attempt 51 they are spaced about 3.0-3.8 s (T2:1006, 1007, 1009-1011).
- Only attempts 50 and 51 were read at this level; the 30 between were not.

**Why it may have happened (ranked).**
1. **Timing legibility or execution.** The player knows to thrust (every attempt thrusts) but cannot read when the snake springs. Evidence for: constant control mix across 31 fails; the winning attempt shows slower, spaced thrusts. Evidence against: I only read two attempts, so I cannot say the change was gradual or sudden. If true, the thrust spacing would shrink steadily across the failures.
2. **Guidance.** The signs above the snakes, which the hint ladder (`dangers.e37` hints: "the one that flashes red marks the snake about to attack") and the `provoked` feedback depend on, were never connected. Evidence for: zero reading and zero hints. Evidence against: the player did eventually win without a hint, so the information was reachable.
3. **Luck.** The win may be a lucky spring. Weakest, since the thrust rhythm changed.

**What the player may have felt (interpretation).** Probably determined and a little mechanical. Retries got faster and attempt length never shrank, with no burst clicking, so there is little sign of anger. Fatigue is plausible after 32 tries.

**What it says about the game (interpretation).** A spike from execution or legibility, medium confidence. The game gave no nudge after 31 failures. The hint ladder exists in `puzzles.json` but was never opened, and whether the Hint button is shown in Dangers is not verified from the trace (it is clicked in Survival, T3:631).

**How to check.** Log which feedback line was shown at each failure (`provoked`, `mistimed_thrust`, `wrong_direction`), whether the flash sign was lit at the thrust, and ask the player what they were watching.

### 3.2 Dangers e39 (Apep): a 321 s attempt, then a 3-thrust win (T2:1022-1450, 1456-1544, 1702-1708)

**Observed.**
- Attempt 52 is marked `endless:true` and ends `quit` with 29 successful actions. It has 370 thrusts, 27 dodges and 27 advances in 321 s (T2:1450). It was left with Esc/quit after 5 min.
- Attempts 53 (12 s, thrust x5 only, T2:1456-1465), 54 (119 s) and 55 (63 s) are failures.
- The player then left e39 (T2:1546-1549), won e41 on the second try (T2:1582, 1609) and e40 on the fifth (T2:1700), and returned to e39.
- Attempt 63 is a win after 3 thrusts and 6.7 s (T2:1705-1708).

**Why (ranked).**
1. **A hidden state or alternative win condition.** The 3-thrust win looks nothing like the earlier failures. Possible causes: a `life_score` carried over, a mode change, or an assist. Evidence for: the trace shows no assist event and no hint, yet the attempt needs far fewer actions. Evidence against: I cannot see game scripts, so I do not know the rule. Unknown. A log field for the win reason would settle it.
2. **Insight.** The player learned from the endless attempt (dodge on big waves, `lesson_large` feedback) and from switching puzzles. Against: three thrusts is too few to fight a long serpent by any reading I can verify.
3. **Practice then real fight.** The endless attempt was a practice mode and the later attempts were real.

**Felt (interpretation).** 5 minutes mashing is probably exploratory and absorbed rather than angry. The move to e40 and e41 looks like a deliberate break from a hard fight.

**Says about the game (interpretation).** Possible defect or unexplained difficulty step. Confidence low.

**Check.** Log the mode (endless, lesson, real) and the win reason, and ask the player what happened at the win.

### 3.3 Procession Offerings and the Restart (T1:388-1100)

**Observed.**
- Attempt 14 (5.9 s): two items dropped on the floor, then quit (T1:395-399).
- Attempt 15 (57 s): 25 drags, all `parked` on the shelf, clearing the whole pile (T1:405-481).
- Attempts 16-17 are short (11 s, 6 s).
- Attempt 18 (256 s, T1:510-813): 101 puzzle clicks, `dropped x53, placed x24, parked x22, toppled x1`. The lector was clicked only once in each of attempts 17 and 18 (T1:509, 512).
- Restart pressed 45 s after attempt 18 ended (T1:813-818). Avatar was walking meanwhile (T1:814-817).
- After the restart the haul (T1:824-841) and bulls (T1:1153-1162) were played again, even though `rite_complete` fired for both (T1:820-821).
- Attempt 21 (245 s, T1:848-1100): `parked x48, placed x26, toppled x1`, and 17 lector clicks (T1:870, 952-1089). It won.

**Why the long, failing attempts (ranked).**
1. **Mental model: the table needs a build order the player had to discover by experiment.** `missing_support` ("Place the lower offerings first") and the lector's "next offering" are the guidance. The pattern (park all, then place, drop, place) matches trial-and-error stacking. For: 53 drops, parks, and a topple. Against: attempt 21 has the same drag mix but a win, so the difference is the lector.
2. **In-world helper under-used until late.** The instruction text says "I can help you if you get lost". The lector was clicked once, twice, then 17 times. The win came with heavy use. Interpretation: the helper was found and used as help but late, and the first uses may not have been read as a repeating hint.
3. **Execution of drags.** Many drops landed on the floor (`dropped`), which looks like a drop that did not find a target, though it may also be gravity or topple.

**Why the Restart (ranked, unknown).** (a) Table state was stuck or toppled (`toppled x1` in attempts 18 and 21; against: no direct evidence). (b) Wanted a clean reset after 4 min. (c) Misclick on the HUD (against: 45 s of deliberate walking first). The cost was the offering table's progress (perhaps nearly done: 24 placements in attempt 18) plus the replayed haul and bulls. The haul replay cost 12.5 s and bulls 3.4 s. Whether the game actually restored them as done is unclear: `rite_complete` fired but both were re-won. That may be a defect or intended rite behaviour.

**Felt (interpretation).** Probably frustrated and fatigued, then relieved. Five quits, a 4-minute attempt, then a Restart is a strong morale signal. The win after the lector was probably satisfying.

**Says about the game.** Guidance problem (the helper's role is unclear early) and state-loss cost (Restart throws away unfinished puzzles but replays finished rites). Medium confidence.

**Check.** Ask why Restart was pressed and what the player thought the lector did. Log the `rite_complete` handling on restart.

### 3.4 Procession Standards (T1:283-349, 843-845, 1103-1137, 1170-1250)

**Observed.**
- Attempt 11 (78 s): 16 clicks, `restored x15`, then 33 s with no events and the avatar still, then quit (T1:348-349). Many "restored" rows have identical start and end within 100 ms, which are clicks that read a description, not real drags (as in T1:1106-1136).
- Attempts 20, 22 and 24 ended in quits. Attempt 22 started with a 21 s wait before the first click (T1:1104-1105) and ended with eight clicks and no placement progress.
- Attempt 24: 9 placements in 20 s, then quit (T1:1170-1208).
- Attempt 25 won in 20.6 s with 6 placements (T1:1215-1250), directly after the Offerings win, and the journal was opened right after (T1:1252).

**Why (ranked).**
1. **The ordering information lives elsewhere.** The instruction says only "Drag each standard to its rightful place". The first hint says the lector "stands beyond the offering table. Click him and watch", and the stuck feedback says "maybe going forth is the answer." The order seems to be learned from the lector or later. Evidence for: win right after 17 lector clicks. Against: not proven the lector gave the order.
2. **Brute-force without a rule.** The first probes pick up each standard in order and return it, which looks like reading and testing the pieces.
3. **Fatigue.** Attempt 24 (9 placements, quit) could be a hasty, low-care try.

**Says about the game (interpretation).** Guidance missing at the puzzle itself (no pointer to where the order comes from), and a dependency across puzzles that the player did not know. Medium confidence. The player never pressed Hint (T1:3-1394: 0 requests).

### 3.5 Survival spell 59 (T3:432-838)

**Observed.**
- Starting at T3:432, 22 attempts and about 8.4 minutes (629 s to 1133 s). 17 attempts are `canceled` with 0 ms (T3:453, 508, 531, ... 815) and four are `quit` after 2-7 s.
- Entry is via a click on `spell59_caption_1071`. Attempts 8, 10, 11, 26 and 29 waited about 9.3 s before going live (T3:436, 465, 496, 824).
- Click bursts on that caption: 8, 8, 7, 6 and 5 clicks about 0.2 s apart (T3:697-785, 796-809). Seven clicks on the tree (T3:730-759).
- There is no `instructions` entry for survival.59 in `puzzles.json`, only a `pattern` feedback string. Its hint phases are empty.
- Hint pressed three times (T3:631-633, 659-661, 662-664). Each delivery is `survival.explore` ("Walk with [←] [→] or click the papyrus. Click a glowing figure to look."), which does not mention the puzzle.
- Between hints the player revisited earlier spells (52, 53, 54, 55, 57, 58) and read captions (T3:625-658). The walk position fell from 4202 to 1595 (T3:636, 666).
- The win: `mw2, mw3` then `mw2, mw4` then `mw2, mw5, mw6, mw1, mw3, mw4` (T3:826-837). The first line is always `mw2`.

**Why (ranked).**
1. **Entry and start unclear.** There is no instruction screen, a fixed 9.3 s lead-in, and a click on the same caption toggles the attempt on and off. The 17 zero-length attempts and the caption bursts fit repeated opening and cancelling by a player who did not know how to start. Against: some bursts were during a live attempt (T3:697-785, attempt 26).
2. **Cue found but not usable.** The blink and tree-play cues exist (per the project notes, not read in the trace). The first click on `mw2` every time suggests the player saw the first line. The remaining order was found by prefix trial: 3 wrong, 4 wrong, 5 right. That is not evidence they could see or remember the full order.
3. **Hint gave nothing.** The three Hint presses show the player knew help existed and wanted it. The generic walking message may have read as "no help here". This is a game gap, not player failure.

**Felt (interpretation).** Probably confused first, then frustrated: rapid repeated clicks and three Hint presses within 42 s. The win was probably a relief.

**Says about the game.** Guidance missing and a possible input defect (toggle on repeated clicks). High confidence for the missing instruction and ladder (data file), medium for the toggle.

**Check.** Log which line each click lit and whether the blink was visible. Ask the player what they thought the caption click did, and what they expected the Hint button to say.

### 3.6 Survival 45 and the early Survival run (T3:101-182; T2:1711-1730)

**Observed.** 31 descriptions and 1 journal open before the first attempt (T3:4-73, 42-44). The player waited 10.0 s, then clicked the mummy 78 times in two bursts about 150 ms apart (T3:105-181) and won in 13.3 s, which matches the instruction "Tap [space] fast". At the end of the second trace the player clicked Survival's door, got a 0 ms canceled attempt (T2:1723-1725), pressed Pause, then Menu (T2:1728-1730), and a new run began (T3:1). **Interpretation:** the instructions were read and followed; the burst is intended play, not anger. The menu exit after a 50 s idle on the start screen (T2:1711-1712) suggests a break or deliberate reload.

## 4. Patterns across the session

1. **Reading.** Heavy reading when entering a level (21 descriptions before Procession's first action, 31 in Survival, 13 in Prologue Beards) and little in Dangers. First attempts at e37, e39, e40 and e41 had 0 descriptions (moments, T2:323, 1013, 1545, 1550). The journal was opened only 7 times: 5 in the Prologue (T1:8, 27, 39, 134, 161), once in Procession (T1:1252) and 2 in Survival (T3:42, 498). Interpretation: information is read at arrival, not at the moment of need. When stuck the player re-read captions (T3:625-658) rather than the journal.
2. **Help-seeking.** 3 Hint presses in total, all in Survival 59, all generic. The in-world lector helper was used heavily only once (17 clicks). Other puzzles with ladders (standards, offerings, e37) had no hint use. I could not verify the Hint button was visible in Procession or Dangers.
3. **Persistence and retry.** Failure was met with immediate retry (waits of 1-3 s in e37), not quitting. Quits occurred in Procession, where the exit was an Esc from a puzzle that could be picked up again. Leaving one puzzle for another was used in Procession (standards to bulls to offerings) and in Dangers (e39 to e40 and e41). Both are plausible deliberate breaks and each preceded a win.
4. **Mental model.** Early drag puzzles: place into target, snap-back on a wrong target (Prologue swap: restored x3 then placed, T1:11-32). The standards probing and the parking of all offerings show a "clear everything first" strategy. The click-follow versus drag controls differ per puzzle and caused no visible confusion.
5. **Learning curve.** Prologue wins are fast and mostly first-try (balance one fail). Dangers: e32 took 8 attempts, e35 5, e37 32. Attempts do not get shorter, so the improvement is not execution speed. Insight or timing change is more plausible for e37.
6. **Transfer.** Survival's instruction-led games (45, 50, 52, 53, 57) were won in 1-2 attempts each. Spell 59, with no instruction, is the only one that broke the pattern. Interpretation: the instruction style works, and 59 lacks it.
7. **Delight.** Reading every figure on arrival and the 7 clicks on the offering stand (T1:1138-1144) and 5 on the sun (T1:1340-1344) look like curiosity. Whether they were delight or a search for the next step is unknown.
8. **Breaks.** Idle gaps of 30-50 s occur between attempts with the avatar moving (T1:399-404, 813-818, 1148-1153; T2:395-400, 1012-1018, 1465-1468), so they look like walking between puzzles. The one gap with the avatar still (T1:348-349, 33 s) and the 50 s on Survival's start screen (T2:1711-1712) are more likely thinking or looking away. Unknown.

## 5. Likely game issues

| Issue | Kind | Evidence | Confidence | Follow-up |
|---|---|---|---|---|
| Survival 59 has no instruction, empty hint ladder, and Hint returns the generic `survival.explore` | Guidance missing | T3:631-664; `survival/puzzles.json` 137-144; 22 attempts, 17 canceled | High (data) | Add instruction and ladder; log feedback shown. Separates guidance from execution: does the player reach the first `mw2` click within 10 s of start? |
| Caption click toggles 59 on and off; fixed 9.3 s lead-in | Input or flow defect | T3:432-566, 697-809 | Medium | Screen recording; log click response |
| e37 snake: 31 failures, no hint or reading | Legibility or difficulty | T2:339-1012 | Medium | Log the flash-sign state at each thrust and the feedback key. Execution if thrusts follow the sign but miss the window; guidance if thrusts ignore the sign |
| e39 win in 3 thrusts after a 321 s endless attempt | Unexplained state or defect | T2:1450, 1705-1708 | Low | Log mode and win reason |
| Standards ordering info is outside the puzzle | Guidance, cross-puzzle dependency | T1:283-349 vs 1215-1250; ladder text in `procession/puzzles.json` | Medium | Ask what the player thought the order depended on |
| Offerings: lector helper under-used early; Restart discards unfinished work and replays finished rites | Guidance and state loss | T1:509-513, 818-841, 952-1089 | Medium | Ask why Restart; log `rite_complete` handling on restart |
| No game nudge after long failing runs | Pacing and support | 31 failures at e37; 5 quits at offerings | Medium | Consider an auto-offer after N failures; decision is the author's |

## 6. Questions for the next playtest

- At spell 59, what did you think clicking the caption did? What did you expect from Hint?
- At e37, what were you watching to decide when to thrust? Could you see the signs flash?
- What happened at the e39 win that was different from the earlier tries? Was the 5-minute attempt practice or a fight?
- Why Restart at Procession? Was the table stuck?
- Where did you think the standards' order came from, and what did the lector tell you?
- Did you see a Hint button in Procession and Dangers? Why not use it?
- Log: feedback key shown on each failure, hint level delivered, flash-sign state at thrust, e39 mode and win reason, restart reason.

## 7. Limits of the evidence

- One player, one sitting. No observer notes. Consent, coaching, identity and prior exposure are unknown and not inferred.
- Thrust counts do not show wave hits at e39; durations are time in an attempt, not stalls. A description event is a click, not proof of reading. The trace does not carry on-screen text, sound, or the player's face and speech.
- I did not read the attempts between those cited for e37, nor most of the Prologue and Dangers e31-e36 lines. I read no game scripts, the Playtest Log, the decision log, or any other report. I read `procession`, `dangers` and `survival` `puzzles.json` and one `messages` line set; I did not read registry or journal entries, so claims about glows and blink cues come from `AGENTS.md`-free data and are marked as interpretation.
- I do not know the Hint button's visibility outside Survival.

## 8. Scripted baseline and what I added

`trace_summary.py` and `trace_moments.py` gave the attempt list, durations, outcomes, click bursts, idle gaps and the reading counts, which I quote as "summary" or "moments". I added the line-level reading of the Restart, the offerings and standards drags, the 59 click sequence, the hint payload and the e37/e39 timing, plus all the hypotheses, which are interpretations. Claims I could not support: why the player restarted, why e39 was won in 3 thrusts, whether the lector gave the standards order, and whether the 59 blink cue was seen.
