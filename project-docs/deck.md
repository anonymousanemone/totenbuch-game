# Totenbuch: G1 Concept Pitch

Sources: [GDD](gdd.md), [Risk Profile](risk.md), [Plan](plan.md).

---

## The X

Our game is a point-and-click walk along Lepsius's *Todtenbuch* papyrus (1842), where the player restores each scene of the scroll by looking closely at its drawn figures and putting right what is wrong, for the quiet pleasure of noticing.

---

## Player and motivation

- **For:** a curious adult or student who likes history but wants a more engaging way in; no Egyptology needed.
- **Motivation:** esteem and self-actualization, mastering an unfamiliar artefact. Competence: a puzzle solved by spotting. Autonomy: free walking and choice of order within a level.
- **If it works, a playtest shows:** the player's first click goes to a figure, not a piece; they read, then fix, and solve without the Hint button.

---

## Core loop

1. **Act:** walk the scroll and click a figure or caption, or drag a piece.
2. **Respond:** the figure glows, a journal note and description appear; a placement stays or returns; the scene changes.
3. **Interpret:** notice what is wrong or what a figure asks for (a man holds a loaf instead of his goose).
4. **Next action:** fix it; the picture shows the progress, and the next scene opens.

---

## Pillars

1. **Nothing is redrawn.** Every figure comes from the plates; puzzles reuse what is drawn.
2. **Learn once, recall later.** What a level teaches comes back in a later level.
3. **The end is the Weighing of the Heart (125).** Earlier scenes give evidence used at the scale.

---

## References and attribution

| Source | What we borrow | What we change | Terms |
|---|---|---|---|
| Lepsius, *Das Todtenbuch der Ägypter* (1842), Turin papyrus of Iufankh | Every figure and scene, spliced from 300-dpi plates | Cut, re-posed and recombined; never redrawn | Public domain. Digital edition credited to Dr. Marcus Müller (Totenbuch-Projekt, Bonn), UB Heidelberg / Propylaeum-DOK |
| C. H. S. Davis, *The Egyptian Book of the Dead* (1894) | Caption translations; the 42 Negative Confession declarations | Adapted and shortened; credited as adapted from Davis | Public-domain status to confirm |
| Old Fax font (George Blackwell) | All UI text | Unmodified | CC BY 4.0 |
| HUD borders and icons | UI frame | Made with Claude Code to match Old Fax | Ours |

**[To fill]** game references: specific games, moments or mechanics this borrows from.

---

## Scope

- **Included:** the five built levels; the Hint button.
- **Excluded:** a new level for G2; art drawn from scratch; procedural levels; multiplayer; network access in the release build.

---

## Risk Profile

| Dimension | Rating | Evidence | Mitigation |
|---|---|---|---|
| **IP / Concept** | Low | Lepsius plates public domain; Old Fax CC BY 4.0; five levels built. Davis's status to confirm | Confirm Davis's status; credit as adapted |
| **Business / Audience** | Medium | Niche subject, unusual approach; two one-player playtests, both about difficulty and pace | Tune from playtest numbers, at least two players per decision |
| **Technology** | Medium | The export is untested; no CI here | Test the export on another machine early |
| **Team** | Medium | One person reviews every commit, art fix and gate; Producer, BI and Release artifacts planned | Narrow G2 to one built level |
| **Genre / Mechanics** | Medium | Core loop and minigames built and tested; graded hints and "look before acting" untested | G2 playtest tests exactly these |
| **Timeline** | **High** | 13 days to G2/G3 (Nov 30) including Thanksgiving; November pace 8 commits | **Mitigation:** an already built level; the new level moves to after G3. Checked at the Nov 23 working session |

**How they combine:** Technology, Genre / Mechanics and Timeline all rest on one G2 build; using a built level lets one experiment answer all three.
