---
from: tech
to: qa
column: prototype
date: 2026-11-23
---
## Use
Play Prologue in the working tree on top of `b74b899`. Launch with `--level=prologue`. The debug T menu can place the avatar in a specific vignette.

## Produce
- Walk left through 151ab and 151c. The avatar disappears behind the left frame, the camera pans for 2.1 seconds, and the avatar walks out from behind the next right frame while the camera holds.
- Walk between 151de, 152 and 154. Check that the avatar passes behind the double lines and the neighboring artwork stays visible. Check both outside walls and repeat in a small window.
- In a debug build, press Up and Down through 151ab, 151c and 151de. Check the ends of the stack and press Up from within 152. Restart during a transition and check that normal movement resumes at the start.

## Accepted when
The Prologue regression suite passes and the foreground, pan, entry, and debug travel match the running game at supported window sizes.

## Evidence
`godot/tests/prologue_regressions.gd` covers foreground geometry, both pans and entrances, debug travel, the connected row, and the ending. Rendered captures are in `/private/tmp/totenbuch-prologue-fixes/`.

## Student decision
