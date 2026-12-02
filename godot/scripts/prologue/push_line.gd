## The balance game's screen sweep, the way Survival's `widen.gd` does it but on one side only: everything in view to the
## left of 151de's left double line (the line itself, the vertical double bar, 152 and 154) slides left as a picture of the
## view as it was, from under the top rules down to the ground rule, and fresh papyrus grows in the gap it leaves, the
## rule under the captions running across it. The top rules, the ground rules and the text below stay where they are, and
## so does 151de's own double top rule: only the picture moves. (The camera holds still in a minigame, so what moves is a
## picture; the level takes it with `capture` once the camera is where it holds.)
extends Node2D

const DOUBLE := 20.0              ## a double line's width (two 6 px lines, 8 px apart)
const TOP_ABOVE_GROUND := 476.0   ## from the ground rule's top up to just under the strip's top rules
const RULE_ABOVE_GROUND := 362.0  ## ... up to the top of the rule under the captions
const RULE_HEIGHT := 6.0
const RULE_SOURCE := Vector2(100.0, 164.0)   ## where, in 152's strip picture, a clean stretch of that rule begins

var _x0 := 0.0                    ## where the old line's left edge is (world x)
var _ground := 0.0                ## the top of the ground double rule (world y)
var amount := 0.0                 ## px it has slid, 0 as drawn
var picture: Sprite2D             ## the view to the left of the line, in place
var _home := Vector2.ZERO
var _gaps: Array[ColorRect] = []  ## above and below the rule under the captions
var _rule: Sprite2D               ## that rule, across the gap
var _token := 0


## `paper` is the papyrus material (its grain follows world position, so the gap matches the picture's papyrus);
## `old_left` the old double line's left edge (world x); `ground` where the ground double rule begins (world y);
## `strip` the strip picture of 152, whose rule under the captions is carried across the gap.
func _init(paper: Material, old_left: float, ground: float, strip: Texture2D) -> void:
	_x0 = old_left
	_ground = ground
	z_index = 6          # over the foreground's old line; the avatar (one above) and what he carries stay in front
	picture = Sprite2D.new()
	picture.centered = false
	add_child(picture)
	for i in 2:
		var gap := ColorRect.new()
		gap.material = paper
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(gap)
		_gaps.append(gap)
	_rule = Sprite2D.new()
	_rule.centered = false
	_rule.region_enabled = true
	_rule.region_filter_clip_enabled = true
	_rule.texture = strip
	add_child(_rule)
	visible = false


func _top() -> float:
	return _ground - TOP_ABOVE_GROUND


func _rule_top() -> float:
	return _ground - RULE_ABOVE_GROUND


## Takes the picture of what the view shows left of the line, once what is drawn is the held view. `level` is the scene
## (for its camera and viewport); `before` and `after` hide and bring back whatever must not be in the picture (the avatar
## and what he carries).
func capture(level: Node2D, before: Callable, after: Callable) -> void:
	_token += 1
	var token := _token
	before.call()
	if DisplayServer.get_name() == "headless":    # nothing is drawn (tests): no picture to move
		await level.get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	if token == _token:
		_take(level)
	after.call()


func cancel() -> void:
	_token += 1


func _take(level: Node2D) -> void:
	var vp_size: Vector2 = level.get_viewport_rect().size
	var to_screen: Transform2D = level.get_canvas_transform()
	var to_world := to_screen.affine_inverse()
	var view_left: float = (to_world * Vector2.ZERO).x
	var world := Rect2(view_left, _top(), _x0 + DOUBLE - view_left, _ground - _top())
	_home = world.position
	picture.texture = null
	if DisplayServer.get_name() == "headless" or world.size.x <= 0.0:
		return
	var img: Image = level.get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return
	var px := float(img.get_width()) / vp_size.x
	var first := Vector2i((to_screen * world.position * px).floor())
	var last := Vector2i((to_screen * world.end * px).ceil())
	var r := Rect2i(first, last - first).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.size.x <= 0 or r.size.y <= 0:
		return
	picture.texture = ImageTexture.create_from_image(img.get_region(r))
	picture.scale = to_world.basis_xform(Vector2.ONE) / px
	_home = to_world * (Vector2(r.position) / px)


## How far it has slid, px (0: as drawn, and hidden).
func set_push(to: float) -> void:
	amount = to
	visible = to > 0.0
	if not visible:
		return
	picture.position = _home - Vector2(to, 0.0)
	# the gap it opens, from the picture's new right edge to where that edge was: fresh papyrus, with the rule under the
	# captions running across it
	var x := _x0 + DOUBLE - to
	_gaps[0].position = Vector2(x, _top())
	_gaps[0].size = Vector2(to, _rule_top() - _top())
	_gaps[1].position = Vector2(x, _rule_top() + RULE_HEIGHT)
	_gaps[1].size = Vector2(to, _ground - _rule_top() - RULE_HEIGHT)
	_rule.position = Vector2(x, _rule_top())
	_rule.region_rect = Rect2(RULE_SOURCE, Vector2(to, RULE_HEIGHT))
