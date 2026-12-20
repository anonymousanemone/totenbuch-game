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
| `journal.entry` | A new figure is written into the Journal (its button flashes green). An updated entry plays `journal.update`. | [write_new.wav](../godot/assets/audio/sfx/write_new.wav) | The pen's scratches, then a small clear bell, so it stands out from an update. | 1.12 s |
| `object.pickup` | A movable object is picked up or starts being dragged. | [pickup.wav](../godot/assets/audio/sfx/pickup.wav) | A short airy "fup": a puff of noise over a quick rising tone. | 0.18 s |
| `object.drop` | A held object is put down or released. | [drop.wav](../godot/assets/audio/sfx/drop.wav) | A light low knock, like setting something on a table. | 0.22 s |

### Walking and the avatar

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `wall.bump` | He hits a wall or barrier: a gate or barred line that is not open yet, a vignette left too soon, the end of a vignette, a row of blocks, or the wall behind him, or [←] pressed at the left limit of the scroll. One sound for every wall hit, whether a key or a click walks him into it | [bump.wav](../godot/assets/audio/sfx/bump.wav) | A dull, muffled body bump, softer than the loss thud. | 0.18 s |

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
| `object.refused` | A held piece is let go somewhere it is not accepted: it slides back to where it was taken from: the shared refused-drop sound (every level's refused drop) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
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
| `ui.disabled` | A deactivated button is clicked and nothing happens (the greyed Hint button, the Journal button during an intro, an outro or a forced step). One shared sound for every deactivated button | [disabled.wav](../godot/assets/audio/sfx/disabled.wav) | A dead, muted double tap, lower than the click and with no ring. | 0.12 s |

### The Journal

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `journal.entry` | A new figure is written into the Journal (the button flashes green): a slightly more noticeable sound than an updated entry; every level's Journal write shares it | [write_new.wav](../godot/assets/audio/sfx/write_new.wav) | The pen's scratches, then a small clear bell, so it stands out from an update. | 1.12 s |
| `journal.update` | An existing entry is updated (name, text or picture changed): the current writing-in-the-Journal sound | [write.wav](../godot/assets/audio/sfx/write.wav) | A reed pen on papyrus: three quick dry scratches and a small flick. | 0.57 s |
|  | The Journal button's count rises by one |  |  |  |
|  | The Journal button is pressed: the page opens over the scene (the usual click plays with it, no further sound) |  |  |  |
|  | The Journal button is pressed again: the page closes (the usual click plays with it, no further sound) |  |  |  |
|  | The close sign in the title bar is pressed (the usual click plays with it, no further sound) |  |  |  |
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
| `minigame.open` | A minigame is entered: the camera moves, once, to its framing and the frame lines slide out (one shared open sound, every minigame) | [view_open.wav](../godot/assets/audio/sfx/view_open.wav) | An airy swell rising in brightness as the frame slides out, with a soft low pluck under it. | 0.6 s |
|  | The vignette's frame lines slide out toward the edges of the screen |  |  |  |
|  | The vignette's frame lines slide out and lengthen to the lowered ground |  |  |  |
|  | The text and everything outside the vignette are pushed out of the way or fade |  |  |  |
|  | The instructions appear and the game waits for [enter] |  |  |  |
|  | [enter] is pressed to begin (the game starts) |  |  |  |
|  | [esc] is pressed: the game is left |  |  |  |
|  | [←] or [→] is pressed in a drag-and-drop game: the game is left |  |  |  |
| `minigame.close` | The game is left and the view closes back to walking (one shared close sound, the mirror of the open sound) | [view_close.wav](../godot/assets/audio/sfx/view_close.wav) | The mirror of the open, dimming as the frame slides back. | 0.6 s |
|  | The game is lost: the view closes and he stands in the scroll again |  |  |  |
|  | A new attempt starts after a loss (waits for [enter] again) |  |  |  |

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
|  | He walks in front of the row's frame lines |  |  |  |

### Tutorial: the dark and the spotlight

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The tutorial's dark comes over the scene above the strip |  |  |  |
|  | The avatar is lit (the outline left lit) |  |  |  |
|  | An ellipse is lit round the mummiform to be read |  |  |  |
|  | The ellipse is clicked |  |  |  |
|  | The scene is locked after the first read (nothing can be clicked) |  |  |  |
|  | The dark comes back whole with the journal line |  |  |  |
|  | The scene is locked until the clues line has come and gone |  |  |  |
|  | The clues line appears with the whole screen dark |  |  |  |
|  | The Hint step: the Hint button flashes red and is the only thing that can be pressed |  |  |  |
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
|  | Anubis is clicked and read |  |  |  |
|  | The second of the three figures is read: the clues line follows |  |  |  |
|  | The third is read: the hint is offered after a wait |  |  |  |
|  | A mummiform is pressed and held |  |  |  |
|  | A mummiform is dropped on the other one: they swap places |  |  |  |
|  | The two mummiforms glide to their swapped places |  |  |  |
| `object.refused` | A mummiform is dropped elsewhere: it slides back (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |

### 151c: the mummy and the four signs (prologue.mummy, prologue.signs)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A sign is clicked: he reads it |  |  |  |
|  | A sign is picked up by hand (press and drag) |  |  |  |
|  | The Scribe names the sign picked up ("the sign of Nephthys") |  |  |  |
|  | The faint imprint of the sign shows where it goes (a crown on her head, a seal under her hands) |  |  |  |
|  | A sign is dropped on its own imprint: it is put back and locked |  |  |  |
| `object.refused` | A sign is dropped on the wrong imprint or elsewhere: it slides back (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | The crown pulses red the whole time he is in 151c until it is clicked or picked up |  |  |  |
|  | A hidden sign's imprint remains faint in the caption after the sign is taken |  |  |  |

### 151de: the balance (prologue.balance)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | Both mummiforms rock on their feet while he walks about (the idle rock) |  |  |  |
|  | The right mummiform rocks half a rock behind the left |  |  |  |
|  | The screen sweeps out to the left (the slat and the figures left of 151de's line slide) |  |  |  |
|  | The view moves closer (the ground sits lower) |  |  |  |
|  | He faces Anubis |  |  |  |
|  | The bar appears (the outline, the red coloured part, the sweeping ink line) |  |  |  |
|  | [enter] is pressed: the line starts to sweep |  |  |  |
|  | The line sweeps along the bar (continuous) |  |  |  |
|  | The line reaches the end of the bar and turns back |  |  |  |
| `beat` | [space] pressed in the balance, every press whether good or bad: a frame-drum knock made for this balance only (the Procession haul is unchanged, no beat) | [beat.wav](../godot/assets/audio/sfx/beat.wav) | A soft frame-drum knock. | 0.2 s |
|  | The good press lowers that mummiform's rocking (it steadies) |  |  |  |
|  | The turn passes to the other mummiform |  |  |  |
|  | The coloured part jumps to a new place for the next round |  |  |  |
|  | The coloured part gets smaller (large, medium, small) |  |  |  |
| `prologue.balance.creak` | The mummiform whose turn it is rocks harder while nothing is pressed (a faint creak) | [creak_faint.wav](../godot/assets/audio/sfx/creak_faint.wav) | A short, faint wooden creak. | 0.5 s |
|  | The one waiting rocks at a share of that |  |  |  |
|  | Five seconds pass without a press: the mummiform whose turn it is loses its balance |  |  |  |
| `prologue.balance.tip` | A mummiform tips over about its corner | [tip.wav](../godot/assets/audio/sfx/tip.wav) | A creak as it leans, turning into a falling swish. | 0.55 s |
| `prologue.balance.hit` | It hits something on the way down (the shrine, the other mummiform, him, the frame) | [knock.wav](../godot/assets/audio/sfx/knock.wav) | A short wooden clack: a low tone with a tick of noise. | 0.12 s |
| `prologue.balance.settle` | It lies on the ground still a beat before standing up | [settle.wav](../godot/assets/audio/sfx/settle.wav) | A small rattle that dies away and a puff of dust. | 0.45 s |
|  | The fallen mummiform stands up again and rocks as before |  |  |  |
|  | A mummiform is clicked again to try again |  |  |  |
|  | All six presses are good: both mummiforms stand upright and steady |  |  |  |
|  | The rocking stops |  |  |  |

### 154: the beards (prologue.beards)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The second beard is clicked and taken |  |  |  |
|  | He carries both beards on his body (each at its own pose) |  |  |  |
|  | A beard is dropped on its own mummy's head: it fastens on |  |  |  |
| `object.refused` | A beard is dropped on the wrong head or elsewhere: it goes back into his hand (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | A mummy without its beard stands still and reads "something looks off" |  |  |  |
|  | A bearded mummy stops wobbling (if it did) |  |  |  |

### 152: the jar and the bowl (prologue.jar)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The bowl is clicked and taken |  |  |  |
|  | A woman without her jar is clicked: the tutorial's jar step starts |  |  |  |
|  | The jar is dropped in her hands: it is put back |  |  |  |
| `object.refused` | The jar is dropped elsewhere: it goes back into his hand (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | The bowl is dropped in her other hand |  |  |  |
|  | The water starts to run from the jar to the seated man's hand |  |  |  |
|  | The stream runs (continuous) |  |  |  |
|  | Drops fall from the stream |  |  |  |

### 154: turning the mummy (prologue.flip)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The mummy starts mirrored (it faces the wrong way) |  |  |  |
|  | The mummy is pressed and held |  |  |  |
|  | The mummy is dragged sideways: it turns about its middle (continuous, as far as the drag goes) |  |  |  |
|  | The mummy is let go before halfway: it turns back |  |  |  |
|  | The mummy is let go past halfway: it stays turned, as drawn |  |  |  |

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
|  | A figure is clicked a second time: the same description again |  |  |  |
|  | A figure of the hauling (the ox, the driver, the hauler, the censer priest, the sledge) is clicked |  |  |  |
|  | The sprint reminder: the screen goes dark with only him lit until he sprints |  |  |  |
|  | The stela by the tomb shows a pattern: an imprint comes up in ink once the other rites are done |  |  |  |
|  | Viewing: every rite is done and the scroll is as Lepsius drew it |  |  |  |

### The haul (procession.haul)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The ox, the driver or the sledge is clicked: he takes up the rope |  |  |  |
|  | The vignette opens out over the start of plate I |  |  |  |
|  | The train stands back from where it is drawn |  |  |  |
|  | The empty rope shudders now and then before it is taken up |  |  |  |
| `procession.haul.count`, `procession.haul.call` | The driver hollers the count-in "Ready... and... Heave!", then calls on every beat | [driver_count.wav](../godot/assets/audio/sfx/driver_count.wav), [driver_call.wav](../godot/assets/audio/sfx/driver_call.wav) | Chipmunk babble, no words, in a lowish squeak (about 420 Hz, the gruffest voice): three short bursts for the count-in, the third the longest and falling (the 'Heave'), then one quick squeak on each beat. It starts and stops. | about 1 s, then 0.1 s a beat |
|  | The whip flicks on the count-in |  |  |  |
|  | The whip is drawn back and falls on every beat |  |  |  |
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
|  | A beat is let pass: the bier stops |  |  |  |
|  | The next good pull after a miss: "That's it. Keep the beat" |  |  |  |
|  | [esc] pressed: he lets go of the rope |  |  |  |
|  | The train stands where it stalled |  |  |  |
|  | The vignette closes |  |  |  |
|  | The hauler stays on the rope in the drawing and the walking avatar returns |  |  |  |

### The standards (procession.standards)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The camera holds on the eight bearers |  |  |  |
|  | A bearer speaks |  |  |  |
| `procession.standards.lector` | The plumed lector is clicked: he says the standards go in this order (once, then the signs follow) | [lector_standards.wav](../godot/assets/audio/sfx/lector_standards.wav) | Chipmunk babble in a slightly lower, slower squeak (about 480 Hz): one short phrase, then it stops so the sign tones carry the recital. | about 0.9 s |
| `procession.standards.sign.1` to `.8` (one per sign, in recital order) | A sign appears over the lector's sheet and fades in, is held, and fades as the next comes (jackal first): one soft tone per sign, no babble while he gives them | [sign_1.wav](../godot/assets/audio/sfx/sign_1.wav), [sign_2.wav](../godot/assets/audio/sfx/sign_2.wav), [sign_3.wav](../godot/assets/audio/sfx/sign_3.wav), [sign_4.wav](../godot/assets/audio/sfx/sign_4.wav), [sign_5.wav](../godot/assets/audio/sfx/sign_5.wav), [sign_6.wav](../godot/assets/audio/sfx/sign_6.wav), [sign_7.wav](../godot/assets/audio/sfx/sign_7.wav), [sign_8.wav](../godot/assets/audio/sfx/sign_8.wav) | One soft, clear tone per sign, each at its own pitch, so the order can be heard as a short tune. | about 0.4 s a sign |
|  | The recital line: "You record the order in your journal" |  |  |  |
|  | A standard is pressed: it is taken up |  |  |  |
|  | A standard is let go over its own pole: it is set there |  |  |  |
|  | A standard is let go over another pole: it swaps with the one there |  |  |  |
|  | The swapped standard goes to the first pole |  |  |  |
| `object.refused` | A standard is let go anywhere else: it goes back to where it was (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | An empty pole is pressed: "take a standard from another bearer first" |  |  |  |
|  | A pole with a wrong standard is clicked and read |  |  |  |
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
|  | A piece is let go in its place with everything it rests on there: it snaps upright |  |  |  |
|  | A piece is let go in its place before what it rests on: it topples and falls to the floor |  |  |  |
|  | A piece is let go above the shelf: it stays on the shelf |  |  |  |
|  | A piece is let go on the floor: it drops and lands |  |  |  |
|  | A piece lands on another piece |  |  |  |
|  | A piece rolls or slides on the floor |  |  |  |
|  | Two pieces knock together |  |  |  |
|  | A piece is let go on the goose-bearer: it goes back to him |  |  |  |
|  | The palm frond starts lying on the upper shelf and is picked up last |  |  |  |
| `procession.offerings.lector` | The lector speaks: he shows the next piece to place | [lector_offerings.wav](../godot/assets/audio/sfx/lector_offerings.wav) | Chipmunk babble in a calm, mid squeak (about 520 Hz): a short phrase of three or four squeaks, the last one lifting as he points at the piece. | about 0.6 s |
|  | A placed piece is clicked: it reads its description |  |  |  |
|  | A placed piece cannot be pulled out again |  |  |  |
|  | The offerings line: "The offering table is whole again" |  |  |  |
|  | [esc] pressed: he steps away, what he holds goes back, nothing is lost |  |  |  |
|  | Walking off leaves the table |  |  |  |

### The goose-bearer (procession.goose)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The drops fall |  |  |  |
| `procession.goose.cry` | He cries now and then, his tears flying from his eye (a slight squash): "I lost my goose, what do I do?" | [goose_cry.wav](../godot/assets/audio/sfx/goose_cry.wav) | Chipmunk babble in the highest, shakiest voice (about 700 Hz, a wobble on every squeak): a slow run of squeaks that climbs as if asking, breaks, and ends in a falling whimper with a little sniffle. | about 1.2 s |
|  | The bearer is clicked: he hands over the loaf |  |  |  |
|  | His arms are empty: "he stares forlornly at his empty hands" |  |  |  |
|  | The loaf is taken |  |  |  |
|  | The goose is carried to him |  |  |  |
|  | The goose is let go in his arms: it goes in |  |  |  |
|  | He takes his goose |  |  |  |
|  | The loaf falls from his arms (when swapped for the goose) |  |  |  |
|  | He squashes and stretches for joy |  |  |  |
| `object.refused` | Something else is let go in his arms: "This doesn't belong in his arms" (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |

### Pouring the water (procession.water)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The jar or the priest is clicked: he steps up behind the priest |  |  |  |
|  | The camera holds on the scene |  |  |  |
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
|  | The jar is in the window: the water runs along the line |  |  |  |
|  | The line draws itself in (continuous) |  |  |  |
|  | The drawn part dries back a little when not pouring along the line |  |  |  |
|  | The jar droops too far: the water gushes out |  |  |  |
|  | The gush falls on the woman's raised hands and splashes |  |  |  |
|  | The whole line is drawn: the jar settles where it is drawn |  |  |  |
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
|  | The plumes are pressed |  |  |  |
|  | The plumes follow the pointer |  |  |  |
|  | The plumes are let go on the bull at the block's head: they settle there |  |  |  |
| `object.refused` | The plumes are let go anywhere else: they go back (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | The plumed ox lowers his head to the calf (both are right) |  |  |  |
|  | Walking off or [esc]: he leaves the bulls |  |  |  |

### The Opening of the Mouth (procession.opening_mouth)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The adze is dragged onto the mummy |  |  |  |
|  | A click while carving: the adze comes down a little about the pointer |  |  |  |
|  | A strike misses both features: nothing is cut |  |  |  |
|  | A stroke is finished (the mouth, then the eye) |  |  |  |
|  | The words rise above the mummy and wait |  |  |  |
|  | The words are clicked: "You take up the words" |  |  |  |
|  | The words follow the pointer |  |  |  |
|  | The words are carried over the imprint over Ra |  |  |  |
|  | The words are let go at the imprint: they are set there |  |  |  |
| `object.refused` | The words are let go elsewhere: they go back above the mummy (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | [esc] pressed: he steps away, the adze goes back on the stand |  |  |  |

### The offering stand before Ra (procession.offering_stand)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The stela is clicked: it shows the pattern (blank until the other rites are done) |  |  |  |
|  | The stela's imprint comes up in ink |  |  |  |
|  | A hidden piece (the stand, the sun disc, the lotus) is clicked: it is found |  |  |  |
|  | The piece goes onto his body in its posed place |  |  |  |
|  | It is mirrored as he turns |  |  |  |
|  | The sun disc rides with the sledge |  |  |  |
|  | Ra points out the stand's foundation as the piece passes over him |  |  |  |
|  | The piece is let go on its place: it goes on |  |  |  |
| `object.refused` | The piece is let go on its place before what it rests on: "nothing to rest on yet" (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
| `object.refused` | The piece is let go elsewhere: it goes back onto him (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | The stand is up, then the sun disc, then the lotus |  |  |  |

### Kneeling and the ending

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He kneels |  |  |  |
|  | Light pours from Ra's disc and the new sun |  |  |  |

## Dangers

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `dangers.expand` | A fight opens and the vignette frame widens. | [expand.wav](../godot/assets/audio/sfx/expand.wav) | A rising, airy whoosh. | 0.7 s |
| `dangers.thrust` | The player thrusts the spear. | [thrust.wav](../godot/assets/audio/sfx/thrust.wav) | A quick sharp whoosh. | 0.22 s |
| `dangers.bitten` | The spear-bearer is bitten or hurt. | [bite_flesh.wav](../godot/assets/audio/sfx/bite_flesh.wav) | A recorded bite into flesh, a wet crunch (Pixabay). | 0.42 s |
| `dangers.struck.snake` | A snake is speared. | [struck_snake.wav](../godot/assets/audio/sfx/struck_snake.wav) | A short, sharp squeal falling in pitch over a burst of hiss. | 0.3 s |
| `dangers.struck.beetle` | A beetle is speared. | [struck_beetle.wav](../godot/assets/audio/sfx/struck_beetle.wav) | A dry crunch and a thin squeak. | 0.23 s |
| `dangers.struck.croc` | A crocodile is speared and turned back. | [growl.wav](../godot/assets/audio/sfx/growl.wav) | A low rasping grunt, buzzing and falling in pitch (the same file as `dangers.croc`). | 0.8 s |
| `dangers.struck.apep` | Apep's crest is pressed down. | [struck_apep.wav](../godot/assets/audio/sfx/struck_apep.wav) | A deep roar falling into a rumble. | 0.9 s |
| `dangers.hiss` | A snake fight starts (twin, creeping, lunging, the sheaf). | [hiss_short.wav](../godot/assets/audio/sfx/hiss_short.wav) | A short recorded snake hiss, the loudest start of a longer one (Pixabay). | 0.4 s |
| `dangers.scuttle` | The beetle fight starts. | [scuttle.wav](../godot/assets/audio/sfx/scuttle.wav) | Many tiny dry clicks, like claws on stone. | 0.6 s |
| `dangers.croc` | The crocodile fights start, and when a crocodile takes the word of heka. Pitch varied; at least 0.3 s apart. | [growl.wav](../godot/assets/audio/sfx/growl.wav) | A low rasping grunt, buzzing and falling in pitch. | 0.8 s |
| `dangers.donkey` | The donkey fight starts, and each time the donkey is hurt. One of four, at random. | [bray_1.wav](../godot/assets/audio/sfx/bray_1.wav), [bray_2.wav](../godot/assets/audio/sfx/bray_2.wav), [bray_3.wav](../godot/assets/audio/sfx/bray_3.wav), [bray_4.wav](../godot/assets/audio/sfx/bray_4.wav) | Recorded donkey brays (Pixabay): the first a two-pulse bray, the others single. | 0.5 to 0.65 s |
| `dangers.rumble` | The Apep fight starts. | [rumble.wav](../godot/assets/audio/sfx/rumble.wav) | A very low, swelling rumble. | 1.6 s |

A lost fight plays `fail`; each fight start also plays `minigame.begin`.

### Walking and taking up the spear

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The spear is clicked: he takes the spear-bearer's place |  |  |  |

### Every fight: health, signs and the ankh

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The flesh signs (health) appear in red over the bearer's head |  |  |  |
|  | The ankh appears above the bearer's head (life carried) |  |  |  |
|  | A damaging mistake flashes the ankh instead of costing flesh |  |  |  |
|  | The spear's red flash with heka ([shift] held on the thrust) |  |  |  |
|  | [shift] pressed in a fight (heka) |  |  |  |

### Spells 31 and 32: the crocodiles

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A red crocodile appears |  |  |  |
|  | The red crocodile is struck with the heka thrust: the crocodiles draw back |  |  |  |
|  | Signs begin to glow red above |  |  |  |
|  | It steals the word of power and goes |  |  |  |

### Spell 33: the lunging snake

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The snake springs |  |  |  |

### Spell 35: the snakes on the ground

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A snake slithers in from one side |  |  |  |
|  | A snake slips past him |  |  |  |

### Spell 36: the beetles

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A beetle slips past him |  |  |  |
|  | Too many beetles get by: the swarm of beetles fills the screen |  |  |  |

### Spell 37: the two Merety snakes

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A snake squashes down |  |  |  |
|  | A snake springs |  |  |  |

### Spell 38: the ankh and the sail

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The gate vignette is open |  |  |  |

### Spell 39: Apep (the wave fight)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | A wave runs along his body |  |  |  |
|  | He hops back from a big wave: Apep snaps at nothing |  |  |  |
|  | Apep is pinned at the neck: he lies still |  |  |  |

### Spell 40: the Eater of the Ass (donkey)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The snake's head comes up |  |  |  |
|  | The donkey is eaten by the snake: "the snake has eaten the donkey, and laughs" |  |  |  |

### Spell 41: the snake in the sheaf

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The sheaf rustles |  |  |  |
|  | The snake shows in the band above, the middle or below |  |  |  |

### The Dangers' ending

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The breath sign grows out of his hands (or comes in from the right if he carries none) |  |  |  |
|  | The column of signs sweeps right to left |  |  |  |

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
|  | A sceptre is taken (the first) |  |  |  |
|  | A sceptre is taken (the second) |  |  |  |
|  | A sceptre rides on his back |  |  |  |
|  | The black door is shown |  |  |  |
|  | The black door comes in gradually |  |  |  |
|  | The gate is clicked |  |  |  |
|  | He walks in through the gate |  |  |  |
|  | The dark comes over the scene |  |  |  |
|  | The dark clears |  |  |  |
|  | He comes out as the mummy |  |  |  |
|  | The black door is shown open on the far side |  |  |  |
|  | He walks on the far side |  |  |  |

### The mummy (45, survival.45)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He becomes the mummy standing in Anubis's hands |  |  |  |
|  | Before [enter] the mummy sways as it will at the start |  |  |  |
|  | [enter] pressed: the swaying begins |  |  |  |
|  | The swing grows wider and wider (continuous) |  |  |  |
|  | A gap opens between Anubis's forward arm and its wig as the swing gets wide |  |  |  |
|  | The steadiness bar fills (hatching rising from its foot, a line along its top) |  |  |  |
|  | The bar's frame turns red when the mummy is nearly down |  |  |  |
|  | [space] tapped: the tm sign flashes red |  |  |  |
|  | [space] tapped: a little comes off the swing |  |  |  |
|  | A tap is too slow: the swing grows past the fall point |  |  |  |
| `survival.head_drop` | The mummy falls forward and its head comes off: one thud (the head-drop sound, shared by every head that falls in Survival) | [head_drop.wav](../godot/assets/audio/sfx/head_drop.wav) | One heavy dull thud, with a small second bump as it settles. | 0.55 s |
|  | The mummy stands in Anubis's hands again |  |  |  |
|  | He is back before the black door as the worshipper |  |  |  |
|  | Going in again costs a sceptre: one of the sceptres on his back crumbles |  |  |  |
|  | No sceptre left: he crumbles and dies |  |  |  |
|  | The mummy is steady long enough: he comes out of the gate's dark as a mummy |  |  |  |
|  | [esc] pressed: he steps back to the gate and takes back his was-sceptre |  |  |  |

### Dying and the dwelling (47)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `survival.head_drop` | He dies: his head falls (the shared head-drop thud) | [head_drop.wav](../godot/assets/audio/sfx/head_drop.wav) | One heavy dull thud, with a small second bump as it settles. | 0.55 s |
|  | The body reddens and crumbles |  |  |  |
|  | He is back at the start of the level |  |  |  |
|  | The seat sign flashes red while the dwelling is unclaimed |  |  |  |
|  | The seat sign is clicked: he claims the dwelling |  |  |  |
|  | His remaining sceptres move to the pylon |  |  |  |
|  | Each spent sceptre leaves a faint imprint on the pylon |  |  |  |
|  | He dies with the dwelling claimed: he comes back at 47 |  |  |  |
|  | He returns as the 46 man |  |  |  |
|  | His was-sceptres stand once more on the pylon |  |  |  |
|  | The sails he carried lie on the pylon to take back |  |  |  |

### The execution blocks (50, survival.50)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The vignette opens out across the screen |  |  |  |
|  | He stands before the middle block |  |  |  |
|  | The five blocks stand in a row |  |  |  |
|  | [enter] pressed: the practice wave begins |  |  |  |
|  | A light red shadow gathers at the base of each block but one |  |  |  |
| `survival.50.buzz` | The shadows grow (SHADOW seconds): a very light buzz while the red gets more opaque | [buzz.wav](../godot/assets/audio/sfx/buzz.wav) | A very light buzz that swells with the red. | 1.5 s |
| `survival.50.knives` | The knives drop on the doomed blocks, past his feet: a whooshing sound | [knives.wav](../godot/assets/audio/sfx/knives.wav) | A whoosh falling in pitch, ending in a thin blade ring. | 0.45 s |
|  | A knife lands on a block he is not on |  |  |  |
|  | A knife lands on his block |  |  |  |
|  | A knife on his block in the practice wave: he reddens but loses no flesh sign |  |  |  |
|  | A knife on his block in a counted wave: a flesh sign is lost |  |  |  |
|  | [←] pressed: he steps one block to the left |  |  |  |
|  | [→] pressed: he steps one block to the right |  |  |  |
| `survival.50.crouch` (tentative) | [shift] pressed: he crouches (frame by frame going down) | [crouch.wav](../godot/assets/audio/sfx/crouch.wav) | A quick cloth rustle going down. | 0.25 s |
|  | [shift] held: he stays crouched |  |  |  |
|  | [shift] let go: he rises (frame by frame) |  |  |  |
|  | [←] or [→] pressed while crouched: he cannot step |  |  |  |
|  | The practice wave ends and the ten counted waves begin |  |  |  |
|  | A wave is passed with no hit |  |  |  |
|  | The wave counter advances |  |  |  |
| `survival.50.warn` (tentative) | After the falling knives, a side knife is coming: the caption sign flashes red | [warn.wav](../godot/assets/audio/sfx/warn.wav) | Two quick high metal tings. | 0.36 s |
| `survival.50.zip` (tentative) | The side knife crosses the whole screen at head height from the left (a zip) | [zip.wav](../godot/assets/audio/sfx/zip.wav) | A fast whistling zip that rises and falls past him. | 1.0 s |
| `survival.50.zip` (tentative) | The side knife crosses from the right (the same zip) | [zip.wav](../godot/assets/audio/sfx/zip.wav) | A fast whistling zip that rises and falls past him. | 1.0 s |
|  | The side knife passes over his head because he is crouched |  |  |  |
|  | The side knife hits him because he is standing |  |  |  |
|  | The next round waits until the side knife has left the screen |  |  |  |
| `survival.head_drop` | The last flesh sign is lost: the knife cuts his head off where he stands (the shared head-drop thud) | [head_drop.wav](../godot/assets/audio/sfx/head_drop.wav) | One heavy dull thud, with a small second bump as it settles. | 0.55 s |
|  | A was-sceptre is lost (it crumbles on his back) |  |  |  |
|  | He is whole again and stands at his block |  |  |  |
|  | No sceptre left: he dies |  |  |  |
|  | [esc] pressed: he leaves |  |  |  |

### Walking upside down (51, survival.51)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The flip starts (he is pressed) |  |  |  |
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
| `survival.head_drop` | He dies upside down (eating filth with no sceptre left): the head pops off along the ground (the shared head-drop thud). Eating filth with a sceptre left pops no head and plays no thud | [head_drop.wav](../godot/assets/audio/sfx/head_drop.wav) | One heavy dull thud, with a small second bump as it settles. | 0.55 s |
|  | The body drops a little further |  |  |  |
|  | A was-sceptre is lost |  |  |  |
|  | He is right side up again, his feet on the ground |  |  |  |

### The offering tables (52 and 53, survival.52, survival.53)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The seated man's altar is clicked: he takes his seat |  |  |  |
|  | The vignette opens out |  |  |  |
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
|  | All the loaves are on the table: the altar is heaped with bread |  |  |  |
|  | [esc] pressed: he leaves |  |  |  |

### The first sycamore (57, survival.57)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The sycamore game is started (the tree or the man is clicked) |  |  |  |
|  | The tray comes out of the tree from where its hand is drawn, tip first |  |  |  |
|  | The goddess's hand reaches out of the tree |  |  |  |
|  | The water begins to fall |  |  |  |
|  | [enter] pressed: the water runs |  |  |  |
|  | [space] held: the man's hands rise toward the water (the body bends) |  |  |  |
|  | [space] let go: his hands sink |  |  |  |
|  | The hands are in the stream: "The water runs into his cupped hands" |  |  |  |
|  | The hands are too low: the water runs off his fingers and splashes over him |  |  |  |
|  | The hands are too high: the water falls past them to the ground |  |  |  |
|  | Drops fall from the stream |  |  |  |
|  | Drops splash where they meet his body or the ground |  |  |  |
|  | His hands fill with water (progress) |  |  |  |

### The second sycamore (59, survival.59)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | The six water lines pulse red together while 59 is unsolved and he walks |  |  |  |
| `survival.59.note.1` to `.6` | The tree is clicked: its order plays (all six, each in turn, all six) | [water_note_1.wav](../godot/assets/audio/sfx/water_note_1.wav), [water_note_2.wav](../godot/assets/audio/sfx/water_note_2.wav), [water_note_3.wav](../godot/assets/audio/sfx/water_note_3.wav), [water_note_4.wav](../godot/assets/audio/sfx/water_note_4.wav), [water_note_5.wav](../godot/assets/audio/sfx/water_note_5.wav), [water_note_6.wav](../godot/assets/audio/sfx/water_note_6.wav) | A pitched water drop: a bubble 'bloop' that settles on its note. | 0.45 s |
|  | The six lines flash once together |  |  |  |
|  | The lines wait for his clicks |  |  |  |
| `survival.59.note.1` to `.6` | A water line is clicked: it flashes, and sounds its own pitch (six pitched water notes, one per line) | [water_note_1.wav](../godot/assets/audio/sfx/water_note_1.wav), [water_note_2.wav](../godot/assets/audio/sfx/water_note_2.wav), [water_note_3.wav](../godot/assets/audio/sfx/water_note_3.wav), [water_note_4.wav](../godot/assets/audio/sfx/water_note_4.wav), [water_note_5.wav](../godot/assets/audio/sfx/water_note_5.wav), [water_note_6.wav](../godot/assets/audio/sfx/water_note_6.wav) | A pitched water drop: a bubble 'bloop' that settles on its note. | 0.45 s |
|  | The right line in the right place: the next is waited for |  |  |  |
| `survival.59.note.1` to `.6` | Each correct line (first to sixth): its own pitch, rising | [water_note_1.wav](../godot/assets/audio/sfx/water_note_1.wav), [water_note_2.wav](../godot/assets/audio/sfx/water_note_2.wav), [water_note_3.wav](../godot/assets/audio/sfx/water_note_3.wav), [water_note_4.wav](../godot/assets/audio/sfx/water_note_4.wav), [water_note_5.wav](../godot/assets/audio/sfx/water_note_5.wav), [water_note_6.wav](../godot/assets/audio/sfx/water_note_6.wav) | A pitched water drop: a bubble 'bloop' that settles on its note. | 0.45 s |
|  | The rhythm of water plays in order (no sound: nothing on screen plays it) |  |  |  |
|  | He stands beside the chair |  |  |  |
|  | The water's reward, a sail, flies to him from the seated man's hands |  |  |  |

### The seven breaths (sails)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He arrives at the sign: a sail appears there |  |  |  |
|  | The sail flies to him |  |  |  |
|  | The sail is held up in front of him, stacked |  |  |  |
|  | Each further sail is stacked higher |  |  |  |
|  | The sign is cut out of the text and a faint imprint is left |  |  |  |
|  | The sail is let go on an empty raised hand: it fills it as drawn |  |  |  |
| `object.refused` | A sail is let go elsewhere: it goes back to him (shared refused-drop sound) | [refused.wav](../godot/assets/audio/sfx/refused.wav) | A short swish falling away, then a light tick as it lands. | 0.36 s |
|  | He dies carrying sails with the dwelling claimed: they lie on the pylon |  |  |  |
|  | The sails on the pylon are taken back |  |  |  |

### The ending (63)

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
|  | He becomes the libation man (the drawn figure appears, his hands raised) |  |  |  |
|  | His two nw-pots appear in the air |  |  |  |
|  | The fire sign flickers on its stand |  |  |  |

## Field and Doors

| Id | What sets it off | File | Sounds like | Length |
|---|---|---|---|---|
| `field.splash` | The avatar moves to another lane of the river. | [splash.wav](../godot/assets/audio/sfx/splash.wav) | A splash: swelling noise with watery bubbles. | 0.9 s |
| `doors.creak` | A door swings open. | [creak.wav](../godot/assets/audio/sfx/creak.wav) | A slow wooden creak. | 1.2 s |
| `doors.shimmer` | After the door opens, the light comes through. | [shimmer.wav](../godot/assets/audio/sfx/shimmer.wav) | The glittering sparkle again. | 1.84 s |

## Not played

- [walk_grass.mp3](../godot/assets/audio/sfx/walk_grass.mp3) (Pixabay, the source clip of the two footsteps) is kept as the source and never played. Its licence is in `godot/assets/audio/LICENSES.md`.
