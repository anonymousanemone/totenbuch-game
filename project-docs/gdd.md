# Totenbuch: Game Design Document

**Status: G4 Final.** Version 1.1, updated 2026-12-12 (previous version 1.0). Owner: Sophia (Design Lead, with Creative Director approval). Gate Approver: instructor.

## Changes since G2/G3 (2026-12-12)

- **Gold tagged Dec 12.** This document describes `gold-1.0`, whose game is the build from `122b095` deployed at [anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game). Nothing in the game has changed since Dec 7. The accepted defects, with the reason each is acceptable, are in the [Project Plan](plan.md#gold-status).
- **Release playtest (Dec 11).** P03, a new player, finished all four levels uncoached. The revised Survival 59 worked: P03 solved it with no Hint and no help. P03 struggled most with the Merety snakes (10 losses) and Apep (7 losses), and with Hint answering Find lines outside a minigame. [Playtest Log](playtest-log.md#december-11-2026--release-playtest-of-gold)

- **Release scope locked Dec 6.** Minimal Journal, four playable levels (Prologue, Procession, Dangers, and Survival), and the existing Acts I–II walk-only levels. The author accepted rough Journal visuals and uneven sound quality. Player-facing text and audio can still be changed and tuned. See §7 and the [Project Plan](plan.md#release-scope-locked-dec-6). [Beta task](https://app.notion.com/p/42867ab14ecf81788e68d870ba935d1b)
- **Play and progression.** The Prologue teaches sprinting and includes the balance game. The map offers Play, Continue, and Play again, with mid-level progress restored on Continue. Survival ends with the water sequence after the last minigame. Spell 59 opens a close view for entering the six-line sequence, and clicking its tree plays the order.
- **Journal and hints.** The Journal shows a selected figure and its entry above a horizontal icon strip, with a gold border band (`e297d97`). Survival has authored Find lines and puzzle-step hints. The Hint button greys out in a minigame when the current step has no hint.
- **Playtest and fixes.** P02 ran the Dec 5 Alpha web build on a second computer and reached the Survival ending, with three spoken hints at Spell 59. Follow-up fixes included the Prologue sprint tutorial, Offerings recovery and interchangeable lower round breads, and the water-line interaction. [Playtest Log](playtest-log.md#december-5-2026--web-playtest-of-alpha-10)

## Changes since G1 (2026-11-29)

- **Confirmed.** The core loop runs end to end in Procession and Dangers: an external player (P01) played both on 2026-11-29. P01 read 8 descriptions before the first Procession action, which fits the hypothesis. P01 also pressed Hint 4 times in Standards and was coached in five places, so "solves without the hint" is not confirmed yet. [Initial Playtest Log](playtest-log.md)
- **Changed.** 2026-11-18: the first playable is the existing Procession, with no new level, and release is a web export. 0.2 (2026-11-19) corrected the level list, hints, audio and delivery against the repo. The November 29 G3 baseline covered four playable levels and left the Weighing of the Heart puzzles out (Section 7).
- **Made from the playtest (2026-11-29, committed in a599c9b, tests pass).** A double-tap sprint (P01's request) and an easier Apep (E39): a slower final wave and a slightly larger hit area. The head of the snake in E40 was made obvious (done 2026-12-04). The Offerings bread-placement issue was later fixed (`eb4c8c5`, brought into this checkout in `3d24eac`).
Tags: **[Built]** exists in the repo, **[Proposed]** intended but not built, **[Open]** undecided, see Section 16. Regression suites check rules and interactions. Section 15 records what the external players understood and where they needed help.

## 1. The X

Our game is a point-and-click walk along Lepsius's *Todtenbuch* papyrus (1842), where the player restores each scene of the scroll by looking closely at its drawn figures and putting right what is wrong. **[Built, partly]**

## 2. Player and intended experience

- **Player:** a curious adult or student who likes learning about history but wants a more engaging method; no knowledge of Egyptology assumed. Playtesters: classmates and friends.
- **Intended experience:** the quiet pleasure of noticing. Figures are drawn wrongly or incompletely (a man holds a loaf instead of his goose), and the player works out what is wrong from the drawing alone.
- **Motivation (Maslow / SDT):** esteem and self-actualization (mastery and understanding of an unfamiliar artefact). Competence: a puzzle solved by spotting. Autonomy: free walking and choice of order within a level. 
- **Hypothesis to test:** players who look at figures before acting (clicking to read, then fixing) will solve levels without the hint. Observable: first click goes to a figure, not to a piece.

## 3. Genre, platform, tools

- Genre: point-and-click puzzle and exploration with short skill minigames, including rhythm, balance, catching, and fights. **[Built]**
- Platform: desktop browser, with a 1280 × 720 design viewport. The project uses Godot 4.7+ and GDScript. P01 played a desktop debug build and P02 played the Alpha web build on itch.io. Review and itch.io use the shared browser packager. [Export instructions](../README.md#export-the-browser-game)
- Source art: Lepsius plate scans, 300 dpi, spliced and cut, never redrawn (`.claude/skills/splice-plates`, `.claude/skills/make-artwork`). UI art matches the Old Fax pixel font.

## 4. Core loop **[Built]**

The player walks the scroll (right to left) and clicks a figure or caption; it glows and shows a description or translation. Journal entries record selected figures and clues. The player spots what is wrong or what a figure asks for, then acts by moving a piece, timing a pull, or matching a pattern. The picture shows the result and completion opens the next playable level.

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
| Journal button | Open the collected entries. Select an icon to read the entry. Esc closes the page. |
| Hint | Each press advances the authored hints for the current step or gives a line about where to go. The button greys out in a minigame without a hint for the current state. **[Built]** |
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
| II | Survival and Sustenance (43–63) | **[Built]** puzzles and minigames. At Spell 59, the player watches the tree play the order or clicks a water sign to enter the six-line sequence. The level ends at Spell 63 with a rising wave after the last minigame is won. |
| III | Coming Forth by Day (64–75), Transformations (76–88), Ba and Tomb (89–92), Thoth and the Boats (93–109) | not built |
| IV | Field of Offerings (110) | **[Built]** to walk and read |
| IV | Souls of the Towns (112–124) | not built |
| V | Lake of Fire (126–143) | not built |
| V | The Gates (144–146) | **[Built]** to walk and read; the plumes answer a named god; the naming puzzle is not built |
| V | Fourteen Mounds (149) | **[Built]** to walk and read |
| VI | Thoth Opens the Sky (161) | **[Built]** to walk; the door opens as you come to it |
| VI | Weighing of the Heart (125) | **[Built]** to walk and read; its puzzles are in `archive/` |

In the existing builds, four levels carry lessons, puzzles or minigames (Prologue, Procession, Dangers, Survival). The browser exports show Acts I–II and the Prologue. The review build opens all four playable levels from the start, and the itch.io build unlocks them in order. The seven cows (148), the amulets (155–160) and the strange creatures (162–165) are off the map. What each built level plays: `.claude/skills/suggest-games/levels.md`. Catalogue of ideas: `ideas.md`.

**G2 first playable (Nov 18).** Funeral Procession used the existing level.

**G3 production baseline (Nov 29).** The build focused on Prologue, Funeral Procession, Dangers on the Road, and Survival and Sustenance. Survival was the only level with new puzzles planned for that baseline.

**Beta release scope** (locked by the author on 2026-12-06): the minimal Journal, four playable levels (Prologue, Procession, Dangers, and Survival), and the existing Acts I–II walk-only levels (Night Journey and Mouth and Heart). New minigames, major game changes, and refactors are excluded. Player-facing text and audio can still be changed and tuned. The author accepted the rough Journal visuals and uneven sound quality and declared Beta complete. [Project Plan](plan.md#release-scope-locked-dec-6)

## 8. Dynamics, progression, balance

- Levels open in scroll order on the map: the next unfinished built level, plus every restored one; cards not yet made are skipped. A made level is built (played) only if it is on the playable list in `godot/assets/levels.json` (the prologue, Procession, Dangers, Survival); every other made level is view-only: grayed out, always viewable, never restored, and progress never goes to it. The review export opens all four playable levels from the start. Both browser releases use the same playable list, trace recording and finish screen. Viewing a level (View mode) is read-only. Debug builds open every made level. **[Built]**
- Difficulty targets are set per level on a skill/creativity ratio, approved in `ideas.md`: Procession 25/75, Dangers 80/20, Survival 50/50, Ba/Thoth/boats 20/80, Gates 90/10 (its naming game is not built). The Prologue, Night Journey and Field of Offerings have none yet. **[Proposed]** The ratios are design intent only; they are not stored in the game data (`TODO.md`). Tuning constants live in code (`BEAT`, `WINDOW`, `PULLS`). **[Built]**
- Saved progress distinguishes completed levels from an unfinished run. Play starts a level, Continue restores an unfinished run, and Play again restarts a completed level. View lets players revisit completed scenes without replaying their puzzles. **[Built]**

## 9. Win, failure, scoring

- Restoring a level’s puzzles completes it. The figures and dialogue strip show progress. The Dangers build also shows beetle pips and per-spell Journal counts while the player carries the ankh. **[Built]**
- Invalid placements return to their valid state. Minigames that can be lost allow another attempt. **[Built]**
- No score. Counting evidence at the Weighing (125) is out of scope for G3.

## 10. Feedback and aesthetics

The papyrus palette and Old Fax font frame the scroll. Hover glows identify figures and interactive parts, and a faint green flash marks success. The minimal Journal shows a figure and its text with a horizontal icon strip. It records selected observations and clues, such as the lector’s order. **[Built]** Audio: a background track (`bgm/seikilos.ogg`) and 47 configured sound cues (steps, taps, success, hints, and sounds for Procession, Dangers, Survival, the doors and the Prologue), played through `godot/assets/audio.json` and the Audio autoload; BGM and Sound volume settings (0–10) in Settings. Sources and licences: `godot/assets/audio/LICENSES.md`.

**Background music: the Seikilos Epitaph.** **[Built]** The BGM is Seikilos Epitaph music. The Epitaph is a short song, melody and Greek lyrics in ancient Greek notation, carved on a tombstone pillar found at Tralles (in today's Turkey) in 1883 and dated to the 1st or 2nd century CE, the Roman period. It is generally counted as the oldest surviving complete musical composition. Its text, "While you live, shine", is about the shortness of life and the passing of time, which suits a game about death and the afterlife. It is Greek and Roman, not Egyptian, so it frames the scroll as a later world's view of the dead rather than claiming to be Egyptian music. The track in the game was generated with ChatGPT, over several rounds of modification requests (the requests themselves are not kept).

## 11. Edge cases and rules

Reload mid-level, Esc during a minigame, dragging a locked piece, window resize (camera must not refit in minigame view), View mode with puzzles off. Covered by regression suites in `godot/tests/`. **[Built]** Edge cases of any new level are listed in its plan task.

## 12. References and attribution

- Lepsius, *Das Todtenbuch der Ägypter* (1842): plates, the Turin papyrus of Iufankh. Source scan in `references/lepsius_todtenbuch.pdf`.
- C. H. S. Davis, *The Egyptian Book of the Dead* (1894): translations of captions.
- Seikilos Epitaph (1st or 2nd century CE, found at Tralles in 1883, now in the National Museum of Denmark): the music the BGM follows (Section 10). [Wikipedia, "Seikilos epitaph"](https://en.wikipedia.org/wiki/Seikilos_epitaph).
- Citation rules: `.claude/skills/cite-references`. Unsourced details are tracked in `TODO.md`.

## 13. Systems and boundaries

The game stores descriptions, puzzle instructions, hints, and feedback in `registry.json`, `puzzles.json`, and `messages.json`. Scripts select when to show them and scenes hold the art. Text assertions compare with the data or with text supplied by the test. Browser playtrace recording is opt-in and downloads JSONL locally. The game-agent analyses saved traces after play. **[Built]**

## 14. Not in scope

New artwork drawn from scratch; procedural levels; multiplayer.

## 15. Playtest plan and evidence

**Test question.** Do players look before acting? The protocol calls for an external player on a level they have not seen, with think-aloud and no coaching. The [Playtest Log](playtest-log.md) records how each session was run. The `playtest-agent` subagent runs cold-tester playtests on the web release and records a trace for each. Desktop trace logging captured the November 29 session.

**Alpha web playtest (Dec 5).** P02 completed all four Alpha levels on their own computer. The trace records zero Hint-button presses in Prologue, Procession, and Dangers. The observer supplied three spoken hints at Survival 59, whose interaction was then revised. [Playtest Log](playtest-log.md#december-5-2026--web-playtest-of-alpha-10)

**Release playtest (Dec 11).** P03, a new player, played Gold from the Prologue to the Survival ending, uncoached. P03 solved the revised Spell 59 with no Hint and no help. The Log triages the twelve problems found. [Playtest Log](playtest-log.md#december-11-2026--release-playtest-of-gold)

**G2/G3 evidence.** The November 29 desktop session captured an external player in Procession and Dangers, including where they used hints and where the author took over. The log records the observed procedure and remaining questions. [Initial Playtest Log](playtest-log.md)

**Findings and changes.** P01 asked for a sprint because crossing Procession took long. The author judged Apep (E39) too hard after 17 failed tries. Both changes were made on 2026-11-29 (a double-tap sprint, and a slower final wave with a slightly larger hit area) and pass their tests. A second player, P02, fought Apep five times on 2026-12-05 and won the last attempt in 7.5 s. In the Eater of the Ass fight (E40) the author had to tell P01 which end is the head and when to spear it; the snake's head was then made obvious (done 2026-12-04). P01 did not see the Offerings placement marks. The lower round breads were later made interchangeable across the four valid slots (`eb4c8c5`). [Initial Playtest Log](playtest-log.md)

The October 15 and November 7 playtests each involved one player and focused on difficulty and pace. [Risk Register](risk.md)

## 16. Open questions

1. ~~Which level or rework is the G2 first playable?~~ **Decided 2026-11-18:** the existing Procession. No new level for G2.
2. **Relatedness.** Does the game need anything that delivers it?
3. **Delivery:** release is a web export (decided 2026-11-18). The build playtesters ran on 2026-12-05 was the itch.io web build, which a second person ran on their own computer (plan task 17).
4. ~~Reuse terms for the Lepsius scan and Davis text.~~ **Resolved:** both are 19th-century publications (Lepsius 1842, Davis 1894), and the game uses scans of them. A scan does not renew copyright.
5. ~~Audio: how sounds are added.~~ **Resolved.** Section 10 describes the current audio. The `make-sound` skill covers adding and tuning it.
6. ~~Weighing of the Heart: how earlier evidence is counted.~~ **Out of scope for G3** (Section 7); its puzzles stay in `archive/`.
