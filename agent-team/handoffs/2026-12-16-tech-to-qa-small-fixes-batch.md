---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Check six small fixes in the working tree on top of 7ed49ac (uncommitted; nothing committed or pushed). Each has a regression test; please play the states listed under Produce in the running game too.

## Produce
1. Procession, offering table: a loose round bread no longer bounces off its own filled slot. Passing over a filled slot while held does nothing; a bread released over a filled slot falls where it was let go, with no support line. Play: fill slot t03 with bread t04, pick up t03 and move it over t03's slot, then to t05.
2. Prologue, water jar: a release anywhere on the woman's upraised hand and forearm puts the jar in her hands (the old 40 px box still works). Her head, her other hand and the ground beside her still refuse it.
3. Procession, goose-bearer: his cry (the sound) plays only while the player is at the offering table or he is on screen, with his arms empty. Tears and sobs are unchanged.
4. Dangers, Apep (E39): the red mark is no longer fixed at the neck. Each medium wave carries it on its crest, and it goes with the wave (it stays on the wave while the wave is pressed flat). Small and large waves get none. Spell 33 and 37 marks are untouched.
5. Survival, Hint: with every minigame solved and a sail still unfound, away from it, Hint gives the sails' find ladder, not the explore line.
6. Procession, bulls: the plumed ox and the sacrifice show their set-right description as soon as the plumes are back on the ox, whatever the calf. With the plumes off, both show unresolved.

Suites run on this tree: procession_interaction_regressions OK (157 PASS); procession autotest OK; prologue_regressions OK (912 PASS); dangers --autotest OK; survival_fixes OK (98 PASS); survival_regressions OK (96 PASS).

## Accepted when
- Each suite above passes on the tree you test.
- Each item plays as described in the running game, at 1280 × 720 and 800 × 600 where layout is involved.
- Apep: a medium wave's dot is on its crest on hard and normal, and not on small or large waves.

## Evidence
- Notion rows and their log lines were not written: the Tech Lead session had no Notion access. The main session applies them.
- Apep frames were not captured. The fight cannot be started by the screenshot flags, and the autotest runs headless. Frames of a medium wave mid-body and at the point are still to do.
- Working tree also contains the author's and other roles' uncommitted edits; they were not touched.
- Guessed constants: none new in this batch. JAR_HAND (prologue.gd, Rect2(104, 0, 66, 64)) is a guessed region of her hand and forearm in her picture's px; a wider or narrower rect changes how far down the arm a release counts. The fill threshold 0.5 and alpha 0.35 in the Apep mask are the same numbers the old code used.

## Student decision
