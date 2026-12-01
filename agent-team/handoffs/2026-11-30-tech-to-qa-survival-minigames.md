---
from: tech
to: qa
column: prototype
date: 2026-11-30
---
## Use

Test Survival's two new minigames on the working tree at `47601a9` (build name: `47601a9` plus uncommitted changes; no commit or tag made). Debug build. `T` opens the playtest menu; a trace is recorded from the title page's Record session.

Spell 63 fire dodge and Spell 50 execution blocks are new in this build. Both are entered from the Survival scroll after the 44|45 gate has been used (pass the mummy game first, or use the Setup actions below).

## Produce

Spell 63 (click the 63 figure at the left end of the scroll):

1. Clicking the figure walks him to the libation man's place. The vignette opens out across the screen as a Dangers fight's does, at the walking zoom (nothing is scaled): the rest of the scroll fades, the heading moves to the middle of the band, and the view centres the vignette. He holds the two pots out before him where the man holds them.
2. Each lunge: the fire sign flickers for about 1.2 s, the pot on the fire's side drips and the other pours steady. Then the fire lands on the left or right of him.
3. [←] steps him to the left lane, [→] to the right lane, and he faces the way he steps. A landing reaches him only when he is in the lane on its side.
4. Three flesh signs over his head. A burned lunge takes one. The last one loses the game and a was-sceptre, and the game begins again. With no sceptre left he dies (head falls, Survival restarts).
5. Eight lunges survived win the game. Esc at any time leaves; the figure is drawn whole and he walks again.

Spell 50 (click the drawn execution block at the mound):

1. He walks to the middle of five blocks in a row (the mound's drawing, at its drawn size); the vignette opens out across the screen as a Dangers fight's does, at the walking zoom.
2. Four rounds. Each round a light red ellipse gathers at the base of every block but one; about 1.5 s later knives fall from above the screen through the doomed blocks, past his feet, fading out. No knife rests on the blocks (the knife is its own piece, `spell50_knife`, resting on the mound only while walking).
3. [←] and [→] step him one block. Stand on the safe block before the knives.
4. A knife on his block costs a flesh sign. The last one cuts his head off at the neck; a was-sceptre is lost and the game begins again. With none left he dies.
5. Four rounds survived win the game: the vignette closes and the mound is drawn again. Esc leaves (not during the cut).

Both: the camera holds from the start of the game until it is left, whatever he does. Esc is the only leave key in both.

Debug menu (each game has a Setup and a Complete): "Setup: fire dodge (63)", "Complete fire dodge (63)", "Setup: execution blocks (50)", "Complete execution blocks (50)". Setup sets the gate as used.

Trace events, for the observer: `attempt_open`, `attempt_live` and `attempt_end` for `survival.63` and `survival.50` (outcomes `win`, `failure`, `quit`); `action` events `dodge_left`, `dodge_right`, `burned` (63) and `step_left`, `step_right`, `knife_hit` (50); clicks on `spell63_water` and `spell50_mound`.

Text is empty by design (keys `survival.fire63`, `.fire63_won`, `.fire63_lost`, `survival.blocks50`, `.blocks50_won`, `.blocks50_lost`). Report a missing line only as "empty"; do not write wording.

Check at 1280×720 and 800×600. Report anything that does not match this note.

Points the author has not decided (do not file as bugs; report what you see): which side a lunge is named by (the fire is drawn on his left, so a "left" lunge is drawn moving right); the pots sit at head height; the knife is a crop of the mound's blade; whether a sceptre loss in 50 shows the head cut (it does, per the brief).

## Accepted when

Each game can be entered, won, lost (with and without a sceptre) and left in the running game; the camera holds throughout; the figures are drawn whole after each exit; the suites below pass at both sizes.

## Evidence

Suites (`godot --headless --path godot --script res://tests/<suite>.gd`):

- `survival_minigames_regressions.gd`: 150 PASS, 0 FAIL (1280×720 and 800×600). New suite: entry, timing, dodge rule, win, loss with and without sceptre, Esc, camera hold, layout, flesh signs, both Setup and Complete actions.
- `survival_regressions.gd`: 105 PASS, 0 FAIL. One check changed: the pickable-ink check accepts the entry id (`#spell63_water`, `#spell50_mound`) for those two figures.
- `survival_rites_regressions.gd`: 238 PASS, 4 FAIL (`spell53_seated_man` clicking checks). The same 4 fail on the clean `47601a9` tree before any change; not touched here.
- `playtest_trace_regressions.gd` (isolated HOME): 58 PASS, 0 FAIL.

Running game: rendered with a window (not headless) by a scratch script; frames at 63 start, warning and lunge, and 50 start, knives and the cut were looked at. Scripted, not played by mouse or keyboard. Frames are in the Tech Lead's scratch folder outside the repo.

Revised by the main session (2026-11-30, after the author's review): both games now open their vignette with the Dangers code itself (`scripts/vignette_frame.gd`, shared with `dangers.gd`), keep the walking zoom and draw everything 1:1; the flesh signs are laid out by `dangers.gd` `flesh_rects` at the close fights' size. `survival_minigames_regressions.gd` 174 PASS (both sizes), Dangers autotest 305 PASS.

## Student decision
