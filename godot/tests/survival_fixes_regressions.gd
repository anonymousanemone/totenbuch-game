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

	# the figures beyond the double lines move out with the opening vignette and are home again once it is closed
	var w = scene.widen
	w.cell = w.CELLS[45]
	w._gather_neighbours()
	var placed: Array = w._neigh.duplicate()
	w._set_amount(0.4)
	expect(not w._neigh.is_empty() and w._neigh.any(func(n): return not is_equal_approx(n.node.position.x, n.home)), "the opening vignette moves the figures beyond its lines")
	w._set_amount(0.0)
	expect(w._neigh.is_empty() and placed.all(func(n): return n.node.position.x == n.home), "closed again, the figures beyond the lines are back where they stood")

	# a column that has slid away leaves its foreground column nothing to hide: its papyrus no longer covers the rules beside it
	var fg: Node = scene.get_node("WallText")
	var col4: Node = scene.get_node("WallText/Spell54")
	var col5: Node = scene.get_node("WallText/Spell52")
	for sp in [52, 53]:
		w.cell = w.CELLS[sp]
		w.walls = w.WALLS[sp]
		w.left_stays = sp in w.LEFT_STAYS
		w.amount = 1.0
		w.lowered = 1.0
		w._place_walls()
		expect(not col5.visible and col4.visible == (sp == 52), "%d: the foreground column over a slid column is hidden, the others are not" % sp)
		expect(w._stops[0].visible and w._ink[0].position.y == w.REST and w.REST > w.GROUND_BOTTOM, "%d: a slid column rests under the double ground line, which the gap-stoppers carry across where it stood" % sp)
		var verticals: Sprite2D = scene.get_node("Strip/MoveableVert")
		var rests: Array = w._vert_rest.filter(func(r): return r.visible)
		var spans: Array = rests.map(func(r): return Vector2(r.position.x, r.position.x + r.region_rect.size.x))
		var line_in_wall := func(x: float) -> bool: return spans.any(func(v): return x >= v.x and x < v.y)
		for i in w.walls.size():
			var wall: Vector2 = w.walls[i]
			var paper: ColorRect = w._paper[i]
			expect(paper.visible and paper.position == Vector2(wall.x, w._ink[i].position.y) and paper.size.x == wall.y - wall.x and paper.size.y > 0.0
				and paper.material == w._column_at(wall.x).get_node("Papyrus").material, "%d: column %d's papyrus slides down with its text, at its width" % [sp, i])
			expect(not verticals.visible and not line_in_wall.call(wall.y - 3.0) and w._lines[i].visible and w._lines[i].position.y == verticals.position.y + w.REST - w.RULE.y,
				"%d: column %d's own rules are not left standing: they slide with it" % [sp, i])
		expect(line_in_wall.call(w.cell.x + 2.0) and line_in_wall.call(w.cell.y - 2.0), "%d: the vignette's own double lines stay drawn" % sp)
		for i in w.walls.size():
			var stretch: Array = w._stretch(w.walls[i])
			expect(w._stops[i].position.x == stretch[0] and w._stops[i].region_rect.size.x == stretch[1] - stretch[0] and w._stops[i].region_rect.size.y == w.GROUND_BOTTOM - w.GROUND
				and stretch[0] <= w.walls[i].x and stretch[1] >= w.walls[i].y - 6.0, "%d: the gap-stoppers' stretch under column %d covers it" % [sp, i])
		if sp == 53:
			expect(w._ink[1].position.y == w.REST and w._stops[1].visible and not col4.visible,
				"53: a slid column beyond the lines is under the double ground line too, and its foreground column is hidden")
	w.lowered = 0.0
	w.amount = 0.0
	w._place_walls()
	expect(fg.get_children().all(func(c): return c.visible), "back as drawn, every column of text shows again")
	expect(scene.get_node("Strip/MoveableVert").visible and w._vert_rest.all(func(r): return not r.visible) and w._paper.all(func(p): return not p.visible),
		"back as drawn, the moveable lines are drawn whole and no papyrus slides")
	# 57: the sign57 sign drawn in its column slides down with it, and is back where it was drawn once the column is up
	var sign57: Sprite2D = scene.pieces.breath_loc2
	var sign57_y := sign57.position.y
	w.cell = w.CELLS[57]
	w.walls = w.WALLS[57]
	w.lowered = 1.0
	w._place_walls()
	expect(sign57.position.y == sign57_y + w.REST - w.RULE.y and scene.pieces.breath_loc1.position.y == w._sign_home[scene.pieces.breath_loc1],
		"57: the sign57 sign in its column slides down with the text; the signs elsewhere stay")
	w.lowered = 0.0
	w._place_walls()
	expect(sign57.position.y == sign57_y, "57: the column back up, its sign57 sign is where it was drawn")
	w._set_amount(0.0)

	# the frame's double lines that can move away are a sprite of their own over the strip, which holds none of their ink
	var lines: Sprite2D = scene.get_node("Strip/MoveableVert")
	var drawn: Dictionary = scene.level.moveable_vert
	var strip_image: Image = scene.get_node("Strip").texture.get_image()
	var lines_image := lines.texture.get_image()
	expect(lines.position == Vector2(drawn.x, drawn.y) and lines.texture.get_size() == Vector2(drawn.w, drawn.h),
		"the moveable lines lie over the strip where they were drawn")
	var apart := true
	for cell in w.CELLS.values():
		for x in [cell.x + 2.0, cell.y - 2.0]:     # inside the outer stroke of each vignette's two double lines
			apart = apart and lines_image.get_pixel(int(x - drawn.x), 300 - int(drawn.y)).a > 0.5 and strip_image.get_pixel(int(x), 300).a == 0.0
	expect(apart, "each vignette's double lines are in the moveable layer, not in the strip")
	for line in [scene.get_node("Figures/Line43_44"), scene.get_node("SpliceLines/Line49_50"), scene.get_node("SpliceLines/Line50_51")]:
		expect(line.get_node("Lines").texture.get_image().get_pixel(2, 100).a > 0.5 and line.texture.get_image().get_pixel(2, 106).a == 0.0,
			"%s is the frame's rules with the moveable line laid over them" % line.name)

	# the gap-stoppers (their own layer in the .mdp) are the double ground line where each sliding column stood, and the strip holds none of it there
	var stops: Dictionary = scene.level.gap_stoppers
	var stops_image: Image = w._stops[0].texture.get_image()
	expect(stops_image.get_size() == Vector2i(stops.w, stops.h) and stops.y == w.GROUND and stops.y + stops.h == w.GROUND_BOTTOM, "the gap-stoppers are the double ground line's rows")
	var stopped := true
	for wall: Vector2 in w.WALLS.values().reduce(func(all, v): return all + v, []):
		var stretch: Array = w._stretch(wall)
		var mid := int((wall.x + wall.y) / 2.0)
		stopped = stopped and strip_image.get_pixel(mid, 528).a == 0.0 and stops_image.get_pixel(mid - int(stops.x), 2).a > 0.5 and stops_image.get_pixel(mid - int(stops.x), 16).a > 0.5 \
			and stops_image.get_pixel(mid - int(stops.x), 9).a == 0.0 \
			and strip_image.get_pixel(int(stretch[0]) + 2, 528).a > 0.5 and strip_image.get_pixel(int(stretch[1]) - 1, 528).a > 0.5     # and it meets the line either side
	expect(stopped, "each column's stretch of the strip's double ground line is open and the gap-stoppers fill it, meeting the line on both sides")

	# the seat sign, the oar and the feather are parts of their captions
	for pair in [["spell47_seat", "spell47_caption_1038"], ["spell48_oar", "spell48_caption_1041"], ["spell48_feather", "spell48_caption_1041"]]:
		scene.gate_used = false
		var at := ink_point(scene.pieces[pair[0]])
		expect(scene._pick(at) == pair[1], "%s is read as its caption %s" % pair)
		expect(scene._parts(pair[1]).has(scene.pieces[pair[0]]), "%s glows with its caption" % pair[0])
	scene.gate_used = true
	scene.claimed = false
	var seat_at := ink_point(scene.pieces.spell47_seat)
	expect(scene._pick(seat_at) == "#claim" and scene._special_sprites("#claim") == [scene.pieces.spell47_seat],
		"while a claim waits, the seat sign still claims, and it glows alone (part for whole, as the knife sign)")
	scene.claimed = true
	expect(scene._pick(seat_at) == "spell47_caption_1038", "once the dwelling is claimed, the seat sign reads its caption")
	scene.claimed = false

	# the knife sign flashes red until the blocks are passed, glows alone and says what it is for (as Dangers' heka signs)
	var knife: Sprite2D = scene.pieces.spell50_sign
	var knife_at := ink_point(knife)
	scene._solved.erase(50)
	var reds := []
	for i in 12:      # the pulse runs on wall-clock time: sample about a second of it
		scene._process(0.016)
		reds.append(knife.modulate.r)
		await create_timer(0.1, true, false, true).timeout
	expect(reds.max() > 1.2 and reds.max() > reds.min() + 0.2, "the knife sign pulses red while the blocks are not passed")
	expect(scene._pick(knife_at) == "#spell50_sign" and scene._special_sprites("#spell50_sign") == [knife],
		"the knife sign is picked on its own and glows alone")
	var prior_line: String = scene.hud._text
	scene._use("#spell50_sign", knife_at)
	expect(scene.hud._text == scene._hints.message("survival.knife_sign") and scene._hints.message("survival.knife_sign") != "" and scene.hud._text != prior_line,
		"clicking the knife sign says its own line")
	scene._solved[50] = true
	scene._process(0.016)
	expect(knife.modulate.is_equal_approx(Color.WHITE) and scene._pick(knife_at) == "spell50_caption_1046",
		"once the blocks are passed the knife sign stops flashing and reads its caption")
	scene._solved.erase(50)

	# the sign for filth is part of 52's caption: it is read as the caption and glows with it
	var filth: Sprite2D = scene.pieces.spell52_excrement
	expect(scene._pick(ink_point(filth)) == "spell52_caption_1049" and scene._parts("spell52_caption_1049").has(filth),
		"52: the filth sign is read as its caption and glows with it")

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
	expect(scene._look == "48" and is_equal_approx(scene.avatar.sprite.position.y, -scene.FEET_LIFT["48"]),
		"the 48 man's feet sit on the ground rule")

	# the blocks: his picture's side offset, by the way he faces
	var blocks = scene.blocks
	expect(blocks.drawing_offset(-1) == blocks.LEFT_DRAWING_OFFSET and blocks.drawing_offset(1) == blocks.RIGHT_DRAWING_OFFSET
		and blocks.RIGHT_DRAWING_OFFSET > 0.0 and blocks.LEFT_DRAWING_OFFSET < 0.0, "in the blocks he sits further right facing right and further left facing left")
	scene.mode = scene.Mode.BLOCKS50
	scene.avatar.facing = 1
	scene._update_avatar_look()
	expect(is_equal_approx(scene.avatar.sprite.position.x, blocks.RIGHT_DRAWING_OFFSET), "facing right his picture is moved right")
	scene.avatar.facing = -1
	scene._update_avatar_look()
	expect(is_equal_approx(scene.avatar.sprite.position.x, blocks.LEFT_DRAWING_OFFSET), "facing left his picture is moved left")
	scene.mode = scene.Mode.WALK
	scene._update_avatar_look()

	# the flesh signs are the one filled-in drawing in every minigame
	var tex: Texture2D = scene.tables.FLESH_SIGNS.texture()
	expect(scene.tables._flesh[0].texture == tex and scene.blocks._flesh[0].texture == tex,
		"the offering tables and the blocks draw the same filled-in flesh sign")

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

	# 53: the offerings glow with the table; he appears only once the glow is over, and then the sail comes down from above the screen
	scene.reset()
	await frames()
	t.start(53)
	await until_playing(t)
	for key in t.PARTS:
		scene.pieces[key].visible = true      # (as if every part had been caught)
	t._win()
	await seconds(1.0)
	expect(t.PARTS.all(func(k): return scene.pieces[k].get_children().any(func(c): return c.has_meta("flash"))), "53: the loaves and the rest on the table glow green with it")
	expect(not scene.avatar.visible or scene.avatar.modulate.a < 0.5, "53: he is not back while they glow")
	var waited := 0.0
	while waited < scene.GLOW_WAIT + 3.0 and not (scene.avatar.visible and scene.avatar.modulate.a > 0.0):
		await frames(1)
		waited += 0.016
	expect(scene.breaths.flying.is_empty() and scene.breaths.carried.is_empty(), "53: no sail yet while he is only appearing")
	waited = 0.0
	while waited < 2.0 and scene.breaths.flying.is_empty():
		await frames(1)
		waited += 0.016
	var screen_top: float = (scene.get_canvas_transform().affine_inverse() * Vector2.ZERO).y
	expect(scene.breaths.flying.size() == 1 and scene.avatar.modulate.a == 1.0, "53: once he has appeared, a sail flies to him")
	if scene.breaths.flying.size() == 1:
		var sail: MoveableObject = scene.breaths.flying[0]
		expect(sail.sprite.global_position.y + sail.sprite.texture.get_height() <= screen_top + 40.0, "53: it comes down from above the screen")
	await seconds(scene.breaths.FLIGHT + 0.3)
	expect(scene.breaths.carried.size() == 1 and scene.mode == scene.Mode.WALK, "53: it lands in his hands")

	# the water of 59: he becomes the seated man, the water flows, the scene glows, he is back, and the sail flies to him
	scene.reset()
	await frames()
	var heard_win59 := []
	var listen_win59 := func(id): heard_win59.append(id)
	root.get_node("Audio").played.connect(listen_win59)
	scene._solve59()
	await seconds(0.3)
	expect(scene.mode == scene.Mode.SCENE, "59: while the water flows he is not walking")
	await seconds(0.4 + scene.STREAM.RUN + 0.2)
	expect(scene.pieces.spell59_seated_man.get_children().any(func(c): return c.has_meta("flash")) and not scene.avatar.visible,
		"59: the scene glows while he is the seated man")
	await seconds(scene.GLOW_WAIT + 0.3)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible, "59: he comes back by himself")
	expect(scene.breaths.flying.size() + scene.breaths.carried.size() == 1, "59: the sail is handed to him")
	root.get_node("Audio").played.disconnect(listen_win59)
	expect(not heard_win59.any(func(id): return id.begins_with("survival.59.note")), "59: winning plays no water notes, as no line flashes")

	# the sign for "not" is a part of its caption, and flashes red for a click that follows another
	scene.gate_used = true
	var tm: Sprite2D = scene.pieces.spell45_tm
	var tm_at := ink_point(tm)
	scene.mode = scene.Mode.WALK
	expect(scene._pick(tm_at) == "spell45_caption_1033" and scene._parts("spell45_caption_1033") == [tm], "the sign for not is read as its caption and glows with it")
	expect(scene._special_sprites("#spell45_tm") == [scene.figures.spell45_caption_1033, tm], "while he steadies the mummy it glows with the whole caption")
	scene.mode = scene.Mode.MUMMY
	scene._swing = 0.15           # mid-swing: neither steady nor falling for the next moment
	Engine.time_scale = 1.0       # the flash is a matter of tenths of a second: played at real speed
	scene.click_tm()
	await seconds(scene.TM_HOLD * 0.5)
	expect(tm.modulate.is_equal_approx(UI.inked(UI.RED)), "a click on the sign turns it red")
	await seconds(scene.TM_HOLD * 0.5 + scene.TM_FADE * 0.5)
	expect(not tm.modulate.is_equal_approx(UI.inked(UI.RED)) and not tm.modulate.is_equal_approx(Color.WHITE), "it is fading back to ink")
	scene.click_tm()
	await seconds(scene.TM_HOLD * 0.5)
	expect(tm.modulate.is_equal_approx(UI.inked(UI.RED)), "a second click turns it red again, whatever the first one's fade was doing")
	await seconds(scene.TM_HOLD + scene.TM_FADE + 0.3)
	expect(tm.modulate.is_equal_approx(Color.WHITE), "and it fades back to ink")
	Engine.time_scale = 4.0
	scene.mode = scene.Mode.WALK

	# the knocked-off head: it keeps to the room, bounces on the ground and comes to rest on its side
	var ground: float = scene.widen.GROUND
	var wall := 8100.0
	var head_size: Vector2 = scene.pieces.spell45_mummy_head.texture.get_size()
	var path: PackedVector2Array = scene._head_fall_path(Vector2(wall - 20.0, 300.0), wall - head_size.x / 2.0, ground - head_size.x / 2.0)
	var lowest := -INF
	var bounces := 0
	var going_down := true
	var left_of_wall := true
	for i in path.size():
		left_of_wall = left_of_wall and path[i].x <= wall - head_size.x / 2.0 + 0.01
		lowest = maxf(lowest, path[i].y)
		if i > 0:
			var down := path[i].y >= path[i - 1].y
			if not down and going_down and path[i - 1].y >= ground - head_size.x / 2.0 - 0.01:
				bounces += 1
			going_down = down
	expect(left_of_wall, "its head never passes through the line")
	expect(is_equal_approx(lowest, ground - head_size.x / 2.0) and is_equal_approx(path[path.size() - 1].y, ground - head_size.x / 2.0), "it falls to the ground rule and lies on it")
	expect(bounces >= 1, "it bounces after the first landing")
	expect(path[1].y < path[0].y, "the blow sends it up first")
	expect(path[path.size() - 1].x < path[0].x, "thrown back from the line, it ends further from it than it began")
	expect(path.size() * scene.HEAD_STEP > 0.8 and path.size() * scene.HEAD_STEP < 3.0, "the fall takes a believable moment")

	# the steadiness bar: upright, solid, fuller as the mummy steadies
	expect(scene.GAUGE_SIZE.y > scene.GAUGE_SIZE.x, "the steadiness bar is upright")

	# the gate without a sceptre has its own death line
	expect(scene._hints.message("survival.gate_died") != scene._hints.message("survival.died") and scene._hints.message("survival.gate_died") != "", "the gate's death line is its own")

	# Hint: the explore line before the gate; the dwelling's ladder at the pylon; the nearest puzzle's Find; the
	# ladders headlong and with sails in hand; the explore line once all is done
	scene.reset()
	await frames()
	var h = scene._hints
	var ladder := func(puzzle: String, phase: String, i: int) -> String:
		return h.data.puzzles[puzzle].hints.phases[phase][i].text
	scene.hint()
	expect(scene.hud._text == h.hint_message("survival.explore"), "before the gate, Hint gives the explore line")
	scene.gate_used = true
	scene.claimed = false
	scene.avatar.position.x = scene.pieces.spell47_seat.global_position.x
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.47", "claim", 0)), "at the unclaimed dwelling, Hint starts its ladder")
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.47", "claim", 1)), "a second press goes one rung on")
	scene.claimed = true
	scene.avatar.position.x = scene.pieces.spell53_offering_table.global_position.x
	scene.hint()
	expect(scene.hud._text == h.find("survival.53"), "walking, Hint finds the nearest unfinished puzzle")
	scene.avatar.position.x = scene.pieces[scene.BREATHS.LOCS[0]].global_position.x
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.sails", "find", 0)), "at a hidden sail, Hint starts the sails' ladder")
	scene.upside = true
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.51", "upside", 0)), "headlong, Hint starts the upside-down ladder")
	scene.upside = false
	scene.breaths.give_sail(scene.pieces[scene.BREATHS.LOCS[0]].texture, Vector2.INF, true)
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.sails", "give", 0)), "with a sail in hand, Hint starts the giving ladder")
	scene.mode = scene.Mode.BLOCKS50
	expect(scene._hint_allowed(), "in 50, which has hints, Hint can be pressed")
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.50", "side", 0)), "in 50, Hint starts the side knife's ladder")
	for m in [scene.Mode.MUMMY, scene.Mode.TABLE, scene.Mode.WATER57]:
		scene.mode = m
		expect(not scene._hint_allowed(), "a minigame with no hints greys out Hint: mode %d" % m)
	scene.mode = scene.Mode.WALK
	scene.reset()
	await frames()
	scene.gate_used = true
	scene.claimed = true
	for n in [50, 52, 53, 57]:
		scene._solved[n] = true
	for key in scene.BREATHS.LOCS:
		scene.breaths.taken[key] = true
	scene.hint()
	expect(scene.hud._text == h.hint_message("survival.explore"), "with every puzzle done, Hint gives the explore line")
	# every minigame solved, one sail still to find, the avatar far from it: the sails' find ladder, not the explore line
	scene.reset()
	await frames()
	scene.gate_used = true
	scene.claimed = true
	for n in [50, 52, 53, 57]:
		scene._solved[n] = true
	for key in scene.BREATHS.LOCS.slice(1):
		scene.breaths.taken[key] = true
	scene.avatar.position.x = scene.pieces[scene.BREATHS.LOCS[0]].global_position.x + 1000.0 * scene._unit
	scene.hint()
	expect(scene.hud._text.begins_with(ladder.call("survival.sails", "find", 0)), "every minigame solved and one sail unfound, far away: Hint starts the sails' find ladder, not the explore line")
	# the sails: the last one given says the sails' success line
	scene.reset()
	await frames()
	scene.breaths.give_sail(scene.pieces[scene.BREATHS.LOCS[0]].texture)
	expect(scene.hud._text == h.text("survival.sails", "feedback", "found"), "a sail found says so")
	var hands: Array = scene.BREATHS.HANDS
	for key in hands.slice(0, hands.size() - 1):
		scene.breaths.filled[key] = true
	var sail = scene.breaths.carried[0]
	var last: Sprite2D = scene.pieces[hands[hands.size() - 1]]
	var from: Vector2 = sail.sprite.to_global(sail.sprite.get_rect().get_center())
	scene.breaths.start_drag(sail, from)
	scene.breaths.drag(last.to_global(last.get_rect().get_center()))
	scene.breaths.drop()
	expect(scene.hud._text == h.text("survival.sails", "success"), "the last sail given says the sails' success line")

	print("SURVIVAL FIXES REGRESSIONS %s" % ("OK" if failures.is_empty() else "FAILED: %d" % failures.size()))
	quit(0 if failures.is_empty() else 1)


func until_playing(t) -> void:
	var left := 5.0
	while not t.g.get("playing", false) and left > 0.0:
		if t.g.get("waiting", false):
			t.begin_play()
		await process_frame
		left -= 0.016
