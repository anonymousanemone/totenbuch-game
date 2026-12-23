# Totenbuch: Game Design Document

What the game is, the rules its design follows, and what is built. Updated 2026-12-23.

This page holds what is true across the whole game. The detail lives elsewhere, and wins where it is more specific:

| For | Read |
|---|---|
| What each built level plays, rule by rule | [`levels.md`](../.claude/skills/suggest-games/levels.md) |
| Ideas and unbuilt levels | each scope's Plan page in Notion ([Totenbuch Tasks](https://app.notion.com/p/41b67ab14ecf81048c25c441f4064b1d)) |
| How to propose a puzzle | [`suggest-games`](../.claude/skills/suggest-games/SKILL.md) |
| Look, colours, type, layout | [Style guide](style-guide.md) |
| Sounds | [Sound catalogue](sound-catalogue.md) |
| Engine, builds, tests, agents | [Configuration Document](configuration.md) |
| What players did | [Playtest Log](playtest-log.md) |

## 1. The game

A point-and-click walk along Lepsius's *Todtenbuch* papyrus (1842). The player restores each scene of the scroll by looking closely at its drawn figures and putting right what is wrong.

- **Player:** a curious adult or student who likes history and wants to do more than read about it. No knowledge of Egyptology is assumed.
- **What it should feel like:** the quiet pleasure of noticing. A man holds a loaf where his goose should be, and the player works that out from the drawing alone.
- **Why keep playing:** the satisfaction of spotting the answer, the freedom to wander and choose what to do next within a level, and coming to understand an unfamiliar object.
- **Platform:** desktop browser, 1280 × 720. Godot 4.7+ and GDScript.

## 2. Pillars

1. **Nothing is redrawn.** Every figure comes from the plates, and puzzles reuse what is drawn. Solved means "as drawn".
2. **Be informative; make nothing up.** Text says what the sources say. No invented facts or history, unless it serves play and the decision was thought through.
3. **Reward observation.** Looking closely is sometimes needed to go on, and sometimes only makes play easier.

## 3. How it plays

**Core loop.** Walk the scroll, right to left. Click a figure or caption: it glows and shows a description or translation, and the Journal records the ones that matter. Spot what is wrong, or what a figure asks for. Act: move a piece, time a pull, match a pattern. The picture changes to show the result, and finishing a level opens the next one.

**Controls**

| Input | Effect |
|---|---|
| Click the papyrus, or [←] [→] | Walk |
| Double-tap an arrow and hold | Sprint, at 1.75× |
| Click a figure or caption | Read it |
| Press, drag, release | Move a piece |
| [space], [shift], click, arrows | Minigame actions, named in each game's instructions |
| [enter] | Begin a minigame that is waiting; go on from an intro or outro |
| [esc] | Leave a minigame or the Journal; otherwise open the pause box |
| [j] or the Journal button | Open the Journal |
| Hint button | One step more help with the current task |

## 4. Design rules

**Puzzles**

- The verb comes from the picture: the player performs a gesture or state that is already drawn.
- The rule can be read from the image, without reading the spell. A caption may be a clue.
- One mechanic per vignette, different from its neighbours.
- Only valid placements stay; anything else returns to where it was. A finished placement is locked.
- Walking on stays possible wherever it can. A barrier is the exception, and the scribe says what is left to do.

**Minigames**

- Starting one moves the camera once, then holds it until the game is won, lost or left.
- A game that takes over the keys waits for [enter] before it begins, and again before each new attempt.
- Every game can be won and can be left. Losing puts the player back on the scroll to try again, never into an automatic restart. Survival is the exception: its sceptres are lives, and dying without one sends the player back to the start of the level, or to the dwelling (47) once it is claimed.

**Help**

- Instructions say what to do, never the answer.
- Hint is graded: where to look, then what is wrong, then what to do. It greys out in a minigame with nothing to add for the current step.
- The Journal notes what is wrong, never how to fix it, and a clue looks like any other entry. Once the problem is fixed, the note describes the figure as drawn.
- Progress shows in the scene rather than in a counter. There is no score.

**Text**

- Short: at most three lines on the strip, about 180 characters, never split into pages.
- An ordinary message fades after five seconds of play. Instructions stay until the task changes.
- Every description cites its source. All shown text lives in the JSON, never in a script or scene.

**Feedback.** A gold glow marks what can be clicked. A green flash marks success. Red means danger, harm or an active warning. No distinction rests on colour alone.

**Sound.** Effects follow what the player does, and both volumes can be set. The music is based on the Seikilos epitaph, the oldest surviving complete composition: a Greek song on a tombstone whose words say "while you live, shine". It is not Egyptian and is not presented as such. [Sources and licences](../godot/assets/audio/LICENSES.md)

**Not in the game.** Art drawn from scratch, procedural levels and multiplayer.

## 5. State of the game

Eighteen cards on the map, in a prologue and six acts. **Playable** levels have puzzles. **Walk-only** levels can be explored and read. The rest are skipped.

| Act | Level (spells) | State | Skill / creativity |
|---|---|---|---|
| Prologue | Guarding the Body (151–154) | **Playable.** Teaches the controls through small repairs and a balance game | not set |
| I | The Funeral Procession (1–15) | **Playable.** Eight rites: hauling, standards, offering table, goose, water, bulls, opening the mouth, offering stand | 25 / 75 |
| I | The Night Journey (17) | Walk-only | not set |
| I | The Councils (18) | Walk-only, on the `councils` branch, not merged | not set |
| I | Mouth and Heart (21–30) | Walk-only | not set |
| II | Dangers on the Road (31–42) | **Playable.** Spear fights for most of 31–41, and a choice between breath and life at 38. 42 is text only | 80 / 20 |
| II | Survival and Sustenance (43–63) | **Playable.** Puzzles and minigames about keeping his head, staying upright, food, air and water | 50 / 50 |
| III | Coming Forth by Day (64–75) | Not built | not set |
| III | Transformations (76–88) | Not built | not set |
| III | Ba and Tomb (89–92) | Not built | 20 / 80 with the boats |
| III | Thoth and the Boats (93–109) | Not built | 20 / 80 |
| IV | The Field of Offerings (110) | Walk-only | not set |
| IV | The Souls of the Towns (112–124) | Not built | not set |
| V | The Lake of Fire (126–143) | Not built | not set |
| V | The Gates (144–146) | Walk-only. The naming puzzle is planned | 90 / 10 |
| V | The Fourteen Mounds (149) | Walk-only | not set |
| VI | Thoth Opens the Sky (161) | Walk-only. The door opens as you come to it | not set |
| VI | The Weighing of the Heart (125) | Walk-only | not set |

The ratio is a target for how much a level asks of timing and practice against noticing and working things out. It is a design aim and is not stored in the game.

**What a web build holds.** The map ends at Act II. All four playable levels are open from the start, and the walk-only levels in those acts can be viewed. The playable list is `godot/assets/levels.json`.

**Progress.** A level left partway can be continued, and a finished one can be played again or viewed with its puzzles solved. Walk-only levels never count towards progress.

## 6. What playtests have shown

- **Players look first, but not always at the right thing.** The first outside player read descriptions before the first puzzle action in the Procession and the Dangers, but still used four hints on the standards and got some help from the author.
- **Crossing a level took too long,** so the sprint was added, and the Prologue teaches it.
- **Survival 59 was unclear.** It took three spoken hints in one session. After it was revised, the next player solved it with no Hint and no help.
- **The snakes (37) and Apep (39) are the hardest fights.** One player lost ten times to the snakes and seven to Apep before winning. Players miss that the signs above, or the red on the wave, say when to strike.
- **Faint ink reads as "something goes here".** Use an imprint only where that is true.

## 7. Direction

**Where it leads.** The scroll ends at the Weighing of the Heart (125). Earlier levels should each give an item, an ability or a piece of evidence that matters there.

**What levels teach.** A level teaches a specific thing the player can recognise, met first with a clue at hand and asked for later without one: a god's look, a sign, an object. The list for each level is in the [Game-wide plan](https://app.notion.com/p/41b67ab14ecf81dcb580d1767f46445d).

**Decided against.** The amulets (155–160) and the strange creatures (162–165) are not used. The cows (148) belong to no level at present.

**Open**

- What the finale at 125 is, and how earlier evidence counts in it.
- Which objects or threads tie the levels together.

## 8. Sources

- Lepsius, *Das Todtenbuch der Ägypter* (1842): the plates, from the Turin papyrus of Iufankh.
- C. H. S. Davis, *The Egyptian Book of the Dead* (1894): the caption translations.
- Both are 19th-century publications and out of copyright. How to cite them and later scholarship: [`cite-references`](../.claude/skills/cite-references/SKILL.md).
