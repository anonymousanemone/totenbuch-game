## Spell 63's fire dodge, at the libation man's place. The vignette opens out across the screen as the Dangers
## fights' do (survival.gd `open_arena`), at the walking zoom, so everything keeps its drawn size. The avatar stands
## where the man is drawn, with the two nw-pots of the picture held out before him as the man holds them; the
## heading moves with the caption band and the rest of the picture is covered by the game. The tall
## fire sign flickers, then lunges at him from his left or his right. The pot on the fire's side drips and the other
## pours steady, so the side is seen before the fire lands. [←] [→] step him to the lane on the steady side. A landing
## that reaches him costs a flesh sign (flesh_signs.gd, as Dangers draws his health); with the last one the game is lost
## and a was-sceptre with it, and with none left he dies. Eight lunges win it. [esc] leaves.
## Timings are in the constants below.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const FLESH_SIGNS := preload("res://scripts/survival/flesh_signs.gd")
const PUZZLE := "survival.63"
const FIGURE := "spell63_water"

const FLESH := 3                  ## flesh signs (lives) per game
const BURSTS := 8                 ## lunges to win
const HOME_X := 459.0             ## the libation man's place (strip x): where he stands to begin
const OUTER := Vector2(30.0, 565.0)   ## the vignette: the outer edges of its two double lines (strip x)
const LANES := [309.0, 609.0]     ## the two lanes he steps between, left then right (strip x), 150 px either side of home
const LAND := 90.0                ## a lunge lands this far either side of home (strip px)
const REACH := 120.0              ## a lunge that lands this near him (strip px) burns him
const FIRE_RECT := Rect2(133, 149, 155, 325)   ## the tall fire sign in the picture (px)
const HEAD_RECT := Rect2(0, 0, 482, 113)       ## the heading above the figure, which stays as drawn (px)
const POT_RECTS := [Rect2(320, 210, 27, 35), Rect2(348, 210, 28, 35)]   ## the two bowls, left then right (px)
## The pots' middles from the middle of the top of the man as drawn (his ink runs x 350-470 from y 191 in the
## picture; the pots' middles are at 333.5 and 362, y 227.5): held out before him, mirrored when he turns.
const POTS_AT := [Vector2(-76.5, 36.5), Vector2(-48.0, 36.5)]
const WARN := 1.2                 ## s the fire flickers before each lunge
const FIRST_GAP := 2.5            ## s from the start to the first lunge
const GAP_STEP := 0.1             ## s less between lunges for each one before ...
const GAP_FLOOR := 1.8            ## ... and never less than this
const LUNGE := 0.12               ## s the fire takes to land
const RETURN := 0.35              ## s it takes to draw back
const DODGE_TIME := 0.18          ## s he takes to step to a lane
const DRIP_EVERY := 0.12          ## s between drips from the pot on the fire's side
const DRIP_FALL := 500.0          ## px/s² the drips fall at
const RESTART := 1.6              ## s after a lost game (a sceptre taken) before it begins again

var game
var g := {}                       ## the game being played (empty when none)
var sides_to_come: Array = []     ## the next lunge sides (-1 left, 1 right) to use before random ones (tests)
var _token := 0                   ## bumped when a game ends: a timer of an older game does nothing
var _fire: Sprite2D
var _pots: Array[Sprite2D] = []
var _flesh: Array[Sprite2D] = []
var _layer: Node2D                ## the pours, drawn over the figures
var _drips: Array = []            ## {pos, vel, life} off the fire-side pot
var _drip_clock := 0.0
var _move: Tween


func _init(level) -> void:
	game = level


func setup() -> void:
	var figure: Sprite2D = game.figures[FIGURE]
	_fire = Sprite2D.new()
	_fire.texture = figure.texture
	_fire.centered = false
	_fire.region_enabled = true
	_fire.region_rect = FIRE_RECT
	_fire.z_index = 1
	_fire.visible = false
	game.add_child(_fire)
	for rect in POT_RECTS:
		var pot := Sprite2D.new()
		pot.texture = figure.texture
		pot.centered = false
		pot.region_enabled = true
		pot.region_rect = rect
		pot.z_index = 1
		pot.visible = false
		game.add_child(pot)
		_pots.append(pot)
	_layer = Node2D.new()
	_layer.z_index = 1
	_layer.draw.connect(_draw_pours)
	game.add_child(_layer)
	_flesh = FLESH_SIGNS.make(game, FLESH, 10)


## He takes his place (the walk has brought him there) and the game begins; the view moves once to frame it.
func start() -> void:
	if not g.is_empty() or game.mode != game.Mode.WALK or game._solved.has(63):
		return
	TRACE.attempt_open(PUZZLE)
	game.mode = game.Mode.FIRE63
	game._set_hover("")
	game.avatar.keys = false
	game.avatar.stop()
	game.avatar.upturn = 1.0
	var figure: Sprite2D = game.figures[FIGURE]
	figure.region_enabled = true
	figure.region_rect = HEAD_RECT
	game.open_arena(OUTER, [figure.get_parent()], [figure])
	_begin()
	TRACE.attempt_live(PUZZLE)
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
			"warn":
				if g.clock >= g.next:
					_strike()
			"struck":
				if g.clock >= g.strike + LUNGE + RETURN:
					if g.lunges >= BURSTS:
						_win()
						return
					g.phase = "wait"
	_drip(delta)
	_show()


## [←] or [→]: he steps to the lane on that side of the place (not again into the lane he is in).
func dodge(lane: int) -> void:
	if g.is_empty() or not g.playing or g.lane == lane:
		return
	g.lane = lane
	TRACE.action(PUZZLE, "dodge_left" if lane == 0 else "dodge_right")
	_go(LANES[lane])


func input(event: InputEvent) -> void:
	if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
		leave()
	elif event.is_action_pressed("ui_left"):
		dodge(0)
	elif event.is_action_pressed("ui_right"):
		dodge(1)


## [esc]: he steps out of the place; the game is not kept.
func leave() -> void:
	if g.is_empty():
		return
	TRACE.attempt_end("quit", {"lunges": g.lunges}, PUZZLE)
	game.hud.end_instructions()
	var at: float = g.at
	_leave_view(func(): game._stand_at(at))


## As at the start of the level: no game, the figure whole.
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
	g = {"playing": true, "flesh": FLESH, "lunges": 0, "lane": -1, "at": HOME_X, "clock": 0.0,
		"next": _gap(1), "phase": "wait", "side": 0, "strike": -1000.0}
	_go(HOME_X)


## The next lunge: the fire flickers and the pots tell its side; it lands `LAND` px either side of his place.
func _strike() -> void:
	g.phase = "struck"
	g.strike = g.clock
	g.lunges += 1
	g.next += _gap(g.lunges + 1)
	if absf(g.at - (HOME_X + g.side * LAND)) < REACH:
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
	TRACE.attempt_live(PUZZLE)
	game.hud.set_instructions("Scribe", game._hints.message("survival.fire63"), "minigame", Callable(self, "_active"))


func _win() -> void:
	TRACE.attempt_end("win", {"flesh": g.flesh, "lunges": g.lunges}, PUZZLE)
	game._solved[63] = true
	game.hud.end_instructions()
	var at: float = g.at
	game.hud.say("Scribe", game._hints.message("survival.fire63_won"))
	game.hud.flash_success()
	_leave_view(func():
		UI.success_flash(game.figures[FIGURE])
		game._stand_at(at))


## Ends the game's view: the pictures of the game go, the vignette closes, the figure is whole again and `then`.
func _leave_view(then: Callable) -> void:
	_token += 1
	g = {}
	if _move:
		_move.kill()
		_move = null
	_clear_visuals(false)
	game.mode = game.Mode.SCENE
	game.close_arena(func():
		(game.figures[FIGURE] as Sprite2D).region_enabled = false
		then.call())


func _clear_visuals(whole := true) -> void:
	if whole:
		(game.figures[FIGURE] as Sprite2D).region_enabled = false
	_fire.visible = false
	for pot in _pots:
		pot.visible = false
	for sign in _flesh:
		sign.visible = false
	_drips.clear()
	_layer.queue_redraw()


## Each frame: the fire's place (out to the landing and back), the pots at his hands, the flesh over his head.
func _show() -> void:
	if g.is_empty():
		return
	_fire.visible = g.playing
	var figure: Sprite2D = game.figures[FIGURE]
	var rest := figure.position + FIRE_RECT.position
	var land := Vector2(HOME_X + g.side * LAND - FIRE_RECT.size.x / 2.0, rest.y)
	_fire.position = rest.lerp(land, _fire_share())
	_fire.modulate = Color.WHITE if g.phase != "warn" else Color.WHITE.lerp(UI.inked(UI.RED), 0.5 + 0.5 * sin(g.clock * 30.0))
	var head := _head()
	var facing: int = game.avatar.facing
	for i in _pots.size():
		var size: Vector2 = POT_RECTS[i].size
		var off: Vector2 = POTS_AT[i]
		var centre := head + Vector2(off.x * -facing, off.y)
		_pots[i].position = centre - size / 2.0
		_pots[i].flip_h = facing > 0
		_pots[i].visible = g.playing
	FLESH_SIGNS.place(_flesh, g.flesh, head)
	_layer.queue_redraw()


## How far the fire has come out towards him: 0 at rest, 1 when it lands, back to 0 as it draws back.
func _fire_share() -> float:
	var t: float = g.clock - g.strike
	if t < 0.0 or t >= LUNGE + RETURN:
		return 0.0
	if t < LUNGE:
		return t / LUNGE
	return 1.0 - (t - LUNGE) / RETURN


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


func _fire_pot() -> int:
	return 0 if g.side < 0 else 1


func _pot_base(i: int) -> Vector2:
	var pot := _pots[i]
	return pot.position + Vector2(POT_RECTS[i].size.x / 2.0, POT_RECTS[i].size.y)


## He steps to `x`: the lane he is in is kept at once, the picture follows (and he faces the way he goes).
func _go(x: float) -> void:
	g.at = x
	if absf(x - game.avatar.position.x) > 0.5:
		game.avatar.facing = 1 if x > game.avatar.position.x else -1
	if _move:
		_move.kill()
	_move = game.create_tween()
	_move.tween_property(game.avatar, "position:x", x, DODGE_TIME).set_trans(Tween.TRANS_SINE)


func _side() -> int:
	if not sides_to_come.is_empty():
		return sides_to_come.pop_front()
	return 1 if randf() < 0.5 else -1


## The gap before lunge `n` (from the one before it, or from the start for the first).
func _gap(n: int) -> float:
	return maxf(GAP_FLOOR, FIRST_GAP - GAP_STEP * (n - 1))


## The top of his head, centred (strip px): where the flesh signs stand above.
func _head() -> Vector2:
	return Vector2(game.avatar.position.x, game.avatar.position.y - game.avatar.sprite.texture.get_height())
