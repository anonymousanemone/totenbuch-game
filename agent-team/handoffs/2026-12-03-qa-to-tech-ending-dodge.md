---
from: qa
to: tech
column: production
date: 2026-12-03
---
## Use

The Survival ending (spell 63) and the spell 50 Shift dodge, on HEAD `2996410`. The tree is clean except one new probe file, `godot/tests/qa_probe_ending_dodge.gd` (uncommitted). Both features are already committed (`67752d6`, `3a47da1`); the 2026-12-02 handoffs still call them uncommitted. Headless only: no frames, no hand play.

## Produce

**Recommendation**
- **Survival ending: needs fixes first.** A restart during the cross-fade leaves him invisible (F1). A restart or the menu during the pour leaves the pour sound playing (m1).
- **Spell 50 dodge: ready for the author to play.** Notes: the Hint line in the game (m3), the Hint click in the ending (m2), and the death cut while crouched (m4). The suites drive [shift] through the `force_crouch` hook, so the real key path is for the author to feel.

**Findings**

*Major*
- **F1 (ending, new).** Restart during the 0.4 s cross-fade leaves him at alpha 0, invisible, for the rest of the level. Probe A failed in all 4 runs (visible true, alpha 0.00 after 150 frames). Cause, read: `ending63.gd:118-120` runs the fade on `game.create_tween()`. `ending63.gd:172-185` (`reset()`) bumps `_token` but does not kill that tween, and `survival.gd:311-375` (`_restart`) sets the avatar's modulate to white before the tween finishes, so the tween writes 0 back. The pour's callback is guarded by the token; the fade is not. Fix: keep the tween in a var and kill it in `reset()`.
- **F2 (pre-existing, Spell 59, not the ending).** The same pattern in the 59 win: `survival.gd:1756-1768` (`_solve59`) fades him out and sets `avatar.visible = false` in a tween nothing kills. Probe F: restart during it leaves him `visible false`, alpha 0.00. Same fix in `_restart`.

*Minor*
- **m1 (ending).** Restart or menu during the pour: the pour (7.0 s, `godot/assets/audio/sfx/ending_pour.wav`) and the wave (4.8 s, `ending_wave.wav`) keep playing. `ending63.gd:126-137` starts them; `reset()` does not stop them; `audio.gd` has no stop-by-id. Read only, not heard. Conflicts with "a restart mid-pour is clean".
- **m2 (ending).** Hint during the ending plays the button click and the `hint` sound and logs `hint_request`. Probe D: sounds `ui.click`, `hint`; text unchanged. `hud.gd:543-547` plays before `hint_pressed`; `survival.gd:692-694` blocks only the text. "Nothing is clickable" is not quite met.
- **m3 (dodge).** Hint during the blocks game shows "Walk with [←] [→] or click the papyrus. Click a glowing figure to look." (`survival.explore`). Probe C, observed. `survival.gd:692-694` guards only the ending, and `walk.gd:102-103` reads `hint_key + ".explore"` with no mode check. The other Survival minigames take the same route (not probed).
- **m4 (dodge, read only).** A death cut while crouched pops him up: `blocks50.gd:534` takes the top from the current crouch frame, but `blocks50.gd:564-565` draws the standing `spell50_walking_man` and `spell50_head`. A falling knife on a crouched doomed block with the last sign would show him standing in the cut. Needs a frame.

*Nit*
- **n1.** `blocks50.gd:481` reads `g.get("force_crouch")`, a test hook on the play path. Harmless; keep or move it to a test-only seam.
- **n2.** Every suite prints one shader-compiler ERROR (`ui.gd:130`, `glow_material`). Not from these features; `ui.gd` last changed in `aa420b0`.
- **n3.** The 2026-12-02 ending handoff says 82 PASS. The suite now gives 76 PASS, 0 FAIL (38 per size).
- **n4.** `blocks50.gd:500-502` (`_hurt`) tweens the avatar's modulate and restart does not cancel it; a red flash can finish after a restart (read only).

## Accepted when

Ending:
- Plays start to finish at both sizes with no error: **met** (suite, 76 PASS). Restart in the cross-fade: **not met** (F1).
- Camera follows only his walk; no vignette or dark: **met** (suite lines 143-148).
- Wave fills the screen at every size: **met on the numbers** (suite 173-175, 198); no frame.
- Nothing clickable during it: **met** for clicks, keys, Esc (suite 149-158). Hint plays sounds (m2).
- Restart mid-pour clean: **met for the picture** (suite 217-222). **Not met** for sound (m1) or avatar after a cross-fade restart (F1).

Dodge:
- Crouch in 11 frames, held and released; no step while crouched: **met** (minigames 313-324).
- Sign flashes 1.5 s, then a side knife from left or right, tip first: **met** (330-348).
- Standing: cut at first contact. Crouched: passes. Release too early: cut: **met** (347-395); 1280 and 800 pixel sweep **met** (edges suite, 200 lines, 0 FAIL).
- Next round waits until the knife has left: **met** (357-360).
- Practice has no side knife: **met** (302). Practice instruction unchanged, counted rounds show the shift line: **met** (303, 306).
- Esc while crouched or mid-flash puts everything back: **met** (427-430; probe E).
- Lost round with a side knife; restart during the death cut: **met** (probe B, no error in log).
- Sign moves with the caption as the vignette opens: **met** (300). Caption edge pixels: **not checked**.

## Evidence

- Suites, one at a time, headless; logs in `/private/tmp/claude-501/-Users-sophial--claude-spares-spare-G7M3Jg/b77fc8f4-26f5-492d-b56f-f91d653d66c5/scratchpad/runs/`. All exit 0, no FAIL, no rerun needed.
  - Requested: survival_ending 76/0, survival 96/0, survival_rites 272/0, survival_minigames 190/0, survival_fixes 48/0, audio 38/0, hint 100/0, description 83/0.
  - Also run (touched by `survival.gd`, or named in tech's list): survival_dodge_gaps 15/0, survival_dodge_edges 0 FAIL, gates 46/0, caption_hit 43/0, camera_ends 50/0, levels 90/0.
- Probe: `godot --headless --path godot --script res://tests/qa_probe_ending_dodge.gd`. A FAIL, B PASS, C observed, D PASS, E PASS, F FAIL. A and F should pass after F1 and F2 are fixed.
- Text keys: every `survival.*` key the scripts use is in `assets/survival/puzzles.json` (messages); the rest are sound IDs in `audio.json` or trace IDs.
- Trigger: `ending63.gd:80-82` checks membership of all five in `_solved`, so the order of wins does not matter. Each win path sets `_solved`: `blocks50.gd:594`, `survival.gd:1663`, `survival.gd:1758`, `offering_tables.gd:489`.

**Not checked:** how the crouch, sign, knife and cut look (no frames); the caption's edge pixels; real Shift and arrow keys (key repeat, focus loss while holding Shift); sound by ear (pour, wave, hint) and the stop behaviour (read only); five games played in order into the ending (the suites set `_solved`); the finish path, `Scroll.finish("survival")` (`survival.tscn` level_key, `scroll.gd:186-196`), which no suite reaches because the scene is not current; the menu button during the ending (`walk.gd:72`, read only); the transition to the next level; a release export and the `T` menu in it. Feel and tuning values are the student's.

## Student decision
