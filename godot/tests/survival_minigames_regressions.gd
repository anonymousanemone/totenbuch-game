## Survival's new minigame, spell 50's execution blocks (blocks50.gd). (Spell 63 is the ending now: survival_ending_regressions.gd.)
## Grid: each figure picks as its entry until it is solved; each game is entered, won, lost (with and without a
## was-sceptre) and left with Esc; the view is held while a game runs; the layout fits at 1280x720 and 800x600.
## The timelines are driven step by step (process(delta)) so that each landing is known in advance.
extends SceneTree
## (The shared scripts are loaded at run time: Dangers reads the Scroll autoload, which a compile-time preload here runs too early.)
const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")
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
## walking thickness, the picture framed closer (ScrollCamera.OPEN_ZOOM) with its ground lower, centred on the vignette.
func check_arena(scene, tag: String, outer: Vector2, walking_zoom: Vector2, view_x := INF) -> void:
	var st: Dictionary = scene.arena_state
	var vp: Vector2 = scene.get_viewport_rect().size
	expect(not st.is_empty() and st.open == 1.0 and st.frame1.l == 0.0 and st.frame1.r == vp.x and st.frame1.top == st.frame0.top,
		tag + ": the vignette opens out to the edges of the screen, as the Dangers fights' do")
	expect(is_equal_approx(st.frame1.bot, vp.y - scene.hud.bottom_height() - scene.hud.tag_reach() - 4.0) and st.frame1.bot > st.frame0.bot,
		tag + ": the floor drops away: the foot double line moves down to the speaker's tag, as in Dangers")
	expect(is_equal_approx(scene.camera.zoom.x, walking_zoom.x * SCROLL_CAMERA.OPEN_ZOOM) and is_equal_approx(st.line, 6.0 * walking_zoom.x),
		tag + ": the picture is framed closer (ScrollCamera.OPEN_ZOOM), and every line keeps its walking thickness")
	var cam_y: float = scene.camera.position.y
	var top_row: float = (scene.OPEN_ROW - cam_y) * scene.camera.zoom.x + vp.y / 2.0
	var ground: float = (scene.RULES[1][0] - cam_y) * scene.camera.zoom.x + vp.y / 2.0
	expect(is_equal_approx(top_row, st.frame0.rule + st.line) and ground > st.frame0.rule + st.line + (scene.RULES[1][0] - scene.OPEN_ROW) * walking_zoom.x + 1.0,
		tag + ": the picture's top row stays under the rule, so its ground sits lower than walking")
	expect(is_equal_approx(scene.camera.position.x, view_x if is_finite(view_x) else (outer.x + outer.y) / 2.0), tag + ": the view centres the vignette")
	var hidden_faded := true
	for n in st.hidden:
		hidden_faded = hidden_faded and n.modulate.a == 0.0
	expect(st.hidden.size() > 0 and hidden_faded, tag + ": everything else on the scroll fades out")


## He walks again (the win's glow and the rest played out) within a few seconds.
func walks_again(scene) -> bool:
	for i in 100:
		if scene.mode == scene.Mode.WALK and scene.avatar.visible and scene.avatar.keys:
			return true
		await seconds(0.1)
	return false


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
	var blocks = scene.blocks
	blocks.side_chance = 0.0     # the falling knives alone, but where the dodge is tested (_dodge)
	var mound: Sprite2D = scene.figures.spell50_mound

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
	expect(scene.avatar.position.x == 5856.0 and scene._look == "50", tag + "50: the animation starts from the authored standing spot")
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
	expect(is_equal_approx(scene.arena_state.cam.y, blocks.centre(blocks.START)) and scene.avatar.position.x == 5856.0, tag + "50: the view centres on the middle block, where he stands")
	await seconds(1.6)      # the view moves first, then the room opens
	check_arena(scene, tag + "50", cell, walking_zoom50, blocks.centre(blocks.START))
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
	scene._unhandled_input(key_press(KEY_D))
	expect(blocks.g.get("index", -9) == blocks.START + 1, tag + "50: D steps him one block, as the right arrow does")
	scene._unhandled_input(key_press(KEY_A))
	expect(blocks.g.get("index", -9) == blocks.START, tag + "50: A steps him back, as the left arrow does")
	scene._unhandled_input(key_press(KEY_W))
	scene._unhandled_input(key_press(KEY_S))
	expect(blocks.g.get("index", -9) == blocks.START, tag + "50: W and S do nothing: the game takes only left and right")
	for facing in [-1, 1]:
		scene.avatar.facing = facing
		scene._update_avatar_look()
		expect(is_equal_approx(scene.avatar.sprite.position.x, blocks.drawing_offset(facing)),
			tag + "50: the drawing sits left of his block's middle facing left and right of it facing right, by the named offsets")

	# he is the 50 man wherever he stands among the blocks
	scene.avatar.position.x = blocks.centre(0)
	scene._update_avatar_look()
	expect(scene._look == "50", tag + "50: he is the 50 man, whole, over the first block")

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
		and scene.hud._text == scene._hints.text("survival.50", "instructions"), tag + "50: the opening wave shows the game's one instruction, like the first fight of Dangers")
	blocks_until(scene, "knives")
	var strike_at: float = blocks.g.fall - blocks.g.strike
	expect(blocks.g.strike > 0.0 and blocks.g.strike < blocks.g.fall and scene.avatar.modulate == Color.WHITE,
		tag + "50: the knives reach his head before they pass his feet, and he is not yet red")
	while blocks.g.fall - blocks.g.timer < blocks.g.strike:
		blocks.process(0.01)
	await seconds(blocks.HURT_IN + 0.05)
	expect(scene.avatar.modulate != Color.WHITE and blocks.g.phase == "knives", tag + "50: a practice knife reddens him as it reaches his head, while it is still falling")
	blocks_until(scene, "rest")
	expect(blocks.g.round == 0 and blocks.g.hits == 0 and blocks.g.flesh == flesh50, tag + "50: a practice hit reddens him but costs no flesh sign")
	for safe in safe_blocks:
		blocks_until(scene, "shadow")
		expect(blocks.g.get("safe", -9) == safe and blocks.g.phase == "shadow", tag + "50: the round's shadow falls on the four doomed blocks and not on %d" % safe)
		if safe == 0:
			await seconds(0.3)
			var shaded := true
			for i in blocks.BLOCKS:
				var progress: float = (blocks._shadows[i].material as ShaderMaterial).get_shader_parameter("progress")
				shaded = shaded and blocks._shadows[i].visible and ((progress > 0.0) != (i == safe))
				shaded = shaded and blocks._shadows[i].get_index() < blocks._blocks[i].get_index() \
					and blocks._shadows[i].position == blocks._blocks[i].position
			expect(shaded, tag + "50: the warning gathers on each doomed block, behind it, over the block as drawn, and none on the safe one")

		while blocks.g.get("index", -9) != blocks.g.get("safe", -9):
			blocks.step(1 if blocks.g.get("safe", -9) > blocks.g.get("index", -9) else -1)
		blocks_until(scene, "knives")
		blocks_until(scene, "rest")
		expect(blocks.g.get("flesh", -9) == flesh50, tag + "50: standing on the safe block, no knife lands on him")
	await seconds(3.0)      # the last round rests, then the vignette closes and he walks
	expect(scene._solved.has(50) and scene.mode == scene.Mode.WALK and blocks.g.is_empty(), tag + "50: ten counted waves survived win the game")
	expect(scene.avatar.position.x == 5856.0 and scene.avatar.facing == -1 and scene._look == "48",
		tag + "50: winning restores the 48 walker at the authored standing spot")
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
	expect(actions.size() == 8 and _all_callable(actions), tag + "debug: past the mummy, a complete for the blocks, each table and each tree game, the sails, and the ending")
	expect(str(actions[0][0]).contains("45") and str(actions[1][0]).contains("(50)") and str(actions[2][0]).contains("(52)")
		and str(actions[3][0]).contains("(53)") and str(actions[4][0]).contains("(57)") and str(actions[5][0]).contains("(59)")
		and str(actions[6][0]).contains("sails") and str(actions[7][0]).contains("(63)"), tag + "debug: the actions are in the order the games are played")
	scene.reset()
	await frames()
	actions[0][1].call()
	await seconds(1.0)
	expect(scene.gate_used and scene._carried.size() == 2 and scene.mode == scene.Mode.WALK and not scene.get_node("Figures/Spell44/DoorDark").visible
		and scene.avatar.keys and scene._solved.is_empty(), tag + "debug: the mummy setup leaves him past the gate with two sceptres, walking, nothing won")
	actions[0][1].call()
	expect(scene._carried.size() == 2 and scene.gate_used, tag + "debug: choosing it again changes nothing")
	scene.reset()
	await frames()
	scene._carried.clear()
	actions[6][1].call()
	expect(scene.breaths.carried.size() == 7 and scene.breaths.filled.is_empty(), tag + "debug: the sails' setup puts all seven in his hands")
	actions[6][1].call()
	expect(scene.breaths.carried.size() == 7, tag + "debug: choosing it again gives no more")
	scene.reset()
	await frames()
	for pair in [[2, 52], [3, 53]]:
		actions[pair[0]][1].call()
		await seconds(1.5)
		expect(scene._solved.has(pair[1]) and scene.tables.g.is_empty(), tag + "debug: the complete for table game %d seats him and wins it" % pair[1])
		expect(await walks_again(scene), tag + "debug: he stands up again after table game %d" % pair[1])
		scene.reset()
		await frames()
	actions[4][1].call()
	await seconds(1.0)
	expect(scene._solved.has(57), tag + "debug: the complete for the first tree game (57) begins and wins it")
	expect(await walks_again(scene), tag + "debug: he stands beside the 57 man afterwards")
	scene.reset()
	await frames()
	actions[5][1].call()
	expect(scene._solved.has(59), tag + "debug: the complete for the second tree game's water (59) wins it at once")
	expect(await walks_again(scene), tag + "debug: he stands by the chair afterwards")
	scene.reset()
	await frames()
	actions[1][1].call()
	await seconds(0.8)
	expect(scene._solved.has(50) and blocks.g.is_empty() and scene.mode == scene.Mode.WALK, tag + "debug: the blocks' complete begins the game and wins it")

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
	expect(scene.hud._text == scene._hints.text("survival.50", "instructions"), tag + "50 dodge: the instruction is the game's own, never a practice line")
	await frames()
	# the counted rounds keep the same instruction, which teaches the crouch
	blocks_until(scene, "shadow")
	expect(scene.hud._text == scene._hints.text("survival.50", "instructions") and scene._hints.text("survival.50", "instructions").contains("[shift]"),
		tag + "50 dodge: the counted rounds keep the one instruction, which teaches [shift]")
	# 50 has hints: the Hint button can be pressed and gives the side knife's ladder, never the explore line
	scene.hint()
	expect(not (scene.hud._hint_box.get_child(0) as TextureButton).disabled
		and scene.hud._text.begins_with(scene._hints.data.puzzles["survival.50"].hints.phases.side[0].text),
		tag + "50 dodge: in the game Hint gives the side knife's ladder, not the explore line")

	# a side knife's sign starts to flash SIGN_LEAD s before the falling knives are loosed, not before
	expect(blocks.g.side == -1 and blocks.g.phase == "shadow" and blocks.g.timer > blocks.SIGN_LEAD and scene.pieces.spell50_sign.modulate == Color.WHITE,
		tag + "50 dodge: the round knows its side knife from its start, and the sign is plain while the shadows fall")
	var shadow_left: float = blocks.g.timer
	blocks.g.timer = blocks.SIGN_LEAD + 0.05
	blocks.process(0.02)
	expect(scene.pieces.spell50_sign.modulate == Color.WHITE and blocks.g.phase == "shadow", tag + "50 dodge: just over SIGN_LEAD before the knives fall, the sign is still plain")
	for i in 5:
		blocks.process(0.02)
	expect(blocks.g.phase == "shadow" and scene.pieces.spell50_sign.modulate != Color.WHITE, tag + "50 dodge: within SIGN_LEAD of the knives falling, the sign flashes red already")
	blocks.g.timer = shadow_left
	blocks.g.flash = 0.0
	scene.pieces.spell50_sign.modulate = Color.WHITE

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
	blocks.g.side = 1      # (the round's side is picked as it begins)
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
	expect(blocks._crouch_frame == 0 and not blocks._side.visible and blocks.g.is_empty(),
		tag + "50 dodge: leaving puts the knife and his pose back (the sign goes back to its pulse on the scroll)")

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
