## Spell 63 is the end of Survival, and it is no longer a minigame. Once every Survival game that has a win (50, 52, 53,
## 57, 59) is won and all seven raised hands hold their sails, the ending plays by itself and takes no input (as Dangers' ending takes none). Nothing opens out or
## goes dark: the scroll stays as it is, and he walks over to the libation man's place (the camera follows him as it does
## in any walk) and becomes him (the drawn figure, which is away until now, his hands raised); then his two nw-pots
## appear in the air where he holds them (they are not on the scroll until then). The water pours from both pots, the fire sign flickers on its stand, and a wave of the Field's water
## rises from the bottom of the screen (ending_wave.gd) until it fills it. Then Survival is finished (`Scroll.finish`).
## Drafted in mockups/survival-ending-water.html, version C; the rise time (4 s) is the author's, the rest are the draft's
## defaults. Every number is a constant below.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const WAVE := preload("res://scripts/survival/ending_wave.gd")
const BAND := preload("res://assets/survival/ending/water_band.png")

const GAMES := [50, 52, 53, 57, 59]   ## the Survival games that have a win: all of them won starts the ending
const FIGURE := "spell63_water"
const CAPTION := "spell63_caption"
const FLAME := "spell63_flame"
const POTS := ["spell63_pot1", "spell63_pot2"]
const STREAMS := ["spell63_stream1", "spell63_stream2"]
const PIECES := ["spell63_caption", "spell63_fire", "spell63_flame", "spell63_pot1", "spell63_pot2"]   ## the picture's drawings; the streams only run in the ending, and the pots (POTS) appear in it

const BECOME := 0.4               ## s he and the libation man cross-fade
const POTS_AFTER := 0.4           ## s he stands with his hands raised before the pots appear in them
const POTS_IN := 0.4              ## s the pots take to appear in his raised hands, before the water pours
const LINE_AT := 0.0              ## s after the pour begins that the Scribe's line shows
const TILT := 12.0                ## degrees the pots tip towards their streams
const TILT_AT := 0.15             ## s after the pour begins that they begin to tip ...
const TILT_TIME := 0.5            ## ... and take this long
const STREAM_DELAY := 0.12        ## s the second stream starts after the first
const FALL := 1500.0              ## px/s² the head of a stream falls with
const RIPPLE := 1.5               ## px a running stream sways sideways ...
const RIPPLE_AFTER := 0.5         ## ... beginning this long after its head leaves the pot ...
const RIPPLE_IN := 1.0            ## ... and reaching its full sway over this long
const PULSE := 0.38               ## how much a stream's opacity swings: it runs between 1 - 2 x this and 1
const FLAME_SWAY := 7.0           ## px the flame's tip sways either way
const FLAME_BREATHE := 0.035      ## share of its height it breathes up and down
const FLAME_IN := 1.6             ## s from the start of the ending for the flicker to reach full
const WAVE_START := 2.5           ## s after the pour begins that the wave begins to rise (and its sound)
const WAVE_RISE := 4.0            ## s it takes to fill the screen (the author's: 4 s)
const WAVE_HOLD := 1.5            ## s the screen stays full of water before Survival is finished
const WAVE_SWAY := 5.0            ## px the water lines sway
const ROW := 2.0                  ## rows a slice of the flame or a stream is moved in

var game
var active := false               ## the ending is playing (from the dark to the finish)
var done := false                 ## it has played to its end
var stage := ""                   ## "walk", "become", "pour"
var clock := 0.0                  ## s since the pour began
var life := 0.0                   ## s since the ending began (the flame's flicker runs on it)
var _token := 0                   ## bumped when it ends or is cancelled: a callback of an older run does nothing
var _fade: Tween                  ## the cross-fade from the avatar to the man (stopped by a restart, which puts him back)
var _layer: Node2D                ## draws the flame and the streams
var _wave_layer: CanvasLayer
var _wave: Control
var _wave_sounded := false
var _line_said := false


func _init(level) -> void:
	game = level


func setup() -> void:
	for key in POTS:          # the pots tip about their middles: the origin moves to the middle, the drawing stays where it was
		var pot: Sprite2D = game.pieces[key]
		var half := pot.texture.get_size() / 2.0
		pot.position += half
		pot.offset = -half
	_layer = Node2D.new()
	_layer.z_index = 1
	_layer.draw.connect(_draw_art)
	game.add_child(_layer)
	_dress_picture()


## The picture's drawings, which glow and read with the figure while they show (the streams and the figure itself are away until the ending, the pots until he has raised his hands).
func pieces() -> Array:
	return PIECES.map(func(key): return game.pieces[key])


## Every game with a win is won, he is on his feet, and nothing is in the way.
func ready_to_start() -> bool:
	return not active and not done and game.mode == game.Mode.WALK and not game.hud.is_blocking() \
		and GAMES.all(func(n): return game._solved.has(n)) and game.breaths.all_filled()


## The ending begins where he stands: he walks over to the libation man's place.
func begin() -> void:
	if active or game.mode != game.Mode.WALK:
		return
	TRACE.event("survival_ending", {"stage": "begin"})
	active = true
	stage = "walk"
	clock = 0.0
	life = 0.0
	_wave_sounded = false
	_line_said = false
	_token += 1
	game.mode = game.Mode.ENDING63
	game._set_hover("")
	game.hud.end_instructions()
	game.avatar.keys = false
	game.avatar.stop()
	game.upside = false
	game.avatar.upturn = 1.0
	game.pieces[FLAME].visible = false      # drawn from now on by the flicker
	game.avatar.walk_to(game.stand_marker(63).global_position.x, _become)


## He has reached the place: he fades out as the libation man fades in.
func _become() -> void:
	if not active or stage != "walk":
		return
	stage = "become"
	game._place_at_stand(63)
	var man: Sprite2D = game.figures[FIGURE]
	man.visible = true
	man.modulate.a = 0.0
	var token := _token
	var t: Tween = game.create_tween()
	_fade = t
	t.tween_property(game.avatar, "modulate:a", 0.0, BECOME)
	t.parallel().tween_property(man, "modulate:a", 1.0, BECOME)
	t.tween_interval(POTS_AFTER)
	t.tween_callback(func():      # he stands with his hands raised, and the pots appear in them
		if token != _token:
			return
		for key in POTS:
			game.pieces[key].modulate.a = 0.0
			game.pieces[key].visible = true)
	for i in POTS.size():
		if i > 0:
			t.parallel()
		t.tween_property(game.pieces[POTS[i]], "modulate:a", 1.0, POTS_IN)
	t.tween_callback(func():
		if token == _token:
			_pour())


func _pour() -> void:
	game.avatar.visible = false
	stage = "pour"
	clock = 0.0
	Sound.play("survival.ending_pour")
	_wave_layer = CanvasLayer.new()
	_wave_layer.layer = 100               # over the HUD too, as the light that closes the other levels (light_flood.gd)
	_wave = WAVE.new()
	_wave.band = BAND
	_wave.sway = WAVE_SWAY
	_wave_layer.add_child(_wave)
	game.add_child(_wave_layer)


## Each frame.
func process(delta: float) -> void:
	if not active:
		return
	life += delta
	if stage == "pour":
		clock += delta
		_tip_pots()
		if not _line_said and clock >= LINE_AT:
			_line_said = true
			game.hud.say("Scribe", game._hints.message("survival.finished"))
		if not _wave_sounded and clock >= WAVE_START:
			_wave_sounded = true
			Sound.play("survival.ending_wave")
		_wave.unit = game.get_global_transform_with_canvas().get_scale().x
		_wave.show_at(_smooth(clampf((clock - WAVE_START) / WAVE_RISE, 0.0, 1.0)), clock)
		if clock >= WAVE_START + WAVE_RISE + WAVE_HOLD:
			_finish()
	_layer.queue_redraw()


## Survival is finished: as the other levels end, the next built level (or the map) opens.
func _finish() -> void:
	active = false
	done = true
	_token += 1
	TRACE.event("survival_ending", {"stage": "finish"})
	if game.get_tree().current_scene == game:      # (not when a test has the scene)
		Scroll.finish(game.level_key)


## As at the start of the level: no ending, the picture as before it.
func reset() -> void:
	if active:
		TRACE.event("survival_ending", {"stage": "cancel"})
	active = false
	done = false
	stage = ""
	_token += 1
	Sound.stop("survival.ending_pour")
	Sound.stop("survival.ending_wave")
	if _fade:
		_fade.kill()
		_fade = null
	if _wave_layer != null:
		_wave_layer.queue_free()
		_wave_layer = null
		_wave = null
	if _layer != null:
		_layer.queue_redraw()
	_dress_picture()


## The picture outside the ending: the figure away and the streams not yet running; the rest as drawn, the pots level.
func _dress_picture() -> void:
	game.figures[FIGURE].visible = false
	game.figures[FIGURE].modulate.a = 1.0
	for key in STREAMS:
		game.pieces[key].visible = false
	for key in PIECES:
		game.pieces[key].visible = not key in POTS      # the pots are not on the scroll until he raises his hands
	for key in POTS:
		game.pieces[key].rotation = 0.0
		game.pieces[key].modulate.a = 1.0


func _tip_pots() -> void:
	var tilt := -deg_to_rad(TILT) * _smooth(clampf((clock - TILT_AT) / TILT_TIME, 0.0, 1.0))
	for key in POTS:
		game.pieces[key].rotation = tilt


func _draw_art() -> void:
	if not active:
		return
	_draw_flame()
	if stage == "pour":
		for i in STREAMS.size():
			_draw_stream(i)


## The fire sign's own ink, in slices bent from its foot: the higher the row, the wider it sways, and it breathes a little.
func _draw_flame() -> void:
	var piece: Sprite2D = game.pieces[FLAME]
	var size := piece.texture.get_size()
	var foot: float = piece.position.y + size.y
	var k := clampf(life / FLAME_IN, 0.0, 1.0)
	var breathe := 1.0 + k * FLAME_BREATHE * sin(life * TAU * 0.9)
	var r := 0.0
	while r < size.y:
		var rows := minf(ROW, size.y - r)
		var up := (size.y - r) / size.y                    # 1 at its tip, 0 at its foot
		var sway := k * FLAME_SWAY * pow(up, 1.35) * (sin(life * TAU * 0.8 + up * 3.1) + 0.5 * sin(life * TAU * 1.9 + up * 5.3))
		var y := foot - (foot - (piece.position.y + r)) * breathe
		_layer.draw_texture_rect_region(piece.texture, Rect2(piece.position.x + sway, y, size.x, rows * breathe + 0.5), Rect2(0.0, r, size.x, rows))
		r += ROW


## A stream: its head falls from where it was drawn, then it runs, rippling and pulsing as it goes.
func _draw_stream(i: int) -> void:
	var piece: Sprite2D = game.pieces[STREAMS[i]]
	var size := piece.texture.get_size()
	var t := clock - TILT_AT - STREAM_DELAY * i
	if t <= 0.0:
		return
	var head := roundf(minf(size.y, 0.5 * FALL * t * t))
	var settled := _smooth(clampf((t - RIPPLE_AFTER) / RIPPLE_IN, 0.0, 1.0))
	var r := 0.0
	while r < head:
		var rows := minf(ROW, head - r)
		var y: float = piece.position.y + r                # (the ripple and the pulse run on the strip row, so the two streams differ)
		var dx := RIPPLE * settled * sin((y / 20.0 - 3.0 * t) * TAU)
		var alpha := (1.0 - PULSE) + PULSE * sin((y / 36.0 - 2.4 * t) * TAU)
		_layer.draw_texture_rect_region(piece.texture, Rect2(piece.position.x + dx, y, size.x, rows + 0.4),
			Rect2(0.0, r, size.x, rows), Color(1.0, 1.0, 1.0, alpha))
		r += ROW


static func _smooth(k: float) -> float:
	return k * k * (3.0 - 2.0 * k)
