## Spell 63's fire dodge. The libation man (the figure `spell63_water`) is not in the picture: only its pieces
## cut in the .mdp are, the heading, the tall fire sign, the streams and his two nw-pots, held in the air where
## he holds them. Clicking the pots walks the avatar to the
## man's place, and he becomes the man (the man's own drawing, pots in hand). The vignette opens out across the
## screen as the Dangers fights' do (survival.gd `open_arena`), at the walking zoom, so everything keeps its drawn
## size. The fire sign stays on its stand: it flickers, turns its tail to its left or its right, and lashes over
## to that side, bent from its foot. He stands on one side of the flame or the other, facing it; [←] [→] step
## him across. The pot on the fire's side (on the screen) drips and the other pours steady, so the side is seen
## before the fire lands. A lash on his side costs a flesh sign (flesh_signs.gd, as Dangers draws his health);
## with the last one the game is lost and a was-sceptre with it, and with none left he dies. Eight lashes win
## it, and the picture is whole again. [esc] leaves.
## Timings are in the constants below.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const FLESH_SIGNS := preload("res://scripts/survival/flesh_signs.gd")
const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const PUZZLE := "survival.63"
const FIGURE := "spell63_water"
const LOOK := "63"                ## he is drawn as the libation man for the whole game

const FLESH := 3                  ## flesh signs (lives) per game
const BURSTS := 8                 ## lashes to win
const OUTER := Vector2(30.0, 565.0)   ## the vignette: the outer edges of its two double lines (strip x)
## The picture's pieces (level.json "pieces", cut in the .mdp from the Spell 63 folder)
const CAPTION := "spell63_caption"
const FIRE := "spell63_fire"
const POTS := ["spell63_pot1", "spell63_pot2"]
const STREAMS := ["spell63_stream1", "spell63_stream2"]
const STAND_AFTER := 565.0       ## where he stands once the game ends (strip x): at the vignette's right line, clear of the pots
const BEND_REACH := 190.0         ## px the flame's tip swings to its side at the full lash: over his place there
const BEND_ROWS := 16             ## rows the flame is bent in (more: a smoother curve)
const RIPPLE := 6.0               ## px the flame ripples across while it lashes
const WARN := 1.2                 ## s the fire flickers (its tail turned to the side) before each lash
const FIRST_GAP := 2.5            ## s from the start to the first lash
const GAP_STEP := 0.1             ## s less between lashes for each one before ...
const GAP_FLOOR := 1.8            ## ... and never less than this
const LASH := 0.15                ## s the flame takes to bend over
const HOLD := 0.2                 ## s it stays bent over
const RETURN := 0.35              ## s it takes to stand up again
const DODGE_TIME := 0.3           ## s he takes to step across the fire
const DRIP_EVERY := 0.12          ## s between drips from the pot on the fire's side
const DRIP_FALL := 500.0          ## px/s² the drips fall at
const RESTART := 1.6              ## s after a lost game (a sceptre taken) before it begins again

var game
var g := {}                       ## the game being played (empty when none)
var sides_to_come: Array = []     ## the next lash sides (-1 left, 1 right) to use before random ones (tests)
var home_x := 0.0                 ## his place on the fire's right, where the man is drawn (strip x: the middle of his look)
var fire_axis := 0.0              ## the fire sign's middle (strip x); his place on its left mirrors home_x about it
var _pot_offsets: Array = []      ## each pot's middle from home_x (strip px, as drawn: facing left)
var _pots_y := 0.0                ## the pots' bases (strip y), where the water leaves them
var _token := 0                   ## bumped when a game ends: a timer of an older game does nothing
var _fire: Polygon2D              ## the fire sign, bent from its foot while it lashes
var _flesh: Array[Sprite2D] = []
var _layer: Node2D                ## the pours, drawn over the figures
var _drips: Array = []            ## {pos, vel, life} off the fire-side pot
var _drip_clock := 0.0
var _move: Tween


func _init(level) -> void:
	game = level


func setup() -> void:
	var figure: Sprite2D = game.figures[FIGURE]
	var sign: Sprite2D = game.pieces[FIRE]
	fire_axis = sign.position.x + sign.texture.get_width() / 2.0
	# his look: the man with his two pots, put together as drawn and cut to their ink
	var parts: Array[Sprite2D] = [figure, game.pieces[POTS[0]], game.pieces[POTS[1]]]
	var bounds := Rect2(figure.position, figure.texture.get_size())
	for part in parts:
		bounds = bounds.merge(Rect2(part.position, part.texture.get_size()))
	var whole := Image.create(int(bounds.size.x), int(bounds.size.y), false, Image.FORMAT_RGBA8)
	for part in parts:
		var image: Image = part.texture.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		whole.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i(part.position - bounds.position))
	var ink := whole.get_used_rect()
	game._masked[LOOK] = FIGURE_MASK.create_texture(ImageTexture.create_from_image(whole.get_region(ink)), game.PAD)
	home_x = bounds.position.x + ink.get_center().x
	_pot_offsets = POTS.map(func(key): return (game.pieces[key] as Sprite2D).position.x + (game.pieces[key] as Sprite2D).texture.get_width() / 2.0 - home_x)
	_pots_y = POTS.map(func(key): return (game.pieces[key] as Sprite2D).position.y + (game.pieces[key] as Sprite2D).texture.get_height()).max()
	_fire = Polygon2D.new()
	_fire.texture = sign.texture
	_fire.z_index = 1
	_fire.visible = false
	var polygons: Array = []
	for i in BEND_ROWS - 1:
		polygons.append(PackedInt32Array([2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2]))
	_fire.polygons = polygons
	game.add_child(_fire)
	_layer = Node2D.new()
	_layer.z_index = 1
	_layer.draw.connect(_draw_pours)
	game.add_child(_layer)
	_flesh = FLESH_SIGNS.make(game, FLESH, 10)
	_dress_picture()


## His two places, facing the fire: 0 on its left, 1 on its right (strip x).
func place(lane: int) -> float:
	return home_x if lane == 1 else 2.0 * fire_axis - home_x


## The pots in the air (while the man is away from the picture).
func pots() -> Array:
	return POTS.map(func(key): return game.pieces[key])


## The pieces of the picture (the man is the figure itself): they glow and read with him.
func pieces() -> Array:
	return ([CAPTION, FIRE] + POTS + STREAMS).map(func(key): return game.pieces[key])


## A point on the pots in the air.
func pots_hit(point: Vector2) -> bool:
	return pots().any(func(p): return game._descriptions.hit(p, point))


## He takes his place (the walk has brought him there), becomes the man, and the game begins; the view moves
## once to frame it.
func start() -> void:
	if not g.is_empty() or game.mode != game.Mode.WALK or game._solved.has(63):
		return
	TRACE.attempt_open(PUZZLE)
	game.mode = game.Mode.FIRE63
	game._set_hover("")
	game.avatar.keys = false
	game.avatar.stop()
	game.avatar.upturn = 1.0
	game._set_look(LOOK)
	var figure: Sprite2D = game.figures[FIGURE]
	for part in pots() + STREAMS.map(func(key): return game.pieces[key]) + [game.pieces[FIRE]]:
		part.visible = false              # the pots are in his hands; the water pours as the game says; the fire lashes
	game.open_arena(OUTER, [figure.get_parent()], [game.pieces[CAPTION]])
	_begin()
	game.hud.say_instructions("Scribe", game._hints.message("survival.fire63"), "minigame", Callable(self, "_active"))


func process(delta: float) -> void:
	if g.is_empty():
		return
	if g.playing:
		g.clock += delta
		match g.phase:
			"wait":
				if g.clock >= g.next - WARN:
					g.phase = "warn"
					g.side = _side()
					g.turned = g.side
			"warn":
				if g.clock >= g.next:
					_strike()
			"struck":
				if g.clock >= g.strike + LASH + HOLD + RETURN:
					if g.lunges >= BURSTS:
						_win()
						return
					g.phase = "wait"
	_drip(delta)
	_show()


## [←] or [→]: he steps across to that side of the fire (not again to the side he is on).
func dodge(lane: int) -> void:
	if g.is_empty() or not g.playing or g.lane == lane:
		return
	g.lane = lane
	TRACE.action(PUZZLE, "dodge_left" if lane == 0 else "dodge_right")
	_go(lane)


## [enter]: the first burst is on its way.
func begin_play() -> void:
	if g.is_empty() or not g.get("waiting", false):
		return
	g.waiting = false
	g.playing = true
	TRACE.attempt_live(PUZZLE)


func input(event: InputEvent) -> void:
	if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
		leave()
	elif MINIGAME_VIEW.is_begin(event):
		begin_play()
	elif event.is_action_pressed("ui_left"):
		dodge(0)
	elif event.is_action_pressed("ui_right"):
		dodge(1)


## [esc]: he steps out of the place; the game is not kept, and the man is away from the picture again.
func leave() -> void:
	if g.is_empty():
		return
	TRACE.attempt_end("quit", {"lunges": g.lunges}, PUZZLE)
	game.hud.end_instructions()
	_leave_view(func(): game._stand_at(STAND_AFTER))


## As at the start of the level: no game, the man away from the picture.
func reset() -> void:
	if not g.is_empty():
		TRACE.attempt_end("quit", {}, PUZZLE)
	_token += 1
	g = {}
	if _move:
		_move.kill()
		_move = null
	_clear_visuals()


## Debug playtest: the game is won at once.
func debug_complete() -> void:
	if not g.is_empty() and g.playing:
		_win()


func _active() -> bool:
	return not g.is_empty() and game.mode == game.Mode.FIRE63


func _begin() -> void:
	g = {"playing": false, "waiting": true, "flesh": FLESH, "lunges": 0, "lane": 1, "clock": 0.0,
		"next": _gap(1), "phase": "wait", "side": 0, "turned": -1, "strike": -1000.0}
	_go(1)


## The next lash: the flame bends over to `g.side`; he is burnt if he stands on that side.
func _strike() -> void:
	g.phase = "struck"
	g.strike = g.clock
	g.lunges += 1
	g.next += _gap(g.lunges + 1)
	if (g.side < 0) == (g.lane == 0):
		_hurt()


func _hurt() -> void:
	g.flesh -= 1
	TRACE.action(PUZZLE, "burned")
	Sound.play("survival.plop")
	Sound.play("survival.sign_lost")
	var t: Tween = game.avatar.create_tween()
	t.tween_property(game.avatar, "modulate", UI.inked(UI.RED), 0.15)
	t.tween_property(game.avatar, "modulate", Color.WHITE, 0.4)
	if g.flesh <= 0:
		_lose()


## The last flesh sign: the game is lost, and a was-sceptre with it; it begins again. With none left he dies.
func _lose() -> void:
	TRACE.attempt_end("failure", {"lunges": g.lunges}, PUZZLE)
	Sound.play("fail")
	g.playing = false
	game.hud.end_instructions()
	if game._lose_sceptre():
		game.hud.say("Scribe", game._hints.message("survival.fire63_lost"))
		var token := _token
		game.get_tree().create_timer(RESTART).timeout.connect(func():
			if token == _token and not g.is_empty():
				_again())
		return
	var at: Vector2 = game.avatar.position
	var facing: int = game.avatar.facing
	_token += 1
	g = {}
	_clear_visuals(false)         # (the vignette stays open until the level starts over, which mends the figure)
	game.mode = game.Mode.SCENE
	game._die("51", at, facing)


func _again() -> void:
	TRACE.attempt_open(PUZZLE)
	_begin()
	game.hud.set_instructions("Scribe", game._hints.message("survival.fire63"), "minigame", Callable(self, "_active"))


func _win() -> void:
	TRACE.attempt_end("win", {"flesh": g.flesh, "lunges": g.lunges}, PUZZLE)
	game._solved[63] = true
	game.hud.end_instructions()
	game.hud.say("Scribe", game._hints.message("survival.fire63_won"))
	game.hud.flash_success()
	_leave_view(func():
		UI.success_flash(game.figures[FIGURE])
		game._stand_at(STAND_AFTER))


## Ends the game's view: the pictures of the game go, the vignette closes, the picture is shown again (whole
## once the game is won) and `then`.
func _leave_view(then: Callable) -> void:
	_token += 1
	g = {}
	if _move:
		_move.kill()
		_move = null
	_clear_visuals(false)
	game.mode = game.Mode.SCENE
	game.close_arena(func():
		_dress_picture()
		then.call())


func _clear_visuals(whole := true) -> void:
	if whole:
		_dress_picture()
	_fire.visible = false
	for sign in _flesh:
		sign.visible = false
	_drips.clear()
	_layer.queue_redraw()


## The picture outside the game: without the man, his pots in the air, until the game is won; then as drawn.
func _dress_picture() -> void:
	game.figures[FIGURE].visible = game._solved.has(63)
	for part in pieces():
		part.visible = true


## Each frame: the flame (turned to its side, bent over while it lashes), and the flesh over his head.
func _show() -> void:
	if g.is_empty():
		return
	_fire.visible = g.playing
	_fire.modulate = Color.WHITE if g.phase != "warn" else Color.WHITE.lerp(UI.inked(UI.RED), 0.5 + 0.5 * sin(g.clock * 30.0))
	var sign: Sprite2D = game.pieces[FIRE]
	var size := sign.texture.get_size()
	var top := sign.position
	var bend := _bend()
	var turned_right: bool = g.turned > 0      # as drawn its tail hangs to its left
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in BEND_ROWS:
		var t := float(i) / float(BEND_ROWS - 1)   # 0 at the tip, 1 at the foot
		var up := 1.0 - t
		var dx: float = g.side * BEND_REACH * bend * up * up + RIPPLE * bend * up * sin(g.clock * 40.0 + t * 6.0)
		var y := top.y + t * size.y
		points.append(Vector2(top.x + dx, y))
		points.append(Vector2(top.x + size.x + dx, y))
		var v := t * size.y
		var u0 := size.x if turned_right else 0.0
		var u1 := 0.0 if turned_right else size.x
		uvs.append(Vector2(u0, v))
		uvs.append(Vector2(u1, v))
	_fire.polygon = points
	_fire.uv = uvs
	FLESH_SIGNS.place(_flesh, g.flesh, _head())
	_layer.queue_redraw()


## How far the flame is bent over: 0 standing, 1 at the full lash, back to 0 as it stands up again.
func _bend() -> float:
	var t: float = g.clock - g.strike
	if t < 0.0 or t >= LASH + HOLD + RETURN:
		return 0.0
	if t < LASH:
		return t / LASH
	if t < LASH + HOLD:
		return 1.0
	return 1.0 - (t - LASH - HOLD) / RETURN


func _pouring() -> bool:
	return g.get("playing", false) and (g.get("phase", "") == "warn" or g.get("phase", "") == "struck")


## The pot on the fire's side drips; the other pours steady down to the ground.
func _drip(delta: float) -> void:
	var ground: float = game.level.ground
	for d in _drips:
		d.vel += Vector2(0.0, DRIP_FALL * delta)
		d.pos += d.vel * delta
		d.life -= delta
	_drips = _drips.filter(func(d): return d.life > 0.0 and d.pos.y < ground)
	if not _pouring():
		return
	_drip_clock -= delta
	while _drip_clock <= 0.0:
		_drip_clock += DRIP_EVERY
		_drips.append({"pos": _pot_base(_fire_pot()), "vel": Vector2(0.0, 40.0), "life": 1.0})


func _draw_pours() -> void:
	if not _pouring():
		return
	var steady := _pot_base(1 - _fire_pot())
	_layer.draw_line(steady, Vector2(steady.x, game.level.ground), UI.INK, 2.0)
	for d in _drips:
		_layer.draw_circle(d.pos, 1.8, UI.INK)


## The pot on the fire's side of the screen: 0 the left one on the screen, 1 the right one (whichever hand holds it).
func _fire_pot() -> int:
	return 0 if g.side < 0 else 1


## The base of the pot `i` on the screen (0 left, 1 right), in his hands where he stands now (strip px).
func _pot_base(i: int) -> Vector2:
	var mirror := -1.0 if game.avatar.facing > 0 else 1.0   # drawn facing left
	var xs: Array = _pot_offsets.map(func(dx): return game.avatar.position.x + dx * mirror)
	xs.sort()
	return Vector2(xs[i], _pots_y)


## He steps across to his place on side `lane`, facing the way he goes, and turns to face the fire there.
func _go(lane: int) -> void:
	var x := place(lane)
	if absf(x - game.avatar.position.x) > 0.5:
		game.avatar.facing = 1 if x > game.avatar.position.x else -1
	if _move:
		_move.kill()
	_move = game.create_tween()
	_move.tween_property(game.avatar, "position:x", x, DODGE_TIME).set_trans(Tween.TRANS_SINE)
	_move.tween_callback(func(): game.avatar.facing = 1 if lane == 0 else -1)


func _side() -> int:
	if not sides_to_come.is_empty():
		return sides_to_come.pop_front()
	return 1 if randf() < 0.5 else -1


## The gap before lash `n` (from the one before it, or from the start for the first).
func _gap(n: int) -> float:
	return maxf(GAP_FLOOR, FIRST_GAP - GAP_STEP * (n - 1))


## The top of his head, centred (strip px): where the flesh signs stand above.
func _head() -> Vector2:
	return Vector2(game.avatar.position.x, game.avatar.position.y - game.avatar.sprite.texture.get_height())
