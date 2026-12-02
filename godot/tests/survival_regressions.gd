## Survival exploration integration: scene artwork, navigation, picking, journal, and framing.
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
func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600), Vector2i(640, 480)]:
		root.size = dimensions
		var scene = load("res://scenes/survival.tscn").instantiate()
		var authored: Array = scene.get_node("Figures").find_children("*", "Sprite2D", true, false)
		root.add_child(scene)
		await frames(8)
		var tag := "%dx%d " % [dimensions.x, dimensions.y]
		expect(paused and scene.hud.is_blocking(), tag + "introduction pauses exploration")
		# the drawn 43 worshipper is left out of the scene: the avatar stands where he is drawn
		expect(scene.figures.size() == 44 and scene.level.figures.size() == 45, tag + "all figures and captions are loaded across the complete scroll")
		expect(scene.figures.values().all(func(n): return n in authored), tag + "runtime reuses saved figure sprites")
		expect(scene.get_node("Avatar/Sprite").texture != null, tag + "avatar uses the deceased cutout")
		# the arm holes of the right-drawn looks are outside the figure (G = 0), so the papyrus shows through;
		# the body beside them stays inside. Points are in the drawn picture and mirrored, as in survival.gd.
		# Each size is a new scene, so this also checks that the shared picture is not mirrored twice.
		for look in ["46", "51"]:
			var masked: Image = scene._masked_look(look).get_image()
			var width: int = scene.LOOKS[look].get_width()
			for hole in scene.ARM_HOLES.get(look, []):
				var at := Vector2i(width - 1 - int(hole.x) + scene.PAD, int(hole.y) + scene.PAD)
				expect(masked.get_pixel(at.x, at.y).g < 0.5, tag + "look %s: the arm hole at %s shows the papyrus" % [look, hole])
		var body_46: Image = scene._masked_look("46").get_image()
		for point in [Vector2i(47, 104), Vector2i(61, 113), Vector2i(55, 150)]:
			var x: int = scene.LOOKS["46"].get_width() - 1 - point.x + scene.PAD
			expect(body_46.get_pixel(x, point.y + scene.PAD).g > 0.5, tag + "look 46: the waist and robe are solid at %s" % point)
		var body_51: Image = scene._masked_look("51").get_image()
		expect(body_51.get_pixel(scene.LOOKS["51"].get_width() - 1 - 60 + scene.PAD, 100 + scene.PAD).g > 0.5, tag + "look 51: the body beside the arm hole stays figure")
		scene.hud.dismiss_intro()
		expect(not paused, tag + "Begin resumes exploration")
		scene.avatar.set_process(false)
		var start: Vector2 = scene.avatar.position
		Input.action_press("ui_left")
		scene.avatar._process(0.2)
		Input.action_release("ui_left")
		expect(scene.avatar.position.x < start.x, tag + "left arrow walks toward the scroll")
		expect(scene.avatar.sprite.flip_h == (scene.avatar.drawn_facing == 1), tag + "the avatar faces the way it walks")
		scene.walk_then(-10000.0)
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		expect(is_equal_approx(scene.avatar.position.x, scene._gate_barrier()), tag + "before the gate is used, walking stops at the 44|45 line")
		scene.gate_used = true
		scene.avatar.min_x = scene.min_x()
		scene.walk_then(-10000.0)
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		expect(is_equal_approx(scene.avatar.position.x, scene.min_x()), tag + "past the gate, walking reaches the left edge")
		scene._update_camera(1.0)
		var view: Rect2 = scene.SCROLL_CAMERA.visible_rect(scene.camera, Vector2(dimensions))
		expect(view.position.x >= -0.1, tag + "camera stays inside the left edge")
		scene.walk_then(100000.0)
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		scene._update_camera(1.0)
		view = scene.SCROLL_CAMERA.visible_rect(scene.camera, Vector2(dimensions))
		expect(is_equal_approx(scene.avatar.position.x, scene.max_x()) and view.end.x <= scene.level.width + 0.1, tag + "rightward travel and camera stay inside the scroll")
		expect(scene.get_node("Figures").get_children().filter(func(n): return not n is Sprite2D).size() == 21, tag + "spell groups cover 43 through 63")
		for column in scene.get_node("Foreground").get_children():
			var paper: ColorRect = column.get_node("Papyrus")
			var center: Vector2 = paper.global_position + paper.size / 2.0
			expect(column.get_parent().z_index > scene.avatar.z_index and paper.material != null,
				tag + column.name + " has foreground papyrus backing")
			expect(scene._pick(center) == "", tag + column.name + " covers artwork picking behind its text")
		if dimensions.x == 1280:
			var missed: Array = []
			for id in scene.figures:
				var sprite: Sprite2D = scene.figures[id]
				if not sprite.visible:   # the figures the avatar stands in for
					continue
				var image: Image = sprite.texture.get_image()
				var found := false
				for y in range(0, image.get_height(), 5):
					for x in range(0, image.get_width(), 5):
						# the figures that start a game (63, 50) pick as their entry, "#" + id, until they are solved
						if image.get_pixel(x, y).a > 0.5 and scene._pick(sprite.to_global(Vector2(x, y))) in [id, "#" + id]:
							found = true
							break
					if found:
						break
				if not found:
					missed.append(id)
			expect(missed.is_empty(), "every figure has independently pickable ink: %s" % [missed])
			expect(scene._pick(Vector2(-100.0, -100.0)) == "", "empty papyrus does not select a figure")
			scene._set_hover("spell43_osiris")
			expect(scene._glows.size() == 1 and is_instance_valid(scene._glows[0]) and scene._glows[0].get_parent() == scene.figures.spell43_osiris, "hover uses the shared glow on the saved sprite")
			scene._set_hover("")
		var id := "spell43_osiris"
		scene.walk_then(scene.min_x(), func(): scene.record(id))
		scene.avatar._process(100.0)
		scene.avatar._process(0.1)
		expect(scene.journal.has(id) and scene.hud._text == scene._descriptions.text(id), tag + "walking arrival displays and journals the figure description")
		scene.record(id)
		scene.record("spell43_caption_1027")
		expect(scene.journal.size() == 1, tag + "repeat looks and captions do not add extra journal entries")
		scene.hud.toggle_journal(true)
		var before: Vector2 = scene.avatar.position
		scene.avatar.set_process(true)
		Input.action_press("ui_right")
		await frames()
		Input.action_release("ui_right")
		expect(paused and scene.avatar.position == before, tag + "journal pauses walking")
		var click := InputEventMouseButton.new()
		click.pressed = true
		click.button_index = MOUSE_BUTTON_LEFT
		scene._unhandled_input(click)
		expect(not scene.avatar.is_walking(), tag + "journal blocks scene clicks")
		scene.hud.toggle_journal(false)
		scene.reset()
		expect(scene.journal.is_empty() and scene.avatar.position == scene._start and not scene.avatar.is_walking(), tag + "restart restores the start and clears pending travel and journal")
		var page: Rect2 = scene.get_canvas_transform() * Rect2(0, scene.VIEW_TOP, 100, scene.level.view_height - scene.VIEW_TOP)
		expect(page.position.y >= scene.hud.top_height() - 1 and page.end.y <= dimensions.y - scene.hud.bottom_height() + 1, tag + "scroll fits between the shared HUD bars")
		scene.free()
		await frames()
	print("SURVIVAL REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)
