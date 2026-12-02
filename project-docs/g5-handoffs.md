# G5 review handoffs

Use these briefs to prepare the after-action review and archive. Add outcomes once the corresponding evidence exists.

| From → recipient | What to use | What to produce | Acceptance |
|---|---|---|---|
| Producer → student | Notion task history, Weekly PPP, Risk Register and decision log | A short chronology of the changes that mattered, who decided them, and why | Major scope changes and open risks link to their records, with student decisions identified |
| Design, Art and Narrative and Audio → Producer | GDD, style guide, asset list, shipped game and Playtest Log | One account of the intended experience, what changed after feedback, and what each role would change next time | Examples identify the affected scenes and builds. Playtest observations support claims about what players did |
| Tech Lead → QA and Producer | Build identifiers, Configuration Document, CI results and implementation handoffs | A technical summary with the build and verification evidence, unresolved defects and a lesson about delegation | A reader can locate the named build, reproduce the checks and see which findings still apply |
| QA → Producer | Reproduction and verification reports, cold playtest traces and release checks | A short account of verified behavior, unresolved defects and limits of the checks | Each finding names the build and evidence. Untested paths and pre-existing failures are identified |
| BI → Producer | Playtest Log, observer notes, trace summaries and the recorded game-agent evaluation | A comparison of the original intentions with observed play, with counts and limitations | Observations are traceable to evidence. Interpretations and proposed follow-up tests are separate |
| Publishing & Release → student | Approved build, launch instructions, checksums, credits and source references | An archive that can be opened and run, with the approved build and review artifacts easy to find | A second person can identify and launch the build using only the archive. The archive records the build version and known issues |
| Student → instructor | After-action review, final Playtest Log, game, archive and showcase evidence | G5 review packet with the student's own account of retained decisions and what they learned | Each part links to the evidence behind it. The instructor reviews closure |

Start with the [Configuration Document](configuration.md), [Playtest Log](playtest-log.md), [game-agent evaluation](telemetry/2026-11-29-game-agent-sonnet-evaluation.md) and [agent handoffs](../agent-team/handoffs/). For the AAR, select one consequential handoff and trace it from the original request through the recipient's output, independent checks, and the student's decision. Use the [GDF closure criteria](gdf.md#gate-5-retrospective--closure) for the final packet.
