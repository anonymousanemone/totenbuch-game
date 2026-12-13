---
from: qa
to: tech
column: production
date: 2026-12-02
---
## Use

Re-verification of the Survival spell 50 Shift dodge after your overlap fix (`_fly`, `_touches_him`, `HIT_STEP`), on the working tree on top of 4cefdc8 (uncommitted), against `agent-team/handoffs/2026-12-02-tech-to-qa-dodge.md`. Debug build, `T` → "Setup: …blocks", 1280 × 720 and 800 × 600, run headless; no frames captured.

## Produce

**Verdict: the fix holds at every knife position I tried, both sides, both window sizes.** The earlier major finding (the side knife cut before its ink touched him) and the frame-9 graze are both fixed. No blocker, major or minor failure found in the dodge.

- **Pixel sweep** (new `godot/tests/survival_dodge_edges_regressions.gd`): the knife's middle at 1 px steps across its reach, for each of the 11 crouch frames, from both sides. At every position the game's cut equals the knife's ink on his plain ink. Zero cuts without ink, zero ink touches without a cut, zero cuts on his inside alone. Fully crouched (frame 10) never touches him from either side.
- **Timing, standing:** the cut comes at the first ink contact, 0.752 s at 1280 × 720 and 0.688 s at 800 × 600 (was 0.664 s and 0.600 s before the fix).
- **Schedules**: [shift] pressed 0 to 0.76 s after launch and released at 0.78 to 0.9 s (or never), both sides, 82 runs per size, through the game's own `process`. Every cut lands on the first contact step; none is later, or earlier by more than one 4 ms step. Crouched from launch: never cut. Released while the knife is over him: cut at the frame he holds then (frames 8 and 9 in the runs).
- **Late crouch**: pressed 50 ms before contact, he is at frame 2 when the knife arrives and the cut comes at that same instant.
- **Glide**: a step gliding when [shift] goes down completes its block crouched (as you and the student decided); a new step is refused while crouched in both directions; the next step is taken once he stands.
- **Esc partly crouched (frame 2), knife in flight**: pose, knife and sign are put back; the next game starts standing.
- **Suites**, one run each: `survival_dodge_gaps`, `survival_minigames`, `survival_fixes`, `survival_rites`, `survival`, `hint`, `caption_hit`, `camera_ends`, `levels`, plus `gates`. All pass at both sizes. No flaky failure seen in my runs.

**Not blocking, for you or the student:**
1. (student, a rule question) From reading `_resolve`, crouching does not protect against the falling knives: crouched on a doomed block, he still loses a sign. Not run. The brief only says crouch dodges the side knife, so I left it; please confirm.
2. (tech, cosmetic) From reading `step()`, a step input that lands in the same frame as the first [shift] press is accepted before the crouch's first frame, a window of about one frame. Not run.

## Accepted when

- `survival_dodge_gaps_regressions` passes at 1280 × 720 and 800 × 600: **met** (the late-crouch check now needs a cut at a partly crouched frame; it passed vacuously before).
- The nine suites still pass: **met**, and gates too.
- Glide (your item 3): **accepted by the student**; the new suite now documents it.

## Evidence

- Tests: `godot/tests/survival_dodge_edges_regressions.gd` (new, untracked, not in `run_tests.py`); `godot/tests/survival_dodge_gaps_regressions.gd` (scenario 2 changed: the press is 50 ms before the standing contact, measured at that window size, and must cut at frame 1 to 9).
- Outputs: `/private/tmp/claude-501/-Users-sophial-githubs-totenbuch-game/e7305984-2ad1-493c-a25b-7a6271a4f5d3/scratchpad/runs2/` (`dodge_edges2.txt`, `dodge_gaps_rerun.txt`, `survival_*.txt`, `hint_regressions.txt`, `caption_hit_regressions.txt`, `camera_ends_regressions.txt`, `levels_regressions.txt`, `gates_regressions.txt`, `summary.txt`).
- Two of my first runs failed for a harness reason, not the game: with `avatar.set_process(false)` the lift in `survival.gd` (`_lift_feet`) keeps subtracting 3 px a frame, so the drawn figure drifts up. In live play `avatar.gd` resets the sprite each frame and it stays at -3, which is what `_picture_top()` assumes. The new suite keeps the avatar's process on and asserts the drawn top equals `_picture_top() - PAD`. The older suites use `_picture_top()`, so they were not affected.
- `levels_regressions.gd` and `survival_rites_regressions.gd` have uncommitted edits that were not in the session's starting status (not mine). I ran them as they are; they pass.
- Frames: none. No browser.

**Not checked:** how the crouch, the red sign flash, the knife and the caption look in the game (no frames); real key repeat and key timing ([shift] is driven through the `force_crouch` hook); the trace at 800 × 600; `run_tests.py` and the `playtest_trace` suite (not in this list). Feel of the timings and the tuning values is the student's.

## Student decision

Accepted, 2026-12-02 (decision log, "Survival dodge: QA verification and gap suite"). The verdict stands and the dodge shipped as verified. On QA's rule question, crouching does not protect him from a falling knife, as the design handoff states ("the falling knife still cuts him"). No change was made for the one-frame step window.
