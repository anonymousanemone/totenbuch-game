# In-game agent: Notion pages

Everything about the in-game agent (the strange creatures as companions, the creatures stage and Min) on the Final project tracker in Notion, collected on 2026-11-29. Text is copied as Notion holds it. Where only part of a page is about the agent, only that part is copied, under its own heading.

Searched: Totenbuch Tasks, Weekly PPP and Risk Register. Weekly PPP and Risk Register have nothing on the in-game agent. Pages about production agents (the agent team, the implementation, playtest and hint agents) are left out.

| # | Page | Database | Status | Scope | Copied |
|---|---|---|---|---|---|
| 1 | Build a creatures stage for choosing a companion before a level | Totenbuch Tasks | Done | Creatures | whole page |
| 2 | Game-wide plan | Totenbuch Tasks | Plan | Game-wide | section "Strange creatures as agents (162-165)" |
| 3 | Game-wide doc: how the game behaves | Totenbuch Tasks | Documentation | Game-wide | section "Creatures stage" |
| 4 | Procession doc: how the level plays | Totenbuch Tasks | Documentation | Procession | section "Before Procession" |
| 5 | Thoth Opens the Sky 161 plan | Totenbuch Tasks | Plan | Thoth Opens the Sky 161 | one sentence |

---

## 1. Build a creatures stage for choosing a companion before a level

- **URL:** https://app.notion.com/p/42167ab14ecf81298adbfd870352cd9e
- **Database:** Totenbuch Tasks
- **Status:** Done
- **Scope:** Creatures
- **Category:** Gameplay
- **Role:** Tech Lead
- **Description:** Enable the stage only for Procession in the prototype.
- **Outcome:** Creatures stage opens before Procession in normal play. The player can preview all three creatures, pick Min or go alone. Stage regression and rendered checks passed.
- **Done in commit:** `b74b899f818e607e31d6877c5950305511e64187`
- **Done date:** 2026-11-23
- **Added in commit / Added date / Gate / Owner / PR or test link / Acceptance criteria / relations:** empty
- **Comments:** none
- **Last edited:** 2026-11-23 06:46 UTC

### Page body

- Use the usual frame and standardized creature sizes. Show all three planned agents.
- When the player clicks a creature, it starts following the player. Show the selected agent's characteristics and a Proceed button at the bottom. Disable Proceed when the selected agent is unbuilt.
- Make the stage available before every level except the Prologue, with a per-level boolean to toggle it. In the prototype, set it to true for Procession and false everywhere else.

#### Approved layout

- Use the creature's name tag in the bottom strip. Draw each creature at 1:1 scale with its native proportions and height.
- Build the usual top bar, an empty caption header, and the frame.
- Show only the shorter two-headed Ptah-dwarf. Place the avatar to the right of the three creatures, facing them.
- Use the shared scroll-camera fit and bring the frame up to the stage bars. The saved scene has no level HUD.

#### Agent log

- 2026-11-23 01:39 · Tech Lead · Built and verified the prototype stage, including entry with Min and Go alone. See `godot/tests/creatures_stage_regressions.gd`.

---

## 2. Game-wide plan: "Strange creatures as agents (162-165)"

- **URL:** https://app.notion.com/p/41b67ab14ecf81dcb580d1767f46445d
- **Database:** Totenbuch Tasks
- **Status:** Plan
- **Scope:** Game-wide
- **Description (whole page):** Shared work still open: restored state for new levels, journal format, creativity-vs-skill scale, citations check, and the open design questions.
- **Copied:** the section "Strange creatures as agents (162-165)", whole
- **Last edited:** 2026-11-23 06:34 UTC

### Section text

Decided 2026-11-18: the strange creatures are not a level of their own (no map card since 2026-11-17). They are folded in as agents, and their mechanics are game-wide. Moved from the old Amulets and Creatures plan.

- **162 Ihet cow:** a cow with disc and plumes wearing a menat; gives warmth and light for the darkest stretch, the walk to the Hall; can also be an ending image.
- **163:** a winged wedjat eye with human legs; a snake with human legs carrying a sun disc; another winged wedjat with legs. **Walking wedjat = the hint system:** when the player is stuck a legged eye walks across the scene and stops at the next interaction (diegetic, no new art). **Legged snake with sun disc = lantern bearer** in dark scenes.
- **164:** a winged three-faced goddess flanked by two dwarf-like figures with plumed or animal heads. **Three-way choice:** each face looks a different way, only one is true; match the face to the right companion.
- **165:** a figure with shoulder plumes and a scarab-bodied god with plumes and flail. **Transformation of the heart:** a callback that appears when the heart scarab from 30 is equipped.
- The unused map pictures (`assets/menu/chamber.png`, `creatures.png`) are still in the repo.
- Pitch preferences for the AI-agent assignment: reuse cut plate figures, minimal new art.

Prototype implementation, 2026-11-23. The companion choice stage is built and enabled for Procession. Min can follow into Procession, and the player can go alone. The legged snake and the shorter two-headed Ptah-dwarf appear in the stage with Proceed disabled. Companion dialogue and the remaining agents' in-level behavior are still planned. See [Game-wide doc: how the game behaves](https://app.notion.com/p/41b67ab14ecf81ecb4c6c78edc7db687).

---

## 3. Game-wide doc: how the game behaves: "Creatures stage"

- **URL:** https://app.notion.com/p/41b67ab14ecf81ecb4c6c78edc7db687
- **Database:** Totenbuch Tasks
- **Status:** Documentation
- **Scope:** Game-wide
- **Description (whole page):** Shared structure of the built game: map, dialogue strip, view mode, look and tests. Controls, descriptions, hints, journal, moveable objects and minigame view have their own pages.
- **Copied:** the section "Creatures stage", whole
- **Last edited:** 2026-11-23 06:40 UTC

### Section text

The prototype opens this pre-level scene on the way into Procession. `Scroll.SCENES` enables it with the `creatures_stage` boolean, which defaults to false. The Prologue and restored View mode open directly. The stage has no map card and choosing a companion does not change restoration progress or the save.

The usual title bar, blank caption header and double-rule frame surround the three creatures at their native drawing sizes. Click a creature to see its name tag and description and have it follow the avatar. Proceed is enabled for Min. Go alone enters without a companion.

The avatar starts to the right of the three creatures, facing them. The stage uses the standard scroll-camera fit and stays centered as the avatar moves. Stage-specific controls supply the top bar and selection strip.

For a direct debug launch of the stage, use `--level=procession --companions`. `T` opens the debug menu with no playtest actions on the stage.

---

## 4. Procession doc: how the level plays: "Before Procession"

- **URL:** https://app.notion.com/p/41b67ab14ecf81d78349e500863b9242
- **Database:** Totenbuch Tasks
- **Status:** Documentation
- **Scope:** Procession
- **Description (whole page):** Eight rites on spells 1-15: haul, standards, offering table, goose, water, mouth, bulls and the stand before Ra.
- **Copied:** the section "Before Procession", whole
- **Last edited:** 2026-11-23 06:34 UTC

### Section text

In normal play, the Creatures stage opens first. Choose Min and press Proceed to have him follow the avatar in Procession, or choose Go alone. The legged snake and the shorter two-headed Ptah-dwarf can be inspected on the stage. Their Proceed button is disabled. Entering restored View mode opens Procession directly.

Debug launch: `--level=procession --companions` opens the stage. Pressing `T` on the stage shows an empty playtest menu. The Procession playtest actions are available after entering the level.

---

## 5. Thoth Opens the Sky 161 plan: one sentence

- **URL:** https://app.notion.com/p/41b67ab14ecf816e988ce60422332586
- **Database:** Totenbuch Tasks
- **Status:** Plan
- **Scope:** Thoth Opens the Sky 161
- **Description (whole page):** Unbuilt: open the four winds in order with the compass, then on into the Hall.
- **Copied:** the second sentence of the page's opening paragraph
- **Last edited:** 2026-11-18 06:17 UTC

### Text

Split out of the old Amulets and Creatures plan on 2026-11-18: the amulets (155-160) are not used, and the strange creatures (162-165) moved to the Game-wide plan as agents.
