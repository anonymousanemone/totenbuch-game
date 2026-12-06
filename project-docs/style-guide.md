# Totenbuch: Style Guide

**Status: Update (G2/G3).** Version 0.2, 2026-12-03. Owner: Sophia (Art Lead). 

The game is a walk along Lepsius's *Todtenbuch* (1842). The scroll is the picture, and everything else stays out of its way. This guide holds the general guidelines; the specific rules and checks for making each kind of art are in the skills: `splice-plates` (strips and cutting), `make-artwork` (scroll art and icons), `draft-ui` (screens and layouts), `write-game-text` (writing).

The small squares show each colour. A colour that is partly see-through gets two: the colour at full opacity, then as it looks over papyrus ![#e2d0a6](https://placehold.co/14x14/e2d0a6/e2d0a6.png) `#e2d0a6`.

**Exceptions.** No rule here has an exception unless the author explicitly approves it. Approved exceptions are listed at the end.

## 1. Scroll art: the plate as drawn

The art on the scroll is Lepsius's own drawing. Plates are placed 1:1, and nothing is rescaled, redrawn, cleaned or erased (GDD rule 1). Animation moves the drawn ink and never paints new lines, and the resting frame is the plate, pixel for pixel. The rules and checks are in `splice-plates` (splicing and cutting) and `make-artwork` (posing and animating).

## 2. UI style: Old Fax on papyrus

The UI is the scroll's own furniture: papyrus bars, its frame band and a pixel font. Values are in `godot/scripts/ui.gd`.

**Layout**
- A **title bar** at the top and the **scribe's strip** at the bottom. Both are deep papyrus ![#cbb07c](https://placehold.co/14x14/cbb07c/cbb07c.png), and each is set off from the scene by the scroll's **frame band** (16 px).
- The title bar shows the level's title, with the **Restart** and **Menu** icons. Menu opens the pause box (see Popup boxes).
- The strip shows the current message, with its speaker as a **tag on the band**, what you carry, and **Journal** and **Hint**. Hint always sits with Journal, never with Restart and Menu.
- The **Journal** opens as a page over the scene, between the bar and the strip.
- **Minigame view** fills the screen under the title bar, framed by the band, and its camera stays fixed (AGENTS.md).

**Shapes**
- Panels are square-cornered, with an ink ![#2e1d10](https://placehold.co/14x14/2e1d10/2e1d10.png) border.
- Buttons in the bars are bare pixel icons, with a small word under them where needed. Boxed buttons appear only in popup boxes and on the title page.
- There are no rounded corners, gradients or drop shadows.

**Borders.** Five kinds are used, all square-cornered:
- **Frame band.** The scroll's own coloured band, between a bar and the scene (16 px; 12 px along the screen's edges). Its colours are under Band colours below. ![The frame band](../godot/assets/ui/band_top.png)
- **Ink border, 4 px.** Tags, buttons, boxed buttons and the Journal and other pages. The papyrus or dark papyrus fill sits inside it. A tag is tag red with light type; a main button is tag red too.
- **Thin border, 2 px.** Small frames such as tooltips, in ink or in the rule colour.
- **Double rule.** Under a popup box's title: a 4 px ink line, a 4 px gap, a 4 px ink line.
- **Star border.** Popup boxes only (see Popup boxes). The tiles are 18 px, shown at 36 px.


**Popup boxes.** The intro card, the pause box and Settings are all one kind of box (`godot/scripts/star_box.gd`, with `pause_box.gd` and `settings_box.gd`; the draft is `mockups/popup-boxes.html`). 
The star border's tiles, from `godot/assets/ui/`![Modal box band](../mockups/star-border.png)

**Type**
- Old Fax only (`godot/assets/fonts/OldFax.ttf`): 16 px for body text and labels, 32 px for titles, the top bar, the strip and dialogue. Labels may use 24 px.
- Keys are written in brackets, as in "hold [shift]".

**Colours.** Names are in `godot/scripts/ui.gd`. A distinction never rests on colour alone: health, targets, warnings and counts also differ in shape or text.

**One place for colours.** Every palette colour has a name in `godot/scripts/ui.gd` (`UI.*`), and that is the only place its value is written. A scene, script or shader never writes a palette colour out as a hex code or a `Color(...)` value: it uses the `UI` constant (a scene sets it from its script, and a shader takes it as a uniform that a script sets from `UI`). A colour that has no name yet is added to `ui.gd` and to this guide first, with the author's approval. In a scene, a node, style box, theme or material names its colour in `palette` metadata (`{ "color": "INK" }`, or `["DARK_PAPYRUS", 0.5]` for a colour at 50%), and the scene's script calls `UI.paint(self)` in `_enter_tree`. Colours that are still written out by hand are listed below and are being unified (Notion task: [Unify palette colours](https://app.notion.com/p/42b67ab14ecf81da9009e867cc57d959)).

**In-game colours.** The few colours the player sees in the world and on the UI:

| Colour | Value | Meaning |
|---|---|---|
| Ink (`UI.INK`) | ![#2e1d10](https://placehold.co/14x14/2e1d10/2e1d10.png) `#2e1d10` | Drawings, text, borders |
| Papyrus (`UI.PAPYRUS`) | ![#e2d0a6](https://placehold.co/14x14/e2d0a6/e2d0a6.png) `#e2d0a6` | The scene's paper, pages |
| Scroll paper fibre (`UI.FIBRE`; `papyrus.gdshader`, `figure.gdshader`) | ![#785929](https://placehold.co/14x14/785929/785929.png) `#785929` | The fibres and blotches in the scroll paper. The paper itself is `UI.PAPYRUS`, set on both shaders by `UI.paper` |
| Dark papyrus (`UI.DARK_PAPYRUS`) | ![#cbb07c](https://placehold.co/14x14/cbb07c/cbb07c.png) `#cbb07c` | Bars, the strip, buttons |
| Dim (`UI.DIM`) | ![#1f140a](https://placehold.co/14x14/1f140a/1f140a.png) ![#807258](https://placehold.co/14x14/807258/807258.png) `#1f140a` at 50% (72% behind modals and popup boxes) | Behind the journal, modals, popup boxes and menus |
| Red (`UI.RED`) | ![#b55b3c](https://placehold.co/14x14/b55b3c/b55b3c.png) `#b55b3c` | Danger, and anything the author calls "red" |
| Dark red (`UI.DARK_RED`) | ![#751c18](https://placehold.co/14x14/751c18/751c18.png) `#751c18` | The selected spear band in the Dangers (41) |
| Glow (`UI.GLOW`) | ![#ffc247](https://placehold.co/14x14/ffc247/ffc247.png) ![#f3c86d](https://placehold.co/14x14/f3c86d/f3c86d.png) about `#ffc247` at 60% opacity | The hover glow behind what can be clicked, reaching 9 px: in every level, the Dangers too |
| Success glow (`UI.SUCCESS_GLOW`) | ![#9cb84f](https://placehold.co/14x14/9cb84f/9cb84f.png) ![#c6c683](https://placehold.co/14x14/c6c683/c6c683.png) `#9cb84f` at 40% opacity | What a task just set right glows this for a moment, reaching 20 px: in every level |
| Success ink (`UI.SUCCESS_INK`) | ![#74886a](https://placehold.co/14x14/74886a/74886a.png) `#74886a` | The strip's success line turns this green, then back to ink |
| Faint ink (`UI.FAINT_INK`) | ![#571d0a](https://placehold.co/14x14/571d0a/571d0a.png) ![#bfa37f](https://placehold.co/14x14/bfa37f/bfa37f.png) `#571d0a` (ink turned dark red-brown) at 25% opacity, about `#bfa37f` over papyrus | Where something goes: a drawing's place to drag a piece to, and the Survival sceptre imprints. Always this colour and opacity. Never used for a pattern that is only shown |
| Warm light (`UI.LIGHT`, `UI.LIGHT_CORE`; `light.gdshader`, `slit_light.gdshader`) | ![#fff2c7](https://placehold.co/14x14/fff2c7/fff2c7.png) `#fff2c7`, core ![#fffae6](https://placehold.co/14x14/fffae6/fffae6.png) `#fffae6` | The finale light at the end of Procession; the slit of light in the doors. `UI.light` sets both shaders |

**Red is always this red, at 100%.** A drawing turned red ends as exactly `UI.RED` ![#b55b3c](https://placehold.co/14x14/b55b3c/b55b3c.png) (`#b55b3c`). Palette colours are shown as they are; a sprite drawn in ink is tinted with `UI.inked(UI.RED)`, which turns its ink into that colour exactly. A flash or pulse may pass through other values, but its final form is this red. "Make it red" means this red at 100% unless the author says otherwise.

**Tag colours** (the speaker's tag on the band, with an ink border): tag red ![#963e28](https://placehold.co/14x14/963e28/963e28.png) `#963e28` (a UI colour, not one of the in-game colours) for everything else (the Scribe, figures, objects), with light ![#f1e7cd](https://placehold.co/14x14/f1e7cd/f1e7cd.png) type; green ![#456137](https://placehold.co/14x14/456137/456137.png) `#456137` for minigame instructions, clues and feedback, with light type; gold ![#d2ad46](https://placehold.co/14x14/d2ad46/d2ad46.png) `#d2ad46` for Hint-button messages, with ink type. The same gold (`UI.TAG_HINT`) is the band in the Journal sheet's border: 4 px ink, 4 px gold, 4 px ink.

**Band colours** (the scroll's frame band, `godot/assets/ui/band_*.png`): ink ![#2e1d10](https://placehold.co/14x14/2e1d10/2e1d10.png) `#2e1d10`, ochre ![#c8a864](https://placehold.co/14x14/c8a864/c8a864.png) `#c8a864`, terracotta ![#ac6446](https://placehold.co/14x14/ac6446/ac6446.png) `#ac6446`, sage green ![#74886a](https://placehold.co/14x14/74886a/74886a.png) `#74886a`, pale green ![#94a280](https://placehold.co/14x14/94a280/94a280.png) `#94a280`, grey-blue ![#708092](https://placehold.co/14x14/708092/708092.png) `#708092`.
![The frame band](../godot/assets/ui/band_top.png)

While only walking and reading a restored scroll the band is the fourth border of `art/border-tiles.png` instead (`godot/assets/ui/band_top_view.png`): ink, grey-blue ![#5f7389](https://placehold.co/14x14/5f7389/5f7389.png) `#5f7389`, tan ![#b27a50](https://placehold.co/14x14/b27a50/b27a50.png) `#b27a50`, brown ![#704a36](https://placehold.co/14x14/704a36/704a36.png) `#704a36` and light tan ![#ceb482](https://placehold.co/14x14/ceb482/ceb482.png) `#ceb482`.
 ![The view-mode band](../godot/assets/ui/band_top_view.png)

**Star band box colours** (the popup boxes' star border, `godot/assets/ui/star_*.png`): ink ![#2e1d10](https://placehold.co/14x14/2e1d10/2e1d10.png) `#2e1d10` for the edge lines, slate blue ![#4e5c70](https://placehold.co/14x14/4e5c70/4e5c70.png) `#4e5c70` for the band behind the stars, and gold ![#c4ac70](https://placehold.co/14x14/c4ac70/c4ac70.png) `#c4ac70` for the stars. The papyrus panel inside is `UI.PAPYRUS`.
![Modal box band](../mockups/star-border.png)

**Not yet categorized.** These are in use but not yet placed in the groups above. Several are written out by hand and need a `UI.*` name (see One place for colours):

| Colour | Value | Where it is used |
|---|---|---|
| Rule (`UI.RULE`) | ![#8f7142](https://placehold.co/14x14/8f7142/8f7142.png) `#8f7142` | Thin rules, unlit sound pips |
| Ochre (`UI.OCHRE`) | ![#62380e](https://placehold.co/14x14/62380e/62380e.png) `#62380e` | Secondary text: journal notes, menu values, lit sound pips |
| Light text (`UI.LIGHTTEXT`) | ![#f1e7cd](https://placehold.co/14x14/f1e7cd/f1e7cd.png) `#f1e7cd` | Type on tags and on the main popup button, menu hover type |
| Button hover (`UI.hover_shade`, `UI.HOVER_SHADE` = 0.25) | a shade, not a colour: the button's own fill lightened 25% toward light text (`UI.LIGHTTEXT`), e.g. papyrus ![#e2d0a6](https://placehold.co/14x14/e2d0a6/e2d0a6.png) to ![#e6d6b0](https://placehold.co/14x14/e6d6b0/e6d6b0.png), dark papyrus ![#cbb07c](https://placehold.co/14x14/cbb07c/cbb07c.png) to ![#d4be90](https://placehold.co/14x14/d4be90/d4be90.png), tag red ![#963e28](https://placehold.co/14x14/963e28/963e28.png) to ![#ad6851](https://placehold.co/14x14/ad6851/ad6851.png) | Every button with a fill (theme buttons, boxed buttons, the title page, the map) under the cursor or pressed; a scene names it `{ "hover": "TAG" }` in `palette` metadata. The border and type are unchanged |
| Disabled button (`scroll.tscn`, `menu.tscn`) | ![#cbb07c](https://placehold.co/14x14/cbb07c/cbb07c.png) ![#d6c091](https://placehold.co/14x14/d6c091/d6c091.png) dark papyrus `#cbb07c` at 50% | The fill of a disabled button; dark papyrus at 50%, named in the scenes' `palette` metadata |
| Icon hover (`UI.ICON_HOVER`) | ink ![#2e1d10](https://placehold.co/14x14/2e1d10/2e1d10.png) turns ochre ![#62380e](https://placehold.co/14x14/62380e/62380e.png) `#62380e` (`UI.OCHRE`, applied as a modulate) | An icon button while the pointer or keyboard focus is on it: Restart, Menu and the Journal's Close in the title bar, Journal and Hint in the strip (`UI.icon_button`), and Back and Settings on the map (`scroll_screen.gd`) |
| Dust (`procession.gd`) | ![#c9a869](https://placehold.co/14x14/c9a869/c9a869.png) `#c9a869` | The dust drops in Procession |
| Dev outlines (`procession.gd`, the collision shapes of every scene) | ![#a33320](https://placehold.co/14x14/a33320/a33320.png) `#a33320`, ![#4d6b29](https://placehold.co/14x14/4d6b29/4d6b29.png) `#4d6b29`, ![#59bfe6](https://placehold.co/14x14/59bfe6/59bfe6.png) `#59bfe6` | `--show-hits` outlines and editor debug shapes only; never shown in play |

Still written out by hand, against the rule above: the scenes of the levels not played yet (Cosmos, Field, Gates, Hall, Mounds, Mouth, Doors), whose paper `UI.paint` already overrides when the level starts; the dust and `--show-hits` colours in `procession.gd`; and the scene tools `build_scene.py` (the Cosmos template) and `build_scroll_map.py`. The menus and the four played levels (Prologue, Procession, Dangers, Survival) name their colours.

**Icons.** Ink on transparent, on the font's grid: 4 px main strokes next to 32 px text and 2 px next to 16 px, about 28 px tall, hard pixels only. Signs follow New Gardiner forms. Icons are drawn as rows in `.claude/skills/make-artwork/menu_images.py`, and the full rules are in `make-artwork`.

## 3. Feedback

- **Clickable things glow on hover.** A soft warm glow behind the drawing. The hover glow is `UI.GLOW`, gold ![#ffc247](https://placehold.co/14x14/ffc247/ffc247.png) ![#f3c86d](https://placehold.co/14x14/f3c86d/f3c86d.png) in every level.
- **Success.** The drawings just set right glow light green ![#9cb84f](https://placehold.co/14x14/9cb84f/9cb84f.png) ![#c6c683](https://placehold.co/14x14/c6c683/c6c683.png) (`#9cb84f`) for a moment, and the line in the strip turns green ![#74886a](https://placehold.co/14x14/74886a/74886a.png) (`#74886a`) and back to ink ![#2e1d10](https://placehold.co/14x14/2e1d10/2e1d10.png).
- **Restored scroll.** While only walking and reading, the frame band is tinted warm.
- **Figures react.** For example, the pylon's plumes rise for a right name and sag for a wrong one.
- **Journal notes say what is wrong, never how to fix it.**

## 4. Readability

- **What the player looks at first** is the scene, since the bars and strip are quieter than the plate.
- **Readability rule: what is clickable glows on hover, and nothing else marks it.** Figures and captions are not set apart in the drawing itself, so the player finds them by looking.
- **Instructions** sit in the strip at the bottom.

## 5. References and attribution

- Lepsius, *Das Todtenbuch der Ägypter* (1842): the plates, scan in `references/lepsius_todtenbuch.pdf`.

## 6. Approved exceptions

| Exception | Where | Approved |
|---|---|---|
| Adze tool controls at 50% scale during carving | Procession, opening of the mouth | AGENTS.md |
