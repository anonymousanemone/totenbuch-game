# Totenbuch: Game Design Document

**Status: Update (G2/G3, Alpha and Beta record).** Version 0.4, 2026-12-06 (0.3 was 2026-11-29 and locked the G3 scope in Section 7; 0.2 was 2026-11-19). Earlier: 0.1 was 2026-11-17; 0.2 corrected the level list, hints, audio and delivery against the repo and the decisions of 2026-11-18. Owner: Sophia (Design Lead, with Creative Director approval). Gate Approver: instructor.

## Changes since G1 (2026-11-29)

- **Confirmed.** The core loop runs end to end in Procession and Dangers: an external player (P01) played both on 2026-11-29. P01 read 8 descriptions before the first Procession action, which fits the hypothesis. P01 also pressed Hint 4 times in Standards and was coached in five places, so "solves without the hint" is not confirmed yet. [Initial Playtest Log](playtest-log.md)
- **Changed.** 2026-11-18: the first playable is the existing Procession, with no new level, and release is a web export. 0.2 (2026-11-19) corrected the level list, hints, audio and delivery against the repo. 0.3 (2026-11-29) locks the G3 scope in Section 7: four levels, and the Weighing of the Heart's puzzles out.
- **Made from the playtest (2026-11-29, committed in a599c9b, tests pass).** A double-tap sprint (P01's request) and an easier Apep (E39): a slower final wave and a slightly larger hit area. The head of the snake in E40 was made obvious (done 2026-12-04). The Offerings placement marks and four round breads were left as they are, an accepted minor defect (plan, Release decisions).
- **Alpha and Beta (2026-12-04 and 2026-12-05).** The author declared Alpha complete on Dec 4 with Prologue, Procession, Dangers and Survival playable. On Dec 5 a second external player (Robin) played the alpha 1.0 web build from the Prologue to the Survival ending on their own computer. The traces show no Hint presses in Prologue, Procession or Dangers, and the author recorded three spoken hints at Survival 59. The [Playtest Log](playtest-log.md) links the traces and records the fixes. Mid-level saving and resuming, with Play, Continue and Play again on the map, was built (task done 2026-12-04). The Prologue lessons and Survival's Hint ladders are written.
- **Game agent position: about the game.** The game-agent is a telemetry analyst. It reads the play trace after a session, and the game plays without it. The [Configuration Document](configuration.md#4-game-agent) records the live evaluations and scripted baseline.

Tags: **[Built]** exists in the repo, **[Proposed]** intended but not built, **[Open]** undecided, see Section 16. Nothing here is marked *verified* yet: the existing test suites (`python3 godot/tests/run_tests.py`) cover rule integrity, not whether players enjoy or understand the game.

## 1. The X

Our game is a point-and-click walk along Lepsius's *Todtenbuch* papyrus (1842), where the player restores each scene of the scroll by looking closely at its drawn figures and putting right what is wrong. **[Built, partly]**

## 2. Player and intended experience

- **Player:** a curious adult or student who likes learning about history but wants a more engaging method; no knowledge of Egyptology assumed. Playtesters: classmates and friends.
- **Intended experience:** the quiet pleasure of noticing. Figures are drawn wrongly or incompletely (a man holds a loaf instead of his goose), and the player works out what is wrong from the drawing alone.
- **Motivation (Maslow / SDT):** esteem and self-actualization (mastery and understanding of an unfamiliar artefact). Competence: a puzzle solved by spotting. Autonomy: free walking and choice of order within a level. 
- **Hypothesis to test:** players who look at figures before acting (clicking to read, then fixing) will solve levels without the hint. Observable: first click goes to a figure, not to a piece.

## 3. Genre, platform, tools

- Genre: point-and-click puzzle / exploration, with short skill minigames (rhythm, fighting, catching). **[Built]**
- Platform: desktop, Godot 4.7+ (GDScript), 1280 × 720 viewport. **[Built]** Release: web export (decided 2026-11-18). Build for playtesters: the desktop debug build for P01; a CI-built web zip is the pre-release `g2-g3-prototype`.
- Source art: Lepsius plate scans, 300 dpi, spliced and cut, never redrawn (`.claude/skills/splice-plates`, `.claude/skills/make-artwork`). UI art matches the Old Fax pixel font.

## 4. Core loop **[Built]**

The player walks the scroll (right to left) and clicks a figure or caption; the game glows it, records it in the journal and shows a description or translation; the player notices what is wrong or what a figure asks for and acts (drag a piece, time a pull, fight, match); the scene reacts and shows progress in the picture; the next scene opens.

## 5. Pillars

1. **Nothing is redrawn.** Every figure comes from the plates; puzzles reuse what is drawn.
2. **Be informative; make nothing up.** Text says what the sources say. No invented facts or history, unless it serves gameplay and the decision was thought through.
3. **Reward observation.** Looking closely is sometimes required to progress and sometimes only makes play easier.

## 6. Mechanics and controls **[Built]**

| Input | Effect |
|---|---|
| Click papyrus / ← → | Walk the avatar along the scroll |
| Click figure or caption | Glow, journal entry, description or translation |
| Press-drag-release | Move a piece; only valid placements stay, others return (`moveable_object.gd`) |
| Space / Shift / click | Beat actions (haul, pull) |
| `j` | Journal |
| Hint | Repeatable; each press gives the next authored hint for the puzzle's current step (up to notice, interpret, act), or says where to go **[Built]**. A selector to choose the level (Hint 1, 2, 3) is drafted in `mockups/hint-level-selector.html`, not built **[Proposed]** |
| Esc | Leave a scene or minigame |
| ← / → in a drag-and-drop minigame | Leave the minigame |
| Enter / Space | Advance intro or outro |
| Double-tap an arrow within 250 ms | Sprint at 1.75× while held. P01 asked for it because crossing Procession took long. Built 2026-11-29, a second player played the build on 2026-12-05 **[Built]** |

Dialogue: 32 px, never paged, three lines at most (~180 characters), in the bottom strip. Ordinary messages fade after five seconds of active play; a dragged piece's description holds through the drag, then three seconds; instructions stay until the task changes. Minigame view fixes the camera until the minigame ends (`AGENTS.md`).

## 7. Levels and content scope

Eighteen level cards on the map, in six acts and a prologue (`Scroll.SCENES`, `godot/scenes/scroll.tscn`). Eleven have a scene; seven do not and are skipped when the player moves on.

| Act | Card (spells) | State |
|---|---|---|
| Prologue | Guarding the Body (151–154) | **[Built]** tutorial with lessons and a balance minigame |
| I | Funeral Procession (1–15) | **[Built]** puzzles: eight rites (haul, standards, offering table, goose, water, bulls, opening of the mouth, offering stand) |
| I | Night Journey (17) | **[Built]** to walk and read |
| I | The Councils (18) | not built |
| I | Mouth and Heart (21–30) | **[Built]** to walk and read |
| II | Dangers on the Road (31–42) | **[Built]** fights for 31–41; 42 is text only |
| II | Survival and Sustenance (43–63) | **[Built]** puzzles and minigames, ending with the water sequence |
| III | Coming Forth by Day (64–75), Transformations (76–88), Ba and Tomb (89–92), Thoth and the Boats (93–109) | not built |
| IV | Field of Offerings (110) | **[Built]** to walk and read |
| IV | Souls of the Towns (112–124) | not built |
| V | Lake of Fire (126–143) | not built |
| V | The Gates (144–146) | **[Built]** to walk and read; the plumes answer a named god; the naming puzzle is not built |
| V | Fourteen Mounds (149) | **[Built]** to walk and read |
| VI | Thoth Opens the Sky (161) | **[Built]** to walk; the door opens as you come to it |
| VI | Weighing of the Heart (125) | **[Built]** to walk and read; its puzzles are in `archive/` |

Four levels carry lessons, puzzles or minigames (Prologue, Procession, Dangers, Survival). The browser exports show Acts I–II and the Prologue. The review build opens all four playable levels from the start, and the itch.io build unlocks them in order. The seven cows (148), the amulets (155–160) and the strange creatures (162–165) are off the map. What each built level plays: `.claude/skills/suggest-games/levels.md`. Catalogue of ideas: `ideas.md`.

**Scope for G2:** the first playable is the existing Procession (decided 2026-11-18); no new level is built for G2. 

**Scope locked at G3** (decided 2026-11-29): the game is the tutorial (the Prologue, with its lessons built), Funeral Procession, Dangers on the Road and Survival and Sustenance. Puzzles and minigames are limited to these; no puzzles are added to other levels, and no new level is added. Survival's playtest fixes and new puzzles are built and are the only new puzzles in scope. The other cards stay on the map as they are: built ones to walk and read, unbuilt ones skipped.

## 8. Dynamics, progression, balance

- Levels open in scroll order on the map: the next unfinished built level, plus every restored one; cards not yet made are skipped. A made level is built (played) only if it is on the playable list in `godot/assets/levels.json` (the prologue, Procession, Dangers, Survival); every other made level is view-only: grayed out, always viewable, never restored, and progress never goes to it. The review export opens all four playable levels from the start. Both browser releases use the same playable list, trace recording and finish screen. Viewing a level (View mode) is read-only. Debug builds open every made level. **[Built]**
- Difficulty targets are set per level on a skill/creativity ratio, approved in `ideas.md`: Procession 25/75, Dangers 80/20, Survival 50/50, Ba/Thoth/boats 20/80, Gates 90/10 (its naming game is not built). The Prologue, Night Journey and Field of Offerings have none yet. **[Proposed]** The ratios are design intent only; they are not stored in the game data (`TODO.md`). Tuning constants live in code (`BEAT`, `WINDOW`, `PULLS`). **[Built]**
- Hints: an authored ladder per puzzle step (notice, interpret, act; most steps have one or two levels) and a line saying where to go. **[Built]** Choosing the level is in Section 6.

## 9. Win, failure, scoring

- A level is won when its puzzles are restored; the figures and strip show it (no counter, except beetle pips in 36 and the Journal's per-spell counts when the ankh is carried in Dangers). **[Built]**
- Failure is soft: wrong placements return; fights and rhythm have retry. **[Built]**
- No score. Counting evidence at the Weighing (125) is out of scope for G3.

## 10. Feedback and aesthetics

Papyrus palette, Old Fax font, glow on clickable things, faint green success flash, reactive figures. Journal notes say what is wrong, never how to fix it. **[Built]** Audio: a background track (`bgm/seikilos.ogg`) and 40 sound effects (steps, taps, success, hints, and sounds for Procession, Dangers, Survival, the doors and the Prologue), played through `godot/assets/audio.json` and the Audio autoload; BGM and Sound volume settings (0–10) in Settings. Sources and licences: `godot/assets/audio/LICENSES.md`.

**Background music: the Seikilos Epitaph.** **[Built]** The BGM is Seikilos Epitaph music. The Epitaph is a short song, melody and Greek lyrics in ancient Greek notation, carved on a tombstone pillar found at Tralles (in today's Turkey) in 1883 and dated to the 1st or 2nd century CE, the Roman period. It is generally counted as the oldest surviving complete musical composition. Its text, "While you live, shine", is about the shortness of life and the passing of time, which suits a game about death and the afterlife. It is Greek and Roman, not Egyptian, so it frames the scroll as a later world's view of the dead rather than claiming to be Egyptian music. The track in the game was generated with ChatGPT, over several rounds of modification requests (the requests themselves are not kept).

## 11. Edge cases and rules

Reload mid-level, Esc during a minigame, dragging a locked piece, window resize (camera must not refit in minigame view), View mode with puzzles off. Covered by regression suites in `godot/tests/`. **[Built]** Edge cases of any new level are listed in its plan task.

## 12. References and attribution

- Lepsius, *Das Todtenbuch der Ägypter* (1842): plates, the Turin papyrus of Iufankh. Source scan in `references/lepsius_todtenbuch.pdf`.
- C. H. S. Davis, *The Egyptian Book of the Dead* (1894): translations of captions.
- Seikilos Epitaph (1st or 2nd century CE, found at Tralles in 1883, now in the National Museum of Denmark): the music the BGM follows (Section 10). [Wikipedia, "Seikilos epitaph"](https://en.wikipedia.org/wiki/Seikilos_epitaph).
- Citation rules: `.claude/skills/cite-references`. Unsourced details are tracked in `TODO.md`.

## 13. Systems and boundaries

Data (`registry.json`, `puzzles.json`, `messages.json`) holds all shown text; scripts decide when it appears; scenes hold the art. Tests may compare text only against the JSON. No network access in the release build. **[Built]**

## 14. Not in scope

New artwork drawn from scratch; procedural levels; multiplayer.

## 15. Playtest plan (Initial)

**Test question.** Do players look before acting? The protocol calls for an external player on a level they have not seen, with think-aloud and no coaching. The [Playtest Log](playtest-log.md) records how each session was run. The `playtest-agent` subagent runs cold-tester playtests on the web release and records a trace for each. Desktop trace logging captured the November 29 session.

**G2/G3 evidence.** The November 29 desktop session captured an external player in Procession and Dangers, including where they used hints and where the author took over. The log records the observed procedure and remaining questions. [Initial Playtest Log](playtest-log.md)

**Findings and changes.** P01 asked for a sprint because crossing Procession took long. The author judged Apep (E39) too hard after 17 failed tries. Both changes were made on 2026-11-29 (a double-tap sprint, and a slower final wave with a slightly larger hit area) and pass their tests. A second player, Robin, fought Apep five times on 2026-12-05 and won the last attempt in 7.5 s. In the Eater of the Ass fight (E40) the author had to tell P01 which end is the head and when to spear it; the snake's head was then made obvious (done 2026-12-04). P01 did not see the Offerings placement marks; they were left as they are (accepted minor defect). [Initial Playtest Log](playtest-log.md)

The October 15 and November 7 playtests each involved one player and focused on difficulty and pace. [Risk Register](risk.md)

## 16. Open questions

1. ~~Which level or rework is the G2 first playable?~~ **Decided 2026-11-18:** the existing Procession. No new level for G2.
2. **Relatedness.** Does the game need anything that delivers it?
3. **Delivery:** release is a web export (decided 2026-11-18). The build playtesters ran on 2026-12-05 was the itch.io web build, which a second person ran on their own computer (plan task 17).
4. ~~Reuse terms for the Lepsius scan and Davis text.~~ **Resolved:** both are 19th-century publications (Lepsius 1842, Davis 1894), and the game uses scans of them. A scan does not renew copyright.
5. ~~Audio: which sounds exist, and how to add them.~~ **Resolved 2026-11-29:** a background track and 36 sound effects are in (Section 10); the `make-sound` skill covers adding or changing them.
6. ~~Weighing of the Heart: how earlier evidence is counted.~~ **Out of scope for G3** (Section 7); its puzzles stay in `archive/`.
