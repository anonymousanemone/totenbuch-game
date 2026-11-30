---
from: tech
to: qa
column: prototype
date: 2026-11-29
---
## Use

Use the working tree with the P01 sprint and Apep follow-up. See `project-docs/playtest-log.md` for the baseline and external playtest procedure.

## Produce

Check the shared double-tap sprint in Procession and try the wider red target in Dangers E39. Record how the changes feel to a second external player without coaching.

## Accepted when

A single arrow press walks. A same-arrow double tap within 250 ms sprints at 1.75× while held. Apep’s red fill reaches farther along the incoming wave path, and a medium crest within 11 plate px of the spear point can be pressed down.

## Evidence

`godot/tests/script_regressions.gd` covers sprint input and the target edge. The Dangers autotest measures the first and final thrust windows.

## Student decision
Decided 2026-11-29 after the P01 playtest: add a sprint, which P01 suggested, and then make Apep easier by slowing it, widening the hit area, or both. The working tree does both: a slower final wave and a slightly larger hit area (Playtest Log, Change and verification). The ass's head in E40 and the Offerings marks are not part of this handoff.
