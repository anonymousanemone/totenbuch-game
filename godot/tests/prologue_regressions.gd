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


## The balance has begun: waits for the camera and the picture of the screen sweep, then he walks round to his place.
## It waits there for [enter], which is pressed unless `begin` is false.
func walk_round(scene, begin := true) -> void:
	for i in 600:
		if scene.avatar.is_walking() or scene._balance_phase != "enter":
			break
		await process_frame
	for i in 80:
		scene.avatar._process(0.1)
	await frames(2)
	if begin and scene._balance_wait:
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.pressed = true
		scene._balance_input(enter)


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
		await tutorial_off(tag)
		await balance_sweep(tag)
		await notes(tag)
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
		# the row's double lines that slide away are a sprite of their own over the strips, which hold none of their ink
		var lines: Sprite2D = scene.get_node("Strip/MoveableVert")
		var drawn: Dictionary = scene.level.moveable_vert.source_rect
		var lines_image := lines.texture.get_image()
		expect(lines.position == Vector2(drawn.x, drawn.y) - Vector2(scene.level.origin[0], scene.level.origin[1])
				and lines.texture.get_size() == Vector2(drawn.w, drawn.h),
			tag + "the moveable lines lie over the strips where they were drawn")
		var apart := true
		var inked := 0
		for key: String in scene.level.order:
			var strip: Sprite2D = scene.get_node("Strip/Strip" + key)
			var strip_image := strip.texture.get_image()
			for y in range(0, lines_image.get_height(), 4):
				for x in range(0, lines_image.get_width(), 2):
					if lines_image.get_pixel(x, y).a < 0.5:
						continue
					var at := Vector2i((lines.global_position + Vector2(x, y) - strip.global_position))
					if at.x < 0 or at.y < 0 or at.x >= strip_image.get_width() or at.y >= strip_image.get_height():
						continue
					inked += 1
					apart = apart and strip_image.get_pixel(at.x, at.y).a == 0.0
		expect(inked > 100 and apart, tag + "no strip holds the ink of the moveable lines")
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
				var pick_id: String = "spell151de_anubis" if id == scene.SHRINE else scene.BALLS.get(id, id)   # a part is picked as its whole
				var image: Image = sprite.texture.get_image()
				var found := false
				for y in range(0, image.get_height(), 3):
					for x in range(0, image.get_width(), 3):
						if image.get_pixel(x, y).a > 0.5 and scene._pick(sprite.to_global(sprite.get_rect().position + Vector2(x, y))) == pick_id:
							found = true
							break
					if found:
						break
				if not found:
					missed.append(id)
			expect(missed.is_empty(), tag + "every figure and caption has its hotspot: %s" % [missed])
			for caption in ["spell151c_caption_nephthys", "spell151c_caption", "spell151c_caption_isis"]:
				var picked: String = scene._pick(scene._descriptions.box(caption).get_center())
				expect(picked == caption, tag + "151c selects its caption column separately: " + caption)
				scene.record(picked if picked == caption else caption)
				expect(scene.hud._text == scene._descriptions.text(caption), tag + "151c reads only that caption's line")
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
		expect(not scene.playtest_is_finishing(), tag + "the ending waits for the bowl even after the jar is back")
		act(scene, "Complete bowl")
		expect(scene.playtest_is_finishing() and not scene.avatar.keys, tag + "the last lesson starts the ending")
		await create_timer(scene.ENDING_WAIT + 0.1).timeout
		for i in 200:
			scene.avatar._process(0.05)
		await frames(2)
		expect(is_equal_approx(scene.avatar.position.x, scene.bier_head_x()), tag + "he walks to the head of 154's bier")
		var ending_rays: Array = scene.drawings(scene.RAY)
		expect(ending_rays.all(func(ray): return ray.visible and ray.material is ShaderMaterial and ray.material.shader == scene.RAY_REVEAL) and not scene._light.rect.visible,
			tag + "the rays start to show, from the top down, before the light")
		await create_timer(scene.RAY_REVEAL_TIME + 0.15).timeout
		expect(ending_rays.all(func(ray): return ray.visible and ray.material == null) and scene._light.rect.visible,
			tag + "the rays are opaque, then the sun shines")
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
	expect(scene.hud._text == scene._descriptions.text("spell151c_mummy"), tag + "and its first click says only its description")
	# beards: one at a time in hand; a drop away sends it back; on its own mummy's head it is put on
	var bl := "spell151de_mummy_left_beard"
	var br := "spell151de_mummy_right_beard"
	var beard: Sprite2D = scene.figures[bl]
	scene.record("spell151de_mummy_right")
	expect(scene._minigame and scene._balance_phase == "enter", tag + "a mummiform can be played without its beard put back")
	scene._end_minigame()
	scene.avatar.keys = true
	scene.balance_done = true
	scene.record("spell151de_mummy_right")
	expect(scene.hud._text == scene._descriptions.text("spell151de_mummy_right", "no_beard"), tag + "once the balance is steady, a mummy without its beard looks off")
	scene.balance_done = false
	scene.record(bl)
	expect(scene._carried == [bl] and scene._pieces[bl].state == MoveableObject.State.WORN, tag + "a beard clicked is taken into his hand")
	expect(scene.hud._text == scene.PUZZLES.text("prologue.beards", "feedback", "pick_first"), tag + "picking up the first beard says what he finds")
	scene.record(br)
	expect(scene._carried == [bl, br] and scene._pieces[br].state == MoveableObject.State.WORN, tag + "he may hold both beards at once")
	expect(scene.hud._text == scene.PUZZLES.text("prologue.beards", "feedback", "pick_second"), tag + "picking up the second says he picks up another")
	scene.record("spell152_water_jar")
	scene.record("spell152_bowl")
	expect(scene.hud._text == scene.PUZZLES.message("interaction.pick_up") % "a plate of offerings" and scene.hud._tag_label.text == scene._descriptions.entries["spell152_bowl"].name,
		tag + "picking up the offerings says so, under the offerings' own tag")
	scene.record("spell152_bowl")
	expect(scene.hud._text == scene._descriptions.text("spell152_bowl") and scene._carried.count("spell152_bowl") == 1,
		tag + "clicking the offerings while carrying them reads their description")
	expect(scene._carried == [bl, br, "spell152_water_jar", "spell152_bowl"], tag + "he can carry both beards, the jar and the bowl at once")
	for id in scene._carried:
		scene._pieces[id].follow()
		var pose: Transform2D = scene.CARRY_POSES[id]
		var drawn: Transform2D = scene.avatar.carrying_transform() * pose
		expect(scene.figures[id].global_transform.is_equal_approx(drawn), tag + id + " sits on his body at its carry pose")
	for id in ["spell152_water_jar", "spell152_bowl"]:
		scene._carried.erase(id)
		scene._pieces[id].reset()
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
	scene._set_hover("spell151de_mummy_left")
	expect(scene._glows.size() == 1 and scene._glows[0].get_parent() == scene.figures["spell151de_mummy_left"]
		and (scene._glows[0].material as ShaderMaterial).get_shader_parameter("extra_size").x > 0.0,
		tag + "a beard put on glows as one with its mummy: one glow that holds both drawings, not two stacked")
	scene._set_hover("")
	expect(not scene.beards_done, tag + "one beard does not finish the beards lesson")
	scene.record(br)
	scene._pieces[br].follow()
	var grip: Vector2 = scene.figures[br].global_position
	scene._press(br, grip)
	scene._drag_motion(grip + Vector2(0, -80))
	scene._drag_release(scene._head("spell151de_mummy_right").get_center())
	expect(scene.beards_done, tag + "both beards put on finish the beards lesson")
	# the balance (a reflex game): both mummiforms rock; clicking either (not Anubis) with both beards on opens the picture out
	# to the left and sends him behind the left one, then the game starts; the camera holds; presses take turns left, right;
	# a miss or a wait makes the one whose turn it is fall; Esc leaves; six good presses win
	scene.place("151de")
	scene._wobble_time = 0.0
	for i in 20:
		scene._process(0.02)
	var right_pivot: Node2D = scene._pivots[scene.RIGHT_MUMMY]
	expect(absf(scene._pivot.rotation) > 0.01 and absf(right_pivot.rotation) > 0.01, tag + "both mummiforms rock before the game")
	expect(scene.figures[scene.RIGHT_MUMMY].get_parent() == right_pivot and scene._pieces["spell151de_mummy_right_beard"].to_loc_parent == right_pivot,
		tag + "the right one and its beard rock about its feet")
	scene.record("spell151de_anubis")
	expect(not scene._minigame, tag + "Anubis does not start the balance")
	var lines_at: Vector2 = scene._descriptions.sprite_bounds(scene._shrine_lines).get_center()
	expect(scene._shrine_lines.get_meta("registry_id") == scene.SHRINE and scene._pick(lines_at) == scene.ANUBIS and scene.drawings(scene.SHRINE).size() == 2,
		tag + "the shrine's lines are part of the shrine: one registry entry, picked as Anubis")
	scene._set_hover(scene.ANUBIS)
	expect(scene._glows.size() == 1 and (scene._glows[0].material as ShaderMaterial).get_shader_parameter("extra_b_size").x > 0.0,
		tag + "Anubis, his shrine and its lines glow as one")
	scene._set_hover("")
	var space := InputEventKey.new()
	space.keycode = KEY_SPACE
	space.pressed = true
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	var min_before: float = scene.min_x()
	scene.record(scene.RIGHT_MUMMY)
	expect(scene._minigame and scene._balance_phase == "enter" and not scene.avatar.keys and not scene.balance_done and scene._push_goal == scene.PUSH,
		tag + "clicking the right mummiform starts the balance: the line goes out and he goes behind the left one")
	expect(scene.min_x() == min_before - scene.PUSH, tag + "and he may walk as far left as the line has gone")
	await create_timer(scene.PUSH_TIME + 0.4).timeout
	expect(is_equal_approx(scene._push_amount, scene.PUSH) and scene._push_line.visible, tag + "the picture left of the double line has swept out")
	await walk_round(scene)
	var left_edge: float = scene._pivot.global_position.x - scene.figures[scene.LEANING].texture.get_width() / 2.0
	expect(scene._balance_phase == "play" and scene.avatar.position.x < left_edge and scene.avatar.facing == 1 and scene._bar.visible,
		tag + "he stands left of the left mummiform, facing Anubis, and the bar is up")
	var shrine_lines: Sprite2D = scene._shrine_lines
	var bar_area := Rect2(scene._bar.global_position - scene._bar.size / 2.0, scene._bar.size)
	var shrine_body: Sprite2D = scene.figures["spell151de_shrine"]
	expect(scene._bar.get_parent() == shrine_body.get_parent() and scene._bar.get_index() < shrine_body.get_index() and scene._bar.z_index == shrine_body.z_index,
		tag + "the bar is drawn behind the shrine's ink, so its frame is not cut off by it")
	expect(not shrine_lines.visible and scene._descriptions.sprite_bounds(shrine_lines).encloses(bar_area),
		tag + "the shrine's front lines are gone and the bar stands in the blank area they leave")
	expect(scene._balance.mummy() == 0 and is_instance_valid(scene._balance_glow) and scene._balance_glow.get_parent() == scene.figures[scene.LEANING],
		tag + "it is the left one's turn, and it is lit")
	var held: Vector2 = scene.camera.position
	scene.avatar.position.x += 400.0
	scene._update_camera(1.0)
	expect(scene.camera.position.is_equal_approx(held), tag + "the camera holds during the balance")
	# the sizes of the coloured part: large, large, medium, medium, small, small; the turns left, right, left, right ...
	var b = scene._balance
	var seen: Array = []
	for round in 6:
		seen.append([b.mummy(), b.size()])
		scene._balance.idle_time = 3.0
		var loud: float = b.amplitude(b.mummy())
		b.line = b.band_center
		scene._balance_input(space)
		if round == 0:
			expect(b.amplitude(0) < loud and b.level[0] < b.START_LEVEL and b.level[1] == b.START_LEVEL, tag + "a good press calms the rocking of the one it was for")
		if round < 5:
			expect(b.outcome == "", tag + "a good press does not end the game")
	expect(seen == [[0, b.SIZES[0]], [1, b.SIZES[0]], [0, b.SIZES[1]], [1, b.SIZES[1]], [0, b.SIZES[2]], [1, b.SIZES[2]]], tag + "the turns alternate and the coloured part shrinks: %s" % [seen])
	await frames(3)
	expect(shrine_lines.visible, tag + "the shrine's lines are back when the game is over")
	expect(scene.balance_done and not scene._minigame, tag + "six good presses win the balance")
	await create_timer(0.4).timeout
	expect(absf(scene._pivot.rotation) < 0.01 and absf(right_pivot.rotation) < 0.01, tag + "and both mummiforms stand upright")
	expect(scene._push_goal == 0.0, tag + "and the line comes back")
	await create_timer(scene.PUSH_TIME + 0.2).timeout
	expect(not scene._push_line.visible, tag + "all the way")
	scene._reset_balance()
	await frames(2)
	# Esc leaves; a wrong press and a long wait make the one whose turn it is fall; a fallen one cannot be played until it is up
	for case in ["esc", "wrong", "idle"]:
		scene.record(scene.RIGHT_MUMMY if case == "wrong" else scene.LEANING)
		await walk_round(scene)
		expect(scene._balance_phase == "play", tag + case + ": the game is on")
		match case:
			"esc":
				scene._balance_input(escape)
				await frames(2)
				expect(not scene._minigame and scene.avatar.keys and not scene.balance_done and (scene._fall == null or not scene._fall.is_running()), tag + "Esc leaves the balance without winning or falling")
			"wrong":
				scene._balance.line = 0.0
				scene._balance.band_center = 0.9
				scene._balance_input(space)
				await frames(2)
				expect(not scene._minigame and not scene.balance_done and scene._fall.is_running() and scene._falling == scene._pivot,
					tag + "a press outside the coloured part makes the left mummiform (whose turn it is) fall")
				expect(scene.hud._text == scene.PUZZLES.text("prologue.balance", "feedback", "fell"), tag + "and says so")
				scene.record(scene.LEANING)
				expect(not scene._minigame, tag + "a fallen mummiform cannot be played until it is up")
				await create_timer(scene.FALL_TIME + 0.16 + scene.FALLEN_REST + scene.RISE + 0.1).timeout
			"idle":
				scene._balance.update(scene._balance.IDLE_LIMIT + 0.1)
				scene._process(0.02)
				await frames(2)
				expect(not scene._minigame and not scene.balance_done and scene._fall.is_running(), tag + "no press for %s s makes it fall too" % scene._balance.IDLE_LIMIT)
				await create_timer(scene.FALL_TIME + 0.16 + scene.FALLEN_REST + scene.RISE + 0.1).timeout
		await create_timer(scene.PUSH_TIME + 0.4).timeout
	scene._solve_balance()
	scene.record(scene.LEANING)
	expect(not scene._minigame and scene.hud._text == scene._descriptions.text("spell151de_mummy_left"),
		tag + "once steady, the mummiform with its beard reads as drawn")
	# the turn: a short drag leaves the mummy as it was; past halfway it turns as drawn
	scene.reset()
	var mummy: Sprite2D = scene.figures["spell154_mummy"]
	var rays: Array = scene.drawings(scene.RAY)
	expect(rays.size() == 2 and rays.all(func(ray): return ray.get_index() < mummy.get_index()),
		tag + "both rays share one hotspot and are behind the unturned mummy")
	expect(rays.all(func(ray): return not ray.visible and not scene._descriptions.hit(ray, ray.global_position)),
		tag + "and they are not drawn, or hit, until the ending")
	var material := mummy.material as ShaderMaterial
	expect(material != null and material.shader == scene.FIGURE_SHADER and material.get_shader_parameter("use_carry_mask"),
		tag + "the mummy's silhouette covers the rays")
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
	expect(rays.all(func(ray): return not ray.visible and ray.get_index() < mummy.get_index()),
		tag + "turning the mummy does not show them")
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
	scene.record(scene.WOMAN)
	expect(scene.hud._text == scene._descriptions.text(scene.WOMAN, "empty"), tag + "the woman with nothing returned is described with her hands empty")
	var bowl: Sprite2D = scene.figures[scene.BOWL]
	var under: Rect2 = scene._descriptions.sprite_bounds(scene.figures[scene.BIER])     # where the author puts it along the bier may change
	expect(bowl.position.x >= under.position.x and bowl.position.x <= under.end.x and bowl.position.y > under.get_center().y,
		tag + "the bowl starts on the floor below the lion bier")
	scene.record(scene.BOWL)
	expect(scene._carried.has(jar_id) and scene._carried.has(scene.BOWL), tag + "the bowl and jar can travel in the same hand")
	scene._pieces[jar_id].follow()
	scene._press(jar_id, jar.global_position)
	scene._drag_motion(jar.global_position + Vector2(0, -80))
	scene._drag_release(jar.get_meta("solved_position"))
	expect(scene.jar_done and jar.position.is_equal_approx(jar.get_meta("solved_position")),
		tag + "the jar put back in her hands is locked there")
	scene.record(scene.WOMAN)
	expect(scene.hud._text == scene._descriptions.text(scene.WOMAN, "jar"), tag + "with the jar back, she holds water up and one hand is still empty")
	scene._set_hover(scene.WOMAN)
	expect(scene._glows.size() == 1 and (scene._glows[0].material as ShaderMaterial).get_shader_parameter("extra_size").x > 0.0,
		tag + "the jar back in her hands glows as one with her, not stacked on her glow")
	var woman_glow: Sprite2D = scene._glows[0]
	var reach: float = (woman_glow.material as ShaderMaterial).get_shader_parameter("quad_pad")
	var quad: Rect2 = (scene.figures[scene.WOMAN].global_transform * scene.figures[scene.WOMAN].get_rect()).grow(reach)
	expect(quad.encloses(jar.global_transform * jar.get_rect()), tag + "and her glow covers the whole jar, its top included")
	scene._set_hover("")
	expect(not scene._poured and not stream.visible and scene._pick(stream.global_position) != "spell152_kneeling_woman",
		tag + "the jar alone does not start the water")
	expect(scene._pick(jar.global_position) == "spell152_kneeling_woman", tag + "the jar in her hands is picked as the woman")
	var top: float = (stream.global_transform * stream.get_rect()).position.y
	scene._pieces[scene.BOWL].follow()
	scene._press(scene.BOWL, bowl.global_position)
	scene._drag_motion(bowl.global_position + Vector2(0, -80))
	scene._drag_release(bowl.get_meta("solved_position"))
	expect(scene._poured and scene._pieces[scene.BOWL].locked_in_place and scene.drawings(scene.WOMAN).has(bowl) and scene.drawings(scene.WOMAN).has(stream),
		tag + "the bowl in her hand as well starts the water, and the bowl, jar and stream join the woman")
	var woman_sprite: Sprite2D = scene.figures["spell152_kneeling_woman"]
	var flashes := woman_sprite.get_children().filter(func(c): return c.has_meta("flash"))
	expect(flashes.size() == 1 and (flashes[0].material as ShaderMaterial).get_shader_parameter("extra_b_size").x > 0.0
		and not jar.get_children().any(func(c): return c.has_meta("flash")),
		tag + "the woman glows green when both are back, as one with the jar and bowl, not three stacked glows")
	await create_timer(scene.STREAM.RUN * 0.5).timeout
	expect(stream.visible and stream.region_rect.size.y < stream.texture.get_height() and absf((stream.global_transform * stream.get_rect()).position.y - top) < 0.5,
		tag + "the stream runs out from the jar, its top where it is drawn")
	await create_timer(scene.STREAM.RUN * 0.5 + 0.2).timeout
	expect(is_equal_approx(stream.region_rect.size.y, stream.texture.get_height()), tag + "the stream runs all the way to his hand")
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
	expect(not swap.has("find") and scene.hud._text == swap.phases.swap[0].text + more, tag + "151ab has no Find line: the first Hint is the ladder's first line")
	scene.hint()
	expect(scene.hud._text == swap.phases.swap[1].text + more, tag + "the next Hint is the second line")
	scene.hint()
	expect(scene.hud._text == swap.phases.swap[2].text, tag + "the ladder ends on its last line, with no more-hints suffix")
	scene.hint()
	expect(scene.hud._text == swap.phases.swap[2].text, tag + "the last line repeats")
	scene.place("151c")
	scene.hint()
	expect(scene.hud._text == scene.PUZZLES.new().data.puzzles["prologue.mummy"].hints.find.default, tag + "at 151c Hint finds the mummy, with no reminder as no more hints follow")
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


## What the level says at a closed gate, of the 154 mummy and of a mummiform picked up.
func notes(tag: String) -> void:
	root.get_node("Scroll").tutorial = false
	var scene = load("res://scenes/prologue.tscn").instantiate()
	var drawn_start: float = scene.get_node("Avatar").position.x + scene.get_node("Avatar/Sprite").position.x
	root.add_child(scene)
	await frames(8)
	var hud = scene.hud
	hud.dismiss_intro()
	expect(scene.avatar.sprite.position.x == 0.0 and is_equal_approx(scene.avatar.position.x, drawn_start) and scene.avatar.position.x <= scene.max_x(),
		tag + "he starts in 151ab where his sprite was placed in the scene, with no offset between his drawing and his position")
	var feet: Rect2 = scene.avatar.sprite.get_global_transform() * scene.avatar.sprite.get_rect()
	expect(is_equal_approx(feet.get_center().x, scene.avatar.position.x), tag + "and he is drawn centred on where the game has him")
	var blocked: String = scene.PUZZLES.text("prologue.swap", "feedback", "blocked")
	scene._on_left_wall()
	scene._on_left_wall()      # the same frame, as a key held against the wall: one push
	await frames(3)
	scene._on_left_wall()
	await frames(3)
	expect(hud._text != blocked, tag + "two pushes against 151ab's closed left wall say nothing")
	scene._on_left_wall()
	expect(hud._text == blocked, tag + "the third says why he cannot move on")
	scene.record("spell154_mummy")
	expect(hud._text == scene._descriptions.text("spell154_mummy", "wrong_way"), tag + "the 154 mummy, turned the wrong way, says what looks odd, not what to do")
	scene._solve_turn()
	scene.record("spell154_mummy")
	expect(hud._text == scene._descriptions.text("spell154_mummy"), tag + "turned right, it reads as drawn")
	for ball in scene.BALLS:
		var goddess: String = scene.BALLS[ball]
		var sign_at: Vector2 = scene._descriptions.sprite_bounds(scene.figures[ball]).get_center()
		expect(scene._pick(sign_at) == goddess and scene.drawings(goddess).has(scene.figures[ball]), tag + ball + " is part of its goddess: it is picked as her")
		scene._set_hover(goddess)
		expect(scene._glows.size() == 1, tag + ball + " glows with her as one")
		scene._set_hover("")
	var left: Sprite2D = scene.figures["spell151ab_mummy_left"]
	scene._press("spell151ab_mummy_left", left.global_position)
	scene._drag_motion(left.global_position + Vector2(0, -60))
	expect(hud._text == scene.PUZZLES.message("interaction.pick_up") % "the mummiform figure", tag + "dragging a mummiform up says he picks it up")
	scene._drag_release(left.global_position + Vector2(0, -300))
	expect(hud._text == scene.PUZZLES.text("prologue.swap", "feedback", "wrong_drop"), tag + "dropped away, it slides back and says so")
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
	var hint_button: TextureButton = hud._hint_box.get_child(0)
	expect(tutorial.step == "walk" and hud._text == scene.PUZZLES.message("prologue.tutorial.walk") and hud.is_focused() and not hud._forced,
		tag + "the tutorial begins with the walk and darkens the screen above the strip")
	expect(hint_button.disabled, tag + "Hint cannot be pressed while the dark is up")
	expect(hud._focus_world.get_index() < hud._strip.get_index(), tag + "the dark lies behind the strip, with its tag and Hint button")
	hud.dismiss_intro()
	await frames(2)
	var walk_mat: ShaderMaterial = hud._focus_world.material
	expect(walk_mat.get_shader_parameter("masked") == true and walk_mat.get_shader_parameter("mask") == scene.avatar.sprite.texture
		and walk_mat.get_shader_parameter("holes")[0] == Vector4.ZERO,
		tag + "the walk step lights the avatar's own outline, not a rectangle round it")
	scene.avatar.set_process(false)
	scene.avatar.position.x -= 150.0
	tutorial._process(0.01)
	expect(tutorial.step == "walk", tag + "he has only just started walking: the avatar stays lit")
	tutorial._process(tutorial.WALK_LIT)
	expect(tutorial.step == "settle" and hud._text == scene.PUZZLES.message("prologue.tutorial.walk") and not hud.is_focused(),
		tag + "half a second into the walk the lit part goes, but the walk line stays on the strip")
	expect(hud._focus_world.visible, tag + "the dark is still fading, not gone at once")
	var outline_at: Vector2 = walk_mat.get_shader_parameter("mask_o")
	scene.avatar.position.x -= 40.0
	await frames(2)
	expect(walk_mat.get_shader_parameter("mask_o") != outline_at, tag + "the lit outline follows him while it fades, leaving no bright patch behind")
	expect(not hud.FOCUS_SHADER.contains("smoothstep"), tag + "a spotlight has a hard edge")
	tutorial.set_process(false)
	await create_timer(hud.FOCUS_FADE + 0.2).timeout
	tutorial.set_process(true)
	expect(not hud._focus_world.visible and not hint_button.disabled, tag + "then it is gone and Hint can be pressed again")
	tutorial._process(tutorial.SETTLE - tutorial.WALK_LIT - 0.2)
	expect(tutorial.step == "settle", tag + "the next instruction waits until %s s after he started walking" % tutorial.SETTLE)
	tutorial._process(0.3)
	await frames(2)
	expect(tutorial.step == "read" and hud._text == scene.PUZZLES.message("prologue.tutorial.read"), tag + "then the next step says to read a figure")
	await frames(2)
	var lit_holes: PackedVector4Array = hud._focus_world.material.get_shader_parameter("holes")
	var mummy: Rect2 = scene.get_canvas_transform() * scene.bounds(scene.read_target)
	expect(lit_holes[0].z > mummy.size.x * 0.5 and lit_holes[0].w > mummy.size.y * 0.5 and lit_holes[0].z >= lit_holes[0].w * hud.FOCUS_ASPECT - 0.01,
		tag + "the read step lights an ellipse that holds the whole mummiform, and is not a narrow slit")
	# either mummiform may be the one lit: the one he is not standing in front of
	var over := func(id: String) -> float:
		var body: Rect2 = scene.avatar.sprite.get_global_transform() * scene.avatar.sprite.get_rect()
		var o := body.intersection(scene.bounds(id))
		return o.size.x * o.size.y if o.has_area() else 0.0
	for front in scene.SWAP:
		scene.avatar.position.x = scene.bounds(front).get_center().x
		var other: String = scene.SWAP[1] if front == scene.SWAP[0] else scene.SWAP[0]
		expect(scene.choose_read_target() == other, tag + "with him in front of %s, the other mummiform is the one lit" % front)
	scene.avatar.position.x = scene.bounds(scene.SWAP[0]).get_center().x - 600.0
	scene.read_target = scene.SWAP[1]
	scene.avatar.set_process(true)      # the walk step above froze him to move him by hand
	var read_click := InputEventMouseButton.new()
	read_click.button_index = MOUSE_BUTTON_LEFT
	read_click.pressed = true
	read_click.position = scene.get_canvas_transform() * scene.bounds(scene.read_target).get_center()
	scene._input(read_click)
	await frames(2)
	expect(scene.avatar.is_walking() and not scene.read_any, tag + "a click on the lit figure sends him walking to it; it is not read at once")
	var waited := 0.0
	while not scene.read_any and waited < 8.0:
		await create_timer(0.1).timeout
		waited += 0.1
	var clear := func(id: String) -> bool:      # his body does not overlap the figure: he stands beside it, not over it
		var body: Rect2 = scene.avatar.sprite.get_global_transform() * scene.avatar.sprite.get_rect()
		var figure: Rect2 = scene.bounds(id)
		return body.end.x <= figure.position.x or body.position.x >= figure.end.x
	expect(scene.read_any and clear.call(scene.read_target), tag + "he stops beside it, clear of it, and reads it on arrival")
	tutorial.set_process(false)      # its timers are stepped by hand below
	# standing in front of a figure, he steps aside to read it
	scene.avatar.position.x = scene.bounds(scene.read_target).get_center().x
	scene._click(scene.read_target)
	waited = 0.0
	while scene.avatar.is_walking() and waited < 8.0:
		await create_timer(0.1).timeout
		waited += 0.1
	expect(not scene.avatar.is_walking() and clear.call(scene.read_target), tag + "standing in front of a figure, he steps aside rather than stay over it")
	await frames(2)
	expect(tutorial.step == "pause" and not hud.is_focused() and tutorial.scene_locked and hud._text != scene.PUZZLES.message("prologue.tutorial.goal"),
		tag + "the lit figure read: the dark fades away, its description is left on the strip, the scene locked")
	tutorial.set_process(false)
	await create_timer(hud.FOCUS_FADE + 0.2).timeout
	expect(not hud._focus_world.visible, tag + "the dark is gone")
	tutorial._process(tutorial.READ_PAUSE - 0.1)
	expect(tutorial.step == "pause" and tutorial.scene_locked, tag + "the goal line waits %s s, the scene locked" % tutorial.READ_PAUSE)
	tutorial._process(0.2)
	await frames(2)
	expect(tutorial.step == "goal" and hud._text == scene.PUZZLES.message("prologue.tutorial.goal") and hud.is_focused() and not hud._forced and tutorial.scene_locked,
		tag + "then the dark comes back whole with the goal line, the scene locked")
	expect(hud._focus_world.material.get_shader_parameter("masked") == false and hud._focus_world.material.get_shader_parameter("holes")[0] == Vector4.ZERO,
		tag + "with nothing lit but the strip")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(640, 300)
	scene.get_viewport().push_input(click)
	await frames(2)
	expect(scene._drag.is_empty() and not scene.avatar.is_walking(), tag + "the scene cannot be clicked while it is dark")
	tutorial._process(tutorial.GOAL_LIT - 0.1)
	expect(hud.is_focused() and tutorial.scene_locked, tag + "it stays dark and locked for %s s" % tutorial.GOAL_LIT)
	tutorial._process(0.2)
	await frames(2)
	expect(tutorial.step == "goal" and not hud.is_focused() and not tutorial.scene_locked and hud._text == scene.PUZZLES.message("prologue.tutorial.goal"),
		tag + "then the dark fades, the scene is given back and the goal line stays")
	tutorial._process(60.0)
	expect(tutorial.step == "goal" and hud._text == scene.PUZZLES.message("prologue.tutorial.goal"), tag + "the goal line stays until another figure is clicked")
	scene.record(scene.SWAP[0])
	await frames(2)
	tutorial._process(0.01)
	expect(tutorial.step == "goal" and not tutorial.scene_locked and hud._text != scene.PUZZLES.message("prologue.tutorial.goal"),
		tag + "a second figure read: its description replaces the goal line, and nothing is locked")
	tutorial._process(tutorial.CLUES_DELAY - 0.1)
	expect(tutorial.step == "goal", tag + "the clues line waits %s s after it" % tutorial.CLUES_DELAY)
	tutorial._process(0.2)
	await frames(2)
	expect(tutorial.step == "combine" and hud._text == scene.PUZZLES.message("prologue.tutorial.combine") and hud.is_focused() and tutorial.scene_locked and not hud._forced,
		tag + "then the dark comes back whole with the clues line, the scene locked")
	tutorial._process(tutorial.COMBINE_LIT - 0.1)
	expect(hud.is_focused() and tutorial.scene_locked, tag + "it stays dark and locked for %s s" % tutorial.COMBINE_LIT)
	tutorial._process(0.2)
	await frames(2)
	expect(tutorial.step == "combine" and not hud.is_focused() and not tutorial.scene_locked and hud._text == scene.PUZZLES.message("prologue.tutorial.combine"),
		tag + "then the dark fades and the clues line stays")
	tutorial._process(tutorial.HINT_AFTER_READ * 2.0)
	expect(tutorial.step == "combine" and not hud._forced, tag + "two figures read: the Hint step does not start however long it takes")
	scene.record(scene.SWAP_ANUBIS)
	await frames(2)
	tutorial._process(tutorial.HINT_AFTER_READ - 0.1)
	expect(tutorial.step == "combine" and not tutorial.scene_locked, tag + "all three read: the Hint step waits %s s, nothing locked" % tutorial.HINT_AFTER_READ)
	tutorial._process(0.2)
	await frames(2)
	expect(not tutorial.scene_locked, tag + "the Hint step starts unlocked")
	expect(tutorial.step == "hint" and hud._forced and hud.is_blocking() and root.get_tree().paused and hud._text == scene.PUZZLES.message("prologue.tutorial.hint"),
		tag + "then the Hint step stops the game and says to press hint")
	expect(not hint_button.disabled and hud._hint_flash != null, tag + "Hint can be pressed and flashes red")
	expect(hud._focus_world.get_index() < hud._strip.get_index() and hud._focus_world.mouse_filter == Control.MOUSE_FILTER_STOP,
		tag + "the dark blocks everything above the strip, which stays lit")
	hud._hint()
	await frames(2)
	expect(hud._text.begins_with(scene.PUZZLES.new().data.puzzles["prologue.swap"].hints.phases.swap[0].text), tag + "the press gave the swap's first hint")
	expect(tutorial.step == "hold" and hud.is_focused() and hud._hint_flash == null, tag + "the dark stays after Hint is pressed, so the hint is read")
	await create_timer(tutorial.HINT_HOLD * 0.5).timeout
	expect(tutorial.step == "hold" and hud.is_focused(), tag + "and stays half way through the extra %s s" % tutorial.HINT_HOLD)
	await create_timer(tutorial.HINT_HOLD * 0.5 + 0.3).timeout
	expect(tutorial.step == "" and not hud.is_focused() and not hud.is_blocking() and not root.get_tree().paused,
		tag + "then the dark fades and the game is given back")
	tutorial.set_process(true)
	scene._solve_swap()
	await frames(2)
	expect(tutorial.step == "", tag + "the swap solved: the tutorial's lines are over")
	act(scene, "Tutorial: on")
	expect(not root.get_node("Scroll").tutorial and tutorial.step == "" and not hud.is_focused(), tag + "the T menu turns the tutorial off")
	act(scene, "Tutorial: off")
	expect(root.get_node("Scroll").tutorial and tutorial.step == "walk" and hud.is_focused(), tag + "and on again, from the walk")
	scene._changing = true      # still coming in through the wall, behind the papyrus: nothing is lit yet
	scene.place("151de")
	await frames(3)
	expect(tutorial.step != "sprint" and not (hud.is_focused() and hud._focus_world.material.get_shader_parameter("masked") == true and tutorial.step == "sprint"),
		tag + "the sprint spotlight waits while he is still coming in behind the foreground")
	scene._changing = false
	await frames(3)
	expect(tutorial.step == "sprint" and hud._text == scene.PUZZLES.message("prologue.tutorial.sprint") and not hud._forced,
		tag + "on the row the tutorial offers the sprint, unforced")
	tutorial._process(60.0)
	expect(tutorial.step == "sprint" and hud.is_focused() and hud._text == scene.PUZZLES.message("prologue.tutorial.sprint"),
		tag + "the sprint line and its spotlight stay until he sprints, however long he takes")
	expect(hud._focus_world.material.get_shader_parameter("masked") == true, tag + "and he is lit, as at the beginning")
	scene.avatar.sprinted = true
	await frames(2)
	expect(tutorial.step == "" and not hud.is_focused() and scene._jar_help == "wait", tag + "he has sprinted: the jar tutorial is about to begin")
	scene._update_jar_tutorial(scene.JAR_NOTICE_DELAY + 0.1)
	await frames(2)
	expect(scene._jar_help == "pick" and hud.is_focused() and not scene.avatar.keys and hud._text == scene.PUZZLES.message("prologue.tutorial.jar"),
		tag + "a couple of seconds on, the jar tutorial begins: the jar is lit and he must take it")
	await frames(2)
	expect(hud._focus_world.material.get_shader_parameter("masked") == true, tag + "and he stays visible")
	var framed: float = scene.camera.position.x
	await create_timer(scene.REFOCUS + 0.2).timeout
	var jar_x: float = scene.bounds(scene.JAR).get_center().x
	var woman_x: float = scene.bounds(scene.WOMAN).get_center().x
	expect(absf(scene.camera.position.x - (jar_x + woman_x) / 2.0) < 400.0 and scene.camera.position.x != framed or absf(scene.camera.position.x - (jar_x + woman_x) / 2.0) < 400.0,
		tag + "the camera has moved to show the jar and the woman")
	var holds: float = scene.camera.position.x
	scene.avatar.position.x += 60.0
	await frames(5)
	expect(scene.camera.position.x == holds, tag + "and it holds there while the lesson runs")
	var jar_click := InputEventMouseButton.new()
	jar_click.button_index = MOUSE_BUTTON_LEFT
	jar_click.pressed = true
	jar_click.position = scene.get_canvas_transform() * scene.bounds(scene.JAR).get_center()
	scene._jar_tutorial_input(jar_click)
	expect(scene.avatar.is_walking() and scene._carried.is_empty(), tag + "clicking the jar sends him walking to it, it does not fly to his hand")
	for i in 40:
		scene.avatar._process(0.1)
	await frames(2)
	expect(scene._carried == [scene.JAR] and scene._jar_help == "place", tag + "he picks it up on arrival")
	expect(scene.avatar.facing == (-1 if scene.bounds(scene.WOMAN).get_center().x < scene.avatar.position.x else 1) and not scene.avatar.is_walking(),
		tag + "and stands turned to face the woman")
	await frames(2)
	expect(scene._jar_help == "place" and hud.is_focused(), tag + "the jar taken: the woman and he are lit")
	expect(hud._focus_world.material.get_shader_parameter("masked") == true and hud._focus_world.material.get_shader_parameter("holes")[1].z > 0.0,
		tag + "as ellipses round the woman and the jar, and his own outline")
	var held_at: float = scene.camera.position.x
	scene._complete_jar()
	await frames(2)
	expect(scene._jar_help == "" and not hud.is_focused(), tag + "the jar back: the highlight fades away")
	scene.avatar.position.x -= 200.0
	await frames(3)
	expect(scene.camera.position.x == held_at and scene._camera_hold > 0.0, tag + "and the camera stays put while it fades, so the dark does not slide")
	await create_timer(hud.FOCUS_FADE + 0.2).timeout
	expect(scene._camera_hold == 0.0, tag + "then the camera is let go")
	# the balance's tutorial step: once he is in place the game waits, dark except the strip with its instructions,
	# until [enter] (which only lifts the pause: it is not a press of the game)
	scene._balance_begin()
	await walk_round(scene, false)
	await frames(1)
	var line_then: float = scene._balance.line
	expect(scene._balance_wait and hud.is_focused() and hud._text == scene.PUZZLES.text("prologue.balance", "instructions"),
		tag + "the balance starts paused, with the instructions on the strip")
	expect(hud._focus_world.material.get_shader_parameter("masked") == false and hud._focus_world.material.get_shader_parameter("holes")[0] == Vector4.ZERO,
		tag + "and only the strip lit")
	scene._tutorial._process(30.0)
	await create_timer(0.3).timeout
	expect(scene._balance.line == line_then and hud.is_focused(), tag + "the line does not move and the dark stays while it waits")
	var space := InputEventKey.new()
	space.keycode = KEY_SPACE
	space.pressed = true
	scene._balance_input(space)
	await frames(2)
	expect(scene._balance_wait and hud.is_focused() and scene._balance.round == 0, tag + "[space] does not lift the pause")
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	scene._balance_input(enter)
	await frames(2)
	expect(not scene._balance_wait and not hud.is_focused() and scene._balance.round == 0 and scene._minigame,
		tag + "[enter] lifts the pause and starts the game, and is not a press of it")
	scene._balance.quit()
	await frames(2)
	scene.queue_free()
	await frames(2)
	root.get_node("Scroll").tutorial = false


## Turning the tutorial off, from any of its steps, gives him the screen back: nothing is dark, locked or forced, and he
## walks and clicks as ever. With no tutorial the Hint step is not forced before the ending either.
func tutorial_off(tag: String) -> void:
	for state in ["walk", "read", "pause", "goal", "combine", "hint", "sprint", "balance", "jar"]:
		var where: String = tag + "tutorial off from the " + state + " step: "
		root.get_node("Scroll").tutorial = true
		var scene = load("res://scenes/prologue.tscn").instantiate()
		root.add_child(scene)
		await frames(4)
		scene.hud.dismiss_intro()
		var tutorial = scene._tutorial
		tutorial.set_process(false)
		match state:
			"pause":
				tutorial.step = "pause"
				tutorial.scene_locked = true
			"balance":
				scene.place("151de")
				scene.record(scene.RIGHT_MUMMY)
				await walk_round(scene, false)
				await frames(2)
			"jar":
				scene.place("151de")
				scene.start_jar_tutorial()
				scene._update_jar_tutorial(scene.JAR_NOTICE_DELAY + 0.1)
			"walk":
				pass
			_:
				tutorial._begin(state)
		await frames(2)
		act(scene, "Tutorial: on")
		await frames(3)
		expect(not root.get_node("Scroll").tutorial and tutorial.step == "" and not tutorial.scene_locked, where + "the tutorial is over")
		expect(not scene.hud.is_focused() and not scene.hud.is_blocking() and not root.get_tree().paused, where + "nothing is dark, forced or paused")
		expect(scene._jar_help == "" and not scene.hud.is_focused(), where + "no lesson of its is waiting")
		if state != "balance":
			expect(scene.avatar.keys, where + "the arrow keys work")
			var x: float = scene.avatar.position.x
			scene.walk_then(maxf(scene.min_x(), x - 150.0))
			scene.avatar._process(2.0)
			expect(absf(scene.avatar.position.x - x) > 10.0, where + "and a click walks him")
		await create_timer(scene.hud.FOCUS_FADE + 0.2).timeout
		expect(not scene.hud._focus_world.visible if scene.hud._focus_world != null else true, where + "the dark has gone")
		if state == "hint":
			expect(not scene._tutorial.hint_before_ending(), where + "and the ending does not wait for a Hint")
		scene.queue_free()
		await frames(2)
	root.get_node("Scroll").tutorial = true
	var hinting = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(hinting)
	await frames(3)
	hinting._tutorial.step = ""
	expect(not hinting._tutorial.hint_before_ending(), tag + "the ending does not force a Hint that was never pressed")
	hinting._tutorial.step = "hint"
	expect(hinting._tutorial.hint_before_ending(), tag + "but it waits while the Hint step is on")
	hinting._tutorial.step = ""
	hinting.queue_free()
	await frames(2)
	root.get_node("Scroll").tutorial = false


## The balance's screen sweep and its fall: the camera does not move while the picture slides out; only the picture
## between the top rules and the ground rule moves (the gap is papyrus with the caption rule across it); he stands well
## clear of the left mummiform; and a mummiform that falls goes the way it swayed until the ground or something stops it.
func balance_sweep(tag: String) -> void:
	root.get_node("Scroll").tutorial = false
	var scene = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.place("151de")
	await frames(3)
	scene.record(scene.LEANING)
	expect(scene._minigame and scene._push_goal == scene.PUSH and scene._push_amount == 0.0, tag + "the sweep waits for the camera and the picture, then starts")
	while scene._push_amount <= 0.0 and scene._minigame:
		await process_frame
	var held: Vector2 = scene.camera.position
	while scene._push_amount < scene.PUSH and scene._minigame:
		await process_frame
	expect(scene.camera.position == held, tag + "the camera does not move while the picture sweeps out")
	var line = scene._push_line
	var left: float = scene.get_node("Foreground/Frame151de/Left").global_position.x
	var rules: float = scene.origin("152").y
	expect(is_equal_approx(line.picture.position.x, line._home.x - scene.PUSH) or line.picture.texture == null,
		tag + "the picture of the view to the left of the line has slid left")
	expect(line._gaps.size() == 2 and not line.has_method("_draw_lines"), tag + "nothing is redrawn: no rule is extended")
	expect(is_equal_approx(line._gaps[0].position.x, left + line.DOUBLE - scene.PUSH) and is_equal_approx(line._gaps[0].size.x, scene.PUSH),
		tag + "the gap it leaves is as wide as the sweep, up to where the line was")
	expect(is_equal_approx(line._gaps[0].position.y, rules + 50.0) and is_equal_approx(line._gaps[1].position.y + line._gaps[1].size.y, scene.ground()),
		tag + "and runs from under the top rules to the ground rule, which stay put")
	expect(is_equal_approx(line._rule.position.y, rules + 164.0) and is_equal_approx(line._rule.region_rect.size.x, scene.PUSH),
		tag + "the rule under the captions runs across it")
	await walk_round(scene)
	var mummy: Rect2 = scene.bounds(scene.LEANING)
	var body: Rect2 = scene.avatar.sprite.get_global_transform() * scene.avatar.sprite.get_rect()
	expect(scene._balance_phase == "play" and mummy.position.x - body.end.x >= scene.STAND_GAP - 1.0, tag + "he stands %s px clear of the left mummiform" % scene.STAND_GAP)
	scene._balance.quit()
	await frames(3)
	# the fall
	scene._reset_balance()
	await frames(2)
	scene.avatar.position.x = scene._stand_x()
	var home: Dictionary = scene._pivot_home.duplicate()
	var left_pivot: Node2D = scene._pivot
	var right_pivot: Node2D = scene._pivots[scene.RIGHT_MUMMY]
	var wait: float = scene.FALL_TIME * 2.5 + 0.3
	scene._fall_over(left_pivot, 1.0)
	await create_timer(wait).timeout
	var against_shrine := rad_to_deg(left_pivot.rotation)
	expect(against_shrine > 25.0 and against_shrine < 60.0 and scene._fall.is_running(), tag + "swaying to the right, the left one falls on, past where it used to stop, until it hits the shrine (%.0f degrees)" % against_shrine)
	await create_timer(scene.FALLEN_REST + scene.RISE + 0.3).timeout
	expect(absf(left_pivot.rotation) < 0.2 and left_pivot.position.is_equal_approx(home[scene.LEANING]), tag + "then it stands up where it was")
	scene._fall_over(left_pivot, -1.0)
	await create_timer(wait).timeout
	var against_him := -rad_to_deg(left_pivot.rotation)
	expect(against_him > 3.0 and against_him < 30.0, tag + "swaying to the left it hits him, standing behind it (%.0f degrees)" % against_him)
	await create_timer(scene.FALLEN_REST + scene.RISE + 0.3).timeout
	scene.avatar.position.x = scene.min_x()
	scene._fall_over(left_pivot, -1.0)
	await create_timer(scene.FALL_TIME * 2.1 + 0.3).timeout
	expect(-rad_to_deg(left_pivot.rotation) > 80.0 and left_pivot.position.y < home[scene.LEANING].y,
		tag + "with nothing in the way it falls flat on the ground, tipping about its foot")
	await create_timer(scene.FALLEN_REST + scene.RISE + 0.3).timeout
	scene._fall_over(right_pivot, 1.0)
	await create_timer(wait).timeout
	var against_frame := rad_to_deg(right_pivot.rotation)
	expect(against_frame > 3.0 and against_frame < 30.0, tag + "the right one swaying right hits the frame (%.0f degrees)" % against_frame)
	await create_timer(scene.FALLEN_REST + scene.RISE + 0.3).timeout
	expect(absf(right_pivot.rotation) < 0.2 and right_pivot.position.is_equal_approx(home[scene.RIGHT_MUMMY]), tag + "and stands up again")
	scene.queue_free()
	await frames(2)
