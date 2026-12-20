## The whole scroll as the player walks it: its scenes in order, which are restored, and the
## settings, kept in user://scroll.cfg. An autoload (`Scroll`). A scene is made once
## scenes/<key>.tscn exists. It is built (a level to play) when it is on the playable list in
## assets/levels.json; a made scene that is not on the list is view-only: always viewable, grayed out
## on the map, never restored, and skipped when moving on, as scenes not yet made are. Built scenes
## unlock one at a time, in order, and can be viewed once restored; debug builds open every made scene.
extends Node

const TRACE := preload("res://scripts/playtest_trace.gd")
const SAVE := "user://scroll.cfg"
## A level left partway: what is finished, where the avatar stands and the Journal. One file per level, in the form
## `{"version": 1, ...the level's own save_state()}`; the level reads it back in `load_state` (see `resume`).
const PARTIAL := "user://partial_%s.json"
const MENU := "res://scenes/menu.tscn"
const LEVELS := "res://assets/levels.json"

const ACTS := {
	"Prologue": "Prologue",
	"I": "Act I — Burial and going forth", "II": "Act II — Survival",
	"III": "Act III — Coming Forth by Day", "IV": "Act IV — The Field of Reeds",
	"V": "Act V — Gates and guardians", "VI": "Act VI — The Weighing of the Heart",
}
## In playing order: Lepsius's spell order, except the prologue (151–154, played first) and the
## finale: Thoth opens the sky, then the weighing of the heart. Each scene's picture is assets/menu/<key>.png.
const SCENES := [
	{"key": "prologue", "act": "Prologue", "title": "Guarding the Body", "spells": "151–154", "plates": "LXXIV–LXXV",
		"about": "The body lies in its burial chamber, tended by Anubis and guarded by spells."},
	{"key": "procession", "act": "I", "title": "The Funeral Procession", "spells": "1–15", "plates": "I–VI",
		"about": "On the day of burial, the dead is carried to the tomb to go forth by day."},
	{"key": "cosmos", "act": "I", "title": "The Night Journey", "spells": "17", "plates": "VII–XI",
		"about": "The lions of the horizon, the ba, the cat and the snake, the sun in Ra's boat."},
	{"key": "councils", "act": "I", "title": "The Councils", "spells": "18", "plates": "XI–XIII",
		"about": "The councils of the gods, one after another."},
	{"key": "mouth", "act": "I", "title": "Mouth and Heart", "spells": "21–30", "plates": "XIV–XV",
		"about": "Spells for the mouth and the heart."},
	{"key": "dangers", "act": "II", "title": "Dangers on the Road", "spells": "31–42", "plates": "XVI–XIX",
		"about": "In the netherworld, crocodiles, snakes and insects threaten the deceased."},
	{"key": "survival", "act": "II", "title": "Survival and Sustenance", "spells": "43–63", "plates": "XX–XXIII",
		"about": "In the netherworld, the dead needs his head, an upright world, air and water."},
	{"key": "forth", "act": "III", "title": "Coming Forth by Day", "spells": "64–75", "plates": "XXIII–XXVII",
		"about": "Going out into the daylight."},
	{"key": "forms", "act": "III", "title": "Transformations", "spells": "76–88", "plates": "XXVIII–XXXIII",
		"about": "Taking the forms of the falcon, the phoenix, the swallow and the snake."},
	{"key": "ba", "act": "III", "title": "Ba and Tomb", "spells": "89–92", "plates": "XXXIII",
		"about": "The ba bird returns to the mummy, and goes out again."},
	{"key": "boats", "act": "III", "title": "Thoth and the Boats", "spells": "93–109", "plates": "XXXIV–XXXIX",
		"about": "Thoth, the palette, and the boats of the sky."},
	{"key": "field", "act": "IV", "title": "The Field of Offerings", "spells": "110", "plates": "XL–XLII",
		"about": "Three registers framed by water: the offerings to the gods, the ploughing, sowing and reaping, and the boats to the landing."},
	{"key": "souls", "act": "IV", "title": "The Souls of the Towns", "spells": "112–124", "plates": "XLIII–XLV",
		"about": "The souls of Pe, Nekhen and Hermopolis; Anubis leads the way."},
	{"key": "lake", "act": "V", "title": "The Lake of Fire", "spells": "126–143", "plates": "LI–LIX",
		"about": "The lake of fire and its baboons, the caverns and the boats."},
	{"key": "gates", "act": "V", "title": "The Gates", "spells": "144–146", "plates": "LX–LXVII",
		"about": "The seven arits, the twenty-one portals, the house of Osiris."},
	{"key": "mounds", "act": "V", "title": "The Fourteen Mounds", "spells": "149", "plates": "LXXI–LXXIII",
		"about": "The fourteen mounds and their guardians."},
	{"key": "doors", "act": "VI", "title": "Thoth Opens the Sky", "spells": "161", "plates": "LXXVI",
		"about": "Thoth opens the doors of the sky."},
	{"key": "hall", "act": "VI", "title": "The Weighing of the Heart", "spells": "125", "plates": "L",
		"about": "Ma'at, the balance, the 42 judges, Thoth and Osiris."},
]

var restored: Array[String] = []
var viewing := false              ## the open scene is a restored scroll to walk and read: no puzzles
var unlock_all := OS.is_debug_build()   ## every made scene can be played and viewed, whatever is restored
var release_acts_only := OS.has_feature("release_acts_only")
var tutorial := true              ## the Prologue points the player at what to use; debug builds can turn it off (T menu)
var playable: Array[String] = []  ## the keys of the levels to play; any other made scene is view-only
var has_list := false             ## false: no list, so every made scene is playable
var finish_screen := false        ## the list asks for a finish screen after the last built level
var open_all := false             ## the list opens every built level from the start, not one at a time
var record := false               ## the list asks for the title page's Record session button
var show_finish := false          ## the menu opens on the finish screen once
var sound := 7                   ## 0..10
var bgm := 7                      ## 0..10: the BGM's own volume, under Sound
var fullscreen := false
var open_pause := Callable()      ## the HUD of the level on screen sets it: an [esc] nothing in the level used opens its pause box


func _ready() -> void:
	if OS.is_debug_build():
		add_child(DebugMenu.new())
	load_levels(LEVELS, OS.has_feature("review") or OS.has_feature("web"))   # review and web builds open every playable level
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) == OK:
		restored.assign(cfg.get_value("progress", "restored", []))
		sound = cfg.get_value("settings", "sound", sound)
		bgm = cfg.get_value("settings", "bgm", bgm)
		fullscreen = cfg.get_value("settings", "fullscreen", fullscreen)
	_apply()


## Scroll comes before the scene in the tree, so it sees a key after the level has had it: an [esc] that a minigame, the
## journal or a card used is marked handled and never gets here. What is left is the pause key.
func _unhandled_input(event: InputEvent) -> void:
	if open_pause.is_valid() and event.is_action_pressed("ui_cancel"):
		open_pause.call()
		get_viewport().set_input_as_handled()


## The playable list: `{"playable": [keys], "finish_screen": bool, "record": bool, "open_all": bool}`. No file means no list.
func load_levels(path: String, start_open := false) -> void:
	var data = null
	if FileAccess.file_exists(path):
		data = JSON.parse_string(FileAccess.get_file_as_string(path))
	apply_levels(data if data is Dictionary else {})
	open_all = has_list and (open_all or start_open)


func apply_levels(data: Dictionary) -> void:
	playable.clear()
	has_list = data.get("playable") is Array
	if has_list:
		playable.assign(data.playable)
	finish_screen = has_list and data.get("finish_screen", release_acts_only) == true
	record = has_list and data.get("record", release_acts_only) == true
	open_all = has_list and data.get("open_all", false) == true


func includes_act(act: String) -> bool:
	return not release_acts_only or act in ["Prologue", "I", "II"]


func includes_scene(key: String) -> bool:
	return not release_acts_only or SCENES.any(func(entry): return entry.key == key and includes_act(entry.act))


## The scene is made and included in this build's scroll, so it can at least be viewed.
func is_viewable(key: String) -> bool:
	return includes_scene(key) and ResourceLoader.exists(_path(key))


## A built level: made, and on the playable list. Progress only ever goes to built levels.
func is_built(key: String) -> bool:
	return is_viewable(key) and (not has_list or key in playable)


## A built scene can be played once restored or when it is the next one (any built one with `open_all`);
## `unlock_all` plays any made scene.
func is_open(key: String) -> bool:
	if unlock_all and is_viewable(key):
		return true
	return is_built(key) and (open_all or key in restored or key == current())


## A built scene can be viewed once restored; a view-only scene always (any made scene with `unlock_all`).
func can_view(key: String) -> bool:
	return is_viewable(key) and (not is_built(key) or unlock_all or key in restored)


## The first unfinished built scene; empty once every playable scene is complete.
func current() -> String:
	for s in SCENES:
		if is_built(s.key) and not s.key in restored:
			return s.key
	return ""


## The first built scene: where Play starts a new game, or replays once everything is complete.
func first_built() -> String:
	for s in SCENES:
		if is_built(s.key):
			return s.key
	return ""


func scene(key: String) -> Dictionary:
	return SCENES.filter(func(s): return s.key == key)[0]


## `view`: walk the restored scroll and read it, without its puzzles (only for restored scenes).
## A view-only scene always opens that way, except in a build with `unlock_all`.
func open(key: String, view := false) -> void:
	if not includes_scene(key):
		return
	viewing = opens_view(key, view)
	get_tree().paused = false
	if OS.has_feature("web"):
		var scene := load(_path(key)) as PackedScene
		if scene != null:
			var level := scene.instantiate()
			WebScrollTexture.prepare_scene(level)
			get_tree().change_scene_to_node(level)
	else:
		get_tree().change_scene_to_file(_path(key))


func opens_view(key: String, view: bool) -> bool:
	return view or (is_viewable(key) and not is_built(key) and not unlock_all)


## The next playable scene; unfinished chapters and view-only scenes on the map are skipped.
func next_built(key: String) -> Dictionary:
	var index: int = SCENES.find(scene(key))
	for entry in SCENES.slice(index + 1):
		if is_built(entry.key):
			return entry
	return {}


## A built scene is done: it is restored, and the next built scene opens (the menu after the last).
## A view-only scene played with `unlock_all` is not restored.
func finish(key: String) -> void:
	get_tree().paused = false
	clear_partial(key)
	var newly_restored := restore(key)
	TRACE.event("level_finish", {"level_key": key, "newly_restored": newly_restored})
	TRACE.close_visit("progression")
	var next := next_built(key)
	if not next.is_empty():
		open(next.key)
	else:
		show_finish = finish_screen and is_built(key)
		get_tree().change_scene_to_file(MENU)


## Leaving a level by the menu button: its progress is kept (`state` is the level's `save_state()`; an empty one means
## nothing was finished or read, so there is nothing to keep). The map then says Continue, whether or not the level was
## finished before. `restored` is never touched, so no unlocked level locks again.
func save_partial(key: String, state: Dictionary) -> void:
	if state.is_empty() or not is_built(key):
		clear_partial(key)
		return
	var file := FileAccess.open(PARTIAL % key, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(state))


func has_partial(key: String) -> bool:
	return FileAccess.file_exists(PARTIAL % key)


func clear_partial(key: String) -> void:
	if has_partial(key):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PARTIAL % key))


## The saved run of `key`; empty if there is none or it cannot be read.
func partial_state(key: String) -> Dictionary:
	if not has_partial(key):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(PARTIAL % key))
	return data if data is Dictionary else {}


## A level calls this at the end of `_ready`, after its `reset()`: a saved run is put back through the level's
## `load_state`, and the intro, already read, is skipped. Not while viewing. True if a run was put back.
func resume(level: Node) -> bool:
	if viewing or not level.has_method("load_state"):
		return false
	var state := partial_state(level.scene_file_path.get_file().get_basename())
	if state.is_empty():
		return false
	level.load_state(state)
	level.hud.dismiss_intro()
	return true


## Restore a built scene; true if it was not restored before.
func restore(key: String) -> bool:
	if not is_built(key) or key in restored:
		return false
	restored.append(key)
	_save()
	return true


## How many built scenes are restored (a saved game may name scenes that are view-only now).
func restored_count() -> int:
	return restored.filter(is_built).size()


func set_sound(value: int) -> void:
	sound = clampi(value, 0, 10)
	_apply()
	_save()


func set_bgm(value: int) -> void:
	bgm = clampi(value, 0, 10)
	_apply()
	_save()


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply()
	_save()


## Start again from the funeral procession.
func begin_again() -> void:
	restored.clear()
	for entry in SCENES:
		clear_partial(entry.key)
	_save()


func _apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(sound / 10.0))
	var bgm_bus := AudioServer.get_bus_index("BGM")
	if bgm_bus != -1:
		AudioServer.set_bus_volume_db(bgm_bus, linear_to_db(bgm / 10.0))
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "restored", restored)
	cfg.set_value("settings", "sound", sound)
	cfg.set_value("settings", "bgm", bgm)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.save(SAVE)


func _path(key: String) -> String:
	return "res://scenes/%s.tscn" % key
