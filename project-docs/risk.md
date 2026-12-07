# Totenbuch: Risk Profile and Risk Register

**Status: G4 update, Beta complete.** Version 0.4, updated 2026-12-06 (previous version 0.3). Owner: Sophia (Producer). Updated at G2/G3 and through G4 (GDF 3.5, 5.4).

## Changes since G2/G3 (2026-12-06)

Ratings carry forward. The author closed risks 6, 7, 8, 10 and 11 on Dec 6.

- **Alpha and Beta.** Alpha was declared complete Dec 4 and Beta Dec 6. The release scope is locked. The author accepted rough Journal visuals and uneven sounds, and kept text and audio tuning available. The Procession Offerings bread-placement issue is fixed. [Scope and milestones](plan.md#release-scope-locked-dec-6)
- **Second machine and coaching.** Robin completed the Alpha web build Dec 5 on their own computer. The observer supplied three spoken hints at Survival 59, outside the five places tracked by risk 7. The revised water-line interaction still needs evidence from the Gold candidate. [Playtest Log](playtest-log.md#december-5-2026--web-playtest-of-alpha-10)
- **Game-agent cap.** The Dec 5 run cost USD 0.640 under the then-current USD 0.75 cap. A Dec 6 experimental rerun reached USD 0.756 and stopped at that cap. The author raised the cap to USD 1.00 per run. Risk 9 remains Watching. [Evaluation record](configuration.md#4-game-agent)
- **Gold verification.** On the project repo, [Game tests](https://github.com/anonymousanemone/totenbuch-game/actions/runs/47748095610) and [Final](https://github.com/anonymousanemone/totenbuch-game/actions/runs/47748095710) passed on `8eec85d`. On the classroom repo, [Final](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/47678290210) passed and [Game tests](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/47678290207) failed in the playtrace suite on `7f92897`. The exact Gold candidate and its second-machine verification are pending. [Gold status](plan.md#gold-status)

## Changes since G1 (G2/G3 snapshot)

The ratings were unchanged at G2/G3.

- **Technology, Medium.** The manual export workflow passed all 26 suites and the export awaited a second-machine run. A billing block moved pull-request tests to the course runner. One early run timed out in Dangers at the old 60-second limit.
- **Genre / Mechanics, Medium (unchanged).** The first external playtest used the core loop end to end. It was one coached player, so it neither raises nor lowers the rating. New risk 7 records the coaching.
- **Timeline, High (unchanged).** The original production window ran Dec 1–5.
- **Business / Audience, Medium (unchanged).** One player is not enough to move it.
- **Register.** Risks 5 to 7 now each name a trigger and an action. Four risks are new: 8 (Alpha slips), 9 (the game-agent exceeds its cap), 10 (text and hints at Beta) and 11 (playtest fixes at Gold).

**Evidence used.**

- This repo: git history (67 commits, 2026-10-13 to 2026-11-15) and the playtest notes from 2026-10-15 (`ideas.md`, `TODO.md`).
- The midterm excerpt of this game (`game-dev-f26/midterms/anonymousanemone`, spells 31–32):
  - its evaluation (`EVALUATION.md`, `reports/held-out-final.md`)
  - its peer playtest (`PEER-NOTES.md`, 2026-11-07)
  - its agent-team log (`AGENT-TEAM.md`)

**Gate dates** from the [course board](../agent-team/board.html).

- **G1:** Mon Nov 16
- **G2/G3:** combined review Mon Nov 30, recording Sat Nov 28
- **G4:** Mon Dec 14, recording by 11:59 p.m. [G4 tracker](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3)
- **G5:** Fri Dec 18 at 7 p.m. [G5 tracker](https://app.notion.com/p/42f67ab14ecf8141b06ff3110f176de4)

## Risk Profile

| Dimension | Rating | Evidence |
|---|---|---|
| **IP / Concept** | Low | **Art:** from Lepsius's *Todtenbuch* (1842), which is public domain. The digital edition is credited to Dr. Marcus Müller (Totenbuch-Projekt, Bonn), hosted by UB Heidelberg / Propylaeum-DOK. **Font:** Old Fax (George Blackwell), CC BY 4.0, unmodified. **HUD borders and icons:** made with Claude Code. **Davis (1894) translations:** an 1894 publication, so public domain; the game uses a scan, and a scan does not renew copyright. I plan to modify his translations, and they will be credited as adapted from Davis. **Concept:** clear, and eleven map cards have scenes in the checkout. The release scope is recorded in the plan. |
| **Business / Audience** | Medium | **Subject:** niche (Egyptology), but the topic and the way it is built are unusual: the player restores a real papyrus by looking at its drawings. The concept draws interest. The risk lies in the implementation: whether each game is actually fun to play, not only a good idea. **Evidence:** two early playtests focused on difficulty and pace. P01 tried Procession and Dangers on Nov 29. Robin completed the four-level Alpha on Dec 5. The individual sessions show where players struggled. [Playtest Log](playtest-log.md) |
| **Technology** | Medium | **Alpha web export** ran on a second machine Dec 5. **CI:** both workflows passed on the project repo’s `8eec85d`. The classroom build on `7f92897` passed Final and failed the playtrace suite. See [CI evidence](plan.md#gold-status). |
| **Team** | Medium | **Role artifacts:** they exist for Design, Tech and Art. Narrative and Audio is student-directed, using the writing skills (a subagent was ineffective because the text needs tight control). QA has test suites only. The student covers Producer, BI and Release. The game-agent supplies telemetry analysis and the export-agent packages review builds. **Capacity:** I am the only reviewer for every commit, art fix and gate. |
| **Genre / Mechanics** | Medium | **Built:** the core loop and minigames, covered by regression tests. **First external session (Nov 29):** P01 read 8 descriptions before the first move and still used 4 hints in Standards. P01 needed help in Offerings, the Eater of the Ass fight and Apep (17 failed tries, then the author took over). Robin’s Dec 5 session needed three spoken hints at Survival 59. The two sessions used different builds. [Playtest Log](playtest-log.md) |
| **Timeline** | High | **Time:** 13 days from G1 to the G2/G3 review (Nov 30, recording Nov 28), including Thanksgiving. The current production window runs Dec 1–13, with Gold due Dec 13 and G4 recording due Dec 14. **Work due:** verify the exact Gold build and assemble G4 evidence. **Past pace:** most commits came 2026-10-13 to 10-27; November went largely to the midterm (8 commits). |

**How the risks combine.** Technology, Genre/Mechanics and Timeline all depend on one G2 build. The cheapest single response is to use a level that is already built, so one experiment tests all three. Timeline is the one High.

## Risk Register

| # | Risk | Evidence or trigger | Impact / likelihood | Role | Mitigation | Contingency | Status / next check |
|---|---|---|---|---|---|---|---|
| 1 | If the G2 build needs a new level, it won't be ready to playtest before the review. | Nothing playable two weeks before the review | High / High: 13 days to the review, including Thanksgiving; November pace was slow | Producer | Use an already built level for G2 | The G2 build uses a built level only; the new level moves to after G3 | Closed 2026-11-29: the G2 build is the existing Procession; no new level (GDD §7) |
| 5 | If a level's difficulty is set from my own play, new players will find it too easy or quit. | Playtest: 35, 36 and 39 too easy; spell 32 had no wins in 6 tries. Next cases: Survival's playtest fixes and its two new puzzles. Trigger: two players find a level too hard | Medium / High: both playtests found this | Design Lead, BI | Tune from playtest numbers (attempts, time, thrusts per kill), not my own runs; at least two players before deciding | When two players find a level too hard, lower its difficulty by default | Open; each playtest, Survival first. 2026-11-29: P01 failed E39 17 times, E32 11 times and E35 6 times. An easier E39 (slower final wave, slightly larger hit area) was made 2026-11-29 and passes its tests. 2026-12-05: Robin played it, with 5 attempts and a 7.5 s win on the last. The Apep stab-count and "maybe life is not the way" nudge tasks were closed the same day |
| 6 | If the export fails on another machine, playtesters can't run the build. | The build fails on a second person's machine | High / Medium at G3 | Publishing & Release | Test the export and a run on another machine early; the CI-built zip is the pre-release `g2-g3-prototype` | If the web export fails on a second person's machine, hand out a desktop build (macOS and Windows presets exist, untested) and say so | Closed 2026-12-06. 2026-12-05: Robin ran the itch.io web build on their own computer, Prologue to the Survival ending |
| 7 | If players need coaching to start a puzzle, the hypothesis that players who look before acting solve without hints cannot be tested. | 2026-11-29: P01 was coached in five places (Standards, the goose step, Haul, the offerings table, the Eater of the Ass fight) and did not see the faint bread marks | Medium / High: one player, five places | Design Lead, QA | Make the bread marks and the ass's head readable; play the next session with no coaching | If the next player is coached in any of the five places, record each moment in the Playtest Log, keep that fix open as a Beta defect, and report the hypothesis as not supported for that puzzle | Closed 2026-12-06. 2026-12-05: the external playtest was run without coaching in the five places; the traces show no Hint presses in Prologue, Procession or Dangers (Playtest Log) |
| 8 | If Alpha (Dec 2) slips, there is no time left to fix, playtest and package before G4. | Original Alpha trigger: a suite fails, or an in-scope feature is missing | High / Medium at G3, when the Prologue lessons and Survival’s puzzles were still being built | Producer | Build the Prologue lessons and Survival's puzzles first; run the suites at Alpha | Use the plan's fallbacks: ship the Prologue walk-only at Alpha; cut Survival's two new puzzles at Beta | Closed 2026-12-06. 2026-12-04: Alpha declared complete by the author (4,444 checks, 33 suites, `ad5b242`); the Prologue lessons and Survival's puzzles are built |
| 9 | If the game-agent exceeds its budget, the evaluation costs more than planned or falls back to the scripted baseline. | A run exceeds USD 1.00 (current cap). Earlier runs reached lower historical caps. | Low / Medium | Tech Lead | `tools/run_game_agent.py` passes the cap to the CLI and checks returned cost. `tools/check_report.py` validates completed reports. No retries by default. | Publish the scripted baseline labelled "BASELINE ONLY" for a failed, over-budget, or timed-out wrapper run | Watching. Dec 5: USD 0.640 under the USD 0.75 cap. Dec 6: one experimental run reached USD 0.756 and stopped, then the cap was raised to USD 1.00. [Evaluation](configuration.md#4-game-agent) |
| 10 | If text and hints aren't done by Beta, the content cannot be locked. | Release scope cannot be locked because required text or hints are missing | Medium / Medium | Producer | — | — | Closed Dec 6 when the author declared Beta complete and locked scope. Survival’s Hint ladders were integrated in `87a15d8`. Player-facing text and audio can still be tuned. |
| 11 | If playtest fixes don't finish by Gold, there are no spare days before G4. | Triaged release fixes still open at Gold on Dec 13, ahead of G4 on Dec 14 | Medium / High | Producer | — | — | Closed 2026-12-06. 2026-12-05: the playtest findings were turned into tasks and closed in the tracker (Plan, Milestone record) |
