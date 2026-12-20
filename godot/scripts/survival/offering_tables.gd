## Spells 52 and 53: the seated man at his altar. In 52 excrement falls and he keeps it off the loaves
## with his hand; in 53 loaves and excrement fall and he catches the loaves in his cup, and each flies
## to its drawn place on the table. [←] [→] move his hand along a level line: the arm bends and
## stretches at the elbow (the hand of 53 stays level), and once it is straight he leans in and his
## torso stretches a little (lean.gdshader). Excrement on the loaves (52) or in the cup (53) costs a
## flesh sign; with the last one the game is lost and a was-sceptre with it, and with none left he dies.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const LEAN := preload("res://scripts/survival/lean.gdshader")
const FLESH_SIGNS := preload("res://scripts/survival/flesh_signs.gd")
const FLESH := 3                 ## flesh signs (lives) per game
const FALL_SPEED := 160.0        ## strip px/s
const FALL_EVERY := 1.2          ## s between pieces
const LOAF_REST := 0.15          ## 53: s a caught part stays on the cup before it falls to its place
const LOAF_GRAVITY := 1800.0     ## 53: strip px/s² it falls at
const FALL_FROM := 190.0         ## strip y they start from (the top of the picture band)
const COVER_NEED := 8            ## 52: pieces kept off the loaves to finish
const FILTH_SHARE := 0.2         ## 53: share of excrement among what falls ...
const FILTH_STEP := 0.1          ## ... raised by this for each part that drops past him
const HAND_SPEED := 150.0        ## 52: strip px/s his hand moves along its line
const HAND_SPEED_53 := 260.0     ## 53: the same, faster (the cup chases loaves that fall from anywhere in reach)
const RETRACT := 50.0            ## his hand comes in this far from where it is drawn (strip px)
const LEAN_MAX := 0.4            ## rad he leans at most ...
const STRETCH_MAX := 14.0        ## ... and his torso stretches (strip px), once his arm is straight
const ARM_HALF := 7.0            ## 52: half the hand's thickness that keeps a piece off
const WRIST_HALF := 4.0           ## 52: half the hand's thickness where it meets the wrist; it widens to ARM_HALF at the tip
const WRIST_TRIM := 14.0          ## 52: the keep-off area starts this far in from the wrist end of the hand (strip px), where the drawn hand begins
const TIP_TRIM := 10.5            ## 52: and stops this far short of the tip, so a piece's centre is stopped 7.7 px past the fingertip
const HAND_LEN := 36.0           ## 52: the hand, the hooked end of the forearm up to the tip (strip px); the rest of the arm keeps nothing off
const THIGH := Vector2(1.0, 0.12)  ## along his lap, from the hip
## 53: what is heaped on the table, in the order it is caught (from the bottom up)
const PARTS := ["spell53_loaf1", "spell53_loaf2", "spell53_loaf3", "spell53_loaf4", "spell53_loaf5",
	"spell53_loaf6", "spell53_loaf7", "spell53_whisp1", "spell53_whisp2", "spell53_whisp3",
	"spell53_whisp4", "spell53_whisp5"]

var game
var rigs := {}                   ## 52, 53 -> the arm's nodes and its pose as drawn
var _seat_transition: Tween
var g := {}                      ## the game being played (empty when none)
var _filth_tex: Texture2D          ## the excrement sign as white ink, tinted red
var _flesh: Array[Sprite2D] = []   ## the flesh signs over his head, as every minigame draws them (flesh_signs.gd)


func _init(level) -> void:
	game = level


func setup() -> void:
	for sp in [52, 53]:
		var root: Node2D = game.get_node("Figures/Spell%d" % sp)
		var r := {"sp": sp, "root": root, "hips": root.get_node("Hips"), "chest": root.get_node("Hips/Chest"),
			"shoulder": root.get_node("Hips/Chest/Shoulder"), "elbow": root.get_node("Hips/Chest/Shoulder/Elbow"),
			"body": game.figures["spell%d_seated_man" % sp], "head": game.pieces["spell%d_head" % sp]}
		r.eff = r.elbow.get_node("Tip") if sp == 52 else r.elbow.get_node("Wrist")
		r.wrist = r.elbow.get_node_or_null("Wrist")
		r.H = r.hips.global_position
		r.S0 = r.shoulder.global_position
		r.E0 = r.elbow.global_position
		r.T0 = r.eff.global_position
		r.L1 = r.S0.distance_to(r.E0)
		r.L2 = r.E0.distance_to(r.T0)
		r.a1 = (r.E0 - r.S0).angle()
		r.a2 = (r.T0 - r.E0).angle()
		r.bend = signf(wrapf(r.a1 - (r.T0 - r.S0).angle(), -PI, PI))
		r.spine = (r.S0 - r.H).normalized()
		r.head_at = r.head.position
		var S1: Vector2 = _shoulder_at(r, 1.0)
		var reach: float = (r.L1 + r.L2) * 0.999
		r.x_min = r.T0.x - RETRACT
		r.x_max = S1.x + sqrt(maxf(0.0, reach * reach - (r.T0.y - S1.y) * (r.T0.y - S1.y)))
		var mat := ShaderMaterial.new()
		mat.shader = LEAN
		var body: Sprite2D = r.body
		mat.set_shader_parameter("hip", r.H - body.global_position)
		mat.set_shader_parameter("thigh", THIGH.normalized())
		mat.set_shader_parameter("spine", r.spine)
		mat.set_shader_parameter("spine_len", r.S0.distance_to(r.H))
		r.mat = mat
		rigs[sp] = r
	# 52: where excrement lands on the loaves, as far as his hand can keep it off
	var altar: Dictionary = game.level.pieces.spell52_altar
	var reach: float = rigs[52].x_max + ARM_HALF - TIP_TRIM + _filth_radius()
	rigs[52].loaves = Vector2(altar.x + 8.0, minf(altar.x + altar.w - 8.0, reach))
	rigs[52].loaves_top = float(altar.y) + 4.0
	_filth_tex = _white_ink(game.pieces.spell52_excrement.texture)
	_flesh = FLESH_SIGNS.make(game, FLESH, 6)


## A sign as white ink (its darkness as alpha), to be tinted.
static func _white_ink(tex: Texture2D) -> Texture2D:
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(1, 1, 1, c.a * (1.0 - c.get_luminance())))
	return ImageTexture.create_from_image(img)


## As at the start of the level: the chairs empty, 53's table bare (or as drawn once solved).
func reset() -> void:
	_stop_seat_transition()
	_clear_falling()
	g = {}
	for f in _flesh:
		f.visible = false
	for sp in rigs:
		var r: Dictionary = rigs[sp]
		var shown: bool = game._solved.has(sp)
		r.body.material = r.mat
		for n in [r.body, r.hips]:
			n.visible = shown
			n.modulate = Color.WHITE
		for s in r.hips.find_children("*", "Sprite2D", true, false):
			s.material = null
			s.modulate = Color.WHITE
		r.head.position = r.head_at
		r.head.rotation = 0.0
		pose(r, r.T0.x)
	for key in PARTS:
		game.pieces[key].visible = game._solved.has(53)
		game.pieces[key].modulate = Color.WHITE


# ---------------------------------------------------------------- the arm

## His shoulder (strip px) when he leans in and stretches by share `u`.
func _shoulder_at(r: Dictionary, u: float) -> Vector2:
	return r.H + (r.S0 - r.H + r.spine * STRETCH_MAX * u).rotated(LEAN_MAX * u)


## His hand (52: fingertip; 53: wrist) at `x` on its level line: lean in only as far as the arm needs.
func pose(r: Dictionary, x: float) -> void:
	var T := Vector2(clampf(x, r.x_min, r.x_max), r.T0.y)
	var reach: float = (r.L1 + r.L2) * 0.999
	var u := 0.0
	if T.distance_to(_shoulder_at(r, 0.0)) > reach:
		var lo := 0.0
		var hi := 1.0
		for i in 14:
			var mid := (lo + hi) / 2.0
			if T.distance_to(_shoulder_at(r, mid)) > reach:
				lo = mid
			else:
				hi = mid
		u = hi
	r.u = u
	var lean := LEAN_MAX * u
	r.hips.rotation = lean
	r.chest.position = r.spine * STRETCH_MAX * u
	r.mat.set_shader_parameter("lean", lean)
	r.mat.set_shader_parameter("stretch", STRETCH_MAX * u)
	var S := _shoulder_at(r, u)
	var d := T - S
	var dl := clampf(d.length(), absf(r.L1 - r.L2) + 0.01, reach)
	var a := acos(clampf((r.L1 * r.L1 + dl * dl - r.L2 * r.L2) / (2.0 * r.L1 * dl), -1.0, 1.0))
	var e_ang: float = d.angle() + r.bend * a
	var E: Vector2 = S + Vector2.from_angle(e_ang) * r.L1
	var g1: float = e_ang - r.a1
	var g2: float = (T - E).angle() - r.a2
	r.shoulder.rotation = g1 - lean
	r.elbow.rotation = g2 - g1
	if r.wrist:
		r.wrist.rotation = -g2           # his hand, and the cup in it, stay level
	r.x = T.x


# ---------------------------------------------------------------- playing

## He takes his seat (the avatar fades into the seated man) and the game begins.
func start(sp: int) -> void:
	TRACE.attempt_open(_puzzle(sp))
	var r: Dictionary = rigs[sp]
	game.mode = game.Mode.TABLE
	game._set_hover("")        # the seat's glow does not stay on through the game
	game.avatar.keys = false
	game.avatar.stop()
	game._place_at_stand(sp)
	g = {"sp": sp, "playing": false}
	game.widen.open(sp)
	pose(r, r.T0.x)
	_seat_transition = game.create_tween()
	_seat_transition.tween_property(game.avatar, "modulate:a", 0.0, 0.4)
	for n in [r.body, r.hips]:
		n.visible = true
		n.modulate.a = 0.0
		_seat_transition.parallel().tween_property(n, "modulate:a", 1.0, 0.4)
	_seat_transition.tween_callback(func():
		game.avatar.visible = false
		_begin(sp))
	game.hud.say_instructions("Scribe", _instructions(sp), "minigame", _in_play.bind(sp))


func _puzzle(sp: int) -> String:
	return "survival.%d" % sp


func _instructions(sp: int) -> String:
	return game._hints.text(_puzzle(sp), "instructions")


func _in_play(sp: int) -> bool:
	return not g.is_empty() and g.sp == sp and game.mode == game.Mode.TABLE


## A fresh game at the seat: all flesh signs, nothing falling, 53's table bare. It waits for [enter] (`begin_play`).
func _begin(sp: int) -> void:
	_clear_falling()
	g = {"sp": sp, "playing": false, "waiting": true, "flesh": FLESH, "timer": 0.5, "blocked": 0, "missed": 0, "placed": []}
	if sp == 53:
		for key in PARTS:
			game.pieces[key].visible = false
	_place_flesh()


## [enter]: the pieces begin to fall.
func begin_play() -> void:
	if g.is_empty() or not g.get("waiting", false):
		return
	g.waiting = false
	g.playing = true
	Sound.play("minigame.begin")
	TRACE.attempt_live(_puzzle(g.sp))


func process(delta: float) -> void:
	if g.is_empty():
		return
	var r: Dictionary = rigs[g.sp]
	if g.playing:
		var axis := Input.get_axis("game_left", "game_right")
		if axis != 0.0 and axis != g.get("trace_axis", 0.0):
			TRACE.action(_puzzle(g.sp), "move_hand")
		g.trace_axis = axis
		pose(r, r.x + axis * (HAND_SPEED if g.sp == 52 else HAND_SPEED_53) * delta)
		g.timer -= delta
		if g.timer <= 0.0 and _wants_more():
			g.timer = FALL_EVERY
			_drop()
	_fall(delta)
	_land(delta)
	_place_flesh()
	if g.playing and _done() and g.falling_count == 0 and _landing().is_empty():
		_win()


func _wants_more() -> bool:
	if g.sp == 52:
		return g.blocked + _falling().size() < COVER_NEED
	return g.placed.size() < PARTS.size()


func _done() -> bool:
	return g.blocked >= COVER_NEED if g.sp == 52 else g.placed.size() == PARTS.size()


func _falling() -> Array:
	return g.get("falling", [])


## 53: parts caught in the cup, resting on it or falling to their place (they count as caught).
func _landing() -> Array:
	return g.get("landing", [])


## One more piece falls: 52 only excrement, over the loaves; 53 excrement or the next part still
## wanted, within reach of his cup.
func _drop() -> void:
	var r: Dictionary = rigs[g.sp]
	var kind := "filth"
	var x: float
	if g.sp == 52:
		x = randf_range(r.loaves.x, r.loaves.y)
	else:
		var falling: Array = _falling().map(func(f): return f.kind)
		var wanted: Array = PARTS.filter(func(k): return not k in g.placed and not k in falling)
		if not wanted.is_empty() and randf() >= FILTH_SHARE + FILTH_STEP * g.missed:
			kind = wanted[0]
		var cup := _cup_offset(r)
		x = randf_range(r.x_min, r.x_max) + cup
	var s := Sprite2D.new()
	s.texture = game.pieces[kind].texture if kind != "filth" else _filth_tex
	s.position = Vector2(x, FALL_FROM)
	s.z_index = 3
	if kind == "filth":
		s.modulate = UI.RED
	game.get_node("Figures/Spell%d" % g.sp).add_child(s)
	if not g.has("falling"):
		g.falling = []
	g.falling.append({"sprite": s, "kind": kind, "done": false})


## 53: from his wrist to the middle of his cup, along x.
func _cup_offset(r: Dictionary) -> float:
	var hand: Sprite2D = game.pieces.spell53_hand
	return (hand.global_position.x + hand.texture.get_width() / 2.0) - r.eff.global_position.x


func _fall(delta: float) -> void:
	var r: Dictionary = rigs[g.sp]
	var count := 0
	for f in _falling().duplicate():
		if f.done:
			g.falling.erase(f)      # its sprite fades out on its own
			continue
		count += 1
		var s: Sprite2D = f.sprite
		s.position.y += FALL_SPEED * delta
		var half := s.texture.get_size() / 2.0
		if g.sp == 52:
			var c := s.global_position
			var E: Vector2 = r.elbow.global_position
			var T: Vector2 = r.eff.global_position
			var pr := _filth_radius()
			if g.playing and hand_gap(c, T + (E - T).normalized() * minf(HAND_LEN, E.distance_to(T)), T) < pr:
				f.done = true
				g.blocked += 1
				_fade(f, 0.25)
			elif s.position.y + half.y >= r.loaves_top:
				f.done = true
				_fade(f, 0.8)
				_hurt()
		else:
			var hand: Sprite2D = game.pieces.spell53_hand
			var cup := Rect2(hand.global_position, hand.texture.get_size()).grow(4.0)
			var bottom := s.global_position + Vector2(0.0, half.y)
			if g.playing and cup.has_point(bottom):
				f.done = true
				if f.kind == "filth":
					_fade(f, 0.6)
					_hurt()
				else:
					_place(f)
			elif s.position.y - half.y > float(game.level.ground):
				f.done = true
				if f.kind != "filth":
					g.missed += 1
				_fade(f, 0.2)
	g.falling_count = count


## How near the arm a piece of excrement must come to be kept off (besides ARM_HALF).
func _filth_radius() -> float:
	var size: Vector2 = game.pieces.spell52_excrement.texture.get_size()
	return minf(size.x, size.y) / 2.0 * 0.8


## How far `p` is outside the hand, which runs from the wrist `a` to the tip `b`, less WRIST_TRIM at the wrist end and
## TIP_TRIM at the tip end: as thick as ARM_HALF at the tip, narrowing to WRIST_HALF at the wrist. Negative inside it.
static func hand_gap(p: Vector2, a: Vector2, b: Vector2) -> float:
	var dir := (b - a).normalized()
	var from := a + dir * WRIST_TRIM
	var ab := (b - dir * TIP_TRIM) - from
	var t := clampf((p - from).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return p.distance_to(from + ab * t) - lerpf(WRIST_HALF, ARM_HALF, t)


static func _to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## 53: a caught part lands on the cup and rests there a moment (moving with it), then falls to its drawn
## place on the table (_land).
func _place(f: Dictionary) -> void:
	Sound.play("survival.catch")
	var cup: Sprite2D = game.pieces.spell53_hand
	g.placed.append(f.kind)
	if not g.has("landing"):
		g.landing = []
	g.landing.append({"sprite": f.sprite, "kind": f.kind, "rest": LOAF_REST, "cup_x": cup.global_position.x, "vy": 0.0, "from": Vector2.ZERO})


func _land(delta: float) -> void:
	var cup: Sprite2D = game.pieces.spell53_hand
	for f in _landing().duplicate():
		var s: Sprite2D = f.sprite
		if f.rest > 0.0:
			s.global_position.x += cup.global_position.x - f.cup_x
			f.cup_x = cup.global_position.x
			f.rest -= delta
			if f.rest <= 0.0:
				f.from = s.global_position
			continue
		var piece: Sprite2D = game.pieces[f.kind]
		var to := piece.global_position + piece.texture.get_size() / 2.0
		f.vy += LOAF_GRAVITY * delta
		s.global_position.y += f.vy * delta
		var share := 1.0 if to.y <= f.from.y else clampf((s.global_position.y - f.from.y) / (to.y - f.from.y), 0.0, 1.0)
		s.global_position.x = lerpf(f.from.x, to.x, share)
		if s.global_position.y >= to.y:
			piece.visible = true
			piece.modulate = Color.WHITE
			s.queue_free()
			g.landing.erase(f)


func _fade(f: Dictionary, after: float) -> void:
	var s: Sprite2D = f.sprite
	var t: Tween = s.create_tween()
	t.tween_interval(after)
	t.tween_property(s, "modulate:a", 0.0, 0.3)
	t.tween_callback(s.queue_free)


func _clear_falling() -> void:
	for f in _falling() + _landing():
		if is_instance_valid(f.sprite):
			f.sprite.queue_free()
	if not g.is_empty():
		g.falling = []
		g.landing = []
		g.falling_count = 0


# ---------------------------------------------------------------- flesh, losing, winning

func _hurt() -> void:
	if not g.playing:
		return
	g.flesh -= 1
	Sound.play("survival.plop")
	Sound.play("survival.sign_lost")
	var r: Dictionary = rigs[g.sp]
	var t: Tween = r.body.create_tween()
	t.tween_property(r.body, "modulate", UI.inked(UI.RED), 0.15)
	t.tween_property(r.body, "modulate", Color.WHITE, 0.4)
	_place_flesh()
	if g.flesh <= 0:
		_lose()


## Above his head, one sign for each flesh left, the rest closed up.
func _place_flesh() -> void:
	if game.mode != game.Mode.TABLE:       # won, dead or left: the signs stay gone
		return
	var n := int(g.get("flesh", 0)) if not g.is_empty() else 0
	var head: Sprite2D = rigs[g.sp].head if not g.is_empty() else null
	var top := Vector2.ZERO if head == null else head.global_position + Vector2(head.texture.get_width() / 2.0, 0.0)
	FLESH_SIGNS.place(_flesh, n, top)


## The last flesh sign: the game is lost, and a was-sceptre with it; he stands up from the table and the game can be entered
## again. With none left he dies at his seat.
func _lose() -> void:
	Sound.play("fail")
	game.hud.end_instructions()
	g.playing = false
	var sp: int = g.sp
	for f in _falling():
		if not f.done:
			f.done = true
			_fade(f, 0.0)
	if game._lose_sceptre():
		game.hud.say("Scribe", game._hints.text(_puzzle(sp), "feedback", "table_lost"))
		leave("failure")
	else:
		_trace_end("failure")
		_die(sp)


## His head falls from his shoulders, excrement rains down, and he crumbles; then back to the start.
func _die(sp: int) -> void:
	_trace_end("failure")
	var r: Dictionary = rigs[sp]
	game.mode = game.Mode.SCENE
	for f in _flesh:
		f.visible = false
	var run: int = game._run
	var t: Tween = game.create_tween()
	t.tween_property(r.head, "position:y", r.head.position.y + 60.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(r.head, "rotation", -1.4, 0.5)
	t.tween_callback(func(): Sound.play("survival.head_drop"))
	t.tween_callback(func():
		for i in 10:
			g.timer = 0.0
			_drop()
			g.falling[-1].sprite.position.y -= i * 40.0)
	t.tween_interval(0.8)
	t.tween_callback(func():
		for s in [r.body] + r.hips.find_children("*", "Sprite2D", true, false):
			game._crumble(s))
	t.tween_interval(1.9)
	t.tween_callback(func():
		if run != game._run:
			return
		game.hud.say("Scribe", game._hints.message("survival.died"))
		game._after_death())


## Done: nothing more falls; his hand goes back to where it is drawn and he stands up beside his
## chair. The seated man stays, as drawn.
func _win() -> void:
	_trace_end("win")
	game.hud.end_instructions()
	var sp: int = g.sp
	var r: Dictionary = rigs[sp]
	g.playing = false
	game._solved[sp] = true
	game.mode = game.Mode.SCENE
	for f in _flesh:
		f.visible = false
	var run: int = game._run
	var t: Tween = game.create_tween()
	t.tween_method(func(x: float): pose(r, x), r.x, r.T0.x, 0.4)
	t.tween_callback(func():
		UI.success_flash(game.pieces["spell52_altar" if sp == 52 else "spell53_offering_table"])
		UI.success_flash(game.pieces["spell%d_chair" % sp])
		if sp == 53:       # the loaves and the rest heaped on it glow with the table
			for key in PARTS:
				UI.success_flash(game.pieces[key])
		g = {}
		game.hud.say("Scribe", game._hints.text(_puzzle(sp), "success"))
		game.hud.flash_success())
	t.tween_interval(game.GLOW_WAIT)       # the seat and the table glow green, then he is back
	t.tween_callback(func():
		if run == game._run:
			_stand_up(sp, func():
				if sp == 53 and run == game._run:       # the loaves heaped on the altar give him a sail (52 gives none), once he is there
					game.breaths.give_sail_from_above(game.pieces.breath_loc1.texture)))


## Debug playtest: the game of spell `sp` is won at once, once he is seated and the game is waiting or running.
func debug_complete(sp: int) -> void:
	if g.is_empty() or g.sp != sp:
		return
	begin_play()
	if g.get("playing", false):
		_win()


## [esc], or a lost game: he gets up; the game is not kept.
func leave(outcome := "quit") -> void:
	if g.is_empty():
		return
	_trace_end(outcome)
	_stop_seat_transition()
	game.hud.end_instructions()
	var sp: int = g.sp
	var r: Dictionary = rigs[sp]
	g.playing = false
	_clear_falling()
	g = {}
	for f in _flesh:
		f.visible = false
	game.mode = game.Mode.SCENE
	pose(r, r.T0.x)
	_seat_transition = game.create_tween()
	for n in [r.body, r.hips]:
		_seat_transition.parallel().tween_property(n, "modulate:a", 0.0, 0.3)
	_seat_transition.tween_callback(func():
		r.body.visible = false
		r.hips.visible = false
		if sp == 53:
			for key in PARTS:
				game.pieces[key].visible = false
		_stand_up(sp))


func _trace_end(outcome: String) -> void:
	TRACE.attempt_end(outcome, {
		"blocked": g.get("blocked", 0),
		"missed": g.get("missed", 0),
		"placed": g.get("placed", []).size(),
	}, _puzzle(g.sp))


func _stop_seat_transition() -> void:
	if _seat_transition:
		_seat_transition.kill()
		_seat_transition = null


func _stand_up(sp: int, then := Callable()) -> void:
	game.widen.close()
	game._stand_at(sp, then)
