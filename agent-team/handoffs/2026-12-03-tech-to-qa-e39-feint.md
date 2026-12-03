---
from: tech
to: qa
column: production
date: 2026-12-03
---

## Use

Use the working tree over `9f51284`. Reach Apep in Dangers without taking the breath of life at Spell 38, then press Enter to begin.

## Produce

Stab a small-wave feint when it reaches the spear point. In separate attempts, let it pass, thrust at a still neck, catch or miss a medium wave, and stay in reach of or dodge a large wave.

## Accepted when

A stabbed feint makes Apep bite once in hard mode. Ignoring the feint and thrusting at a still neck are safe. A caught medium wave is pressed flat, a missed medium wave bites at the fold, and a large wave bites only if it catches the bearer in reach. With the breath of life, stabbing a feint still loosens the barb if it has progressed.

## Evidence

- The Dangers autotest covers a stabbed feint in each mode and a feint let through in hard mode.
- Windowed checks at 1280 × 720 sent Enter, Space and Right through the regular input handlers with each wave positioned for a repeatable check. The feint strike was the only case where the bite count differed between builds.
- Dangers, life-mode and playtest-trace checks passed.

## Student decision
