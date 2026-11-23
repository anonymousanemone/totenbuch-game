extends Node2D

const GAP := 20.0

var _avatar: Node2D
var _half_width: float
var _avatar_half_width: float
var _home: Vector2
var _snap := false


func _ready() -> void:
	_home = position
	for sprite: Sprite2D in get_children():
		_half_width = maxf(_half_width, absf(sprite.position.x) + sprite.texture.get_width() * 0.5)


func follow(avatar: Node2D, snap := false) -> void:
	_avatar = avatar
	_snap = snap
	_avatar_half_width = avatar.sprite.texture.get_width() * absf(avatar.scale.x) * 0.5


func return_home() -> void:
	_avatar = null
	position = _home


func _process(delta: float) -> void:
	if _avatar == null:
		return
	var target := _target_x()
	position.x = target if _snap else move_toward(position.x, target, (_avatar.speed + GAP * 4.0) * delta)
	_snap = false
	position.y = _avatar.position.y
	visible = _avatar.visible and _avatar.modulate.a > 0.0


func _target_x() -> float:
	var gap := _half_width + _avatar_half_width + GAP
	var left: float = _avatar.min_x - _avatar_half_width + _half_width
	var right: float = _avatar.max_x + _avatar_half_width - _half_width
	var x: float = _avatar.position.x - _avatar.facing * gap
	if x < left or x > right:
		x = _avatar.position.x + _avatar.facing * gap
	return clampf(x, left, right)
