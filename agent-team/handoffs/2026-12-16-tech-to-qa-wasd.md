---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Check that every minigame takes A, W, S and D as it takes the arrow keys, only in the directions that game already uses: a left-and-right game takes A and D only, and W and S do nothing there. Build: working tree on top of f7e7582 (uncommitted; nothing committed or pushed). The tree also holds the other roles' uncommitted 151c work (prologue.gd, ui.gd, dangers.gd, donkey.gd, prologue JSON and tests), which was kept as it was.

## Produce
- Four input actions in `godot/project.godot`: `game_left` (Left, A), `game_right` (Right, D), `game_up` (Up, W), `game_down` (Down, S). The menus and the pause and journal boxes keep the `ui_*` actions, so their focus still moves on arrows only.
- Where a minigame reads a direction, the letter does the same as the arrow:
  - Survival 50 (blocks): A and D step one block (`blocks50.gd`).
  - Survival 52 and 53 (offering tables): A and D move his hand (`offering_tables.gd`); W and S do nothing.
  - Dangers crocodiles (e31, e32): all four keys move the bearer, as before with the arrows; left and right turn only with foes on both sides.
  - Dangers beetles, two snakes, donkey: A and D turn or step as the arrows do; W and S do nothing.
  - Dangers sheaf (e41): W and S lean the bearer band by band, as ↑ and ↓ do (before, arrows only).
  - Dangers Apep (e39): A hops forward and D hops back, as ← and → do (before, arrows only).
  - Drag games left by Left or Right (Procession haul, water, bulls, offering table, standards, carving; Survival 57 water): A and D leave them too. W and S do not.
  - Take-and-place games (Survival 45, 50, 52, 53, 59; Prologue balance) still leave on Esc only.
- The resume release in `hud.gd` also clears the four `game_*` actions, so a held key does not carry out of the journal or pause box.
- Events: no new trace events. Dangers' held-control trace (`puzzle_action` move, step, turn) now fires from the same keys through the new actions, so a W or S press in a fight records the same `move` as it did before.

## Accepted when
- `script_regressions.gd`: every line passes except "Apep's red mark reaches the widened edge on the incoming side of the neck", the check the 151c handoff already records as failing for the working tree's `.godot` cache. Clear the cache and rerun to confirm it passes.
- `survival_minigames_regressions.gd`: the 50 lines "D steps him one block", "A steps him back", "W and S do nothing" pass at 1280×720 and 800×600.
- `survival_rites_regressions.gd`: "52: D moves his hand as the right arrow does" and "52: W does nothing" pass; the 52 and 53 right-arrow checks still pass with `game_right`.
- In the running game: A and D step Survival 50 and move the 52 hand; A and D leave the Procession water game; W and S lean the Dangers sheaf fight (e41); and the title and pause menus still move focus on the arrows only, with W, A, S and D doing nothing there.

## Evidence
- Full sweep `python3 godot/tests/run_tests.py`: 34 suites, 4888 checks. Two suites failed:
  - `regressions`: the Apep check named above. Not caused by this change: the test paints a picture and reads pixels, it uses no input, and `apep.gd` is untouched.
  - `prologue` at 800×600: "the journal step waits 4.0 s, the scene locked". Passed when the suite was rerun alone (`PROLOGUE REGRESSIONS OK`, no FAIL lines); a timing check under load.
- New checks, all PASS: `_test_minigame_letter_keys` (each of A, D, W, S reads its game action; the four `ui_*` actions ignore them; A and D leave drag games but not take-and-place games; W and S do not leave a drag game; Esc leaves a take-and-place game); the Survival 50 and 52 letter lines listed above.
- Dangers autotest, Procession autotest, the playtest trace and the UI suites all passed in the sweep.
- Guessed constants: none. The new actions use the same `deadzone` of 0.5 as `walk_left` and `walk_right`.
- Instruction lines that name arrows (not changed; the author decides wording): `dangers/puzzles.json` lines 21, 24, 59, 69, 110, 115, 125, 129, 139, 144, 147 (already reads "(or [a] [d])"), 184, 192-196, 216, 225, 235; `survival/puzzles.json` lines 48, 97, 110. Plus the walking lines in `cosmos`, `gates`, `survival`, `prologue` and `procession` puzzles (walking, not minigames).
- Conflicts checked: no single-letter shortcut on W, A, S or D in any script other than walking (`avatar.gd`, A and D). The journal scrolls with ← and → (`hud.gd`), and the game is paused while it is open, so A and D do nothing there. Debug T (`debug_menu.gd`). The debug travel on ↑ and ↓ in `prologue.gd` (debug builds only) is not changed. No text field exists in the project, so typing cannot conflict.
- Not checked: a played session in the running game (only the headless suites); each of the Dangers sheaf and Apep letter paths has no game-level test, only the shared action mapping; the Procession drag games and Survival 57 leave on A and D by the shared `is_exit` test only; the Field's ↑ and ↓ lane crossing is not changed (the level is out of the release); walking with W and S still does nothing (not part of this request); the Prologue's walk-step input in `prologue.gd` (the `_input` line that swallows keys other than the arrows) may swallow A and D during the tutorial walk, not checked.

## Student decision
