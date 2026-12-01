---
from: student
to: tech
column: prototype
date: 2026-11-30
---
## Use
Build Survival's two new minigames, the only new puzzles in G3 scope (Notion "Build Survival's two new puzzles", due Alpha, Dec 2). Each has its own Totenbuch Tasks row (Scope Survival, Status To do, Role Tech Lead) holding the full decided design:

- Spell 63 fire dodge: "Build Spell 63's fire-dodging minigame: the avatar takes the libation figure's place and dodges the fire sign left and right".
- Spell 50 execution blocks: "Build Spell 50's execution-block minigame: five blocks in a row, knives fall on all but one each round, and the player dodges to the safe block".

Working tree clean on `main` at `47601a9`.

## Produce
- Spell 63: click the 63 figure to enter minigame view; the avatar takes the libation figure's place with the two nw-pots. The drawn fire sign flickers and lunges left or right; [←]/[→] dodge, the figure flips. The pot on the fire's side drips, the safe side pours steady, always by screen side, not by hand. Esc alone leaves. 3 flesh signs drawn above his head with the Dangers code (`dangers.gd` `FLESH_PATH`, `_draw_flesh_health`), reused, not copied. Win after 8 bursts; warning 1.2 s before each lunge; 2.5 s between bursts, −0.1 s per burst, floor 1.8 s, all in one named constant block. Losing all flesh signs loses the minigame and a sceptre.
- Spell 50: the screen opens out as for the Dangers crocodiles (Survival's `widen.gd`) and the camera zooms out a little. 5 execution blocks in a row, no overlap. 4 rounds; a shadow falls on each doomed block about 1.5 s before knives (the blade drawn on `spell50_mound`) drop on all but one. [←]/[→] step one block. Each hit costs a flesh sign; losing all three loses the minigame and a sceptre, and the losing animation is the knife cutting the avatar's head off. Esc leaves.
- Both: minigame view rules in `AGENTS.md`; debug playtest actions (Setup: enter the game; Complete) per build-levels; regression tests in `godot/tests/`; Survival Doc and Plan notes in your report (not Notion; you have no access).
- Player-visible text stays empty for Narrative and Audio.

## Accepted when
Both games can be entered, won, lost and left in the running game; the Survival suite and the new tests pass at 1280×720 and 800×600; check-features has been run on each; every assumption the task rows do not state is listed for the author.

## Evidence

Build: working tree on `47601a9`, uncommitted (no commit made). QA note: `agent-team/handoffs/2026-11-30-tech-to-qa-survival-minigames.md`.

- `survival_minigames_regressions.gd` (new): 150 PASS at 1280×720 and 800×600.
- `survival_regressions.gd`: 105 PASS. `survival_rites_regressions.gd`: 238 PASS, 4 FAIL, the same 4 as the clean tree before any change.
- `playtest_trace_regressions.gd`: 58 PASS.
- Check-features: the grid (entry, warning and lunge, dodge rule, win, loss with and without a sceptre, Esc, camera hold, layout, text coverage) is in the new suite; frames looked at in the running window, scripted and not played by hand.
- Survival Doc note: Spell 63 (`fire63.gd`) and Spell 50 (`blocks50.gd`) added; flesh signs in `flesh_signs.gd`; `widen.gd` gained the 50 vignette; debug Setup and Complete actions added to Survival. Not in Notion (no access).

## Student decision
Dispatch both to Tech Lead (2026-11-30).
