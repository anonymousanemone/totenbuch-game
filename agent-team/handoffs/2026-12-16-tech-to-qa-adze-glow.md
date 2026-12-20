---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Check the priest's adze glow in Procession. Build: working tree on top of 28d105e (uncommitted; nothing committed or pushed). The tree also holds other roles' uncommitted edits (ui.gd, scroll.gd, dangers, prologue, playtest_trace.gd); they were not touched.

## Produce
Procession, the priest with the arm censer: clicking him, while the adze still lies on the ritual stand, glows the adze with the hover glow (same colour and strength as hovering it). It fades in over UI.HOVER_FADE, holds for OfferingTable.SPEAK_HOLD, and fades out over UI.HOVER_FADE. His description still shows.
- Lit only in Phase.START (the adze on the stand). In ADZE (in hand), SPOKEN, WORDS and DONE the click does what it did before.
- A real hover on the adze during the glow takes it over: one glow, not two. When the pointer leaves, the normal hover fade applies.
- The glow ends at once if the Opening starts (mouth.active), a minigame view opens (table, standards, water, bulls, haul), the avatar walks on from the spot it was clicked, or the adze is taken. The level reset also ends it. The camera is not touched.
- Events: no new trace events. The existing click and description events for priest_with_arm_censer are unchanged.
- Files: godot/scripts/procession/procession.gd (record, _show_adze_for_priest, _end_adze_glow, _check_adze_glow, _set_hover, _process, reset); godot/tests/procession_interaction_regressions.gd (_priest_lights_the_adze).

Play: walk to the stand's priest, click him, and watch the adze. Then click the adze and take it, and click the priest again: no glow.

## Accepted when
- procession_interaction_regressions: _priest_lights_the_adze passes, and the suite ends "PROCESSION INTERACTIONS OK" (167 PASS lines on this tree).
- `--level=procession --autotest` ends "AUTOTEST OK".
- playtest_trace_regressions passes (84 PASS, OK).
- In the running game: the adze shows the gold hover rim while the priest's description is on the band, and no glow appears once the adze is in hand.

## Evidence
- Regression test fails before the change (the first FAIL was "clicking the priest lights the adze on the stand") and passes after.
- Frames (windowed capture, outside the repository): /private/tmp/claude-501/s/504531116754/scratchpad/frames4/0_before_click.png (no glow) and /private/tmp/claude-501/s/504531116754/scratchpad/frames4/2_during_hold.png (the adze lit with the gold hover rim, band shows the priest's description). The fade-in frame 1_after_click_fade_in.png is in the same folder.
- The step driver could not walk the avatar reliably from the debug-menu state, so the frames come from a scratch script that calls the same click path. Not checked in the step driver's own click path.
- Phase values used: Phase.START only (lit). Not lit: ADZE, SPOKEN, WORDS, DONE, and mouth.active.
- Guessed constants: none new. The hold is OfferingTable.SPEAK_HOLD (2.5 s, the lector's speaking hold, reused by name). Fades use UI.HOVER_FADE (0.15 s). The walk-off rule compares the avatar's x with the x at the click; it is a rule, not a number.
- Not checked: 800 × 600 and 640 × 480 sizes; the glow in web export; the glow while the debug T menu is open.

## Student decision
