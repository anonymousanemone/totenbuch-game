## The collapsed offering table of plate IV (spells 1-15): rebuild the heap piece by piece.
##
## The loose pieces lie on the floor between the two pairs of bouquets as physics bodies, at any
## angle. A piece snaps back into its place, upright, only when everything it rests on is already
## there (`rests_on`, worked out by .claude/skills/build-levels/extract_procession.py); set down too early it topples
## and falls back to the floor. The palm frond starts lying on the upper shelf (the register line
## above the picture) and goes on last. Everything else starts on the floor: at first the pieces
## fall through the shelf. After that it holds whatever is let go above it; only a piece in hand crosses it.
## The goose-bearer beside the lector holds a loaf from the heap; his goose lies among the
## fallen offerings. With neither in his arms, the clothes they cover show. Positions are strip
## pixels; the pieces come from level.json `table`.
class_name OfferingTable
extends Node2D

const TRACE := preload("res://scripts/playtest_trace.gd")
signal changed

const SNAP := 35.0           ## how near its place a piece must be set down to go in
const SPEAK_FADE_IN := 0.3   ## the lector beside the table shows a piece that can go on now
const SPEAK_HOLD := 2.5
const SPEAK_FADE_OUT := 0.6
const SEED := 7              ## the same scatter every time
const PIECE_LAYER := 2       ## loose pieces collide with each other and the floor, nothing else
const SHELF_LAYER := 4       ## the upper register line, a platform
const FLOOR_DEPTH := 400.0   ## px of solid floor under the ground line, so a fast piece cannot pass through it
const LOST_MARGIN := 40.0    ## px past the table scene's edges (or below the ground) at which a piece counts as lost
const ROUND_BREADS := ["t03", "t04", "t05", "t06"]

var _descriptions = preload("res://scripts/descriptions.gd").new("procession")
var objects := {}
var bearer_rect := Rect2()
var lector_rect := Rect2()
var _centered := {}

var pieces := {}             ## id -> {rect, kind, name, rests_on, hull}
var placed := {}             ## target slot id -> true
var used_breads := {}        ## loose bread id -> lower slot id
var bearer := ""             ## what the goose-bearer holds: a table piece id, "goose" or ""
var floor_x := Vector2.ZERO  ## the physics floor, extending to the goose-bearer (x from, x to)
var _scatter_x := Vector2.ZERO  ## starting positions over the table between the bouquets
var view := Vector2.ZERO     ## the table scene (x from, x to)
var header := Vector2(50.0, 178.0)  ## the empty band above the picture (rows), where pieces can lie
var ground := 526.0

var _held := ""              ## what the player carries: a table piece id, "goose" or ""
var _held_from := ""         ## "floor", "parked" or "bearer"
var _last_park := {}         ## id -> where it last lay there (centre)
var _frond_home := Vector2.INF  ## where the frond lies on the shelf at first (centre)
var _tex := {}               ## id -> Texture2D (and "goose")
var _ink_tex := {}           ## id -> the drawing's ink alone, no papyrus fill (for the lector to show)
var _img := {}               ## id -> Image, for clicking on the ink only
var _goose_rect: Rect2
var _goose_hull: PackedVector2Array  ## the goose's outline (the table pieces have theirs from the cutter)
var _clothes_rect: Rect2
var _speech: Rect2
var _speak_i := 0
var _speak_tween: Tween

var _authored := {}           ## saved placement sprites, hidden until restored in play
var _placed_layer: Node2D
var _bodies: Node2D
var _bearer_sprite: Sprite2D
var _clothes: Sprite2D
var _held_sprite: Sprite2D
var _speak: Sprite2D
var _placement_imprint: Sprite2D


func setup(table: Dictionary, goose: Rect2, ground_y: float, nodes: Dictionary, bearer_bounds := Rect2(), lector_bounds := Rect2()) -> void:
	ground = ground_y
	bearer_rect = bearer_bounds
	lector_rect = lector_bounds
	_scatter_x = Vector2(table.floor[0], table.floor[1])
	floor_x = Vector2(table.floor[0], maxf(table.floor[1], bearer_rect.end.x))
	_goose_rect = goose
	_clothes_rect = Rect2(nodes.clothes.position, nodes.clothes.texture.get_size())
	var s: Dictionary = table.speech
	_speech = Rect2(s.x, s.y, s.w, s.h)
	view = Vector2(table.view[0], table.view[1]) if table.has("view") else floor_x
	if table.has("header"):
		header = Vector2(table.header[0], table.header[1])
	for id in table.pieces:
		var p: Dictionary = table.pieces[id]
		var hull := PackedVector2Array()
		for i in range(0, p.hull.size(), 2):
			hull.append(Vector2(p.hull[i], p.hull[i + 1]))
		var authored: Sprite2D = nodes[id]
		_authored[id] = authored
		var target: Vector2 = nodes.frond_place.position if p.kind == "frond" else authored.position
		pieces[id] = {"rect": Rect2(target, authored.texture.get_size()), "kind": p.kind, "name": p.name,
			"rests_on": p.rests_on, "hull": hull}
		_tex[id] = authored.texture
	_tex.goose = nodes.goose.texture
	_tex.clothes = nodes.clothes.texture
	for id in _tex:
		_img[id] = _tex[id].get_image()
	_goose_hull = _outline(_img.goose)
	for id in pieces:   # the frond lies in the band above at first
		if pieces[id].kind == "frond" and table.has("frond_rest"):
			_last_park[id] = nodes[id].position + _tex[id].get_size() / 2.0
			_frond_home = _last_park[id]

	_placed_layer = $Layout
	_bodies = $Bodies
	for id in pieces.keys() + ["goose"]:
		var item := MoveableObject.new()
		add_child(item)
		var authored: Sprite2D = nodes[id]
		item.setup(id, authored)
		_centered[id] = nodes[id].centered
		if id != "goose":
			item.set_to_loc(nodes[id].get_parent(), Transform2D(0.0, pieces[id].rect.position), 0)
		if id in ROUND_BREADS:
			var token: Sprite2D = authored.duplicate() as Sprite2D
			token.name = id + "_loose"
			token.visible = false
			authored.get_parent().add_child(token)
			item.setup(id, token)
		objects[id] = item
	_build_floor()
	_clothes = nodes.clothes
	_bearer_sprite = nodes.held_loaf
	_placement_imprint = Sprite2D.new()
	_placement_imprint.modulate = UI.inked(UI.FAINT_INK)
	_placement_imprint.visible = false
	add_child(_placement_imprint)
	_speak = nodes.table_speech
	_held_sprite = nodes.table_held
	_held_sprite.z_index = 10
	nodes.goose.visible = false   # its loose physics body is spawned by reset()


func reset() -> void:
	for c in _placed_layer.get_children():
		if c.has_meta("success_flash"):
			var flash: Tween = c.get_meta("success_flash")
			if flash and flash.is_valid():
				flash.kill()
			c.remove_meta("success_flash")
		c.modulate = Color.WHITE
		c.visible = false
	for b in _bodies.get_children():
		b.queue_free()
	_let_go()
	for item in objects.values():
		item.reset()
		item.sprite.visible = false
		item.sprite.centered = _centered[item.id]
	placed.clear()
	used_breads.clear()
	_speak_i = 0
	_stop_speaking()
	bearer = ""
	var loose: Array = []
	for id in pieces:
		match pieces[id].kind:
			"held": bearer = id
			"loose": loose.append(id)
	loose.append("goose")
	# drop them from a little above the floor, a few at a time, and let them settle
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var per_row := 6
	for i in loose.size():
		var x := lerpf(_scatter_x.x + 50.0, _scatter_x.y - 50.0, (float(i % per_row) + rng.randf_range(0.1, 0.9)) / per_row)
		var y := ground - 60.0 - 110.0 * floorf(i / float(per_row))
		_spawn(loose[i], Vector2(x, y), rng.randf_range(-PI, PI), true)
	for id in pieces:
		if pieces[id].kind == "frond":
			_park(id, _last_park.get(id, Vector2(lerpf(view.x, view.y, 0.5), header.y)))
	_show_bearer()
	changed.emit()


## Viewing: the table as drawn, every piece in place and the goose in the bearer's arms.
func restore() -> void:
	reset()
	for b in _bodies.get_children():
		b.hide()
		b.queue_free()
	for id in pieces:
		placed[id] = true
		objects[id].place()
		objects[id].lock_in_place()
		_authored[id].visible = true
	bearer = "goose"
	_bearer_sprite = null      # the loaf that was in his hands is on the table now: _show_bearer must not hide it
	_show_bearer()
	objects.goose.set_to_loc(_bearer_sprite.get_parent(), _bearer_sprite.transform, 0)
	objects.goose.place()
	objects.goose.lock_in_place()


## What the menu button keeps: the pieces set on the table and what the goose-bearer holds ("" empty, the loaf, "goose").
## What lies loose falls back as at the start, and a piece in hand goes back first. Empty while the table is as it began.
func save_state() -> Dictionary:
	put_back()
	if placed.is_empty() and pieces.get(bearer, {}).get("kind", "") == "held":
		return {}
	return {"placed": placed.keys(), "used_breads": used_breads.duplicate(), "bearer": bearer}


## Puts a saved table back: the pieces in place, the bearer's hands as left, the rest scattered as at the start.
func load_state(state: Dictionary) -> void:
	reset()
	for id in state.placed:
		placed[id] = true
		if id in ROUND_BREADS:
			var source: String = id
			for token in state.get("used_breads", {}):
				if state.used_breads[token] == id:
					source = token
					break
			used_breads[source] = id
			objects[source].place()
			objects[source].lock_in_place()
			objects[source].sprite.visible = false
		else:
			objects[id].place()
			objects[id].lock_in_place()
		_authored[id].visible = true
	for b in _bodies.get_children():
		var body_id: String = b.get_meta("id")
		if (body_id in ROUND_BREADS and used_breads.has(body_id)) or (body_id not in ROUND_BREADS and placed.has(body_id)) or (body_id == "goose" and state.bearer == "goose"):
			b.hide()
			b.queue_free()
	if placed.keys().any(func(id): return pieces[id].kind == "held"):
		_bearer_sprite = null      # the loaf on the table is not the one in his hands: _show_bearer must not hide it
	bearer = state.bearer
	_show_bearer()
	if bearer == "goose":
		objects.goose.set_to_loc(_bearer_sprite.get_parent(), _bearer_sprite.transform, 0)
		objects.goose.place()
		objects.goose.lock_in_place()
	for id in pieces:   # the loaf, out of his hands and not on the table, lies on the floor
		if pieces[id].kind == "held" and not placed.has(id) and bearer != id:
			_fall(id, Vector2(lerpf(floor_x.x, floor_x.y, 0.5), ground - 200.0), false)


# ---------------------------------------------------------------- rules

## Everything this piece rests on is already in place (the frond goes on last).
func can_place(id: String) -> bool:
	if id in ROUND_BREADS:
		return not used_breads.has(id) and ROUND_BREADS.any(func(slot): return not placed.has(slot))
	if pieces[id].kind == "frond":
		return pieces.keys().all(func(o): return o == id or placed.has(o))
	return pieces[id].rests_on.all(func(o): return placed.has(o))


func complete() -> bool:
	return placed.size() == pieces.size()


func goose_returned() -> bool:
	return bearer == "goose"


## Pieces that could go on now, lowest first.
func stackable() -> Array:
	var out: Array = pieces.keys().filter(func(id):
		return (not used_breads.has(id) if id in ROUND_BREADS else not placed.has(id)) and can_place(id))
	out.sort_custom(func(a, b): return pieces[a].rect.end.y > pieces[b].rect.end.y \
		or (pieces[a].rect.end.y == pieces[b].rect.end.y and pieces[a].rect.position.x < pieces[b].rect.position.x))
	return out


## The drawing of a loose piece (or the frond) as it lies now, for the hover glow.
func sprite_of(id: String) -> Sprite2D:
	for b in _bodies.get_children():
		if b.get_meta("id") == id and not b.is_queued_for_deletion():
			return b.get_child(0)
	return null


## What the goose-bearer has in his arms (or the clothes they leave bare), for the hover glow.
func bearer_sprites() -> Array:
	return [_bearer_sprite] if _bearer_sprite else [_clothes]


## His clothes show only with nothing in his arms.
func clothes_showing() -> bool:
	return _clothes.visible


## Where the piece in hand was taken from: "floor", "parked" or "bearer".
func held_from() -> String:
	return _held_from


func holding() -> String:
	return _held


func held_name() -> String:
	return name_of(_held)


func name_of(id: String) -> String:
	if id == "goose":
		return "the goose"
	if id == "" or not pieces.has(id):
		return ""
	match pieces[id].kind:
		"frond": return "the palm frond"
		"held": return "the loaf"
	return ""


# ---------------------------------------------------------------- the player's hands

## The loose piece (or the frond) under the pointer, topmost first.
func pick(p: Vector2) -> String:
	var bodies := _bodies.get_children()
	for i in range(bodies.size() - 1, -1, -1):
		var b: RigidBody2D = bodies[i]
		if b.is_queued_for_deletion():
			continue
		if _ink_at(b.get_meta("id"), b.to_local(p) + _tex[b.get_meta("id")].get_size() / 2.0):
			return b.get_meta("id")
	return ""


func take(id: String) -> void:
	for b in _bodies.get_children():
		if b.get_meta("id") == id and not b.is_queued_for_deletion():
			var from: String = b.get_meta("from", "floor")
			_last_park[id] = b.position
			b.queue_free()
			_hold(id, from)
			return


## In the empty band above the picture, over the table scene: a piece can be laid there.
func in_header(p: Vector2) -> bool:
	return p.y >= header.x and p.y <= header.y and p.x >= view.x and p.x <= view.y


## Release the carried piece above the shelf; gravity settles it onto the platform.
func park(p: Vector2) -> void:
	var id := _held
	if id == "":
		return
	TRACE.drag_finish(id, p, "shelf", "parked")
	_let_go()
	_park(id, p)
	changed.emit()


## Set the carried piece down at p: into its place, toppling off, or onto the floor.
func drop_at(p: Vector2) -> String:
	var id := _held
	if id == "":
		return ""
	_let_go()
	if id in ROUND_BREADS:   # the breads need no support: one released over a filled slot just falls
		var target := _round_bread_slot_at(p, true)
		if target != "":
			TRACE.drag_finish(id, p, target, "placed")
			_place_round_bread(id, target)
			return "placed"
		TRACE.drag_finish(id, p, "floor", "dropped")
		_fall(id, p, false)
		return "dropped"
	if id != "goose" and p.distance_to(pieces[id].rect.get_center()) <= SNAP:
		if can_place(id):
			TRACE.drag_finish(id, p, id, "placed")
			_place(id)
			return "placed"
		TRACE.drag_finish(id, p, id, "toppled")
		_fall(id, pieces[id].rect.get_center(), true)
		return "toppled"
	TRACE.drag_finish(id, p, "floor", "dropped")
	_fall(id, p, false)
	return "dropped"


## The nearest bread slot within SNAP; `empty_only` skips the slots already filled.
func _round_bread_slot_at(p: Vector2, empty_only := false) -> String:
	var closest := ""
	var distance := SNAP
	for id in ROUND_BREADS:
		if empty_only and placed.has(id):
			continue
		var candidate: float = p.distance_to(pieces[id].rect.get_center())
		if candidate <= distance:
			closest = id
			distance = candidate
	return closest


func _place_round_bread(id: String, slot: String) -> void:
	if speaking() == id:
		_stop_speaking()
	used_breads[id] = slot
	placed[slot] = true
	objects[id].place()
	objects[id].lock_in_place()
	objects[id].sprite.visible = false
	var authored: Sprite2D = _authored[slot]
	authored.visible = true
	Sound.play("procession.offering.snap")
	UI.flash(authored)
	changed.emit()


## A valid piece snaps into place without waiting for mouse release. A bread snaps only into an empty slot,
## so passing over a filled one does nothing.
func snap_held(p: Vector2) -> bool:
	if _held == "" or _held == "goose" or not can_place(_held):
		return false
	if _held in ROUND_BREADS:
		if _round_bread_slot_at(p, true) == "":
			return false
	elif p.distance_to(pieces[_held].rect.get_center()) > SNAP:
		return false
	drop_at(p)
	return true


## The carried goose is within reach of the bearer's arms: set it down there without waiting for release.
func goose_in_reach(p: Vector2) -> bool:
	return _held == "goose" and p.distance_to(_goose_rect.get_center()) <= SNAP


## Esc: back where it came from.
func put_back() -> void:
	var id := _held
	var from := _held_from
	if id == "":
		return
	TRACE.drag_finish(id, get_global_mouse_position(), from, "restored", true)
	_let_go()
	if from == "bearer" and bearer == "":
		bearer = id
		_show_bearer()
	elif from == "parked":
		_park(id, _last_park[id])
	else:
		_fall(id, Vector2(lerpf(floor_x.x, floor_x.y, 0.5), ground - 200.0), false)
	changed.emit()


## The pieces set back in place, as drawn (with the `table` layer of the picture: the table whole).
func placed_sprites() -> Array:
	return placed.keys().map(func(id): return _authored[id]).filter(func(s): return s.visible)


## The goose-bearer: borrow/return his loaf, or return his goose and drop any displaced loaf.
## Returns what happened: "took", "gave", "swapped", "full", "wrong", "empty", "has_goose".
func bearer_act() -> String:
	if _held == "":
		if bearer == "":
			return "empty"
		if bearer == "goose":
			return "has_goose"
		var loaf := bearer
		bearer = ""
		_show_bearer()
		_hold(loaf, "bearer")
		return "took"
	if _held != "goose":
		return "wrong"
	TRACE.drag_finish(_held, get_global_mouse_position(), "goose_man", "placed")
	_let_go()
	var had := bearer
	bearer = "goose"
	_bearer_sprite = null      # the loaf that was in his hands is on the table now: _show_bearer must not hide it
	_show_bearer()
	objects.goose.set_to_loc(_bearer_sprite.get_parent(), _bearer_sprite.transform, 0)
	objects.goose.place()
	objects.goose.lock_in_place()
	if had != "":
		drop_before_bearer(had)
		return "swapped"
	changed.emit()
	return "gave"


## The lector beside the table shows, in front of him, one piece that can go on now; asked
## again he shows the next. False when there is nothing left to stack.
func speak() -> bool:
	var can := stackable()
	if can.is_empty():
		return false
	var id: String = can[_speak_i % can.size()]
	_speak_i += 1
	_stop_speaking()
	var size: Vector2 = _tex[id].get_size()
	var s := minf(1.0, minf(_speech.size.x / size.x, _speech.size.y / size.y))
	_placement_imprint.texture = _tex[id]
	var imprint_slot: String = id
	if id in ROUND_BREADS:
		imprint_slot = ROUND_BREADS.filter(func(slot): return not placed.has(slot))[0]
	_placement_imprint.position = pieces[imprint_slot].rect.get_center()
	_placement_imprint.modulate = Color(UI.inked(UI.FAINT_INK), 0.0)
	_placement_imprint.visible = true
	_speak.texture = _ink_only(id)
	_speak.scale = Vector2(s, s)
	_speak.position = _speech.get_center()
	_speak.modulate = Color(UI.inked(UI.RED), 0.0)   # in red ink, like the plumed lector's signs
	_speak.visible = true
	_speak.set_meta("id", id)
	_speak_tween = create_tween()
	_speak_tween.tween_property(_speak, "modulate:a", 1.0, SPEAK_FADE_IN)
	_speak_tween.parallel().tween_property(_placement_imprint, "modulate:a", UI.FAINT_INK.a, SPEAK_FADE_IN)
	_speak_tween.tween_interval(SPEAK_HOLD)
	_speak_tween.tween_property(_speak, "modulate:a", 0.0, SPEAK_FADE_OUT)
	_speak_tween.parallel().tween_property(_placement_imprint, "modulate:a", 0.0, SPEAK_FADE_OUT)
	_speak_tween.tween_callback(func():
		_speak.visible = false
		_placement_imprint.visible = false)
	return true


## What the lector is showing now ("" when nothing).
func speaking() -> String:
	return _speak.get_meta("id", "") if _speak.visible else ""


func _process(_delta: float) -> void:
	if _held != "":
		objects[_held].move_held(get_global_mouse_position())
	# a piece scattered at the start takes up the shelf once it has fallen wholly below it
	for b in _bodies.get_children():
		if b.has_meta("through") and b.position.y - b.get_meta("through") > header.y + 8.0:
			b.collision_mask |= SHELF_LAYER
			b.remove_meta("through")
	_recover_lost()


## Last resort: a piece that has left the table scene (off its sides, or under the floor) goes back where it began: the
## frond to its place on the shelf, anything else dropped onto the middle of the floor.
func _recover_lost() -> void:
	var left := minf(view.x, floor_x.x) - LOST_MARGIN
	var right := maxf(view.y, floor_x.y) + LOST_MARGIN
	for b in _bodies.get_children():
		if b.is_queued_for_deletion():
			continue
		var p: Vector2 = b.position
		if p.x >= left and p.x <= right and p.y <= ground + LOST_MARGIN:
			continue
		var id: String = b.get_meta("id")
		b.queue_free()
		if id in pieces and pieces[id].kind == "frond" and _frond_home != Vector2.INF:
			_park(id, _frond_home)
		else:
			_fall(id, Vector2(lerpf(floor_x.x, floor_x.y, 0.5), ground - 200.0), false)
		TRACE.event("automatic_assist", {"message": "procession.offering_recovered", "piece": id})


# ---------------------------------------------------------------- internals

func _hold(id: String, from: String) -> void:
	if objects[id].locked_in_place:
		return
	_held = id
	_held_from = from
	var item: MoveableObject = objects[id]
	_held_sprite = item.sprite
	_held_sprite.centered = true
	item.hold()
	TRACE.drag_start(id, get_global_mouse_position())
	item.move_held(get_global_mouse_position())
	_held_sprite.visible = true
	changed.emit()


func _let_go() -> void:
	if _held != "":
		objects[_held].cancel_hold()
		_held_sprite.centered = _centered[_held]
		_held_sprite.visible = false
	_held = ""
	_held_from = ""
	if is_instance_valid(_held_sprite):
		_held_sprite.visible = false


func _place(id: String) -> void:
	if speaking() == id:
		_stop_speaking()
	placed[id] = true
	objects[id].place()
	objects[id].lock_in_place()
	Sound.play("procession.offering.snap")
	var s: Sprite2D = _authored[id]
	s.visible = true
	UI.flash(s)
	changed.emit()


## Every unplaced piece falls under gravity, including the frond.
func _fall(id: String, at: Vector2, topple: bool) -> void:
	var half: float = _tex[id].get_size().x / 2.0
	at.x = clampf(at.x, floor_x.x + minf(half, 60.0), floor_x.y - minf(half, 60.0))
	at.y = minf(at.y, ground - 20.0)
	var b := _spawn(id, at, 0.0)
	if topple:
		Sound.play("procession.offering.topple")
	if topple:  # it slides off the side it overhangs and turns over
		var side := -1.0 if randf() < 0.5 else 1.0
		b.linear_velocity = Vector2(side * 70.0, -20.0)
		b.angular_velocity = side * 2.5
	changed.emit()


## `through`: it falls through the shelf until it is below it (the scatter at the start).
func _spawn(id: String, at: Vector2, rot: float, through := false) -> RigidBody2D:
	var b := RigidBody2D.new()
	b.set_meta("id", id)
	b.collision_layer = PIECE_LAYER
	b.collision_mask = PIECE_LAYER if through else PIECE_LAYER | SHELF_LAYER
	if through:   # how far its drawing can reach above its centre, at any angle
		b.set_meta("through", _tex[id].get_size().length() / 2.0)
	b.position = _clear_lector(id, at)
	b.rotation = rot
	var mat := PhysicsMaterial.new()
	mat.friction = 0.9
	mat.bounce = 0.05
	b.physics_material_override = mat
	b.angular_damp = 1.5
	b.continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE   # a fast or thin piece (the frond) cannot step through the floor
	var sprite := Sprite2D.new()
	sprite.texture = _tex[id]
	b.add_child(sprite)
	var shape := CollisionPolygon2D.new()
	var size: Vector2 = _tex[id].get_size()
	var hull: PackedVector2Array = pieces[id].hull if pieces.has(id) else _goose_hull
	if hull.size() < 3:
		hull = PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	var centred := PackedVector2Array()
	for v in hull:
		centred.append(v - size / 2.0)
	shape.polygon = centred
	b.add_child(shape)
	_bodies.add_child(b)
	return b


func _clear_lector(id: String, at: Vector2) -> Vector2:
	if not lector_rect.has_area():
		return at
	var half: Vector2 = _tex[id].get_size() / 2.0
	var blocked := lector_rect.grow(half.length() + 4.0)
	if blocked.has_point(at):
		var left := blocked.position.x
		var right := blocked.end.x
		at.x = left if absf(at.x - left) < absf(at.x - right) else right
		at.x = clampf(at.x, floor_x.x + minf(half.x, 60.0), floor_x.y - minf(half.x, 60.0))
	return at


func drop_before_bearer(id: String) -> void:
	_fall(id, Vector2(bearer_rect.get_center().x, ground - 80.0), false)


func reject_held() -> void:
	var id := _held
	if id == "":
		return
	TRACE.drag_finish(id, get_global_mouse_position(), "goose_man", "blocked")
	_let_go()
	drop_before_bearer(id)


func placed_at(p: Vector2) -> String:
	for id in placed:
		if _descriptions.hit(_authored[id], p):
			return id
	return ""


func loaf_at(p: Vector2) -> bool:
	return bearer != "" and bearer != "goose" and _descriptions.hit(_bearer_sprite, p)


func goose_at(p: Vector2) -> bool:
	if bearer != "goose":
		return false
	# The bearer display is a separate sprite; inspect its ink before the whole figure.
	return _descriptions.hit(_bearer_sprite, p)


func _build_floor() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = PIECE_LAYER
	body.collision_mask = 0
	add_child(body)
	var w := floor_x.y - floor_x.x
	var barriers := [
		Rect2(floor_x.x - 40.0, ground, w + 80.0, FLOOR_DEPTH),  # the floor
		Rect2(floor_x.x - 40.0, -600.0, 40.0, ground + 660.0),   # the bouquets on the left ...
		Rect2(floor_x.y, -600.0, 40.0, ground + 660.0),          # ... and on the right
	]
	if lector_rect.has_area():
		barriers.append(lector_rect)
	for r in barriers:
		var c := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		c.shape = shape
		c.position = r.get_center()
		body.add_child(c)

	# Only a piece in the player's hands can pass through this register.
	var platform := StaticBody2D.new()
	platform.collision_layer = SHELF_LAYER
	platform.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shelf := RectangleShape2D.new()
	shelf.size = Vector2(view.y - view.x, 8.0)
	collision.shape = shelf
	collision.position = Vector2((view.x + view.y) / 2.0, header.y + 4.0)
	platform.add_child(collision)
	add_child(platform)


func _park(id: String, at: Vector2) -> void:
	var half: Vector2 = _tex[id].get_size() / 2.0
	var c := at
	c.x = clampf(c.x, view.x + half.x, maxf(view.x + half.x, view.y - half.x))
	c.y = clampf(c.y, header.x + half.y, maxf(header.x + half.y, header.y - half.y))
	var body := _spawn(id, c, 0.0)
	body.set_meta("from", "parked")
	_last_park[id] = c


func _show_bearer() -> void:
	_clothes.visible = bearer == ""
	if _bearer_sprite:
		_bearer_sprite.hide()
	_bearer_sprite = null
	if bearer != "":
		_bearer_sprite = objects[bearer].sprite
		_bearer_sprite.centered = true
		_bearer_sprite.visible = true
		_bearer_sprite.position = _goose_rect.get_center()
		if bearer != "goose":  # a loaf sits in his hands, where the goose's body is (not its neck)
			var w: float = _tex[bearer].get_size().x
			_bearer_sprite.position.x = _goose_rect.end.x - w / 2.0 - 10.0


func _stop_speaking() -> void:
	if _speak_tween and _speak_tween.is_valid():
		_speak_tween.kill()
	if _speak:
		_speak.visible = false
	if _placement_imprint:
		_placement_imprint.visible = false


## The convex outline of a picture's ink, in its own top-left frame.
func _outline(img: Image) -> PackedVector2Array:
	var points := PackedVector2Array()
	for y in img.get_height():   # each row's outermost ink is enough for a convex outline
		var row := range(img.get_width()).filter(func(x): return img.get_pixel(x, y).a > 0.2)
		if not row.is_empty():
			points.append_array([Vector2(row[0], y), Vector2(row[-1] + 1, y), Vector2(row[0], y + 1), Vector2(row[-1] + 1, y + 1)])
	var hull := Geometry2D.convex_hull(points)
	hull.resize(hull.size() - 1)   # convex_hull repeats the first point at the end
	return hull


## Is there ink at this pixel of the piece's picture (its own top-left frame)?
## The piece's lines alone: dark pixels kept as ink, the papyrus fill made clear.
func _ink_only(id: String) -> Texture2D:
	if not _ink_tex.has(id):
		var img: Image = (_img[id] as Image).duplicate()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				var ink := clampf((0.7 - c.get_luminance()) / 0.45, 0.0, 1.0)
				img.set_pixel(x, y, Color(UI.INK, c.a * ink))
		_ink_tex[id] = ImageTexture.create_from_image(img)
	return _ink_tex[id]


func _ink_at(id: String, local: Vector2) -> bool:
	var img: Image = _img[id]
	var x := int(local.x)
	var y := int(local.y)
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return false
	# a little slack round thin strokes: any ink within 3 px
	for dy in range(-3, 4, 3):
		for dx in range(-3, 4, 3):
			var xx := clampi(x + dx, 0, img.get_width() - 1)
			var yy := clampi(y + dy, 0, img.get_height() - 1)
			if img.get_pixel(xx, yy).a > 0.2:
				return true
	return false
