---
from: tech
to: qa
column: production
date: 2026-12-05
---

## Use

Use the working tree over `246a21a`. These are the small fixes from the alpha 1.0 playtest notes: Prologue 151ab swap and the 151de balance, the Procession standards and plumed lector, Dangers' Apep with the ankh, and Survival 57.

## Produce

- Prologue 151ab: drag a mummiform past Anubis and drop it well away from the other one.
- Prologue 151de: lose the balance game while the left mummiform sways left.
- Procession: set one standard on its own pole while the rest are mixed. Click the plumed lector and wait for the last sign.
- Dangers: take the ankh at 38 and fight Apep for over two minutes, then leave with Esc.
- Survival 57: let him sink, then hold Space too long, then keep his hands in the stream.

## Accepted when

- The swap counts any drop on the other mummiform's side of Anubis. A drop on its own side slides back.
- The left mummiform lies flat even though he stands beside it.
- A single standard doesn't glow. After the lector's last sign, the Journal button flashes and "You record the order in your journal." shows.
- The life clue appears at 60 s, again at 120 s, and again on leaving.
- Survival 57 shows the `low`, `high` and `catching` lines, each once per attempt.

## Evidence

- These suites passed: `prologue_regressions`, `procession_interaction_regressions` with the Procession autotest, `life_mode_regressions` with the Dangers autotest, and `survival_rites_regressions`.
- One run of `survival_rites_regressions` failed "his head falls to the ground". Two reruns passed, so it looks flaky.
- A windowed frame at 1280 × 720 shows the Survival 57 `low` line in two rows.
- The flat fall at 151de is checked only by its test (90°). No frame was captured, so check whether it lies across him.

## Student decision
