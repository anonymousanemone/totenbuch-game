# Totenbuch: Configuration Document

**Status: Update (G2/G3).** Version 0.2, 2026-11-29. Owner: Sophia (Tech Lead, with Creative Director approval). Gate Approver: instructor.

## Changes since G1 (2026-11-29)

- **Game agent position: about the game.** The game-agent is a telemetry analyst for desktop playtest traces (Section 4).
- **game-agent.** Budgets set 2026-11-30: 5 minutes and USD 0.50 per run, a baseline-only fallback, and an output check (`tools/run_game_agent.py`, `tools/check_report.py`). It now has a scripted baseline (`tools/trace_summary.py`) and one live evaluation, on Sonnet 5.5: USD 0.294 against a USD 0.25 cap, so it stopped. The per-run cap is now USD 0.50. [Evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md)
- **export-agent.** Added for review builds (web and desktop).
- **CI.** `.github/workflows/` now holds the course `final.yml`, the by-hand `export.yml` (runs the 26 suites, then exports) and `tests.yml`, which runs the suites on every pull request and push to `main`. `tests.yml` was pushed 2026-11-29. Its first run, on GitHub's hosted runner, did not start because of a billing block, so it now uses the course runner like `final.yml`. It has not passed yet. `Final` failed the same day because the generated team files were stale after the handoff decisions were filled in; they are re-rendered (`python -m team render`) and the next push checks them.
- **Handoff.** The 2026-11-22 Tech Lead to QA note carries the student decision.

Describes how production work is delegated to agents and where their configuration lives. Tags: **[Exists]** the artifact is in the repo, **[Planned]** not yet written, **[Open]**. The about-the-game agent has a live evaluation record in §4.

## 1. Shared settings

| Item | Value |
|---|---|
| Coding agent | Claude Code (desktop app), model chosen per session **[Open]**: record model/version in each task |
| Repository | `github.com/anonymousanemone/totenbuch-game`, branch `main`; CI in `.github/workflows/` (`final.yml`, `export.yml` by hand, `tests.yml` on pull requests and pushes) |
| Project instructions | `CLAUDE.md` → `AGENTS.md` (asset-rebuild rules, tests, movable objects, minigame view) |
| Project skills | `.claude/skills/<name>/SKILL.md` (moved from `skills/`, 2026-11-17; no symlinks) |
| Memory | `~/.claude/projects/.../memory/` (private to the author; not part of the archive) |
| Test command | `python3 godot/tests/run_tests.py` (all suites); single level: `godot --headless --path godot -- --level=dangers --autotest` |
| Human override | Author approves every commit and push; agents never rebuild `godot/assets/` or write to `art/` without an explicit request (`AGENTS.md`) |
| Spending / timeouts | `game-agent`: USD 0.50 per run, no retries. A time limit is **[Open]**. Other agent sessions **[Open]** |
| Logging | `project-docs/decision-log.md` (one entry per session, `.claude/skills/log-decisions/SKILL.md`), git history, `TODO.md`, Asana (from G2), PPP weekly |

## 2. Role coverage map

| Role | Executable artifact | Purpose | Context | Tools / permissions | Outputs | Recipient / handoff | Evaluation | Human approval |
|---|---|---|---|---|---|---|---|---|
| **Producer** | **[Planned]** `.claude/skills/plan-cycle/SKILL.md` + Asana connector | Turn goals into tasks, PPP, risk updates | `project-docs/plan.md`, GDD, Asana | Read repo; Asana read/write; no code edits | Task list with owner, acceptance criteria, PPP draft | Author, then role agents | Task has acceptance criteria and dependency before it is accepted | Author accepts plan and scope changes |
| **Design Lead** | **[Exists]** `.claude/skills/suggest-games/SKILL.md` + `levels.md` | Propose puzzles from the drawn plate | Plate strip, `registry.json`, `levels.md`, `ideas.md` | Read; edit `ideas.md` only | Pitch (X / motivation / loop / what the player loses) | Tech Lead, Art Lead | Pitch checked against drawn art and existing level play | Author chooses what is built |
| **Tech Lead** | **[Exists]** role `agent-team/roles/tech.md`, `.claude/skills/build-levels/SKILL.md`, `.claude/skills/check-features/SKILL.md`, `.claude/skills/small-fixes/SKILL.md`, `AGENTS.md`, `tools/` | Build a level from `.mdp`, wire shared behaviour; carry the author's small-fix lists through Notion, tests and the running game | `.mdp` in `art/`, `level.json`, scene skeleton in `README.md` | Edit `godot/` and `tools/`; rebuild only named items | Saved scene, scripts, JSON | QA | Level suite passes | Author approves asset rebuilds and commits |
| **Art Lead** | **[Exists]** `.claude/skills/splice-plates/SKILL.md` (splicing and cutting), `.claude/skills/make-artwork/SKILL.md`, `.claude/skills/draft-ui/SKILL.md`, `project-docs/style-guide.md`, `project-docs/asset-list.md` | Splice and cut plates; scroll and UI art; UI drafts | `art/og_300dpi`, Old Fax font, `ui.gd`, `mockups/` | Edit art outputs in a temp dir; never write `art/` | Spliced and cut `.mdp`, sprites, HTML UI drafts | Tech Lead | Art Direction Peer Review table (GDF 5.3); pieces match plate 1:1 | Author fixes misfits |
| **Narrative and Audio** | **[Exists]** role `agent-team/roles/narrative.md`, `.claude/skills/cite-references/SKILL.md`, `.claude/skills/write-game-text/SKILL.md`, `.claude/skills/write-hints-instructions/SKILL.md`; **[Planned]** an audio skill built from patterns once the first sounds exist | Captions, translations, citations; background music (can be turned off) and sound effects | `registry.json`, Davis 1894, Lepsius; GDD feedback section | Edit JSON text and references | Sourced descriptions, instructions, feedback, hints | Design, Tech | Every description has a `reference`; unsourced items logged in `TODO.md`; lines within 3 rows, longer translations and titles flagged; every line reachable | Author approves wording and sound |
| **QA** | **[Exists, partial]** role `agent-team/roles/qa.md`, `.claude/skills/check-features/SKILL.md`, `godot/tests/` (suites listed in `run_tests.py`), `.claude/skills/playtest/SKILL.md` (cold-tester playtests), `godot/tests/step_driver.gd` + `step.py` (step driver) **[Planned]** `.claude/skills/qa-report/SKILL.md` | Check behaviour, reproduce failures, verify fixes | Test suites, build, bug list | Run tests; write tests in `godot/tests/`; no game code, JSON text or asset edits | Reproducible report with build id | Tech Lead, author | Suites exit 0; failures reproduce from the report | Author closes defects |
| **BI** | **[Planned]** `.claude/skills/playtest-summary/SKILL.md` | Summarise playtest and test evidence with limits | Playtest Log, test output | Read-only | Observations table, limits of evidence | Design Lead, Producer | Summary separates observation from interpretation | Author interprets |
| **Publishing & Release** | **[Planned]** `.claude/skills/release-check/SKILL.md` + Godot export presets | Build, package, instructions, archive | Release criteria, export output | Run export; write to a temp dir | Release notes, build tag, archive check | Author | Fresh-machine run by a second person | Author approves Gold tag |

Shared models are allowed. A row counts as covered only once its artifact exists and has been used with evidence; today: Design, Tech, Art, Narrative and Audio (artifacts exist, no evaluation records), QA (tests exist).

## 3. Per-role details (to fill at G2)

For every role: prompt or skill location, failure modes, timeout/retry, and configuration version. Existing skills are versioned by git commit. **[Open]**

## 4. Game agent

Position: About the game. The telemetry analyst reviews desktop playtest traces after play.

| Item | Value |
|---|---|
| Artifact | **[Exists]** `.claude/agents/game-agent.md` |
| Purpose | Report where players stall, quit or ignore a mechanic, from the release build's play-event traces; the student checks it against the Playtest Log |
| World state vs. agent view | The game holds frames, text and full state. The agent sees only logged events: level, visit, puzzle and attempt ids, times, outcomes, hint requests, position samples and run labels. No frames, no text bodies, no player identity |
| Context | Named desktop JSONL traces, `tools/trace_summary.py` output, per-level puzzle data, `project-docs/playtest-log.md` and supplied observer notes |
| Tools / permissions | Read, search, write its report; shell only for `tools/trace_summary.py` (instruction, not enforced) |
| Prohibited | Editing code, JSON, tests, assets, traces, the Playtest Log or Notion; other shell commands; committing |
| Memory | None between reports |
| Model / settings | Claude Code subagent, `model: sonnet`. The live trial ran it as `claude-sonnet-5-5` with default settings, one run per batch. |
| Output | Report in chat or, on request, paired report and summary files in `project-docs/telemetry/`. Cite trace lines and summary rows. Observer notes qualify interpretations and identify player changes. Validation: `tools/check_report.py` rejects a report as UNVALIDATED if a cited line is outside the trace, a per-puzzle count differs from the baseline, findings are not labelled observed or interpretation, or the model is not named (tests in `tests/test_check_report.py`). The student still approves every report. |
| Data source | The desktop debug recorder saves JSONL locally. The student supplies the named traces after obtaining consent. Web capture is **[Planned]**. |
| Scripted baseline / fallback | `tools/trace_summary.py` lists attempts, outcomes, durations, visit completion, descriptions and hints with trace citations. Observer-confirmed takeovers are labeled separately. Forced-timeout fallback: if a run passes 5 minutes, hits the cap or writes no report, `tools/run_game_agent.py` publishes the baseline output labelled "BASELINE ONLY" instead. |
| Evaluation | [G2/G3 live gameplay-experience evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md). Check factual claims against the trace and deterministic baseline. Review gameplay interpretations separately from trace facts. |
| Failure modes | Miscounting; counting debug, bot or coached runs; reading one player as a trend; inventing causes; leaning on the log, since it reads it (findings must still cite trace lines) |
| Human override | The student chooses which traces go in, approves every report, and decides what changes |
| Timeout / spending | Latency budget: 5 minutes per run (the Sonnet trial used 146 s of API time). Cost budget: USD 0.50 per run, no retries (the first trial had a USD 0.25 cap, cost USD 0.294 and was stopped). `tools/run_game_agent.py` enforces both. |

## 5. Executable extension artifact (syllabus requirement)

**[Open]** Candidate: a project plugin bundling the existing skills (`build-levels`, `suggest-games`, `cite-references`, `splice-plates`, `make-artwork`) with a manifest. Confirm the syllabus's required manifest fields before G2.

## 6. Open questions

1. Is a production-skill plugin enough for the extension artifact?
2. Model and spending limits per agent session. Set for the `game-agent` (Sonnet, USD 0.50 per run); open for the others.
3. CI: GitHub Actions needs a Godot install; run `run_tests.py` in CI or locally only?
4. Which new role skills (Producer, QA, BI, Release) are worth writing versus using the coding agent directly?
