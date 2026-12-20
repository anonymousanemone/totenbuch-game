## The goose-bearer beside the lector (Offerings, plate V): how he shows his feelings.
##
## While his arms are empty (offering_table.gd: bearer ""), he cries: now and then ink tear drops fly
## from his eye to both sides and fall, like the water priest's drops (pour_water.gd), and now and then
## he sobs, a slight squash. He never moves his arm. When his goose is back he squashes and stretches
## for joy (joy()). Every squash is about his planted feet, and ends as drawn. His cry (the sound) is heard
## only while the player is at the offering table or he is on screen.
class_name GooseBearer
extends Node2D

const INK := UI.INK
const EYE := Vector2(77, 22)              ## his eye, in his drawing (goose_bearer.png) px
const TEAR_EVERY := Vector2(0.5, 1.1)     ## s between bursts of tears, at random between these
const CRY_EVERY := Vector2(10.0, 16.0)     ## s between his cries (the sound is 1.2 s long), at random between these: a guess, "now and then"
const TEARS := Vector2i(1, 2)             ## drops to each side in a burst
const TEAR_OUT := Vector2(40.0, 90.0)     ## strip px/s a drop flies out sideways ...
const TEAR_UP := Vector2(60.0, 110.0)     ## ... and up
const TEAR_LIFE := 0.6                    ## s a drop lasts
const TEAR_SIZE := 2.2                    ## its radius (strip px), as the water priest's falling drops
const GRAVITY := PourWater.GRAVITY
const SOB_CHANCE := 0.35                  ## the share of bursts with a sob
const SOB := [Vector2(1.02, 0.96), Vector2.ONE]   ## the sob: (x, y) scale about his feet, a key every SOB_STEP s
const SOB_STEP := 0.09
## The joy: (x, y) scale about his feet, a key every JOY_STEP s, ending as drawn.
const JOY := [Vector2(1.04, 0.93), Vector2(1.07, 0.88), Vector2(0.96, 1.07), Vector2(0.98, 1.03), Vector2(1.02, 0.97), Vector2.ONE]
const JOY_STEP := 0.07

var at_table := Callable()    ## set by the level: true while the player is at the offering table
var crying := false           ## his arms are empty: tears and sobs
var _cry_next := 0.0          ## s until his next cry (its sound, with the tears)
var squash: Tween             ## the sob or the joy playing now
var rng := RandomNumberGenerator.new()
var _man: Sprite2D
var _clothes: Sprite2D        ## shown over him while his arms are empty: squashes with him
var _offerings: OfferingTable
var _drops: Array = []        ## {pos, vel, life}
var _next := 0.0              ## s to the next burst


func setup(man: Sprite2D, clothes: Sprite2D, offerings: OfferingTable) -> void:
	_man = man
	_clothes = clothes
	_offerings = offerings
	rng.randomize()


func _process(delta: float) -> void:
	var now := _offerings != null and _offerings.bearer == ""
	if now != crying:
		crying = now
		_next = rng.randf_range(0.1, TEAR_EVERY.x)
		_cry_next = rng.randf_range(0.5, CRY_EVERY.x)
	if crying:
		_next -= delta
		if _next <= 0.0:
			_burst()
			_next = rng.randf_range(TEAR_EVERY.x, TEAR_EVERY.y)
		_cry_next -= delta
		if _cry_next <= 0.0:
			if _heard():
				Sound.play("procession.goose.cry")
			_cry_next = rng.randf_range(CRY_EVERY.x, CRY_EVERY.y)
	for d in _drops:
		d.vel.y += GRAVITY * delta
		d.pos += d.vel * delta
		d.life -= delta
	_drops = _drops.filter(func(d): return d.life > 0.0)
	queue_redraw()


## His cry is heard at the offering table, or while his drawing is on screen.
func _heard() -> bool:
	return (at_table.is_valid() and at_table.call()) or _on_screen()


func _on_screen() -> bool:
	var world := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	return world.intersects(_man.global_transform * _man.get_rect())


## Tears to both sides, and sometimes a sob.
func _burst() -> void:
	var eye := _man.global_position + EYE
	for side in [-1.0, 1.0]:
		for i in rng.randi_range(TEARS.x, TEARS.y):
			_drops.append({"pos": eye + Vector2(side * 2.0, 1.0),
				"vel": Vector2(side * rng.randf_range(TEAR_OUT.x, TEAR_OUT.y), -rng.randf_range(TEAR_UP.x, TEAR_UP.y)),
				"life": TEAR_LIFE})
	if rng.randf() < SOB_CHANCE and not (squash and squash.is_running()):
		_squash([_man, _clothes], SOB, SOB_STEP)


## His goose is back: he and it squash and stretch for joy.
func joy(goose: Sprite2D) -> void:
	_squash([_man, goose], JOY, JOY_STEP)


## Squash `parts` together about his feet through `keys`, one every `step` s.
func _squash(parts: Array, keys: Array, step: float) -> void:
	stop()
	var feet := _man.global_position + Vector2(_man.texture.get_width() / 2.0, _man.texture.get_height())
	var at := {}
	for sprite: Sprite2D in parts:
		at[sprite] = sprite.global_position
	var scale_to := func(s: Vector2) -> void:
		for sprite: Sprite2D in at:
			sprite.scale = s
			sprite.global_position = feet + (at[sprite] - feet) * s
	squash = create_tween()
	var from := Vector2.ONE
	for s: Vector2 in keys:
		squash.tween_method(scale_to, from, s, step)
		from = s


## Any squash ends at once, everything as drawn.
func stop() -> void:
	if squash and squash.is_valid():
		squash.custom_step(1e6)
		squash.kill()


func _draw() -> void:
	for d in _drops:
		draw_circle(d.pos - global_position, TEAR_SIZE, Color(INK, clampf(d.life * 3.0, 0.0, 0.85)))
