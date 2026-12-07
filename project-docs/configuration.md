# Totenbuch: Configuration Document

**Status: G4 update, Beta complete.** Version 0.4, updated 2026-12-06 (previous version 0.3). Owner: Sophia (Tech Lead, with Creative Director approval). Gate Approver: instructor.

## Changes since G2/G3 (2026-12-06)

- **Release scope and exports.** Beta was declared complete and scope locked Dec 6. Review and itch.io share a browser packager, local launchers, and trace/build stamps. Review opens the configured playable levels from the start. Itch.io unlocks them in order. The shared playable list includes Prologue, Procession, Dangers, and Survival. See the [release scope](plan.md#release-scope-locked-dec-6). [Export instructions](../README.md#export-the-browser-game)
- **Tracing.** The Dec 5 Alpha playtest used JSONL format 1. The recorder now emits format 2, with interpreted actions where instrumented, attempt results and reasons, shown messages, Hint availability, and click positions. Both browser builds stamp commit and tree status. [Trace instructions](../README.md#read-a-trace)
- **Verification.** On the project repo, [Game tests](https://github.com/anonymousanemone/totenbuch-game/actions/runs/47748095610) and [Final](https://github.com/anonymousanemone/totenbuch-game/actions/runs/47748095710) passed on `8eec85d`. On the classroom repo, [Final](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/47678290210) passed and [Game tests](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/47678290207) failed in the playtrace suite on `7f92897`. The candidate for G4 remains to be tagged and verified. [Gold status](plan.md#gold-status)
- **Evaluation.** The game-agent now ranks hypotheses, checks attempt-by-attempt evidence using `trace_moments.py`, and can report uncertainty. The per-run cap is USD 1.00 as of Dec 6. Section 4 records every run with its agent version and cost, the observer-notes comparisons and the Dec 7 reruns.

## Changes since G1 (2026-11-29)

- **Game agent position: about the game.** The game-agent analyses playtest traces from desktop and browser builds. Section 4 records the evaluation runs, scripted baseline and budget.
- **export-agent.** Added for review builds (web and desktop).
- **CI.** `.github/workflows/` now holds the course `final.yml`, the by-hand `export.yml` (runs the 26 suites, then exports) and `tests.yml` (`Game tests`), which runs the suites on every pull request and push to `main`. `tests.yml` was pushed 2026-11-29. Its first run, on GitHub's hosted runner, did not start because of a billing block, so it now uses the course runner like `final.yml`. The limit per suite in `godot/tests/run_tests.py` is now 180 seconds. All checks pass: `Game tests` (all 26 suites) and `Final` both passed on the push of 2026-11-30.
- **Handoff.** The 2026-11-22 Tech Lead to QA note carries the student decision.
Describes how production work is delegated to agents and where their configuration lives. Tags: **[Exists]** the artifact is in the repo, **[Planned]** not yet written, **[Open]**. The about-the-game agent has a live evaluation record in §4.

## 1. Shared settings

| Item | Value |
|---|---|
| Coding agent | Claude Code or Codex for development. The game-agent runner uses the Claude CLI. Record the model/version with evaluation evidence. |
| Repository | Project `anonymousanemone/totenbuch-game` and course submission `columbia-university-ai-games/final-anonymousanemone`. CI uses `final.yml`, manual `export.yml`, and `tests.yml` on pull requests and pushes to `main`. |
| Project instructions | `CLAUDE.md` → `AGENTS.md` (asset-rebuild rules, tests, movable objects, minigame view) |
| Project skills | `.claude/skills/<name>/SKILL.md` (moved from `skills/`, 2026-11-17; no symlinks) |
| Memory | `~/.claude/projects/.../memory/` (private to the author; not part of the archive) |
| Test command | `python3 godot/tests/run_tests.py` (34 suites and a trace-launch check, 180 s per suite). CI uses Godot 4.7.2. Procession autotest: `godot --headless --path godot -- --level=procession --autotest`. |
| Human override | Author approves every commit and push; agents never rebuild `godot/assets/` or write to `art/` without an explicit request (`AGENTS.md`) |
| Spending / timeouts | `game-agent`: USD 1.00 per run since 2026-12-06 (USD 0.75 from 2026-12-05), no retries, no time limit. Other agent sessions **[Open]** |
| Logging | `project-docs/decision-log.md` (one entry per session, `.claude/skills/log-decisions/SKILL.md`), git history, `TODO.md`, the Notion Totenbuch Tasks, Weekly PPP and Risk Register databases |

### Browser release configuration

Both targets use `Web (release)` in `godot/export_presets.cfg` and read the playable list from `godot/assets/levels.json`. Browser exports show the Prologue and Acts I–II. Run `python3 tools/export_review_web.py --target web` for open-level review or use `--target itch` for sequential play. To run a downloaded ZIP locally, extract it, run `Play-on-Mac.command` or `sh play.sh` with Python 3 installed, and open the printed address. Record the target, commit and tree status, package checksum, CI results, and second-machine check for the tagged Gold candidate. [Export instructions](../README.md#export-the-browser-game)

## 2. Role coverage map

| Role | Executable artifact | Purpose | Context | Tools / permissions | Outputs | Recipient / handoff | Evaluation | Human approval |
|---|---|---|---|---|---|---|---|---|
| **Producer** | **Student** (no agent); Notion Totenbuch Tasks, Weekly PPP and Risk Register, `.claude/skills/write-notion/SKILL.md` | Turn goals into tasks, PPP, risk updates | `project-docs/plan.md`, GDD, Notion | Student edits; agents write Notion only under `write-notion` | Task list with owner, acceptance criteria, PPP | Role agents | Task has acceptance criteria and dependency before it is accepted | Author accepts plan and scope changes |
| **Design Lead** | **Student**. Uses `suggest-games`, `levels.md` and `ideas.md` | Propose puzzles from the drawn plate | Plate strip, `registry.json`, `levels.md`, `ideas.md` | Read; edit `ideas.md` only | Pitch (X / motivation / loop / what the player loses) | Tech Lead, Art Lead | Pitch checked against drawn art and existing level play | Author chooses what is built |
| **Tech Lead** | **[Exists]** agent `.claude/agents/team-tech.md`, role `agent-team/roles/tech.md`, `.claude/skills/build-levels/SKILL.md`, `.claude/skills/check-features/SKILL.md`, `.claude/skills/small-fixes/SKILL.md`, `AGENTS.md`, `tools/` | Build a level from `.mdp`, wire shared behaviour; carry the author's small-fix lists through Notion, tests and the running game | `.mdp` in `art/`, `level.json`, scene skeleton in `README.md` | Edit `godot/` and `tools/`; rebuild only named items | Saved scene, scripts, JSON | QA | Level suite passes | Author approves asset rebuilds and commits |
| **Art Lead** | **Student**. Uses `splice-plates`, `build-levels`, `make-artwork`, `draft-ui`, the style guide and asset list | Splice and cut plates; scroll and UI art; UI drafts | `references/og_300dpi`, Old Fax font, `ui.gd`, `mockups/` | Edit art outputs in a temp dir; never write `art/` | Spliced and cut `.mdp`, sprites, HTML UI drafts | Tech Lead | Art Direction Peer Review table (GDF 5.3); pieces match plate 1:1 | Author fixes misfits |
| **Narrative and Audio** | **Student**. Uses `.claude/skills/cite-references/SKILL.md`, `.claude/skills/write-game-text/SKILL.md`, `.claude/skills/write-hints-instructions/SKILL.md`, `.claude/skills/make-sound/SKILL.md` (sound through `godot/assets/audio.json`) | Captions, translations, citations; background music (can be turned off) and sound effects | `registry.json`, Davis 1894, Lepsius; GDD feedback section | Edit JSON text and references | Sourced descriptions, instructions, feedback, hints | Design, Tech | Every description has a `reference`; unsourced items logged in `TODO.md`; lines within 3 rows, longer translations and titles flagged; every line reachable | Author approves wording and sound |
| **QA** | **[Exists, partial]** agent `.claude/agents/team-qa.md`, role `agent-team/roles/qa.md`, `.claude/skills/check-features/SKILL.md`, `godot/tests/` (suites listed in `run_tests.py`), `.claude/agents/playtest-agent.md` (cold-tester playtests on the web release), `godot/tests/step_driver.gd` + `step.py` (step driver) **[Planned]** `.claude/skills/qa-report/SKILL.md` | Check behaviour, reproduce failures, verify fixes | Test suites, build, bug list | Run tests; write tests in `godot/tests/`; no game code, JSON text or asset edits | Reproducible report with build id | Tech Lead, author | Suites exit 0; failures reproduce from the report | Author closes defects |
| **BI** | **Student** (no agent); the game-agent reads the traces (§4) | Summarise playtest and test evidence with limits | Playtest Log, test output | Read-only | Observations table, limits of evidence | Design Lead, Producer | Summary separates observation from interpretation | Author interprets |
| **Publishing & Release** | **Student** (no agent); `.claude/agents/export-agent.md` builds the zip, the student publishes it; Godot export presets | Build, package, instructions, archive | Release criteria, export output | Run export; write to a temp dir | Release notes, build tag, archive check | Author | Fresh-machine run by a second person | Author approves Gold tag |

The student owns Design, Art, and Narrative and Audio, as well as Producer, BI, and Publishing & Release. The existing Design and Art agent artifacts record earlier configurations. Tech Lead and QA cover implementation and testing.

### Production handoffs

| From → recipient | What to use | What to produce | Acceptance |
|---|---|---|---|
| Producer → Tech Lead and QA | Approved Notion task, acceptance criteria, dependencies and relevant decisions | An implementation brief and a checkable expected result | Each task names the player behavior or artifact to verify, and open choices are returned to the student |
| Design → Tech Lead and QA | GDD, scene or puzzle spec, and the intended player experience | A playable rule or interaction and a playtest question | The build follows the agreed rules and QA can test the intended experience through normal controls |
| Art → Tech Lead | Authored layers, layer IDs, placement references and the style guide | Saved scene integration and representative rendered frames | Figures retain their authored scale and placement and the intended layers meet cleanly in play |
| Narrative and Audio → Tech Lead and QA | Approved text keys, source references and `audio.json` | In-game cues wired to the specified triggers | QA reaches each changed cue in play and checks the approved wording or audio against its data |
| Tech Lead → QA | Exact working tree or commit, changed paths, setup and completion actions, and initial test results | Independent verification with steps, expected and actual results, and evidence per changed behavior | QA can reproduce each result on the named build and separates new failures from baseline failures |
| QA → Tech Lead and Producer | Reproduction report and evidence from the named build | A fix or a recorded disposition, plus a verification result | The same reproduction is rerun and any remaining defect is visible in the release evidence |
| BI → Producer and Design | Playtest Log, consented traces, scripted baseline and observer notes | Observations with counts, evidence and limits | Each claim can be traced to a source and interpretations are identified |
| Publishing & Release → student | Candidate build, package instructions, checksum and QA report | Release candidate and archive checklist | A second person can launch the named build from the instructions and confirm it matches the recorded version |

Use the [G5 handoffs](g5-handoffs.md) to assemble the retrospective and archive. The student accepts creative and release decisions, and the instructor approves gates.

## 3. Per-role details

The active production agents are Tech Lead and QA. Their role files live in `agent-team/roles/`, and `python -m team render` generates their agent and skill definitions. The student ends a session and approves every commit.

| Role | Covered by | Prompt or skill | Model | Failure modes | Timeout / retry | Version |
|---|---|---|---|---|---|---|
| Design Lead | Student | `suggest-games`, `levels.md`, `ideas.md` | none | n/a | n/a | n/a |
| Tech Lead | Agent | `.claude/agents/team-tech.md`, `agent-team/roles/tech.md`, `small-fixes`, `check-features`, `build-levels` | haiku | Copies shared code instead of reusing it; rebuilds assets unasked; adds Notion rows mid-task. The smallest model, so the student reviews every diff | None set; no retries | `847f1af` |
| Art Lead | Student | `splice-plates`, `build-levels`, `make-artwork`, `draft-ui` | none | n/a | n/a | n/a |
| QA | Agent | `.claude/agents/team-qa.md`, `agent-team/roles/qa.md`, `check-features`, `playtest-agent` | session default | Accepts a rule change by default; pins wording in a test; reports a failure it did not reproduce | None set; no retries | `a8ce071` |
| Producer | Student | `plan.md`, Notion Totenbuch Tasks, Weekly PPP and Risk Register (`write-notion`) | none | n/a | n/a | n/a |
| Narrative and Audio | Student | `write-game-text`, `write-hints-instructions`, `cite-references`, `make-sound` | none | n/a (a subagent was tried; the text needs tighter control) | n/a | n/a |
| BI | Student | `playtest-log.md`; the game-agent reads the traces (§4) | none | n/a | n/a | n/a |
| Publishing & Release | Student | `.claude/agents/export-agent.md` builds the zip; the student publishes it | none | n/a | n/a | n/a |

Two further agents are not team roles: the `game-agent` (§4) and the `export-agent`. The export-agent (sonnet, `.claude/agents/export-agent.md`, version `7c03e8a`) may change only `godot/export_presets.cfg`, `godot/assets/levels.json`, `tools/export_review_web.py` and `.github/workflows/export.yml`. It never publishes, commits or downloads without asking, and it must not claim a platform it did not run (the macOS and Windows presets are untested). It has no run limit set.

## 4. Game agent

Position: About the game. The telemetry analyst reviews playtest traces after play.

| Item | Value |
|---|---|
| Artifact | **[Exists]** `.claude/agents/game-agent.md` |
| Purpose | Explain a playtest from the release build's play-event traces: where players stall, quit or ignore a mechanic, why it may have happened, whether the player was frustrated, and what it may say about the game, as ranked hypotheses with evidence for and against; the student checks it against the Playtest Log and observer notes |
| World state vs. agent view | The game holds frames, text and full state. The agent sees recorded events and any supplied observer notes. Format 2 adds bounded display-text snippets, control and click positions, Hint availability, and some puzzle results. The trace contains no rendered frames. |
| Context | Named desktop or browser JSONL traces, `tools/trace_summary.py` output, per-level puzzle data, `project-docs/playtest-log.md` and supplied observer notes |
| Tools / permissions | Read traces, JSON game data and supplied notes, search, and write the report. The prompt limits shell use to the read-only `trace_summary.py` and `trace_moments.py` tools. |
| Prohibited | Editing code, JSON, tests, assets, traces, the Playtest Log or Notion; other shell commands; committing |
| Memory | None between reports |
| Model / settings | Claude Code subagent, `model: sonnet`. The live trial ran it as `claude-sonnet-5-5` with default settings, one run per batch. |
| Output | Report in chat or, on request, paired report and summary files in `project-docs/telemetry/`. Cite trace lines and summary rows. Observer notes qualify interpretations and identify player changes. Validation: `tools/check_report.py` rejects a report as UNVALIDATED if a cited line is past the end of the longest trace file, a per-puzzle count differs from the baseline, findings are not labelled observed or interpretation, or the model is not named (tests in `tests/test_check_report.py`). The student still approves every report. |
| Data source | The desktop debug recorder saves JSONL locally. The browser build records with consent and downloads JSONL from the title page or finish screen. P02's Dec 5 web session produced three traces. [Playtest Log](playtest-log.md#december-5-2026--web-playtest-of-alpha-10) |
| Scripted baseline / fallback | `tools/trace_summary.py` lists attempts, outcomes, durations, visit completion, descriptions and hints with trace citations. Observer-confirmed takeovers are labeled separately. Fallback: if a run hits the cap, passes an optional `--timeout`, or writes no report, `tools/run_game_agent.py` publishes the baseline output labelled "BASELINE ONLY" instead. |
| Evaluation | [Nov 29 live evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md), [Dec 5 web trace evaluation](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md), and the Dec 6 and Dec 7 reruns below. Check factual claims against the trace and deterministic baseline. Review gameplay interpretations separately from trace facts. |
| Failure modes | Miscounting; counting debug, bot or coached runs; reading one player as a trend; stating a cause or a frustration guess as fact (a ranked, evidenced hypothesis is wanted; "unknown" is acceptable when no hypothesis is better supported); leaning on the log, since it reads it (findings must still cite trace lines) |
| Human override | The student chooses which traces go in, approves every report, and decides what changes |
| Timeout / spending | No latency limit since 2026-12-05 (the author accepts longer runs; the Sonnet trial used 146 s of API time). Cost budget: USD 1.00 per run since 2026-12-06 (raised from USD 0.75 after the revised agent reached it), no retries (the first trial had a USD 0.25 cap, cost USD 0.294 and was stopped). `tools/run_game_agent.py` enforces the cap. |

### Live evaluation updates

Agent versions of `.claude/agents/game-agent.md`: v1 `51719a8` (Nov 29), v2 `0d7a527` and v3 `12fbc87` (Dec 6). All runs used the Claude CLI with Sonnet 5.5 as the subagent. Costs marked recovered were estimated from the CLI session transcripts at per-token prices that reproduce every recorded cost; the method is in the [Dec 7 rerun record](telemetry/2026-12-07-game-agent-reruns.md).

| Run | Agent | Outcome |
|---|---|---|
| P02, Dec 5, Alpha web traces, with two lines of observer notes | v1 | USD 0.640 in 230 s under the USD 0.75 cap. Validator flagged one false match. [Report](telemetry/2026-12-05-robin-alpha-1.0-cli-game-agent-report.md) |
| P02, Dec 6, no notes | v1 | USD 0.723 in 254 s. One validator flag, a false match. [Report](telemetry/2026-12-06-robin-alpha-1.0-no-notes-game-agent-report.md) |
| P02, Dec 6, no notes | v2 | USD 0.796 (recovered). The CLI errored after the report was written. Two validator flags, both false matches. [Report](telemetry/2026-12-06-robin-alpha-1.0-no-notes-v2-game-agent-report.md) |
| P02, Dec 6, no notes | v3 | USD 0.720 in 213 s. Passed validation. [Report](telemetry/2026-12-06-robin-alpha-1.0-v3-no-notes-game-agent-report.md) |
| P02, Dec 6, with observer notes | v3 | USD 0.756 in 218 s, stopped at the old USD 0.75 cap. The experiment retained the report for comparison. Two validator flags, both false matches. [Report](telemetry/2026-12-06-robin-alpha-1.0-v3-with-notes-game-agent-report.md) |
| P02, Dec 7, no notes, rerun from a checkout of v2 | v2 | USD 1.023 (recovered) in 317 s, over the cap; the report was saved. Three validator flags, all false matches. [Report](telemetry/2026-12-07-p02-alpha-1.0-v2-no-notes-rerun-game-agent-report.md) |
| P01, Nov 29, with the Playtest Log entry | v1 | USD 0.294 under a USD 0.25 cap, stopped after the report was written; the Write was denied, so the report was recovered from the run record. Passed validation. [Evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md) |
| P01, Dec 7, no notes, rerun from a checkout of v1 | v1 | USD 0.744 in 385 s under the cap. Five validator flags, all false matches. [Report](telemetry/2026-12-07-p01-v1-no-notes-game-agent-report.md) |
| P01, Dec 6, with observer notes | v3 | USD 1.023 (recovered). The CLI errored after the report was written. Seven validator flags, all false matches. [Report](telemetry/2026-12-06-p01-v3-with-notes-game-agent-report.md) |
| P01, Dec 7, with observer notes | v3 | USD 1.038 (recovered) in 328 s, over the cap; the report was saved. Seven validator flags, all false matches. [Report](telemetry/2026-12-07-p01-v3-with-notes-rerun-game-agent-report.md) |
| P01, Dec 7, no notes | v3 | USD 1.040 (recovered) in 310 s, over the cap; the report was saved. Six validator flags, all false matches. [Report](telemetry/2026-12-07-p01-v3-no-notes-game-agent-report.md) |

Runs that go over the USD 1.00 cap are accepted; each Dec 7 run saved its report before the CLI ended with no result. The P02 comparisons reuse the same three traces. The author's notes helped the agent identify the lost Offering frond and interpret the mis-aimed Spell 59 clicks. The trace also showed that the winning E37 attempt had the longest median input gap across 32 attempts (3.5 s). Only the interactive Dec 5 report found the logged Apep assist; the Dec 6 v3 report with notes says no life clue was seen, which the trace contradicts. For P01, notes changed what the agent could attribute rather than what it found: with them it set the coached results aside, and without them it found two logging gaps. Compared with the Nov 29 report, v3 reaches the same top issue (Apep) but reads every attempt. Keep trace facts, observer observations, and interpretation attributable in the report. [Evaluation task](https://app.notion.com/p/42867ab14ecf810bad9dda0fbf144e10)

## 5. Executable extension artifact (syllabus requirement)

**[Exists]** The Godot [Palette preview editor plugin](../godot/addons/palette_preview/plugin.cfg) previews the project palette in the open scene and is enabled in `godot/project.godot`. **[Open]** The course acceptance record for the extension requirement, including any required manifest fields, remains unconfirmed in this document.

## 6. Open questions

1. Confirm which extension artifact and manifest the course accepts.
2. Model and spending limits per agent session. Set for the `game-agent` (Sonnet, USD 1.00 per run since 2026-12-06); open for the others.
3. Verify the tagged Gold build in the classroom repository and record its package, test evidence, and second-machine run.
4. Which new role skills (QA report, release check) are worth writing versus using the coding agent directly? Producer and BI are the student's.
