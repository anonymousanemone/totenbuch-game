## The deceased, cut from the head of plate I. Walks along the ground line toward a target
## (click) or under keyboard control, and calls back on arrival.
extends Node2D

signal bumped  ## pushed against the left limit with the keyboard

var speed := 330.0          ## world px per second
var bob_height := 5.0
const BOB_RATE := 9.0
const SPRINT_MULTIPLIER := 1.75
const SPRINT_TAP_MS := 250

var keys := true:           ## off while the level walks you somewhere itself
	set(value):
		keys = value
		if not keys:
			_reset_sprint()
var min_x := 0.0
var max_x := 1.0e9
var facing := -1            ## -1 = left (direction of the procession), 1 = right
var drawn_facing := -1      ## which way the sprite faces as drawn
var upturn := 1.0:          ## the figure's vertical scale, about its middle: -1 is upside down
	set(value):
		if sprite != null:
			sprite.position.y += sprite.offset.y * (upturn - value)
			sprite.scale.y = value
		upturn = value

var _target = null          ## float or null
var _into_wall := false     ## the walk was asked past a wall: it ends in a bump
var _on_arrive := Callable()
var _walk_time := 0.0
var _step := -1             ## which footfall the walk is on, for the rustle
var _last_walk_key := KEY_NONE
var _last_walk_key_ms := 0
var _sprint_key := KEY_NONE
var sprinted := false       ## he has sprinted at least once (the Prologue's tutorial waits for it)

## The figure is drawn opaque, filled with the papyrus (figure.gdshader).
const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const FIGURE_SHADER := preload("res://scripts/figure.gdshader")

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	var pad := 2
	sprite.texture = FIGURE_MASK.create_texture(sprite.texture, pad)
	var mat := ShaderMaterial.new()
	mat.shader = FIGURE_SHADER
	UI.paper(mat)
	sprite.material = mat
	# origin at the feet, so flipping and bobbing pivot on the ground line
	sprite.centered = true
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + pad)


## Attachment frame for carried items: follows the figure's walking bob and facing.
func carrying_transform() -> Transform2D:
	var on_you := global_transform * Transform2D(0.0, sprite.position)
	if upturn != 1.0:       # turned over with him
		var turn := clampf(upturn, -1.0, -0.05) if upturn < 0.0 else maxf(upturn, 0.05)
		on_you *= Transform2D(0.0, Vector2(1.0, turn), 0.0, Vector2.ZERO)
	if sprite.flip_h:
		on_you *= Transform2D.FLIP_X
	return on_you


## `asked`: where the click was, before any clamping; past a wall, he bumps it on arrival.
func walk_to(x: float, on_arrive := Callable(), asked := NAN) -> void:
	_target = clampf(x, min_x, max_x)
	_on_arrive = on_arrive
	_into_wall = not is_nan(asked) and (asked < min_x - 0.5 or asked > max_x + 0.5)


## Where to stand to deal with what spans `r` (in x): its nearer edge, or, already in front of it,
## where you are.
func reach(r: Rect2) -> float:
	return clampf(position.x, r.position.x, r.end.x)


func stop() -> void:
	_target = null
	_into_wall = false
	_on_arrive = Callable()


func is_walking() -> bool:
	return _target != null


## He pushes into a wall, a barrier or the scroll's end with the keys, or a click walks him into one: the wall's sound (its cooldown holds a long push to one bump).
func _bump() -> void:
	if is_visible_in_tree():
		Sound.play("wall.bump")


func _reset_sprint() -> void:
	_last_walk_key = KEY_NONE
	_sprint_key = KEY_NONE


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_sprint()


func _input(event: InputEvent) -> void:
	if not keys or not is_processing():
		_reset_sprint()
		return
	if not event is InputEventKey or event.keycode not in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D] or event.echo:
		return
	if not event.pressed:
		if event.keycode == _sprint_key:
			_sprint_key = KEY_NONE
		return
	var now := Time.get_ticks_msec()
	if event.keycode == _last_walk_key and now - _last_walk_key_ms <= SPRINT_TAP_MS:
		_sprint_key = event.keycode
		_last_walk_key = KEY_NONE
	else:
		_sprint_key = KEY_NONE
		_last_walk_key = event.keycode
		_last_walk_key_ms = now


func _process(delta: float) -> void:
	var moving := false
	var pace := 1.0
	var axis := 0.0
	if keys:
		var left := maxf(Input.get_action_strength("ui_left"), Input.get_action_strength("walk_left"))
		var right := maxf(Input.get_action_strength("ui_right"), Input.get_action_strength("walk_right"))
		axis = right - left
	if axis != 0.0:
		stop()
		var sprint_keys := [KEY_RIGHT, KEY_D] if axis > 0.0 else [KEY_LEFT, KEY_A]
		if _sprint_key in sprint_keys and Input.is_key_pressed(_sprint_key):
			pace = SPRINT_MULTIPLIER
			sprinted = true
		position.x = clampf(position.x + axis * speed * pace * delta, min_x, max_x)
		facing = 1 if axis > 0.0 else -1
		moving = true
		if axis < 0.0 and position.x <= min_x + 0.5:
			bumped.emit()
		if (axis < 0.0 and position.x <= min_x + 0.5) or (axis > 0.0 and position.x >= max_x - 0.5):
			_bump()
	elif _target != null:
		var d: float = _target - position.x
		if absf(d) < 4.0:
			position.x = _target
			var cb := _on_arrive
			var walled := _into_wall
			stop()
			if walled:
				_bump()
			if cb.is_valid():
				cb.call()
		else:
			facing = 1 if d > 0.0 else -1
			position.x += signf(d) * minf(absf(d), speed * delta)
			moving = true

	if moving:
		_walk_time += delta * pace
		var step := int(_walk_time * BOB_RATE / PI)     # one footfall per bob
		if step != _step and is_visible_in_tree():
			Sound.play("walk.step")
		_step = step
	else:
		_step = -1
	# mirror the figure when it walks the other way from how it is drawn
	sprite.flip_h = facing != drawn_facing
	sprite.position.y = -absf(sin(_walk_time * BOB_RATE)) * bob_height if moving else 0.0
	# turned about the figure's middle, so it stays standing on (or, upside down, lying along) the ground line
	sprite.scale.y = upturn
	sprite.position.y += sprite.offset.y * (1.0 - upturn)
