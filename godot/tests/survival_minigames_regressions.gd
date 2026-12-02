## Survival's two new minigames: spell 63's fire dodge (fire63.gd) and spell 50's execution blocks (blocks50.gd).
## Grid: each figure picks as its entry until it is solved; each game is entered, won, lost (with and without a
## was-sceptre) and left with Esc; the view is held while a game runs; the layout fits at 1280x720 and 800x600.
## The timelines are driven step by step (process(delta)) so that each landing is known in advance.
extends SceneTree
## (The shared scripts are loaded at run time: Dangers reads the Scroll autoload, which a compile-time preload here runs too early.)
var DANGERS = null
var FLESH_SIGNS = null
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)


## The opened-out vignette (vignette_frame.gd, as the Dangers fights): across the whole screen, its lines at their
## walking thickness, the camera at the walking zoom and centred on the vignette.
func check_arena(scene, tag: String, outer: Vector2, walking_zoom: Vector2) -> void:
	var st: Dictionary = scene.arena_state
	var vp: Vector2 = scene.get_viewport_rect().size
	expect(not st.is_empty() and st.open == 1.0 and st.frame1.l == 0.0 and st.frame1.r == vp.x and st.frame1.top == st.frame0.top,
		tag + ": the vignette opens out to the edges of the screen, as the Dangers fights' do")
	expect(is_equal_approx(st.frame1.bot, vp.y - scene.hud.bottom_height() - scene.hud.tag_reach() - 4.0) and st.frame1.bot > st.frame0.bot,
		tag + ": the floor drops away: the foot double line moves down to the speaker's tag, as in Dangers")
	expect(scene.camera.zoom == walking_zoom and is_equal_approx(st.line, 6.0 * walking_zoom.x),
		tag + ": the camera keeps its walking zoom, and every line its walking thickness")
	expect(is_equal_approx(scene.camera.position.x, (outer.x + outer.y) / 2.0), tag + ": the view centres the vignette")
	var hidden_faded := true
	for n in st.hidden:
		hidden_faded = hidden_faded and n.modulate.a == 0.0
	expect(st.hidden.size() > 0 and hidden_faded, tag + ": everything else on the scroll fades out")


func frames(count := 4) -> void:
	for i in count:
		await process_frame


func seconds(s: float) -> void:
	await create_timer(s).timeout


func key_press(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	return event


## A point on the drawing of `sprite` that picks as `pick`, or Vector2.INF.
func pick_point(scene, sprite: Sprite2D, pick: String) -> Vector2:
	var image: Image = sprite.texture.get_image()
	for y in range(0, image.get_height(), 4):
		for x in range(0, image.get_width(), 4):
			var at := sprite.to_global(Vector2(x, y))
			if image.get_pixel(x, y).a > 0.5 and scene._pick(at) == pick:
				return at
	return Vector2.INF


## Fire 63: advance its lunge timeline until the phase is `phase` (or the game ends).
func fire_until(scene, phase: String, limit := 900) -> void:
	var n := 0
	while not scene.fire.g.is_empty() and scene.fire.g.get("phase", "") != phase and n < limit:
		scene.fire.process(0.02)
		n += 1


## Fire 63: one lash. Wait for its warning, step to `lane` (0 the fire's left, 1 its right, -1 stays), and run it through.
## Returns the side it came from (-1 left, 1 right).
func burst(scene, lane: int) -> int:
	fire_until(scene, "warn")
	var side: int = scene.fire.g.side
	if lane >= 0:
		scene.fire.dodge(lane)
	fire_until(scene, "wait")
	return side


## Blocks 50: advance the round timeline until the phase is `phase` (or the game ends).
func blocks_until(scene, phase: String, limit := 900) -> void:
	var n := 0
	while not scene.blocks.g.is_empty() and scene.blocks.g.get("phase", "") != phase and n < limit:
		scene.blocks.process(0.02)
		n += 1


func _run() -> void:
	Engine.time_scale = 4.0
	DANGERS = load("res://scripts/dangers/dangers.gd")
	FLESH_SIGNS = load("res://scripts/survival/flesh_signs.gd")
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600)]:
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		root.content_scale_size = Vector2i.ZERO
		root.size = dimensions
		await _check(dimensions)
	print("SURVIVAL MINIGAMES REGRESSIONS " + ("OK" if failures.is_empty() else "FAILED"))
	quit(0 if failures.is_empty() else 1)


func _check(dimensions: Vector2i) -> void:
	var tag := "%dx%d " % [dimensions.x, dimensions.y]
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	scene.reset()
	await frames()
	var fire = scene.fire
	var blocks = scene.blocks
	blocks.side_chance = 0.0     # the falling knives alone, but where the dodge is tested (_dodge)
	var figure: Sprite2D = scene.figures.spell63_water
	var mound: Sprite2D = scene.figures.spell50_mound

	# --- layout: the pieces the games use lie in their pictures, and the fire lanes clear the text
	var sign: Sprite2D = scene.pieces[fire.FIRE]
	expect(is_equal_approx(fire.fire_axis, sign.position.x + sign.texture.get_width() / 2.0), tag + "63: the fire's axis is the middle of the fire sign as drawn")
	expect(absf(fire.place(1) - (figure.position.x + 400.0)) < 30.0 and fire.place(1) > sign.position.x + sign.texture.get_width(),
		tag + "63: his place on the fire's right is where the man is drawn")
	expect(is_equal_approx(fire.place(0) + fire.place(1), 2.0 * fire.fire_axis), tag + "63: his place on the fire's left mirrors it about the fire")
	expect(absf(fire.fire_axis + fire.BEND_REACH - fire.place(1)) < 10.0 and absf(fire.fire_axis - fire.BEND_REACH - fire.place(0)) < 10.0,
		tag + "63: at the full lash the flame's tip is over his place on that side")
	# the man is away from the picture until the game is won; its pieces stay, his pots in the air where he holds them
	expect(not figure.visible and fire.pieces().size() == 6 and fire.pieces().all(func(p): return p.visible),
		tag + "63: the picture is shown without the man: heading, fire, pots and streams as drawn")
	expect(fire.pots().all(func(p): return p.get_parent() == figure.get_parent()), tag + "63: the pots belong to the 63 picture")
	expect(scene._masked.has(fire.LOOK), tag + "63: the man's drawing, pots in hand, is ready as his look")

	# --- flesh signs: one per life, centred over the head, laid out as dangers.gd lays them out
	var signs: Array[Sprite2D] = FLESH_SIGNS.make(scene, 3, 10)
	FLESH_SIGNS.place(signs, 2, Vector2(500.0, 300.0))
	expect(FLESH_SIGNS.texture().get_size() == load(DANGERS.FLESH_PATH).get_size(), tag + "flesh: the sign is Dangers' flesh sign")
	var size: Vector2 = FLESH_SIGNS.texture().get_size() * DANGERS.FLESH_CLOSE
	expect(signs[0].scale == Vector2.ONE * DANGERS.FLESH_CLOSE, tag + "flesh: at the size of the Dangers close fights, which keep the walking zoom too")
	expect(signs[0].visible and signs[1].visible and not signs[2].visible, tag + "flesh: one sign for each life left")
	var left: float = 500.0 - (2.0 * size.x + DANGERS.FLESH_GAP) / 2.0
	expect(is_equal_approx(signs[0].position.x, left) and is_equal_approx(signs[1].position.x, left + size.x + DANGERS.FLESH_GAP)
		and is_equal_approx(signs[0].position.y, 300.0 - DANGERS.FLESH_LIFT - size.y), tag + "flesh: spaced and lifted as the Dangers signs are")
	for s in signs:
		s.queue_free()

	# --- 63: before the gate is used, the picture and its pots are only read; after it, the pots enter until solved
	expect(pick_point(scene, scene.pieces[fire.FIRE], "spell63_water") != Vector2.INF and pick_point(scene, fire.pots()[0], "spell63_water") != Vector2.INF
		and pick_point(scene, fire.pots()[1], "#spell63_water") == Vector2.INF, tag + "63: before the gate is used, the picture and the pots are read, not entered")
	expect(scene._parts("spell63_water") == fire.pieces(), tag + "63: its pieces, the pots in the air among them, glow and read with the picture")
	scene.gate_used = true
	var at63 := pick_point(scene, fire.pots()[0], "#spell63_water")
	expect(at63 != Vector2.INF, tag + "63: the pots pick as the game's entry once the gate is used, until it is solved")
	expect(pick_point(scene, scene.pieces[fire.FIRE], "spell63_water") != Vector2.INF and pick_point(scene, scene.pieces[fire.FIRE], "#spell63_water") == Vector2.INF
		and pick_point(scene, scene.pieces[fire.CAPTION], "#spell63_water") == Vector2.INF, tag + "63: the rest of the picture (the fire, the heading) is still only read")
	expect(scene._special_sprites("#spell63_water") == fire.pots(), tag + "63: hovering the entry glows the pots")
	expect(fire._gap(1) == 2.5 and is_equal_approx(fire._gap(2), 2.4) and is_equal_approx(fire._gap(8), 1.8) and is_equal_approx(fire._gap(12), 1.8),
		tag + "63: lashes come 2.5 s apart, 0.1 s closer each time, never closer than 1.8 s")
	expect(is_equal_approx(fire.WARN, 1.2), tag + "63: the fire flickers 1.2 s before each lash")

	# enter: the click walks him to the libation man's place, and the game begins there
	scene.avatar.min_x = scene.min_x()
	scene.avatar.position.x = 3000.0
	var walking_zoom: Vector2 = scene.camera.zoom
	scene._click_rite(at63)
	scene.avatar._process(100.0)
	scene.avatar._process(0.1)
	scene._process(0.016)
	expect(scene.mode == scene.Mode.FIRE63 and not fire.g.is_empty() and fire.g.get("flesh", -9) == fire.FLESH, tag + "63: the click walks him to the place and begins the game")
	expect(fire.g.lane == 1 and is_equal_approx(scene.avatar.position.x, fire.place(1)), tag + "63: he stands in the libation man's place, on the fire's right")
	expect(scene._look == fire.LOOK and fire.pots().all(func(p): return not p.visible), tag + "63: he becomes the libation man, the pots in his hands")
	expect(not figure.visible and scene.pieces[fire.CAPTION].visible and fire.pieces().filter(func(p): return p.visible) == [scene.pieces[fire.CAPTION]],
		tag + "63: of the picture only the heading stays drawn")
	expect(fire.g.phase == "wait" and fire.g.next == fire._gap(1), tag + "63: the first lunge is due after the first gap")
	expect(fire.g.get("waiting", false) and not fire.g.playing, tag + "63: the view is open and the game waits for [enter]")
	fire.process(5.0)
	fire.dodge(0)
	scene._unhandled_input(key_press(KEY_SPACE))
	expect(fire.g.clock == 0.0 and fire.g.lane == 1 and fire.g.phase == "wait", tag + "63: before [enter] no time passes and he does not step")
	scene._unhandled_input(key_press(KEY_ENTER))
	expect(fire.g.playing and not fire.g.waiting, tag + "63: [enter] begins the game")

	# the vignette opens out across the screen as the Dangers fights' do, at the walking zoom; then the view holds
	await seconds(1.0)
	check_arena(scene, tag + "63", fire.OUTER, walking_zoom)
	expect(fire._fire.scale == Vector2.ONE and scene.avatar.scale == Vector2.ONE, tag + "63: he and the fire keep their drawn size")
	expect(scene.avatar.facing == -1 and not scene.avatar.sprite.flip_h, tag + "63: on the fire's right he faces it, as the man is drawn")
	var zoom_held: Vector2 = scene.camera.zoom
	var x_held: float = scene.camera.position.x
	scene.avatar.position.x = 5000.0
	scene._update_camera(1.0)
	expect(scene.camera.position.x == x_held and scene.camera.zoom == zoom_held, tag + "63: the camera holds while the game runs, however the avatar moves")

	# Esc leaves: the figure whole again, the game not kept
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await seconds(1.5)
	expect(scene.mode == scene.Mode.WALK and fire.g.is_empty() and not scene._solved.has(63), tag + "63: esc leaves the game, unsolved")
	expect(scene.arena_state.is_empty() and figure.position == Vector2(54, 55), tag + "63: the vignette closes back as drawn")
	expect(not figure.visible and fire.pieces().all(func(p): return p.visible) and scene.avatar.keys,
		tag + "63: after esc the picture is back without the man, the pots in the air, and he walks")
	expect(is_equal_approx(scene.avatar.position.x, fire.STAND_AFTER) and scene._look != fire.LOOK, tag + "63: he stands clear of the pots, in his walking look")

	# a lash on his side burns him: the side of the fire he stands on decides it
	scene.reset()
	await frames()
	scene._take_sceptres()
	fire.sides_to_come = [-1, 1, -1, 1, -1, 1, -1, 1]
	fire.start()
	fire.begin_play()
	expect(scene.mode == scene.Mode.FIRE63, tag + "63: the game starts at the place")
	var flesh: int = fire.g.get("flesh", -9)
	expect(burst(scene, 1) == -1 and fire.g.get("flesh", -9) == flesh, tag + "63: a lash to the left misses him on the fire's right")
	expect(burst(scene, 0) == 1 and fire.g.get("flesh", -9) == flesh, tag + "63: a lash to the right misses him on the fire's left")
	while fire._move and fire._move.is_running():
		await process_frame
	scene.avatar._process(0.0)
	expect(scene.avatar.facing == 1 and scene.avatar.sprite.flip_h, tag + "63: on the fire's left he turns to face it (mirrored)")
	# the warning of the next lash (to the left): the flame turns its tail that way, and the left pot on the screen drips
	fire_until(scene, "warn")
	fire.process(0.02)
	expect(fire.g.side == -1 and fire.g.turned == -1 and fire._fire.uv[0].x == 0.0, tag + "63: warned of a lash to the left, the flame keeps its tail to the left, as drawn")
	expect(fire._pot_base(0).x < fire._pot_base(1).x and fire._fire_pot() == 0, tag + "63: the pot dripping is the one on the screen's left, though he faces right")
	expect(fire._drips.size() > 0 and fire._drips.all(func(d): return absf(d.pos.x - fire._pot_base(0).x) < 1.0 or d.pos.y > fire._pot_base(0).y),
		tag + "63: the drips fall from the left pot, the steady pour is the right one")
	expect(burst(scene, -1) == -1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lash to the left catches him on the fire's left and costs a flesh sign")
	fire_until(scene, "warn")
	fire.process(0.02)
	expect(fire.g.side == 1 and fire._fire.uv[0].x == scene.pieces[fire.FIRE].texture.get_width(), tag + "63: warned of a lash to the right, the flame turns its tail to the right")
	while fire.g.phase != "struck":
		fire.process(0.02)
	for i in int((fire.LASH + 0.05) / 0.02):
		fire.process(0.02)
	var tip: float = (fire._fire.polygon[0].x + fire._fire.polygon[1].x) / 2.0
	var foot: float = (fire._fire.polygon[fire.BEND_ROWS * 2 - 2].x + fire._fire.polygon[fire.BEND_ROWS * 2 - 1].x) / 2.0
	expect(absf(tip - fire.place(1)) < 20.0 and absf(foot - fire.fire_axis) < 1.0, tag + "63: at the lash the flame bends from its foot, its tip over his place on the right")
	expect(fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lash to the right misses him on the fire's left again")
	fire_until(scene, "wait")
	expect(burst(scene, 1) == -1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lash to the left misses him on the fire's right")
	expect(burst(scene, 0) == 1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lash to the right misses him on the fire's left")
	expect(burst(scene, 1) == -1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lash to the left misses him on the fire's right")
	expect(burst(scene, 0) == 1, tag + "63: the eighth lash goes to the right, and he is on the fire's left")
	await seconds(1.5)
	expect(scene._solved.has(63) and scene.mode == scene.Mode.WALK and fire.g.is_empty(), tag + "63: eight lashes survived win the game")
	expect(figure.visible and fire.pieces().all(func(p): return p.visible) and not fire._fire.visible,
		tag + "63: after the win the picture is drawn whole again, the man with his pots")
	expect(scene._pick(at63) == "spell63_water", tag + "63: once won, the pots no longer enter the game: they read with the picture")

	# --- 63: a lost game with a was-sceptre to lose begins again with its flesh signs restored
	scene.reset()
	await frames()
	scene._take_sceptres()
	scene.avatar.position.x = fire.place(1)
	fire.sides_to_come = [1, 1, 1, -1, -1, -1, -1, -1]
	fire.start()
	fire.begin_play()
	var sceptres: int = scene._carried.size()
	for i in 3:
		burst(scene, -1)                        # he stays on the fire's right: every lash to the right reaches him
	expect(not fire.g.get("playing", true) and scene._carried.size() == sceptres - 1, tag + "63: the last flesh sign loses the game and a was-sceptre")
	await seconds(2.2)
	expect(scene.mode == scene.Mode.FIRE63 and fire.g.get("waiting", false) and not fire.g.get("playing", true) and fire.g.get("flesh", -9) == fire.FLESH,
		tag + "63: after a loss with a sceptre the game starts over, and waits for [enter]")
	fire.begin_play()
	expect(fire.g.get("playing", false), tag + "63: [enter] begins it again")
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await seconds(1.5)

	# --- 63: lost with none left: he dies (his head falls) and the level begins again from the start
	scene.reset()
	await frames()
	scene._carried.clear()
	scene.avatar.position.x = fire.place(1)
	fire.sides_to_come = [1, 1, 1, -1, -1, -1, -1, -1]
	fire.start()
	fire.begin_play()
	for i in 3:
		burst(scene, -1)
	expect(fire.g.is_empty() or not fire.g.get("playing", true), tag + "63: with no sceptre left, the last flesh sign ends the game")
	await seconds(5.0)
	expect(scene.mode == scene.Mode.WALK and fire.g.is_empty() and scene.avatar.visible, tag + "63: after his death he is back at the start, walking")

	# --- 50: the blocks; the layout first (the mound is only read before the gate is used)
	scene.reset()
	await frames()
	scene.gate_used = false
	expect(pick_point(scene, mound, "spell50_mound") != Vector2.INF and pick_point(scene, mound, "#spell50_mound") == Vector2.INF,
		tag + "50: before the gate is used, the mound is read, not entered")
	scene.gate_used = true
	await frames()
	var walking_zoom50: Vector2 = scene.camera.zoom
	scene.debug_setup50()
	expect(scene.mode == scene.Mode.BLOCKS50 and blocks.g.get("flesh", -9) == blocks.FLESH, tag + "50: the game begins before the middle block")
	expect(not mound.visible and blocks._blocks[0].get_parent() == mound.get_parent(), tag + "50: the mound gives way to the blocks, drawn behind him as the mound is")
	var cell: Vector2 = blocks.OUTER
	var rects: Array[Rect2] = []
	var drawn := true
	for block in blocks._blocks:
		rects.append(Rect2(block.position, block.texture.get_size() * block.scale))
		drawn = drawn and block.scale == Vector2.ONE and block.position.y == mound.position.y and block.texture == mound.texture
	var apart := true
	for i in range(1, rects.size()):
		apart = apart and rects[i - 1].end.x < rects[i].position.x
	expect(rects.size() == blocks.BLOCKS and apart, tag + "50: five blocks in a row, none overlapping")
	expect(drawn and blocks._knives[0].scale == Vector2.ONE and blocks._knives[0].texture == scene.pieces.spell50_knife.texture,
		tag + "50: each block is the mound and each knife the knife cut from it, at their drawn size")
	expect(not scene.pieces.spell50_knife.visible and blocks._knives.all(func(k): return not k.visible), tag + "50: no knife rests on the blocks")
	expect(is_equal_approx(blocks.centre(blocks.START), (cell.x + cell.y) / 2.0), tag + "50: the middle block is at the vignette's centre")
	await seconds(1.0)
	check_arena(scene, tag + "50", cell, walking_zoom50)
	var vp: Vector2 = scene.get_viewport_rect().size
	var seen := Rect2(scene.camera.position - vp / 2.0 / scene.camera.zoom, vp / scene.camera.zoom)
	expect(seen.position.x < rects[0].position.x and rects[rects.size() - 1].end.x < seen.end.x, tag + "50: the five blocks fit on the opened-out screen")
	var zoom_before: Vector2 = scene.camera.zoom
	var x_before: float = scene.camera.position.x
	scene.avatar.position.x = 6100.0
	scene._update_camera(1.0)
	expect(scene.camera.zoom == zoom_before and scene.camera.position.x == x_before, tag + "50: the view holds where it was framed while the game runs")
	scene._unhandled_input(key_press(KEY_RIGHT))
	expect(blocks.g.get("index", -9) == blocks.START + 1, tag + "50: the arrow key steps him one block, in the game and not the walk")
	scene._unhandled_input(key_press(KEY_LEFT))
	expect(blocks.g.get("index", -9) == blocks.START, tag + "50: the other arrow steps him back")
	for facing in [-1, 1]:
		scene.avatar.facing = facing
		scene._update_splice()
		expect(is_equal_approx(scene.avatar.sprite.position.x, -18.0 if facing < 0 else 2.0),
			tag + "50: the drawing sits a little left facing left and a little right facing right")

	# he is the 50 man, whole, wherever he stands among the blocks (no splice)
	scene.avatar.position.x = blocks.centre(0)
	scene._update_splice()
	expect(scene._look == "50" and not scene._splice.visible, tag + "50: he is the 50 man, whole, over the first block")

	# steps stop at the ends of the row
	for i in 6:
		blocks.step(-1)
	expect(blocks.g.get("index", -9) == 0, tag + "50: stepping past the first block stays on it")
	for i in 7:
		blocks.step(1)
	expect(blocks.g.get("index", -9) == blocks.BLOCKS - 1, tag + "50: stepping past the last block stays on it")
	blocks.step(-1)
	blocks.step(-1)
	expect(blocks.g.get("index", -9) == blocks.START, tag + "50: back to the middle block")

	# round by round: he steps onto the safe block before the knives and is never hit
	scene.reset()
	await frames()
	var safe_blocks := [0, 4, 1, 3, 2, 1, 0, 2, 4, 3]
	blocks.picks_to_come = [0] + safe_blocks
	scene.debug_setup50()
	var flesh50: int = blocks.g.get("flesh", -9)
	expect(blocks.g.get("practice", false) and is_equal_approx(blocks.g.timer, blocks.PRACTICE_SHADOW)
		and scene.hud._text == scene._hints.message("survival.blocks50_practice"), tag + "50: the opening practice wave teaches the shadows")
	blocks_until(scene, "rest")
	expect(blocks.g.round == 0 and blocks.g.hits == 0 and blocks.g.flesh == flesh50, tag + "50: a practice hit costs nothing")
	for safe in safe_blocks:
		blocks_until(scene, "shadow")
		expect(blocks.g.get("safe", -9) == safe and blocks.g.phase == "shadow", tag + "50: the round's shadow falls on the four doomed blocks and not on %d" % safe)
		if safe == 0:
			await seconds(0.3)
			var shaded := true
			for i in blocks.BLOCKS:
				shaded = shaded and blocks._shadows[i].visible and ((blocks._shadows[i].modulate.a > 0.0) != (i == safe))
				shaded = shaded and blocks._shadows[i].get_index() < blocks._blocks[i].get_index() \
					and is_equal_approx(blocks._shadows[i].get_rect().get_center().x, blocks.centre(i)) \
					and blocks._shadows[i].get_rect().get_center().y > blocks._blocks[i].position.y + blocks._blocks[i].texture.get_height() - 10.0
			expect(shaded, tag + "50: a shadow gathers at the base of each doomed block, behind it, and none at the safe one")

		while blocks.g.get("index", -9) != blocks.g.get("safe", -9):
			blocks.step(1 if blocks.g.get("safe", -9) > blocks.g.get("index", -9) else -1)
		blocks_until(scene, "knives")
		blocks_until(scene, "rest")
		expect(blocks.g.get("flesh", -9) == flesh50, tag + "50: standing on the safe block, no knife lands on him")
	await seconds(3.0)      # the last round rests, then the vignette closes and he walks
	expect(scene._solved.has(50) and scene.mode == scene.Mode.WALK and blocks.g.is_empty(), tag + "50: ten counted waves survived win the game")
	expect(scene.figures.spell50_mound.visible and not blocks._blocks[0].visible, tag + "50: the mound is drawn again and the blocks are gone")
	expect(scene.arena_state.is_empty(), tag + "50: the vignette closes again")

	# the knives fall from above the screen, past his feet, and fade out
	scene.reset()
	await frames()
	blocks.picks_to_come = [2]
	scene.debug_setup50()
	await seconds(1.0)
	blocks_until(scene, "knives")
	var falling: Array = blocks._knives.filter(func(k): return k.visible)
	var screen_top: float = scene.camera.position.y - scene.get_viewport_rect().size.y / 2.0 / scene.camera.zoom.y
	expect(falling.size() == blocks.BLOCKS - 1 and not blocks._knives[2].visible and falling.all(func(k): return k.position.y + k.texture.get_height() <= screen_top + 1.0),
		tag + "50: a knife over each doomed block starts above the screen, none over the safe one")
	await seconds(blocks.KNIFE_FALL + 0.1)
	expect(blocks._knives.all(func(k): return not k.visible) and blocks._knives[0].position.y > scene.avatar.position.y and blocks._knives[0].modulate.a == 0.0,
		tag + "50: the knives fall on past his feet, fading out, and are gone")

	# a knife on him costs a flesh sign; the last one ends the game and the knife cuts his head off
	scene.reset()
	await frames()
	scene._take_sceptres()
	blocks.picks_to_come = [0, 0, 0, 0]
	scene.debug_setup50()
	blocks_until(scene, "rest") # practice
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	expect(blocks.g.get("flesh", -9) == blocks.FLESH - 1 and blocks.g.get("hits", -9) == 1, tag + "50: a knife on his block costs a flesh sign")
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	expect(not blocks.g.get("playing", true) and blocks.g.get("animating", false), tag + "50: the last flesh sign ends the game, and the knife cuts his head off")
	await frames(3)
	var cut_head: Array = blocks._cut_parts.filter(func(n): return n.texture == scene.pieces.spell50_head.texture)
	var cut_body: Array = blocks._cut_parts.filter(func(n): return n.texture == scene.figures.spell50_walking_man.texture)
	expect(blocks._cut_parts.size() == 2 and cut_head.size() == 1 and cut_body.size() == 1, tag + "50: the cut parts are his head piece and his headless body")
	await seconds(0.8)
	expect(cut_head[0].centered and is_equal_approx(cut_head[0].position.y, scene.avatar.position.y - cut_head[0].texture.get_width() / 2.0), tag + "50: his head has fallen to the ground, on its side")
	await seconds(3.2)
	expect(blocks.g.is_empty() and scene.mode == scene.Mode.WALK and scene._carried.size() == 2 and scene.arena_state.is_empty() and not scene._solved.has(50),
		tag + "50: with a was-sceptre to lose, the game is over: he leaves it with a sceptre less, and it does not begin again")
	expect(scene.avatar.visible and scene.figures.spell50_mound.visible, tag + "50: he is whole again, and the mound is drawn again")

	# lost with none left: he dies and the level starts again
	scene.reset()
	await frames()
	scene._carried.clear()
	blocks.picks_to_come = [0, 0, 0, 0]
	scene.debug_setup50()
	blocks_until(scene, "rest") # practice
	for i in 3:
		blocks_until(scene, "knives")
		blocks_until(scene, "rest")
	expect(not blocks.g.get("playing", true), tag + "50: with no sceptre left, the third knife ends the game")
	await seconds(5.0)
	expect(scene.mode == scene.Mode.WALK and blocks.g.is_empty() and scene.avatar.visible, tag + "50: after his death he is back at the start, walking")

	await _dodge(scene, tag)

	# debug playtest: a setup starts each game and a complete wins it, once
	var actions: Array = scene.playtest_actions()
	expect(actions.size() == 4 and _all_callable(actions), tag + "debug: a setup and a complete for each new game")
	scene.reset()
	await frames()
	scene._carried.clear()
	actions[0][1].call()
	expect(scene.mode == scene.Mode.FIRE63 and not fire.g.is_empty(), tag + "debug: the fire game's setup begins the game")
	actions[1][1].call()
	expect(scene._solved.has(63) and fire.g.is_empty(), tag + "debug: the fire game's complete wins it")
	actions[1][1].call()
	expect(scene._solved.has(63) and fire.g.is_empty(), tag + "debug: completing a finished game again does nothing")
	scene.reset()
	await frames()
	actions[2][1].call()
	expect(scene.mode == scene.Mode.BLOCKS50 and not blocks.g.is_empty(), tag + "debug: the blocks' setup begins the game")
	actions[3][1].call()
	await seconds(0.8)
	expect(scene._solved.has(50) and blocks.g.is_empty() and scene.mode == scene.Mode.WALK, tag + "debug: the blocks' complete wins it")

	scene.free()
	await frames(2)


## Blocks 50, the dodge: [shift] crouches him, the sign flashes, and a knife flies in from the side over his crouched head.
func _dodge(scene, tag: String) -> void:
	var blocks = scene.blocks
	var standing: Image = scene.LOOKS["50"].get_image()
	var crouched: Image = crouch_image(scene, 10)
	var picture_top: float
	# the opening practice round has no side knife; the sign is carried with the caption
	scene.reset()
	await frames()
	blocks.picks_to_come = [2, 2, 2, 2]
	blocks.sides_to_come = [-1, -1]
	scene.debug_setup50()
	await seconds(1.5)      # the view moves to frame the vignette, once
	expect(scene.arena_state.signs.has(scene.pieces.spell50_sign), tag + "50 dodge: the sign is carried with the caption as the vignette opens")
	blocks_until(scene, "rest")
	expect(blocks.sides_to_come.size() == 2 and blocks.g.get("round", -1) == 0, tag + "50 dodge: the practice round sends no side knife")
	expect(scene.hud._text == scene._hints.message("survival.blocks50_practice"), tag + "50 dodge: practice keeps its own instruction")
	# after the practice, the counted rounds' instruction mentions the crouch
	blocks_until(scene, "shadow")
	expect(scene.hud._text == scene._hints.message("survival.blocks50_dodge"), tag + "50 dodge: the counted rounds' instruction teaches [shift]")

	# [shift] crouches him frame by frame in CROUCH_TIME, and back up; he cannot step while crouched
	var stand_texture: Texture2D = scene.avatar.sprite.texture
	blocks.g.force_crouch = true
	for i in 5:
		blocks.process(0.02)
	expect(blocks._crouch_frame > 0 and blocks._crouch_frame < 10 and scene.avatar.sprite.texture != stand_texture, tag + "50 dodge: holding [shift] takes him down through the frames")
	blocks.step(1)
	expect(blocks.g.index == blocks.START, tag + "50 dodge: he cannot step while crouched")
	for i in int(blocks.CROUCH_TIME / 0.02) + 2:
		blocks.process(0.02)
	expect(blocks._crouch_frame == 10 and scene.avatar.sprite.texture == blocks._crouch[10], tag + "50 dodge: held, he is fully crouched within CROUCH_TIME")
	blocks.g.force_crouch = false
	for i in int(blocks.CROUCH_TIME / 0.02) + 2:
		blocks.process(0.02)
	expect(blocks._crouch_frame == 0 and scene.avatar.sprite.texture == stand_texture, tag + "50 dodge: released, he stands again, in his own picture")
	blocks.step(1)
	expect(blocks.g.index == blocks.START + 1, tag + "50 dodge: standing, he steps")
	blocks.step(-1)
	await seconds(0.3)

	# a counted round with a knife from the left: the sign flashes, then the knife crosses over his head
	blocks_until(scene, "warn")
	expect(blocks.g.phase == "warn" and blocks.g.side == -1 and is_equal_approx(blocks.g.timer, blocks.SIDE_WARN), tag + "50 dodge: once the falling knives have passed, the sign flashes before the side knife")
	var red := false
	var plain_between := false
	for i in int(blocks.SIDE_WARN / 0.02) - 2:
		blocks.process(0.02)
		red = red or scene.pieces.spell50_sign.modulate != Color.WHITE
	expect(red and not blocks._side.visible, tag + "50 dodge: the sign goes red while the knife is not yet in")
	blocks.g.force_crouch = true
	blocks_until(scene, "side")
	var screen_left: float = scene.camera.position.x - scene.get_viewport_rect().size.x / 2.0 / scene.camera.zoom.x
	var screen_right: float = scene.camera.position.x + scene.get_viewport_rect().size.x / 2.0 / scene.camera.zoom.x
	expect(blocks.g.phase == "side" and scene.pieces.spell50_sign.modulate == Color.WHITE, tag + "50 dodge: the sign is plain again as the knife flies")
	expect(blocks._side.visible and blocks._side.position.x + blocks._side_ink.end.x <= screen_left + 0.01 and not blocks._side.flip_h and blocks._side.rotation > 0.0,
		tag + "50 dodge: from the left the knife starts off the screen, its tip leading to the right")
	picture_top = blocks._picture_top()
	var tops_last: int = blocks._crouch_tops[blocks._crouch_tops.size() - 1]
	var lowest: float = blocks._side.position.y + blocks._side_ink.end.y - picture_top
	expect(lowest > 4.0 and lowest < tops_last, tag + "50 dodge: the knife flies low enough to meet his standing head and above his crouched one (row %.1f; crouched top row %d)" % [lowest, tops_last])
	var cut_standing := false
	var cut_crouched := false
	var knife_x: Array = []
	var flesh: int = blocks.g.flesh
	while blocks.g.get("playing", false) and blocks.g.phase == "side":
		blocks.process(0.004)
		cut_crouched = cut_crouched or knife_on_him(scene, crouched)
		knife_x.append(blocks._side.position.x)
	expect(not cut_crouched and blocks.g.flesh == flesh and not blocks.g.hit, tag + "50 dodge: crouched, the knife never touches him and costs nothing")
	expect(knife_x[0] < knife_x[knife_x.size() - 1] and blocks._side.position.x - blocks._side_ink.end.x >= screen_right - 0.01 and not blocks._side.visible, tag + "50 dodge: it crosses the whole screen and is gone")
	expect(blocks.g.phase == "rest", tag + "50 dodge: the round rests only once the knife has left the screen")
	blocks_until(scene, "shadow")
	expect(blocks.g.phase == "shadow", tag + "50 dodge: then the falling knives go on")

	# standing, the same knife from the right takes a flesh sign
	blocks.sides_to_come = [1]
	blocks.g.force_crouch = false
	blocks_until(scene, "warn")
	blocks_until(scene, "side")
	expect(blocks._side.visible and blocks._side.position.x - blocks._side_ink.end.x >= screen_right - 0.01 and blocks._side.flip_h and blocks._side.rotation < 0.0,
		tag + "50 dodge: from the right the knife starts off the screen, its tip leading to the left")
	flesh = blocks.g.flesh
	var first_touch := INF
	var cut_at := INF
	while blocks.g.get("playing", false) and blocks.g.phase == "side":
		blocks.process(0.004)
		var touching := knife_on_him(scene, standing)
		cut_standing = cut_standing or touching
		if touching and first_touch == INF:
			first_touch = blocks._side.position.x
		if blocks.g.flesh < flesh and cut_at == INF:
			cut_at = blocks._side.position.x
	expect(cut_standing and blocks.g.flesh == flesh - 1 and blocks.g.hits == 1, tag + "50 dodge: standing, he is cut once as it crosses him, and it costs a flesh sign")
	expect(absf(cut_at - first_touch) <= blocks.HIT_STEP + 5.0, tag + "50 dodge: the cut comes when the ink first touches him, not before (cut at %.1f, first contact %.1f)" % [cut_at, first_touch])

	# released too early: still crouched when the tip arrives, but up while the knife is still over him, he is cut
	blocks_until(scene, "shadow")
	blocks.sides_to_come = [-1]
	blocks.g.force_crouch = true
	blocks_until(scene, "side")
	flesh = blocks.g.flesh
	var released := false
	while blocks.g.get("playing", false) and blocks.g.phase == "side":
		blocks.process(0.004)
		if not released and blocks._side.position.x + blocks._side_ink.end.x > scene.avatar.position.x + scene.avatar.sprite.position.x - blocks._body_half:
			blocks.g.force_crouch = false
			released = true
	expect(released and blocks.g.flesh == flesh - 1, tag + "50 dodge: standing up while the knife is still over him costs a flesh sign")

	# the last flesh sign taken by a side knife cuts his head off, the knife gone
	scene.reset()
	await frames()
	scene._take_sceptres()
	blocks.picks_to_come = [2, 2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)      # the view moves to frame the vignette, once
	blocks_until(scene, "rest")
	blocks_until(scene, "shadow")
	blocks.g.flesh = 1
	blocks_until(scene, "side")
	while blocks.g.get("playing", false) and blocks.g.phase == "side":
		blocks.process(0.004)
	expect(not blocks.g.get("playing", true) and blocks.g.get("animating", false) and not blocks._side.visible and blocks._crouch_frame == 0,
		tag + "50 dodge: the last flesh sign taken by a side knife ends the game: the knife is gone and he stands")
	await seconds(3.2)

	# leaving while crouched and while the sign flashes puts everything back
	scene.reset()
	await frames()
	blocks.picks_to_come = [2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)      # the view moves to frame the vignette, once
	blocks_until(scene, "rest")
	blocks_until(scene, "warn")
	blocks.g.force_crouch = true
	for i in 20:
		blocks.process(0.02)
	expect(blocks._crouch_frame > 0 and scene.pieces.spell50_sign.modulate != Color.WHITE, tag + "50 dodge: crouched while the sign flashes")
	blocks.leave()
	await seconds(1.0)
	expect(scene.pieces.spell50_sign.modulate == Color.WHITE and blocks._crouch_frame == 0 and not blocks._side.visible and blocks.g.is_empty(),
		tag + "50 dodge: leaving puts the sign, the knife and his pose back")

	# the knife's rounds are chance: with the chance at 0 none comes, at 1 each counted round sends one
	blocks.side_chance = 0.0
	blocks.picks_to_come = [2, 2, 2]
	scene.reset()
	await frames()
	scene.debug_setup50()
	await seconds(1.5)      # the view moves to frame the vignette, once
	blocks_until(scene, "rest")
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	expect(blocks.g.get("side", 9) == 0, tag + "50 dodge: with no chance no side knife comes")
	blocks.side_chance = 1.0
	blocks_until(scene, "shadow")
	blocks_until(scene, "knives")
	blocks_until(scene, "warn")
	expect(blocks.g.phase == "warn" and blocks.g.side != 0, tag + "50 dodge: with the chance at 1 every counted round sends one, from a random side")
	blocks.side_chance = 0.0
	scene.reset()
	await frames()


## The crouch's frame `i` on the canvas of his standing picture, as the game makes it (unmasked).
func crouch_image(scene, i: int) -> Image:
	var blocks = scene.blocks
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(blocks.SHEET + ".json"))
	var sheet: Image = (load(blocks.SHEET + ".png") as Texture2D).get_image()
	var base: Image = scene.LOOKS["50"].get_image()
	var whole: Dictionary = scene.level.avatars["avatar_50"]
	var frame := Image.create_empty(base.get_width(), base.get_height(), false, Image.FORMAT_RGBA8)
	frame.blit_rect(sheet, Rect2i(i * int(info.w), 0, int(info.w), int(info.h)), Vector2i(int(info.x - whole.x), int(info.y - whole.y)))
	return frame


## Whether any ink of the side knife, as it lies now, is over ink of `figure` (his picture as the avatar's sprite lays it out).
func knife_on_him(scene, figure: Image) -> bool:
	var blocks = scene.blocks
	var knife: Sprite2D = blocks._side
	var picture: Image = knife.texture.get_image()
	var turn := Transform2D(knife.rotation, Vector2.ZERO)
	var middle := Vector2(picture.get_size()) / 2.0
	var left: float = scene.avatar.position.x + scene.avatar.sprite.position.x - figure.get_width() / 2.0
	var top: float = blocks._picture_top()
	for y in picture.get_height():
		for x in picture.get_width():
			if picture.get_pixel(x, y).a > 0.25:
				var p := Vector2(x + 0.5, y + 0.5) - middle
				if knife.flip_h:
					p.x = -p.x
				var at: Vector2 = knife.position + turn * p
				var fx := int(floorf(at.x - left))
				var fy := int(floorf(at.y - top))
				if scene.avatar.sprite.flip_h:
					fx = figure.get_width() - 1 - fx
				if fx >= 0 and fx < figure.get_width() and fy >= 0 and fy < figure.get_height() and figure.get_pixel(fx, fy).a > 0.25:
					return true
	return false


func _all_callable(actions: Array) -> bool:
	for entry in actions:
		if not (entry[1] is Callable and entry[1].is_valid()):
			return false
	return true
