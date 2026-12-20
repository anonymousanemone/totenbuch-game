---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Check the four loose signs of 151c in the Prologue: a click shows the sign's description, and a shake. Build: working tree on top of 28d105e (uncommitted; nothing committed or pushed). The tree also holds other roles' uncommitted edits (procession.gd, opening_mouth.gd, scroll.gd, playtest_trace.gd, export files); they were not touched.

## Produce
Prologue, 151c column. The four loose signs (Crown and Seal of Nephthys, Crown and Seal of Isis) are the ones hidden in the caption text.
- Click a loose sign: the band shows its registry description, "It comes loose.", labelled with the sign's name (for example "Crown of Nephthys"). Walk-to then read, as the other figures. Signs are not put in the Journal.
- Click a loose sign: it shakes once, four turns of 0.04 rad (about 2.3°) either side of its rest, then back to exactly its rest, 0.25 s in all. Only on a click; never on its own or periodically.
- Start a drag from a loose sign: the band shows the same description when the drag starts (it used to show "The sign of …"). The sign does not shake while dragged.
- A press during a shake stops it at once and the drag starts from the rest transform. A second click mid-shake restarts the shake from rest.
- The tutorial's first-found path is unchanged: a sign found first is lit and the Scribe says "Well spotted." It also shakes on that click.
- A placed (locked) sign does not shake, and a click on its goddess is unchanged.
- Dangers' donkey still shakes the same way (`UI.shake` with the old values).
- Events: no new trace events. The existing click, drag_start and description events are used.
- Files: godot/scripts/ui.gd (`shake`, `still`, `shaking`, `SHAKE_REST`, `SHAKE_TWEEN`); godot/scripts/prologue/prologue.gd (`_begin`, `_drag_motion`, `record`; `_pick_up_line` removed); godot/scripts/dangers/dangers.gd (`_shake` removed); godot/scripts/dangers/donkey.gd (calls `UI.shake`); godot/assets/prologue/puzzles.json (`prologue.sign_of` key removed, as the author approved); godot/tests/prologue_regressions.gd (`signs`, `crown_tutorial`, `signs_spotted`).

Play: walk to a caption sign in 151c (the crown in the top left caption is the tutorial's). Click it: the band reads "It comes loose." with the sign's name, and the sign rocks. Press on it at once and drag: no rock, the band reads the same line, the sign follows the pointer. Put it on its imprint: it locks, and clicking it then reads its goddess, with no shake.

## Accepted when
- prologue_regressions: ends "PROLOGUE REGRESSIONS OK" (no FAIL lines).
- `--level=dangers --autotest` ends "AUTOTEST OK".
- The full suite runner (`python3 godot/tests/run_tests.py`) passes once the Apep check in script_regressions is cleared (see Evidence: it fails on clean HEAD with this working tree's import cache too). `ui.gd` is used by every level.
- In the running game, the 151c sign line reads "It comes loose." with the sign's name, and the sign shakes once on click.

## Evidence
- Prologue suite: all PASS lines, ends "PROLOGUE REGRESSIONS OK" on this tree. The changed assertions are: the crown click shows `_descriptions.text(crown)` and is labelled `_descriptions.entries[crown].name`; a press mid-shake leaves `origin` at rest; a placed sign does not shake; a shake clicked again mid-shake ends exactly at its rest (probe at 0.1 rad); the arrival read and the spotted second sign show the JSON description.
- Dangers autotest: `--level=dangers --autotest` ends "AUTOTEST OK" (log: /private/tmp/claude-501/s/504531116754/scratchpad/dangers_autotest.log).
- Full suite (`python3 godot/tests/run_tests.py`, twice): 4846 checks across 34 suites, 1 failed suite. The failure is one check in script_regressions, "Apep's red mark reaches the widened edge on the incoming side of the neck" (a pixel read of Apep's picture against UI.RED). It is not caused by this change: clean HEAD (f7e7582) with the working tree's godot/.godot import cache fails the same check, and clean HEAD with a fresh cache passes it. The working tree's .godot cache is the difference, so please clear it and rerun before the Gold candidate. Every other suite passes.
- Frame: not captured. The step driver stayed in the tutorial's dim read step on the crown after the click (the avatar was not visible and the walk did not start), so no frame of the line in the strip exists yet. Please check it in the game.
- Shared-helper rationale: `UI.shake` lives in `ui.gd`, next to the glow helpers and the other static UI helpers both levels already load. Rejected: a new `shake.gd` script (one more file for two functions).
- Guessed constants: none. The shake values are Dangers' own, reused as the sibling default: turn 0.04 rad (`UI.shake` param `turn`, ui.gd line 407), 4 steps (`steps`), 0.05 s per step (`step_time`), and a closing 0.05 s back to rest. Lowering `turn` makes the sign rock less; raising `step_time` makes the shake slower.
- Not checked: 800 × 600 and 640 × 480; a windowed frame of the line and the shake; a shake in the web export; a sign that is dragged right after its shake ends by the click (only mid-shake was tested).

## Student decision
