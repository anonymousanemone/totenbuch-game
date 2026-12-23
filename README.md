# Totenbuch (Godot 4)

Levels of the Book of the Dead as a point-and-click game, built from Lepsius's
*Das Todtenbuch der Ägypter* (1842). Every figure is cut from the plate scans; nothing is redrawn.

## Where things live

- The game: `godot/` (open `godot/project.godot`).
- The documents: `project-docs/`. The [GDD](project-docs/gdd.md) holds the design guidelines and the state of the game, the [Configuration Document](project-docs/configuration.md) the settings, builds and agents.
- G2/G3 agent team evidence. [Coverage map](agent-team/coverage-map.md) and the routed [Tech Lead to QA handoff](agent-team/handoffs/2026-11-22-tech-to-qa.md), with the student decision.
- G2/G3 external player evidence. [Initial Playtest Log](project-docs/playtest-log.md)
- G2/G3 about-the-game agent evidence. The record links the exact prompt, the game-agent's report, and the deterministic baseline. [Live agent evaluation](project-docs/telemetry/2026-11-29-game-agent-sonnet-evaluation.md)
- Reading the docs with sound and colour patches: `python3 project-docs/serve.py --open` (or double-click `project-docs/start-docs-viewer.command`) starts a local read-only viewer for the Markdown files. It lists the files in `project-docs/` and opens any other repository file or folder by typing its path; the [sound catalogue](project-docs/sound-catalogue.md) plays every effect in it. Opening `project-docs/index.html` straight from disk only shows how to start the server.
- The tracker: the [Totenbuch Tasks](https://app.notion.com/p/41b67ab14ecf81048c25c441f4064b1d) database in Notion.

### G4 Final

| Item | Where |
|---|---|
| Gold build | Tag `gold-1.0` on `b6e0d82`; the game was built from `122b095` and matches the deployed build bit for bit ([why the commits differ](project-docs/configuration.md#gold-build-identity)), played at **[anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game)**. How to play and run it locally: [Play the Gold build](#play-the-gold-build). Zips and checksums: the GitHub release *Totenbuch Gold 1.0* and [Browser release configuration](project-docs/configuration.md#browser-release-configuration) |
| Final GDD and Configuration Document | [GDD](project-docs/gdd.md) and [Configuration Document](project-docs/configuration.md), each opening with "Changes since G2/G3 (2026-12-12)". Model, settings, timeout, retry, spending limits, fallback and the world-state boundary: [Configuration §4](project-docs/configuration.md#4-game-agent) |
| Agent extension artifact and manifest | The game-agent tool bundle; manifest [`tools/game_agent_manifest.json`](tools/game_agent_manifest.json), summarised in [Configuration §5](project-docs/configuration.md#5-executable-extension-artifact-syllabus-requirement) |
| Coverage map | [agent-team/coverage-map.md](agent-team/coverage-map.md): Design, Tech, Art and QA by agents; Producer, Narrative and Audio, BI and Release by the student ([other-roles.md](agent-team/other-roles.md)) |
| Chain of three roles | Design → Tech → QA on the Survival 50 dodge, each with the student's decision: [design to tech](agent-team/handoffs/2026-12-02-design-to-tech-dodge.md), [tech to QA](agent-team/handoffs/2026-12-02-tech-to-qa-dodge.md), [QA to tech](agent-team/handoffs/2026-12-02-qa-to-tech-dodge.md) |
| Origin notes | [Design Lead](agent-team/handoffs/2026-11-22-student-to-design.md), [Art Lead](agent-team/handoffs/2026-11-22-student-to-art.md) |
| Agent revised from evidence | Commit [`4cefdc8`](https://github.com/columbia-university-ai-games/final-anonymousanemone/commit/4cefdc88614ac7615fcbe82b651faf14e31f8135) (Tech Lead, after the design-to-tech dodge handoff), linked from the role coverage map in [Configuration §2](project-docs/configuration.md#2-role-coverage-map); the generated [coverage map](agent-team/coverage-map.md) marks Tech Lead `revised`. What changed and why: [Configuration §3](project-docs/configuration.md#3-per-role-details) |
| Evaluation harness and results | CI: [`.github/workflows/final.yml`](.github/workflows/final.yml) (team checks and the game-agent harness tests) and [`.github/workflows/tests.yml`](.github/workflows/tests.yml) (Godot regression suites). Live evaluation record: [Configuration §4, Live evaluation updates](project-docs/configuration.md#live-evaluation-updates), with the [Nov 29 evaluation](project-docs/telemetry/2026-11-29-game-agent-sonnet-evaluation.md), the [Dec 7 reruns](project-docs/telemetry/2026-12-07-game-agent-reruns.md), the run on the [Gold release playtest](project-docs/playtest-log.md#game-agent-on-the-release-playtest) and the [forced-timeout fallback](project-docs/telemetry/2026-12-12-p03-gold-1.0-forced-timeout-game-agent-report.md) |
| Update Playtest Log | [Playtest Log](project-docs/playtest-log.md): the [revised encounter](project-docs/playtest-log.md#revised-encounter-survival-59) (Survival 59), the [release playtest](project-docs/playtest-log.md#december-11-2026--release-playtest-of-gold) and its [triage](project-docs/playtest-log.md#release-triage); four distinct external players (P01, P01.5, P02, P03) |
| Tracker, Risk Register, accepted defects | [Totenbuch Tasks](https://app.notion.com/p/41b67ab14ecf81048c25c441f4064b1d) and the Notion [Risk Register](https://app.notion.com/p/b4c67ab14ecf83f096c301919dd7186f); [risk.md](project-docs/risk.md); accepted defects with reasons in the [Project Plan](project-docs/plan.md#gold-status) and on the [G4 tracker row](https://app.notion.com/p/42f67ab14ecf81c58e28ef8c1df8fcc3) |

## Your agent team

Run this from the repository root to start your agent team with the Tech Lead and QA roles:

```
python -m team init
```

Where `python` is missing, `python3` works the same in every command. `init` runs `render` once, so you can commit right away. After each edit to `agent-team/`, run `python -m team render` and commit everything it writes. The guide is in `team/README.md`.

## Classmates' repositories

Read classmates' repositories on GitHub. Keep their tools and your coding assistant out of any clone of their repository, since its code and agent files would run on your machine.

## Handing in

Your last push to `main` before each recording deadline is what the course reviews. Gate decisions appear in the "Gate decisions" issue.

## Play the Gold build

**In a browser:** open [anonymoanemone.itch.io/totenbuch-game](https://anonymoanemone.itch.io/totenbuch-game) and press **Run game**. The levels unlock in order: Prologue, Procession, Dangers, Survival.

- The scroll reads right to left. Click the papyrus or use ← → to walk; double-tap an arrow and hold the second press to sprint.
- Click a glowing figure or caption to read it. Puzzles are solved by noticing what in the drawing is out of place; drag pieces to where they belong.
- Minigames that take over the keys wait for [enter]; [esc] leaves any minigame. The Hint button (bottom right) describes the current task, and [j] opens the Journal.

**Locally:** download `Totenbuch-gold-1.0-itch.zip` (levels in order) or `Totenbuch-gold-1.0-web.zip` (all levels open) from the GitHub release *Totenbuch Gold 1.0*. Extract it into a folder. With Python 3 installed, double-click `Play-on-Mac.command` on a Mac, or run `sh play.sh` in a terminal inside the folder, then open the address it prints. Keep the terminal open while playing. Check the zip against the SHA-256 values in the [Configuration Document](project-docs/configuration.md#browser-release-configuration).

## Playing in Godot

Open `godot/project.godot` in Godot 4.7+ and press **Play** (F5). A level menu opens first.
The scroll reads right to left; click the papyrus (or use ← →) to walk.

Captions in the top register are the spells' titles. Click one and the strip shows its translation,
from C. H. S. Davis, *The Egyptian Book of the Dead* (1894), which translates this same papyrus
(`CAPTIONS` in `godot/scripts/procession/procession.gd`; each danger's `caption` and `title` in
`godot/scripts/dangers/danger_encounters.gd`).

Playable from the map: the Procession, Night Journey, Dangers, Survival and Sustenance, the Field of
Offerings (to walk and read, without puzzles for now), Gates, the Fourteen Mounds, Mouth and Heart,
and the Weighing of the Heart (the last three also to walk and read, cut by `.claude/skills/build-levels/build_walk.py`).
The puzzles of the Weighing of the Heart are in `archive/` (see its README).

### Export the browser game

Run `python3 tools/export_review_web.py --target web`. It is the only browser release: all four playable levels are open from the start, and the map ends at Act II.

The ZIP has `index.html` at the root (itch.io accepts it as it is), with `play.sh` and `Play-on-Mac.command`. To play locally, extract the ZIP into a folder. With Python 3 installed, double-click `Play-on-Mac.command` or run `sh play.sh`, then open the address printed in the terminal. The build offers playtrace recording and stamps the commit and tree status into the game's trace header.

### Release on GitHub

Ask for a release in Claude Code: the `dispatch` skill proposes a tag and, once you agree, the `release-agent` runs `python3 tools/release.py <tag>`. The script runs every test, exports the web build and publishes it as a GitHub release. It needs a clean checkout of a commit on `main`, Godot with its web export template, and `gh` signed in. It stops before publishing if anything fails.

## Levels

What each level plays, rule by rule, is in
[`.claude/skills/suggest-games/levels.md`](.claude/skills/suggest-games/levels.md).

| Level | Spells | Scene | Scripts |
|---|---|---|---|
| Funeral Procession | 1–15 | `godot/scenes/procession.tscn` | `godot/scripts/procession/` |
| Dangers on the Road | 31–42 | `godot/scenes/dangers.tscn` | `godot/scripts/dangers/` |
| Survival and Sustenance | 43–63 | `godot/scenes/survival.tscn` | `godot/scripts/survival/` |
| Gates | 144–146 | `godot/scenes/gates.tscn` | `godot/scripts/gates/` |
| Night Journey | | `godot/scenes/cosmos.tscn` | `godot/scripts/walk/` |

**View mode:** a restored level's map card offers **View** beside Play again. The level opens already
solved (`Scroll.viewing`): clicks only walk up to figures and captions and read them, with no puzzles,
fights or gates, and the frame band is tinted gold (`UI.VIEW`). Each level's restored state is its
puzzle pieces' `restore()` (Procession) or its solved set (Dangers); Survival skips its rites and
Gates shows every adorer. A new level needs its own. Dev: `--view` with `--level=<key>`.

## Layout

Scene-specific scripts and shaders sit in `godot/scripts/<level>/`; shared ones directly in `godot/scripts/`.

| Path | What |
|---|---|
| `godot/scenes/menu.tscn`, `godot/scripts/menu/menu.gd` | Title page, map of the scroll, Settings |
| `godot/scripts/scroll.gd` | Autoload `Scroll`: scenes in playing order, which are restored, `viewing`, settings (`user://scroll.cfg`). A scene counts as built once `scenes/<key>.tscn` exists |
| `godot/scripts/ui.gd` | Shared look (`UI`): palette, Old Fax font, panels, frame band, icon buttons |
| `godot/scripts/avatar.gd` | Walking (click or keyboard), facing, bobbing; `carrying_transform()` for carried items |
| `godot/scripts/hud.gd` | Title bar, the scribe's strip, Journal ([j]), intro/outro |
| `godot/scripts/scroll_camera.gd`, `figure_mask.gd` | Shared camera arithmetic; figure ink/interior masks |
| `godot/scripts/moveable_object.gd` | Drag/drop pieces (see `AGENTS.md`) |
| `godot/assets/<level>/` | Stitched plate strips, one PNG per piece, `level.json` with positions, `puzzles.json` |
| `godot/assets/menu/` | Map pictures and title frontispiece (`.claude/skills/make-artwork/menu_images.py`) |
| `art/`, `tools/` | Source `.mdp` files; cutters and scene builders (`.claude/skills/splice-plates/strips/NOTES.md` for strips) |

## Scene workflow

Major visual elements live in saved scene nodes so levels can be inspected and edited in Godot; scripts
reuse them and apply startup visibility and state instead of rebuilding the level. For every new scene:

- Put backgrounds, figures, props, puzzle pieces, persistent overlays, and the starting avatar and
  camera in the saved tree.
- Group by spell or puzzle with readable names; keep the stable IDs linking nodes to data. One
  `Sprite2D` per single picture; add parents only for separate parts, pivots or behavior.
- Scene placement is authoritative. Keep `level.json` positions and metadata updated; when visuals
  move, update dependent hotspots, placement targets, camera ranges and animation geometry. Art
  exports and runtime setup must not overwrite scene edits (compare IDs and crop bounds; adjust
  offsets for changed crop origins).

Runtime creation stays for temporary effects, spawned copies, loose physics bodies and the HUD.

**Naming:** every level scene has the same skeleton and one naming convention.

- Skeleton, in draw order (a scene has the ones it needs): `Papyrus`, `Strip`, `Figures`, `Pieces`,
  `Overlay`, `Avatar`, `Foreground`, `Camera`, `HUD`, `Hitboxes`. `Figures` is the artwork, `Pieces`
  what scripts move, `Foreground/<Name>/{Papyrus, Ink}` text that covers the avatar. In Gates `Strip`
  holds `Strip146_147` and `Strip144_145`.
- Structural nodes are `PascalCase`, without spaces or underscores: groups (`Spell146`, `Plate65`,
  `Panel1`, `AdorationScene`), parts (`Sprite`, `Shape`) and markers (`CarryAdze`, `FrondPlace`).
  Numbers are Arabic (`Plate41`, never `PlateXLI`). A pivot's picture is `Sprite`.
- Content nodes are `snake_case` and named by their ID: a figure sprite and its `Hitboxes` box are both
  its registry ID. Where several nodes share one entry, `registry_id` metadata links them.
- Where a script keys a node by a data ID that is not its name (`actor_id` in Dangers, `piece_id` in
  Procession and Survival), the name says the role (`spear_bearer`, `ox`) and the metadata is the ID: keep
  it when renaming.
- No source layer number or layer name in a name: that is `source_layer_id` metadata.

**Menus:** `godot/scenes/menu.tscn` is the title page; `godot/scenes/scroll.tscn` is the map: every scene
on one register of the scroll, reading right to left between double rules, each act captioned above its cards
(`Scroll.ACTS`). It is saved as long as the whole register (7124 × 720), so the editor shows all of it; in play
it fits the window and scrolls sideways. The chosen scene's name is the tag on the strip's band, with its
description and Play / View. `python .claude/skills/build-levels/build_scroll_map.py` rewrites it from `Scroll.SCENES` (dropping
editor changes); keep cards' `key` metadata in sync. The earlier map, a vertical list of acts, is in `archive/`.

**Procession** (`Pieces/Standards`, `Hauling`, `OfferingTable`, `Water`, `OpeningMouth`, `Ending`):
each piece has a `piece_id` in Inspector > Metadata; keep it when renaming. The editor shows a mixed
arrangement (standards seated, table heaped, goose on the floor, stand/sun/lotus at their hiding
places, water drawn in full); runtime reset applies the puzzle start. `FrondPlace` marks the frond's
restored position; move a hauling pivot, not its `Sprite` child.

**Dangers** (`Pieces`, spell folders like `Spell31`, plain `Node` organizers): each actor has an
`actor_id` matching its data key. Move the named actor; startup derives its home and bounds from its
position. Keep IDs and sprite offsets (they preserve foot pivots) intact. `size` metadata is the
original drawing bounds.

**Survival:** `godot/scenes/survival.tscn` holds spell groups, the avatar, camera and five foreground
text sections (papyrus-backed, repeating everything drawn within them). `godot/assets/survival/level.json`
records source IDs and bounds. Rerunning `python .claude/skills/build-levels/build_scene.py survival` replaces the generated scene
(dropping added pieces, pivots and splice lines), so preserve editor changes first.
`.claude/skills/build-levels/extract_survival.py` cuts the rite pieces (partial: name the keys).

**Gates:** `art/gates146.mdp` and `art/gates144-145.mdp` overlap by 280 px so their shared double rule
is one; positions in the scene are authoritative. `python .claude/skills/build-levels/build_scene.py gates` refreshes artwork
and metadata and only adds missing sprites to a saved scene. Pylons sway via `plumes.gdshader`
(`plumes` in `level.json`).

In all of these, JSON and code still define hotspots, camera ranges, paths and many animation targets;
moving a whole group, changing pivots or scaling needs matching updates there.

## Art pipeline

Cutters are partial: name what changed and only that is cut into the level already there. Every level's cutter is
`.claude/skills/build-levels/extract_<level>.py` (procession, dangers, survival, cosmos); each holds an `ASSETS` table of the
layers it exports (by layer id, the layer's name in the comment; one PNG from one or more layers, `filled` or not), and
the shared export is `export_assets.py`. `--list` prints a `.mdp`'s layer ids; `--into DIR` writes to a copy. A figure
drawn from several layers (the haulers with their loads, Anubis with his shrine) is one `ASSETS` entry with all their ids.

- **Procession:** `python .claude/skills/build-levels/extract_procession.py` writes the strip and a sprite for every
  layer of `art/procession1-15.mdp`, by layer id (`extract_procession.py NAME ...` only those). What it does not work out is cut by
  the same tool's modes (`--water`, `--table`, `--features`, `--bulls`): the water's path and line,
  what each offering rests on, the plumes' places, as `level.json` data beside the sprites. World units are
  strip pixels; `level.json` has `"scale": 1.5` for 200-dpi distances. Hand-drawn sheets
  (`.claude/skills/make-artwork/sheets.py procession`) are never regenerated. Needs the `general` conda environment.
- **Dangers:** `.claude/skills/build-levels/extract_dangers.py <pieces>` (e.g.
  `ankh38 sail38 tail40 sheaf41`; with no names it refreshes every asset and the saved scene); `--all` only when asked. If a vignette's figures move in the `.mdp`,
  move its spear-bearer rect in `level.json`, its `tip` in `spearers.json` and its nodes in
  `dangers.tscn`. Caption signs in the `heka` folder are cut as their own sprites.
- **Survival:** `python .claude/skills/build-levels/build_scene.py survival` from `art/survival43-63.mdp`.
- **Gates:** `python .claude/skills/build-levels/build_scene.py gates`.
- **Prologue (Guarding the Body, 151–154):** `python .claude/skills/build-levels/build_prologue.py [151ab 151c 151de 152 154]`.
  Each top folder of `art/guardingbody151-154.mdp` is one stage of `scenes/prologue.tscn` (script
  `scripts/prologue/prologue.gd`, on `walk.gd`): the layer named like the folder is the drawing, the others are
  that stage's own scroll lines. Stages lie edge to edge on one ground line; only the one being played is shown,
  and its frame's double lines are walls. A stage done fades to the next; after 154 the prologue is restored
  and the procession opens. It is played first, and is the first card on the map (its own Prologue heading). `-- --stage=152` starts at a stage.

## Puzzle text and UI

- Puzzle writing lives in `godot/assets/<level>/puzzles.json` (`instructions`, `success`, named
  `feedback`, Hint `hints`; level `messages` at top level). Shared messages: `godot/assets/messages.json`.
  Scripts choose when to show each line; the catalog holds the wording.
- Dialogue is 32 px, never paged, centred in the 130 px bottom strip (cameras reserve it); keep lines to
  three (~180 characters). Only the beetles (36) show progress pips.
- The Journal ([j]), intros and outros pause movement, physics, timers and fights. Enter/Space advances
  an intro or outro. Hint is repeatable and describes the active task.
- Task completion flashes everything it set right a faint green (`UI.success_flash`; colour `success`
  in `godot/scripts/glow.gdshader`).

## Command-line checks

Run all gameplay suites and camera, mask, hover and UI regressions from the repo root:

```bash
python3 godot/tests/run_tests.py
```

It finds `godot`, `godot4` or the macOS Godot app (`--godot=/path` to choose) and checks exit codes,
suite completion and unexpected errors, reporting the known headless glow-shader, macOS certificate and
exit-time leak diagnostics separately.

```bash
godot --headless --path godot -- --level=dangers --autotest
```

Plays the level through the player's click handlers and prints PASS/FAIL per step; also works with
`--level=procession`.

```bash
godot --path godot -- --level=dangers --skip=8 --at=2950 --wait --screenshot=/tmp/apep.png
```

Marks 8 encounters solved, starts at x=2950, saves a frame and quits.

Other flags: `--view` (with `--level=`, the restored scroll to walk and read); `--level=survival|gates` with `--at=`; Procession `--take=slot`, `--recite`, `--speak`,
`--wait`, `--show-hits`, `--ending`, `--finale`, `--mouth`, `--open-mouth`, `--water`, `--pour=rad`,
`--haul`, `--haul-bot`; `--record=dir --seconds=N`; `--journal`; menu `--screen=map|settings|controls`
with `--screenshot=path.png`. UI regressions: `--script res://tests/ui_regressions.gd`, plus
`-- --ui-images=/tmp/totenbuch-ui` to capture screens.

### Playtest step driver

In a debug build, press **T** to open or close the shared playtest menu. On a
playable level, **Complete level** records it as restored in the local save and
advances. Procession and Dangers also supply puzzle shortcuts. See the
[level integration guide](.claude/skills/build-levels/SKILL.md#add-debug-playtest-controls)
to add shortcuts to another level.

For mechanics QA, use a setup shortcut to reach the state, then do the remaining
actions through the normal gameplay controls. Check what the player sees, the
resulting game state, and what happens on a repeat click or after leaving and
returning. Keep reproducible bugs in the level regression suite. Use the cold
playtest workflow for what a first-time player can infer from the screen.

`godot/tests/step_driver.gd` keeps the game running in a window and takes one action at a time, for
reaching and reproducing a state (`small-fixes`, QA). Cold playtests use the playtest agent instead (below).
`godot/tests/step.py` is its client; each call is one action and prints one JSON line.

```bash
python3 godot/tests/step.py start --level=procession   # opens the game; also --view --fresh --size=800x600 --port=N --out=DIR
python3 godot/tests/step.py look                       # the screen now, no time passes
python3 godot/tests/step.py click 640 300              # also: move X Y, drag X1 Y1 X2 Y2 [SECONDS], key NAME [SECONDS], wait SECONDS
python3 godot/tests/step.py stop
```

- **Time** moves only during an action or a `wait`, 60 frames to the second, and stands still between calls.
  `t` is the game clock; `took` is how long the action ran. A click lets its effect play for 0.3 s; add `settle=SECONDS` to change it.
- **Coordinates** are pixels of the returned frame (1280 × 720 unless `--size=`).
- **Each reply** gives the frame's file, `screen_changed` (any pixel differs from the last reply, so ambient motion
  counts), `overlay` (`intro`, `journal`, `outro` or `none`), the band's line now and `band_events` since the last
  reply (`appeared`, `fading`, `cleared`, each with its time; a cleared line adds `shown_for`, `words`, `reading_time`
  and `cut_short`, measured at 4 words a second plus one), and `controls` (the visible buttons by label and centre).
  It never names the level, a node or an id.
- **Files** go to `$TMPDIR/totenbuch-step-<port>/` (`--out=` to change it): one PNG per reply and `log.jsonl`
  with every command and reply, so a run's log is saved and linked, not pasted. Never point `--out` into the repository.
- **The real save** (`scroll.cfg`) is put back after every command, so a playtest never changes progress;
  `--fresh` starts with nothing restored. Without `--level=` it starts at the title page.
- The window is not redrawn while the driver waits, so it may look frozen between actions.
- One driver per port; start another with `--port=` and give each `step.py` call the same `--port=N` before the command.

### Run the playtest agent

The `playtest-agent` subagent (`.claude/agents/playtest-agent.md`) plays the web release in the built-in
browser as a cold first-time player. Its only tools are the browser pane and writing its own notes, so it
cannot read code, JSON or design documents. It records a playtrace through the game's own Record session.

1. Export the review web build: `python3 tools/playtest_agent_web.py export`. It goes to
   `$TMPDIR/totenbuch-playtest-web/`, outside the repository, and opens all playable levels in `godot/assets/levels.json`.
   A dirty tree goes into the build and its trace header says so.
2. Start the agent, giving it only a player (Reader, Skimmer, Clicker, Wrong-first, Returner) and, if wanted,
   which card on the map to play, e.g. "Reader; play The Funeral Procession". Never pass ids, file contents,
   hints, answers or an earlier run's findings. Run each player as its own new agent; for a small change the
   Reader and one other are enough. The agent starts the `playtest-web` server itself
   (`.claude/launch.json`, `tools/playtest_agent_web.py serve`).
3. When it finishes, the trace is `project-docs/telemetry/playtraces/playtest-agent-trace-<run id>.jsonl`
   (the server saves it when the game hands over a trace, never overwriting one) and its think-aloud log
   and report are `playtest-agent-notes-<run id>.md` beside it. Pacing and timing come from the trace:
   read it with `tools/trace_summary.py` or the `game-agent`.

Then the calling session, which knows the design, explains each finding: severity (*stuck*, *confused*,
*friction*, *note*), cause (missing text, text gone too soon, text naming something not visible, art that
does not look interactive, a refusal that does not explain, no completion signal, pacing), whether it was
intended, and a suggested fix it does not apply. It asks the student, with `AskUserQuestion`, about every
stuck finding, fairness judgment, unclear intent, design-level fix and contradiction of something the
student stated, and lists everything else it decided (players run or skipped, severities, merged or dropped
findings, browser artefacts). No fix is applied without the student's answer, and each fix is played again
by a new agent.

### Record an observed playtest

With a Python installation that includes Tk, run `python3 tools/playtest_recorder.py`
(or pass `--godot /path/to/Godot`) and choose **Record & Play**. The recorder uses a desktop debug build and writes
one local JSON Lines file per run. Ask for the tester's consent and have one
observer keep notes for the run.

- Before recording, check that `DEBUG_OPEN_ROAD` is `false` in the committed
  build. Check the trace header's `open_road` and starting `restored` entries
  against the intended build and save. For a dirty or unknown build, keep a
  copy of the build used for the recording.
- Keep a separate record of coaching and handoffs. When the player changes,
  close the game and start a new capture. Align timed notes with the trace's
  `started_utc` and use the run ID to identify the file.
- After closing the game, copy the file from the path shown by the launcher.
  A missing terminal record or a partial final line means the file is
  incomplete. A run with `dev_args` or `debug_used` cannot support a claim
  about cold play. Treat an attempt without an end record as incomplete.

#### Observer notes

Use an anonymous participant code in the observer notes. Keep names and the
notes themselves out of the trace.

| Field | What to record |
| --- | --- |
| Participant and consent | Anonymous code, first exposure to each level, and whether the tester agreed to capture |
| Build and run | Commit or copy of the build, run ID, `started_utc`, starting restored levels, and any handoff |
| Procedure | Levels and tasks, observation setup, and any coaching or intervention |
| Timed observations | Elapsed time, what the tester did or said, and relevant trace sequence numbers |
| Interpretation | What the evidence suggests and what remains uncertain |
| Change and verification | Issue to address, change made, and the new build and run used to verify it |
| Open questions | What to watch for in the next test |

#### Read a trace

1. Check the header, the final `terminal` row and any `debug_used` records.
   Use the visit ID to separate restarts and re-entries. Keep cold findings
   tied to the tester's actual first exposure.
2. Find the first content click, skipping HUD and map controls. Compare the
   first figure description with the first `puzzle_action`, click marked
   `puzzle_action`, or `hint_request`. An attempt opening can happen on its own.
3. Pair `hint_request` with the following `hint_delivery`, if any. Record
   automatic assists separately. Read each attempt from `attempt_open`
   through `attempt_live` and `attempt_end`. Use the end outcome and duration.
   Check `level_finish` for restoration and `visit_end` for what happened next.
   A minigame that waits for [enter] goes live at [enter]; keys pressed before
   that are `waiting_input` rows, with the key. Prologue lessons can be
   interleaved, so one lesson's attempt can end in `quit` when another is taken
   up, and a later attempt for it carries its win. Held controls (move, turn,
   step, heka, Survival's hand and lift) are a `puzzle_action` when the key goes
   down, not for as long as it is held.
4. In the Journal, `journal` rows are open and close, `journal_select` is an
   icon chosen, and `journal_scroll` is the row moved by arrow, Home, End or wheel.
5. Use `position_sample` to locate exploration stalls. The trace samples
   every ten active seconds without a logged click, including repeated
   positions. Drag records identify the piece, level-local pointer positions,
   destination and result. Cross-check both with timed observation notes.
6. Format 2 traces (from the commit that adds them) also hold: `message` (each line the message box showed:
   `who`, `category`, `chars`, and the first 160 characters; a description's own line is its `description` row
   instead), `puzzle_result` (what the game made of an input: a creature `hit`, the bearer `hurt`, a hauling `pull`
   or `slip`), `hint_button` (the Hint button went enabled or greyed out, with the open `puzzle`), and a `puzzle`
   on each `hint_request`. `click` rows carry `screen` (window pixels) and, in a level, `at` (scroll position).
   Every `attempt_end` has a `reason` (`solved`, `lost`, `left`, `left_before_start`, or the puzzle's own, such as
   `wrong_line`) and the counts `actions`, `clicks`, `hints` and `messages` for that attempt. Format 1 traces lack
   all of these. Walk-only clicks and window focus are still not recorded.
7. For G4, pair a triaged issue with a fresh verification run. For G5, compare
   the results across builds and retain the run IDs behind each finding.

#### Run the game-agent

The G2/G3 gameplay-experience trial ran the `game-agent` on Claude Sonnet 5.5. The record contains the runtime settings, cost, and claim checks. [G2/G3 live agent evaluation](project-docs/telemetry/2026-11-29-game-agent-sonnet-evaluation.md)

In Claude Code, ask the `game-agent` subagent to analyze the JSONL file and
the matching [Playtest Log](project-docs/playtest-log.md) entry. Give it the
full trace path and any observer notes about player changes.

Run the deterministic summary on its own with
`python3 tools/trace_summary.py "/path/to/trace.jsonl"`. For each attempt
the author played, add `--author-attempt RUN_ID:ATTEMPT_ID`, using the ID
inside the trace. The summary labels those attempts separately and includes
the source line numbers.

`python3 tools/trace_moments.py "/path/to/trace.jsonl"` adds what the summary
leaves out: per-attempt waiting time, puzzle clicks against other clicks and
drag results, per-puzzle trends, click bursts, idle gaps and the reading before
each puzzle's first attempt, all with line numbers. The `game-agent` runs both.

#### Worked example from the desktop dry run

Selected events across the run, including Dangers visit 3 and its ending:

| Seq | Elapsed ms | Event | Recorded fields |
| --- | ---: | --- | --- |
| 12 | 17387 | `click` | `women_mourners`, figure |
| 13 | 18286 | `description` | `women_mourners` |
| 23 | 45887 | `click` | `spear31`, puzzle affordance, puzzle action |
| 24 | 45887 | `attempt_open` | Attempt 1, `e31` |
| 25 | 46703 | `attempt_live` | Attempt 1 |
| 26 | 48488 | `puzzle_action` | `e31`, thrust |
| 29 | 55472 | `attempt_end` | Attempt 1, quit, 8769 ms |
| 30 | 60416 | `click` | `caption_e31`, caption |
| 31 | 60417 | `description` | `caption_e31` |
| 70 | 110518 | `terminal` | `window_close` |

**Observer summary.** The first content click targeted the mourners in
Procession, and their description was shown before any puzzle action. In
Dangers, the spear was the first puzzle target and its click began the fight.
The first thrust followed 1.79 seconds after the rules went live. The attempt
ended in a quit after 8.77 seconds. No Hint request or delivery was recorded.
The caption was shown after the fight. The trace cannot establish what the
tester noticed without clicking, why they quit, or whether the level could be
restored unaided.
