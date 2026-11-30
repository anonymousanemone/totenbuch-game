# Totenbuch: Configuration Document

**Status: Update (G2/G3).** Version 0.2, 2026-11-29. Owner: Sophia (Tech Lead, with Creative Director approval). Gate Approver: instructor.

## Changes since G1 (2026-11-29)

- **Game agent position: about the game.** The game-agent is a telemetry analyst for desktop playtest traces (Section 4).
- **game-agent.** Budgets set 2026-11-30: 5 minutes and USD 0.50 per run, a baseline-only fallback, and an output check (`tools/run_game_agent.py`, `tools/check_report.py`). It now has a scripted baseline (`tools/trace_summary.py`) and one live evaluation, on Sonnet 5.5: USD 0.294 against a USD 0.25 cap, so it stopped. The per-run cap is now USD 0.50. [Evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md)
- **export-agent.** Added for review builds (web and desktop).
- **CI.** `.github/workflows/` now holds the course `final.yml`, the by-hand `export.yml` (runs the 26 suites, then exports) and `tests.yml` (`Game tests`), which runs the suites on every pull request and push to `main`. `tests.yml` was pushed 2026-11-29. Its first run, on GitHub's hosted runner, did not start because of a billing block, so it now uses the course runner like `final.yml`. It has not passed yet: its latest run (2026-11-30) passed 25 of 26 suites, and `dangers` exceeded the 60-second limit per suite in `godot/tests/run_tests.py`. `Final` failed the same day because the generated team files were stale after the handoff decisions were filled in; they are re-rendered (`python -m team render`) and the next push checks them.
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
| Logging | `project-docs/decision-log.md` (one entry per session, `.claude/skills/log-decisions/SKILL.md`), git history, `TODO.md`, the Notion Totenbuch Tasks, Weekly PPP and Risk Register databases |

## 2. Role coverage map

| Role | Executable artifact | Purpose | Context | Tools / permissions | Outputs | Recipient / handoff | Evaluation | Human approval |
|---|---|---|---|---|---|---|---|---|
| **Producer** | **Student** (no agent); Notion Totenbuch Tasks, Weekly PPP and Risk Register, `.claude/skills/write-notion/SKILL.md` | Turn goals into tasks, PPP, risk updates | `project-docs/plan.md`, GDD, Notion | Student edits; agents write Notion only under `write-notion` | Task list with owner, acceptance criteria, PPP | Role agents | Task has acceptance criteria and dependency before it is accepted | Author accepts plan and scope changes |
| **Design Lead** | **[Exists]** agent `.claude/agents/team-design.md`, role `agent-team/roles/design.md`, `.claude/skills/suggest-games/SKILL.md` + `levels.md` | Propose puzzles from the drawn plate | Plate strip, `registry.json`, `levels.md`, `ideas.md` | Read; edit `ideas.md` only | Pitch (X / motivation / loop / what the player loses) | Tech Lead, Art Lead | Pitch checked against drawn art and existing level play | Author chooses what is built |
| **Tech Lead** | **[Exists]** agent `.claude/agents/team-tech.md`, role `agent-team/roles/tech.md`, `.claude/skills/build-levels/SKILL.md`, `.claude/skills/check-features/SKILL.md`, `.claude/skills/small-fixes/SKILL.md`, `AGENTS.md`, `tools/` | Build a level from `.mdp`, wire shared behaviour; carry the author's small-fix lists through Notion, tests and the running game | `.mdp` in `art/`, `level.json`, scene skeleton in `README.md` | Edit `godot/` and `tools/`; rebuild only named items | Saved scene, scripts, JSON | QA | Level suite passes | Author approves asset rebuilds and commits |
| **Art Lead** | **[Exists]** agent `.claude/agents/team-art.md`, role `agent-team/roles/art.md`, `.claude/skills/splice-plates/SKILL.md` (splicing and cutting), `.claude/skills/make-artwork/SKILL.md`, `.claude/skills/draft-ui/SKILL.md`, `project-docs/style-guide.md`, `project-docs/asset-list.md` | Splice and cut plates; scroll and UI art; UI drafts | `art/og_300dpi`, Old Fax font, `ui.gd`, `mockups/` | Edit art outputs in a temp dir; never write `art/` | Spliced and cut `.mdp`, sprites, HTML UI drafts | Tech Lead | Art Direction Peer Review table (GDF 5.3); pieces match plate 1:1 | Author fixes misfits |
| **Narrative and Audio** | **[Exists]** `.claude/skills/cite-references/SKILL.md`, `.claude/skills/write-game-text/SKILL.md`, `.claude/skills/write-hints-instructions/SKILL.md`, `.claude/skills/make-sound/SKILL.md` (sound through `godot/assets/audio.json`) | Captions, translations, citations; background music (can be turned off) and sound effects | `registry.json`, Davis 1894, Lepsius; GDD feedback section | Edit JSON text and references | Sourced descriptions, instructions, feedback, hints | Design, Tech | Every description has a `reference`; unsourced items logged in `TODO.md`; lines within 3 rows, longer translations and titles flagged; every line reachable | Author approves wording and sound |
| **QA** | **[Exists, partial]** agent `.claude/agents/team-qa.md`, role `agent-team/roles/qa.md`, `.claude/skills/check-features/SKILL.md`, `godot/tests/` (suites listed in `run_tests.py`), `.claude/skills/playtest/SKILL.md` (cold-tester playtests), `godot/tests/step_driver.gd` + `step.py` (step driver) **[Planned]** `.claude/skills/qa-report/SKILL.md` | Check behaviour, reproduce failures, verify fixes | Test suites, build, bug list | Run tests; write tests in `godot/tests/`; no game code, JSON text or asset edits | Reproducible report with build id | Tech Lead, author | Suites exit 0; failures reproduce from the report | Author closes defects |
| **BI** | **Student** (no agent); the game-agent reads the traces (§4) | Summarise playtest and test evidence with limits | Playtest Log, test output | Read-only | Observations table, limits of evidence | Design Lead, Producer | Summary separates observation from interpretation | Author interprets |
| **Publishing & Release** | **Student** (no agent); `.claude/agents/export-agent.md` builds the zip, the student publishes it; Godot export presets | Build, package, instructions, archive | Release criteria, export output | Run export; write to a temp dir | Release notes, build tag, archive check | Author | Fresh-machine run by a second person | Author approves Gold tag |

Narrative and Audio is directed by the student, not an agent (it needs tighter control than a subagent allows), so the coverage map's warning about the 2026-11-22 student-to-narrative origin note is expected.

Shared models are allowed. A row counts as covered only once its artifact exists and has been used with evidence; today: Design, Tech, Art and QA are agents (artifacts exist, no evaluation records; QA has test suites). Producer, Narrative and Audio, BI and Release are the student's.

## 3. Per-role details

Four roles are agents (`agent-team/roles/<id>.md` is the source; `python -m team render` writes `.claude/agents/team-<id>.md` and `.agents/skills/team-<id>/SKILL.md`). Producer, Narrative and Audio, BI and Release are the student's. The versions are the last git commit to touch the file, as of 2026-11-30. None of the agents has a run time or cost limit yet; the student ends a session and approves every commit.

| Role | Covered by | Prompt or skill | Model | Failure modes | Timeout / retry | Version |
|---|---|---|---|---|---|---|
| Design Lead | Agent | `.claude/agents/team-design.md`, `agent-team/roles/design.md`, `suggest-games` | session default | Changes a rule or the player interface on its own; assumes an unstated detail; edits code or JSON text | None set; no retries | `efd792e` |
| Tech Lead | Agent | `.claude/agents/team-tech.md`, `agent-team/roles/tech.md`, `small-fixes`, `check-features`, `build-levels` | haiku | Copies shared code instead of reusing it; rebuilds assets unasked; adds Notion rows mid-task. The smallest model, so the student reviews every diff | None set; no retries | `f80b5ed` |
| Art Lead | Agent | `.claude/agents/team-art.md`, `agent-team/roles/art.md`, `splice-plates`, `make-artwork`, `draft-ui` | session default | Redraws scroll art; writes into `art/` or `godot/assets/`; writes Godot code instead of a spec; makes something unclickable look clickable | None set; no retries | `efd792e` |
| QA | Agent | `.claude/agents/team-qa.md`, `agent-team/roles/qa.md`, `check-features`, `playtest` | session default | Accepts a rule change by default; pins wording in a test; reports a failure it did not reproduce | None set; no retries | `efd792e` |
| Producer | Student | `plan.md`, Notion Totenbuch Tasks, Weekly PPP and Risk Register (`write-notion`) | none | n/a | n/a | n/a |
| Narrative and Audio | Student | `write-game-text`, `write-hints-instructions`, `cite-references`, `make-sound` | none | n/a (a subagent was tried; the text needs tighter control) | n/a | n/a |
| BI | Student | `playtest-log.md`; the game-agent reads the traces (§4) | none | n/a | n/a | n/a |
| Publishing & Release | Student | `.claude/agents/export-agent.md` builds the zip; the student publishes it | none | n/a | n/a | n/a |

Two further agents are not team roles: the `game-agent` (§4) and the `export-agent`. The export-agent (sonnet, `.claude/agents/export-agent.md`, version `5d3de5a`) may change only `godot/export_presets.cfg`, `godot/assets/levels_review.json`, `tools/export_review_web.py` and `.github/workflows/export.yml`. It never publishes, commits or downloads without asking, and it must not claim a platform it did not run (the macOS and Windows presets are untested). It has no run limit set.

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
3. CI: `Game tests` runs `run_tests.py` on the course runner. How long should a suite be allowed (now 60 seconds, which `dangers` exceeds there)?
4. Which new role skills (QA report, release check) are worth writing versus using the coding agent directly? Producer and BI are the student's.
