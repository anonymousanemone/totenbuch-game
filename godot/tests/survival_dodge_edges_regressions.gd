## Survival spell 50's Shift dodge, edge cases after the overlap fix (blocks50.gd `_fly`, `_touches_him`): every crouch frame,
## the side knife from both sides at one position per pixel, press/release schedules played through the game's own process,
## a step already gliding when [shift] goes down, and [esc] while crouched in flight. The truth is computed here, not by the
## game: `ink` is the knife's ink against his plain ink, `silhouette` is the knife's ink against the mask the game draws
## (his ink and the inside of his outline). The game is expected to cut at the silhouette's contact and never without one.
extends SceneTree

const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
var failures: Array[String] = []
var _cache := {}
var _points := PackedVector2Array()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)


func _initialize() -> void:
	_run.call_deferred()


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


func _run() -> void:
	Engine.time_scale = 4.0
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600)]:
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		root.content_scale_size = Vector2i.ZERO
		root.size = dimensions
		await _check(dimensions)
	print("SURVIVAL DODGE EDGES REGRESSIONS " + ("OK" if failures.is_empty() else "FAILED"))
	quit(0 if failures.is_empty() else 1)


func _check(dimensions: Vector2i) -> void:
	var tag := "%dx%d " % [dimensions.x, dimensions.y]
	var scene = load("res://scenes/survival.tscn").instantiate()
	root.add_child(scene)
	await frames(8)
	scene.hud.dismiss_intro()
	# the avatar keeps its process, as in play: its sprite is set each frame, then lifted by FEET_LIFT. With the process
	# off the lift accumulates frame by frame and the drawing drifts away from the game's model (the harness, not the game)
	scene.reset()
	await frames()
	scene.gate_used = true
	await frames()
	var blocks = scene.blocks
	blocks.side_chance = 0.0
	_cache = {}
	# the knife's ink, as its picture lies from its middle (the same for both sides; mirrored when it flies from the right)
	var knife_image: Image = blocks._side.texture.get_image()
	_points = _ink_points(knife_image)

	scene.reset()
	await frames()
	blocks.picks_to_come = [2, 2, 2]
	scene.debug_setup50()
	await seconds(1.5)
	sweep(scene, blocks, tag)
	await schedules(scene, blocks, tag)
	await glide(scene, blocks, tag)
	await escape_crouched(scene, blocks, tag)

	scene.reset()
	await frames()
	scene.free()
	await frames(2)


## Each pixel of the side knife's ink, from the middle of its picture (the picture as drawn, before it is turned or flipped).
func _ink_points(image: Image) -> PackedVector2Array:
	var middle := Vector2(image.get_size()) / 2.0
	var points := PackedVector2Array()
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.25:
				points.append(Vector2(x + 0.5, y + 0.5) - middle)
	return points


## His plain picture at crouch frame `f` (0 = standing), on the canvas of his standing picture.
func plain_frame(scene, f: int) -> Image:
	var key := "plain%d" % f
	if _cache.has(key):
		return _cache[key]
	var image: Image
	if f == 0:
		image = scene.LOOKS["50"].get_image()
	else:
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(scene.blocks.SHEET + ".json"))
		var sheet: Image = (load(scene.blocks.SHEET + ".png") as Texture2D).get_image()
		var base: Image = scene.LOOKS["50"].get_image()
		var whole: Dictionary = scene.level.avatars["avatar_50"]
		image = Image.create_empty(base.get_width(), base.get_height(), false, Image.FORMAT_RGBA8)
		image.blit_rect(sheet, Rect2i(f * int(info.w), 0, int(info.w), int(info.h)), Vector2i(int(info.x - whole.x), int(info.y - whole.y)))
	_cache[key] = image
	return image


## His drawn figure at crouch frame `f` as the game masks it: R = ink, G = inside his outline, padded by PAD.
func silhouette_frame(scene, f: int) -> Image:
	var key := "sil%d" % f
	if _cache.has(key):
		return _cache[key]
	var image: Image
	if f == 0:
		image = scene._masked_look("50").get_image()
	else:
		image = FIGURE_MASK.create_texture(ImageTexture.create_from_image(plain_frame(scene, f)), scene.PAD).get_image()
	_cache[key] = image
	return image


## Whether any ink of the side knife, as it lies now, is over the figure's `image` (`silhouette` true: its ink or inside;
## false: its plain ink only). `origin` is the image's top-left in the world, flipped when the avatar faces left.
func touch(knife: Sprite2D, image: Image, origin: Vector2, flipped: bool, silhouette: bool) -> bool:
	var turn := Transform2D(knife.rotation, Vector2.ZERO)
	var w := image.get_width()
	for p in _points:
		var q := Vector2(-p.x if knife.flip_h else p.x, p.y)
		var at: Vector2 = knife.position + turn * q
		var col := floori(at.x - origin.x)
		var row := floori(at.y - origin.y)
		if flipped:
			col = w - 1 - col
		if col < 0 or col >= w or row < 0 or row >= image.get_height():
			continue
		var px := image.get_pixel(col, row)
		if silhouette and (px.r > 0.25 or px.g > 0.5):
			return true
		if not silhouette and px.a > 0.25:
			return true
	return false


## The drawn figure's top-left in the world, from the sprite (not from blocks50.gd), and whether it is flipped.
func figure_origin(scene) -> Dictionary:
	var avatar = scene.avatar
	var sprite: Sprite2D = avatar.sprite
	var size := sprite.texture.get_size()
	var left: float = avatar.position.x + sprite.position.x + sprite.offset.x - size.x / 2.0
	var top: float = avatar.position.y + sprite.position.y + sprite.offset.y - size.y / 2.0
	return {"silhouette": Vector2(left, top), "ink": Vector2(left + scene.PAD, top + scene.PAD), "flipped": sprite.flip_h}


## Pixel sweep: the knife's middle at each x (1 px apart) with him at each crouch frame, from each side. One _fly call per x.
func sweep(scene, blocks, tag: String) -> void:
	var knife: Sprite2D = blocks._side
	var avatar = scene.avatar
	var at_origin := figure_origin(scene)
	var model_top: float = blocks._picture_top() - scene.PAD
	expect(absf(at_origin.silhouette.y - model_top) < 0.01, tag + "50 dodge edges: the drawn figure's top is where the hit model puts it (drawn %.2f, model %.2f)" % [at_origin.silhouette.y, model_top])
	var reach := 0.0
	for p in _points:
		reach = maxf(reach, absf(p.x))
	var me: float = avatar.position.x + avatar.sprite.position.x
	var lo := me - reach - 200.0
	var hi := me + reach + 200.0
	var bad_game_only := 0
	var bad_missed := 0
	var bad_ink_missed := 0
	var inside_only := 0
	var frame10_touch := 0
	for side in [-1, 1]:
		for f in 11:
			blocks.g.side = side
			blocks._launch_side()
			blocks._pose(f)
			var plain := plain_frame(scene, f)
			var sil := silhouette_frame(scene, f)
			var xs_game: Array = []
			var xs_ink: Array = []
			var xs_sil: Array = []
			var x := lo
			while x <= hi:
				blocks.g.hit = false
				blocks.g.flesh = 99
				knife.position.x = x
				blocks.g.from = x
				blocks.g.total = 0.0
				blocks.g.timer = 0.0
				blocks._fly()
				var game_hit: bool = blocks.g.hit
				var ink := touch(knife, plain, at_origin.ink, at_origin.flipped, false)
				var sil_t := touch(knife, sil, at_origin.silhouette, at_origin.flipped, true)
				if game_hit:
					xs_game.append(x)
				if ink:
					xs_ink.append(x)
				if sil_t:
					xs_sil.append(x)
				if game_hit and not sil_t:
					bad_game_only += 1
				if sil_t and not game_hit:
					bad_missed += 1
				if ink and not game_hit:
					bad_ink_missed += 1
				if game_hit and not ink:
					inside_only += 1
				if f == 10 and (game_hit or sil_t or ink):
					frame10_touch += 1
				x += 1.0
			blocks.g.phase = "rest"
			knife.visible = false
			var game_x := _earliest(xs_game, side)
			var ink_x := _earliest(xs_ink, side)
			var sil_x := _earliest(xs_sil, side)
			print("%s  sweep side %d frame %2d: first contact game %.1f  ink %.1f  silhouette %.1f px (game is %.1f px, %.1f ms, before the ink)" % [
				tag, side, f, game_x, ink_x, sil_x, _ahead(game_x, ink_x, side), _ahead(game_x, ink_x, side) / blocks.SIDE_SPEED * 1000.0])
	blocks._stand_and_clear_side()
	blocks.g.hit = false
	expect(bad_game_only == 0, tag + "50 dodge edges: the sweep never cuts him where the knife's ink and his silhouette do not meet (%d positions)" % bad_game_only)
	expect(bad_missed == 0, tag + "50 dodge edges: the sweep never misses the knife's ink over his silhouette (%d positions)" % bad_missed)
	expect(bad_ink_missed == 0, tag + "50 dodge edges: the sweep never misses the knife's ink over his plain ink (%d positions)" % bad_ink_missed)
	expect(frame10_touch == 0, tag + "50 dodge edges: fully crouched, the knife never touches him from either side (%d positions)" % frame10_touch)
	expect(inside_only == 0, tag + "50 dodge edges: a cut comes only where the knife's ink is on his plain ink (%d positions over his inside only)" % inside_only)


func _earliest(xs: Array, side: int) -> float:
	if xs.is_empty():
		return INF
	var best: float = xs[0]
	for x in xs:
		if (side < 0 and x < best) or (side > 0 and x > best):
			best = x
	return best


## How many px the game's cut comes before the ink's contact, along the knife's flight (negative: after).
func _ahead(game_x: float, ink_x: float, side: int) -> float:
	if is_inf(game_x) or is_inf(ink_x):
		return 0.0
	return (ink_x - game_x) if side < 0 else (game_x - ink_x)


## Press/release schedules played through the game's own process: [shift] held from `press` to `release` s after the
## knife launches. Each 4 ms step checks the knife's ink against the pose he holds at that step.
func schedules(scene, blocks, tag: String) -> void:
	var presses := [-1.0, 0.0, 0.5, 0.6, 0.65, 0.7, 0.72, 0.74, 0.76]
	var releases := [99.0, 0.78, 0.8, 0.85, 0.9]
	var runs := 0
	var missed_at_step := 0
	var late_cuts := 0
	var early_cuts := 0
	var inside_before := 0
	var frame10_cuts := 0
	var between_steps := 0
	for side in [-1, 1]:
		for press in presses:
			for release in releases:
				if press < 0.0 and release < 99.0:
					continue
				if press >= 0.0 and release <= press:
					continue
				var result: Dictionary = await one_run(scene, blocks, side, press, release)
				runs += 1
				if result.sil_any and not result.hit:
					missed_at_step += 1
				if result.hit and not result.sil_any:
					between_steps += 1
				if result.hit and result.sil_first >= 0.0 and result.hit_at > result.sil_first + 0.005:
					late_cuts += 1
				if result.hit and result.sil_first >= 0.0 and result.hit_at < result.sil_first - 0.005:
					early_cuts += 1
				if result.hit and result.ink_first >= 0.0 and result.hit_at < result.ink_first - 0.005:
					inside_before += 1
				if result.hit and press == 0.0 and release == 99.0:
					frame10_cuts += 1
				if result.hit or result.sil_any:
					print("%s  schedule side %d press %s release %s: cut %s at %.3f s (frame %d); silhouette first %.3f s, ink first %.3f s" % [
						tag, side, str(press), str(release), str(result.hit), result.hit_at, result.hit_frame, result.sil_first, result.ink_first])
	print("%s  schedules run: %d" % [tag, runs])
	expect(missed_at_step == 0, tag + "50 dodge edges: every schedule cuts him where the knife's silhouette is over him at a step (%d missed)" % missed_at_step)
	expect(late_cuts == 0, tag + "50 dodge edges: no cut comes later than the step where the silhouette first touches him (%d late)" % late_cuts)
	expect(early_cuts == 0, tag + "50 dodge edges: no cut comes earlier than the silhouette's first contact, beyond one step (%d early)" % early_cuts)
	expect(frame10_cuts == 0, tag + "50 dodge edges: [shift] held from the launch, he is never cut by the side knife (%d cut)" % frame10_cuts)
	print("%s  cuts before the plain ink first touches him (on his inside only): %d; cuts with no touch at a step: %d" % [tag, inside_before, between_steps])


## One schedule: the game's round with one side knife, `press` and `release` s after the launch.
func one_run(scene, blocks, side: int, press: float, release: float) -> Dictionary:
	scene.reset()
	await frames()
	blocks.picks_to_come = [2, 2, 2]
	blocks.sides_to_come = [side]
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.practice = false
	blocks.g.flesh = 99
	blocks.g.force_crouch = false
	while blocks.g.phase != "side" and blocks.g.playing:
		blocks.process(0.004)
	var knife: Sprite2D = blocks._side
	var elapsed := 0.0
	var sil_first := -1.0
	var ink_first := -1.0
	var hit_at := -1.0
	var hit_frame := -1
	var sil_any := false
	while blocks.g.phase == "side" and blocks.g.playing:
		blocks.g.force_crouch = elapsed >= press and elapsed < release
		blocks.process(0.004)
		elapsed += 0.004
		if not knife.visible:
			break
		if blocks.g.hit and hit_at < 0.0:
			hit_at = elapsed
			hit_frame = blocks._crouch_frame
		var at := figure_origin(scene)
		if touch(knife, silhouette_frame(scene, blocks._crouch_frame), at.silhouette, at.flipped, true):
			sil_any = true
			if sil_first < 0.0:
				sil_first = elapsed
		if touch(knife, plain_frame(scene, blocks._crouch_frame), at.ink, at.flipped, false) and ink_first < 0.0:
			ink_first = elapsed
	blocks.g.force_crouch = false
	return {"hit": blocks.g.hit, "hit_at": hit_at, "hit_frame": hit_frame, "sil_any": sil_any, "sil_first": sil_first, "ink_first": ink_first}


## A step already gliding when [shift] goes down finishes its block crouched; a new step is refused while he is crouched.
func glide(scene, blocks, tag: String) -> void:
	scene.reset()
	await frames()
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.force_crouch = false
	blocks.step(1)
	await seconds(0.04)
	blocks.g.force_crouch = true
	await seconds(0.5)
	var landed: float = blocks.centre(blocks.START + 1)
	expect(blocks.g.index == blocks.START + 1 and absf(scene.avatar.position.x - landed) < 0.5 and blocks._crouch_frame == blocks._crouch.size() - 1,
		tag + "50 dodge edges: a step gliding when [shift] goes down finishes its block, crouched (x %.1f, index %d, frame %d)" % [scene.avatar.position.x, blocks.g.index, blocks._crouch_frame])
	blocks.step(1)
	blocks.step(-1)
	expect(blocks.g.index == blocks.START + 1, tag + "50 dodge edges: while crouched a new step is refused both ways")
	blocks.g.force_crouch = false
	await seconds(0.4)
	blocks.step(1)
	await seconds(0.4)
	expect(blocks._crouch_frame == 0 and blocks.g.index == blocks.START + 2, tag + "50 dodge edges: once he stands again, the next step is taken")


## [esc] while he is partly crouched and the knife flies: the pose and the knife go back, and the next game starts standing.
func escape_crouched(scene, blocks, tag: String) -> void:
	scene.reset()
	await frames()
	scene._take_sceptres()
	blocks.picks_to_come = [2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.practice = false
	blocks.g.flesh = 99
	blocks.g.force_crouch = false
	while blocks.g.phase != "side":
		blocks.process(0.004)
	blocks.g.force_crouch = true
	for i in 8:
		blocks.process(0.004)
	var partly: int = blocks._crouch_frame
	var knife_flying: bool = blocks._side.visible
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await seconds(1.5)
	expect(partly > 0 and knife_flying and blocks._crouch_frame == 0 and blocks.g.is_empty() and not blocks._side.visible
		and scene.pieces.spell50_sign.modulate == Color.WHITE and scene.mode == scene.Mode.WALK and not scene._solved.has(50),
		tag + "50 dodge edges: esc partly crouched, mid-flight, puts the pose, knife and sign back (frame was %d)" % partly)
	scene.debug_setup50()
	await frames(2)
	expect(blocks.g.crouch == 0.0 and blocks._crouch_frame == 0 and not blocks.g.get("force_crouch", false),
		tag + "50 dodge edges: the next game after esc starts standing, not crouched")
