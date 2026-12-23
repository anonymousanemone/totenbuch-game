# Totenbuch: Configuration Document

**Status: G4 Final, updated since.** Version 1.2, updated 2026-12-23 (previous version 1.1, 2026-12-12). Owner: Sophia (Tech Lead, with Creative Director approval). Gate Approver: instructor.

## Changes since G4 (2026-12-23)

- **Agents.** The Design Lead agent was removed; the student designs, and the main session drafts options. Tech is split: `team-tech` (Sonnet) builds minigames, levels and shared code, and `small-fixes-agent` (Haiku) makes small fixes. `doc-updater` (Sonnet) corrects the documents after a large change. `release-agent` (Haiku) runs the release script.
- **Dispatch.** The `dispatch` skill sorts work, asks the student's questions, writes the shown text and starts the agents. Tech and QA pass an item back and forth for at most three checks. Handovers are written on the task's Notion row; `agent-team/handoffs/` is a record up to this date.
- **Ideas** moved from `ideas.md` to the Plan pages in Notion.
- **Releases.** `python3 tools/release.py <tag>` runs every test, exports the web build and publishes a GitHub release.
- **Exports.** There is one browser build, `--target web`, with all four playable levels open. The separate `itch` target is gone.
- **This file** was deleted on 2026-12-20 and restored on 2026-12-23. The project plan, risk register file and G5 handoff list it once linked to are no longer in the repository.

## Changes since G2/G3 (2026-12-12)

- **Gold.** Tag `gold-1.0` on the newest commit on `main`, which records this release. The game in it was built from `122b095` (Dec 7). That commit differs from the tagged one, but the release matches the deployed build bit for bit ([evidence](#gold-build-identity)). The tag went to `87a7928` on Dec 12, then to `122b095`, and then to the newest commit. Between `122b095` and the tag, the only changes under `godot/` are five unused menu PNGs and one test. The itch zip on the release is the original "beta 0.1" export, uploaded to [anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game) on Dec 8. The web (review) zip was exported again from a clean checkout of `122b095`. A new external player (P03) played Gold from the Prologue to the Survival ending on Dec 11. [Release playtest](playtest-log.md#december-11-2026--release-playtest-of-gold)
- **Extension artifact.** The game-agent ships as a tool bundle with the common manifest [`tools/game_agent_manifest.json`](../tools/game_agent_manifest.json). See [Section 5](#5-executable-extension-artifact-syllabus-requirement).
- **Agent revised from evidence.** The [design to tech dodge handoff](../agent-team/handoffs/2026-12-02-design-to-tech-dodge.md) showed that Tech Lead left every unstated number to the student. Commit `4cefdc8` revised `agent-team/roles/tech.md`. See [Section 3](#3-per-role-details).

- **Release scope and exports.** Beta was declared complete and scope locked Dec 6. Review and itch.io share a browser packager, local launchers, and trace/build stamps. Review opens the configured playable levels from the start. Itch.io unlocks them in order. The shared playable list includes Prologue, Procession, Dangers, and Survival. See the release scope. [Export instructions](../README.md#export-the-browser-game)
- **Tracing.** The Dec 5 Alpha playtest used JSONL format 1. The recorder now emits format 2, with interpreted actions where instrumented, attempt results and reasons, shown messages, Hint availability, and click positions. Both browser builds stamp commit and tree status. [Trace instructions](../README.md#read-a-trace)
- **Verification.** On the classroom repo, [Game tests](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/48816681971) and [Final](https://github.com/columbia-university-ai-games/final-anonymousanemone/actions/runs/48816682005) passed on `87a7928` on Dec 11. Its game code, scenes and assets used in play are the same as Gold's `122b095`. The differences are source `.mdp` art, five unused menu PNGs, docs, and a timing fix in `godot/tests/playtest_trace_regressions.gd`. CI did not run on `122b095` itself, which was pushed only to the project repository. `final.yml` now also runs the game-agent harness tests. Gold status
- **Evaluation.** The game-agent now ranks hypotheses, checks attempt-by-attempt evidence using `trace_moments.py`, and can report uncertainty. The per-run cap is USD 1.00 as of Dec 6. Section 4 records every run with its agent version and cost, the observer-notes comparisons and the Dec 7 reruns. On Dec 12 it ran on the Gold release playtest (USD 0.975, 261 s, validated), and a forced-timeout run showed the BASELINE ONLY fallback.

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
| Merge gate | `Final` (team checks and the game-agent harness tests) and `Game tests` (the Godot suites) run on every pull request and every push to `main`. The repository's `protect-main` ruleset blocks deleting `main` and force-pushing to it, but does not require these checks to pass before a merge. The student lacks admin rights to add that rule. Pushes have reached `main` with `Game tests` failing (for example `684091d` on Dec 7). Both checks passed on `87a7928` (Dec 11) and on `61a291d` (Dec 12). |
| Human override | Author approves every commit and push; agents never rebuild `godot/assets/` or write to `art/` without an explicit request (`AGENTS.md`) |
| Spending / timeouts | `game-agent`: USD 1.00 per run since 2026-12-06 (USD 0.75 from 2026-12-05), no retries, no time limit. Team agents (Tech, Art, QA) and the other project agents: no per-run spending cap or timeout and no retries. They run inside the student's Claude Code sessions, where the plan's usage limits apply, and the student stops a run by hand. |
| Logging | `project-docs/decision-log.md` (one entry per session, `.claude/skills/log-decisions/SKILL.md`), git history, the Notion Totenbuch Tasks, Weekly PPP and Risk Register databases |

### Browser release configuration

The browser build uses `Web (release)` in `godot/export_presets.cfg` and reads the playable list from `godot/assets/levels.json`. Browser exports show the Prologue and Acts I–II. Run `python3 tools/export_review_web.py --target web`, which opens every playable level. To run a downloaded ZIP locally, extract it, run `Play-on-Mac.command` or `sh play.sh` with Python 3 installed, and open the printed address. [Export instructions](../README.md#export-the-browser-game)

| Gold `gold-1.0` | Value |
|---|---|
| Tag | `gold-1.0` on the newest commit on `main` (the release record) |
| Build commit and tree | `122b095`, clean, as stamped in each zip's `README.txt` and `index.html` |
| Deployed link | [anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game), sequential play, uploaded Dec 8 01:12 UTC |
| Web (review) zip | `Totenbuch-gold-1.0-web.zip`, 40.4 MB, SHA-256 `3489b1ef03ee2d2e5e69b9e70e321b8fca220ae0706445c8dba6b9ad1b9bb382` |
| Itch (sequential) zip | `Totenbuch-gold-1.0-itch.zip`, the original "beta 0.1" export of Dec 7 15:23, 40.4 MB, SHA-256 `9bc52d01b55e20b465dde8750a276a1e815c97fad2eedc4ed4a91c4395c0ad27` |
| CI | Passed on `87a7928`, whose game files match `122b095`, and runs on the tag commit; not run on `122b095` |
| Second person | P03 played the deployed build on Dec 11, Prologue to the Survival ending, uncoached ([Playtest Log](playtest-log.md#december-11-2026--release-playtest-of-gold)) |

#### Gold build identity

The tag commit is not `122b095`, but the released game matches the deployed one bit for bit. Checked on 2026-12-12 against the files itch.io serves at `html-classic.itch.zone/html/21193001/`:

| File | Itch.io (deployed) | Gold itch zip ("beta 0.1") |
|---|---|---|
| `index.pck` (all scripts, scenes, data, art, audio) | `cfc770a06deea8f15e0777e0b71604b03f8e70917fd1ac521711191bb8ab91a5` | same |
| `index.wasm` | `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0` | same |
| `index.js` | `33c94cb3175f3333b82e2a3be5e8e86f77986f0aa2042b1631f6367a4e5bb6ba` | same |
| `index.html` | `f895abb0f91ebb3131e8b06af8f3c9bd8bfbb90f9cdb4e7a8bf914fa5b31afe1` | `f11015d59fab95cc199c4078ead81a66a42b08fc27e33599c866e4030ed1e27c`; itch.io adds one line, `<script defer src="https://static.itch.io/htmlgame.js">`, and nothing else differs |

Both are stamped `--playtest-commit=122b0954275f2b6d604b3ea650e2259c42adcb2b` and `--playtest-tree=clean`, and P03's trace header records the same commit. The web zip, exported again from `122b095`, holds the same 2,177 files in its `index.pck`. All are identical except six walk-only and map scenes (`cosmos`, `mounds`, `doors`, `scroll`, `hall`, `mouth`): each is the same size, and only its list of node IDs differs, which Godot generates at random on every export. `git diff 122b095 <tag>` under `godot/` shows only the removal of five menu PNGs that nothing loads, and a timing fix in `godot/tests/playtest_trace_regressions.gd`.

## 2. Role coverage map

| Role | Executable artifact | Purpose | Context | Tools / permissions | Outputs | Recipient / handoff | Evaluation | Human approval |
|---|---|---|---|---|---|---|---|---|
| **Producer** | **Student** (no agent); Notion Totenbuch Tasks, Weekly PPP and Risk Register, `.claude/skills/write-notion/SKILL.md` | Turn goals into tasks, PPP, risk updates | `project-docs/plan.md`, GDD, Notion | Student edits; agents write Notion only under `write-notion` | Task list with owner, acceptance criteria, PPP | Role agents | Task has acceptance criteria and dependency before it is accepted | Author accepts plan and scope changes |
| **Design Lead** | **Student** (no agent since 2026-12-23); the main session drafts options with `suggest-games`, `check-features` and `levels.md` | Decide rules, puzzles and playtest questions | Plate strip, `registry.json`, `levels.md`, the GDD, the Plan pages in Notion | Main session writes accepted ideas to the Plans under `write-notion` | An approved design | Tech Lead, Art Lead | Idea checked against drawn art and existing level play | Author chooses what is built |
| **Tech Lead** | **[Exists]** agent `.claude/agents/team-tech.md`, role `agent-team/roles/tech.md` (revised from evidence in [`4cefdc8`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/4cefdc88614ac7615fcbe82b651faf14e31f8135) after the [design to tech dodge handoff](../agent-team/handoffs/2026-12-02-design-to-tech-dodge.md); see §3), `.claude/skills/build-levels/SKILL.md`, `.claude/skills/check-features/SKILL.md`, `.claude/skills/small-fixes/SKILL.md`, `AGENTS.md`, `tools/` | Build a level from `.mdp`, wire shared behaviour; carry the author's small-fix lists through Notion, tests and the running game | `.mdp` in `art/`, `level.json`, scene skeleton in `README.md` | Edit `godot/` and `tools/`; rebuild only named items | Saved scene, scripts, JSON | QA | Level suite passes | Author approves asset rebuilds and commits |
| **Art Lead** | **[Exists]** agent `.claude/agents/team-art.md`, role `agent-team/roles/art.md` ([origin note](../agent-team/handoffs/2026-11-22-student-to-art.md)), directed by the student; `splice-plates`, `build-levels`, `make-artwork`, `draft-ui`, the style guide and asset list | Splice and cut plates; scroll and UI art; UI drafts; effect specs for Tech | `references/og_300dpi`, Old Fax font, `ui.gd`, `mockups/` | Edit art outputs in a temp dir; UI drafts in `mockups/`; never write `art/` or `godot/assets/` unless the student names the item; never game code | Spliced and cut `.mdp`, sprites, HTML UI drafts | Tech Lead | Art Direction Peer Review table (GDF 5.3); pieces match plate 1:1 | Author fixes misfits |
| **Narrative and Audio** | **Student**. Uses `.claude/skills/cite-references/SKILL.md`, `.claude/skills/write-game-text/SKILL.md`, `.claude/skills/write-hints-instructions/SKILL.md`, `.claude/skills/make-sound/SKILL.md` (sound through `godot/assets/audio.json`) | Captions, translations, citations; background music (can be turned off) and sound effects | `registry.json`, Davis 1894, Lepsius; GDD feedback section | Edit JSON text and references | Sourced descriptions, instructions, feedback, hints | Design, Tech | Every description has a `reference`; unsourced items logged in `TODO.md`; lines within 3 rows, longer translations and titles flagged; every line reachable | Author approves wording and sound |
| **QA** | **[Exists]** agent `.claude/agents/team-qa.md`, role `agent-team/roles/qa.md`, `.claude/skills/check-features/SKILL.md`, `godot/tests/` (suites listed in `run_tests.py`), `.claude/agents/playtest-agent.md` (cold-tester playtests on the web release), `godot/tests/step_driver.gd` + `step.py` (step driver). QA reports and release checks are made by the team-qa agent, which replaced the planned QA report skill | Check behaviour, reproduce failures, verify fixes; release checks | Test suites, build, bug list | Run tests; write tests in `godot/tests/`; no game code, JSON text or asset edits | Reproducible report with build id | Tech Lead, author | Suites exit 0; failures reproduce from the report | Author closes defects |
| **BI** | **Student** (no agent); the game-agent reads the traces (§4) | Summarise playtest and test evidence with limits | Playtest Log, test output | Read-only | Observations table, limits of evidence | Design Lead, Producer | Summary separates observation from interpretation | Author interprets |
| **Publishing & Release** | **Student** (no team agent); `.claude/agents/export-agent.md` builds a zip to hand out, `.claude/agents/release-agent.md` runs `tools/release.py`; Godot export presets | Test, build, package and publish | A tag the student agreed to, export output | `release-agent`: Bash, one script | GitHub release with the web zip and its SHA-256 | Author | All tests pass before anything is published | Author approves each tag, and publishes to itch.io |

Three team agents, all directed by the student: Tech Lead, Art Lead and QA. Beside them, `small-fixes-agent` shares the Tech Lead's role, and `doc-updater`, `export-agent`, `release-agent`, `game-agent` and `playtest-agent` each do one job. The student covers Design, Narrative and Audio, Producer, BI, and Publishing & Release. The generated [coverage map](../agent-team/coverage-map.md) gives the same split and the reason for each role not given an agent (`agent-team/other-roles.md`).

**Release checks for `gold-1.0`: passed.** A second person (P03) played the deployed build from start to the Survival ending ([release playtest](playtest-log.md#december-11-2026--release-playtest-of-gold)); both zips match the checksums in [Browser release configuration](#browser-release-configuration); CI passed on `87a7928`, whose game files match Gold (Gold status).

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

The student accepts creative and release decisions, and the instructor approves gates.

## 3. Per-role details

The team agents are Tech Lead, Art Lead and QA. Their role files live in `agent-team/roles/`, and `python -m team render` generates their agent and skill definitions. The student ends a session and approves every commit.

| Role | Covered by | Prompt or skill | Model | Failure modes | Timeout / retry | Version |
|---|---|---|---|---|---|---|
| Design Lead | Student | `suggest-games`, `check-features`, `levels.md`, the GDD | none | n/a | n/a | n/a |
| Tech Lead | Agent | `.claude/agents/team-tech.md`, `agent-team/roles/tech.md`, `check-features`, `build-levels` | sonnet | Copies shared code instead of reusing it; rebuilds assets unasked; adds Notion rows mid-task. The student reviews every diff | None set; no retries | 2026-12-23 |
| Small fixes (Tech Lead's lane) | Agent | `.claude/agents/small-fixes-agent.md`, `small-fixes`, `check-features` | haiku | Takes on something that is not small; writes shown text itself | Two attempts per fix; QA checks an item three times at most | 2026-12-23 |
| Art Lead | Agent | `.claude/agents/team-art.md`, `agent-team/roles/art.md`, `splice-plates`, `build-levels`, `make-artwork`, `draft-ui` | session default | Redraws instead of keeping the plate; writes a palette colour as a hex code; writes into `art/` unasked | None set; no retries | `efc0d73` |
| QA | Agent | `.claude/agents/team-qa.md`, `agent-team/roles/qa.md`, `check-features`, `playtest-agent` | haiku | Accepts a rule change by default; pins wording in a test; reports a failure it did not reproduce | None set; no retries | `a8ce071` |
| Producer | Student | `plan.md`, Notion Totenbuch Tasks, Weekly PPP and Risk Register (`write-notion`) | none | n/a | n/a | n/a |
| Narrative and Audio | Student | `write-game-text`, `write-hints-instructions`, `cite-references`, `make-sound` | none | n/a (a subagent was tried; the text needs tighter control) | n/a | n/a |
| BI | Student | `playtest-log.md`; the game-agent reads the traces (§4) | none | n/a | n/a | n/a |
| Publishing & Release | Student | `export-agent` builds a zip; `release-agent` runs `tools/release.py` | sonnet; haiku | Release: works round a failing test, or invents a tag | Release: one run, no retries | 2026-12-23 |

**Revision from evidence.** The chain Design Lead → Tech Lead → QA on the Survival 50 knife dodge ran on Dec 2: [design to tech](../agent-team/handoffs/2026-12-02-design-to-tech-dodge.md), [tech to QA](../agent-team/handoffs/2026-12-02-tech-to-qa-dodge.md), [QA to tech](../agent-team/handoffs/2026-12-02-qa-to-tech-dodge.md). Each note carries the student's decision. The design note had to leave the side knife's speed and height "to ask before building", and the student had to settle each unstated number before Tech could build. The same day, commit `4cefdc8` changed `agent-team/roles/tech.md`. Tech Lead now picks a best guess for tunable numbers (speeds, durations, delays, distances, odds) from the nearest existing mechanic and keeps each as a named constant. When the build is done, it lists every guessed constant in full with its file and line, and says which ones the student gave. It still asks about wording, controls, rules, and what counts as a hit or a safe place. The tech-to-QA note shows the change working: "Values I chose (the author gave `SIDE_CHANCE` and `SIDE_WARN`) … `SIDE_SPEED` (line 39) …". The coverage map marks Tech Lead `revised`.

Other agents are not team roles. The `game-agent` is described in §4. The `doc-updater` (sonnet) edits only its list of documents. The `release-agent` (haiku) runs one script and nothing else. The export-agent (sonnet, `.claude/agents/export-agent.md`, version `7c03e8a`) may change only `godot/export_presets.cfg`, `godot/assets/levels.json`, `tools/export_review_web.py` and `.github/workflows/export.yml`. It never publishes, commits or downloads without asking, and it must not claim a platform it did not run (the macOS and Windows presets are untested). It has no run limit set.

## 4. Game agent

Position: About the game. The telemetry analyst reviews playtest traces after play. It does not take part while the game runs, and the Gold build makes no model calls. Its part in the release is the [analysis of the Gold release playtest](playtest-log.md#game-agent-on-the-release-playtest), which gives the author causes and follow-ups the scripted baseline cannot. Its deterministic fallback was shown working on Dec 12: a run forced to time out published the baseline labelled BASELINE ONLY.

| Item | Value |
|---|---|
| Artifact | **[Exists]** `.claude/agents/game-agent.md` |
| Purpose | Explain a playtest from the release build's play-event traces: where players stall, quit or ignore a mechanic, why it may have happened, whether the player was frustrated, and what it may say about the game, as ranked hypotheses with evidence for and against; the student checks it against the Playtest Log and observer notes |
| World state vs. agent view | The game holds frames, text and full state. The agent sees recorded events and any supplied observer notes. Format 2 adds bounded display-text snippets, control and click positions, Hint availability, and some puzzle results. The trace contains no rendered frames. |
| Context | Named desktop or browser JSONL traces, `tools/trace_summary.py` output, per-level puzzle data, `project-docs/playtest-log.md` and supplied observer notes |
| Tools / permissions | Read traces, JSON game data and supplied notes, search, and write the report. The prompt limits shell use to the read-only `trace_summary.py` and `trace_moments.py` tools. |
| Prohibited | Editing code, JSON, tests, assets, traces, the Playtest Log or Notion; other shell commands; committing |
| Memory | None between reports |
| Model / settings | Claude Code subagent, `model: sonnet`, which ran as `claude-sonnet-5-5` with the CLI's default sampling settings in every recorded run. `tools/run_game_agent.py` starts it from a `claude -p --model claude-haiku-5-5` session that only dispatches it, with `--output-format json`, `--permission-mode acceptEdits` and the allowed tools listed in the runner. One run per batch. |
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
| P03, Dec 12, Gold release trace with the Playtest Log entry | v3 | USD 0.975 in 261 s (239 s of API time) under the USD 1.00 cap; Sonnet 5.5 subagent, Haiku 5.5 dispatcher. The subagent's own Write was refused, so the dispatcher saved its returned report unchanged. One off-list shell command by the subagent was denied by the allowlist. Passed validation. The player's code was changed from P04 to P03 in the report after the run; the raw run record is unchanged. [Report](telemetry/2026-12-12-p03-gold-1.0-game-agent-report.md) · [run record](telemetry/2026-12-12-p03-gold-1.0-game-agent-run.json) |
| P03, Dec 12, forced timeout (`--timeout 5`) | v3 | Stopped at 5 s, as intended; the runner published the scripted baseline labelled BASELINE ONLY. No run record is written on a timeout. [Fallback report](telemetry/2026-12-12-p03-gold-1.0-forced-timeout-game-agent-report.md) |

Runs that go over the USD 1.00 cap are accepted; each Dec 7 run saved its report before the CLI ended with no result. The P02 comparisons reuse the same three traces. The author's notes helped the agent identify the lost Offering frond and interpret the mis-aimed Spell 59 clicks. The trace also showed that the winning E37 attempt had the longest median input gap across 32 attempts (3.5 s). Only the interactive Dec 5 report found the logged Apep assist; the Dec 6 v3 report with notes says no life clue was seen, which the trace contradicts. For P01, notes changed what the agent could attribute rather than what it found: with them it set the coached results aside, and without them it found two logging gaps. Compared with the Nov 29 report, v3 reaches the same top issue (Apep) but reads every attempt. Keep trace facts, observer observations, and interpretation attributable in the report.

**Failed and unavailable runs.** Four runs went over the cap: the P02 v2 rerun on Dec 7 and three P01 v3 runs on Dec 6–7. Two runs ended with a CLI error after writing their report (P02 v2 and P01 v3 on Dec 6); their costs were recovered from transcripts. In the first trial, the report Write was denied and the report was recovered from the run record. Only the deliberate forced-timeout run on Dec 12 produced no agent report, and it fell back to BASELINE ONLY as designed.

**What the sample can and cannot show.** It can show whether the agent's counts and line citations match the scripted baseline: the validator checks every report, and every flag so far has been a false match. It can show that the agent adds interpretation the baseline lacks, and how observer notes change what it can attribute. It cannot show reliability across players or levels: the reports cover three players, P01 (one trace), P02 (three traces, reused for every P02 comparison) and P03, with one run per configuration, so run-to-run variation is unmeasured. Nobody independent judged whether its interpretations are right; the author reviewed them, and the author also wrote the observer notes. [Evaluation task](https://app.notion.com/p/42867ab14ecf810bad9dda0fbf144e10)

## 5. Executable extension artifact (syllabus requirement)

**[Exists]** The game-agent ships as a tool bundle: the Claude Code subagent `.claude/agents/game-agent.md`, the runner `tools/run_game_agent.py`, the scripted baseline `tools/trace_summary.py`, `tools/trace_moments.py`, and the validator `tools/check_report.py`. Run it with `python3 tools/run_game_agent.py <trace.jsonl> … [--budget 1.00] [--timeout SECONDS]`. Its common manifest is [`tools/game_agent_manifest.json`](../tools/game_agent_manifest.json). It carries every field the syllabus requires and points to the native files:

| Field | Value (summary; the manifest has the full text) |
|---|---|
| purpose | Explain a playtest from its traces, as ranked hypotheses with evidence |
| available_tools / prohibited_actions | Read the named traces, JSON game data and notes; run only `trace_summary.py` and `trace_moments.py`; write its report. No edits to code, JSON, tests, assets, traces, the Playtest Log or Notion; no other shell; no commits |
| memory_policy / named_context_sources | No memory between reports; traces, baseline output, `puzzles.json`, `messages.json`, `registry.json`, the Playtest Log entry or supplied notes |
| knowledge_boundary | Recorded events and notes only; never frames, world state or code (§4) |
| model / settings / configuration_version | `claude-sonnet-5-5` subagent dispatched by `claude-haiku-5-5`; CLI defaults; v3 at `12fbc87` |
| prompts_or_system_instructions | `.claude/agents/game-agent.md`; the run prompt in `tools/run_game_agent.py` |
| limits / fallback | USD 1.00 per run, no timeout by default, no retries; "BASELINE ONLY" scripted output on failure, timeout, overspend or no report |
| named_failure_modes / evaluation_cases | §4 failure modes; the Nov 29 evaluation, Dec 5 report, Dec 7 reruns and the run table in §4; `tests/test_check_report.py`, `tests/test_trace_moments.py` |
| logging_policy / human_override_points | Report, baseline and CLI run record saved per run; the student chooses inputs, sets the cap and timeout, and approves every report |
| test_command / ci_workflow_path | `python -m unittest tests.test_check_report tests.test_trace_moments`, run by `.github/workflows/final.yml` |

The Godot [Palette preview editor plugin](../godot/addons/palette_preview/plugin.cfg) also exists. It previews the project palette in the open scene and is enabled in `godot/project.godot`, but it is not an agent.

## 6. Open questions

1. Resolved 2026-12-12: the game-agent tool bundle is the extension artifact, with its manifest in `tools/game_agent_manifest.json` (Section 5).
2. Resolved 2026-12-12: model and spending limits per agent session. The `game-agent` has Sonnet and USD 1.00 per run; Tech Lead and QA ran on haiku then; the team agents and the export-agent have no per-run cap and are bound to the student's sessions (Section 1).
3. Resolved 2026-12-12: Gold is tagged `gold-1.0` on the newest commit, its game is the deployed build from `122b095` ([build identity](#gold-build-identity)), and its package, CI and release playtest are recorded in Section 1.
4. Resolved 2026-12-12: no new role skills. The team-qa agent writes QA reports and runs the release checks; Producer and BI are the student's.
