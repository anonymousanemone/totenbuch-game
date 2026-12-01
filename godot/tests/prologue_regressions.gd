## The prologue (Guarding the Body): saved scene, the column's pans down, the row's walk, framing and the ending.
extends SceneTree
var failures: Array[String] = []
func _initialize() -> void:
	_run.call_deferred()
func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)
func frames(count := 4) -> void:
	for i in count:
		await process_frame


## Walk left with the keyboard until he stops at the left limit (and pushes on it once).
func walk_left(scene) -> void:
	Input.action_press("ui_left")
	for i in 400:
		scene.avatar._process(0.05)
		if scene._changing:
			break
	Input.action_release("ui_left")


## Runs the playtest action with this label (the same path the debug menu takes).
func act(scene, label: String) -> void:
	for action in scene.playtest_actions():
		if action[0] == label:
			action[1].call()
			return
	expect(false, "playtest action exists: " + label)


func press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	root.push_input(event)


func wall_paper(scene, key: String, side: String) -> Rect2:
	var paper: ColorRect = scene.get_node("Foreground/Frame%s/%s/Papyrus" % [key, side])
	return Rect2(paper.global_position, paper.size)


func rows_fit(scene, dimensions: Vector2i) -> bool:
	var v: Dictionary = scene.view()
	var rows: Rect2 = scene.get_canvas_transform() * Rect2(v.left, v.top, 100, v.bottom - v.top)
	return rows.position.y >= scene.hud.top_height() - 1 and rows.end.y <= dimensions.y - scene.hud.bottom_height() + 1


func _run() -> void:
	root.get_node("Scroll").tutorial = false   # the lessons are tested on their own; `tutorial` below turns it on
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600)]:
		root.size = dimensions
		var tag := "prologue %dx%d " % [dimensions.x, dimensions.y]
		await lessons(tag)   # first: the walk below ends the prologue, which leaves the tree paused
		await hints(tag)
		await tutorial(tag)
		var scene = load("res://scenes/prologue.tscn").instantiate()
		var authored: Array = scene.get_node("Figures").find_children("*", "Sprite2D", true, false)
		root.add_child(scene)
		await frames(8)
		expect(scene.figures.size() == scene._descriptions.entries.size() and authored.all(func(sp): return scene._descriptions.entries.has(sp.get_meta("registry_id"))),
			tag + "every registry entry is a saved sprite, and every sprite has an entry")
		expect(scene.drawings("spell151ab_anubis").size() == 2 and scene.figures["spell151ab_anubis"].get_parent() == scene.get_node("Figures/Spell151ab/Anubis"),
			tag + "151ab's Anubis and shrine are one thing in one node")
		expect(scene.get_node("Hitboxes").get_child_count() == scene.figures.size(), tag + "every figure has a hitbox")
		expect(scene.get_node("Foreground").z_index > scene.avatar.z_index, tag + "in the column the frames' rules lie over the avatar")
		scene.hud.dismiss_intro()
		scene.avatar.set_process(false)
		for key: String in scene.level.order:
			var stage: Dictionary = scene.stage(key)
			var origin: Vector2 = scene.origin(key)
			for side in ["Left", "Right"]:
				var ink: Sprite2D = scene.get_node("Foreground/Frame%s/%s/Ink" % [key, side])
				var x: float = stage.outer_left if side == "Left" else stage.wall_right
				var end_x: float = stage.wall_left if side == "Left" else stage.outer_right
				var band := Rect2(origin + Vector2(x, stage.top), Vector2(end_x - x, stage.bottom - stage.top))
				expect((ink.global_transform * ink.get_rect()).is_equal_approx(band), tag + key + " " + side + " blocker ink fits its double line")
			if key in ["151ab", "151c", "154"]:
				expect(wall_paper(scene, key, "Left").position.x <= scene.get_node("Papyrus").position.x,
					tag + key + ": left gutter is opaque foreground across the paper")
			if key in ["151ab", "151c", "151de"]:
				var paper: ColorRect = scene.get_node("Papyrus")
				expect(wall_paper(scene, key, "Right").end.x >= paper.position.x + paper.size.x,
					tag + key + ": right gutter is opaque foreground across the paper")
		if OS.is_debug_build():
			press(KEY_UP)
			expect(scene.part == 0, tag + "debug Up stops at the first vignette")
			press(KEY_DOWN)
			expect(scene.part == 1, tag + "debug Down travels to 151c")
			press(KEY_DOWN)
			expect(scene.in_row(), tag + "debug Down reaches 151de")
			press(KEY_DOWN)
			expect(scene.in_row(), tag + "debug Down stays at the bottom of the stack")
			press(KEY_UP)
			expect(scene.part == 1, tag + "debug Up returns from 151de to 151c")
			press(KEY_UP)
			expect(scene.part == 0, tag + "debug Up returns from 151c to 151ab")
			scene.place("151ab")
		if dimensions.x == 1280:
			var missed: Array = []
			for id in scene.figures:
				var sprite: Sprite2D = scene.figures[id]
				if not sprite.is_visible_in_tree():
					continue   # the stream is hidden until the jar is put back
				var image: Image = sprite.texture.get_image()
				var found := false
				for y in range(0, image.get_height(), 3):
					for x in range(0, image.get_width(), 3):
						if image.get_pixel(x, y).a > 0.5 and scene._pick(sprite.to_global(sprite.get_rect().position + Vector2(x, y))) == id:
							found = true
							break
					if found:
						break
				if not found:
					missed.append(id)
			expect(missed.is_empty(), tag + "every figure has pickable ink: %s" % [missed])
			scene.record("spell151ab_anubis")
			expect(scene.journal == ["spell151ab_anubis"], tag + "a figure clicked goes into the journal")
			scene.journal.clear()
		act(scene, "Complete swap")
		var first: Dictionary = scene.stage("151ab")
		var o: Vector2 = scene.origin("151ab")
		expect(scene.part == 0 and scene.avatar.position.y == o.y + first.ground and scene.avatar.position.x < o.x + first.wall_right, tag + "he starts in 151ab, inside its right wall, on its ground")
		var zoom: float = scene.camera.zoom.x
		expect(rows_fit(scene, dimensions), tag + "151ab: the rows shown fit between the HUD bars")
		var centre: float = o.x + (first.outer_left + first.outer_right) / 2.0
		expect(absf(scene.camera.position.x - centre) < 1.0, tag + "151ab: the camera holds on the vignette")
		scene.walk_then(100000.0)
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		expect(is_equal_approx(scene.avatar.position.x, scene.max_x()) and scene.max_x() < o.x + first.wall_right, tag + "151ab's right wall stops him")
		for key in ["151c", "151de"]:
			var before_pan: Vector2 = scene.camera.position
			if key == "151de":
				act(scene, "Complete mummy")
			walk_left(scene)
			var width: float = scene.avatar.get_node("Sprite").texture.get_width()
			var s: Dictionary = scene.stage(key)
			var ok: Vector2 = scene.origin(key)
			var above: String = scene.level.column[scene.part - 1]
			expect(scene._changing, tag + "walking out past %s's left wall starts the pan down" % above)
			var entry_x: float = scene.avatar.position.x
			expect(entry_x - width * 0.5 >= ok.x + s.outer_right and scene.avatar.modulate.a == 1.0,
				tag + key + ": opaque avatar starts entirely outside the right wall")
			await create_timer(0.72).timeout
			expect(scene.camera.position.y > before_pan.y and not scene.avatar.is_walking(),
				tag + key + ": the camera is still panning after the old duration")
			await create_timer(scene.PAN - 0.72 + 0.15).timeout
			var fixed_camera: Vector2 = scene.camera.position
			expect(scene._changing and scene.avatar.is_walking(), tag + key + ": normal walking starts once the pan ends")
			scene.avatar._process(0.15)
			expect(scene.avatar.position.x < entry_x and scene.avatar.modulate.a == 1.0,
				tag + key + ": the avatar walks through the wall at full opacity")
			scene.avatar._process(1.0)
			scene.avatar._process(0.01)
			await frames()
			expect(not scene._changing and scene.avatar.keys and scene.camera.position.is_equal_approx(fixed_camera),
				tag + key + ": walking control returns after entry with a held camera")
			expect(scene.avatar.position.y == ok.y + s.ground and scene.avatar.position.x < ok.x + s.wall_right, tag + key + ": inside its right wall, on its ground")
			expect(is_equal_approx(scene.camera.zoom.x, zoom), tag + key + ": the camera keeps its size")
			expect(rows_fit(scene, dimensions), tag + key + ": the rows shown fit between the HUD bars")
			if key == "151c":
				expect(absf(scene.camera.position.x - (ok.x + (s.outer_left + s.outer_right) / 2.0)) < 1.0, tag + "151c: the camera holds on the vignette")
		expect(scene.in_row(), tag + "151de begins the row")
		await frames(2)
		expect(scene.avatar.z_index > scene.get_node("Foreground").z_index, tag + "in the row he walks in front of the double lines")
		var de: Dictionary = scene.stage("151de")
		expect(scene.max_x() < scene.origin("151de").x + de.wall_right, tag + "the row ends on the right at 151de's right wall")
		scene.walk_then(scene.origin("152").x + 300.0)
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		var before: float = scene.camera.position.x
		scene._update_camera(1.0)
		expect(scene.camera.position.x < before - 10.0 and not scene._changing, tag + "the camera follows him along the row into 152")
		if OS.is_debug_build():
			press(KEY_UP)
			expect(scene.in_row(), tag + "debug Up leaves horizontal travel in 152 alone")
		scene.walk_then(100000.0)
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		expect(is_equal_approx(scene.avatar.position.x, scene.max_x()), tag + "he can walk back to 151de")
		scene._update_camera(1.0)
		var view: Rect2 = scene.SCROLL_CAMERA.visible_rect(scene.camera, Vector2(dimensions))
		expect(view.end.x <= scene.level.view_right + 0.5, tag + "the camera stops at the row's right double line")
		var actions: Array = scene.playtest_actions()
		expect(actions.slice(0, 5).all(func(a): return a[0].begins_with("Setup: stand in ")) and actions.slice(5).all(func(a): return a[0].begins_with("Setup: ") or a[0].begins_with("Complete ") or a[0].begins_with("Tutorial: ")), tag + "one setup action per vignette, then the lesson actions")
		actions[4][1].call()
		expect(scene.in_row() and scene.avatar.position.x > scene.origin("154").x and scene.avatar.position.x < scene.origin("152").x, tag + "Setup: stand in 154 puts him in 154")
		actions[1][1].call()
		expect(scene.part == 1, tag + "Setup: stand in 151c puts him in the column")
		for label in ["Complete beards", "Complete balance", "Complete turn"]:
			act(scene, label)
		actions[4][1].call()
		walk_left(scene)
		expect(not scene.playtest_is_finishing(), tag + "154's left wall is only a wall")
		act(scene, "Complete jar")
		expect(scene.playtest_is_finishing() and not scene.avatar.keys, tag + "the last lesson starts the ending")
		await create_timer(scene.ENDING_WAIT + 0.1).timeout
		for i in 200:
			scene.avatar._process(0.05)
		await frames(2)
		expect(is_equal_approx(scene.avatar.position.x, scene.bier_head_x()) and scene._light.rect.visible,
			tag + "he walks to the head of 154's bier and the sun shines")
		await create_timer(scene.LIGHT_FLOOD.RAYS / 2.0).timeout
		var points: Dictionary = scene._sun_points()
		expect(points.sun_b.y > points.sun_a.y + 10.0, tag + "the light runs down the rays from the disc")
		await create_timer(scene.LIGHT_FLOOD.RAYS / 2.0 + scene.LIGHT_FLOOD.FLOOD + 0.1).timeout
		expect(is_equal_approx(scene._light.rect.material.get_shader_parameter("flood"), 1.0), tag + "the light floods the screen")
		scene.queue_free()
		await frames(2)
	if failures.is_empty():
		print("PROLOGUE REGRESSIONS OK")
	else:
		print("FAILURES: ", failures)
	quit(0 if failures.is_empty() else 1)


## The lessons, each on a fresh scene: the swap, the mummy's journal entry, the beards, the balance, the turn, and the gates.
func lessons(tag: String) -> void:
	var balance_script = load("res://scripts/prologue/balance.gd")
	var scene = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	var left: Sprite2D = scene.figures["spell151ab_mummy_left"]
	var right: Sprite2D = scene.figures["spell151ab_mummy_right"]
	var start_left := left.position
	var home_left: Vector2 = left.get_meta("solved_position")
	var home_right: Vector2 = right.get_meta("solved_position")
	expect(left.position.x > right.position.x, tag + "the 151ab mummies start on the wrong sides")
	scene.record("spell151ab_mummy_left")
	expect(scene.hud._text == scene._descriptions.text("spell151ab_mummy_left", "wrong_sides"), tag + "a click on a 151ab mummy notes they face away from each other")
	# a drop away from the other mummy sends it back
	scene._press("spell151ab_mummy_left", left.global_position)
	scene._drag_motion(left.global_position + Vector2(0, -60))
	scene._drag_release(left.global_position + Vector2(0, -300))
	await create_timer(0.4).timeout
	expect(not scene.swap_done and left.position.is_equal_approx(start_left), tag + "a mummy dropped away from the other slides back")
	# a drop on the other mummy swaps them into their places and locks them
	scene._press("spell151ab_mummy_left", left.global_position)
	scene._drag_motion(left.global_position + Vector2(0, -60))
	scene._drag_release(right.global_position)
	expect(scene.swap_done and left.position.is_equal_approx(home_left) and right.position.is_equal_approx(home_right),
		tag + "dropped on the other, the mummies swap into their places")
	expect(scene._pieces["spell151ab_mummy_left"].locked_in_place and scene._pieces["spell151ab_mummy_right"].locked_in_place,
		tag + "the right places lock")
	expect("prologue.swap" in scene.journal, tag + "the swap enters the journal")
	scene.record("spell151ab_mummy_left")
	expect(scene.hud._text == scene._descriptions.text("spell151ab_mummy_left"), tag + "once swapped, a mummy reads as drawn")
	act(scene, "Complete swap")
	expect(scene.journal.count("prologue.swap") == 1, tag + "Complete swap after the swap is repeat-safe")
	# the 151c mummy's click records the mummy and the bier
	scene.record("spell151c_mummy")
	expect(scene.mummy_done and scene.journal.count("prologue.mummy") == 1 and "spell151c_bier" not in scene.journal,
		tag + "the 151c mummy's click adds one journal card")
	# beards: one at a time in hand; a drop away sends it back; on its own mummy's head it is put on
	var bl := "spell151de_mummy_left_beard"
	var br := "spell151de_mummy_right_beard"
	var beard: Sprite2D = scene.figures[bl]
	scene.record("spell151de_mummy_right")
	expect(scene.hud._text == scene._descriptions.text("spell151de_mummy_right", "no_beard"), tag + "a still mummy without its beard looks off")
	scene.record(bl)
	expect(scene._carried == [bl] and scene._pieces[bl].state == MoveableObject.State.WORN, tag + "a beard clicked is taken into his hand")
	scene.record(br)
	expect(scene._carried == [bl, br] and scene._pieces[br].state == MoveableObject.State.WORN, tag + "he may hold both beards at once")
	expect(scene.hud._text == scene.PUZZLES.text("prologue.beards", "feedback", "both"), tag + "taking the second beard says both are in his hand")
	scene.record("spell152_water_jar")
	expect(scene._carried == [bl, br] and scene.hud._text == scene.PUZZLES.text("prologue.jar", "feedback", "hands_full"),
		tag + "with beards in his hand he cannot take the jar")
	scene._pieces[bl].follow()
	scene._press(bl, beard.global_position)
	scene._drag_motion(beard.global_position + Vector2(0, -80))
	scene._drag_release(beard.global_position + Vector2(0, -300))
	expect(scene._carried == [bl, br] and scene._pieces[bl].state == MoveableObject.State.WORN and not scene._pieces[bl].locked_in_place,
		tag + "a beard dropped away from its mummy goes back into his hand")
	scene._pieces[bl].follow()
	scene._press(bl, beard.global_position)
	scene._drag_motion(beard.global_position + Vector2(0, -80))
	scene._drag_release(scene._head("spell151de_mummy_left").get_center())
	var drawn: Vector2 = beard.get_meta("solved_position") - scene._pivot.position
	expect(scene._pieces[bl].locked_in_place and scene._carried == [br] and beard.position.distance_to(drawn) < 0.5 and beard.get_parent() == scene._pivot,
		tag + "a beard dropped on its mummy's head is put on, where it is drawn, and sways with it")
	expect(scene._pick(beard.global_position) == "spell151de_mummy_left" and beard in scene.drawings("spell151de_mummy_left"),
		tag + "a beard put on is picked and glows as its mummy")
	expect(not scene.beards_done, tag + "one beard does not finish the beards lesson")
	scene.record(br)
	scene._pieces[br].follow()
	var grip: Vector2 = scene.figures[br].global_position
	scene._press(br, grip)
	scene._drag_motion(grip + Vector2(0, -80))
	scene._drag_release(scene._head("spell151de_mummy_right").get_center())
	expect(scene.beards_done, tag + "both beards put on finish the beards lesson")
	scene.record("spell151de_mummy_right")
	expect(scene.hud._text == scene._descriptions.text("spell151de_mummy_right"), tag + "with its beard on, a mummy reads as drawn")
	# the balance: the left mummy wobbles; clicking it (not Anubis) starts the game; the camera holds; space pushes;
	# Esc leaves; falls lose; steady wins
	scene.place("151de")
	scene._wobble_time = 0.0
	for i in 20:
		scene._process(0.02)
	expect(absf(scene._pivot.rotation) > 0.01, tag + "the leaning mummy wobbles before the game")
	scene.record("spell151de_anubis")
	expect(not scene._minigame, tag + "Anubis does not start the balance")
	scene.record("spell151de_mummy_left")
	expect(scene._minigame and not scene.avatar.keys and not scene.balance_done, tag + "the wobbling mummy starts the balance")
	var space := InputEventKey.new()
	space.keycode = KEY_SPACE
	space.pressed = true
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	scene._balance.speed = 0.0
	scene._balance_input(space)
	expect(is_equal_approx(scene._balance.speed, balance_script.KICK), tag + "a press of space pushes the mummy toward Anubis")
	scene._balance.angle = 0.0
	await create_timer(scene.REFOCUS + 0.2).timeout
	var held: Vector2 = scene.camera.position
	scene.avatar.position.x += 400.0
	scene._update_camera(1.0)
	expect(scene.camera.position.is_equal_approx(held), tag + "the camera holds during the balance")
	scene._balance_input(escape)
	await frames(2)
	expect(not scene._minigame and scene.avatar.keys and not scene.balance_done, tag + "Esc leaves the balance without winning")
	for outcome in ["back", "forward"]:
		scene.record("spell151de_mummy_left")
		scene._balance.angle = balance_script.FALL_BACK - 0.5 if outcome == "back" else balance_script.FALL_FORWARD + 0.5
		await frames(3)
		expect(not scene._minigame and not scene.balance_done and scene._fall.is_running(), tag + "leaning too far " + outcome + " falls and loses")
		scene.record("spell151de_mummy_left")
		expect(not scene._minigame, tag + "a fallen mummy cannot be played until it is up")
		await create_timer(scene.FALL_TIME + 0.16 + scene.FALLEN_REST + scene.RISE + 0.1).timeout
	scene.record("spell151de_mummy_left")
	var steps := 0
	var last := -1.0
	while scene._minigame and steps < 4000:
		var b = scene._balance
		if b.angle + 0.5 * b.speed < -2.0 and b.speed < 2.0 and steps * 0.02 - last > 0.15:
			b.push()
			last = steps * 0.02
		scene._process(0.02)
		steps += 1
	expect(scene.balance_done and not scene._minigame, tag + "keeping it steady wins the balance")
	scene.record("spell151de_mummy_left")
	expect(not scene._minigame and scene.hud._text == scene._descriptions.text("spell151de_mummy_left"),
		tag + "once steady, the mummy with its beard reads as drawn")
	# the turn: a short drag leaves the mummy as it was; past halfway it turns as drawn
	scene.reset()
	var mummy: Sprite2D = scene.figures["spell154_mummy"]
	expect(mummy.scale.x < 0.0, tag + "the 154 mummy starts mirrored")
	var c := mummy.global_position
	scene._press("spell154_mummy", c)
	scene._drag_motion(c + Vector2(20, 0))
	scene._drag_release(c + Vector2(20, 0))
	expect(mummy.scale.x < 0.0 and not scene.turn_done, tag + "a short drag leaves the mummy as it was")
	scene._press("spell154_mummy", c)
	scene._drag_motion(c + Vector2(400, 0))
	scene._drag_release(c + Vector2(400, 0))
	expect(mummy.scale.x == 1.0 and scene.turn_done, tag + "a drag past halfway turns the mummy as drawn")
	# the jar: taken from under the second Anubis; put back in the woman's hands restores the stream
	var jar_id := "spell152_water_jar"
	var jar: Sprite2D = scene.figures[jar_id]
	var stream: Sprite2D = scene.figures["spell152_stream"]
	scene.reset()
	scene.place("151de")
	expect(not stream.visible and not scene.jar_done, tag + "the stream is dry until the jar is back")
	scene.record(jar_id)
	expect(scene._carried == [jar_id] and scene._pieces[jar_id].state == MoveableObject.State.WORN, tag + "the jar is taken into his hand")
	scene._pieces[jar_id].follow()
	var jar_grip: Vector2 = jar.global_position
	scene._press(jar_id, jar_grip)
	scene._drag_motion(jar_grip + Vector2(0, -80))
	scene._drag_release(jar_grip + Vector2(0, -300))
	expect(scene._carried == [jar_id] and not scene.jar_done, tag + "the jar dropped away from her hands goes back into his hand")
	scene._pieces[jar_id].follow()
	scene._press(jar_id, jar.global_position)
	scene._drag_motion(jar.global_position + Vector2(0, -80))
	scene._drag_release(jar.get_meta("solved_position"))
	expect(scene.jar_done and jar.position.is_equal_approx(jar.get_meta("solved_position")),
		tag + "the jar put back in her hands is locked there")
	var top: float = (stream.global_transform * stream.get_rect()).position.y
	await create_timer(scene.STREAM.RUN * 0.5).timeout
	expect(stream.visible and stream.region_rect.size.y < stream.texture.get_height() and absf((stream.global_transform * stream.get_rect()).position.y - top) < 0.5,
		tag + "the stream runs out from the jar, its top where it is drawn")
	await create_timer(scene.STREAM.RUN * 0.5 + 0.2).timeout
	expect(is_equal_approx(stream.region_rect.size.y, stream.texture.get_height()), tag + "the stream runs all the way to his hand")
	expect(scene._pick(jar.global_position) == "spell152_kneeling_woman", tag + "the jar in her hands is picked as the woman")
	# the gates: a column vignette waits for its lesson; the row waits for all of them
	scene.reset()
	scene.place("151ab")
	expect(not scene.stage_done(), tag + "151ab waits for its swap")
	scene.place("151c")
	expect(not scene.stage_done(), tag + "151c waits for its mummy")
	scene.place("151de")
	expect(not scene.stage_done(), tag + "the row waits for every lesson")
	scene.queue_free()
	await frames(2)
	paused = false


## The Hint button: Find first, then the lesson's ladder; the nearest unfinished lesson; the lesson in hand; the balance.
func hints(tag: String) -> void:
	var scene = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	var more: String = scene.PUZZLES.MORE_HINTS
	var swap: Dictionary = scene.PUZZLES.new().data.puzzles["prologue.swap"].hints
	scene.hint()
	expect(scene.hud._text == swap.find.default + more, tag + "the first Hint at 151ab says where the swap is")
	scene.hint()
	expect(scene.hud._text == swap.phases.swap[0].text + more, tag + "the next Hint is the ladder's first line")
	scene.hint()
	scene.hint()
	expect(scene.hud._text == swap.phases.swap[2].text, tag + "the ladder ends on its last line, with no more-hints suffix")
	scene.hint()
	expect(scene.hud._text == swap.phases.swap[2].text, tag + "the last line repeats")
	scene.place("151c")
	scene.hint()
	expect(scene.hud._text == scene.PUZZLES.new().data.puzzles["prologue.mummy"].hints.find.default + more, tag + "at 151c Hint finds the mummy")
	scene.place("151de")
	var beards: Dictionary = scene.PUZZLES.new().data.puzzles["prologue.beards"].hints
	scene.record("spell151de_mummy_left_beard")
	scene.hint()
	expect(scene.hud._text == beards.phases.beards[0].text + more, tag + "with a beard in his hand Hint climbs the beards' ladder")
	scene.record("spell151de_mummy_right_beard")
	scene._balance_begin()
	var balance: Dictionary = scene.PUZZLES.new().data.puzzles["prologue.balance"].hints
	scene.hint()
	expect(scene.hud._text == balance.phases.balance[0].text + more, tag + "while the balance is on, Hint is the balance's")
	scene.queue_free()
	await frames(2)


## The tutorial: it points at the line, then the Hint button (forced), then the sprint on the row; the T menu turns it off.
func tutorial(tag: String) -> void:
	root.get_node("Scroll").tutorial = true
	var scene = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	var tutorial = scene._tutorial
	var hud = scene.hud
	expect(tutorial.step == "walk" and hud._text == scene.PUZZLES.message("prologue.tutorial.walk") and hud.is_focused() and not hud._forced,
		tag + "the tutorial begins with the walk, the line ringed and nothing forced")
	hud.dismiss_intro()
	scene.avatar.set_process(false)
	scene.avatar.position.x -= 150.0
	await frames(2)
	expect(tutorial.step == "read" and hud._text == scene.PUZZLES.message("prologue.tutorial.read"), tag + "he has walked: the next step says to read a figure")
	scene.record("spell151ab_mummy_left")
	await frames(2)
	expect(tutorial.step == "pause" and not hud.is_focused(), tag + "a figure read: the description is left on the strip")
	tutorial._process(tutorial.READ_PAUSE + 0.1)
	await frames(2)
	expect(tutorial.step == "hint" and hud._forced and hud.is_blocking() and root.get_tree().paused and hud._text == scene.PUZZLES.message("prologue.tutorial.hint"),
		tag + "then the Hint step stops the game and says to press hint")
	var hole: Rect2 = hud._hint_box.get_global_rect().grow(hud.FOCUS_PAD)
	expect(hud._focus_dims.size() == 4 and hud._focus_dims.all(func(d): return not Rect2(d.position, d.size).intersects(hole)),
		tag + "the dimmed screen leaves a hole round the Hint button")
	var line: Rect2 = hud._say.get_global_rect()
	expect(hud._focus_dims.all(func(d): return not Rect2(d.position, d.size).intersects(line)), tag + "and leaves what the line says readable")
	expect(hud._focus_ring.position.is_equal_approx(hole.position) and hud._focus_ring.size.is_equal_approx(hole.size), tag + "the ring stands round the Hint button")
	hud._hint()
	await frames(2)
	expect(tutorial.step == "" and not hud.is_focused() and not hud.is_blocking() and not root.get_tree().paused,
		tag + "pressing Hint ends the forced step and gives the game back")
	expect(hud._text.begins_with(scene.PUZZLES.new().data.puzzles["prologue.swap"].hints.find.default), tag + "the press gave 151ab's Find line")
	act(scene, "Tutorial: on")
	expect(not root.get_node("Scroll").tutorial and tutorial.step == "" and not hud.is_focused(), tag + "the T menu turns the tutorial off")
	act(scene, "Tutorial: off")
	expect(root.get_node("Scroll").tutorial and tutorial.step == "walk" and hud.is_focused(), tag + "and on again, from the walk")
	scene.place("151de")
	await frames(3)
	expect(tutorial.step == "sprint" and hud._text == scene.PUZZLES.message("prologue.tutorial.sprint") and not hud._forced,
		tag + "on the row the tutorial offers the sprint, unforced")
	scene.avatar.sprinted = true
	await frames(2)
	expect(tutorial.step == "" and not hud.is_focused(), tag + "he has sprinted: the sprint step is done")
	scene.queue_free()
	await frames(2)
	root.get_node("Scroll").tutorial = false
