## The opened-out vignette of a fight or a minigame (the Dangers fights, Survival 50 and 63): modes 2 and 3 of the three
## ways a screen widens, listed at the top of survival/widen.gd: the frame
## round the picture (the double lines at its sides, the caption band's lines and the double line at its
## foot) moves out to the edges of the screen, every line keeping the thickness it has while walking, and
## papyrus covers what lay beyond it; the caption moves to the middle of the band. The frame is worked
## out on the screen (`frame0`, as drawn, to `frame1`, opened out) and drawn into the world each frame
## (`place`). Its state lives in the caller's dictionary (Dangers' `fight`): frame0, frame1, line, gap,
## cell, open (0 as drawn, 1 opened out).
extends RefCounted

const FRAME_GAP := 8.0          ## between the two lines of a double line, as drawn (plate px)

var host: Node2D                ## the level: its camera and viewport
var node: Node2D                ## all of it, between the strip and the figures (the caller places it)
var caption: Sprite2D           ## the caption, drawn again where the frame shows it
var _cover: ColorRect           ## papyrus over the picture and everything below it
var _band: ColorRect            ## papyrus over the caption band
var _lines: Node2D
var _state := {}
var _strip_img: Image           ## the strip, read once to find where a caption's ink lies
var _sides: Array[Sprite2D] = []   ## what the view showed beyond each side of the frame, as a picture pushed out with it


func _init(level: Node2D, strip: Texture2D, papyrus: Material) -> void:
	host = level
	node = Node2D.new()
	node.name = "VignetteFrame"
	level.add_child(node)
	_cover = _paper(papyrus)
	_band = _paper(papyrus)
	caption = Sprite2D.new()
	caption.centered = false
	caption.texture = AtlasTexture.new()
	(caption.texture as AtlasTexture).atlas = strip
	node.add_child(caption)
	for i in 2:
		var side := Sprite2D.new()
		side.centered = false
		side.visible = false
		node.add_child(side)
		_sides.append(side)
	_lines = Node2D.new()
	node.add_child(_lines)
	_lines.draw.connect(_draw_lines)
	node.visible = false


func _paper(papyrus: Material) -> ColorRect:
	var c := ColorRect.new()
	c.material = papyrus
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(c)
	return c


## The frame as drawn, under the camera now, into `state`: `outer` is the outer edges of the vignette's
## two double lines (strip x), `cap` the caption band's rows, `rules` the strip's rules (the first under
## the band, the last the foot of the double line at the bottom), `cell` the caption's cell.
func as_drawn(state: Dictionary, outer: Vector2, cap: Array, rules: Array, cell: Rect2) -> void:
	var cam: Camera2D = host.camera
	var z0 := cam.zoom.x
	var lw: float = rules[0][1] - rules[0][0]
	state.line = lw * z0                                     # every line keeps its walking thickness
	state.gap = (lw + FRAME_GAP) * z0                        # from one of a double line to the other
	state.cell = cell
	state.frame0 = {"l": on_screen(Vector2(outer.x, 0.0)).x, "r": on_screen(Vector2(outer.y, 0.0)).x,
		"top": on_screen(Vector2(0.0, float(cap[0]) - lw)).y, "rule": on_screen(Vector2(0.0, float(cap[1]))).y,
		"bot": on_screen(Vector2(0.0, rules[-1][1])).y, "cap": on_screen(cell.position), "s": z0}
	(caption.texture as AtlasTexture).region = cell


## The frame opened out, into `state`: across the whole screen, the band's top line where it is drawn,
## the line under the caption at `rule`, the foot at `bot` (screen y); the caption at scale `s`, its ink
## (`ink`, strip x from and to) centred on the screen.
func opened(state: Dictionary, rule: float, bot: float, s: float, ink: Vector2) -> void:
	var vp := host.get_viewport_rect().size
	var f0: Dictionary = state.frame0
	var cell: Rect2 = state.cell
	state.frame1 = {"l": 0.0, "r": vp.x, "top": f0.top, "rule": rule, "bot": bot,
		"cap": Vector2(vp.x / 2.0 - ((ink.x + ink.y) / 2.0 - cell.position.x) * s, f0.top + state.line), "s": s}


## A world point on the screen, under the camera now.
func on_screen(p: Vector2) -> Vector2:
	var cam: Camera2D = host.camera
	return (p - cam.position) * cam.zoom.x + host.get_viewport_rect().size / 2.0


func show(state: Dictionary) -> void:
	_state = state
	node.visible = true


func hide() -> void:
	_state = {}
	node.visible = false
	for side in _sides:
		side.visible = false
		side.texture = null


## Before the frame opens, with the view drawn and `frame0` worked out: the picture of what lies beyond the
## frame's two sides (the rows from `top` to `bottom` on the screen). `place` pushes each outward with its side,
## so the neighbours slide out with the lines instead of fading. Nothing is drawn in a headless run (the tests).
func take_sides(state: Dictionary, top: float, bottom: float) -> void:
	state.sides = true
	if DisplayServer.get_name() == "headless":
		return
	var img: Image = host.get_viewport().get_texture().get_image()
	var vp := host.get_viewport_rect().size
	var px := float(img.get_width()) / vp.x
	var rows := Vector2i(int(floorf(top * px)), int(ceilf(bottom * px)))
	var f0: Dictionary = state.frame0
	var cols := [Vector2i(0, int(ceilf(f0.l * px)) + 1), Vector2i(int(floorf(f0.r * px)) - 1, img.get_width())]
	for i in 2:
		var c: Vector2i = cols[i]
		if c.y <= c.x or rows.y <= rows.x:
			continue
		_sides[i].texture = ImageTexture.create_from_image(img.get_region(Rect2i(c.x, rows.x, c.y - c.x, rows.y - rows.x)))
		# the screen's top-left of the picture
		_sides[i].set_meta("screen", Vector2(float(c.x) / px, float(rows.x) / px))


## The frame on the screen now: from as drawn (open 0) to the edges of the screen (open 1), easing
## as the camera does. l, r: its outer edges; top: the band's top line; rule: the line under the
## caption; bot: the bottom of the lower bottom line; cap, s: the caption's top-left and scale.
func now() -> Dictionary:
	var a: Dictionary = _state.frame0
	var b: Dictionary = _state.frame1
	var o: float = smoothstep(0.0, 1.0, float(_state.open))
	var out := {}
	for key in a:
		out[key] = lerp(a[key], b[key], o)
	return out


## A rect on the screen, in the world under the camera now.
func to_world(r: Rect2) -> Rect2:
	var vp := host.get_viewport_rect().size
	var cam: Camera2D = host.camera
	var z := cam.zoom.x
	return Rect2(cam.position + (r.position - vp / 2.0) / z, r.size / z)


## Draw the frame where it is now: papyrus inside it (over the band and the picture), the caption
## where the band shows it, and the lines redrawn. Returns the caption's top-left in the world (`at`)
## and its scale against the world (`k`), for the caller's caption signs that are sprites of their own.
func place() -> Dictionary:
	var f := now()
	# (from the top of the screen: what lies above the band's line is covered too)
	var band := to_world(Rect2(f.l, 0.0, f.r - f.l, f.rule))
	_band.position = band.position
	_band.size = band.size
	# the picture's papyrus runs under the lines too (the gap between a double line, and everything
	# below the frame down to the HUD), so nothing of the strip or its neighbours shows round it
	var ar := to_world(Rect2(f.l, f.rule, f.r - f.l, host.get_viewport_rect().size.y - f.rule))
	_cover.position = ar.position
	_cover.size = ar.size
	var at := to_world(Rect2(f.cap, Vector2.ZERO)).position
	var k: float = f.s / (host.camera as Camera2D).zoom.x
	caption.position = at
	caption.scale = Vector2(k, k)
	_place_sides(f)
	_lines.queue_redraw()
	return {"at": at, "k": k}


## Each side's picture, against the frame's outer edge, where the edge is now.
func _place_sides(f: Dictionary) -> void:
	if not _state.has("sides"):
		return
	var cam: Camera2D = host.camera
	for i in 2:
		var side := _sides[i]
		side.visible = side.texture != null
		if not side.visible:
			continue
		var home: Vector2 = side.get_meta("screen")
		var shift: float = (f.l - _state.frame0.l) if i == 0 else (f.r - _state.frame0.r)
		var at := to_world(Rect2(home + Vector2(shift, 0.0), Vector2.ZERO)).position
		side.position = at
		var k := 1.0 / cam.zoom.x / _pixels()
		side.scale = Vector2(k, k)


## Screen pixels to a picture pixel of the window (a high-density window draws more of them).
func _pixels() -> float:
	return float(host.get_viewport().get_texture().get_width()) / host.get_viewport_rect().size.x


func _draw_lines() -> void:
	if _state.is_empty() or not node.visible:
		return
	var f := now()
	var lw: float = _state.line
	var gap: float = _state.gap
	var w: float = f.r - f.l
	var rects := [Rect2(f.l, f.top, w, lw), Rect2(f.l, f.rule, w, lw), Rect2(f.l, f.bot - lw, w, lw), Rect2(f.l, f.bot - lw - gap, w, lw)]
	for x in [f.l, f.l + gap, f.r - lw, f.r - lw - gap]:
		rects.append(Rect2(x, f.top, lw, f.bot - f.top))
	for r in rects:
		_lines.draw_rect(to_world(r), UI.INK)


## Where a caption's ink lies across its cell (strip x, from, to): it is centred by that. `extra`: the
## rects of its signs that are sprites of their own (not in the strip).
func caption_ink(cell: Rect2, extra: Array = []) -> Vector2:
	if _strip_img == null:
		_strip_img = (caption.texture as AtlasTexture).atlas.get_image()
		if _strip_img.is_compressed():
			_strip_img.decompress()
	var x0 := int(cell.end.x)
	var x1 := int(cell.position.x)
	for x in range(int(cell.position.x), int(cell.end.x)):
		for y in range(int(cell.position.y) + 2, int(cell.end.y) - 2, 2):
			if _strip_img.get_pixel(x, y).a > 0.4:
				x0 = mini(x0, x)
				x1 = maxi(x1, x + 1)
				break
	for r in extra:
		x0 = mini(x0, int(r.position.x))
		x1 = maxi(x1, int(r.end.x))
	return Vector2(x0, x1) if x1 > x0 else Vector2(cell.position.x, cell.end.x)
