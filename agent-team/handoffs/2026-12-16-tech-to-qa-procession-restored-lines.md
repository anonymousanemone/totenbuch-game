---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Check the restored lines in the Procession, in the working tree on top of 28d105e (uncommitted; nothing committed or pushed). Each figure's description is followed by its approved line once its scene is restored. Before restoring, nothing changes.

## Produce
1. Standards (`emb_e1`…`emb_e8`): after all eight are in order, a click on any standard shows its own description, then "It is in its proper place." With some but not all in order, no line. The win announcement "All eight standards are in order." still shows once, at the win.
2. Lector priest (`lector_priest`, the reader by the table): after the table is rebuilt (`solved.t3`), his description then "He is pleased with your reconstruction of the offering pile." Before it he speaks his instruction, as before.
3. Priest with jar (`priest_with_jar`): after the water is won (`solved.t5`), description then "The water arches over them, no shaky hands in sight." Also in view.
4. Low table (`offering_stand`): after the Opening of the Mouth is complete (`solved.t6`), description then "The tools have completed their purpose."
5. Anubis and the mummy (`anubis_and_the_mummy`): with the mouth open but the words not yet back over Ra (SPOKEN, WORDS), description then "The mummy's mouth has been opened, but its speech has not been given over to the right god yet." After the Opening is complete, description then "The mummy's mouth has been opened." START/ADZE unchanged.
6. Bulls (`plumed_ox`, `calf`, `sacrifice`): once both the plumes and the calf are done (`solved.t8`), each description then "Things are as they should be." With only the plumes back, no line.
7. Journal: the cards keep the plain description. No line is added to a card.

## Accepted when
- The suites pass: `godot --headless --path godot --script res://tests/procession_interaction_regressions.gd` and `-- --level=procession --autotest`.
- In the running game, each line in items 1 to 6 shows in its state and nothing shows before it. The Journal text is unchanged.
- The standards line stays on one click of any standard after the win, and before the win a standard still walks into the game.
- **Open:** the Low table line (185 characters) and the mummy's spoken line (176 characters) do not fit in three rows at 1280×720 or 800×600 (see Evidence). Do not mark them accepted until the text is shortened or the message box is changed by the student's decision.

## Evidence
Build: working tree on top of 28d105e (uncommitted).

Changed: `godot/scripts/procession/procession.gd`: `_restored_line(id)` (one lookup for every figure), `_with_restored`, `_show_entry`, `_inspect`; `_describe_object`, `_view_record`, `record`, the mouth's "mummy" click, `_standards_input` (after the win a standard is read, not moved). The autotest's standards line now expects the description plus the restored line. `godot/tests/procession_interaction_regressions.gd`: `_restored_lines` (new), and the existing table-priest expectation now includes its line. Nothing in the Prologue, JSON, or shared code changed.

Suites: `procession_interaction_regressions.gd` OK (208 checks); `--level=procession --autotest` AUTOTEST OK.

Combined line lengths (description + one space + line, characters):
- standards: 78
- lector priest: 96
- priest with jar: 108
- Low table: 185 (over three rows)
- mummy, spoken: 176 (over three rows)
- mummy, restored: 115
- plumed ox: 100
- calf: 70 (it has no "settled" variant, so its default text is used)
- sacrifice: 71

Frames (windowed, scratch copies outside the repo):
- `/private/tmp/claude-501/s/504531116754/scratchpad/mummy_1280.png`: the spoken line at 1280×720. Four rows; "god yet." is cut off at the bottom.
- `/private/tmp/claude-501/s/504531116754/scratchpad/mummy_800.png`: the spoken line at 800×600. Four rows; the last row is clipped.
- `/private/tmp/claude-501/s/504531116754/scratchpad/stand_1280.png`: the Low table line at 1280×720. Four rows; "their purpose." is clipped.
Three rows hold about 165 characters at this width. Not captured: the standards, lector, jar and bulls lines (all under 110 characters, so expected to fit; not checked in a window).

Constants: none added.

## Student decision
