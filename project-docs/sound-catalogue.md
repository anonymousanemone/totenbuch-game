# Sound catalogue

Every sound the game makes: what sets it off, which file it plays, and roughly what it sounds like.

- **Source of truth:** `godot/assets/audio.json` (id → file, volume, pitch jitter, cooldown). Code calls `Sound.play("<id>")` and never names a file. See the `make-sound` skill.
- **Playing the clips:** in the local docs viewer (`python3 project-docs/serve.py --open`, or double-click `start-docs-viewer.command`) every file link below is a play button. On GitHub they are plain links to the `.wav`.
- **"Sounds like" is approximate.** It is written from how each effect is synthesised (`.claude/skills/make-sound/make_sounds.py`) and from the code that plays it, not from listening. Press play and correct any line that is wrong.
- **Shared files:** one file can serve several ids (the tap is both the click and the minigame start; the shimmer is used in three levels). Changing the file changes all of them; give an id its own file in `audio.json` to split them.
- **Rows with an empty Id and File** (at the bottom of each section) are reactions that have no sound yet: only what sets them off is written, as a brainstorm.
- **Level overrides:** a level can replace any sound by listing `<level>.<id>` in `audio.json` (for example `field.walk.step`). None do yet, and the music has one track (`default`) for every level.

## Music

| Id | Plays | File | Sounds like |
|---|---|---|---|
| `bgm.default` | Background music in every scene, fading between scenes | [seikilos.ogg](../godot/assets/audio/bgm/seikilos.ogg) | The Seikilos Epitaph (ancient Greek tomb song), an upbeat, lyre-like tune. Generated with ChatGPT, no outside recording. |

## Game-wide

Sounds that play in every level, or in any level that has the feature.

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `walk.step` | Each footstep of the avatar, in every walking scene. One of two files at random, pitch varied by up to 10%. | [walk_grass_1.wav](../godot/assets/audio/sfx/walk_grass_1.wav), [walk_grass_2.wav](../godot/assets/audio/sfx/walk_grass_2.wav) | A real recording of a footstep on dry grass: soft, crunchy rustle. | 0.5 s |
| `ui.click` | Any button pressed, and any click in the world that is more than a plain walk. | [tap.wav](../godot/assets/audio/sfx/tap.wav) | A soft finger tap on wood: a short, falling "tok". | 0.1 s |
| `minigame.begin` | A minigame starts: the haul, pouring water, the Prologue balance, Survival 45, 50, 52, 53, 57, and every Dangers fight. | [tap.wav](../godot/assets/audio/sfx/tap.wav) | The same wooden tap as the click. | 0.1 s |
| `success` | The Scribe says a success line (the green flash); a sign set in place in the Prologue. | [bell_success.wav](../godot/assets/audio/sfx/bell_success.wav) | Two soft bronze-bell strokes, the second a fifth higher: a small rising chime. | 1.7 s |
| `fail` | A loss: a Prologue sign falling onto the balance, a Dangers fight lost, a Survival 50, 52 or 53 game lost, the wrong standard held in the Procession. | [thud.wav](../godot/assets/audio/sfx/thud.wav) | A dull, low thud. | 0.4 s |
| `hint` | The Hint button. | [hint.wav](../godot/assets/audio/sfx/hint.wav) | One slow, clear bell note with a few shimmery overtones that ring out. | 1.8 s |
| `level.enter` | A level's strip appears and its title shows. | [unroll.wav](../godot/assets/audio/sfx/unroll.wav) | Papyrus unrolling: a dry rustle of paper noise. | 0.9 s |
| `level.complete` | The level's closing text (outro) appears. | [complete.wav](../godot/assets/audio/sfx/complete.wav) | A rising four-note plucked arpeggio, then a high bell on top: a small fanfare. | 2.1 s |
| `journal.open` | The Journal opens. | [paper.wav](../godot/assets/audio/sfx/paper.wav) | A short paper rustle. | 0.35 s |
| `journal.close` | The Journal closes. | [paper.wav](../godot/assets/audio/sfx/paper.wav) | The same rustle, a little quieter. | 0.35 s |
| `journal.entry` | Something is written into the Journal (its button flashes green). | [write.wav](../godot/assets/audio/sfx/write.wav) | A reed pen on papyrus: three quick dry scratches and a small flick. | 0.57 s |
| `object.pickup` | A movable object is picked up or starts being dragged. | [pickup.wav](../godot/assets/audio/sfx/pickup.wav) | A short airy "fup": a puff of noise over a quick rising tone. | 0.18 s |
| `object.drop` | A held object is put down or released. | [drop.wav](../godot/assets/audio/sfx/drop.wav) | A light low knock, like setting something on a table. | 0.22 s |

### Walking and the avatar

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A ground click sets him off toward the click point |  |  |  |
|  | [←] pressed: he starts walking left |  |  |  |
|  | [→] pressed: he starts walking right |  |  |  |
|  | An arrow tapped twice quickly: the sprint begins |  |  |  |
|  | The sprint (the faster footfall) while the double-tapped arrow stays held |  |  |  |
|  | The sprint ends (the key is let go or he stops) |  |  |  |
|  | An arrow let go: he stops walking |  |  |  |
|  | He arrives at the point he was walking to |  |  |  |
|  | He arrives beside a clicked figure, and reads it |  |  |  |
|  | He turns to face the other way |  |  |  |
|  | [←] pressed at the left limit of the scroll: he bumps against it |  |  |  |
|  | He walks into a wall or barrier that is not open yet (a closed gate, a vignette left too soon) |  |  |  |
|  | His walk is interrupted by another click (new target replaces the old) |  |  |  |
|  | He fades out into a minigame figure (the hauler, the man at the altar, the bending man, the mummy) |  |  |  |
|  | He fades back in when the minigame closes |  |  |  |
|  | He is hidden for the ending (Survival 63, the Prologue's closing light) |  |  |  |

### The pointer

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The pointer moves onto a figure: its hover glow fades in and the cursor becomes a hand |  |  |  |
|  | The pointer moves from one figure straight onto another: one glow out, the next in |  |  |  |
|  | The pointer leaves a figure: its glow fades out |  |  |  |
|  | The pointer moves onto a caption in the top register: the caption glows |  |  |  |
|  | The pointer moves onto a hidden sign inside the caption text (a sign that hides in the writing): it glows |  |  |  |
|  | The pointer moves over a piece that can be dragged: its glow fades in |  |  |  |
|  | The pointer moves over a locked-in part: the whole it belongs to glows |  |  |  |
|  | The pointer moves over a figure that cannot be used yet (the tutorial or a minigame is holding the scene): nothing glows |  |  |  |
|  | A click on a figure: the figure answers (before the description shows) |  |  |  |
|  | A click on a figure that has nothing new to say (read before) |  |  |  |
|  | A click on a figure while another thing is being done (a fight, a minigame): refused |  |  |  |
|  | A click on empty ground: the ground answers with a walk target |  |  |  |
|  | A click on a locked part: it answers as the whole it sits in |  |  |  |
|  | A click on a part that cannot be used yet (the first beard of a pair already taken, a sign already placed) |  |  |  |
|  | A press on a movable piece starts a press-drag (before it moves) |  |  |  |
|  | The press-drag passes the drag threshold: the piece lifts off and follows the pointer |  |  |  |
|  | A held piece is carried over a valid target (nothing lights it today) |  |  |  |
|  | A held piece is carried over a place it cannot go |  |  |  |
|  | A held piece is let go: it lands where it is accepted |  |  |  |
|  | A held piece is let go somewhere it is not accepted: it slides back to where it was taken from |  |  |  |
|  | A piece is attached to him by a world click (a carriable object): it settles on his body |  |  |  |
|  | A piece on his body is clicked: it only reads its description |  |  |  |
|  | A piece is locked in place: it can no longer be picked up |  |  |  |
|  | A task is done: what it set right glows pale green for a moment (the success glow) |  |  |  |
|  | A thing pulses red to point at it (the Hint button, the Journal button, a hidden sign, a heka sign, a knife sign, the water lines) |  |  |  |
|  | The red pulse ends |  |  |  |

### The Scribe's strip and messages

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A new line appears in the strip |  |  |  |
|  | A new line replaces one that was still showing |  |  |  |
|  | The speaker's tag changes (the Scribe, a danger's name, a bearer, the lector, the ox-driver) |  |  |  |
|  | A line is a success line (it turns green, then back to ink) |  |  |  |
|  | A line is an instruction line for a minigame (it stays until the game ends) |  |  |  |
|  | A line is a feedback line during a minigame (replaces the instruction, then the instruction returns) |  |  |  |
|  | A line is a description of a figure (it stays a while, then fades or returns to the standing line) |  |  |  |
|  | A description is shown over a standing line and the standing line returns after it |  |  |  |
|  | A line expires and fades out |  |  |  |
|  | A held object's description stays on the strip while it is dragged |  |  |  |
|  | A game-state change replaces the held object's description |  |  |  |
|  | A carried item appears in the strip (a sail, a sign, the adze) |  |  |  |
|  | A carried item leaves the strip (used, put down, lost) |  |  |  |
|  | The strip is hidden (the Journal is open) |  |  |  |
|  | The strip is dimmed (the tutorial's dark is up) |  |  |  |

### The Hint button

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The Hint button is pressed and gives its first grade (notice: where to look) |  |  |  |
|  | The Hint button is pressed again and gives the next grade (interpret) |  |  |  |
|  | The Hint button is pressed again and gives the last grade (act) |  |  |  |
|  | The Hint button is pressed when there is nothing more to say |  |  |  |
|  | The Hint button is greyed out (a minigame without hints, the ending, the tutorial) |  |  |  |
|  | A greyed Hint button is clicked: nothing happens |  |  |  |
|  | The Hint button comes back on (the game that greyed it has ended) |  |  |  |
|  | The Hint button flashes red (the tutorial step that is about it, Dangers' heka signs) |  |  |  |
|  | A hint line tells the player which way to go next (the explore line) |  |  |  |

### The Journal

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A new figure is written into the Journal (the button flashes green) |  |  |  |
|  | An existing entry is updated (name, text or picture changed) |  |  |  |
|  | The Journal button's count rises by one |  |  |  |
|  | The Journal button is pressed: the page opens over the scene |  |  |  |
|  | The Journal button is pressed again: the page closes |  |  |  |
|  | The close sign in the title bar is pressed |  |  |  |
|  | [esc] closes the Journal |  |  |  |
|  | A click beside the page closes it |  |  |  |
|  | The Journal opens at the entry just recorded |  |  |  |
|  | An icon in the icon row is clicked: the page changes to its entry, the icon is boxed in red |  |  |  |
|  | The icon row scrolls: [←] pressed |  |  |  |
|  | The icon row scrolls: [→] pressed |  |  |  |
|  | The icon row jumps to its start: [home] pressed |  |  |  |
|  | The icon row jumps to its end: [end] pressed |  |  |  |
|  | The page shows the level's hint because nothing is recorded yet |  |  |  |
|  | The Journal button is greyed out (the tutorial's dark is up) |  |  |  |
|  | The Journal button flashes red (the tutorial step that is about it) |  |  |  |
|  | The Journal button is pressed when nothing happens (an intro, an outro or a forced step) |  |  |  |

### Title bar, pause box and settings

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The Restart sign is pressed |  |  |  |
|  | The Menu sign is pressed: the pause box opens |  |  |  |
|  | [esc] pressed when nothing in the level used it: the pause box opens |  |  |  |
|  | The screen dims behind the pause box |  |  |  |
|  | Resume is pressed |  |  |  |
|  | [enter] pressed in the pause box: it resumes |  |  |  |
|  | [esc] pressed in the pause box: it resumes |  |  |  |
|  | Restart is pressed in the pause box |  |  |  |
|  | Settings is pressed in the pause box |  |  |  |
|  | Menu is pressed in the pause box |  |  |  |
|  | The keyboard focus moves from one pause button to the next |  |  |  |
|  | The Settings box opens |  |  |  |
|  | Sound: one pip is added |  |  |  |
|  | Sound: one pip is taken away |  |  |  |
|  | Sound: the lowest step is reached (silent) |  |  |  |
|  | BGM: one pip is added |  |  |  |
|  | BGM: one pip is taken away |  |  |  |
|  | BGM: the lowest step is reached (no music) |  |  |  |
|  | Fullscreen is switched on |  |  |  |
|  | Fullscreen is switched off |  |  |  |
|  | Reset entire game is pressed: the red question appears |  |  |  |
|  | The question is answered No |  |  |  |
|  | The question is answered Yes |  |  |  |
|  | [esc] pressed while the question is up: it goes away |  |  |  |
|  | Back is pressed in Settings |  |  |  |
|  | [esc] pressed in Settings: back to the pause box |  |  |  |
|  | The window is resized and the layout moves |  |  |  |

### Intro, outro and the level's frame

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The level's intro card appears (the star border, the title and rules) |  |  |  |
|  | The Play button on the intro is pressed |  |  |  |
|  | [enter] pressed on the intro |  |  |  |
|  | [space] pressed on the intro |  |  |  |
|  | [esc] pressed on the intro (leaves) |  |  |  |
|  | The intro card goes away and the scene is shown |  |  |  |
|  | The level's title appears in the title bar |  |  |  |
|  | The outro card appears |  |  |  |
|  | The outro's button is pressed |  |  |  |
|  | [enter] pressed on the outro |  |  |  |
|  | [space] pressed on the outro |  |  |  |
|  | The next level opens (the scene changes) |  |  |  |
|  | The level is restarted: the scene resets to its start |  |  |  |
|  | The level is left from the menu and comes back (a saved run is restored quietly) |  |  |  |

### Minigame view (every minigame)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A minigame is entered: the camera moves, once, to its framing |  |  |  |
|  | The vignette's frame lines slide out toward the edges of the screen |  |  |  |
|  | The vignette's frame lines slide out and lengthen to the lowered ground |  |  |  |
|  | The picture below the caption rule is framed closer (the ground drops) |  |  |  |
|  | The caption band stays at walking size and moves to the middle of the band |  |  |  |
|  | The text and everything outside the vignette are pushed out of the way or fade |  |  |  |
|  | The whole scroll zooms out so the figures shrink (the full-arena fights) |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | [enter] is pressed to begin (the game starts) |  |  |  |
|  | [enter] is pressed when the game is not waiting for it (nothing happens) |  |  |  |
|  | [space] is pressed while the game waits for [enter] (nothing happens) |  |  |  |
|  | A key the game does not use is pressed |  |  |  |
|  | [esc] is pressed: the game is left |  |  |  |
|  | [←] or [→] is pressed in a drag-and-drop game: the game is left |  |  |  |
|  | The game is left and the view closes back to walking |  |  |  |
|  | The game is won: the success glow, then the view closes |  |  |  |
|  | The game is lost: the view closes and he stands in the scroll again |  |  |  |
|  | A new attempt starts after a loss (waits for [enter] again) |  |  |  |
|  | The camera is held steady for the whole game (nothing moves it) |  |  |  |

## Prologue

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `prologue.descend` | The camera glides down to the next vignette. | [unroll.wav](../godot/assets/audio/sfx/unroll.wav) | Papyrus unrolling, as at a level start. | 0.9 s |
| `prologue.shine` | The rays of light reveal the final scene. | [shimmer.wav](../godot/assets/audio/sfx/shimmer.wav) | Five bright bell-like tones stacking up and fading: a glittering sparkle. | 1.84 s |
| `prologue.water` | The water is poured at the offering. | [water.wav](../godot/assets/audio/sfx/water.wav) | Running water: a bright, bubbling trickle. | 1.6 s |

Also uses `success` (a sign placed), `fail` (a sign hits the balance) and `minigame.begin` from the game-wide list.

### Moving through the vignettes

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The first vignette (151ab) is shown |  |  |  |
|  | He walks out through a column vignette's left wall, behind the frame line (unseen) |  |  |  |
|  | About three quarters of him is past the wall: the camera starts to pan down |  |  |  |
|  | The camera glides down to the next vignette |  |  |  |
|  | He walks in through the next vignette's right wall |  |  |  |
|  | He tries to leave a vignette whose lesson is not done: the wall stops him |  |  |  |
|  | The "you cannot move on" line appears |  |  |  |
|  | The row (151de, 152, 154): the camera follows him along it |  |  |  |
|  | He walks in front of the row's frame lines |  |  |  |
|  | He walks back toward 151de's right wall and is stopped there |  |  |  |
|  | The vignette is solved: the way on is open (nothing shows yet) |  |  |  |

### Tutorial: the dark and the spotlight

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The tutorial's dark comes over the scene above the strip |  |  |  |
|  | The avatar is lit (the outline left lit) |  |  |  |
|  | The lit step is done and the dark fades away |  |  |  |
|  | An ellipse is lit round the mummiform to be read |  |  |  |
|  | The ellipse is clicked |  |  |  |
|  | The scene is locked after the first read (nothing can be clicked) |  |  |  |
|  | The dark comes back whole with the journal line |  |  |  |
|  | The scene is locked until the clues line has come and gone |  |  |  |
|  | The clues line appears with the whole screen dark |  |  |  |
|  | The Hint step: the Hint button flashes red and is the only thing that can be pressed |  |  |  |
|  | The hint is on the strip and the dark stays a moment, then fades |  |  |  |
|  | The crown step: a circle round Nephthys's crown, hidden in the caption text, pulses red |  |  |  |
|  | A sign other than the crown is clicked first: it is lit for a moment with the Scribe's line |  |  |  |
|  | The sprint step on the row: the avatar and the line are lit until he sprints |  |  |  |
|  | The jar tutorial: the camera frames the jar and the woman, only the jar is lit |  |  |  |
|  | The jar is taken: the woman, he and the jar are lit |  |  |  |
|  | The jar tutorial ends |  |  |  |
|  | The tutorial's dark is switched off from the debug menu |  |  |  |

### 151ab: the swap (puzzle prologue.swap)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A mummiform is clicked: he walks over and reads it (it says they face away from each other) |  |  |  |
|  | Anubis is clicked and read |  |  |  |
|  | The second of the three figures is read: the clues line follows |  |  |  |
|  | The third is read: the hint is offered after a wait |  |  |  |
|  | A mummiform is pressed and held |  |  |  |
|  | The mummiform lifts and follows the pointer |  |  |  |
|  | A mummiform is carried over the other one |  |  |  |
|  | A mummiform is dropped on the other one: they swap places |  |  |  |
|  | The two mummiforms glide to their swapped places |  |  |  |
|  | A mummiform is dropped elsewhere: it slides back |  |  |  |
|  | The Scribe says the figure slides back |  |  |  |
|  | Both mummiforms now face Anubis: the success glow on the group |  |  |  |
|  | The success line appears and tells him to walk left |  |  |  |

### 151c: the mummy and the four signs (prologue.mummy, prologue.signs)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The mummy on the bier is clicked: he walks over and records the mummy and the bier |  |  |  |
|  | The Journal entry for the mummy and bier is written |  |  |  |
|  | The caption's hidden signs glow when the pointer is over them |  |  |  |
|  | A sign is clicked: he reads it |  |  |  |
|  | A sign is picked up by hand (press and drag) |  |  |  |
|  | The Scribe names the sign picked up ("the sign of Nephthys") |  |  |  |
|  | The faint imprint of the sign shows where it goes (a crown on her head, a seal under her hands) |  |  |  |
|  | The sign is carried over its imprint |  |  |  |
|  | A sign is dropped on its own imprint: it is put back and locked |  |  |  |
|  | A sign is dropped on the wrong imprint or elsewhere: it slides back |  |  |  |
|  | "The sign does not belong there" line |  |  |  |
|  | "Well spotted" line (a sign found before the tutorial pointed at it) |  |  |  |
|  | The crown pulses red the whole time he is in 151c until it is clicked or picked up |  |  |  |
|  | A goddess has both signs back: her Journal entry is written |  |  |  |
|  | All four signs are back: the success glow, the line, the way on opens |  |  |  |
|  | A hidden sign's imprint remains faint in the caption after the sign is taken |  |  |  |

### 151de: the balance (prologue.balance)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Both mummiforms rock on their feet while he walks about (the idle rock) |  |  |  |
|  | The right mummiform rocks half a rock behind the left |  |  |  |
|  | A mummiform is clicked: he walks round behind the left one |  |  |  |
|  | The screen sweeps out to the left (the slat and the figures left of 151de's line slide) |  |  |  |
|  | The view moves closer (the ground sits lower) |  |  |  |
|  | He faces Anubis |  |  |  |
|  | The bar appears (the outline, the red coloured part, the sweeping ink line) |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | [enter] is pressed: the line starts to sweep |  |  |  |
|  | The line sweeps along the bar (continuous) |  |  |  |
|  | The line reaches the end of the bar and turns back |  |  |  |
|  | [space] pressed inside the coloured part: a good press |  |  |  |
|  | [space] pressed outside the coloured part: a bad press |  |  |  |
|  | [space] pressed just outside, inside the leeway |  |  |  |
|  | The good press lowers that mummiform's rocking (it steadies) |  |  |  |
|  | The turn passes to the other mummiform |  |  |  |
|  | The coloured part jumps to a new place for the next round |  |  |  |
|  | The coloured part gets smaller (large, medium, small) |  |  |  |
|  | The mummiform whose turn it is rocks harder while nothing is pressed |  |  |  |
|  | The one waiting rocks at a share of that |  |  |  |
|  | Five seconds pass without a press: the mummiform whose turn it is loses its balance |  |  |  |
|  | A mummiform tips over about its corner |  |  |  |
|  | It hits something on the way down (the shrine, the other mummiform, him, the frame) |  |  |  |
|  | It lies on the ground a beat |  |  |  |
|  | The bar and the line fade out |  |  |  |
|  | The screen slides back |  |  |  |
|  | The fallen mummiform stands up again and rocks as before |  |  |  |
|  | The fall line appears ("click either one to try again") |  |  |  |
|  | A mummiform is clicked again to try again |  |  |  |
|  | All six presses are good: both mummiforms stand upright and steady |  |  |  |
|  | The rocking stops |  |  |  |
|  | The success glow on both mummiforms |  |  |  |
|  | The screen slides back |  |  |  |
|  | [esc] pressed: he quits, the screen slides back, the bar disappears |  |  |  |
|  | [←] or [→] pressed in the balance: nothing (it is not a drag game) |  |  |  |

### 154: the beards (prologue.beards)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A beard is clicked: he walks over and takes it (it goes onto his body) |  |  |  |
|  | The first beard line (a false beard from the lion's head) |  |  |  |
|  | The second beard is clicked and taken |  |  |  |
|  | The second beard line ("another false beard") |  |  |  |
|  | He carries both beards on his body (each at its own pose) |  |  |  |
|  | A beard is pressed on his body and dragged |  |  |  |
|  | The beard follows the pointer |  |  |  |
|  | The beard is carried over its mummy's head |  |  |  |
|  | A beard is dropped on its own mummy's head: it fastens on |  |  |  |
|  | "You fasten the beard back onto him" line |  |  |  |
|  | A beard is dropped on the wrong head or elsewhere: it goes back into his hand |  |  |  |
|  | "The beard does not belong there" line |  |  |  |
|  | Both beards are on: the success glow on both figures, the success line |  |  |  |
|  | A mummy without its beard stands still and reads "something looks off" |  |  |  |
|  | A bearded mummy stops wobbling (if it did) |  |  |  |

### 152: the jar and the bowl (prologue.jar)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The jar is clicked: he walks over and takes it (it goes onto his body) |  |  |  |
|  | The bowl is clicked and taken |  |  |  |
|  | A woman without her jar is clicked: the tutorial's jar step starts |  |  |  |
|  | The jar is pressed on his body and dragged |  |  |  |
|  | The jar is carried over the woman's hands |  |  |  |
|  | The jar is dropped in her hands: it is put back |  |  |  |
|  | "The jar is back in the woman's hands" line |  |  |  |
|  | The jar is dropped elsewhere: it goes back into his hand |  |  |  |
|  | "The jar does not belong there" line |  |  |  |
|  | The bowl is dropped in her other hand |  |  |  |
|  | The water starts to run from the jar to the seated man's hand |  |  |  |
|  | The stream runs (continuous) |  |  |  |
|  | Drops fall from the stream |  |  |  |
|  | The success glow on the woman, the jar and the man |  |  |  |

### 154: turning the mummy (prologue.flip)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The mummy starts mirrored (it faces the wrong way) |  |  |  |
|  | The mummy is pressed and held |  |  |  |
|  | The mummy is dragged sideways: it turns about its middle (continuous, as far as the drag goes) |  |  |  |
|  | The mummy is let go before halfway: it turns back |  |  |  |
|  | The mummy is let go past halfway: it stays turned, as drawn |  |  |  |
|  | The mummy is right: the success glow, the success line |  |  |  |

### The Prologue's ending

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Every lesson is done: a short wait |  |  |  |
|  | He walks to the head of 154's bier |  |  |  |
|  | He stands still facing the bier |  |  |  |
|  | The sun disc's light begins to spread |  |  |  |
|  | The light runs down the two rays (reveals from the top) |  |  |  |
|  | The light floods the screen |  |  |  |
|  | The Prologue is finished and the funeral procession opens |  |  |  |

## Procession

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `procession.offering.snap` | An offering is set into its place on the table. | [clack.wav](../godot/assets/audio/sfx/clack.wav) | A short, hard wooden clack. | 0.12 s |
| `procession.offering.topple` | An offering tips off and falls over. | [topple.wav](../godot/assets/audio/sfx/topple.wav) | Four clacks in quick, uneven succession: something tumbling. | 0.46 s |
| `procession.mouth.chip` | A stroke of the adze chips the mummy's mouth (one of three at random). | [chip_1.wav](../godot/assets/audio/sfx/chip_1.wav), [chip_2.wav](../godot/assets/audio/sfx/chip_2.wav), [chip_3.wav](../godot/assets/audio/sfx/chip_3.wav) | A tiny dry chip of stone or wood; three slight variations. | 0.08 s |
| `procession.mouth.open` | The mouth is opened (the ritual speaks). | [shimmer.wav](../godot/assets/audio/sfx/shimmer.wav) | The glittering sparkle, as in the Prologue. | 1.84 s |
| `procession.water` | The water pot is tilted far enough to pour. | [water.wav](../godot/assets/audio/sfx/water.wav) | Running water, as above. | 1.6 s |
| `procession.calf.turn` | The calf is turned round. | [pickup.wav](../godot/assets/audio/sfx/pickup.wav) | The airy "fup" of picking something up. | 0.18 s |
| `procession.kneel` | The avatar kneels at the end. | [kneel.wav](../godot/assets/audio/sfx/kneel.wav) | Cloth settling: a soft swish and rustle. | 0.5 s |

The wrong standard held plays `fail`; the haul and the water pouring play `minigame.begin`.

### Walking the scroll

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A caption in the top register is clicked: its title is shown |  |  |  |
|  | A figure is clicked: he walks to it and it is read |  |  |  |
|  | A figure is clicked a second time: the same description again |  |  |  |
|  | A figure of the hauling (the ox, the driver, the hauler, the censer priest, the sledge) is clicked |  |  |  |
|  | The sprint reminder: the screen goes dark with only him lit until he sprints |  |  |  |
|  | He sprints and the dark fades away |  |  |  |
|  | The stela by the tomb shows a pattern: an imprint comes up in ink once the other rites are done |  |  |  |
|  | The scribe says the stela has news (a rite changed something) |  |  |  |
|  | Viewing: every rite is done and the scroll is as Lepsius drew it |  |  |  |

### The haul (procession.haul)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The ox, the driver or the sledge is clicked: he takes up the rope |  |  |  |
|  | He fades into the original hauler |  |  |  |
|  | The vignette opens out over the start of plate I |  |  |  |
|  | The train stands back from where it is drawn |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | The empty rope shudders now and then before it is taken up |  |  |  |
|  | [enter] pressed: the driver's call begins |  |  |  |
|  | "Ready..." (the count-in) |  |  |  |
|  | "...and..." (the count-in) |  |  |  |
|  | "Heave!" (the first beat) |  |  |  |
|  | The whip flicks on the count-in |  |  |  |
|  | The whip is drawn back and falls on every beat |  |  |  |
|  | The driver's call sounds on every beat |  |  |  |
|  | [space] pressed on the beat: a pull |  |  |  |
|  | A click pressed on the beat: a pull |  |  |  |
|  | The hauler leans into the rope |  |  |  |
|  | The ox heaves |  |  |  |
|  | The whole train gains a step |  |  |  |
|  | A little dust is kicked up |  |  |  |
|  | [space] pressed off the beat: the rope goes slack |  |  |  |
|  | A click pressed off the beat: the rope goes slack |  |  |  |
|  | The hauler lurches |  |  |  |
|  | The sledge slips back |  |  |  |
|  | "Too early" and "too late" lines |  |  |  |
|  | A beat is let pass: the bier stops |  |  |  |
|  | "Missed a beat" line |  |  |  |
|  | The next good pull after a miss: "That's it. Keep the beat" |  |  |  |
|  | [esc] pressed: he lets go of the rope |  |  |  |
|  | The train stands where it stalled |  |  |  |
|  | "Take up the rope again when you are ready" line |  |  |  |
|  | "Wait for my call" line (a press during the count-in) |  |  |  |
|  | The sledge stands where it is drawn again: the success glow |  |  |  |
|  | The vignette closes |  |  |  |
|  | The hauler stays on the rope in the drawing and the walking avatar returns |  |  |  |

### The standards (procession.standards)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A standard-bearer is clicked: he walks over |  |  |  |
|  | The camera holds on the eight bearers |  |  |  |
|  | The instructions appear |  |  |  |
|  | A bearer speaks |  |  |  |
|  | The plumed lector is clicked: he recites the order |  |  |  |
|  | A sign appears over the lector's sheet |  |  |  |
|  | Each sign fades in, is held, and fades as the next comes (jackal first) |  |  |  |
|  | The last sign fades: the order goes into the Journal and the button flashes |  |  |  |
|  | The recital line: "You record the order in your journal" |  |  |  |
|  | A standard is pressed: it is taken up |  |  |  |
|  | "You take [standard] from [bearer]" line |  |  |  |
|  | The standard follows the pointer |  |  |  |
|  | The standard is carried over a pole |  |  |  |
|  | A standard is let go over its own pole: it is set there |  |  |  |
|  | "You set [standard] at [bearer]" line |  |  |  |
|  | A standard is let go over another pole: it swaps with the one there |  |  |  |
|  | The swapped standard goes to the first pole |  |  |  |
|  | "[Standard] doesn't belong at [bearer]" line |  |  |  |
|  | A standard is let go anywhere else: it goes back to where it was |  |  |  |
|  | An empty pole is pressed: "take a standard from another bearer first" |  |  |  |
|  | A pole with a wrong standard is clicked and read |  |  |  |
|  | All eight are on their own poles: the success glow |  |  |  |
|  | Stuck with the lector unheard: "there is more to do ahead" line |  |  |  |
|  | [esc] pressed: he leaves the game and what he holds goes back |  |  |  |
|  | Walking off from the bearers leaves the game |  |  |  |

### The offering table (procession.offerings)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The offering table is clicked: he steps up behind the lector |  |  |  |
|  | The camera holds on the table, from the man with the jar to the goose-bearer |  |  |  |
|  | The loose pieces lie on the floor at any angle |  |  |  |
|  | The pieces fall through the shelf at first, then the shelf holds |  |  |  |
|  | A loose piece is pressed |  |  |  |
|  | A piece is lifted: it follows the pointer |  |  |  |
|  | A piece is dragged across the shelf |  |  |  |
|  | A piece is dragged over its place |  |  |  |
|  | A piece is let go in its place with everything it rests on there: it snaps upright |  |  |  |
|  | A piece is let go in its place before what it rests on: it topples and falls to the floor |  |  |  |
|  | A piece is let go above the shelf: it stays on the shelf |  |  |  |
|  | A piece is let go on the floor: it drops and lands |  |  |  |
|  | A piece lands on another piece |  |  |  |
|  | A piece rolls or slides on the floor |  |  |  |
|  | Two pieces knock together |  |  |  |
|  | A piece is let go on the goose-bearer: it goes back to him |  |  |  |
|  | The palm frond starts lying on the upper shelf and is picked up last |  |  |  |
|  | "It needs support. Place the lower offerings first" line |  |  |  |
|  | The lector speaks: he shows the next piece to place |  |  |  |
|  | "He tells you the next offering to place" line |  |  |  |
|  | A placed piece is clicked: it reads its description |  |  |  |
|  | A placed piece cannot be pulled out again |  |  |  |
|  | The table is whole: the success glow |  |  |  |
|  | The offerings line: "The offering table is whole again" |  |  |  |
|  | [esc] pressed: he steps away, what he holds goes back, nothing is lost |  |  |  |
|  | Walking off leaves the table |  |  |  |

### The goose-bearer (procession.goose)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He cries now and then: ink tear drops fly from his eye to both sides |  |  |  |
|  | The drops fall |  |  |  |
|  | He sobs now and then (a slight squash) |  |  |  |
|  | The bearer is clicked: he hands over the loaf |  |  |  |
|  | His arms are empty: "he stares forlornly at his empty hands" |  |  |  |
|  | The loaf is taken |  |  |  |
|  | "Odd that he's holding bread" line |  |  |  |
|  | The goose is carried to him |  |  |  |
|  | The goose is let go in his arms: it goes in |  |  |  |
|  | He takes his goose |  |  |  |
|  | The loaf falls from his arms (when swapped for the goose) |  |  |  |
|  | He squashes and stretches for joy |  |  |  |
|  | Something else is let go in his arms: "This doesn't belong in his arms" |  |  |  |

### Pouring the water (procession.water)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The jar or the priest is clicked: he steps up behind the priest |  |  |  |
|  | The camera holds on the scene |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | A faint dotted ghost of the line shows |  |  |  |
|  | [enter] pressed: the jar is worked from here |  |  |  |
|  | The priest's tired arm droops, tipping the jar further (continuous) |  |  |  |
|  | The droop is pulled down harder or softer at random |  |  |  |
|  | The jar is pressed: he takes hold |  |  |  |
|  | The jar is dragged: it tips |  |  |  |
|  | The jar is let go: it rises |  |  |  |
|  | [space] pressed: the arm is pushed up |  |  |  |
|  | [space] let go: the arm sinks |  |  |  |
|  | The arm keeps swinging after a push or pull |  |  |  |
|  | The jar is too high: it only drips |  |  |  |
|  | Drops fall from the spout |  |  |  |
|  | "Too high: the jar only drips" line |  |  |  |
|  | The jar is in the window: the water runs along the line |  |  |  |
|  | The line draws itself in (continuous) |  |  |  |
|  | The drawn part dries back a little when not pouring along the line |  |  |  |
|  | The jar droops too far: the water gushes out |  |  |  |
|  | The gush falls on the woman's raised hands and splashes |  |  |  |
|  | "His arm droops too far" line |  |  |  |
|  | "The water runs along the line" line |  |  |  |
|  | The whole line is drawn: the jar settles where it is drawn |  |  |  |
|  | The success glow on the priest, the stream and the mummy |  |  |  |
|  | [esc] pressed: he lets go of the jar and what is drawn dries back a little |  |  |  |

### The three bulls (procession.bulls)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A bull is clicked: he steps up and the camera holds all three |  |  |  |
|  | The calf shies now and then while it faces the block |  |  |  |
|  | The calf is pressed |  |  |  |
|  | The calf is dragged sideways: it turns about its middle (continuous) |  |  |  |
|  | The calf is let go before halfway: it turns back |  |  |  |
|  | The calf is let go past halfway: it faces the plumed ox and settles |  |  |  |
|  | "The calf turns its back on the block and settles" line |  |  |  |
|  | The plumes are pressed |  |  |  |
|  | The plumes follow the pointer |  |  |  |
|  | The plumes are let go on the bull at the block's head: they settle there |  |  |  |
|  | The plumes are let go anywhere else: they go back |  |  |  |
|  | "The disc and plumes sit on the living ox again" line |  |  |  |
|  | The plumed ox lowers his head to the calf (both are right) |  |  |  |
|  | The success glow on all three |  |  |  |
|  | "The plumed ox lowers his head to the calf" line |  |  |  |
|  | Walking off or [esc]: he leaves the bulls |  |  |  |

### The Opening of the Mouth (procession.opening_mouth)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The stand of instruments is clicked: the adze is taken |  |  |  |
|  | The adze goes onto his body |  |  |  |
|  | The adze is clicked on the stand again: it goes back |  |  |  |
|  | He carries the adze |  |  |  |
|  | The mummy is clicked with the adze in hand: he walks over |  |  |  |
|  | The adze is dragged onto the mummy |  |  |  |
|  | The camera moves in on the mummy's face (the close view) |  |  |  |
|  | The instructions appear |  |  |  |
|  | The adze is held by the end of its handle: it follows the pointer, the blade tip at the point |  |  |  |
|  | The adze tip is over the mouth or the eye |  |  |  |
|  | A click while carving: the adze comes down a little about the pointer |  |  |  |
|  | The blade tip chips the mouth: progress on the mouth stroke |  |  |  |
|  | The blade tip chips the eye: progress on the eye stroke |  |  |  |
|  | A strike misses both features: nothing is cut |  |  |  |
|  | Holding or dragging does not cut |  |  |  |
|  | A stroke is finished (the mouth, then the eye) |  |  |  |
|  | The reveal path of the mouth is inked in as it is cut |  |  |  |
|  | The mouth opens and words come out |  |  |  |
|  | "You touch the adze to the mummy's mouth" line |  |  |  |
|  | The words rise above the mummy and wait |  |  |  |
|  | The words are clicked: "You take up the words" |  |  |  |
|  | The words follow the pointer |  |  |  |
|  | The words are carried over the imprint over Ra |  |  |  |
|  | The words are let go at the imprint: they are set there |  |  |  |
|  | The words are let go elsewhere: they go back above the mummy |  |  |  |
|  | The caption reads as drawn: the success line "They read:" |  |  |  |
|  | [esc] pressed: he steps away, the adze goes back on the stand |  |  |  |
|  | "We can try his face again when you are ready" line |  |  |  |

### The offering stand before Ra (procession.offering_stand)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The stela is clicked: it shows the pattern (blank until the other rites are done) |  |  |  |
|  | The stela's imprint comes up in ink |  |  |  |
|  | A hidden piece (the stand, the sun disc, the lotus) is clicked: it is found |  |  |  |
|  | The piece goes onto his body in its posed place |  |  |  |
|  | It is mirrored as he turns |  |  |  |
|  | "This might come in handy later" line (hands full) |  |  |  |
|  | The sun disc rides with the sledge |  |  |  |
|  | The piece is pressed on his body and dragged |  |  |  |
|  | The piece follows the pointer |  |  |  |
|  | The piece is carried over Ra's place |  |  |  |
|  | Ra points out the stand's foundation as the piece passes over him |  |  |  |
|  | The piece is let go on its place: it goes on |  |  |  |
|  | The piece is let go on its place before what it rests on: "nothing to rest on yet" |  |  |  |
|  | The piece is let go elsewhere: it goes back onto him |  |  |  |
|  | The stand is up, then the sun disc, then the lotus |  |  |  |
|  | The success glow on the stand, the sun and the lotus |  |  |  |
|  | "The stand stands before Ra again" line |  |  |  |

### Kneeling and the ending

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Every rite is done: he is sent to the adorer's place before Ra |  |  |  |
|  | He walks there |  |  |  |
|  | The kneeling adorer is absent until he kneels in his place |  |  |  |
|  | He kneels |  |  |  |
|  | The adorer appears kneeling |  |  |  |
|  | Light pours from Ra's disc and the new sun |  |  |  |
|  | The light floods the screen |  |  |  |
|  | The level ends |  |  |  |

## Dangers

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `dangers.expand` | A fight opens and the vignette frame widens. | [expand.wav](../godot/assets/audio/sfx/expand.wav) | A rising, airy whoosh. | 0.7 s |
| `dangers.thrust` | The player thrusts the spear. | [thrust.wav](../godot/assets/audio/sfx/thrust.wav) | A quick sharp whoosh. | 0.22 s |
| `dangers.bitten` | The spear-bearer is bitten or hurt. | [bearer_hurt.wav](../godot/assets/audio/sfx/bearer_hurt.wav) | A digital "ouch": three falling, crunchy square-wave steps. | 0.24 s |
| `dangers.struck.snake` | A snake is speared. | [struck_snake.wav](../godot/assets/audio/sfx/struck_snake.wav) | A short, sharp squeal falling in pitch over a burst of hiss. | 0.3 s |
| `dangers.struck.beetle` | A beetle is speared. | [struck_beetle.wav](../godot/assets/audio/sfx/struck_beetle.wav) | A dry crunch and a thin squeak. | 0.23 s |
| `dangers.struck.croc` | A crocodile is speared. | [struck_croc.wav](../godot/assets/audio/sfx/struck_croc.wav) | A short low bark with a rasp. | 0.4 s |
| `dangers.struck.apep` | Apep's crest is pressed down. | [struck_apep.wav](../godot/assets/audio/sfx/struck_apep.wav) | A deep roar falling into a rumble. | 0.9 s |
| `dangers.hiss` | A snake fight starts (twin, creeping, lunging, the sheaf). | [hiss.wav](../godot/assets/audio/sfx/hiss.wav) | A long, high, breathy hiss that swells and fades. | 0.8 s |
| `dangers.scuttle` | The beetle fight starts. | [scuttle.wav](../godot/assets/audio/sfx/scuttle.wav) | Many tiny dry clicks, like claws on stone. | 0.6 s |
| `dangers.croc` | The crocodile fights start, and each time a crocodile bites. Pitch varied; at least 0.3 s apart. | [growl.wav](../godot/assets/audio/sfx/growl.wav) | A low rasping grunt, buzzing and falling in pitch. | 0.8 s |
| `dangers.donkey` | The donkey fight starts, and each time the donkey is hurt. | [bray.wav](../godot/assets/audio/sfx/bray.wav) | A donkey's "hee-haw": a rising squeal then a falling groan, twice. | 1.47 s |
| `dangers.rumble` | The Apep fight starts. | [rumble.wav](../godot/assets/audio/sfx/rumble.wav) | A very low, swelling rumble. | 1.6 s |

A lost fight plays `fail`; each fight start also plays `minigame.begin`.

### Walking and taking up the spear

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A creature is clicked: it is described |  |  |  |
|  | A group of creatures (the crocodiles of a spell, the donkey and its snake) is clicked: described together |  |  |  |
|  | A spell's caption is clicked: its title is shown |  |  |  |
|  | A caption is hovered: its signs glow |  |  |  |
|  | The spear is clicked: he takes the spear-bearer's place |  |  |  |
|  | The spear-bearer appears where the spear stands |  |  |  |
|  | The creature stirs as the fight is about to open (it notices the spear) |  |  |  |
|  | The fight view opens (the vignette widens) |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | A won fight is clicked again: only a description |  |  |  |
|  | The spell-38 gate stops him until the dangers before it are overcome |  |  |  |
|  | The gate line (the blocked line) |  |  |  |
|  | A danger is overcome: the vignette goes back as drawn on the plate |  |  |  |
|  | The success glow on the creatures and the bearer |  |  |  |
|  | The bearer and his spear stand in the drawing as drawn |  |  |  |
|  | The fight's Journal entry is written (the fight count and time) |  |  |  |

### Every fight: health, signs and the ankh

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The flesh signs (health) appear in red over the bearer's head |  |  |  |
|  | A flesh sign is lost and the rest close up |  |  |  |
|  | The last flesh sign is lost: the fight is lost |  |  |  |
|  | The bearer is struck: he flushes red and fades back |  |  |  |
|  | The bearer shakes |  |  |  |
|  | The creature is struck: it flushes red and fades back |  |  |  |
|  | The creature shakes |  |  |  |
|  | The bearer crumbles away (dissolve) when the fight is lost |  |  |  |
|  | The vignette closes after a loss |  |  |  |
|  | He stands in the scroll again and the spear stands as drawn |  |  |  |
|  | The spear is clicked again to take it up from the first wave |  |  |  |
|  | The ankh appears above the bearer's head (life carried) |  |  |  |
|  | A damaging mistake flashes the ankh instead of costing flesh |  |  |  |
|  | The ankh flashes red |  |  |  |
|  | "Spear [n] times" score line (life) |  |  |  |
|  | The life clue is said and then repeated while the endless fight goes on |  |  |  |
|  | Without either sign the later fights are at their hardest: the scribe suggests the breath |  |  |  |
|  | A spear thrust: the spear runs out and is drawn back again |  |  |  |
|  | The thrust is held out while pinned (Apep) |  |  |  |
|  | The spear drawn back at rest |  |  |  |
|  | The spear's red flash with heka ([shift] held on the thrust) |  |  |  |
|  | [shift] pressed in a fight (heka) |  |  |  |
|  | [shift] let go |  |  |  |
|  | [↑] pressed: he moves up |  |  |  |
|  | [↓] pressed: he moves down |  |  |  |
|  | [←] pressed: he turns or steps left |  |  |  |
|  | [→] pressed: he turns or steps right |  |  |  |
|  | [a] and [d] pressed as [←] [→] |  |  |  |
|  | [w] and [s] pressed as [↑] [↓] |  |  |  |
|  | [space] pressed: thrust |  |  |  |
|  | [esc] pressed: he steps back out of the fight (it is not won) |  |  |  |

### Spells 31 and 32: the crocodiles

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The first crocodile appears |  |  |  |
|  | The crocodiles come on in waves |  |  |  |
|  | A crocodile walks toward him |  |  |  |
|  | A crocodile reaches the spear: it is struck |  |  |  |
|  | A crocodile is defeated: it turns away |  |  |  |
|  | "The crocodile turns away" line |  |  |  |
|  | "Well struck. More are coming" line |  |  |  |
|  | A crocodile reaches him: it bites |  |  |  |
|  | "The crocodile samples your flesh" line |  |  |  |
|  | A red crocodile appears |  |  |  |
|  | "A red crocodile needs a red spear" line |  |  |  |
|  | The spear turns red with [shift] (heka) |  |  |  |
|  | The red crocodile is struck with the heka thrust: the crocodiles draw back |  |  |  |
|  | Signs begin to glow red above |  |  |  |
|  | "The crocodiles draw back. Above, signs begin to glow red" line |  |  |  |
|  | Heka is spent on an ordinary crocodile: it seizes the word of power and makes off with it |  |  |  |
|  | "Magic spent on an ordinary crocodile" line |  |  |  |
|  | A crocodile slips past him to the wall |  |  |  |
|  | It steals the word of power and goes |  |  |  |
|  | "A crocodile slips past you" line |  |  |  |
|  | The crocodiles come from both sides (spell 32) |  |  |  |
|  | A crocodile comes from behind: "One comes from behind" line |  |  |  |
|  | [←] [→] turn him to face either way |  |  |  |
|  | A crocodile reaches the wall on the far side |  |  |  |
|  | The croc fight is won: the crocodiles turn and leave |  |  |  |

### Spell 33: the lunging snake

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The snake waits coiled |  |  |  |
|  | The snake springs |  |  |  |
|  | The spear is thrust too early: it was already coming back up |  |  |  |
|  | "Too early" line |  |  |  |
|  | The spear is thrust too late: the snake was past the point |  |  |  |
|  | "Too late" line |  |  |  |
|  | The spear is thrust in time: the snake is struck |  |  |  |
|  | The snake bites |  |  |  |
|  | "Ouch! Try not to let it bite you!" line |  |  |  |
|  | The snake dies |  |  |  |

### Spell 35: the snakes on the ground

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A snake slithers in from one side |  |  |  |
|  | A snake slithers in from the other |  |  |  |
|  | A snake comes along the ground toward him |  |  |  |
|  | A snake is struck |  |  |  |
|  | A snake bites |  |  |  |
|  | "The snake delights in your blood" line |  |  |  |
|  | A snake slips past him |  |  |  |
|  | "It slipped past you. Now it waits on the other side" line |  |  |  |
|  | The slipped snake appears on the other side |  |  |  |
|  | [↑] [↓] move him between the lines |  |  |  |
|  | [←] [→] turn him to face either side |  |  |  |
|  | The controls line ("Press [space] to attack...") |  |  |  |
|  | All the snakes are struck: the fight is won |  |  |  |

### Spell 36: the beetles

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Five beetles come on |  |  |  |
|  | The beetles scuttle across the ground |  |  |  |
|  | A beetle comes near him |  |  |  |
|  | A beetle is struck |  |  |  |
|  | A beetle slips past him |  |  |  |
|  | "It slipped past one time too many" line |  |  |  |
|  | Too many beetles get by: the swarm of beetles fills the screen |  |  |  |
|  | He cannot step: a step key does nothing |  |  |  |
|  | [←] [→] turn him |  |  |  |
|  | All five beetles are struck: the fight is won |  |  |  |

### Spell 37: the two Merety snakes

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A snake sits on each side |  |  |  |
|  | A snake's sign in the caption flashes (the clue sign) |  |  |  |
|  | A snake squashes down |  |  |  |
|  | A snake springs |  |  |  |
|  | A snake springs from the side he is not facing |  |  |  |
|  | "It sprang from your other side" line |  |  |  |
|  | He turns to face a snake: [←] or [a] |  |  |  |
|  | He turns to face a snake: [→] or [d] |  |  |  |
|  | The spear is thrust as the snake springs: it is struck |  |  |  |
|  | The spear is thrust too early or too late: "Too early or too late" line |  |  |  |
|  | He provokes a snake with the spear: it sees the spear and springs |  |  |  |
|  | "It saw the spear and sprang" line |  |  |  |
|  | A snake bites: "Bitten" line |  |  |  |
|  | The bite advice line |  |  |  |
|  | Both snakes are struck: the fight is won |  |  |  |

### Spell 38: the ankh and the sail

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The ankh and the sail wait in the god's hands |  |  |  |
|  | The ankh is clicked: he takes it (it goes onto his body) |  |  |  |
|  | The sail is clicked: he takes it |  |  |  |
|  | Taking a second sign returns the first to the giver's hand |  |  |  |
|  | The ankh rides on him, bobbing and mirrored as he turns |  |  |  |
|  | The sail rides on him |  |  |  |
|  | The ankh or the sail is described |  |  |  |
|  | Both are carried: only one at a time |  |  |  |
|  | The gate vignette is open |  |  |  |

### Spell 39: Apep (the wave fight)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Apep lies coiled under the vignette |  |  |  |
|  | A wave runs along his body |  |  |  |
|  | A wave is small: a thrust can press it down |  |  |  |
|  | A wave is large: too big to press down |  |  |  |
|  | The red mark under the spear point |  |  |  |
|  | A wave reaches the spear point |  |  |  |
|  | The spear is thrust as the wave reaches the point: the wave is pressed down |  |  |  |
|  | The spear rests a step further in after each wave pressed down |  |  |  |
|  | "Waves pressed back [n] times" line |  |  |  |
|  | The spear is thrust too early: "wait until the wave reaches your spear point" |  |  |  |
|  | The spear is thrust when there is no wave: "Nothing there to press down" |  |  |  |
|  | A wave comes and goes before the spear reaches it: "your spear came and went" |  |  |  |
|  | The wave lifts his head from under the spear |  |  |  |
|  | Apep bites |  |  |  |
|  | "A big wave" lesson line |  |  |  |
|  | "Too big to press down: hop back" line |  |  |  |
|  | [→] pressed: he hops back |  |  |  |
|  | [→] pressed with his back to the wall: "nowhere left to hop" |  |  |  |
|  | [←] pressed: he hops forward again |  |  |  |
|  | He hops back from a big wave: Apep snaps at nothing |  |  |  |
|  | "You hop back, and he snaps at nothing" line |  |  |  |
|  | He gives ground for nothing: Apep slides nearer |  |  |  |
|  | "You gave ground for nothing" line |  |  |  |
|  | The wave signs in the caption flash |  |  |  |
|  | Apep is pinned at the neck: he lies still |  |  |  |
|  | The spear rests as drawn once he lies still |  |  |  |

### Spell 40: the Eater of the Ass (donkey)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The donkey stands with the snake behind it |  |  |  |
|  | The snake stops and its coils tighten |  |  |  |
|  | The snake's head comes up |  |  |  |
|  | The snake's head is fully raised at the spear point |  |  |  |
|  | The snake's head is half raised |  |  |  |
|  | The snake's head goes back down |  |  |  |
|  | [←] [→] step him along |  |  |  |
|  | He steps to where the head will come up |  |  |  |
|  | The spear is thrust when the head is fully up: the snake is struck |  |  |  |
|  | The spear is thrust when the head is not up: it misses |  |  |  |
|  | The spear grazes the donkey: "Don't strike the donkey" |  |  |  |
|  | The spear goes into the donkey: it brays (hurt) |  |  |  |
|  | A flesh sign of the donkey is lost |  |  |  |
|  | The spear strikes the donkey but life holds (the ankh) |  |  |  |
|  | The snake bites the donkey: it brays |  |  |  |
|  | "It bites the donkey" line |  |  |  |
|  | The donkey is eaten by the snake: "the snake has eaten the donkey, and laughs" |  |  |  |
|  | The donkey fight is lost |  |  |  |
|  | The snake is struck enough times: the fight is won |  |  |  |

### Spell 41: the snake in the sheaf

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The sheaf stands with the snake hidden |  |  |  |
|  | The sheaf rustles |  |  |  |
|  | The snake shows in the band above, the middle or below |  |  |  |
|  | [↑] pressed: he leans to the band above |  |  |  |
|  | [↓] pressed: he leans to the band below |  |  |  |
|  | He leans to a band |  |  |  |
|  | The spear is thrust at the band he leans to: the snake is struck |  |  |  |
|  | The spear stops short: "Your spear stops just before the snake" |  |  |  |
|  | The spear slips past: "Your spear slips past the snake" |  |  |  |
|  | The snake bites before the thrust: "It bit before you struck" |  |  |  |
|  | The snake in the sheaf is struck enough times: the fight is won |  |  |  |

### The Dangers' ending

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Every danger is overcome |  |  |  |
|  | The breath sign grows out of his hands (or comes in from the right if he carries none) |  |  |  |
|  | The sign shrinks off to the right where six more join it |  |  |  |
|  | The column of signs sweeps right to left |  |  |  |
|  | The papyrus covers the scene |  |  |  |
|  | The next level opens under it |  |  |  |
|  | The column sweeps across once more, taking the papyrus with it |  |  |  |

## Survival

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `survival.catch` | In Survival 53, a caught part lands on the cup. | [catch.wav](../godot/assets/audio/sfx/catch.wav) | A small high clack. | 0.12 s |
| `survival.plop` | A flesh sign is lost (the knife in 50; the falling parts in 52 and 53). Plays together with `survival.sign_lost`. | [plop.wav](../godot/assets/audio/sfx/plop.wav) | A wet "plop": a quick falling tone with a puff of muffled noise. | 0.18 s |
| `survival.sign_lost` | The same moment as the plop. | [sign_lost.wav](../godot/assets/audio/sfx/sign_lost.wav) | A low, mournful bell note that rings out. | 1.4 s |
| `survival.water` | Survival 57 begins: the water starts to rise. Plays together with `minigame.begin`. | [water.wav](../godot/assets/audio/sfx/water.wav) | Running water, as above. | 1.6 s |
| `survival.sizzle` | Survival 59: the wrong water line is chosen. | [sizzle.wav](../godot/assets/audio/sfx/sizzle.wav) | Water on a hot plate: a bright hiss that bursts, crackles with pops and dies away. | 1.2 s |
| `survival.sail_fly` | Survival 7 sails: a sail is thrown into the air. | [wind.wav](../godot/assets/audio/sfx/wind.wav) | A rising gust of wind. | 1.0 s |
| `survival.sail_return` | A sail returns to its hand. | [sail_return.wav](../godot/assets/audio/sfx/sail_return.wav) | A soft cloth swoosh with a low tone sliding up and a faint second note after it. | 0.7 s |
| `survival.ending_pour` | The ending: the water leaves the pots. | [ending_pour.wav](../godot/assets/audio/sfx/ending_pour.wav) | A thin hiss, then a steady running pour that pulses about 2.4 times a second, giving way to the wave. | 7.0 s |
| `survival.ending_wave` | The ending: the wave begins to rise, and it can be cut off when the scene ends. | [ending_wave.wav](../godot/assets/audio/sfx/ending_wave.wav) | A low rumble and a roar of water growing with the rise, sloshing and bubbling, a tail as the screen fills. | 4.8 s |

Also plays `minigame.begin` (45, 50, 52, 53, 57) and `fail` (50, 52, 53 lost).

### Walking, the sceptres and the gate (43 to 46)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A was-sceptre is clicked: he walks to it |  |  |  |
|  | A sceptre is taken (the first) |  |  |  |
|  | A sceptre is taken (the second) |  |  |  |
|  | A sceptre rides on his back |  |  |  |
|  | The black door is shown |  |  |  |
|  | The black door comes in gradually |  |  |  |
|  | He walks up to the barred line before the gate |  |  |  |
|  | He tries to pass the barred line before he has the sceptres: the line stops him |  |  |  |
|  | The gate is clicked |  |  |  |
|  | He walks in through the gate |  |  |  |
|  | The dark comes over the scene |  |  |  |
|  | The dark clears |  |  |  |
|  | He comes out as the mummy |  |  |  |
|  | The black door is shown open on the far side |  |  |  |
|  | There is no way back: he cannot walk back through the gate |  |  |  |
|  | He walks on the far side |  |  |  |

### The mummy (45, survival.45)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He becomes the mummy standing in Anubis's hands |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | Before [enter] the mummy sways as it will at the start |  |  |  |
|  | [enter] pressed: the swaying begins |  |  |  |
|  | The swing grows wider and wider (continuous) |  |  |  |
|  | A gap opens between Anubis's forward arm and its wig as the swing gets wide |  |  |  |
|  | The steadiness bar fills (hatching rising from its foot, a line along its top) |  |  |  |
|  | The bar's frame turns red when the mummy is nearly down |  |  |  |
|  | [space] tapped: the tm sign flashes red |  |  |  |
|  | [space] tapped: a little comes off the swing |  |  |  |
|  | [space] held down: nothing more than one tap |  |  |  |
|  | A click: nothing |  |  |  |
|  | A tap is too slow: the swing grows past the fall point |  |  |  |
|  | The mummy falls forward, away from Anubis |  |  |  |
|  | It hits the frame line |  |  |  |
|  | Its head comes off |  |  |  |
|  | The head bounces on the ground |  |  |  |
|  | The head rolls to rest |  |  |  |
|  | The mummy stands in Anubis's hands again |  |  |  |
|  | He is back before the black door as the worshipper |  |  |  |
|  | Going in again costs a sceptre: one of the sceptres on his back crumbles |  |  |  |
|  | No sceptre left: he crumbles and dies |  |  |  |
|  | The mummy is steady long enough: he comes out of the gate's dark as a mummy |  |  |  |
|  | "There is no way back" success line |  |  |  |
|  | [esc] pressed: he steps back to the gate and takes back his was-sceptre |  |  |  |

### Dying and the dwelling (47)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He dies: his head falls |  |  |  |
|  | The body reddens and crumbles |  |  |  |
|  | He is back at the start of the level |  |  |  |
|  | The seat sign flashes red while the dwelling is unclaimed |  |  |  |
|  | The seat sign is hovered |  |  |  |
|  | The seat sign is clicked: he claims the dwelling |  |  |  |
|  | His remaining sceptres move to the pylon |  |  |  |
|  | Each spent sceptre leaves a faint imprint on the pylon |  |  |  |
|  | "Please claim your rightful seat" line |  |  |  |
|  | He dies with the dwelling claimed: he comes back at 47 |  |  |  |
|  | He returns as the 46 man |  |  |  |
|  | His was-sceptres stand once more on the pylon |  |  |  |
|  | The sails he carried lie on the pylon to take back |  |  |  |

### The execution blocks (50, survival.50)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The block is clicked: he walks to it |  |  |  |
|  | The vignette opens out across the screen |  |  |  |
|  | He stands before the middle block |  |  |  |
|  | The five blocks stand in a row |  |  |  |
|  | The knife lies on the mound |  |  |  |
|  | The knife is put away |  |  |  |
|  | The flesh signs appear over him |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | [enter] pressed: the practice wave begins |  |  |  |
|  | A light red shadow gathers at the base of each block but one |  |  |  |
|  | The shadows grow (SHADOW seconds) |  |  |  |
|  | The knives drop on the doomed blocks, past his feet |  |  |  |
|  | The knives fade out below the ground |  |  |  |
|  | A knife lands on a block he is not on |  |  |  |
|  | A knife lands on his block |  |  |  |
|  | A knife on his block in the practice wave: he reddens but loses no flesh sign |  |  |  |
|  | A knife on his block in a counted wave: a flesh sign is lost |  |  |  |
|  | [←] pressed: he steps one block to the left |  |  |  |
|  | [→] pressed: he steps one block to the right |  |  |  |
|  | [←] pressed with no block to the left (the end of the row) |  |  |  |
|  | [→] pressed with no block to the right |  |  |  |
|  | [shift] pressed: he crouches (frame by frame going down) |  |  |  |
|  | [shift] held: he stays crouched |  |  |  |
|  | [shift] let go: he rises (frame by frame) |  |  |  |
|  | [←] or [→] pressed while crouched: he cannot step |  |  |  |
|  | The practice wave ends and the ten counted waves begin |  |  |  |
|  | A wave is passed with no hit |  |  |  |
|  | The wave counter advances |  |  |  |
|  | After the falling knives, a side knife is coming: the caption sign flashes red |  |  |  |
|  | The side knife crosses the whole screen at head height from the left |  |  |  |
|  | The side knife crosses from the right |  |  |  |
|  | The side knife passes over his head because he is crouched |  |  |  |
|  | The side knife hits him because he is standing |  |  |  |
|  | The next round waits until the side knife has left the screen |  |  |  |
|  | The last flesh sign is lost: the knife cuts his head off where he stands |  |  |  |
|  | A was-sceptre is lost (it crumbles on his back) |  |  |  |
|  | He is whole again and stands at his block |  |  |  |
|  | No sceptre left: he dies |  |  |  |
|  | All ten waves are survived: the success glow |  |  |  |
|  | "The knives miss him. The gods fasten the bones of his neck" line |  |  |  |
|  | The Hint button climbs the side knife's ladder |  |  |  |
|  | [esc] pressed: he leaves |  |  |  |

### Walking upside down (51, survival.51)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The flip starts (he is pressed) |  |  |  |
|  | The instructions appear |  |  |  |
|  | He is pressed |  |  |  |
|  | The pointer moves up: he tips toward upright (continuous) |  |  |  |
|  | The pointer moves down: he tips toward upside down |  |  |  |
|  | The pointer is let go: he settles upright (0.2 s) |  |  |  |
|  | The pointer is let go: he settles upside down |  |  |  |
|  | He is upside down: his picture is turned over |  |  |  |
|  | He walks upside down |  |  |  |
|  | His carried sails are turned over with him but drawn upright |  |  |  |
|  | His head, at the ground end, is what meets the ground |  |  |  |
|  | He walks over filth upside down: he eats filth |  |  |  |
|  | The head pops off along the ground |  |  |  |
|  | The body drops a little further |  |  |  |
|  | A was-sceptre is lost |  |  |  |
|  | He is right side up again, his feet on the ground |  |  |  |
|  | "He is right side up again" success line |  |  |  |

### The offering tables (52 and 53, survival.52, survival.53)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The seated man's altar is clicked: he takes his seat |  |  |  |
|  | The vignette opens out |  |  |  |
|  | The flesh signs appear over the altar |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | [enter] pressed: things begin to fall |  |  |  |
|  | Something falls (excrement in 52) |  |  |  |
|  | Something falls (loaf in 53) |  |  |  |
|  | [←] pressed: his hand moves left along its level line |  |  |  |
|  | [→] pressed: his hand moves right |  |  |  |
|  | The arm bends and stretches at the elbow as the hand moves |  |  |  |
|  | The arm is straight: he leans in and his torso stretches a little |  |  |  |
|  | The hand reaches the end of its line |  |  |  |
|  | [←] or [→] let go: the hand stops |  |  |  |
|  | Excrement is kept off the loaves (52) |  |  |  |
|  | Excrement lands on the loaves (52) |  |  |  |
|  | Excrement lands in the cup (53) |  |  |  |
|  | A loaf is caught in the cup (53) |  |  |  |
|  | The caught loaf rests on the cup and moves with it a moment |  |  |  |
|  | The loaf flies to its drawn place on the table |  |  |  |
|  | The loaf lands on the table |  |  |  |
|  | A flesh sign is lost |  |  |  |
|  | The last flesh sign is lost: the offerings are fouled |  |  |  |
|  | A was-sceptre is lost |  |  |  |
|  | "The offerings are fouled" line |  |  |  |
|  | All the loaves are on the table: the altar is heaped with bread |  |  |  |
|  | The success glow |  |  |  |
|  | [esc] pressed: he leaves |  |  |  |

### The first sycamore (57, survival.57)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The sycamore game is started (the tree or the man is clicked) |  |  |  |
|  | The man fades into the bending man |  |  |  |
|  | The tray comes out of the tree from where its hand is drawn, tip first |  |  |  |
|  | The goddess's hand reaches out of the tree |  |  |  |
|  | The water begins to fall |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | [enter] pressed: the water runs |  |  |  |
|  | The key that began it lifts nothing until it is let go |  |  |  |
|  | [space] held: the man's hands rise toward the water (the body bends) |  |  |  |
|  | [space] let go: his hands sink |  |  |  |
|  | The hands are in the stream: "The water runs into his cupped hands" |  |  |  |
|  | The hands are too low: the water runs off his fingers and splashes over him |  |  |  |
|  | The hands are too high: the water falls past them to the ground |  |  |  |
|  | Drops fall from the stream |  |  |  |
|  | Drops splash where they meet his body or the ground |  |  |  |
|  | His hands fill with water (progress) |  |  |  |
|  | His hands are full: the success line and the glow |  |  |  |
|  | The man fades away and he stands where he was |  |  |  |
|  | [esc] pressed: the man fades away, the game is not kept |  |  |  |

### The second sycamore (59, survival.59)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The six water lines pulse red together while 59 is unsolved and he walks |  |  |  |
|  | The tree is clicked: its order plays (all six, each in turn, all six) |  |  |  |
|  | A water line is hovered |  |  |  |
|  | A water line is clicked: the camera moves in on the 59 caption |  |  |  |
|  | The six lines flash once together |  |  |  |
|  | The lines wait for his clicks |  |  |  |
|  | A water line is clicked: it flashes |  |  |  |
|  | The right line in the right place: the next is waited for |  |  |  |
|  | Each correct line (first to sixth) |  |  |  |
|  | The wrong line: "Hmm..." line |  |  |  |
|  | The wrong line: the camera moves back out |  |  |  |
|  | [esc] pressed: the camera moves back out |  |  |  |
|  | All six in order: the pattern line is said |  |  |  |
|  | The rhythm of water plays in order |  |  |  |
|  | The camera moves back out and he walks again |  |  |  |
|  | He stands beside the chair |  |  |  |
|  | The water's reward, a sail, flies to him from the seated man's hands |  |  |  |

### The seven breaths (sails)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A sail sign hidden in the text is hovered: it glows |  |  |  |
|  | A sail sign is clicked: he walks to it |  |  |  |
|  | He arrives at the sign: a sail appears there |  |  |  |
|  | The sail flies to him |  |  |  |
|  | "You acquire a sail of breath" line |  |  |  |
|  | The sail is held up in front of him, stacked |  |  |  |
|  | Each further sail is stacked higher |  |  |  |
|  | The sign is cut out of the text and a faint imprint is left |  |  |  |
|  | A raised hand without a sail is hovered |  |  |  |
|  | A sail is pressed on him and dragged |  |  |  |
|  | The sail follows the pointer |  |  |  |
|  | The sail is carried over a raised hand |  |  |  |
|  | The sail is let go on an empty raised hand: it fills it as drawn |  |  |  |
|  | "You give air to this man" line |  |  |  |
|  | A sail is let go elsewhere: it goes back to him |  |  |  |
|  | All seven raised hands hold their sails: the success line and the glow |  |  |  |
|  | The Hint button points to a hidden sail |  |  |  |
|  | He dies carrying sails with the dwelling claimed: they lie on the pylon |  |  |  |
|  | The sails on the pylon are taken back |  |  |  |

### The ending (63)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Every game is won and all seven hands hold their sails: the ending begins |  |  |  |
|  | It takes no input |  |  |  |
|  | He walks to the libation man's place |  |  |  |
|  | The camera follows him |  |  |  |
|  | He becomes the libation man (the drawn figure appears, his hands raised) |  |  |  |
|  | His two nw-pots appear in the air |  |  |  |
|  | The water pours from both pots |  |  |  |
|  | The fire sign flickers on its stand |  |  |  |
|  | A wave of the Field's water rises from the bottom of the screen |  |  |  |
|  | The wave fills the screen |  |  |  |
|  | Survival is finished |  |  |  |

## Field and Doors

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `field.splash` | The avatar moves to another lane of the river. | [splash.wav](../godot/assets/audio/sfx/splash.wav) | A splash: swelling noise with watery bubbles. | 0.9 s |
| `doors.creak` | A door swings open. | [creak.wav](../godot/assets/audio/sfx/creak.wav) | A slow wooden creak. | 1.2 s |
| `doors.shimmer` | After the door opens, the light comes through. | [shimmer.wav](../godot/assets/audio/sfx/shimmer.wav) | The glittering sparkle again. | 1.84 s |

## Not played

- [walk_grass.mp3](../godot/assets/audio/sfx/walk_grass.mp3) (Pixabay, the source clip of the two footsteps) is kept as the source and never played. Its licence is in `godot/assets/audio/LICENSES.md`.
