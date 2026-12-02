## The bar of the balance game (151de), drawn in the world in the blank area the shrine's front lines leave: an ink
## outline, the red coloured part the line must stop inside, and the ink line that sweeps along it. It reads its numbers
## from the game (balance.gd) and is redrawn each frame.
extends Node2D

const EDGE := 2.0                     ## the outline's ink thickness, px (drawn just outside the bar)
const OVERSHOOT := 2.0                ## px the line stands past the bar, top and bottom

var balance                           ## the game (balance.gd)
var size := Vector2(225.0, 24.0)      ## the bar inside its outline, world px, centred on this node


func _draw() -> void:
	if balance == null:
		return
	var track := Rect2(-size / 2.0, size)
	draw_rect(track.grow(EDGE / 2.0), UI.INK, false, EDGE)
	var band := Rect2(track.position.x + size.x * (balance.band_center - balance.band_half), track.position.y,
		size.x * balance.band_half * 2.0, size.y)
	draw_rect(band, UI.RED)
	var line_w: float = maxf(3.0, size.x * balance.LINE_WIDTH)
	var x: float = track.position.x + size.x * balance.line
	draw_rect(Rect2(x - line_w / 2.0, track.position.y - OVERSHOOT, line_w, size.y + OVERSHOOT * 2.0), UI.INK)
