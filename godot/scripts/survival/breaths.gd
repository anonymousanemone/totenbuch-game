## The seven breaths (spells 54–62): the seven raised hands start empty. A sail lies hidden at four
## places, where its sign is drawn in the text (breath_loc1–4: they glow on hover but do not
## flash); clicking one sends him to it, and on arrival a sail appears at the sign and flies to him, once. One more is the reward for 59's water (its caption
## has no breath sign); the other two are rewards for minigames not yet decided (give_sail). He carries his sails held up in front of him, stacked; dragged onto an
## empty raised hand, a sail fills it as drawn and stays; dropped anywhere else it goes back to him.
## Dead with the dwelling claimed, the sails he carried lie on the pylon for him to take back (47).
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const HANDS := ["spell54_sail", "spell55_sail", "spell56_sail", "spell58_sail", "spell60_sail",
	"spell61_sail", "spell62_sail"]
const LOCS := ["breath_loc1", "breath_loc2", "breath_loc3", "breath_loc4"]
const CARRY := Vector2(-95.0, -225.0)   ## the first sail he holds up, from his feet (drawn facing)
const STACK := Vector2(5.0, -7.0)       ## each further sail, behind and above the last
## Upside down his carrying frame is turned over with him (avatar.carrying_transform), so these are in that frame too, but
## the sails are drawn upright, not turned over: CARRY_UPSIDE is where the first sail's bottom edge rests, on his hand (which
## hangs towards the middle of him, turned over), and each further one is higher on the screen, as upright (that is, with y
## the other way from STACK's).
const CARRY_UPSIDE := Vector2(-95.0, -115.0)
const STACK_UPSIDE := Vector2(5.0, 7.0)
const DROP_REACH := 34.0                ## a sail dropped this near an empty hand's sail fills it (px)
const ON_PYLON := Vector2(7340.0, 262.0)   ## 47: where the first sail lies on the pylon ...
const PYLON_STEP := 26.0                ## ... and the next, along it
const FLIGHT := 0.5                     ## s a sail takes from the sign where he found it to his hands
const FLIGHT_Z := 7                     ## drawn over the text column (z 6) on the way
## The text each sign is drawn in (its caption, or 57's column): once its sail is taken the sign is cut out of it,
## and the sign's own drawing is left as a faint imprint.
const HOSTS := {"breath_loc1": "Figures/Spell58/spell58_caption_1069", "breath_loc2": "WallText/Spell57/spell57_vert",
	"breath_loc3": "Figures/Spell57/spell57_caption_1070", "breath_loc4": "Figures/Spell54/spell54_caption_1059"}

var game
var taken := {}                  ## spot key -> true once its sail is found
var filled := {}                 ## hand key -> true once it holds its sail
var carried: Array[MoveableObject] = []
var on_pylon: Array[MoveableObject] = []
var flying: Array[MoveableObject] = []   ## found sails on their way to him: not carried, not draggable, until they land
var _held: MoveableObject
var _turn := 0.0                 ## how far over he was when the stack was last laid out (0 upright, 1 upside down)
var _facing_right := false       ## which way he faced when the stack was last laid out
var _whole := {}                 ## host sprite -> its own texture, with every sign drawn
var _offset := {}                ## sign key -> where the sign lies in its host's texture (px)


func _init(level) -> void:
	game = level


## As at the start of the level: every hand empty, every sail still hidden.
func reset() -> void:
	if _held:
		TRACE.drag_finish(_held.id, game.get_global_mouse_position(), "", "reset", true)
	for obj in carried + on_pylon + flying:
		_stop_flight(obj)
		obj.sprite.queue_free()
		obj.queue_free()
	carried.clear()
	on_pylon.clear()
	flying.clear()
	_held = null
	taken.clear()
	show_taken()
	filled.clear()
	for key in HANDS:
		game.pieces[key].visible = false
		game.pieces[key].modulate = Color.WHITE


## The spot under `point` whose sail is still to be found, or "".
func loc_at(point: Vector2) -> String:
	for key in LOCS:
		if not taken.has(key) and game._descriptions.hit(game.pieces[key], point):
			return key
	return ""


## A sail found at a spot: it appears where its sign is drawn and flies to him, to be held up with the others.
func take(key: String) -> void:
	if taken.has(key):
		return
	taken[key] = true
	show_taken()
	give_sail(game.pieces[key].texture, game.pieces[key].global_position)


## A sail for him to carry (a found one, or later a minigame's reward), drawn as `texture`. With `from`
## (a world position) it flies from there to his hands first; without, it is in his hands at once.
func give_sail(texture: Texture2D, from := Vector2.INF, quiet := false) -> void:
	if not quiet:
		game.hud.say("Scribe", game._hints.text("survival.sails", "feedback", "found"))
	var s := Sprite2D.new()
	s.texture = texture
	s.centered = false
	game.add_child(s)
	var obj := MoveableObject.new()
	obj.name = "Sail%d" % (carried.size() + on_pylon.size() + filled.size() + flying.size() + 1)
	game.add_child(obj)
	obj.setup("breath_sign", s)
	obj.carriable = true
	if from == Vector2.INF:
		carried.append(obj)
		_restack()
		return
	flying.append(obj)
	Sound.play("survival.sail_fly")
	s.global_position = from
	s.z_index = FLIGHT_Z
	var t := obj.create_tween()
	obj.set_meta("flight", t)
	t.tween_method(func(p: float): s.global_position = from.lerp(_carry_point(obj), p), 0.0, 1.0, FLIGHT) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): _land(obj))


## A sail that comes down from above the screen into his hands (the reward for the table that heaps the loaves).
func give_sail_from_above(texture: Texture2D) -> void:
	var top: float = (game.get_canvas_transform().affine_inverse() * Vector2.ZERO).y
	var x: float = (game.avatar.carrying_transform() * Transform2D(0.0, CARRY)).origin.x
	give_sail(texture, Vector2(x, top - texture.get_height()))


## Where a flying sail ends: its place in his stack, as he stands now.
func _carry_point(obj: MoveableObject) -> Vector2:
	return (game.avatar.carrying_transform() * _pose(obj, carried.size() + flying.find(obj))).origin


func _land(obj: MoveableObject) -> void:
	if not flying.has(obj):
		return
	flying.erase(obj)
	_stop_flight(obj)
	carried.append(obj)
	_restack()


func _stop_flight(obj: MoveableObject) -> void:
	if obj.has_meta("flight"):
		(obj.get_meta("flight") as Tween).kill()
		obj.remove_meta("flight")


## How far he is turned over: 0 upright, 1 upside down, between while he turns.
func _over() -> float:
	return clampf((1.0 - game.avatar.upturn) / 2.0, 0.0, 1.0)


## Where the `i`th sail (its top left) is held, in his carrying frame: its upright place, its upside-down place, or
## between. Upside down it hangs from its top left, so the place is lowered by its height (its bottom edge rests on the hand).
func _place(i: int, height: float) -> Vector2:
	var over := _over()
	return CARRY.lerp(CARRY_UPSIDE + Vector2(0.0, height), over) + STACK.lerp(STACK_UPSIDE, over) * i


## The sail's pose in his carrying frame. The frame turns over with him; the pose turns the sail back, so it is
## always drawn upright. The frame is also mirrored when he faces right; the pose mirrors it back, so the sail is
## drawn as it always was and only stands on his other side (its place mirrored: its left edge becomes its right).
func _pose(obj: MoveableObject, i: int) -> Transform2D:
	var turned := -1.0 if game.avatar.upturn < 0.0 else 1.0
	var place := _place(i, obj.sprite.texture.get_height())
	if game.avatar.sprite.flip_h:
		return Transform2D(0.0, Vector2(-1.0, turned), 0.0, place + Vector2(obj.sprite.texture.get_width(), 0.0))
	return Transform2D(0.0, Vector2(1.0, turned), 0.0, place)


func _restack() -> void:
	_turn = _over()
	_facing_right = game.avatar.sprite.flip_h
	for i in carried.size():
		carried[i].wear(game.avatar, _pose(carried[i], i))


## Each frame: as he turns over, the sails move between their two places with him; as he turns round, to his other side.
func turn() -> void:
	if (_over() != _turn or game.avatar.sprite.flip_h != _facing_right) and _held == null:
		_restack()


## The carried sail under `point` (the front one first), or null.
func carried_at(point: Vector2) -> MoveableObject:
	for i in range(carried.size() - 1, -1, -1):
		if game._descriptions.hit(carried[i].sprite, point):     # its filled drawing and a little air, as every figure is hit
			return carried[i]
	return null


func start_drag(obj: MoveableObject, point: Vector2) -> void:
	_held = obj
	# held as it is carried (turned with him when he faces right): only moved, never flipped back, so it stays under the pointer
	var frame := obj.sprite.global_transform
	obj.hold(Transform2D(frame.x, frame.y, obj.sprite.global_position - point))
	TRACE.drag_start(obj.id, point)
	obj.move_held(point)


func drag(point: Vector2) -> void:
	if _held:
		_held.move_held(point)


## Released: onto an empty raised hand it fills it, as drawn; anywhere else it goes back to him.
func drop(point := Vector2.INF) -> void:
	var obj := _held
	_held = null
	if obj == null:
		return
	var hand := _hand_near(obj.sprite.to_global(obj.sprite.get_rect().get_center()))
	if not point.is_finite():
		point = obj.sprite.global_position
	if hand == "":
		TRACE.drag_finish(obj.id, point, "avatar", "restored")
		Sound.play("object.refused")
		obj.cancel_hold()
		return
	var piece: Sprite2D = game.pieces[hand]
	TRACE.drag_finish(obj.id, point, hand, "placed")
	obj.set_to_loc(piece.get_parent(), Transform2D(0.0, piece.position + piece.texture.get_size() / 2.0 - obj.sprite.texture.get_size() / 2.0), piece.z_index)
	obj.place()
	obj.lock_in_place()
	carried.erase(obj)
	filled[hand] = true
	Sound.play("survival.sail_return")
	game.hud.say("Scribe", game._hints.text("survival.sails", "success" if filled.size() == HANDS.size() else "feedback",
		"default" if filled.size() == HANDS.size() else "filled"))
	piece.visible = true
	piece.modulate.a = 0.0
	var t: Tween = piece.create_tween()
	t.tween_property(piece, "modulate:a", 1.0, 0.3)
	t.parallel().tween_property(obj.sprite, "modulate:a", 0.0, 0.3)
	t.tween_callback(func():
		obj.sprite.queue_free()
		obj.queue_free())
	_restack()


func _hand_near(p: Vector2) -> String:
	for key in HANDS:
		var piece: Sprite2D = game.pieces[key]
		var centre := piece.global_position + piece.texture.get_size() / 2.0
		if not filled.has(key) and p.distance_to(centre) < DROP_REACH:
			return key
	return ""


## All seven raised hands hold their sails.
func all_filled() -> bool:
	return HANDS.all(func(k): return filled.has(k))


## A sign whose sail is taken has vanished from its text, leaving a faint imprint (as a spent sceptre's on the pylon);
## the others are drawn whole.
func show_taken() -> void:
	if _whole.is_empty():      # first, with every sign where the scene draws it
		for key in LOCS:
			var host: Sprite2D = game.get_node(HOSTS[key])
			_whole[host] = host.texture
			_offset[key] = Vector2i((game.pieces[key].global_position - host.global_position).round())
	for key in LOCS:
		game.pieces[key].modulate = UI.inked(UI.FAINT_INK) if taken.has(key) else Color.WHITE
	for host: Sprite2D in _whole:
		var gone := LOCS.filter(func(k): return taken.has(k) and game.get_node(HOSTS[k]) == host)
		if gone.is_empty():
			host.texture = _whole[host]
			continue
		var image: Image = _whole[host].get_image()
		image.convert(Image.FORMAT_RGBA8)
		for key in gone:
			var sign: Image = game.pieces[key].texture.get_image()
			sign.convert(Image.FORMAT_RGBA8)
			for y in sign.get_height():
				for x in sign.get_width():
					var a := sign.get_pixel(x, y).a
					var at: Vector2i = _offset[key] + Vector2i(x, y)
					if a > 0.0 and at.x >= 0 and at.y >= 0 and at.x < image.get_width() and at.y < image.get_height():
						var c := image.get_pixel(at.x, at.y)
						c.a *= 1.0 - a
						image.set_pixel(at.x, at.y, c)
		host.texture = ImageTexture.create_from_image(image)


## Debug: every sail he has not yet found or given is in his hands now (seven in all, none left at the signs).
func give_all() -> void:
	for key in LOCS:
		taken[key] = true
	show_taken()
	for i in HANDS.size() - carried.size() - filled.size() - flying.size():
		give_sail(game.pieces[LOCS[0]].texture)


## Debug: every hand filled at once, as drawn.
func fill_all() -> void:
	for key in HANDS:
		filled[key] = true
		game.pieces[key].visible = true
		game.pieces[key].modulate.a = 1.0


func dragging() -> bool:
	return _held != null


# ---------------------------------------------------------------- 47: after a death

## Dead with the dwelling claimed: the sails he carried lie on the pylon.
func to_pylon() -> void:
	if _held:
		TRACE.drag_finish(_held.id, game.get_global_mouse_position(), "pylon", "restored", true)
	for obj in flying.duplicate():
		_land(obj)
	for obj in carried:
		on_pylon.append(obj)
	carried.clear()
	for i in on_pylon.size():
		var obj := on_pylon[i]
		obj.reset()
		obj.sprite.reparent(game.get_node("Figures/Spell47"), false)
		obj.sprite.rotation = 0.0
		obj.sprite.position = ON_PYLON + Vector2(PYLON_STEP * i, 0.0)
		obj.sprite.z_index = 2


func pylon_at(point: Vector2) -> bool:
	return on_pylon.any(func(o): return o.contains_point(point))


## He takes back the sails lying on the pylon.
func take_back() -> void:
	carried.append_array(on_pylon)
	on_pylon.clear()
	_restack()
