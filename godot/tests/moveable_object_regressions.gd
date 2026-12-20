## Shared movement states and puzzle-specific recovery/placement contracts.
extends SceneTree
const PUZZLES := preload("res://scripts/puzzles.gd")
var failures: Array[String] = []


## True when `text` is the shared pickup message, whatever item it names.
func is_pickup(text: String) -> bool:
	var parts := PUZZLES.message("interaction.pick_up").split("%s")
	return text.begins_with(parts[0]) and text.ends_with(parts[1]) and text.length() > parts[0].length() + parts[1].length()

func _initialize() -> void:
	_run.call_deferred()

func expect(value: bool, label: String) -> void:
	print(("PASS " if value else "FAIL ") + label)
	if not value:
		failures.append(label)

func _ink_point(sprite: Sprite2D) -> Vector2:
	var image := sprite.texture.get_image()
	if image.is_compressed():
		image.decompress()
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				return sprite.to_global(sprite.get_rect().position + Vector2(x, y))
	return sprite.global_position

## A piece told it `has_mask` is drawn opaque with the mask its picture carries; one not told works the mask out from its ink.
func _carry_masks() -> void:
	var drawn: Texture2D = load("res://assets/prologue/figures/spell154_mummy.png")
	var mask := drawn.get_meta("figure_mask", null) as ImageTexture
	expect(mask != null and mask.get_size() == drawn.get_size(), "a figure PNG exported with no margin carries a mask the size of its picture")
	var told := _held(drawn, true)
	expect((told.sprite.material as ShaderMaterial).get_shader_parameter("carry_mask") == mask, "has_mask: the carry shader uses the mask drawn in the picture")
	var plain: Texture2D = load("res://assets/prologue/figures/spell151c_isis.png")
	var worked := _held(plain, false)
	var made := (worked.sprite.material as ShaderMaterial).get_shader_parameter("carry_mask") as ImageTexture
	expect(made != null and made.get_size() == plain.get_size(), "without has_mask the mask is worked out from the ink")
	for probe in [told, worked]:      # the piece first: held, it would go on following a sprite that is gone
		probe.queue_free()
		probe.sprite.queue_free()


func _held(texture: Texture2D, has_mask: bool) -> MoveableObject:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	root.add_child(sprite)
	var piece := MoveableObject.new()
	root.add_child(piece)
	piece.setup("probe", sprite)
	piece.has_mask = has_mask
	piece._change(MoveableObject.State.HELD)
	return piece


func _run() -> void:
	var scene = load("res://scenes/procession.tscn").instantiate()
	root.add_child(scene)
	scene.hud.dismiss_intro()
	scene.set_process(false)
	scene.avatar.set_process(false)
	var item: MoveableObject = scene.ending.objects.lotus
	expect(item.base_world_scale.is_equal_approx(Vector2.ONE), "lotus starts at full scale")
	scene.ending.take("lotus")
	expect(is_pickup(scene.hud._text), "scene-to-avatar collection shows pickup message")
	var worn_scale := item.sprite.global_scale.abs()
	scene.hud.say("Scribe", "Existing description.")
	scene.ending.hold("lotus")
	expect(scene.hud._text == "Existing description.", "dragging from avatar does not announce pickup")
	item.move_held(Vector2(500, 120))
	expect(item.sprite.global_scale.abs().is_equal_approx(worn_scale), "dragging preserves worn lotus size")
	scene.avatar.position.x += 120
	scene.ending.unhold()
	expect(scene.hud._text == "Existing description.", "returning to avatar does not announce pickup")
	var expected: Transform2D = scene.avatar.carrying_transform() * scene.ending.pose("lotus")
	expect(item.state == MoveableObject.State.WORN and item.sprite.global_transform.is_equal_approx(expected), "cancel returns to current moving avatar attachment")
	scene._descriptions.entries.lotus = {"name": "Lotus", "descriptions": {"default": "The lotus description."}}
	var mouse := InputEventMouseMotion.new()
	scene._begin_carried(item, scene.get_global_mouse_position())
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	scene._carried_input(release)
	expect(scene.hud._text == "The lotus description.", "attached object click reads its description")
	expect(item.state == MoveableObject.State.WORN and scene.ending.held == "", "clicking worn object leaves it attached")
	scene._begin_carried(item, scene.get_global_mouse_position())
	scene._descriptions.entries.lotus.descriptions.default = "The lotus has changed."
	mouse.position = scene._object_press_screen + Vector2(20, 0)
	scene._carried_input(mouse)
	expect(scene.hud._text == "The lotus has changed.", "drag start resolves description from current game state")
	scene._carried_input(mouse)
	expect(scene.hud._text == "The lotus has changed.", "drag motion keeps description visible")
	expect(item.state == MoveableObject.State.HELD and scene.ending.held == "lotus", "crossing drag threshold detaches worn object")
	var cancel := InputEventKey.new()
	cancel.keycode = KEY_ESCAPE
	cancel.pressed = true
	scene._carried_input(cancel)
	expect(item.state == MoveableObject.State.WORN and scene.ending.held == "", "Escape cancels active carried drag")
	var parent := Node2D.new()
	parent.scale = Vector2(2, 3)
	scene.add_child(parent)
	item.set_to_loc(parent, Transform2D(0.2, Vector2(20, 40)), 2)
	item.place()
	expect(item.sprite.global_scale.abs().is_equal_approx(worn_scale), "scaled destination parent does not resize item")
	expect(is_zero_approx(item.sprite.global_transform.x.dot(item.sprite.global_transform.y)), "nonuniformly scaled parent does not shear the object")
	item.lock_in_place()
	item.hold()
	expect(item.state == MoveableObject.State.PLACED, "placement lock refuses holding")
	item.reset()
	expect(not item.locked_in_place and item.sprite.get_parent() == item.from_loc_parent, "reset clears lock and restores source parent")
	var table = scene.offerings
	expect(is_equal_approx(table.floor_x.y, scene._bearer_rect.end.x), "table bounds extend to goose bearer right edge")
	var found_blocker := false
	for child in table.get_children():
		if child is StaticBody2D:
			for shape in child.get_children():
				if shape is CollisionShape2D and shape.position.is_equal_approx(table.lector_rect.get_center()):
					found_blocker = true
	expect(found_blocker, "lector has a physical blocker")
	var loaf: String = table.bearer
	table.bearer_act()
	expect(table.holding() == loaf and table.held_from() == "bearer", "direct loaf drag records bearer origin")
	table.put_back()
	expect(table.bearer == loaf and table.holding() == "", "cancel direct loaf drag returns it to bearer")
	table.bearer_act()
	table.drop_at(Vector2(table.floor_x.x + 100, table.ground - 80))
	table.take(loaf)
	expect(table.held_from() == "floor", "loaf released to table acquires floor origin")
	table.put_back()
	expect(table.bearer == "" and table.holding() == "" and table.sprite_of(loaf) != null, "cancel table loaf returns to table, not bearer")
	table.take(loaf)
	table.reject_held()
	expect(table.holding() == "" and table.sprite_of(loaf) != null, "rejected object becomes floor physics, never pointer-following")
	table.reset()
	var loose: String = table.pieces.keys().filter(func(id): return table.name_of(id).is_empty())[0]
	scene.hud.say_instructions("Lector priest", PUZZLES.text("procession.offerings", "instructions"))
	var instructions: String = scene.hud._text
	table.take(loose)
	table.objects[loose].request_description()
	scene._take_offering("goose")
	expect(scene.hud._text == instructions and table.holding() == loose, "unnamed offerings preserve the instruction during pickup and hands-full")
	table.put_back()
	table.take("goose")
	var goose_place: Vector2 = table._goose_rect.get_center()
	expect(not scene._snap_offering(goose_place + Vector2(100, 0)) and table.holding() == "goose", "the goose does not snap far from the bearer's arms")
	expect(scene._snap_offering(goose_place) and table.bearer == "goose" and table.holding() == ""
		and table.objects.goose.locked_in_place, "the goose snaps into the bearer's arms while carried, like the table pieces")
	table.reset()
	table.take("goose")
	var release_at := Vector2.INF
	for x in range(-30, 31, 5):
		for y in range(-30, 31, 5):
			var candidate := goose_place + Vector2(x, y)
			if table.goose_in_reach(candidate) and not scene._descriptions.hit(scene.get_node("Figures/goose_man"), candidate):
				release_at = candidate
				break
		if release_at.is_finite():
			break
	expect(release_at.is_finite(), "the goose's snap area includes clear papyrus between the bearer's strokes")
	scene._table_drop(release_at if release_at.is_finite() else goose_place)
	expect(table.bearer == "goose" and table.holding() == "", "releasing in the snap area places the goose and drops the loaf")
	expect(table.sprite_of(loaf) != null and table.objects.goose.locked_in_place, "displaced loaf has physics and accepted goose is locked")
	expect(table.objects.goose.state == MoveableObject.State.PLACED and table.objects.goose.sprite.visible, "accepted goose uses its movable sprite and placed state")
	scene._click_world(_ink_point(table.objects.goose.sprite))
	if scene.avatar._target != null:
		scene.avatar.position.x = scene.avatar._target
		scene.avatar._process(0.0)
	expect(scene.hud._text == scene._descriptions.text("goose_bearer"), "clicking the accepted goose reads as the goose-man carrying it")
	expect(table.bearer_act() == "has_goose" and table.holding() == "", "accepted goose cannot be taken back")
	var body := table.sprite_of(loaf).get_parent() as RigidBody2D
	expect(body.position.x >= table.floor_x.x and body.position.x <= table.floor_x.y, "displaced loaf spawns within expanded floor bounds")
	var half: Vector2 = table._tex[loaf].get_size() / 2.0
	expect(not table.lector_rect.grow(half.length()).has_point(body.position), "fallback drop avoids lector blocker")
	scene.bulls.reset()
	scene.bulls.enter()
	var plumes: MoveableObject = scene.bulls.plumes_object
	plumes.wear(scene.avatar, Transform2D.IDENTITY)
	expect(plumes.state == MoveableObject.State.WORLD, "non-carriable plumes refuse avatar attachment")
	scene.bulls.press("plumes", scene.bulls._plumes.global_position)
	scene.bulls.drag(scene.bulls._right)
	scene.bulls.release(scene.bulls._right)
	expect(plumes.locked_in_place and scene.bulls.crowned() and not scene.bulls.done, "plumes lock before calf puzzle completion")
	scene.bulls.press("plumes", scene.bulls._right)
	expect(scene.bulls.held == "" and plumes.state == MoveableObject.State.PLACED, "placed plumes cannot be dragged again")
	scene.mouth.take_adze()
	expect(is_pickup(scene.hud._text), "adze collection shows pickup message")
	scene._click_world(scene.mouth.mummy_rect().get_center())
	expect(scene.avatar.is_walking() and not scene.mouth.active, "clicking mummy with the adze walks you to it to carve")
	scene.avatar.stop()
	scene._begin_carried(scene.mouth.adze_object, scene.get_global_mouse_position())
	mouse.position = scene._object_press_screen + Vector2(20, 0)
	scene._carried_input(mouse)
	var mummy_bounds: Rect2 = scene.mouth._mummy
	scene.mouth._mummy = Rect2(scene.get_global_mouse_position() - Vector2(10, 10), Vector2(20, 20))
	scene._carried_input(release)
	scene.mouth._mummy = mummy_bounds
	expect(scene.avatar.is_walking() and not scene.mouth.active, "dropping adze onto mummy starts approach")
	scene.avatar.position.x = scene.avatar._target
	scene.avatar._process(0)
	expect(scene.mouth.active, "adze drop starts carving on arrival")
	scene.mouth._process(0)
	expect(scene.mouth.adze_object.interaction_mode == MoveableObject.InteractionMode.TOOL_USE and scene.mouth._adze.scale.is_equal_approx(Vector2.ONE * 0.5), "adze carving uses approved 50 percent tool scale")
	scene.mouth.leave()
	scene.mouth._process(0)
	expect(scene.mouth._adze.global_scale.abs().is_equal_approx(Vector2.ONE), "leaving tool mode restores adze scale")
	expect(scene.mouth._adze_imprint.visible, "the adze leaves its imprint on the stand while taken")
	scene._begin_carried(scene.mouth.adze_object, scene.get_global_mouse_position())
	mouse.position = scene._object_press_screen + Vector2(20, 0)
	scene._carried_input(mouse)
	var adze_home: Rect2 = scene.mouth._adze_home
	scene.mouth._adze_home = Rect2(scene.get_global_mouse_position() - Vector2(10, 10), Vector2(20, 20))
	scene._carried_input(release)
	scene.mouth._adze_home = adze_home
	scene.avatar.position.x = scene.avatar._target
	scene.avatar._process(0)
	scene.mouth._process(0)
	expect(scene.mouth.carrying() == "" and not scene.mouth._adze_imprint.visible, "dragging the adze onto its stand puts it back")
	scene.mouth.instant = true
	scene.mouth._speak()
	scene.mouth.take_words()
	expect(scene.mouth.words_object.transport_mode == MoveableObject.TransportMode.CLICK_FOLLOW, "words keep explicit click-follow exception")
	scene.bulls.leave()
	scene.mouth._words_home.position = scene.get_global_mouse_position() + Vector2(10000, 10000)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	scene._unhandled_input(click)
	expect(scene.mouth.phase == OpeningMouth.Phase.SPOKEN and scene.mouth._words.position == scene.mouth._spoken, "words return to their appearance location")
	scene.mouth.take_words()
	scene._unhandled_input(cancel)
	expect(scene.mouth.phase == OpeningMouth.Phase.SPOKEN, "Escape returns click-follow words to their appearance location")
	scene.free()
	var stand_scene = load("res://scenes/procession.tscn").instantiate()
	root.add_child(stand_scene)
	stand_scene.hud.dismiss_intro()
	stand_scene.set_process(false)
	stand_scene.avatar.set_process(false)
	var end: EndingStand = stand_scene.ending
	for piece in EndingStand.PIECES:
		end.take(piece)
	end.hold("lotus")
	expect(not end.sprite_of("lotus").flip_h, "a lotus taken off you faces as it will stand, not as worn")
	end.unhold()
	expect(end.sprite_of("lotus").flip_h == EndingStand.WORN.lotus.flip, "a lotus put back on you is mirrored as worn again")
	end.hold("sun")
	expect(not end.snap_held(end.where("sun") + Vector2(0, 300)) and end.held == "sun", "a piece carried far from its place does not snap")
	expect(not end.snap_held(end.where("sun")) and end.held == "sun", "a piece whose support is not up does not snap")
	end.unhold()
	end.hold("stand")
	expect(end.snap_held(end._rects.stand.get_center()) and end.placed.has("stand") and end.held == "", "a piece carried to its place goes on without letting go")
	stand_scene.free()
	var dangers = load("res://scenes/dangers.tscn").instantiate()
	root.add_child(dangers)
	dangers.hud.dismiss_intro()
	dangers.set_process(false)
	dangers.avatar.set_process(false)
	var encounter: Dictionary = dangers.ENCOUNTERS.filter(func(e): return e.id == "e38")[0]
	dangers.take(encounter, "ankh38")
	expect(is_pickup(dangers.hud._text), "ankh collection shows pickup message")
	var sign: MoveableObject = dangers.objects.ankh38
	sign.hold()
	sign.move_held(Vector2(40, 40))
	dangers.avatar.position.x -= 70
	sign.cancel_hold()
	expect(sign.state == MoveableObject.State.WORN and sign.sprite.global_transform.is_equal_approx(dangers.avatar.carrying_transform() * dangers._item_poses.ankh38.transform), "Dangers sign returns to current avatar with no destination")
	dangers.reset()
	expect(sign.state == MoveableObject.State.WORLD and sign.sprite.transform.is_equal_approx(sign.from_loc_transform), "Dangers reset restores authored source")
	dangers.take(encounter, "sail38")
	expect(is_pickup(dangers.hud._text), "breath collection shows pickup message")
	dangers.free()
	_carry_masks()
	print("MOVEABLE OBJECT REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)
