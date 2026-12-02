---
from: tech
to: qa
column: production
date: 2026-12-02
---
## Use

The working tree on top of 1dd8e7c (uncommitted): Survival spell 50's execution blocks with the Shift dodge and the side knife. Debug build; `T` → "Setup: …blocks" begins the game, which opens with a practice round (no side knife) and then ten counted rounds.

## Produce

Play the blocks and check, by eye and with Hint-free play:

1. [shift] held crouches him (11 frames, about 0.2 s down and up); he cannot step with [←] [→] while crouched, and can again once he stands.
2. In a counted round, after the falling knives have passed, half the rounds flash the sign (the top-left hieroglyph of the caption) red for about 1.5 s, then a knife crosses the screen at head height, from the left or the right, tip first.
3. Standing, the knife cuts his head and costs a flesh sign (the last one ends the game as the falling knife does). Crouched, it passes over his head without touching the drawing; releasing [shift] while it is still over him costs a flesh sign.
4. The next round's shadows wait until the knife has left the screen. Practice rounds have no side knife. Leaving with [esc] while crouched or while the sign flashes puts everything back.
5. The sign moves with the caption when the vignette opens and closes; the caption looks as before without its sign (its edge pixels differ slightly from the old PNG).
6. The instruction after the practice reads "…hold [shift] to crouch…"; the practice instruction is unchanged.

Gameplay trace events added: `crouch`, `side_knife_from_left`, `side_knife_from_right`, `side_knife_dodged`, and the existing `knife_hit` for a cut.

## Accepted when

Each step above works in the running game at 1280 × 720 and 800 × 600, the camera holds throughout, and `survival_minigames`, `survival_fixes`, `survival_rites`, `survival`, `hint`, `caption_hit`, `camera_ends`, `levels` and `playtest_trace` suites pass.

## Evidence

All of those suites pass on the working tree. `survival_minigames_regressions.gd` (dodge section) checks the crouch frames, the step block, the sign flash, both sides, the knife's height by pixels (touches the standing figure, never the crouched one), the hit, the release-too-early cut, the last flesh sign, leaving, and the chance. Frames were rendered of the crouched and standing moments from the left and right.

Values I chose (the author gave the rest), in `godot/scripts/survival/blocks50.gd`: `SIDE_SPEED` (line 39), `SIDE_CLEAR` (41), `CROUCH_TIME` (42), `SIGN_FLASH` (43), `SIDE_TILT` (40, measured from the drawing).

Assets: new `godot/assets/survival/figures/spell50_sign.png` and a re-cut `spell50_caption_1046.png` (height 131 → 132 in `level.json`), the author approved this export; the dodge sheet `animation/spell50_dodge_sheet.png` is imported.

## Student decision

