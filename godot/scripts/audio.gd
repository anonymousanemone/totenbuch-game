## Every sound the game makes, and the BGM. An autoload (`Audio`). Nothing here names a file: `Audio.play("walk.step")`
## plays whatever `assets/audio.json` lists under that ID, and the BGM follows the open scene. To change a sound,
## edit the JSON (or replace the file it points at); see the `make-sound` skill.
##
## A sound's entry: `files` (one is picked at random, never the one just played), `volume_db`, `pitch_jitter`
## (+/- fraction of its pitch) and `cooldown` (least seconds between two plays). A level can replace any sound by
## listing `<level>.<id>` (`field.walk.step`); the BGM is the same: `bgm.tracks` has `default` and any `<level>`.
## An ID the JSON does not list is silent, with one warning.
extends Node

signal played(id: String)    ## a sound started (tests listen to this)
signal stopped(id: String)   ## a sound was cut short

const REGISTRY := "res://assets/audio.json"
const FOLDER := "res://assets/audio/"
const VOICES := 8
const DUCK_FADE := 0.4
const FADE := 1.2            ## seconds the BGM takes to change over to another track
const SILENT_DB := -60.0
## Nothing is started without a screen to play on (the tests): the engine reports every playback still open at
## exit as a leak, and no one is there to hear it. Everything else, down to the `played` signal, runs as usual.
const HEADLESS := "headless"

var sounds: Dictionary
var bgm: Dictionary
var level := ""              ## the open scene's key ("menu", "dangers", ...)

var _streams := {}           ## file -> stream
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _last_file := {}         ## sound ID -> the file it played last
var _last_msec := {}         ## sound ID -> when it last played
var _warned := {}
var _bgm_players: Array[AudioStreamPlayer] = []
var _bgm_track := "?"        ## the file the BGM is on ("" is silence, "?" before it has started)
var _fades := {}             ## BGM player -> its running fade
var _duck_db := 0.0          ## how far the BGM is held down (the haul's drum has to be heard)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # the BGM plays on while the journal or an intro pauses the tree
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY))
	sounds = content.sounds
	bgm = content.bgm
	for bus in ["BGM", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		_voices.append(_player("SFX"))
	for i in 2:
		_bgm_players.append(_player("BGM"))
	get_tree().node_added.connect(_on_node_added)
	_change_bgm(_bgm_file())


func _exit_tree() -> void:
	for tween in _fades.values():
		tween.kill()
	for player in _voices + _bgm_players:
		player.stop()
		player.stream = null
	_streams.clear()


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	var key := scene.scene_file_path.get_file().get_basename() if scene else ""
	if key != level:
		level = key
		if _duck_db != 0.0:
			duck(0.0)
		_change_bgm(_bgm_file())


## Hold the BGM `db` below its volume (0 lets it back up); a change of scene lets it up again.
func duck(db: float) -> void:
	_duck_db = db
	var player := _bgm_players[0]       # the one that plays now
	if player.playing or not _audible():
		_fade(player).tween_property(player, "volume_db", _bgm_db(), DUCK_FADE)


func _bgm_db() -> float:
	return float(bgm.get("volume_db", 0.0)) + _duck_db


## Play sound `id` once (the open level's own version of it, if the JSON has one).
func play(id: String) -> void:
	var entry := _entry(id)
	if entry.is_empty():
		return
	var now := Time.get_ticks_msec()
	if now - _last_msec.get(id, -100000) < int(entry.get("cooldown", 0.0) * 1000.0):
		return
	var file := _pick(id, entry.get("files", []))
	var stream := _stream(file)
	if stream == null:
		return
	_last_msec[id] = now
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	var jitter: float = entry.get("pitch_jitter", 0.0)
	voice.stream = stream
	voice.volume_db = entry.get("volume_db", 0.0)
	voice.pitch_scale = 1.0 + randf_range(-jitter, jitter)
	if _audible():
		voice.play()
	played.emit(id)


## Cut sound `id` short if it is still playing (a restart in the middle of the ending's pour).
func stop(id: String) -> void:
	stopped.emit(id)
	var entry := _entry(id)
	for voice in _voices:
		if voice.playing and entry.get("files", []).any(func(f): return _streams.get(f) == voice.stream):
			voice.stop()


func _entry(id: String) -> Dictionary:
	for key in [level + "." + id, id]:
		if sounds.has(key):
			return sounds[key]
	if not _warned.has(id):
		_warned[id] = true
		push_warning("Audio: no sound listed for \"%s\"" % id)
	return {}


func _pick(id: String, files: Array) -> String:
	if files.is_empty():
		return ""
	var choices := files.filter(func(f): return f != _last_file.get(id, ""))
	var file: String = choices.pick_random() if not choices.is_empty() else files[0]
	_last_file[id] = file
	return file


func _stream(file: String) -> AudioStream:
	if file == "":
		return null
	if not _streams.has(file):
		var stream := load(FOLDER + file) as AudioStream
		if stream == null:
			push_warning("Audio: cannot load " + FOLDER + file)
		elif stream is AudioStreamOggVorbis:
			stream.loop = true
		_streams[file] = stream
	return _streams[file]


func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


## Every button in the game clicks when it is pressed; world clicks come from `PlaytestTrace.click`.
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(play.bind("ui.click"))
		node.gui_input.connect(_on_button_input.bind(node))


## A deactivated button does not press, so a click on it makes no tap; it gives its own dead sound instead.
func _on_button_input(event: InputEvent, button: BaseButton) -> void:
	if button.disabled and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		play("ui.disabled")


func _bgm_file() -> String:
	var tracks: Dictionary = bgm.tracks
	return tracks.get(level, tracks.get("default", ""))


## Fade out what plays and fade in `file` (nothing if it is empty); the same track carries on unbroken.
func _change_bgm(file: String) -> void:
	if file == _bgm_track:
		return
	_bgm_track = file
	var old := _bgm_players[0]
	var fresh := _bgm_players[1]
	_bgm_players = [fresh, old]
	if old.playing:
		var out := _fade(old)
		out.tween_property(old, "volume_db", SILENT_DB, FADE)
		out.tween_callback(old.stop)
	var stream := _stream(file)
	if stream == null:
		return
	fresh.stream = stream
	fresh.volume_db = SILENT_DB
	if _audible():
		fresh.play()
	_fade(fresh).tween_property(fresh, "volume_db", _bgm_db(), FADE)


func _audible() -> bool:
	return DisplayServer.get_name() != HEADLESS


func _fade(player: AudioStreamPlayer) -> Tween:
	if _fades.has(player) and _fades[player].is_valid():
		_fades[player].kill()
	_fades[player] = create_tween()
	return _fades[player]
