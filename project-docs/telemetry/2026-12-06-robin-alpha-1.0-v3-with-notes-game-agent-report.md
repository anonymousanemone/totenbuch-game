# Robin alpha 1.0, session report (with observer notes)

Model: claude-sonnet-5-5. Trace cites are T:<line>, with the file named by run: A = c5c0bf6e (prologue, procession, dangers start), B = d0290110 (dangers, survival start), C = dc4734b4 (survival). Lines are in the summary rows of `tools/trace_summary.py` and `tools/trace_moments.py` run once each. Durations I added by hand are marked.

## 1. Run basis
- Three chained traces (A, B, C `restored` lists), build 592746ab, clean tree, no dev args, web, mode play. A ends `download` at A:1403, B at B:1732, C at C:849. There is no `level_finish` for survival, so the session ended inside survival.
- Notes: observer notes supplied by the author. Verbal consent given. No coaching except verbal Survival 59 hints. One external player, no author attempts. Who she is beyond that is unknown.
- Survival's hint button delivered `survival.explore` three times (C:632-664). The observer says survival hints were not set up, so those are not a real ladder.

## 2. The session in a paragraph
The prologue went fast (about 7.5 min, one failed balance try). Procession dragged. The offering table took two long runs and one forced restart because the palm frond (t25) was lost. The standards were solved quickly once the lector was clicked. Dangers was the long fight: e37 took 32 attempts and e39 had a 321 s endless attempt. The pace of retries (instant restarts, falling instruction-wait times) and the notes ("dangers rage") put her frustration peak in dangers, mainly e37 and e39. Survival ran smoothly except for 59, which took 29 attempt rows and the observer's spoken hints before she won. She seems an observant, reading, Egypt-literate player who gets annoyed by timing and hidden-state fights.

## 3. Moments that explain the session

### 3.1 e37, two Merety snakes (B:324-1012; 32 attempts, 31 failures, 481 s of attempt time by summary)
- Observed: attempts of 11-22 s with 3-7 thrusts and 1-6 turns each. Early gaps between inputs are 0.5 s (B:324-339); later they are 1.5-3.5 s (summary rows 84-122). The win (B:1003-1012) has 5 thrusts and 1 turn, which is inside the failures' range. After 6 failures she left for e32 (B:395-400, 50 s gap), then came back and failed 26 in a row with about 5 s between tries. `Waited before live` fell from 6.2 s to 1-3 s. By my hand sum, attempts 26-51 are about 6.6 min of attempt time. No `caption_e37` description anywhere (moments row 160), though the e37 hint ladder's first line says to read the captions. No hint requests in B (the button is not confirmed to exist in dangers).
- Why (ranked): (1) Execution/legibility: she knew the rule and slowed down, but the strike window is hard to see. Her own post-session comment says the sign tells you it is time but not exactly when. Evidence for: slower, more deliberate gaps and no change in thrust count; the win looks like the failures. Evidence against: none direct. (2) She did not use the captions or the flashing sign well early. Evidence for: no caption click. Against: she says she knew which snake attacks. (3) Luck in the win. Fits the win looking identical to the failures; would predict more wins in a long run, but there was one.
- Frustration: yes (retry pace, shrinking instruction reading, notes "i don't wanna do more crocodilessss").
- Game: cue timing too tight or unclear; difficulty spike; no nudge in 32 tries. Confidence medium-high.
- Check: log the hit/miss reason (`mistimed_thrust` vs `wrong_direction` vs `provoked`) per attempt and which feedback line showed; ask her what she watched (sign, snake body, sound).

### 3.2 e39, Apep with the ankh (B:1022-1450, 321 s, `endless`:true, 370 thrusts, 27 dodges)
- Observed: the attempt is flagged `endless` and ends in `quit`. Thrusts come about every 0.37 s (B:1030-1046), a mash. Before it she clicked `ankh38`, `sail38`, `ankh38` (B:1018-1020) after a 50 s gap. After the quit she clicked `ankh38`, `sail38` and `caption_e38` (B:1451-1454). Then attempts 53-55 failed (12 s, 119 s, 63 s). She switched to e40/e41 and came back to win e39 with 3 thrusts in 7.5 s (B:1702-1708).
- Why (ranked): (1) She took the life/ankh sign without reading, tired and angry after e37. Matches the observer ("didn't read... picked up the ankh and kept going") and the shorter clicks. The trace does not log which item she held, so this is not proved. (2) The mash was an attempt to out-grind an endless fight (she said as much). (3) A real game defect where "endless" gives no end. The notes say the `life_clue` line never appeared; I could not check whether it should have.
- The easy win after the break (3 thrusts) fits an insight change (the sail, plus dodging) rather than execution.
- Frustration: yes. Game: a state-dependent puzzle with no feedback for a long failing run; a fight that cannot be won on the wrong item. Confidence medium. Check: log the held item and the `life_clue`/`breath_clue` display; ask whether she read caption_e38 the first time.

### 3.3 Offering table and the lost palm frond (A:391-1100; attempts 14-18, 21)
- Observed: she clicked `t25` first (A:390, A:404), matching her comment that the frond looked out of place. She parked and dropped it (A:479-497; the last release `dropped` on the floor at x 6479) and never touched it again that visit. Attempt 18 ran 256 s with 101 clicks, 53 dropped, 24 placed and 22 parked. The last pieces were placed at A:770-812, then she quit (A:813), walked back for 45 s and clicked restart (A:818). Haul and bulls came back as complete (A:820-821). The second run's attempt 21 won in 245 s with only 2 dropped and the frond was placed last (A:1096-1099).
- Why: (1) A defect where the frond leaves play (observer: fell off the camera). The trace shows the frond released at the floor at A:497 and no later click, which fits it being unreachable; it cannot show that it went through the floor. (2) A hidden-state problem: she could not find it. Same evidence.
- The cost: roughly 4.3 min (256 s) thrown away plus the replay of goose and the table (by hand: about 12 min in total on the table). Frustration: probably yes (screenshot, 45 s walk, restart). Game: defect and a missing recovery path. Confidence high that this is a bug-class issue, medium on the cause. Check: a position log for pieces and a last-resort reset (the notes already suggest it).

### 3.4 Offering table, the lector and drag model (A:391-1100)
- Observed: the first priest click is A:488, 117 s after her first table click and after attempts 14-15 were quit. She clicked `lector_priest` 18 times in total (3 in the first visit, the rest in the second visit, including 6 clicks at A:952-972 between placements). The observer's note says she refused to click him. The trace shows she did, but late. Drops fell from 53 (attempt 18) to 2 (attempt 21).
- Why: she first treated him as a hint, then used him as a sequencer. The behaviour change after the restart is learning: gap between puzzle inputs stayed at 2.0-2.3 s but the wasted drops fell.
- Frustration: unclear to yes. Game: instructions say "I can help you if you get lost" but not that clicking him gives the next piece. The journal was not part of this (no journal open in the table's runs). Check: ask why she avoided him.

### 3.5 Standards (A:283-349, 843-1250)
- Observed: attempt 11 had 78 s, 16 puzzle clicks and 15 snap-backs (`restored`) with no `lector_with_plumes` click. Clicks on him came only in visit 3: A:1164, 1166 (before attempt 24), A:1210 (before attempt 25), A:1258. The win (attempt 25) took 20.6 s with 6 placed. She opened the journal at A:1252, 3 s after the win.
- Interpretation: trial and error until the lector (the `speaking` feedback) gave the answer; information used at the moment of need only after failing. Observer's per-piece glow note cannot be seen in the trace. Confidence medium. Game: the answer is clear once clicked but not signposted. The journal was opened after the win, which fits the observer ("add a line: you record the order in your journal").

### 3.6 Survival 59 (C:432-838; 22 rows, 17 canceled at 0 ms)
- Observed: 3 hint presses at C:632, 660, 663, all `survival.explore`. 55 non-puzzle clicks in attempt 26, with bursts of 5-16 clicks on `spell59_caption_1071` 0.15-0.25 s apart (C:696-785). Attempt 29 won with 10 puzzle clicks at 1.2 s gap (C:818-838).
- Interpretation: the rapid clicks on the caption suggest she aimed at the glowing line and hit the caption instead (input/legibility, matches "could not see the yellow"). The hint button did not help since the same text came back three times. The win came after the observer's spoken hints, so it is guided. Frustration: yes, probably (bursts, repeated cancels). Game: genre mismatch with the earlier action fights and a low-contrast cue. Check: the planned seated/zoom redesign and a hint ladder.

## 4. Patterns
- Waiting before live drops through dangers (e.g. 21.8 s at B:13, 1-3 s late), so instructions are read once and skipped later. Haul/water waits of 14 s and 22 s (A:245, A:1304) show she does read them when new.
- First-try wins on most one-off puzzles (haul, bulls second go, mouth, water, e36, survival 45/52/53/57). Struggles are timing (e32 7 fails, e33 3, e35 4, e37 31) and hidden state (frond, ankh).
- e33 shows the insight pattern: gaps of 0.4-0.5 s (B:102-128) become 3.8-4.2 s (B:134-154) before the win. e37 shows slowdown without a win.
- Journal: 5 opens in the prologue, 1 in procession (A:1252), 0 in dangers, 2 in survival (C:42, C:498). It is a reference opened once or twice, not used at the moment of need. Matches the notes.
- Swap (prologue): three snap-backs (A:18, 21, 23) when dropping a mummy 80-160 px from the other, then a drop within about 16 px worked (A:31). Fits the notes about imprecise placement. Beards: found without a failed drag (A:189-192), 14 s.
- Break for the interruption: A:399-404 (41 s, avatar still then moved) matches the "IRL pause". Long gaps near attempt end elsewhere (A:1148-1153, B:1465-1468, B:1711-1712 50 s) are plausibly walking or reading; avatar moved in most.
- Sprint tutorial skip, "hodling" typo, finish screen, ox rage: not visible in the trace.

## 5. Likely game issues (highest priority first)
| Issue | Kind | Evidence | Confidence | Follow-up |
|---|---|---|---|---|
| Frond lost / no recovery | Defect, state lost | A:497, 813-818 | High (bug class), medium (cause) | Log piece positions; reset if off camera |
| e37 strike window unclear | Cue legibility / difficulty | B:324-1012 | Med-high | Log feedback line and hit reason; ask what she watched |
| e39 wrong-item fight, endless, no life_clue seen | Guidance, state | B:1018-1022, 1450 | Medium | Log held item, clue display |
| Survival 59 line cue and hint not set | Cue, hint missing | C:632-664, 696-785 | Medium | Add ladder, redesign as planned |
| Offering helper not signposted; first drag model | Guidance | A:488, 405-813 | Medium | Ask why she avoided the lector |
| Journal not prompted | Guidance | journal counts above | Medium | Add the "record" line |
| Placement tolerance (mummies) | Input | A:18-31 | Medium | Widen target |
To separate guidance from execution: guidance if she says she did not know the rule; execution if she says she knew it and still missed. Highest priority is e37 (31 failures); do the same check at e39.

## 6. Questions for the next playtest
- e37: what did you watch for to strike, and when did you realise it was too late?
- e39: which item did you take and why; did you read the sign beside it?
- Offerings: why avoid the lector; what did you think the frond did?
- 59: what did you click on when the caption took the click?
- Log: item held, feedback line shown, frond position, hint ladder level.

## 7. Limits of the evidence
Thrust counts do not establish E39 hits. Elapsed time does not establish what she understood. A `description` event is a click, not reading. One player is not a trend. The frond's cause, the held item, the shown feedback lines, the lion beard, the sprint tutorial, per-piece glow and which water game the notes mean ("first/second water game" likely survival 57/59, unconfirmed) are not in the trace. Not read: any code, any other report or log, Notion. Survival's 22 rows of 59 were not read line by line; I relied on `trace_moments.py`. I read only a sample of A:11-33, 143-194, 386-530, 770-822, B:322-350, 995-1142 (partly), 1444-1458, 1700-1711, C:626-671. I counted e37 attempt-time (6.6 min) by hand.

## 8. Baseline versus additions
The two scripts give attempts, waits, drags, bursts, gaps and reading counts with line cites. I added the event reads, the frond identification from `level.json`, the checks against the observer notes (priest clicks happened; journal opens), and the interpretations above. I could not support the sprint skip, glow, beard on the lion, or the `life_clue` claim.
