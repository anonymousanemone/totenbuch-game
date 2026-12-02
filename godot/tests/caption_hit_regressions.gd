## Caption click and hover areas: each caption's box holds its whole text block, not only its ink.
extends SceneTree

const DESCRIPTIONS := preload("res://scripts/descriptions.gd")
const LEVELS := ["doors", "field", "gates", "mouth", "survival"]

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


func motion(at: Vector2) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	return event


## The bounds of the pixels a reader can see (alpha above one half), in world coordinates. Faint specks
## outside them do not count.
func _visible_ink(sprite: Sprite2D) -> Rect2:
	assert(not sprite.flip_h and not sprite.flip_v)
	var image := sprite.texture.get_image()
	var used := Rect2i()
	var first := true
	for x in image.get_width():
		for y in image.get_height():
			if image.get_pixel(x, y).a > 0.5:
				var at := Rect2i(x, y, 1, 1)
				used = at if first else used.merge(at)
				first = false
	return sprite.global_transform * Rect2(Vector2(used.position) + sprite.get_rect().position, Vector2(used.size))


## Is there visible ink under this world point?
func _inked_at(sprite: Sprite2D, world: Vector2) -> bool:
	var pixel := Vector2i((sprite.to_local(world) - sprite.get_rect().position).floor())
	var image := sprite.texture.get_image()
	return Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel) and image.get_pixel(pixel.x, pixel.y).a > 0.5


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	root.size = Vector2i(1280, 720)
	for level in LEVELS:
		var scene: Node = load("res://scenes/%s.tscn" % level).instantiate()
		root.add_child(scene)
		await frames(2)
		var boxes: Array = scene.get_node("Hitboxes").get_children().filter(func(r): return r.get_meta("hit_by_box", false) and "caption" in str(r.get_meta("registry_id", r.name)))
		var checked := 0
		for region in boxes:
			var id: String = region.get_meta("registry_id", region.name)
			var sprite: Sprite2D = scene.get_node("Figures").find_child(id, true, false)
			if sprite == null or sprite.texture == null:
				continue
			checked += 1
			var box: Rect2 = DESCRIPTIONS.region_bounds(region)
			expect(box.encloses(_visible_ink(sprite)), "%s: the box of %s holds all of its visible caption ink" % [level, id])
		expect(checked > 0, "%s: caption boxes were checked" % level)
		scene.queue_free()
		await frames(2)

	await _survival_caption_hover()
	await _dangers_caption_hover()
	await _dangers_creatures()

	print("CAPTION HIT REGRESSIONS %s" % ("OK" if failures.is_empty() else "FAILED: %d" % failures.size()))
	quit(0 if failures.is_empty() else 1)


## Hover in the running Survival scene. Points are pushed into a SubViewport, never the real cursor.
func _survival_caption_hover() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	var lv = load("res://scenes/survival.tscn").instantiate()
	viewport.add_child(lv)
	await frames(8)
	lv.hud.dismiss_intro()
	lv.avatar.set_process(false)
	var id := "spell47_caption_1038"
	var sprite: Sprite2D = lv.figures[id]
	var box: Rect2 = DESCRIPTIONS.region_bounds(lv.get_node("Hitboxes").get_node(id))
	var ink := _visible_ink(sprite)
	var off_ink := box.position + Vector2(3, 3)
	expect(box.has_point(off_ink) and not _inked_at(sprite, off_ink), "survival: the test point is inside the caption box, off its ink")
	for point in [off_ink, ink.position + Vector2(0.5, 0.5)]:
		lv.avatar.position.x = point.x
		lv._was_x = point.x
		lv._update_camera(1.0)
		await frames(2)
		viewport.push_input(motion(lv.get_canvas_transform() * point))
		await frames(2)
		expect(lv._hover == id, "survival: hovering %s at %s lights the caption" % [id, point])
	viewport.queue_free()
	await frames(2)


## Hover in the running Dangers scene: a caption answers anywhere in its block, off the strip's ink too,
## and its glow covers the ink, not the block.
func _dangers_caption_hover() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	var lv = load("res://scenes/dangers.tscn").instantiate()
	viewport.add_child(lv)
	await frames(8)
	lv.hud.dismiss_intro()
	lv.avatar.set_process(false)
	var box: Rect2 = DESCRIPTIONS.region_bounds(lv.get_node("Hitboxes").get_node("caption_e41"))
	var point := box.position + Vector2(3, 3)
	lv.avatar.position.x = point.x
	lv._update_camera(1.0)
	await frames(2)
	viewport.push_input(motion(lv.get_canvas_transform() * point))
	await frames(2)
	expect(lv._caption.get("id", "") == "e41", "dangers: hovering the block of caption e41 off its ink lights the caption")
	var glow: Sprite2D = lv._caption_glow
	var region: Rect2 = (glow.texture as AtlasTexture).region if glow and glow.texture is AtlasTexture else Rect2()
	var ink := _strip_ink(lv.get_node("Strip").texture, box)
	expect(region.encloses(ink) and box.encloses(region) and region.size.x < box.size.x and region.size.y < box.size.y,
		"dangers: the caption glow covers its ink, not the whole block")
	viewport.queue_free()
	await frames(2)


## The bounds of visible ink (alpha above one half) inside `area` of the strip, in strip px.
func _strip_ink(strip: Texture2D, area: Rect2) -> Rect2:
	var image := strip.get_image()
	var used := Rect2i()
	var first := true
	for x in range(int(area.position.x), int(area.end.x)):
		for y in range(int(area.position.y), int(area.end.y)):
			if image.get_pixel(x, y).a > 0.5:
				used = Rect2i(x, y, 1, 1) if first else used.merge(Rect2i(x, y, 1, 1))
				first = false
	return Rect2(Vector2(used.position), Vector2(used.size))


## The Dangers fights start from their creature: ink of the creature (or its group) takes up the spear, no spear
## is drawn on the scroll, a hover lights the creature's group, and a click starts the fight, waiting for [enter].
func _dangers_creatures() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	var lv = load("res://scenes/dangers.tscn").instantiate()
	viewport.add_child(lv)
	await frames(8)
	lv.hud.dismiss_intro()
	lv.avatar.set_process(false)
	lv._instant = true
	lv.gate = {}                     # spells 39 to 41 lie past spell 38's gate: open here, the test only reads fight geometry
	for e in lv.ENCOUNTERS:
		if not e.kind in lv.FIGHTS:
			continue
		var pole: Node2D = lv.actors[e.spear + "_pole"]
		expect(not pole.visible and not lv.actors[e.spear].visible, "%s: no spear is drawn on the scroll" % e.id)
		var foe: String = e.foes[0] if e.has("foes") else e.foe
		var picture: Sprite2D = lv._picture(lv.actors[foe])
		var found := Vector2.INF
		for y in range(0, picture.texture.get_height(), 3):
			for x in range(0, picture.texture.get_width(), 3):
				var at: Vector2 = picture.to_global(picture.get_rect().position + Vector2(x, y))
				if _inked_at(picture, at) and lv._fight_at(at).get("id", "") == e.id:
					found = at
		expect(found != Vector2.INF, "%s: a click on its creature takes up the spear" % e.id)
	var picture: Sprite2D = lv._picture(lv.actors.c31a)
	var at := Vector2.INF
	for y in range(0, picture.texture.get_height(), 3):
		for x in range(0, picture.texture.get_width(), 3):
			var world: Vector2 = picture.to_global(picture.get_rect().position + Vector2(x, y))
			if _inked_at(picture, world) and lv._fight_at(world).get("id", "") == "e31":
				at = world
	expect(at != Vector2.INF, "e31: its crocodile has ink to click")
	lv.avatar.position.x = at.x
	lv._update_camera(1.0)
	await frames(2)
	viewport.push_input(motion(lv.get_canvas_transform() * at))
	await frames(2)
	expect(lv._hover == lv._group("c31a"), "e31: hovering its crocodile lights the group it is drawn in")
	viewport.push_input(_press(lv.get_canvas_transform() * at))
	lv.avatar._process(100.0)
	lv.avatar._process(0.1)
	await frames(2)
	expect(lv.fight.get("e", {}).get("id", "") == "e31" and lv.fight.get("waiting", false), "e31: a click on its crocodile starts the fight, and it waits for [enter]")
	viewport.queue_free()
	await frames(2)


func _press(at: Vector2) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = at
	event.global_position = at
	return event
