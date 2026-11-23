## Companion selection, native art scale and real level entry.
extends SceneTree

const DESCRIPTIONS := preload("res://scripts/descriptions.gd")
const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scroll := root.get_node("Scroll")
	var review := SubViewport.new()
	review.size = Vector2i(1280, 720)
	review.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(review)
	var stage: Node = load(scroll.CREATURES).instantiate()
	var authored_avatar: Sprite2D = stage.get_node("Avatar/Sprite")
	var ground: Line2D = stage.get_node("Strip/GroundRule")
	var authored_feet: float = authored_avatar.get_parent().position.y + authored_avatar.position.y + authored_avatar.get_rect().end.y
	expect(absf(authored_feet - (ground.points[0].y - ground.width * 0.5)) < 0.5,
		"the saved avatar sprite stands on the ground rule in the editor")
	review.add_child(stage)
	await process_frame
	var avatar: Node2D = stage.get_node("Avatar")
	var pieces := stage.get_node("Pieces")
	var camera: Camera2D = stage.get_node("Camera")
	var proceed: Button = stage._proceed
	var hud: GDScript = load("res://scripts/hud.gd")
	var data := DESCRIPTIONS.new("creatures")
	expect(proceed.disabled and not stage._tag.visible, "initial choice is empty and Proceed is disabled")
	var procession_geometry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/procession/level.json"))
	var scroll_zoom := SCROLL_CAMERA.fit_zoom(Vector2(review.size), hud.TOP_BAR + UI.BAND, hud.STRIP,
		SCROLL_CAMERA.view_height(procession_geometry), procession_geometry.scale, 0.4 / procession_geometry.scale,
		2.4 / procession_geometry.scale, SCROLL_CAMERA.VIEW_TOP)
	expect(is_equal_approx(camera.zoom.x, scroll_zoom), "the stage matches the standard Procession camera scale")
	var start: float = avatar.position.x
	expect(pieces.get_children().all(func(creature): return creature.position.x < start) and avatar.facing == -1,
		"the avatar starts to the right of all the creatures and faces them")
	expect(not stage.has_node("HUD"), "the stage has no level HUD")
	expect(pieces.get_node("dwarf").get_child_count() == 1, "the shorter Ptah-dwarf is the only dwarf in the stage")
	await _capture(review, "initial")
	for creature: Node2D in pieces.get_children():
		var sprite: Sprite2D = creature.get_child(0)
		for part: Sprite2D in creature.get_children():
			expect(part.global_scale == Vector2.ONE, "%s keeps its authored scale" % part.get_meta("registry_id"))
		var point := _ink_point(sprite)
		var motion := InputEventMouseMotion.new()
		motion.position = point
		review.push_input(motion, true)
		await process_frame
		await process_frame
		expect(stage._hover == creature and stage._glows.size() == creature.get_child_count(),
			"%s glows with every part on pointer hover" % creature.name)
		var previous: Node2D = stage._selected
		await _click(review, point)
		expect(stage._selected == creature and creature._avatar == avatar, "%s selects and begins following" % creature.name)
		expect(previous == null or previous._avatar == null, "replacing the selection releases the previous creature")
		expect(stage._tag.visible and stage._details.text == data.text(sprite.get_meta("registry_id")),
			"%s shows its registry description beneath the selected tag" % creature.name)
		expect(proceed.disabled == (creature.name != &"min"), "%s has the appropriate Proceed state" % creature.name)
		await _capture(review, String(creature.name))
	var fixed_camera := camera.position
	var selected_x: float = stage._selected.position.x
	Input.action_press("ui_left")
	await create_timer(0.2).timeout
	Input.action_release("ui_left")
	expect(avatar.position.x < start and stage._selected.position.x != selected_x, "arrow keys move the avatar and its selected creature")
	expect(camera.position == fixed_camera and is_equal_approx(camera.zoom.x, scroll_zoom), "walking keeps the frame still")
	await _click(review, stage.get_canvas_transform() * Vector2(800, 92))
	expect(not avatar.is_walking(), "clicking the empty caption header leaves the avatar still")
	await _click(review, stage.get_canvas_transform() * Vector2(42, 505))
	expect(avatar.is_walking() and stage._details.text == data.text("figure_165_amun"),
		"empty papyrus walks and preserves the selected description")
	stage._reset()
	expect(stage._selected == null and avatar.position.x == start and proceed.disabled, "restart resets the avatar and selection")
	for viewport_size in [Vector2i(1280, 960), Vector2i(1600, 720)]:
		review.size = viewport_size
		await process_frame
		var rule: Line2D = stage.get_node("Strip/OuterRule")
		var upper: Vector2 = stage.get_canvas_transform() * rule.points[0]
		var lower: Vector2 = stage.get_canvas_transform() * rule.points[2]
		var half_width := rule.width * camera.zoom.x * 0.5
		expect(upper.distance_to(Vector2(half_width, hud.TOP_BAR + UI.BAND + half_width)) < 0.1
			and lower.distance_to(Vector2(viewport_size) - Vector2(half_width, hud.STRIP + half_width)) < 0.1,
			"the frame meets the viewport and both bands at %s" % viewport_size)
	review.queue_free()

	var save_stamp := _save_stamp(scroll.SAVE)
	var restored: Array[String] = ["prologue"]
	scroll.restored = restored.duplicate()
	scroll.finish("prologue")
	await scene_changed
	await process_frame
	expect(current_scene.scene_file_path == scroll.CREATURES and scroll.restored == restored,
		"finishing the Prologue leads into the Procession companion stage without recording a new level")
	var debug_menu: DebugMenu = scroll.get_child(0)
	var key := InputEventKey.new()
	key.keycode = KEY_T
	key.pressed = true
	root.push_input(key)
	expect(debug_menu._entries.get_child_count() == 1 and debug_menu._entries.get_child(0) is Label,
		"T offers no completion actions in the stage")
	var active_stage := current_scene
	for name in ["snake", "dwarf"]:
		active_stage._select(active_stage.get_node("Pieces/" + name))
		active_stage._proceed.pressed.emit()
		await process_frame
		expect(current_scene == active_stage, "%s cannot enter the level through disabled Proceed" % name)
	active_stage._alone.pressed.emit()
	await scene_changed
	await process_frame
	expect(current_scene.scene_file_path.ends_with("/procession.tscn") and not current_scene.has_node("min"),
		"Go alone enters Procession without a companion")
	scroll.open("procession")
	await scene_changed
	await process_frame
	expect(current_scene.scene_file_path == scroll.CREATURES, "normal Procession play opens the stage")
	current_scene._select(current_scene.get_node("Pieces/min"))
	current_scene._proceed.pressed.emit()
	await scene_changed
	await process_frame
	var procession := current_scene
	var min_actor := procession.get_node_or_null("min") as Node2D
	expect(procession.scene_file_path.ends_with("/procession.tscn") and min_actor != null, "Proceed with Min carries the selected companion into Procession")
	if min_actor != null:
		procession.hud.dismiss_intro()
		await process_frame
		var min_x := min_actor.position.x
		Input.action_press("ui_left")
		await create_timer(0.35).timeout
		Input.action_release("ui_left")
		expect(min_actor.position.x != min_x, "Min continues to follow in Procession")
		procession.reset()
		expect(procession.has_node("min"), "Procession restart keeps the chosen companion")
	scroll.open("procession", true)
	await scene_changed
	await process_frame
	expect(scroll.viewing and current_scene.scene_file_path.ends_with("/procession.tscn") and not current_scene.has_node("min"),
		"restored View mode stays direct, with no leaked companion")
	for level in ["prologue", "dangers"]:
		scroll.open(level)
		await scene_changed
		await process_frame
		expect(current_scene.scene_file_path.ends_with("/%s.tscn" % level), "%s opens directly" % level)
	expect(scroll.restored == restored and _save_stamp(scroll.SAVE) == save_stamp, "creature selection and entry leave progress and the save unchanged")
	print("CREATURES STAGE REGRESSIONS ", "OK" if failures == 0 else "FAILED")
	quit(0 if failures == 0 else 1)


func _save_stamp(path: String) -> String:
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""


func _click(viewport: SubViewport, point: Vector2) -> void:
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = point
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		viewport.push_input(click, true)
	await process_frame


func _ink_point(sprite: Sprite2D) -> Vector2:
	var image := sprite.texture.get_image()
	var y := image.get_height() / 2
	for x in image.get_width():
		if image.get_pixel(x, y).a > 0.25:
			return sprite.get_global_transform_with_canvas() * (sprite.get_rect().position + Vector2(x, y))
	return sprite.get_global_transform_with_canvas().origin


func _capture(viewport: SubViewport, label: String) -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--creatures-images="):
			await RenderingServer.frame_post_draw
			viewport.get_texture().get_image().save_png(argument.trim_prefix("--creatures-images=") + "/" + label + ".png")


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures += 1
