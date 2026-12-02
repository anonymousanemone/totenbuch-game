## Survival's small fixes of 2026-12-02: the 43|44 line behind him, the barrier at the gate, the seam of the opened
## vignette, the seat sign and the oar and feather as parts of their captions, the feet of the later looks, the blocks'
## head alignment, the flesh signs, the offering tables' and the water's way out, and what he carries going with him.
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


func seconds(s: float) -> void:
	await create_timer(s).timeout


## An ink pixel of a drawing, in world coordinates.
func ink_point(sprite: Sprite2D) -> Vector2:
	var image := sprite.texture.get_image()
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.8:
				return sprite.to_global(sprite.get_rect().position + Vector2(x, y))
	return Vector2.INF


func _run() -> void:
	root.size = Vector2i(1280, 720)
	Engine.time_scale = 4.0
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	scene.reset()
	await frames()

	# the 43|44 double line is drawn under him, with the figures, not over him with the splice lines
	expect(scene.get_node("Figures").get_child(0).name == "Line43_44" and not scene.get_node("SpliceLines").has_node("Line43_44"),
		"the 43|44 line lies under the figures and under him")
	expect(scene.get_node("SpliceLines").z_index > scene.avatar.z_index, "the other splice lines still lie over him")

	# before the gate his picture touches the barred line, no earlier
	expect(is_equal_approx(scene.avatar.min_x - scene._masked_look("43").get_width() / 2.0, scene.LINE_44_45),
		"the worshipper stops with his picture against the barred line")

	# the vignette's papyrus reaches past the seam on both sides, so no sliver of the old double line shows
	var w = scene.widen
	w.cell = w.CELLS[45]
	w._set_amount(0.4)
	var left_end: float = w._gaps[0].position.x + w._gaps[0].size.x
	var right_start: float = w._gaps[2].position.x
	expect(left_end >= w.cell.x + w.DOUBLE + w.SEAM - 0.01 and right_start <= w.cell.y - w.DOUBLE - w.SEAM + 0.01,
		"the opening vignette's papyrus overlaps its seam on the left and the right")
	expect(w._gaps[1].position.x == w._gaps[0].position.x and w._gaps[3].position.x == w._gaps[2].position.x, "both of a side's gaps share the seam")
	w._set_amount(0.0)

	# the seat sign, the oar and the feather are parts of their captions
	for pair in [["spell47_seat", "spell47_caption_1038"], ["spell48_oar", "spell48_caption_1041"], ["spell48_feather", "spell48_caption_1041"]]:
		scene.gate_used = false
		var at := ink_point(scene.pieces[pair[0]])
		expect(scene._pick(at) == pair[1], "%s is read as its caption %s" % pair)
		expect(scene._parts(pair[1]).has(scene.pieces[pair[0]]), "%s glows with its caption" % pair[0])
	scene.gate_used = true
	scene.claimed = false
	var seat_at := ink_point(scene.pieces.spell47_seat)
	expect(scene._pick(seat_at) == "#claim" and scene._special_sprites("#claim").has(scene.figures.spell47_caption_1038),
		"while a claim waits, the seat sign still claims, and it glows with the whole caption")
	scene.claimed = true
	expect(scene._pick(seat_at) == "spell47_caption_1038", "once the dwelling is claimed, the seat sign reads its caption")
	scene.claimed = false

	# the later looks stand on the ground rule, not below it
	scene.reset()
	await frames()
	scene.avatar._process(0.016)
	scene._process(0.016)
	expect(scene._look == "43" and is_zero_approx(scene.avatar.sprite.position.y), "the worshipper is not lifted")
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	scene.avatar.position.x = scene.level.figures.spell46_staff_bearer.x
	scene._was_x = scene.avatar.position.x
	for i in 2:
		scene.avatar._process(0.016)
		scene._process(0.016)
	print("look ", scene._look, " y ", scene.avatar.sprite.position.y, " x ", scene.avatar.position.x, " upturn ", scene.avatar.upturn)
	expect(scene._look in ["46", "51"] and is_equal_approx(scene.avatar.sprite.position.y, -scene.FEET_LIFT[scene._look]), "the 46 and 51 men stand %s px higher" % scene.FEET_LIFT["46"])

	# the blocks: his picture's side offset, by the way he faces
	var blocks = scene.blocks
	expect(blocks.drawing_offset(-1) == blocks.LEFT_DRAWING_OFFSET and blocks.drawing_offset(1) == blocks.RIGHT_DRAWING_OFFSET
		and blocks.RIGHT_DRAWING_OFFSET > 0.0 and blocks.LEFT_DRAWING_OFFSET < 0.0, "in the blocks he sits further right facing right and further left facing left")
	scene.mode = scene.Mode.BLOCKS50
	scene.avatar.facing = 1
	scene._update_splice()
	expect(is_equal_approx(scene.avatar.sprite.position.x, blocks.RIGHT_DRAWING_OFFSET), "facing right his picture is moved right")
	scene.avatar.facing = -1
	scene._update_splice()
	expect(is_equal_approx(scene.avatar.sprite.position.x, blocks.LEFT_DRAWING_OFFSET), "facing left his picture is moved left")
	scene.mode = scene.Mode.WALK
	scene._set_look(scene._look_at(scene.avatar.position.x))

	# the flesh signs are the one filled-in drawing in every minigame
	var tex: Texture2D = scene.tables.FLESH_SIGNS.texture()
	expect(scene.tables._flesh[0].texture == tex and scene.blocks._flesh[0].texture == tex and scene.fire._flesh[0].texture == tex,
		"the offering tables, the blocks and the fire draw the same filled-in flesh sign")

	# what he carries goes with him when he fades
	scene.reset()
	await frames()
	scene._take_sceptres()
	scene.avatar.modulate.a = 0.0
	scene._sceptres[0].follow()
	expect(is_zero_approx(scene._sceptres[0].sprite.self_modulate.a), "the sceptres on his back fade out with him")
	scene.avatar.modulate.a = 1.0
	scene._sceptres[0].follow()
	expect(is_equal_approx(scene._sceptres[0].sprite.self_modulate.a, 1.0), "and come back with him")

	# the offering table won: the seat and the table glow green, then he is back beside the chair facing right
	scene.reset()
	await frames()
	var t = scene.tables
	t.start(52)
	await until_playing(t)
	t._win()
	await seconds(1.0)
	var chair: Sprite2D = scene.pieces.spell52_chair
	var altar: Sprite2D = scene.pieces.spell52_altar
	expect(chair.get_children().any(func(c): return c.has_meta("flash")) and altar.get_children().any(func(c): return c.has_meta("flash")),
		"52: the seat and the table glow green")
	expect(not scene.avatar.visible or scene.avatar.modulate.a < 0.5, "52: he is not back while they glow")
	await seconds(scene.GLOW_WAIT + 1.0)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible and scene.avatar.facing == 1, "52: then he is back, facing right")
	expect(scene.figures.spell52_seated_man.visible and scene.tables.rigs[52].hips.visible, "52: the seated man stays drawn")

	# the water of 59: he becomes the seated man, the water flows, the scene glows, he is back, and the sail flies to him
	scene.reset()
	await frames()
	scene._solve59()
	await seconds(0.3)
	expect(scene.mode == scene.Mode.SCENE, "59: while the water flows he is not walking")
	await seconds(0.4 + scene.STREAM.RUN + 0.2)
	expect(scene.pieces.spell59_seated_man.get_children().any(func(c): return c.has_meta("flash")) and not scene.avatar.visible,
		"59: the scene glows while he is the seated man")
	await seconds(scene.GLOW_WAIT + 0.3)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible, "59: he comes back by himself")
	expect(scene.breaths.flying.size() + scene.breaths.carried.size() == 1, "59: the sail is handed to him")

	print("SURVIVAL FIXES REGRESSIONS %s" % ("OK" if failures.is_empty() else "FAILED: %d" % failures.size()))
	quit(0 if failures.is_empty() else 1)


func until_playing(t) -> void:
	var left := 5.0
	while not t.g.get("playing", false) and left > 0.0:
		await process_frame
		left -= 0.016
