## QA probe (2026-12-03): reproduces the suspected gaps in the Survival ending (ending63.gd) and the Spell 50 dodge
## (blocks50.gd) that the regression suites do not reach. Each block prints PASS or FAIL for the behaviour it expects.
extends SceneTree

var failures: Array[String] = []
var heard: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)


func frames(count := 4) -> void:
	for i in count:
		await process_frame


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


func _fresh():
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.reset()
	await frames()
	return scene


func _run() -> void:
	Engine.time_scale = 4.0
	root.get_node("Audio").played.connect(func(id): heard.append(id))
	root.size = Vector2i(1280, 720)
	await _become_restart()
	await _cut_restart()
	await _hint_in_game()
	await _hint_in_ending()
	await _esc_mid_side()
	await _win59_restart()
	print("QA PROBE " + ("OK" if failures.is_empty() else "FAILED"))
	quit(0 if failures.is_empty() else 1)


## A: restart while he cross-fades into the libation man (0.4 s). Expect him whole and visible after the restart.
func _become_restart() -> void:
	var scene = await _fresh()
	var ending = scene.ending
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	for n in ending.GAMES:
		scene._solved[n] = true
	scene._process(0.016)
	expect(ending.active, "A: ending begins")
	expect(await until(func(): return ending.stage == "become"), "A: he reaches the libation man's place")
	scene.reset()
	await frames(150)
	expect(scene.avatar.visible and scene.avatar.modulate.a == 1.0,
		"A: restart during the cross-fade leaves him visible and whole (visible %s, alpha %.2f)" % [scene.avatar.visible, scene.avatar.modulate.a])
	scene.free()
	await frames(2)


## B: the last flesh sign is taken (the head comes off), and the restart button is pressed during the cut. Expect no
## error from the cut's parts after the restart (look for "freed" in the log) and him whole.
func _cut_restart() -> void:
	var scene = await _fresh()
	scene.debug_setup50()
	scene.blocks.g.practice = false
	scene.blocks.g.flesh = 1
	scene.blocks._hurt()
	await frames(20)
	expect(scene.blocks.g.get("animating", false), "B: the cut plays after the last flesh sign")
	scene.reset()
	await frames(200)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible and scene.avatar.modulate.a == 1.0,
		"B: restart during the cut: he is whole and visible (mode %d, visible %s, alpha %.2f)" % [scene.mode, scene.avatar.visible, scene.avatar.modulate.a])
	scene.free()
	await frames(2)


## C: the Hint button during the blocks game (observed, not judged here). Prints the line shown.
func _hint_in_game() -> void:
	var scene = await _fresh()
	scene.debug_setup50()
	await frames(30)
	scene.hint()
	print("C: hint during the blocks game shows: " + str(scene.hud._text))
	expect(scene.mode == scene.Mode.BLOCKS50, "C: still in the blocks game after Hint")
	scene.free()
	await frames(2)


## D: the Hint button during the ending: the button's own sound plays (the level says nothing).
func _hint_in_ending() -> void:
	var scene = await _fresh()
	var ending = scene.ending
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	for n in ending.GAMES:
		scene._solved[n] = true
	scene._process(0.016)
	var before: String = scene.hud._text
	heard.clear()
	scene.hud._hint()
	print("D: Hint button during the ending plays sounds %s; text unchanged: %s" % [str(heard), scene.hud._text == before])
	expect(scene.hud._text == before and ending.active, "D: Hint during the ending says nothing new")
	scene.free()
	await frames(2)


## E: Esc while a side knife is flying and he is crouched. Expect him standing, the knife gone, him free to move after.
func _esc_mid_side() -> void:
	var scene = await _fresh()
	scene.debug_setup50()
	var blocks = scene.blocks
	blocks.g.practice = false
	blocks.sides_to_come = [-1]
	blocks.picks_to_come = [2, 2, 2, 2]
	expect(await until(func(): return blocks.g.get("phase", "") == "side", 4000), "E: a side knife flies in")
	blocks.g.force_crouch = true
	await frames(20)
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await frames(150)
	expect(scene.mode == scene.Mode.WALK and blocks.g.is_empty(), "E: Esc leaves the game mid-knife")
	expect(not blocks._side.visible and blocks._crouch_frame == 0 and scene._look == scene._walking_look(),
		"E: the knife is gone, he stands, and he is the walker again after Esc")
	expect(scene.avatar.keys and scene.pieces.spell50_sign.modulate == Color.WHITE, "E: he can walk again and the sign is plain")
	scene.free()
	await frames(2)


## F: restart during the Spell 59 win (the same kind of tween as the ending's cross-fade, survival.gd _solve59).
## Observed only: prints the avatar's alpha after the restart (expect 1.0).
func _win59_restart() -> void:
	var scene = await _fresh()
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	scene._solve59()
	await frames(4)
	scene.reset()
	await frames(150)
	expect(scene.avatar.visible and scene.avatar.modulate.a == 1.0,
		"F: restart during the Spell 59 win leaves him visible and whole (visible %s, alpha %.2f)" % [scene.avatar.visible, scene.avatar.modulate.a])
	scene.free()
	await frames(2)
