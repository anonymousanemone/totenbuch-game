---
from: tech
to: qa
column: production
date: 2026-12-02
---
## Use
The working tree on top of `e7c3447` (not committed): Survival's ending replaces the spell 63 fire dodge. Debug build; `T` opens the playtest menu.
## Produce
Win all five Survival games (50, 52, 53, 57, 59), or choose "Complete Survival: play the ending (63)" in the debug menu (it marks the five won without playing them).
1. Last win and he is on his feet: nothing goes dark and nothing opens out; the scroll stays as it is. He walks over to the libation man's place by himself (the camera follows him as in any walk) and fades into the drawn man holding the two pots.
2. The Scribe's line shows as the water starts. Both pots tip about 12° and a stream falls from each; the flame flickers all along.
3. 2.5 s into the pour the wave starts (sound) and rises 4 s from the bottom of the screen, covering the bars too; Survival finishes 1.5 s after it is full and the next level or the map opens.
4. Keys, clicks, Esc and the hint button do nothing during it. Restarting the level mid-ending puts the picture back (no man, no streams, pots level). Check the top bar's restart and menu buttons still respond, as they do in Dangers' ending (the menu button is untested).
5. Before the ending the 63 picture only reads (heading, flame, fire pot, pots); there is nothing to enter.
Not decided, report what you see: the avatar and the libation man cross-fade, so two different figures overlap for 0.4 s; the walk can be long from the right end of the scroll; faint scan specks in the Field's water show at the right of the wave.
## Accepted when
Plays start to finish at 1280×720 and 800×600 with no error; the camera only follows his walk, and no vignette or dark appears; the wave fills the screen at every window size; nothing is clickable during it; a restart mid-pour is clean.
## Evidence
`survival_ending_regressions.gd`: 82 PASS (both sizes). `survival_regressions.gd`, `survival_rites_regressions.gd`, `survival_minigames_regressions.gd`, `survival_fixes_regressions.gd`, the two dodge suites, `audio_regressions.gd`, `hint_regressions.gd` and `description_regressions.gd` pass. Frames rendered in a window by a scratch script (walk, become, pour, wave); stepped, not played with mouse and keyboard. Not checked: a full playthrough of the five games into the ending, the transition into the next level, sound by ear, `T` in a release export.
## Student decision
