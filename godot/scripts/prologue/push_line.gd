## The balance game's screen sweep: the moving part of the row's shared vertical double lines (the `moveable-vert` slat,
## the stretch between the rule under the captions and the ground rule) slides left together with the figures of 152 and
## 154 that stand left of 151de's left line, all real nodes. Everything else stays: the top rules, the rule under the
## captions, the rest of the lines, the ground rules, the captions and the text below. The strips hold the rules the
## slat leaves behind, and the row has no foreground over them, so nothing is drawn or cut by hand.
extends Node2D

const MOVING := "Figures"                 ## whose sprites left of the line slide: the figures of 152 and 154
const STAYING := "caption_title"          ## the captions above the rule under the captions stay where they are
const LINE_WIDTH := 20.0                  ## a double line's width: the line's inner edge is that far from its outer one

var amount := 0.0                         ## px it has slid, 0 as drawn
var _slat: Node2D                         ## the moveable lines
var line_x := 0.0                         ## the left edge of 151de's left double line (world x); what stands left of it slides
var _movers: Array[Node2D] = []
var _home: Array[float] = []                ## where each of them stands as drawn (x)
var _gap: Array[float] = []                 ## how far left of the line's inner edge each one's middle is (0 for the slat)


## `slat` is the moveable lines' sprite.
func _init(slat: Node2D) -> void:
	_slat = slat
	visible = false


## The figures that slide: every sprite under `figures` whose middle is left of the line, but not a caption above the
## rule under the captions. Taken once, as it starts to slide out, and kept until it is home again.
func gather(figures: Node) -> void:
	if amount > 0.0 and not _movers.is_empty():      # still out (or on its way back): they keep the homes they had
		return
	_movers.clear()
	_home.clear()
	_gap.clear()
	for sprite: Node in figures.find_children("*", "Sprite2D", true, false):
		var s := sprite as Sprite2D
		if s.name.ends_with(STAYING) or s.texture == null:
			continue
		var middle := (s.get_global_transform() * s.get_rect()).get_center().x
		if middle < line_x:
			_movers.append(s)
			_gap.append(middle - line_x - LINE_WIDTH)
	_movers.append(_slat)
	_gap.append(0.0)
	for mover in _movers:
		_home.append(mover.position.x)


## How far it has slid, px (0: as drawn). `closer`: how much of the closer view's scaling each figure gives back (a
## fraction of its distance from the line), so it stands as far from the line as at walking size, where the picture of
## the lines left of it is drawn.
func set_push(to: float, closer := 0.0) -> void:
	amount = to
	visible = to > 0.0
	for i in _movers.size():
		if is_instance_valid(_movers[i]):
			_movers[i].position.x = _home[i] - to - _gap[i] * closer
