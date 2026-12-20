## Spell 50's execution blocks. The vignette opens out across the screen as the Dangers fights' do (survival.gd
## `open_arena`), framed closer (ScrollCamera.OPEN_ZOOM) with the ground lower, and the drawn block stands five times in a row, at its drawn size and height;
## he stands before the middle one. The block is the mound as drawn without its knife; the knife is its own piece
## (`spell50_knife`), which rests on the mound while walking and is put away with it in the game. Each wave, a
## light red shadow gathers at the base of every block but one, and `SHADOW` s later the knives drop on the doomed
## ones, from above the screen, past his feet, fading out below the ground. [←] [→] step him one block. A knife on his block costs a flesh sign (flesh_signs.gd, as Dangers draws his health); with the last one
## the game is lost, a was-sceptre with it, the knife cuts his head off and the game is over: he is whole again and
## stands at his block. With none left he dies. A practice wave precedes the ten waves that count: a knife on his block reddens him but costs no flesh sign. [esc] leaves.
## Holding [shift] crouches him (the approved sheet `animation/spell50_dodge_sheet`, frame by frame as he goes down and
## up); he cannot step while crouched. After the falling knives have passed, half the counted rounds send a knife
## in from the side: the sign cut from the caption (`spell50_sign`) flashes red for `SIDE_WARN` s, then the knife
## (the same knife, turned so its tip leads) crosses the whole screen at the height of his head, from the left
## or the right. It costs a flesh sign unless he is crouched low enough for it to pass over his head. The next round
## waits until the knife has left the screen.
## Timings and sizes are in the constants below.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const FLESH_SIGNS := preload("res://scripts/survival/flesh_signs.gd")
const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const SHEET := "res://assets/survival/animation/spell50_dodge_sheet"   ## .png: the crouch, left to right; .json: its frames and where it sits
const PUZZLE := "survival.50"
const FIGURE := "spell50_mound"
const LOOK := "50"                ## he is drawn as the 50 man for the whole game
const FLESH := 3                  ## flesh signs (lives) per game
const ROUNDS := 10
const BLOCKS := 5
const START := 2                  ## the block he stands before to begin (the middle one)
const BLOCK_GAP := 14.0           ## strip px between blocks
const OUTER := Vector2(5699.0, 6233.0)   ## the vignette: the outer edges of its two double lines (strip x)
const MOUND_BLOCK := 3            ## the drawn mound is the block right of the middle one: it stands where it is drawn and the others fade in around it
const START_HOLD := 0.35          ## s he stands at his place, facing as placed, before the vignette opens
const BLOCKS_FADE := 0.4          ## s the other blocks take to fade in, once the vignette has opened (survival.gd DANGERS.CROC_OPEN)
const LEFT_DRAWING_OFFSET := -18.0    ## px his picture sits left of his block's middle facing left, and right of it facing right, so his head is over the block's top
const RIGHT_DRAWING_OFFSET := 14.0
const KNIFE_PIECE := "spell50_knife"   ## the knife, cut out on its own in the .mdp
const SIGN := "spell50_sign"      ## the sign cut from the caption (the author's), which flashes red before a side knife
const SIDE_CHANCE := 0.5          ## the chance a counted round sends a knife in from the side (the author's, to be tuned later)
const SIDE_WARN := 0.5            ## s after the falling knives land that the side knife flies; the sign has flashed red since SIGN_LEAD s before they began to fall
const SIDE_SPEED := 1500.0        ## px/s the side knife flies across the screen
const SIDE_TILT := 23.0           ## degrees the knife is turned from its drawing so that its tip leads (the drawing's tip rises 22.9 degrees)
const SIDE_CLEAR := 4.0           ## px the side knife passes over his head when he is fully crouched (it touches him standing)
const CROUCH_TIME := 0.2          ## s he takes to crouch, and to stand again
const SIGN_LEAD := 0.5            ## s before the falling knives are loosed that the sign starts to flash, when a side knife follows them
const SIGN_FLASH := 8.0           ## rad/s the sign's red pulses at (the 47 seat's pulse is 5)
const HIT_STEP := 6.0             ## px between the knife's positions tested for touching him (finer than its lines are thick)
const SHADOW := 1.5              ## s the shadow takes to fall on each doomed block before the knives drop
const PRACTICE_SHADOW := 3.0
const KNIFE_FALL := 0.45          ## s a knife takes from above the screen to KNIFE_PAST below his feet (falling faster)
const KNIFE_PAST := 110.0         ## px past his feet a knife falls, fading out as it goes below them
const ROUND_REST := 1.0           ## s between a round's knives and the next shadow
const HURT_IN := 0.05            ## s he takes to turn red when a knife touches him
const STEP_TIME := 0.15           ## s he takes to step one block
const ROLL := 36.0                ## px the cut head rolls along the ground
const CUT_TIME := 2.3             ## s from the cut to the game's end (or its start again)
const SHADE_BASE := 14.0         ## px of a doomed block's foot (its plinth) that turns red ink as the warning begins
const SHADE_RISE := 0.45         ## the share of the block's height its red gradient has climbed to when the knives fall
const SHADE_ALPHA := 0.7         ## how opaque the gradient is at its foot when the knives fall
const SHADE_BASE_IN := 0.15      ## the share of the warning the plinth takes to turn red
## The warning on a doomed block: its foot is red ink, and above it a red gradient that grows more opaque and climbs higher
## over the warning time, held to the block's own outline (the drawing's inside, found at setup, is the mask).
const SHADOW_SHADER := """shader_type canvas_item;
uniform vec4 tint : source_color;
uniform float progress = 0.0;      // 0 not yet, 1 the knives fall
uniform float base = 14.0;         // px of the foot that is solid
uniform float rise = 0.45;         // share of the height the gradient climbs to at 1
uniform float strength = 0.7;      // its opacity at its foot at 1
uniform float base_in = 0.15;      // share of the warning the foot takes to appear
void fragment() {
	float height = 1.0 / TEXTURE_PIXEL_SIZE.y;
	float up = (1.0 - UV.y) * height;                       // px above the foot
	float foot = smoothstep(0.0, base_in, progress) * step(up, base);
	float climb = max(rise * height * progress, 0.001);
	float grad = strength * progress * (1.0 - smoothstep(0.0, climb, up - base)) * step(base, up);
	COLOR = vec4(tint.rgb, COLOR.a * max(foot, grad));
}
"""

var game
var g := {}                       ## the game being played (empty when none)
var picks_to_come: Array = []     ## the next safe blocks (0..4) to use before random ones (tests)
var sides_to_come: Array = []     ## the next side knives (-1 from the left, 1 from the right, 0 none) before random ones (tests)
var side_chance := SIDE_CHANCE    ## (tests set it to 0 for the rounds that count falling knives only)
var _side: Sprite2D               ## the knife flying in from the side
var _side_ink := Rect2()          ## the knife's ink as turned about its middle, facing right: where it lies from there (px)
var _crouch: Array[Texture2D] = []    ## him at each frame of the crouch, in his masked look (the first is standing)
var _crouch_tops: Array[int] = []     ## the top row of his ink at each frame (his picture's rows)
var _crouch_shapes: Array[Image] = []   ## each frame's masked picture (figure_mask.gd: red is his ink, green the inside of his outline; a knife over either touches him)
var _side_points := PackedVector2Array()   ## each pixel of the knife's ink, from the middle of its picture (px)
var _crouch_frame := 0
var _body_half := 0.0             ## half the width his ink spans, from the middle of his picture (px)
var _token := 0                  ## bumped when a game ends: a timer of an older game does nothing
var _blocks: Array[Sprite2D] = []
var _shadows: Array[Sprite2D] = []   ## the warning on each block, behind it: its inside filled in with the red (shader `progress`: how far it has gathered)
var _knives: Array[Sprite2D] = []
var _flesh: Array[Sprite2D] = []
var _cut_parts: Array[Sprite2D] = []  ## the knife and his cut head and body, while the cut plays
var _pitch := 0.0
var _mound_x := 0.0               ## the drawn mound's middle (strip x)
var _blocks_fade: Tween
var _hold_token := 0
var _hidden: Array[CanvasItem] = []   ## the vignette's own figures put away for the game (the mound, the walking man)
var _move: Tween
var _shade: Tween
var _falls: Array[Tween] = []     ## the knives falling now


func _init(level) -> void:
	game = level


func setup() -> void:
	var mound: Sprite2D = game.figures[FIGURE]
	var size := mound.texture.get_size()
	var inside := _inside_of(mound.texture)
	var shader := Shader.new()
	shader.code = SHADOW_SHADER
	_pitch = size.x + BLOCK_GAP
	_mound_x = mound.position.x + size.x / 2.0
	for i in BLOCKS:
		var shadow := Sprite2D.new()          # under the block's drawing
		shadow.texture = inside
		shadow.centered = false
		var shade := ShaderMaterial.new()
		shade.shader = shader
		shade.set_shader_parameter("tint", UI.RED)      # drawn as it is, not tinting ink
		shade.set_shader_parameter("base", SHADE_BASE)
		shade.set_shader_parameter("rise", SHADE_RISE)
		shade.set_shader_parameter("strength", SHADE_ALPHA)
		shade.set_shader_parameter("base_in", SHADE_BASE_IN)
		shadow.material = shade
		shadow.position = Vector2(centre(i) - size.x / 2.0, mound.position.y)
		shadow.visible = false
		mound.get_parent().add_child(shadow)
		_shadows.append(shadow)
		var block := Sprite2D.new()           # as drawn, behind him (with the mound, under the figures)
		block.texture = mound.texture
		block.centered = false
		block.position = Vector2(centre(i) - size.x / 2.0, mound.position.y)
		block.visible = false
		mound.get_parent().add_child(block)
		_blocks.append(block)
		var knife := Sprite2D.new()           # in front of him
		knife.texture = game.pieces[KNIFE_PIECE].texture
		knife.centered = false
		knife.z_index = 1
		knife.visible = false
		game.add_child(knife)
		_knives.append(knife)
	_side = Sprite2D.new()                        # the same knife, in front of him, turned to fly tip first
	_side.texture = game.pieces[KNIFE_PIECE].texture
	_side.z_index = 1
	_side.visible = false
	game.add_child(_side)
	_side_ink = _turned_ink(_side.texture.get_image())
	_side_points = _ink_points(_side.texture.get_image())
	_flesh = FLESH_SIGNS.make(game, FLESH, 2)


## The rectangle the ink of `image` lies in, as it is turned (clockwise, by SIDE_TILT degrees) about its middle.
func _turned_ink(image: Image) -> Rect2:
	var middle := image.get_size() / 2.0
	var turn := Transform2D(deg_to_rad(SIDE_TILT), Vector2.ZERO)
	var box := Rect2()
	var first := true
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.25:
				var at := turn * (Vector2(x + 0.5, y + 0.5) - middle)
				box = Rect2(at, Vector2.ZERO) if first else box.expand(at)
				first = false
	return box


## The middle of each pixel of `image` with ink in it, from the middle of the picture.
func _ink_points(image: Image) -> PackedVector2Array:
	var middle := image.get_size() / 2.0
	var points := PackedVector2Array()
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.25:
				points.append(Vector2(x + 0.5, y + 0.5) - middle)
	return points


## His crouch: the sheet's frames, each on the canvas of his standing picture and masked as it is. Made when the game begins.
func _load_crouch() -> void:
	if not _crouch.is_empty():
		return
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHEET + ".json"))
	var sheet: Image = (load(SHEET + ".png") as Texture2D).get_image()
	var whole: Dictionary = game.level.avatars["avatar_50"]
	var standing: Texture2D = game._masked_look(LOOK)
	var picture: Image = game.LOOKS[LOOK].get_image()
	var left := picture.get_width()
	var right := 0
	for y in picture.get_height():
		for x in picture.get_width():
			if picture.get_pixel(x, y).a > 0.25:
				left = mini(left, x)
				right = maxi(right, x + 1)
	_body_half = maxf(picture.get_width() / 2.0 - left, right - picture.get_width() / 2.0)
	for i in int(info.frames):
		if i == 0:
			_crouch.append(standing)
			_crouch_shapes.append(standing.get_image())
			_crouch_tops.append(_top_row(picture))
			continue
		var frame := Image.create_empty(picture.get_width(), picture.get_height(), false, Image.FORMAT_RGBA8)
		frame.blit_rect(sheet, Rect2i(i * int(info.w), 0, int(info.w), int(info.h)), Vector2i(int(info.x - whole.x), int(info.y - whole.y)))
		_crouch.append(FIGURE_MASK.create_texture(ImageTexture.create_from_image(frame), game.PAD))
		_crouch_shapes.append(_crouch[i].get_image())
		_crouch_tops.append(_top_row(frame))


## The first row of `image` with ink in it.
func _top_row(image: Image) -> int:
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.25:
				return y
	return image.get_height()


## The middle of block `i` (strip x).
func centre(i: int) -> float:
	return _mound_x + (i - MOUND_BLOCK) * _pitch


## He has walked to his place before the blocks: he stands there a moment, then `start`.
func approach() -> void:
	if not g.is_empty() or game.mode != game.Mode.WALK or game._solved.has(50):
		return
	game.mode = game.Mode.SCENE
	game._set_hover("")
	game.avatar.keys = false
	game.avatar.stop()
	game._place_at_stand(50)
	_hold_token += 1
	var token := _hold_token
	game.get_tree().create_timer(START_HOLD).timeout.connect(func():
		if token != _hold_token or game.mode != game.Mode.SCENE:
			return
		game.mode = game.Mode.WALK
		start())


## He stands before the middle block and the game begins; the vignette opens out and the view moves once to frame it.
func start() -> void:
	if not g.is_empty() or game.mode != game.Mode.WALK or game._solved.has(50):
		return
	TRACE.attempt_open(PUZZLE)
	game.mode = game.Mode.BLOCKS50
	game._set_hover("")
	game.avatar.keys = false
	game.avatar.stop()
	game._place_at_stand(50)
	game.avatar.upturn = 1.0
	game._set_look(LOOK)
	var mound: Sprite2D = game.figures[FIGURE]
	_hidden.clear()
	for n in mound.get_parent().get_children():
		if n is Sprite2D and n.visible and (n.has_meta("registry_id") or n.has_meta("piece_id")) and not _is_caption(n):
			n.visible = false
			_hidden.append(n)
	var captions := mound.get_parent().get_children().filter(func(n): return n is Sprite2D and _is_caption(n))
	game.open_arena(OUTER, [mound.get_parent()], captions, centre(START))
	_load_crouch()
	_begin(true)
	game.hud.say_instructions("Scribe", game._hints.text(PUZZLE, "instructions"), "minigame", Callable(self, "_active"))


## The caption's drawings are carried with it as the vignette opens out: the caption, and the sign cut from it.
func _is_caption(n: Node) -> bool:
	return String(n.name).contains("caption") or n.name == SIGN


func process(delta: float) -> void:
	if g.is_empty():
		return
	_show()
	if not g.playing:
		return
	_crouching(delta)
	g.timer -= delta
	if g.phase == "knives" and not g.struck and g.fall - g.timer >= g.strike:
		_strike()
	if g.phase == "warn" or (g.side != 0 and (g.phase == "knives" or (g.phase == "shadow" and g.timer <= SIGN_LEAD))):
		_flash_sign(delta)
	elif g.phase == "side":
		_fly()
	if g.timer > 0.0:
		return
	match g.phase:
		"shadow":
			_knives_fall()
		"knives":
			_resolve()
		"warn":
			_launch_side()
		"side":
			_side_gone()
		"rest":
			_next_round()


## [←] or [→]: he steps one block that way; not while he is crouched.
func step(dir: int) -> void:
	if g.is_empty() or not g.playing or _crouch_frame > 0:
		return
	var to := clampi(g.index + dir, 0, BLOCKS - 1)
	if to == g.index:
		return
	g.index = to
	TRACE.action(PUZZLE, "step_left" if dir < 0 else "step_right")
	_slide(centre(to))


func input(event: InputEvent) -> void:
	if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
		leave()
		game.get_viewport().set_input_as_handled()
	elif MINIGAME_VIEW.is_begin(event):
		begin_play()
	elif event.is_action_pressed("game_left"):
		step(-1)
	elif event.is_action_pressed("game_right"):
		step(1)


## [esc]: he steps back from the blocks; the game is not kept. Not while the cut plays.
func leave() -> void:
	if g.is_empty() or g.animating:
		return
	TRACE.attempt_end("quit", {"rounds": g.round, "hits": g.hits}, PUZZLE)
	game.hud.end_instructions()
	_leave_view(game._stand_at.bind(50))


## As at the start of the level: no game, the mound whole.
func reset() -> void:
	if not g.is_empty():
		TRACE.attempt_end("quit", {}, PUZZLE)
	_token += 1
	_hold_token += 1
	g = {}
	_clear_visuals()


## Debug playtest: the game is won at once.
func debug_complete() -> void:
	if not g.is_empty() and g.playing:
		_win()


func _active() -> bool:
	return not g.is_empty() and game.mode == game.Mode.BLOCKS50


## A fresh game at the middle block, waiting for [enter] (`begin_play`); the shadows gather from there.
func _begin(practice: bool) -> void:
	g = {"playing": false, "waiting": true, "animating": false, "flesh": FLESH, "hits": 0, "round": 0, "index": START,
		"safe": 0, "phase": "shadow", "timer": 0.0, "practice": practice, "crouch": 0.0, "side": 0}
	_show_blocks()
	_slide(centre(START))


## The drawn block stands where the mound was; the other four fade in once the vignette has opened.
func _show_blocks() -> void:
	if _blocks_fade:
		_blocks_fade.kill()
	_blocks_fade = null
	var fresh := false
	for i in BLOCKS:
		if not _blocks[i].visible:
			_blocks[i].visible = true
			if i != MOUND_BLOCK:
				_blocks[i].modulate.a = 0.0
				fresh = true
	if not fresh:
		return
	_blocks_fade = game.create_tween().set_parallel(true)
	for i in BLOCKS:
		if i != MOUND_BLOCK:
			_blocks_fade.tween_property(_blocks[i], "modulate:a", 1.0, BLOCKS_FADE).set_delay(game.ARENA_PAN + game.DANGERS.CROC_OPEN)


## [enter]: the first round begins.
func begin_play() -> void:
	if g.is_empty() or not g.get("waiting", false):
		return
	g.waiting = false
	g.playing = true
	Sound.play("minigame.begin")
	TRACE.attempt_live(PUZZLE)
	_new_round()


## A round: the shadow falls on every block but the safe one.
func _new_round() -> void:
	g.safe = _pick_safe()
	g.side = 0 if g.practice else _pick_side()     # a side knife's sign starts flashing just before the knives fall
	g.flash = 0.0
	g.phase = "shadow"
	var warning := PRACTICE_SHADOW if g.practice else SHADOW
	g.timer = warning
	Sound.play("survival.50.buzz")
	if _shade:
		_shade.kill()
	_unshade()
	_shade = game.create_tween().set_parallel(true)
	for i in BLOCKS:
		if i != g.safe:
			_shade.tween_method(_set_shade.bind(i), 0.0, 1.0, warning)


## The knives drop on the doomed blocks; the round is decided as they pass his feet.
func _knives_fall() -> void:
	g.phase = "knives"
	Sound.play("survival.50.knives")
	g.fall = _fall_until(_feet())
	g.timer = g.fall
	g.strike = _fall_until(_head_top() - _knives[0].texture.get_height())
	g.struck = false
	for i in BLOCKS:
		if i != g.safe:
			_fall(_knives[i], centre(i))


## A knife falls from above the screen, centred on `x`, through to KNIFE_PAST below his feet, fading out below them.
func _fall(knife: Sprite2D, x: float) -> void:
	var from := _knife_from()
	var feet := _feet()
	var to := feet + KNIFE_PAST
	knife.position = Vector2(x - knife.texture.get_width() / 2.0, from)
	knife.modulate.a = 1.0
	knife.visible = true
	var t: Tween = game.create_tween()
	_falls.append(t)
	t.tween_method(func(p: float):
		var y := lerpf(from, to, p * p)
		knife.position.y = y
		knife.modulate.a = clampf(1.0 - (y - feet) / KNIFE_PAST, 0.0, 1.0), 0.0, 1.0, KNIFE_FALL)
	t.tween_callback(func(): knife.visible = false)


## The knives reach his head: a knife on his block reddens him at once, and in a counted round costs a flesh sign.
func _strike() -> void:
	g.struck = true
	if g.index == g.safe:
		return
	if g.practice:
		_redden()
	else:
		_hurt()


## The knives have passed his feet. A counted round may then send a knife in from the side (the sign flashes first);
## otherwise the round rests (they fall on).
func _resolve() -> void:
	_unshade()
	if not g.playing:
		game.pieces[SIGN].modulate = Color.WHITE
		return
	if g.side != 0:
		g.phase = "warn"
		g.timer = SIDE_WARN
		Sound.play("survival.50.warn")
	else:
		g.phase = "rest"
		g.timer = ROUND_REST


## The sign pulses red until the side knife flies (as the 47 seat's sign does).
func _flash_sign(delta: float) -> void:
	g.flash += delta
	game.pieces[SIGN].modulate = Color.WHITE.lerp(UI.inked(UI.RED), 0.5 - 0.5 * cos(g.flash * SIGN_FLASH))


## The knife flies in from `g.side` (-1 the left edge of the screen, 1 the right) at the height of his head, tip first.
func _launch_side() -> void:
	game.pieces[SIGN].modulate = Color.WHITE
	g.phase = "side"
	g.hit = false
	var cam: Camera2D = game.camera
	var half: float = game.get_viewport_rect().size.x / 2.0 / cam.zoom.x
	var reach := maxf(-_side_ink.position.x, _side_ink.end.x)    # the farthest its ink lies from its middle
	g.from = cam.position.x + g.side * (half + reach)
	g.total = (2.0 * (half + reach)) / SIDE_SPEED
	g.timer = g.total
	_side.flip_h = g.side > 0
	_side.rotation = deg_to_rad(-g.side * SIDE_TILT)
	_side.position = Vector2(g.from, _side_y())
	_side.visible = true
	TRACE.action(PUZZLE, "side_knife_from_left" if g.side < 0 else "side_knife_from_right")
	Sound.play("survival.50.zip")


## The middle of the side knife's picture: its lowest ink passes SIDE_CLEAR px over the top of him fully crouched.
func _side_y() -> float:
	return _picture_top() + _crouch_tops[_crouch_tops.size() - 1] - SIDE_CLEAR - _side_ink.end.y


## Where the top row of his standing picture is (strip y): his feet, less the lift of his picture and its height.
func _picture_top() -> float:
	return _feet() - float(game.FEET_LIFT.get(LOOK, 0.0)) - float(game.level.avatars["avatar_50"].h)


## The knife flies on; it cuts him once, as its ink first touches his drawing in the pose he holds. Its positions since the
## last frame are all tried, so that a slow frame does not carry it through him.
func _fly() -> void:
	var from: float = _side.position.x
	var at: float = g.from - g.side * SIDE_SPEED * (g.total - maxf(g.timer, 0.0))
	_side.position.x = at
	if g.hit:
		return
	var span := Vector2(_side_ink.position.x, _side_ink.end.x)
	if g.side > 0:
		span = Vector2(-_side_ink.end.x, -_side_ink.position.x)
	var me: float = game.avatar.position.x + game.avatar.sprite.position.x
	var reach: float = _body_half + game.PAD
	var tries := maxi(1, ceili(absf(at - from) / HIT_STEP))
	for i in range(1, tries + 1):
		var x := lerpf(from, at, float(i) / tries)
		if x + span.y < me - reach or x + span.x > me + reach:
			continue
		if _touches_him(x, me):
			g.hit = true
			_hurt()
			return


## Whether any ink of the side knife, with its middle at `x`, is over his filled drawing (his masked picture) as it is now.
func _touches_him(x: float, me: float) -> bool:
	var shape: Image = _crouch_shapes[_crouch_frame]
	var turn := Transform2D(_side.rotation, Vector2.ZERO)
	var top: float = _picture_top() - game.PAD
	var flipped: bool = game.avatar.sprite.flip_h
	var width := shape.get_width()
	for point in _side_points:
		var at: Vector2 = turn * Vector2(-point.x if _side.flip_h else point.x, point.y)
		var col := floori(x + at.x - me + width / 2.0)
		var row := floori(_side.position.y + at.y - top + 0.001)    # the sliver is the float noise of a point lying exactly on a row's edge
		if flipped:
			col = width - 1 - col
		if col >= 0 and col < width and row >= 0 and row < shape.get_height():
			var pixel := shape.get_pixel(col, row)
			if pixel.r > 0.25 or pixel.g > 0.5:
				return true
	return false


## The knife has crossed and left the screen: the round rests, and the next waits till then.
func _side_gone() -> void:
	_side.visible = false
	if not g.hit:
		TRACE.action(PUZZLE, "side_knife_dodged")
	g.phase = "rest"
	g.timer = ROUND_REST


## Each frame: [shift] held takes him down, released brings him up, in CROUCH_TIME; his picture follows the frames.
func _crouching(delta: float) -> void:
	var held: bool = Input.is_key_pressed(KEY_SHIFT) or g.get("force_crouch", false)
	if held and g.crouch == 0.0:
		TRACE.action(PUZZLE, "crouch")
		Sound.play("survival.50.crouch")
	g.crouch = move_toward(g.crouch, 1.0 if held else 0.0, delta / CROUCH_TIME)
	_pose(roundi(g.crouch * (_crouch.size() - 1)))


func _pose(frame: int) -> void:
	if frame != _crouch_frame:
		_crouch_frame = frame
		game.avatar.sprite.texture = _crouch[frame]


func _hurt() -> void:
	g.flesh -= 1
	g.hits += 1
	TRACE.action(PUZZLE, "knife_hit")
	Sound.play("survival.plop")
	Sound.play("survival.sign_lost")
	_redden()
	if g.flesh <= 0:
		_lose()


## He turns red and fades back, as when a knife touches him.
func _redden() -> void:
	var t: Tween = game.avatar.create_tween()
	t.tween_property(game.avatar, "modulate", UI.inked(UI.RED), HURT_IN)
	t.tween_property(game.avatar, "modulate", Color.WHITE, 0.4)


func _next_round() -> void:
	if g.practice:
		g.practice = false
	else:
		g.round += 1
	if g.round >= ROUNDS:
		_win()
	else:
		_new_round()


## The last flesh sign: the knife cuts his head off where he stands. With a was-sceptre to lose, the game begins again;
## with none left he dies.
func _lose() -> void:
	TRACE.attempt_end("failure", {"rounds": g.round, "hits": g.hits}, PUZZLE)
	Sound.play("fail")
	g.playing = false
	g.animating = true
	game.hud.end_instructions()
	_hide_round()
	var lost: bool = game._lose_sceptre() != null
	if lost:
		game.hud.say("Scribe", game._hints.text(PUZZLE, "feedback", "lost"))
	var avatar: Node2D = game.avatar
	var sprite: Sprite2D = avatar.sprite
	var size := sprite.texture.get_size()
	var top := avatar.position + sprite.position + sprite.offset - size / 2.0
	var facing: int = avatar.facing
	var token := _token
	# the knife that took the last flesh sign has just reached his head: it is off
	var t: Tween = game.create_tween()
	t.tween_callback(func():
		if token == _token:
			_cut(top, facing))
	t.tween_interval(CUT_TIME)
	t.tween_callback(func():
		if token == _token:
			_after_cut(lost))


## His head (the drawing cut for it) comes off, falls to the ground and rolls the way he faced; his body, without it, crumbles.
func _cut(top: Vector2, facing: int) -> void:
	var sprite: Sprite2D = game.avatar.sprite
	game.avatar.visible = false
	for knife in _cut_parts:
		knife.queue_free()
	_cut_parts.clear()
	# his plain pictures (the 50 man as drawn, not the papyrus-filled mask), where the mask's padding sits round them
	var at := top + Vector2(game.PAD, game.PAD)
	var whole: Dictionary = game.level.avatars["avatar_50"]
	var piece: Dictionary = game.level.pieces["spell50_head"]
	var head_texture: Texture2D = game.pieces.spell50_head.texture
	var head_size := head_texture.get_size()
	var head_at := Vector2(piece.x - whole.x, piece.y - whole.y)
	if sprite.flip_h:
		head_at.x = whole.w - head_at.x - head_size.x
	var body := _part(game.figures.spell50_walking_man.texture, at, sprite.flip_h)
	var head := _part(head_texture, at + head_at + head_size / 2.0, sprite.flip_h)
	head.centered = true                    # it turns about its middle
	var from := head.position
	var ground := _feet() - head_size.x / 2.0     # it ends on its side, on the ground
	var t: Tween = game.create_tween()
	t.tween_method(func(p: float): head.position = Vector2(from.x + facing * ROLL * p, lerpf(from.y, ground, p * p)), 0.0, 1.0, 0.5)
	t.parallel().tween_property(head, "rotation", 1.6 * -facing, 0.5)
	t.tween_callback(func(): Sound.play("survival.head_drop"))      # the head lands
	t.tween_callback(func(): game._crumble(body))
	t.tween_interval(0.4)
	t.tween_callback(func(): game._crumble(head))


func _after_cut(lost: bool) -> void:
	g.animating = false
	if lost:       # with a was-sceptre to lose he is whole again and the game is over: he stands at his block
		game._mend_avatar()
		game.avatar.modulate = Color.WHITE
		_leave_view(game._stand_at.bind(50))
		return
	_token += 1
	g = {}
	_clear_visuals()
	game.mode = game.Mode.SCENE
	game.hud.say("Scribe", game._hints.message("survival.died"))
	game._after_death()


func _win() -> void:
	TRACE.attempt_end("win", {"flesh": g.flesh, "hits": g.hits}, PUZZLE)
	game._solved[50] = true
	game.hud.end_instructions()
	game.hud.say("Scribe", game._hints.text(PUZZLE, "success"))
	game.hud.flash_success()
	_leave_view(func():
		UI.success_flash(game.figures[FIGURE])
		game._stand_at(50))


## Ends the game's view: the blocks gone, the vignette closes, the mound is drawn as before and `then`.
func _leave_view(then: Callable) -> void:
	_token += 1
	g = {}
	_clear_visuals()
	game.mode = game.Mode.SCENE
	game.close_arena(then)


func _clear_visuals() -> void:
	if _blocks_fade:
		_blocks_fade.kill()
		_blocks_fade = null
	if _shade:
		_shade.kill()
		_shade = null
	if _move:
		_move.kill()
		_move = null
	for block in _blocks:
		block.visible = false
		block.modulate = Color.WHITE
	_unshade()
	for t in _falls:
		t.kill()
	_falls.clear()
	for knife in _knives:
		knife.visible = false
	_stand_and_clear_side()
	for sign in _flesh:
		sign.visible = false
	for part in _cut_parts:
		part.queue_free()
	_cut_parts.clear()
	for n in _hidden:
		n.visible = true
	_hidden.clear()


func _hide_round() -> void:
	if _shade:
		_shade.kill()
		_shade = null
	for block in _blocks:
		block.modulate = Color.WHITE
	_unshade()
	_stand_and_clear_side()


## No side knife and the sign plain again; he stands.
func _stand_and_clear_side() -> void:
	_side.visible = false
	game.pieces[SIGN].modulate = Color.WHITE
	if _crouch_frame != 0:
		_pose(0)


func _show() -> void:
	FLESH_SIGNS.place(_flesh, g.flesh, _head())


## A plain picture as a sprite of its own, over the figures: plain ink, so that it can crumble.
func _part(texture: Texture2D, at: Vector2, flipped: bool) -> Sprite2D:
	var part := Sprite2D.new()
	part.texture = texture
	part.centered = false
	part.position = at
	part.flip_h = flipped
	part.z_index = 1
	game.add_child(part)
	_cut_parts.append(part)
	return part


## The knives start just above the top of the screen (the view holds still in the game) ...
func _knife_from() -> float:
	var vp: Vector2 = game.get_viewport_rect().size
	var cam: Camera2D = game.camera
	return cam.position.y - vp.y / 2.0 / cam.zoom.y - _knives[0].texture.get_height()


## ... and pass his feet (the ground he stands on) ...
func _feet() -> float:
	return game.avatar.position.y


## ... where the top of his head is (strip y): a knife whose lower edge reaches it has struck him ...
func _head_top() -> float:
	return _picture_top() + _crouch_tops[0]


## ... this many s into their fall (they fall faster as they go: y runs as the square of the time).
func _fall_until(y: float) -> float:
	var from := _knife_from()
	return KNIFE_FALL * sqrt(clampf((y - from) / (_feet() + KNIFE_PAST - from), 0.0, 1.0))


## No shadow on any block (each round begins so, and the knives take them away).
func _set_shade(k: float, i: int) -> void:
	(_shadows[i].material as ShaderMaterial).set_shader_parameter("progress", k)


## The block's drawing with its inside filled: what the outline encloses, the outside found from the edges.
static func _inside_of(texture: Texture2D) -> ImageTexture:
	var image := texture.get_image()
	var w := image.get_width()
	var h := image.get_height()
	var outside := PackedByteArray()
	outside.resize(w * h)
	var todo: Array[Vector2i] = []
	for x in w:
		todo.append(Vector2i(x, 0))
		todo.append(Vector2i(x, h - 1))
	for y in h:
		todo.append(Vector2i(0, y))
		todo.append(Vector2i(w - 1, y))
	while not todo.is_empty():
		var p: Vector2i = todo.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or outside[p.y * w + p.x] == 1 or image.get_pixelv(p).a > 0.3:
			continue
		outside[p.y * w + p.x] = 1
		todo.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
	var mask := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			if outside[y * w + x] == 0:
				mask.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(mask)


func _unshade() -> void:
	for i in _shadows.size():
		_set_shade(0.0, i)
		_shadows[i].visible = not g.is_empty() and _blocks[i].visible


func _slide(x: float) -> void:
	if _move:
		_move.kill()
	if absf(x - game.avatar.position.x) > 0.5:
		game.avatar.facing = 1 if x > game.avatar.position.x else -1
	_move = game.create_tween()
	_move.tween_property(game.avatar, "position:x", x, STEP_TIME).set_trans(Tween.TRANS_SINE)


func _pick_safe() -> int:
	if not picks_to_come.is_empty():
		return picks_to_come.pop_front()
	return randi() % BLOCKS


## Which side the round's side knife comes from: -1 the left, 1 the right, 0 none.
func _pick_side() -> int:
	if not sides_to_come.is_empty():
		return sides_to_come.pop_front()
	if randf() >= side_chance:
		return 0
	return -1 if randf() < 0.5 else 1


## How far his picture sits from his block's middle: where the picture is drawn, his head is not over its middle.
func drawing_offset(facing: int) -> float:
	return LEFT_DRAWING_OFFSET if facing < 0 else RIGHT_DRAWING_OFFSET


func _head() -> Vector2:
	return Vector2(game.avatar.position.x, game.avatar.position.y - game.avatar.sprite.texture.get_height())
