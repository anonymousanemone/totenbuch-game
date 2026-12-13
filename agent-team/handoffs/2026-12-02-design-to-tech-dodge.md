---
from: design
to: tech
column: production
date: 2026-12-02
---
## Use

Notion row "Execution blocks: press Shift to dodge occasional flying knives that come in horizontally" (Survival, Gameplay). The author: add complexity to the spell 50 execution-block game, so the player presses Shift to dodge occasional knives that fly in from the side. **Do not implement yet**: the row is a to-do and the author has not asked for the build. This note is what Tech needs when they do.

## Produce

The dodge art is approved and saved: `godot/assets/survival/animation/spell50_dodge_sheet.png` + `.json` (11 frames of 105 × 295, left to right; `x`/`y` 5806, 234 are the sheet's top-left on the mdp canvas; frame 0 is the drawing itself, frame 10 the full crouch).

- He bends mostly at the knees and a little forward, the hands stay whole, and the shoes stay planted (lowest ink row is the same in every frame). Frame 0 is pixel-identical to `spell50_walking_man` + `spell50_head`, so a crouch can play from his standing place.
- Made by `dodge50()` in `.claude/skills/make-artwork/sheets.py`. Do not regenerate it; the sheet is approved and generators never run in a build (AGENTS.md).
- Not yet imported by Godot (no `.import` file), not in a scene, not in `level.json`.
- The figure and `avatar_50` were re-exported today without the speck; the avatar is cut at the figure's bounds (152 × 295), so the sheet's frame 0 sits where the standing figure does.

How it plays (the author, 2026-12-02; the same text is in the Notion row):

- [shift] held = crouch. A sign at the top flashes red whenever a side knife is about to come in; the sign is layer id 1182 under Spell 50 execution in `art/survival43-63.mdp`, renamed `sign` by the author (not exported yet; the file on disk read `Layer1182` before the rename).
- The side knife comes from the left or the right, and cuts across the **safe** block, so the player must hold [shift] while standing on it. Holding it on a dangerous block is allowed, but the falling knife still cuts him.
- The side knife is the current knife (`spell50_knife`) with its tip pointed horizontally: no new art.
- Each round, the side knife has a 50% chance of appearing (to be tuned later).
- Timing: it comes shortly after the falling knives; the next round of falling knives waits until the side knife has crossed and left the screen.
- Standing (no [shift]) when it crosses his block costs a flesh sign, as a falling knife does.
- The sign flashes red before it for the same warning time as the falling knives' shadow. Practice rounds have no side knife.
- The speck removal may have moved the figure; the author thinks that caused the earlier offset. The figure and avatar are cut at the same bounds as before, but check his position against the blocks when you build.

Not decided by the author, so ask before building and decide none of it by default: the side knife's speed and height, and any further text. The instruction is written and approved by the author (see below).

Wording: `survival.blocks50_dodge` in `godot/assets/survival/puzzles.json` ("Survive ten waves of knives. Use [←] [→] to step to a safe block, and hold [shift] to crouch. Press [esc] to leave."). Nothing shows it yet; when you build the dodge, show it in place of `survival.blocks50`, and keep `survival.blocks50_practice` for practice rounds. The lost and won lines already fit. Survival has no Hint ladder, so there is none for the sign.

## Accepted when

The author has answered the open points above, the crouch plays from frame 0 to frame 10 on Shift and back, a knife that passes while he crouches does not hurt him and one that meets him standing does, the camera holds during the minigame (AGENTS.md, Minigame view), and a regression test for the dodge is in the Survival suite.

## Evidence

Approved by the author as a GIF on 2026-12-02. Checked in a scratch preview: frame 0 equals the drawing (max difference 9e-12), soles planted in all 11 frames, topmost ink row 0 → 44 px down. Logged in `project-docs/decision-log.md`, "Survival: the 50 man's dodge".

## Student decision

Accepted, 2026-12-02 (decision log, "Survival: the 50 man's dodge, draft" and "Survival: the 50 dodge built; Tech Lead guesses tunables"). Approved the pose, the side-knife rules and the instruction wording, and dispatched the row to Tech Lead. Settled the open points: the side knife flies at head height (it hits him standing and clears him crouched), and steps wait while he is crouched. Correction: the side knife needs no new art; it is the current knife turned tip first.

This handoff exposed a weakness in the Tech Lead: it left every unstated number (the knife's speed and height) to the student before building. The same day the student revised `agent-team/roles/tech.md` (`4cefdc8`): Tech Lead now picks a best guess for tunable numbers and lists each guessed constant with file and line, and still asks about wording, rules and controls.

