## The caption band stays at its walking size while a minigame's picture is framed closer (ScrollCamera.OPEN_ZOOM):
## a picture of the rows above the rule under the captions, taken from the screen before the camera moves in, is held
## over the closer view, so the top rules, the captions and the rule under them are drawn as they were. `cut` and
## `fill` build it again each frame from that picture and fresh papyrus (Survival's vignette lines move apart
## across it); with no call it is the band as drawn. Everything is in screen px: the node follows the camera.
## Nothing is held in a headless run (no picture is drawn).
extends RefCounted

const Z := 40                       ## over every figure and layer of the world (the HUD is a canvas layer of its own)

var node: Node2D
var held := false
var top := 0.0                      ## screen y of the first row held
var bottom := 0.0                   ## screen y where the held rows end: the picture below begins
var _host: Node2D                   ## the level: its camera and viewport
var _papyrus: Material
var _picture: ImageTexture
var _px := 1.0                      ## picture px to a screen px (a high-density window draws more)
var _sprites: Array[Sprite2D] = []
var _rects: Array[ColorRect] = []
var _used := 0                      ## the sprites and rects taken since `begin`
var _used_rects := 0


func _init(level: Node2D, papyrus: Material = null) -> void:
	_host = level
	_papyrus = papyrus
	node = Node2D.new()
	node.name = "BandCover"
	node.z_index = Z
	node.visible = false
	level.add_child(node)


## Hold the rows from screen y `from` to `to` of the picture `img` (the viewport as last drawn), at walking size.
func hold(img: Image, from: float, to: float) -> void:
	release()
	if img == null or img.is_empty() or to <= from:
		return
	var vp := _host.get_viewport_rect().size
	_px = float(img.get_width()) / vp.x
	var first := int(floorf(from * _px))
	var rows := mini(int(ceilf(to * _px)), img.get_height()) - first
	if rows <= 0:
		return
	_picture = ImageTexture.create_from_image(img.get_region(Rect2i(0, first, img.get_width(), rows)))
	top = from
	bottom = to
	held = true
	node.visible = true
	begin()
	end()
	follow()


func release() -> void:
	held = false
	node.visible = false
	_picture = null
	for s in _sprites:
		s.visible = false
		s.texture = null
	for r in _rects:
		r.visible = false


## Each frame, once the camera has moved: the node's screen px are the screen's.
func follow() -> void:
	if not held:
		return
	var cam: Camera2D = _host.camera
	var vp := _host.get_viewport_rect().size
	node.position = cam.position - vp / 2.0 / cam.zoom.x
	node.scale = Vector2(1.0 / cam.zoom.x, 1.0 / cam.zoom.x)


## Start building the band over: what was cut and filled before is dropped.
func begin() -> void:
	_used = 0
	_used_rects = 0
	_whole()


## The held picture whole, as drawn, under everything cut after it (taken by `begin`).
func _whole() -> void:
	var vp := _host.get_viewport_rect().size
	cut(Rect2(0.0, top, vp.x, bottom - top), Vector2(0.0, top), -1)


## The held picture's screen rect `from` (its rows lie within top to bottom), drawn with its top-left at screen `at`
## (`layer`: 1 over the papyrus filled, 2 a rule carried across it; the whole band as drawn is -1, under it).
func cut(from: Rect2, at: Vector2, layer := 1) -> void:
	if not held or from.size.x <= 0.0 or from.size.y <= 0.0:
		return
	if _used == _sprites.size():
		var s := Sprite2D.new()
		s.centered = false
		s.region_enabled = true
		s.region_filter_clip_enabled = true      # no hairline from the pixels beside it
		node.add_child(s)
		_sprites.append(s)
	var sprite := _sprites[_used]
	_used += 1
	sprite.texture = _picture
	sprite.region_rect = Rect2(from.position.x * _px, (from.position.y - top) * _px, from.size.x * _px, from.size.y * _px)
	sprite.scale = Vector2(1.0 / _px, 1.0 / _px)
	sprite.position = at
	sprite.z_index = layer
	sprite.visible = true


## Fresh papyrus over the screen rect `r`.
func fill(r: Rect2) -> void:
	if not held or r.size.x <= 0.0 or r.size.y <= 0.0 or _papyrus == null:
		return
	if _used_rects == _rects.size():
		var c := ColorRect.new()
		c.material = _papyrus
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(c)
		_rects.append(c)
	var rect := _rects[_used_rects]
	_used_rects += 1
	rect.position = r.position
	rect.size = r.size
	rect.visible = true


## Done building: the pieces not taken this time are put away.
func end() -> void:
	for i in range(_used, _sprites.size()):
		_sprites[i].visible = false
	for i in range(_used_rects, _rects.size()):
		_rects[i].visible = false
