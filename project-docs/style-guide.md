# Totenbuch: Style Guide

**Status: Update (G2/G3).** Version 0.2, 2026-12-03. Owner: Sophia (Art Lead). Locks at G3 with the asset list (`asset-list.md`), once the instructor approves the scope.

The game is a walk along Lepsius's *Todtenbuch* (1842). The scroll is the picture, and everything else stays out of its way. How to make each kind of art is in the skills: `splice-plates` (strips and cutting), `make-artwork` (scroll art and icons), `draft-ui` (screens and layouts), `write-game-text` (writing).

The small squares show each colour. A colour that is partly see-through gets two: the colour at full opacity, then as it looks over papyrus <span style="color:#e2d0a6">■</span> `#e2d0a6`.

**Exceptions.** No rule here has an exception unless the author explicitly approves it. Approved exceptions are listed at the end.

## 1. Scroll art: the plate as drawn

- **Source.** Lepsius's 300-dpi plates in `references/og_300dpi/`, placed 1:1. Nothing is rescaled, redrawn, cleaned or erased (GDD rule 1).
- **Splicing and cutting.** Plates are rotated and spliced into the strip frame. They are then cut into one layer per figure, object and caption, grouped by spell, with bottom text in its own folder, one layer per plate. Cutting moves pixels and never deletes them, so the flattened file matches the spliced strip pixel for pixel.
- **Motion.** Animation moves the drawn ink (warp, bend, split). It never paints new lines. Joints bend as drawn, and planted feet stay planted. The resting frame is the plate, pixel for pixel.
- **New ink.** Only where it can't be avoided, such as a gap left by a split, and then a copy of the nearby line.
- **Check.** Compare frames with the plate crop at 1:1 and 2×. Nothing may look smoother, thicker or cleaner than the plate.

## 2. UI style: Old Fax on papyrus

The UI is the scroll's own furniture: papyrus bars, its frame band and a pixel font. Values are in `godot/scripts/ui.gd`.

**Layout**
- A **title bar** at the top and the **scribe's strip** at the bottom. Both are deep papyrus <span style="color:#cbb07c">■</span>, and each is set off from the scene by the scroll's **frame band** (16 px).
- The title bar shows the level's title, with the **Restart** and **Menu** icons. Menu opens the pause box (see Popup boxes).
- The strip shows the current message, with its speaker as a **tag on the band**, what you carry, and **Journal** and **Hint**. Hint always sits with Journal, never with Restart and Menu.
- The **Journal** opens as a page over the scene, between the bar and the strip.
- **Minigame view** fills the screen under the title bar, framed by the band, and its camera stays fixed (AGENTS.md).

**Shapes**
- Panels are square-cornered, with an ink <span style="color:#2e1d10">■</span> border.
- Buttons in the bars are bare pixel icons, with a small word under them where needed. Boxed buttons appear only in popup boxes and on the title page.
- There are no rounded corners, gradients or drop shadows.

**Popup boxes.** The intro card, the pause box and Settings are all one kind of box (`godot/scripts/star_box.gd`, with `pause_box.gd` and `settings_box.gd`; the draft is `mockups/popup-boxes.html`). A new popup is built from the same parts:
- **Frame.** A papyrus <span style="color:#e2d0a6">■</span> panel with a border of all-upright stars: the tiles `godot/assets/ui/star_h.png` (top and bottom), `star_l.png` and `star_r.png` (sides) and `star_c1.png` to `star_c4.png` (corners). The tiles are 18 px, shown at 36 px with hard pixels. The box is a whole number of tiles each way. Between the border and the content lies one 24 px margin, the same on all four sides; the room that rounding leaves goes below and beside the content, never into the margin.
- **Heading.** `UI.heading`: the title at 32 px in tag red <span style="color:#963e28">■</span> over a double rule (a 4 px ink line, a 4 px gap, a 4 px ink line). The first row or text starts 22 px below the rule.
- **Text.** Body text is at the dialogue size (32 px), ink, in a column up to 900 px wide. A question the player must answer is in red <span style="color:#b55b3c">■</span>.
- **Boxed buttons.** `UI.boxed_button`: 32 px type in a 4 px ink border. At rest it is dark papyrus <span style="color:#cbb07c">■</span> with ink type. Under the pointer it is papyrus <span style="color:#e2d0a6">■</span> with tag-red type. With the keyboard's focus it is tag red <span style="color:#963e28">■</span> with cream <span style="color:#f1e7cd">■</span> type. A box has at most one **main** button (Play, Resume): tag red with cream type, and ink <span style="color:#2e1d10">■</span> under the pointer. Buttons stand two to a row, 16 px apart, at least 240 × 52 px.
- **Settings rows.** The setting's name in ink, its value between ← and →. Words that act as buttons have no box and turn tag red under the pointer or the keyboard. Sound and BGM show ten pips (12 × 24 px, 4 px apart): lit ones ochre <span style="color:#62380e">■</span>, unlit ones rule <span style="color:#8f7142">■</span> <span style="color:#c5af83">■</span> at 35%.
- **Behind the box.** The whole screen is dimmed with `UI.DIM` <span style="color:#1f140a">■</span> <span style="color:#564936">■</span> at 72%, and the box and the dim take every click, so nothing behind can be pressed.

**Type**
- Old Fax only (`godot/assets/fonts/OldFax.ttf`): 16 px for body text and labels, 32 px for titles, the top bar, the strip and dialogue. Labels may use 24 px.
- Keys are written in brackets, as in "hold [shift]".

**Colours.** Names are in `godot/scripts/ui.gd`. A distinction never rests on colour alone: health, targets, warnings and counts also differ in shape or text.

**In-game colours.** The few colours the player sees in the world and on the UI:

| Colour | Value | Meaning |
|---|---|---|
| Ink (`UI.INK`) | <span style="color:#2e1d10">■</span> `#2e1d10` | Drawings, text, borders |
| Papyrus (`UI.PAPYRUS`) | <span style="color:#e2d0a6">■</span> `#e2d0a6` | The scene's paper, pages |
| Dark papyrus (`UI.DARK_PAPYRUS`) | <span style="color:#cbb07c">■</span> `#cbb07c` | Bars, the strip, buttons |
| Red (`UI.RED`) | <span style="color:#b55b3c">■</span> `#b55b3c` | Danger, and anything the author calls "red" |
| Dark red (`UI.DARK_RED`) | <span style="color:#751c18">■</span> `#751c18` | The selected spear band in the Dangers (41) |
| Glow (`UI.GLOW`) | <span style="color:#ffc247">■</span> <span style="color:#f3c86d">■</span> about `#ffc247` at 60% opacity | The hover glow behind what can be clicked, reaching 9 px: in every level, the Dangers too |
| Success glow (`UI.SUCCESS_GLOW`) | <span style="color:#a0aa72">■</span> <span style="color:#c8c191">■</span> `#a0aa72` at 40% opacity | What a task just set right glows this for a moment, reaching 17 px: in every level |
| Success ink (`UI.SUCCESS_INK`) | <span style="color:#3f7a2a">■</span> `#3f7a2a` | The strip's success line turns this green, then back to ink |
| Faint ink (`UI.FAINT_INK`) | <span style="color:#571d0a">■</span> <span style="color:#bfa37f">■</span> `#571d0a` (ink turned dark red-brown) at 25% opacity, about `#bfa37f` over papyrus | Where something goes: a drawing's place to drag a piece to, and the Survival sceptre imprints. Always this colour and opacity. Never used for a pattern that is only shown |

**Red is always this red, at 100%.** A drawing turned red ends as exactly `UI.RED` <span style="color:#b55b3c">■</span> (`#b55b3c`). Palette colours are shown as they are; a sprite drawn in ink is tinted with `UI.inked(UI.RED)`, which turns its ink into that colour exactly. A flash or pulse may pass through other values, but its final form is this red. "Make it red" means this red at 100% unless the author says otherwise.

**Tag colours** (the speaker's tag on the band, with an ink border): tag red <span style="color:#963e28">■</span> `#963e28` (a UI colour, not one of the in-game colours) for everything else (the Scribe, figures, objects), with cream <span style="color:#f1e7cd">■</span> type; green <span style="color:#456137">■</span> `#456137` for minigame instructions, clues and feedback, with cream type; gold <span style="color:#d2ad46">■</span> `#d2ad46` for Hint-button messages, with ink type.

**Band colours** (the scroll's frame band, `godot/assets/ui/band_*.png`): ink <span style="color:#2e1d10">■</span> `#2e1d10`, ochre <span style="color:#c8a864">■</span> `#c8a864`, terracotta <span style="color:#ac6446">■</span> `#ac6446`, sage green <span style="color:#74886a">■</span> `#74886a`, pale green <span style="color:#94a280">■</span> `#94a280`, grey-blue <span style="color:#708092">■</span> `#708092`. While only walking and reading a restored scroll the band is tinted warm (`UI.VIEW`).

**Not yet categorized.** These are in use but not yet placed in the groups above:

| Colour | Value | Where it is used |
|---|---|---|
| Rule (`UI.RULE`) | <span style="color:#8f7142">■</span> `#8f7142` | Thin rules, unlit sound pips |
| Ochre (`UI.OCHRE`) | <span style="color:#62380e">■</span> `#62380e` | Secondary text: journal notes, menu values, lit sound pips |
| Cream (`UI.CREAM`) | <span style="color:#f1e7cd">■</span> `#f1e7cd` | Type on tags and on the main popup button, menu hover type, the Dangers' paper |
| Button hover (`ui.gd`, `scroll.tscn`, `menu.tscn`) | <span style="color:#efe0bb">■</span> `#efe0bb` | The fill of a button under the cursor; a lighter papyrus written out by hand, with no `UI.*` name |
| Disabled button (`scroll.tscn`, `menu.tscn`) | <span style="color:#cbb07c">■</span> <span style="color:#d6c091">■</span> dark papyrus `#cbb07c` at 50% | The fill of a disabled button; dark papyrus written out by hand |
| Dim (`UI.DIM`) | <span style="color:#1f140a">■</span> <span style="color:#807258">■</span> `#1f140a` at 50% (72% behind modals and popup boxes) | Behind the journal, modals, popup boxes and menus |
| Success flash (`UI.SUCCESS`) | multiplier (1.8, 1.4, 0.6) | A menu button flashes warm when it is pressed |
| Band tint (`UI.VIEW`) | multiplier (1.7, 1.25, 0.45) | The frame band while only walking and reading a restored scroll |
| Scroll paper (`papyrus.gdshader`, `figure.gdshader`) | base <span style="color:#e7d6ae">■</span> `#e7d6ae`, fibre <span style="color:#785929">■</span> `#785929` | The paper of the scroll scenes; not the same as `UI.PAPYRUS` |
| Warm light (`light.gdshader`, `slit_light.gdshader`) | <span style="color:#fff2c7">■</span> `#fff2c7`, core <span style="color:#fffae6">■</span> `#fffae6` | The finale light at the end of Procession; the slit of light in the doors |
| Dust (`procession.gd`) | <span style="color:#c9a869">■</span> `#c9a869` | The dust drops in Procession |
| Dissolve (`dissolve.gdshader`) | <span style="color:#b55b3c">■</span> `#b55b3c` | The red a crumbling drawing turns; a copy of `UI.RED` written out by hand |
| Dev outlines (`procession.gd`, the collision shapes of every scene) | <span style="color:#a33320">■</span> `#a33320`, <span style="color:#4d6b29">■</span> `#4d6b29`, <span style="color:#59bfe6">■</span> `#59bfe6` | `--show-hits` outlines and editor debug shapes only; never shown in play |

Scenes also write the palette out by hand: about 200 ink <span style="color:#2e1d10">■</span> rectangles (`#2e1d10`), and some papyrus <span style="color:#e2d0a6">■</span> (`#e2d0a6`, 38) and dark papyrus <span style="color:#cbb07c">■</span> (`#cbb07c`, 15) ones.

**Icons.** Ink on transparent, on the font's grid: 4 px main strokes next to 32 px text and 2 px next to 16 px, about 28 px tall, hard pixels only. Signs follow New Gardiner forms. Icons are drawn as rows in `.claude/skills/make-artwork/menu_images.py`, and the full rules are in `make-artwork`.

## 3. Feedback

- **Clickable things glow on hover.** A soft warm glow behind the drawing. The hover glow is `UI.GLOW`, gold <span style="color:#ffc247">■</span> <span style="color:#f3c86d">■</span> in every level.
- **Success.** The drawings just set right glow pale olive <span style="color:#a0aa72">■</span> <span style="color:#c8c191">■</span> (`#a0aa72`) for a moment, and the line in the strip turns green <span style="color:#3f7a2a">■</span> (`#3f7a2a`) and back to ink <span style="color:#2e1d10">■</span>.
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
