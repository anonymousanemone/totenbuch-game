---
name: build-levels
description: How to build a level from a hand-edited .mdp in art/, add and verify its debug playtest controls, update the level's Notion pages, and report the shortcuts to the author.
---

# Building new levels

Build and integrate the playable level first. Then add its debug playtest controls,
verify both, update the level's Notion pages, and always tell the author which
playtest shortcuts are available.

## Source artwork

Inspect the hand-edited `.mdp` in `art/` and identify its spell groups, figures, captions,
frame guides, lower text, and tall vertical inscriptions. Preserve the source document;
exporting a level must not modify it. Respect existing layer names and authored positions.

## Export assets and metadata

Use the existing MDP reader in `tools/mdp300/mdp.py` and the level exporters as references: the scene
builders in this skill's folder (`build_scene.py`, `build_field.py`, `build_prologue.py`, `build_walk.py`) and the
per-level extractors (`extract_procession.py`, `extract_dangers.py`, `extract_survival.py`, `extract_cosmos.py`,
also here), which write the figures already cut by hand in the `.mdp` as sprites and `level.json` data.

**Assets from layers.** The shared export is `export_assets.py`: an asset is one PNG made from one or more layers
(their ink joined, cropped to it), transparent or `filled` (a faint papyrus fill inside the outline, so loose pieces
lying on each other read apart). Each extractor, and the Prologue's `build_prologue.py`, holds an `ASSETS` table:
`'name': dict(layers=['98'], filled=False)  # wepwawet`. `layers` are layer ids in the `.mdp` (they stay put when a
layer is renamed or moved); the trailing comment is the layer's name, for reading. To add a figure, find its id with
`python .claude/skills/build-levels/extract_<level>.py --list`, add a line, and run that extractor with the new
name: `extract_<level>.py NAME ...` writes only those assets (Dangers: `extract_dangers.py` alone refreshes every
asset and the saved scene; named, it cuts those sprites as before). `--into DIR` writes to a copy of the level.
An asset drawn white inside its outline in its own layer takes that fill as its mask with `masked=True` (one layer):
the PNG is then a figure PNG (`export_assets.masked_png`: the layer as drawn, `MASK_PAD` px of margin, the plain ink
texture inside it in a `toOR` chunk, read by `godot/addons/figure_textures`; its `.import` names that importer), so
`figure_mask.gd` `create_texture` finds the drawn mask instead of flooding one out. Dangers' crocodiles, donkey and tail.
A figure made of several layers (a man and what he hauls, Anubis and his shrine) is one asset with all their ids:
`'canopy_with_hauler': dict(layers=['127', '128'])`. The scene then draws one sprite, not the parts; the parts are
not exported on their own (and `blend='over'` stacks them as the separate sprites were, where they overlap). When a
figure is replaced by a combined one, delete the PNGs of the parts and their entries in `layers.json`/`level.json`.
The Prologue's drawing is the `figures` folder (one folder per stage), with the frame lines in one `guidelines` group and
the bottom text in one `bottomtext` group over the whole canvas: `build_prologue.py` keeps a `FRAMES` table (each stage's
frame, canvas pixels) to give each strip its lines, and `BOTTOMTEXT` (layer id -> stage). After a re-save, run
`build_prologue.py --list`, put new ids into `ASSETS`, and run it (whole, or `--figures`/`--captions`): it also moves each
changed figure's scene nodes by the shift of its picture and removes those of figures no longer made.
The tools need the `general` conda environment. Name an asset once, in its table: do not repeat a layer id
in a script.
Export named artwork into `godot/assets/<level>/figures/` and keep animation sheets, if
needed, in `animation/`. Record stable IDs, source bounds, dimensions, scale, ground,
and the camera's rows in `level.json`: `view_height`, and `view_top` only when the first row shown is
not the shared one (`ScrollCamera.VIEW_TOP`, 36). Also record its columns, `view_left` and `view_right`: the
outer line of the double line at each end of the strip (first and last inked column of the vertical double
line); `camera_ends_regressions.gd` measures them from `strip.png`. A builder that rewrites `level.json` must keep
them. Keep descriptions in the level's data catalog,
following the shared `descriptions.gd` format.

Export the complete scroll, including captions, frame lines, and lower inscriptions.
Preserve the original artwork's proportions and alignment. Separate tall vertical text
that needs to cover the walking avatar into foreground artwork; follow the existing
Dangers `Column` overlay for the papyrus backing and ink that hide the avatar.

## Author a saved scene

Create `godot/scenes/<key>.tscn` with the papyrus background, strip, named figures,
foreground inscriptions, starting avatar, camera, and HUD as saved nodes. Organize the
artwork by spell and retain stable IDs in node metadata. Use one `Sprite2D` for one
picture; introduce parents only for meaningful groups, pivots, or behavior.

### Skeleton and naming

Every level scene uses the same skeleton, in draw order (a scene has the ones it needs):
`Papyrus`, `Strip`, `Figures`, `Pieces`, `Overlay`, `Avatar`, `Foreground`, `Camera`, `HUD`,
`Hitboxes`.

- Colours: a scene or build tool never writes a palette colour as a hex code or `Color(...)` value; it names the colour in `palette` metadata (`{ "color": "PAPYRUS" }`, see `UI.paint` in `godot/scripts/ui.gd`) and the level's script calls `UI.paint(self)` in `_enter_tree`; the paper and figure shaders get `UI.PAPYRUS` from `UI.paper`. A missing colour is added to `ui.gd` and the style guide first, with the user's approval. Hand-written colours already in scenes are tracked in Notion ("Unify palette colours"); don't copy them into a new scene.
- `Papyrus` is the backdrop `ColorRect`. Lock it in the editor (`metadata/_edit_lock_ = true`) so
  it is never picked or dragged by accident; a build tool writing a scene writes the lock too.
- `Strip` is the plate artwork, a `Sprite2D`. A level of several panels makes it a `Node2D` holding
  one `Sprite2D` per panel, named by the spells it covers (Gates: `Strip146_147`, `Strip144_145`).
- `Figures` is the artwork that stays put; `Pieces` is what scripts move or animate (actors,
  puzzle pieces, pivots). Text that covers the avatar is `Foreground/<Name>/{Papyrus, Ink}`. Survival's scene is regrouped by hand instead: one `WallText` node, a group per spell (`WallText/Spell57/{Papyrus, Ink, spell57_vert}`); `build_scene.py` still writes `Foreground`, so do not rerun it on `survival.tscn` without redoing that.
- Structural nodes are `PascalCase`, with no spaces or underscores: groups (`Spell146`, `Plate65`,
  `Panel1`, `AdorationScene`), parts (`Sprite`, `Shape`) and markers (`CarryAdze`, `FrondPlace`).
  Numbers are Arabic (`Plate41`, never `PlateXLI`). The picture of a pivot is always `Sprite`.
  Group by spell (`Figures/Spell<N>`), then by plate (`Plate<N>`) or panel (`Panel<N>`) where the
  level needs it; use a descriptive group (`AdorationScene`) only where there is no spell to name.
- Content nodes are `snake_case` and named by their ID: a figure sprite and its `Hitboxes` box both
  carry its registry ID. IDs read `[spell<N>_]<thing>[_<role>][_<n>]`: `spell146_p65_1_gate`,
  `canal_god_3`; the ordinal is `_<n>`, and a letter only where the source uses one.
- Never put a source layer number, or a layer name with spaces, in a node name: the layer id goes in
  `metadata/source_layer_id`. When an exporter names nodes, it names them from the registry key
  (or, with none, the layer name without its number), never straight from the `.mdp` layer name.
- Where several nodes share one registry entry, `registry_id` metadata links them. Where a script
  keys a node by a data ID that is not its name (`actor_id` in Dangers, `piece_id` in Procession and
  Survival), the name says the role (`spear_bearer`, `ox`) and the metadata is the ID: keep it when
  renaming. Do not add a second ID field that just repeats the name.

The intended arrangement must be visible in the Godot editor. Scene positions are
authoritative; runtime setup must reuse the saved nodes rather than rebuild the level
or overwrite editor placement. Keep source coordinates separately in the metadata.

## Connect shared behavior

For navigation-only levels, point the scene root at `godot/scripts/walk/walk.gd` and set its exports
(`level_key`, `title`, `intro_title`, `intro_body`, and `journal_hint` or `hint_key` only where the level
needs its own wording; `hint_key` is the prefix of the `<hint_key>.start` and `<hint_key>.explore`
messages, `walk` by default). Never copy the script: the Night Journey ran its own copy until it was
folded into `walk.gd` (2026-11-21). A level that frames differently overrides `view()` (the Prologue
does, per stage); one with rites of its own extends `walk.gd` (Prologue, Doors, Survival,
Gates). That gives the shared avatar, HUD, hover glow, figure picking, descriptions and
journal. Allow the complete scroll to be explored without puzzles or progression barriers.

**The Journal.** A level that has a Journal button holds its cards in `godot/assets/<level>/journals.json`,
beside `registry.json` (`{"cards": {card_id: {members, picture, pictures?, title?, text?, reflash?, states?, note?,
related_figures?}}}`). `members` are the registry ids whose click records the card, so the registry holds no
`journal` or `journal_card` key. A figure in no card is read but not recorded. A card id is the primary
registry id where there is one. `title` and `text` replace the figure's own. Set `picture` to a path relative to
the level's folder. Use an existing figure or a dedicated image in `journal/`. Optional `pictures` maps IDs to
alternate image paths. Pass one image ID for a variant or an ordered list for a row of figures. The shared
`Descriptions.add_card` loads the catalog art, including for cards made by scripts. `reflash` lists members
that make the button flash again when read in their default state. A new card's picture flies from its figure to the button, then
the button flashes (`hud.gd`: `JOURNAL_RISE`, `JOURNAL_FLY`, `JOURNAL_FLASH`); pass the figure's world rect as
`from`. The build tools never write journal keys into a registry. A level with no `journals.json` (Cosmos, Field,
Gates, Hall, Mounds, Mouth, Doors, Creatures) records each registry entry as its own card unless it says
`"journal": false`. `godot/tests/journal_regressions.gd` checks every catalog.

**Puzzles and messages.** Every puzzle in a minigame gets its own entry in `godot/assets/<level>/puzzles.json`
(`<level>.<spell or name>`), holding that puzzle's `instructions`, `success`, named `feedback` and `hints`
(`write-hints-instructions`). `messages` holds only what is level-wide: the intro, the explore line, the start
and finish lines, a death line. Never put a puzzle's instructions, success line or response text in `messages`,
however small or short the puzzle is. What counts as a puzzle is anything with a goal the player can reach or
fail, or that shows lines of its own: each game in Survival (45, 47, 50, 51, 52, 53, 57, 59) and the sails the
player carries have one; see how Procession, Dangers and Survival split their entries. A puzzle with nothing to
say yet still gets its entry (`feedback` and `hints` at least), and `instructions` and `success` may be left out
only where the player is told nothing at that point (`hint_regressions.gd` allows it). When it is unclear
whether something is a puzzle, compare it with the earlier levels and ask the author before deciding.

Other shared code to reuse, never re-derive:

- **Camera:** `scroll_camera.gd`. The explore levels' whole camera is `ScrollCamera.follow`; the zoom,
  clamp, `view_height(level)` and `VIEW_TOP` come from there. A minigame's holds and eases stay in the
  level and follow the Minigame view rule in `AGENTS.md`.
- **Glows:** `UI.hover_glow` for what is under the pointer (fades in over `UI.HOVER_FADE`), `UI.success_flash`
  for a task done. Tween a glow's `strength` only through `UI.glow_step`.
- **Figures drawn opaque:** `figure_mask.gd` (`create_texture`) with `figure.gdshader`.
- **Opening out a vignette:** when a minigame expands its screen (the double lines push outward, as in
  Survival's `widen.gd`), any vertical wall of text standing between those double lines slides down
  as one whole column, together with the text below the ground in the same column, until its top
  rests under the ground rule; the ground rule runs across where it stood. It slides back up as
  drawn when the screen closes. A column the author has cut as its own layer in the `bottom text` folder of the
  MDP (`NN-vert`) is exported as a piece (`extract_survival.py`, `ASSETS`) and slid as that column's
  text; never cut it out of the strip afterwards. The pieces beyond the frame slide out with its lines as a
  picture (`vignette_frame.take_sides`), never by fading.

The Game-wide Documentation pages in Notion describe them: *Explore levels: shared base classes*,
*Shared camera*, *Avatar movement*, *Glow helpers* and *Figure masks*.
Keep foreground inscriptions above the avatar in draw order, with papyrus backing
where needed so the avatar actually disappears behind the text columns.

If a later level requires movable objects, reuse `moveable_object.gd` and the existing
placement validation and recovery rules, as specified in `AGENTS.md`.

## Hitboxes

A click on a figure hits its drawing filled in (the outline and everything it encloses)
plus a few px of air: `descriptions.gd` `hit()`, the same in every level. Never pick by
thin ink alone or by a rectangle.

Every level scene has one `Hitboxes` node (a `Node2D` at the scene root) holding one
light-blue box per figure, an `Area2D` named after its registry ID with a `Shape`
child, so all of them can be shown or hidden with one click in the editor. These boxes
are a reference for looking at only: no code reads them. The exceptions carry
`metadata/hit_by_box = true` and are hit by their box instead of their drawing: every
caption (except the dragged words in Procession), and figures that share one drawing
(Procession's eight poles, and the bier and censer priest in the sledge drawing).
Each level passes its node to `_descriptions.use_boxes($Hitboxes)` in `_ready`.

After adding figures to a scene, draw their boxes (it only adds boxes that are missing,
marks captions `hit_by_box`, and leaves existing and hand-edited boxes alone):

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot -s ../.claude/skills/build-levels/hitboxes.gd -- <level>
```

In tests, click a point on a figure's drawing, not the middle of its bounds, which may
be empty paper.

## Integrate with the scroll

Use the level's existing key in `godot/scripts/scroll.gd`, or add an entry when needed.
The map scene `godot/scenes/scroll.tscn` is written by `build_scroll_map.py` (in this folder) from
`Scroll.SCENES`; it overwrites editor changes, so run it only when asked and keep the cards' `key` metadata in sync.
The menu recognizes a built level when `scenes/<key>.tscn` exists. Provide a map picture
at `godot/assets/menu/<key>.png`, with the top of the double rule flush with the image's
top edge and no faded lower text. Keep level titles and spell ranges consistent.

## Add debug playtest controls

Press `T` to toggle the shared debug playtest menu during gameplay or over a paused
overlay. `Scroll` creates one menu in debug builds. Keep the shortcut out of
player-facing UI and cold playtest instructions.

Register puzzle actions on the root script of the level scene:

```gdscript
func playtest_actions() -> Array:
	return [
		["Setup: offering table with frond left", debug_table_frond],
		["Complete hauling", debug_complete.bind("t1")],
	]
```

- Return label and `Callable` pairs. Procession and Dangers are working examples.
  Prefix new setup labels with **Setup:**. Use **Complete** for actions that finish
  a puzzle or vignette.
- Use the controller's normal cleanup and completion paths so art, hints, rewards
  and gates agree. Respect mutually exclusive outcomes and make repeat actions safe.
- If an ending can schedule a scene change, expose its existing terminal state
  through `playtest_is_finishing() -> bool`. Return true as soon as the ending
  starts, including before a delayed wipe.
- The shared **Complete level** action uses `Scroll.finish(key)` to save the
  current level as restored and advance to the next built level or the menu.
  Levels without hooks still get this action. Title, map and View mode show
  an empty menu. Paused overlays and terminal sequences disable actions.

For new levels and gameplay changes, add or keep the common gameplay trace hooks.
Verify them alongside the debug playtest controls and tell the observer how to start capture in the handoff.

## Verify

Import the project in Godot and check for script and resource errors. Inspect the
saved scene and rendered views at the start, middle, and far end of the scroll.
Verify arrow-key and click navigation, camera bounds, figure hover and inspection,
journal behavior, HUD framing, and the avatar passing behind each foreground text
column. Use checks appropriate to the change and confirm the source MDP is unchanged.
Store temporary screenshots and verification artifacts outside the repository;
do not write to `mockups/` unless explicitly requested.

Hover cannot be driven through the step driver: in the main window the levels read the real cursor
(`get_global_mouse_position()`), so injected pointer events never reach them. To check a hover or a click's
aim, host the level in a 1280 × 720 `SubViewport` in a scratch script and send events with
`push_input`; a viewport that is not the main window takes its mouse position from the last pushed
event. Never move the real cursor (`Input.warp_mouse`).

In a debug build, press `T` during gameplay and with a paused in-level overlay.
Exercise each completion action and verify the level's ordinary progress indicators,
cleanup, and next available actions. Check that scene changes clear old entries.
Use an isolated save to check that whole-level completion survives relaunch and
advances once. In a release export, verify that `T` exposes no playtest menu.
The keyboard command in `godot/tests/step_driver.gd` can help exercise the shortcut.
The driver restores save bytes after each command, so verify persistence separately.

## Update Notion and report the shortcuts

Read and follow `../write-notion/SKILL.md` before any Notion write. Update both
existing pages for the level's scope in the Totenbuch Tasks database:

- Update the **Documentation** page with the verified level behavior and its
  debug shortcuts, including what each menu action does.
- Update the **Plan** page to show which planned work was built and what is still
  unbuilt. Preserve the existing design text and link to the Documentation or
  History item as appropriate.

Fetch both pages before editing, use the smallest edits, and verify them afterward.
If a page or scope is missing, follow the approval rules in `write-notion` and
report any update still pending.

If the level added or changed shared code (`walk.gd`, `survival.gd`, `scroll_camera.gd`, `ui.gd`,
`avatar.gd`, `figure_mask.gd`), update the matching Game-wide Documentation page too (*Explore levels:
shared base classes*, *Shared camera*, *Glow helpers*, *Avatar movement*, *Figure masks*), and add a new
scene to the table in *Explore levels: shared base classes*.

Always list the verified shortcuts in the handoff to the author. Give the exact key,
where it works, the available action labels and their effects, and whether an action
saves progress or advances the level. Link the two Notion pages after updating them.
