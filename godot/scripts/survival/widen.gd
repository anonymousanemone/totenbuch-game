## THE THREE WAYS A MINIGAME'S SCREEN WIDENS (the Procession's games use none of them; the camera only holds):
##  1. Zoom, keep the text: the picture is framed ScrollCamera.OPEN_ZOOM (1.2) closer, with the ground lowered; the caption
##     band and the text below the ground stay (the band at walking size: band_cover.gd); the vignette's vertical double
##     lines are pushed outward, with what lies beyond them, and fresh papyrus fills the gap. This file (Survival 45, 52, 53
##     and 57) and the Prologue's balance (push_line.gd slides its left side out).
##  2. Open screen: the same closer framing (OPEN_ZOOM), centred on the vignette, but the frame (vignette_frame.gd) moves
##     out to the edges of the screen, the text below drops away and everything else on the scroll is hidden. Survival 50
##     (survival.gd `open_arena`) and the Dangers close fights (lunge, twin, Apep, donkey, sheaf), which fit their own rows
##     to about the same zoom.
##  3. Full arena: the same frame across the whole screen with all the text hidden, and the whole height of the scroll
##     zoomed out to fit, so the figures shrink. Only four Dangers fights: the two crocodile games (e31, e32), the snakes that
##     creep (e35) and the beetles (e36).
##
## Survival's minigames open their vignette out a little: halfway between the Procession (which
## doesn't) and Dangers (whose vignette fills the screen). Everything in view beyond the
## vignette's two double lines, from under the top rules down to the ground rule, is pushed
## outward WIDEN px, the same each side, with the lines themselves; the vignette grows by fresh
## papyrus in between, the rule under the captions carried across. The top rules and the text
## below the ground stay where they are, and the neighbours still show beyond the pushed lines.
## (The camera holds still in a minigame, so what is pushed is a picture of the view as it was.)
## The picture below the rule under the captions is framed closer as it opens (ScrollCamera.OPEN_ZOOM, the ground
## lower), the caption band at its walking size: a picture of the band, taken before the view moves in, is held over
## it (band_cover.gd) with its two sides drawn where the picture's lines now are, fresh papyrus and the rule between.
## The columns of vertical text beside a vignette (WALLS) slide down first, each whole with the rules
## that stand beside it: the part above the ground and the text below it together, until its top
## rests under the ground rule, which runs on across where it stood. Then the lines spread. The left
## line stays where it is for the vignettes in LEFT_STAYS (the dropped columns leave the room), and
## for 52, 53 and 57 the view first slides to centre on the opened vignette.
extends RefCounted

const WIDEN := 120.0                 ## strip px everything beyond each double line moves outward
const OPEN := 0.5                    ## s to open out, or to close back as drawn
const DROP := 0.5                    ## s the columns take to slide down, before the lines spread
const CAMERA_SLIDE := 0.4            ## s the view takes to centre on the vignette before it opens (52, 53, 57)
const DOUBLE := 20.0                 ## a double line's width (two 6 px lines, 8 px apart)
const TOP := 50.0                    ## strip y under the top rules, where the pushed part begins ...
const RULE := Vector2(180.0, 186.0)  ## ... the rule under the captions (carried across the gap) ...
const GROUND := 526.0                ## ... and the ground rule, where it ends
## Each minigame's vignette: from the left edge of its left double line to the right edge of its
## right one (strip x).
const CELLS := {
	45: Vector2(7832.0, 8128.0),
	52: Vector2(4793.0, 5461.0),
	53: Vector2(4266.0, 4813.0),
	57: Vector2(2489.0, 3314.0),
}
## The columns of vertical text that drop away, each from the rule or line on its left to the rule on
## its right, that rule included (strip x), from the caption rule to the strip's foot. 52 and 57 have
## theirs just inside the left line; 53 has one beyond its left line and the 52 pair beyond its right.
const WALLS := {
	52: [Vector2(4813.0, 5069.0)],
	53: [Vector2(3867.0, 4003.0), Vector2(4813.0, 5069.0)],
	57: [Vector2(2509.0, 2761.0)],
}
const LEFT_STAYS := [52, 57]         ## these vignettes' left double line does not move out
const RIGHT_EXTRA := {52: 20.0}      ## strip px the right double line of these moves out beyond WIDEN (the author's)
## The column of vertical text each WALLS entry slides down, cut as its own layer (strip x of the wall's left edge -> the piece), drawn
## in the foreground over the strip where it stands. 58's column is only drawn: no game opens beside it.
const WALL_TEXT := {2509.0: "spell57_vert", 3867.0: "spell54_vert", 4813.0: "spell52_vert"}
const STILL_TEXT := ["spell58_vert"]
const CENTRED := [52, 53, 57]        ## the view slides to centre on these once opened
const GROUND_RULE := 6.0             ## the ground rule's height
const OVERHANG := 1.0                ## strip px the papyrus under a slid column (and the ground rule over it) reaches past its right edge, so no hairline of its line shows
const SEAM := 2.0                    ## strip px a gap's papyrus reaches into the vignette, so no sliver of the original double line shows at its seam

const BAND_COVER := preload("res://scripts/band_cover.gd")

var game
var band                             ## the caption band at walking size over the closer view (band_cover.gd)
var _walk := {}                      ## the view the band was taken in: x, y, zoom
var layer: Node2D                    ## above the scroll's foreground columns
var cell := Vector2.ZERO
var amount := 0.0                    ## 0 as drawn, 1 opened out
var sides: Array[Sprite2D] = []      ## left, right: the view beyond each double line, line included
var _home: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _gaps: Array[ColorRect] = []     ## left band, left picture, right band, right picture
var _rules: Array[Sprite2D] = []     ## the rule under the captions, across each gap
var walls: Array = []                ## this vignette's columns (WALLS)
var left_stays := false              ## its left double line stays (LEFT_STAYS)
var right_extra := 0.0               ## how much further its right double line moves out (RIGHT_EXTRA)
var lowered := 0.0                   ## 0 the columns as drawn, 1 slid down
var _paper: Array[ColorRect] = []    ## papyrus over each column as drawn
var _ink: Array[Sprite2D] = []       ## each whole column from the strip, sliding down
var _lines: Array[Sprite2D] = []     ## and the rules standing beside it (the strip's moveable verticals), sliding with it
var _ground: Array[Sprite2D] = []    ## the ground rule carried across where each stood (under the column)
var _text: Array[Sprite2D] = []      ## each sliding column's own text, over its papyrus
var _text_home := {}                 ## piece key -> the column of text where it stands (the foreground, drawn as the strip had it)
var _tween: Tween
var _drop_tween: Tween
var _token := 0                      ## bumped on each open and close: a stale open does nothing


func _init(level) -> void:
	game = level


func setup() -> void:
	layer = Node2D.new()
	layer.name = "Widen"
	layer.z_index = 7
	game.add_child(layer)
	for i in 2:
		var s := Sprite2D.new()
		s.centered = false
		layer.add_child(s)
		sides.append(s)
	for i in 4:
		var c := ColorRect.new()
		c.material = game.get_node("Papyrus").material
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(c)
		_gaps.append(c)
	for i in 2:
		var r := Sprite2D.new()
		r.centered = false
		r.region_enabled = true
		r.region_filter_clip_enabled = true
		r.texture = game.get_node("Strip").texture
		layer.add_child(r)
		_rules.append(r)
	for key in WALL_TEXT.values() + STILL_TEXT:      # the columns of text where they stand (WallText in the scene): in the foreground, over the avatar as the columns are
		_text_home[key] = game.get_node("WallText/Spell%s/%s" % [key.substr(5, 2), key])
	for i in 2:      # a pair of columns at the most
		var paper := ColorRect.new()
		paper.material = game.get_node("Papyrus").material
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(paper)
		_paper.append(paper)
		for kind in 3:
			var w := Sprite2D.new()
			w.centered = false
			w.region_enabled = true
			w.region_filter_clip_enabled = true    # no hairline from the rules beside it
			w.texture = game.get_node("Strip/MoveableVert").texture if kind == 2 else game.get_node("Strip").texture
			layer.add_child(w)
			[_ground, _ink, _lines][kind].append(w)
		var text := Sprite2D.new()      # over its papyrus and its rules
		text.centered = false
		text.region_enabled = true
		text.region_filter_clip_enabled = true
		layer.add_child(text)
		_text.append(text)
	layer.visible = false
	band = BAND_COVER.new(game, game.get_node("Papyrus").material)


## The vignette of spell `sp` opens out, once the held view has been drawn.
func open(sp: int) -> void:
	_token += 1
	var token := _token
	cell = CELLS[sp]
	walls = WALLS.get(sp, [])
	left_stays = sp in LEFT_STAYS
	right_extra = RIGHT_EXTRA.get(sp, 0.0)
	for s in sides:
		s.visible = false
	await _drawn()
	if token != _token:
		return
	if sp in CENTRED:       # the view slides to centre on the vignette as it will be opened
		var edges := Vector2(cell.x if left_stays else cell.x - WIDEN, cell.y + WIDEN + right_extra)
		game.hold_view_at((edges.x + edges.y) / 2.0, CAMERA_SLIDE)
		await game.get_tree().create_timer(CAMERA_SLIDE).timeout
		if token != _token:
			return
	if not walls.is_empty():      # the columns slide down first
		_animate_walls(1.0, DROP)
		await game.get_tree().create_timer(DROP).timeout
		if token != _token:
			return
		await _drawn()
		if token != _token:
			return
	_take_sides()
	_animate(1.0)


## Once the held view has been drawn.
func _drawn() -> void:
	if DisplayServer.get_name() == "headless":    # nothing is drawn (tests): no picture to push
		await game.get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw


## Back as drawn: pulled in with the columns coming back up, or at once (while the screen is dark, or starting over).
func close(instant := false) -> void:
	_token += 1
	if instant or (amount == 0.0 and lowered == 0.0):
		if _tween:
			_tween.kill()
		if _drop_tween:
			_drop_tween.kill()
		_set_amount(0.0)
		_set_walls(0.0)
	else:      # the room closes, then the columns come back up
		var token := _token
		var wait := OPEN * amount
		_animate(0.0)
		if wait > 0.0:
			await game.get_tree().create_timer(wait).timeout
		if token == _token:
			_animate_walls(0.0, DROP)


## What the view shows beyond each double line (between TOP and GROUND), as a picture in place.
func _take_sides() -> void:
	var vp_size: Vector2 = game.get_viewport_rect().size
	var to_screen: Transform2D = game.get_canvas_transform()
	var to_world := to_screen.affine_inverse()
	var view := Rect2(to_world * Vector2.ZERO, to_world.basis_xform(vp_size))
	var img: Image = null
	if DisplayServer.get_name() != "headless":
		img = game.get_viewport().get_texture().get_image()
	var cam: Camera2D = game.camera
	_walk = {"x": cam.position.x, "y": cam.position.y, "z": cam.zoom.x}
	band.hold(img, game.hud.top_height(), (RULE.y - cam.position.y) * cam.zoom.x + vp_size.y / 2.0)
	var spans := [Vector2(view.position.x, cell.x + DOUBLE), Vector2(cell.y - DOUBLE, view.end.x)]
	for i in 2:
		var s := sides[i]
		if i == 0 and left_stays:
			s.texture = null
			continue
		var world := Rect2(spans[i].x, TOP, spans[i].y - spans[i].x, GROUND - TOP)
		_home[i] = world.position
		s.texture = null
		if img == null or img.is_empty() or world.size.x <= 0.0:
			continue
		var px := float(img.get_width()) / vp_size.x
		var first := Vector2i((to_screen * world.position * px).floor())
		var last := Vector2i((to_screen * world.end * px).ceil())
		var r := Rect2i(first, last - first).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		if r.size.x <= 0 or r.size.y <= 0:
			continue
		s.texture = ImageTexture.create_from_image(img.get_region(r))
		s.scale = to_world.basis_xform(Vector2.ONE) / px
		_home[i] = to_world * (Vector2(r.position) / px)


func _animate(to: float) -> void:
	if _tween:
		_tween.kill()
	_tween = game.create_tween()
	_tween.tween_method(_set_amount, amount, to, OPEN * absf(to - amount)).set_trans(Tween.TRANS_SINE)


func _animate_walls(to: float, seconds: float) -> void:
	if _drop_tween:
		_drop_tween.kill()
	_drop_tween = game.create_tween()
	_drop_tween.tween_method(_set_walls, lowered, to, seconds * absf(to - lowered)).set_trans(Tween.TRANS_SINE)


func _set_amount(k: float) -> void:
	amount = k
	game.set_view_open(k)
	_place_walls()
	if k <= 0.0:
		band.release()
		for s in sides:
			s.visible = false
		for c in _gaps:
			c.size = Vector2.ZERO
		return
	var spread := _spread()
	sides[0].visible = not left_stays
	sides[1].visible = true
	sides[0].position = _home[0] - Vector2(spread[0], 0.0)
	sides[1].position = _home[1] + Vector2(spread[1], 0.0)
	# the gap each side opens: fresh papyrus, with the rule under the captions running across it
	var gaps := [cell.x + DOUBLE - spread[0], cell.y - DOUBLE]
	for i in 2:
		var d: float = spread[i]
		var x: float = gaps[i]
		var seam_x := x - (SEAM if i == 1 else 0.0)
		_gaps[2 * i].position = Vector2(seam_x, TOP)
		_gaps[2 * i].size = Vector2(d + SEAM, RULE.x - TOP) if d > 0.0 else Vector2.ZERO
		_gaps[2 * i + 1].position = Vector2(seam_x, RULE.y)
		_gaps[2 * i + 1].size = Vector2(d + SEAM, GROUND - RULE.y) if d > 0.0 else Vector2.ZERO
		_rules[i].position = Vector2(x, RULE.x)
		_rules[i].region_rect = Rect2(cell.x + DOUBLE + 4.0, RULE.x, d, RULE.y - RULE.x)


## Each frame, once the camera has moved: the caption band as it was, its two sides moved to where the picture's double
## lines now stand (the picture is framed closer and pushed out), the band's own part between them centred, and the
## gaps filled with fresh papyrus, the rule under the captions carried across.
func place_band() -> void:
	if not band.held:
		return
	band.follow()
	var cam: Camera2D = game.camera
	var vp: Vector2 = game.get_viewport_rect().size
	var z := cam.zoom.x
	var walking: float = _walk.z
	var spread := _spread()
	var line_l: float = (cell.x + DOUBLE - spread[0] - cam.position.x) * z + vp.x / 2.0     # the inner edges of the picture's lines
	var line_r: float = (cell.y - DOUBLE + spread[1] - cam.position.x) * z + vp.x / 2.0
	var was_l: float = (cell.x + DOUBLE - _walk.x) * walking + vp.x / 2.0                  # and as the band was drawn
	var was_r: float = (cell.y - DOUBLE - _walk.x) * walking + vp.x / 2.0
	var y50: float = maxf((TOP - _walk.y) * walking + vp.y / 2.0, band.top)
	var y180: float = (RULE.x - _walk.y) * walking + vp.y / 2.0
	var width: float = was_r - was_l
	var from: float = (line_l + line_r) / 2.0 - width / 2.0
	band.begin()
	band.cut(Rect2(0.0, y50, was_l, band.bottom - y50), Vector2(line_l - was_l, y50))
	band.cut(Rect2(was_r, y50, vp.x - was_r, band.bottom - y50), Vector2(line_r, y50))
	band.cut(Rect2(was_l, y50, width, band.bottom - y50), Vector2(from, y50))
	for gap in [Vector2(line_l, from), Vector2(from + width, line_r)]:
		var w: float = gap.y - gap.x
		band.fill(Rect2(gap.x - 1.0, y50, w + 2.0, y180 - y50))
		band.cut(Rect2(was_l + 4.0 * walking, y180, minf(w, width - 8.0 * walking), band.bottom - y180),
			Vector2(gap.x, y180), 2)
	band.end()


## The columns slide down with their rules: at k 1 each one's top rests under the ground rule, which
## fades in across where it stood; the strip's foot cuts it off below.
func _set_walls(k: float) -> void:
	lowered = k
	_place_walls()


## A column beyond the lines is part of the picture pushed outward while the room is open (above the ground).
func _beyond(wall: Vector2) -> bool:
	return wall.y <= cell.x or wall.x >= cell.y


## How far each side (left, right) has been pushed out.
func _spread() -> Array:
	return [0.0 if left_stays else WIDEN * amount, (WIDEN + right_extra) * amount]


func _place_walls() -> void:
	var k := lowered
	layer.visible = k > 0.0 or amount > 0.0
	var foot: float = game.get_node("Strip").texture.get_height()
	var drop := (GROUND + GROUND_RULE - RULE.y) * k
	var verticals: Sprite2D = game.get_node("Strip/MoveableVert")
	var sliding := []
	var covered := []       # the foreground columns whose text has slid away: nothing is left for them to hide
	for i in 2:
		var has := i < walls.size() and k > 0.0
		_text[i].visible = has
		_paper[i].visible = has
		_ground[i].visible = has
		_ink[i].visible = has
		_lines[i].visible = has
		if not has:
			continue
		var wall: Vector2 = walls[i]
		var w := wall.y - wall.x
		# a column beyond the lines is in the picture pushed outward above the ground; below it, with the ground rule, it stays
		var top := GROUND if amount > 0.0 and _beyond(wall) else RULE.y
		var key: String = WALL_TEXT[wall.x]
		sliding.append(key)
		covered.append(_column_at(wall.x))
		var item: Dictionary = game.level.pieces[key]
		_text[i].texture = _text_home[key].texture
		_text[i].position = Vector2(item.x, item.y + drop)
		_text[i].region_rect = Rect2(0.0, 0.0, item.w, maxf(foot - item.y - drop, 0.0))      # the strip's foot cuts it off below
		_paper[i].position = Vector2(wall.x, top)
		_paper[i].size = Vector2(w + OVERHANG, foot - top)
		_ink[i].position = Vector2(wall.x, RULE.y + drop)
		_ink[i].region_rect = Rect2(wall.x, RULE.y, w, foot - RULE.y - drop)
		_lines[i].position = Vector2(wall.x, verticals.position.y + drop)
		_lines[i].region_rect = Rect2(wall.x - verticals.position.x, 0.0, w, verticals.texture.get_height())
		# the ground rule, copied from the plain stretch just beyond the column
		_ground[i].position = Vector2(wall.x, GROUND)
		_ground[i].region_rect = Rect2(wall.y + 4.0, GROUND, w + OVERHANG, GROUND_RULE)
		_ground[i].modulate.a = k
	for key in _text_home:
		_text_home[key].visible = not key in sliding
	for column in game.get_node("WallText").get_children():
		column.visible = not column in covered


## The foreground column (the papyrus and ink that hide the avatar behind a column of text) that stands over strip x `x`.
func _column_at(x: float) -> Node:
	for column in game.get_node("WallText").get_children():
		if column.position.x <= x and x < column.position.x + column.get_node("Papyrus").offset_right:
			return column
	return null
