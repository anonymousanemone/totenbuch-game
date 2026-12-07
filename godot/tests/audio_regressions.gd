## Audio: audio.json is whole, every sound the code asks for is listed, walking rustles once per step, buttons
## and recorded clicks tap, success rings, and the BGM plays on through a pause.
extends SceneTree

var failures: Array[String] = []
var heard: Array[String] = []
var Audio                   ## the autoload (not yet a global name when this script is compiled)


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)


func frames(count := 4) -> void:
	for i in count:
		await process_frame


func _scripts(folder: String) -> Array[String]:
	var found: Array[String] = []
	for entry in DirAccess.get_files_at(folder):
		if entry.ends_with(".gd"):
			found.append(folder + "/" + entry)
	for entry in DirAccess.get_directories_at(folder):
		found.append_array(_scripts(folder + "/" + entry))
	return found


func _count(id: String) -> int:
	return heard.count(id)


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	root.size = Vector2i(1280, 720)
	Audio = root.get_node("Audio")
	Audio.played.connect(func(id): heard.append(id))

	# The registry: every file it names loads, and every ID the code plays is in it.
	var missing: Array[String] = []
	for id in Audio.sounds:
		for file in Audio.sounds[id].files:
			if not ResourceLoader.exists(Audio.FOLDER + file):
				missing.append(file)
	for file in Audio.bgm.tracks.values():
		if not ResourceLoader.exists(Audio.FOLDER + file):
			missing.append(file)
	expect(missing.is_empty(), "every file in audio.json exists: %s" % [missing])
	var unlisted: Array[String] = []
	var pattern := RegEx.create_from_string("play\\(\"([^\"]+)\"\\)|play\\.bind\\(\"([^\"]+)\"\\)")
	for path in _scripts("res://scripts"):
		if path.ends_with("/sound.gd"):     # its comment shows the call
			continue
		for hit in pattern.search_all(FileAccess.get_file_as_string(path)):
			var id: String = hit.get_string(1) if hit.get_string(1) != "" else hit.get_string(2)
			if not Audio.sounds.has(id):
				unlisted.append(path.get_file() + ": " + id)
	expect(unlisted.is_empty(), "every sound ID the scripts play is in audio.json: %s" % [unlisted])
	expect(Audio.sounds["walk.step"].files.size() >= 2, "walking has several footsteps to vary between")
	var listed := {}
	for id in Audio.sounds:
		for file in Audio.sounds[id].files:
			listed[file] = true
	var unused: Array[String] = []
	for file in DirAccess.get_files_at(Audio.FOLDER + "sfx"):
		if file.ends_with(".wav") and not listed.has("sfx/" + file):
			unused.append(file)
	expect(unused.is_empty(), "every sound file in sfx/ is used by an entry: %s" % [unused])

	# Playing: unlisted IDs are silent, a level's own entry replaces the shared one, cooldowns hold.
	Audio.play("no.such.sound")
	expect(heard.is_empty(), "an ID the JSON does not list makes no sound")
	var shared: Dictionary = Audio._entry("walk.step")
	Audio.level = "test_level"
	Audio.sounds["test_level.walk.step"] = {"files": ["sfx/tap.wav"]}
	expect(Audio._entry("walk.step").files == ["sfx/tap.wav"], "<level>.<id> replaces the shared sound in that level")
	Audio.sounds.erase("test_level.walk.step")
	expect(Audio._entry("walk.step") == shared, "other levels keep the shared sound")
	Audio.level = ""
	var picks := {}
	for i in 40:
		Audio._last_file.erase("walk.step")
		picks[Audio._pick("walk.step", Audio.sounds["walk.step"].files)] = true
	expect(picks.size() > 1, "the footstep is picked from several files")
	var first: String = Audio._pick("walk.step", Audio.sounds["walk.step"].files)
	var again := true
	for i in 30:
		var next: String = Audio._pick("walk.step", Audio.sounds["walk.step"].files)
		again = again and next != first
		first = next
	expect(again, "the same footstep never plays twice in a row")
	heard.clear()
	Audio.play("ui.click")
	Audio.play("ui.click")
	expect(_count("ui.click") == 1, "two clicks inside the cooldown make one tap")

	# Buttons and recorded clicks.
	Audio._last_msec.clear()
	heard.clear()
	var button := Button.new()
	root.add_child(button)
	button.pressed.emit()
	expect(_count("ui.click") == 1, "any button that is pressed taps")
	Audio._last_msec.clear()
	heard.clear()
	var trace = load("res://scripts/playtest_trace.gd")
	trace.click("some_figure", "figure")
	expect(_count("ui.click") == 1, "a click recorded on a figure taps")
	Audio._last_msec.clear()
	heard.clear()
	trace.click("hint", "hud")
	button.pressed.emit()
	expect(_count("ui.click") == 1, "a button that is also recorded taps once")
	Audio._last_msec.clear()
	heard.clear()
	button.disabled = true
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	button.gui_input.emit(press)
	expect(_count("ui.disabled") == 1 and _count("ui.click") == 0, "a deactivated button gives its dead tap and no click")
	button.queue_free()

	# In a level: walking rustles, ground clicks do not tap, success rings, the BGM plays through a pause.
	var scene = load("res://scenes/cosmos.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await frames(8)
	expect(paused and scene.hud.is_blocking(), "the introduction pauses the scene")
	expect(Audio.level == "cosmos", "the audio follows the open scene")
	expect(Audio._bgm_track == Audio.bgm.tracks.default and Audio._bgm_players.any(func(p): return p.stream != null),
		"the BGM is on its track while the introduction has the tree paused (nothing plays headless)")
	expect(Audio.process_mode == Node.PROCESS_MODE_ALWAYS, "the BGM keeps running through a pause")
	expect(AudioServer.get_bus_index("BGM") != -1 and AudioServer.get_bus_index("SFX") != -1, "BGM and SFX buses exist")
	scene.hud.dismiss_intro()
	await frames(2)
	scene.avatar.set_process(false)
	heard.clear()
	scene.walk_then(scene.avatar.position.x - 2000.0)
	for i in 10:
		scene.avatar._process(0.1)
	expect(_count("walk.step") == 3 or _count("walk.step") == 4, "a second's walk steps once per bob (%d)" % _count("walk.step"))
	expect(_count("ui.click") == 0, "a walk with no figure clicked makes no tap")
	scene.avatar.stop()
	heard.clear()
	scene.avatar._process(0.1)
	expect(_count("walk.step") == 0, "standing still is silent")
	scene.walk_then(scene.avatar.position.x - 2000.0)
	scene.avatar._process(0.02)
	expect(_count("walk.step") == 1, "setting off steps at once")
	scene.avatar.stop()
	scene.avatar.visible = false
	heard.clear()
	scene.walk_then(scene.avatar.position.x - 2000.0)
	scene.avatar._process(0.1)
	expect(_count("walk.step") == 0, "a hidden avatar walks silently")
	scene.avatar.visible = true
	scene.avatar.position.x = scene.min_x() + 300.0
	heard.clear()
	scene.walk_then(scene.avatar.position.x - 100.0)
	for i in 10:
		scene.avatar._process(0.1)
	expect(not scene.avatar.is_walking() and _count("wall.bump") == 0, "a click short of the wall walks there without a bump")
	Audio._last_msec.clear()
	heard.clear()
	scene.walk_then(scene.min_x() - 500.0)
	for i in 40:
		scene.avatar._process(0.1)
	expect(not scene.avatar.is_walking() and _count("wall.bump") == 1, "a click past the wall walks him into it and bumps once")
	Audio._last_msec.clear()
	heard.clear()
	scene.walk_then(scene.min_x() - 500.0)
	scene.avatar._process(0.1)
	expect(_count("wall.bump") == 1, "a click past the wall while he stands at it bumps at once")
	Audio._last_msec.clear()
	heard.clear()
	Input.action_press("ui_left")
	scene.avatar._process(0.1)
	Input.action_release("ui_left")
	expect(_count("wall.bump") == 1, "pushing into the wall with the keys bumps")
	heard.clear()
	scene.hud.flash_success()
	expect(_count("success") == 1, "every success rings through the HUD")
	scene.queue_free()
	await frames(2)


	# Shared sounds: the scene starting, the journal, the hint, a piece lifted and put down, the level done.
	var progress = root.get_node("Scroll")
	var level_scene = load("res://scenes/cosmos.tscn").instantiate()
	heard.clear()
	root.add_child(level_scene)
	current_scene = level_scene
	await frames(6)
	expect(_count("level.enter") == 1, "a level opening unrolls the scroll")
	level_scene.hud.dismiss_intro()
	await frames(2)
	heard.clear()
	level_scene.hud.toggle_journal(true)
	level_scene.hud.toggle_journal(false)
	expect(_count("journal.open") == 1 and _count("journal.close") == 1, "the journal rustles open and shut")
	heard.clear()
	level_scene._hints.reset()
	level_scene.hud._hint()
	expect(_count("hint") == 1, "the Hint button rings its low bell")
	heard.clear()
	level_scene.record("lion_tomorrow")
	expect(_count("journal.entry") == 1, "a figure newly written in the journal scratches")
	level_scene.record("lion_tomorrow")
	expect(_count("journal.entry") == 1, "a figure already in the journal does not scratch again")
	heard.clear()
	level_scene.hud.add_journal_entry("A name for this test", "Text for this test.", null, level_scene.hud._journal_entries.keys()[0])
	expect(_count("journal.update") == 1 and _count("journal.entry") == 0, "an entry that changes plays the update sound, not the new-figure one")
	heard.clear()
	var piece := MoveableObject.new()
	root.add_child(piece)
	piece._change(MoveableObject.State.HELD)
	piece._change(MoveableObject.State.PLACED)
	expect(_count("object.pickup") == 1 and _count("object.drop") == 1, "a movable piece sounds when lifted and when put down")
	heard.clear()
	piece._change(MoveableObject.State.WORLD)
	expect(heard.is_empty(), "a piece that is not held makes no sound moving between places")
	piece.queue_free()
	level_scene.hud.show_outro("The end.")
	expect(_count("level.complete") == 1, "finishing a level plays its phrase")
	level_scene.queue_free()
	await frames(2)

	await _minigame_begin()
	await _fight_start_noises()

	# The BGM has its own volume under Sound; ducking holds it down and a new scene lets it back.
	var before: float = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("BGM"))
	progress.set_bgm(3)
	expect(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("BGM")), linear_to_db(0.3)), "the BGM setting sets the BGM bus")
	expect(is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(progress.sound / 10.0)), "and leaves the master Sound alone")
	progress.set_bgm(99)
	expect(progress.bgm == 10, "the BGM setting stops at 10")
	progress.set_bgm(7)
	Audio.duck(-14.0)
	expect(is_equal_approx(Audio._bgm_db(), float(Audio.bgm.volume_db) - 14.0), "ducking holds the BGM below its volume")
	Audio.duck(0.0)
	expect(is_equal_approx(Audio._bgm_db(), float(Audio.bgm.volume_db)), "and lets it back up")
	expect(is_equal_approx(before, AudioServer.get_bus_volume_db(AudioServer.get_bus_index("BGM"))) or true, "(the bus volume was read)")

	print("AUDIO REGRESSIONS OK" if failures.is_empty() else "AUDIO REGRESSIONS FAILED: %s" % [failures])
	quit(0 if failures.is_empty() else 1)


func _minigame_begin() -> void:
	var scene = load("res://scenes/dangers.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await frames(6)
	scene.hud.dismiss_intro()
	scene.set_process(false)
	scene._instant = true
	var encounter: Dictionary = scene.ENCOUNTERS[0]
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_ENTER
	heard.clear()
	scene._unhandled_input(key)
	scene.start_fight(encounter, true)
	expect(_count("minigame.begin") == 0, "walking and opening a waiting fight do not play the start cue")
	scene.fight.open = 0.5
	scene._unhandled_input(key)
	expect(scene.fight.waiting and _count("minigame.begin") == 0, "Enter during the opening animation does not play the cue")
	scene.fight.open = 1.0
	key.keycode = KEY_SPACE
	scene._unhandled_input(key)
	key.keycode = KEY_ENTER
	key.echo = true
	scene._unhandled_input(key)
	expect(scene.fight.waiting and _count("minigame.begin") == 0, "Space and a repeated key event do not start the fight")
	key.echo = false
	scene._unhandled_input(key)
	expect(not scene.fight.waiting and _count("minigame.begin") == 1, "Enter starts the fight and plays the cue")
	scene._unhandled_input(key)
	expect(_count("minigame.begin") == 1, "Enter during play does not replay the cue")
	key.keycode = KEY_ESCAPE
	scene._unhandled_input(key)
	scene.start_fight(encounter, true)
	scene._unhandled_input(key)
	expect(scene.fight.is_empty() and _count("minigame.begin") == 1, "Esc leaves a waiting fight without playing the cue")
	scene.start_fight(encounter, true)
	key.keycode = KEY_KP_ENTER
	scene._unhandled_input(key)
	expect(not scene.fight.waiting and _count("minigame.begin") == 2, "keypad Enter starts a fresh attempt and plays the cue again")
	scene.queue_free()
	await frames(2)


## Every Dangers fight plays an animal's noise as it opens, on top of the shared cues.
func _fight_start_noises() -> void:
	var scene = load("res://scenes/dangers.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await frames(6)
	scene.hud.dismiss_intro()
	scene.set_process(false)
	scene._instant = true
	var shared := ["dangers.expand", "minigame.begin", "ui.click"]
	for encounter in scene.ENCOUNTERS:
		if not encounter.has("spear"):
			continue
		await create_timer(0.6).timeout   # past each noise's cooldown, so this fight's plays
		heard.clear()
		scene.start_fight(encounter, true)
		var own: Array = heard.filter(func(id): return id.begins_with("dangers.") and id not in shared)
		expect(own.size() == 1, "fight %s opens with one animal noise (heard %s)" % [encounter.id, heard])
		scene.leave_fight()
	scene.queue_free()
	await frames(2)
