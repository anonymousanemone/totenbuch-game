# Totenbuch: Risk Profile and Risk Register

**Status: Initial (G1).** Version 0.1, 2026-11-17. Owner: Sophia (Producer). Updated at G2/G3 and through G4 (GDF 3.5, 5.4).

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
| **Business / Audience** | Medium | **Subject:** niche (Egyptology), but the topic and the way it is built are unusual: the player restores a real papyrus by looking at its drawings. The concept draws interest. The risk lies in the implementation: whether each game is actually fun to play, not only a good idea. **Evidence so far:** two small playtests, one player each (2026-10-15 on this game; 2026-11-07 on the midterm excerpt). Both were about difficulty and pace. |
| **Technology** | Medium | **The export** is untested. **CI:** the midterm had one (29 tests passed on GitHub); this repo has none. |
| **Team** | Medium | **Role artifacts:** they exist for Design, Tech and Art. Narrative and Audio is student-directed, using the writing skills (a subagent was ineffective because the text needs tight control). QA has test suites only. Producer, BI and Release are planned. **Capacity:** I am the only reviewer for every commit, art fix and gate. |
| **Genre / Mechanics** | Medium | **Built:** the core loop and minigames, covered by regression tests. **Not yet tested:** the graded hints and whether players notice before they act. |
| **Timeline** | High | **Time:** 13 days from G1 to the G2/G3 review (Nov 30, recording Nov 28), including Thanksgiving. Production runs only Dec 1–5 before G4. **Work due:** G2 needs a first playable, an evaluation, and an external playtest. **Past pace:** most commits came 2026-10-13 to 10-27; November went largely to the midterm (8 commits). |

**How the risks combine.** Technology, Genre/Mechanics and Timeline all depend on one G2 build. The cheapest single response is to use a level that is already built, so one experiment tests all three. Timeline is the one High.

## Risk Register

| # | Risk | Evidence or trigger | Impact / likelihood | Role | Mitigation | Contingency | Status / next check |
|---|---|---|---|---|---|---|---|
| 1 | If the G2 build needs a new level, it won't be ready to playtest before the review. | Nothing playable two weeks before the review | High / High: 13 days to the review, including Thanksgiving; November pace was slow | Producer | Use an already built level for G2 | The G2 build uses a built level only; the new level moves to after G3 | Closed 2026-11-29: the G2 build is the existing Procession; no new level (GDD §7) |
| 5 | If a level's difficulty is set from my own play, new players will find it too easy or quit. | Playtest: 35, 36 and 39 too easy; spell 32 had no wins in 6 tries. Next cases: Survival's playtest fixes and its two new puzzles | Medium / High: both playtests found this | Design Lead, BI | Tune from playtest numbers (attempts, time, thrusts per kill), not my own runs; at least two players before deciding | Lower the difficulty by default | Open; each playtest, Survival first |
| 6 | If the export fails on another machine, playtesters can't run the build. | The build fails on a second person's machine | High / Medium: the export is untested | Publishing & Release | Test the export and a run on another machine early | — | Open; before the first playtest |
