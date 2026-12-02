## 151de's left double line pushed out to the left for the balance game: the picture opens out to the left over 152's
## right end. Papyrus covers the old line and what lies in the way (the seated man), and the frame's two double rules
## (at the top of the picture and at the ground) and the vertical double line are drawn again out to the new line, in the
## thickness the strip has them (measured from strip151de.png: lines 6 px thick, 8 px apart).
extends Node2D

const LINE := 6.0               ## thickness of each line of a double line, px
const GAP := 8.0                ## between the two lines of a double line
const TOP_ABOVE_GROUND := 376.0 ## from the ground rule up to the top rule of the picture

var _x0 := 0.0                  ## where the old line's left edge is (world x)
var _width := 0.0               ## the old line's width (a double line)
var _ground := 0.0              ## the top of the ground double rule
var _push := 0.0
var _cover: ColorRect
var _lines: Node2D


## `paper` is the papyrus material (the grain follows world position, so the cover matches the picture's papyrus);
## `old_left` the old double line's left edge (world x); `ground` where the ground double rule begins (world y).
func _init(paper: Material, old_left: float, width: float, ground: float) -> void:
	_x0 = old_left
	_width = width
	_ground = ground
	z_index = 6          # over the foreground's old line; the avatar (one above) and what he carries stay in front
	_cover = ColorRect.new()
	_cover.material = paper
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cover)
	_lines = Node2D.new()      # a child of its own: drawn over the papyrus
	add_child(_lines)
	_lines.draw.connect(_draw_lines)
	visible = false


func _top() -> float:
	return _ground - TOP_ABOVE_GROUND


func _bottom() -> float:
	return _ground + 2.0 * LINE + GAP


## How far the line is out, px (0: as drawn, and hidden).
func set_push(amount: float) -> void:
	_push = amount
	visible = amount > 0.0
	var left := _x0 - amount
	_cover.position = Vector2(left, _top())
	_cover.size = Vector2(amount + _width, _bottom() - _top())
	_lines.queue_redraw()


func _draw_lines() -> void:
	if _push <= 0.0:
		return
	var left := _x0 - _push
	var right := _x0 + _width
	for y in [_top(), _top() + LINE + GAP, _ground, _ground + LINE + GAP]:
		_lines.draw_rect(Rect2(left, y, right - left, LINE), UI.INK)
	for x in [left, left + LINE + GAP]:
		_lines.draw_rect(Rect2(x, _top(), LINE, _bottom() - _top()), UI.INK)
