---
name: make-sound
description: How to add, change or replace a sound in the Book of the Dead game - the BGM, footsteps, taps, success bells and level effects - through godot/assets/audio.json and the Audio autoload, and how to synthesise the first effects. Use whenever a sound or the BGM is added, changed, replaced or tuned.
---

# Making and changing sound

Nothing in the scripts names a sound file. Code asks `Audio` for an ID, and `godot/assets/audio.json` says what that ID plays.

## Where things are

```
godot/assets/audio.json      the registry: bgm tracks and every sound
godot/assets/audio/bgm/      loops (.ogg)
godot/assets/audio/sfx/      effects (.wav, mono)
godot/scripts/audio.gd       the `Audio` autoload
godot/scripts/sound.gd       `Sound.play`, the call every other script makes
godot/assets/audio/LICENSES.md   where every outside sound came from, and its license
.claude/skills/make-sound/make_sounds.py   synthesises the first effects
godot/tests/audio_regressions.gd           the checks
```

The BGM is the Seikilos in `art/` (`seikilos_procession_110bpm.ogg`, copied to `bgm/seikilos.ogg`). Source files are taken only from `art/` and from sounds made here; `references/` is not read.

## An entry in `audio.json`

```json
"walk.step": { "files": ["sfx/walk_grass_1.wav", "sfx/walk_grass_2.wav"], "volume_db": -12.0, "pitch_jitter": 0.1, "cooldown": 0.0 }
```

- `files`: one is picked at random, never the one just played.
- `volume_db`, `pitch_jitter` (plus or minus this fraction of the pitch), `cooldown` (least seconds between two plays; the click uses it so a button the trace also records taps once).
- A level can replace any sound by listing `<level>.<id>`, for example `field.walk.step`. The level is the scene's file name.
- The BGM: `bgm.tracks.default` plays everywhere; add a `<level>` key to give one level its own track. A change of track crossfades.
- An ID the JSON does not list is silent and prints one warning, so a call can be wired before its sound exists.

## Changing a sound

- Replace the file under the same name, or point `files` at another one. Add files to the array for variety.
- Tune loudness in `volume_db`, not by editing the file.
- New `.wav` or `.ogg` files need one import so Godot writes their `.import` files: `godot --headless --import` in `godot/`. Commit the `.import` files, as the menu PNGs do.
- Loops: the `.ogg` BGM loops from its end to its start, so end it where it can join. Listen to the join.

## The catalogue

`project-docs/sound-catalogue.md` lists every id with what sets it off, its file (a play button in the docs viewer: `python3 project-docs/serve.py --open`) and roughly what it sounds like. When an id or file is added, changed or removed in `audio.json`, update its row in the same change. Its "sounds like" lines come from the synthesis recipes, not from listening, so correct one when the author says it is wrong.

## Adding a sound to the game

1. Pick an ID: bare for a shared sound (`ui.click`), `<level>.<thing>` for one level's (`dangers.thrust`).
2. Add its entry to `audio.json`.
3. Call `Sound.play("<id>")` where it happens (`Sound` is `godot/scripts/sound.gd`; it finds the `Audio` autoload by name). Do not name `Audio` in a script, add a second player or load a stream in a level: a test can compile a script before the autoloads exist, and a bare `Audio` then breaks every script that depends on it. `Sound.duck(db)` holds the BGM down (the haul).
4. Run `godot/tests/audio_regressions.gd`: every file in the JSON must exist, and every literal ID passed to `play(` must be listed.

## Sounds that come from outside

A sound that was downloaded rather than made here is renamed for what it is (`walk_grass.mp3`), put in `sfx/` or `bgm/`, and recorded in `godot/assets/audio/LICENSES.md` with where it is from, the name it came with and its license. Do not use one without a license that allows it.

## What is wired

- `walk.step`: `avatar.gd`, once per bob while it walks, not when hidden or standing. Its two files are the footsteps cut from `walk_grass.mp3` (see `LICENSES.md`), so they alternate.
- `ui.click`: every `BaseButton` pressed (`audio.gd`), and every click recorded by `PlaytestTrace.click` (figures, captions, pieces, buttons). A click that only walks the avatar is silent.
- `success`: `hud.flash_success()`, which every level calls.
- BGM: follows the open scene; plays through a pause (`Audio` runs always). Settings has a BGM row (0 to 10, its own bus volume, saved in `scroll.cfg`) under Sound; the haul ducks it.
- Shared: `level.enter` and `level.complete` (`hud.gd`), `journal.open`, `journal.close`, `hint`, `journal.entry` (a new figure in the journal), `object.pickup` and `object.drop` (`moveable_object.gd`), `fail`.
- Procession: `procession.offering.snap` and `.topple`, `procession.mouth.chip` and `.open`, `procession.water`, `procession.calf.turn`, `procession.kneel`; standards put on the wrong pole play `fail`.
- Dangers animals, one noise each, played as every fight opens: snakes `dangers.hiss` (the lunging, creeping and twin snakes and the sheaf's snake), beetles `dangers.scuttle`, Apep `dangers.rumble`, crocodiles `dangers.croc` (also a growl when one takes the word of heka, and when one is speared and turned back, `dangers.struck.croc`; a crocodile's bite on the bearer plays only the flesh bite, as in every fight), the Eater of the Ass `dangers.donkey` (also a bray when the donkey is bitten or speared). A speared creature plays its `dangers.struck.*`. `growl.wav` is synthesised, so a placeholder; the bray is four recorded clips (`bray_1` to `bray_4`, picked at random), the hiss `hiss_short.wav` and the bearer's bite `bite_flesh.wav`, all cut from Pixabay recordings (see `LICENSES.md`).
- Dangers, Survival, Field, Doors, Prologue: `dangers.*`, `survival.*`, `field.splash`, `doors.creak` and `doors.shimmer`, `prologue.descend`. Wired, not yet checked in play (Notion backlog).
- Added 2026-12-07 (placeholders from `make_sounds.py`, not yet heard in play): `wall.bump` (`avatar.gd`, a key push or a click past a wall), `object.refused` (each level's refused-drop branch), `ui.disabled` (`audio.gd`, a click on a deactivated button), `journal.update` (an entry changed; `journal.entry` is a new figure), `minigame.open` and `.close` (`MINIGAME_VIEW.track`), `beat` and `prologue.balance.*`, `procession.haul.count`/`.call`, `procession.standards.lector`/`.sign.1`-`.8`, `procession.offerings.lector`, `procession.goose.cry`, `survival.head_drop` (only where a head is seen to fall), `survival.50.*`, `survival.59.note.1`-`.6` (a line clicked and the tree's order, never the win, where no line flashes). A sound goes with something on screen: no sound without its picture.
- Nothing starts when the engine is headless (the tests): open playbacks are reported as leaks. The `played` signal still fires, which is what the tests listen to.

## Synthesising effects

`make_sounds.py` writes mono 16-bit WAVs with the Python standard library only. It never overwrites a file that exists, because a sound may have been replaced or approved since; pass `--force` and the names to redo one. Generated sounds are placeholders: a recording can take their place by editing one JSON line.
