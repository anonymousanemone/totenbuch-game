## The flesh signs over a minigame's figure, drawn as the Dangers close fights draw his health (dangers.gd
## `_draw_flesh_health`, laid out by its `flesh_rects`): the sign itself (`FLESH_PATH`, solid ink), in red, one for
## each life left, at the close fights' size in the world (the view is framed a little closer here, ScrollCamera.OPEN_ZOOM). A lost one is gone and the
## rest close up.
extends RefCounted

const DANGERS := preload("res://scripts/dangers/dangers.gd")
static var _texture: Texture2D


## The sign as dangers.gd makes it (solid ink), read once.
static func texture() -> Texture2D:
	if _texture == null:
		_texture = DANGERS._solid_ink_from(load(DANGERS.FLESH_PATH))
	return _texture


## One sprite per life, under `parent` at z `z`, hidden until `place` shows them.
static func make(parent: Node, lives: int, z: int) -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for i in lives:
		var s := Sprite2D.new()
		s.texture = texture()
		s.centered = false
		s.scale = Vector2.ONE * DANGERS.FLESH_CLOSE
		s.modulate = UI.RED
		s.z_index = z
		s.visible = false
		parent.add_child(s)
		out.append(s)
	return out


## The lives left, in a row over `head` (strip px, the top of his head), as dangers.gd lays them out.
static func place(signs: Array, lives: int, head: Vector2) -> void:
	var rects := DANGERS.flesh_rects(lives, head, texture().get_size() * DANGERS.FLESH_CLOSE)
	for i in signs.size():
		signs[i].visible = i < lives
		if i < lives:
			signs[i].position = rects[i].position
