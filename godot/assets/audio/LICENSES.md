# Sound licenses

Sounds made for the game (the `.wav` effects from `.claude/skills/make-sound/make_sounds.py`) have no outside source.
Every sound that came from somewhere else is listed here with where it is from and the license it was taken under.

## `bgm/seikilos.ogg`

- **Source of the music:** the Seikilos Epitaph, an ancient Greek song, melody and words in ancient Greek notation, carved on a tombstone found at Tralles in 1883 (1st or 2nd century CE). It is about death and the shortness of life ("While you live, shine"), yet the tune is upbeat.
- **How the track was made:** generated with ChatGPT, which knew the ancient score. The requests were not kept. No outside recording was used.
- **License:** none to take: the melody is ancient and the track is generated here.
- **Used as:** the background music (`bgm.default` in `audio.json`).

## `sfx/walk_grass.mp3`

- **Downloaded as:** `soumages-walking-on-grass-363353.mp3`, from Pixabay (author handle in the file name: soumages), 2026-11-29.
- **License:** Pixabay Content License. The summary the author kept with the download says it allows: use for free; use without attributing the author (crediting is appreciated); modifying or adapting it into new works. Prohibited Uses apply. Only the full license, at <https://pixabay.com/service/terms/>, is legally binding.
- **Used as:** the walking sound. `sfx/walk_grass_1.wav` and `sfx/walk_grass_2.wav` are the two footsteps in the clip (0.04 to 0.57 s and 0.60 to 1.10 s, mixed to mono, evened to one loudness, with short fades), cut for `walk.step`, which plays one per step. `walk_grass.mp3` is kept as the source and is not played.
