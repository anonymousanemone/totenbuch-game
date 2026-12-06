# Totenbuch: Project Plan

**Status: Update (G2/G3, Alpha and Beta record).** Version 0.3, 2026-12-06 (0.2 was 2026-11-29). Proposed as the G3 baseline; it becomes Final when the instructor approves the scope. Owner: Sophia (Producer). Tasks live in the Notion Totenbuch Tasks database.

**Dates:** from the course board (`example-crew-board-sample.html`). First pitch round was 2026-11-09; G2 and G3 share one combined review.

## Gates

| Gate | Decision | Date | Status |
|---|---|---|---|
| G1 Concept | Clear, worthwhile, achievable idea to investigate? | Mon Nov 16 (recording Sun Nov 15) | Approved |
| G2 Prototype | Does the core experience have enough support to develop further? | Mon Nov 30, with G3 (recording Sat Nov 28) | Evidence assembled; review Nov 30 |
| G3 Production | Can the agreed game be completed with the time left? | Mon Nov 30, with G2 | Scope lock proposed below; review Nov 30 |
| Alpha / Beta / Gold | Acceptance checks inside Production (below) | Alpha Wed Dec 2, Beta Fri Dec 4, Gold (recording) Sat Dec 5 | Alpha declared complete by the author on Dec 4. Beta evidence recorded Dec 4–5 (Milestone record below) |
| G4 Final / Pre-Launch | Is this build ready to release? | Mon Dec 7 (recording Sat Dec 5) | |
| G5 Retrospective | What was learned; is the archive usable? | Mon Dec 14 | |

## Tasks through G1

| # | Task | Role | Depends on | Status |
|---|---|---|---|---|
| 1 | Move project skills into `.claude/skills` (no symlinks), fix path references | Tech Lead | none | Done 2026-11-17 |
| 2 | Initial GDD (`project-docs/gdd.md`) | Design Lead | none | Draft done; open questions listed |
| 3 | Initial Configuration Document with role coverage (`project-docs/configuration.md`) | Tech Lead | none | Draft done |
| 4 | This plan | Producer | none | Draft done |
| 5 | Six-dimension Risk Profile and Initial Risk Register (`project-docs/risk.md`) | Producer | 2, 3 | Draft done |
| 6 | Creative Pitch (GDF 5.1) and recording, including systems diagram | Creative Director | 2, 5 | Done: G1 approved |
| 8 | Fill gate dates from the syllabus | Producer | none | Done 2026-11-17 (course board) |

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
| 18 | Update GDD, Configuration Document, plan, Risk Register; first-playable recording | Producer | 12–17 | In progress: GDD, Configuration Document, plan and Risk Register updated 2026-11-29; the first-playable recording is not done |
| 19 | G2/G3 evidence package; request review | Executive Producer | 18 | To do |

## G3 scope lock (proposed)

**In.** Four levels: the Prologue (tutorial, with its lessons built), Procession (the first playable), Dangers (fights for spells 31 to 41) and Survival (playtest fixes and its new puzzles, built). Also a sprint and an easier Apep (E39), from the playtest, built. The other built cards stay on the map to walk and read.

**Out.** New levels, puzzles in other levels, the Weighing of the Heart's puzzles, companion agents.

## Release decisions, Dec 2

- Production focuses on Prologue, Procession, Dangers and Survival. All four are playable in the itch and review exports. Both exports hide Act III onward and keep the existing Acts I–II walk-only levels.
- Survival's Spell 63 fire-dodge is replaced in the release scope by the water ending, which starts after the player wins the last minigame.
- **G4 accepted defect (minor).** The author decided to leave the Procession Offerings placement marks and four round breads as they are. Players figure out the placements and can finish the puzzle. This does not block release. [Notion task](https://app.notion.com/p/42867ab14ecf812a9c48ce36b18b49d5)

## Production estimates and acceptance

**Estimates.** Procession and Dangers about six hours together, Survival six, Prologue six, playtests not counted. The sprint and the Apep change are built and need no further estimate.

**Fallbacks.** Drafted from risks 5 to 9 and the estimates.

| Trigger | Action |
|---|---|
| Prologue lessons fail their tests by Alpha, Dec 2 | Ship the Prologue walk-only; drop the lessons |
| Survival's two new puzzles fail their tests by Beta, Dec 4 | Cut them; ship Survival as it is |
| The web export fails on a second person's machine | Hand out a desktop build and say so |
| Two players find a level too hard | Lower its difficulty by default |
| The Dec 4 player is coached again in any of the five places | Record each moment in the Playtest Log, keep the fix open as a Beta defect, and report the hypothesis as not supported for that puzzle |
| A game-agent run passes USD 0.75 (the cap since 2026-12-05; before that, 5 minutes or USD 0.50) | Publish the scripted baseline labelled "BASELINE ONLY" |

**Acceptance checks.**

| Milestone | Content | Check |
|---|---|---|
| Alpha, Wed Dec 2 | Every in-scope feature is in and playable, the sprint included | Test suites pass. Open defects are listed |
| Beta, Fri Dec 4 | Content is complete and locked | An external player has played it, findings are triaged, the export runs on a second machine |
| Gold, Sat Dec 5 (recording) | One tagged release candidate | A second person runs it from the instructions, tests pass in CI, known defects are listed |

## Standing rules

- Commits and pushes only when the author approves, one commit at a time.
- Rebuild only named assets (`AGENTS.md`); test only the suites for edited levels while iterating, the full sweep before a gate.
- New ideas go to `ideas.md`/backlog and are compared at the next planning point.

## Open questions affecting the plan

- Whether a second person can run the export (task 17).

## Milestone record

**Alpha (Dec 4).** The author declared Alpha complete. Prologue, Procession, Dangers and Survival are playable. The full local sweep passed 4,444 checks across 33 suites on `ad5b242`, and a local review web build opened all four levels in Chrome, with the finish screen after Survival. Accepted at Alpha: odd in-game sounds, sliding columns and other Survival visual glitches, the Journal's rough UI, limited sound-effect coverage and, on Dec 4, no mid-level saving. [Alpha task](https://app.notion.com/p/42867ab14ecf8185b0a2fe7f6ccb2ad7)

**Beta evidence (Dec 4–5).**

- **External player.** Robin played the alpha 1.0 web build from itch.io on Dec 5, Prologue to the Survival ending, with no coaching. The session is three trace files, about 97 minutes of recorded play, in the [Playtest Log](playtest-log.md) and on the tracker page [silent playtest of alpha 1.0](https://app.notion.com/p/42d67ab14ecf80c9a7e7c273edc112ea). The player reached `level_finish` in all four levels.
- **Second machine.** The same session ran the web build in the player's own browser on their own computer ([task](https://app.notion.com/p/42867ab14ecf81908b19d10444c4ceca)). No desktop build was needed.
- **Findings triaged into tasks and closed in the tracker (Dec 5).** The palm frond that left the screen in the Procession offering table is recovered by `offering_table.gd`; the Prologue sprint tutorial no longer ends on a click; Survival's Hint ladders are written (`87a15d8`); the Apep stab-count and nudge tasks are closed; Procession standards no longer glow per item; the lector line about recording the order, the Journal button flash, the "hodling" typo, the Prologue mummy-swap area and the first Survival water game's feedback line are closed; the Eater of the Ass instruction line now reads "Spear the snake when its head is fully raised and don't strike the donkey" (`7c03e8a`).
- **Game-agent.** Run on Robin's three traces: USD 0.640 and 230 s, within the USD 0.75 cap the author set on Dec 5. The validator marked one number unvalidated, a false match. [Report](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md)
- **Offerings.** The placement marks and four round breads stayed as they were, an accepted minor defect (see "Release decisions, Dec 2").
- **CI.** `Game tests` passed on `56e1bec`. `Final` failed there at its generated-files check; `python -m team render` regenerated `agent-team/team.json` and `agent-team/board.html` to include the two Dec 5 handoffs.
