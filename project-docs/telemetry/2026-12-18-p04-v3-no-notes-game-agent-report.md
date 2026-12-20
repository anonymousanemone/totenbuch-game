# Playtest report: P04, run bd4ffcfa1485415189ce64bc (2026-12-18)

Model: Sonnet 5.5 (claude-sonnet-5-5). No subagents were used. Citations are `T:<line>` in
`project-docs/telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl`.
Each claim is marked **Observed** (a trace line or data file shows it) or **Interpretation** (my reading, may be wrong).

## 1. Run basis

- **Observed.** Run `bd4ffcfa1485415189ce64bc`, build `96716e3` (clean tree), web launch, `dev_args:false`, `restored:[]` so one session (T:1). The trace ends with a `download` terminal event (T:4506), and `level_finish` fires for the prologue (T:397) and survival (T:4503). That is a complete play-through of prologue, procession, dangers and survival. Elapsed time is about 79 min (4,758,643 ms). There are 85 attempts across 5 visits: prologue T:3-398, procession T:399-1157, dangers T:1158-2802 (ended by the menu), dangers again T:2804-3273, survival T:3274-4504.
- **Observed.** There are no author attempts (empty list), so every attempt is treated as the external player P04.
- **Observed.** There are no observer notes for this session. I did not read the Playtest Log, the decision log, earlier reports or Notion. Consent, coaching, handoffs and whether there was more than one player are unknown (consent is undocumented). The summary header says "review consent and observer notes".
- This is a trace-only reading. No screen was recorded, and no spoken or written player comments are available.

## 2. The session in a paragraph

**Interpretation.** P04 is a persistent, exploratory reader who completed everything. They click almost every figure and caption, then use the Hint button heavily (about 43 requests in total). The prologue and procession went at a steady pace, with two long reading and hint stretches (swap, beards). Two stretches dragged: the procession "empty-armed goose bearer" rite, which took about 5 min and 6 identical hints, and the dangers e37 to e39 stretch. Dangers e39 (Apep) took 18 attempts and about 11 min. It ended with P04 leaving through Pause and Menu, then 172 thrust presses in an unwinnable "endless" attempt. P04 only won after swapping the held sign (ankh for breath sign). That is the point of highest frustration, and the cause looks like a missed prerequisite rather than a skill problem. The game's hint button never pointed at the prerequisite. Survival was faster and cleaner, with first-try wins on 52 and 53 and a small brute-force on 59. The run ended with the ending sequence and a trace download.

## 3. Moments that explain the session (ranked)

### 3.1 Dangers e38 -> e39 (Apep): sign choice missed, 18 attempts, menu exit, endless attempt

**Observed.**
- P04 clicked `e38` once (T:2345-2347, "To the left, the man grants you entry.") and went straight to `e39` (T:2348). They picked up neither `sail38` nor `ankh38` in visit 3. A grep for those targets finds clicks only from T:2828 onward.
- Attempts 50-62 (T:2371-2761) are 13 losses at 10-32 s each. The first attempt thrust at everything and got "Too early", "Nothing there to press down" and "big wave ... Hop back with [->]" (T:2354-2363). Attempt 51 tested dodge and advance in a 1.7 s burst (T:2378-2383), which is probing the controls. The attempts then alternate between thrust-heavy runs and dodge-heavy runs (summary: thrust x3-10, dodge x1-6).
- The game fired `automatic_assist dangers.breath_clue` at T:2480 ("Maybe taking a breath could help you with these challenges.") during attempt 54, after 4 losses. P04 kept fighting through attempts 55-62 and did not go back to e38.
- The Hint button was pressed 13 times at e39, and every delivery was either the `nearby` find line ("Click the creature to fight it.") or the single `fight` step ("Not every wave warrants a thrust. Dodge on big waves.", T:2417, 2424, 2766-2798). The `breath` phase in `dangers/puzzles.json` (e39 `phases.breath`, notice/interpret/act, the "act" step reading "Take the breath sign") is never delivered. No `"phase":"breath"` delivery appears in the summary rows. That ladder has a single step, so repeated presses return the same line.
- Six hint presses landed in about 5 s (T:2770-2789, gaps of 0.2-2.4 s), all returning the same line. Then the journal was opened and closed (T:2791-2794), a seventh hint press followed (T:2798), then Pause and Menu (T:2799-2800). The attempt ended `canceled`/`menu`, and the visit ended (T:2801-2802).
- After returning (visit 4), P04 left the fight at once (attempt 64, `left_before_start`, T:2809-2812). They then read `e38` and `caption_e38` several times (T:2814-2827) and clicked `sail38`, `ankh38`, `sail38`, `ankh38` (T:2828-2835). The last pick was the ankh, which is the life sign.
- Attempt 65 (T:2837-3132) is flagged `"endless":true`: 192 actions, `thrust x172`, 17 successful actions, 117.5 s, outcome `quit`. The thrust cadence is steady at about 0.4 s (T:2950-2977). `automatic_assist dangers.life_clue` fired at T:2953 ("Alive, yes. Free, no. Perhaps life alone wasn't the thing to take.") and again at T:3133 after the attempt ended.
- P04 then clicked `sail38` (T:3135) and won attempt 67 in 14.8 s with 7 actions: 3 thrusts, 2 dodges and 2 advances (T:3147-3164). Attempts 63, 64 and 66 are `canceled` and count as no real tries. The span from first e39 attempt (T:2349, about 2,955 s) to the win (T:3164, about 3,620 s) is roughly 11 min of the 79.

**Why it may have happened.**
1. (Best bet) **The sign pick was not recognised as part of e39's difficulty.** The e38 line "the man grants you entry" and the e38 instruction ("He offers the ankh and sail: life and breath.") read as entry flavour, not a choice. For:
   - P04 never touched the signs in visit 3.
   - The breath clue at T:2480 was ignored.
   - The "Dodge on big waves" hint addressed the fight, which P04 was already attempting.
   - After the menu break P04 went straight back to e38, read it four or more times, and picked a sign.
   Against: the breath_clue message did explicitly name breath. Expected if true: P04 acts on e38 soon after the clue, or reads e38 closely before the first e39 try. Neither happened. Mind change would come from a think-aloud saying they saw the clue but thought "breath" meant timing.
2. **Execution of the wave timing.** The failures contain correct dodge calls (e.g. T:2391, 2848) and wave "hit" results, and the cadence per attempt (10-30 s) looks like real play. Against: the winning attempt had the same controls and 7 actions, so no new skill was shown. That points to hidden state (the sign), not execution.
3. **The ankh looked like the "right" sign.** The ankh is life and the player may have taken the more familiar symbol. This is consistent with the sequence sail, ankh, sail, ankh ending on the ankh (T:2828-2835), and with the endless attempt that followed. It cannot be separated from hypothesis 1 without a recording.

**Frustration.** **Interpretation:** yes, probable. Signals: the 6-press hint burst (T:2770-2789), the immediate Pause-Menu (T:2799-2800), the Esc-out on return (T:2811), and the mechanical 0.4 s thrust spam for 117 s (T:2841-3131) once the attempt was unwinnable.

**What it may say about the game.** Guidance misplaced: the Hint ladder for e39 does not escalate to the breath phase, and the `breath_clue` assist arrived once and was not repeated or attached to a pointer. Also a possible state-feedback gap: the player cannot tell from the trace that the held sign changes the fight ("endless"). Confidence: high on the hint routing, medium on cause.

**How to check.** Log the held sign at `attempt_open`, log the hint phase chosen and why, and log each sign pick and drop. Ask P04 what they thought "grants you entry" and "breath" meant.

### 3.2 Procession goose-bearer rite: 6 identical hints over about 5 min

**Observed.**
- P04 saw the goose bearer early. The click on `goose_man` returned "Odd that he's holding bread." (T:540-541). A drag of `t08` onto him was `blocked` with "He hands you the loaf, looking forlornly at his empty hands." (T:563-566).
- The Hint button then returned the "man behind the offering table ... empty arms" line at T:936, 941, 945, 1014, 1024 and 1067, all identical (`procession.goose`, no step number). Between the first and sixth press there were 4 other rites: water (T:924), opening_mouth (T:974), bulls (T:1061) and the offerings table.
- The sixth press (T:1064-1067) was followed 3 s later by a click on `goose` (T:1068) and a drag onto `goose_man` (`placed`, T:1074), and the rite completed (T:1075). The attempt took 2.4 s (attempt 18, T:1076). The span from the first press (about 1,396 s) to the solve (about 1,703 s) is about 5 min.

**Why it may have happened.**
1. (Best bet) **Hint text restated the problem but did not point to a place or an action.** The text describes the sad bearer, which P04 had seen at T:540. Only on the sixth press did P04 look for the goose. Against: P04 may simply not have had the goose in view or not known it was draggable. Expected if true: P04 had no earlier clicks on `goose`; the grep and summary show the first `goose` click at T:1068.
2. **The goose was a late-discovered pickup.** The goose's position at T:1068 (x about 6009, near the offering shelf) suggests it was among the offerings, and P04 had processed a lot of items in attempt 13 without picking it. Unknown without a screen recording.

**Frustration.** **Interpretation:** mild to moderate. Repeated identical presses at T:936-945 (gaps of 4-10 s), long idle gaps with the avatar still (70 s, T:892-900; 57 s, T:1024-1030), and moving to other rites between presses, which looks like deliberate switching rather than anger.

**What it may say about the game.** Hint ladder with one rung, no escalation; the rite is a hidden sub-rite of the offering table (the table completed at T:785-786 with "The offering table is whole again", but the goose was still missing). Confidence: medium-high.

**How to check.** Add a second and third rung to the goose hint (where it lies, what to drag). Ask P04 whether they noticed the goose before the sixth hint.

### 3.3 Dangers e37 (Merety snakes): 13 attempts, hint ladder used at the moment of need, win after 8 more tries

**Observed.**
- Attempts 37-49 (T:2076-2343): 12 losses of 6-20 s, then a win of 18.6 s. The first four attempts have thrust-heavy controls (thrust x7, x6, x2) and fast restarts. The game replied "It saw the spear and sprang. Wait for its sign to flash..." (T:2066) and "It sprang at you. When it squashes down, thrust as it springs." (T:2087).
- First hint at T:2132-2135 ("Look at the captions above..."). P04 then clicked `caption_e37` (T:2138-2139) and `glyph37_left`/`glyph37_right` (T:2140-2145, "Two snakes up here, two snakes down there. Hmm... worth keeping an eye on in the fight."). Two more hints pressed on the instruction screen (T:2149-2156) delivered the flashing-sign step and the red-flash step. Attempt 41 waited 18.7 s before going live.
- After the hint, attempts shift. Median gap between inputs rises from 0.8 s to 1.2 s; thrust counts fall to x4-5 per attempt; turns rise. The win was attempt 49. After the third hint, though, there were still 8 losses.

**Why it may have happened.**
1. (Best bet) **A mash-thrust rule carried over from beetles (e36) and crocodiles**, where spamming thrust works (e36 won at T:2056 with `thrust x12`, `turn x7`; e33 was won with `thrust x38`, T:1658-1710). e37 punishes spam as "provoked". The first four attempts show it. The hint changed the model: caption read, glyphs clicked, fewer inputs.
2. **Execution of timing after understanding.** The hint explained which snake flashes, but the thrust must be timed as it springs. The 8 losses after the third hint look like a timing and reading-the-flash problem. Evidence for: "mistimed_thrust" feedback exists, gaps of 1-3 s show waiting. Evidence against: none direct. Open.

**Frustration.** **Interpretation:** unclear to mild. Instant retries (waiting 1.6-5.7 s), but the stable 10-15 s attempt length and the use of the hint and captions show control.

**What it may say about the game.** Positive: the hint ladder pointed at the cue (captions, flashing signs) and P04 used it. Open: the flashing sign legibility during the fight, not measurable here. Transfer from an earlier level (spam-thrust) is a cost. Confidence: medium.

### 3.4 Procession offerings table: 224 s attempt, 81 puzzle clicks, click-like "drags"

**Observed.**
- Attempt 13 (T:543-787): 223.8 s, 81 puzzle clicks, drags: placed x25, dropped x20, blocked x5. The attempt ended `left_after_table_complete`, so the table was solved (T:785-786).
- Many "drags" start and end at the same coordinates within about 0.1 s and are logged `dropped` onto `floor` (T:589-605, e.g. `t06`, `t04`, `t03`, `t09`, `t15`). That is a click, not a drag.
- The Lector priest (`lector_priest`) was clicked repeatedly ("He tells you the next offering to place.", T:568-586, 779-780). The Hint was pressed once (T:555-558, "Click the lector beside the table").

**Why it may have happened.**
1. (Best bet) **Probing which pieces respond**, in a crowded scene. Single clicks on many pieces show a search, and the lector was used as help. For: the lector clicks come right after each failed drop. Against: several click-only presses on the same piece (`t06`, T:570-589) suggest an expectation of click-to-move.
2. **Click-to-attach mental model.** A player who expects pieces to follow a click would produce exactly these 0.1 s press-release events. Against: P04 completed many real drags elsewhere (T:50-51, 378-393). Can't separate.

**Frustration.** **Interpretation:** unclear. Long attempt, but the lector help was used and the table finished.

**What it may say about the game.** Input and targeting: a "dropped on floor" result with no feedback line may mean "ignored" to the player. Possible gap in feedback for a click on a piece without a drag. Confidence: low-medium.

### 3.5 Dangers e35 (snakes both sides): 7 attempts, no hint

**Observed.**
- Attempts 29-35 (T:1749-2023): 6 losses (10-32 s), then a win. A grep of hint requests shows no hint request in this stretch; the hint button was enabled (T:1773 and T:1891, the `hint_button` events that precede the idle gaps). Idle gaps of 50.4 s (T:1773-1779) and 78.7 s (T:1891-1899) sit between attempts with the avatar still.
- Per-puzzle trend: median duration 22.1 s then 26.0 s, median gap 0.7 s then 0.6 s, with no clear change at the win.

**Why it may have happened.** (Best bet, **Interpretation**) Gradual execution learning with long thinking pauses after losses; the win looks like the failures (similar controls and pace), so luck or small timing gains are as likely as insight. Nothing in the trace shows why P04 skipped the hint here but used it at e37 and e39. Possibly e35's feedback lines ("It slipped past you. Now it waits on the other side.") were enough.

**Frustration.** Unclear. **How to check.** Ask what P04 thought the 78 s pause was for.

### 3.6 Prologue beards: hint ladder used at the point of need

**Observed.** About 186 s separate the end of `flip` (T:238, about 475 s) and the beards attempt (T:372, about 661 s). In that time P04 clicked about 47 descriptions (12 distinct) and pressed Hint 4 times (T:263, 352, 365, 369). After "Look at your journal" (T:352) they opened the journal twice and selected `prologue/mummiform` (T:353-361). After the third hint they were still reading; after the fourth ("The beards lie on the lion bier... drag it onto a mummiform's chin") they clicked a beard within 10 s (T:370). Two drops were `restored` with "The beard does not belong there." (T:379-384), then both placements succeeded (T:386-394).

**Interpretation.** The ladder worked as designed, and P04 used the journal at the moment of need. The pause is mostly the player's own pace in a text-heavy scene, not frustration. The two wrong drops show the beards are not interchangeable and the game did say so.

### 3.7 Survival 45, 57 and 59

**Observed.**
- **45** (Tap [space] fast): the logged inputs are `spell45_tm` clicks, 61 in attempt 72 (a loss after 14.4 s) and 198 in attempt 73 (a win after 37.3 s), at about 184 ms between clicks (T:3302-3578). Space presses are not in the logs for this game (`controls: none`). After the loss P04 re-read the sceptres and mummy descriptions (T:3365-3374) before the win.
- **57**: attempt 79 quit at 59 s (`lift x63`, T:3819-3891), then three "find" hints for the sails (T:3897-3918), and a win of 105 s with `lift x100` (T:3946-4056).
- **59**: five attempts of 1-3.5 s (T:4082-4139). Each loss ended on the first wrong line (`wrong_line`). The tree and caption were re-read between attempts 84 and 85 (T:4120-4127), and the winning order was mw2, mw5, mw6, mw1, mw3, mw4 (T:4133-4138).
- Sail hunt: bursts of caption clicks (e.g. T:4470-4487, `spell57_caption_1070` x many) before taking a sail at T:4488; the "click a sail sign in the text" hint was delivered 4 more times (T:4160, 4188, 4237, 4401).

**Interpretation.** 45: P04 appears to tap with the mouse; whether the game also reads space is not shown in the trace. 59: a prefix-learning brute force with a read-and-retry loop, quick and not frustrated. The sail hunt: clicking along captions is how P04 searches text for hidden signs. The last-rung hint repeated verbatim four times looks like a ladder end with no further help.

## 4. Patterns across the session

1. **Kind of player (Interpretation).** A thorough clicker-reader who persists. Roughly 14 of 43 hint requests came with no attempt open, so the hint button is used as a map. P04 reads the instruction screen on first sight (waits 10-18 s before `Enter` on first attempts at e36, e40, e41, T:2027-2056, 3167-3170, 3231) and mostly presses `Enter` within 1-3 s on retries (summary "waited" values). The latter does not prove reading was skipped.
2. **Information use.** P04 uses hints at the moment of need when they name a thing to look at (beards, e37 captions, standards "look ahead"). The pattern fails when the hint repeats the same line (goose x6, e39 x13, sails x4).
3. **Standards quit and return.** Attempt 11 quit (T:500) after a hint ("Look ahead for clues", T:499). P04 went to the offerings, then clicked `lector_with_plumes` (T:788-790, "You record the order in your journal"), opened the journal four times (T:796-803, 812-836) and solved standards in attempt 14 (27 s, 6 placements). This is sequencing that cost one quit but used the hint, and it is ordinary exploration.
4. **Early against late.** In the prologue P04 spent 74 s and 59 s on swap and flip. In survival, 52 and 53 were first-try wins (12 s, 27 s). Instruction waits shrink from 10-20 s to 1-3 s on retries. No sign of fatigue as hasty reading; the one fast late burst is the 198-click survival 45, which the instruction asks for.
5. **Stalls versus exploration.** The 35-79 s gaps (T:1418-1426, 1470-1475, 1773-1779, 1891-1899) occur between attempts with the avatar still, which is thinking or looking away; most are followed by a Hint press or a click on the next fight. They are not stalls inside an attempt.
6. **Breaks.** Only one Pause-Menu exit (T:2799-2800), and it coincides with e39.
7. **Game text.** In-fight feedback was extensive and specific (e39, e37), yet P04's behaviour did not change until a hint pointed at a place. Feedback lines tell what happened in the last second, which a mashing player may not read.

## 5. Likely game issues

| Issue | Kind | Evidence | Confidence | Follow-up |
|---|---|---|---|---|
| e39: Hint never reaches the `breath` phase; e38 reads as entry flavour; sign choice invisible to the player | Guidance misplaced, state feedback | T:2345-2348, 2417-2424, 2480, 2770-2798, 2828-2835, 3132-3135; phase list in `dangers/puzzles.json` e39 | High (routing), medium (cause) | Route Hint to `breath` when no sign is held. Log held sign at `attempt_open`. Separates guidance from execution: win in 7 actions after the swap |
| Endless attempt (`endless:true`) with no clear cue; 117 s of spam | Feedback missing, possible softlock-ish state | T:3132 and `life_clue` at T:2953 and T:3133 | Medium | Show a visible "life only" cue at fight start; consider auto-exit |
| Goose hint is a single rung that describes the problem | Guidance, hint ladder | T:936-945, 1014, 1024, 1067-1074 | Medium-high | Add rungs naming where the goose is and what to drag |
| Offering table: many click-like drags with no feedback | Input not read / feedback | T:589-605, summary attempt 13 | Low-medium | Record screen; ask which pieces P04 thought were movable |
| e37: spam-thrust punished, 8 losses after full ladder | Difficulty, transfer | T:2066, 2087, 2132-2156, summary attempts 37-49 | Medium | Ask what P04 watched; log which sign was flashing at each thrust |
| Survival 45: only mouse clicks logged | Possible logging gap or control mismatch | T:3302-3578, "controls: none" | Low | Log space presses; ask which input P04 used |
| Hint delivery logging: one request produces 5 deliveries across puzzles (T:3599-3604), and a request with no delivery (T:80) | Possible defect or bookkeeping | Summary rows | Low | Check the hint code path outside the trace |

Highest priority: the e38/e39 sign choice. To tell guidance from execution: the trace already shows a 7-action win right after the swap with the same controls, which points at guidance/state, not execution. A think-aloud or recording at e38 would settle it.

## 6. Questions for the next playtest

1. At e38, what did "the man grants you entry" and "breath/life" mean to you? When you read "Maybe taking a breath could help", what did you think it meant?
2. Which sign did you hold when the fight would not end, and could you tell it was different from the earlier fights?
3. At the goose bearer, when did you first notice the goose, and what would have told you where it was?
4. In survival 45, did you tap space or click the mummy?
5. In the offering table, which pieces did you expect to follow your click?
6. What did you do during the 50-79 s pauses before e35 attempts?

Events worth logging: the held piece when `attempt_open` fires; the hint phase chosen and the reason; the feedback key for each message; space presses in survival 45; and a "hint repeated, no new rung" flag.

## 7. Limits of the evidence

- Thrust counts do not show wave hits. Attempt 65's "successful_actions: 17" is the game's count, not a wave-hit check by me.
- A description event is a click, not proof of reading. A short `waited` before `Enter` does not prove the instructions were skipped.
- Which sign P04 held in attempt 65 is inferred from the `endless` flag, the `life_clue` text and the pick order. No event names the held piece.
- No screen, feedback text shown to the player, face, or voice. Frustration notes are guesses from pace and bursts.
- One player is not a trend. No observer notes: consent, coaching and any handoff are unknown. The e39 and e37 findings rest on the trace and the JSON data only.
- Not read: `godot` scripts (by instruction), `messages.json` and `registry.json` (I read `dangers/puzzles.json` and the relevant `survival/puzzles.json` entries only), the prologue and procession `puzzles.json` files, the playtest log, the decision log, earlier reports, Notion. I read about 800 of the 4,506 trace lines directly; the rest I used through the scripted counts, Grep lines and the summary rows. Counts I did by hand: the number of Pause-Menu exits (grep) and the hint press tallies by phase (from the summary rows).

## 8. What the scripts give and what I add

`trace_summary.py` supplied the attempt table, hint rows and visit boundaries; `trace_moments.py` supplied waiting times, click bursts, idle gaps, controls and reading before first attempts. I added the reading of the hint text and delivery phase against `puzzles.json`, the e38/e39 sign sequence (picks, `endless`, `automatic_assist` messages), the goose hint loop, the e37 hint-to-behaviour shift, and the hypotheses and frustration guesses. I could not support: why P04 skipped the hint at e35, what the player saw or heard, and whether survival 45 also reads space.
