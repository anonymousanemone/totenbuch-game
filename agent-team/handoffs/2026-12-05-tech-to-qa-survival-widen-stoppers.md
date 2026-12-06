---
from: tech
to: qa
column: production
date: 2026-12-05
---

## Use

Use commit `87a15d8` for the widen change (`bend.gdshader` is still uncommitted in the working tree). Survival 52, 53 and 57 open out with their text columns sliding down; 57's raised pose is fixed.

## Produce

- Start 52, 53 and 57 and press Enter: watch the opened frame at 1280 × 720 and at the smallest window.
- 57: hold Space until his head is all the way up and look at his elbow and forearm.
- Close each game with Esc and walk past the columns again.

## Accepted when

- The double ground line runs unbroken under each opened vignette, and each slid column hangs from its lower edge.
- No papyrus patch or stray line stays where a column stood.
- At full raise, 57's forearm has no long diagonal stroke.
- Back as drawn, the columns and the double line look as before.

## Evidence

- `survival_fixes_regressions`, `survival_rites_regressions`, `survival_regressions`, the two dodge suites and `survival_ending_regressions` pass.
- `survival_minigames_regressions` fails four 50-dodge Hint checks, with and without this change (the Hint work is not part of it).
- Rendered frames of 52, 53 and 57 opened; the walking view is pixel-identical to before.
- The bend fix has no test (a headless run draws nothing); it is checked by frames at bends 0.35, 0.2 and -0.7.

## Student decision
