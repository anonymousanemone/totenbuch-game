# Totenbuch: Project Plan

**Status: G4 update, Beta complete.** Version 0.4, updated 2026-12-06 (previous version 0.3). Owner: Sophia (Producer). Tasks live in the Notion Totenbuch Tasks database.

## Changes since G2/G3 (2026-12-06)

- **Milestones.** Alpha was declared complete Dec 4. Beta was declared complete Dec 6 after the external web playtest, second-machine check, and triage. The author locked release scope and recorded the remaining rough edges below. [Beta task](https://app.notion.com/p/42867ab14ecf81788e68d870ba935d1b)
- **Gold and reviews.** Gold is due Dec 13 in the tracker. G4 recording is due Dec 14 by 11:59 p.m. G5 is Dec 18 at 7 p.m. [Gold task](https://app.notion.com/p/42867ab14ecf81528605c191e132ec96) · [G4 tracker](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3) · [G5 tracker](https://app.notion.com/p/42f67ab14ecf8141b06ff3110f176de4)
- **Gold evidence still due.** Select and tag one candidate, confirm its export matches the scope lock, verify the triaged fixes, and have a second person run that candidate from the instructions. The Dec 5 second-machine run covered Alpha. [Gold task](https://app.notion.com/p/42867ab14ecf81528605c191e132ec96)

The [course board](../agent-team/board.html) supplies the gate dates and the tracker supplies the production milestone due dates. The first pitch round was Nov 9. G2 and G3 shared one review.

## Gates

| Gate | Decision | Date | Status |
|---|---|---|---|
| G1 Concept | Clear, worthwhile, achievable idea to investigate? | Mon Nov 16 (recording Sun Nov 15) | Approved |
| G2 Prototype | Does the core experience have enough support to develop further? | Mon Nov 30, with G3 (recording Sat Nov 28) | Prototype evidence assembled. Instructor decision not posted. |
| G3 Production | Can the agreed game be completed with the time left? | Mon Nov 30, with G2 | Production baseline recorded below. Instructor decision not posted. |
| Alpha / Beta / Gold | Acceptance checks inside Production (below) | Gold Sun Dec 13 (tracker) | Alpha declared complete by the author on Dec 4. Beta declared complete and release scope locked by the author on Dec 6 (Milestone record below) |
| G4 Final / Pre-Launch | Is this build ready to release? | Mon Dec 14, recording by 11:59 p.m. | To do. [G4 tracker](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3) |
| G5 Retrospective | What was learned; is the archive usable? | Fri Dec 18, 7 p.m. | To do. [G5 tracker](https://app.notion.com/p/42f67ab14ecf8141b06ff3110f176de4) |

Instructor decisions appear in the classroom [Gate decisions issue](https://github.com/columbia-university-ai-games/final-anonymousanemone/issues/1). As of Dec 6 it has no posted decision for G2/G3 or G4.

## Tasks through G1

| # | Task | Role | Depends on | Status |
|---|---|---|---|---|
| 1 | Move project skills into `.claude/skills` (no symlinks), fix path references | Tech Lead | none | Done 2026-11-17 |
| 2 | Initial GDD (`project-docs/gdd.md`) | Design Lead | none | Draft done; open questions listed |
| 3 | Initial Configuration Document with role coverage (`project-docs/configuration.md`) | Tech Lead | none | Draft done |
| 4 | This plan | Producer | none | Draft done |
| 5 | Six-dimension Risk Profile and Initial Risk Register (`project-docs/risk.md`) | Producer | 2, 3 | Draft done |
| 6 | Creative Pitch (GDF 5.1) and recording, including systems diagram | Creative Director | 2, 5 | Done: G1 approved |
| 8 | Record the course-board gate dates | Producer | none | Done Nov 17. Updated Dec 6 to reflect the current board and tracker. |

## Tasks after G1 through G2

| # | Task | Role | Depends on | Status |
|---|---|---|---|---|
| 9 | Track tasks with Owner, role, acceptance criteria, dependencies | Producer | G1 approval | Replaced: tasks are in the Notion Totenbuch Tasks database |
| 10 | Choose the G2 experiment: which level or rework, and its playtest question (GDD Q1) | Design Lead | none | Done 2026-11-18: Procession; the question is GDD Q1 |
| 11 | Check syllabus G2 requirements (first playable, extension artifact, manifest fields) | Producer | 8 | To do |
| 12 | Build the first playable for the chosen experiment (`build-levels`, `splice-plates`) | Tech Lead, Art Lead | 10 | Done: the first playable is the existing Procession; no new level |
| 13 | Extend regression tests to cover the new play; keep `run_tests.py` green | QA | 12 | Done 2026-11-29: 26 suites pass in CI (Export workflow on 5cfba8b) |
| 14 | Write the role skills worth having (QA report, release check; Producer and BI are the student's; Configuration Document Section 2) | Tech Lead | 3, 11 | To do |
| 15 | Recruit at least one external player; run and log the first playtest (GDF 5.9) | Design Lead, QA, BI | 12 | Done 2026-11-29: P01 played Procession and Dangers; Playtest Log |
| 16 | Revise the level from the findings and record the finding-to-change link | Design Lead | 15 | Done: the sprint and an easier Apep (E39) were made 2026-11-29 (a599c9b, tests pass); a second player (Robin) played the build on 2026-12-05 and fought Apep five times, winning the last attempt in 7.5 s; links in the Playtest Log |
| 17 | Decide delivery format for playtesters (desktop export or web) and test that someone else can run it | Publishing and Release | 12 | Done 2026-12-05: the web export is built, the CI-built zip is the pre-release `g2-g3-prototype`, and a second person (Robin) ran the itch.io web build in their own browser on their own computer, Prologue through the Survival ending |
| 18 | Update GDD, Configuration Document, plan, Risk Register; first-playable recording | Producer | 12–17 | The four documents were refreshed Dec 6. The first-playable recording is unconfirmed in this record. |
| 19 | G2/G3 evidence package and review | Executive Producer | 18 | Prototype and evaluation evidence recorded. Submission and instructor decision are unconfirmed here. |

## G3 production baseline (Nov 29)

**In.** Four levels: the Prologue (tutorial, with its lessons built), Procession (the first playable), Dangers (fights for spells 31 to 41) and Survival (playtest fixes and its new puzzles, built). Also a sprint and an easier Apep (E39), from the playtest, built. The other built cards stay on the map to walk and read.

**Out.** New levels, puzzles in other levels, the Weighing of the Heart's puzzles, companion agents.

## Release scope locked, Dec 6

- Release scope is the minimal Journal, Prologue, Procession, Survival, and the existing Acts I–II walk-only levels. Dangers fights are outside the locked release scope.
- New minigames, major game changes, and refactors are outside the lock. Player-facing text and audio can still be changed and tuned.
- Survival's Spell 63 fire-dodge is replaced in the release scope by the water ending, which starts after the player wins the last minigame.
- **Accepted at Beta.** The minimal Journal looks rough and the sound quality is uneven.
- **Resolved.** The Procession Offerings bread-placement issue was fixed in `eb4c8c5` and brought into this checkout in `3d24eac`. [Notion task](https://app.notion.com/p/42867ab14ecf812a9c48ce36b18b49d5)

## Production estimates and acceptance

**G3 estimates.** Procession and Dangers six hours together, Survival six, and Prologue six, excluding playtests. These estimates describe the original production scope.

**Fallbacks.** The Alpha and Beta cut triggers below are historical. The platform, difficulty, and evaluation fallbacks remain part of the plan.

| Trigger | Action |
|---|---|
| Prologue lessons fail their tests by Alpha, Dec 2 | Ship the Prologue walk-only; drop the lessons |
| Survival's two new puzzles fail their tests by Beta, Dec 4 | Cut them; ship Survival as it is |
| The web export fails on a second person's machine | Hand out a desktop build and say so |
| Two players find a level too hard | Lower its difficulty by default |
| The second player is coached again in any of the five places | Record each moment in the Playtest Log and report the hypothesis as unsupported for that puzzle. The Dec 5 session needed help at Survival 59, outside those five places. |
| A game-agent run exceeds USD 1.00 (cap since Dec 6) | Publish the scripted baseline labelled "BASELINE ONLY" |

**Acceptance checks.**

| Milestone | Content | Check |
|---|---|---|
| Alpha, done Dec 4 | Every feature in the production baseline is playable, including sprint | Test suites pass and open defects are listed |
| Beta, done Dec 6 | Release scope is locked, with text and audio tuning permitted | An external player has played it, findings are triaged, the export runs on a second machine |
| Gold, due Sun Dec 13 | One tagged release candidate matching the scope lock | A second person runs it from the instructions, tests pass in CI, known defects are listed |

## Standing rules

- Commits and pushes only when the author approves, one commit at a time.
- Rebuild only named assets (`AGENTS.md`); test only the suites for edited levels while iterating, the full sweep before a gate.
- New ideas go to `ideas.md`/backlog and are compared at the next planning point.

## Gold status

The candidate tag, export verification against the scope lock, and second-person run of the candidate are pending. The current checkout still lists Dangers as playable in `godot/assets/levels.json`. [Gold task](https://app.notion.com/p/42867ab14ecf81528605c191e132ec96)

On the project repo, [Game tests](https://github.com/anonymousanemone/totenbuch-game/actions/runs/47748095610) and [Final](https://github.com/anonymousanemone/totenbuch-game/actions/runs/47748095710) passed on `8eec85d`. On the classroom repo, [Final](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/47678290210) passed and [Game tests](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/47678290207) failed in the playtrace suite on `7f92897`.

## Milestone record

**Alpha (Dec 4).** The author declared Alpha complete with Prologue, Procession, Dangers and Survival playable. The full local sweep passed 4,444 checks across 33 suites on `ad5b242`, and a local review web build opened all four levels in Chrome, with the finish screen after Survival. Accepted at Alpha: odd in-game sounds, sliding columns and other Survival visual glitches, the Journal's rough UI, limited sound-effect coverage and, on Dec 4, no mid-level saving. [Alpha task](https://app.notion.com/p/42867ab14ecf8185b0a2fe7f6ccb2ad7)

**Beta (Dec 6).** The author declared Beta complete and locked the release scope above. The Alpha evidence below includes Dangers, which was playable in the tested build. Follow-up changes through Dec 6 are recorded separately.

- **External player.** Robin played the alpha 1.0 web build from itch.io on Dec 5, Prologue to the Survival ending, with three spoken hints at Survival 59. The session is three trace files, about 97 minutes of recorded play, in the [Playtest Log](playtest-log.md) and on the tracker page [silent playtest of alpha 1.0](https://app.notion.com/p/42d67ab14ecf80c9a7e7c273edc112ea). The player reached `level_finish` in all four levels.
- **Second machine.** The same session ran the web build in the player's own browser on their own computer ([task](https://app.notion.com/p/42867ab14ecf81908b19d10444c4ceca)). No desktop build was needed.
- **Findings triaged into tasks and closed in the tracker (Dec 5).** The palm frond that left the screen in the Procession offering table is recovered by `offering_table.gd`; the Prologue sprint tutorial no longer ends on a click; Survival's Hint ladders are written (`87a15d8`); the Apep stab-count and nudge tasks are closed; Procession standards no longer glow per item; the lector line about recording the order, the Journal button flash, the "hodling" typo, the Prologue mummy-swap area and the first Survival water game's feedback line are closed; the Eater of the Ass instruction line now reads "Spear the snake when its head is fully raised and don't strike the donkey" (`7c03e8a`).
- **Game-agent.** Run on Robin's three traces: USD 0.640 and 230 s, within the USD 0.75 cap the author set on Dec 5. The validator marked one number unvalidated, a false match. [Report](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md)
- **Follow-up work.** Spell 59 gained a close view and a replayable pattern. The minimal Journal gained a gold border and horizontal icon strip, and save/resume was available after Alpha. [GDD](gdd.md#changes-since-g2g3-2026-12-06)
