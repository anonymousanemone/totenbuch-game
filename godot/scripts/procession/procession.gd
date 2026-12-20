## Spells 1-15: the funeral procession (Lepsius, Todtenbuch pl. I-VI).
##
## World coordinates are pixels of the strip (assets/procession/figures/strip.png), which reads right
## to left: the player starts at the head of plate I (far right) and walks left. The strip is
## art/procession1-15.mdp as drawn. Saved nodes own piece placement; level.json, exported by
## .claude/skills/build-levels/extract_procession.py, retains source-art data and interaction geometry; registry.json owns descriptions.
extends Node2D

const TRACE := preload("res://scripts/playtest_trace.gd")
const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const PUZZLES := preload("res://scripts/puzzles.gd")

const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")
const VIEW_TOP := SCROLL_CAMERA.VIEW_TOP
## Zoomed out (at the table, the standards, the water), the top guideline stays flush under the
## title bar and more of the text below shows. false: the scene stays centred between the bars.
## (At the usual zoom the two are the same.)
const FRAME_FROM_TOP := true
const DATA_PATH := "res://assets/procession/level.json"
const ILLUSTRATION := preload("res://assets/procession/figures/illustration.png")
const BESIDE := 70.0         ## stand just behind (right of) what you interact with, not on top of it
const SPRINT_AFTER := 5.0     ## s of walking, without clicking a figure, before the sprint reminder darkens the screen (once)
const STANDARDS_STUCK_SECONDS := 60.0   ## s in the standards view before the stuck line, if the lector is unheard
const STANDARDS_STUCK_FAILS := 30       ## standards set on poles not their own, in a row, before the stuck line, if the lector is unheard
const STAND_GAP := 6.0       ## plate px between you and the plumed lector, whom you stand in front of

## Movable pieces and how the scribe names them.
const NAMES := {
	"ox": "the ox",
	"emb_e1": "the jackal standard", "emb_e2": "the ibis standard",
	"emb_e3": "the falcon standard", "emb_e4": "the bull standard",
	"emb_e5": "the vulture standard", "emb_e6": "the placenta standard",
	"emb_e7": "the plumes standard", "emb_e8": "the falcon standard",
}

## Standards that are the same god: either may stand on either pole.
const SAME := {"emb_e8": "emb_e3"}

## Places a piece can go: the standard-bearers' places in the line. `home` is the standard-bearer (a bearer and his
## standard are one drawing) who belongs there.
const SLOTS := {
	"pole1": {"kind": "std",   "home": "emb_e1",  "label": "the first standard-bearer"},
	"pole2": {"kind": "std",   "home": "emb_e2",  "label": "the second standard-bearer"},
	"pole3": {"kind": "std",   "home": "emb_e3",  "label": "the third standard-bearer"},
	"pole4": {"kind": "std",   "home": "emb_e4",  "label": "the fourth standard-bearer"},
	"pole5": {"kind": "std",   "home": "emb_e5",  "label": "the fifth standard-bearer"},
	"pole6": {"kind": "std",   "home": "emb_e6",  "label": "the sixth standard-bearer"},
	"pole7": {"kind": "std",   "home": "emb_e7",  "label": "the seventh standard-bearer"},
	"pole8": {"kind": "std",   "home": "emb_e8",  "label": "the eighth standard-bearer"},
}


## The disorder the player finds: the mummy's sledge stalled (see haul.gd), standards deranged,
## the offering table collapsed, with the goose-bearer holding a loaf (see offering_table.gd), the
## priest's jar upright with no water running from it (see pour_water.gd), the mummy's mouth
## closed and the words over Ra gone (see opening_mouth.gd), and the offering stand before Ra
## gone, its pieces hidden along the scroll (see ending.gd).
const START := {
	"pole1": "emb_e6", "pole2": "emb_e1", "pole3": "emb_e7", "pole4": "emb_e5",
	"pole5": "emb_e3", "pole6": "emb_e8", "pole7": "emb_e4", "pole8": "emb_e2",
}
const POLES := ["pole1", "pole2", "pole3", "pole4", "pole5", "pole6", "pole7", "pole8"]
## Pieces that stay where they are drawn (the ox walks with the hauling, see haul.gd).
const FIXED := ["ox"]
## The figures in the haul vignette.
const HAUL_FIGURES := ["hauler", "ox_driver", "funerary_bier"]
const HAUL_STAND_X := 11407.0
const INTO_POSE := 0.5        ## s for you to fade into the hauler's pose on the rope (and out again)
const HAUL_AHEAD := 200.0     ## plate px of the road ahead of the ox the camera shows while hauling
## Only the jar priest starts the purifying-water minigame; nearby figures are inspected.
const WATER_FIGURES := ["priest_with_jar"]

const SIGN_SOUNDS := ["procession.standards.sign.1", "procession.standards.sign.2", "procession.standards.sign.3",
	"procession.standards.sign.4", "procession.standards.sign.5", "procession.standards.sign.6",
	"procession.standards.sign.7", "procession.standards.sign.8"]   ## one tone per sign, in the recital's order (jackal first)

## The plumed lector's recital: one sign at a time over his sheet, each fading in, held,
## and fading as the next comes.
const RECITE_STEP := 1.1     ## s from one sign to the next
const RECITE_FADE_IN := 0.25
const RECITE_FADE_OUT := 0.25
const RECITE_RAISE := 6.0    ## plate px the signs hang higher over his sheet than the recital's bottom row


const INK := UI.INK
const HOVER := Color(0.64, 0.2, 0.12, 0.55)  ## only for the `--show-hits` dev outlines
const HOVER_SLOT := Color(0.3, 0.42, 0.16, 0.7)
const DRAG := 8.0            ## screen px: let go further than this from where you took it and it is set down there
const SCENE_MARGIN := 40.0   ## strip px of papyrus kept either side of the table scene
const GLOW := UI.Glow.PROCESSION
const REFOCUS := 0.8         ## s for the camera to ease to a new focus (the table, the standards, the water, the rope)
const CAPTION_LINE := 187.0  ## first row below the frame line over the figures: glows start here
## The captions in the top register, between its frame lines (rows): the titles of the spells, from
## C. H. S. Davis, The Egyptian Book of the Dead (1894), which translates this papyrus. Clicking one
## shows it. (The third title of spell 15, over Ra, is the Opening of the Mouth's words: once they
## are set there, they read as a caption too, `mouth_words`.)
const CAPTIONS := [
	{"spell": 1, "id": "caption_1"},
	{"spell": 1, "id": "caption_2"},
	{"spell": 15, "id": "caption_3"},
	{"spell": 15, "id": "caption_4"},
]
## Journal figures that are sprites of the hauling now: they glow as those drawings.
const HAUL_GLOW := {"hauler": ["haul_hauler", "haul_rope"], "ox_driver": ["haul_driver", "haul_driver_arm"]}
## The figures of the three bulls (see bulls.gd); clicking one steps up to them until they are set right.
const BULL_FIGURES := ["calf", "plumed_ox", "sacrifice"]
## Figures drawn inside the sledge sprite (with its rope and the censer priest): each glows as its
## own part of that drawing, and moves with it.
const SLEDGE_PARTS := ["funerary_bier", "priest_with_censer"]

var _illustration_pixels: Image  # Used to crop region glows from the original pixels on WebGL.
var _descriptions = preload("res://scripts/descriptions.gd").new("procession")
var _figure_sprites := {}   ## registry ID -> the scene sprites drawn as that figure
var _sledge_boxes := {}     ## SLEDGE_PARTS id -> its box in the sledge drawing's own px (it moves)
var _inspection_sprites := {}
var level: Dictionary
var ground := 248.0          ## feet line inside the strip (from level.json)
var unit := 1.0              ## strip pixels per 200-dpi plate pixel: distances below are in plate pixels
var sprite_rects := {}       ## piece -> Rect2 (where it sits on the original plate)
var hotspots: Array = []     ## [{rect, label, note}]
var wall_x := 0.0
var start_x := 0.0

# state
var slot := {}               ## slot id -> piece ("" = empty)
var held := ""
var held_from := ""
var solved := {"t1": false, "t2": false, "t3": false, "t4": false, "t5": false, "t6": false, "t7": false, "t8": false}
var finished := false
var journal: Array[String] = []

var _generation := 0
var _authored := {}          ## stable piece ID -> saved scene node
var _pieces := {}            ## piece -> Sprite2D
var _hover := {}
var _pole_xs := {}           ## standard-bearer -> where his pole stands across his drawing (sprite px): see _pole_x()
var _glows: Array = []       ## the glows behind what is under the pointer
var _adze_glow: Sprite2D = null   ## the adze's glow after the priest with the arm censer is clicked (null otherwise)
var _adze_glow_tween: Tween
var _adze_glow_x := NAN      ## where the avatar stood when that glow began: walking on from there ends it
var in_standards := false
var _bearers_seen := false   ## a standard-bearer has been clicked (the Journal's standards card)
var _lector_heard := false   ## the plumed lector has been clicked: he has named the standards in order
var _standards_view := Vector2.ZERO
var _hauling := false        ## you hold the rope in the hauler's place
var in_table := false        ## at the offering table: the camera holds on it, you work with the pieces
var _standard_grab := Vector2.ZERO
var _object_press: MoveableObject
var _object_press_screen := Vector2.ZERO
var _object_dragging := false
var _over_ra := false        ## a dragged stand piece is over Ra (his clue shows once on the way in)
var standard_objects := {}

var _drag_from := Vector2.INF  ## where (screen px) the piece in hand was taken up, while the button is down
var _hints = preload("res://scripts/puzzles.gd").new()
var _feedback := {}
var _camera_hold := {}
var _focus := ""             ## what the camera holds on: "" (you), "table", "water", "standards" or "haul"
var _refocus := {}           ## an ease to a new focus under way: its start (zoom, x) and time
var _roam := 0.0             ## s he has walked since a figure was last clicked; counts toward the sprint reminder
var _roam_x := 0.0           ## where he stood last frame, to tell walking from standing
var _sprint_reminded := false  ## the dark sprint reminder has come: it comes once
var _standards_stuck_time := 0.0   ## s in the standards view this visit
var _standards_stuck_fails := 0     ## standards set on poles not their own since one was set on its own
var _standards_stuck_said := false  ## the stuck line has come this visit
var _sprint_dark := false    ## the screen is dark with only him lit, until he sprints
var _dust: Array = []
var _time := 0.0
var _table := {}
var _reader := {}            ## the lector beside the table, who shows what can be stacked next
var _lector := {}            ## the plumed lector in plate V, who recites the standards
var _bearer_rect: Rect2      ## the goose-bearer beside the lector
var goose_bearer: GooseBearer   ## his tears while his arms are empty, his joy when his goose is back
var offerings: OfferingTable
var haul: HaulSledge
var ending: EndingStand
var water: PourWater
var mouth: OpeningMouth
var bulls: ThreeBulls
var _testing := false        ## the autotest: the ending does not leave the scene
var _recital: Node2D
var _recital_tween: Tween
var _show_hits := false
var _last_said := ""         ## the last line said, for the autotest

@onready var avatar: Node2D = $Avatar
@onready var camera: Camera2D = $Camera
@onready var hud: CanvasLayer = $HUD
@onready var overlay: Node2D = $Overlay


## The scene's palette is painted before any child's _ready reads it (UI.paint).
func _enter_tree() -> void:
	UI.paint(self)


func _ready() -> void:
	level = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	ground = level.get("ground", ground)
	unit = level.get("scale", 1.0)
	avatar.speed *= unit
	avatar.bob_height *= unit
	for node in $Pieces.find_children("*", "Node2D", true, false):
		if node.has_meta("piece_id"):
			var id: String = node.get_meta("piece_id")
			assert(not _authored.has(id), "Duplicate Procession piece ID: " + id)
			_authored[id] = node
	for piece in level.sprites:
		var s: Dictionary = level.sprites[piece]
		sprite_rects[piece] = Rect2(s.x, s.y, s.w, s.h)
	for node in find_children("*", "Sprite2D", true, false):
		if node.has_meta("registry_id") and node.has_meta("source_layer_id"):
			_inspection_sprites[node.get_meta("registry_id")] = node
		if node.has_meta("registry_id"):
			_figure_sprites.get_or_add(node.get_meta("registry_id"), []).append(node)
	# The Hitboxes are an editor reference, except the poles', captions' and the sledge parts'
	# (figures sharing one drawing): those boxes are what a click on them means.
	_descriptions.use_boxes($Hitboxes)
	for id in SLEDGE_PARTS:
		_sledge_boxes[id] = $Pieces/Hauling/sledge/Sprite.global_transform.affine_inverse() * _descriptions.box(id)
	for source in level.hotspots:
		var id: String = source.id
		var h := {"id": id, "rect": _hot_rect(id), "label": _descriptions.entries[id].name}
		hotspots.append(h)
		if id == "lector_priest":
			_reader = h
		elif id == "offering_table":
			_table = h
		elif id == "lector_with_plumes":
			_lector = h
	# part for whole: a figure lying inside another is picked first, so it glows alone; anywhere
	# else on the whole, the whole glows (the part with it)
	var parts := hotspots.filter(func(h): return hotspots.any(func(o): return o != h and o.rect.encloses(h.rect)))
	hotspots = parts + hotspots.filter(func(h): return not h in parts)
	wall_x = level.plates.III.x + 6.0 * unit
	start_x = avatar.position.x

	for piece in NAMES:
		var p: Sprite2D = _authored[piece]
		_pieces[piece] = p
		sprite_rects[piece] = Rect2(p.position, p.texture.get_size())
		if not piece in FIXED:
			var item := MoveableObject.new()
			add_child(item)
			item.setup(piece, p)
			standard_objects[piece] = item
	_recital = $Pieces/Recital
	_bearer_rect = _descriptions.sprite_bounds($Figures/goose_man)
	offerings = $Pieces/OfferingTable
	offerings.setup(level.table, sprite_rects.goose, ground, _authored, _bearer_rect, _hot_rect("lector_priest"))
	offerings.changed.connect(_on_offerings_changed)
	goose_bearer = GooseBearer.new()
	$Pieces.add_child(goose_bearer)
	goose_bearer.setup($Figures/goose_man, _authored.clothes, offerings)
	goose_bearer.at_table = func(): return in_table
	haul = $Pieces/Hauling
	haul.setup(_pieces.ox, $Papyrus.material, self, $Strip.get_index() + 1, _authored)
	haul.said.connect(say_game)
	haul.instructed.connect(func(who: String, text: String):
		_instruct_game(who, text, func(): return haul.active and haul.phase != haul.Phase.CLOSING and not haul.done))
	haul.finished.connect(_check)
	ending = $Pieces/Ending
	ending.setup(level, _authored, avatar)
	ending.said.connect(say_game)
	ending.instructed.connect(func(who: String, text: String):
		_instruct_game(who, text, func(): return ending.imprint_shown and not ending.complete()))
	ending.changed.connect(func():
		_check()
		_render())
	ending.ended.connect(_ended)
	water = $Pieces/Water
	water.setup(level, "res://assets/procession/figures/%s.png", _authored)
	water.said.connect(say_game)
	water.instructed.connect(func(who: String, text: String):
		_instruct_game(who, text, func(): return water.active and not solved.t5))
	water.finished.connect(_check)
	bulls = $Pieces/Bulls
	bulls.setup(level, _authored)
	bulls.said.connect(say_game)
	bulls.instructed.connect(func(who: String, text: String):
		_instruct_game(who, text, func(): return bulls.active and not solved.t8))
	bulls.finished.connect(_check)
	mouth = $Pieces/OpeningMouth
	mouth.setup(level, _authored, avatar)
	for item in ending.objects.values() + offerings.objects.values() + standard_objects.values() + [mouth.adze_object, mouth.words_object, bulls.plumes_object]:
		item.description_requested.connect(_describe_object.bind(item))
	mouth.said.connect(say_game)
	mouth.instructed.connect(func(who: String, text: String):
		_instruct_game(who, text, func(): return mouth.active and not solved.t6))
	mouth.changed.connect(func():
		avatar.keys = not mouth.active
		if mouth.active:
			avatar.stop()
		_check()
		_render())

	overlay.draw.connect(_draw_overlay)
	hud.setup(self, {
		"title": "The Funeral Procession",
		"journal_hint": "Click figures in the scroll to record them here.",
		"journal": _descriptions.journal_enabled(),
		"intro_title": "Spells 1–15: The Funeral Procession",
		"intro_body": PUZZLES.message("procession.intro"),
		"outro_title": "The procession reaches the tomb",
	})
	hud.menu_pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	hud.hint_pressed.connect(hint)
	hud.restart_pressed.connect(reset)
	reset()
	Scroll.resume(self)
	_maybe_run_cli()


func playtest_actions() -> Array:
	return [
		["Offering table: frond left", debug_table_frond],
		["Complete hauling", debug_complete.bind("t1")],
		["Complete standards", debug_complete.bind("t2")],
		["Complete water", debug_complete.bind("t5")],
		["Complete mouth", debug_complete.bind("t6")],
		["Complete bulls", debug_complete.bind("t8")],
		["Complete offering stand", debug_complete.bind("t7")],
	]


func playtest_is_finishing() -> bool:
	return finished


func reset() -> void:
	_camera_hold.clear()
	_object_press = null
	_object_dragging = false
	for item in standard_objects.values():
		item.reset()
	_generation += 1
	slot = START.duplicate()
	held = ""
	held_from = ""
	solved = {"t1": false, "t2": false, "t3": false, "t4": false, "t5": false, "t6": false, "t7": false, "t8": false}
	finished = false
	journal.clear()
	_bearers_seen = false
	_lector_heard = false
	_clear_recital()
	offerings.reset()
	haul.reset()
	ending.reset()
	water.reset()
	mouth.reset()
	bulls.reset()
	_set_hover({})
	_end_adze_glow()
	in_table = false
	_hints.reset()
	_feedback.clear()
	_drag_from = Vector2.INF
	_hauling = false
	in_standards = false
	avatar.rotation = 0.0
	avatar.visible = true
	avatar.modulate = Color.WHITE
	avatar.keys = true
	avatar.set_process(true)
	avatar.stop()
	avatar.position = Vector2(start_x, ground)
	avatar.facing = -1
	hud.reset_view()
	_roam = 0.0
	_roam_x = avatar.position.x
	_sprint_reminded = false
	_sprint_dark = false
	hud.release_focus(false)
	var introduction := PUZZLES.message("view.start" if Scroll.viewing else "procession.start")
	_last_said = introduction
	hud.say_instructions("Scribe", introduction)
	if Scroll.viewing:
		_restore_all()
	_render()
	_update_camera(1.0)


## What the menu button keeps: the rites done and each puzzle as far as it has come (the standard on every bearer, the
## table's placed pieces and the goose-bearer's hands, the calf and the plumes, the mouth's stage, the stand's pieces), what is on
## you (the adze, the pieces of the stand), the Journal as it stands, and where he stands. A game under way is left as Esc
## leaves it: what is being dragged in a view goes back, the words in hand go back above the mummy. Empty when nothing is
## done or read.
func save_state() -> Dictionary:
	if finished:
		return {}
	_stop_play()
	var state := {
		"solved": solved.keys().filter(func(rite): return solved[rite]),
		"x": avatar.position.x,
		"journal": journal,
		"hud_journal": hud.journal_snapshot(),
		"slot": slot.duplicate(),
		"lector_heard": _lector_heard,
		"bearers_seen": _bearers_seen,
		"table": offerings.save_state(),
		"bulls": bulls.save_state(),
		"mouth": mouth.save_state(),
		"ending": ending.save_state(),
	}
	if state.solved.is_empty() and journal.is_empty() and slot == START and state.table.is_empty() and state.bulls.is_empty() \
			and state.mouth == "" and state.ending.is_empty():
		return {}
	return state


## Puts a saved run back on a freshly reset level: each puzzle as it was left (a finished one as drawn when it is done,
## as in viewing), with no message or flash.
func load_state(state: Dictionary) -> void:
	var done: Array = state.solved
	if "t1" in done:
		haul.restore()
	slot.assign(state.slot)
	if "t5" in done:
		water.restore()
	if not state.table.is_empty():
		offerings.load_state(state.table)
	if not state.bulls.is_empty():
		bulls.load_state(state.bulls)
	mouth.load_state(state.mouth)
	if not state.ending.is_empty():
		ending.load_state(state.ending)
	for rite in done:
		solved[rite] = true
	_lector_heard = state.lector_heard
	_bearers_seen = state.bearers_seen
	if rites_done() and not solved.t7:
		ending.show_imprint()
	journal.assign(state.journal)
	hud.journal_restore(state.hud_journal)
	avatar.position.x = state.x
	_roam_x = avatar.position.x
	_render()
	_update_camera(1.0)


## What leaving stops, as Esc does: a game in a view ends, what is being dragged there goes back, and the words in hand go
## back above the mummy. What is on you (the adze, the pieces of the stand) stays on you.
func _stop_play() -> void:
	mouth.leave()
	if in_standards:
		leave_standards()
	haul.quit()
	leave_water()
	leave_bulls()
	leave_table()
	ending.unhold()
	if mouth.phase == OpeningMouth.Phase.WORDS:
		mouth.put_back()


## Viewing: every rite done, so the scroll is as Lepsius drew it and nothing is left to play.
func _restore_all() -> void:
	for p in POLES:
		slot[p] = SLOTS[p].home
	haul.restore()
	offerings.restore()
	water.restore()
	mouth.restore()
	bulls.restore()
	ending.restore()
	for key in solved:
		solved[key] = true


# ---------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	if hud.is_blocking() or finished:
		return
	if _sprint_dark and event is InputEventMouseButton:   # nothing but the arrows gets him out of the dark
		get_viewport().set_input_as_handled()
		return
	if _object_press != null and _carried_input(event):
		return
	if mouth.active:
		if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
			mouth.leave()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			mouth.chop(get_global_mouse_position())
		get_viewport().set_input_as_handled()
		return
	if in_standards and MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
		leave_standards()
		get_viewport().set_input_as_handled()
		return
	if in_standards:    # with the standard-bearers: drag the standards; a click never walks you off
		_standards_input(event)
		return
	if haul.held():     # the rope is taken up: Enter starts the call, then Space or a click pulls; Esc, Left or Right lets go
		if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
			haul.quit()
		elif MINIGAME_VIEW.is_begin(event):
			haul.go()
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
			haul.press()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			haul.press(true)
		get_viewport().set_input_as_handled()
		return
	if water.active:    # at the water: press on the jar and drag to tip it; Esc (or walking off) steps away
		if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
			leave_water()
			get_viewport().set_input_as_handled()
		else:
			_water_input(event)
		return
	if bulls.active:    # at the three bulls: drag the calf or the plumes; Esc (or walking off) steps away
		if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
			leave_bulls()
			get_viewport().set_input_as_handled()
		else:
			_bulls_input(event)
		return
	if in_table:        # at the offering table: Esc (or walking off with the arrow keys) steps away
		if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
			leave_table()
			get_viewport().set_input_as_handled()
		else:
			_table_input(event)
		return
	if ending.held != "":   # a piece of the stand taken off you, following the pointer
		_stand_piece_input(event)
		return
	if mouth.phase == OpeningMouth.Phase.WORDS and event.is_action_pressed("ui_cancel"):
		mouth.put_back()
		get_viewport().set_input_as_handled()
		return
	if mouth.phase == OpeningMouth.Phase.WORDS and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if mouth.home_rect().has_point(get_global_mouse_position()):
			TRACE.click("mouth_words_home", "puzzle_affordance", true)
			mouth.place_words()
		else:
			Sound.play("object.refused")
			mouth.put_back()
		return
	if event is InputEventMouseMotion:
		_set_hover(_pick(get_global_mouse_position()))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_click_world(get_global_mouse_position())


func _describe_object(object_id: String, description_key: String, item: MoveableObject) -> void:
	if _descriptions.entries.has(description_key):
		_show_entry(description_key, _description_variant(description_key), item)
	elif object_id == "plumes":
		_show_entry("plumed_ox", _description_variant("plumed_ox"), item)
	else:
		# Missing individual descriptions are left for the content author.
		var label: String = EndingStand.NAMES.get(object_id, NAMES.get(object_id, object_id.replace("_", " ")))
		if object_id in ["mouth_adze", "mouth_words"]:
			label = "the adze" if object_id == "mouth_adze" else "the words"
		if offerings.objects.has(object_id):
			label = offerings.name_of(object_id)
			if label.is_empty():
				return
		say_game(label.capitalize(), label.capitalize(), item)


func _begin_carried(item: MoveableObject, p: Vector2) -> void:
	TRACE.click(item.id, "piece")
	_object_press = item
	_object_press_screen = get_canvas_transform() * p
	_object_dragging = false
	item.request_description()


func _carried_input(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _object_dragging:
			TRACE.drag_finish(_object_press.id, get_global_mouse_position(), "avatar", "restored", true)
			if ending.held != "":
				ending.unhold()
			else:
				_object_press.cancel_hold()
		_object_press = null
		_object_dragging = false
		return true
	if event is InputEventMouseMotion:
		if not _object_dragging and event.position.distance_to(_object_press_screen) > DRAG:
			if ending.objects.values().has(_object_press):
				ending.hold(_object_press.id)
			else:
				_object_press.hold()
			_object_dragging = true
			if _object_press.transport_mode == MoveableObject.TransportMode.DRAG_DROP:
				TRACE.drag_start(_object_press.id, get_global_mouse_position())
			TRACE.action(_object_press.id, "pick_up")
			_object_press.request_description()
		if _object_dragging:
			_object_press.move_held(get_global_mouse_position())
			if ending.objects.values().has(_object_press):
				_drag_over_ra(get_global_mouse_position())
				if ending.snap_held(get_global_mouse_position()):
					TRACE.drag_finish(_object_press.id, get_global_mouse_position(), "offering_stand", "placed")
					_object_press = null
					_object_dragging = false
		return true
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			if _object_dragging:
				var drop := get_global_mouse_position()
				if ending.objects.values().has(_object_press):
					_drop_stand_piece(drop)
				else:
					_object_press.cancel_hold()
					if _object_press == mouth.adze_object and mouth.back_rect().has_point(drop):
						TRACE.drag_finish(_object_press.id, drop, "offering_stand", "approach")
						walk_then(avatar.reach(mouth.back_rect()), put_back)   # set back on its stand
					elif mouth.mummy_rect().has_point(drop):
						TRACE.drag_finish(_object_press.id, drop, "anubis_and_the_mummy", "approach")
						enter_mouth()
					else:
						TRACE.drag_finish(_object_press.id, drop, "avatar", "restored")
			_object_press = null
			_object_dragging = false
		return true
	return false


## Exploration clicks approach a subject before its action; minigames own their input.
func _click_world(p: Vector2) -> void:
	var h := _pick(p)
	if Scroll.viewing:
		_view_click(h, p)
		return
	if not h.is_empty():
		_roam = 0.0     # blank papyrus is not a click; a figure is
	if h.is_empty():
		walk_then(p.x)
	elif h.type == "worn":
		_begin_carried(ending.objects[h.id], p)
	elif h.type == "worn_adze":
		_begin_carried(mouth.adze_object, p)
	elif h.type == "plumes_locked":
		TRACE.click("plumed_ox", "figure")
		bulls.plumes_object.request_description()
	elif h.type == "ending":
		TRACE.click(h.id, "puzzle_affordance", ending.imprint_shown and (h.id != "place" or ending.held != ""))
		walk_then(avatar.reach(ending.place_rect() if h.id == "place" else ending.rect_of(h.id)), act_ending.bind(h.id))
	elif h.type == "bearer":   # observe him after approaching; the lector starts the puzzle
		TRACE.click("goose_man", "figure")
		walk_then(avatar.reach(_bearer_rect), _describe_bearer)
	elif h.type == "hot" and h.spot == _table and solved.t3:
		_trace_hot_click(h.spot)
		walk_then(avatar.reach(h.spot.rect), record.bind(h.spot))
	elif h.type == "hot" and h.spot == _reader and solved.t3 and solved.t4:   # all done: no way back in, like the other finished puzzles
		_trace_hot_click(h.spot)
		walk_then(avatar.reach(h.spot.rect), record.bind(h.spot))
	elif h.type == "piece" or (h.type == "hot" and (h.spot == _table or h.spot == _reader)):
		TRACE.click(h.id if h.type == "piece" else h.spot.id, "piece" if h.type == "piece" else "puzzle_affordance", true)
		enter_table(h.get("spot", {}) == _reader)
	elif h.type == "mouth":
		if mouth.phase == OpeningMouth.Phase.ADZE and h.id == "back":
			TRACE.click("offering_stand", "figure")
			TRACE.description("offering_stand")
			say_game(_descriptions.line("offering_stand").speaker, _stand_text())
		else:
			var reading: bool = h.id == "mummy" and mouth.carrying() != "adze"
			TRACE.click("anubis_and_the_mummy" if reading else "mouth_" + h.id,
				"figure" if reading else "puzzle_affordance", not reading)
			act_mouth(h.id, p)
	elif h.type == "hot" and h.spot.id in BULL_FIGURES and not bulls.done:
		TRACE.click(h.spot.id, "puzzle_affordance", true)
		enter_bulls(h.spot)
	elif h.type == "water" or (h.type == "hot" and h.spot.id in WATER_FIGURES and not water.done):
		TRACE.click(h.spot.id if h.has("spot") else "priest_with_jar", "puzzle_affordance", true)
		enter_water(h.get("spot", {}))
	elif h.type == "caption":
		TRACE.click(h.id, "caption")
		_descriptions.show(h.id, hud)
	elif h.type == "slot":
		TRACE.click(h.id, "figure" if solved.t2 else "puzzle_affordance", not solved.t2)
		_journal_bearers()
		if solved.t2:
			_describe_standard(h.id)
		else:
			enter_standards()
	elif h.spot.id in HAUL_FIGURES and not haul.done:
		_trace_hot_click(h.spot, h.spot.id in ["hauler", "ox_driver"])
		if h.spot.id in ["ox_driver", "hauler"]:     # the driver or the hauler: you take the hauler's place
			walk_then(HAUL_STAND_X, take_rope.bind(h.spot))
		else:
			walk_then(avatar.reach(h.rect), record.bind(h.spot))
	elif h.spot.id == "hauler":   # home: he has his rope again
		_trace_hot_click(h.spot)
		walk_then(avatar.reach(h.spot.rect), func():
			say_game("Hauler", PUZZLES.text("procession.haul", "feedback", "success_hauler"))
			_add_journal(h.spot))
	elif h.spot == _lector:   # stand in front of him (he faces left), to hear him
		_trace_hot_click(h.spot)
		walk_then(h.spot.rect.position.x - STAND_GAP * unit - sprite_rects.avatar.size.x / 2.0, record.bind(h.spot))
	else:
		_trace_hot_click(h.spot)
		walk_then(avatar.reach(h.spot.rect), record.bind(h.spot))


## Viewing: a click only walks up to a figure or caption and reads about it.
func _view_click(h: Dictionary, p: Vector2) -> void:
	match h.get("type", ""):
		"hot":
			_trace_hot_click(h.spot)
			walk_then(avatar.reach(h.spot.rect), _view_record.bind(h.spot))
		"caption":
			TRACE.click(h.id, "caption")
			_descriptions.show(h.id, hud)
		"bearer":
			TRACE.click("goose_man", "figure")
			walk_then(avatar.reach(_bearer_rect), _describe_bearer)
		"plumes_locked":
			TRACE.click("plumed_ox", "figure")
			bulls.plumes_object.request_description()
		"slot":
			TRACE.click(h.id, "figure")
			_journal_bearers()
			_describe_standard(h.id)
		"water":
			TRACE.click("priest_with_jar", "figure")
			var jar: Dictionary = hotspots.filter(func(s): return s.id == "priest_with_jar")[0]
			walk_then(avatar.reach(jar.rect), _view_record.bind(jar))
		"ending":
			TRACE.click("stand", "figure")
			walk_then(avatar.reach(ending.place_rect() if h.id == "place" else ending.rect_of(h.id)), _describe_object.bind("stand", "stand", ending.objects["stand"]))
		_:
			walk_then(p.x)


func _trace_hot_click(spot: Dictionary, puzzle_action := false) -> void:
	TRACE.click(spot.id, "puzzle_affordance" if puzzle_action else _descriptions.target_class(spot.id), puzzle_action)


## Clicking a figure in view: only its description (nothing reads out, recites or starts).
func _view_record(h: Dictionary) -> void:
	if h == _lector:
		_hear_lector()
	_inspect(h.id)


## What is under the pointer: a loose offering, a hidden piece of the offering stand or its place,
## the goose-bearer, a placed piece or slot, then a journal hotspot.
func _pick(p: Vector2) -> Dictionary:
	if mouth.phase == OpeningMouth.Phase.ADZE and not mouth.active and mouth.adze_object.contains_point(p):
		return {"type": "worn_adze", "id": "mouth_adze"}
	if in_table and offerings.loaf_at(p):
		return {"type": "bearer_loaf", "id": offerings.bearer}
	if offerings.goose_at(p):   # locked in his arms: part of the goose-man, which glows and answers as a whole
		return {"type": "bearer", "rect": _bearer_rect}
	if bulls.plumes_object.locked_in_place and bulls.plumes_object.contains_point(p):
		return {"type": "plumes_locked", "id": "plumes"}
	var off := offerings.pick(p)
	if off != "":
		return {"type": "piece", "id": off}
	if offerings.placed_at(p) != "":   # locked in place: part of the whole table, which glows and answers as a whole
		_table.rect = _hot_rect(_table.id)
		return {"type": "hot", "spot": _table, "rect": _table.rect}
	var w := ending.worn_at(p)
	if w != "":
		return {"type": "worn", "id": w}
	var e := ending.pick(p)
	if e != "":
		return {"type": "ending", "id": e}
	var m := mouth.pick(p)
	if m != "":
		return {"type": "mouth", "id": m}
	if not water.active and water.on_jar(p):   # from along the scroll: step up to the water
		return {"type": "water"}
	if _descriptions.hit($Figures/goose_man, p):
		return {"type": "bearer", "rect": _bearer_rect}
	for id in slot:
		var piece: String = slot[id]
		if piece != "" and _pieces[piece].visible and _descriptions.sprite_bounds(_pieces[piece]).has_point(p):
			return {"type": "slot", "id": id, "rect": _descriptions.sprite_bounds(_pieces[piece])}
	for id in SLOTS:
		var r := _slot_hit_rect(id)
		if r.has_point(p):
			return {"type": "slot", "id": id, "rect": r}
	if mouth.done() and mouth.words_rect().has_point(p):
		return {"type": "caption", "id": "mouth_words", "spell": 15, "rect": mouth.words_rect()}
	for h in hotspots:
		h.rect = _hot_rect(h.id)
		if _hot_hit(h.id, p):
			return {"type": "hot", "spot": h, "rect": h.rect}
	for c in CAPTIONS:
		var r := _descriptions.box(c.id)
		if r.has_point(p):
			return {"type": "caption", "id": c.id, "spell": c.spell, "rect": r}
	return {}


# ---------------------------------------------------------------- hover glow

## What is under the pointer glows (glow.gdshader), and the pointer becomes a hand.
func _set_hover(h: Dictionary) -> void:
	if h == _hover:
		return
	_hover = h
	for g in _glows:
		if is_instance_valid(g):
			var t := (g as Node).create_tween()
			UI.glow_step(t, g, (g.material as ShaderMaterial).get_shader_parameter("strength"), 0.0, UI.HOVER_FADE)
			t.tween_callback(g.queue_free)
	_glows.clear()
	for target in _glow_targets(h):
		if is_instance_valid(_adze_glow) and target == _adze_glow.get_parent():   # the priest's glow on the adze becomes the hover's: no second glow
			_adze_glow_tween.kill()
			UI.glow_step(_adze_glow.create_tween(), _adze_glow, (_adze_glow.material as ShaderMaterial).get_shader_parameter("strength"), 1.0, UI.HOVER_FADE)
			_glows.append(_adze_glow)
			_adze_glow = null
			_adze_glow_tween = null
			_adze_glow_x = NAN
			continue
		var g := _glow(target)
		UI.glow_step(g.create_tween(), g, 0.0, 1.0, UI.HOVER_FADE)
		_glows.append(g)
	overlay.queue_redraw()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if h else Input.CURSOR_ARROW)


## What glows for a pick: drawings that are sprites, or the strip under a figure's rect.
func _glow_targets(h: Dictionary) -> Array:
	match h.get("type", ""):
		"piece":
			var sp := offerings.sprite_of(h.id)
			return [sp] if sp else []
		"worn":
			return [ending.sprite_of(h.id)]
		"worn_adze":
			return [mouth.adze_object.sprite]
		"bearer_loaf":
			return [offerings._bearer_sprite]
		"plumes_locked":
			return [bulls.plumes_sprite()]
		"ending":   # a hidden piece glows; the empty place glows with what already stands there
			if h.id != "place":
				return [ending.sprite_of(h.id)]
			return [ending.place_rect()] + ending.placed.keys().map(func(nm): return ending.sprite_of(nm))
		"bearer":
			return [_bearer_rect] + offerings.bearer_sprites()
		"water":   # his forearm and jar
			return [water.arm_sprite(), water.other_arm_sprite()]
		"mouth":
			return [mouth.glow_target(h.id)]
		"bull":
			return [bulls.calf_sprite() if h.id == "calf" else bulls.plumes_sprite()]
		"caption":
			return [h.rect]
		"std":     # with the standard-bearers: only the bearer under the pointer
			return [_pieces[slot[h.id]]]
		"slot":
			var out: Array = []
			for id in POLES:
				if slot[id] != "" and _pieces[slot[id]].visible:   # each bearer is a drawing of his own: no strip behind him to glow
					out.append(_pieces[slot[id]])
			return out
		"hot":
			match h.spot.id:   # the bulls: sprites now (the sacrifice, in the strip, with the plumes while they sit on it)
				"calf":
					return [bulls.calf_sprite()]
				"plumed_ox":
					return [bulls.ox_sprite()] + ([bulls.plumes_sprite()] if bulls.crowned() else [])
				"sacrifice":
					return [_inspection_sprites[h.spot.id]] + ([] if bulls.crowned() else [bulls.plumes_sprite()])
			if HAUL_GLOW.has(h.spot.id):
				return _haul_sprites(h.spot.id).filter(func(sp): return sp.is_visible_in_tree())
			if h.spot == _table and solved.t3:   # rebuilt: the whole table glows, its offerings with it
				return [_inspection_sprites[h.spot.id]] + offerings.placed_sprites()
			if h.spot.id == "anubis_and_the_mummy":   # a sprite over the strip: glow it, adze in hand or not
				return [mouth.glow_target("mummy")]
			if h.spot.id == "offering_stand":   # part for whole: the stand glows with all on it
				return [_inspection_sprites[h.spot.id]] + mouth.on_stand()
			if h.spot.id in SLEDGE_PARTS:   # its own part of the sledge's drawing
				var sprite := haul.sprite_of("haul_sledge")
				var r: Rect2 = _hot_rect(h.spot.id)
				return [{"sprite": sprite, "region": sprite.global_transform.affine_inverse() * r}]
			if h.spot.id == "priest_with_jar":   # he is a sprite now, his arm with him
				return [water.priest_sprite(), water.arm_sprite(), water.other_arm_sprite()]
			if _inspection_sprites.has(h.spot.id):   # the drawings the scene keeps in one node share the entry and glow together
				return _static_figures(h.spot.id)
			return [h.spot.rect]
	return []


## A glow behind a sprite's drawing; behind the strip's drawing inside a rect; or behind part of a
## sprite's drawing ({sprite, region}). Its strength starts at 0.
func _glow(target, level := GLOW) -> Sprite2D:
	var g: Sprite2D
	if target is Dictionary:
		g = UI.part_glow(target.sprite, target.region, level)
	elif target is Rect2:
		var r: Rect2 = target
		if r.position.y < CAPTION_LINE and r.end.y > CAPTION_LINE:   # a figure: not the frame line above it
			r = Rect2(r.position.x, CAPTION_LINE, r.size.x, r.end.y - CAPTION_LINE)
		# Static figures are separate scene sprites; use their flat reference for region glows.
		if _illustration_pixels == null:
			_illustration_pixels = WebScrollTexture.load_source(ILLUSTRATION)
		var texture := WebScrollTexture.region(ILLUSTRATION, r, _illustration_pixels)
		g = UI.part_glow($Strip, r, level, texture)
	else:
		g = UI.sprite_glow(target as Sprite2D, level)
	return g


## A task done: what it set right glows pale green for a moment (targets as for _glow).
func _success(targets: Array) -> void:
	hud.flash_success()
	for target in targets:
		UI.flash_glow(_glow(target, UI.Glow.SUCCESS))


## The drawings a click on figure `id` means: those it glows as (_glow_targets), else (and while
## _ready sets up the games) its sprites in the scene.
func _hot_sprites(id: String) -> Array:
	if HAUL_GLOW.has(id) and haul:
		return _haul_sprites(id)
	match id:
		"calf" when bulls: return [bulls.calf_sprite()]
		"plumed_ox" when bulls: return [bulls.ox_sprite()]
		"priest_with_jar" when water: return [water.priest_sprite(), water.arm_sprite(), water.other_arm_sprite()]
	return _figure_sprites.get(id, [])


## The drawings of a figure of the hauling. The ox-driver and his ox are one entry: they glow, and take the rope, together.
func _haul_sprites(id: String) -> Array:
	var sprites: Array = HAUL_GLOW[id].map(func(nm): return haul.sprite_of(nm))
	if id == "ox_driver":
		sprites.append(_pieces.ox)
	return sprites.filter(func(sp): return sp != null)


## Is `p` on figure `id`: inside its drawings' filled outlines (descriptions.gd `hit`), or in its
## box for the sledge parts.
func _hot_hit(id: String, p: Vector2) -> bool:
	if id in SLEDGE_PARTS:
		return _hot_rect(id).has_point(p)
	return _hot_sprites(id).any(func(sp): return _descriptions.hit(sp, p))


## Where figure `id` is now: its drawings' bounds (the sledge parts: their box, moving with it).
## A figure's place on the scroll (the middle of its drawing), which orders the Journal's icons; NAN if it has no drawing.
func _hot_x(id: String) -> float:
	var rect := _hot_rect(id)
	return rect.get_center().x if rect.has_area() else NAN


func _hot_rect(id: String) -> Rect2:
	if id in SLEDGE_PARTS:
		return $Pieces/Hauling/sledge/Sprite.global_transform * _sledge_boxes[id]
	var rect := Rect2()
	for sp in _hot_sprites(id):
		var bounds := _descriptions.sprite_bounds(sp)
		rect = bounds if not rect.has_area() else rect.merge(bounds)
	return rect


func _slot_hit_rect(id: String) -> Rect2:
	var bounds := _descriptions.box(id)
	if slot.get(id, "") != "":
		bounds = bounds.merge(_descriptions.sprite_bounds(_pieces[slot[id]]))
	return bounds


# ---------------------------------------------------------------- movement

## The whole scroll is open to walk.
func min_x() -> float:
	return 60.0 * unit


func max_x() -> float:
	return level.width - 60.0 * unit


## Walk toward x and run `then` on arrival.
func walk_then(x: float, then := Callable()) -> void:
	avatar.min_x = min_x()
	avatar.max_x = max_x()
	avatar.walk_to(clampf(x, avatar.min_x, avatar.max_x), func():
		if then.is_valid():
			then.call(), x)


# ---------------------------------------------------------------- the three bulls

## Stand at the nearer end of the three bulls while the camera holds the whole scene.
## `h` is the figure clicked, recorded on arrival.
func enter_bulls(h := {}) -> void:
	if bulls.active or bulls.done:
		return
	_set_hover({})
	walk_then(bulls.stand_x(avatar.position.x), func():
		if not h.is_empty():
			_add_journal(h)
		avatar.stop()
		avatar.facing = 1 if avatar.position.x < (bulls.view().x + bulls.view().y) / 2.0 else -1
		bulls.enter())


func leave_bulls() -> void:
	if not bulls.active:
		return
	bulls.leave()
	_set_hover({})


## Each animal can be inspected; calf and plumes still use the same drag controls.
func _bull_subject_at(p: Vector2) -> String:
	if bulls.pick(p) == "plumes":
		return "plumed_ox" if bulls.crowned() else "sacrifice"
	for id in BULL_FIGURES:
		if _hot_hit(id, p):
			return id
	return ""


func _bulls_press(p: Vector2) -> void:
	if bulls.plumes_object.locked_in_place and bulls.plumes_object.contains_point(p):
		TRACE.click("plumed_ox", "figure")
		bulls.plumes_object.request_description()
		return
	var b := bulls.pick(p)
	var subject := _bull_subject_at(p)
	if b != "":
		TRACE.click(b, "piece", true)
	elif subject != "":
		TRACE.click(subject, "figure")
	if subject != "":
		var h: Dictionary = hotspots.filter(func(spot): return spot.id == subject)[0]
		h.rect = _hot_rect(subject)
		var content := _descriptions.line(subject, _description_variant(subject))
		TRACE.description(subject)
		say_game(content.speaker, content.text, bulls.plumes_object if b == "plumes" else null)
		_add_journal(h)
	if b != "":
		bulls.press(b, p)
		_set_hover({})


func _bulls_input(event: InputEvent) -> void:
	var p := get_global_mouse_position()
	if event is InputEventMouseMotion:
		if bulls.held != "":
			bulls.drag(p)
		else:
			var b := bulls.pick(p)
			var subject := _bull_subject_at(p)
			if b != "":
				_set_hover({"type": "bull", "id": b})
			elif subject != "":
				var h: Dictionary = hotspots.filter(func(spot): return spot.id == subject)[0]
				_set_hover({"type": "hot", "spot": h})
			else:
				_set_hover({})
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		if event.pressed:
			_bulls_press(p)
		elif bulls.held != "":
			bulls.release(p)


# ---------------------------------------------------------------- the offering table scene

## Step up to the offering table: you stand just behind the lector and the camera holds on the
## table, from the man with the jar to the goose-bearer. Ask again for an offering clue.
func enter_table(ask := false) -> void:
	if solved.t3 and solved.t4:   # the table and the goose both done
		return
	if in_table:
		if ask:
			record(_reader)
		return
	_set_hover({})
	walk_then(level.table.stand, func():
		_table_now()
		if ask:
			_add_journal(_reader)
			if solved.t3:
				record(_reader))


func _table_now() -> void:
	TRACE.attempt_open("procession.offerings")
	TRACE.attempt_live("procession.offerings")
	in_table = true
	avatar.stop()
	avatar.facing = -1
	_set_hover({"type": "hot", "spot": _reader, "rect": _reader.rect})
	if not solved.t3:
		_instruct_game("Lector priest", PUZZLES.text("procession.offerings", "instructions"), func(): return in_table and not solved.t3)


## Step away from the table (Esc, or walking off): what you hold goes back; nothing is lost.
func leave_table() -> void:
	if not in_table:
		return
	if offerings.holding() != "":
		offerings.put_back()
	TRACE.attempt_end("quit", {"reason": "left_after_table_complete" if offerings.complete() else "left"}, "procession.offerings")
	_drag_from = Vector2.INF
	in_table = false
	_set_hover({})


## At the table: press-drag-release a piece to set it down: in its place, in the band above, back to the
## goose-bearer, or onto the floor.
## While rebuilding, the table itself is not something to point at.
func _table_pick(p: Vector2) -> Dictionary:
	var h := _pick(p)
	return {} if h.get("spot", {}) == _table and not solved.t3 else h


func _table_input(event: InputEvent) -> void:
	var p := get_global_mouse_position()
	if event is InputEventMouseMotion:
		if _snap_offering(p):
			_drag_from = Vector2.INF
		_set_hover(_table_pick(p))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var h := _table_pick(p)
			if h.get("type") == "hot" and h.spot == _reader:
				_trace_hot_click(_reader, not solved.t3)
				record(_reader)
				return
			if offerings.holding() != "":
				return
			match h.get("type", ""):
				"piece":
					TRACE.click(h.id, "piece", held == "")
					_take_offering(h.id)
				"bearer_loaf":
					TRACE.click(h.id, "piece", held == "")
					_act_bearer()
				"bearer":
					TRACE.click("goose_man", "figure")
					_describe_bearer()
				"hot":
					_trace_hot_click(h.spot)
					record(h.spot)
			if offerings.holding() != "":
				_drag_from = event.position
				if h.get("type") != "bearer_loaf":
					offerings.objects[offerings.holding()].request_description()
				_set_hover({})
		else:
			if offerings.holding() != "":
				_table_drop(p)
			_drag_from = Vector2.INF


## A carried piece that reaches its place goes in without letting go: a table piece, or the goose
## in the bearer's arms (with the bearer's own words).
func _snap_offering(p: Vector2) -> bool:
	if offerings.snap_held(p):
		return true
	if offerings.goose_in_reach(p):
		_act_bearer()
		return true
	return false


func _table_drop(p: Vector2) -> void:
	_drag_from = Vector2.INF
	if offerings.goose_in_reach(p) or _descriptions.hit($Figures/goose_man, p):
		_act_bearer()
	elif offerings.in_header(p):
		offerings.park(p)
	else:
		_drop_offering(p)


# ---------------------------------------------------------------- the water

## Step up to the water: you stand behind the priest and the camera holds on the scene, from the
## stela's edge to his back. `h` is the figure clicked, recorded on arrival.
func enter_water(h := {}) -> void:
	if water.active or water.done:
		return
	_set_hover({})
	walk_then(water.stand_x(), func():
		if not h.is_empty():
			_add_journal(h)
		_water_now())


func _water_now() -> void:
	avatar.stop()
	avatar.facing = -1
	water.enter()


## Step away from the water (Esc, or walking off): you let go of the jar.
func leave_water() -> void:
	if not water.active:
		return
	water.leave()
	_set_hover({})


## At the water: press on the jar to take hold of it, drag to tip it, let go to let it rise.
## At the water: hold Space to lift the priest's drooping arm.
func _water_input(event: InputEvent) -> void:
	var p := get_global_mouse_position()
	if MINIGAME_VIEW.is_begin(event):
		water.begin()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.keycode == KEY_SPACE and not event.echo:
		if event.pressed and not water.waiting:
			TRACE.action("procession.water", "lift")
		water.raising = event.pressed and not water.waiting
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_set_hover(_pick(p))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var h := _pick(p)
		if h.get("type", "") == "hot":
			_trace_hot_click(h.spot)
			record(h.spot)


# ---------------------------------------------------------------- puzzle rules

func _take_offering(id: String) -> void:
	if held != "":
		_say_hands_full()
		return
	if offerings.holding() != "":
		var item := offerings.held_name()
		if not item.is_empty():
			say_game("Scribe", PUZZLES.message("interaction.already_carrying") % item)
		return
	offerings.take(id)


func _drop_offering(p: Vector2) -> void:
	match offerings.drop_at(p):
		"toppled":
			_tell_once("support", PUZZLES.text("procession.offerings", "feedback", "missing_support"))


## His arms full of the goose (the puzzle done, and as drawn in View mode) he is read from the registry; otherwise puzzles.json.
func _describe_bearer() -> void:
	if offerings.bearer == "goose":
		_descriptions.show("goose_bearer", hud)
		return
	say_game("Goose-bearer", PUZZLES.text("procession.goose", "feedback", "holding_loaf" if offerings.bearer != "" else "instructions_empty"))


func _act_bearer() -> void:
	if held != "" and offerings.holding() == "":
		say_game("Scribe", PUZZLES.text("procession.goose", "feedback", "wrong_item") % _cap(NAMES[held]))
		return
	match offerings.bearer_act():
		"took":
			say_game("Goose-bearer", PUZZLES.text("procession.goose", "instructions"))
		"gave":
			say_game("Goose-bearer", PUZZLES.text("procession.goose", "success"))
			goose_bearer.joy(offerings.objects.goose.sprite)
		"swapped":
			say_game("Goose-bearer", PUZZLES.text("procession.goose", "feedback", "success_swapped"))
			goose_bearer.joy(offerings.objects.goose.sprite)
		"wrong":
			Sound.play("object.refused")
			offerings.reject_held()
		"empty":
			say_game("Scribe", PUZZLES.text("procession.goose", "feedback", "instructions_empty"))
		"has_goose":
			_descriptions.show("goose_bearer", hud)


func _on_offerings_changed() -> void:
	_check()
	_render()


## In order, a standard clicked still reads its own entry.
func _describe_standard(id: String) -> void:
	if slot[id] == "":
		say_game("Standard-bearers", PUZZLES.text("procession.standards", "success"))
	else:
		standard_objects[slot[id]].request_description()


func enter_standards() -> void:
	var bounds := _slot_hit_rect(POLES[0])
	for id in POLES:
		bounds = bounds.merge(_slot_hit_rect(id))
	var left := bounds.position.x - 80.0 * unit
	var right := bounds.end.x + 80.0 * unit
	var stand := left if absf(avatar.position.x - left) < absf(avatar.position.x - right) else right
	walk_then(stand, func():
		avatar.stop()
		avatar.facing = 1 if stand == left else -1
		_standards_view = Vector2(left - 60.0 * unit, right + 60.0 * unit)
		_open_standards())


## Standing by the bearers: the standards game opens, its view held.
func _open_standards() -> void:
	TRACE.attempt_open("procession.standards")
	TRACE.attempt_live("procession.standards")
	in_standards = true
	_standards_stuck_time = 0.0
	_standards_stuck_fails = 0
	_standards_stuck_said = false
	_instruct_game("Standard-bearers", PUZZLES.text("procession.standards", "instructions"), func(): return in_standards and not solved.t2)


func leave_standards() -> void:
	if held != "":
		TRACE.drag_finish(held, get_global_mouse_position(), held_from, "restored", true)
	TRACE.attempt_end("quit", {}, "procession.standards")
	put_back()
	in_standards = false
	_set_hover({})


func act_slot(id: String) -> void:
	var s: Dictionary = SLOTS[id]
	var here: String = slot[id]
	if solved.t2:   # in order: they stay so
		say_game("Standard-bearers", PUZZLES.text("procession.standards", "success"))
		return
	if held == "":
		if here == "":
			return
		held = here
		held_from = id
		slot[id] = ""
		standard_objects[held].hold(Transform2D(0.0, -_standard_grab))
	else:
		if kind_of(held) != s.kind:
			Sound.play("fail")
			return
		slot[id] = held
		if here != "" and held_from != "":   # the one there goes where yours came from
			slot[held_from] = here
		if _god(held) == _god(s.home):   # no glow of its own: the standards glow only once all are in order
			_standards_stuck_fails = 0
		else:
			_standards_stuck_fails += 1
		held = ""
		held_from = ""
	_check()
	_render()
	_update_standards_stuck(0.0)


## With the standard-bearers: drag a bearer. Press on him to take him up; let go over any place in the line to
## set him there (he swaps with the one there), anywhere else and he goes back.
func _standards_input(event: InputEvent) -> void:
	var p := get_global_mouse_position()
	if event is InputEventMouseMotion:
		_set_hover(_standard_at(p) if held == "" else {})
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		if event.pressed:
			var h := _standard_at(p)
			if held == "" and not h.is_empty():
				TRACE.click(slot[h.id], "piece", not solved.t2)
				if solved.t2:   # in order they stay where they are: the click reads the standard, as on the scroll
					_describe_standard(h.id)
				else:
					_standard_grab = p - _pieces[slot[h.id]].position
					act_slot(h.id)
					if held != "":
						TRACE.drag_start(held, p)
						standard_objects[held].request_description()
				_set_hover({})
		elif held != "":
			_drop_standard(p)


## The standard-bearer (his drawing, with his standard) under the pointer.
func _standard_at(p: Vector2) -> Dictionary:
	for id in POLES:
		if slot[id] != "":
			var r := _descriptions.sprite_bounds(_pieces[slot[id]])
			if r.has_point(p):
				return {"type": "std", "id": id, "rect": r}
	return {}


## The place in the line under `p` (where a bearer can be set down): his whole column, or "".
func _pole_at(p: Vector2) -> String:
	for id in POLES:
		var home: Rect2 = sprite_rects[SLOTS[id].home]
		if _descriptions.box(id).has_point(p) \
				or Rect2(home.position.x - 30.0 * unit, home.position.y - 50.0 * unit, home.size.x + 60.0 * unit, home.size.y + 100.0 * unit).has_point(p):
			return id
	return ""


func _drop_standard(p: Vector2) -> void:
	var piece := held
	var id := _pole_at(p)
	if id == "" or id == held_from:
		Sound.play("object.refused")
		put_back(true)
		TRACE.drag_finish(piece, p, id, "restored")
	else:
		TRACE.drag_finish(piece, p, id, "placed")
		act_slot(id)


## Where a standard-bearer's pole stands across his drawing (sprite px): the middle of the columns that hold the most
## ink, which is the pole from his hands up to the stub under his standard. A bearer set in another place stands
## with his pole where that place's own bearer has his, and keeps the height he is drawn at (his feet on the floor).
func _pole_x(piece: String) -> float:
	if not _pole_xs.has(piece):
		var img: Image = _pieces[piece].texture.get_image()
		var counts: Array = []
		for x in img.get_width():
			var n := 0
			for y in img.get_height():
				n += 1 if img.get_pixel(x, y).a > 0.24 else 0
			counts.append(n)
		var most: int = counts.max()
		var first: int = counts.find(most)
		var last := first
		while first > 0 and counts[first - 1] >= 0.9 * most:
			first -= 1
		while last < counts.size() - 1 and counts[last + 1] >= 0.9 * most:
			last += 1
		_pole_xs[piece] = (first + last) / 2.0 + 0.5
	return _pole_xs[piece]


## Which god a standard shows (the two falcons are the same god).
func _god(piece: String) -> String:
	return SAME.get(piece, piece)


func kind_of(_piece: String) -> String:
	return "std"


## At the hauling: take up the rope (and record the figure clicked).
func take_rope(h: Dictionary) -> void:
	_add_journal(h)
	_set_hover({})
	avatar.stop()
	avatar.position.x = HAUL_STAND_X
	avatar.set_process(false)   # you stand on the rope in the hauler's place (see _process)
	avatar.facing = -1
	avatar.sprite.flip_h = false
	_hauling = true
	haul.start()
	var hauler: CanvasItem = haul.sprite_of("haul_hauler")   # you fade into his pose
	if haul.instant:
		avatar.modulate.a = 0.0
		mouth.adze_object.sprite.modulate.a = 0.0
		return
	hauler.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(avatar, "modulate:a", 0.0, INTO_POSE)
	t.parallel().tween_property(mouth.adze_object.sprite, "modulate:a", 0.0, INTO_POSE)   # a worn adze goes with you
	t.parallel().tween_property(hauler, "modulate:a", 1.0, INTO_POSE)


## A stand piece dragged onto Ra: he points out the stand's foundation, as when clicked.
func _drag_over_ra(p: Vector2) -> void:
	var over := _hot_hit("ra_enthroned", p)
	if over and not _over_ra:
		ending.show_base_clue()
	_over_ra = over


## Release a dragged stand piece at its valid place; an invalid drop or Esc returns it to you.
func _stand_piece_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		TRACE.drag_finish(ending.held, get_global_mouse_position(), "avatar", "restored", true)
		ending.unhold()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_drag_over_ra(get_global_mouse_position())
		ending.snap_held(get_global_mouse_position())
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_drop_stand_piece(get_global_mouse_position())


func _drop_stand_piece(point: Vector2) -> void:
	var piece: String = ending.held
	if ending.place_rect().has_point(point):
		var result: String = ending.set_down()
		if result == "unsupported":
			Sound.play("object.refused")
		TRACE.drag_finish(piece, point, "offering_stand", result)
	else:
		Sound.play("object.refused")
		ending.unhold()
		TRACE.drag_finish(piece, point, "avatar", "restored")


## Off the rope (let go, or the sledge is home): you fade back in and walk again.
func _off_rope() -> void:
	_hauling = false
	avatar.position.x = HAUL_STAND_X
	avatar.rotation = 0.0
	avatar.set_process(true)
	if haul.instant:
		avatar.modulate.a = 1.0
		mouth.adze_object.sprite.modulate.a = 1.0
	else:
		create_tween().tween_property(avatar, "modulate:a", 1.0, INTO_POSE)
		create_tween().tween_property(mouth.adze_object.sprite, "modulate:a", 1.0, INTO_POSE)


## A piece of the offering stand: take it from where it lies hidden (it goes onto you), or set
## what you have at its place before Ra.
func act_ending(id: String) -> void:
	if id == "place":
		if ending.held != "":
			ending.set_down()
		else:
			_describe_object("stand", "stand", ending.objects["stand"])
	elif not ending.imprint_shown:   # not before the stela shows what they are for
		say_game(EndingStand.TAGS[id], PUZZLES.text("procession.offering_stand", "feedback", "not_ready_to_collect"))
	elif _hands_full():
		_say_hands_full()
	else:
		ending.take(id)
	_set_hover({})


## `quiet`: no word said (a dragged standard let go away from the poles goes back without comment).
func put_back(quiet := false) -> void:
	if ending.held != "":
		ending.unhold()
		return
	if mouth.carrying() != "":
		mouth.put_back()
		say_game("Scribe", PUZZLES.message("interaction.put_back") % ("the adze" if mouth.phase == OpeningMouth.Phase.START else "the words"))
		return
	if held == "":
		return
	if held_from != "" and slot[held_from] == "":
		slot[held_from] = held
		if not quiet:
			say_game("Scribe", PUZZLES.message("interaction.put_back") % NAMES[held])
	else:
		return
	held = ""
	held_from = ""
	_check()
	_render()


## Every rite but the stand before Ra: hauling, standards, table, goose, water, mouth and bulls.
func rites_done() -> bool:
	return solved.t1 and solved.t2 and solved.t3 and solved.t4 and solved.t5 and solved.t6 and solved.t8


## Something is in your hands: a standard, an offering, the adze, the words or a piece of the stand.
func _hands_full() -> bool:
	return held != "" or offerings.holding() != "" or mouth.carrying() != "" or ending.held != ""


## The Opening of the Mouth: take the adze, touch it to the mummy, take the words it speaks, and
## set them at their imprint over Ra.
func _mouth_stand_x() -> float:
	return $Pieces/OpeningMouth/StandPosition.global_position.x


## Clear the mummy's face before entering the close view.
func enter_mouth() -> void:
	walk_then(_mouth_stand_x(), func():
		avatar.stop()
		avatar.facing = -1
		mouth.touch())


func act_mouth(id: String, p := Vector2.INF) -> void:
	match id:
		"adze", "words":
			if _hands_full():
				_say_hands_full()
				return
			if id == "adze":
				walk_then(avatar.reach(mouth.back_rect()), mouth.take_adze)
			else:
				walk_then(avatar.reach(mouth.words_rect()), func():
					mouth.take_words()
					mouth.words_object.request_description())
		"mummy":   # with the adze in hand: go to the mummy and carve
			if mouth.carrying() == "adze":
				enter_mouth()
			else:
				_show_entry("anubis_and_the_mummy", _description_variant("anubis_and_the_mummy"))
		"home":
			walk_then(avatar.reach(mouth.home_rect()), mouth.place_words)
		"back":     # where the adze or the words were taken from: they go back there
			walk_then(avatar.reach(mouth.back_rect()), put_back)
	_set_hover({})


func _check() -> void:
	if Scroll.viewing:
		return
	var was := solved.duplicate()
	solved.t1 = haul.done
	solved.t2 = POLES.all(func(p): return _god(slot[p]) == _god(SLOTS[p].home))
	solved.t3 = offerings.complete()
	solved.t4 = offerings.goose_returned()
	solved.t5 = water.done
	solved.t6 = mouth.done()
	solved.t7 = ending.complete()
	solved.t8 = bulls.done
	var puzzles := ["haul", "standards", "offerings", "goose", "water", "opening_mouth", "offering_stand", "bulls"]
	for i in puzzles.size():
		var key := "t%d" % (i + 1)
		if solved[key] and not was[key]:
			TRACE.event("rite_complete", {"puzzle": "procession." + puzzles[i]})
	if solved.t2 and not was.t2:
		TRACE.attempt_end("win", {}, "procession.standards")
	if solved.t3 and solved.t4 and not (was.t3 and was.t4):
		TRACE.attempt_end("win", {}, "procession.offerings")
	var rites := rites_done()
	var were: bool = was.t1 and was.t2 and was.t3 and was.t4 and was.t5 and was.t6 and was.t8
	if solved.t1 and not was.t1:
		say_game("Ox-driver", PUZZLES.text("procession.haul", "success"))
		var o: Dictionary = level.sprites.ox
		var sl: Dictionary = level.sprites.haul_sledge
		_kick_dust(Rect2(o.x, 0, sl.x + sl.w - o.x, 0))
		_success([_pieces.ox] + ["haul_sledge", "haul_rope", "haul_hauler", "haul_driver", "haul_driver_arm"].map(haul.sprite_of))
		_off_rope()
	if solved.t2 and not was.t2:
		say_game("Standard-bearers", PUZZLES.text("procession.standards", "success"))
		_success(POLES.map(func(p): return _pieces[slot[p]]))
	if solved.t3 and not was.t3:
		say_game("Lector priest", PUZZLES.text("procession.offerings", "success"))
		_success([_table.rect] + offerings.placed_sprites())
	if solved.t4 and not was.t4:
		_success(offerings.bearer_sprites())
	if solved.t5 and not was.t5:
		_success([water.priest_sprite(), water.arm_sprite(), water.other_arm_sprite(), water.stream_sprite()])
	if solved.t6 and not was.t6:   # the words read out, as a caption reads when clicked
		TRACE.description("mouth_words")
		say_game("Scribe", '%s "%s"' % [PUZZLES.text("procession.opening_mouth", "success"), _descriptions.text("mouth_words")])
		_success([mouth.glow_target("words"), mouth.glow_target("adze"), mouth.glow_target("mummy")])
	if solved.t8 and not was.t8:
		_success([bulls.calf_sprite(), bulls.ox_sprite(), bulls.plumes_sprite()])
	if solved.t7 and not was.t7:
		_success(EndingStand.PIECES.map(ending.sprite_of))
	if rites and not were:
		ending.show_imprint()     # the stela only shows the stand once everything else is right
	if rites and not were and not solved.t7:
		var after := _generation
		get_tree().create_timer(1.6, false).timeout.connect(func():
			if after == _generation:
				say_game("Scribe", _stela_news()))
	if solved.values().all(func(v): return v) and not was.values().all(func(v): return v):
		var generation := _generation
		get_tree().create_timer(1.2, false).timeout.connect(func():
			if generation == _generation:
				finish())


## The stand's imprint has come up on the stela: say so if it is in view (or very close), else
## only which way something changed.
func _stela_news() -> String:
	var stela := _hot_rect("stela")
	if SCROLL_CAMERA.visible_rect(camera, get_viewport_rect().size).grow(100.0 * unit).intersects(stela):
		return PUZZLES.message("procession.stela_glows")
	return PUZZLES.message("procession.stela_far") % ("left" if stela.get_center().x < avatar.position.x else "right")


## Clicking a figure: record it in the journal, and run the figures that do something.
func record(h: Dictionary) -> void:
	if h.id == "ra_enthroned":
		ending.show_base_clue()
	if h == _lector:  # describe him as he reads out the signs; stand before him, facing him
		_descriptions.remember(h.id, hud, journal, null, _description_variant(h.id), false, _hot_x(h.id))
		TRACE.description(h.id)
		say_game(h.label, _descriptions.text(h.id) + " " + PUZZLES.text("procession.standards", "feedback", "speaking"))
		avatar.facing = 1
		Sound.play("procession.standards.lector")
		recite(_recited)   # once every sign is spoken, the order goes into the journal
		return
	if h == _table and solved.t3:
		say_game("Scribe", PUZZLES.text("procession.offerings", "success"))
		return
	if h == _reader and not solved.t3:  # he shows, in front of him, an offering that can go on now
		_add_journal(h)
		say_game("Lector priest", PUZZLES.text("procession.offerings", "feedback", "speaking"))
		Sound.play("procession.offerings.lector")
		offerings.speak()
		return
	if h.id == "offering_stand" and _stand_unused():   # asks the question while the adze has not yet carved the mouth
		_add_journal(h)
		TRACE.description(h.id)
		say_game(_descriptions.line(h.id).speaker, _stand_text())
		return
	_inspect(h.id)
	if h.id == "priest_with_arm_censer":
		_show_adze_for_priest()


## The priest with the arm censer points at the ritual implements: while the adze still lies on the stand
## (not taken, not carved), it glows with the hover glow for the lector's speaking time, as if the pointer were on it.
func _show_adze_for_priest() -> void:
	var adze: Sprite2D = mouth.glow_target("adze")
	if mouth.phase != OpeningMouth.Phase.START or _glows.any(func(g): return g.get_parent() == adze):
		return
	_end_adze_glow()
	_adze_glow = _glow(adze)
	_adze_glow_x = avatar.position.x
	_adze_glow_tween = _adze_glow.create_tween()
	UI.glow_step(_adze_glow_tween, _adze_glow, 0.0, 1.0, UI.HOVER_FADE)
	_adze_glow_tween.tween_interval(OfferingTable.SPEAK_HOLD)
	UI.glow_step(_adze_glow_tween, _adze_glow, 1.0, 0.0, UI.HOVER_FADE)
	_adze_glow_tween.tween_callback(_end_adze_glow)


func _end_adze_glow() -> void:
	if _adze_glow_tween:
		_adze_glow_tween.kill()
	if is_instance_valid(_adze_glow):
		_adze_glow.queue_free()
	_adze_glow = null
	_adze_glow_tween = null
	_adze_glow_x = NAN


## The priest's glow on the adze ends when the Opening starts, a minigame view opens, or the avatar walks on.
func _check_adze_glow() -> void:
	if not is_instance_valid(_adze_glow):
		return
	if mouth.phase != OpeningMouth.Phase.START or mouth.active or avatar.position.x != _adze_glow_x or avatar.is_walking() \
			or bulls.active or in_table or water.active or in_standards or haul.active:
		_end_adze_glow()


## The stand of instruments has not been used yet: the mummy's mouth is not carved.
func _stand_unused() -> bool:
	return mouth.phase in [OpeningMouth.Phase.START, OpeningMouth.Phase.ADZE]


## The stand's description, with the question after it while it is unused.
func _stand_text() -> String:
	var text := _descriptions.text("offering_stand")
	return text + " " + PUZZLES.message("procession.stand_useful") if _stand_unused() else text


## The line that follows registry entry `id`'s description once its scene is restored ("" before, or for a figure that has
## none). The standards are all or nothing: the eight of them share the standards game. The bulls' three figures need both
## the plumes and the calf (solved.t8); the mummy shows its own line once the mouth is open (the words are back over Ra).
func _restored_line(id: String) -> String:
	if id.begins_with("emb_e"):
		return PUZZLES.text("procession.standards", "success") if solved.t2 else ""
	match id:
		"lector_priest":
			return PUZZLES.text("procession.offerings", "feedback", "restored") if solved.t3 else ""
		"priest_with_jar":
			return PUZZLES.text("procession.water", "feedback", "restored") if solved.t5 else ""
		"anubis_and_the_mummy":   # the mouth is open but the words are not yet back over Ra; then the Opening is complete
			if solved.t6:
				return PUZZLES.text("procession.opening_mouth", "feedback", "restored_mummy")
			if mouth.phase in [OpeningMouth.Phase.SPOKEN, OpeningMouth.Phase.WORDS]:
				return PUZZLES.text("procession.opening_mouth", "feedback", "spoken_mummy")
		"plumed_ox", "calf", "sacrifice":
			return PUZZLES.text("procession.bulls", "feedback", "restored") if solved.t8 else ""
	return ""


## A description, with its restored line after it (one space between) once its scene is restored; the description alone before.
func _with_restored(id: String, text: String) -> String:
	var line := _restored_line(id)
	return text if line == "" else text + " " + line


## Says registry entry `id`'s description (in `variant`) with its restored line, as the hud's message.
func _show_entry(id: String, variant := "default", item: MoveableObject = null) -> void:
	var content := _descriptions.line(id, variant)
	TRACE.description(id)
	hud.say(content.speaker, _with_restored(id, content.text), "default", hud.MESSAGE_SECONDS, item)


## Shows figure `id`'s description (with its restored line) and records it in the Journal, which keeps the plain description.
func _inspect(id: String) -> void:
	_show_entry(id, _description_variant(id))
	_descriptions.remember(id, hud, journal, null, _description_variant(id), false, _hot_x(id))


func _description_variant(id: String) -> String:
	match id:
		"anubis_and_the_mummy":
			return "unopened" if mouth.phase in [OpeningMouth.Phase.START, OpeningMouth.Phase.ADZE] else "default"
		"offering_table":
			return "default" if solved.t3 else "collapsed"
		"stela":
			return "default" if ending.imprint_shown else "blank"
		"offering_stand":   # once the Opening is complete its tools have done their work
			return "used" if solved.t6 else "default"
		"calf":
			return "settled" if bulls.calf_turned() else "unsettled"
		"sacrifice", "plumed_ox":
			return "default" if bulls.crowned() else "unresolved"
	return "default"


func _add_journal(h: Dictionary) -> void:
	if h == _lector:
		_hear_lector()
	_descriptions.remember(h.id, hud, journal, null, _description_variant(h.id), false, _hot_x(h.id))


## The standard-bearers' Journal card, saved the first time any of them is clicked.
func _journal_bearers() -> void:
	_bearers_seen = true
	_journal_standards()


## The plumed lector has read out the standards: the card (made now if it was not yet) shows them in his order.
func _hear_lector() -> void:
	_lector_heard = true
	_journal_standards()


## The card follows what the player knows: the bearers' wrong order (with the standards as they stand now) until the lector
## has been heard, then the right order; if the lector came first, only what he told.
func _journal_standards() -> void:
	var state := "mixed"
	if _lector_heard:
		state = "ordered" if _bearers_seen else "told"
	var meta: Dictionary = _descriptions.cards.standards
	var order: Array = POLES.map(func(pole: String) -> String: return slot[pole]) if state == "mixed" else []
	_descriptions.add_card("standards", hud, journal, null, meta.title, meta.states[state], meta.title, NAN, order)


## The saved drawings of registry entry `id`.
func _static_figures(id: String) -> Array:
	return _figure_sprites.get(id, []).filter(func(n): return n.has_meta("source_layer_id"))


## Everything is in order: you walk to the adorer's place before Ra and kneel there, and the light
## takes the scene (see ending.gd). For now the level then goes back to the menu.
func finish() -> void:
	if finished:
		return
	finished = true
	_set_hover({})
	_render()
	say_game("Lector priest", PUZZLES.message("procession.kneel"))
	avatar.keys = false
	avatar.set_process(true)
	walk_then(ending.kneel_x(), func():
		avatar.facing = -1
		ending.kneel(avatar))


func _ended() -> void:
	if not _testing:
		Scroll.finish("procession")


func _tell_once(key: String, text: String) -> void:
	if not _feedback.has(key):
		_feedback[key] = true
		say_game("Scribe", text)


func _say_hands_full() -> void:
	var item: String = NAMES.get(held, "")
	if offerings.holding() != "":
		item = offerings.held_name()
	if mouth.carrying() != "":
		item = "the adze" if mouth.carrying() == "adze" else "the words"
	if ending.held != "":
		item = ending.held_name()
	if not item.is_empty():
		say_game("Scribe", PUZZLES.message("interaction.hands_full") % item)


## A puzzle or phase with no hint says nothing.
func _show_hint(puzzle: String, phase := "", destination := "default") -> void:
	var line: String = _hints.find(puzzle, destination) if phase == "" else _hints.advance(puzzle, phase)
	if line != "":
		say("Hint", line)


func _stand_hint_phase() -> String:
	return "assemble" if EndingStand.PIECES.all(func(id): return id in ending.worn or ending.placed.has(id) or ending.held == id) else "collect"


func hint() -> void:
	if Scroll.viewing:
		say("Hint", PUZZLES.hint_message("view.hint"))
	elif mouth.active and not solved.t6:
		_show_hint("procession.opening_mouth", "carve")
	elif haul.active and not solved.t1:
		_show_hint("procession.haul", "pull")
	elif (in_standards or (held != "" and kind_of(held) == "std")) and not solved.t2:
		_show_hint("procession.standards", "sort")
	elif in_table and not solved.t4 and (offerings.holding() == "goose" or solved.t3):
		if offerings.holding() != "goose":     # holding the goose, the bearer is the only thing left and needs no hint
			_show_hint("procession.goose", "", "empty" if offerings.bearer == "" else "default")
	elif in_table and not solved.t3:
		_show_hint("procession.offerings", "build")
	elif bulls.active and not solved.t8:
		_show_hint("procession.bulls", "plumes" if bulls.calf_turned() else "calf")
	elif water.active and not solved.t5:
		_show_hint("procession.water", "pour")
	elif mouth.carrying() == "adze" and not solved.t6:
		_show_hint("procession.opening_mouth", "", "adze")
	elif not solved.t6 and mouth.phase in [OpeningMouth.Phase.SPOKEN, OpeningMouth.Phase.WORDS]:
		_show_hint("procession.opening_mouth", "words" if mouth.carrying() == "words" else "", "words")
	elif ending.imprint_shown and not solved.t7 and (not ending.worn.is_empty() or ending.held != "" or absf(avatar.position.x - ending.place_rect().get_center().x) <= 350.0 * unit):
		_show_hint("procession.offering_stand", _stand_hint_phase())
	else:
		# Find points to nearby unfinished work; otherwise retain the level's task order.
		var tasks := [
			{"id": "procession.haul", "done": solved.t1, "x": _authored.haul_driver.global_position.x},
			{"id": "procession.standards", "done": solved.t2, "x": (_slot_hit_rect("pole1").position.x + _slot_hit_rect("pole8").end.x) / 2.0},
			{"id": "procession.offerings", "done": solved.t3, "x": _table.rect.get_center().x},
			{"id": "procession.goose", "done": solved.t4, "x": _bearer_rect.get_center().x},
			{"id": "procession.water", "done": solved.t5, "x": water.priest_sprite().global_position.x},
			{"id": "procession.bulls", "done": solved.t8, "x": bulls.calf_sprite().global_position.x},
			{"id": "procession.opening_mouth", "done": solved.t6, "x": _authored.mouth_adze.global_position.x},
		]
		if ending.imprint_shown:
			tasks.append({"id": "procession.offering_stand", "done": solved.t7, "x": ending.place_rect().get_center().x})
		var first := ""
		var nearby := ""
		var distance := 450.0 * unit
		for task in tasks:
			if task.done:
				continue
			if first == "":
				first = task.id
			var gap: float = absf(avatar.position.x - task.x)
			if gap < distance:
				distance = gap
				nearby = task.id
		var chosen: String = nearby if nearby != "" else first
		if chosen == "":
			say("Hint", _hints.hint_message("procession.complete"))
		else:
			var destination := "default"
			if chosen == "procession.goose" and offerings.bearer == "":
				destination = "empty"
			_show_hint(chosen, "", destination)


func _cap(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


func _instruct_game(who: String, text: String, active: Callable) -> void:
	_last_said = text
	hud.say_instructions(who, text, "minigame", active)


func say_game(who: String, text: String, item: MoveableObject = null) -> void:
	_last_said = text
	hud.say(who, text, "minigame", hud.MESSAGE_SECONDS, item)


func say(who: String, text: String) -> void:
	_last_said = text
	hud.say(who, text)


# ---------------------------------------------------------------- per-frame

## The sprint reminder, once: after SPRINT_AFTER s of walking (stops between count) with no figure clicked, the screen goes
## dark with only him lit, until he sprints. Skipped if he has already sprinted; clicking blank papyrus is not a click.
func _update_sprint_reminder(delta: float) -> void:
	var moved := absf(avatar.position.x - _roam_x) > 0.01
	_roam_x = avatar.position.x
	if _sprint_dark:
		hud.set_focus_world([], avatar.sprite)
		if avatar.sprinted or finished or Scroll.viewing:
			_sprint_dark = false
			hud.release_focus()
			hud.end_instructions()
		elif hud._text != UI.plain(PUZZLES.message("procession.sprint")):   # nothing may take its line while the dark holds
			hud.say_instructions("Scribe", PUZZLES.message("procession.sprint"))
		return
	var free: bool = _focus == "" and _refocus.is_empty() and not finished and avatar.keys and not hud.is_blocking() \
		and not mouth.active and not in_standards and not in_table and not haul.held()
	if _sprint_reminded or avatar.sprinted or not Scroll.tutorial or Scroll.viewing or not free:
		return
	if moved:
		_roam += delta
	if _roam >= SPRINT_AFTER:
		_sprint_reminded = true
		_sprint_dark = true
		avatar.stop()   # a walk to a clicked figure ends here, so it can't arrive and replace the line
		hud.say_instructions("Scribe", PUZZLES.message("procession.sprint"))
		hud.focus()


## Stuck at the standards without having heard the lector up ahead: once a visit, after STANDARDS_STUCK_SECONDS in
## the view or STANDARDS_STUCK_FAILS standards in a row set on poles not their own, the scribe says there is more to do ahead.
func _update_standards_stuck(delta: float) -> void:
	if not in_standards or solved.t2 or _lector_heard or _standards_stuck_said:
		return
	if not hud.is_blocking():
		_standards_stuck_time += delta
	if _standards_stuck_time >= STANDARDS_STUCK_SECONDS or _standards_stuck_fails >= STANDARDS_STUCK_FAILS:
		_standards_stuck_said = true
		TRACE.event("automatic_assist", {"message": "procession.standards.stuck"})
		say_game("Scribe", PUZZLES.text("procession.standards", "feedback", "stuck"))


func _process(delta: float) -> void:
	_time += delta
	_check_adze_glow()
	MINIGAME_VIEW.track(self, bulls.active or in_table or water.active or in_standards or haul.active or mouth.active)
	avatar.min_x = min_x()
	avatar.max_x = max_x()
	if haul.held():     # you hold the rope where the hauler is drawn, leaning on the beat
		avatar.position.x = HAUL_STAND_X + haul.offset
	elif _hauling:      # let go: walk again
		_off_rope()

	for d in _dust:
		d.pos += d.vel * delta
		d.life -= delta
	_dust = _dust.filter(func(d): return d.life > 0.0)

	_update_camera(delta)
	_update_sprint_reminder(delta)
	_update_standards_stuck(delta)
	TRACE.explore(delta, avatar.position, _focus == "" and _refocus.is_empty() and not finished
		and avatar.keys and not hud.is_blocking())
	if held != "":
		standard_objects[held].move_held(get_global_mouse_position())
	hud.update_held("", null, camera.zoom.x)
	overlay.queue_redraw()


## Fit the scene's height into the space between the HUD bars; keep at least ~1000 px of
## scroll visible on narrow windows.
func _update_camera(delta: float) -> void:
	var focus := "mouth" if mouth.active else "table" if in_table else "water" if water.active else "standards" if in_standards else "haul" if haul.held() else "bulls" if bulls.active else ""
	if _camera_hold.get("focus", "") != focus:
		_camera_hold.clear()
	elif not _camera_hold.is_empty():
		camera.zoom = _camera_hold.zoom
		camera.position = _camera_hold.position
		return
	var vp := get_viewport_rect().size
	var top: float = hud.top_height()
	var bottom: float = hud.bottom_height()
	var fit := (vp.y - top - bottom - 10.0) / (SCROLL_CAMERA.view_height(level) - VIEW_TOP)
	var z := clampf(minf(fit, vp.x / (1000.0 * unit)), 0.4 / unit, 2.4 / unit)
	var target_x := avatar.position.x - vp.x / z * 0.05
	if in_table or water.active or in_standards or haul.held() or bulls.active:   # hold on the whole scene: the table, the water, the hauling, the bulls
		var v: Vector2 = _standards_view if in_standards else (water.view() if water.active else _haul_view() if haul.held() else bulls.view() if bulls.active else Vector2(level.table.view[0], level.table.view[1]))
		z = clampf(minf(fit, vp.x / (v.y - v.x + 2.0 * SCENE_MARGIN)), 0.2 / unit, 2.4 / unit)
		target_x = (v.x + v.y) / 2.0
	if mouth.active:
		var face := mouth.face_view()
		z = minf((vp.y - top - bottom - 20.0) / face.size.y, vp.x / (face.size.x + 80.0))
		target_x = face.get_center().x
	# walking: between the outer lines of the double lines at the ends; a hold keeps its own framing
	var ends := Vector2(SCROLL_CAMERA.view_left(level), SCROLL_CAMERA.view_right(level)) if focus == "" else Vector2(0.0, level.width)
	if focus != _focus:
		var face_transition := focus == "mouth" or _focus == "mouth"
		_focus = focus
		_refocus = {"t": 0.0, "z": camera.zoom.x, "x": camera.position.x, "y": camera.position.y, "face": face_transition} if delta < 1.0 else {}
	if not _refocus.is_empty():   # ease in and out to the new focus, instead of lunging at it
		_refocus.t += delta
		var s := smoothstep(0.0, REFOCUS, _refocus.t)
		z = lerpf(_refocus.z, z, s)
		target_x = SCROLL_CAMERA.clamp_between(target_x, vp.x / z, ends.x, ends.y)
		camera.zoom = Vector2(z, z)
		camera.position.x = lerpf(_refocus.x, target_x, s)
		if _refocus.t >= REFOCUS:
			_refocus = {}
	else:
		var k := SCROLL_CAMERA.smoothing(delta)
		z = lerpf(camera.zoom.x, z, k)
		camera.zoom = Vector2(z, z)
		target_x = SCROLL_CAMERA.clamp_between(target_x, vp.x / z, ends.x, ends.y)
		camera.position.x = lerpf(camera.position.x, target_x, k)
	if mouth.active:
		var face_y := mouth.face_view().get_center().y + (bottom - top) / 2.0 / z
		camera.position.y = lerpf(_refocus.y, face_y, smoothstep(0.0, REFOCUS, _refocus.t)) if not _refocus.is_empty() else face_y
	elif not _refocus.is_empty() and _refocus.face:
		var normal_y := VIEW_TOP + (vp.y / 2.0 - top) / z if FRAME_FROM_TOP else SCROLL_CAMERA.vertical_center(SCROLL_CAMERA.view_height(level), top, bottom, z, VIEW_TOP)
		camera.position.y = lerpf(_refocus.y, normal_y, smoothstep(0.0, REFOCUS, _refocus.t))
	elif FRAME_FROM_TOP:
		camera.position.y = VIEW_TOP + (vp.y / 2.0 - top) / z
	else:
		camera.position.y = SCROLL_CAMERA.vertical_center(SCROLL_CAMERA.view_height(level), top, bottom, z, VIEW_TOP)

	if focus != "" and _refocus.is_empty():
		_camera_hold = {"focus": focus, "zoom": camera.zoom, "position": camera.position}


## While hauling the camera holds still on the train and the road ahead of the ox, from the
## ox's nose to the hauler where he stands back at the start: the train comes up toward it.
func _haul_view() -> Vector2:
	var o: Dictionary = level.sprites.ox
	var h: Dictionary = level.sprites.haul_hauler
	return Vector2(o.x - HAUL_AHEAD * unit, h.x + h.w + HaulSledge.BACK)


# ---------------------------------------------------------------- drawing

func _render() -> void:
	for p in _pieces.values():
		p.visible = false
		p.z_index = 0
	if held != "":
		_pieces[held].visible = true
		_pieces[held].z_index = 10
		standard_objects[held].move_held(get_global_mouse_position())
	for piece in FIXED:
		_pieces[piece].visible = true
		if piece == "ox":
			haul.set_ox_home(sprite_rects.ox.position)
		else:
			_pieces[piece].position = sprite_rects[piece].position
	for id in SLOTS:
		var piece: String = slot[id]
		if piece == "":
			continue
		var home: Rect2 = sprite_rects[SLOTS[id].home]   # his pole where this place's own bearer has his; his feet at the height he is drawn
		var at := Vector2(home.position.x + _pole_x(SLOTS[id].home) - _pole_x(piece), sprite_rects[piece].position.y)
		standard_objects[piece].set_to_loc(_pieces[piece].get_parent(), Transform2D(0.0, at), 0)
		standard_objects[piece].place()
		_pieces[piece].visible = true


## For the autotest: a point on figure `spot`'s drawing that nothing else lies over, else its centre.
func _point_on(spot: Dictionary) -> Vector2:
	for y in 21:
		for x in 21:
			var p: Vector2 = spot.rect.position + spot.rect.size * Vector2((x + 0.5) / 21.0, (y + 0.5) / 21.0)
			if _hot_hit(spot.id, p) and _pick(p).get("spot", {}) == spot:
				return p
	return spot.rect.get_center()


func _draw_overlay() -> void:
	if _show_hits:  # dev: `--show-hits` outlines every click region
		for id in SLOTS:
			overlay.draw_rect(_slot_hit_rect(id), HOVER_SLOT, false, 3.0)
		for h in hotspots:
			overlay.draw_rect(h.rect, HOVER, false, 3.0)
	for d in _dust:
		overlay.draw_circle(d.pos, 3.0 * unit, Color(0.79, 0.66, 0.41, clampf(d.life, 0.0, 1.0)))


func _kick_dust(r: Rect2) -> void:
	for i in 16:
		_dust.append({
			"pos": Vector2(r.position.x + randf() * r.size.x, ground - 4.0 * unit),
			"vel": Vector2(randf_range(-35.0, 15.0), randf_range(-40.0, -20.0)) * unit,
			"life": randf_range(0.6, 1.1),
		})


func _flash(node: CanvasItem) -> void:
	UI.flash(node)


## The plumed lector has read out every sign: the order goes into the journal, which flashes, and the Scribe says so.
func _recited() -> void:
	_hear_lector()
	hud.flash_journal()
	say_game("Scribe", PUZZLES.text("procession.standards", "feedback", "recorded"))


## The plumed lector reads out the standards in the order they walk, jackal first: one sign at a
## time, centred over the top of his sheet, each replacing the one before. `then` runs once the last has faded.
func recite(then := Callable()) -> void:
	_clear_recital()
	var r: Dictionary = level.recital
	var signs: Array = POLES.map(func(p):
		return load("res://assets/procession/figures/standard_only_%s.png" % SLOTS[p].home.trim_prefix("emb_")))
	var tallest := 0.0
	for sign: Texture2D in signs:
		tallest = maxf(tallest, sign.get_height())
	var s: float = (r.bottom - r.top) / tallest
	_recital_tween = create_tween()
	for i in signs.size():
		var sign: Texture2D = signs[i]
		var size := sign.get_size() * s
		var glyph := Sprite2D.new()
		glyph.texture = sign
		glyph.centered = false
		glyph.scale = Vector2(s, s)
		glyph.position = Vector2(r.centre - size.x / 2.0, r.bottom - RECITE_RAISE - size.y)   # over the top of his sheet
		glyph.modulate = Color(UI.inked(UI.RED), 0.0)
		_recital.add_child(glyph)
		var tone: String = SIGN_SOUNDS[i]
		_recital_tween.tween_callback(func(): Sound.play(tone))
		_recital_tween.tween_property(glyph, "modulate:a", 1.0, RECITE_FADE_IN)
		_recital_tween.tween_interval(RECITE_STEP - RECITE_FADE_IN - RECITE_FADE_OUT)
		_recital_tween.tween_property(glyph, "modulate:a", 0.0, RECITE_FADE_OUT)
	if then.is_valid():
		_recital_tween.tween_callback(then)
	_recital_tween.tween_callback(_clear_recital)


func _clear_recital() -> void:
	if _recital_tween and _recital_tween.is_valid():
		_recital_tween.kill()
	for c in _recital.get_children():
		c.queue_free()
	_recital.modulate.a = 1.0


# ---------------------------------------------------------------- command line

## `-- --autotest` solves the level through the same rules the player uses and prints the
## result. `-- --screenshot=path.png` saves a frame after start-up and quits; `--recite` shows
## the plumed lector's whole line of signs at once, `--speak` has the lector beside the table show
## a piece, `--table` stands you at the offering table, `--standards` opens the standards game, `--hover=x,y` hovers there (strip px), and `--wait` lets the fallen offerings settle (about 5 s) before the screenshot.
func _maybe_run_cli() -> void:
	var args := OS.get_cmdline_user_args()
	if "--autotest" in args:
		_autotest()
	for a in args:  # dev helpers: `--at=4300` starts the avatar there, `--take=pole1` lifts that slot's piece
		if a.begins_with("--at="):
			avatar.position.x = a.trim_prefix("--at=").to_float()
			_update_camera(1.0)
		elif a == "--show-hits":
			_show_hits = true
		elif a.begins_with("--take="):
			act_slot(a.trim_prefix("--take="))
		elif a == "--recite":   # stops at the third sign
			recite()
			_recital_tween.custom_step(RECITE_STEP * 2.5)
		elif a == "--speak":
			offerings.speak()
		elif a == "--ending" or a == "--finale":   # dev: carry the stand's pieces, before Ra (and with --finale, set them up and kneel)
			hud.dismiss_intro()
			for nm in EndingStand.PIECES:
				ending.take(nm)
			avatar.position.x = ending.place_rect().end.x + BESIDE * unit
			_update_camera(1.0)
			if a == "--finale":
				for i in 3:
					ending.set_down()
				finished = true
				avatar.keys = false
				walk_then(ending.kneel_x(), ending.kneel.bind(avatar))
		elif a == "--water" or a.begins_with("--pour="):   # dev: stand at the water (and with --pour=rad, hold the jar at that tilt from as drawn)
			hud.dismiss_intro()
			avatar.position.x = water.stand_x()
			_water_now()
			_update_camera(1.0)
			if a.begins_with("--pour="):
				water.begin()
				water.hold_at(a.trim_prefix("--pour=").to_float())
		elif a == "--mouth" or a == "--open-mouth":   # dev: carve the face, or show its spoken words
			hud.dismiss_intro()
			mouth.take_adze()
			avatar.position.x = _mouth_stand_x()
			mouth.touch()
			if a == "--open-mouth":
				for stroke in mouth._curves.size():
					while mouth.active and not mouth.stroke_done(stroke):
						mouth.strike(mouth.next_chip(stroke))
			_update_camera(1.0)
		elif a == "--table":   # dev: stand at the offering table, in its scene
			avatar.position.x = level.table.stand
			_table_now()
			_update_camera(1.0)
		elif a == "--standards":   # dev: walk to the standard-bearers and open their game
			hud.dismiss_intro()
			enter_standards()
		elif a.begins_with("--hover="):   # dev: hover there (strip px "x,y") for a screenshot of the glow
			var xy := a.trim_prefix("--hover=").split(",")
			_set_hover(_pick(Vector2(xy[0].to_float(), xy[1].to_float())))
	if "--haul" in args or "--haul-bot" in args:   # dev: take up the rope at once (and with --haul-bot, pull on the beats)
		hud.dismiss_intro()
		take_rope(hotspots.filter(func(h): return h.label == "Hauler")[0])
		if "--haul-bot" in args:
			var bot := Timer.new()
			bot.wait_time = 1.0 / 60.0
			add_child(bot)
			var n := [0, -1]      # pulls, the last beat pulled on
			bot.timeout.connect(func():
				haul.go()      # (the bot presses [enter] as soon as the vignette is open)
				var k := roundi(haul.clock / HaulSledge.BEAT)
				if haul.phase == HaulSledge.Phase.PLAYING and k >= HaulSledge.COUNT_IN and k > n[1] and absf(haul.clock - k * HaulSledge.BEAT) < 0.04:
					n[1] = k
					n[0] += 1
					if n[0] == 4:       # one off the beat, to show the rope going slack
						get_tree().create_timer(HaulSledge.BEAT * 0.45).timeout.connect(haul.press)
					else:
						haul.press())
			bot.start()
	for a in args:   # dev: save every 3rd frame as <dir>/fNNNN.png for N seconds (`--record=dir --seconds=N`)
		if a.begins_with("--record="):
			var secs := 12.0
			for b in args:
				if b.begins_with("--seconds="):
					secs = b.trim_prefix("--seconds=").to_float()
			var dir := a.trim_prefix("--record=")
			var k := 0
			for i in int(secs * 60.0):
				await get_tree().process_frame
				if i % 3 == 0:
					get_viewport().get_texture().get_image().save_png("%s/f%04d.png" % [dir, k])
					k += 1
			get_tree().quit()
	for a in args:
		if a.begins_with("--screenshot="):
			hud.dismiss_intro()
			for i in (300 if "--wait" in args else 30):
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(a.trim_prefix("--screenshot="))
			get_tree().quit()


func _autotest() -> void:
	hud.dismiss_intro()
	_testing = true
	var fails: Array[String] = []   # lambdas capture locals by value, so collect into an array
	var expect := func(cond: bool, what: String):
		print(("PASS " if cond else "FAIL ") + what)
		if not cond:
			fails.append(what)
	expect.call(not _lector.is_empty(), "plumed lector found in plate V")
	expect.call(not ending.imprint_shown and not ending._imprint.visible, "the stela is blank until the other rites are done")
	expect.call(min_x() < _lector.rect.position.x, "the lector in plate V can be reached from the start")
	record(_lector)
	var shown: Array = _recital.get_children().map(func(c): return c.texture)
	var order: Array = range(1, 9).map(func(i): return load("res://assets/procession/figures/standard_only_e%d.png" % i))
	expect.call(shown == order, "lector recites the eight standards in order, jackal first")
	var mids: Array = _recital.get_children().map(func(c): return roundi(c.position.x + c.texture.get_width() * c.scale.x / 2.0))
	expect.call(mids.all(func(x): return x == roundi(level.recital.centre)), "each sign stands in the same place, centred over his sheet")
	_recital_tween.custom_step(RECITE_STEP * 2.5)
	var lit: Array = _recital.get_children().filter(func(c): return c.modulate.a > 0.5)
	expect.call(lit.size() == 1 and lit[0].texture == order[2], "one sign at a time: the third replaces the second")
	expect.call(not _lector_heard, "mid-recital, the order is not yet in the journal")
	_recital_tween.custom_step(RECITE_STEP * 8.0)
	expect.call(_lector_heard and _last_said == PUZZLES.text("procession.standards", "feedback", "recorded") and hud._journal_flash != null and hud._journal_flash.is_running(),
		"once every sign is spoken, the order goes into the journal, the Journal button flashes and the Scribe says so")
	# a click in the middle of every slot and journal region picks exactly that region (unless a
	# fallen offering or a hidden piece of the offering stand lies over it)
	var missed: Array[String] = []
	for id in SLOTS:
		var h := _pick(_slot_hit_rect(id).get_center())
		if h.get("type") != "slot" or h.id != id:
			missed.append(id)
	for spot in hotspots:
		var h := _pick(_point_on(spot))
		if h.get("type") in ["piece", "ending", "water"]:
			continue
		if h.get("type") != "hot" or h.spot != spot:
			missed.append(spot.label)
	expect.call(missed.is_empty(), "every figure picked by a click on its drawing %s" % [missed])
	_set_hover(_pick(_slot_hit_rect("pole1").get_center()))
	expect.call(_glows.size() == 8 and _glows[0].get_parent() == _pieces[slot.pole1], "a standard-bearer glows whole under the pointer: the man and his standard")
	_set_hover(_pick(_point_on(hotspots[0])))
	expect.call(_glows.size() == 1 and _glows[0].get_parent() == _inspection_sprites[hotspots[0].id], "a journal figure glows under the pointer")
	_set_hover({})
	expect.call(_glows.is_empty(), "nothing glows when the pointer leaves")
	var was := avatar.position.x
	var thing := Rect2(level.width / 2.0, 200.0, 100.0, 300.0)
	avatar.position.x = thing.position.x - 300.0
	var from_left: float = avatar.reach(thing)
	avatar.position.x = thing.end.x + 300.0
	var from_right: float = avatar.reach(thing)
	avatar.position.x = thing.position.x + 20.0
	var in_front: float = avatar.reach(thing)
	avatar.position.x = was
	expect.call(from_left == thing.position.x and from_right == thing.end.x and in_front == thing.position.x + 20.0,
		"clicking a thing walks you to its nearer edge; in front of it already, you stay where you are")
	var stand: Dictionary = hotspots.filter(func(h): return h.id == "offering_stand")[0]
	_set_hover(_pick(stand.rect.get_center()))
	expect.call(_glows.size() == 4 and _glows[0].get_parent() == _inspection_sprites[stand.id], "the adze's stand glows whole, with the rods, the foreleg and the adze")
	record(stand)
	expect.call(hud._text == _descriptions.text("offering_stand") + " " + PUZZLES.message("procession.stand_useful"), "the stand of instruments asks if any are useful, until the mouth is carved")
	mouth.phase = OpeningMouth.Phase.SPOKEN
	record(stand)
	expect.call(hud._text == _descriptions.text("offering_stand"), "once the mouth is carved the stand is only described")
	mouth.phase = OpeningMouth.Phase.START
	_set_hover(_pick(mouth.glow_target("adze").position + Vector2(10, 10)))
	expect.call(_glows.size() == 1 and _glows[0].get_parent() == mouth.glow_target("adze"), "the adze alone glows alone")
	var ox_box: Rect2 = _descriptions.sprite_bounds(_pieces.ox)   # the ox and his driver are one figure: either one glows both
	_set_hover(_pick(ox_box.get_center()))
	expect.call(_glows.size() == _haul_sprites("ox_driver").size() and _glows.any(func(g): return g.get_parent() == _pieces.ox), "the ox glows with his driver")
	_set_hover(_pick(_descriptions.sprite_bounds(haul.sprite_of("haul_driver")).get_center()))
	expect.call(_glows.size() == _haul_sprites("ox_driver").size() and _glows.any(func(g): return g.get_parent() == _pieces.ox), "the driver glows with his ox")
	var carriers: Array = _figure_sprites.carriers   # the yoke-bearer and the canopy-bearer are one entry: they glow together
	_set_hover(_pick(_descriptions.sprite_bounds(carriers[0]).get_center()))
	expect.call(_glows.size() == carriers.size() and carriers.all(func(sp): return _glows.any(func(g): return g.get_parent() == sp)), "the two carriers glow together")
	_set_hover(_pick(ox_box.get_center()))
	expect.call(_pick(ox_box.get_center()).get("spot", {}).get("id", "") == "ox_driver", "a click on the ox is a click on the ox-driver")
	_set_hover({})
	_autotest_haul(expect)
	var lone_glow := false
	for p in POLES:  # take the right standard from wherever it is and set it here: the two swap
		if _god(slot[p]) == _god(SLOTS[p].home):
			continue
		for q in POLES:
			if q != p and _god(slot[q]) == _god(SLOTS[p].home) and _god(slot[q]) != _god(SLOTS[q].home):
				act_slot(q)
				act_slot(p)
				if not solved.t2:
					lone_glow = lone_glow or _success_glowing(_pieces[slot[p]])
				break
	expect.call(not lone_glow, "a standard set on its own pole does not glow while the others are still out of order")
	expect.call(held == "", "setting a standard down swaps it with the one there: nothing is left in hand")
	expect.call(solved.t2, "all eight standards on their own poles")
	expect.call(_success_glowing(_pieces[slot.pole1]), "in order, the standards flash pale green")
	act_slot(POLES[0])
	expect.call(held == "" and solved.t2, "once in order the standards are locked")
	_click_world(_descriptions.sprite_bounds(_pieces[slot.pole1]).get_center())
	expect.call(hud._text == _descriptions.line(slot.pole1).text + " " + PUZZLES.text("procession.standards", "success"), "in order, a standard clicked reads its entry and that all eight are in order")
	expect.call(held == "", "hand empty after sorting the standards")
	_autotest_table(expect)
	print("AUTOTEST ", "OK" if fails.is_empty() else "FAILED")
	get_tree().quit(0 if fails.is_empty() else 1)


# ---------------------------------------------------------------- debug (T menu, and the autotest)

## Set on every table piece that can go, lowest first, until only the palm frond is left.
func _stack_table_but_frond() -> void:
	for guard in 200:
		var can := offerings.stackable().filter(func(id): return offerings.pieces[id].kind != "frond")
		if can.is_empty():
			return
		_place_table_piece(can[0])


func _place_table_piece(id: String) -> void:
	if offerings.bearer == id:
		_act_bearer()
	else:
		offerings.take(id)
	offerings.drop_at(offerings.pieces[id].rect.get_center())


## Whatever is under way stops and what is in hand goes back, as the game does it.
func _debug_tidy() -> void:
	mouth.leave()
	if in_standards:
		leave_standards()
	haul.quit()
	leave_water()
	leave_bulls()
	leave_table()
	for i in 3:   # a stand piece, the adze or the words, a standard
		put_back(true)


## The offering table from scratch, at the table: every piece on but the palm frond, the goose
## back with its bearer.
func debug_table_frond() -> void:
	_debug_tidy()
	avatar.position.x = level.table.stand
	_table_now()
	offerings.reset()
	_stack_table_but_frond()
	offerings.take("goose")
	_act_bearer()
	_render()


## One rite done where you stand; what follows is the game's own course.
func debug_complete(rite: String) -> void:
	if solved[rite]:
		return
	var x := avatar.position.x
	var hauling := _hauling
	_debug_tidy()
	match rite:
		"t1":
			haul.restore()
		"t2":
			for p in POLES:
				slot[p] = SLOTS[p].home
			held = ""
			held_from = ""
		"t5":
			water.restore()
		"t6":
			mouth.restore()
		"t8":
			bulls.restore()
		"t7":
			for nm in EndingStand.PIECES:
				ending.take(nm)
			for nm in EndingStand.PIECES:
				ending.set_down()
	_check()
	if rite == "t1" and not hauling:   # the haul's success puts you beside the hauler; stay
		avatar.position.x = x
	_render()


## (autotest) A success flash is glowing behind `sprite`.
func _success_glowing(sprite: Node) -> bool:
	return sprite.get_children().any(func(c): return c.material is ShaderMaterial and (c.material as ShaderMaterial).get_shader_parameter("level") == UI.Glow.SUCCESS)


## Haul the sledge through the same calls the keys make, stepping the beat clock by hand.
func _autotest_haul(expect: Callable) -> void:
	var step := func(t: float):
		while t > 0.0:
			var d := minf(t, 1.0 / 60.0)
			haul._process(d)
			t -= d
	haul.instant = true
	expect.call(not haul.hauler_shown(), "nobody hauls the sledge until you take up the rope")
	var hauler: Dictionary = hotspots.filter(func(h): return h.label == "Hauler")[0]
	expect.call(_pick(hauler.rect.get_center()).get("spot") == hauler, "the empty rope can be clicked")
	var rope := haul.sprite_of("haul_rope")
	var shook := false
	for i in 240:
		step.call(1.0 / 60.0)
		shook = shook or rope.rotation != 0.0
	expect.call(shook, "the empty rope shudders now and then")
	take_rope(hauler)
	expect.call(haul.active and is_equal_approx(haul.offset, HaulSledge.BACK), "taking up the rope sets the sledge back and opens the vignette")
	expect.call(avatar.modulate.a == 0.0 and haul.hauler_shown(), "you become the original hauler while holding the rope")
	expect.call(rope.rotation == 0.0, "held, the rope is still")
	var whip := haul.sprite_of("haul_driver_arm")
	expect.call(haul.phase == HaulSledge.Phase.WAITING, "with the rope taken up the driver waits for [enter]")
	step.call(HaulSledge.BEAT * 3.0)
	haul.press()
	_unhandled_input(_key(KEY_SPACE))
	expect.call(haul.clock < 0.0 and haul.good == 0 and whip.rotation == 0.0 and is_equal_approx(haul.target, HaulSledge.BACK),
		"before [enter] no beat is called and [space] pulls nothing")
	_unhandled_input(_key(KEY_ENTER))
	expect.call(haul.phase == HaulSledge.Phase.PLAYING, "[enter] begins the driver's call")
	step.call(0.002)
	expect.call(absf(whip.rotation + HaulSledge.STRIKE * HaulSledge.COUNT_SWING) < 0.02, "on the count the whip only flicks")
	step.call(haul.to_next_beat())
	expect.call(is_equal_approx(whip.rotation, -HaulSledge.STRIKE), "on the beat the driver's whip is struck down")
	haul.press()
	expect.call(is_equal_approx(haul.target, HaulSledge.BACK - HaulSledge.BACK / HaulSledge.PULLS), "a pull on the beat gains a step")
	var before := haul.target
	step.call(HaulSledge.BEAT * 0.5)
	haul.press()
	expect.call(haul.target > before, "a pull off the beat lets the sledge slip back")
	before = haul.target
	step.call(HaulSledge.BEAT * 2.0)
	expect.call(is_equal_approx(haul.target, before), "a beat let pass: the bier stops")
	step.call(haul.to_next_beat())
	haul.press()
	expect.call(_last_said == "That's it. Keep the beat.", "a good pull after a miss answers it, so the miss is not left standing")
	var guard := 0
	while haul.active and guard < 40:
		guard += 1
		step.call(haul.to_next_beat())
		haul.press()
		step.call(0.05)
	step.call(2.0)
	expect.call(haul.done and solved.t1, "the sledge hauled home on the beat")
	expect.call(not haul.active and haul.offset == 0.0 and avatar.modulate.a == 1.0, "the vignette closes, the train stands as drawn, you walk again")
	expect.call(avatar.position.x == HAUL_STAND_X and not avatar.sprite.flip_h, "finishing the haul returns you to the rope's standing position")
	expect.call(haul.hauler_shown(), "the hauler appears on the rope once the sledge is home")
	expect.call(_success_glowing(haul.sprite_of("haul_sledge")) and _success_glowing(_pieces.ox), "hauled home, the train flashes pale green")
	expect.call(whip.rotation == 0.0, "home again, the driver holds his whip as drawn")
	haul.instant = false


## A key press, as the input passes it to the level.
func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	return e


## Pour the water through the calls a drag on the jar makes, stepping the water's clock by hand.
func _autotest_water(expect: Callable) -> void:
	var step := func(t: float):
		while t > 0.0:
			var d := minf(t, 1.0 / 60.0)
			water._process(d)
			t -= d
	water.instant = true
	var reveal := func() -> float:
		return (water.stream_sprite().material as ShaderMaterial).get_shader_parameter("reveal")
	expect.call(water.progress == 0.0 and reveal.call() == 0.0 and is_equal_approx(water.tilt, PourWater.START_TILT), "at the start the jar is upright and no water runs")
	expect.call(is_equal_approx(water.arm_sprite().rotation, PourWater.START_TILT), "his arm shows the jar raised upright")
	var priest: Dictionary = hotspots.filter(func(h): return h.label == "Priest with jar")[0]
	var h := _pick(_point_on(priest))
	expect.call(h.get("type") == "hot" and h.spot == priest, "the priest with the jar can be clicked")
	expect.call(_pick(water.arm_rect().get_center()).get("type") == "water", "his jar can be clicked from along the scroll")
	_water_now()
	expect.call(water.active, "clicking him steps up to the water")
	expect.call(water.waiting, "he waits for [enter]")
	step.call(1.0)
	expect.call(water.tilt == PourWater.START_TILT and water.flow == PourWater.Flow.NONE, "before [enter] his arm does not droop")
	_unhandled_input(_key(KEY_SPACE))
	step.call(0.5)
	expect.call(water.tilt == PourWater.START_TILT and not water.raising, "before [enter] [space] lifts nothing")
	_unhandled_input(_key(KEY_ENTER))
	expect.call(not water.waiting and water.active, "[enter] begins the pouring")
	expect.call(_pick(water.arm_rect().get_center()).get("type") != "water", "at the water, the jar is not something to click")
	step.call(0.5)
	expect.call(water.tilt < PourWater.START_TILT, "his arm droops by itself")
	water._droop = PourWater.DROOP.x
	water._droop_left = 10.0
	water._spin = 0.0   # still, not swinging down from the droop before
	var before := water.tilt
	water.raising = true
	step.call(0.5)
	water.raising = false
	expect.call(water.tilt > before, "holding Space lifts it")
	var rates := []
	for i in 6:
		water._droop_left = 0.0
		step.call(1.0 / 60.0)
		rates.append(water._droop)
	expect.call(rates.all(func(r): return r >= PourWater.DROOP.x and r <= PourWater.DROOP.y) and rates.any(func(r): return r != rates[0]), "the droop changes, at random, within its range")
	water.hold_at(0.25)
	step.call(1.5)
	expect.call(water.flow == PourWater.Flow.DRIP and water.progress == 0.0 and not water._drops.is_empty(), "too high: it only drips")
	water.hold_at(-0.4)
	water.tilt = -0.4   # straight there, not swept through the window
	step.call(1.0)
	var on_hands: bool = water._drops.any(func(d): return d.pos.distance_to(Vector2(level.water.hands[0], level.water.hands[1])) < 40.0)
	expect.call(water.flow == PourWater.Flow.GUSH and water.progress == 0.0 and on_hands, "drooped too far: it gushes out and falls short, onto the woman's hands")
	water.hold_at(0.0)
	step.call(2.5)
	var poured := water.progress
	expect.call(water.flow == PourWater.Flow.POUR and poured > 0.2 and reveal.call() == poured, "held as drawn, the line draws itself in")
	water.hold_at(-0.4)
	step.call(10.0)
	expect.call(water.progress < poured and is_equal_approx(water.progress, water.best * PourWater.KEEP), "poured wrong, the line dries back, but never below its share of the furthest reached")
	leave_water()
	expect.call(not water.active and not water.raising and not water.waiting, "Esc steps away")
	_water_now()
	expect.call(water.active and water.waiting, "stepping up again waits for [enter] again")
	_unhandled_input(_key(KEY_ENTER))
	water.hold_at(0.05)
	var guard := 0
	while not water.done and guard < 60 * 20:
		guard += 1
		step.call(1.0 / 60.0)
	expect.call(water.done and solved.t5, "held steady, the water runs the whole line")
	expect.call(water.tilt == 0.0 and water.arm_sprite().rotation == 0.0 and reveal.call() == 1.0, "the jar and the stream as drawn")
	expect.call(not water.active and _pick(water.arm_rect().get_center()).get("type") != "water", "once it runs, the jar is no longer to be worked")
	water.instant = false


## Take the adze to the mummy, and the words it speaks to their place over Ra.
func _autotest_mouth(expect: Callable) -> void:
	mouth.instant = true
	var words: Dictionary = level.sprites.mouth_words
	var adze: Dictionary = level.sprites.mouth_adze
	var home := Rect2(words.x, words.y, words.w, words.h)
	expect.call(not mouth._imprint.visible and not mouth._words.visible, "the caption is empty before the face is finished")
	var h := _pick(Rect2(adze.x, adze.y, adze.w, adze.h).get_center())
	expect.call(h.get("type") == "mouth" and h.id == "adze", "the adze on the offering stand can be clicked")
	expect.call(_pick(mouth.mummy_rect().get_center()).get("type") != "mouth", "without the adze, the mummy is only a figure")
	act_mouth("adze")
	avatar.position.x = avatar._target
	avatar._process(0.0)
	expect.call(mouth.carrying() == "adze", "clicking the adze takes it up")
	expect.call(_pick(Rect2(adze.x, adze.y, adze.w, adze.h).get_center()).get("id") == "back", "with the adze in hand, its place on the stand can be clicked")
	put_back()
	expect.call(mouth.carrying() == "" and mouth._adze.position == Vector2(adze.x, adze.y), "clicking the stand puts the adze back")
	act_mouth("adze")
	avatar.position.x = avatar._target
	avatar._process(0.0)
	h = _pick(mouth.mummy_rect().get_center())
	expect.call(h.get("type") == "mouth" and h.id == "mummy", "with the adze in hand, the mummy can be touched")
	mouth.touch()
	expect.call(mouth.active and mouth.phase == OpeningMouth.Phase.ADZE and not mouth._words.visible, "touching the mummy starts carving, without releasing the words")
	expect.call(not avatar.keys, "carving holds the player still")
	_update_camera(1.0)
	expect.call(_focus == "mouth" and camera.zoom.x > 2.0, "carving brings the camera close to the mummy's face")
	var blank := mouth.face_view().position + Vector2(3, 3)
	expect.call(mouth.strike(mouth._feature_bounds[0].get_center()), "a strike within the mouth bounds advances carving")
	var progress: float = mouth._progress[0]
	mouth._process(2.0)
	expect.call(mouth._progress[0] == progress, "holding the pointer still never carves automatically")
	for i in 10:
		expect.call(not mouth.strike(blank), "a strike outside the features is ignored")
	expect.call(mouth.active and mouth._progress[0] == progress and not avatar.keys,
		"repeated misses preserve progress and keep the carving view active")
	mouth.leave()
	expect.call(not mouth.active and mouth._progress[0] == progress, "stepping away keeps an unfinished face")
	mouth.touch()
	for stroke in [1, 0]:   # the eye, then the mouth (the beard is not carved)
		var guard := 0
		while mouth.active and not mouth.stroke_done(stroke) and guard < 100:
			mouth.strike(mouth.next_chip(stroke))
			guard += 1
		expect.call(mouth.stroke_done(stroke), "each face stroke can be completed in any order: %d" % stroke)
	expect.call(not mouth.active and avatar.keys, "finishing the face leaves the close view and restores walking")
	var final_image := mouth._features.texture.get_image()
	expect.call(final_image.get_data() == mouth._feature_image.get_data(), "the finished face restores every original feature pixel")
	expect.call(not mouth.strike(blank), "a closed carving game cannot receive another strike")
	var said := mouth.words_rect()
	expect.call(mouth.phase == OpeningMouth.Phase.SPOKEN and mouth._adze.position == Vector2(adze.x, adze.y), "the touch opens the mouth; the adze goes back on the stand")
	var band_free: bool = said.position.x > 850.0 and said.end.x <= 2172.0 and said.position.y >= 50.0 and said.end.y <= 180.0
	expect.call(said.size == home.size and band_free and said.end.x > mouth.mummy_rect().position.x, "the words sit whole in the empty band above the mummy")
	h = _pick(said.get_center())
	expect.call(h.get("type") == "mouth" and h.id == "words", "the spoken words can be taken")
	act_mouth("words")
	avatar.position.x = avatar._target
	avatar._process(0.0)
	expect.call(mouth.carrying() == "words" and not solved.t6, "taken up, the words are carried")
	expect.call(_pick(said.get_center()).get("id") == "back", "with the words in hand, their place above the mummy can be clicked")
	h = _pick(home.get_center())
	expect.call(h.get("type") == "mouth" and h.id == "home", "their imprint over Ra takes them")
	mouth.place_words()
	expect.call(solved.t6 and not mouth._imprint.visible and mouth.words_rect() == home, "the words stand over Ra as drawn")
	expect.call(_descriptions.text("mouth_words") in hud._text, "set in place, the words are read out")
	var read := _pick(home.get_center())
	expect.call(read.get("type") == "caption" and read.id == "mouth_words", "set in place, the words can be clicked and read, as a caption")
	mouth.instant = false


## Set the three bulls right through the calls a drag makes.
func _autotest_bulls(expect: Callable) -> void:
	bulls.instant = true
	expect.call(bulls.stand_x(bulls.view().x) > bulls.view().x and bulls.stand_x(bulls.view().y) < bulls.view().y,
		"the bulls' view includes standing positions at both ends")
	var calf := bulls.calf_sprite()
	var plumes := bulls.plumes_sprite()
	expect.call(not bulls.calf_turned() and not bulls.crowned(), "the calf faces the sacrifice and the plumes are on the bull at the block")
	var spot: Dictionary = hotspots.filter(func(h): return h.label == "Calf")[0]
	expect.call(_pick(spot.rect.get_center()).get("spot") == spot, "the calf can be clicked")
	bulls.enter()
	expect.call(bulls.active and _last_said == PUZZLES.text("procession.bulls", "instructions"), "stepping up gives the bulls' instructions")
	var c := calf.global_position
	var w := calf.texture.get_width() * 0.5
	bulls.press(bulls.pick(c), c)
	bulls.drag(c + Vector2(w * 0.2, 0.0))
	bulls.release(c + Vector2(w * 0.2, 0.0))
	expect.call(not bulls.calf_turned(), "dragged short of halfway, the calf turns back to the block")
	bulls.press(bulls.pick(c), c)
	bulls.drag(c + Vector2(w * 0.8, 0.0))
	expect.call(calf.scale.x > 0.0 and calf.scale.x < 1.0, "dragged sideways, the calf turns about its middle")
	bulls.release(c + Vector2(w * 0.8, 0.0))
	expect.call(bulls.calf_turned() and calf.scale.x == 1.0 and not bulls.done, "past halfway it faces the plumed ox, as drawn")
	var p := plumes.global_position + plumes.texture.get_size() / 2.0
	bulls.press(bulls.pick(p), p)
	bulls.drag(p + Vector2(300.0, 40.0))
	bulls.release(p + Vector2(300.0, 40.0))
	expect.call(not bulls.crowned() and plumes.global_position == Vector2(level.bulls.wrong.x, level.bulls.wrong.y), "let go anywhere else, the plumes go back")
	var onto := p + (Vector2(level.bulls.right.x, level.bulls.right.y) - plumes.global_position) + Vector2(10.0, -8.0)
	bulls.press(bulls.pick(p), p)
	bulls.drag(onto)
	bulls.release(onto)
	expect.call(bulls.crowned() and plumes.global_position.is_equal_approx(Vector2(level.bulls.right.x, level.bulls.right.y)), "near his head, the plumes go on the plumed ox, where they are drawn")
	expect.call(bulls.done and solved.t8 and not bulls.active, "both set right, the bulls are done")
	expect.call(_success_glowing(bulls.ox_sprite()) and _success_glowing(calf), "and flash pale green")
	bulls.instant = false


## Find the three pieces of the offering stand, set them up before Ra, and kneel.
func _autotest_ending(expect: Callable) -> void:
	ending.instant = true
	expect.call(ending.imprint_shown and ending._imprint.visible, "with every other rite done, the stand's imprint comes up on the stela")
	expect.call(not ending._kneeler.visible, "the adorer before Ra is not there at the start")
	var stand_x := avatar.position.x
	var stela := _hot_rect("stela")
	avatar.position.x = stela.get_center().x
	_update_camera(1.0)
	expect.call(_stela_news() == PUZZLES.message("procession.stela_glows"), "near the stela when its imprint comes up: it glows faintly")
	avatar.position.x = max_x()
	_update_camera(1.0)
	expect.call(_stela_news() == PUZZLES.message("procession.stela_far") % "left", "far from the stela: only that something changed, and which way")
	avatar.position.x = stand_x
	_update_camera(1.0)
	var at := {}
	for nm in EndingStand.PIECES:
		at[nm] = ending.where(nm)
	var women: Rect2 = hotspots.filter(func(h): return h.label == "Women mourners")[0].rect
	var bier: Dictionary = level.sprites.haul_sledge
	expect.call(at.stand.x < women.position.x and at.stand.x > women.position.x - 200.0, "the stand is hidden right behind the women mourners")
	expect.call(at.sun.x > bier.x and at.sun.x < bier.x + bier.w and ending.sprite_of("sun").get_parent() == haul.sprite_of("haul_sledge"), "the sun disc rides on the mummy's bier")
	expect.call(at.lotus.x > level.plates.V.x and at.lotus.x < level.plates.V.x + level.plates.V.w, "the lotus lies on the offering pile of plate V")
	for nm in EndingStand.PIECES:
		var h := _pick(at[nm])
		expect.call(h.get("type") == "ending" and h.id == nm, "%s can be clicked where it lies" % nm)
	for nm in EndingStand.PIECES:
		act_ending(nm)
	var feet := avatar.global_transform * Transform2D(0.0, avatar.sprite.position)
	expect.call(ending.worn == ["stand", "sun", "lotus"] and EndingStand.PIECES.all(func(nm): return ending.sprite_of(nm).global_transform.is_equal_approx(feet * EndingStand.pose(nm))), "the pieces taken go onto you, as posed")
	expect.call(_pick(ending.sprite_of("sun").global_position).get("type") == "worn", "a piece on you can be clicked")
	ending.hold("sun")
	ending.hold("lotus")
	ending._process(0.0)
	expect.call(ending.held == "sun" and ending.sprite_of("sun").global_position == get_global_mouse_position(), "taken off you, it follows the pointer, one at a time")
	var r := ending.set_down()
	expect.call(r == "unsupported" and not ending.placed.has("sun") and "sun" in ending.worn and ending.held == "", "the sun disc cannot go on before the stand: it goes back onto you")
	ending.hold("lotus")
	_drag_over_ra(_hot_rect("ra_enthroned").get_center())
	expect.call(ending._base_clue.visible, "a stand piece dragged onto Ra shows the stand's foundation")
	_drag_over_ra(Vector2.ZERO)
	put_back()
	expect.call("lotus" in ending.worn and ending.held == "", "let go elsewhere, it goes back onto you")
	var h := _pick(ending.place_rect().get_center())
	expect.call(h.get("type") == "ending" and h.id == "place", "the stand's place before Ra can be clicked")
	for nm in EndingStand.PIECES:
		ending.hold(nm)
		act_ending("place")
	expect.call(ending.complete() and solved.t7, "stand, sun disc and lotus set up before Ra")
	for nm in EndingStand.PIECES:
		expect.call(ending.sprite_of(nm).position == ending._rects[nm].get_center(), "%s stands where it is drawn" % nm)
	expect.call(solved.values().all(func(v): return v), "all seven rites done")
	finish()
	avatar.position.x = ending.kneel_x()
	ending.kneel(avatar)
	expect.call(finished and ending.kneeling and ending._kneeler.visible and not avatar.visible, "you kneel in the adorer's place before Ra")


func _autotest_table(expect: Callable) -> void:
	expect.call(not offerings.pieces.is_empty(), "the offering table has loose pieces (%d)" % offerings.pieces.size())
	_table_now()
	expect.call(in_table, "clicking the table steps up to it")
	var some := ""
	for id in offerings.pieces:
		if offerings.pieces[id].kind == "loose":
			some = id
			break
	var above := Vector2(lerpf(offerings.view.x, offerings.view.y, 0.7), (offerings.header.x + offerings.header.y) / 2.0)
	offerings.take(some)
	_table_drop(above)
	var lying := offerings.sprite_of(some)
	expect.call(offerings.holding() == "" and lying != null and lying.get_parent() is RigidBody2D and offerings.pick(lying.global_position) == some, "upper-register offerings have gravity and can be taken up again")
	offerings.take(some)
	leave_table()
	expect.call(not in_table and offerings.holding() == "" and offerings.sprite_of(some) != null, "Esc steps away from the table; what you held goes back")
	var frond := ""
	for id in offerings.pieces:
		if offerings.pieces[id].kind == "frond":
			frond = id
	var home: Vector2 = offerings.sprite_of(frond).get_parent().position   # where it lies on the shelf at first
	offerings.sprite_of(frond).get_parent().position = Vector2(home.x, offerings.ground + 500.0)   # through the floor
	offerings.sprite_of(some).get_parent().position.x = offerings.view.y + 500.0                    # off the side
	offerings._process(0.0)
	var frond_body: Node2D = offerings.sprite_of(frond).get_parent()
	var some_body: Node2D = offerings.sprite_of(some).get_parent()
	expect.call(frond_body.position.distance_to(home) < 1.0 and frond_body.get_meta("from", "") == "parked",
		"a frond lost under the floor goes back to its place on the shelf")
	expect.call(some_body.position.x > offerings.floor_x.x and some_body.position.x < offerings.floor_x.y and some_body.position.y < offerings.ground,
		"an offering lost off the side falls back onto the floor")
	_table_now()
	expect.call(not offerings.stackable().is_empty(), "something can be stacked at the start")
	var high := ""
	for id in offerings.pieces:
		if offerings.pieces[id].kind == "loose" and not offerings.pieces[id].rests_on.is_empty():
			high = id
			break
	offerings.take(high)
	expect.call(offerings.holding() == high, "a fallen piece can be picked up")
	var r := offerings.drop_at(offerings.pieces[high].rect.get_center())
	expect.call(r == "toppled" and not offerings.placed.has(high), "a piece set on a missing one falls off")
	record(_reader)
	var shown := offerings.speaking()
	expect.call(shown != "" and offerings.can_place(shown), "the lector beside the table shows a piece that can go on now")
	expect.call(not offerings.clothes_showing(), "the loaf in his arms covers his clothes")
	_act_bearer()
	expect.call(offerings.holding() != "" and offerings.pieces[offerings.holding()].kind == "held", "the goose-bearer hands over his loaf")
	expect.call(offerings.clothes_showing(), "with his arms empty his clothes show")
	offerings.put_back()
	expect.call(offerings.bearer != "" and offerings.holding() == "", "the loaf goes back to him")
	var frond_early := offerings.stackable().any(func(id): return offerings.pieces[id].kind == "frond")
	_stack_table_but_frond()
	var left := offerings.stackable()
	expect.call(left.size() == 1 and offerings.pieces[left[0]].kind == "frond" and offerings.placed.size() == offerings.pieces.size() - 1,
		"everything but the palm frond can be set on first")
	_place_table_piece(left[0])
	expect.call(offerings.complete() and solved.t3, "the table rebuilt, lowest pieces first")
	expect.call(_last_said == PUZZLES.text("procession.offerings", "success"), "the lector says the table is whole again")
	expect.call(not frond_early, "the palm frond goes on last")
	offerings.take("goose")
	_act_bearer()
	expect.call(solved.t4, "the goose is back with its bearer")
	expect.call(not offerings.clothes_showing(), "the goose covers his clothes again")
	leave_table()
	debug_table_frond()
	left = offerings.stackable()
	expect.call(in_table and solved.t4 and not solved.t3 and left.size() == 1 and offerings.pieces[left[0]].kind == "frond",
		"(debug) the table set up again with only the frond to place, the goose back with its bearer")
	_place_table_piece(left[0])
	expect.call(solved.t3, "(debug) placing the frond finishes the table")
	expect.call(hud._text == PUZZLES.text("procession.offerings", "success") and hud._flash.is_running(), "the success line flashes green in the strip")
	leave_table()
	_autotest_water(expect)
	_autotest_mouth(expect)
	expect.call(not rites_done() and not ending.imprint_shown, "the stela waits for the three bulls too")
	_autotest_bulls(expect)
	expect.call(rites_done() and not finished, "all seven rites done; the level waits for the offering stand")
	_autotest_ending(expect)

	# Restart must clear both the carried piece and its visible preview.
	reset()
	offerings.take(some)
	expect.call(offerings._held_sprite.visible, "a carried offering is visible before restarting")
	reset()
	expect.call(offerings.holding() == "" and not offerings._held_sprite.visible , "restarting clears the carried offering")
	_autotest_sprint(expect)
	_autotest_soft_lock(expect)
	_autotest_standards_stuck(expect)


## Walks `seconds` of game time in half-second steps (position moves each step), through the sprint reminder's own clock.
func _roam_for(seconds: float) -> void:
	for i in int(seconds / 0.5):
		avatar.position.x += 1.0
		_update_sprint_reminder(0.5)


## The sprint reminder: dark once, after more than SPRINT_AFTER s of walking with no figure clicked; never after he sprints.
func _autotest_sprint(expect: Callable) -> void:
	reset()
	hud.dismiss_intro()
	_roam_for(SPRINT_AFTER - 0.5)
	expect.call(not _sprint_dark and not hud.is_focused(), "sprint reminder: not before the walking passes the limit")
	for i in 40:
		_update_sprint_reminder(0.5)    # standing still adds nothing
	expect.call(not _sprint_dark, "sprint reminder: standing does not count")
	_roam = 0.0                         # a figure was clicked
	_roam_for(SPRINT_AFTER - 0.5)
	expect.call(not _sprint_dark, "sprint reminder: clicking a figure restarts the count")
	var arrived := [false]
	avatar.walk_to(avatar.position.x + 2000.0, func(): arrived[0] = true)   # on the way to a clicked figure
	_roam_for(1.0)
	expect.call(_sprint_dark and hud.is_focused(), "sprint reminder: the screen goes dark after the walking passes the limit")
	expect.call(not avatar.is_walking() and not arrived[0], "sprint reminder: a walk to a clicked figure stops when the dark comes")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var blank_clicks := avatar.position.x
	_unhandled_input(click)
	expect.call(avatar.position.x == blank_clicks and _sprint_dark, "sprint reminder: a click does not get him out of the dark")
	say("Scribe", "")
	_update_sprint_reminder(0.1)
	expect.call(hud._text == UI.plain(PUZZLES.message("procession.sprint")), "sprint reminder: the line comes back if anything replaces it in the dark")
	avatar.sprinted = true
	_update_sprint_reminder(0.1)
	expect.call(not _sprint_dark and not hud.is_focused(), "sprint reminder: sprinting lifts the dark")
	avatar.sprinted = false
	_roam_for(10.0)
	expect.call(not _sprint_dark, "sprint reminder: it never comes a second time")
	reset()
	hud.dismiss_intro()
	avatar.sprinted = true
	_roam_for(10.0)
	expect.call(not _sprint_dark, "sprint reminder: skipped if he has already sprinted")
	avatar.sprinted = false


## Before the stela shows the imprint (other rites undone), the stand's pieces stay where they hide.
func _autotest_soft_lock(expect: Callable) -> void:
	reset()
	ending.instant = true
	expect.call(not ending._imprint.visible, "restarting blanks the stela again")
	for nm in EndingStand.PIECES:
		act_ending(nm)
	expect.call(ending.worn.is_empty(), "the stand's pieces can't be taken before the stela shows them")
	expect.call(_last_said == "This might come in handy later, but you wouldn't want your hands full right now.", "a hidden piece says it may come in handy later")


## Takes a standard and sets it on a pole that is not its own (it swaps with the one there).
func _wrong_pole() -> void:
	for p in POLES:
		for q in POLES:
			if q != p and _god(slot[p]) != _god(SLOTS[q].home):
				act_slot(p)
				act_slot(q)
				return


## Takes a standard that is off its own pole and sets it on its own.
func _right_pole() -> void:
	for p in POLES:
		if _god(slot[p]) != _god(SLOTS[p].home):
			for q in POLES:
				if _god(slot[p]) == _god(SLOTS[q].home):
					act_slot(p)
					act_slot(q)
					return


## Stuck at the standards with the lector unheard: the line comes once a visit, after the time or the wrong poles in a row.
func _autotest_standards_stuck(expect: Callable) -> void:
	var stuck := PUZZLES.text("procession.standards", "feedback", "stuck")
	reset()
	hud.dismiss_intro()
	_open_standards()
	_update_standards_stuck(STANDARDS_STUCK_SECONDS - 1.0)
	expect.call(_last_said != stuck, "standards stuck: not before the time in the view runs out")
	_update_standards_stuck(1.0)
	expect.call(_last_said == stuck, "standards stuck: the line comes after the time in the view")
	say_game("Scribe", "")
	_update_standards_stuck(STANDARDS_STUCK_SECONDS)
	expect.call(_last_said != stuck, "standards stuck: once a visit")
	leave_standards()
	_open_standards()
	expect.call(_standards_stuck_time == 0.0 and not _standards_stuck_said, "standards stuck: leaving and coming back starts the count again")
	for i in STANDARDS_STUCK_FAILS - 1:
		_wrong_pole()
	expect.call(_last_said != stuck and held == "", "standards stuck: not before the wrong poles in a row reach the limit")
	_right_pole()
	expect.call(_standards_stuck_fails == 0 and not solved.t2, "standards stuck: a standard set on its own pole ends the run")
	for i in STANDARDS_STUCK_FAILS - 1:
		_wrong_pole()
	expect.call(_last_said != stuck, "standards stuck: the run counts again from the start")
	_wrong_pole()
	expect.call(_last_said == stuck, "standards stuck: the line comes after the wrong poles in a row")
	leave_standards()
	_hear_lector()
	_open_standards()
	for i in STANDARDS_STUCK_FAILS:
		_wrong_pole()
	_update_standards_stuck(STANDARDS_STUCK_SECONDS * 2.0)
	expect.call(_last_said != stuck, "standards stuck: never once the lector up ahead has been heard")
	leave_standards()
	reset()
