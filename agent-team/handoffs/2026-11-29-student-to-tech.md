---
from: student
to: tech
column: prototype
date: 2026-11-29
---
## Use
Make Hint-button code and its test tolerate puzzles with no Find line or no hint phase, in Procession and Dangers. The Notion row is "Make the hint code and hints test tolerate puzzles with no Find line or no hint phase" (Totenbuch Tasks, Backlog, Role Tech Lead). Working tree on top of `f80b5ed`.

The JSON side is done: the old Find lines were restored (Procession standards; Dangers e32, e35 to e41), `dangers.e32` phase `fight` was removed as unreachable, and five feedback keys that nothing reads were removed. Code and test are yours.

## Produce
- Hint never errors. It stays silent when a puzzle or phase has no hint:
  - goose: `procession.gd` `hint()` asks for `give_goose`, `find_goose`, `return`; `procession.goose` has `phases: {}`.
  - fights e33, e35, e36, e40: `dangers.gd` `hint()` asks for phase `fight`; they have no phases.
  - take e38: `hint()` asks for phase `choose`; there is none.
  - e31 and e33 now have a `find`, so that call is fine.
  - `puzzles.gd` `find()` and `advance()` index the entries directly.
- `godot/tests/hint_regressions.gd` allows puzzles with no Find or no phases, and fight phases that end without an `act`. No test pins wording.
- A small test: Hint pressed in each such fight and at the take leaves the strip unchanged and raises no error.

- Procession haul: Shift must not pull the rope. Done in the working tree (`procession.gd` haul branch and the two comments); untested. Needs a test that Shift does not pull and [space] still does. Own Notion row.
- Dangers e39 (Apep), to verify: in hard mode a wrong thrust (early, on a small wave, on a still neck) should make him bite. `_apep_jab()` in `apep.gd` only gives feedback or loosens the barb today. Confirm with the author which thrusts count. Own Notion row.

## Accepted when
The hints suite and the Procession and Dangers suites pass, and Hint pressed in e31, e33, e35, e36, e40, at e38 and at the goose-bearer shows nothing or a line, never an error.

## Evidence
Done in the working tree (not committed): `puzzles.gd` returns an empty line for a missing Find or phase; `procession.gd` `_show_hint` and `dangers.gd` `_say_hint` say nothing for it; the goose route uses the goose Find lines. `hint_regressions.gd` updated; it passes, and so do the Procession and Dangers autotests.

## Student decision
