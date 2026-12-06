## THE THREE WAYS A MINIGAME'S SCREEN WIDENS (the Procession's games use none of them; the camera only holds):
##  1. Zoom the figures, keep the frame: only the figures (the current one and those beside it in view) are brought
##     ScrollCamera.OPEN_ZOOM (1.2) closer, standing on the lowered ground. The caption band, the vignette's vertical double
##     lines, the ground rule and the text below are never scaled, only moved: they stay at walking size, drawn from pictures
##     taken before the view moves in (band_cover.gd; frame_shot.gd for the frame without the figures), the lines pushed
##     outward and lengthened to the lowered ground. This file (Survival 45, 52, 53 and 57) and the Prologue's balance.
##  2. Open screen: the same closer framing (OPEN_ZOOM), centred on the vignette, but the frame (vignette_frame.gd) moves
##     out to the edges of the screen, the text below drops away and everything else on the scroll is hidden. Survival 50
##     (survival.gd `open_arena`) and the Dangers close fights (lunge, twin, Apep, donkey, sheaf), which fit their own rows
##     to about the same zoom.
##  3. Full arena: the same frame across the whole screen with all the text hidden, and the whole height of the scroll
##     zoomed out to fit, so the figures shrink. Only four Dangers fights: the two crocodile games (e31, e32), the snakes that
##     creep (e35) and the beetles (e36).
##
## How mode 1 is made here. The camera holds still in a minigame; it keeps the vignette's middle and the row under the
## rule under the captions where they stood and zooms by OPEN_ZOOM (survival.gd `_update_camera`), so every live figure grows
## about them. Everything that must not grow is hidden live (Strip, WallText, SpliceLines, the captions and the signs on
## the columns) and drawn from two pictures at walking size: `band` (the rows above the caption rule, from the screen) and
## `frame` (the rows below it, from a viewport without the figures, under them). Each frame the pieces are laid where the
## zoomed geometry puts the lines: the part beyond each double line moved out with it, the lines lengthened by repeating a
## stretch, papyrus between, the ground rule and the text below set lower as they were. The figures of the spells beyond
## the lines are live nodes, moved out with the lines and drawn as near them as at walking size.
##
## The vignette opens out a little: halfway between the Procession (which doesn't) and Dangers (whose vignette fills the
## screen). The columns of vertical text beside a vignette (WALLS) slide down first, each whole with its papyrus, the
## rules that stand in it and the sail signs drawn in it: the part above the ground and the text below it together, until
## its top rests just under the double ground line, which the gap-stoppers (their own layer in the .mdp) carry across where
## the column stood. Nothing else is put where the column was: the papyrus shows. Then the lines spread. The left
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
const GROUND := 526.0                ## ... and the double ground line's top, where it ends
const GROUND_BOTTOM := 546.0         ## the double ground line's lower edge (the gap-stoppers' last row + 1) ...
const REST := GROUND_BOTTOM + 2.0    ## ... and a slid column's top, 2 px under it (the author's)
const SEAM := 2.0                    ## screen px the caption band's middle piece is cut short at each side, fresh papyrus over the gap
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
const SIGNS := ["breath_loc1", "breath_loc2", "breath_loc3", "breath_loc4"]   ## the sail signs: those standing in a column slide with it
const CENTRED := [52, 53, 57]        ## the view slides to centre on these once opened
const STOPPERS := "res://assets/survival/figures/gap_stoppers.png"
const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")
const BAND_COVER := preload("res://scripts/band_cover.gd")
const FRAME_SHOT := preload("res://scripts/frame_shot.gd")

var game
var band                             ## the caption band at walking size over the closer view (band_cover.gd)
var frame                            ## the frame under the caption band (lines, ground rule, text) at walking size, under the figures
var _walk := {}                      ## the view the pictures were taken in: x, y, zoom
var _parts := []                     ## the frame's own sprites under the figures (captions, joins): in the picture, not live
var _hidden_parts := []              ## those of them that were showing, put back when the room closes
var _signs: Array[Sprite2D] = []     ## the signs of text on the sliding columns, left out while the frame is drawn from its picture
var _sign_home := {}                 ## each sail sign -> its y as drawn
var _neigh := []                     ## the figures beyond the double lines: node, home x, side (-1 left, 1 right), x distance from the line
var layer: Node2D                    ## above the scroll's foreground columns
var cell := Vector2.ZERO
var amount := 0.0                    ## 0 as drawn, 1 opened out
var walls: Array = []                ## this vignette's columns (WALLS)
var left_stays := false              ## its left double line stays (LEFT_STAYS)
var right_extra := 0.0               ## how much further its right double line moves out (RIGHT_EXTRA)
var lowered := 0.0                   ## 0 the columns as drawn, 1 slid down
var _paper: Array[ColorRect] = []    ## each sliding column's papyrus, under its ink
var _ink: Array[Sprite2D] = []       ## each whole column from the strip, sliding down
var _lines: Array[Sprite2D] = []     ## and the rules standing beside it (the strip's moveable verticals), sliding with it
var _stops: Array[Sprite2D] = []     ## the gap-stoppers: the double ground line carried across where each column stood (under it)
var _stoppers: Dictionary            ## their picture's place and the x range of each stretch (level.json `gap_stoppers`)
var _vert_rest: Array[Sprite2D] = [] ## the moveable verticals beside the sliding columns, drawn instead of the whole layer while they are slid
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
	for key in WALL_TEXT.values() + STILL_TEXT:      # the columns of text where they stand (WallText in the scene): in the foreground, over the avatar as the columns are
		_text_home[key] = game.get_node("WallText/Spell%s/%s" % [key.substr(5, 2), key])
	_stoppers = game.level.gap_stoppers
	for key in SIGNS:
		_sign_home[game.pieces[key]] = game.pieces[key].position.y
	var verticals: Sprite2D = game.get_node("Strip/MoveableVert")
	for i in 3:      # the layer either side of a pair of columns, and between them
		var rest := Sprite2D.new()
		rest.centered = false
		rest.region_enabled = true
		rest.region_filter_clip_enabled = true
		rest.texture = verticals.texture
		rest.visible = false
		verticals.add_sibling(rest)
		_vert_rest.append(rest)
	for i in 2:      # a pair of columns at the most
		var paper := ColorRect.new()
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(paper)
		_paper.append(paper)
		for kind in 3:
			var w := Sprite2D.new()
			w.centered = false
			w.region_enabled = true
			w.region_filter_clip_enabled = true    # no hairline from the rules beside it
			w.texture = load(STOPPERS) if kind == 0 else game.get_node("Strip/MoveableVert").texture if kind == 2 else game.get_node("Strip").texture
			layer.add_child(w)
			[_stops, _ink, _lines][kind].append(w)
		var text := Sprite2D.new()      # over its papyrus and its rules
		text.centered = false
		text.region_enabled = true
		text.region_filter_clip_enabled = true
		layer.add_child(text)
		_text.append(text)
	layer.visible = false
	band = BAND_COVER.new(game, game.get_node("Papyrus").material)
	frame = BAND_COVER.new(game, game.get_node("Papyrus").material, 0)
	game.move_child(frame.node, game.get_node("Figures").get_index())      # drawn over the strip, under every figure


## The vignette of spell `sp` opens out, once the held view has been drawn.
func open(sp: int) -> void:
	_token += 1
	var token := _token
	cell = CELLS[sp]
	walls = WALLS.get(sp, [])
	left_stays = sp in LEFT_STAYS
	right_extra = RIGHT_EXTRA.get(sp, 0.0)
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
	await _take_pictures()
	if token != _token:
		band.release()
		frame.release()
		return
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


## The view as it is, at walking size: the caption band with its captions as drawn (a picture of the screen), and the frame
## under it (the strip, lines, ground rule and text, the sliding columns included) from a picture without the figures.
## The figures themselves stay live, and the camera brings them closer (survival.gd `_update_camera`). The figures beyond
## the double lines are gathered to be pushed out with them.
func _take_pictures() -> void:
	var vp_size: Vector2 = game.get_viewport_rect().size
	var img: Image = null
	if DisplayServer.get_name() != "headless":
		img = game.get_viewport().get_texture().get_image()
	var cam: Camera2D = game.camera
	_walk = {"x": cam.position.x, "y": cam.position.y, "z": cam.zoom.x}
	var rule_y: float = (RULE.y - cam.position.y) * cam.zoom.x + vp_size.y / 2.0
	band.hold(img, game.hud.top_height(), rule_y)
	_gather_neighbours()
	_parts = _frame_parts()
	var hidden: Array = [game.get_node("Avatar")]      # everything but the frame's own parts is left out of its picture
	for item: CanvasItem in game.get_node("Figures").find_children("*", "CanvasItem", true, false):
		if not item in _parts and not _parts.any(func(p): return item.is_ancestor_of(p)):
			hidden.append(item)
	var free: Image = await FRAME_SHOT.take(game, hidden)
	frame.hold(free, rule_y, vp_size.y)
	if frame.held:      # the live strip, columns, captions and joins are drawn in the picture now
		_hide_live(true)
		_hide_signs()
	game.open_anchor_x = (cell.x - (0.0 if left_stays else WIDEN) + cell.y + WIDEN + right_extra) / 2.0


## The parts of the figures' nodes that are the frame's: the captions' text and the joins' lines. They are drawn in
## the frame's picture, at walking size, and not live.
func _frame_parts() -> Array:
	var parts := []
	for item: CanvasItem in game.get_node("Figures").find_children("*", "Sprite2D", true, false):
		if item.name.contains("caption") or item.name.begins_with("Line"):
			parts.append(item)
	return parts


## The scroll's own frame, hidden while the picture of it is drawn.
func _hide_live(hidden: bool) -> void:
	for name in ["Strip", "WallText", "SpliceLines"]:
		game.get_node(name).visible = not hidden
	if hidden:
		_hidden_parts = _parts.filter(func(p): return p.visible)
	for part: CanvasItem in _hidden_parts:
		part.visible = not hidden
	if not hidden:
		_hidden_parts.clear()


## The signs of the text that stand on the columns slid down (breath_loc, drawn in the column): the picture has them with
## the column, so the live ones, left standing where the column was, are left out.
func _hide_signs() -> void:
	_signs.clear()
	for key in SIGNS:
		var sprite: Sprite2D = game.pieces.get(key)
		if sprite == null or not sprite.visible:
			continue
		var at: Vector2 = (sprite.get_global_transform() * sprite.get_rect()).get_center()
		for wall: Vector2 in walls:
			if at.x >= wall.x and at.x <= wall.y and at.y > RULE.y:
				sprite.visible = false
				_signs.append(sprite)


## The figures of the spells beyond the double lines (their middle outside the vignette), each with its distance from the
## line nearest it: they are pushed out with the lines, and drawn as close to them as at walking size.
func _gather_neighbours() -> void:
	_neigh.clear()
	for node: Node2D in game.get_node("Figures").get_children():
		var spans := []
		for sprite: Node in [node] + node.find_children("*", "Sprite2D", true, false):
			var s := sprite as Sprite2D
			if s != null and s.texture != null and not s.name.contains("caption"):
				spans.append(s.get_global_transform() * s.get_rect())
		if spans.is_empty():
			continue
		var all: Rect2 = spans[0]
		for r: Rect2 in spans:
			all = all.merge(r)
		var middle := all.get_center().x
		if middle >= cell.x and middle <= cell.y:
			continue
		var left := middle < cell.x
		_neigh.append({"node": node, "home": node.position.x, "side": -1.0 if left else 1.0,
			"gap": middle - (cell.x + DOUBLE if left else cell.y - DOUBLE)})


## Each figure beyond the lines is pushed out with them, and not carried further by the closer view: the view keeps
## its distance from the line, scaled up by it, so it is brought back by what the scaling added.
func _place_neighbours(k: float) -> void:
	var spread := _spread()
	var closer := 1.0 - 1.0 / lerpf(1.0, SCROLL_CAMERA.OPEN_ZOOM, k)
	for n in _neigh:
		if is_instance_valid(n.node):
			n.node.position.x = n.home + n.side * spread[0 if n.side < 0.0 else 1] - n.gap * closer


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
	_place_neighbours(k)
	_place_walls()
	if k <= 0.0:
		band.release()
		frame.release()
		game.open_anchor_x = INF
		_hide_live(false)
		for sign in _signs:
			sign.visible = true
		_signs.clear()
		for n in _neigh:
			if is_instance_valid(n.node):
				n.node.position.x = n.home
		_neigh.clear()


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
	band.cut(Rect2(was_l + SEAM, y50, width - 2.0 * SEAM, band.bottom - y50), Vector2(from + SEAM, y50))      # (its edges are the old lines' edges: no seam)
	for gap in [Vector2(line_l, from + SEAM), Vector2(from + width - SEAM, line_r)]:
		var w: float = gap.y - gap.x
		band.fill(Rect2(gap.x - 1.0, y50, w + 2.0, y180 - y50))
		band.cut(Rect2(was_l + 4.0 * walking, y180, minf(w, width - 8.0 * walking), band.bottom - y180),
			Vector2(gap.x, y180), 2)
	band.end()
	_place_frame(line_l, line_r, was_l, was_r)


## The frame under the caption rule at walking size, the lines moved out and the ground lowered (band_cover.gd `lay_frame`).
func _place_frame(line_l: float, line_r: float, was_l: float, was_r: float) -> void:
	if not frame.held:
		return
	frame.follow()
	var walking: float = _walk.z
	var ground: float = frame.top + (GROUND - RULE.y) * walking       # the ground rule's screen row as it was
	frame.lay_frame(was_l, was_r, line_l, line_r, ground, (game.camera.zoom.x - walking) * (GROUND - RULE.y))


## The columns slide down with their papyrus, rules and sail signs: at k 1 each one's top rests under the ground rule, which
## fades in across where it stood; the strip's foot cuts it off below.
func _set_walls(k: float) -> void:
	lowered = k
	_place_walls()


## How far each side (left, right) has been pushed out.
func _spread() -> Array:
	return [0.0 if left_stays else WIDEN * amount, (WIDEN + right_extra) * amount]


func _place_walls() -> void:
	var k := lowered
	layer.visible = k > 0.0 and not frame.held      # (the picture of the frame holds them while the room is open)
	var foot: float = game.get_node("Strip").texture.get_height()
	var drop := (REST - RULE.y) * k
	var verticals: Sprite2D = game.get_node("Strip/MoveableVert")
	var sliding := []
	var covered := []       # the foreground columns whose text has slid away: nothing is left for them to hide
	for i in 2:
		var has := i < walls.size() and k > 0.0
		_paper[i].visible = has
		_text[i].visible = has
		_stops[i].visible = has
		_ink[i].visible = has
		_lines[i].visible = has
		if not has:
			continue
		var wall: Vector2 = walls[i]
		var w := wall.y - wall.x
		var key: String = WALL_TEXT[wall.x]
		sliding.append(key)
		covered.append(_column_at(wall.x))
		var item: Dictionary = game.level.pieces[key]
		var column: Node = _column_at(wall.x)
		var paper: ColorRect = column.get_node("Papyrus")
		var paper_top := RULE.y + drop
		_paper[i].material = paper.material
		_paper[i].position = Vector2(wall.x, paper_top)
		_paper[i].size = Vector2(w, maxf(minf(column.position.y + paper.offset_bottom + drop, foot) - paper_top, 0.0))
		_text[i].texture = _text_home[key].texture
		_text[i].position = Vector2(item.x, item.y + drop)
		_text[i].region_rect = Rect2(0.0, 0.0, item.w, maxf(foot - item.y - drop, 0.0))      # the strip's foot cuts it off below
		_ink[i].position = Vector2(wall.x, RULE.y + drop)
		_ink[i].region_rect = Rect2(wall.x, RULE.y, w, foot - RULE.y - drop)
		_lines[i].position = Vector2(wall.x, verticals.position.y + drop)
		_lines[i].region_rect = Rect2(wall.x - verticals.position.x, 0.0, w, verticals.texture.get_height())
		# the double ground line across the stretch the column leaves (the gap-stoppers' picture, the stretch under this column)
		var stretch := _stretch(wall)
		_stops[i].position = Vector2(stretch[0], _stoppers.y)
		_stops[i].region_rect = Rect2(stretch[0] - _stoppers.x, 0.0, stretch[1] - stretch[0], _stoppers.h)
		_stops[i].modulate.a = k
	for key in _text_home:
		_text_home[key].visible = not key in sliding
	for column in game.get_node("WallText").get_children():
		column.visible = not column in covered
	_place_signs(drop if not covered.is_empty() else 0.0)
	_split_verticals(verticals, walls if not covered.is_empty() else [])


## The sail signs drawn in a sliding column go down with it, `drop` px (under its papyrus: the column's text draws them).
func _place_signs(drop: float) -> void:
	for sprite: Sprite2D in _sign_home:
		var home: float = _sign_home[sprite]
		var at := (sprite.get_global_transform() * sprite.get_rect()).get_center().x
		var inside := walls.any(func(wall: Vector2): return at >= wall.x and at <= wall.y and home > RULE.y)
		sprite.position.y = home + (drop if inside else 0.0)


## While columns are slid, the moveable verticals are drawn without their stretch under each column (its rules slide
## with it, `_lines`); otherwise the layer is drawn whole.
func _split_verticals(verticals: Sprite2D, gone: Array) -> void:
	verticals.visible = gone.is_empty()
	var left := 0.0
	var width := float(verticals.texture.get_width())
	var cuts := gone.duplicate()
	cuts.sort_custom(func(a: Vector2, b: Vector2): return a.x < b.x)
	for i in _vert_rest.size():
		var rest := _vert_rest[i]
		var right: float = width if i >= cuts.size() else cuts[i].x - verticals.position.x
		rest.visible = not gone.is_empty() and i <= cuts.size() and right > left
		if rest.visible:
			rest.position = verticals.position + Vector2(left, 0.0)
			rest.region_rect = Rect2(left, 0.0, right - left, verticals.texture.get_height())
		if i < cuts.size():
			left = (cuts[i] as Vector2).y - verticals.position.x


## The x range (strip x) of the gap-stoppers' stretch that lies under the column `wall`.
func _stretch(wall: Vector2) -> Array:
	for run: Array in _stoppers.runs:
		if run[0] < wall.y and run[1] > wall.x:
			return run
	return [wall.x, wall.y]


## The foreground column (the papyrus and ink that hide the avatar behind a column of text) that stands over strip x `x`.
func _column_at(x: float) -> Node:
	for column in game.get_node("WallText").get_children():
		if column.position.x <= x and x < column.position.x + column.get_node("Papyrus").offset_right:
			return column
	return null
