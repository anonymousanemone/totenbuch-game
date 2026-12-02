## The prologue, Guarding the Body (spells 151–154), on walk.gd. The vignettes lie as drawn: 151ab, 151c and 151de
## stacked in one column, 152 and 154 to the left of 151de on its ground (the row). The camera keeps the procession's
## size throughout. In the column it holds on the vignette being played; the avatar walks right to left, and once
## about three quarters of him is out past its left wall, the camera pans down and he walks in through the next
## vignette's right wall. From 151de the row is one walk: the camera follows him along it, and he may walk back as far
## as 151de's right wall.
## In the column every vertical double line is drawn over the avatar on papyrus (`Foreground/Frame<stage>`), so he
## leaves and enters unseen; in the row he walks in front of them (ROW_Z).
## Stage geometry is in level.json (`stages`, in each strip's own pixels); where each stage lies is its saved
## `Strip/Strip<stage>` node. `-- --stage=152` starts in that vignette.
##
## The lessons (puzzles prologue.swap, .mummy, .beards, .balance, .jar, .flip):
## 151ab's mummies start on the wrong sides (a click on one says they face away from each other) and swap when one is
## dropped on the other (a drop elsewhere slides it back). 151c's mummy click enters the journal. 151de's left mummy
## wobbles on its feet (balance.gd `idle`); clicking it walks him over and starts the balance: the camera holds and
## [space] pushes. The beards start in 154; click one to take it in hand, then press-drag it from the avatar onto its
## mummy's head (a drop elsewhere restores it to his hand). A 151de mummy that stands still without its beard reads
## "something looks off". The jar lies under the second Anubis: put back in the woman's hands at 152, the stream runs
## out from it (water_stream.gd, as in Survival). 154's mummy starts mirrored: press-drag it to turn it about its
## middle, as the calf does. A column vignette is left only once its lesson is done. When every lesson is done he
## walks to the head of 154's bier, light spreads from the sun disc down its rays and floods the screen
## (light_flood.gd, the procession's closing light), and the funeral procession opens.
## Saved positions: a moving piece's start is its scene position; where it belongs is `metadata/solved_position`.
extends "res://scripts/walk/walk.gd"

const WALL_GIVE := 30.0       ## the avatar's middle stops this far inside a wall: its body may overlap the rule a little
const OUT := 0.25             ## a column vignette is left when his middle is this much of his width past its left wall
const PAN := 2.1              ## seconds the camera glides down before he walks in
const ENTRY_DEPTH := 100.0
const DRAG := 8.0             ## px a press moves before it is a drag rather than a click
const DROP := 4.0             ## px of slack round a target when a piece is let go over it
const SLIDE := 0.25           ## seconds a wrongly dropped swap piece takes to slide back
const REFOCUS := 0.8          ## seconds the camera takes to move to the balance's framing
## Where each carried piece sits on the avatar's body, in his frame (the sprite's origin at his feet): taken from the
## author's reference sprite carrying a copy of each piece (since removed from prologue.tscn). He can carry all four.
const CARRY_POSES := {
	"spell151de_mummy_left_beard": Transform2D(0.0, Vector2(7, -305)),
	"spell151de_mummy_right_beard": Transform2D(0.0, Vector2(58, -302)),
	"spell152_water_jar": Transform2D(-0.88488191366196, Vector2(-4, -246)),
	"spell152_bowl": Transform2D(-1.10653877258301, Vector2(-27, -163)),
}
const FALLEN := 22.0          ## degrees a fall through which takes FALL_TIME; a longer one takes longer, a shorter one less
const FALL_TIME := 0.35       ## s a fall through FALLEN degrees takes ...
const FALL_STEP := 0.5        ## degrees at a time the fall is tried against what is in its way
const TIP_EASE := 5.0         ## degrees over which a falling mummy goes over from rocking about its feet to tipping about its corner
const FALLEN_REST := 0.7      ## ... lies there ...
const RISE := 0.5             ## ... and takes to stand up again, wobbling
const ENDING_WAIT := 1.5      ## s after the last lesson before he walks to the bier
const HEAD_GAP := 40.0        ## px past the head of 154's bier where he stands for the ending
const SWAP := ["spell151ab_mummy_left", "spell151ab_mummy_right"]
const SWAP_ANUBIS := "spell151ab_anubis"   ## the figure beside them in 151ab; 151de has its own, ANUBIS
const BEARDS := {"spell151de_mummy_left_beard": "spell151de_mummy_left", "spell151de_mummy_right_beard": "spell151de_mummy_right"}
const TURNED := "spell154_mummy"
const JAR := "spell152_water_jar"
const BOWL := "spell152_bowl"
const CARRIED := {"spell151de_mummy_left_beard": "prologue.beards", "spell151de_mummy_right_beard": "prologue.beards",
	JAR: "prologue.jar", BOWL: "prologue.bowl"}
const WOMAN := "spell152_kneeling_woman"
const JAR_NOTICE_DELAY := 2.0
const BUMPS_BEFORE_NOTE := 3     ## pushes against 151ab's closed left wall before the line says why
const WATER_GROUP_GLOW_ALPHA := 0.6
const BEARD_GLOW_REACH := 14.0   ## texture px a loose beard's glow reaches out (UI.GLOW_REACH is 9)
const BEARD_GLOW_ALPHA := 0.75   ## times the usual hover glow's opacity
const STREAM_ID := "spell152_stream"
const SUN := "spell154_sun_disc"
const RAY := "spell154_sun_ray"
const BIER := "spell154_bier"
const PUT_BACK := 40.0       ## px round the jar's drawn place in the woman's hands where a put-back is accepted
## A piece locked into place belongs to the whole it sits in (AGENTS.md): it glows and answers as that whole.
const PART_OF := {"spell151de_mummy_left_beard": "spell151de_mummy_left", "spell151de_mummy_right_beard": "spell151de_mummy_right",
	JAR: WOMAN, BOWL: WOMAN}
const ANUBIS := "spell151de_anubis"
const SHRINE := "spell151de_shrine"   ## drawn in two layers, the shrine and its panelled front (its lines); both carry this ID
const BALLS := {"spell151c_isis_ball": "spell151c_isis", "spell151c_nephthys_ball": "spell151c_nephthys"}   ## each round sign is part of its goddess
const LEANING := "spell151de_mummy_left"   ## the left of the two mummiforms the balance is about
const RIGHT_MUMMY := "spell151de_mummy_right"   ## and the right one: both rock, each about its feet
const PUSH := 255.0           ## px 151de's left double line is pushed out for the balance (the seated man's width, as drawn)
const PUSH_TIME := 0.8        ## s it takes to go out, and to come back
const STAND_GAP := 60.0       ## px between his body and the left mummiform when he stands behind it for the balance
const FIGURE_GAP := 8.0        ## px between his body and a figure he has walked to
const MUMMY_151C := "spell151c_mummy"
const SWAP_ENTRY := "prologue.swap"
const HINT_PHASES := {"prologue.swap": "swap", "prologue.beards": "beards", "prologue.balance": "balance", "prologue.jar": "jar", "prologue.flip": "turn"}
const PUZZLES := preload("res://scripts/puzzles.gd")
const BALANCE := preload("res://scripts/prologue/balance.gd")
const REFLEX_BAR := preload("res://scripts/prologue/reflex_bar.gd")
const PUSH_LINE := preload("res://scripts/prologue/push_line.gd")
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const STREAM := preload("res://scripts/water_stream.gd")
const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const FIGURE_SHADER := preload("res://scripts/figure.gdshader")
const LIGHT := preload("res://scripts/procession/light.gdshader")
const LIGHT_FLOOD := preload("res://scripts/light_flood.gd")
const TUTORIAL := preload("res://scripts/prologue/tutorial.gd")
const RAY_REVEAL := preload("res://scripts/prologue/ray_reveal.gdshader")
const RAY_REVEAL_TIME := 1.8     ## s the rays take to become opaque from the top down, at the ending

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
var _poured := false          ## the jar and the bowl are both back: the water runs
var _stream_tween: Tween
var _jar_help := ""
var _jar_wait := 0.0
var _pieces := {}             ## registry ID -> MoveableObject, for the pieces the lessons move
var _carried: Array[String] = []   ## what is in his hand: the jar, or one or both beards
var read_any := false         ## a figure has been clicked and read (the tutorial waits for it)
var _balance_wait := false    ## the balance is in place but paused until [enter] (the first time, with the screen dark)
var _balance_taught := false  ## the balance's tutorial has been shown
var _bumps := 0               ## fresh pushes against 151ab's left wall before the swap is done
var _bump_frame := -10
var _start_x := 0.0           ## where he starts in the first vignette: his drawing's place in the scene
var read_target := ""         ## the mummiform the tutorial's read step lights and waits for
var _swap_read := {}          ## the 151ab figures read so far: the two mummiforms and Anubis
var _found := {}              ## puzzles whose Find line Hint has given, so the next press climbs their ladder
var _drag := {}               ## the press in progress: kind, id, moved, p0, origin, turn_from
var _opened := {}             ## puzzles whose attempt has opened (for the trace)
var _balance = BALANCE.new()
var _minigame := false        ## the balance is on: the camera holds, and the keys are the balance's
var _balance_phase := ""      ## "enter" while the line goes out and he walks round behind the left mummiform, then "play"
var _pivots := {}             ## the two mummiforms' registry IDs -> the node they rock about (at their feet)
var _outlines := {}           ## texture -> its filled outlines (the fall's collisions)
var _feet := {}               ## mummiform and side -> the corner it tips about
var _pivot_home := {}         ## and where each stands (a fallen one tips about a corner, which moves its node)
var _falling: Node2D          ## the pivot of the mummiform that is lying or getting up: the rocking leaves it be
var _push_goal := 0.0         ## how far out the left double line is meant to be (the avatar may walk that far left)
var _push_amount := 0.0       ## how far out it is now
var _glow_for := -1           ## whose turn the glow is on: 0 left, 1 right
var _push_tween: Tween
var _push_line                ## push_line.gd: the picture swept out to the left
var _sweeps := 0              ## bumped on each start and end of a balance: a stale sweep does nothing
var _bar                      ## reflex_bar.gd: the balance's bar
var _balance_glow: Sprite2D   ## the soft glow on the mummiform whose turn it is
var _framing: Tween
var _camera_hold := 0.0       ## s the camera stays where the jar lesson held it: the dark is still fading from where it was
var _fall: Tween              ## a fallen mummy lying and getting up; the wobble waits for it
var _wobble_time := 0.0
var _light
var _tutorial

@onready var _pivot: Node2D = $Figures/Spell151de/MummyLeft
@onready var _shrine_lines: Sprite2D = $Figures/Spell151de/spell151de_shrine_lines   ## the shrine's front lines: they go while the balance's bar stands there


## The right mummiform rocks about its feet as the left one does (the scene has a pivot for the left only).
func _build_right_pivot() -> void:
	var sprite: Sprite2D = $Figures/Spell151de/spell151de_mummy_right
	var half := sprite.texture.get_height() / 2.0
	var pivot := Node2D.new()
	pivot.name = "MummyRight"
	pivot.position = sprite.position + Vector2(0.0, half)
	var parent := sprite.get_parent()
	parent.add_child(pivot)
	parent.move_child(pivot, sprite.get_index())
	sprite.reparent(pivot, false)
	sprite.position = Vector2(0.0, -half)
	_pivots[LEANING] = _pivot
	_pivots[RIGHT_MUMMY] = pivot
	for id in _pivots:
		_pivot_home[id] = _pivots[id].position


func _ready() -> void:
	_build_right_pivot()
	intro_body = PUZZLES.message("prologue.intro")
	_tutorial = TUTORIAL.new(self, hud)
	add_child(_tutorial)
	for id in SWAP + CARRIED.keys():
		_pieces[id] = _piece(id)
	var mummy: Sprite2D = $Figures/Spell154/spell154_mummy
	var material := ShaderMaterial.new()
	material.shader = FIGURE_SHADER
	material.set_shader_parameter("use_carry_mask", true)
	material.set_shader_parameter("carry_mask", FIGURE_MASK.create_texture(mummy.texture, 0))
	mummy.material = material
	_light = LIGHT_FLOOD.new(LIGHT)
	_light.points = _sun_points
	add_child(_light)
	var left_line: Node2D = $Foreground/Frame151de/Left
	_push_line = PUSH_LINE.new($Papyrus.material, left_line.global_position.x, left_line.global_position.y + 808.0,
		$Strip/Strip152.texture)
	add_child(_push_line)
	_bar = REFLEX_BAR.new()
	_bar.balance = _balance
	_bar.visible = false
	var shrine: Sprite2D = $Figures/Spell151de/spell151de_shrine      # the bar sits behind the shrine's ink: its frame is drawn over the bar's edges
	shrine.get_parent().add_child(_bar)
	shrine.get_parent().move_child(_bar, shrine.get_index())
	# The avatar's sprite may sit off its node in the scene (the author's start position): that is where he starts, drawn;
	# the node takes the offset and the sprite stands on it, so the walls, carrying and clicks agree with the drawing.
	_start_x = avatar.position.x + avatar.sprite.position.x
	avatar.sprite.position = Vector2.ZERO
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
	_light.off()
	_reset_lessons()
	super.reset()
	_set_rays_visible(Scroll.viewing)      # they belong to the ending: not drawn until the whole level is done
	if Scroll.viewing:
		for id in _pieces:
			_place_at_solved(id)
		_figure_sprite(TURNED).scale = Vector2.ONE
		balance_done = true
		jar_done = true
		_poured = true
		STREAM.set_share(figures[STREAM_ID], 1.0)
	place(level.order[0])
	_tutorial.start()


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
		return x + WALL_GIVE - _push_goal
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
	if _minigame or _jar_help in ["pick", "place"] or _camera_hold > 0.0:   # the camera moved once to the balance's (or the jar's) framing and holds there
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
	avatar.position = Vector2(_start_x if i == 0 and _start_x > 0.0 else _entry_for(key), ground())
	avatar.facing = -1
	_update_camera(1.0)


func _entry_for(key: String) -> float:
	return origin(key).x + stage(key).wall_right - WALL_GIVE - ENTRY_DEPTH


func _input(event: InputEvent) -> void:
	if _tutorial == null or hud.is_blocking():
		return
	if OS.is_debug_build() and (TRACE._debug_menu_visible or (event is InputEventKey and event.keycode in [KEY_T, KEY_UP, KEY_DOWN])):
		return
	if _jar_help in ["pick", "place"]:
		_jar_tutorial_input(event)
		return
	if _tutorial.scene_locked:   # the scene cannot be clicked yet
		if event is InputEventMouseButton or event is InputEventMouseMotion:
			get_viewport().set_input_as_handled()
		return
	if _tutorial.step not in ["walk", "read"]:
		return
	if event is InputEventMouseMotion:
		var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		var target := read_target if _tutorial.step == "read" and _pick(point) == read_target else ""
		_set_hover(target)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
			return
		var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		var id := _pick(point)
		if _tutorial.step == "walk" and id.is_empty() and point.y >= SCROLL_CAMERA.VIEW_TOP \
				and event.position.y >= hud.top_height() and event.position.y < get_viewport_rect().size.y - hud.bottom_height():
			walk_then(point.x)
		elif _tutorial.step == "read" and id == read_target:
			_click(id)      # he walks to it first, as for any figure, and reads it on arrival
	elif event is InputEventKey and event.keycode not in [KEY_LEFT, KEY_RIGHT]:
		get_viewport().set_input_as_handled()


func _jar_tutorial_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _jar_help == "pick":
		var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		_set_hover(JAR if _pick(point) == JAR else "")
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if _jar_help == "place" and not _drag.is_empty():
			get_viewport().set_input_as_handled()
			if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
				_drag_release(point)
			return
		var id := _pick(point)
		if _jar_help == "place" and id in [JAR, BOWL]:
			return
		get_viewport().set_input_as_handled()
		if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
			return
		if _jar_help == "pick" and id == JAR:
			TRACE.click(id, "piece", true)
			walk_then(stand_x(bounds(id)), record.bind(id))     # as ever: he walks to it, then picks it up
		elif _jar_help == "place" and id.is_empty() and point.y >= SCROLL_CAMERA.VIEW_TOP \
				and event.position.y >= hud.top_height() and event.position.y < get_viewport_rect().size.y - hud.bottom_height():
			walk_then(point.x)
	elif event is InputEventKey and (_jar_help == "pick" or event.keycode not in [KEY_LEFT, KEY_RIGHT]):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _finishing:            # the ending plays out; nothing to walk to or read
		return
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
	_camera_hold = maxf(0.0, _camera_hold - delta)
	_update_jar_tutorial(delta)
	# in the row he walks in front of the double lines; in the column, and coming into the row, behind them
	avatar.z_index = $Foreground.z_index + 1 if in_row() and not (_changing and not _finishing) else 0
	for id in CARRIED:
		_pieces[id].worn_z_index = avatar.z_index + 5   # what he carries stays in front of him
	if _minigame:
		_balance_update(delta)
	elif not balance_done:
		_idle_rock(delta)


## The jar lesson's tutorial, started once the sprint is done (or by a click on the woman without her jar): he runs on for
## JAR_NOTICE_DELAY s, then the camera frames the jar and the woman and he must take the jar (only it is lit), then
## drag it to her (she, he and the jar are lit).
func start_jar_tutorial() -> void:
	if not Scroll.tutorial or Scroll.viewing or not _jar_help.is_empty() or jar_done or JAR in _carried or _pieces[JAR].locked_in_place:
		return
	_jar_help = "wait"
	_jar_wait = JAR_NOTICE_DELAY


func _update_jar_tutorial(delta: float) -> void:
	if _jar_help == "wait":
		_jar_wait -= delta
		if _jar_wait <= 0.0 and _drag.is_empty() and not _minigame and not _changing and tutorial_can_force():
			_tutorial.finish_sprint()
			_jar_help = "pick"
			avatar.stop()
			avatar.keys = false
			_frame_jar()
			hud.say_instructions("Scribe", PUZZLES.message("prologue.tutorial.jar"), "default", func(): return _jar_help == "pick")
			hud.focus()
	if _jar_help == "pick":
		hud.set_focus_world([spotlight(JAR)], avatar.sprite)    # he stays visible
	elif _jar_help == "place":
		hud.set_focus_world([spotlight(WOMAN), spotlight(JAR)], avatar.sprite)


func spotlight(id: String) -> TextureRect:
	return figures[JAR].get_node("Spotlight") if id == JAR else $Spotlights.get_node(id)


## The camera moves once to show the jar and the woman, and holds there until the lesson is done.
func _frame_jar() -> void:
	var v := view()
	var visible := get_viewport_rect().size.x / camera.zoom.x
	var x := SCROLL_CAMERA.clamp_between((bounds(JAR).get_center().x + bounds(WOMAN).get_center().x) / 2.0, visible, v.left, v.right)
	if _framing != null:
		_framing.kill()
	_framing = create_tween()
	_framing.tween_property(camera, "position:x", x, REFOCUS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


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
	if _changing or hud.is_blocking() or in_row():
		return
	if not stage_done():
		# each fresh push against 151ab's closed left wall (not every frame of a held key) is an attempt
		var frame := Engine.get_process_frames()
		if level.column[part] == "151ab" and frame - _bump_frame > 1:
			_bumps += 1
			if _bumps >= BUMPS_BEFORE_NOTE:
				_say("Scribe", PUZZLES.text(SWAP_ENTRY, "feedback", "blocked"))
		_bump_frame = frame
		return
	descend()


## Whether the vignette being played is done: a column vignette by its own lesson; the row once every lesson is.
func stage_done() -> bool:
	if Scroll.viewing:
		return true
	if in_row():
		return all_done()
	return swap_done if level.column[part] == "151ab" else mummy_done


func all_done() -> bool:
	return swap_done and mummy_done and beards_done and balance_done and turn_done and jar_done and _pieces[BOWL].locked_in_place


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


## Every lesson done: he walks to the head of 154's bier, the sun shines down its rays, the light floods the screen,
## and the prologue is restored: on to the funeral procession.
func _check_done() -> void:
	if not Scroll.viewing and all_done() and in_row() and not _finishing and not _tutorial.hint_before_ending():
		_ending()


func _ending() -> void:
	_changing = true
	_finishing = true
	_drag = {}
	avatar.keys = false
	_transition = create_tween()
	_transition.tween_interval(ENDING_WAIT)
	_transition.tween_callback(func(): avatar.walk_to(clampf(bier_head_x(), min_x(), max_x()), _shine))


## Where he stands for the ending: just past the head of 154's bier (its right end, the lion's head).
func bier_head_x() -> float:
	return _descriptions.sprite_bounds(figures[BIER]).end.x + HEAD_GAP


func _shine() -> void:
	avatar.facing = -1
	_transition = create_tween()
	_reveal_rays(_transition)
	_transition.tween_callback(func(): Sound.play("prologue.shine"))
	_light.swell(_transition)
	_transition.tween_interval(0.4)
	_transition.tween_callback(func():
		if get_tree().current_scene == self:       # not when a test has the scene
			Scroll.finish("prologue"))


## The two rays (and the extension) are not drawn until the ending (or in View mode).
func _set_rays_visible(shown: bool) -> void:
	for ray: Sprite2D in drawings(RAY):
		ray.visible = shown
		ray.material = null


## They become opaque from the top and spread to the bottom (added to `t`).
func _reveal_rays(t: Tween) -> void:
	var rays := drawings(RAY)
	var material := ShaderMaterial.new()
	material.shader = RAY_REVEAL
	var span := bounds(RAY)
	var soft: float = material.get_shader_parameter("soft") if material.get_shader_parameter("soft") != null else 90.0
	material.set_shader_parameter("front", span.position.y - soft)
	for ray: Sprite2D in rays:
		ray.material = material
		ray.visible = true
	t.tween_method(func(y: float) -> void: material.set_shader_parameter("front", y), span.position.y - soft, span.end.y + soft, RAY_REVEAL_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void:
		for ray: Sprite2D in rays:
			ray.material = null)


## The light comes from the sun disc and, as it spreads, runs down the rays to the body.
func _sun_points() -> Dictionary:
	var disc: Vector2 = figures[SUN].global_position
	var rays := bounds(RAY)
	return {"sun_a": disc, "sun_b": disc.lerp(Vector2(rays.get_center().x, rays.end.y), _light.spread)}


func playtest_actions() -> Array:
	var actions := []
	for key in level.order:
		actions.append(["Setup: stand in " + key, _playtest_place.bind(key)])
	actions.append_array([
		["Tutorial: " + ("on" if Scroll.tutorial else "off"), _toggle_tutorial],
		["Setup: mummies on the wrong sides", _reset_swap],
		["Complete swap", _solve_swap],
		["Complete mummy", _mummy_entry],
		["Setup: beards in 154", _reset_beards],
		["Complete beards", _complete_beards],
		["Setup: balance at the wobbling mummy", _playtest_balance],
		["Complete balance", _solve_balance],
		["Setup: mummy turned the wrong way", _reset_turn],
		["Complete turn", _solve_turn],
		["Setup: jar under the second Anubis", _reset_jar],
		["Complete jar", _complete_jar],
		["Complete bowl", _place_bowl],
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


## He is still coming in through a vignette's wall (behind the papyrus in front): nothing is lit round him yet.
func is_entering() -> bool:
	return _changing


func clear_hover() -> void:
	_set_hover("")


## The mummiform the tutorial's read step lights: of the two, the one he is not standing in front of.
func choose_read_target() -> String:
	var body: Rect2 = avatar.sprite.get_global_transform() * avatar.sprite.get_rect()
	var covered := func(id: String) -> float:
		var overlap := body.intersection(bounds(id))
		return overlap.size.x * overlap.size.y if overlap.has_area() else 0.0
	read_target = SWAP[1] if covered.call(SWAP[1]) < covered.call(SWAP[0]) else SWAP[0]
	return read_target


## How many of the two mummiforms and Anubis have been clicked and read.
func swap_read_count() -> int:
	return _swap_read.size()


## The two mummiforms and Anubis have all been clicked and read (the tutorial then says to put the clues together).
func swap_all_read() -> bool:
	return _swap_read.size() == SWAP.size() + 1


## The tutorial may stop the game for a forced step only when nothing is in the middle of happening.
func tutorial_can_force() -> bool:
	return _drag.is_empty() and not _changing and not _minigame and not _finishing and _carried.is_empty()


func _toggle_tutorial() -> void:
	Scroll.tutorial = not Scroll.tutorial
	if not Scroll.tutorial:
		# turned off: whatever lesson of the tutorial is on is over, and he walks and clicks as ever
		_clear_jar_tutorial()
		if _balance_wait:     # the dark goes; the game still waits for [enter]
			hud.release_focus()
		if not _minigame and not _changing and not _finishing:
			avatar.keys = true
	_tutorial.start()


## Hint: the lesson he is nearest to (the one in his hand, or the balance while it is on). Find, where to look, comes
## first; the next press climbs that lesson's ladder.
func hint() -> void:
	if Scroll.viewing:
		super.hint()
		return
	var puzzle := _hint_lesson()
	if puzzle == "":
		return
	var line := ""
	if _opened.has(puzzle) or _found.has(puzzle):
		line = _hints.advance(puzzle, HINT_PHASES.get(puzzle, ""))
	if line == "":
		line = _hints.find(puzzle)
	if line == "":      # a puzzle with no Find line (151ab, the only thing on screen at first) starts at its ladder
		line = _hints.advance(puzzle, HINT_PHASES.get(puzzle, ""))
	_found[puzzle] = true
	if line != "":
		hud.say("Hint", line)


func _hint_lesson() -> String:
	if _minigame:
		return "prologue.balance"
	if not _carried.is_empty():
		return CARRIED[_carried[0]]
	var lessons := []
	if not in_row():
		lessons = [[SWAP_ENTRY, swap_done, SWAP[0]]] if level.column[part] == "151ab" else [["prologue.mummy", mummy_done, MUMMY_151C]]
	else:
		lessons = [["prologue.beards", beards_done, BEARDS.keys()[0]], ["prologue.balance", balance_done, LEANING],
			["prologue.jar", jar_done, JAR], ["prologue.flip", turn_done, TURNED]]
	var nearest := ""
	var distance := INF
	for lesson in lessons:
		if lesson[1]:
			continue
		var d := absf(figures[lesson[2]].global_position.x - avatar.position.x)
		if d < distance:
			nearest = lesson[0]
			distance = d
	return nearest


## --- Lessons ---------------------------------------------------------------------------------------------------

## A piece the lessons move: its start is its scene position; `solved_position` is where it belongs.
func _piece(id: String) -> MoveableObject:
	var sprite: Sprite2D = $Figures.find_child(id, true, false)
	var piece := MoveableObject.new()
	add_child(piece)
	piece.setup(id, sprite)
	piece.carriable = CARRIED.has(id)
	var at: Vector2 = sprite.get_meta("solved_position")
	if BEARDS.has(id):   # it goes on with the rocking mummiform, about its feet
		var rocker: Node2D = _pivots[BEARDS[id]]
		piece.set_to_loc(rocker, Transform2D(0.0, at - rocker.position), piece.from_loc_z_index)
	else:
		piece.set_to_loc(sprite.get_parent(), Transform2D(0.0, at), piece.from_loc_z_index)
	return piece


func _figure_sprite(id: String) -> Sprite2D:
	return figures[id]


func _reset_lessons() -> void:
	_end_minigame()
	_clear_jar_tutorial()
	if _framing != null:
		_framing.kill()
	if _fall != null:
		_fall.kill()
	_drag = {}
	_opened = {}
	_carried = []
	_found = {}
	read_any = false
	_camera_hold = 0.0
	_balance_wait = false
	_balance_taught = false
	_swap_read.clear()
	_bumps = 0
	swap_done = false
	mummy_done = false
	beards_done = false
	balance_done = false
	turn_done = false
	jar_done = false
	_poured = false
	_wobble_time = 0.0
	for id in _pieces:
		_pieces[id].reset()
	_figure_sprite(TURNED).scale = Vector2(-1.0, 1.0)
	_stand_up()
	_sweeps += 1
	_push_line.cancel()
	_show_figures(true)
	_push_goal = 0.0
	_set_push(0.0)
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


## The journal entry a lesson adds.
func _journal_puzzle(puzzle: String, picture: String) -> void:
	if puzzle in journal:
		return
	journal.append(puzzle)
	Sound.play("journal.entry")
	hud.add_journal_entry(PUZZLES.text(puzzle, "feedback", "journal_title"), PUZZLES.text(puzzle, "feedback", "journal_note"),
		figures[picture].texture, journal.size(), figures.size(), puzzle)


## A locked part is picked as the whole it belongs to.
func _pick(point: Vector2) -> String:
	var id := super._pick(point)
	if id == SHRINE:
		return ANUBIS
	if BALLS.has(id):
		return BALLS[id]
	if id == STREAM_ID:
		return "spell152_kneeling_woman" if _poured else ""
	if PART_OF.has(id) and _pieces[id].locked_in_place:
		return PART_OF[id]
	return id


## A whole glows with the parts locked into it.
func drawings(id: String) -> Array:
	var out: Array = super.drawings(id)
	if id == ANUBIS:
		out = out + drawings(SHRINE)
	for ball in BALLS:
		if BALLS[ball] == id:
			out.append(figures[ball])
	if id == "spell152_kneeling_woman" and _poured:
		out = out + [figures[STREAM_ID]]
	for part_id in PART_OF:
		if PART_OF[part_id] == id and _pieces.has(part_id) and _pieces[part_id].locked_in_place:
			out.append(figures[part_id])
	return out


func _set_hover(id: String) -> void:
	if id == _hover:
		return
	super._set_hover(id)
	_join_part_glows()
	if id == WOMAN and _poured:
		for glow in _glows:
			var mat: ShaderMaterial = glow.material
			var color: Color = mat.get_shader_parameter("procession")
			color.a *= WATER_GROUP_GLOW_ALPHA
			mat.set_shader_parameter("procession", color)


## A piece locked into its whole (a beard on its mummy, the jar and the bowl in the woman's hands) glows as one with it:
## one glow, not two stacked ones (brighter where they overlap). A beard still loose is a thin stroke, so its glow
## reaches further and is softer than a drawing's, not a tight dense line.
func _join_part_glows() -> void:
	for glow: Sprite2D in _glows.duplicate():
		var part := glow.get_parent() as Sprite2D
		var part_id: String = part.get_meta("registry_id", "")
		var whole_id: String = BALLS.get(part_id, "")
		if part_id == SHRINE:
			whole_id = ANUBIS
		if PART_OF.has(part_id) and _pieces[part_id].locked_in_place:
			whole_id = PART_OF[part_id]
		if whole_id != "":
			for whole: Sprite2D in _glows:
				if whole.get_parent() == figures[whole_id]:
					UI.glow_include(whole, part)
			_glows.erase(glow)
			glow.queue_free()
		elif BEARDS.has(part_id):
			var mat: ShaderMaterial = glow.material
			var color: Color = mat.get_shader_parameter("procession")
			color.a *= BEARD_GLOW_ALPHA
			mat.set_shader_parameter("procession", color)
			mat.set_shader_parameter("pad", BEARD_GLOW_REACH)


## A press on a lesson piece that starts a drag. Returns false for anything else (the walk handles it).
func _press(id: String, p: Vector2) -> bool:
	if Scroll.viewing:
		return false
	if id in SWAP and not swap_done:
		_begin("swap", id, p)
	elif CARRIED.has(id) and id in _carried:
		_begin("carry", id, p)
	elif id == TURNED and not turn_done:
		_begin("turn", id, p)
	else:
		return false
	return true


func _begin(kind: String, id: String, p: Vector2) -> void:
	if kind == "swap":
		_open(SWAP_ENTRY)
	elif kind == "turn":
		_open("prologue.flip")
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
		if _drag.kind == "swap":
			_say("Scribe", PUZZLES.message("interaction.pick_up") % ("the " + str(_descriptions.entries[id].name).to_lower()))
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
		"turn":
			_drop_turn(p, d)


## Where he stands to deal with a figure that spans `r`: beside it, his body clear of it (never over it, so he does not hide
## it), on the side he is nearer, or on the other if a wall is in the way.
func stand_x(r: Rect2) -> float:
	var half: float = (avatar.sprite.get_global_transform() * avatar.sprite.get_rect()).size.x / 2.0
	var options: Array = []
	for x: float in [r.position.x - half - FIGURE_GAP, r.end.x + half + FIGURE_GAP]:
		if x >= min_x() and x <= max_x():
			options.append(x)
	if options.is_empty():
		return avatar.reach(r)
	options.sort_custom(func(a: float, b: float) -> bool: return absf(a - avatar.position.x) < absf(b - avatar.position.x))
	return options[0]


## A click on a figure: the walk goes to it and records it.
func _click(id: String) -> void:
	TRACE.click(id, _descriptions.target_class(id))
	walk_then(stand_x(bounds(id)), record.bind(id))


## What a figure's click does: the walk's description and journal, or what the lesson says of it, and the lessons
## a click starts.
func record(id: String) -> void:
	if Scroll.viewing:
		super.record(id)
		return
	read_any = true
	if id in SWAP or id == SWAP_ANUBIS:
		_swap_read[id] = true
	if id in SWAP and not swap_done:
		_read(id, "wrong_sides")
	elif id in [LEANING, RIGHT_MUMMY] and not balance_done:
		if not _minigame:
			_balance_begin()
	elif id in BEARDS.values() and not _beard_on(id):
		_read(id, "no_beard")
	elif id == BIER and BEARDS.keys().any(func(beard): return beard not in _carried and not _pieces[beard].locked_in_place):
		_read(id, "beards")
	elif id == TURNED and not turn_done:
		_read(id, "wrong_way")
	elif id == WOMAN:
		if not jar_done and JAR not in _carried and Scroll.tutorial and _jar_help.is_empty():
			_tutorial.finish_sprint()
			start_jar_tutorial()
		# what she holds, as she is described: nothing, the jar, the offerings, or both
		var holds := (1 if _pieces[JAR].locked_in_place else 0) + (2 if _pieces[BOWL].locked_in_place else 0)
		_read(id, ["empty", "jar", "bowl", "full"][holds])
	else:
		super.record(id)
	match id:
		MUMMY_151C:
			_mummy_entry()
		_:
			if CARRIED.has(id) and id not in _carried and not _pieces[id].locked_in_place:
				_take(id)


## A figure's description in one of its registry states.
func _read(id: String, variant: String) -> void:
	_descriptions.inspect(id, hud, journal, figures[id].texture, figures.size(), variant)


func _beard_on(mummy: String) -> bool:
	for beard in BEARDS:
		if BEARDS[beard] == mummy:
			return _pieces[beard].locked_in_place
	return false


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
		_solve_swap()     # each lands on its drawn place (`solved_position`), wherever the other started
	else:
		var from: Vector2 = figures[d.id].global_position
		piece.cancel_hold()
		TRACE.drag_finish(d.id, p, "", "restored")
		_slide(figures[d.id], from)
		_say("Scribe", PUZZLES.text("prologue.swap", "feedback", "wrong_drop"))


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
	for id in SWAP + ["spell151ab_anubis"]:
		for drawing in drawings(id):
			UI.success_flash(drawing)
	_say("Scribe", PUZZLES.text("prologue.swap", "success"))


func _place_at_solved(id: String) -> void:
	var piece: MoveableObject = _pieces[id]
	if id in SWAP:
		piece.set_to_loc(piece.from_loc_parent, Transform2D(0.0, figures[id].get_meta("solved_position")), piece.from_loc_z_index)
	piece.place()
	piece.lock_in_place()


func _reset_swap() -> void:
	swap_done = false
	for id in SWAP:
		_pieces[id].reset()


func _take(id: String) -> void:
	var puzzle: String = CARRIED[id]
	_open(puzzle)
	_pieces[id].wear(avatar, CARRY_POSES[id])
	_carried.append(id)
	if id == BOWL:
		_say(str(_descriptions.entries[BOWL].name), PUZZLES.message("interaction.pick_up") % "a plate of offerings")
		return
	if id == JAR and Scroll.tutorial:
		_tutorial.finish_sprint()
		_jar_help = "place"
		avatar.stop()      # he stands still, turned to face the woman
		avatar.facing = -1 if bounds(WOMAN).get_center().x < avatar.position.x else 1
		avatar.keys = true
		hud.say_instructions("Scribe", PUZZLES.text(puzzle, "instructions"), "default", func(): return _jar_help == "place")
		hud.focus()
	elif BEARDS.has(id):
		var another := BEARDS.keys().any(func(beard: String) -> bool: return beard != id and (beard in _carried or _pieces[beard].locked_in_place))
		_say("Scribe", PUZZLES.text(puzzle, "feedback", "pick_second" if another else "pick_first"))
	else:
		_say("Scribe", PUZZLES.text(puzzle, "instructions"))


## The top of a mummy's drawing: where a beard goes on, with some slack.
func _head(id: String) -> Rect2:
	var b: Rect2 = _descriptions.sprite_bounds(figures[id])
	return Rect2(b.position, Vector2(b.size.x, b.size.y * 0.3)).grow(DROP)


## Something carried (a beard, the jar) dropped on its place is put there; anywhere else it goes back into his hand.
func _drop_carry(p: Vector2, d: Dictionary) -> void:
	var piece: MoveableObject = _pieces[d.id]
	var puzzle: String = CARRIED[d.id]
	if _drop_target(d.id).has_point(p):
		if d.id == BOWL:
			TRACE.drag_finish(BOWL, p, WOMAN, "placed")
			_place_bowl()
			return
		_place_at_solved(d.id)
		_carried.erase(d.id)
		TRACE.drag_finish(d.id, p, BEARDS.get(d.id, JAR), "placed")
		_say("Scribe", PUZZLES.text(puzzle, "feedback", "placed"))
		if d.id == JAR:
			_solve_jar()
		elif _beards_placed():
			_solve_beards()
	else:
		piece.cancel_hold()
		TRACE.drag_finish(d.id, p, "", "restored")
		var line := PUZZLES.message("prologue.bowl_wrong_drop") if d.id == BOWL else PUZZLES.text(puzzle, "feedback", "wrong_drop")
		_say("Scribe", line)


func _place_bowl() -> void:
	if _pieces[BOWL].locked_in_place:
		return
	_carried.erase(BOWL)
	_place_at_solved(BOWL)
	_set_hover("")
	TRACE.attempt_end("win", {}, "prologue.bowl")
	_pour()
	_check_done()


## Where a carried piece is accepted: its mummy's head for a beard, its drawn place for the jar.
func _drop_target(id: String) -> Rect2:
	if BEARDS.has(id):
		return _head(BEARDS[id])
	var at: Vector2 = _figure_sprite(id).get_parent().to_global(_figure_sprite(id).get_meta("solved_position"))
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
	_check_done()


func _complete_beards() -> void:
	for id in BEARDS:
		if not _pieces[id].locked_in_place:
			_place_at_solved(id)
	for id in BEARDS:
		_carried.erase(id)
	_solve_beards()


func _reset_beards() -> void:
	beards_done = false
	for id in BEARDS:
		_carried.erase(id)
		_pieces[id].reset()


## 151c: the mummy's click records the mummy and the bier, which way it lies and how the bier looks.
func _mummy_entry() -> void:
	if mummy_done:
		return
	_open("prologue.mummy")
	_journal_puzzle("prologue.mummy", MUMMY_151C)
	mummy_done = true
	TRACE.attempt_end("win", {}, "prologue.mummy")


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
	TRACE.attempt_end("win", {}, "prologue.flip")
	_say("Scribe", PUZZLES.text("prologue.flip", "success"))
	_check_done()


func _reset_turn() -> void:
	turn_done = false
	_figure_sprite(TURNED).scale = Vector2(-1.0, 1.0)


## The balance: clicking either mummiform sends him round behind the left one while the screen sweeps out to the left
## (see push_line.gd): the camera first moves, once, to frame the opened-out picture, then the picture of everything left of
## 151de's left double line slides left; the reflex game starts when he is in place, and the camera holds until it ends (a
## win, a fall, or [esc]).
func _balance_begin() -> void:
	if _fall != null and _fall.is_running():
		return
	_open("prologue.balance")
	_minigame = true
	_balance_phase = "enter"
	avatar.stop()
	avatar.keys = false
	_balance.start()
	var instructions := PUZZLES.text("prologue.balance", "instructions")
	if instructions != "":
		hud.say_instructions("Scribe", instructions)
	_sweep_out()


## The camera moves to the framing (if it is not there), the picture is taken without him in it, then the screen sweeps
## out and he walks round to his place.
func _sweep_out() -> void:
	_sweeps += 1
	var sweep := _sweeps
	_push_goal = PUSH
	avatar.min_x = min_x()
	await _frame_balance()
	if sweep != _sweeps or not _minigame:
		return
	await _push_line.capture(self, _show_figures.bind(false), _show_figures.bind(true))
	if sweep != _sweeps or not _minigame:
		return
	_push_out(PUSH)
	walk_then(_stand_x(), _balance_ready)


## Hides (or brings back) the avatar and what he carries, for the frame the picture is taken in.
func _show_figures(shown: bool) -> void:
	avatar.visible = shown
	for id in _carried:
		_pieces[id].visible = shown


## Where he stands for the game: left of the left mummiform, STAND_GAP clear of it, in the room the sweep gives.
func _stand_x() -> float:
	return _pivot.global_position.x - _figure_sprite(LEANING).texture.get_width() / 2.0 \
		- avatar.sprite.texture.get_width() / 2.0 - STAND_GAP


## He is in place: he faces Anubis, the bar appears and the line starts (after the tutorial's pause, the first time).
func _balance_ready() -> void:
	if not _minigame or _balance_phase != "enter":
		return
	avatar.facing = 1
	_balance_phase = "play"
	# the shrine's front lines go, and the bar stands in the blank area they leave
	var area: Rect2 = _descriptions.sprite_bounds(_shrine_lines)
	_shrine_lines.visible = false
	_bar.size = area.size - Vector2.ONE * REFLEX_BAR.EDGE * 2.0
	_bar.global_position = area.get_center()
	_bar.visible = true
	_balance_wait = true     # the game waits for [enter] each time ...
	if Scroll.tutorial and not _balance_taught:
		# ... and the first time the screen is dark except the strip with the instructions
		_balance_taught = true
		hud.focus()


## The sweep goes out (to `amount`, px) or comes back, and with it how far left he may walk.
func _push_out(amount: float) -> void:
	_push_goal = amount
	avatar.min_x = min_x()
	if _push_tween != null:
		_push_tween.kill()
	_push_tween = create_tween()
	_push_tween.tween_method(_set_push, _push_amount, amount, PUSH_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_push(amount: float) -> void:
	_push_amount = amount
	_push_line.set_push(amount)


## The camera moves once to centre the opened-out picture, and is there when this returns.
func _frame_balance() -> void:
	var v := view()
	var visible := get_viewport_rect().size.x / camera.zoom.x
	var line_left: float = $Foreground/Frame151de/Left.global_position.x - PUSH
	var x := SCROLL_CAMERA.clamp_between((line_left + max_x() + WALL_GIVE) / 2.0, visible, v.left, v.right)
	if _framing != null:
		_framing.kill()
	if absf(camera.position.x - x) < 1.0:
		camera.position.x = x
		return
	_framing = create_tween()
	_framing.tween_property(camera, "position:x", x, REFOCUS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _framing.finished


func balance_waiting() -> bool:
	return _balance_wait


func _balance_input(event: InputEvent) -> void:
	if MINIGAME_VIEW.is_begin(event):
		if _balance_wait and _balance_phase == "play":
			_balance_wait = false
			hud.release_focus()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if not _balance_wait and _balance_phase == "play":
			_balance.press()
		get_viewport().set_input_as_handled()
	elif MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
		_balance.quit()
		get_viewport().set_input_as_handled()


## Each frame of the game: the line sweeps and both mummiforms rock as the game says (before it starts they rock as
## ever), the soft glow stays on the one whose turn it is, and the bar is drawn again.
func _balance_update(delta: float) -> void:
	_bar.queue_redraw()
	if _balance_phase != "play":
		_idle_rock(delta)
	else:
		if not _balance_wait:
			_balance.update(delta)
		for id in _pivots:
			if _pivots[id] != _resting_pivot():
				_pivots[id].rotation = deg_to_rad(_balance.rock(0 if id == LEANING else 1))
		if _balance.mummy() != _glow_for and _balance.outcome == "":
			_set_balance_glow(_balance.mummy())
	if _balance.outcome != "":
		_balance_end()


## Both rock before the game, the right one half a rock behind the left.
func _idle_rock(delta: float) -> void:
	_wobble_time += delta
	for id in _pivots:
		if _pivots[id] != _resting_pivot():
			_pivots[id].rotation = deg_to_rad(BALANCE.idle(_wobble_time + (BALANCE.PERIOD / 2.0 if id == RIGHT_MUMMY else 0.0)))


## The pivot of a mummiform that has fallen and is lying or getting up, which the rocking leaves be.
func _resting_pivot() -> Node2D:
	return _falling if _fall != null and _fall.is_running() else null


func _set_balance_glow(turn: int) -> void:
	_clear_balance_glow()
	var id := LEANING if turn == 0 else RIGHT_MUMMY
	_balance_glow = UI.sprite_glow(_figure_sprite(id), UI.Glow.PROCESSION)
	for beard in BEARDS:
		if BEARDS[beard] == id and _pieces[beard].locked_in_place:
			UI.glow_include(_balance_glow, _figure_sprite(beard))
	UI.glow_step(_balance_glow.create_tween(), _balance_glow, 0.0, 1.0, UI.HOVER_FADE)
	_glow_for = turn


func _clear_balance_glow() -> void:
	if is_instance_valid(_balance_glow):
		_balance_glow.queue_free()
	_balance_glow = null
	_glow_for = -1


func _balance_end() -> void:
	var outcome: String = _balance.outcome
	var fell: Node2D = _pivots[LEANING if _balance.failed == 0 else RIGHT_MUMMY] if _balance.failed >= 0 else null
	var side := 1.0 if fell != null and fell.rotation >= 0.0 else -1.0
	_end_minigame()
	avatar.keys = true
	TRACE.attempt_end(outcome, {"cause": _balance.cause, "round": _balance.round}, "prologue.balance")
	match outcome:
		"win":
			_solve_balance()
		"fail":
			_fall_over(fell, side)
			_say("Scribe", PUZZLES.text("prologue.balance", "feedback", "fell"))
		_:
			_wobble_time = 0.0


## It falls on over, the way it was swaying (`side` -1 to the left, 1 to the right), tipping about its lower corner as
## gravity pulls it, until it lies on the ground or hits something (the shrine, the other mummiform, him, the frame);
## it rests there, then gets up and rocks as ever.
func _fall_over(pivot: Node2D, side: float) -> void:
	if _fall != null:
		_fall.kill()
	_falling = pivot
	var id: String = _pivots.find_key(pivot)
	var from := absf(pivot.rotation)
	var rest := _lands_at(id, side, from)
	var span := minf(deg_to_rad(TIP_EASE), rest - from)
	var fall_time := FALL_TIME * sqrt(maxf(rest, deg_to_rad(FALLEN)) / deg_to_rad(FALLEN))
	var bounce := maxf(rest - 0.04, from)
	_fall = create_tween()
	_fall.tween_method(_tip.bind(id, side, from, span), from, rest, fall_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_fall.tween_method(_tip.bind(id, side, from, span), rest, bounce, 0.08)
	_fall.tween_method(_tip.bind(id, side, from, span), bounce, rest, 0.08)
	_fall.tween_interval(FALLEN_REST)
	_fall.tween_method(_tip.bind(id, side, 0.0, deg_to_rad(TIP_EASE)), rest, 0.0, RISE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fall.tween_callback(func(): _wobble_time = 0.0)


## The mummiform `id` tipped `a` radians to `side` about its foot on that side, which stays where it is: the node's
## transform in its parent. `weight` (0 to 1) eases in the foot's move from the rocking about the pivot.
func _tipped(id: String, side: float, a: float, weight := 1.0) -> Transform2D:
	var foot := _foot(id, side)
	var turn := Transform2D(side * a, Vector2.ZERO)
	return Transform2D(side * a, _pivot_home[id] + (foot - turn * foot) * weight)


## The lowest point of a mummiform's drawing on `side` (in its pivot's frame): the corner it tips about.
func _foot(id: String, side: float) -> Vector2:
	var key := id + str(side)
	if not _feet.has(key):
		var sprite := _figure_sprite(id)
		var low := -INF
		for shape: PackedVector2Array in _outline(sprite):
			for point in shape:
				low = maxf(low, (sprite.transform * point).y)
		_feet[key] = _edge_foot(sprite, side, low)
	return _feet[key]


## Among the points of the drawing within a few px of its lowest, the one furthest to `side`.
func _edge_foot(sprite: Sprite2D, side: float, low: float) -> Vector2:
	var foot := Vector2(0.0, low)
	var furthest := -INF
	for shape: PackedVector2Array in _outline(sprite):
		for point in shape:
			var p: Vector2 = sprite.transform * point
			if p.y > low - 6.0 and p.x * side > furthest:
				furthest = p.x * side
				foot = p
	return foot


## One step of a fall (or of getting up): the mummiform at `a` radians, having started at `from` and taken `span` to go over.
func _tip(a: float, id: String, side: float, from: float, span: float) -> void:
	var xf := _tipped(id, side, a, clampf((a - from) / maxf(span, 0.0001), 0.0, 1.0))
	_pivots[id].rotation = xf.get_rotation()
	_pivots[id].position = xf.origin


## The angle (radians from upright) a mummiform that starts falling at `from` comes to rest at: the ground, or what
## stops it first.
func _lands_at(id: String, side: float, from: float) -> float:
	var sprite := _figure_sprite(id)
	var outline := _outline(sprite)
	var parent_xf: Transform2D = _pivots[id].get_parent().global_transform
	var obstacles := _fall_obstacles(id)
	var a := from
	while a < PI / 2.0:
		var next := minf(a + deg_to_rad(FALL_STEP), PI / 2.0)
		var xf := parent_xf * _tipped(id, side, next) * sprite.transform
		for shape: PackedVector2Array in outline:
			var moved: PackedVector2Array = xf * shape
			for obstacle: PackedVector2Array in obstacles:
				if _overlap(moved, obstacle):
					return a
		a = next
	return PI / 2.0


## What a falling mummiform can hit: the shrine and Anubis, the other mummiform, him, and the frame's right-hand line.
func _fall_obstacles(id: String) -> Array:
	var out := []
	var solids: Array[Sprite2D] = [avatar.sprite, _figure_sprite(RIGHT_MUMMY if id == LEANING else LEANING)]
	for solid in [ANUBIS, SHRINE]:
		solids.append_array(drawings(solid))
	for sprite in solids:
		for shape: PackedVector2Array in _outline(sprite):
			out.append(sprite.global_transform * shape)
	var wall: Node2D = $Foreground/Frame151de/Right
	out.append(_corners(Rect2(wall.global_position + Vector2(0.0, -400.0), Vector2(40.0, 1200.0))))
	return out


## A sprite's filled outlines in its own frame (px from its origin), as the clicks see it.
func _outline(sprite: Sprite2D) -> Array:
	var texture := sprite.texture
	if not _outlines.has(texture):
		_outlines[texture] = _descriptions.outlines(texture)
	var size := texture.get_size()
	var at := sprite.get_rect().position
	var out := []
	for polygon: PackedVector2Array in _outlines[texture]:
		var shape := PackedVector2Array()
		for point in polygon:
			var p: Vector2 = point
			if sprite.flip_h:
				p.x = size.x - p.x
			if sprite.flip_v:
				p.y = size.y - p.y
			shape.append(p + at)
		out.append(shape)
	return out


func _corners(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## Whether two convex outlines overlap by more than a hair.
func _overlap(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	# a mirrored sprite's outline runs the other way round, which the clipper takes for a hole
	if Geometry2D.is_polygon_clockwise(a):
		a.reverse()
	if Geometry2D.is_polygon_clockwise(b):
		b.reverse()
	for shape: PackedVector2Array in Geometry2D.intersect_polygons(a, b):
		var area := 0.0
		for i in shape.size():
			area += shape[i].cross(shape[(i + 1) % shape.size()])
		if absf(area) > 4.0:
			return true
	return false


## Both mummiforms upright where they stand.
func _stand_up() -> void:
	for id in _pivots:
		_pivots[id].rotation = 0.0
		_pivots[id].position = _pivot_home[id]


func _end_minigame() -> void:
	_sweeps += 1
	_push_line.cancel()
	_show_figures(true)
	_balance.finish()
	_minigame = false
	_balance_phase = ""
	_bar.visible = false
	_shrine_lines.visible = true
	_clear_balance_glow()
	if _balance_wait:
		_balance_wait = false
		hud.release_focus()
	_push_out(0.0)
	if avatar.position.x < min_x():      # he comes back inside as the line does
		walk_then(min_x() + 30.0)


func _solve_balance() -> void:
	if balance_done:
		return
	_end_minigame()
	avatar.keys = true
	if _fall != null:
		_fall.kill()
	balance_done = true
	TRACE.attempt_end("win", {}, "prologue.balance")
	for id in _pivots:
		create_tween().tween_method(_tip.bind(id, signf(_pivots[id].rotation), 0.0, 1.0), absf(_pivots[id].rotation), 0.0, 0.3).set_trans(Tween.TRANS_SINE)
		UI.success_flash(_figure_sprite(id))
	_say("Scribe", PUZZLES.text("prologue.balance", "success"))
	_check_done()


func _reset_balance() -> void:
	_end_minigame()
	if _fall != null:
		_fall.kill()
	balance_done = false
	_wobble_time = 0.0
	_stand_up()


func _playtest_balance() -> void:
	_reset_balance()
	_playtest_place("151de")
	_balance_begin()


## 151de: the jar lies under the second Anubis. Put back in the woman's hands at 152 (with the bowl in her other
## hand), the woman, jar and bowl glow green and the stream runs out from the jar down to the seated man's hand.
func _solve_jar() -> void:
	if jar_done:
		return
	jar_done = true
	_clear_jar_tutorial()
	_set_hover("")
	TRACE.attempt_end("win", {}, "prologue.jar")
	_pour()
	_check_done()


## Both the jar and the bowl are in the woman's hands: she glows green and the water runs.
func _pour() -> void:
	if _poured or not jar_done or not _pieces[BOWL].locked_in_place:
		return
	_poured = true
	if _stream_tween != null:
		_stream_tween.kill()
	_stream_tween = create_tween()
	STREAM.run(_stream_tween, figures[STREAM_ID])
	_stream_tween.tween_callback(func(): UI.success_flash(figures[STREAM_ID]))
	# she glows green as one with the jar and the bowl in her hands: one glow, not three stacked (brighter where they overlap)
	var flash := UI.sprite_glow(figures[WOMAN], UI.Glow.SUCCESS)
	UI.glow_include(flash, figures[JAR])
	UI.glow_include(flash, figures[BOWL])
	UI.flash_glow(flash)
	Sound.play("prologue.water")
	_say("Scribe", PUZZLES.text("prologue.jar", "success"))


func _complete_jar() -> void:
	if jar_done:
		return
	_carried.erase(JAR)
	_place_at_solved(JAR)
	_solve_jar()


func _reset_jar() -> void:
	jar_done = false
	_poured = false
	_clear_jar_tutorial()
	_carried.erase(JAR)
	_pieces[JAR].reset()
	_hide_stream()


func _clear_jar_tutorial() -> void:
	if _jar_help in ["pick", "place"]:
		if _framing != null:
			_framing.kill()
		_camera_hold = hud.FOCUS_FADE      # not until the dark has faded: it does not move with the camera
		hud.release_focus()
		hud.end_instructions()
		avatar.keys = true
	_jar_help = ""


func _hide_stream() -> void:
	if _stream_tween != null:
		_stream_tween.kill()
	STREAM.set_share(figures[STREAM_ID], 0.0)
