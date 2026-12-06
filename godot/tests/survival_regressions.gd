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
		expect(scene.figures.size() == 46 and scene.level.figures.size() == 45, tag + "all figures and captions are loaded across the complete scroll")
		expect(scene.figures.values().all(func(n): return n in authored), tag + "runtime reuses saved figure sprites")
		expect(scene.get_node("Avatar/Sprite").texture != null, tag + "avatar uses the deceased cutout")
		var body: Image = scene._masked_look("48").get_image()
		var whole: Dictionary = scene.level.avatars.avatar_48
		expect(body.get_size() == Vector2i(whole.w + 2 * scene.PAD, whole.h + 2 * scene.PAD),
			tag + "the assembled 48 avatar keeps the source figure's size")
		var head: Dictionary = scene.level.pieces.spell48_head
		var head_x: int = whole.w - (head.x - whole.x) - head.w + scene.PAD
		var head_y: int = head.y - whole.y + scene.PAD
		var head_ink := false
		for x in range(head_x, head_x + int(head.w)):
			for y in range(head_y, head_y + 12):
				head_ink = head_ink or body.get_pixel(x, y).r > 0.5
		expect(head_ink, tag + "the walking mask includes the separately cut head")
		expect(scene.figures.spell48_walking_man.texture == scene.LOOKS["48"], tag + "the journal and plate use the complete walking figure")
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
		for column in scene.get_node("WallText").get_children():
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
						# the figures that start a game (50, the 57 tree as "#water57", the 59 tree as "#tree59") pick as their entry until they are solved
						var picked: String = scene._pick(sprite.to_global(Vector2(x, y)))
						if image.get_pixel(x, y).a > 0.5 and (picked in [id, "#" + id] or (id == "spell57_tree" and picked == "#water57") or (id == "spell59_tree" and picked == "#tree59")):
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
		expect(scene.journal.is_empty() and scene.hud._text == scene._descriptions.text(id), tag + "walking arrival displays the figure description and records nothing: the Journal has one entry, the was-sceptres")
		scene.record(id)
		scene.record("spell43_caption_1027")
		expect(scene.journal.is_empty(), tag + "repeat looks and captions add no journal entries")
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
