## The prologue, Guarding the Body (spells 151–154), on walk.gd. The vignettes lie as drawn: 151ab, 151c and 151de
## stacked in one column, 152 and 154 to the left of 151de on its ground (the row). The camera keeps the procession's
## size throughout. In the column it holds on the vignette being played; the avatar walks right to left, and once
## about three quarters of him is out past its left wall, the camera pans down and he walks in through the next
## vignette's right wall. From 151de the row is one walk: the camera follows him along it, and he may walk back as far
## as 151de's right wall. Reaching 154's left wall ends the prologue and the funeral procession opens.
## Every vertical double line is drawn over the avatar on papyrus (`Foreground/Frame<stage>`), so he passes behind
## the rules. Opaque papyrus extends beyond the outside walls so he can leave and enter unseen.
## Stage geometry is in level.json (`stages`, in each strip's own pixels); where each stage lies is its saved
## `Strip/Strip<stage>` node. `-- --stage=152` starts in that vignette.
##
## The lessons (puzzles prologue.swap, .mummy, .beards, .balance, .flip; the jar and the sun ray are not built):
## 151ab's mummies start on the wrong sides and swap when one is dropped on the other (a drop elsewhere slides it
## back). 151c's mummy click enters the journal. The beards start resting on 154's bier; click one to take it in
## hand, then press-drag it from the avatar onto its mummy's head (a drop elsewhere restores it to his hand). Clicking
## the second Anubis walks him over and starts the balance: the camera holds and [space] pushes (balance.gd). 154's
## mummy starts mirrored: press-drag it to turn it about its middle, as the calf does. A column vignette is left
## only once its lesson is done; 154's left wall ends the prologue once the row's lessons are done.
## Saved positions: a moving piece's start is its scene position; where it belongs is `metadata/solved_position`.
extends "res://scripts/walk/walk.gd"

const WALL_GIVE := 30.0       ## the avatar's middle stops this far inside a wall: its body may overlap the rule a little
const OUT := 0.25             ## a column vignette is left when his middle is this much of his width past its left wall
const FADE := 0.35
const PAN := 2.1              ## seconds the camera glides down before he walks in
const ENTRY_DEPTH := 100.0
const DRAG := 8.0             ## px a press moves before it is a drag rather than a click
const DROP := 4.0             ## px of slack round a target when a piece is let go over it
const SLIDE := 0.25           ## seconds a wrongly dropped swap piece takes to slide back
const REFOCUS := 0.8          ## seconds the camera takes to move to the balance's framing
const CARRY := Transform2D(0.0, Vector2(0, -250))   ## where a carried beard sits, in the avatar's frame (provisional)
const SWAP := ["spell151ab_mummy_left", "spell151ab_mummy_right"]
const BEARDS := {"spell151de_mummy_left_beard": "spell151de_mummy_left", "spell151de_mummy_right_beard": "spell151de_mummy_right"}
const TURNED := "spell154_mummy"
const CARRIED := {"spell151de_mummy_left_beard": "prologue.beards", "spell151de_mummy_right_beard": "prologue.beards", "spell152_water_jar": "prologue.jar"}
const JAR := "spell152_water_jar"
const STREAM := "spell152_stream"
const SUN := "spell154_sun_ray"
const PUT_BACK := 40.0       ## px round the jar's drawn place in the woman's hands where a put-back is accepted
const STREAM_TIME := 1.5     ## seconds the stream takes to run down the scroll
const ANUBIS := "spell151de_anubis"
const LEANING := "spell151de_mummy_left"   ## the mummy the balance is about: the one left of Anubis, leaning away from him (provisional)
const MUMMY_151C := "spell151c_mummy"
const SWAP_ENTRY := "prologue.swap"
const PUZZLES := preload("res://scripts/puzzles.gd")
const BALANCE := preload("res://scripts/prologue/balance.gd")
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")

var part := 0                 ## the column vignette being played (an index into `level.column`), or the row after them
var _changing := false
var _finishing := false
var _transition: Tween
var _pan_from := Vector2.ZERO
var _pan_progress := 1.0
var _entry_x := 0.0
var swap_done := false
var mummy_done := false
var beards_done := false
var balance_done := false
var turn_done := false
var jar_done := false
var sun_done := false
var _stream_tween: Tween
var _pieces := {}             ## registry ID -> MoveableObject, for the pieces the lessons move
var _carried := ""            ## the beard in his hand, or ""
var _drag := {}               ## the press in progress: kind, id, moved, p0, origin, turn_from
var _opened := {}             ## puzzles whose attempt has opened (for the trace)
var _balance = BALANCE.new()
var _minigame := false        ## the balance is on: the camera holds, and the keys are the balance's
var _framing: Tween
var _mummy_rest := {}         ## the leaning mummy's position and offset, restored when the balance ends


func _ready() -> void:
	for id in SWAP + BEARDS.keys() + [JAR, SUN]:
		_pieces[id] = _piece(id)
	super._ready()
	avatar.bumped.connect(_on_left_wall)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):
			place(arg.trim_prefix("--stage="))


func reset() -> void:
	if _transition != null:
		_transition.kill()
	_changing = false
	_finishing = false
	avatar.keys = true
	for node in [$Strip, $Figures, $Foreground, avatar]:
		node.modulate.a = 1.0
	_reset_lessons()
	super.reset()
	place(level.order[0])


func in_row() -> bool:
	return part >= level.column.size()


func stage(key: String) -> Dictionary:
	return level.stages[key]


func origin(key: String) -> Vector2:
	return (get_node("Strip/Strip" + key) as Node2D).position


## The column vignette being played, or for the row the vignette its left or right end lies in.
func _key(end := "left") -> String:
	if not in_row():
		return level.column[part]
	return level.row[-1] if end == "left" else level.row[0]


func min_x() -> float:
	if level.is_empty():
		return super.min_x()
	var key := _key("left")
	var x: float = origin(key).x + stage(key).wall_left
	if in_row():
		return x + WALL_GIVE
	return x - OUT * avatar.get_node("Sprite").texture.get_width()


func max_x() -> float:
	if level.is_empty():
		return super.max_x()
	var key := _key("right")
	return origin(key).x + stage(key).wall_right - WALL_GIVE


func ground() -> float:
	var key := _key()
	return origin(key).y + stage(key).ground


func view() -> Dictionary:
	if level.is_empty():
		return super.view()
	var key := _key()
	var s := stage(key)
	var o := origin(key)
	var rows := {"top": o.y + s.view_top, "bottom": o.y + s.view_height}
	if in_row():
		return {"left": float(level.view_left), "right": float(level.view_right), "top": rows.top, "bottom": rows.bottom}
	return {"left": o.x + s.outer_left, "right": o.x + s.outer_right, "top": rows.top, "bottom": rows.bottom}


func _update_camera(delta: float) -> void:
	if _minigame:     # minigame view: the camera moved once to the balance's framing and holds there
		return
	var entering := _changing and not _finishing
	var panning := entering and _pan_progress < 1.0
	var focus: float = _entry_x if entering else avatar.position.x
	SCROLL_CAMERA.follow(camera, get_viewport_rect().size, hud.top_height(), hud.bottom_height(),
		1.0 if panning else delta, _unit, view(), focus)
	if panning:
		camera.position = _pan_from.lerp(camera.position, _pan_progress)


## Put the avatar inside the right wall of vignette `key`, the camera on it at once.
func place(key: String) -> void:
	var i: int = level.order.find(key)
	if i < 0:
		return
	part = mini(i, level.column.size())
	avatar.stop()
	avatar.min_x = min_x()
	avatar.max_x = max_x()
	avatar.position = Vector2(_entry_for(key), ground())
	avatar.facing = -1
	_update_camera(1.0)


func _entry_for(key: String) -> float:
	return origin(key).x + stage(key).wall_right - WALL_GIVE - ENTRY_DEPTH


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_UP or event.keycode == KEY_DOWN:
			_debug_travel(-1 if event.keycode == KEY_UP else 1)
			get_viewport().set_input_as_handled()
			return
	if _minigame:
		_balance_input(event)
		return
	if event is InputEventMouseMotion and not _drag.is_empty():
		_drag_motion(get_global_mouse_position())
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not hud.is_blocking() and not _changing:
		var point := get_global_mouse_position()
		if not event.pressed and not _drag.is_empty():
			_drag_release(point)
			get_viewport().set_input_as_handled()
			return
		if event.pressed and _press(_pick(point), point):
			get_viewport().set_input_as_handled()
			return
	super._unhandled_input(event)


func _process(delta: float) -> void:
	super._process(delta)
	if _minigame:
		_balance.update(delta)
		_figure_sprite(LEANING).rotation = deg_to_rad(_balance.angle)
		if _balance.outcome != "":
			_balance_end()


func _debug_travel(direction: int) -> void:
	if _changing or _minigame or hud.is_blocking():
		return
	if in_row() and avatar.position.x < origin(level.row[0]).x + stage(level.row[0]).wall_left:
		return
	var next := part + direction
	if next >= 0 and next <= level.column.size():
		TRACE.debug_used("prologue_travel")
		_playtest_place(level.order[next])


func _trace_can_explore() -> bool:
	return not _changing and not _finishing and super._trace_can_explore()


func walk_then(x: float, then := Callable()) -> void:
	if _changing:
		return
	if not then.is_valid() and x <= min_x():
		then = _on_left_wall
	super.walk_then(x, then)


func _on_left_wall() -> void:
	if _changing or hud.is_blocking() or not stage_done():
		return
	if in_row():
		finish()
	else:
		descend()


## Whether the vignette being played is done: a column vignette by its own lesson; the row (and so 154's left
## wall, which ends the prologue) once the row's lessons are done, the jar and the sun ray included.
func stage_done() -> bool:
	if in_row():
		return swap_done and mummy_done and beards_done and balance_done and turn_done and jar_done and sun_done
	return swap_done if level.column[part] == "151ab" else mummy_done


## The camera glides down to the next vignette before the avatar walks through its right wall.
func descend() -> void:
	_changing = true
	Sound.play("prologue.descend")
	avatar.stop()
	avatar.keys = false
	part += 1
	var key: String = level.order[part]
	avatar.min_x = min_x()
	avatar.max_x = max_x()
	var width: float = avatar.sprite.texture.get_width()
	avatar.position = Vector2(origin(key).x + stage(key).outer_right + width * 0.5, ground())
	avatar.facing = -1
	_entry_x = _entry_for(key)
	_pan_from = camera.position
	_pan_progress = 0.0
	_transition = create_tween()
	var pan := _transition.tween_method(func(progress: float): _pan_progress = progress, 0.0, 1.0, PAN)
	pan.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition.tween_callback(func(): avatar.walk_to(_entry_x, _end_entry))


func _end_entry() -> void:
	avatar.keys = true
	_changing = false


## Fade out, and the prologue is restored: on to the funeral procession.
func finish() -> void:
	_changing = true
	_finishing = true
	avatar.stop()
	avatar.keys = false
	_transition = create_tween()
	for node in [$Strip, $Figures, $Foreground, avatar]:
		_transition.parallel().tween_property(node, "modulate:a", 0.0, FADE)
	_transition.tween_callback(func(): Scroll.finish("prologue"))


func playtest_actions() -> Array:
	var actions := []
	for key in level.order:
		actions.append(["Setup: stand in " + key, _playtest_place.bind(key)])
	actions.append_array([
		["Setup: mummies on the wrong sides", _reset_swap],
		["Complete swap", _solve_swap],
		["Complete mummy", _mummy_entry],
		["Setup: beards on the bier", _reset_beards],
		["Complete beards", _complete_beards],
		["Setup: balance at the second Anubis", _playtest_balance],
		["Complete balance", _solve_balance],
		["Setup: mummy turned the wrong way", _reset_turn],
		["Complete turn", _solve_turn],
		["Setup: jar under the second Anubis", _reset_jar],
		["Complete jar", _complete_jar],
		["Setup: sun ray tucked by the disc", _reset_sun],
		["Complete sun ray", _complete_sun],
	])
	return actions


func _playtest_place(key: String) -> void:
	if _changing:
		return
	avatar.keys = true
	avatar.modulate.a = 1.0
	place(key)


func playtest_is_finishing() -> bool:
	return _finishing


## --- Lessons ---------------------------------------------------------------------------------------------------

## A piece the lessons move: its start is its scene position; `solved_position` is where it belongs.
func _piece(id: String) -> MoveableObject:
	var sprite: Sprite2D = $Figures.find_child(id, true, false)
	var piece := MoveableObject.new()
	add_child(piece)
	piece.setup(id, sprite)
	piece.carriable = CARRIED.has(id)
	piece.set_to_loc(sprite.get_parent(), Transform2D(0.0, sprite.get_meta("solved_position")), piece.from_loc_z_index)
	return piece


func _figure_sprite(id: String) -> Sprite2D:
	return figures[id]


func _reset_lessons() -> void:
	_end_minigame()
	if _framing != null:
		_framing.kill()
	_drag = {}
	_opened = {}
	_carried = ""
	swap_done = false
	mummy_done = false
	beards_done = false
	balance_done = false
	turn_done = false
	jar_done = false
	sun_done = false
	for id in _pieces:
		_pieces[id].reset()
	_figure_sprite(TURNED).scale = Vector2(-1.0, 1.0)
	_figure_sprite(LEANING).rotation = 0.0
	_stream_setup()
	_hide_stream()

func _say(who: String, text: String) -> void:
	if text != "":
		hud.say(who, text)


func _open(puzzle: String) -> void:
	if _opened.has(puzzle):
		return
	_opened[puzzle] = true
	TRACE.attempt_open(puzzle)
	TRACE.attempt_live(puzzle)


## A figure's journal entry, recorded by the lesson whatever its registry flag says.

## The journal entry a lesson adds (its title and note are empty until Narrative writes them).
func _journal_puzzle(puzzle: String, picture: String) -> void:
	if puzzle in journal:
		return
	journal.append(puzzle)
	Sound.play("journal.entry")
	hud.add_journal_entry(PUZZLES.text(puzzle, "feedback", "journal_title"), PUZZLES.text(puzzle, "feedback", "journal_note"),
		figures[picture].texture, journal.size(), figures.size(), puzzle)

## A press on a lesson piece that starts a drag. Returns false for anything else (the walk handles it).
func _press(id: String, p: Vector2) -> bool:
	if id in SWAP and not swap_done:
		_begin("swap", id, p)
	elif CARRIED.has(id) and id == _carried:
		_begin("carry", id, p)
	elif id == TURNED and not turn_done:
		_begin("turn", id, p)
	elif id == SUN and turn_done and not sun_done:
		_begin("sun", id, p)
	else:
		return false
	return true

func _begin(kind: String, id: String, p: Vector2) -> void:
	var sprite := _figure_sprite(id)
	_drag = {"kind": kind, "id": id, "p0": p, "moved": false, "origin": sprite.transform, "turn_from": sprite.scale.x}


func _drag_motion(p: Vector2) -> void:
	if not _drag.moved:
		if p.distance_to(_drag.p0) <= DRAG:
			return
		_drag.moved = true
		var id: String = _drag.id
		if _drag.kind != "turn":
			_pieces[id].hold(Transform2D(0.0, _figure_sprite(id).global_position - _drag.p0))
		TRACE.drag_start(id, _drag.p0)
	if _drag.kind == "turn":
		_turn_to(p)
	else:
		_pieces[_drag.id].move_held(p)


## Turns the mummy about its middle, as the calf does: across half its width turns it right round.
func _turn_to(p: Vector2) -> void:
	var sprite := _figure_sprite(TURNED)
	var w := sprite.texture.get_width() * 0.5
	var direction := 1.0 if _drag.p0.x <= sprite.global_position.x else -1.0
	sprite.scale.x = clampf(_drag.turn_from + 2.0 * (p.x - _drag.p0.x) * direction / w, -1.0, 1.0)


func _drag_release(p: Vector2) -> void:
	var d := _drag
	_drag = {}
	if not d.moved:
		_click(d.id)
		return
	match d.kind:
		"swap":
			_drop_swap(p, d)
		"carry":
			_drop_carry(p, d)
		"sun":
			_drop_sun(p, d)
		"turn":
			_drop_turn(p, d)


## A click on a figure: the walk goes to it and records it.
func _click(id: String) -> void:
	TRACE.click(id, _descriptions.target_class(id))
	var bounds: Rect2 = figures[id].global_transform * figures[id].get_rect()
	walk_then(avatar.reach(bounds), record.bind(id))


## What a figure's click does beyond the walk's description and journal: the lessons that a click starts.
func record(id: String) -> void:
	super.record(id)
	match id:
		MUMMY_151C:
			_mummy_entry()
		ANUBIS:
			if not balance_done and not _minigame:
				_balance_begin()
		TURNED:
			if not turn_done:
				_say("Scribe", PUZZLES.text("prologue.flip", "instructions"))
		_:
			if CARRIED.has(id) and id != _carried and not _pieces[id].locked_in_place:
				_take(id)


## 151ab: a mummy dropped on the other swaps places with it. Anywhere else it slides back.
func _drop_swap(p: Vector2, d: Dictionary) -> void:
	var piece: MoveableObject = _pieces[d.id]
	var other_id: String = SWAP[1] if d.id == SWAP[0] else SWAP[0]
	var other: MoveableObject = _pieces[other_id]
	var target: Rect2 = _descriptions.sprite_bounds(figures[other_id]).grow(DROP)
	if target.has_point(p):
		var there: Transform2D = figures[other_id].transform
		piece.set_to_loc(piece.from_loc_parent, there, piece.from_loc_z_index)
		piece.place()
		other.set_to_loc(piece.from_loc_parent, d.origin, other.from_loc_z_index)
		other.place()
		TRACE.drag_finish(d.id, p, other_id, "placed")
		if _swapped():
			_solve_swap()
	else:
		var from: Vector2 = figures[d.id].global_position
		piece.cancel_hold()
		TRACE.drag_finish(d.id, p, "", "restored")
		_slide(figures[d.id], from)
		_say("Scribe", PUZZLES.text("prologue.swap", "feedback", "wrong_drop"))


func _swapped() -> bool:
	for id in SWAP:
		if not figures[id].position.is_equal_approx(figures[id].get_meta("solved_position")):
			return false
	return true


## A dropped piece that was refused glides back to where it was taken from.
func _slide(sprite: Node2D, from: Vector2) -> void:
	var to := sprite.global_position
	sprite.global_position = from
	var tween := create_tween()
	tween.tween_property(sprite, "global_position", to, SLIDE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _solve_swap() -> void:
	if swap_done:
		return
	for id in SWAP:
		_place_at_solved(id)
	swap_done = true
	TRACE.attempt_end("win", {}, SWAP_ENTRY)
	_journal_puzzle(SWAP_ENTRY, "spell151ab_anubis")
	_say("Scribe", PUZZLES.text("prologue.swap", "success"))


func _place_at_solved(id: String) -> void:
	var piece: MoveableObject = _pieces[id]
	piece.set_to_loc(piece.from_loc_parent, Transform2D(0.0, figures[id].get_meta("solved_position")), piece.from_loc_z_index)
	piece.place()
	piece.lock_in_place()


func _reset_swap() -> void:
	swap_done = false
	for id in SWAP:
		_pieces[id].reset()


## Taking a beard: it is worn in hand (one thing at a time), and walks with him.
func _take(id: String) -> void:
	var puzzle: String = CARRIED[id]
	if _carried != "":
		_say("Scribe", PUZZLES.text(puzzle, "feedback", "hands_full"))
		return
	_open(puzzle)
	_carried = id
	_pieces[id].wear(avatar, CARRY)
	_say("Scribe", PUZZLES.text(puzzle, "instructions"))

## The top quarter of a mummy's drawing: where a beard goes on, with some slack.
func _head(id: String) -> Rect2:
	var b: Rect2 = _descriptions.sprite_bounds(figures[id])
	return Rect2(b.position, Vector2(b.size.x, b.size.y * 0.3)).grow(DROP)


## A beard in hand dropped on its own mummy's head is put on; anywhere else it goes back into his hand.
## Something carried (a beard, the jar) dropped on its drawn place is put down; anywhere else it goes back into his hand.
func _drop_carry(p: Vector2, d: Dictionary) -> void:
	var piece: MoveableObject = _pieces[d.id]
	var puzzle: String = CARRIED[d.id]
	if _drop_target(d.id).has_point(p):
		_place_at_solved(d.id)
		_carried = ""
		TRACE.drag_finish(d.id, p, BEARDS.get(d.id, JAR), "placed")
		_say("Scribe", PUZZLES.text(puzzle, "feedback", "placed"))
		if d.id == JAR:
			_solve_jar()
		elif _beards_placed():
			_solve_beards()
	else:
		piece.cancel_hold()
		TRACE.drag_finish(d.id, p, "", "restored")
		_say("Scribe", PUZZLES.text(puzzle, "feedback", "wrong_drop"))


## Where a carried piece is accepted: its mummy's head for a beard, its drawn place for the jar.
func _drop_target(id: String) -> Rect2:
	if BEARDS.has(id):
		return _head(BEARDS[id])
	var at: Vector2 = _figure_sprite(id).get_meta("solved_position")
	return Rect2(at - Vector2(PUT_BACK, PUT_BACK), Vector2(PUT_BACK, PUT_BACK) * 2.0)

func _beards_placed() -> bool:
	for id in BEARDS:
		if not _pieces[id].locked_in_place:
			return false
	return true


func _solve_beards() -> void:
	if beards_done:
		return
	beards_done = true
	TRACE.attempt_end("win", {}, "prologue.beards")
	_say("Scribe", PUZZLES.text("prologue.beards", "success"))


func _complete_beards() -> void:
	for id in BEARDS:
		if not _pieces[id].locked_in_place:
			_place_at_solved(id)
	_carried = ""
	_solve_beards()


func _reset_beards() -> void:
	beards_done = false
	_carried = ""
	for id in BEARDS:
		_pieces[id].reset()


## 151c: the mummy's click records the mummy and the bier, which way it lies and how the bier looks.
func _mummy_entry() -> void:
	if mummy_done:
		return
	_open("prologue.mummy")
	_journal_puzzle("prologue.mummy", MUMMY_151C)
	mummy_done = true
	TRACE.attempt_end("win", {}, "prologue.mummy")
	_say("Scribe", PUZZLES.text("prologue.mummy", "success"))

## 154: the mummy's turn is a transform in place; let go past halfway and it stays turned as drawn.
func _drop_turn(p: Vector2, d: Dictionary) -> void:
	var sprite := _figure_sprite(TURNED)
	if sprite.scale.x > 0.0:
		TRACE.drag_finish(TURNED, p, "", "placed")
		_solve_turn()
	else:
		sprite.scale.x = d.turn_from
		TRACE.drag_finish(TURNED, p, "", "restored", true)


func _solve_turn() -> void:
	if turn_done:
		return
	_figure_sprite(TURNED).scale = Vector2(1.0, 1.0)
	turn_done = true

func _reset_turn() -> void:
	turn_done = false
	_figure_sprite(TURNED).scale = Vector2(-1.0, 1.0)


## The balance: the camera moves once to frame the mummy and Anubis, then holds until the balance ends.
func _balance_begin() -> void:
	_open("prologue.balance")
	_minigame = true
	avatar.stop()
	avatar.keys = false
	_balance.start()
	_mummy_pivot(true)
	_frame_balance()
	var instructions := PUZZLES.text("prologue.balance", "instructions")
	if instructions != "":
		hud.say_instructions("Scribe", instructions)


func _frame_balance() -> void:
	var mummy := _figure_sprite(LEANING)
	var anubis := _figure_sprite(ANUBIS)
	var v := view()
	var visible := get_viewport_rect().size.x / camera.zoom.x
	var x := SCROLL_CAMERA.clamp_between((mummy.global_position.x + anubis.global_position.x) / 2.0, visible, v.left, v.right)
	if _framing != null:
		_framing.kill()
	_framing = create_tween()
	_framing.tween_property(camera, "position:x", x, REFOCUS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The leaning mummy turns about its feet while the balance is on.
func _mummy_pivot(on: bool) -> void:
	var sprite := _figure_sprite(LEANING)
	if on:
		_mummy_rest = {"position": sprite.position, "offset": sprite.offset}
		var half := sprite.texture.get_height() * 0.5
		sprite.position += Vector2(0.0, half)
		sprite.offset = Vector2(0.0, -half)
	elif not _mummy_rest.is_empty():
		sprite.position = _mummy_rest.position
		sprite.offset = _mummy_rest.offset
		sprite.rotation = 0.0
		_mummy_rest = {}


func _balance_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_balance.push()
		get_viewport().set_input_as_handled()
	elif MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
		_balance.quit()
		get_viewport().set_input_as_handled()


func _balance_end() -> void:
	var outcome: String = _balance.outcome
	_end_minigame()
	avatar.keys = true
	TRACE.attempt_end(outcome, {}, "prologue.balance")
	match outcome:
		"win":
			_solve_balance()
		"fall_back":
			_say("Scribe", PUZZLES.text("prologue.balance", "feedback", "fell_back"))
		"fall_forward":
			_say("Scribe", PUZZLES.text("prologue.balance", "feedback", "fell_forward"))


func _end_minigame() -> void:
	_balance.finish()
	if _minigame:
		_minigame = false
		_mummy_pivot(false)


func _solve_balance() -> void:
	if balance_done:
		return
	_end_minigame()
	balance_done = true
	TRACE.attempt_end("win", {}, "prologue.balance")
	UI.success_flash(_figure_sprite(LEANING))
	_say("Scribe", PUZZLES.text("prologue.balance", "success"))

func _reset_balance() -> void:
	_end_minigame()
	balance_done = false
	_figure_sprite(LEANING).rotation = 0.0


func _playtest_balance() -> void:
	_reset_balance()
	_playtest_place("151de")
	_balance_begin()


## 154: the sun ray is dragged down from beside the sun disc until it touches the mummy, where it locks.
## A drop short of the mummy slides back up to where it was.
func _drop_sun(p: Vector2, d: Dictionary) -> void:
	var piece: MoveableObject = _pieces[SUN]
	var ray: Rect2 = _descriptions.sprite_bounds(figures[SUN])
	var body: Rect2 = _descriptions.sprite_bounds(figures[TURNED])
	var touching := ray.end.y >= body.position.y and ray.position.x < body.end.x and ray.end.x > body.position.x
	if touching:
		_place_at_solved(SUN)
		TRACE.drag_finish(SUN, p, TURNED, "placed")
		_solve_sun()
	else:
		var from: Vector2 = figures[SUN].global_position
		piece.cancel_hold()
		TRACE.drag_finish(SUN, p, "", "restored")
		_slide(figures[SUN], from)
		_say("Scribe", PUZZLES.text("prologue.flip", "feedback", "wrong_drop"))


func _solve_sun() -> void:
	if sun_done:
		return
	sun_done = true
	TRACE.attempt_end("win", {}, "prologue.flip")
	_say("Scribe", PUZZLES.text("prologue.flip", "success"))


func _complete_sun() -> void:
	if sun_done:
		return
	_place_at_solved(SUN)
	_solve_sun()


func _reset_sun() -> void:
	sun_done = false
	_pieces[SUN].reset()


## 151de: the jar lies under the second Anubis' chest. Putting it back in the woman's hands at 152 restores
## the stream, which then runs down the scroll.
func _solve_jar() -> void:
	if jar_done:
		return
	jar_done = true
	TRACE.attempt_end("win", {}, "prologue.jar")
	_reveal_stream()
	_say("Scribe", PUZZLES.text("prologue.jar", "success"))


func _complete_jar() -> void:
	if jar_done:
		return
	if _carried == JAR:
		_carried = ""
	_place_at_solved(JAR)
	_solve_jar()


func _reset_jar() -> void:
	jar_done = false
	if _carried == JAR:
		_carried = ""
	_pieces[JAR].reset()
	_hide_stream()


func _stream_setup() -> void:
	var stream: Sprite2D = figures[STREAM]
	if stream.material == null:
		var mat := ShaderMaterial.new()
		mat.shader = load("res://scripts/prologue/stream.gdshader")
		stream.material = mat


func _hide_stream() -> void:
	if _stream_tween != null:
		_stream_tween.kill()
	var stream: Sprite2D = figures[STREAM]
	stream.visible = false
	var mat: ShaderMaterial = stream.material
	mat.set_shader_parameter("reveal", 0.0)


func _reveal_stream() -> void:
	var stream: Sprite2D = figures[STREAM]
	var mat: ShaderMaterial = stream.material
	stream.visible = true
	mat.set_shader_parameter("reveal", 0.0)
	_stream_tween = create_tween()
	_stream_tween.tween_method(func(v: float) -> void: mat.set_shader_parameter("reveal", v), 0.0, 1.0, STREAM_TIME)
