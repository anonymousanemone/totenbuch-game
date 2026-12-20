## Spells 31-42: dangers on the road (Lepsius, Todtenbuch pl. XVI-XIX).
##
## The scroll reads right to left. The player (the adoring deceased of spell 30) walks left
## through the vignettes. Clicking a creature describes it. Clicking its spear takes the
## spear-bearer's place and starts the fight. Space thrusts. The spell-38 gate waits until the preceding dangers are overcome. Solving an encounter puts the vignette back as it is drawn on the plate.
## Positions come from assets/dangers/level.json, written by .claude/skills/build-levels/extract_dangers.py from the
## hand-made 300-dpi strip bod31-42.mdp. Distances below are in 200-dpi plate pixels and are
## multiplied by `unit` (level.json `scale`).
## Combat behavior lives in the per-minigame scripts; this scene owns shared state,
## walking, taking the breath of life, progression, and arena presentation.
extends Node2D

const TRACE := preload("res://scripts/playtest_trace.gd")
const CROCODILES := preload("res://scripts/dangers/crocodiles.gd")
const TWO_SNAKES := preload("res://scripts/dangers/two_snakes.gd")
const CREEPING_SNAKE := preload("res://scripts/dangers/creeping_snake.gd")
const BEETLES := preload("res://scripts/dangers/beetles.gd")
const LUNGING_SNAKE := preload("res://scripts/dangers/lunging_snake.gd")
const APEP := preload("res://scripts/dangers/apep.gd")
const DONKEY := preload("res://scripts/dangers/donkey.gd")
const SHEAF := preload("res://scripts/dangers/sheaf.gd")

var crocodiles = CROCODILES.new(self)
var two_snakes = TWO_SNAKES.new(self)
var creeping_snake = CREEPING_SNAKE.new(self)
var beetles = BEETLES.new(self)
var lunging_snake = LUNGING_SNAKE.new(self)
var apep = APEP.new(self)
var donkey = DONKEY.new(self)
var sheaf = SHEAF.new(self)


const HUD := preload("res://scripts/hud.gd")
const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")
const VIEW_TOP := SCROLL_CAMERA.VIEW_TOP
const DATA_PATH := "res://assets/dangers/level.json"
const SHEET_PATH := "res://assets/dangers/animation/spearers.json"   ## the spear-bearers' thrust (.claude/skills/make-artwork/spearers.py thrust)
const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const SHEET_TEX := "res://assets/dangers/animation/spearers.png"
const ASSET := "res://assets/dangers/figures/%s.png"
const AFTER_CHOICE := ["e39", "e40", "e41"]
const LIFE_CLUE_READ_SECONDS := 6.0
const LIFE_GAME_CLUE := 60.0       ## active seconds in one encounter, across visits
const LIFE_TOTAL_CLUE := 120.0     ## active seconds across all three encounters
const LIFE_CLUE_REPEAT := 60.0     ## active seconds of endless fighting from one telling of the life clue to the next
const LIFE_FLASH := 0.8
const BESIDE := 50.0
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const FIGHTS := ["crocs", "lunge", "twin", "creep", "roach", "apep", "donkey", "sheaf"]
const ARENA_FIGHTS := ["crocs", "roach", "lunge", "creep", "twin", "apep", "donkey", "sheaf"]   ## the vignette opens out across the screen
## Debug: true opens the road, so you can walk past spell 38 with dangers still undone (also
## `-- --open-road` on the command line). Keep it false for play.
const DEBUG_OPEN_ROAD := false

const ENCOUNTERS := preload("res://scripts/dangers/danger_encounters.gd").ENCOUNTERS
const END_X := 140.0     ## walking left past this (strip px), with every danger overcome, ends the level
const GLOW := UI.Glow.DEFAULT

var level: Dictionary
var unit := 1.0          ## strip px per plate px at 200 dpi (level.json `scale`)
var ground := 248.0      ## the line the figures stand on (level.json `ground`)
var rects := {}          ## sprite name -> Rect2 as drawn on the plate
var sheet: Dictionary    ## spearers.json: cell size, poses, and per bearer its row, place in the cell, tip and dir
var _sheet_tex: Texture2D
var actors := {}         ## sprite name -> Node2D pivot at the sprite's bottom centre
var boxes := {}          ## encounter id -> Vector2(x0, x1)

var _descriptions = preload("res://scripts/descriptions.gd").new("dangers")
var _hints = preload("res://scripts/puzzles.gd").new()
var solved := {}         ## encounter id -> true
var objects := {}
var _object_press: MoveableObject
var _object_press_screen := Vector2.ZERO
var _object_dragging := false

var items: Array[String] = []
var bites := 0
var finished := false
var journal: Array[String] = []
var _life_scores := {}
var _life_times := {}
var _life_total := 0.0
var _journal_due := {}    ## creatures whose journal entry waits for the fight to be left (nothing is written during one)
var _stats := {}         ## each creature fought: {attempts, time (s of active fighting)}, from the first fight on
var _focused := true     ## the game window has the focus (time away from it is not fighting time)
var _life_clue_given := false
var _life_clue_hold := 0.0
var _life_clue_wait := 0.0     ## active endless seconds since the life clue was last said
var _breath_times := {}       ## without either sign: active seconds per encounter, toward the breath clue
var _breath_total := 0.0
var _breath_clue_given := false
var current := {}        ## first unsolved encounter; spell 38 gates progress beyond it
var fight := {}          ## state of the running fight, empty when walking
var _hint_off := false   ## the Hint button is greyed out for a fight with no hints
var rng := RandomNumberGenerator.new()

var _time := 0.0
var _roach_need := -1     ## dev: overrides the number of beetles when set (ROACH_NEED)
var _instant := false     ## the autotest skips the crocodile vignette's opening and closing
var arena                 ## the opened-out vignette, between the strip and the actors (vignette_frame.gd)
var _strip_img: Image         ## the strip, read once to find where a caption's ink lies
var heka_known := false        ## the player has clicked a flashing heka sign
const FLESH_PATH := "res://assets/dangers/figures/flesh.png"   ## the flesh sign that counts his health (supplied, not cut)
const FLESH_GAP := 6.0          ## strip px between signs, drawn at their native asset size
const FLESH_LIFT := 8.0         ## strip px between the top of his head and the signs
const FLESH_SHIFT := 14.0       ## strip px the signs sit off the middle of his head, away from his spear hand
const FLESH_CLOSE := 0.8        ## the signs' size, of the asset's, in the close fights (they stay near the walking zoom); the wide ones draw them to scale
var _flesh_tex: Texture2D = _solid_ink_from(load(FLESH_PATH))
var _head_tops := {}            ## a picture (its texture and region) -> the top of its head (px of that picture), found once
var _head_images := {}          ## a texture's instance id -> its image, read once
var gate := {}           ## a "gate" encounter (spell 38): the way into it stays shut while one before it is undone
var _bump_time := -10.0
var _heka_signs: Array = []      ## flattened once from level.heka
var _session := 0
var _wipe: CanvasLayer          ## the breath signs sweeping the level away at the end (`_breath_wipe`)
var _fight_tweens: Array[Tween] = []
var _hover := []                ## the actors glowing under the pointer
var _caption := {}              ## the encounter whose caption glows under the pointer
var _caption_glow: Sprite2D
var _caption_inks := {}         ## caption id -> the strip's ink inside its cell (what its hover glow covers)
var _web_escape: JavaScriptObject
var _web_escape_down := false

@onready var avatar: Node2D = $Avatar
@onready var _item_poses := {"ankh38": $Avatar/CarryAnkh, "sail38": $Avatar/CarryBreath}
@onready var camera: Camera2D = $Camera
@onready var hud: CanvasLayer = $HUD
@onready var overlay: Node2D = $Overlay
## The column of signs between spells 41 and 40 (the papyrus and the strip's ink there, drawn
## again over him): walking on, he passes behind it. Hidden while a fight is open.
@onready var column: Node2D = $Foreground/Column


## The scene's palette is painted before any child's _ready reads it (UI.paint).
func _enter_tree() -> void:
	UI.paint(self)


func _ready() -> void:
	level = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	_descriptions.use_boxes($Hitboxes)
	var heka = level.get("heka", {})
	if heka is Dictionary:
		for words in heka.values():
			_heka_signs.append_array(words)
	unit = level.get("scale", 1.0)
	ground = level.ground
	avatar.speed *= unit
	avatar.bob_height *= unit
	# Scene transforms own placement; registry.json owns descriptions, level.json source-art data.
	for actor in $Pieces.find_children("*", "Node2D", true, false):
		if not actor.has_meta("actor_id"):
			continue
		var id: String = actor.get_meta("actor_id")
		assert(not actors.has(id), "Duplicate Dangers actor ID: " + id)
		actors[id] = actor
		actor.set_meta("home", actor.position)
		var size: Vector2 = actor.get_meta("size")
		rects[id] = Rect2(actor.position - Vector2(size.x / 2.0, size.y), size)
	for id in _item_poses:
		var item := MoveableObject.new()
		add_child(item)
		item.setup(id, _picture(actors[id]))
		item.carriable = true
		item.description_requested.connect(_describe_item.bind(item))
		objects[id] = item
	var avatar_size: Vector2 = avatar.get_meta("size")
	rects.avatar = Rect2(avatar.position - Vector2(avatar_size.x / 2.0, avatar_size.y), avatar_size)
	for b in level.boxes:
		boxes[b] = Vector2(level.boxes[b][0], level.boxes[b][1])
	# the spear-bearers come from one sprite sheet: the man as drawn with his spear in a pose, and over
	# him the spear alone in the same pose, shown on the scroll and tinted red for heka in a fight
	sheet = JSON.parse_string(FileAccess.get_file_as_string(SHEET_PATH))
	_sheet_tex = load(SHEET_TEX)
	if absf(float(sheet.reach) - CROC_THRUST * unit) > 0.5 or absf(float(sheet.back) - CROC_PREP * unit) > 0.5:
		push_warning("spearers.json reach/back do not match CROC_THRUST/CROC_PREP")
	for nm in sheet.bearers:
		var pole: String = nm + "_pole"
		actors[nm].get_parent().move_child(actors[pole], actors[nm].get_index() + 1)
		for a in [actors[nm], actors[pole]]:
			var sp: Sprite2D = _picture(a)
			var at := AtlasTexture.new()
			at.atlas = _sheet_tex
			sp.texture = at
		_bearer_pose(nm, 0.0)
	overlay.draw.connect(_draw_overlay)
	arena = VIGNETTE_FRAME.new(self, $Strip.texture, $Papyrus.material)
	move_child(arena.node, $Pieces.get_index())
	avatar.bumped.connect(_on_bumped)
	hud.setup(self, {
		"title": "Dangers on the Road",
		"journal_hint": "Each creature you overcome is recorded here.",
		"journal": _descriptions.journal_enabled(),
		"intro_title": "Spells 31–42: Dangers on the Road",
		"intro_body": _hints.message("dangers.intro"),
		"outro_title": "The road is clear",
	})
	hud.hint_pressed.connect(hint)
	hud.restart_pressed.connect(reset)
	hud.menu_pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	reset()
	Scroll.resume(self)
	_maybe_run_cli()
	if OS.has_feature("web"):
		_web_escape = JavaScriptBridge.create_callback(_on_web_escape)
		var window := JavaScriptBridge.get_interface("window")
		for kind in ["keydown", "keyup", "fullscreenchange"]:
			window.addEventListener(kind, _web_escape, true)


func _exit_tree() -> void:
	if _web_escape != null:
		var window := JavaScriptBridge.get_interface("window")
		for kind in ["keydown", "keyup", "fullscreenchange"]:
			window.removeEventListener(kind, _web_escape, true)


## The engine handles a keydown on the canvas. The browser can instead send it to the page,
## or handle fullscreen Escape itself and send only a release or a fullscreen change.
func _on_web_escape(args: Array) -> void:
	var event: JavaScriptObject = args[0]
	var leave := false
	if event.type == "fullscreenchange":
		leave = JavaScriptBridge.get_interface("document").fullscreenElement == null
	elif event.key == "Escape":
		var tag: Variant = event.target.tagName
		if event.type == "keydown":
			_web_escape_down = true
			leave = not event.repeat and tag in ["BODY", "HTML"]
		else:
			leave = not _web_escape_down and tag in ["CANVAS", "BODY", "HTML"]
			_web_escape_down = false
	if leave and not fight.is_empty() and not finished and not hud.is_blocking():
		leave_fight()


func playtest_actions() -> Array:
	var entries := []
	for e in ENCOUNTERS:
		if e.kind != "note":
			entries.append(["Complete %s %s" % [e.id, e.get("tag", "breath sign")], debug_complete.bind(e)])
	entries.append(["Complete all", debug_complete_all])
	return entries


func playtest_is_finishing() -> bool:
	return finished


## Temporary copies spawned during fights; permanent actors live in the scene.
func _make_actor(tex: Texture2D, r: Rect2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.position = Vector2(r.get_center().x, r.end.y)
	sprite.set_meta("home", sprite.position)
	sprite.set_meta("size", r.size)
	sprite.texture = tex
	sprite.centered = false
	sprite.offset = Vector2(-r.size.x / 2.0, -r.size.y)
	$Pieces.add_child(sprite)
	return sprite


## Multipart creatures keep a separate drawing so heads can move or hide independently.
func _picture(actor: Node2D) -> Sprite2D:
	return actor as Sprite2D if actor is Sprite2D else actor.get_node("Sprite") as Sprite2D


func reset() -> void:
	_hints.reset()
	_kill_fight_tweens()
	_session += 1
	if not fight.is_empty() and fight.kind in ARENA_FIGHTS:
		_crocs_cleanup()
	heka_known = false
	solved.clear()
	_object_press = null
	_object_dragging = false
	for item in objects.values():
		item.reset()
	items.clear()
	journal.clear()
	_life_scores.clear()
	_life_times.clear()
	_life_total = 0.0
	_breath_times.clear()
	_breath_total = 0.0
	_breath_clue_given = false
	_stats.clear()
	_journal_due.clear()
	_life_clue_given = false
	_life_clue_hold = 0.0
	_life_clue_wait = 0.0
	bites = 0
	finished = false
	fight = {}
	rng.seed = 30
	for n in actors:
		_restore(n)
		if n in _item_poses:
			actors[n].z_index = 0
		actors[n].visible = not n.begins_with("spear") and not n.begins_with("sheaf41_")   # the sheaf's pieces show only in its fight
	avatar.visible = true
	avatar.set_process(true)
	avatar.stop()
	avatar.position = Vector2(rects.avatar.get_center().x, ground)
	avatar.facing = -1
	hud.reset_view()
	hud.say_instructions("Scribe", _hints.message("view.start" if Scroll.viewing else "dangers.start"))
	if Scroll.viewing:      # every danger overcome and both signs in the giver's hand, as drawn
		for e in ENCOUNTERS:
			solved[e.id] = true
	_refresh()
	_update_camera(1.0)


# ---------------------------------------------------------------- saving (the menu button)

## What the menu button keeps: the dangers overcome, the sign in hand, the Journal and where he stands (a fight under way is
## not kept: he stands at its spear, as when Esc leaves it). Empty when nothing is overcome or read.
func save_state() -> Dictionary:
	if finished or (solved.is_empty() and journal.is_empty()):
		return {}
	_flush_journal()
	var x := avatar.position.x
	if not fight.is_empty():
		x = rects[fight.e.spear].get_center().x
	return {"solved": solved.keys(), "items": items, "x": x, "heka_known": heka_known, "journal": journal,
		"hud_journal": hud.journal_snapshot(), "stats": _stats, "life_scores": _life_scores, "life_times": _life_times,
		"life_total": _life_total}


## Puts a saved run back on a freshly reset level, with no fight, message or sound.
func load_state(state: Dictionary) -> void:
	for id in state.solved:
		solved[id] = true
		for e in ENCOUNTERS:
			if e.id == id and e.kind in FIGHTS:
				_picture(actors[e.spear + "_pole"]).visible = false      # as when its fight is won: the bearer stays
				actors[e.spear].visible = true
	for item in state.items:
		items.append(item)
		objects[item].wear(avatar, _item_poses[item].transform)
	_follow_items()
	heka_known = state.heka_known
	_stats = state.stats
	for id in _stats:
		_stats[id].attempts = int(_stats[id].attempts)
	_life_scores = state.life_scores
	_life_times = state.life_times
	_life_total = state.life_total
	journal.assign(state.journal)
	hud.journal_restore(state.hud_journal)
	_refresh()
	avatar.position.x = clampf(state.x, avatar.min_x, avatar.max_x)


# ---------------------------------------------------------------- walking and gates

func _refresh() -> void:
	current = {}
	for e in ENCOUNTERS:
		if e.kind in ["take", "note"]:
			continue
		if not solved.has(e.id):
			current = e
			break
	# he walks through every vignette (a fight starts only on clicking its spear), but not into a
	# gate vignette while one before it is still undone: its man blocks the way. The barrier is not drawn.
	gate = {}
	var args := OS.get_cmdline_user_args()
	var open_road := OS.is_debug_build() and (DEBUG_OPEN_ROAD or "--open-road" in args) and not "--autotest" in args   # the tests check the real road; a release build never opens it
	for e in ENCOUNTERS:
		if e.get("gate", false) and not open_road and not current.is_empty() and ENCOUNTERS.find(current) <= ENCOUNTERS.find(e):
			gate = e
			break
	avatar.min_x = gate_x() + 20.0 * unit if not gate.is_empty() else 40.0 * unit
	avatar.max_x = level.width - 40.0 * unit


func span(e: Dictionary) -> Vector2:
	var a := INF
	var b := -INF
	for id in e.boxes:
		a = minf(a, boxes[id].x)
		b = maxf(b, boxes[id].y)
	return Vector2(a, b)


## The unsolved encounter of `kinds` whose vignette he stands in, or {}.
func here(kinds: Array = FIGHTS) -> Dictionary:
	var x := avatar.position.x
	for e in ENCOUNTERS:
		if e.kind in kinds and not solved.has(e.id):
			var s := span(e)
			if x > s.x and x < s.y:
				return e
	return {}


## The uncarried item at `p` that can be taken (the nearest, where two are close together), or "".
func _item_at(p: Vector2) -> String:
	var best := ""
	if Scroll.viewing:
		return best
	for e in ENCOUNTERS:
		if e.kind == "take":
			for it in e.items:
				if it in items:
					continue
				var r := actor_rect(it)
				if r.grow(12 * unit).has_point(p) and (best == "" or r.get_center().distance_to(p) < actor_rect(best).get_center().distance_to(p)):
					best = it
	return best


## The "take" encounter an item belongs to.
func _taking(item: String) -> Dictionary:
	for e in ENCOUNTERS:
		if e.kind == "take" and item in e.items:
			return e
	return {}


## The near (right-hand) edge of the gate vignette, which he cannot pass yet (0 when open).
func gate_x() -> float:
	return span(gate).y if not gate.is_empty() else 0.0


func walk_then(x: float, then := Callable()) -> void:
	var tx := clampf(x, avatar.min_x, avatar.max_x)
	avatar.walk_to(tx, func():
		if tx - x > 120.0 * unit:
			_blocked()
		elif then.is_valid():
			then.call(), x)


func _on_bumped() -> void:
	_blocked()


func _blocked() -> void:
	if gate.is_empty() or _time - _bump_time < 2.5:
		return
	_bump_time = _time
	say("Scribe", _hints.message("dangers.blocked"))


func _describe_item(object_id: String, description_key: String, item: MoveableObject) -> void:
	if _descriptions.entries.has(description_key):
		_descriptions.show(description_key, hud, "default", false, item)
	else:
		# Individual item descriptions are not currently in the registry.
		var label: String = {"ankh38": "Ankh", "sail38": "Breath"}[object_id]
		say(label, label, item)


func _carried_item_input(event: InputEvent) -> bool:
	if _object_press != null:
		if event.is_action_pressed("ui_cancel"):
			TRACE.drag_finish(_object_press.id, get_global_mouse_position(), "avatar", "restored", true)
			_object_press.cancel_hold()
			_object_press = null
			_object_dragging = false
			return true
		if event is InputEventMouseMotion:
			if not _object_dragging and event.position.distance_to(_object_press_screen) > 8.0:
				_object_press.hold()
				TRACE.drag_start(_object_press.id, get_global_mouse_position())
				TRACE.action(_object_press.id, "pick_up")
				_object_dragging = true
				_object_press.request_description()
			if _object_dragging:
				_object_press.move_held(get_global_mouse_position())
			return true
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if not event.pressed:
				TRACE.drag_finish(_object_press.id, get_global_mouse_position(), "avatar", "restored")
				_object_press.cancel_hold()
				_object_press = null
				_object_dragging = false
			return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for id in items:
			if objects[id].contains_point(get_global_mouse_position()):
				TRACE.click(id, "piece")
				_object_press = objects[id]
				_object_press_screen = event.position
				_object_dragging = false
				_object_press.request_description()
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if hud.is_blocking() or finished:
		return
	if fight.get("waiting", false):
		TRACE.waiting_input(event)
	else:
		_trace_held_control(event)
	if event.is_action_pressed("ui_cancel") and not fight.is_empty():   # Esc always steps out of a fight
		leave_fight()
		get_viewport().set_input_as_handled()
		return
	if fight.get("waiting", false) and (event is InputEventKey or event is InputEventMouseButton):   # [enter] begins; nothing else does
		if MINIGAME_VIEW.is_begin(event):
			begin_fight()
		get_viewport().set_input_as_handled()
		return
	if fight.is_empty() and _carried_item_input(event):
		return
	# Space thrusts in the fights that open out (holding Shift lends the thrust heka)
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if not fight.is_empty() and fight.kind == "sheaf":
			sheaf._sheaf_act()                # strikes at the band he leans to
		elif not fight.is_empty() and fight.kind in ARENA_FIGHTS:
			_croc_thrust(true)
		elif not fight.is_empty() and fight.kind == "donkey":
			donkey._donkey_click(get_global_mouse_position())
		get_viewport().set_input_as_handled()
		return
	# [↑] [↓] lean spell 41's bearer to the band above or below
	if not fight.is_empty() and fight.kind == "sheaf" and (event.is_action_pressed("game_up") or event.is_action_pressed("game_down")):
		sheaf._sheaf_aim(-1 if event.is_action_pressed("game_up") else 1)
		get_viewport().set_input_as_handled()
		return
	# [→] hops spell 39's bearer back from a large wave, [←] forward to the fold again
	if not fight.is_empty() and fight.kind == "apep" and (event.is_action_pressed("game_left") or event.is_action_pressed("game_right")):
		apep._apep_step(1 if event.is_action_pressed("game_right") else -1)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion:
		var at := get_global_mouse_position()
		_set_hover(_hover_at(at))
		_set_caption_hover(_caption_at(at) if fight.is_empty() and _hover.is_empty() else {})
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if not (_hover.is_empty() and _caption.is_empty()) else Input.CURSOR_ARROW)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_click_world(get_global_mouse_position())


## The held controls a fight reads each frame (moving, turning, stepping, Shift's heka) are recorded as a
## puzzle action when their key goes down in a running fight, as Survival records its held controls. Apep's
## hops and the sheaf's lean are recorded where they act.
const HELD_CONTROLS := {"crocs": ["move", "turn"], "creep": ["move", "turn"], "roach": ["turn"], "twin": ["turn"],
	"donkey": ["step"]}


func _trace_held_control(event: InputEvent) -> void:
	if fight.is_empty() or fight.open < 1.0 or fight.get("lost", false) or fight.get("closing", false):
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var held: Array = HELD_CONTROLS.get(fight.kind, [])
	var control := ""
	if event.keycode == KEY_SHIFT:
		control = "heka"
	elif event.is_action_pressed("game_up") or event.is_action_pressed("game_down"):
		control = "move" if "move" in held else ""
	elif event.is_action_pressed("game_left") or event.is_action_pressed("game_right"):
		if "step" in held:
			control = "step"
		elif "turn" in held and (fight.kind not in ["crocs", "creep"] or fight.get("both", false)):    # ← → turn only with foes on both sides
			control = "turn"
	if control != "":
		TRACE.action(fight.e.id, control)


func _click_world(p: Vector2) -> void:
	var heka := _heka_at(p)
	if heka != "":
		TRACE.click(heka, "puzzle_affordance")
		heka_known = true
		say("Scribe", _hints.message("dangers.heka_controls"))
		return
	var clue := _clue_sign_at(p) if fight.is_empty() else ""
	if clue != "":
		TRACE.click(clue, "puzzle_affordance")
		say("Scribe", _hints.message("dangers.clue_signs"))
		return
	if not fight.is_empty():
		fight_click(p)
		return
	var f := _fight_at(p)
	if not f.is_empty():
		TRACE.click(f.id, "puzzle_affordance", true)
		walk_then(avatar.reach(actor_rect(f.spear)), func():
			if fight.is_empty():
				_set_hover([])
				start_fight(f, true))
		return
	var it := _item_at(p)
	if it != "":
		TRACE.click(it, "piece", true)
		walk_then(actor_rect(it).end.x + BESIDE * unit, take.bind(_taking(it), it))
		return
	var c := _caption_at(p)
	if not c.is_empty():
		TRACE.click("caption_" + c.id, "caption")
		_descriptions.show("caption_" + c.id, hud)
		return
	var subject := _inspection_at(p)
	if subject != "":
		var id: String = actors[subject].get_meta("registry_id")
		TRACE.click(id, _descriptions.target_class(id))
		var bounds := actor_rect(subject)
		var destination: float = avatar.reach(bounds)
		walk_then(destination, _record_actor.bind(subject))
		return
	walk_then(p.x)


func _inspection_at(point: Vector2) -> String:
	var names: Array = actors.keys()
	names.reverse()
	for name in names:
		var actor: Node2D = actors[name]
		if actor.has_meta("registry_id") and actor.is_visible_in_tree() and _descriptions.hit(_picture(actor), point):
			return name
	return ""


func _record_actor(name: String) -> void:
	var id: String = actors[name].get_meta("registry_id")
	var variant := "settled" if solved.has(id) else "default"
	if not Scroll.viewing and not solved.has(id) and ENCOUNTERS.any(func(e): return e.id == id and e.kind in FIGHTS and span(e).y > gate_x()):   # a fight past the gate can't be started, so it is not offered
		var content: Dictionary = _descriptions.line(id)
		if _life_clue_hold <= 0.0:
			TRACE.description(id)
		say(content.speaker, content.text + " " + _hints.message("dangers.click_to_fight"))
	else:
		_descriptions.show(id, hud, variant)
	if _stats.has(id):
		_journal_fight(id)
	else:
		_descriptions.remember(id, hud, journal, null, variant, false, NAN, [name])


func _hover_at(p: Vector2) -> Array:
	var h := _heka_at(p)              # part for whole: a heka word glows alone; the rest of its caption, the whole
	if h != "":
		return [h]
	if fight.is_empty() and _clue_sign_at(p) != "":
		return [_clue_sign_at(p)]
	if not fight.is_empty():
		for n in _targets():
			if actor_rect(n).grow(8 * unit).has_point(p):
				return [n]
		return []
	var it := _item_at(p)
	if it != "":
		return [it]
	var subject := _inspection_at(p)
	return _group(subject) if subject != "" else []


## The drawings the scene keeps together in a node of their own (a spell's crocodiles, the donkey and its snake,
## the sheaf and its snake): one thing, glowing together, with one registry entry. A node that is only a
## folder (`Pieces`, a spell's) does not group its actors.
func _group(name: String) -> Array:
	var parent: Node = actors[name].get_parent()
	if parent == $Pieces or parent.get_parent() == $Pieces:
		return [name]
	return actors.keys().filter(func(n): return actors[n].get_parent() == parent)


func _set_hover(names: Array) -> void:
	if names == _hover:
		return
	for n in _hover:
		_glow(n, false)
	_hover = names
	for n in _hover:
		_glow(n, true)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if not names.is_empty() else Input.CURSOR_ARROW)


## The spell whose caption, in the top register, is under the pointer (its heka and clue signs are their own).
func _caption_at(p: Vector2) -> Dictionary:
	if _heka_at(p) != "" or _clue_sign_at(p) != "":
		return {}
	for e in ENCOUNTERS:
		if e.has("caption") and _caption_rect(e).has_point(p):
			return e
	return {}


func _caption_rect(e: Dictionary) -> Rect2:
	return _descriptions.box("caption_" + e.id)


## A caption glows like the creatures: the strip's drawing in its frame, and those of its signs
## that are sprites of their own (the heka words and snake signs).
func _set_caption_hover(e: Dictionary) -> void:
	if e == _caption:
		return
	if not _caption.is_empty():
		if is_instance_valid(_caption_glow):
			var g := _caption_glow
			var t := create_tween()
			UI.glow_step(t, g, 1.0, 0.0, UI.HOVER_FADE)
			t.tween_callback(g.queue_free)
		for n in _caption_glow_signs(_caption):
			_glow(n, false)
	_caption = e
	_caption_glow = null
	if not e.is_empty():
		var ink := _caption_ink_rect(e)
		if ink.size != Vector2.ZERO:      # a caption with no ink (spell 38's empty cell) has nothing to glow
			_caption_glow = UI.part_glow($Strip, ink, GLOW)
			UI.glow_step(create_tween(), _caption_glow, 0.0, 1.0, UI.HOVER_FADE)
		for n in _caption_glow_signs(e):
			_glow(n, true)


## The caption's signs that glow on their own. Apep's wave signs are overlays on ink the strip already shows
## (the glow of the strip covers them): a second glow would stack and burn brighter.
func _caption_glow_signs(e: Dictionary) -> Array:
	var overlays: Array = e.get("wave_signs", {}).values()
	return _caption_signs(e).filter(func(n): return n not in overlays)


## The strip's ink inside a caption's cell, in strip px: what its hover glow covers (empty when it has no ink).
func _caption_ink_rect(e: Dictionary) -> Rect2:
	if not _caption_inks.has(e.id):
		var cell := _caption_rect(e)
		if _strip_img == null:
			_strip_img = $Strip.texture.get_image()
			if _strip_img.is_compressed():
				_strip_img.decompress()
		var used := _strip_img.get_region(Rect2i(Vector2i(cell.position), Vector2i(cell.size))).get_used_rect()
		_caption_inks[e.id] = Rect2(cell.position + Vector2(used.position), Vector2(used.size)) if used.size != Vector2i.ZERO else Rect2()
	return _caption_inks[e.id]


func _caption_signs(e: Dictionary) -> Array:
	return _caption_signs_in(_caption_rect(e))


func _caption_signs_in(cell: Rect2) -> Array:
	var r := cell.grow(4.0)
	return actors.keys().filter(func(n): return r.encloses(actor_rect(n)))


## A soft glow behind actor `n`'s drawing (made the first time it is wanted).
func _glow(n: String, on: bool) -> void:
	var sp := _picture(actors[n])
	var g := sp.get_node_or_null("Glow") as Sprite2D
	if g == null:
		if not on:
			return
		g = Sprite2D.new()
		g.name = "Glow"
		g.texture = sp.texture
		g.centered = sp.centered
		g.offset = sp.offset
		g.flip_h = sp.flip_h
		g.show_behind_parent = true
		var mat := UI.glow_material(sp.texture, GLOW)
		g.material = mat
		g.visible = false
		sp.add_child(g)
	# Re-entering during a fade replaces the previous tween instead of racing it.
	var previous: Tween = g.get_meta("fade") if g.has_meta("fade") else null
	if previous and previous.is_valid():
		previous.kill()
	if on:
		g.visible = true
	var t := create_tween()
	g.set_meta("fade", t)
	UI.glow_step(t, g, (g.material as ShaderMaterial).get_shader_parameter("strength"), 1.0 if on else 0.0, UI.HOVER_FADE)
	if not on:
		t.tween_callback(g.hide)


func _creatures(e: Dictionary) -> Array:
	var out: Array = e.foes if e.has("foes") else [e.foe]
	for k in ["donkey", "tail", "bundle"]:
		if e.get(k) is String and actors.has(e[k]):   # (spell 33's `tail` is a timing)
			out.append(e[k])
	return out


## The unsolved fight (on this side of the gate) whose creature, or the group it is drawn in, is at `p`, or {}.
## Not when viewing.
func _fight_at(p: Vector2) -> Dictionary:
	if Scroll.viewing:
		return {}
	var subject := _inspection_at(p)
	if subject == "":
		return {}
	var group := _group(subject)
	for e in ENCOUNTERS:
		if not e.kind in FIGHTS or solved.has(e.id) or span(e).y <= gate_x():
			continue
		if _creatures(e).any(func(n): return n in group):
			return e
	return {}


func _targets() -> Array:
	match fight.kind:
		"crocs", "roach", "lunge", "creep", "twin", "apep", "sheaf": return []
		"donkey": return [fight.e.foe]
	return []


func _process(delta: float) -> void:
	MINIGAME_VIEW.track(self, not fight.is_empty())
	_time += delta
	if not finished and fight.is_empty():
		_check_position()
	if not fight.is_empty():
		_update_fight(delta)
	else:
		_flush_journal()
	_follow_items()
	column.visible = fight.is_empty()
	_sync_hint_button()
	_update_camera(delta)
	TRACE.explore(delta, avatar.position, fight.is_empty() and not finished and _focused and not hud.is_blocking())
	overlay.queue_redraw()
	var pulse := 0.5 + 0.5 * sin(_time * 5.0)
	if fight.is_empty():
		# on the scroll the heka signs flash red until their spell is overcome; clicking one tells what they are for
		for id in _heka_by_spell():
			for nm in _heka_by_spell()[id]:
				actors[nm].modulate = Color(Color.WHITE.lerp(RED_CROC, 0.0 if solved.has(id) else pulse), actors[nm].modulate.a)
		# and spell 38's breath sign, all the while: taking a sign does not stop it
		actors.glyph38_breath.modulate = Color.WHITE.lerp(RED_CROC, pulse)
		# and spell 37's snake signs, until its snakes are struck; clicking one hints they matter
		for e in ENCOUNTERS:
			for nm in e.get("signs", []):
				actors[nm].modulate = Color.WHITE.lerp(RED_CROC, 0.0 if solved.has(e.id) else pulse)
		# and Apep's wave signs (his body cut in three), all at once, until he is overcome
		for e in ENCOUNTERS:
			for nm in e.get("wave_signs", {}).values():
				actors[nm].self_modulate = Color(1, 1, 1, 0.0 if solved.has(e.id) else 1.0)
				actors[nm].modulate = Color.WHITE.lerp(RED_CROC, 0.0 if solved.has(e.id) else pulse)
	elif fight.kind == "crocs":
		if not fight.lost:
			for nm in _heka_words(fight.e.id):
				actors[nm].modulate = Color.WHITE.lerp(RED_CROC, pulse * fight.open) if fight.get("heka_on", false) else Color.WHITE
	if not fight.is_empty() and fight.kind in ARENA_FIGHTS:
		_place_frame()


func _check_position() -> void:
	if avatar.position.x < END_X and current.is_empty():
		finish()


## Take `item` from encounter `e`, returning the previous sign to the giver's hand.
func take(e: Dictionary, item := "") -> void:
	if item == "":
		item = e.items[0]
	if item in items:
		return
	for previous in items:
		objects[previous].reset()
	items.clear()
	items.append(item)
	objects[item].wear(avatar, _item_poses[item].transform)
	_follow_items()
	_solve(e, item)


## Signs sit on the walking figure at their authored poses, mirrored and bobbing with him.
func _follow_items() -> void:
	for item in items:
		var object: MoveableObject = objects[item]
		if object.state == MoveableObject.State.WORLD:
			object.wear(avatar, _item_poses[item].transform)
		object.follow()
		if object.state == MoveableObject.State.HELD:
			object.move_held(get_global_mouse_position())
		object.sprite.visible = avatar.visible


## `item`: what was taken (its picture goes in the Journal, and `won` may say per item).
func _solve(e: Dictionary, item := "") -> void:
	var was_gated := not gate.is_empty()
	solved[e.id] = true
	if item != "":      # taking a sign is not a success: no green flash, no bell
		var item_name: String = {"ankh38": "the ankh", "sail38": "the breath sign"}[item]
		say("Scribe", _hints.message("interaction.pick_up") % item_name)
	else:
		say("Scribe", _hints.text("dangers." + e.id, "success"))
		hud.flash_success()
	if _stats.has(e.id):
		_journal_fight(e.id)
	else:
		_descriptions.remember(e.id, hud, journal, null, "settled", false, NAN, [] if item.is_empty() else [item])
	_refresh()
	if was_gated and gate.is_empty() and item == "":      # the dangers that blocked the way are overcome: the man lets him through
		var opened: int = _session
		get_tree().create_timer(GATE_OPEN_DELAY, false).timeout.connect(func():
			if opened == _session and fight.is_empty() and not finished:
				say("Scribe", _hints.message("dangers.gate_open")))
	if current.is_empty() and not finished:   # the last danger overcome: the level ends where you are
		var revision: int = _session
		get_tree().create_timer(END_DELAY, false).timeout.connect(func():
			if revision == _session:
				finish())


func finish() -> void:
	if finished or Scroll.viewing or "ankh38" in items:
		return
	finished = true
	_refresh()
	say("Scribe", _hints.message("dangers.finished"))
	var revision: int = _session
	get_tree().create_timer(1.2, false).timeout.connect(func():
		if revision == _session and finished:
			_breath_wipe())


const GATE_OPEN_DELAY := 2.0    ## after the dangers before spell 38 are overcome, before the man says he grants entry
const END_DELAY := 1.8          ## after the last danger, before the ending (with finish's 1.2 s, about 3 s to the wipe)
const WIPE_SAILS := 7           ## breath signs in the column that sweeps the level away
const WIPE_GROW := 0.7          ## the first one grows to the middle of the screen (s)
const WIPE_GATHER := 0.5        ## then it shrinks off to the right, and the others join it (s)
const WIPE_SWEEP := 0.9         ## the column sweeps across, papyrus behind it; once more over the next level (s)


## The end of the level (in place of an outro): the breath sign grows out of his hands (or comes in
## from the right if he carries none), shrinks off to the right where six more join it, and the
## column sweeps right to left, covering the scene with papyrus. The next level opens under it, and
## the column sweeps across once more, taking the papyrus with it. The layer sits on the root, so it
## outlives this scene.
func _breath_wipe() -> void:
	var vs := get_viewport().get_visible_rect().size
	var tex: Texture2D = _picture(actors.sail38).texture
	var start := Rect2(Vector2(vs.x + vs.y * 0.1, vs.y * 0.5), Vector2(0.0, vs.y * 0.08))   # centre, and height
	if "sail38" in items:
		var held: Sprite2D = objects.sail38.sprite
		var xf := held.get_global_transform_with_canvas()
		var r := held.get_rect()
		start = Rect2(xf * r.get_center(), Vector2(0.0, xf.basis_xform(Vector2(0.0, r.size.y)).length()))
		held.modulate.a = 0.0
	_wipe = _sweep(get_tree(), tex, start, vs, weakref(self), _session)


## The wipe itself (static: it runs on after this scene is gone). `me`/`revision`: the level that
## began it, which must still be finished, and not reset, when the papyrus covers the screen.
static func _sweep(tree: SceneTree, tex: Texture2D, start: Rect2, vs: Vector2, me: WeakRef, revision: int) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 128
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(layer)
	var paper := ColorRect.new()
	paper.color = UI.PAPYRUS
	paper.size = Vector2.ZERO
	layer.add_child(paper)
	var aspect := tex.get_size().x / tex.get_size().y
	var row_h := vs.y / WIPE_SAILS * 1.15
	var edge := row_h * aspect * 0.5
	var col_x := vs.x - edge * 1.2                   # where the column gathers, at the right
	var sails: Array[Sprite2D] = []
	for i in WIPE_SAILS:
		var s := Sprite2D.new()
		s.texture = tex
		layer.add_child(s)
		sails.append(s)
	var lead := sails[WIPE_SAILS / 2]
	var height := func(s: Sprite2D, h: float): s.scale = Vector2.ONE * h / tex.get_size().y
	var slot := func(i: int) -> float: return (i + 0.5) * vs.y / WIPE_SAILS
	var waiting := func(i: int) -> float: return vs.x + edge * (3.0 + 2.0 * (i % 2))   # the six off to the right
	for i in WIPE_SAILS:
		sails[i].position = start.position if sails[i] == lead else Vector2(waiting.call(i), slot.call(i))
		height.call(sails[i], start.size.y if sails[i] == lead else row_h)
	var t := layer.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_method(func(k: float):
		lead.position = start.position.lerp(vs * 0.5, k)
		height.call(lead, lerpf(start.size.y, vs.y * 0.7, k)), 0.0, 1.0, WIPE_GROW).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_method(func(k: float):
		for i in WIPE_SAILS:
			if sails[i] == lead:
				lead.position = (vs * 0.5).lerp(Vector2(col_x, slot.call(i)), k)
				height.call(lead, lerpf(vs.y * 0.7, row_h, k))
			else:
				sails[i].position.x = lerpf(waiting.call(i), col_x, k), 0.0, 1.0, WIPE_GATHER).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# right to left: first the papyrus trails the column, covering what it has passed; then, over the
	# next level, the column comes again and takes the papyrus ahead of it away
	var sweep := func(k: float, covering: bool):
		var x := lerpf(col_x if covering else vs.x + edge, -edge * 1.5, k)
		for i in WIPE_SAILS:
			sails[i].position = Vector2(x + (i % 2) * edge * 0.3, slot.call(i))
		paper.position = Vector2(maxf(x, 0.0), 0.0) if covering else Vector2.ZERO
		paper.size = Vector2(vs.x - maxf(x, 0.0), vs.y) if covering else Vector2(clampf(x, 0.0, vs.x), vs.y)
	t.tween_method(sweep.bind(true), 0.0, 1.0, WIPE_SWEEP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(func():
		var level = me.get_ref()
		if level == null or level._session != revision or not level.finished:
			t.kill()                    # the level was left or reset under it
			layer.queue_free()
			return
		tree.root.get_node("Scroll").finish(level.scene_file_path.get_file().get_basename()))
	t.tween_method(sweep.bind(false), 0.0, 1.0, WIPE_SWEEP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_callback(layer.queue_free)
	return layer


func hint() -> void:
	if Scroll.viewing:
		say("Hint", _hints.hint_message("view.hint"))
		return
	if finished:
		return
	if not fight.is_empty() and not solved.has(fight.e.id):
		_say_hint(_hints.advance("dangers." + fight.e.id, _fight_hint_phase()))
		return
	var nearby := here(FIGHTS + ["take"])
	if not nearby.is_empty():
		_say_hint(_hints.advance("dangers." + nearby.id, "choose") if nearby.kind == "take" else _hints.find("dangers." + nearby.id, "nearby"))
		return
	# Resolve unfinished work from current state, including when a later vignette is solved first.
	for encounter in ENCOUNTERS:
		if encounter.kind in FIGHTS + ["take"] and not solved.has(encounter.id):
			_say_hint(_hints.find("dangers." + encounter.id))
			return


func _fight_hint_phase() -> String:
	if fight.e.id in AFTER_CHOICE and not "sail38" in items:     # without the breath sign, the hints point back to the choice
		return "breath"
	return "heka" if fight.kind == "crocs" and fight.get("heka_on", false) else "fight"


## In a fight whose phase has no hints, the Hint button is greyed out; it comes back on when the fight ends.
func _sync_hint_button() -> void:
	var off: bool = not fight.is_empty() and not solved.has(fight.e.id) \
		and not _hints.has_hints("dangers." + fight.e.id, _fight_hint_phase())
	if off or _hint_off:
		hud.set_hint_enabled(not off)
	_hint_off = off


## A fight or take with no hint says nothing.
func _say_hint(line: String) -> void:
	if line != "":
		say("Hint", line)


## In a fight, what the scribe would say is said under the danger's name (`tag`).
func say(who: String, text: String, item: MoveableObject = null, seconds := HUD.MESSAGE_SECONDS) -> void:
	if _life_clue_hold > 0.0 and who == "Scribe":
		return
	if who == "Scribe" and not fight.is_empty():
		who = fight.e.get("tag", who)
	hud.say(who, text, "minigame", seconds, item)


# ---------------------------------------------------------------- fights

func _fight_tween(node: Node = null) -> Tween:
	var tween := (node if node else self).create_tween()
	_fight_tweens = _fight_tweens.filter(func(t): return t.is_valid())
	_fight_tweens.append(tween)
	return tween


func _kill_fight_tweens() -> void:
	for tween in _fight_tweens:
		if tween.is_valid():
			tween.kill()
	_fight_tweens.clear()
	camera.offset = Vector2.ZERO


## Take up the spear against `e`. `wait`: the view opens and the fight holds still until [enter] (`begin_fight`),
## as when the player clicks the creature; the debug menu and the autotest start at once.
func start_fight(e: Dictionary, wait := false) -> void:
	TRACE.attempt_open(e.id)
	_kill_fight_tweens()
	_session += 1
	Sound.play("dangers.expand")
	avatar.stop()
	avatar.visible = false
	_follow_items()
	avatar.set_process(false)
	actors[e.spear].visible = true
	_picture(actors[e.spear + "_pole"]).visible = false
	_set_hover([])
	_set_caption_hover({})
	if not e.kind in ARENA_FIGHTS:
		_bearer_pose(e.spear, -CROC_PREP)      # in a fight the spear rests drawn back
	fight = {"kind": e.kind, "e": e, "t": 0.0, "hits": 0, "ankh_flash": 0.0, "waiting": wait}
	match e.kind:
		"crocs":
			crocodiles._crocs_start(e)
		"twin":
			two_snakes._twin_start(e)
		"roach":
			beetles._roach_start(e)
		"lunge":
			lunging_snake._lunge_start(e)
		"creep":
			creeping_snake._creep_start(e)
		"apep":
			apep._apep_start(e)
		"donkey":
			donkey._donkey_start(e)
		"sheaf":
			sheaf._sheaf_start(e)
	if endless():
		_life_scores.get_or_add(e.id, 0)
	_stats.get_or_add(e.id, {"attempts": 0, "time": 0.0}).attempts += 1     # each start is an attempt, Esc and back too
	fight.trace_time_start = _stats[e.id].time
	fight.trace_score_start = _life_scores.get(e.id, 0)
	_journal_fight(e.id)
	fight_instructions(_hints.text("dangers." + e.id, "instructions"))


## [enter]: the fight begins, once the view has opened out.
func begin_fight() -> void:
	if not fight.get("waiting", false) or fight.open < 1.0:
		return
	fight.waiting = false
	fight.clock = 0.0
	Sound.play("minigame.begin")
	match fight.kind:
		"apep":
			apep._apep_idle_end()
		"donkey":
			donkey._donkey_idle_end()


func fight_instructions(text: String) -> void:
	if _life_clue_hold > 0.0:
		return
	hud.say_instructions(str(fight.e.get("tag", "Scribe")), text, "minigame", func():
		return not fight.is_empty() and not fight.get("closing", false) and not fight.get("lost", false))


func end_fight() -> void:
	if endless():
		return
	hud.end_instructions()
	if fight.kind in ARENA_FIGHTS:
		if not _instant and not fight.get("closing", false):
			_crocs_close()
			return
		_crocs_cleanup()
	_kill_fight_tweens()
	var e: Dictionary = fight.e
	_trace_fight_end("win")
	_picture(actors[e.spear + "_pole"]).visible = false
	var spear: Rect2 = rects[e.spear]
	fight = {}
	for n in _box_actors(e):
		_restore(n)
	for n in _success_glowers(e):
		UI.success_flash(_picture(actors[n]))
	avatar.position.x = spear.get_center().x
	avatar.visible = true
	avatar.set_process(true)
	_solve(e)


## Esc: step back out of the fight, not won. The vignette closes (as when a fight is lost), the
## creature and the spear stand as drawn, and clicking the spear takes it up again.
func leave_fight() -> void:
	if fight.is_empty() or fight.get("closing", false):
		return
	_trace_fight_end("failure" if fight.get("lost", false) else "quit")
	if fight.get("lost", false):
		Sound.play("fail")
	hud.end_instructions()
	_kill_fight_tweens()
	_life_clue_hold = 0.0
	var e: Dictionary = fight.e
	var nudge := endless() and _life_clue_given      # leaving an endless fight once the clue is due, it is said again
	var out := func():
		if fight.kind in ARENA_FIGHTS:
			_crocs_cleanup()
		for n in _box_actors(e):
			_restore(n)
		_unarm(e)
		fight = {}
		_flush_journal()
		avatar.position.x = rects[e.spear].get_center().x
		avatar.visible = true
		avatar.set_process(true)
		if nudge:
			_say_life_clue()
		else:
			say("Scribe", _left_fight_line(e))
	if fight.kind in ARENA_FIGHTS and not _instant:
		_crocs_close(out)
	else:
		out.call()


# ---------------------------------------------------------------- debug (T menu)

## One danger overcome as in play, where you stand. Its own fight, if running, is won as it is;
## another one running is left at once. Spell 38 takes the breath sign. With the ankh taken,
## spells 39-41 cannot be won, so nothing happens, as in play.
func debug_complete(e: Dictionary) -> void:
	if e.kind == "take":
		take(e, "sail38")
		return
	if solved.has(e.id) or ("ankh38" in items and e.id in AFTER_CHOICE):
		return
	if fight.get("e") == e:
		end_fight()
		return
	var x := avatar.position.x
	var was := _instant
	_instant = true     # no opening and closing of the vignette
	if not fight.is_empty():
		leave_fight()
	start_fight(e)
	end_fight()
	_instant = was
	avatar.position.x = x


## Every danger overcome; the level's own ending follows (about 3 s later).
func debug_complete_all() -> void:
	if not fight.is_empty():
		var was := _instant
		_instant = true
		leave_fight()
		_instant = was
	for e in ENCOUNTERS:
		if e.kind == "take":    # the breath sign before the fights after it
			debug_complete(e)
	for e in ENCOUNTERS:
		if e.kind in FIGHTS:
			debug_complete(e)


func _box_actors(e: Dictionary) -> Array:
	var s := span(e)
	return actors.keys().filter(func(n): return actors[n].get_meta("home").x > s.x and actors[n].get_meta("home").x < s.y)


## What flashes pale green when `e` is won: its creatures and the spear-bearer, not the heka word or signs.
func _success_glowers(e: Dictionary) -> Array:
	return _creatures(e) + [e.spear]


func _restore(n: String) -> void:
	var a: Node2D = actors[n]
	for key in ["hurt_tween", "success_flash"]:
		if a.has_meta(key):
			var tween: Tween = a.get_meta(key)
			if tween and tween.is_valid():
				tween.kill()
			a.remove_meta(key)
	if a.has_meta("resting_color"):
		a.remove_meta("resting_color")
	a.position = a.get_meta("home")
	a.rotation = 0.0
	a.scale = Vector2.ONE
	a.modulate = Color.WHITE
	_picture(a).flip_h = false
	if sheet.bearers.has(n.trim_suffix("_pole")):
		_bearer_pose(n.trim_suffix("_pole"), 0.0)


## Out of a fight, not won: neither the bearer nor his spear is drawn, as before the fight (only a
## won fight leaves him standing).
func _unarm(e: Dictionary) -> void:
	actors[e.spear].visible = false
	actors[e.spear + "_pole"].visible = false


## Out of a fight, not won: the creature still awaits you.
func _left_fight_line(e: Dictionary) -> String:
	var entry: Dictionary = _descriptions.entries[e.id]
	var line: String = _hints.message("dangers.left_fight_plural" if entry.get("plural", false) else "dangers.left_fight") % entry.short_name
	if _breath_clue_given and e.id in AFTER_CHOICE and items.is_empty():      # once the breath clue is due, every exit repeats it until a sign is taken
		line += " " + _hints.message("dangers.breath_clue")
	return line


func _feedback_text(key: String) -> String:
	return _hints.text("dangers." + fight.e.id, "feedback", key)

func _feedback_once(key: String, text: String, instructions := false) -> void:
	var told: Dictionary = fight.get("feedback", {})
	if not told.has(key):
		told[key] = true
		fight.feedback = told
		if instructions:
			fight_instructions(text)
		else:
			say("Scribe", text)


func _update_fight(dt: float) -> void:
	if fight.get("waiting", false):    # the view is open, the fight holds still until [enter] (the creatures idle)
		match fight.kind:
			"lunge":
				lunging_snake._lunge_idle(dt)
			"twin":
				two_snakes._twin_idle(dt)
			"apep":
				apep._apep_idle(dt)
			"donkey":
				donkey._donkey_idle(dt)
			"sheaf":
				sheaf._sheaf_idle(dt)
		return
	if _fight_active():
		TRACE.attempt_live(fight.e.id)
	_life_clue_hold = maxf(0.0, _life_clue_hold - dt)
	fight.ankh_flash = maxf(0.0, float(fight.get("ankh_flash", 0.0)) - dt)
	fight.t += dt
	match fight.kind:
		"crocs": crocodiles._crocs(dt)
		"twin": two_snakes._twin(dt)
		"creep": creeping_snake._creep(dt)
		"roach": beetles._roach(dt)
		"lunge": lunging_snake._lunge(dt)
		"apep": apep._apep(dt)
		"donkey": donkey._donkey(dt)
		"sheaf": sheaf._sheaf(dt)
	_tick_stats(dt)
	_tick_life(dt)
	_tick_breath(dt)


func fight_click(p: Vector2) -> void:
	if not fight.kind in ARENA_FIGHTS or (fight.kind not in ["sheaf", "donkey"] and not fight.get("feedback", {}).has("controls")):
		TRACE.click(fight.e.id, "puzzle_affordance", not fight.kind in ARENA_FIGHTS)
	if not fight.kind in ARENA_FIGHTS:
		_thrust()
	match fight.kind:
		"crocs": crocodiles._crocs_click(p)
		"twin": two_snakes._twin_click(p)
		"creep": creeping_snake._creep_click(p)
		"roach": beetles._roach_click(p)
		"lunge": lunging_snake._lunge_click(p)
		"apep": apep._apep_click(p)
		"donkey": donkey._donkey_click(p)


## End the fight after a short beat, unless it already ended (the autotest ends it at once).
func _won_if(done: bool) -> void:
	if not done:
		return
	var id: String = fight.e.id
	var session := _session
	get_tree().create_timer(0.5, false).timeout.connect(func():
		if session == _session and not fight.is_empty() and fight.e.id == id:
			end_fight())


# Shared arena, spear, and damage settings.
const CROC_OPEN := 0.8          ## seconds for the vignette to open out / close again
const CROC_PREP := 14.0 / 1.5   ## in a fight the spear rests drawn back (up its line) this far (spearers.json back)
const CROC_THRUST := 10.0       ## and then runs it out this far past where it is drawn (spearers.json reach)
const CROC_HEALTH := 3           ## bites he can take; the last one and he crumbles (the fight starts over)
const THRUST_TIME := [0.07, 0.18]   ## from drawn back to the full strike, and back to drawn back
const THRUST_DOWN := 0.5        ## (Apep, the Merety snakes) the point strikes once this far into the full thrust
## Red is #B55B3C. The sprites are drawn in ink (46, 29, 16), so the modulate that turns ink into
## that red is the ratio of the two.
var RED_CROC := UI.inked(UI.RED)   ## red crocodiles, heka word and spear
var HURT := RED_CROC               ## the bearer's body when bitten
const DISSOLVE := preload("res://scripts/dangers/dissolve.gdshader")
const VIGNETTE_FRAME := preload("res://scripts/vignette_frame.gd")
const FRAME_GAP := VIGNETTE_FRAME.FRAME_GAP


func _sign_flash() -> Color:
	return Color.WHITE.lerp(RED_CROC, 0.5 + 0.5 * sin(_time * 10.0))


## The opened-out vignette every fight uses: its frame (the double lines round the picture and the
## caption band) moves out to the edges of the screen, the lines keeping the thickness they have
## while walking; the caption moves to the middle of the band, at the size it has while walking
## (the wide fights, crocodiles and beetles, zoom out and it shrinks with them).
## Everything else steps out of the way. The frame is worked out on the screen
## (`fight.frame0`, as drawn, to `fight.frame1`, opened out, by vignette_frame.gd) and drawn into
## the world each frame (_place_frame). `both`: he stands in the middle and can turn (else the double line behind him
## stays where it is drawn). `keep`: actors that stay. `view`: for a close fight, the lowest row
## to show (`y1`) and the x to centre on (`x`, or the right-hand edge, `right`), and at most `z`
## zoom; empty = a wide fight, the whole height of the scroll.
func _arena_setup(e: Dictionary, both: bool, keep: Array, view := {}) -> void:
	var s := span(e)
	var rules: Array = level.rules
	var band_top: float = rules[0][1]
	var vp := get_viewport_rect().size
	var top: float = hud.top_height()
	var bottom: float = hud.bottom_height()
	var cap: Array = level.get("caption", [50.0, 180.0])
	var lw: float = rules[0][1] - rules[0][0]
	# the frame on the screen: as drawn, under the camera you walk with ...
	var z0 := camera.zoom.x
	var c0 := camera.position
	fight.cam0 = {"z": z0, "x": c0.x, "y": c0.y}
	var cell := _caption_rect(e).grow_individual(-2.0, 0.0, -2.0, 0.0)   # (not the edge of the lines beside it)
	arena.as_drawn(fight, Vector2(s.x - 2.0 * lw - FRAME_GAP, s.y + 2.0 * lw + FRAME_GAP), cap, rules, cell)
	var top_y: float = fight.frame0.top                           # the band's top line stays put
	var bot_y: float = vp.y - bottom - hud.tag_reach() - 4.0      # clear of the speaker's tag
	var wide := view.is_empty()
	# ... and opened out, with the zoom that fits the picture between the band and the bottom
	var z: float
	var rule_y: float
	if wide:     # the whole height of the scroll (the caption shrinks with it)
		z = (vp.y - top - bottom - 10.0) / level.height
		rule_y = top_y + fight.line + (float(cap[1]) - float(cap[0])) * z
	else:        # close: the caption as while walking; the picture down to `y1`
		rule_y = fight.frame0.rule
		z = (bot_y - fight.line - fight.gap - rule_y - fight.line) / (float(view.y1) - band_top)
		if view.has("z"):        # no closer than this, so the fight keeps its width
			z = minf(z, view.z)
	var vis_w: float = vp.x / z
	var cx := (s.x + s.y) / 2.0
	arena.opened(fight, rule_y, bot_y, z if wide else z0, _caption_ink(cell))
	fight.signs = _caption_signs(e)
	fight.both = both
	if not wide:
		var vx: float = view.right - vis_w / 2.0 if view.has("right") else view.x
		fight.full = Rect2(vx - vis_w / 2.0, band_top, vis_w, level.height - 24.0 * unit - band_top)
	elif both:
		fight.full = Rect2(cx - vis_w / 2.0, band_top, vis_w, level.height - 24.0 * unit - band_top)
	else:   # the double line on the right stays as drawn (s.y is its inner edge); it opens to the left
		var right: float = s.y + 20.0
		fight.full = Rect2(right - vis_w, band_top, vis_w, level.height - 24.0 * unit - band_top)
	# the picture's top row (under the band's rule) sits just under the frame's rule
	fight.cam = {"z": z, "x": fight.full.get_center().x, "y": band_top - (rule_y + fight.line - vp.y / 2.0) / z}
	fight.open = 0.0
	fight.thrust = -1.0
	fight.struck = false
	fight.red = 0.0
	fight.lost = false
	fight.tut = ""
	fight.facing = -1               # -1 = left, as drawn; 1 = right
	# the bearer: where he stands once the vignette is open, and how far he may move
	var bearer: Node2D = actors[e.spear]
	var home: Vector2 = bearer.get_meta("home")
	var size: Vector2 = bearer.get_meta("size")
	var full: Rect2 = fight.full
	fight.barrier = full.end.x - 20.0                             # inner edge of the double line
	# he keeps his place across the vignette (in the middle when he can turn, where he is drawn
	# otherwise) and moves only up and down
	# one-sided: `stand_gap` (a fraction of the screen's width, from the back wall to his pivot) where
	# the encounter sets it (spell 31), else a little in front of where he is drawn
	var stand_x: float = fight.barrier - e.stand_gap * full.size.x if e.has("stand_gap") else home.x - CROCODILES.CROC_FORWARD * unit
	fight.stand = Vector2(full.get_center().x if both else stand_x, ground)
	fight.x_range = Vector2(fight.stand.x, fight.stand.x)
	fight.pos = fight.stand                                       # bearer pivot, open
	fight.y_range = Vector2(band_top + size.y + 4.0 * unit, full.end.y - 26.0 * unit)
	var sp: Dictionary = sheet.bearers[e.spear]
	fight.tip = Vector2(sp.tip[0], sp.tip[1]) - home              # tip from the bearer's pivot, as drawn
	fight.dir = Vector2(sp.dir[0], sp.dir[1])
	# everything else on screen steps out of the way
	fight.hidden = []
	for nm in actors:
		if actors[nm].visible and not nm in items and not nm in keep and nm != e.spear and nm != e.spear + "_pole" and not nm in _heka_words(e.id):
			fight.hidden.append(nm)
	arena.show(fight)
	actors[e.spear + "_pole"].visible = true


func _arena_open() -> void:
	if _instant:
		_croc_open(1.0)
	else:
		_fight_tween().tween_method(_croc_open, 0.0, 1.0, CROC_OPEN)


## The spear tip and direction for the way the bearer faces (drawn facing left).
func _tip_offset() -> Vector2:
	return Vector2(fight.tip.x * -fight.facing, fight.tip.y)


func _spear_dir() -> Vector2:
	return Vector2(fight.dir.x * -fight.facing, fight.dir.y)


func _croc_open(k: float) -> void:
	if fight.is_empty() or not fight.kind in ARENA_FIGHTS:
		return
	fight.open = k
	for c in fight.get("crocs", []):
		if c.s == "wait":
			c.node.position = c.home.lerp(c.start, k)
	if fight.kind == "roach":
		var r0: Dictionary = fight.roach      # the drawn one runs out from (and back to) where it is drawn
		if not r0.darting:
			beetles._roach_place(r0, r0.home_c.lerp(r0.c0, k))
		if fight.get("closing", false) and r0.gone:
			r0.node.modulate = Color(1, 1, 1, 1.0 - k)
		for a in fight.copies:                # the others (and a swarm) fade in and out
			if is_instance_valid(a):
				a.modulate.a = k * float(a.get_meta("alpha", 1.0))
	if fight.kind == "lunge":         # it draws back from where it is drawn to where it waits
		lunging_snake._lunge_place()
	if fight.kind == "twin":          # they turn to face him; the copy on his right fades in
		two_snakes._twin_place()
	if fight.kind == "apep":
		apep._apep_place()
	if fight.kind == "sheaf":
		sheaf._sheaf_place()
	if fight.kind == "donkey":
		donkey._donkey_place()
	for nm in fight.hidden:
		actors[nm].modulate.a = 1.0 - k
	_place_bearer()


func _place_bearer() -> void:
	var e: Dictionary = fight.e
	for nm in [e.spear, e.spear + "_pole"]:
		var a: Node2D = actors[nm]
		a.position = a.get_meta("home").lerp(fight.pos, fight.open)
		_picture(a).flip_h = fight.facing > 0
	# the spear rests drawn back; a thrust runs it out past where it is drawn and draws it back again
	if fight.kind == "sheaf":
		sheaf._sheaf_pose(_spear_out())     # he leans in to the band (spell 41's own sheets)
	else:
		_bearer_pose(e.spear, _spear_out())
	# bitten: the body flushes red; heka: the spear is red (each on its own)
	actors[e.spear].modulate = Color.WHITE.lerp(HURT, clampf(fight.red / 0.8, 0.0, 1.0))
	var heka: bool = Input.is_key_pressed(KEY_SHIFT) and fight.open >= 1.0 and not fight.get("waiting", false)
	actors[e.spear + "_pole"].modulate = RED_CROC if heka else Color.WHITE
	_picture(actors[e.spear + "_pole"]).visible = heka


## A picture as ink: its darkness becomes opacity (a white background drops away, a transparent
## one stays), so it can be shown in any colour.
static func _ink_from(tex: Texture2D) -> Texture2D:
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(1, 1, 1, (1.0 - c.get_luminance()) * c.a))
	return ImageTexture.create_from_image(img)


## `_ink_from`, with whatever the outline encloses filled in solid (the sign's hollow middle).
static func _solid_ink_from(tex: Texture2D) -> Texture2D:
	var img := _ink_from(tex).get_image()
	var w := img.get_width()
	var h := img.get_height()
	var open := func(i: int) -> bool: return img.get_pixel(i % w, i / w).a < 0.12
	var outside := PackedByteArray()
	outside.resize(w * h)
	var stack: Array[int] = []
	for x in w:
		stack.append(x)
		stack.append((h - 1) * w + x)
	for y in h:
		stack.append(y * w)
		stack.append(y * w + w - 1)
	while not stack.is_empty():
		var i: int = stack.pop_back()
		if outside[i] or not open.call(i):
			continue
		outside[i] = 1
		var x := i % w
		if x > 0:
			stack.append(i - 1)
		if x < w - 1:
			stack.append(i + 1)
		if i >= w:
			stack.append(i - w)
		if i < w * (h - 1):
			stack.append(i + w)
	var solid: Array[int] = []   # everything the outline holds, up to the soft outer edge
	for i in w * h:
		if outside[i]:
			continue
		var edge := false
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var x: int = i % w + dx
				var y: int = i / w + dy
				if x < 0 or x >= w or y < 0 or y >= h or outside[y * w + x]:
					edge = true
		if not edge:
			solid.append(i)
	for i in solid:
		img.set_pixel(i % w, i / w, Color.WHITE)
	return ImageTexture.create_from_image(img)


## Only post-choice encounters (AFTER_CHOICE) read these modes.
func hard() -> bool:
	return not fight.is_empty() and fight.e.id in AFTER_CHOICE and not "sail38" in items


## Tuning value `key` of this fight's encounter: in hard mode from its `hard` where it has one.
func tune(key: String):
	var e: Dictionary = fight.e
	return e.hard.get(key, e[key]) if hard() and e.has("hard") else e[key]


func endless() -> bool:
	return not fight.is_empty() and fight.e.id in AFTER_CHOICE and "ankh38" in items


## A damaging mistake flashes the ankh instead of consuming health or ending the fight.
func _life_mistake() -> bool:
	if not endless():
		return false
	fight.ankh_flash = LIFE_FLASH
	return true


## A fight that would have been won goes on (the ankh): it flashes red.
func _life_cycle() -> void:
	fight.ankh_flash = LIFE_FLASH


## Count successful actions, independently of each encounter's repeating progress cycle.
func _life_hit() -> void:
	if not endless():
		return
	var id: String = fight.e.id
	_life_scores[id] = int(_life_scores.get(id, 0)) + 1
	_journal_fight(id)


## Out of the fight: the entries that changed during it are written now, once each.
func _flush_journal() -> void:
	for id in _journal_due.keys():
		_journal_fight(id)


## The journal entry of creature `id` once it has been fought: its description, how often and how long
## it has been fought, and (the ankh) its score. Each change writes into the Journal like a new entry.
func _journal_fight(id: String) -> void:
	if not fight.is_empty():      # not while a fight is on: it records when the player has left it
		_journal_due[id] = true
		return
	_journal_due.erase(id)
	var card := _descriptions.card_of(id)
	if card == "":
		return
	var note := _descriptions.text(id, "settled" if solved.has(id) else "default")
	if _stats.has(id):
		note += "\n\n" + _stats_text(_stats[id])
	if _life_scores.has(id):
		note += "\n\n" + _hints.text("dangers." + id, "feedback", "life_score") % int(_life_scores[id])
	_descriptions.add_card(card, hud, journal, null, _descriptions.entries[id].name, note)


## "Fought 4 times, for 3 min 12s total."
func _stats_text(st: Dictionary) -> String:
	var t := int(st.time)
	var span := "%d min %ds" % [t / 60, t % 60] if t >= 60 else "%ds" % t
	return _hints.message("dangers.fought_once" if int(st.attempts) == 1 else "dangers.fought") % ([span] if int(st.attempts) == 1 else [int(st.attempts), span])


## The fight is under way and being played: the vignette open, not closing or lost, nothing over it,
## not paused, the window in focus.
func _fight_active() -> bool:
	return not fight.is_empty() and fight.open >= 1.0 and not fight.get("waiting", false) and not fight.get("closing", false) and not fight.get("lost", false) \
		and not hud.is_blocking() and not get_tree().paused and _focused


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_focused = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focused = true


## Time spent fighting this creature; its journal line follows the whole seconds.
func _trace_fight_end(outcome: String) -> void:
	var id: String = fight.e.id
	var fields := {"active_seconds": float(_stats.get(id, {}).get("time", 0.0)) - float(fight.get("trace_time_start", 0.0))}
	if endless():
		fields.endless = true
		fields.successful_actions = int(_life_scores.get(id, 0)) - int(fight.get("trace_score_start", 0))
	TRACE.attempt_end(outcome, fields, id)


func _tick_stats(dt: float) -> void:
	if not _fight_active():
		return
	var st: Dictionary = _stats[fight.e.id]
	var before := int(st.time)
	st.time += dt
	if int(st.time) != before:
		_journal_fight(fight.e.id)


func _tick_life(dt: float) -> void:
	if not endless() or not _fight_active():
		return
	var id: String = fight.e.id
	_life_times[id] = float(_life_times.get(id, 0.0)) + dt
	_life_total += dt
	if not _life_clue_given:
		if _life_times[id] >= LIFE_GAME_CLUE or _life_total >= LIFE_TOTAL_CLUE:
			_say_life_clue()
		return
	_life_clue_wait += dt
	if _life_clue_wait >= LIFE_CLUE_REPEAT:
		_say_life_clue()


## The life clue, said and held a while; then again every LIFE_CLUE_REPEAT s of endless fighting, and on leaving such a fight.
func _say_life_clue() -> void:
	_life_clue_given = true
	_life_clue_wait = 0.0
	TRACE.event("automatic_assist", {"message": "dangers.life_clue"})
	say("Scribe", _hints.message("dangers.life_clue"), null, LIFE_CLUE_READ_SECONDS)
	_life_clue_hold = LIFE_CLUE_READ_SECONDS


## Without either sign the later fights are at their hardest: after as long as the ankh's clue
## waits, the scribe suggests the breath.
func _tick_breath(dt: float) -> void:
	if not hard() or endless() or not _fight_active():
		return
	var id: String = fight.e.id
	_breath_times[id] = float(_breath_times.get(id, 0.0)) + dt
	_breath_total += dt
	if not _breath_clue_given and (_breath_times[id] >= LIFE_GAME_CLUE or _breath_total >= LIFE_TOTAL_CLUE):
		_breath_clue_given = true
		TRACE.event("automatic_assist", {"message": "dangers.breath_clue"})
		say("Scribe", _hints.message("dangers.breath_clue"), null, LIFE_CLUE_READ_SECONDS)
		_life_clue_hold = LIFE_CLUE_READ_SECONDS


## The heka signs in the caption of encounter `id` (cut by .claude/skills/build-levels/extract_dangers.py, one set per vignette).
func _heka_words(id: String) -> Array:
	var h = level.get("heka", {})
	return h.get(id, []) if h is Dictionary else h


## The heka sign showing at `p`, or "".
func _heka_at(p: Vector2) -> String:
	if Scroll.viewing:      # only inscriptions now
		return ""
	var by_spell := _heka_by_spell()
	for id in by_spell:
		if solved.has(id):
			continue
		for nm in by_spell[id]:
			if actors[nm].visible and actors[nm].modulate.a > 0.5 and actor_rect(nm).grow(6 * unit).has_point(p):
				return nm
	return ""


func _all_heka() -> Array:
	return _heka_signs


## The heka signs by the spell (encounter id) they belong to.
func _heka_by_spell() -> Dictionary:
	var heka = level.get("heka", {})
	return heka if heka is Dictionary else {}


## The sign (in the caption of a fight not yet won, as spell 37's snakes) showing at `p`, or "".
func _clue_sign_at(p: Vector2) -> String:
	for e in ENCOUNTERS:
		if solved.has(e.id):
			continue
		for nm in e.get("signs", []):
			if actors[nm].visible and actor_rect(nm).grow(6 * unit).has_point(p):
				return nm
	return ""


## The spear-bearer crumbles away (scripts/dangers/dissolve.gdshader).
func _disintegrate(e: Dictionary) -> void:
	_trace_fight_end("failure")
	lunging_snake.bearer_undress(e)          # he crumbles as plain ink, not as the papyrus-filled picture
	var mat := ShaderMaterial.new()
	mat.shader = DISSOLVE
	UI.dissolve(mat)
	mat.set_shader_parameter("grain", 3.0 * unit)
	for nm in [e.spear, e.spear + "_pole"]:
		_picture(actors[nm]).material = mat
	_fight_tween().tween_method(func(v: float): mat.set_shader_parameter("amount", v), 0.0, 1.05, 1.6)


## A lost arena fight: the vignette closes and he stands in it again on the scroll, the fight not
## won. Clicking the spear takes it up again, from the first wave.
func _arena_lost(e: Dictionary) -> void:
	_trace_fight_end("failure")
	_crocs_close(func():
		_crocs_cleanup()
		for n in _box_actors(e):
			_restore(n)
		_unarm(e)
		fight = {}
		_flush_journal()
		avatar.position.x = rects[e.spear].get_center().x
		avatar.visible = true
		avatar.set_process(true)
		say("Scribe", _left_fight_line(e)))


func _croc_thrust(player := false) -> void:
	if fight.thrust >= 0.0 or fight.open < 1.0 or fight.lost or fight.has("pin") or fight.get("waiting", false):
		return
	if player:
		TRACE.action(fight.e.id, "thrust")
	fight.thrust = 0.0
	Sound.play("dangers.thrust")
	fight.struck = false
	fight.last_thrust = fight.get("clock", 0.0)


## Close the vignette again, then finish the fight (or whatever `then` does).
func _crocs_close(then := Callable()) -> void:
	hud.end_instructions()
	fight.closing = true
	for c in fight.get("crocs", []):
		if c.s != "thief":
			c.s = "gone"
	if fight.kind == "roach":       # the drawn one runs back to where it is drawn as the vignette closes
		fight.roach.darting = false
		fight.roach.c0 = fight.roach.c
		for a in fight.copies:
			if is_instance_valid(a):
				a.set_meta("alpha", a.modulate.a)
	fight.pos = fight.stand
	fight.facing = -1
	var open: float = fight.open
	var t := _fight_tween()
	t.tween_method(_croc_open, open, 0.0, CROC_OPEN * open)
	t.tween_callback(func():
		if not fight.is_empty() and fight.kind in ARENA_FIGHTS:
			if then.is_valid():
				then.call()
			else:
				end_fight())


func _crocs_cleanup() -> void:
	_kill_fight_tweens()
	lunging_snake.bearer_undress(fight.e)
	if fight.kind == "crocs":
		crocodiles._crocs_undress()
	if fight.kind == "lunge":
		lunging_snake._lunge_undress()
	if fight.kind == "creep":
		creeping_snake._creep_undress()
	if fight.kind == "apep":
		apep._apep_undress()
	if fight.kind == "sheaf":
		sheaf._sheaf_undress()
	if fight.kind == "donkey":
		donkey._donkey_undress()
	for nm in _all_heka() + fight.get("signs", []):
		_restore(nm)
	for a in fight.get("copies", []):
		a.queue_free()
	for nm in fight.hidden:
		actors[nm].modulate.a = 1.0
	for nm in [fight.e.spear, fight.e.spear + "_pole"]:
		_picture(actors[nm]).flip_h = false
		_picture(actors[nm]).material = null
	arena.hide()


## Draw the fight's frame where it is now (vignette_frame.gd), with the caption's signs that are
## sprites of their own where the band shows the caption.
func _place_frame() -> void:
	var p: Dictionary = arena.place()
	if not (fight.kind == "crocs" and fight.lost):   # (a crocodile carries the heka word off)
		var cell: Rect2 = fight.cell
		for nm in fight.signs:
			var a: Node2D = actors[nm]
			a.position = p.at + (a.get_meta("home") - cell.position) * p.k
			a.scale = Vector2(p.k, p.k)


## Where a caption's ink lies across its cell (strip x, from, to), its signs that are sprites included.
func _caption_ink(cell: Rect2) -> Vector2:
	return arena.caption_ink(cell, _caption_signs_in(cell).map(func(nm): return actor_rect(nm)))


const ROACH_FREEZE := 0.5      ## the pause after a catch, to show it


## How far along its line the spear point is now (plate px; 0 as drawn): held out while pinned;
## at rest drawn back, drawn back as the vignette opens out (and put back as drawn as it closes).
func _spear_out() -> float:
	if fight.get("pinned", false):
		return CROC_THRUST
	var rest := _spear_rest()
	if fight.thrust < 0.0:
		return rest * float(fight.get("open", 1.0))
	return _spear_at(fight.thrust, rest)


## Where the spear point rests in a fight (plate px along its line): drawn back; against Apep, a step
## further in with every wave pressed down, as drawn once he lies still.
func _spear_rest() -> float:
	if fight.get("kind", "") == "apep":
		return -CROC_PREP * (1.0 - float(fight.hits) / float(fight.e.need))
	return -CROC_PREP


## The spear point `t` s into a thrust. In a fight it rests drawn back (up its line, or `rest`); a
## thrust only runs it out, to CROC_THRUST past where it is drawn at THRUST_TIME[0], then draws it
## back again.
static func _spear_at(t: float, rest := -CROC_PREP) -> float:
	if t < 0.0:
		return rest
	if t < THRUST_TIME[0]:
		return lerpf(rest, CROC_THRUST, t / THRUST_TIME[0])
	return lerpf(CROC_THRUST, rest, minf((t - THRUST_TIME[0]) / THRUST_TIME[1], 1.0))


## One cell of the sprite sheet: bearer `nm` in pose `i`, the figure or (`spear`) his spear alone.
func _sheet_frame(nm: String, i: int, spear: bool) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = _sheet_tex
	var cw: float = sheet.cell[0]
	var ch: float = sheet.cell[1]
	at.region = Rect2((i + (sheet.poses.size() if spear else 0)) * cw, float(sheet.bearers[nm].row) * ch, cw, ch)
	return at


## Show bearer `nm` with his spear point `o` plate px along its line from where it is drawn: the
## nearest pose in the sheet (drawn back is sheet.back, the full strike sheet.reach, in strip px).
func _bearer_pose(nm: String, o: float) -> void:
	var s := o * unit
	var p: float = s / float(sheet.back) if s < 0.0 else s / float(sheet.reach)
	var i := 0
	for k in sheet.poses.size():
		if absf(float(sheet.poses[k]) - p) < absf(float(sheet.poses[i]) - p):
			i = k
	var cw: float = sheet.cell[0]
	var ch: float = sheet.cell[1]
	var row: float = float(sheet.bearers[nm].row) * ch
	var bs: Sprite2D = _picture(actors[nm])
	if bs.has_meta("filled"):
		bs.texture = bs.get_meta("filled")[i]
	else:
		(bs.texture as AtlasTexture).region = Rect2(i * cw, row, cw, ch)
	var ps: Sprite2D = _picture(actors[nm + "_pole"])
	(ps.texture as AtlasTexture).region = Rect2((i + sheet.poses.size()) * cw, row, cw, ch)


## Dev: once per run, a picture of the screen to the path in environment variable `env`.
func _dev_shot(env: String) -> void:
	if OS.has_environment(env) and not has_meta(env):
		set_meta(env, true)
		get_tree().create_timer(0.1).timeout.connect(func():
			get_viewport().get_texture().get_image().save_png(OS.get_environment(env)))


## The time into a thrust (s) from which, and until which, its point presses a wave down.
func _thrust_down_span() -> Vector2:
	var rest := _spear_rest()
	var deep := CROC_THRUST * THRUST_DOWN
	return Vector2(THRUST_TIME[0] * (deep - rest) / (CROC_THRUST - rest),
		THRUST_TIME[0] + THRUST_TIME[1] * (CROC_THRUST - deep) / (CROC_THRUST - rest))


func _bite(key: String) -> void:
	bites += 1
	_feedback_once(key, _feedback_text(key))
	_damage_shake()


func _damage_shake() -> void:
	TRACE.result(fight.get("e", {}).get("id", ""), "hurt")
	Sound.play("dangers.bitten")
	var t := _fight_tween()
	for i in 6:
		t.tween_property(camera, "offset", Vector2(randf_range(-6, 6), randf_range(-4, 4)) * unit, 0.04)
	t.tween_property(camera, "offset", Vector2.ZERO, 0.05)


## A thrust where he stands as drawn (the fights where the creature is clicked): his spear only.
func _thrust() -> void:
	var nm: String = fight.e.spear
	var total: float = THRUST_TIME[0] + THRUST_TIME[1]
	_fight_tween().tween_method(func(t: float): _bearer_pose(nm, _spear_at(t)), 0.0, total, total)


# ---------------------------------------------------------------- helpers

func actor_rect(n: String) -> Rect2:
	var a: Node2D = actors[n]
	var size: Vector2 = a.get_meta("size") * a.scale.abs()
	return Rect2(a.position.x - size.x / 2.0, a.position.y - size.y, size.x, size.y)


## The spear lands on a creature: its own noise (snakes squeal, beetles crunch, crocodiles growl, Apep roars).
## The bearer's bite is `_damage_shake` (a digital blip).
func _creature_struck() -> void:
	TRACE.result(fight.get("e", {}).get("id", ""), "hit")
	match fight.get("kind", ""):
		"crocs":
			Sound.play("dangers.struck.croc")
		"roach":
			Sound.play("dangers.struck.beetle")
		"apep":
			Sound.play("dangers.struck.apep")
		"twin", "lunge", "creep", "donkey", "sheaf":
			Sound.play("dangers.struck.snake")


## Struck: it flushes red and fades back, as the bearer does when bitten.
func _hurt(n: CanvasItem) -> void:
	var previous: Tween = n.get_meta("hurt_tween") if n.has_meta("hurt_tween") else null
	if previous and previous.is_valid():
		previous.kill()
	var tween := n.create_tween()
	n.set_meta("hurt_tween", tween)
	tween.tween_method(func(v: float):
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			n.modulate = Color(Color.WHITE.lerp(HURT, v), n.modulate.a), 1.0, 0.0, 0.8)


func _flash(n: CanvasItem) -> void:
	UI.flash(n)


func _update_camera(delta: float) -> void:
	var vp := get_viewport_rect().size
	var top: float = hud.top_height()
	var bottom: float = hud.bottom_height()
	var z := SCROLL_CAMERA.fit_zoom(vp, top, bottom, SCROLL_CAMERA.view_height(level), unit, 0.4 / unit, 2.4 / unit, VIEW_TOP)
	camera.zoom = Vector2(z, z)
	var vis_w: float = vp.x / z
	var focus := avatar.position.x - vis_w * 0.05
	if not fight.is_empty():
		var s := span(fight.e)
		focus = (s.x + s.y) / 2.0
	if fight.is_empty():   # walking: between the outer lines of the double lines at the ends; a fight keeps its own framing
		focus = SCROLL_CAMERA.clamp_between(focus, vis_w, SCROLL_CAMERA.view_left(level), SCROLL_CAMERA.view_right(level))
	else:
		focus = SCROLL_CAMERA.clamp_horizontal(focus, vis_w, level.width)
	var k := SCROLL_CAMERA.smoothing(delta, 0.002)
	var y := SCROLL_CAMERA.vertical_center(SCROLL_CAMERA.view_height(level), top, bottom, z, VIEW_TOP)
	if not fight.is_empty() and fight.kind in ARENA_FIGHTS:
		# the opened-out vignette: from the camera you walked with to the fight's (easing in and out)
		var o: float = smoothstep(0.0, 1.0, fight.open)
		z = lerpf(fight.cam0.z, fight.cam.z, o)
		camera.zoom = Vector2(z, z)
		focus = lerpf(fight.cam0.x, fight.cam.x, o)
		y = lerpf(fight.cam0.y, fight.cam.y, o)
		k = 1.0
	camera.position.x = lerpf(camera.position.x, focus, k)
	camera.position.y = y


func _draw_overlay() -> void:
	if fight.is_empty():
		return
	if fight.kind in ["crocs", "lunge", "creep", "twin", "apep", "sheaf", "donkey"]:
		_draw_flesh_health()


# ---------------------------------------------------------------- command line

## `-- --autotest` plays every encounter through the same click handlers the player uses.
## `-- --skip=N --at=X --screenshot=path.png` marks the first N blocking encounters solved,
## puts the avatar at X, saves a frame after start-up and quits.
func _maybe_run_cli() -> void:
	var args := OS.get_cmdline_user_args()
	if "--autotest" in args:
		_autotest()
		return
	for a in args:
		if a.begins_with("--skip="):
			var n := a.trim_prefix("--skip=").to_int()
			for e in ENCOUNTERS:
				if n > 0 and not e.kind in ["note"]:
					solved[e.id] = true
					if e.kind == "take":
						items.append(e.items[0])
					else:
						actors[e.spear].visible = true
						_picture(actors[e.spear + "_pole"]).visible = false
					n -= 1
			_refresh()
		elif a.begins_with("--at="):
			avatar.position.x = a.trim_prefix("--at=").to_float()
			_update_camera(1.0)
	for a in args:   # dev: another random seed (the roach's and crocodiles' paths)
		if a.begins_with("--seed="):
			rng.seed = a.trim_prefix("--seed=").to_int()
	if OS.has_environment("ROACH_NEED"):   # dev: try the roach fight with another number of catches
		_roach_need = OS.get_environment("ROACH_NEED").to_int()
	if "--croc-bot" in args:   # dev: let the stand-in player fight the next crocodile vignette
		hud.dismiss_intro()
		Engine.time_scale = 2.0
		get_tree().create_timer(0.5).timeout.connect(func():   # take up the spear where he stands
			if not here().is_empty():
				start_fight(here()))
		var on_start := func():
			if not fight.is_empty() and fight.kind in ARENA_FIGHTS:
				fight.bot = true
				fight.tut = ""
		get_tree().create_timer(3.0).timeout.connect(on_start)
		var tries := [0, ""]       # attempts, the encounter being fought
		var watch := Timer.new()
		watch.wait_time = 0.5
		add_child(watch)
		watch.timeout.connect(func():
			if fight.is_empty() and tries[1] != "" and not solved.has(tries[1]) and not here().is_empty():
				start_fight(here())       # lost: click the creature again, as a player would
			if not fight.is_empty() and fight.kind in ARENA_FIGHTS and not fight.get("bot", false):
				fight.bot = true          # a (re)started fight: play it
				fight.tut = ""
				tries[0] += 1
				tries[1] = fight.e.id
			if (tries[1] != "" and solved.has(tries[1])) or _time > 400.0:
				print("BOT ", tries[1], " won" if solved.has(tries[1]) else " gave up", " after ", tries[0], " tries, bites ", bites, ", ", int(_time), " s")
				get_tree().quit())
		watch.start()
	if "--croc-eat" in args:   # dev: once the crocodile vignette is open, one slips past for the word
		get_tree().create_timer(1.2).timeout.connect(func():
			if not fight.is_empty() and fight.kind == "crocs":
				fight.heka_on = true
				fight.tut = ""
				var c: Dictionary = fight.crocs[0]
				c.s = "crawl"
				c.speed = 200.0
				c.node.position = Vector2(fight.barrier - 40.0 * unit - crocodiles._croc_head(c.node, 1).x, fight.y_range.y))
	for a in args:
		if a.begins_with("--screenshot="):
			hud.dismiss_intro()
			var wait := 90 if "--wait" in args else 30
			for b in args:
				if b.begins_with("--frames="):
					wait = b.trim_prefix("--frames=").to_int()
			for i in wait:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(a.trim_prefix("--screenshot="))
			get_tree().quit()


## Where the ankh stands: above the bearer's head, but against the Eater of the Ass above the donkey
## (where that fight's flesh signs stand too).
func _ankh_anchor(bearer_head: Vector2) -> Vector2:
	if fight.kind == "donkey":
		return _donkey_head_world()
	return Vector2(bearer_head.x + FLESH_SHIFT * fight.facing, bearer_head.y)


func _draw_flesh_health() -> void:
	# just above his head: the ankh (the player's) or his health, one flesh sign each, in red; against
	# the Eater of the Ass the donkey's, above its head. A lost one is gone and the rest close up.
	var head := _head_world(fight.e.spear)
	if endless():
		var image: Texture2D = _picture(actors.ankh38).texture
		var size := image.get_size()
		head = _ankh_anchor(head)
		var at := Vector2(head.x - size.x / 2.0, head.y - FLESH_LIFT - size.y)
		var flash := float(fight.get("ankh_flash", 0.0))
		var tint := Color.WHITE.lerp(RED_CROC, flash / LIFE_FLASH)
		overlay.draw_texture_rect(image, Rect2(at, size), false, Color(tint, fight.open))
		return
	var health: int = int(fight.get("donkey_health", fight.get("health", 0)))
	if health <= 0:
		return
	if fight.kind == "donkey":
		head = _donkey_head_world()
	var fs := _flesh_tex.get_size() * (1.0 if fight.cam.z < fight.cam0.z else FLESH_CLOSE)
	var shift: float = 0.0 if fight.kind == "donkey" else FLESH_SHIFT * fight.facing
	for r in flesh_rects(health, head + Vector2(shift, 0.0), fs):
		overlay.draw_texture_rect(_flesh_tex, r, false, Color(UI.RED, fight.open))


## Where `health` flesh signs of size `fs` stand: in a row centred over `head` (the top of his head),
## FLESH_GAP apart and FLESH_LIFT above it. Shared with Survival's minigames (flesh_signs.gd).
static func flesh_rects(health: int, head: Vector2, fs: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var left: float = head.x - (health * fs.x + (health - 1) * FLESH_GAP) / 2.0
	for i in health:
		out.append(Rect2(Vector2(left + i * (fs.x + FLESH_GAP), head.y - FLESH_LIFT - fs.y), fs))
	return out


## The top of the bearer's head in the arena (world): his picture's head point, turned with him.
## Found for each pose (texture and region) the first time it shows.
func _head_world(nm: String) -> Vector2:
	var s := _picture(actors[nm])
	var tex: Texture2D = s.texture
	var pad := Vector2.ZERO
	if s.has_meta("filled"):     # spell 33's papyrus-filled copy has no ink to look at: take his plain pose
		tex = _sheet_frame(nm, s.get_meta("filled").find(tex), false)
		pad = Vector2(2.0, 2.0)  # (it has two px of padding)
	var atlas := tex as AtlasTexture
	var id := atlas.atlas.get_instance_id()
	var key := "%d %s" % [id, atlas.region]
	if not _head_tops.has(key):
		if not _head_images.has(id):
			_head_images[id] = atlas.atlas.get_image()
		_head_tops[key] = _find_head_top(_head_images[id].get_region(Rect2i(atlas.region)))
	var top: Vector2 = _head_tops[key] + pad
	var r := s.get_rect()
	return s.global_transform * (r.position + Vector2(r.size.x - top.x if s.flip_h else top.x, top.y))


## Where the head tops out in a bearer's picture (px): above it only the spear shaft is drawn, so it
## is the first row whose ink spreads wider than a shaft; its middle is that row's leftmost stroke.
static func _find_head_top(img: Image) -> Vector2:
	if img.is_compressed():
		img.decompress()
	var used := img.get_used_rect()
	for y in range(used.position.y, used.end.y):
		var lo := -1
		var hi := -1
		for x in range(used.position.x, used.end.x):
			if img.get_pixel(x, y).a > 0.3:
				if lo < 0:
					lo = x
				hi = x
		if hi - lo < 32:
			continue
		var right := lo
		var gap := 0
		for x in range(lo, hi + 1):
			if img.get_pixel(x, y).a > 0.3:
				right = x
				gap = 0
			else:
				gap += 1
				if gap > 6:
					break
		return Vector2((lo + right) / 2.0, y)
	return Vector2(used.get_center().x, used.position.y)


## The top of the donkey's head in the arena (world): its ears. Found in the picture as drawn (the
## one in the fight is its filled copy, with no ink to look at), which sits at `donkey_at`.
func _donkey_head_world() -> Vector2:
	var nm: String = fight.e.donkey
	if not _head_tops.has(nm):
		_head_tops[nm] = _find_ears_top(load("res://assets/dangers/figures/%s.png" % nm).get_image())
	var s := _picture(actors[nm])
	return s.global_transform * (fight.donkey_at + _head_tops[nm])


## The donkey's head tops out at its ears: the picture's top, over the middle of the ink in its top rows.
static func _find_ears_top(img: Image) -> Vector2:
	if img.is_compressed():
		img.decompress()
	var used := img.get_used_rect()
	var lo := used.end.x
	var hi := used.position.x
	for y in range(used.position.y, used.position.y + 40):
		for x in range(used.position.x, used.end.x):
			if img.get_pixel(x, y).a > 0.3:
				lo = mini(lo, x)
				hi = maxi(hi, x)
	return Vector2((lo + hi) / 2.0, used.position.y)


func _autotest() -> void:
	hud.dismiss_intro()
	var fails: Array[String] = []   # lambdas capture locals by value, so collect into an array
	var expect := func(cond: bool, what: String):
		print(("PASS " if cond else "FAIL ") + what)
		if not cond:
			fails.append(what)
	_instant = true

	avatar.position.x = span(ENCOUNTERS[0]).y - 100.0 * unit
	_check_position()
	expect.call(fight.is_empty(), "walking into a vignette does not start its fight")
	# on the scroll the heka signs flash red, and clicking one explains them
	if not _all_heka().is_empty():
		var hw: String = _all_heka()[0]
		_time = PI / 10.0           # the top of the pulse
		_process(0.0)
		expect.call(actors[hw].modulate.r > 1.5, "the heka signs flash red on the scroll")
		expect.call(_heka_at(actor_rect(hw).get_center()) == hw, "a heka sign on the scroll can be clicked")
	# and so do spell 37's snake signs, until its snakes are struck
	expect.call(actors.glyph37_left.modulate.r > 1.5 and _clue_sign_at(actor_rect("glyph37_left").get_center()) == "glyph37_left",
		"spell 37's snake signs flash red on the scroll and can be clicked")
	expect.call(_caption_at(actor_rect("glyph37_right").get_center()).is_empty(), "... apart from their caption")
	var e38: Dictionary = ENCOUNTERS.filter(func(x): return x.id == "e38")[0]
	expect.call(avatar.min_x < span(ENCOUNTERS[0]).x and avatar.min_x > span(e38).y, "the way is open past unsolved vignettes, but not into spell 38")
	for e in ENCOUNTERS:     # all but spell 37 done: 38 is still shut
		if e.id == "e37":
			break
		solved[e.id] = true
	_refresh()
	expect.call(avatar.min_x > span(e38).y, "the way into spell 38 shut while spell 37 is undone")
	solved["e37"] = true
	_refresh()
	_process(0.0)
	expect.call(actors.glyph37_left.modulate == Color.WHITE and _clue_sign_at(actor_rect("glyph37_left").get_center()) == "",
		"spell 37's snake signs stop flashing once its snakes are struck")
	expect.call(avatar.min_x < span(e38).x, "the choice is optional once the earlier dangers are overcome")
	expect.call(_item_at(actor_rect("sail38").get_center()) == "sail38" and _item_at(actor_rect("ankh38").get_center()) == "ankh38",
		"the sail and the ankh can each be taken, before the way on opens")
	_time = PI / 10.0
	_process(0.0)
	expect.call(actors.glyph38_breath.modulate.r > 1.5, "spell 38's breath sign flashes red")
	expect.call(["glyph39_small", "glyph39_medium", "glyph39_large"].all(func(n): return actors[n].self_modulate.a == 1.0 and actors[n].modulate.r > 1.5),
		"Apep's three wave signs flash red together on the scroll")
	take(e38, "ankh38")
	_process(0.0)
	expect.call(actors.glyph38_breath.modulate.r > 1.5, "... and it keeps flashing after the ankh is taken")
	expect.call(solved.has("e38") and items == ["ankh38"] and actors.sail38.visible and _item_at(actor_rect("sail38").get_center()) == "sail38",
		"only one sign is carried: the other stays available in the giver's hand")
	reset()

	var heard: Array = []
	var audio := get_node_or_null("/root/Audio")
	if audio:
		audio.connect("played", func(id): heard.append(id))
	var struck_sound := {"crocs": "dangers.struck.croc", "roach": "dangers.struck.beetle", "apep": "dangers.struck.apep"}
	for e in ENCOUNTERS:
		if e.kind == "take":
			say("Scribe", "")      # the line before it stops the green flash
			heard.clear()
			take(e)
			expect.call(solved.has(e.id), e.id + " item taken")
			expect.call(not hud._flash.is_running() and not "success" in heard, e.id + " taking a sign is no success: no green flash, no bell")
			expect.call(avatar.min_x < span(e).x, e.id + ": the way on opens once it and the dangers before it are done")
			continue
		if not e.kind in FIGHTS:
			continue
		avatar.position.x = span(e).y - 100.0 * unit
		_check_position()
		start_fight(e)
		expect.call(fight.get("e", {}).get("id", "") == e.id, e.id + " fight starts on clicking the creature")
		leave_fight()
		expect.call(fight.is_empty() and not solved.has(e.id) and avatar.visible, e.id + " Esc steps out of the fight, not won")
		expect.call(not actors[e.spear].visible and not actors[e.spear + "_pole"].visible,
			e.id + " Esc: the bearer is not drawn (only a won fight leaves him standing)")
		var card_key: String = _descriptions.key(_descriptions.card_of(e.id))
		expect.call(hud._journal_entries.has(card_key), e.id + " leaving a fight records it in the journal")
		var recorded: String = hud._journal_entries[card_key].text
		start_fight(e)
		_update_fight(0.1)
		expect.call(fight.t > 0.0, e.id + " the fight runs from the click, no Space needed to begin")
		expect.call(hud._journal_entries[card_key].text == recorded and _journal_due.has(e.id),
			e.id + " the journal does not change while the fight is on (starting it is another attempt)")
		heard.clear()
		var bites_before := bites
		# the mask the sheet carries: his poses cut from it hold exactly the sheet's ink (R), with every inked pixel inside (G)
		var carries: bool = _sheet_tex.has_meta("figure_mask") and (_sheet_tex.get_meta("figure_mask") as Texture2D).get_size() == _sheet_tex.get_size() + Vector2(4, 4)
		var cut_ok: bool = carries
		if carries:
			var frames: Array = lunging_snake.filled_frames(e.spear)
			cut_ok = frames.size() == sheet.poses.size()
			for i in [0, frames.size() - 1]:
				var cut: PackedByteArray = (frames[i] as Texture2D).get_image().get_data()
				var plain: PackedByteArray = _sheet_frame(e.spear, i, false).get_image().get_data()
				var w: int = int(sheet.cell[0])
				for y in int(sheet.cell[1]):
					for x in w:
						var o: int = ((y + 2) * (w + 4) + x + 2) * 4
						var q: int = (y * w + x) * 4
						var ink := int(float(plain[q + 3]) / 255.0 * 255.0)
						cut_ok = cut_ok and cut[o] == ink and (ink <= 64 or cut[o + 1] == 255)
		expect.call(cut_ok, e.id + " the sheet carries his mask: the poses cut from it hold the sheet's ink, every inked pixel inside")
		var dressed: bool = e.kind in ["lunge", "twin", "donkey"]       # the fights where what passes behind him must be hidden
		expect.call(_picture(actors[e.spear]).has_meta("filled") == dressed and (_picture(actors[e.spear]).material != null) == dressed,
			e.id + (" the bearer is filled with papyrus in this fight" if dressed else " the bearer stays plain ink in this fight"))
		match e.kind:
			"crocs": crocodiles.autotest(e, expect)
			"twin": two_snakes.autotest(e, expect)
			"creep": creeping_snake.autotest(e, expect)
			"roach": beetles.autotest(e, expect)
			"lunge": lunging_snake.autotest(e, expect)
			"apep": apep.autotest(e, expect)
			"donkey": donkey.autotest(e, expect)
			"sheaf": sheaf.autotest(e, expect)
		expect.call(audio == null or struck_sound.get(e.kind, "dangers.struck.snake") in heard, e.id + " a creature struck makes its own noise")
		expect.call(audio == null or bites == bites_before or "dangers.bitten" in heard, e.id + " the bearer bitten makes his own noise")
		end_fight()  # the real game waits half a second first
		expect.call(solved.has(e.id), e.id + " overcome")
		expect.call(not _picture(actors[e.spear]).has_meta("filled") and _picture(actors[e.spear]).material == null,
			e.id + " the bearer is plain ink again once the fight is over")
		expect.call(actors[e.spear].visible and _journal_due.is_empty() and hud._journal_entries[card_key].text != recorded,
			e.id + " the bearer stands once it is won, and the journal records the win")
		var glows := func(n): return _picture(actors[n]).get_children().any(func(c): return c is CanvasItem and c.material is ShaderMaterial and (c.material as ShaderMaterial).get_shader_parameter("level") == UI.Glow.SUCCESS)
		var glowers := _success_glowers(e)
		expect.call(glowers.all(glows), e.id + " won: its creatures and bearer flash pale green")
		expect.call(not _box_actors(e).any(func(n): return n not in glowers and glows.call(n)), e.id + " won: nothing else (heka word, signs) flashes")

	expect.call(current.is_empty(), "every danger is overcome")
	avatar.position.x = END_X - 15.0
	_check_position()
	expect.call(finished, "level finished at the end of the road")
	reset()
	debug_complete_all()
	expect.call(current.is_empty() and items == ["sail38"] and fight.is_empty() and not finished,
		"(debug) complete all: every danger overcome, the breath sign taken, the ending still to come")
	expect.call(hud._flash.is_running(), "a success line flashes green in the strip")
	say("Scribe", "")
	expect.call(not hud._flash.is_running(), "the next line stops the green flash")
	for id in _heka_by_spell():     # a spell's heka signs stop flashing once it is overcome, as the snake and breath signs do
		var plain := []
		for t in [PI / 10.0, PI / 10.0 + PI / 5.0]:     # the top and the bottom of the pulse
			_time = t
			_process(0.0)
			plain.append(actors[_heka_by_spell()[id][0]].modulate)
		expect.call(solved.has(id) and plain[0].is_equal_approx(plain[1]) and plain[0].r < 1.1, id + " heka signs stop flashing once overcome")
	# the man at spell 38 grants entry two seconds after the dangers before him are overcome
	reset()
	var gate_e: Dictionary = ENCOUNTERS.filter(func(x): return x.get("gate", false))[0]
	var before: Array = ENCOUNTERS.filter(func(x): return x.kind in FIGHTS and ENCOUNTERS.find(x) < ENCOUNTERS.find(gate_e))
	for x in before.slice(0, before.size() - 1):
		solved[x.id] = true
	_refresh()
	expect.call(not gate.is_empty(), "the man blocks the way while a danger before him is not overcome")
	_solve(before[-1])
	expect.call(gate.is_empty() and hud._text != _hints.message("dangers.gate_open"), "the way opens, and he says nothing yet")
	await get_tree().create_timer(GATE_OPEN_DELAY + 0.4, false).timeout
	expect.call(hud._text == _hints.message("dangers.gate_open"), "two seconds later the man grants entry")
	# before [enter] the creatures idle: nothing attacks, but the snakes squash, Apep makes faint waves, the donkey sways
	# and whips its tail, and the sheaf stirs
	reset()
	for id in ["e33", "e37", "e39", "e40", "e41"]:
		var ie: Dictionary = ENCOUNTERS.filter(func(x): return x.id == id)[0]
		avatar.position.x = span(ie).y - 100.0 * unit
		_check_position()
		start_fight(ie, true)
		fight.open = 1.0
		var seen := {}
		for i in 8:
			_update_fight(0.37)
			match id:
				"e37": seen[str(fight.snakes.map(func(s): return s.node.scale))] = true
				"e39": seen[str(fight.get("idle_waves", []).map(func(w): return snappedf(w.x, 0.1)))] = true
				"e40": seen[str([actors[ie.donkey].rotation, donkey._donkey_tail_angle()])] = true
				_: seen[str(actors[ie.foe].scale)] = true
		expect.call(seen.size() > 1, id + " idles before [enter]")
		expect.call(fight.t == 0.0 and fight.hits == 0 and fight.thrust < 0.0 and fight.waiting, id + " ...and nothing attacks or counts yet")
		begin_fight()
		expect.call(not fight.waiting and fight.get("idle_waves", []).is_empty() and actors[ie.get("donkey", ie.foe)].rotation == 0.0, id + " [enter] ends the idling")
		leave_fight()
	# the ankh stands over the donkey, and over the bearer in the other fights
	reset()
	take(ENCOUNTERS.filter(func(x): return x.id == "e38")[0], "ankh38")
	for id in ["e39", "e40", "e41"]:
		var ae: Dictionary = ENCOUNTERS.filter(func(x): return x.id == id)[0]
		avatar.position.x = span(ae).y - 100.0 * unit
		_check_position()
		start_fight(ae, true)
		fight.open = 1.0
		var anchor := _ankh_anchor(Vector2(7.0, 11.0))
		match id:
			"e40": expect.call(anchor.is_equal_approx(_donkey_head_world()), id + " the ankh stands above the donkey")
			_: expect.call(anchor.y == 11.0, id + " the ankh stands above the bearer's head")
		leave_fight()
	print("AUTOTEST ", "OK" if fails.is_empty() else "FAILED")
	get_tree().quit(0 if fails.is_empty() else 1)
