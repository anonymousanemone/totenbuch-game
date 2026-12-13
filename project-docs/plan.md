# Totenbuch: Project Plan

**Status: G4 Final, Gold tagged.** Version 0.5, updated 2026-12-12 (previous version 0.4). Owner: Sophia (Producer). Tasks live in the Notion Totenbuch Tasks database.

## Changes since G2/G3 (2026-12-12)

- **Gold tagged.** On Dec 12 the author tagged `gold-1.0` on the newest commit on `main`, which records the release. Its game is the build deployed on itch.io since Dec 8, made from `122b095`. The commits differ, but the release matches the deployed build bit for bit ([evidence](configuration.md#gold-build-identity)). [Gold status](#gold-status)
- **Milestones.** Alpha was declared complete Dec 4. Beta was declared complete Dec 6 after the external web playtest, second-machine check, and triage. The author locked release scope and recorded the remaining rough edges below. [Beta task](https://app.notion.com/p/42867ab14ecf81788e68d870ba935d1b)
- **Gold and reviews.** Gold is due Dec 13 in the tracker. G4 recording is due Dec 14 by 11:59 p.m. G5 is Dec 18 at 7 p.m. [Gold task](https://app.notion.com/p/42867ab14ecf81528605c191e132ec96) · [G4 tracker](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3) · [G5 tracker](https://app.notion.com/p/42f67ab14ecf8141b06ff3110f176de4)

The [course board](../agent-team/board.html) supplies the gate dates and the tracker supplies the production milestone due dates. The first pitch round was Nov 9. G2 and G3 shared one review.

## Gates

| Gate | Decision | Date | Status |
|---|---|---|---|
| G1 Concept | Clear, worthwhile, achievable idea to investigate? | Mon Nov 16 (recording Sun Nov 15) | Approved |
| G2 Prototype | Does the core experience have enough support to develop further? | Mon Nov 30, with G3 (recording Sat Nov 28) | Prototype evidence assembled. Instructor decision not posted. |
| G3 Production | Can the agreed game be completed with the time left? | Mon Nov 30, with G2 | Production baseline recorded below. Instructor decision not posted. |
| Alpha / Beta / Gold | Acceptance checks inside Production (below) | Gold Sun Dec 13 (tracker) | Alpha declared complete by the author on Dec 4. Beta declared complete and release scope locked by the author on Dec 6. Gold tagged `gold-1.0` on Dec 12 (Gold status below) |
| G4 Final / Pre-Launch | Is this build ready to release? | Mon Dec 14, recording by 11:59 p.m. | Evidence assembled around `gold-1.0`; recording and instructor decision pending. [G4 tracker](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3) |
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
| 11 | Check syllabus G2 requirements (first playable, extension artifact, manifest fields) | Producer | 8 | Done 2026-12-12: the game-agent tool bundle is the extension artifact, with its manifest in `tools/game_agent_manifest.json` ([Configuration §5](configuration.md#5-executable-extension-artifact-syllabus-requirement)) |
| 12 | Build the first playable for the chosen experiment (`build-levels`, `splice-plates`) | Tech Lead, Art Lead | 10 | Done: the first playable is the existing Procession; no new level |
| 13 | Extend regression tests to cover the new play; keep `run_tests.py` green | QA | 12 | Done 2026-11-29: 26 suites pass in CI (Export workflow on 5cfba8b) |
| 14 | Write the role skills worth having (QA report, release check; Producer and BI are the student's; Configuration Document Section 2) | Tech Lead | 3, 11 | Replaced 2026-12-12 by the QA agent (team-qa), which writes QA reports and runs the release checks |
| 15 | Recruit at least one external player; run and log the first playtest (GDF 5.9) | Design Lead, QA, BI | 12 | Done 2026-11-29: P01 played Procession and Dangers; Playtest Log |
| 16 | Revise the level from the findings and record the finding-to-change link | Design Lead | 15 | Done: the sprint and an easier Apep (E39) were made 2026-11-29 (a599c9b, tests pass); a second player (Robin) played the build on 2026-12-05 and fought Apep five times, winning the last attempt in 7.5 s; links in the Playtest Log |
| 17 | Decide delivery format for playtesters (desktop export or web) and test that someone else can run it | Publishing and Release | 12 | Done 2026-12-05: the web export is built, the CI-built zip is the pre-release `g2-g3-prototype`, and a second person (Robin) ran the itch.io web build in their own browser on their own computer, Prologue through the Survival ending |
| 18 | Update GDD, Configuration Document, plan, Risk Register; first-playable recording | Producer | 12–17 | The four documents were refreshed Dec 6. The first-playable recording is unconfirmed in this record. |
| 19 | G2/G3 evidence package and review | Executive Producer | 18 | Prototype and evaluation evidence recorded. Submission and instructor decision are unconfirmed here. |

## G3 production baseline (Nov 29)

**In.** Four levels: the Prologue (tutorial, with its lessons built), Procession (the first playable), Dangers (fights for spells 31 to 41) and Survival (playtest fixes and its new puzzles, built). Also a sprint and an easier Apep (E39), from the playtest, built. The other built cards stay on the map to walk and read.

**Out.** New levels, puzzles in other levels, the Weighing of the Heart's puzzles, companion agents.

## Release scope locked, Dec 6

- Release scope includes the minimal Journal, all four playable levels (Prologue, Procession, Dangers, and Survival), and the existing Acts I–II walk-only levels.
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
| Gold, done Dec 12 (`gold-1.0`; game built from `122b095`) | One tagged release candidate matching the scope lock | A second person runs it from the instructions, tests pass in CI, known defects are listed |

## Standing rules

- Commits and pushes only when the author approves, one commit at a time.
- Rebuild only named assets (`AGENTS.md`); test only the suites for edited levels while iterating, the full sweep before a gate.
- New ideas go to `ideas.md`/backlog and are compared at the next planning point.

## Gold status

**Candidate.** Tag `gold-1.0` on the newest commit on `main`. Its game was built from `122b095` (Dec 7, "saved new audio"); the commit differs, but the released files match the deployed build bit for bit ([build identity](configuration.md#gold-build-identity)). It is the build at [anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game), uploaded Dec 8, and the build P03 played. Its scope is the lock above: Prologue, Procession, Dangers and Survival playable, with Acts I–II walk-only. Later commits change no game code, scenes or assets used in play.

**CI.** On the classroom repo, [Game tests](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/48816681971) and [Final](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/48816682005) passed on `87a7928` on Dec 11. Against `122b095`, that commit changes only source `.mdp` art, five unused menu PNGs, docs, and a test timing fix (`godot/tests/playtest_trace_regressions.gd`). CI did not run on `122b095` itself.

**Second person.** P03, a new external player, played the deployed Gold build on Dec 11 from the Prologue to the Survival ending, uncoached. [Playtest Log](playtest-log.md#december-11-2026--release-playtest-of-gold)

**Build.** `Totenbuch-gold-1.0-web.zip` (web target) and `Totenbuch-gold-1.0-itch.zip` (sequential play), both exported from a clean checkout of `122b095`. SHA-256 values are in the [Configuration Document](configuration.md#browser-release-configuration). [Gold task](https://app.notion.com/p/42867ab14ecf81528605c191e132ec96)

**Accepted defects.** None stops a player finishing a level. P03 finished all four with every one of them present. Each stays open in the tracker.

| Defect | Why it is acceptable for Gold |
|---|---|
| Few and uneven sound effects | The quality is fine; some sounds don't suit, and replacing every effect is too much for this release |
| Minimal, rough Journal | It works, and no player has been blocked by its look |
| No cue that an [enter] minigame has begun | The instruction line says to press [enter] |
| Ra does not list missing offerings | The player can check the procession; P01.5 and P03 finished |
| Dragged items snap in two ways | Both ways place the piece correctly |
| A carried Survival sail is held up in front of him | It looks awkward but blocks nothing |
| The sheaf snake can be waited out | It makes the fight easier, not impossible |
| Offerings placement marks and round breads are hard to read | Players take time but finish |
| The tall snake fight (e33) lags and freezes briefly on first entry (accepted Dec 9) | The fight still plays and can be won; P03 won it on the third attempt |
| Release-playtest problems 1–12 ([triage](playtest-log.md#release-triage)) | P03 finished every level; each is wording, hints, sound or tuning work inside the scope lock |

The [G4 tracker](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3) lists the first eight with their tasks. The e33 lag has its own Notion tasks: [freeze](https://app.notion.com/p/43067ab14ecf8131a11fd6139fa34630) and [lag](https://app.notion.com/p/43067ab14ecf808eaab7e0c23c2b4ea2).

## Milestone record

**Alpha (Dec 4).** The author declared Alpha complete with Prologue, Procession, Dangers and Survival playable. The full local sweep passed 4,444 checks across 33 suites on `ad5b242`, and a local review web build opened all four levels in Chrome, with the finish screen after Survival. Accepted at Alpha: odd in-game sounds, sliding columns and other Survival visual glitches, the Journal's rough UI, limited sound-effect coverage and, on Dec 4, no mid-level saving. [Alpha task](https://app.notion.com/p/42867ab14ecf8185b0a2fe7f6ccb2ad7)

**Beta (Dec 6).** The author declared Beta complete and locked the release scope above. The Alpha evidence below covers all four playable levels. Follow-up changes through Dec 6 are recorded separately.

- **External player.** Robin played the alpha 1.0 web build from itch.io on Dec 5, Prologue to the Survival ending, with three spoken hints at Survival 59. The session is three trace files, about 97 minutes of recorded play, in the [Playtest Log](playtest-log.md) and on the tracker page [silent playtest of alpha 1.0](https://app.notion.com/p/42d67ab14ecf80c9a7e7c273edc112ea). The player reached `level_finish` in all four levels.
- **Second machine.** The same session ran the web build in the player's own browser on their own computer ([task](https://app.notion.com/p/42867ab14ecf81908b19d10444c4ceca)). No desktop build was needed.
- **Findings triaged into tasks and closed in the tracker (Dec 5).** The palm frond that left the screen in the Procession offering table is recovered by `offering_table.gd`; the Prologue sprint tutorial no longer ends on a click; Survival's Hint ladders are written (`87a15d8`); the Apep stab-count and nudge tasks are closed; Procession standards no longer glow per item; the lector line about recording the order, the Journal button flash, the "hodling" typo, the Prologue mummy-swap area and the first Survival water game's feedback line are closed; the Eater of the Ass instruction line now reads "Spear the snake when its head is fully raised and don't strike the donkey" (`7c03e8a`).
- **Game-agent.** Run on Robin's three traces: USD 0.640 and 230 s, within the USD 0.75 cap the author set on Dec 5. The validator marked one number unvalidated, a false match. [Report](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md)
- **Follow-up work.** Spell 59 gained a close view and a replayable pattern. The minimal Journal gained a gold border and horizontal icon strip, and save/resume was available after Alpha. [GDD](gdd.md#changes-since-g2g3-2026-12-12)
