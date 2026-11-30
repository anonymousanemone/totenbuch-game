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
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600)]:
		root.size = dimensions
		var tag := "prologue %dx%d " % [dimensions.x, dimensions.y]
		await lessons(tag)   # first: the walk below ends the prologue, which leaves the tree paused
		var scene = load("res://scenes/prologue.tscn").instantiate()
		var authored: Array = scene.get_node("Figures").find_children("*", "Sprite2D", true, false)
		root.add_child(scene)
		await frames(8)
		expect(scene.figures.size() == scene._descriptions.entries.size() and scene.figures.size() == authored.size(), tag + "every registry entry is a saved sprite")
		expect(scene.get_node("Hitboxes").get_child_count() == scene.figures.size(), tag + "every figure has a hitbox")
		expect(scene.get_node("Foreground").z_index > scene.avatar.z_index, tag + "the frames' rules lie over the avatar")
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
		expect(actions.slice(0, 5).all(func(a): return a[0].begins_with("Setup: stand in ")) and actions.slice(5).all(func(a): return a[0].begins_with("Setup: ") or a[0].begins_with("Complete ")), tag + "one setup action per vignette, then the lesson actions")
		actions[4][1].call()
		expect(scene.in_row() and scene.avatar.position.x > scene.origin("154").x and scene.avatar.position.x < scene.origin("152").x, tag + "Setup: stand in 154 puts him in 154")
		actions[1][1].call()
		expect(scene.part == 1, tag + "Setup: stand in 151c puts him in the column")
		for label in ["Complete beards", "Complete balance", "Complete turn", "Complete jar", "Complete sun ray"]:
			act(scene, label)
		actions[4][1].call()
		walk_left(scene)
		expect(scene.playtest_is_finishing(), tag + "154's left wall ends the prologue")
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
	scene.record(bl)
	expect(scene._carried == bl and scene._pieces[bl].state == MoveableObject.State.WORN, tag + "a beard clicked is taken into his hand")
	scene.record(br)
	expect(scene._carried == bl and scene._pieces[br].state == MoveableObject.State.WORLD, tag + "he holds one beard at a time")
	scene._pieces[bl].follow()
	scene._press(bl, beard.global_position)
	scene._drag_motion(beard.global_position + Vector2(0, -80))
	scene._drag_release(beard.global_position + Vector2(0, -300))
	expect(scene._carried == bl and scene._pieces[bl].state == MoveableObject.State.WORN and not scene._pieces[bl].locked_in_place,
		tag + "a beard dropped away from its mummy goes back into his hand")
	scene._pieces[bl].follow()
	scene._press(bl, beard.global_position)
	scene._drag_motion(beard.global_position + Vector2(0, -80))
	scene._drag_release(scene._head("spell151de_mummy_left").get_center())
	expect(scene._pieces[bl].locked_in_place and scene._carried == "" and beard.position.is_equal_approx(beard.get_meta("solved_position")),
		tag + "a beard dropped on its mummy's head is put on, where it is drawn")
	expect(not scene.beards_done, tag + "one beard does not finish the beards lesson")
	scene.record(br)
	scene._pieces[br].follow()
	var grip: Vector2 = scene.figures[br].global_position
	scene._press(br, grip)
	scene._drag_motion(grip + Vector2(0, -80))
	scene._drag_release(scene._head("spell151de_mummy_right").get_center())
	expect(scene.beards_done, tag + "both beards put on finish the beards lesson")
	# the balance: the second Anubis starts it; the camera holds; space pushes; Esc leaves; falls lose; steady wins
	scene.place("151de")
	scene.record("spell151de_anubis")
	expect(scene._minigame and not scene.avatar.keys and not scene.balance_done, tag + "the second Anubis starts the balance")
	var space := InputEventKey.new()
	space.keycode = KEY_SPACE
	space.pressed = true
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	scene._balance.angle = -10.0
	scene._balance_input(space)
	expect(is_equal_approx(scene._balance.angle, -10.0 + balance_script.PUSH), tag + "a press of space pushes the mummy toward upright")
	scene._balance.angle = 0.0
	await create_timer(scene.REFOCUS + 0.2).timeout
	var held: Vector2 = scene.camera.position
	scene.avatar.position.x += 400.0
	scene._update_camera(1.0)
	expect(scene.camera.position.is_equal_approx(held), tag + "the camera holds during the balance")
	scene._balance_input(escape)
	await frames(2)
	expect(not scene._minigame and scene.avatar.keys and not scene.balance_done, tag + "Esc leaves the balance without winning")
	scene.record("spell151de_anubis")
	scene._balance.angle = balance_script.FALL_BACK - 0.5
	await frames(2)
	expect(not scene._minigame and not scene.balance_done, tag + "leaning past the back limit falls and loses")
	scene.record("spell151de_anubis")
	scene._balance_input(space)
	await frames(2)
	expect(not scene._minigame and not scene.balance_done, tag + "too much push tips it past upright, and it falls forward")
	scene.record("spell151de_anubis")
	var steps := 0
	while scene._minigame and steps < 4000:
		if scene._balance.angle < -2.0:
			scene._balance.push()
		scene._process(0.02)
		steps += 1
	expect(scene.balance_done and not scene._minigame, tag + "holding it steady wins the balance")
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
	expect(scene._carried == jar_id and scene._pieces[jar_id].state == MoveableObject.State.WORN, tag + "the jar is taken into his hand")
	scene._pieces[jar_id].follow()
	var jar_grip: Vector2 = jar.global_position
	scene._press(jar_id, jar_grip)
	scene._drag_motion(jar_grip + Vector2(0, -80))
	scene._drag_release(jar_grip + Vector2(0, -300))
	expect(scene._carried == jar_id and not scene.jar_done, tag + "the jar dropped away from her hands goes back into his hand")
	scene._pieces[jar_id].follow()
	scene._press(jar_id, jar.global_position)
	scene._drag_motion(jar.global_position + Vector2(0, -80))
	scene._drag_release(jar.get_meta("solved_position"))
	expect(scene.jar_done and stream.visible and jar.position.is_equal_approx(jar.get_meta("solved_position")),
		tag + "the jar put back in her hands restores the stream")
	await create_timer(scene.STREAM_TIME + 0.2).timeout
	expect(is_equal_approx(stream.material.get_shader_parameter("reveal"), 1.0), tag + "the stream runs down the scroll")
	# the sun ray: tucked by the disc until the turn; then dragged down to touch the mummy and lock; short drops slide back
	scene.place("154")
	var ray: Sprite2D = scene.figures["spell154_sun_ray"]
	var tucked := ray.position
	expect(not scene._press("spell154_sun_ray", ray.global_position), tag + "the sun ray cannot be dragged before the turn")
	act(scene, "Complete turn")
	scene._press("spell154_sun_ray", ray.global_position)
	scene._drag_motion(ray.global_position + Vector2(0, 40))
	scene._drag_release(ray.global_position + Vector2(0, 40))
	await create_timer(0.4).timeout
	expect(not scene.sun_done and ray.position.is_equal_approx(tucked), tag + "a short drop slides the sun ray back up")
	scene._press("spell154_sun_ray", ray.global_position)
	scene._drag_motion(ray.global_position + Vector2(0, 300))
	scene._drag_release(ray.global_position + Vector2(0, 300))
	expect(scene.sun_done and ray.position.is_equal_approx(ray.get_meta("solved_position")), tag + "dragged down to touch the mummy, the sun ray locks")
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
