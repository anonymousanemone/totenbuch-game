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


## Fire 63: one lunge. Wait for its warning, step to `lane` (-1 stays), and run it through its landing.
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
	var figure: Sprite2D = scene.figures.spell63_water
	var mound: Sprite2D = scene.figures.spell50_mound

	# --- layout: the pieces the games use lie in their pictures, and the fire lanes clear the text
	var picture := figure.texture.get_size()
	expect(fire.FIRE_RECT.end.x <= picture.x and fire.FIRE_RECT.end.y <= picture.y and fire.HEAD_RECT.end.x <= picture.x,
		tag + "63: the fire sign and the heading lie inside the picture")
	for rect in fire.POT_RECTS:
		expect(rect.end.x <= picture.x and rect.end.y <= picture.y, tag + "63: each bowl lies inside the picture")
	expect(fire.LANES[0] - 75.0 > 30.0 + 147.0, tag + "63: the left lane clears the foreground column, which covers him there")
	expect(fire.LANES[0] < fire.HOME_X and fire.HOME_X < fire.LANES[1], tag + "63: the place lies between the two lanes")
	expect(absf((fire.HOME_X + fire.LAND) - fire.LANES[0]) >= fire.REACH and absf((fire.HOME_X - fire.LAND) - fire.LANES[1]) >= fire.REACH,
		tag + "63: each lane is clear of the landing on the other side")
	expect(absf(fire.HOME_X - (fire.HOME_X - fire.LAND)) < fire.REACH and absf(fire.HOME_X - (fire.HOME_X + fire.LAND)) < fire.REACH,
		tag + "63: the place itself is reached by a landing from either side")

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

	# --- 63: before the gate is used, the figure is only read; after it, it picks as its entry until solved
	expect(pick_point(scene, figure, "spell63_water") != Vector2.INF and pick_point(scene, figure, "#spell63_water") == Vector2.INF,
		tag + "63: before the gate is used, the figure is read, not entered")
	scene.gate_used = true
	var at63 := pick_point(scene, figure, "#spell63_water")
	expect(at63 != Vector2.INF, tag + "63: the figure picks as its entry once the gate is used, until it is solved")
	expect(fire._gap(1) == 2.5 and is_equal_approx(fire._gap(2), 2.4) and is_equal_approx(fire._gap(8), 1.8) and is_equal_approx(fire._gap(12), 1.8),
		tag + "63: lunges come 2.5 s apart, 0.1 s closer each time, never closer than 1.8 s")
	expect(is_equal_approx(fire.WARN, 1.2), tag + "63: the fire flickers 1.2 s before each lunge")

	# enter: the click walks him to the libation man's place, and the game begins there
	scene.avatar.min_x = scene.min_x()
	scene.avatar.position.x = 3000.0
	var walking_zoom: Vector2 = scene.camera.zoom
	scene._click_rite(at63)
	scene.avatar._process(100.0)
	scene.avatar._process(0.1)
	scene._process(0.016)
	expect(scene.mode == scene.Mode.FIRE63 and not fire.g.is_empty() and fire.g.get("flesh", -9) == fire.FLESH, tag + "63: the click walks him to the place and begins the game")
	expect(is_equal_approx(fire.g.at, fire.HOME_X), tag + "63: he stands in the libation man's place")
	expect(figure.region_enabled and figure.region_rect == fire.HEAD_RECT, tag + "63: only the heading of the picture stays drawn")
	expect(fire.g.phase == "wait" and fire.g.next == fire._gap(1), tag + "63: the first lunge is due after the first gap")

	# the vignette opens out across the screen as the Dangers fights' do, at the walking zoom; then the view holds
	await seconds(1.0)
	check_arena(scene, tag + "63", fire.OUTER, walking_zoom)
	expect(fire._pots[0].scale == Vector2.ONE and fire._fire.scale == Vector2.ONE, tag + "63: the pots and the fire keep their drawn size")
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
	expect(not figure.region_enabled and scene.avatar.keys, tag + "63: the figure is whole again and he walks after esc")

	# a lunge that lands on him: he burns, and the lane he stands in decides it
	scene.reset()
	await frames()
	scene._take_sceptres()
	fire.sides_to_come = [-1, 1, -1, 1, -1, 1, -1, 1]
	fire.start()
	expect(scene.mode == scene.Mode.FIRE63, tag + "63: the game starts at the place")
	var flesh: int = fire.g.get("flesh", -9)
	expect(burst(scene, 1) == -1 and fire.g.get("flesh", -9) == flesh, tag + "63: a lunge from the left misses him on the right lane")
	expect(burst(scene, 0) == 1 and fire.g.get("flesh", -9) == flesh, tag + "63: a lunge from the right misses him on the left lane")
	expect(burst(scene, -1) == -1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lunge from the left catches him on the left lane and costs a flesh sign")
	expect(fire._fire_pot() == 0, tag + "63: the pot on the fire's side is the left one for a left lunge")
	expect(burst(scene, -1) == 1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lunge from the right misses him on the left lane again")
	expect(burst(scene, 1) == -1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lunge from the left misses him on the right lane")
	expect(burst(scene, 0) == 1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lunge from the right misses him on the left lane")
	expect(burst(scene, 1) == -1 and fire.g.get("flesh", -9) == flesh - 1, tag + "63: a lunge from the left misses him on the right lane")
	expect(burst(scene, 0) == 1, tag + "63: the eighth lunge comes from the right, and he is on the left lane")
	await seconds(1.5)
	expect(scene._solved.has(63) and scene.mode == scene.Mode.WALK and fire.g.is_empty(), tag + "63: eight lunges survived win the game")
	expect(not figure.region_enabled and not fire._fire.visible, tag + "63: the picture is drawn whole again after the win")

	# --- 63: a lost game with a was-sceptre to lose begins again with its flesh signs restored
	scene.reset()
	await frames()
	scene._take_sceptres()
	scene.avatar.position.x = fire.HOME_X
	fire.sides_to_come = [-1, -1, -1, 1, 1, 1, 1, 1]
	fire.start()
	var sceptres: int = scene._carried.size()
	for i in 3:
		burst(scene, -1)                        # he stays at the place: every lunge reaches him there
	expect(not fire.g.get("playing", true) and scene._carried.size() == sceptres - 1, tag + "63: the last flesh sign loses the game and a was-sceptre")
	await seconds(2.2)
	expect(scene.mode == scene.Mode.FIRE63 and fire.g.get("playing", false) and fire.g.get("flesh", -9) == fire.FLESH, tag + "63: after a loss with a sceptre the game begins again")
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await seconds(1.5)

	# --- 63: lost with none left: he dies (his head falls) and the level begins again from the start
	scene.reset()
	await frames()
	scene._carried.clear()
	scene.avatar.position.x = fire.HOME_X
	fire.sides_to_come = [-1, -1, -1, 1, 1, 1, 1, 1]
	fire.start()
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
	blocks.picks_to_come = [0, 4, 1, 3]
	scene.debug_setup50()
	var flesh50: int = blocks.g.get("flesh", -9)
	for safe in [0, 4, 1, 3]:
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
	expect(scene._solved.has(50) and scene.mode == scene.Mode.WALK and blocks.g.is_empty(), tag + "50: four rounds survived win the game")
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
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	expect(blocks.g.get("flesh", -9) == blocks.FLESH - 1 and blocks.g.get("hits", -9) == 1, tag + "50: a knife on his block costs a flesh sign")
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	blocks_until(scene, "knives")
	blocks_until(scene, "rest")
	expect(not blocks.g.get("playing", true) and blocks.g.get("animating", false), tag + "50: the last flesh sign ends the game, and the knife cuts his head off")
	await seconds(4.0)
	expect(blocks.g.get("playing", false) and blocks.g.get("flesh", -9) == blocks.FLESH and scene._carried.size() == 2,
		tag + "50: with a was-sceptre to lose, the game begins again with a sceptre less")
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await seconds(1.5)
	expect(scene.mode == scene.Mode.WALK and blocks.g.is_empty() and not scene._solved.has(50) and scene.avatar.visible, tag + "50: esc steps him back from the blocks, unsolved")
	expect(scene.figures.spell50_mound.visible, tag + "50: the mound is drawn again after esc")

	# lost with none left: he dies and the level starts again
	scene.reset()
	await frames()
	scene._carried.clear()
	blocks.picks_to_come = [0, 0, 0]
	scene.debug_setup50()
	for i in 3:
		blocks_until(scene, "knives")
		blocks_until(scene, "rest")
	expect(not blocks.g.get("playing", true), tag + "50: with no sceptre left, the third knife ends the game")
	await seconds(5.0)
	expect(scene.mode == scene.Mode.WALK and blocks.g.is_empty() and scene.avatar.visible, tag + "50: after his death he is back at the start, walking")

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


func _all_callable(actions: Array) -> bool:
	for entry in actions:
		if not (entry[1] is Callable and entry[1].is_valid()):
			return false
	return true
