---
from: tech
to: qa
column: prototype
date: 2026-11-23
---
## Use
Build: the working tree (uncommitted, on top of d2ca8fa). Play Survival (`--level=survival`; `--at=8800` for the door, `--past-gate --upside --at=5600` for the upside-down walk, `--mummy` for the gate straight into the mummy).

## Produce
- Walk left past the 43|44 line: the black door fades in over about 1.4 s, not at once; it cannot be clicked until about half there; walking back and forth does not start the fade again; Restart mid-fade leaves the door away.
- Take the sceptres, click the door: after a beat he (his plain picture, not shrinking) and every sceptre on his back turn red, then he and the one the door took crumble together; the two he keeps stay red, out of sight while he is the mummy, and are white on his back again after a fall or Esc.
- Walk upside down into 52 with no sceptre: he stays upside down, the head pops off along the ground, the body drops a little further, then the usual crumble. With a sceptre left: unchanged (loses one, set upright).
- Carry sails and turn over (drag him up from upside down): the sails stay drawn upright, and move smoothly between their upright place and their upside-down place (bottom edge on his hand, stack growing upward); a sail found while upside down lands in the upside-down place; a sail dragged while upside down drops onto an empty raised hand as usual.
- Mummy (45): a bar (ink, no words) under the top frame band, centred: empty at steady, full at falling, striped and marked past 70%; shown only while he is the mummy; each click on the sign lowers it.
- Table 53: a caught loaf lands on the cup, stays about 0.4 s (moving with the cup), then falls to its place; the table is done only after the last one has landed; Esc or Restart mid-fall leaves nothing behind.

## Accepted when
`survival_rites_regressions.gd` (242 PASS), `survival_regressions.gd` (87) and `gates_regressions.gd` (46) pass. The bar is draft version B in `mockups/mummy-steadiness-indicator.html`, with the draft's defaults (top, 1x, ink only).

## Evidence
Frames (scratchpad, not in the repo) of the bar at five swings, the door fade, the gate sequence, the upside-down death, the sails upright and upside down, and the loaf resting and falling; a step-driver run of `--mummy`. Not checked: smaller window sizes, the 52/53 sceptre loss on screen, sails turning by mouse drag, the bar on a smaller window or over the text column at the top (it covers a few signs, as in the draft).

## Student decision
