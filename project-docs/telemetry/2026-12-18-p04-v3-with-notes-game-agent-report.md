# P04 playtest report (run bd4ffcfa1485415189ce64bc)

Model: Sonnet 5.5 (claude-sonnet-5-5). No subagents spawned. Trace = `project-docs/telemetry/playtraces/p04-totenbuch-trace-bd4ffcfa1485415189ce64bc.jsonl`, cited T:<line>. Labels: **Observed** (trace/JSON shows it), **Interpretation** (my reading). Counts come from `trace_summary.py` / `trace_moments.py` unless I say "hand count".

## 1. Run basis
- Observed: build 96716e3 (clean), web, play mode, no dev args, no restore chain (T:1). Terminal = trace download (T:4506). Complete run: prologue, procession, dangers, survival all `level_finish` (T:397, 1156, 3272, 4503). About 79 min.
- Observed: 85 attempts, no author attempts. Observer notes were supplied (3 lines, quoted in the task). Consent, coaching and handoff are undocumented, so unknown.
- Hint button existed from the start (T:4, 9, 14...). 43 hint requests, 50 deliveries (summary rows per visit).
- Read: puzzles.json for procession.offerings/goose and dangers.e39, registry line for goose_bearer. Not read: game code, other traces, playtest log.

## 2. The session in a paragraph
Interpretation: a careful reader who reads descriptions, uses the journal, presses Hint early and often, and persists. The prologue (11.6 min) and procession (18.6 min) flowed with two long searches (beards, goose). The session's worst stretch is Dangers e39 (Apep): 18 attempts, about 11 min (T:2349-3164), including a pause-menu exit, a 117 s thrust-mashing attempt and 7 identical hints. The cause appears to be one wrong carried sign (life ankh, not breath sign), which the hints never addressed. Survival's final "find the seven sails in the text" took long (6 sail-hints, caption click-sweeps) but the player finished.

## 3. Moments that explain the session

### 3.1 Dangers e39: wrong sign, hints that could not help (highest priority)
- Observed: attempts 50-62 failed (T:2349-2761); player had never picked a breath/life sign at that point (grep of `sail38|ankh38`: first pick at T:2828-2834, after attempt 62). Only e38 click: T:2345 "To the left, the man grants you entry" (T:2347). Automatic assist `dangers.breath_clue` fired at T:2480 ("Maybe taking a breath could help...", T:2481); the next 8 attempts (55-62) show no visit to e38 (no e38 target between T:2480 and T:2814).
- Observed: hints delivered were only "Click the creature to fight it" (T:2417, 2766) and the single-rung fight line "Not every wave warrants a thrust. Dodge on big waves." seven times (T:2424, 2773, 2777, 2781, 2785, 2789, 2798). Four presses at 0.2-0.5 s gaps (T:2774-2786). puzzles.json has a separate `breath` phase (notice/interpret/act, dangers puzzles.json ~212-222) that was never delivered in this trace.
- Observed: pause > menu > reload (T:2799-2804). In visit 4 the player went to e38, read `caption_e38` x4, picked `sail38`/`ankh38` twice each, ending holding the ankh (T:2814-2835). Attempt 65: thrust x172, dodge x10, 117.5 s, 17 successful actions, `quit` (T:2837-3132, attempt_end T:3132). `dangers.life_clue` assist at T:2953 and again T:3133 ("Perhaps life alone wasn't the thing to take", T:3134). Player then clicked `sail38` (T:3135) and won attempt 67 in 14.8 s with 7 actions and results `hit` (T:3147-3164). Prior attempts show `hurt` results.
- Why (ranked): (1) the player did not connect the sign choice at e38 to the fight. For: assist at T:2481 got no reaction for 8 attempts; first pick only after reload. Against: they did read e38 captions four times at T:2816-2825. (2) The hint ladder gave only fight advice, so the real problem got no hint. For: 7 identical lines. Against: I could not read the code that picks the phase, so why `breath` was not chosen is unknown. (3) The two signs look near-equivalent and the captions did not separate them (player picked the ankh last; T:2832-2834).
- Frustration: yes, probable. Evidence: 4 hint presses within about 1 s, 172 thrusts at about 0.4 s, the menu exit, the second hint burst. Interpretation.
- Game: guidance and hint mismatch (kind: hint ladder does not follow the real blocker); automatic assists fire inside the fight, where the player is busy. Confidence: medium-high.
- Check: log which phase the hint engine chose and which sign was held when each attempt started.

### 3.2 Prologue beards: 3 minutes to find items on the bier
- Observed: after the hint at T:261 (T:263 "Think back to the two mummiform figures"), the player clicked many figures and caption titles (T:264-348; 47 descriptions, 12 distinct, 3 journal opens per moments.py). Seven caption-title clicks about 0.4 s apart (T:324-340; a click sweep). Hints 2 and 3 (T:352, 365, 369): the third says beards "lie on the lion bier". The player clicked `spell151de_mummy_right_beard` at T:370, 10 s later. Attempt 9 then took 27 s with two `restored` drags and two `placed` (T:372-395); the attempt only opened at T:372, so 27 s understates the search.
- Why: (1) the beards were not visible as separate objects (cue discovery); the bier was clicked repeatedly (T:315, 319, 229) without a hint of the beards. Against: I did not see the art. (2) The player held the beards in mind only after reading the journal (T:355, 354-361 opens). Interpretation.
- Frustration: mild or unclear; hint pace of 13-120 s suggests deliberate, not angry.
- Game: cue discovery plus hint rung 1 ("Think back") that sends the player to the wrong place. Confidence: medium.

### 3.3 Procession goose and "can I hold more than one thing"
- Observed: six identical goose hints "The man behind the offering table ... empty arms" (T:936, 941, 945, 1014, 1024, 1067). puzzles.json: `procession.goose` has `find.empty` only and an empty `phases` (procession puzzles.json 104-111). Table was finished at T:785; goose placed only at T:1074 (about 10 min later) 3 s after the sixth hint and after bulls rite_complete (T:1063). Whether the goose was reachable earlier is unknown from the trace.
- Observed: "hands full" message appears three ways: `stand`/`sun`/`lotus` clicks early give "This might come in handy later, but you wouldn't want your hands full right now." (T:408, 420, 890, 903). Later the player picked lotus, sun and stand in turn (T:1087, 1090, 1095), i.e. carried three. Adze pick-up/put back several times (T:855-883, 951).
- Why for the observer's question: (1) the refusal text says "hands full", so the player may infer a one-item limit and test it; (2) carrying rules differ between early and late states. Interpretation. Frustration: unclear.
- Game: feedback wording invites the question; hint ladder stuck on one rung. Confidence: medium.
- Check: ask the player what they expected "hands full" to mean; log carried-item count.

### 3.4 Offerings (224 s attempt, quit-after-complete)
- Observed: 81 puzzle clicks, 25 placed, 20 dropped, 5 blocked (moments.py). Ten drops to `floor` before the first hint (T:548-608 mix of first and second drops). Hint at T:555-558 told them to click `lector_priest`; they clicked him 31 times (hand count of "He tells you the next offering to place." T:569-780), each followed by a placement. `t08` loaf was dragged to `goose_man` 5 times, all `blocked` (T:566, 612, 616, 620, 624) at about 1 s steps; it placed on the table at T:687. Attempt end `left_after_table_complete` (T:787).
- Interpretation: the lector became a step oracle rather than a one-time helper. Order is a dependency chain (support first), which the instructions only hint at ("if you get lost"). The loaf drags ended beside the goose-bearer (end y 282-345, T:612-624) so the player may not have known where to take it. Frustration: mild-yes during T:609-624 (burst); resolved quickly.
- Game: opening instructions do not state the support rule; the helper's role is learned late. Confidence: medium.

### 3.5 Standards: "look ahead" worked, slowly
- Observed: attempt 11 had four `restored` drags 0.06 s apart (clicks with no drag, T:473-487) then two pieces onto `pole2` (T:491, 495). Hint: "Look ahead for clues" (T:499). Player left (T:500), clicked `lector_with_plumes` after the offerings (T:788-790, "You record the order in your journal"), came back at T:804 and solved in 27 s, 0 hints, 4 journal opens (T:796-837). Good use of information at the moment of need.
- Game: adequate guidance, long delay (about 6 min from first attempt). Confidence: medium.

### 3.6 Survival: sails in text (6 sail hints, caption click sweeps)
- Observed: sail hint rungs T:3898, 3904, 3919 ("Click a sail sign in the text"), then the same line T:4160, 4188, 4237, 4401. Click bursts on caption text with 0 puzzle clicks: 16 clicks T:4242-4272, 13 at T:4428-4452, 9 at T:4323-4337 (moments.py). Sails acquired at T:3788, 3921, 3934, 4059, 4141, 4214, 4489. The last needed `breath_loc2` at T:4488 after six caption clicks (T:4476-4486).
- Interpretation: the text signs are small or low-contrast, and rung 3 repeats without narrowing down which rite or column. Frustration: unclear to mild.
- Check: log hit-test misses near sail signs.

### 3.7 Dangers e35 and e37 repeated fights
- Observed: e35 7 attempts (T:1749-2023), e37 13 attempts (T:2076-2343), each about 6-20 s. Hints: T:2134 "Look at the captions above", T:2152 "See the two snake signs flash", T:2156 "The one that flashes red marks the snake about to attack". Win came 7 attempts after the last hint (attempts 43-48 fail; 49 win, T:2343). e35 idle gap 78.7 s and 50.4 s after hint button (moments.py: T:1891-1899, 1773-1779).
- Interpretation: legibility or timing (right action, wrong moment) rather than comprehension; gradual improvement, not insight. Medians moved only 10.1 to 12.3 s for e37, so no clear trend. Frustration: unclear.

### 3.8 Prologue first scene, pacing
- Observed: after swap was solved (T:52) the player stayed about 110 s (T:55-98), with two pause clicks (T:66, 76) and a Hint press with no puzzle open that returned no delivery or message (T:79-80). Scribe nudge at T:98 and walking began about T:100-270. Attempt 1 took 74 s after one hint (T:40 "Read each mummiform's description, then look where they are standing").
- Interpretation: unclear whether the player missed "walk left" (T:53, truncated in log) or was reading. Hint press with no puzzle giving nothing is a silent-failure case. Confidence: low.

## 4. Patterns
- Player type (Q3, interpretation): a reader and checker, not a brute-forcer: 5, 8 and 6 descriptions before first attempts (moments.py), journal opened to check facts (T:206, 230, 279, 353, 796-837). Early and frequent Hint user (first press obeyed the Scribe in 4 s, T:36-37). Under repeated failure shifts to mashing (T:2837-3132) and pause/menu exits.
- Observed: attempts where waiting before live was long (e36 14.3 s, e41 10.4 s, e40 18 s) are instruction screens read, then fast play.
- Frustration comparison: early prologue = deliberate pace; late e39 = bursts (172 thrusts in 117 s) and menu exit. Survival's second half calmer. Interpretation.
- Hints: 43 requests; many hit single-rung ladders (goose, e39 fight) and returned the same line. "(click hint again...)" prompts can send players into repeated presses (T:2774-2786).
- Transfer: standards "look ahead" and e39 big-wave rule (hint at T:2424) both used correctly late. Dodge rule appears in-game messages (T:3155).
- Observer note 1 (walk left to exit): trace cannot show it. After `level_finish` (T:4503) there are no position samples; the next event is `download_trace` 3 s later (T:4505). No evidence for or against. Interpretation: the end state has no on-screen exit cue (unknown without the screen).
- Observer note 3 ("frequent hint user") is supported (43 requests).

## 5. Likely game issues (highest priority first)
| Issue | Kind | Evidence | Confidence | Follow-up |
|---|---|---|---|---|
| e39: wrong sign carried, hints never mention breath | hint/guidance mismatch | T:2480, 2424, 2798, 2833-2834, 3133, 3135, 3164 | medium-high | Log phase chosen for each hint and the held sign at attempt start; fire breath-phase hint when no breath sign is carried |
| Single-rung hints repeat verbatim (goose, e39 fight) | hint ladder | T:936-1067, 2773-2798 | high | Add rungs or a closing line; log step index |
| Beards on bier not discovered | cue discovery | T:263-370 | medium | Ask what they thought the bier was; check glow on beards |
| "hands full" text vs later 3-item carrying | feedback wording | T:408, 420, 890, 1087-1095 | medium | Reword; ask player |
| Offering rules (support order, lector role) only learned by oracle use | guidance | T:555-780 | medium | Instruction line or earlier lector cue |
| Sail signs in text hard to hit | legibility | T:4242-4466 | low-medium | Log click distance to nearest sign |
| Hint press with no puzzle gives no output | silent feedback | T:79-80 | low | Show a "nothing to hint" line |
| Click on standards pieces treated as drag-and-restore | input read | T:473-487 | low | Check press-drag threshold |

Guidance vs execution: if the player can say what the sign choice means and still fails, it is execution; if they cannot name the link between e38 and e39, guidance. For e35/e37: ask them to say what the flashing sign told them (guidance) versus having them replay with the game slowed (execution).

## 6. Questions for the next playtest
- e39: "What did you think the signs at e38 were for? Which did you pick and why?" Log the held sign at attempt start and the hint phase delivered.
- Goose: "What did you think the bearer wanted? When did the goose first look usable?"
- "What did 'you wouldn't want your hands full' tell you about carrying?"
- Beards: "What did you expect the bier to hold?"
- End: "After the last scene, what did you try to do?" Log position and clicks for 20 s after `level_finish`.
- Log which feedback line is shown and the carried item count.

## 7. Limits
- Trace holds no screen or text on screen, no face or speech. Descriptions are clicks, not reading. Durations are attempt time, not stall. Thrust counts do not prove wave hits (result `hit` events exist for e39 and e40 and are the better signal). One player is not a trend. The observer notes cover three things only.
- I did not read the playtest log, decision log, other reports or traces, nor any game script. I read the trace in ranges, not every line: unread areas include most of dangers e31-e37 (T:1161-2342, only summary rows), survival 3290-4470 except T:4476-4506 and greps, and prologue-to-procession position samples. Counts marked "hand count" are mine.
- I could not verify: whether the goose was reachable before T:1068, why the breath hint phase did not appear, and what the player saw.

## 8. What the scripts gave and what I added
`trace_summary.py` gave attempts, hint lists and visits; `trace_moments.py` gave per-attempt waiting, controls, bursts, gaps and reading before first attempts. I added the readings of e39 (sign mismatch with assists), the goose and loaf, the lector oracle count (hand count 31), the "hands full" reading and ranked hypotheses. Not supported: the observer's "walk left" note (no trace after finish) and any cause of the beards delay beyond hypotheses.
