# Totenbuch: Risk Profile and Risk Register

**Status: Update (G2/G3, Alpha and Beta record).** Version 0.3, 2026-12-06 (0.2 was 2026-11-29). Owner: Sophia (Producer). Updated at G2/G3 and through G4 (GDF 3.5, 5.4).

**Changes since G1 (2026-11-29).** No rating changed. The reasons:

- **Technology, Medium (unchanged).** The export now exists and the 26 suites pass in CI, but nobody else has run the export, and the CI workflow for pull requests (`tests.yml`) has not passed yet: its first run (2026-11-30) did not start because of a billing block on GitHub's hosted runner, so it now uses the course runner. Its latest run there passed 25 of 26 suites; `dangers` exceeded the 60-second limit.
- **Genre / Mechanics, Medium (unchanged).** The first external playtest used the core loop end to end. It was one coached player, so it neither raises nor lowers the rating. New risk 7 records the coaching.
- **Timeline, High (unchanged).** Production still runs only Dec 1–5.
- **Business / Audience, Medium (unchanged).** One player is not enough to move it.
- **Register.** Risks 5 to 7 now each name a trigger and an action. Four risks are new: 8 (Alpha slips), 9 (the game-agent exceeds its cap), 10 (text and hints at Beta) and 11 (playtest fixes at Gold).

**Changes since G2/G3 (2026-12-06). No rating was changed. Risks 6, 7, 8, 10 and 11 were closed by the author on 2026-12-06.**

- **Alpha (Dec 4).** The author declared Alpha complete; the full local sweep passed 4,444 checks across 33 suites on `ad5b242`. Risk 8's trigger did not occur.
- **Export (Dec 5).** A second person, Robin, ran the itch.io web build in their own browser on their own computer, Prologue through the Survival ending. Risk 6's trigger did not occur and no desktop build was needed.
- **Playtest (Dec 5).** Robin's session is in the [Playtest Log](playtest-log.md). The traces show no Hint presses in Prologue, Procession or Dangers, and three in Survival 59, which had no hint phases then. The author's notes record one moment of help: three spoken hints at Survival 59. None of risk 7's five places was coached.
- **Game-agent (Dec 5).** One run on Robin's three traces cost USD 0.640 in 230 s, within the USD 0.75 cap set on Dec 5. Risk 9's trigger did not occur.
- **CI.** `Game tests` passed on `56e1bec`. `Final` had failed at its generated-files check and the team files were regenerated with `python -m team render`.

**Evidence used.**

- This repo: git history (67 commits, 2026-10-13 to 2026-11-15) and the playtest notes from 2026-10-15 (`ideas.md`, `TODO.md`).
- The midterm excerpt of this game (`game-dev-f26/midterms/anonymousanemone`, spells 31–32):
  - its evaluation (`EVALUATION.md`, `reports/held-out-final.md`)
  - its peer playtest (`PEER-NOTES.md`, 2026-11-07)
  - its agent-team log (`AGENT-TEAM.md`)

**Gate dates** (course board, `example-crew-board-sample.html`):

- **G1:** Mon Nov 16
- **G2/G3:** combined review Mon Nov 30, recording Sat Nov 28
- **G4:** Mon Dec 7, recording Sat Dec 5
- **G5:** Mon Dec 14

## Risk Profile

| Dimension | Rating | Evidence |
|---|---|---|
| **IP / Concept** | Low | **Art:** from Lepsius's *Todtenbuch* (1842), which is public domain. The digital edition is credited to Dr. Marcus Müller (Totenbuch-Projekt, Bonn), hosted by UB Heidelberg / Propylaeum-DOK. **Font:** Old Fax (George Blackwell), CC BY 4.0, unmodified. **HUD borders and icons:** made with Claude Code. **Davis (1894) translations:** an 1894 publication, so public domain; the game uses a scan, and a scan does not renew copyright. I plan to modify his translations, and they will be credited as adapted from Davis. **Concept:** clear, and five levels are built. |
| **Business / Audience** | Medium | **Subject:** niche (Egyptology), but the topic and the way it is built are unusual: the player restores a real papyrus by looking at its drawings. The concept draws interest. The risk lies in the implementation: whether each game is actually fun to play, not only a good idea. **Evidence so far:** two small playtests, one player each (2026-10-15 on this game; 2026-11-07 on the midterm excerpt). Both were about difficulty and pace. **2026-11-29:** one external player (P01) played Procession and Dangers, coached in five places (Playtest Log). |
| **Technology** | Medium | **The export** is built (a CI-built web zip, the pre-release `g2-g3-prototype`), and a second person ran the itch.io web build on their own computer on 2026-12-05. **CI:** the Export workflow runs the 26 suites by hand, and all passed on 5cfba8b. `Game tests` (`tests.yml`) runs them on every pull request and push, and its latest run failed one suite, `dangers`, on the 60-second limit. |
| **Team** | Medium | **Role artifacts:** they exist for Design, Tech and Art. Narrative and Audio is student-directed, using the writing skills (a subagent was ineffective because the text needs tight control). QA has test suites only. Producer, BI and Release are planned. **Capacity:** I am the only reviewer for every commit, art fix and gate. |
| **Genre / Mechanics** | Medium | **Built:** the core loop and minigames, covered by regression tests. **Tested once (2026-11-29):** P01 read 8 descriptions before the first move and still used 4 hints in Standards. P01 needed help in Offerings, the Eater of the Ass fight and Apep (17 failed tries, then the author took over). One player, coached; not a trend. |
| **Timeline** | High | **Time:** 13 days from G1 to the G2/G3 review (Nov 30, recording Nov 28), including Thanksgiving. Production runs only Dec 1–5 before G4. **Work due:** G2 needs a first playable, an evaluation, and an external playtest. **Past pace:** most commits came 2026-10-13 to 10-27; November went largely to the midterm (8 commits). |

**How the risks combine.** Technology, Genre/Mechanics and Timeline all depend on one G2 build. The cheapest single response is to use a level that is already built, so one experiment tests all three. Timeline is the one High.

## Risk Register

| # | Risk | Evidence or trigger | Impact / likelihood | Role | Mitigation | Contingency | Status / next check |
|---|---|---|---|---|---|---|---|
| 1 | If the G2 build needs a new level, it won't be ready to playtest before the review. | Nothing playable two weeks before the review | High / High: 13 days to the review, including Thanksgiving; November pace was slow | Producer | Use an already built level for G2 | The G2 build uses a built level only; the new level moves to after G3 | Closed 2026-11-29: the G2 build is the existing Procession; no new level (GDD §7) |
| 5 | If a level's difficulty is set from my own play, new players will find it too easy or quit. | Playtest: 35, 36 and 39 too easy; spell 32 had no wins in 6 tries. Next cases: Survival's playtest fixes and its two new puzzles. Trigger: two players find a level too hard | Medium / High: both playtests found this | Design Lead, BI | Tune from playtest numbers (attempts, time, thrusts per kill), not my own runs; at least two players before deciding | When two players find a level too hard, lower its difficulty by default | Open; each playtest, Survival first. 2026-11-29: P01 failed E39 17 times, E32 11 times and E35 6 times. An easier E39 (slower final wave, slightly larger hit area) was made 2026-11-29 and passes its tests. 2026-12-05: Robin played it, with 5 attempts and a 7.5 s win on the last. The Apep stab-count and "maybe life is not the way" nudge tasks were closed the same day |
| 6 | If the export fails on another machine, playtesters can't run the build. | The build fails on a second person's machine | High / Medium: the export is built, and a run on a second machine is not yet checked | Publishing & Release | Test the export and a run on another machine early; the CI-built zip is the pre-release `g2-g3-prototype` | If the web export fails on a second person's machine, hand out a desktop build (macOS and Windows presets exist, untested) and say so | Closed 2026-12-06. 2026-12-05: Robin ran the itch.io web build on their own computer, Prologue to the Survival ending |
| 7 | If players need coaching to start a puzzle, the hypothesis that players who look before acting solve without hints cannot be tested. | 2026-11-29: P01 was coached in five places (Standards, the goose step, Haul, the offerings table, the Eater of the Ass fight) and did not see the faint bread marks | Medium / High: one player, five places | Design Lead, QA | Make the bread marks and the ass's head readable; play the next session with no coaching | If the Dec 4 player is coached in any of the five places again, record each moment in the Playtest Log, keep that fix open as a Beta defect, and report the hypothesis as not supported for that puzzle | Closed 2026-12-06. 2026-12-05: the external playtest was run without coaching in the five places; the traces show no Hint presses in Prologue, Procession or Dangers (Playtest Log) |
| 8 | If Alpha (Dec 2) slips, there is no time left to fix, playtest and package before G4. | Alpha check on Dec 2 fails: a suite fails, or an in-scope feature is not playable. Production runs only Dec 1–5 | High / Medium: the Prologue lessons and Survival's two puzzles are still unbuilt | Producer | Build the Prologue lessons and Survival's puzzles first; run the suites at Alpha | Use the plan's fallbacks: ship the Prologue walk-only at Alpha; cut Survival's two new puzzles at Beta | Closed 2026-12-06. 2026-12-04: Alpha declared complete by the author (4,444 checks, 33 suites, `ad5b242`); the Prologue lessons and Survival's puzzles are built |
| 9 | If the game-agent run exceeds its cap, its report is lost or the evaluation costs more than planned. | A run passes USD 0.75 (before 2026-12-05: 5 minutes or USD 0.50). The Sonnet trial cost USD 0.294 against a USD 0.25 cap and stopped | Low / Medium: one trial, and the cap is now doubled | Tech Lead | A cap of USD 0.75 per run and no time limit (raised 2026-12-05), no retries, enforced by `tools/run_game_agent.py`; `tools/check_report.py` validates the output | `tools/run_game_agent.py` publishes the scripted baseline labelled "BASELINE ONLY" instead of the report | Watching. 2026-12-05: the run on Robin's traces cost USD 0.640 in 230 s, within the USD 0.75 cap |
| 10 | If text and hints aren't done by Beta, the content cannot be locked. | The Beta check (Fri Dec 4) fails: content is not complete and locked | Medium / Medium | Producer | — | — | Closed 2026-12-06. 2026-12-05: Survival's Hint ladders were written (`87a15d8`) and the Prologue, Procession and Dangers hint and text tasks from the playtest were closed |
| 11 | If playtest fixes don't finish by Gold, there are no spare days before G4. | Playtest fixes still open on Sat Dec 5; G4 is Mon Dec 7 | Medium / High | Producer | — | — | Closed 2026-12-06. 2026-12-05: the playtest findings were turned into tasks and closed in the tracker (Plan, Milestone record) |
