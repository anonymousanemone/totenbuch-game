## A popup box on papyrus with the band of stars round it: the intro card, the pause box and Settings.
## The border is the hint boxes' all-upright stars, 18 px tiles shown at 36 px (assets/ui/star_*.png).
## One margin, `MARGIN`, lies between the border and the content on all four sides; the box is a whole
## number of tiles each way, and the room that rounding leaves goes below and beside the content,
## never into the margin. Put the box's content in one child; the box sizes round it.
extends Container

const TILE := 36.0                 ## a tile as shown (the art is 18 px, doubled)
const MARGIN := 24.0               ## border to content, the same on all four sides
const INSET := TILE + MARGIN       ## the content's distance from the box's edge

static var _art := {}


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP     # a click on the box is not a click on what is behind it
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


## `n` rounded up to whole tiles.
static func tiles(n: float) -> float:
	return ceilf(n / TILE) * TILE


func _get_minimum_size() -> Vector2:
	var content := Vector2.ZERO
	for child in get_children():
		if child is Control and child.visible:
			content = content.max(child.get_combined_minimum_size())
	return Vector2(tiles(content.x + 2.0 * INSET), tiles(content.y + 2.0 * INSET))


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		for child in get_children():
			if child is Control and child.visible:
				fit_child_in_rect(child, Rect2(Vector2(INSET, INSET), size - Vector2(2.0 * INSET, 2.0 * INSET)))


func _draw() -> void:
	if _art.is_empty():
		for key in ["h", "l", "r", "c1", "c2", "c3", "c4"]:
			_art[key] = load("res://assets/ui/star_%s.png" % key)
	draw_rect(Rect2(Vector2.ZERO, size), UI.PAPYRUS)
	var edge := Vector2(TILE, TILE)
	var columns := int(roundf(size.x / TILE))
	var rows := int(roundf(size.y / TILE))
	for i in range(1, columns - 1):
		draw_texture_rect(_art.h, Rect2(Vector2(i * TILE, 0.0), edge), false)
		draw_texture_rect(_art.h, Rect2(Vector2(i * TILE, size.y - TILE), edge), false)
	for j in range(1, rows - 1):
		draw_texture_rect(_art.l, Rect2(Vector2(0.0, j * TILE), edge), false)
		draw_texture_rect(_art.r, Rect2(Vector2(size.x - TILE, j * TILE), edge), false)
	draw_texture_rect(_art.c1, Rect2(Vector2.ZERO, edge), false)
	draw_texture_rect(_art.c2, Rect2(Vector2(size.x - TILE, 0.0), edge), false)
	draw_texture_rect(_art.c3, Rect2(Vector2(0.0, size.y - TILE), edge), false)
	draw_texture_rect(_art.c4, Rect2(size - edge, edge), false)
