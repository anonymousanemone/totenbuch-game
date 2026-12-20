## Survival's rites (survival.gd): sceptres, splicing, the gate and the mummy, the dwelling,
## upside down, the offering tables of 52 and 53, and the water of 57 and 59.
extends SceneTree
const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")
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
## Wait (up to `limit` s) until the scene is in `mode`.
func until_mode(scene, mode: int, limit := 10.0) -> void:
	var left := limit
	while scene.mode != mode and left > 0.0:
		await process_frame
		left -= 0.016
## Wait (up to `limit` s of frames) until `cond` holds.
func until(cond: Callable, limit := 30.0) -> bool:
	var left := limit
	while not cond.call() and left > 0.0:
		await process_frame
		left -= 0.016
	return cond.call()
## Walk him to x at once (the avatar's own step, run long).
func walk(scene, x: float) -> void:
	scene.walk_then(x)
	scene.avatar._process(100.0)
	scene.avatar._process(0.1)
	scene._process(0.016)
func _run() -> void:
	root.size = Vector2i(1280, 720)
	Engine.time_scale = 6.0
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)

	# the drawing is whole: every piece is in place, except where a rite starts wrong
	var wall_text: Node = scene.get_node_or_null("WallText")
	expect(wall_text != null and wall_text.z_index > scene.avatar.z_index and wall_text.get_child_count() == 5 and scene.get_node_or_null("Foreground") == null,
		"the columns of text, with their papyrus and ink, are one node of the scene (WallText), a group for each spell, drawn over the avatar")
	var text_ok: bool = wall_text != null
	for key in ["spell52_vert", "spell54_vert", "spell57_vert", "spell58_vert"]:
		var column: Sprite2D = wall_text.get_node_or_null("Spell%s/%s" % [key.substr(5, 2), key]) if wall_text != null else null
		var item: Dictionary = scene.level.pieces[key]
		text_ok = text_ok and column != null and not column.centered and column.global_position == Vector2(item.x, item.y) \
			and column.texture.resource_path.ends_with("/%s.png" % key) and column.visible
	expect(text_ok, "each column of text stands where it was cut, with its own picture")
	expect(scene.pieces.size() + scene.widen._text_home.size() == scene.level.pieces.size(), "every cut piece has a saved sprite (the columns of text slid by the widened vignettes have theirs in widen.gd)")
	for key in ["spell43_sceptre1", "spell44_door", "spell45_mummy_body", "spell59_mw1"]:
		expect(scene.pieces[key].visible, key + " is drawn in place")
	expect(not scene.pieces.spell47_ba.visible, "the ba is missing until the dwelling is claimed")
	expect(not scene.pieces.spell57_man.visible, "the 57 man is not drawn while walking")
	expect(scene.pieces.spell57_stream.region_rect.size.y < scene.pieces.spell57_stream.texture.get_height() * 0.5, "the 57 water only dribbles")
	expect(not scene.pieces.spell57_tray.visible, "the 57 tray is in the tree")
	expect(not scene.pieces.spell59_seated_man.visible and not scene.pieces.spell59_stream.visible, "the 59 chair is empty and no water flows")
	expect(not scene.figures.spell52_seated_man.visible and not scene.figures.spell53_seated_man.visible, "the 52 and 53 chairs are empty")
	expect(not scene.pieces.spell53_loaf1.visible and not scene.pieces.spell53_whisp5.visible, "the 53 table is bare")
	expect(not scene.figures.has("spell43_worshipper") and not scene.figures.spell51_walking_man.visible, "the figures he stands in for are hidden")
	expect(scene._look == "43", "he starts as the 43 worshipper")
	expect(scene._gauge != null and not scene._gauge.visible, "45: the steadiness bar is not there while he walks")

	# 43: the sceptres are hit in a box round the three, a little wider than their thin strokes
	var tip: Sprite2D = scene._sceptres[2].sprite
	var held_rect: Rect2 = tip.get_global_transform() * tip.get_rect()
	var beside := Vector2(held_rect.end.x + scene.SCEPTRE_REACH / 2.0, held_rect.get_center().y)
	expect(not scene._sceptres[2].contains_point(beside) and scene._pick(beside) == "#sceptres", "a click just beside the sceptres' ink picks them")
	expect(scene._pick(beside + Vector2(scene.SCEPTRE_REACH * 2.0, 0.0)) != "#sceptres", "further off, it does not")
	# 43: the sceptres go onto his back
	scene._use("#sceptres", Vector2.ZERO)
	scene.avatar._process(100.0)
	scene.avatar._process(0.1)
	expect(scene._carried.size() == 3 and scene._sceptres.all(func(o): return o.state == MoveableObject.State.WORN), "clicking the sceptres puts all three on his back")
	scene._sceptres[0].follow()
	expect(scene._pick(scene._sceptres[0].sprite.global_transform * Vector2(4, 120)) in ["#sceptres", ""], "the carried sceptres can be clicked")

	# 43|44: he stays the adoring worshipper, whole, all the way to the gate
	scene.avatar.position.x = scene.SPLICE_43_44 + 20.0
	scene._process(0.016)
	expect(scene._look == "43", "at the old 43|44 line he is not drawn in two parts")
	walk(scene, scene.SPLICE_43_44 - 200.0)
	expect(scene._look == "43", "past the old 43|44 line he is still the worshipper")
	expect(scene.get_node("Figures/Spell44/DoorDark").visible, "in 44 the door turns black")
	walk(scene, scene.SPLICE_43_44 + 200.0)
	expect(scene._look == "43", "walking back he is the worshipper still")

	# 44: the door takes a sceptre; he becomes the mummy, then the 46 man
	walk(scene, -10000.0)
	expect(scene.avatar.position.x >= scene.LINE_44_45, "the 44|45 line bars the way on")
	scene._use("#door", Vector2.ZERO)
	scene.avatar._process(100.0)
	scene.avatar._process(0.1)
	expect(scene.mode == scene.Mode.SCENE and scene._carried.size() == 2, "entering the gate costs a sceptre")
	scene.avatar.set_process(true)
	await until_mode(scene, scene.Mode.MUMMY)
	expect(scene.mode == scene.Mode.MUMMY and scene._swing > 0.0 and scene._mummy_waiting, "45: he is the mummy, and it waits for [enter]")
	var cam_at: Vector2 = scene.camera.position
	var walking_zoom: float = scene.camera.zoom.x
	var held_swing: float = scene._swing
	var widest := 0.0
	for tick in 90:
		await process_frame
		widest = maxf(widest, absf(scene.get_node("Figures/Spell45/Mummy").rotation))
	scene.click_tm()
	expect(scene._swing == held_swing and widest > 0.0 and widest <= held_swing + 0.001, "45: before [enter] he sways as at the start, without growing, and a click on the sign does nothing")
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	scene._unhandled_input(enter)
	expect(not scene._mummy_waiting, "45: [enter] begins the swaying")
	await seconds(scene.widen.OPEN + 0.3)
	expect(scene._swing > scene.MUMMY_START and absf(scene.get_node("Figures/Spell45/Mummy").rotation) > 0.0, "45: left alone, it rocks wider")
	var middle: float = scene.open_anchor_x
	expect(is_equal_approx(scene.camera.zoom.x, walking_zoom * SCROLL_CAMERA.OPEN_ZOOM) \
		and is_equal_approx((middle - scene.camera.position.x) * scene.camera.zoom.x, (middle - cam_at.x) * walking_zoom),
		"45: the picture is framed closer (ScrollCamera.OPEN_ZOOM) about the vignette's middle, and the view does not follow him")
	var open_view: Vector2 = scene.camera.position
	scene.avatar.position.x += 200.0
	await process_frame
	await process_frame
	expect(scene.camera.position == open_view, "45: the camera holds still (minigame view)")
	scene.avatar.position.x -= 200.0
	var gauge: Control = scene._gauge
	var gauge_at: Rect2 = gauge.get_global_rect()
	var to_screen: Transform2D = scene.get_canvas_transform()
	var anubis_back: float = roundf((to_screen * scene.figures.spell45_mummy.global_position).x)
	var ground: float = roundf((to_screen * scene.get_node("Figures/Spell45/Mummy").global_position).y)
	expect(gauge.visible and gauge_at.size == scene.GAUGE_SIZE and gauge_at.size.y > gauge_at.size.x, "45: while he is the mummy, the steadiness bar stands upright")
	expect(is_equal_approx(gauge_at.end.x, anubis_back - scene.GAUGE_BEHIND) and is_equal_approx(gauge_at.end.y, ground - scene.GAUGE_LIFT),
		"45: the bar stands GAUGE_BEHIND px behind Anubis's back, its foot GAUGE_LIFT px above the ground rule")
	expect(gauge_at.position.y >= scene.hud.top_height() and gauge_at.end.y <= scene.get_viewport_rect().size.y - scene.hud.bottom_height(), "45: and between the HUD bars")
	var swing_now: float = scene._swing
	var shares := []
	for v in [scene.MUMMY_STILL, (scene.MUMMY_STILL + scene.MUMMY_FALL) / 2.0, scene.MUMMY_FALL, scene.MUMMY_FALL * 2.0, swing_now]:
		scene._swing = v
		shares.append(scene._gauge_share())
	expect(is_zero_approx(shares[0]) and is_equal_approx(shares[1], 0.5) and is_equal_approx(shares[2], 1.0) and is_equal_approx(shares[3], 1.0)
		and is_equal_approx(shares[4], (swing_now - scene.MUMMY_STILL) / (scene.MUMMY_FALL - scene.MUMMY_STILL)), "45: the swing's share of the way to falling follows the swing")
	scene._swing = scene.MUMMY_STILL
	expect(is_equal_approx(scene._gauge_fill(), 1.0), "45: the bar is full when the mummy is steady")
	scene._swing = scene.MUMMY_FALL
	expect(is_zero_approx(scene._gauge_fill()), "45: and empty when it is about to fall")
	expect(scene._gauge_frame() == UI.RED, "45: with the bar empty, its frame is red")
	scene._swing = scene.MUMMY_STILL + (scene.MUMMY_FALL - scene.MUMMY_STILL) * (1.0 - scene.GAUGE_DANGER * 0.99)
	expect(scene._gauge_frame() == UI.RED, "45: just under a third steady, it is still red")
	scene._swing = scene.MUMMY_STILL + (scene.MUMMY_FALL - scene.MUMMY_STILL) * (1.0 - scene.GAUGE_DANGER * 1.01)
	expect(scene._gauge_frame() == UI.INK, "45: from a third steady up, the frame is ink")
	scene._swing = scene.MUMMY_STILL
	expect(scene._gauge_frame() == UI.INK, "45: and ink when it is steady")
	var hatching: ImageTexture = scene._gauge_hatching()
	var hatch_image := hatching.get_image()
	var inked := 0
	for y in hatch_image.get_height():
		for x in hatch_image.get_width():
			inked += 1 if hatch_image.get_pixel(x, y).a > 0.5 else 0
	var inked_share := float(inked) / (hatch_image.get_width() * hatch_image.get_height())
	expect(hatching.get_size() == Vector2(scene.GAUGE_SIZE) - Vector2(2 * scene.GAUGE_FRAME, 2 * scene.GAUGE_FRAME)
		and absf(inked_share - scene.GAUGE_HATCH / (scene.GAUGE_HATCH + scene.GAUGE_HATCH_GAP)) < 0.06, "45: the hatching fills the bar's inside, its lines as wide as the gaps (about half ink)")
	scene._swing = swing_now
	scene._swing = swing_now + 0.05
	var before_click: float = scene._gauge_share()
	scene.click_tm()
	expect(scene._gauge_share() < before_click and scene._gauge_fill() > 1.0 - before_click, "45: a tap of [space] fills the bar a little more")
	scene._swing = swing_now
	var w = scene.widen
	expect(is_equal_approx(w.amount, 1.0) and is_equal_approx(scene.open_anchor_x, (w.cell.x + w.cell.y) / 2.0), "45: the vignette is open, and the closer view keeps its middle where it stood")
	expect(neighbours_keep_distance(w, scene.camera.zoom.x, scene.camera.zoom.x / SCROLL_CAMERA.OPEN_ZOOM), "45: the figures beyond the double lines are pushed out WIDEN px each side with the lines, as far from them as at walking size")
	var tm: Sprite2D = scene.pieces.spell45_tm
	var tm_before: Color = tm.modulate
	var swing_before: float = scene._swing
	scene._mummy_input(_click(scene.get_canvas_transform() * (tm.global_position + tm.texture.get_size() / 2.0)))
	expect(tm.modulate == tm_before and scene._swing == swing_before and scene._special_glows.is_empty(), "45: clicking the tm sign does nothing and it does not glow")
	var tap := InputEventKey.new()
	tap.keycode = KEY_SPACE
	tap.pressed = true
	scene._mummy_input(tap)
	expect(tm.modulate != Color.WHITE, "45: a tap of [space] flashes the tm sign")
	var held := InputEventKey.new()
	held.keycode = KEY_SPACE
	held.pressed = true
	held.echo = true
	var share_now: float = scene._swing
	scene._mummy_input(held)
	expect(scene._swing == share_now, "45: a held [space] repeating does not steady it")
	while scene.mode == scene.Mode.MUMMY:
		scene.click_tm()
		await process_frame
	await until_mode(scene, scene.Mode.WALK)
	expect(scene.widen.amount == 0.0 and not scene.widen.layer.visible, "45: won, the vignette is back as drawn")
	expect(not gauge.visible, "45: won, the steadiness bar is gone")
	expect(scene.gate_used and scene._look == "48" and scene.mode == scene.Mode.WALK, "after the mummy he walks on as the 48 man")
	expect(scene._carried.size() == 2 and scene._carried.all(func(o): return o.sprite.visible and o.sprite.material == o._carry_material and o.sprite.modulate == Color.WHITE), "he keeps the two sceptres left, whole")
	expect(is_equal_approx(scene.avatar.max_x, scene.LINE_45_46 - scene.HALF), "there is no way back past 45|46")
	scene.avatar.set_process(false)

	# 47: the dwelling has a description and a prompt on click.
	var prior: String = scene.hud._text
	walk(scene, scene.figures.spell47_bird_shrine.global_position.x)
	expect(scene.hud._text == prior, "walking to the dwelling keeps the line")
	scene.record("spell47_bird_shrine")
	expect(scene.hud._text.contains(scene._hints.text("survival.47", "feedback", "dwelling")), "the dwelling figure asks him to claim his seat")

	# He walks past the blocks in his usual shape and turns at 50|51.
	walk(scene, scene.blocks.centre(scene.blocks.START))
	expect(scene._look == "48" and scene.avatar.upturn == 1.0, "walking past the blocks keeps the 48 man upright")
	var border_texture: Texture2D = scene.avatar.sprite.texture
	walk(scene, scene.SPLICE_50_51 - 1.0)
	expect(scene.upside and scene._look == "48" and scene.avatar.upturn < 0.0 and scene.avatar.sprite.texture == border_texture,
		"crossing 50|51 turns the same 48 figure upside down")
	var sceptre: MoveableObject = scene._carried[0]
	for turn in [-1.0, -0.02, 0.02, 1.0]:
		scene.avatar.upturn = turn
		sceptre.follow()
		var sign_x := -1.0 if scene.avatar.sprite.flip_h else 1.0
		expect(is_equal_approx(scene.avatar.sprite.scale.y, turn)
			and signf(sceptre.sprite.global_transform.determinant()) == sign_x * signf(turn),
			"the sceptre and avatar turn together at scale %s" % turn)
	scene.avatar.upturn = -1.0
	# dragged upward past halfway, he stands upright
	var h: float = scene.avatar.sprite.texture.get_height()
	var top := Vector2(scene.avatar.position.x, scene.avatar.position.y - h * 0.5)
	expect(scene._pick(top) == "#flip", "upside down, he can be taken hold of")
	scene._use("#flip", top)
	var drag := InputEventMouseMotion.new()
	drag.position = scene.get_canvas_transform() * (top - Vector2(0, h * 0.7))
	scene._input(drag)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	scene._input(release)
	await seconds(1.5)
	expect(not scene.upside and scene.mode == scene.Mode.WALK, "released past halfway, he snaps upright")
	# back upside down, into 52: he eats filth and loses a sceptre
	scene.upside = true
	walk(scene, scene.LINE_51_52 - 100.0)
	expect(scene._carried.size() == 1 and not scene.upside, "headlong into 52 costs a sceptre")

	# The same figure faces the way he walks on either side of the border.
	for x in [5500.0, 5970.0, 7000.0]:
		scene.avatar.position.x = x
		scene._was_x = x
		for facing in [-1, 1]:
			scene.avatar.facing = facing
			scene._process(0.016)
			scene.avatar._process(0.0)
			scene._process(0.016)
			expect(scene.avatar.sprite.texture == border_texture and scene.avatar.sprite.flip_h == (facing == 1),
				"48 faces the way he walks at X %s" % x)
	scene.avatar.facing = -1
	scene.avatar.position.x = scene.LINE_51_52 - 100.0
	scene._was_x = scene.avatar.position.x
	scene._process(0.016)

	# 57: the tree itself is the target (the stream is not); the man is not drawn until he joins it.
	prior = scene.hud._text
	walk(scene, scene._waist().x + 40.0)
	expect(scene.hud._text == prior, "walking into 57 keeps the line")
	expect(not scene.pieces.spell57_man.visible, "57: the bending man is not drawn before the game")
	expect(not scene.pieces.spell57_stream.visible or scene.pieces.spell57_stream.region_rect.size.y < scene.pieces.spell57_stream.texture.get_height(), "57: the stream shows only as far as the drawing has it, not in full")
	var stream := target_ink(scene, scene.figures.spell57_tree, "#water57")
	expect(stream.is_finite() and scene._special_sprites("#water57") == [scene.figures.spell57_tree], "57: the tree and the goddess in it light up and begin the game")
	var stream_only := true      # (the stream's own ink beyond the tree's is nothing to hover or click)
	var srect: Rect2 = scene.pieces.spell57_stream.get_rect()
	for y in range(0, int(srect.size.y), 4):
		var p: Vector2 = scene.pieces.spell57_stream.to_global(srect.position + Vector2(srect.size.x / 2.0, y))
		if not scene._descriptions.hit(scene.figures.spell57_tree, p) and scene._pick(p) == "#water57":
			stream_only = false
	expect(stream_only, "57: the stream is not a target of its own")
	var walking_zoom57: float = scene.camera.zoom.x
	expect(scene._click_rite(stream), "the tree's ink can be clicked")
	arrive(scene)
	expect(scene.avatar.position.x == 3195.0 and scene.avatar.facing == -1, "the avatar stands at his place inside the vignette")
	await seconds(0.6)
	expect(scene.pieces.spell57_man.visible and not scene.avatar.visible, "57: he fades into the man")
	expect(scene._bend_waiting and not scene._bending, "57: the view is open and the water waits for [enter]")
	scene._water57(0.5)
	scene._unhandled_input(key_press(KEY_SPACE))
	expect(scene._bend == 0.0 and scene._bend_waiting, "57: before [enter] he does not bend and [space] begins nothing")
	scene._unhandled_input(key_press(KEY_ENTER))
	expect(scene._bending and not scene._bend_waiting, "57: [enter] begins the water")
	scene._water57(0.01)      # ([enter] is let go)
	var space := key_press(KEY_SPACE)
	Input.parse_input_event(space)
	Input.flush_buffered_events()
	scene._water57(0.04)
	space.pressed = false
	Input.parse_input_event(space)
	Input.flush_buffered_events()
	expect(scene._bend > 0.0, "holding Space immediately lifts the man in 57")
	var best: float = scene._tray_best
	scene._unhandled_input(key_press(KEY_LEFT))
	await seconds(0.8)
	expect(scene._view_open == 0.0 and is_equal_approx(scene.camera.zoom.x, walking_zoom57), "57: the view is back at the walking zoom once the game is left")
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible and not scene.pieces.spell57_man.visible and scene._tray_best == best, "leaving 57: the man fades away, he stands there again, and the best progress is kept")
	stream = target_ink(scene, scene.figures.spell57_tree, "#water57")
	if stream.is_finite():
		scene._click_rite(stream)
		arrive(scene)
	expect(scene._bend_tween == null and scene._bend_waiting, "returning quickly cancels the bend reset, and the water waits for [enter] again")
	await seconds(1.5)
	expect(scene.mode == scene.Mode.WATER57 and scene.pieces.spell57_man.visible and not scene.avatar.visible, "he is the 57 man again")
	await seconds(scene.widen.CAMERA_SLIDE + scene.widen.DROP + scene.widen.OPEN + 0.3)
	expect(scene.widen.amount == 1.0 and scene.widen.cell == scene.widen.CELLS[57], "57: the vignette opens out")
	expect(is_equal_approx(scene.camera.zoom.x, walking_zoom57 * SCROLL_CAMERA.OPEN_ZOOM), "57: and the picture is framed closer (ScrollCamera.OPEN_ZOOM)")
	expect(scene.widen.walls == scene.widen.WALLS[57] and scene.widen.lowered == 1.0 and scene.widen._ink[0].position.y == scene.widen.REST, "57: its column of text has slid down whole, its top under the double ground line")
	expect(neighbours_keep_distance(scene.widen, scene.camera.zoom.x, walking_zoom57) and scene.widen._neigh.any(func(n): return n.side > 0.0 and n.node.position.x > n.home - n.gap), "57: the figures beyond the right line are pushed out with it (the left line stays where it is)")
	expect(scene._bend_waiting and not scene.pieces.spell57_stream.visible, "57: there is no water and no stream until [enter]")
	scene._unhandled_input(key_press(KEY_ENTER))
	scene._water57(scene.STREAM57_RUN / 2.0)
	var run_so_far: float = scene.pieces.spell57_stream.region_rect.size.y
	expect(run_so_far > 0.0 and run_so_far < scene.pieces.spell57_stream.texture.get_height() and scene._tray == 0.0, "57: [enter] sends the water down from the tip of the stream, and nothing fills before it reaches his hands")
	scene._water57(scene.STREAM57_RUN)
	expect(scene.pieces.spell57_stream.region_rect.size.y == scene.pieces.spell57_stream.texture.get_height(), "the water flows in full")
	scene._water57(0.5)
	expect(scene._bend < 0.0, "let go, he bends lower")
	expect(scene.hud._text.contains(scene._hints.text("survival.57", "feedback", "low")), "57: sunk out of the stream, the water runs through his fingers and the line says so")
	var sunk: float = scene._bend
	scene._bend = scene.BEND_HIGH
	scene._bend_v = 0.0
	scene._water57(0.01)
	expect(scene.hud._text.contains(scene._hints.text("survival.57", "feedback", "high")), "57: held up above the stream, the line says the water falls past his hands")
	scene._bend = sunk
	scene._bend_v = 0.0
	var waist: Vector2 = scene._waist()
	var carried := true
	for drawn in [Vector2(-100, -58), Vector2(-60, -62), Vector2(-8, -28), Vector2(2, -88)]:   # a hand, the other hand, a shoulder, the head
		for bend in [-0.7, -0.35, 0.35]:
			var where: Vector2 = waist + drawn.rotated(bend)    # the whole upper body turns as one about the waist
			carried = carried and scene._unbent(where, waist, bend).distance_to(waist + drawn) < 0.5
	expect(carried, "57: his arms, hands and head all turn down with the waist, however far he bends")
	expect(scene._fray > 0.0, "57: where his hands miss it, the end of the stream breaks up")
	expect(scene._drops.any(func(d): return d.kind == "fall"), "his hands out of the stream, it drips off its end")
	var splashed := false
	for i in 60:
		scene._move_drops(0.02)
		splashed = splashed or scene._drops.any(func(d): return d.kind == "splash")
	expect(splashed, "the drops splash where they land")
	var caught_said := false
	for i in 200:
		scene._bend = 0.0
		scene._bend_v = 0.0
		scene._water57(0.05)
		caught_said = caught_said or scene.hud._text.contains(scene._hints.text("survival.57", "feedback", "catching"))
		if scene._solved.has(57):
			break
	expect(caught_said, "57: in the stream, the line says the water runs into his hands")
	expect(scene._solved.has(57) and scene._fray == 0.0, "kept in the stream, the tray comes all the way out, and the stream comes together")
	expect(scene.hud._text.contains(scene._hints.text("survival.57", "success")), "57: the success line shows")
	await seconds(2.5)
	expect(scene.breaths.carried.size() + scene.breaths.flying.size() == 1, "57: the water gives him a sail")
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible and scene.pieces.spell57_man.visible, "he stands up beside the 57 man, who stays")
	expect(scene.avatar.position.x == 3195.0 and scene.avatar.facing == -1, "57: finishing returns him to the authored pose")
	expect(scene.widen.amount == 0.0, "57: done, the vignette is back as drawn")

	# 59: the lines blink while unsolved; the tree plays their order; a line opens the zoom, where only the order wins
	walk(scene, 1720.0)
	expect(not scene._sequence_busy and scene.mode == scene.Mode.WALK, "walking into 59 plays nothing")
	var red: Color = UI.inked(UI.RED)
	var shades := []
	for i in 12:
		await seconds(0.06)
		var first: Color = scene.pieces[scene.LINE_ORDER[0]].modulate
		expect(scene.LINE_ORDER.all(func(k): return scene.pieces[k].modulate == first), "59 unsolved: the six lines pulse together")
		shades.append(first.g)
	expect(shades.max() - shades.min() > 0.3 and shades.min() >= 0.999 and shades.max() <= red.g + 0.001,
		"59 unsolved: the lines pulse between plain and red, as the 47 seat and 50 knife signs do")
	expect(scene.LINE_ORDER.all(func(k): return target_ink(scene, scene.pieces[k], "#lines59").is_finite()), "59: before the tree, every water line picks the six together")
	scene._set_hover("#lines59")
	var six: Array = scene.LINE_ORDER.map(func(k): return scene.pieces[k])
	expect(scene._special_glows.map(func(g): return g.get_parent()) == six, "59: under the pointer a water line glows with the other five, and nothing else")
	scene._set_hover("")
	var caption59 := target_ink(scene, scene.figures.spell59_caption_1071, "spell59_caption_1071")
	scene._set_hover("spell59_caption_1071")
	var caption_glows: Array = scene._special_glows.map(func(g): return g.get_parent())
	expect(caption59.is_finite() and six.all(func(s): return s in caption_glows), "59: the caption glows whole, its six water signs with it")
	scene._set_hover("")
	var tree59 := target_ink(scene, scene.figures.spell59_tree, "#tree59")
	expect(tree59.is_finite() and scene._click_rite(tree59), "59: the tree can be clicked")
	arrive(scene)
	expect(scene.avatar.position.x == 1798.0, "59: clicking the tree, he walks to his place by the chair")
	expect(scene._sequence_busy and scene.hud._text.contains(scene._hints.text("survival.59", "feedback", "pattern")),
		"59: the tree's line shows and the lines play their order")
	expect(scene.mode == scene.Mode.WALK, "the order plays in the walking view")
	await seconds((scene.LINE_ORDER.size() + 3) * (scene.FLASH + scene.FLASH_GAP))
	expect(not scene._sequence_busy, "after the order the lines can be clicked")
	var zigzag := true       # the first column's lines are 1-3, the second's 4-6: the order does not simply alternate between them
	for i in range(1, scene.LINE_ORDER.size()):
		zigzag = zigzag and (scene.LINE_ORDER[i] in ["spell59_mw1", "spell59_mw2", "spell59_mw3"]) != (scene.LINE_ORDER[i - 1] in ["spell59_mw1", "spell59_mw2", "spell59_mw3"])
	var sorted_order: Array = scene.LINE_ORDER.duplicate()
	sorted_order.sort()
	expect(not zigzag and sorted_order.size() == 6 and sorted_order == ["spell59_mw1", "spell59_mw2", "spell59_mw3", "spell59_mw4", "spell59_mw5", "spell59_mw6"], "59: every line is in the order once, and the order is not a plain zigzag down the two columns")
	var walking_zoom59: float = scene.camera.zoom.x
	var line59 := target_ink(scene, scene.pieces[scene.LINE_ORDER[2]], "#lines59")
	for attempt in ["wrong", "esc", "win"]:
		expect(line59.is_finite() and scene._click_rite(line59), "59 (%s): a water line can be clicked" % attempt)
		arrive(scene)
		expect(scene.mode == scene.Mode.LINES59 and scene._sequence_busy and not scene.avatar.keys, "59 (%s): a line opens the zoom" % attempt)
		expect(not scene._hint_allowed(), "59 (%s): Hint is greyed out in the zoom" % attempt)
		expect(scene.hud._text.contains(scene._hints.text("survival.59", "instructions")), "59 (%s): the entry line shows as the camera moves in" % attempt)
		await seconds(scene.ZOOM59 + scene.FLASH + 0.2)
		expect(not scene._sequence_busy and scene.camera.zoom.x > walking_zoom59 * 1.5, "59 (%s): the camera is in close, the lines wait" % attempt)
		expect(scene._pick(scene.figures.spell59_tree.global_position + scene.figures.spell59_tree.get_rect().get_center()) == "",
			"59 (%s): in the zoom, a click off the lines does nothing" % attempt)
		expect(scene.LINE_ORDER.all(func(k): return target_ink(scene, scene.pieces[k], "#" + k).is_finite()),
			"59 (%s): in the zoom each water line picks on its own" % attempt)
		match attempt:
			"wrong":
				var heard59 := []
				root.get_node("Audio").played.connect(func(id): heard59.append(id))
				scene._line59(scene.LINE_ORDER[0])
				scene._line59(scene.LINE_ORDER[2])
				expect("survival.sizzle" in heard59, "59: a wrong line hisses like water on a hot plate")
				expect(scene.mode == scene.Mode.WALK and scene.avatar.keys and not scene._solved.has(59), "59: a wrong line ends the game")
				expect(scene.hud._text.contains(scene._hints.text("survival.59", "feedback", "wrong")), "59: a wrong line shows the failure line")
				await seconds(scene.ZOOM59 + 0.2)
				expect(is_equal_approx(scene.camera.zoom.x, walking_zoom59) and scene._zoom59.is_empty(), "59: the camera zooms back out")
			"esc":
				scene._unhandled_input(key_press(KEY_ESCAPE))
				expect(scene.mode == scene.Mode.WALK and scene.avatar.keys, "59: [esc] leaves the zoom")
				await seconds(scene.ZOOM59 + 0.2)
			"win":
				for key in scene.LINE_ORDER:
					scene._line59(key)
	await seconds(0.8)
	expect(scene._solved.has(59) and scene.mode == scene.Mode.SCENE and scene.pieces.spell59_seated_man.visible and not scene.avatar.visible,
		"in order, he becomes the seated man and the water flows")
	await seconds(0.4 + scene.STREAM.RUN + scene.GLOW_WAIT + 0.6)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible and scene.pieces.spell59_seated_man.visible,
		"the scene glows, then he stands again on his own; the seated man stays")
	expect(scene.avatar.position.x == 1798.0 and scene.avatar.facing == -1, "59: he returns at the authored pose beside the chair")
	expect(scene.breaths.flying.size() + scene.breaths.carried.size() == 2, "the water's sail flies to him as he comes back (57 gave the first)")

	# 52, 53: the seated man's arm moves his hand along a level line, leaning in only once it is straight
	scene.reset()
	await frames()
	var t = scene.tables
	for sp in [52, 53]:
		var altar_id := "spell52_altar" if sp == 52 else "spell53_offering_table"
		var altar := target_ink(scene, scene.pieces[altar_id], "#" + altar_id)
		var chair := target_ink(scene, scene.pieces["spell%d_chair" % sp], "#seat%d" % sp)
		scene.gate_used = true
		scene.avatar.min_x = scene.min_x()
		for target in [["the altar" if sp == 52 else "the offering table", altar], ["the chair", chair]]:
			expect(target[1].is_finite() and scene._click_rite(target[1]), "%d: %s can be clicked" % [sp, target[0]])
			arrive(scene)
			var stand_x := 5203.0 if sp == 52 else 4437.0
			expect(scene.avatar.position.x == stand_x and scene.avatar.facing == 1, "%d: he approaches the chair in the authored pose (clicking %s)" % [sp, target[0]])
			expect(scene.mode == scene.Mode.TABLE and not t.g.get("playing", true), "%d: clicking %s begins seating" % [sp, target[0]])
			scene._unhandled_input(key_press(KEY_ESCAPE))
			await seconds(1.1)
			expect(scene.mode == scene.Mode.WALK and t.g.is_empty() and scene.avatar.visible and scene.avatar.modulate.a == 1.0,
				"%d: Esc during seating safely restores the walking avatar" % sp)
			expect(scene.avatar.position.x == stand_x and scene.avatar.facing == 1, "%d: he stands beside the chair in the same pose" % sp)
	for sp in [52, 53]:
		var r: Dictionary = t.rigs[sp]
		t.pose(r, r.T0.x)
		expect(r.eff.global_position.distance_to(r.T0) < 0.5 and r.u == 0.0, "%d: as drawn, his hand is where it is drawn" % sp)
		t.pose(r, r.T0.x - 20.0)
		expect(r.u == 0.0 and absf(r.eff.global_position.y - r.T0.y) < 0.5, "%d: bending in keeps his hand level, without leaning" % sp)
		t.pose(r, r.x_max)
		expect(r.u > 0.0 and absf(r.eff.global_position.y - r.T0.y) < 0.5 and absf(r.eff.global_position.x - r.x_max) < 0.5, "%d: stretched out, he leans in and his hand stays level" % sp)
	t.pose(t.rigs[53], t.rigs[53].x_min)
	expect(absf(scene.pieces.spell53_hand.global_rotation) < 0.001, "53: the cup stays level")
	var altar: Dictionary = scene.level.pieces.spell52_altar
	expect(t.rigs[52].loaves.y > altar.x + altar.w * 0.75, "52: his hand reaches most of the loaves")
	scene.reset()
	await frames()

	# 52: the man and his chair are one thing
	var man52: Vector2 = target_ink(scene, scene.figures.spell52_seated_man, "#seat52")
	var chair52: Vector2 = target_ink(scene, scene.pieces.spell52_chair, "#seat52")
	expect(man52.is_finite() and chair52.is_finite(), "52: the man and his chair are one thing: a click on either starts the game")
	scene._set_hover("#seat52")
	expect(scene._special_glows.any(func(g): return g.get_parent() == scene.pieces.spell52_chair) and scene._special_glows.any(func(g): return g.get_parent() == scene.figures.spell52_seated_man),
		"52: and they glow together")
	scene._set_hover("")
	# 52: excrement his arm meets is kept off; on the loaves it costs a flesh sign
	t.start(52)
	var seated_by := Time.get_ticks_msec() + 4000
	while not t.g.get("waiting", false) and Time.get_ticks_msec() < seated_by:
		await process_frame
	expect(scene.mode == scene.Mode.TABLE and t.g.get("waiting", false) and not t.g.playing and t.g.flesh == t.FLESH and scene.figures.spell52_seated_man.visible,
		"52: clicking the chair seats him, and the game waits for [enter]")
	t.process(5.0)
	scene._unhandled_input(key_press(KEY_SPACE))
	expect(t._falling().is_empty() and not t.g.playing, "52: before [enter] nothing falls")
	scene._unhandled_input(key_press(KEY_ENTER))
	expect(t.g.playing and not t.g.waiting, "52: [enter] begins the game")
	await seconds(scene.widen.CAMERA_SLIDE + scene.widen.DROP + scene.widen.OPEN + 0.3)
	expect(scene.widen.amount == 1.0 and scene.widen.cell == scene.widen.CELLS[52], "52: the vignette opens out")
	expect(scene.widen.walls == scene.widen.WALLS[52] and scene.widen.lowered == 1.0 and scene.widen._ink[0].position.y == scene.widen.REST, "52: its column of text has slid down whole, its top under the double ground line")
	expect(scene.widen._spread()[0] == 0.0 and is_equal_approx(scene.widen._spread()[1], scene.widen.WIDEN + scene.widen.RIGHT_EXTRA[52]), "52: the left line stays where it is and the right one pushes out RIGHT_EXTRA beyond the others")
	expect(neighbours_keep_distance(scene.widen, scene.camera.zoom.x, scene.camera.zoom.x / SCROLL_CAMERA.OPEN_ZOOM), "52: the figures beyond the lines keep their walking-size distance from them")
	var hand_to := Vector2.ZERO
	var wrist := Vector2(-t.HAND_LEN, 0.0)
	var tip_x: float = -t.TIP_TRIM                      # where the keep-off area's thick end is
	var wrist_x: float = -t.HAND_LEN + t.WRIST_TRIM     # and its narrow end
	expect(t.hand_gap(Vector2(tip_x, t.ARM_HALF - 0.5), wrist, hand_to) < 0.0 and t.hand_gap(Vector2(tip_x, t.ARM_HALF + 0.5), wrist, hand_to) > 0.0, "52: at its tip the hand keeps off as thick as before")
	expect(t.hand_gap(Vector2(wrist_x, t.WRIST_HALF - 0.5), wrist, hand_to) < 0.0 and t.hand_gap(Vector2(wrist_x, t.WRIST_HALF + 0.5), wrist, hand_to) > 0.0 and t.WRIST_HALF < t.ARM_HALF, "52: where it meets the wrist the hand is narrower")
	var mid_x := (tip_x + wrist_x) / 2.0
	expect(t.hand_gap(Vector2(mid_x, (t.ARM_HALF + t.WRIST_HALF) / 2.0 - 0.5), wrist, hand_to) < 0.0 and t.hand_gap(Vector2(mid_x, (t.ARM_HALF + t.WRIST_HALF) / 2.0 + 0.5), wrist, hand_to) > 0.0, "52: and narrows steadily between")
	var pr: float = t._filth_radius()
	expect(t.hand_gap(Vector2(wrist_x - t.WRIST_HALF - pr + 0.5, 0.0), wrist, hand_to) < pr and t.hand_gap(Vector2(wrist_x - t.WRIST_HALF - pr - 0.5, 0.0), wrist, hand_to) > pr, "52: a piece's centre is stopped where the drawn hand begins, not out over the arm")
	expect(t.hand_gap(Vector2(tip_x + t.ARM_HALF + pr - 0.5, 0.0), wrist, hand_to) < pr and t.hand_gap(Vector2(tip_x + t.ARM_HALF + pr + 0.5, 0.0), wrist, hand_to) > pr, "52: and stopped just past the fingertip")
	var r52: Dictionary = t.rigs[52]
	t._clear_falling()          # (it has been falling by itself while the room opened)
	t.g.blocked = 0
	t.g.flesh = t.FLESH
	t.pose(r52, r52.T0.x)
	t.g.timer = 99.0
	t._drop()
	t.g.falling[-1].sprite.global_position = r52.eff.global_position
	t._fall(0.0)
	expect(t.g.blocked == 1, "52: excrement his hand meets is kept off the loaves")
	t.pose(r52, r52.x_min)
	t._drop()
	t.g.falling[-1].sprite.position = Vector2(r52.loaves.y, r52.loaves_top)
	t._fall(0.0)
	expect(t.g.flesh == t.FLESH - 1, "52: excrement on the loaves costs a flesh sign")
	# the last flesh sign: a was-sceptre is lost, he stands up, and the game does not start again by itself
	scene._carried.append(scene._sceptres[0])
	t.g.flesh = 1
	t._hurt()
	expect(scene._carried.is_empty() and not t.g.get("playing", false), "52: the last flesh sign loses the game and a sceptre")
	await seconds(2.5)
	expect(t.g.is_empty() and scene.mode == scene.Mode.WALK,
		"52: then he stands up beside his chair, and nothing restarts")
	t.start(52)      # the chair can be clicked again
	seated_by = Time.get_ticks_msec() + 4000
	while not t.g.get("waiting", false) and Time.get_ticks_msec() < seated_by:
		await process_frame
	expect(scene.mode == scene.Mode.TABLE and t.g.get("waiting", false) and t.g.flesh == t.FLESH and t.g.blocked == 0, "52: entered again, it waits for [enter] with all its signs")
	t.begin_play()
	expect(t.g.playing, "52: [enter] begins it")
	# 52: only his hand keeps excrement off the loaves, not the arm leading to it
	t.g.timer = 99.0
	var outcome := func(at: Vector2) -> String:
		t.g.flesh = t.FLESH
		t.g.blocked = 0
		t._drop()
		var f: Dictionary = t.g.falling[-1]
		f.sprite.global_position = at
		for i in 400:
			t._fall(0.02)
			if f.done:
				break
		return "blocked" if t.g.blocked == 1 else ("hurt" if t.g.flesh == t.FLESH - 1 else "none")
	t.pose(r52, r52.x_max)
	var shoulder_at: Vector2 = r52.shoulder.global_position
	var elbow_at: Vector2 = r52.elbow.global_position
	var hand_at: Vector2 = r52.eff.global_position
	expect(outcome.call(shoulder_at.lerp(elbow_at, 0.5)) == "hurt", "52: excrement at his upper arm is not kept off the loaves")
	expect(outcome.call(elbow_at) == "hurt", "52: excrement at his elbow is not kept off the loaves")
	expect(outcome.call(elbow_at.lerp(hand_at, 0.25)) == "hurt", "52: excrement along his forearm is not kept off the loaves")
	expect(outcome.call(hand_at) == "blocked", "52: excrement at his hand is kept off the loaves")
	expect(outcome.call(Vector2(hand_at.x, t.FALL_FROM)) == "blocked", "52: excrement falling onto his hand is kept off")
	expect(outcome.call(Vector2(r52.loaves.x + 4.0, t.FALL_FROM)) == "hurt", "52: his arm stretched out and still no longer shields the loaves")
	t.g.flesh = t.FLESH
	t.g.blocked = 0
	t.pose(r52, r52.T0.x)
	Input.action_press("game_right")
	t.process(0.1)
	Input.action_release("game_right")
	var moved52: float = r52.x - r52.T0.x
	expect(is_equal_approx(moved52, t.HAND_SPEED * 0.1), "52: his hand moves at HAND_SPEED")
	for key in [KEY_D, KEY_W]:      # the letters: D moves his hand as the right arrow does; W does nothing here
		t.pose(r52, r52.T0.x)
		var letter := InputEventKey.new()
		letter.keycode = key
		letter.pressed = true
		Input.parse_input_event(letter)
		Input.flush_buffered_events()
		t.process(0.1)
		letter.pressed = false
		Input.parse_input_event(letter)
		Input.flush_buffered_events()
		if key == KEY_D:
			expect(is_equal_approx(r52.x - r52.T0.x, moved52), "52: D moves his hand as the right arrow does")
		else:
			expect(r52.x == r52.T0.x, "52: W does nothing: the table takes only left and right")
	t.pose(r52, r52.T0.x)
	t.g.blocked = t.COVER_NEED - 1
	t._drop()
	t.g.falling[-1].sprite.global_position = r52.eff.global_position
	t.process(0.0)
	t.process(0.0)
	await seconds(2.6)       # (the pose, the glow, then his fade in)
	expect(scene._solved.has(52) and scene.mode == scene.Mode.WALK and scene.figures.spell52_seated_man.visible, "52: enough kept off, he stands up; the seated man stays")

	# 53: a caught part flies to its place on the table; caught excrement costs a flesh sign
	t.start(53)
	await seconds(0.6)
	expect(t.g.get("waiting", false) and not t.g.playing, "53: the game waits for [enter] too")
	t.begin_play()
	var r53: Dictionary = t.rigs[53]
	var speed53: float = t.get_script().get_script_constant_map().get("HAND_SPEED_53", 0.0)
	t.g.timer = 99.0
	t.pose(r53, r53.T0.x)
	Input.action_press("game_right")
	t.process(0.1)
	Input.action_release("game_right")
	var moved53: float = r53.x - r53.T0.x
	expect(speed53 > t.HAND_SPEED and is_equal_approx(moved53, speed53 * 0.1) and moved53 > moved52, "53: his hand moves faster than in 52, at HAND_SPEED_53")
	t.pose(r53, r53.T0.x)
	var cup: Sprite2D = scene.pieces.spell53_hand
	var in_cup := func(f: Dictionary) -> void:
		var half: Vector2 = f.sprite.texture.get_size() / 2.0
		f.sprite.global_position = cup.global_position + cup.texture.get_size() / 2.0 - Vector2(0.0, half.y)
	t.g.timer = 99.0
	t.g.missed = -100
	t._drop()
	var part: String = t.g.falling[-1].kind
	in_cup.call(t.g.falling[-1])
	t._fall(0.0)
	var landed: Sprite2D = t.g.landing[0].sprite if t.g.get("landing", []).size() == 1 else null
	var landed_at: Vector2 = landed.global_position if landed else Vector2.ZERO
	expect(landed != null and t.g.placed == [part] and not scene.pieces[part].visible, "53: a caught loaf lands on the cup first")
	t._drop()
	t._fall(0.0)
	t._fall(0.0)
	expect(t.g.placed == [part] and t.g.falling.size() == 1, "53: a loaf resting on the cup is not caught twice, and a new piece can fall")
	t.g.falling[0].done = true                   # (that piece is only for this check: it must not fall into the cup by chance)
	t.g.falling[0].sprite.queue_free()
	t._fall(0.0)
	await seconds(t.LOAF_REST * 0.5)
	expect(landed.global_position.is_equal_approx(landed_at) and not scene.pieces[part].visible, "53: it rests on the cup for a moment")
	await until(func(): return landed.global_position.y > landed_at.y + 4.0, 10.0)
	expect(landed.global_position.y > landed_at.y and not scene.pieces[part].visible, "53: then it falls toward the table")
	await seconds(1.5)
	expect(part == t.PARTS[0] and t.g.placed == [part] and scene.pieces[part].visible and t.g.landing.is_empty() and not is_instance_valid(landed), "53: a caught loaf goes to its place on the table")
	t.g.missed = 100
	t._drop()
	in_cup.call(t.g.falling[-1])
	t._fall(0.0)
	expect(t.g.flesh == t.FLESH - 1 and t.g.placed.size() == 1, "53: caught excrement costs a flesh sign")
	t.g.missed = -100
	t._drop()
	t.g.missed = 0
	t.g.falling[-1].sprite.position.y = float(scene.level.ground) + 200.0
	t._fall(0.0)
	expect(t.g.missed == 1, "53: a part that drops past him makes excrement likelier")
	t.g.placed.assign(t.PARTS.slice(0, t.PARTS.size() - 1))
	t.g.missed = -100
	t._drop()
	in_cup.call(t.g.falling[-1])
	t._fall(0.0)
	t.process(0.0)
	t.process(0.0)
	expect(not scene._solved.has(53) and t.g.landing.size() == 1, "53: the table is not done while its last loaf is still falling")
	while not scene._solved.has(53):
		t.process(0.1)
		await process_frame
	t.process(0.1)
	await frames(2)
	expect(t._flesh.all(func(f): return not f.visible), "53: won, the flesh signs are gone and stay gone while the table glows")
	await seconds(3.0)
	expect(scene._solved.has(53) and scene.mode == scene.Mode.WALK and scene.pieces.spell53_whisp5.visible, "53: the table heaped, he stands up")
	expect(scene.breaths.carried.size() + scene.breaths.flying.size() == 1, "53: the heaped altar gives him a sail")
	expect(r53.hips.visible, "53: the seated man stays")

	# 47: claimed, a death brings him back to the pylon, where he takes back the sceptres he claimed with
	scene.reset()
	await frames()
	scene.gate_used = true
	scene._take_sceptres()
	var seat: Sprite2D = scene.pieces.spell47_seat
	var img := seat.texture.get_image()
	var ink := Vector2.ZERO
	for y in img.get_height():
		for x in img.get_width():
			if ink == Vector2.ZERO and img.get_pixel(x, y).a > 0.8:
				ink = seat.global_position + Vector2(x, y)
	expect(scene._pick(ink) == "#claim", "47: the seat sign can be clicked")
	scene._use("#claim", ink)
	await seconds(0.3)
	expect(scene.hud._text == scene._hints.text("survival.47", "success") and scene._descriptions.text("spell47_bird_shrine") != scene._hints.text("survival.47", "success"),
		"47: clicking the home sign says the claim line; the pylon's own description is another line")
	expect(scene.claimed and scene.pieces.spell47_ba.visible and scene.claim_count == 2, "47: claiming the dwelling brings the ba")
	expect(scene._imprints.filter(func(s): return s.visible and s.modulate == Color.WHITE).size() == 2
		and scene._sceptres.all(func(o): return not o.sprite.visible), "47: claiming puts both sceptres in ink on the pylon and clears his back")
	scene._lose_sceptre()
	expect(scene._imprints[0].modulate == Color.WHITE and scene._imprints[1].modulate.a < 0.5, "47: only the spent sceptre fades")
	scene._lose_sceptre()
	scene._die("48", scene.avatar.position, -1)
	await seconds(4.0)
	expect(scene.mode == scene.Mode.WALK and scene.claimed and is_equal_approx(scene.avatar.position.x, scene.RESPAWN_X), "47: dead, claimed: he comes back at the pylon")
	expect(scene._carried.size() == 2 and scene._imprints[0].modulate == Color.WHITE and scene._imprints[1].modulate == Color.WHITE
		and scene._sceptres.all(func(o): return not o.sprite.visible), "47: full respawn refreshes the sceptres at the pylon only")

	# 54–62: the raised hands start empty; a sail found at a spot is held up, then dragged onto a hand
	scene.reset()
	await frames()
	var b = scene.breaths
	expect(b.HANDS.all(func(k): return not scene.pieces[k].visible), "54–62: the seven raised hands are empty")
	var ink_of := func(s: Sprite2D) -> Vector2:
		var im := s.texture.get_image()
		for y in im.get_height():
			for x in im.get_width():
				if im.get_pixel(x, y).a > 0.8:
					return s.global_position + Vector2(x, y)
		return Vector2.ZERO
	var spot: Vector2 = ink_of.call(scene.pieces.breath_loc1)
	expect(scene._pick(spot) == "#breath_loc1", "a hidden sail's spot can be clicked")
	expect(scene._special_sprites("#breath_loc1") == [scene.pieces.breath_loc1], "part for whole: a sail sign glows alone")
	for key in ["breath_loc1", "breath_loc3", "breath_loc4"]:
		var caption: String = b.HOSTS[key].get_file()
		expect(caption in scene.PARTED and scene._parts(caption) == [scene.pieces[key]], "%s glows with its whole caption %s" % [key, caption])
	expect(scene.pieces.breath_loc2.z_index > scene.get_node("WallText").z_index, "the sail sign in 57's column is drawn over its papyrus, so that its glow shows")
	var host1: Sprite2D = scene.get_node(b.HOSTS.breath_loc1)
	var whole1: Texture2D = host1.texture
	var in_host1 := Vector2i(host1.to_local(spot))
	expect(whole1.get_image().get_pixelv(in_host1).a > 0.5 and scene.pieces.breath_loc1.modulate == Color.WHITE, "before it is taken, the sign is drawn whole in its caption")
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	var centre_of := func(s: Sprite2D) -> float: return s.global_position.x + s.texture.get_width() / 2.0
	var prior_text: String = scene.hud._text
	scene._use("#breath_loc1", spot)
	expect(b.carried.is_empty() and scene.avatar.is_walking() and scene.hud._text == prior_text, "clicking a sail's sign sends him walking to it: no sail yet, no reading yet")
	arrive(scene)
	scene._was_x = scene.avatar.position.x   # (a walk of the test, no crossing of the lines on the way)
	expect(is_equal_approx(scene.avatar.position.x, centre_of.call(scene.pieces.breath_loc1)), "arrived under the sign")
	expect(scene.hud._text == scene._hints.text("survival.sails", "feedback", "found"), "a sail taken from its sign says so on arrival")
	var flier: MoveableObject = b.flying[0] if b.flying.size() == 1 else null
	expect(flier != null and b.carried.is_empty() and flier.sprite.global_position.is_equal_approx(scene.pieces.breath_loc1.global_position)
		and flier.sprite.texture == scene.pieces.breath_loc1.texture and scene.pieces.breath_loc1.visible, "his sail first appears at the sign, which stays drawn")
	expect(scene.pieces.breath_loc1.modulate == UI.inked(UI.FAINT_INK) and host1.texture != whole1 and host1.texture.get_image().get_pixelv(in_host1).a < 0.05,
		"taken, the sign vanishes from its caption and leaves a faint imprint")
	expect(scene._pick(spot) == host1.name and scene._parts(host1.name).has(scene.pieces.breath_loc1), "the imprint is read, and glows, with its caption")
	expect(b.carried_at(flier.sprite.global_position + Vector2(20.0, 20.0)) == null and b.loc_at(spot) == "", "a sail in flight cannot be dragged, and the sign gives nothing a second time")
	await seconds(b.FLIGHT / 2.0)
	expect(flier.sprite.global_position.x != scene.pieces.breath_loc1.global_position.x or flier.sprite.global_position.y != scene.pieces.breath_loc1.global_position.y, "the sail moves towards him")
	await seconds(b.FLIGHT)
	expect(b.flying.is_empty() and b.carried == [flier] and flier.state == MoveableObject.State.WORN
		and flier.sprite.global_position.is_equal_approx((scene.avatar.carrying_transform() * Transform2D(0.0, b.CARRY)).origin), "it lands as a sail he carries, held up in front of him")
	var second_spot: Vector2 = ink_of.call(scene.pieces.breath_loc2)
	expect(scene._pick(second_spot) == "#breath_loc2" and scene._click_rite(second_spot), "the sail remains clickable inside the foreground column")
	scene.walk_then(scene.avatar.position.x + 500.0)
	arrive(scene)
	scene._was_x = scene.avatar.position.x   # (a walk of the test, no crossing of the lines on the way)
	expect(b.carried.size() == 1 and b.flying.is_empty() and not b.taken.has("breath_loc2") and scene._pick(second_spot) == "#breath_loc2", "walking elsewhere before he gets there gives no sail")
	scene._click_rite(second_spot)
	scene._click_rite(second_spot)
	arrive(scene)
	scene._was_x = scene.avatar.position.x   # (a walk of the test, no crossing of the lines on the way)
	arrive(scene)
	scene._was_x = scene.avatar.position.x   # (a walk of the test, no crossing of the lines on the way)
	expect(b.flying.size() == 1, "two clicks on one sign send one sail")
	await seconds(b.FLIGHT * 2.0)
	expect(b.carried.size() == 2 and b.flying.is_empty() and scene._pick(spot) != "#breath_loc1", "clicked, the spot gives him a sail, once")
	expect(b.carried[1].sprite.global_position.y < b.carried[0].sprite.global_position.y, "his sails are held up, stacked")
	var hand: Sprite2D = scene.pieces.spell55_sail
	var front: MoveableObject = b.carried[1]
	var sail_hit := Vector2.INF       # a point inside its outline where the drawing itself is clear: still the sail
	var sail_image: Image = front.sprite.texture.get_image()
	for y in range(0, sail_image.get_height(), 2):
		for x in range(0, sail_image.get_width(), 2):
			var p: Vector2 = front.sprite.to_global(front.sprite.get_rect().position + Vector2(x, y))
			if not sail_hit.is_finite() and sail_image.get_pixel(x, y).a < 0.1 and not front.contains_point(p) and scene._descriptions.hit(front.sprite, p):
				sail_hit = p
	expect(sail_hit.is_finite() and b.carried_at(sail_hit) == front, "a carried sail is picked by its filled drawing and a little air, not by thin ink alone")
	# facing right, the sail he carries is turned with him: taking hold of it leaves it exactly where it was under the pointer, still turned
	scene.avatar.facing = 1
	scene.avatar.sprite.flip_h = scene.avatar.facing != scene.avatar.drawn_facing
	front.follow()
	var mirrored := front.sprite.global_transform.determinant() < 0.0
	var seen_at: Vector2 = front.sprite.to_global(front.sprite.get_rect().get_center())
	var before := front.sprite.global_transform
	b.start_drag(front, seen_at)
	expect(front.contains_point(seen_at) and (front.sprite.global_transform.determinant() < 0.0) == mirrored and front.sprite.global_transform.origin.is_equal_approx(before.origin),
		"facing %s, taking hold of a carried sail keeps it where it was under the pointer, turned as it was" % ["right" if scene.avatar.sprite.flip_h else "left"])
	b.drag(seen_at + Vector2(30.0, 10.0))
	expect(front.contains_point(seen_at + Vector2(30.0, 10.0)), "dragged, the sail stays under the pointer")
	b.drop(seen_at)
	await frames()
	scene.avatar.facing = -1
	scene.avatar.sprite.flip_h = scene.avatar.facing != scene.avatar.drawn_facing
	front.follow()
	var grab: Vector2 = front.sprite.global_position + front.sprite.texture.get_size() / 2.0
	b.start_drag(front, grab)
	b.drag(Vector2(9999.0, 0.0))
	b.drop()
	await frames()
	expect(b.carried.size() == 2 and front.state == MoveableObject.State.WORN, "dropped away from a hand, the sail goes back to him")
	# turning around: the sails are never drawn turned round (mirrored); they only stand on his other side, where the mirror of
	# his hand puts them. Turning again and again brings them back to the same place.
	var sail_rects := func() -> Array:
		return b.carried.map(func(o): return o.sprite.global_transform * o.sprite.get_rect())
	var turn_to := func(facing: int) -> void:
		scene.avatar.facing = facing
		scene.avatar._process(0.0)
		scene.breaths.turn()
		await frames(3)
	await turn_to.call(-1)
	var rects_left: Array = sail_rects.call()
	var axis: float = scene.avatar.global_position.x
	await turn_to.call(1)
	var rects_right: Array = sail_rects.call()
	var mirrored_ok := true
	for i in rects_left.size():
		var want := Rect2(2.0 * axis - rects_left[i].end.x, rects_left[i].position.y, rects_left[i].size.x, rects_left[i].size.y)
		mirrored_ok = mirrored_ok and rects_right[i].position.is_equal_approx(want.position) and rects_right[i].size.is_equal_approx(want.size)
	expect(mirrored_ok, "facing right, each carried sail is where the mirror of his left side puts it")
	expect(b.carried.all(func(o): return o.sprite.global_transform.determinant() > 0.0), "facing right, the sails are drawn as they are, not turned round")
	await turn_to.call(-1)
	await turn_to.call(1)
	await turn_to.call(-1)
	var rects_again: Array = sail_rects.call()
	expect(rects_again.size() == rects_left.size() and range(rects_left.size()).all(func(i): return rects_again[i].position.is_equal_approx(rects_left[i].position)), "turning again and again leaves the sails where they were")
	# turning round while he holds one: where it goes back to is the side he now faces
	await turn_to.call(-1)
	b.start_drag(front, front.sprite.global_position + front.sprite.texture.get_size() / 2.0)
	scene.avatar.facing = 1
	scene.avatar._process(0.0)
	scene.breaths.turn()
	await frames(3)
	b.drop()
	scene.breaths.turn()
	await frames(3)
	var rect_after: Rect2 = front.sprite.global_transform * front.sprite.get_rect()
	var want_after: Rect2 = rects_right[rects_right.size() - 1]
	expect(front.state == MoveableObject.State.WORN and is_equal_approx(rect_after.position.x, want_after.position.x), "turned round while holding a sail, it goes back to the side he faces")
	await turn_to.call(-1)
	grab = front.sprite.global_position + front.sprite.texture.get_size() / 2.0
	b.start_drag(front, grab)
	b.drag(hand.global_position + hand.texture.get_size() / 2.0)
	b.drop()
	await seconds(0.5)
	expect(b.filled.has("spell55_sail") and hand.visible and b.carried.size() == 1, "dropped onto an empty raised hand, the sail fills it as drawn")
	expect(scene.hud._text.contains(scene._hints.text("survival.sails", "feedback", "filled")), "a sail returned to a hand says so")
	scene.reset()
	await frames()
	expect(b.carried.is_empty() and b.taken.is_empty() and not hand.visible, "starting over, the sails are hidden again")
	expect(host1.texture == whole1 and scene.pieces.breath_loc1.modulate == Color.WHITE, "starting over, the signs are drawn whole again")
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	var loc3_texture: Texture2D = scene.pieces.breath_loc3.texture
	var strays := func() -> int: return scene.find_children("*", "Sprite2D", true, false).filter(func(n): return n.texture == loc3_texture and not n.has_meta("piece_id")).size()
	scene._use("#breath_loc3", Vector2.ZERO)
	arrive(scene)
	scene._was_x = scene.avatar.position.x   # (a walk of the test, no crossing of the lines on the way)
	await seconds(b.FLIGHT / 3.0)
	scene.reset()
	await seconds(b.FLIGHT * 2.0)
	expect(b.flying.is_empty() and b.carried.is_empty() and b.taken.is_empty() and strays.call() == 0, "starting over while a sail flies leaves no sail, carried or stray")
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	scene._use("#breath_loc3", Vector2.ZERO)
	arrive(scene)
	scene._was_x = scene.avatar.position.x   # (a walk of the test, no crossing of the lines on the way)
	await seconds(b.FLIGHT / 3.0)
	b.to_pylon()
	await seconds(b.FLIGHT * 2.0)
	expect(b.flying.is_empty() and b.carried.is_empty() and b.on_pylon.size() == 1 and strays.call() == 1, "dead with a sail in flight, it lies on the pylon once with the others")
	scene.reset()
	await frames()

	# 45: rocked too wide, the mummy falls and its head comes off; he is back at the door
	scene.reset()
	await frames()
	scene._take_sceptres()
	walk(scene, scene.LINE_44_45 + scene.HALF)
	scene._enter_gate()
	scene.avatar.set_process(true)
	await until_mode(scene, scene.Mode.MUMMY)
	var spent: MoveableObject = scene._spent45
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await until_mode(scene, scene.Mode.WALK)
	expect(not scene.gate_used and scene._carried.size() == 3 and spent.sprite.visible and spent.sprite.material == spent._carry_material
		and spent.sprite.modulate == Color.WHITE, "45: Esc refunds the visible sceptre at the black door")
	expect(scene.hud._text == scene._hints.text("survival.45", "feedback", "left"), "45: Esc shows the leave line")
	await frames(2)
	expect(spent.state == MoveableObject.State.WORN and spent.sprite.global_position.is_equal_approx((scene.avatar.carrying_transform() * spent.carry_pose).origin)
		and spent.sprite.z_index == spent.worn_z_index, "45: the refunded sceptre is back on his back, not where it was lost")
	await seconds(1.8)
	expect(spent.sprite.visible, "45: the refunded sceptre stays visible after the crumble would finish")
	var door := (scene.get_node("Figures/Spell44/DoorDark") as ColorRect).get_global_rect().get_center()
	scene._click_rite(door)
	arrive(scene)
	expect(scene._carried.size() == 2, "45: the black door spends a sceptre again")
	await until_mode(scene, scene.Mode.MUMMY)
	expect(scene._mummy_waiting, "45: and the swaying waits for [enter] again")
	scene._begin45()
	scene._swing = scene.MUMMY_FALL
	await frames(2)
	expect(scene.mode == scene.Mode.SCENE, "45: past the fall angle it falls")
	expect(not scene._gauge.visible, "45: falling, the steadiness bar is gone")
	await seconds(2.0)
	expect(scene.pieces.spell45_mummy_head.position != scene._head_at or scene.mode == scene.Mode.WALK, "45: its head comes off")
	await until_mode(scene, scene.Mode.WALK)
	expect(scene.widen.amount == 0.0, "45: fallen, the vignette is back as drawn")
	expect(not scene.gate_used and scene._look == "43" and scene._carried.size() == 2 and scene.get_node("Figures/Spell44/DoorDark").visible, "45: fallen, he is back at the black door as the worshipper, with the sceptres left")
	expect(scene.get_node("Figures/Spell45/Mummy").rotation == 0.0 and scene.pieces.spell45_mummy_head.position == scene._head_at, "45: the mummy stands as drawn again")
	# with no sceptre left once inside, the fall kills him
	scene._carried.pop_back().sprite.visible = false
	scene._enter_gate()
	await until_mode(scene, scene.Mode.MUMMY)
	scene._begin45()
	scene._swing = scene.MUMMY_FALL
	await until_mode(scene, scene.Mode.WALK)
	expect(not scene.gate_used and scene._look == "43" and scene.avatar.position == scene._start, "45: fallen with no sceptre left, the level begins again")
	expect(scene.pieces.spell45_mummy_body.material == null and scene.pieces.spell45_mummy_head.position == scene._head_at, "45: starting over, the mummy is whole")
	scene.avatar.set_process(false)

	scene.reset()
	scene._take_sceptres()
	scene._enter_gate()
	await until_mode(scene, scene.Mode.MUMMY)
	expect(scene.mode == scene.Mode.MUMMY, "45: the mummy is ready to leave before restarting")
	scene._unhandled_input(key_press(KEY_ESCAPE))
	expect(scene.mode == scene.Mode.SCENE, "45: Esc starts the exit fade")
	await frames(2)
	expect(not scene._gauge.visible, "45: leaving, the steadiness bar is gone")
	scene.reset()
	await seconds(scene.DARK * 2.0)
	expect(scene.mode == scene.Mode.WALK and scene._dark.modulate.a == 0.0, "45: Restart cancels the exit blackout")
	scene.mode = scene.Mode.MUMMY
	scene._swing = scene.MUMMY_START
	await frames(2)
	expect(scene._gauge.visible, "45: the steadiness bar shows whenever he is the mummy")
	scene.reset()
	await frames(2)
	expect(not scene._gauge.visible, "45: restarting, the steadiness bar is gone")

	# no sceptres left at the door: his head falls, what is left of him reddens and crumbles, and the level begins again
	scene.reset()
	await frames()
	walk(scene, scene.LINE_44_45 + scene.HALF)
	scene.journal.append("spell43_osiris")
	scene._enter_gate()
	var loose: Array = scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4)
	expect(scene.mode == scene.Mode.SCENE and not scene.avatar.visible and loose.size() == 2, "without sceptres, the gate kills him: his picture takes his place in two parts")
	expect(loose.any(func(n): return n.texture == scene.pieces.spell43_head.texture), "one of them is the worshipper's head")
	var head_y: float = loose.filter(func(n): return n.texture == scene.pieces.spell43_head.texture)[0].position.y
	await seconds(0.7)
	expect(loose.filter(func(n): return n.texture == scene.pieces.spell43_head.texture)[0].position.y > head_y + 20.0, "his head falls to the ground")
	await seconds(2.5)
	expect(not scene.gate_used and scene._look == "43" and scene.avatar.position == scene._start and scene._sceptres.all(func(o): return o.state == MoveableObject.State.WORLD), "after he has crumbled the level begins again")
	expect(scene.avatar.visible and scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4).is_empty() and scene.hud._text == scene._hints.message("survival.gate_died"), "he is whole again for the next run, after the gate's death line")
	expect(scene.journal.has("spell43_osiris"), "the Journal is kept")
	# restart in the middle of the fall leaves nothing behind
	walk(scene, scene.LINE_44_45 + scene.HALF)
	scene._enter_gate()
	await seconds(1.3)
	scene.reset()
	await seconds(3.5)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.visible and scene._dying == null and scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4).is_empty(), "restarting mid-fall leaves him whole and nothing behind")
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	var stream_on_return := target_ink(scene, scene.pieces.spell57_stream, "#water57")
	if stream_on_return.is_finite():
		scene._click_rite(stream_on_return)
		arrive(scene)
	expect(scene.mode == scene.Mode.WATER57, "57 is active before testing Restart during bend reset")
	scene._water57(0.1)
	scene._unhandled_input(key_press(KEY_ESCAPE))
	expect(scene._bend_tween != null, "leaving 57 starts its bend reset")
	scene.reset()
	await seconds(0.4)
	var man: Sprite2D = scene.pieces.spell57_man
	expect(not man.visible and man.material.get_shader_parameter("bend") == 0.0, "Restart clears the 57 bend and the man is not drawn")
	# the black door fades in as he comes up to it, not at once
	scene.reset()
	await frames()
	var door_node := scene.get_node("Figures/Spell44/DoorDark") as ColorRect
	var door_mid: Vector2 = door_node.get_global_rect().get_center()
	walk(scene, scene.SPLICE_43_44 + 200.0)
	expect(not door_node.visible, "the door is not black before the 43|44 line")
	scene.avatar.position.x = scene.SPLICE_43_44 - 20.0
	scene._process(0.016)
	expect(door_node.visible and door_node.modulate.a < 0.2, "past the line the door begins to show, not all at once")
	expect(scene._pick(door_mid) != "#door", "a door that is barely there cannot be clicked")
	await seconds(scene.DOOR_FADE / 2.0)
	expect(door_node.modulate.a > 0.2 and door_node.modulate.a < 0.85, "halfway through DOOR_FADE it is half there")
	await seconds(scene.DOOR_FADE)
	expect(is_equal_approx(door_node.modulate.a, 1.0) and scene._pick(door_mid) == "#door", "faded in, the door can be clicked")
	walk(scene, scene.SPLICE_43_44 + 200.0)
	scene.avatar.position.x = scene.SPLICE_43_44 - 20.0
	scene._process(0.016)
	expect(door_node.modulate.a == 1.0, "walking back and forth does not fade it in again")
	scene.reset()
	expect(not door_node.visible and door_node.modulate.a == 1.0, "restarting puts the door away, fully formed for next time")
	scene.avatar.position.x = scene.SPLICE_43_44 - 20.0
	scene._process(0.016)
	await seconds(scene.DOOR_FADE * 0.25)
	scene.reset()
	await seconds(scene.DOOR_FADE)
	expect(not door_node.visible and door_node.modulate.a == 1.0, "restarting mid-fade leaves no fade running")

	# 44: at the doorway everything reddens (him and all his sceptres), then he and the spent sceptre crumble
	# together; he does not shrink; the sceptres he keeps stay, red, and are whole again when he returns
	scene.reset()
	await frames()
	scene._take_sceptres()
	walk(scene, scene.LINE_44_45 + scene.HALF)
	scene._enter_gate()
	var spent_gate: MoveableObject = scene._spent45
	expect(spent_gate == scene._sceptres[2] and scene._dying != null and not scene.avatar.visible and scene._dying.texture == scene.LOOKS["43"], "at the gate his plain picture takes his place (never the ink-mask avatar)")
	expect(scene._carried.size() == 2 and spent_gate.state == MoveableObject.State.WORN and spent_gate.sprite.visible, "the door takes a sceptre, which is still on his back as he stands there")
	var kept_red := false
	var spent_with_him := false
	var kept_not_crumbled := false
	var checked := false
	var shrank := false
	var guard := 0
	while scene.mode != scene.Mode.MUMMY and guard < 3000:
		await process_frame
		guard += 1
		shrank = shrank or scene.avatar.scale != Vector2.ONE or scene.avatar.modulate.a < 1.0
		var dying: Sprite2D = scene._dying
		if dying and dying.material and not kept_red:
			kept_red = scene._carried.size() == 2 and scene._carried.all(func(o): return o.sprite.material == o._carry_material)
			spent_with_him = spent_gate.sprite.material != null and spent_gate.sprite.material.shader == scene.DISSOLVE and dying.material.shader == scene.DISSOLVE
		if dying and amount_of(dying) > 0.0 and not checked:
			checked = true
			kept_not_crumbled = scene._carried.all(func(o): return o.sprite.material == o._carry_material and o.sprite.modulate.is_equal_approx(UI.inked(UI.RED)))
			expect(amount_of(spent_gate.sprite) > 0.0 and spent_gate.sprite.modulate.is_equal_approx(UI.inked(UI.RED)) and dying.modulate.is_equal_approx(UI.inked(UI.RED)),
				"when he begins to crumble, he and every sceptre are red and the spent one crumbles with him")
	expect(spent_with_him, "he and the spent sceptre start to crumble together")
	expect(kept_red and kept_not_crumbled, "the two sceptres he keeps turn red but do not crumble")
	await until_mode(scene, scene.Mode.MUMMY, 60.0)
	expect(not shrank, "entering the gate, he does not shrink or fade")
	expect(scene.mode == scene.Mode.MUMMY and scene._dying == null and scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4).is_empty(), "then he is the mummy, with no crumbled picture left over")
	expect(scene._carried.size() == 2 and scene._carried.all(func(o): return not o.sprite.visible) and not spent_gate.sprite.visible, "the spent sceptre is gone, and the two he keeps are out of sight while he is the mummy")
	scene._begin45()
	scene._swing = scene.MUMMY_FALL
	await until_mode(scene, scene.Mode.WALK, 60.0)
	expect(not scene.gate_used and scene._carried.size() == 2 and scene._carried.all(func(o): return o.sprite.visible and o.sprite.material == o._carry_material and o.sprite.modulate == Color.WHITE and o.state == MoveableObject.State.WORN), "fallen, the sceptres he kept are back on his back, white and whole")
	expect(scene.avatar.visible and scene.avatar.modulate == Color.WHITE and scene.avatar.scale == Vector2.ONE, "he is whole again")
	expect(door_node.visible and door_node.modulate.a == 1.0, "fallen, the black door is there at once, fully")
	# restart in the middle of the crumble leaves nothing behind
	scene.reset()
	await frames()
	scene._take_sceptres()
	walk(scene, scene.LINE_44_45 + scene.HALF)
	scene._enter_gate()
	await seconds(scene.CRUMBLE_WAIT + scene.CRUMBLE_RED)
	scene.reset()
	await seconds(4.0)
	var drawn_home := func(o: MoveableObject) -> bool:
		return o.state == MoveableObject.State.WORLD and o.sprite.visible and o.sprite.material == null and o.sprite.modulate == Color.WHITE \
			and o.sprite.global_position.is_equal_approx(o.from_loc_parent.global_transform * o.from_loc_transform.origin)
	expect(scene._sceptres.all(drawn_home), "restarting mid-crumble puts every sceptre back where it was drawn, white")
	expect(scene.mode == scene.Mode.WALK and scene._carried.is_empty() and scene._dying == null, "and he starts over")
	# the other ways to lose a sceptre (a table, filth) happen with him on screen: it crumbles in place on his back,
	# and nothing else changes
	scene._take_sceptres()
	var heard_filth := []
	var listen_filth := func(id): heard_filth.append(id)
	root.get_node("Audio").played.connect(listen_filth)
	scene.upside = true
	scene._eat_filth()
	await seconds(0.7)
	root.get_node("Audio").played.disconnect(listen_filth)
	expect("survival.head_drop" not in heard_filth, "filth eaten with a sceptre left pops no head and plays no head thud")
	scene.reset()
	await frames()
	scene._take_sceptres()
	var lost: MoveableObject = scene._lose_sceptre()
	expect(lost == scene._sceptres[2] and scene._carried.size() == 2 and lost.state == MoveableObject.State.WORN and lost.sprite.material.shader == scene.DISSOLVE, "a sceptre lost elsewhere still crumbles in place on his back")
	expect(scene._carried.all(func(o): return o.sprite.material == o._carry_material and o.sprite.modulate == Color.WHITE), "the sceptres he keeps are not touched")
	scene.reset()
	await frames()

	# 51: dying upside down, the body stays upside down where it hung, the head pops off and the body drops a little further
	scene.reset()
	await frames()
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	scene.avatar.position.x = scene.LINE_51_52 + 60.0
	scene._set_look("48")
	scene.upside = true
	scene.avatar.upturn = -1.0
	scene._was_x = scene.avatar.position.x
	scene.avatar._process(0.0)
	var feet: Vector2 = scene.avatar.position
	var pre_loose: Array = scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4)
	var heard_pop := []
	var listen_pop := func(id): heard_pop.append(id)
	root.get_node("Audio").played.connect(listen_pop)
	scene._eat_filth()
	var loose2: Array = scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4 and not n in pre_loose)
	expect(scene.mode == scene.Mode.SCENE and loose2.size() == 2 and loose2.all(func(p): return p.flip_v), "dying upside down, his body and head are loose and still upside down")
	var span := Rect2()
	for p in loose2:
		var rect := Rect2(p.global_position - p.texture.get_size() / 2.0, p.texture.get_size())
		span = rect if span == Rect2() else span.merge(rect)
	var whole: Dictionary = scene.level.avatars.avatar_48
	expect(absf(span.end.y - feet.y) < 1.5 and absf(span.size.y - float(whole.h)) < 1.5
		and absf((span.position.x + span.end.x) / 2.0 - feet.x) < 70.0, "they fill the place he was drawn in, from his feet line up")
	var body2: Sprite2D = loose2[0]
	var head2: Sprite2D = loose2[1]
	expect(head2.global_position.y > body2.global_position.y, "upside down, the head is at the ground end, below the body")
	var body_start: float = body2.global_position.y
	var head_x0: float = head2.global_position.x
	await seconds(0.7)
	expect(is_equal_approx(body2.global_position.y, body_start + scene.DEATH_DROP) and body2.flip_v, "the head pops off and the body drops a little further, still upside down")
	root.get_node("Audio").played.disconnect(listen_pop)
	expect(heard_pop.count("survival.head_drop") == 1, "dying upside down, the head that pops off thuds once")
	expect(absf(head2.global_position.x - head_x0) > 20.0 and head2.rotation != 0.0 and absf(head2.global_position.y + head2.texture.get_height() / 2.0 - feet.y) < 20.0, "the head falls away from the body, along the ground")
	await seconds(5.0)
	expect(scene.mode == scene.Mode.WALK and scene.avatar.upturn == 1.0 and scene.avatar.visible and scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4).is_empty(), "back at the start he is upright and nothing is left over")
	# upright, nothing changes: the head and body are not turned, and the body does not drop
	scene.reset()
	await frames()
	scene.avatar.upturn = 1.0
	scene._die("48", scene.avatar.position, -1)
	var loose3: Array = scene.get_children().filter(func(n): return n is Sprite2D and n.z_index == 4)
	var up_start: float = loose3[0].global_position.y
	await seconds(0.7)
	expect(loose3.size() == 2 and loose3.all(func(p): return not p.flip_v) and is_equal_approx(loose3[0].global_position.y, up_start), "upright, the pieces are not turned and the body stays where it stood, as before")
	await seconds(5.0)
	scene.reset()
	await frames()

	# 54-62: upside down, the sails ride on his hand, and their stack grows upward on the screen
	scene.reset()
	await frames()
	scene.gate_used = true
	scene.avatar.min_x = scene.min_x()
	scene.avatar.position.x = scene.LINE_51_52 + 100.0
	scene._set_look("48")
	scene.upside = true
	scene._was_x = scene.avatar.position.x
	var sb = scene.breaths
	for i in 3:
		sb.give_sail(scene.pieces["breath_loc%d" % (i + 1)].texture)
	scene._process(0.016)
	scene.avatar._process(0.0)
	await frames(3)
	expect(sb.carried.size() == 3 and scene.avatar.upturn < 0.0, "three sails, and he is upside down")
	var turned: Array = sb.carried.map(func(o): return o.sprite.global_position)
	var tall := func(i: int) -> float: return float(sb.carried[i].sprite.texture.get_height())
	expect(turned[0].is_equal_approx((scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY_UPSIDE + Vector2(0.0, tall.call(0)))).origin)
		and turned[1].is_equal_approx((scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY_UPSIDE + Vector2(0.0, tall.call(1)) + sb.STACK_UPSIDE)).origin), "upside down, the sails are at their own place (bottom edge on his hand), not his upright one")
	expect(sb.carried.all(func(o): return o.sprite.global_transform.determinant() > 0.0 and o.sprite.global_scale.y > 0.0), "upside down, the sails are drawn upright, not turned over with him")
	var bottom0: float = turned[0].y + tall.call(0)
	expect(absf(bottom0 - (scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY_UPSIDE)).origin.y) < 0.01, "the first sail's bottom edge rests at CARRY_UPSIDE")
	expect(turned[1].y + tall.call(1) < turned[0].y + tall.call(0) and turned[2].y + tall.call(2) < turned[1].y + tall.call(1), "upside down, each further sail rests higher on the screen, as upright")
	var sail_rect := Rect2(turned[0], sb.carried[0].sprite.texture.get_size())
	expect(scene._avatar_rect().grow(120.0).encloses(sail_rect), "they are held by him, not floating off")
	scene.mode = scene.Mode.SCENE      # (so the walk does not turn him over again)
	scene.avatar.upturn = 1.0
	scene.avatar._process(0.0)
	await frames(2)
	expect(sb.carried[0].sprite.global_position.is_equal_approx((scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY)).origin)
		and sb.carried[1].sprite.global_position.is_equal_approx((scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY + sb.STACK)).origin)
		and sb.carried.all(func(o): return o.sprite.global_transform.determinant() > 0.0), "upright again, the sails are where they were")
	scene.avatar.upturn = 0.0
	scene.avatar._process(0.0)
	await frames(2)
	expect(sb.carried[0].sprite.global_position.is_equal_approx((scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY.lerp(sb.CARRY_UPSIDE + Vector2(0.0, tall.call(0)), 0.5))).origin)
		and sb.carried.all(func(o): return o.sprite.global_transform.determinant() > 0.0), "turning over, they move between the two places without a jump, upright all the way")
	for v in [0.9, 0.3, -0.3, -0.9, 0.0001, -0.0001]:
		scene.avatar.upturn = v
		await frames(1)
		expect(sb.carried.all(func(o): return o.sprite.global_transform.determinant() > 0.0), "turning (upturn %s), every sail is still upright" % v)
	# a sail found while he is upside down flies to the upside-down place
	scene.avatar.upturn = -1.0
	scene.avatar._process(0.0)
	var flown: Vector2 = (scene.avatar.carrying_transform() * Transform2D(0.0, sb.CARRY_UPSIDE + Vector2(0.0, scene.pieces.breath_loc4.texture.get_height()) + sb.STACK_UPSIDE * 3.0)).origin
	sb.give_sail(scene.pieces.breath_loc4.texture, scene.pieces.breath_loc4.global_position)
	await seconds(sb.FLIGHT + 0.2)
	expect(sb.carried.size() == 4 and sb.carried[3].sprite.global_position.is_equal_approx(flown) and sb.carried[3].sprite.global_transform.determinant() > 0.0, "a sail that flies to him upside down lands in the upside-down place, upright")
	# dragged while he is upside down and dropped onto an empty raised hand, it fills it as drawn
	var drag_hand: Sprite2D = scene.pieces.spell55_sail
	var dragged: MoveableObject = sb.carried[3]
	var held_at: Vector2 = dragged.sprite.global_position + dragged.sprite.texture.get_size() / 2.0
	sb.start_drag(dragged, held_at)
	expect(dragged.sprite.global_transform.determinant() > 0.0 and dragged.sprite.global_position.is_equal_approx(held_at - dragged.sprite.texture.get_size() / 2.0), "dragged upside down, the sail stays where he holds it, upright")
	sb.drag(drag_hand.global_position + drag_hand.texture.get_size() / 2.0)
	sb.drop()
	await seconds(0.5)
	expect(sb.filled.has("spell55_sail") and drag_hand.visible and sb.carried.size() == 3, "dropped onto an empty hand while he is upside down, it fills it")
	scene.reset()
	await frames()

	# a head cut from its figure is the figure: hit, glowed and read with it (the mummy; the seated men of 52, 53)
	scene.free()
	await frames()
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	var lv = load("res://scenes/survival.tscn").instantiate()
	viewport.add_child(lv)
	await frames(8)
	lv.hud.dismiss_intro()
	lv.avatar.set_process(false)
	lv.gate_used = true
	lv.avatar.min_x = lv.min_x()
	var cases := [["spell45_mummy", [lv.pieces.spell45_mummy_head, lv.pieces.spell45_mummy_body]]]
	for sp in [52, 53]:
		lv._solved[sp] = true
		lv.tables.reset()
	for sp in [52, 53]:
		cases.append(["spell%d_seated_man" % sp, [lv.pieces["spell%d_head" % sp], lv.pieces["spell%d_arm" % sp], lv.pieces["spell%d_forearm" % sp], lv.figures["spell%d_seated_man" % sp]]])
	for case in cases:
		var id: String = case[0]
		var figure: Sprite2D = lv.figures[id]
		var at: Vector2 = figure.global_position + figure.texture.get_size() / 2.0
		lv.avatar.position.x = at.x
		lv._was_x = at.x
		lv._update_camera(1.0)
		await frames(2)
		for piece in case[1]:
			var point := ink_point(piece)
			var screen: Vector2 = lv.get_canvas_transform() * point
			viewport.push_input(motion(screen))
			var glows: Array = lv._special_glows.map(func(g): return g.get_parent())
			var glowed_whole: bool = lv._hover == id and lv._glows.size() == 1 and is_instance_valid(lv._glows[0]) and lv._glows[0].get_parent() == figure \
				and case[1].all(func(q): return q == figure or q in glows)
			expect(glowed_whole, "%s: hovering %s lights the whole figure" % [id, piece.name])
			viewport.push_input(motion(screen))
			lv.avatar.stop()
			viewport.push_input(click(screen))
			arrive(lv)
			var has_card: bool = lv._descriptions.card_of(id) != ""    # journals.json says whether the figure gets a card
			expect(lv.journal.has(lv._descriptions.card_of(id)) == has_card and lv.hud._text == lv._descriptions.text(id), "%s: clicking %s reads the figure and records it if it has a card" % [id, piece.name])
			lv.journal.erase(lv._descriptions.card_of(id))
			lv.hud.say("Scribe", "(blank)")
			lv.avatar.position.x = at.x
			lv._was_x = at.x
		viewport.push_input(motion(lv.get_canvas_transform() * (at + Vector2(0.0, -400.0))))
		expect(lv._hover == "" and lv._special_glows.is_empty() and lv._glows.is_empty(), "%s: moving off the figure puts every glow out" % [id])
	# a carried sail is a thing in his hands: it glows under the pointer and reads as the breath of life
	lv.breaths.give_sail(lv.pieces.breath_loc1.texture)
	await seconds(lv.breaths.FLIGHT * 2.0)
	var sail: MoveableObject = lv.breaths.carried[0] if lv.breaths.carried.size() == 1 else null
	expect(sail != null, "a sail taken from its sign is carried")
	if sail != null:
		lv.avatar.stop()
		lv._update_camera(1.0)
		await frames(2)
		var sail_at: Vector2 = lv.get_canvas_transform() * ink_point(sail.sprite)
		viewport.push_input(motion(sail_at))
		expect(lv._hover == "#sail" and lv._special_glows.any(func(g): return g.get_parent() == sail.sprite), "a carried sail glows under the pointer")
		viewport.push_input(click(sail_at))
		expect(lv.hud._text == lv._descriptions.text("breath_sign"), "clicking a carried sail describes it")
		var sail_up := click(sail_at)
		sail_up.pressed = false
		viewport.push_input(sail_up)
		viewport.push_input(motion(Vector2(40.0, 400.0)))
		expect(lv._hover != "#sail" and lv._special_glows.is_empty(), "moving off a carried sail puts its glow out (hover now: %s)" % lv._hover)
	# a bearer awaits his sail until it is in his hand, and raises it once it is
	lv.breaths.filled.clear()
	for id in lv.BREATH_HANDS:
		var awaiting: String = lv._descriptions.text(id, "default")
		var raising: String = lv._descriptions.text(id, "filled")
		lv.record(id)
		expect(awaiting != raising and lv.hud._text == awaiting, "%s: without his sail he awaits it" % id)
		lv.breaths.filled[lv.BREATH_HANDS[id]] = true
		lv.record(id)
		expect(lv.hud._text == raising, "%s: with his sail in his hand he holds it up" % id)
	viewport.queue_free()
	await frames()

	Engine.time_scale = 1.0
	print("SURVIVAL RITES REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)


func _click(at: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.global_position = at
	e.position = at
	return e


func key_press(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event


## How far a crumbling drawing has crumbled (dissolve.gdshader's amount); 0 before it begins.
func amount_of(sprite: Sprite2D) -> float:
	var mat := sprite.material as ShaderMaterial
	var v = mat.get_shader_parameter("amount") if mat else null
	return float(v) if v != null else 0.0


func arrive(scene) -> void:
	scene.avatar._process(100.0)
	scene.avatar._process(0.1)


func target_ink(scene, sprite: Sprite2D, id: String) -> Vector2:
	var rect := sprite.get_rect()
	for y in range(0, int(rect.size.y), 2):
		for x in range(0, int(rect.size.x), 2):
			var point := sprite.to_global(rect.position + Vector2(x, y))
			if scene._pick(point) == id:
				return point
	return Vector2.INF

## An ink pixel of a drawing nearest its ink's centre, in world coordinates.
func ink_point(sprite: Sprite2D) -> Vector2:
	var image := sprite.texture.get_image()
	var sum := Vector2.ZERO
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.8:
				sum += Vector2(x, y)
				count += 1
	var centre := sum / maxf(count, 1)
	var best := Vector2.ZERO
	var nearest := 1e9
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.8 and Vector2(x, y).distance_to(centre) < nearest:
				nearest = Vector2(x, y).distance_to(centre)
				best = Vector2(x, y)
	return sprite.to_global(sprite.get_rect().position + best)


func motion(at: Vector2) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	return e


func click(at: Vector2) -> InputEventMouseButton:
	return _click(at)


## Each figure beyond the double lines stands as far from the line nearest it, on the screen, as it did at walking size: the
## closer view brings it nearer by `zoom` and the push moves it out with the line.
func neighbours_keep_distance(w, zoom: float, walking: float) -> bool:
	if w._neigh.is_empty():
		return false
	var spread: Array = w._spread()
	for n in w._neigh:
		var moved: float = n.node.position.x - n.home
		var line_out: float = n.side * spread[0 if n.side < 0.0 else 1]
		if not is_equal_approx((n.gap + moved - line_out) * zoom, n.gap * walking):
			return false
	return true
