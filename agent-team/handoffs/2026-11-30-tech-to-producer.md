---
from: tech
to: producer
column: prototype
date: 2026-11-30
---
## Use

Build status for the Prologue lessons. Build: working tree on `main` over commit 69d6980, not committed or tagged yet.

## Produce

Five of the six lessons are built: 151ab swap and journal entry, 151c mummy entry, the beards, the 151de balance minigame and the 154 turn. The water jar is not built: its layer is not in the `.mdp` under a name I can find (see Evidence). The sun ray is exported and placed, but its drag is not built: the brief does not say where a ray starts or lands. All player-visible text is empty, for Narrative and Audio. Open decisions for the author are in the tech lead report.

## Accepted when

The author has named the jar layer, or said it is cut; the sun-ray start and landing are decided; and the balance values are reviewed. Then the jar and the sun ray can be built.

## Evidence

`godot/tests/prologue_regressions.gd`: 170 checks PASS on 1280×720 and 800×600. `godot/tests/hint_regressions.gd` FAILS on the empty Prologue text and the empty Find line (expected while the text is empty). The `.mdp` was re-saved with its canvas shifted by (391, 509), so `build_prologue.py` cannot run as it stands: it would assert on the `water` and `stream` layers in 152 and would place figures off by that shift.

## Student decision
