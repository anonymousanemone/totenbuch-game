## Survival spell 50's Shift dodge: the side knife's cut against the drawing (blocks50.gd `_fly`), and the endings the
## dodge suite does not reach. Process-driven: the game's own process steps at 4 ms; the knife is launched by the game.
## A cut must come when the drawn knife touches his drawn figure in the pose he holds. The first three scenarios and the
## grazing check fail on the build this was written against (found 2026-12-02, see the QA note to tech).
extends SceneTree
const TRACE := preload("res://scripts/playtest_trace.gd")
var failures: Array[String] = []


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
	print("SURVIVAL DODGE GAPS REGRESSIONS " + ("OK" if failures.is_empty() else "FAILED"))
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
	scene.gate_used = true
	await frames()
	var blocks = scene.blocks

	# a counted round with one knife from the left; [shift] goes down `delay` s after the knife launches (-1: never)
	var knife_run := func(delay: float) -> Dictionary:
		scene.reset()
		await frames()
		blocks.side_chance = 0.0
		blocks.picks_to_come = [2, 2, 2]
		blocks.sides_to_come = [-1]
		scene.debug_setup50()
		await seconds(1.5)
		blocks.g.practice = false
		blocks.g.force_crouch = false
		while blocks.g.phase != "side" and blocks.g.playing:
			blocks.process(0.004)
		var elapsed := 0.0
		var cut_at := -1.0
		var touch_at := -1.0
		var cut_frame := -1
		var h0: int = blocks.g.hits
		while blocks.g.phase == "side":
			if delay >= 0.0 and elapsed >= delay:
				blocks.g.force_crouch = true
			blocks.process(0.004)
			elapsed += 0.004
			if cut_at < 0.0 and blocks.g.hits > h0:
				cut_at = elapsed
				cut_frame = blocks._crouch_frame
			if touch_at < 0.0 and knife_on_him(scene, _figure_image(scene, blocks)):
				touch_at = elapsed
		blocks.g.force_crouch = false
		return {"cut_at": cut_at, "touch_at": touch_at, "cut_frame": cut_frame}

	# 1. standing, the knife is cut when its ink reaches his head, not while it is still clear of him
	var standing: Dictionary = await knife_run.call(-1.0)
	expect(standing.cut_at >= 0.0 and standing.touch_at >= 0.0 and standing.cut_at >= standing.touch_at - 0.005,
		tag + "50 dodge gaps: standing, the knife costs a sign only once its ink touches him (cut at %.3f s, ink touches at %.3f s)" % [standing.cut_at, standing.touch_at])

	# 2. [shift] pressed 50 ms before the knife reaches him (measured standing, at this window size): he is still partly up
	#    when it arrives (frame 1..9), and is cut exactly where the drawn knife touches him
	var late: Dictionary = await knife_run.call(standing.touch_at - 0.05)
	expect(late.cut_at >= 0.0 and late.touch_at >= 0.0 and late.cut_at >= late.touch_at - 0.005 and late.cut_at <= late.touch_at + 0.005
		and late.cut_frame > 0 and late.cut_frame < blocks._crouch.size() - 1,
		tag + "50 dodge gaps: crouching late, he is cut where the drawn knife touches him, partly up (cut at %.3f s, frame %d; ink touches at %.3f s)" % [late.cut_at, late.cut_frame, late.touch_at])

	# 3. [shift] pressed 0.2 s after the launch: fully crouched before the knife reaches him, it passes over, no cut
	var early: Dictionary = await knife_run.call(0.2)
	expect(early.cut_at < 0.0 and early.touch_at < 0.0, tag + "50 dodge gaps: crouched in time, the knife passes over and costs nothing")

	# 4. at 90% crouch the drawn knife grazes his head (a few pixels) and costs nothing: a touch of the drawing is a cut
	var grazes := 0
	var grazed_uncut := 0
	scene.reset()
	await frames()
	blocks.picks_to_come = [2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.practice = false
	blocks.g.force_crouch = false
	blocks.g.side = -1
	blocks._launch_side()
	blocks._pose(9)
	var from: float = blocks.g.from
	var total: float = blocks.g.total
	var x: float = scene.avatar.position.x + scene.avatar.sprite.position.x - 40.0
	while x <= scene.avatar.position.x + scene.avatar.sprite.position.x + 60.0:
		blocks.g.hit = false
		blocks.g.flesh = 99
		blocks.g.timer = total - (from - x) / (-1 * blocks.SIDE_SPEED)
		blocks._fly()
		if knife_on_him(scene, _figure_image(scene, blocks)):
			grazes += 1
			if not blocks.g.hit:
				grazed_uncut += 1
		x += 1.0
	expect(grazes > 0 and grazed_uncut == 0, tag + "50 dodge gaps: at 90%% crouch the knife that touches the drawing costs a sign (%d touching steps, %d without a cut)" % [grazes, grazed_uncut])

	# 5. the last flesh sign taken by a side knife with no was-sceptre: he dies and the level starts again
	scene.reset()
	await frames()
	scene._carried.clear()
	blocks.picks_to_come = [2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.practice = false
	blocks.g.flesh = 1
	while blocks.g.get("phase", "") != "side" and blocks.g.get("playing", false):
		blocks.process(0.004)
	while blocks.g.get("playing", false) and blocks.g.phase == "side":
		blocks.process(0.004)
	await seconds(5.0)
	expect(scene.mode == scene.Mode.WALK and blocks.g.is_empty() and scene.avatar.visible and not scene._solved.has(50),
		tag + "50 dodge gaps: a side knife's last sign with no sceptre left: he dies, and the level begins again walking")

	# 6. Esc while the knife is in flight: the knife, the sign and his pose are put away; the game is not kept
	scene.reset()
	await frames()
	scene._take_sceptres()
	blocks.picks_to_come = [2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.practice = false
	while blocks.g.get("phase", "") != "side":
		blocks.process(0.004)
	for i in 50:
		blocks.process(0.004)
	scene._unhandled_input(key_press(KEY_ESCAPE))
	await seconds(1.5)
	expect(scene.mode == scene.Mode.WALK and blocks.g.is_empty() and not blocks._side.visible and blocks._crouch_frame == 0
		and not scene._solved.has(50),
		tag + "50 dodge gaps: esc while the knife flies puts the knife and his pose back")

	# 7. the debug Complete while the knife flies: the game is won, and nothing of the flight is left on the screen
	scene.reset()
	await frames()
	blocks.picks_to_come = [2, 2]
	blocks.sides_to_come = [-1]
	scene.debug_setup50()
	await seconds(1.5)
	blocks.g.practice = false
	while blocks.g.get("phase", "") != "side":
		blocks.process(0.004)
	blocks.debug_complete()
	await seconds(1.5)
	expect(scene._solved.has(50) and scene.mode == scene.Mode.WALK and blocks.g.is_empty() and not blocks._side.visible
		and scene.pieces.spell50_sign.modulate == Color.WHITE, tag + "50 dodge gaps: debug Complete during a knife's flight wins the game and clears the flight")

	# 8. the trace records the dodge: the crouch and the side knife's flight, a dodge when crouched, a cut when standing
	# (the trace stays open for the run, so it is written once, at the first window size)
	if dimensions.x == 1280:
		var id := "qa_dodge_%d" % Time.get_ticks_usec()
		var path := "user://playtrace/%s.jsonl" % id
		var started := TRACE.start(path, id)
		expect(started, tag + "50 dodge gaps: trace recording starts")
		if started:
			TRACE.open_visit("fixture", false)
			await knife_run.call(0.2)
			await knife_run.call(-1.0)
			var controls: Array = []
			for row in rows(path, "puzzle_action"):
				if row.control in ["crouch", "side_knife_from_left", "side_knife_dodged", "knife_hit"]:
					controls.append(row.control)
			expect(controls == ["side_knife_from_left", "crouch", "side_knife_dodged", "side_knife_from_left", "knife_hit"],
				tag + "50 dodge gaps: the trace records the crouch, the knife's flight, the dodge and the cut in order (got %s)" % str(controls))

	scene.reset()
	await frames()
	scene.free()
	await frames(2)


## The rows of the trace file `path` (one JSON object a line), or only those of event `name`.
func rows(path: String, name: String) -> Array:
	var result := []
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var row = JSON.parse_string(line)
		if row is Dictionary and row.event == name:
			result.append(row)
	return result


## His picture as the game draws him now: the standing one, or the crouch frame he is in.
func _figure_image(scene, blocks) -> Image:
	if blocks._crouch_frame == 0:
		return scene.LOOKS["50"].get_image()
	return crouch_image(scene, blocks._crouch_frame)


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
