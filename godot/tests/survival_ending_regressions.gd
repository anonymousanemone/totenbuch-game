## Survival's ending (spell 63, ending63.gd and ending_wave.gd): once every game with a win is won, he walks over to the
## libation man (nothing opens out or goes dark) and becomes him, the water pours from both pots, the flame flickers,
## and a wave of the Field's water rises until it fills the screen; then the level is finished.
## Grid: the picture before the ending (read, never entered); the trigger (four won, all five won, blocked); each stage
## (walk, become, pour); input during it (clicks, keys, the hint button: none); the camera (follows his walk, no vignette);
## the sounds; the line; the finish; a restart in the middle; the debug action. The pour is stepped (process(delta)) so
## that each moment is known in advance; the stages before it run in real time.
extends SceneTree

var failures: Array[String] = []
var heard: Array[String] = []
var cut: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)


func frames(count := 4) -> void:
	for i in count:
		await process_frame


## Wait (in frames) until `done` is true, at most `limit` frames.
func until(done: Callable, limit := 900) -> bool:
	var n := 0
	while not done.call() and n < limit:
		await process_frame
		n += 1
	return done.call()


func key_press(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	return event


func click(at: Vector2) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = at
	return event


## A point on the drawing of `sprite` that picks as `pick`, or Vector2.INF.
func pick_point(scene, sprite: Sprite2D, pick: String) -> Vector2:
	var image: Image = sprite.texture.get_image()
	for y in range(0, image.get_height(), 2):
		for x in range(0, image.get_width(), 2):
			var at := sprite.to_global(Vector2(x, y) + sprite.get_rect().position)
			if image.get_pixel(x, y).a > 0.5 and scene._pick(at) == pick:
				return at
	return Vector2.INF


func _run() -> void:
	Engine.time_scale = 4.0
	root.get_node("Audio").played.connect(func(id): heard.append(id))
	root.get_node("Audio").stopped.connect(func(id): cut.append(id))
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600)]:
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		root.content_scale_size = Vector2i.ZERO
		root.size = dimensions
		await _check(dimensions)
	print("SURVIVAL ENDING REGRESSIONS " + ("OK" if failures.is_empty() else "FAILED"))
	quit(0 if failures.is_empty() else 1)


func _fresh():
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.reset()
	await frames()
	return scene


## All but 59 won, he stands past the gate: nothing yet.
func _won(scene, games: Array) -> void:
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	for n in games:
		scene._solved[n] = true
	scene.breaths.fill_all()


func _check(dimensions: Vector2i) -> void:
	var tag := "%dx%d " % [dimensions.x, dimensions.y]
	heard.clear()
	var scene = await _fresh()
	var ending = scene.ending
	var figure: Sprite2D = scene.figures.spell63_water
	var vp: Vector2 = scene.get_viewport_rect().size

	# --- the picture before the ending: read, never entered
	expect(not figure.visible and scene.pieces.spell63_flame.visible and scene.pieces.spell63_fire.visible and scene.pieces.spell63_caption.visible
		and ending.PIECES.all(func(key): return scene.pieces[key].get_parent() == figure.get_parent())
		and ending.POTS.all(func(key): return not scene.pieces[key].visible),
		tag + "63: the picture shows heading, flame and fire pot, without the man and without the pots")
	expect(ending.STREAMS.all(func(key): return not scene.pieces[key].visible), tag + "63: the streams are not drawn until the pour")
	var pot_ok := func(key: String) -> bool:
		var cut: Dictionary = scene.level.pieces[key]
		return scene.pieces[key].position + scene.pieces[key].offset == Vector2(cut.x, cut.y) and scene.pieces[key].rotation == 0.0
	expect(ending.POTS.all(pot_ok), tag + "63: the pots turn about their middles but are drawn where they were cut")
	scene.gate_used = true
	# the heading and the fire are two things, each with its own entry: the flame is read as the fire, never as the heading
	var caption_at := pick_point(scene, scene.pieces.spell63_caption, "spell63_caption")
	var flame_at := pick_point(scene, scene.pieces.spell63_flame, "spell63_fire")
	var stand_at := pick_point(scene, scene.pieces.spell63_fire, "spell63_fire")
	expect(caption_at != Vector2.INF and flame_at != Vector2.INF and stand_at != Vector2.INF,
		tag + "63: the heading reads as the heading, and the flame and its stand as the fire, even past the gate: there is nothing to enter")
	expect(scene._parts("spell63_fire") == [scene.pieces.spell63_flame] and scene._parts("spell63_caption").is_empty(),
		tag + "63: the flame glows with its stand and the heading by itself; the pots, away, do not")
	var texts := ["spell63_caption", "spell63_fire", "spell63_water"].map(func(id): return scene._descriptions.text(id))
	expect(texts.all(func(t): return t != "") and texts.size() == texts.duplicate().filter(func(t): return texts.count(t) == 1).size()
		and scene._descriptions.entries.spell63_caption.name != scene._descriptions.entries.spell63_fire.name,
		tag + "63: the heading, the fire and the man each have their own name and description")

	# --- the trigger
	scene.reset()
	await frames()
	_won(scene, [50, 52, 53, 57])
	expect(not ending.ready_to_start(), tag + "trigger: four of the five games won is not enough")
	scene._solved[59] = true
	scene.breaths.filled.erase("spell62_sail")
	expect(not ending.ready_to_start(), tag + "trigger: all five won with a raised hand still empty is not enough")
	scene.breaths.filled["spell62_sail"] = true
	expect(ending.ready_to_start(), tag + "trigger: all five won, on his feet: the ending is due")
	scene.mode = scene.Mode.SCENE
	expect(not ending.ready_to_start(), tag + "trigger: not while another scene (a game, a fall) is playing")
	scene.mode = scene.Mode.WALK
	scene.reset()
	await frames()
	_won(scene, ending.GAMES)
	scene._solved.erase(52)
	scene._process(0.016)
	expect(not ending.active and scene.mode == scene.Mode.WALK, tag + "trigger: with one game still open the ending does not start")

	# --- the stages, in real time
	scene.avatar.position.x = 3000.0
	scene._was_x = 3000.0
	scene._solved[52] = true
	var walking_zoom: Vector2 = scene.camera.zoom
	var scale: float = scene.get_global_transform_with_canvas().get_scale().x
	scene._process(0.016)
	expect(ending.active and ending.stage == "walk" and scene.mode == scene.Mode.ENDING63, tag + "walk: the last win starts the ending by itself")
	expect(not scene.avatar.keys and scene.avatar.is_walking() and not scene.pieces.spell63_flame.visible, tag + "walk: he walks to the man by himself; the flame is drawn by the ending from now on")
	expect(scene.arena_state.is_empty() and scene._dark.modulate.a == 0.0 and scene.avatar.visible and figure.get_parent().visible,
		tag + "walk: nothing opens out and nothing goes dark: the scroll stays as it is")
	var camera_before: Vector2 = scene.camera.position
	await frames(30)
	expect(scene.camera.position.x < camera_before.x and scene.camera.zoom == walking_zoom and scene.arena_state.is_empty(),
		tag + "walk: the camera follows him as in any walk, at the walking zoom, no vignette")
	# input during the ending does nothing
	var shown: String = scene.hud._text
	scene._unhandled_input(key_press(KEY_ESCAPE))
	scene._unhandled_input(key_press(KEY_ENTER))
	scene._unhandled_input(key_press(KEY_LEFT))
	scene._unhandled_input(click(Vector2(200.0, 200.0)))
	scene.hint()
	expect(scene.mode == scene.Mode.ENDING63 and ending.active and scene.hud._text == shown and not scene.avatar.keys,
		tag + "input: no key skips it, a click does nothing, the hint button says nothing")
	expect(scene._hover == "", tag + "input: nothing glows under the pointer")
	expect(await until(func(): return ending.stage == "become"), tag + "become: he reaches the libation man's place")
	expect(scene.avatar.position.x == 468.0 and scene.avatar.facing == -1, tag + "become: he uses the authored pose for the ending")
	expect(ending.POTS.all(func(key): return not scene.pieces[key].visible), tag + "become: the pots are not on the scroll while he walks and raises his hands")
	expect(await until(func(): return ending.stage == "pour"), tag + "pour: the man is there and the water begins")
	expect(ending.POTS.all(func(key): return scene.pieces[key].visible and scene.pieces[key].modulate.a == 1.0), tag + "pour: the pots have appeared in his hands, whole, before the water pours")
	expect(figure.visible and figure.modulate.a == 1.0 and not scene.avatar.visible, tag + "pour: he has become the libation man")
	expect(heard.count("survival.ending_pour") >= 1 and not heard.has("survival.ending_wave"), tag + "pour: the pouring sound starts with the pour, the wave's not yet")

	# --- the pour, stepped
	scene.set_process(false)
	var heard_pour := heard.count("survival.ending_pour")
	ending.clock = 0.0
	ending.process(0.02)
	var message: String = scene._hints.message("survival.finished")
	expect(message != "" and message.length() <= 180 and scene.hud._text == message, tag + "pour: the Scribe's line shows as the water starts, within three rows")
	expect(ending._wave != null and ending._wave_layer.layer > scene.hud.layer and ending._wave.rise == 0.0, tag + "pour: the wave waits below the screen, on a layer over the HUD")
	expect(ending._wave.band.get_width() * ending._wave.unit >= vp.x and is_equal_approx(ending._wave.unit, scale),
		tag + "wave: the Field's band is wider than the screen shows it, drawn at the scene's scale")
	var rotation_at := func(seconds: float) -> float:
		ending.clock = seconds
		ending._tip_pots()
		return scene.pieces.spell63_pot1.rotation
	expect(rotation_at.call(ending.TILT_AT) == 0.0 and rotation_at.call(ending.TILT_AT + ending.TILT_TIME / 2.0) < 0.0
		and is_equal_approx(rotation_at.call(ending.TILT_AT + ending.TILT_TIME), -deg_to_rad(ending.TILT))
		and is_equal_approx(scene.pieces.spell63_pot2.rotation, -deg_to_rad(ending.TILT)), tag + "pour: both pots tip towards their streams, over the set time, by the set angle")
	ending.clock = 1.0
	ending.process(0.02)
	await frames()
	expect(ending._layer != null and ending.stage == "pour", tag + "pour: the streams and the flame draw without error")
	ending.clock = ending.WAVE_START - 0.02
	ending.process(0.01)
	expect(ending._wave.rise == 0.0 and not heard.has("survival.ending_wave"), tag + "wave: it has not begun to rise before its start time")
	ending.process(0.02)
	expect(heard.has("survival.ending_wave") and heard.count("survival.ending_wave") == 1 and heard.count("survival.ending_pour") == heard_pour,
		tag + "wave: its sound starts as it begins to rise, once")
	ending.clock = ending.WAVE_START + ending.WAVE_RISE / 2.0
	ending.process(0.0)
	expect(is_equal_approx(ending._wave.rise, 0.5), tag + "wave: half way up at half the rise time (slow, fast, slow: it is level at the middle)")
	ending.clock = ending.WAVE_START + ending.WAVE_RISE
	ending.process(0.0)
	expect(ending._wave.rise == 1.0 and ending.active, tag + "wave: it fills the screen at the end of the rise, and the ending holds")
	await frames()
	expect(heard.count("survival.ending_wave") == 1, tag + "wave: its sound does not repeat")

	# --- the finish
	ending.clock = ending.WAVE_START + ending.WAVE_RISE + ending.WAVE_HOLD - 0.01
	ending.process(0.02)
	expect(ending.done and not ending.active, tag + "finish: after the hold the ending is over and Survival is finished (the scene change is left out while a test holds the scene)")

	# --- a restart in the middle puts everything back
	scene.set_process(true)
	scene.reset()
	await frames()
	_won(scene, ending.GAMES)
	scene._process(0.016)
	expect(ending.active, tag + "restart: the ending can play again after a restart")
	await until(func(): return ending.stage == "pour")
	expect((scene.hud._hint_box.get_child(0) as TextureButton).disabled, tag + "hint: the Hint button is greyed out during the ending")
	cut.clear()
	scene.reset()
	await frames()
	expect(cut.has("survival.ending_pour") and cut.has("survival.ending_wave"), tag + "restart: the pour and the wave's sounds are cut short")
	scene._process(0.016)
	expect(not (scene.hud._hint_box.get_child(0) as TextureButton).disabled, tag + "hint: after a restart the Hint button works again")
	expect(not ending.active and not ending.done and scene.mode == scene.Mode.WALK and scene.avatar.visible and scene.avatar.keys and scene.arena_state.is_empty(),
		tag + "restart: in the middle of the pour the level starts over, he walks")
	expect(not figure.visible and ending.PIECES.all(func(key): return scene.pieces[key].visible != (key in ending.POTS)) and ending.POTS.all(func(key): return scene.pieces[key].rotation == 0.0 and scene.pieces[key].modulate.a == 1.0)
		and ending.STREAMS.all(func(key): return not scene.pieces[key].visible) and ending._wave == null and scene._dark.modulate.a == 0.0,
		tag + "restart: the picture is as before (no man, no pots, no streams, no wave, no dark)")
	expect(not ending.ready_to_start(), tag + "restart: with nothing won the ending is not due")

	# --- the debug action
	var actions: Array = scene.playtest_actions()
	expect(str(actions[0][0]).begins_with("Complete") and actions[0][1] is Callable and not scene.playtest_is_finishing(), tag + "debug: a Complete action plays the ending")
	actions[0][1].call()
	expect(ending.active and scene.playtest_is_finishing() and scene.mode == scene.Mode.ENDING63, tag + "debug: it begins the ending, and the level reports that it is finishing")
	actions[0][1].call()
	expect(ending.active and ending.stage == "walk", tag + "debug: choosing it again does nothing")

	scene.free()
	await frames(2)
