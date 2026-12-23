## Survival's rites (spells 43–59), on top of the shared navigation and inspection:
## the was-sceptres (43), the gate and the mummy (44–46), the dwelling (47), the walk upside
## down (50–52), the two offering tables (52, 53: offering_tables.gd), and the water of the two
## sycamores (57, 59). The plan is Survival's Plan page in Notion.
## Placeholders: the order of the water lines (59) and eating filth (52) are stand-ins until
## they are decided.
extends "res://scripts/walk/walk.gd"

const MINIGAME_VIEW := preload("res://scripts/minigame_view.gd")
const STREAM := preload("res://scripts/water_stream.gd")

# Frame lines and vignettes, in strip px.
const SPLICE_43_44 := 8641.5     ## the door turns black once he has passed this (he stays the worshipper)
const LINE_44_45 := 8127.0       ## barred: the gate is the only way on
const LINE_45_46 := 7832.0       ## after the mummy, there is no way back right
const SPLICE_50_51 := 5708.5     ## he comes through it upside down
const LINE_51_52 := 5450.5       ## headlong into 52, he eats filth
const HALF := 75.0               ## about half the walking figure's width

const FIG := "res://assets/survival/figures/"
const LOOKS := {
	"43": preload(FIG + "avatar_43.png"),
	"48": preload(FIG + "avatar_48.png"),
	"50": preload(FIG + "avatar_50.png"),
}
## Looks whose head can fall: [the figure without its head, the head, the whole look's key in level.avatars,
## which way they are drawn facing].
const HEADS := {
	"43": ["spell43_worshipper", "spell43_head", "avatar_43", -1],
	"48": ["spell48_walking_man", "spell48_head", "avatar_48", 1],
	"50": ["spell50_walking_man", "spell50_head", "avatar_50", -1],
}
## The figures the avatar stands in for; their drawings are hidden.
const PLAYED := ["spell44_staff_bearer", "spell46_staff_bearer",
	"spell48_walking_man", "spell49_staff_bearer", "spell50_walking_man", "spell51_walking_man"]
const PLAYED_PIECES := ["spell43_head", "spell44_head", "spell48_head", "spell50_head", "spell51_head"]
## Figures with drawings cut out of them (_parts): hit, glowed and read as one.
## The breath bearers (their figures) and the raised hand each holds its sail up with.
const BREATH_HANDS := {"spell54_breath": "spell54_sail", "spell55_breath": "spell55_sail", "spell56_ankh": "spell56_sail",
	"spell58_drinking": "spell58_sail", "spell60_breath": "spell60_sail", "spell61_breath": "spell61_sail", "spell62_breath": "spell62_sail"}
const PARTED := ["spell45_mummy", "spell50_mound", "spell52_seated_man", "spell53_seated_man", "spell63_fire",
	"spell47_caption_1038", "spell48_caption_1041", "spell45_caption_1033", "spell50_caption_1046", "spell52_caption_1049", "spell59_caption_1071",
	"spell58_caption_1069", "spell57_caption_1070", "spell54_caption_1059"]
const DISSOLVE := preload("res://scripts/dangers/dissolve.gdshader")
const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const FIGURE_SHADER := preload("res://scripts/figure.gdshader")
const PAD := 2
## The looks whose picture ends at its last ink row stand this many px above the ground line, so their feet rest on the
## ground rule as the worshipper's do (his picture has transparent rows under his feet). Only upright: turned over, his head
## is what meets the ground.
const FEET_LIFT := {"48": 6.0, "50": 3.0}
const TABLES := preload("res://scripts/survival/offering_tables.gd")
const BREATHS := preload("res://scripts/survival/breaths.gd")
const WIDEN := preload("res://scripts/survival/widen.gd")
const ENDING63 := preload("res://scripts/survival/ending63.gd")
const BLOCKS50 := preload("res://scripts/survival/blocks50.gd")
const VIGNETTE_FRAME := preload("res://scripts/vignette_frame.gd")
const DANGERS := preload("res://scripts/dangers/dangers.gd")
## The strip's rules (under the caption band, the ground rule, the line under it) and its caption band, as
## Dangers' level.json lists its own: the two strips are drawn alike.
const RULES := [[180.0, 186.0], [526.0, 532.0], [540.0, 546.0]]
const CAPTION := [50.0, 180.0]

## The sceptres behind him (relative to the avatar's carrying frame, his sprite's position), one
## pose per sceptre: as laid out on a copy of the 43 avatar in the editor.
const SCEPTRE_POSES := [Vector2(25.0, -295.0), Vector2(37.0, -295.0), Vector2(47.0, -294.0)]
const SCEPTRE_TILT := 0.0
const SCEPTRE_REACH := 8.0      ## the sceptres are hit anywhere in the box round the three, grown this much (px): their strokes are thin

## Where each sceptre left behind stands in the pylon (strip px, as laid out in
## the editor); he comes back between them
const IMPRINT_AT := [Vector2(7367.0, 210.0), Vector2(7379.0, 210.0), Vector2(7389.0, 211.0)]
const RESPAWN_X := 7363.0
const CLAIM_MOST := 2            ## the most sceptres that stand in the pylon (the first spots in IMPRINT_AT)

# 45: steadying the mummy (tapping [space], the tm sign "not" flashing, against its growing rocking)
const MUMMY_START := 0.146       ## rad: its swing forward when he becomes the mummy (the bar starts half full: halfway between MUMMY_STILL and MUMMY_FALL)
const MUMMY_GROW := 0.06         ## rad/s the swing grows by itself
const MUMMY_CLICK := 0.012       ## rad each tap of [space] takes off (break-even = 5 taps/s)
const MUMMY_FALL := 0.28         ## rad: a swing this wide and it falls over, against the 44|45 line
const MUMMY_LEAN := 235.0        ## px up from its feet to where it meets that line, leaning on it
const HEAD_GRAVITY := 1700.0     ## px/s² its head falls with once the line has knocked it off
const HEAD_KICK := Vector2(-90.0, -200.0)   ## px/s the blow gives it: back from the line, and up
const HEAD_BOUNCE := 0.35        ## share of its speed a landing keeps
const HEAD_ROLL_DRAG := 6.0      ## 1/s the roll along the ground slows by
const HEAD_STEP := 1.0 / 120.0   ## s a step of its path is worked out in
const HEAD_TURN := 1.6           ## rad it has turned by the time it lies still (on its side)
const TM_HOLD := 0.12            ## s the tm sign stays red after a click, then fades back over TM_FADE
const TM_FADE := 0.25
const MUMMY_STILL := 0.012       ## rad: a swing this small and it stands still in Anubis's hands
const MUMMY_PERIOD := 1.3        ## s for one rock forward and back
const MUMMY_BACK := 0.3          ## share of the swing it leans back, into Anubis's hands
const DARK := 0.6                ## s for the screen to go dark or come back
## 45: the bar that shows how steady the mummy is, screen px: an upright papyrus box behind Anubis's back, its ink
## hatching rising as the swing dies down, a line along the top of the hatching, no words. Below GAUGE_DANGER of
## steady, the frame turns red. (Drafted in mockups/mummy-steadiness-indicator.html, version B.)
const GAUGE_SIZE := Vector2(26.0, 228.0)
const GAUGE_BEHIND := 50.0       ## px between the bar's right edge and Anubis's back
const GAUGE_LIFT := 8.0          ## px between the bar's foot and the ground rule
const GAUGE_FRAME := 3           ## px, the frame's line
const GAUGE_HATCH := 4.0         ## px, the width of a hatch line (across the line)
const GAUGE_HATCH_GAP := 4.0     ## px, the gap between hatch lines
const GAUGE_CAP := 3             ## px, the line along the top of the hatching
const GAUGE_DANGER := 1.0 / 3.0  ## the frame turns red below this share of steady

# 44: the black door, and what the gate does to him
const DOOR_FADE := 1.4           ## s the black door takes to come in, as he passes 43|44
const DOOR_CLICKABLE := 0.5      ## how much of it must be there (alpha) before it can be clicked
const GATE_Z := 3                ## the sceptres on his back, at the gate: over the black door, under his picture (z 4)
const CRUMBLE_WAIT := 0.4        ## s a figure stands whole before it reddens and crumbles
const CRUMBLE_RED := 0.3         ## s it takes to redden ...
const CRUMBLE_TIME := 1.4        ## ... and then to crumble away

# 51: dying upside down
const DEATH_DROP := 30.0         ## px the headless body drops further once the head has come off
const HEAD_ROLL := 36.0          ## px the head pops off along the ground, the way he faced
const HEAD_HOP := 16.0           ## px it hops up on the way

# 57: holding him under the water
const STREAM_FLOW := preload("res://scripts/survival/stream_flow.gdshader")   ## the 57 stream sways, and breaks up where his hands miss it
const STREAM57_RUN := 0.5        ## s the water takes to run from the vase to his hands once [enter] begins it
const FRAY_RATE := 6.0           ## per s the stream's end breaks up as his hands leave it, and comes together as they return
const BEND_SINK := 0.9           ## rad/s² he bends lower when let go
const BEND_LIFT := 1.5           ## rad/s² Space raises him
const BEND_SPEED := 0.6
const BEND_LOW := -0.7
const BEND_HIGH := 0.35
const BEND_WINDOW := 0.09        ## rad either side of as drawn: his hands are in the stream
const TRAY_FILL := 8.0           ## s in the stream for the tray to come all the way out
const TRAY_DRAIN := 0.4          ## of the tray per s out of the stream ...
const TRAY_KEEP := 0.6           ## ... never below this share of the furthest it reached
const BEND := preload("res://scripts/survival/bend.gdshader")
const BEND_PAD := 60             ## room round the 57 man's picture for his bend (px)
const BEND_BAND := 24.0          ## px above his waist over which the bend eases in (bend.gdshader `band`)
const DROP_EVERY := 0.05         ## s between drops off the stream when his hands miss it
const DROP_FALL := 900.0         ## px/s² they fall at

# 59: the water lines
const NOTE_IDS := ["survival.59.note.1", "survival.59.note.2", "survival.59.note.3", "survival.59.note.4",
	"survival.59.note.5", "survival.59.note.6"]   ## each water line's own pitch: the i-th line in LINE_ORDER sounds the i-th
const LINE_ORDER := ["spell59_mw2", "spell59_mw5", "spell59_mw6", "spell59_mw1", "spell59_mw3", "spell59_mw4"]  ## the order they flash and must be clicked: fixed, not a regular zigzag down the two columns
const GLOW_WAIT := 1.2           ## s a minigame's success glow shows before he comes back (the glow takes UI.SUCCESS_IN to come up)
const ARENA_PAN := 0.4    ## s the view takes to centre on a minigame's vignette before it opens out (50)
const FLASH := 0.9        ## s each water line of 59 stays red as the sequence shows it
const FLASH_GAP := 0.3    ## s between one line and the next
const ZOOM59 := 0.6       ## s the camera takes to move in on the lines, or back out
const ZOOM59_MARGIN := 60.0   ## screen px kept round the 59 caption when zoomed in
const ZOOM59_CLOSER := 1.2    ## how much closer than the caption's fit the zoom comes

enum Mode { WALK, SCENE, FLIP, WATER57, TABLE, MUMMY, ENDING63, BLOCKS50, LINES59 }

var pieces := {}                 ## piece key -> saved Sprite2D
var mode := Mode.WALK
var gate_used := false
var claimed := false             ## the dwelling (47), claimed with the seat sign in its caption
var claim_count := 0             ## sceptres left at the pylon when he claimed
var _imprints: Array[Sprite2D] = []   ## 47: the sceptres standing up out of the pylon
var upside := false
var _sceptres: Array[MoveableObject] = []
var _carried: Array[MoveableObject] = []
var _masked := {}
var _dying: Sprite2D             ## the worshipper crumbling at the black door
var _look := ""
var _dark: ColorRect
var _head_path := PackedVector2Array()   ## 45: where its head goes once it is knocked off
var _head_turns := PackedFloat32Array()
var _head_tween: Tween
var _knife_pulsing := false      ## 50: the knife sign is pulsing on the scroll (the game takes it over, plain)
var _tm_flash: Tween             ## 45: the red flash of the tm sign
var _gauge: Control              ## 45: the steadiness bar, on screen only while he is the mummy
var _gauge_hatch: ImageTexture   ## its hatching, made when it is first drawn
var _dark_fade: Tween
var _door_fade: Tween
var _special_glows: Array[Sprite2D] = []
var _was_x := 0.0
var _flip_from := 0.0
var _bend := 0.0
var _bend_v := 0.0
var _tray := 0.0
var _tray_best := 0.0
var _bend_tween: Tween
var _trace_lifting := false
var _bending := false            ## 57: he is under the water and must be held up
var _bend_waiting := false       ## 57: the view is open and the water waits for [enter]
var _stream_wait := 0.0          ## 57: s of its run left before the water reaches his hands
var _fray := 0.0                 ## 57: how far the stream's end has broken up (0 landing in his hands, 1 missing them)
var _lift_ready := true          ## 57: [enter] began it, so a lift counts only once the key has been let go
var _told57 := {}                ## 57: the feedback lines already said this attempt
var _mummy_waiting := false      ## 45: the view is open and the swaying waits for [enter]
var _drops: Array = []           ## 57: {pos, vel, life, kind} off the stream, falling or splashing
var _drip_clock := 0.0
var _spent45: MoveableObject
var _swing := 0.0                ## 45: how far the mummy rocks forward (rad)
var _rock_phase := 0.0
var _head_at := Vector2.ZERO     ## 45: where the mummy's head sits on its body, as drawn
var _drop_layer: Node2D          ## draws them, above the 57 figures
var _man_image: Image            ## the 57 man (padded), to see where a drop meets him
var _solved := {}
var _sequence_busy := false
var _run := 0                    ## bumped on restart: pending timers of an older run do nothing
var _ready_done := false
var tables = TABLES.new(self)    ## 52, 53: the seated man at his altar
var breaths = BREATHS.new(self)  ## 54–62: the sails for the seven raised hands
var widen = WIDEN.new(self)      ## a minigame's vignette opens out a little (widen.gd)
var ending = ENDING63.new(self)  ## 63: the ending once every game is won: the pour and the wave (ending63.gd)
var blocks = BLOCKS50.new(self)  ## 50: the execution blocks (blocks50.gd)
var arena                        ## 50: the vignette opened out across the screen, as in Dangers (vignette_frame.gd)
var arena_state := {}            ## its state while it is open (empty when not)
var _arena_tween: Tween
var _arena_token := 0            ## bumped on each opening and each end: a stale opening does nothing
var _press_at := Vector2.INF     ## where a drag of a carried sail began (a click reads it)

@onready var _door_x: float = $Figures/Spell44/DoorDark.get_global_rect().get_center().x


func _ready() -> void:
	for node in $Figures.find_children("*", "Sprite2D", true, false):
		if node.has_meta("piece_id"):
			pieces[node.get_meta("piece_id")] = node
	super._ready()
	# dev: start past the gate, the two sceptres on his back (with --at= for where)
	if "--past-gate" in OS.get_cmdline_user_args():
		_take_sceptres()
		_lose_sceptre()
		gate_used = true
		avatar.min_x = min_x()
		avatar.max_x = LINE_45_46 - HALF
		upside = "--upside" in OS.get_cmdline_user_args()
	_was_x = avatar.position.x      # a dev jump (--at=) is no walk across the lines
	# dev: straight into the mummy game (45), three sceptres taken
	if "--mummy" in OS.get_cmdline_user_args():
		_take_sceptres()
		avatar.position.x = $Figures/Spell44/DoorDark.get_global_rect().get_center().x
		_was_x = avatar.position.x
		_enter_gate()
	Scroll.resume(self)


func _setup_rites() -> void:
	_ready_done = true
	avatar.process_priority = -1          # he moves before the level adjusts his pose
	for i in 3:
		var obj := MoveableObject.new()
		obj.name = "Sceptre%d" % (i + 1)
		add_child(obj)
		obj.setup("spell43_sceptres", pieces["spell43_sceptre%d" % (i + 1)])
		obj.carriable = true
		obj.worn_z_index = 0   # behind him: drawn before the avatar, which is filled opaque
		_sceptres.append(obj)
	# 47: the imprints of the sceptres he will get back, standing up out of the pylon
	var shrine: Sprite2D = figures.spell47_bird_shrine
	for i in IMPRINT_AT.size():
		var imprint := Sprite2D.new()
		imprint.texture = pieces["spell43_sceptre%d" % (i + 1)].texture
		imprint.centered = false
		imprint.position = IMPRINT_AT[i]
		shrine.add_sibling(imprint)
		shrine.get_parent().move_child(imprint, shrine.get_index())   # behind the pylon
		_imprints.append(imprint)
	# the pylon is opaque over their lower part: a copy of it filled with the papyrus, under the drawing
	var solid := Sprite2D.new()
	solid.centered = false
	solid.position = shrine.position - Vector2(PAD, PAD)
	_dress_texture(solid, FIGURE_MASK.create_texture(shrine.texture, PAD))
	shrine.add_sibling(solid)
	shrine.get_parent().move_child(solid, shrine.get_index())
	# 57: his picture gets room to bend into, and the bend shader (bend.gdshader)
	var man: Sprite2D = pieces.spell57_man
	var src := man.texture.get_image()
	src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	_man_image = Image.create(src.get_width() + 2 * BEND_PAD, src.get_height() + 2 * BEND_PAD, false, Image.FORMAT_RGBA8)
	_man_image.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(BEND_PAD, BEND_PAD))
	man.texture = ImageTexture.create_from_image(_man_image)
	man.offset = -Vector2(BEND_PAD, BEND_PAD)
	var mat := ShaderMaterial.new()
	mat.shader = BEND
	mat.set_shader_parameter("waist", _waist() - man.global_position + Vector2(BEND_PAD, BEND_PAD))
	mat.set_shader_parameter("band", BEND_BAND)
	man.material = mat
	_drop_layer = Node2D.new()
	_drop_layer.z_index = 3
	_drop_layer.draw.connect(_draw_drops)
	$Figures/Spell57.add_child(_drop_layer)
	var layer := CanvasLayer.new()
	layer.layer = hud.layer
	_gauge = Control.new()
	_gauge.size = GAUGE_SIZE
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gauge.visible = false
	_gauge.draw.connect(_draw_gauge)
	layer.add_child(_gauge)
	_dark = ColorRect.new()
	_dark.color = UI.INK
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark.modulate.a = 0.0
	layer.add_child(_dark)
	add_child(layer)
	move_child(layer, hud.get_index())
	for id in PLAYED:
		figures[id].visible = false
		_descriptions.entries.erase(id)
	# what he carries is described too, though it is no figure of the scene
	var registry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/survival/registry.json"))
	_descriptions.entries["spell43_sceptres"] = registry.entries.spell43_sceptres
	_descriptions.entries["breath_sign"] = registry.entries.breath_sign
	for key in PLAYED_PIECES:
		pieces[key].visible = false
	var flow := ShaderMaterial.new()
	flow.shader = STREAM_FLOW
	pieces.spell57_stream.material = flow
	_head_at = pieces.spell45_mummy_head.position
	tables.setup()
	widen.setup()
	pieces.breath_loc2.z_index = $WallText.z_index + 1      # drawn in 57's column: over its papyrus, so that it glows there
	arena = VIGNETTE_FRAME.new(self, $Strip.texture, $Papyrus.material)
	move_child(arena.node, $Figures.get_index())
	ending.setup()
	blocks.setup()


# ---------------------------------------------------------------- saving (the menu button)

## What the menu button keeps: the sceptres he carries and whether the gate and the dwelling are behind him, the games won,
## the sails (found, in his hands, on the pylon, in the raised hands), the Journal and where he stands. A game under way is
## not kept: he stands at its place, as when it is left (the mummy game is left at the door, with the sceptre it took). Empty
## when nothing is won, found or read.
func save_state() -> Dictionary:
	if Scroll.viewing or not _ready_done:
		return {}
	var x := avatar.position.x
	var gate := gate_used
	var sceptres := _carried.size()
	match mode:
		Mode.MUMMY:
			gate = false
			sceptres += 1 if _spent45 != null else 0
			x = _door_x     # the opened vignette has moved the neighbouring door
		Mode.WATER57:
			x = stand_marker(57).global_position.x
		Mode.BLOCKS50:
			x = stand_marker(50).global_position.x
		_:
			if not tables.g.is_empty():
				x = stand_marker(tables.g.sp).global_position.x
	if _solved.is_empty() and breaths.taken.is_empty() and journal.is_empty() and sceptres == 0:
		return {}
	return {"x": x, "gate": gate, "sceptres": sceptres, "claimed": claimed, "claim_count": claim_count, "upside": upside,
		"solved": _solved.keys(), "taken": breaths.taken.keys(), "filled": breaths.filled.keys(),
		"carried": _sail_keys(breaths.carried + breaths.flying), "on_pylon": _sail_keys(breaths.on_pylon),
		"journal": journal, "hud_journal": hud.journal_snapshot()}


## Where each sail was found, in the order he holds them: the sign (breath_loc1-4) whose drawing it carries. The rewards
## of the games are drawn as breath_loc1.
func _sail_keys(sails: Array) -> Array:
	return sails.map(func(obj: MoveableObject) -> String: return BREATHS.LOCS.filter(func(k): return pieces[k].texture == obj.sprite.texture)[0])


## Older saves kept only a count. They restored every sail with the first drawing.
func _saved_sail_keys(value: Variant) -> Array:
	if value is Array:
		return value
	var keys := []
	keys.resize(int(value))
	keys.fill("breath_loc1")
	return keys


## Puts a saved run back on a freshly reset level: no animation, message or sound.
func load_state(state: Dictionary) -> void:
	gate_used = state.gate
	claimed = state.claimed
	claim_count = int(state.claim_count)
	upside = state.upside
	for i in int(state.sceptres):
		_sceptres[i].wear(avatar, Transform2D(SCEPTRE_TILT, SCEPTRE_POSES[i]))
		_carried.append(_sceptres[i])
	_mend_carried()
	if claimed:
		for obj in _sceptres:
			obj.sprite.visible = false
		pieces.spell47_ba.visible = true
		_set_imprints()
	for n in state.solved:
		_solved[int(n)] = true
	for sp in [52, 53]:      # a won table game leaves his seated man drawn
		if _solved.has(sp):
			tables.rigs[sp].body.visible = true
			tables.rigs[sp].hips.visible = true
	if _solved.has(57):       # the water is caught, the man stays
		pieces.spell57_man.visible = true
		STREAM.set_share(pieces.spell57_stream, 0.0)
	if _solved.has(59):       # the water flows, the seated man stays
		pieces.spell59_seated_man.visible = true
		STREAM.set_share(pieces.spell59_stream, 1.0)
	for key in state.taken:
		breaths.taken[key] = true
	breaths.show_taken()
	for key in state.filled:
		breaths.filled[key] = true
		pieces[key].visible = true
		pieces[key].modulate.a = 1.0
	var on_pylon := _saved_sail_keys(state.on_pylon)
	for key in on_pylon:      # dead with the dwelling claimed: the sails lie on the pylon (to_pylon takes all he carries)
		breaths.give_sail(pieces[key].texture, Vector2.INF, true)
	if not on_pylon.is_empty():
		breaths.to_pylon()
	for key in _saved_sail_keys(state.carried):
		breaths.give_sail(pieces[key].texture, Vector2.INF, true)
	journal.assign(state.journal)
	hud.journal_restore(state.hud_journal)
	avatar.min_x = min_x() if gate_used else _gate_barrier()
	avatar.max_x = LINE_45_46 - HALF if gate_used else max_x()
	avatar.position.x = clampf(state.x, avatar.min_x, avatar.max_x)
	_was_x = avatar.position.x
	_set_look(_walking_look())
	_update_camera(1.0)


# ---------------------------------------------------------------- restart and death

func reset() -> void:
	claimed = false             # starting over (the restart button) forgets the dwelling too
	claim_count = 0
	super.reset()
	if not Scroll.viewing:      # viewing: the scroll as drawn, with no rites (_ready_done stays false)
		_restart()


## Back to the start of the level, as at the beginning (the Journal is kept).
func _restart() -> void:
	if not _ready_done:
		_setup_rites()
	_run += 1
	_lit59.clear()
	_zoom59 = {}
	if _win59:
		_win59.kill()
		_win59 = null
	mode = Mode.WALK
	gate_used = false
	upside = false
	_solved.clear()
	_sequence_busy = false
	_clear_dark()
	_spent45 = null
	for obj in _sceptres:
		_stop_crumble(obj)
		obj.worn_z_index = 0
		obj.reset()
		obj.sprite.visible = true
		obj.sprite.modulate = Color.WHITE
		obj.sprite.material = null
	_carried.clear()
	_mend_avatar()
	avatar.stop()
	avatar.position = _start
	avatar.facing = -1
	avatar.scale = Vector2.ONE
	avatar.modulate = Color.WHITE
	avatar.visible = true
	avatar.keys = true
	avatar.upturn = 1.0
	avatar.min_x = _gate_barrier()
	avatar.max_x = max_x()
	_was_x = avatar.position.x
	_put_door(false)
	_reset_mummy()
	pieces.spell47_ba.visible = claimed
	_set_imprints()
	breaths.reset()
	_stop_bend_tween()
	_bending = false
	_bend_waiting = false
	_mummy_waiting = false
	_bend = 0.0
	_bend_v = 0.0
	_tray = 0.0
	_tray_best = 0.0
	_drops.clear()
	_set_bend(0.0)
	_stop_man57()
	pieces.spell57_man.visible = false      # drawn only once he has joined the game, and after it
	pieces.spell57_man.modulate = Color.WHITE
	_set_tray(0.0)
	STREAM.set_share(pieces.spell57_stream, 0.15)
	_stream_wait = 0.0
	_set_fray(0.0)
	# 59: the chair is empty and no water flows
	pieces.spell59_seated_man.visible = false
	pieces.spell59_seated_man.modulate = Color.WHITE
	STREAM.set_share(pieces.spell59_stream, 0.0)
	for key in LINE_ORDER:
		pieces[key].modulate = Color.WHITE
	tables.reset()
	ending.reset()
	blocks.reset()
	_arena_done()
	widen.close(true)
	_set_look(_walking_look())
	_update_avatar_look()


## Lost: his head falls, and what is left of him reddens and crumbles. Then back to the start
## (or, once the dwelling is claimed, to 47).
## Upside down (eating filth) the body and head stay upside down: the head, at the ground end, pops off
## along the ground the way he faced, and the body drops a little further.
func _die(head_look: String, body_at: Vector2, facing: int, message := "survival.died") -> void:
	mode = Mode.SCENE
	avatar.keys = false
	avatar.stop()
	var turned: bool = avatar.upturn < 0.0
	var parts := _headless(head_look, body_at, facing, turned)
	avatar.visible = false
	var body: Sprite2D = parts[0]
	var head: Sprite2D = parts[1]
	var run := _run
	var t := create_tween()
	if turned:
		var rest := head.position
		t.tween_method(func(p: float): head.position = rest + Vector2(facing * HEAD_ROLL * p, -HEAD_HOP * 4.0 * p * (1.0 - p)), 0.0, 1.0, 0.5)
		t.parallel().tween_property(body, "position:y", body.position.y + DEATH_DROP, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	else:
		t.tween_property(head, "position:y", body_at.y - head.texture.get_height() / 2.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(head, "rotation", 1.6 * -facing, 0.5)
	t.tween_callback(func(): Sound.play("survival.head_drop"))      # the head lands
	t.tween_interval(0.4)
	t.tween_callback(func():
		for part in parts:
			_crumble(part))
	t.tween_interval(1.9)
	t.tween_callback(func():
		for part in parts:
			part.queue_free()
		if run != _run:
			return
		hud.say("Scribe", _hints.message(message))
		_after_death())


## The worshipper as drawn (a plain picture, which crumbles: the avatar's own texture is an ink mask that
## would crumble as a box) stands where he stood, and the avatar is hidden.
func _loose_worshipper() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = LOOKS["43"]
	s.centered = true
	s.flip_h = avatar.facing == 1
	s.position = avatar.position + Vector2(0.0, -s.texture.get_height() / 2.0)
	s.z_index = 4
	add_child(s)
	avatar.visible = false
	_dying = s
	return s


## He is whole again: the crumbling picture is gone and he stands in its place.
func _mend_avatar() -> void:
	if is_instance_valid(_dying):
		_dying.queue_free()
	_dying = null
	avatar.visible = true


## The look's body without its head and the head, as loose sprites standing where he stood.
## `turned`: upside down, about the middle of his drawing, as the avatar is turned.
func _headless(look: String, at: Vector2, facing: int, turned := false) -> Array[Sprite2D]:
	var spec: Array = HEADS[look]
	var whole: Dictionary = level.avatars[spec[2]]
	var out: Array[Sprite2D] = []
	for i in 2:
		var key: String = spec[i]
		var it: Dictionary = level.figures[key] if i == 0 else level.pieces[key]
		var s := Sprite2D.new()
		s.texture = pieces[key].texture if i == 1 else load(FIG + key + ".png")
		s.centered = true
		var local := Vector2(it.x - whole.x - whole.w / 2.0 + it.w / 2.0, it.y - whole.y - whole.h + it.h / 2.0)
		if facing != spec[3]:
			local.x = -local.x
			s.flip_h = true
		if turned:
			local.y = -whole.h - local.y
			s.flip_v = true
		s.position = at + local
		s.z_index = 4
		add_child(s)
		out.append(s)
	return out


## A drawing reddens and crumbles away (scripts/dangers/dissolve.gdshader).
func _crumble(sprite: Sprite2D, then := Callable()) -> Tween:
	var mat := ShaderMaterial.new()
	mat.shader = DISSOLVE
	UI.dissolve(mat)
	sprite.material = mat
	var t := sprite.create_tween()
	t.tween_property(sprite, "modulate", UI.inked(UI.RED), CRUMBLE_RED)
	t.tween_method(func(v: float): mat.set_shader_parameter("amount", v), 0.0, 1.05, CRUMBLE_TIME)
	if then.is_valid():
		t.tween_callback(then)

	return t


## The last sceptre on his back is lost: it reddens and crumbles where it is, on his back.
func _lose_sceptre() -> MoveableObject:
	if _carried.is_empty():
		return null
	var obj: MoveableObject = _carried.pop_back()
	if claimed:
		_set_imprints()
	else:
		obj.set_meta("crumble", _crumble(obj.sprite, func(): obj.sprite.visible = false))
	return obj


func _stop_crumble(obj: MoveableObject) -> void:
	if obj.has_meta("crumble"):
		var tween: Tween = obj.get_meta("crumble")
		tween.kill()
		obj.remove_meta("crumble")


func _fade_dark(to: float) -> Tween:
	if _dark_fade:
		_dark_fade.kill()
	_dark_fade = create_tween()
	_dark_fade.tween_property(_dark, "modulate:a", to, DARK)
	return _dark_fade


func _clear_dark() -> void:
	if _dark_fade:
		_dark_fade.kill()
		_dark_fade = null
	_dark.modulate.a = 0.0


## The black door comes in gradually (once: he can walk to and fro over the line, it does not start again).
func _show_door() -> void:
	var door: ColorRect = $Figures/Spell44/DoorDark
	if door.visible:
		return
	door.visible = true
	door.modulate.a = 0.0
	_door_fade = create_tween()
	_door_fade.tween_property(door, "modulate:a", 1.0, DOOR_FADE)


## The black door there at once, fully, or away (and no fade running).
func _put_door(shown: bool) -> void:
	if _door_fade:
		_door_fade.kill()
		_door_fade = null
	var door: ColorRect = $Figures/Spell44/DoorDark
	door.visible = shown
	door.modulate.a = 1.0


# ---------------------------------------------------------------- avatar looks

## The nearest he stands to the barred line before the gate: as the worshipper, his picture touching it.
func _gate_barrier() -> float:
	return LINE_44_45 + _masked_look("43").get_width() / 2.0


func _walking_look() -> String:
	return "48" if gate_used else "43"


func _masked_look(look: String) -> Texture2D:
	if not _masked.has(look):
		var picture: Texture2D = LOOKS[look]
		if HEADS[look][3] == 1:
			# Mirror a copy so the cached texture still faces as drawn.
			var image: Image = picture.get_image().duplicate()
			if image.is_compressed():
				image.decompress()
			image.flip_x()
			picture = ImageTexture.create_from_image(image)
		_masked[look] = FIGURE_MASK.create_texture(picture, PAD)
	return _masked[look]


func _set_look(look: String) -> void:
	_look = look
	var old_offset: float = avatar.sprite.offset.y
	_dress_texture(avatar.sprite, _masked_look(look))
	avatar.sprite.offset = Vector2(0, -avatar.sprite.texture.get_height() / 2.0 + PAD)
	avatar.sprite.position.y += (avatar.sprite.offset.y - old_offset) * (1.0 - avatar.upturn)


## A figure.gdshader drawing: opaque, filled with the papyrus.
func _dress_texture(sprite: Sprite2D, texture: Texture2D) -> void:
	sprite.texture = texture
	if not sprite.material is ShaderMaterial or (sprite.material as ShaderMaterial).shader != FIGURE_SHADER:
		var mat := ShaderMaterial.new()
		mat.shader = FIGURE_SHADER
		UI.paper(mat)
		sprite.material = mat


func _update_avatar_look() -> void:
	var in_blocks := mode == Mode.BLOCKS50
	avatar.sprite.position.x = blocks.drawing_offset(avatar.facing) if in_blocks else 0.0
	var look: String = blocks.LOOK if in_blocks else _walking_look()
	if look != _look:
		_set_look(look)


# ---------------------------------------------------------------- each frame

## After the avatar has set his picture's height for the frame: the looks in FEET_LIFT stand a little higher.
func _lift_feet() -> void:
	avatar.sprite.position.y -= FEET_LIFT.get(_look, 0.0) * clampf((1.0 + avatar.upturn) / 2.0, 0.0, 1.0)


var _camera_lock := {}           ## in a minigame (57, 52, 53, 50): the view, held still
var _man57: Tween                ## 57: the avatar and the bending man cross-fading
var _view_tween: Tween           ## the held view sliding to centre on a vignette (hold_view_at)
var _view_open := 0.0            ## how far the held view is framed closer (set_view_open)
var open_anchor_x := INF         ## the strip x the closer view keeps where it stood on the screen (widen.gd: the middle of the opened vignette)
const OPEN_ROW := 186.0          ## the strip row under the rule under the captions: the picture's top, kept in place by the closer view


## In a minigame the view stays where it was when it began (minigame view, AGENTS.md): it no
## longer follows him or refits as the messages change the HUD's height.
func _update_camera(delta: float) -> void:
	if _ready_done and (mode == Mode.LINES59 or not _zoom59.is_empty()):
		_camera59(delta)
		return
	if not _ready_done or not _in_minigame_view():
		_camera_lock = {}
		if _view_tween:
			_view_tween.kill()
		super._update_camera(delta)
		return
	if _camera_lock.is_empty():
		_camera_lock = {"zoom": camera.zoom, "y": camera.position.y, "x": camera.position.x}
	# an opened-out vignette is framed closer (ScrollCamera.OPEN_ZOOM) with the row under the caption rule kept where it
	# was, so the ground sits lower; the caption band is drawn as it was (band_cover.gd)
	var walking: float = _camera_lock.zoom.x
	var z := walking * lerpf(1.0, SCROLL_CAMERA.OPEN_ZOOM, _view_open)
	var half := get_viewport_rect().size.y / 2.0
	var rule_y: float = (OPEN_ROW - _camera_lock.y) * walking + half
	camera.zoom = Vector2(z, z)
	var x: float = _camera_lock.x
	if is_finite(open_anchor_x):
		x = open_anchor_x - (open_anchor_x - x) * walking / z
	camera.position = Vector2(x, SCROLL_CAMERA.y_keeping(OPEN_ROW, rule_y, half * 2.0, z))


## The held view slides sideways to centre on strip x `x` (once, before the minigame's room opens).
func hold_view_at(x: float, seconds: float) -> void:
	if _camera_lock.is_empty():
		_camera_lock = {"zoom": camera.zoom, "y": camera.position.y, "x": camera.position.x}
	if _view_tween:
		_view_tween.kill()
	_view_tween = create_tween()
	_view_tween.tween_method(func(v: float): if not _camera_lock.is_empty(): _camera_lock.x = v,
		float(_camera_lock.x), x, seconds).set_trans(Tween.TRANS_SINE)


## 0 the view as walking, 1 framed closer (a vignette opening out sets it; it closes with it, and the view is held till then).
func set_view_open(k: float) -> void:
	_view_open = k


## Survival's columns of text, each with its papyrus and ink, are the spells' groups under WallText.
func _text_columns() -> Array:
	return $WallText.get_children()


func _in_minigame_view() -> bool:
	return not tables.g.is_empty() or not arena_state.is_empty() or _view_open > 0.0 \
		or mode in [Mode.WATER57, Mode.MUMMY, Mode.BLOCKS50, Mode.LINES59]


# ---------------------------------------------------------------- 50: the vignette opened out

## A minigame's vignette opens out across the screen as the Dangers fights' do (vignette_frame.gd): the view moves
## once to centre the vignette, then its frame moves out to the edges of the screen, its foot down to the bottom of the
## screen (the floor drops away), and the caption to the middle of the band, at its walking size. The picture below the rule
## under the captions is framed closer (ScrollCamera.OPEN_ZOOM, with that rule's row kept in place, so the ground sits lower)
## as it opens (set_view_open). What lay beyond its sides is pushed out with the lines, as a picture, and the rest is gone at once. `outer`: the
## outer edges of its double lines (strip x); `keep`: the Figures nodes that stay (the game's own); `signs`: the
## caption's sprites (unscaled, uncentred), carried with it.
func open_arena(outer: Vector2, keep: Array, signs: Array, view_x := INF) -> void:
	var st := {"open": 0.0, "signs": signs, "homes": signs.map(func(n): return n.position), "scales": signs.map(func(n): return n.scale), "hidden": [],
		"cam": Vector2(camera.position.x, view_x if is_finite(view_x) else (outer.x + outer.y) / 2.0)}
	_camera_lock = {"zoom": camera.zoom, "x": camera.position.x, "y": camera.position.y}
	arena_state = st
	_arena_token += 1
	var token := _arena_token
	if not is_equal_approx(st.cam.x, st.cam.y):
		hold_view_at(st.cam.y, ARENA_PAN)
		await get_tree().create_timer(ARENA_PAN).timeout
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	if token != _arena_token:
		return
	var lw: float = RULES[0][1] - RULES[0][0]
	var inner: float = 2.0 * lw + VIGNETTE_FRAME.FRAME_GAP + 2.0     # (not the edge of the lines beside it)
	var cell := Rect2(outer.x + inner, CAPTION[0], outer.y - outer.x - 2.0 * inner, CAPTION[1] - CAPTION[0])
	arena.as_drawn(st, outer, CAPTION, RULES, cell)
	var ink: Vector2 = arena.caption_ink(cell, signs.map(func(n): return Rect2(n.position + n.get_rect().position, n.get_rect().size)))
	# the floor drops away as in Dangers: the foot double line moves down to just clear of the speaker's tag
	var bot: float = get_viewport_rect().size.y - hud.bottom_height() - hud.tag_reach() - 4.0
	arena.opened(st, st.frame0.rule, bot, camera.zoom.x, ink)
	arena.take_sides(st, hud.top_height(), get_viewport_rect().size.y - hud.bottom_height())
	for n in $Figures.get_children() + [$WallText, $SpliceLines]:
		if not n in keep and n.visible:
			st.hidden.append(n)
			n.modulate.a = 0.0
	arena.show(st)
	st.shown = true
	_arena_animate(1.0, Callable())


## The vignette closes back as drawn, then `then` (he stands on the scroll again).
func close_arena(then := Callable()) -> void:
	if arena_state.is_empty():
		if then.is_valid():
			then.call()
		return
	_arena_animate(0.0, func():
		_arena_done()
		if then.is_valid():
			then.call())


## At once as drawn (starting over).
func _arena_done() -> void:
	_arena_token += 1
	if _arena_tween:
		_arena_tween.kill()
	if arena_state.is_empty():
		return
	for n in arena_state.hidden:
		n.modulate.a = 1.0
	for i in arena_state.signs.size():
		arena_state.signs[i].position = arena_state.homes[i]
		arena_state.signs[i].scale = arena_state.scales[i]
	arena.hide()
	arena_state = {}
	set_view_open(0.0)


func _arena_animate(to: float, then: Callable) -> void:
	if _arena_tween:
		_arena_tween.kill()
	_arena_tween = create_tween()
	_arena_tween.tween_method(_arena_open, float(arena_state.open), to, DANGERS.CROC_OPEN * absf(to - float(arena_state.open)))
	if then.is_valid():
		_arena_tween.tween_callback(then)


func _arena_open(k: float) -> void:
	if arena_state.is_empty():
		return
	arena_state.open = k
	set_view_open(smoothstep(0.0, 1.0, k))


## Each frame, once the camera has moved: the frame where it is now, the caption's sprites with it.
func _place_arena() -> void:
	if arena_state.is_empty() or not arena_state.has("shown"):
		return
	var p: Dictionary = arena.place()
	var cell: Rect2 = arena_state.cell
	for i in arena_state.signs.size():
		arena_state.signs[i].position = p.at + (arena_state.homes[i] - cell.position) * p.k
		arena_state.signs[i].scale = arena_state.scales[i] * p.k     # (the view is framed closer: the caption keeps its walking size)


## The hint button says nothing while the ending plays, or in a minigame with no hints; in 50 it climbs the side knife's
## ladder. Walking, it steps through the ladder of the
## puzzle he is in (headlong, carrying sails, at the unclaimed dwelling, near a hidden sail), else gives the Find line of the
## nearest unfinished puzzle, else of the first in scroll order that has one; with none (or before the gate), the explore line.
func hint() -> void:
	if not _hint_allowed():
		return
	if Scroll.viewing:
		super.hint()
		return
	if mode == Mode.BLOCKS50:
		hud.say("Hint", _hints.advance("survival.50", "side"), "minigame")
		return
	var line := ""
	var near := 450.0 * _unit
	var x: float = avatar.position.x
	if upside and gate_used:
		line = _hints.advance("survival.51", "upside")
	elif not breaths.carried.is_empty():
		line = _hints.advance("survival.sails", "give")
	elif gate_used and not claimed and absf(x - pieces.spell47_seat.global_position.x) < near:
		line = _hints.advance("survival.47", "claim")
	else:
		var tasks := _hint_tasks()
		var chosen := {}
		for task in tasks:
			if chosen.is_empty() or absf(x - task.x) < absf(x - chosen.x):
				chosen = task
		if not chosen.is_empty() and absf(x - chosen.x) >= near:     # far from all: the first with a Find line (a sail has its find ladder)
			var found := tasks.filter(func(task): return _hints.find(task.id) != "" or task.id == "survival.sails")
			chosen = found[0] if not found.is_empty() else {}
		if chosen.is_empty():
			line = _hints.hint_message(hint_key + ".explore")
		elif chosen.id == "survival.sails":
			line = _hints.advance("survival.sails", "find")
		else:
			line = _hints.find(chosen.id)
	if line != "":
		hud.say("Hint", line)


## The unfinished puzzles beyond the gate, in scroll order (right to left), each at its x; none before the gate is used.
func _hint_tasks() -> Array:
	if not gate_used:
		return []
	var tasks := []
	if not claimed:
		tasks.append({"id": "survival.47", "x": pieces.spell47_seat.global_position.x})
	for n in [50, 52, 53, 57]:
		if not _solved.has(n):
			var at: Node2D = {50: pieces.spell50_sign, 52: pieces.spell52_altar, 53: pieces.spell53_offering_table,
				57: figures.spell57_tree}[n]
			tasks.append({"id": "survival.%d" % n, "x": at.global_position.x})
	for key in BREATHS.LOCS:
		if not breaths.taken.has(key):
			tasks.append({"id": "survival.sails", "x": pieces[key].global_position.x})
	tasks.sort_custom(func(a, b): return a.x > b.x)
	return tasks


## Hint is for walking about and for 50, the one minigame with hints: greyed out in the ending and in the other
## minigames, so it neither clicks nor speaks there.
func _hint_allowed() -> bool:
	return not ending.active and (mode in [Mode.WALK, Mode.SCENE, Mode.FLIP]
		or mode == Mode.BLOCKS50 and _hints.has_hints("survival.50", "side"))


func _trace_can_explore() -> bool:
	return (Scroll.viewing or _ready_done) and mode == Mode.WALK and super._trace_can_explore()


func _process(delta: float) -> void:
	super._process(delta)
	if _ready_done:
		MINIGAME_VIEW.track(self, _in_minigame_view())
	if not _ready_done:
		return
	var x: float = avatar.position.x
	if mode == Mode.WALK:
		_crossings(x)
	if mode == Mode.WATER57:
		_water57(delta)
	if mode == Mode.MUMMY:
		if _mummy_waiting:
			_idle45(delta)
		else:
			_rock45(delta)
	_move_drops(delta)
	_paint59(delta)
	hud.set_hint_enabled(_hint_allowed())
	tables.process(delta)
	if ending.ready_to_start():
		ending.begin()
	ending.process(delta)
	blocks.process(delta)
	_place_arena()
	widen.place_band()
	# 47: the seat sign pulses red until the dwelling is claimed
	var pulse := 0.0 if claimed or not gate_used else 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 5.0)
	pieces.spell47_seat.modulate = Color.WHITE.lerp(UI.inked(UI.RED), pulse)
	# 50: so does the knife sign on the scroll (as Dangers' heka signs do), until the execution blocks are passed; in the game it warns of the side knife
	if arena_state.is_empty() and blocks.g.is_empty():
		pieces.spell50_sign.modulate = Color.WHITE.lerp(UI.inked(UI.RED), 0.0 if _solved.has(50) else 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 5.0))
		_knife_pulsing = true
	elif _knife_pulsing:
		pieces.spell50_sign.modulate = Color.WHITE
		_knife_pulsing = false
	_was_x = x
	if mode == Mode.WALK:
		avatar.upturn = -1.0 if upside and gate_used and x < SPLICE_50_51 else 1.0
	_lift_feet()
	_update_avatar_look()
	breaths.turn()
	_gauge.visible = mode == Mode.MUMMY
	if _gauge.visible:
		# behind Anubis's back (the left edge of his drawing), standing a little off the ground rule, in whole px
		var to_screen := get_canvas_transform()
		var back: float = (to_screen * figures.spell45_mummy.global_position).x
		var ground: float = (to_screen * $Figures/Spell45/Mummy.global_position).y
		_gauge.position = Vector2(roundf(back) - GAUGE_BEHIND - GAUGE_SIZE.x, roundf(ground) - GAUGE_LIFT - GAUGE_SIZE.y)
		_gauge.queue_redraw()


func _crossings(x: float) -> void:
	# through the 50|51 line he comes out upside down
	if _was_x >= SPLICE_50_51 and x < SPLICE_50_51 and gate_used:
		if not upside:
			upside = true
			hud.say_instructions("Scribe", _hints.text("survival.51", "instructions"), "default", func(): return upside and mode == Mode.WALK)
	# headlong into 52
	if upside and _was_x >= LINE_51_52 and x < LINE_51_52:
		_eat_filth()
	if x < SPLICE_43_44 and not gate_used:
		_show_door()


# ---------------------------------------------------------------- picking and input

## Things to do come before figures to look at.
func _pick(point: Vector2) -> String:
	if not _ready_done:
		return super._pick(point)
	if mode == Mode.WALK:
		if upside and avatar.upturn < 0.0 and _avatar_rect().has_point(point):
			return "#flip"
		if _sceptre_box(_sceptres.map(func(o): return o.sprite)).has_point(point):
			return "#sceptres"
		if breaths.carried_at(point):
			return "#sail"
		if not gate_used and $Figures/Spell44/DoorDark.visible and $Figures/Spell44/DoorDark.modulate.a >= DOOR_CLICKABLE:
			var door: Rect2 = $Figures/Spell44/DoorDark.get_global_rect()
			if door.has_point(point):
				return "#door"
		if gate_used and not claimed and _descriptions.hit(pieces.spell47_seat, point):
			return "#claim"
		if breaths.pylon_at(point):
			return "#imprints"
		if _sceptre_box(_imprints).has_point(point):
			return "#pylon_sceptres"
		var loc: String = breaths.loc_at(point)
		if loc != "":
			return "#" + loc
		for sp in [52, 53]:
			if not _solved.has(sp) and not upside and _special_sprites("#seat%d" % sp).any(func(s): return _descriptions.hit(s, point)):
				return "#seat%d" % sp
		if not _solved.has(52) and not upside and _descriptions.hit(pieces.spell52_altar, point):
			return "#spell52_altar"
		if not _solved.has(53) and not upside and _descriptions.hit(pieces.spell53_offering_table, point):
			return "#spell53_offering_table"
		# part for whole, as a heka sign is in Dangers: the knife sign glows alone, and a click says what it is for
		if not _solved.has(50) and not Scroll.viewing and _descriptions.hit(pieces.spell50_sign, point):
			return "#spell50_sign"
		# the game lies beyond the gate: before it is used, its figure is only read
		if gate_used and not _solved.has(50) and _special_sprites("#spell50_mound").any(func(s): return _descriptions.hit(s, point)):
			return "#spell50_mound"
		if not _solved.has(57) and not upside and _descriptions.hit(figures.spell57_tree, point):
			return "#water57"
		if not _solved.has(59) and not _sequence_busy:
			if _line_at(point) != "":
				return "#lines59"     # the six water signs glow together, and a click on any of them begins the game
			if _descriptions.hit(figures.spell59_tree, point):
				return "#tree59"
	if mode == Mode.LINES59:
		return _line_at(point) if not _sequence_busy else ""
	return _pick_figure(point)


## The box round the visible sceptres among `sprites`, grown by SCEPTRE_REACH (empty if none is visible).
func _sceptre_box(sprites: Array) -> Rect2:
	var box := Rect2()
	for s: Sprite2D in sprites:
		if s.is_visible_in_tree():
			var r: Rect2 = s.get_global_transform() * s.get_rect()
			box = r if box.size == Vector2.ZERO else box.merge(r)
	return box.grow(SCEPTRE_REACH) if box.size != Vector2.ZERO else Rect2()


## A figure under the pointer. A drawing cut out of a figure so that it can move (the mummy's body and
## head, a seated man's head, arm and cup) is the figure: it is hit as the figure is. None of them lies
## under a text column.
func _pick_figure(point: Vector2) -> String:
	for id in PARTED:
		if figures[id].is_visible_in_tree() and _parts(id).any(func(s): return _descriptions.hit(s, point)):
			return id
	return super._pick(point)


## The drawings cut out of figure `id`: they glow with it.
func _parts(id: String) -> Array:
	if id == "spell45_mummy":
		return [pieces.spell45_mummy_body, pieces.spell45_mummy_head, pieces.spell45_arm]
	if id == "spell50_mound":
		return [pieces.spell50_knife]
	if id == "spell50_caption_1046":      # the knife sign is part of its caption
		return [pieces.spell50_sign]
	if id == "spell52_caption_1049":      # the sign for filth is part of its caption
		return [pieces.spell52_excrement]
	if id == "spell47_caption_1038":      # the seat sign is part of its caption
		return [pieces.spell47_seat]
	if id == "spell48_caption_1041":      # so are the oar and the feather, the signs for "voice" and "true"
		return [pieces.spell48_oar, pieces.spell48_feather]
	if id == "spell59_caption_1071":      # so are its six water signs
		return LINE_ORDER.map(func(k): return pieces[k])
	if id in ["spell58_caption_1069", "spell57_caption_1070", "spell54_caption_1059"]:      # so is the sail sign in it
		return BREATHS.LOCS.filter(func(k): return BREATHS.HOSTS[k].ends_with(id)).map(func(k): return pieces[k])
	if id == "spell45_caption_1033":      # the sign for "not" is part of its caption
		return [pieces.spell45_tm]
	if id == "spell63_fire":          # the flame burns on the fire stand: they are one drawing of fire (63)
		return [pieces.spell63_flame] if pieces.spell63_flame.visible else []
	var hips := get_node_or_null("Figures/Spell%s/Hips" % id.substr(5, 2))
	var parts: Array = hips.find_children("*", "Sprite2D", true, false) if hips else []
	if id in ["spell52_seated_man", "spell53_seated_man"]:      # his chair is part of him
		parts.append(pieces["spell%s_chair" % id.substr(5, 2)])
	return parts


func _avatar_rect() -> Rect2:
	var h: float = avatar.sprite.texture.get_height()
	var w: float = avatar.sprite.texture.get_width()
	return Rect2(avatar.position.x - w / 2.0, avatar.position.y - h, w, h)


func _set_hover(id: String) -> void:
	if not id.begins_with("#"):
		if id == _hover:
			return
		_clear_special_glow()
		super._set_hover(id)
		for part in (_parts(id) if id in PARTED else []):
			if part.is_visible_in_tree():
				_special_glows.append(UI.hover_glow(part))
		return
	if id == _hover:
		return
	_clear_special_glow()
	super._set_hover("")
	_hover = id
	for sprite in _special_sprites(id):
		_special_glows.append(UI.hover_glow(sprite))
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _clear_special_glow() -> void:
	for g in _special_glows:
		if is_instance_valid(g):
			g.queue_free()
	_special_glows.clear()


func _special_sprites(id: String) -> Array:
	match id:
		"#sceptres":
			return _sceptres.filter(func(o): return o.sprite.visible).map(func(o): return o.sprite)
		"#door":
			return [pieces.spell44_door]
		"#sail":     # the carried sail under the pointer
			var sail: MoveableObject = breaths.carried_at(get_global_mouse_position())
			return [sail.sprite] if sail else []
		"#water57":     # the tree, and the goddess in it, begin the game
			return [figures.spell57_tree]
		"#tree59":     # the tree, and the goddess in it, play the lines' order
			return [figures.spell59_tree]
		"#lines59":
			return LINE_ORDER.map(func(k): return pieces[k])
		"#seat52":     # the chair and the man on it are one figure
			return [pieces.spell52_chair, figures.spell52_seated_man]
		"#seat53":
			return [pieces.spell53_chair, figures.spell53_seated_man]
		"#spell50_mound":
			return [figures.spell50_mound, pieces.spell50_knife]
		"#flip":
			return []
		"#claim":     # part for whole, as the knife sign: while it claims, the seat sign glows alone
			return [pieces.spell47_seat]
		"#spell45_tm":     # so does the sign for "not", while he steadies the mummy
			return [figures.spell45_caption_1033, pieces.spell45_tm]
		"#imprints":
			return breaths.on_pylon.map(func(o): return o.sprite)
		"#pylon_sceptres":
			return _imprints.filter(func(s): return s.visible)
	return [pieces[id.trim_prefix("#")]] if pieces.has(id.trim_prefix("#")) else []


func _input(event: InputEvent) -> void:
	if mode != Mode.FLIP:
		return
	if event is InputEventMouseMotion or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		_flip_input(event)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not _ready_done or hud.is_blocking():
		return
	if mode in [Mode.WATER57, Mode.TABLE, Mode.MUMMY, Mode.BLOCKS50]:
		TRACE.waiting_input(event)     # a key before [enter] begins the game (nothing once it is live)
	match mode:
		Mode.WATER57:
			if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.DRAG):
				_leave57()
				get_viewport().set_input_as_handled()
			elif MINIGAME_VIEW.is_begin(event):
				_begin57()
			return
		Mode.FLIP:
			return
		Mode.TABLE:
			if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
				tables.leave()
				get_viewport().set_input_as_handled()
			elif MINIGAME_VIEW.is_begin(event):
				tables.begin_play()
			return
		Mode.MUMMY:
			if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
				_leave45()
				get_viewport().set_input_as_handled()
			elif MINIGAME_VIEW.is_begin(event):
				_begin45()
			else:
				_mummy_input(event)
			return
		Mode.ENDING63:        # the ending takes no input: nothing to click, no key skips it (as Dangers' ending)
			return
		Mode.BLOCKS50:
			blocks.input(event)
			return
		Mode.LINES59:
			if MINIGAME_VIEW.is_exit(event, MINIGAME_VIEW.Kind.TAKE_PLACE):
				_leave59("quit")
				get_viewport().set_input_as_handled()
			elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				var line := _pick(get_global_mouse_position())
				if line != "":
					TRACE.click(line.trim_prefix("#"), "puzzle_affordance", true)
					_line59(line.trim_prefix("#"))
			return
		Mode.SCENE:
			return
	# A carried sail can be dragged onto an empty raised hand. A click gives it the ordinary reading time.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var at := get_global_mouse_position()
		var sail: MoveableObject = breaths.carried_at(at)
		if event.pressed and sail:
			TRACE.click("breath_sign", "piece", true)
			_press_at = at
			breaths.start_drag(sail, at)
			_descriptions.show("breath_sign", hud, "default", false, sail)
			return
		if not event.pressed and breaths.dragging():
			breaths.drop(at)
			if at.distance_to(_press_at) < 4.0:
				_descriptions.show("breath_sign", hud)
			_press_at = Vector2.INF
			return
	if event is InputEventMouseMotion and breaths.dragging():
		breaths.drag(get_global_mouse_position())
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _click_rite(get_global_mouse_position()):
			return
	super._unhandled_input(event)


func _click_rite(point: Vector2) -> bool:
	var id := _pick(point)
	if not id.begins_with("#"):
		return false
	var reading := id in ["#pylon_sceptres", "#sail"] or (id == "#sceptres" and not _carried.is_empty())
	var target_class := "figure" if reading else "puzzle_affordance"
	TRACE.click(id.trim_prefix("#"), target_class, not reading)
	_use(id, point)
	return true


func _use(id: String, point: Vector2) -> void:
	match id:
		"#sceptres":
			if _carried.is_empty():
				walk_then(pieces.spell43_sceptre3.global_position.x + 80.0, _take_sceptres)
			else:
				_descriptions.show("spell43_sceptres", hud)
		"#sail":
			_descriptions.show("breath_sign", hud)
		"#door":
			var door: Rect2 = $Figures/Spell44/DoorDark.get_global_rect()
			walk_then(door.get_center().x, _enter_gate)
		"#flip":
			mode = Mode.FLIP
			avatar.keys = false
			avatar.stop()
			_flip_from = point.y
		"#water57":
			walk_then(stand_marker(57).global_position.x, _start57)
		"#claim":
			_claim()
		"#breath_loc1", "#breath_loc2", "#breath_loc3", "#breath_loc4":
			var spot: Sprite2D = pieces[id.trim_prefix("#")]
			walk_then(spot.global_position.x + spot.texture.get_width() / 2.0, _take_sail.bind(id.trim_prefix("#")))
		"#imprints":
			walk_then(RESPAWN_X, breaths.take_back)
		"#pylon_sceptres":
			_descriptions.show("spell43_sceptres", hud)
		"#spell52_altar":
			walk_then(stand_marker(52).global_position.x, tables.start.bind(52))
		"#spell53_offering_table":
			walk_then(stand_marker(53).global_position.x, tables.start.bind(53))
		"#spell50_mound":
			walk_then(stand_marker(50).global_position.x, blocks.approach)
		"#spell50_sign":
			hud.say("Scribe", _hints.message("survival.knife_sign"))
		"#seat52", "#seat53":
			var sp := int(id.trim_prefix("#seat"))
			walk_then(stand_marker(sp).global_position.x, tables.start.bind(sp))
		"#tree59":
			walk_then(stand_marker(59).global_position.x, _show_order59)
		_:
			walk_then(stand_marker(59).global_position.x, _enter59)
	_set_hover("")


func record(id: String) -> void:
	_inspect(id, "filled" if breaths.filled.has(BREATH_HANDS.get(id, "")) else "default")      # a bearer awaits his sail until it is in his hand
	if Scroll.viewing:
		return
	var message := ""
	if id == "spell47_bird_shrine" and not claimed:
		message = _hints.text("survival.47", "feedback", "dwelling")
	if message != "":
		var description: Dictionary = _descriptions.line(id)
		hud.say(description.speaker, description.text + " " + message)


# ---------------------------------------------------------------- 47: the dwelling

## The seat sign claims the dwelling and moves his remaining sceptres to the pylon.
func _claim() -> void:
	claimed = true
	claim_count = mini(_carried.size(), CLAIM_MOST)
	_carried.resize(claim_count)
	for obj in _sceptres:
		_stop_crumble(obj)
		obj.sprite.visible = false
	var ba: Sprite2D = pieces.spell47_ba
	ba.visible = true
	ba.modulate.a = 0.0
	create_tween().tween_property(ba, "modulate:a", 1.0, 0.6)
	_set_imprints()
	hud.say("Scribe", _hints.text("survival.47", "success"))


## Each spent sceptre leaves a faint imprint on the pylon.
func _set_imprints() -> void:
	for i in _imprints.size():
		_imprints[i].visible = claimed and i < claim_count
		_imprints[i].modulate = Color.WHITE if i < _carried.size() else UI.inked(UI.FAINT_INK)


## Dead: with the dwelling claimed he comes back at 47, else the level begins again.
func _after_death() -> void:
	if claimed:
		_respawn47()
	else:
		_restart()


## He comes back at 47 as the 46 man, with the claimed sceptres restored at the pylon.
func _respawn47() -> void:
	_run += 1
	mode = Mode.WALK
	upside = false
	_sequence_busy = false
	_clear_dark()
	tables.reset()
	ending.reset()
	blocks.reset()
	_arena_done()
	widen.close(true)
	var x: float = RESPAWN_X
	_mend_avatar()
	avatar.stop()
	avatar.position = Vector2(x, avatar.position.y)
	avatar.facing = -1
	avatar.scale = Vector2.ONE
	avatar.modulate = Color.WHITE
	avatar.visible = true
	avatar.keys = true
	avatar.upturn = 1.0
	avatar.min_x = min_x()
	avatar.max_x = LINE_45_46 - HALF
	_was_x = x
	_carried.clear()
	for i in claim_count:
		_carried.append(_sceptres[i])
	_set_imprints()
	breaths.to_pylon()
	_set_look(_walking_look())
	_update_avatar_look()
	hud.say("Scribe", _hints.text("survival.47", "feedback", "respawn"))


## He stands under the sign: its sail comes to him (once), and is described.
func _take_sail(key: String) -> void:
	if breaths.taken.has(key):
		return
	breaths.take(key)


# ---------------------------------------------------------------- 43: the sceptres

func _take_sceptres() -> void:
	if not _carried.is_empty():
		return
	for i in _sceptres.size():
		var obj := _sceptres[i]
		var pose := Transform2D(SCEPTRE_TILT, SCEPTRE_POSES[i])
		obj.wear(avatar, pose)
		_carried.append(obj)
	_descriptions.show("spell43_sceptres", hud)
	var card: Dictionary = _descriptions.cards.spell43_sceptres        # the Journal's one entry
	_descriptions.add_card("spell43_sceptres", hud, journal, null, card.title, card.text, card.title)


# ---------------------------------------------------------------- 44–46: the gate and the mummy

func _enter_gate() -> void:
	if gate_used or mode != Mode.WALK:
		return
	TRACE.attempt_open("survival.45")
	mode = Mode.SCENE
	avatar.keys = false
	avatar.facing = -1
	var run := _run
	if _carried.is_empty():
		TRACE.attempt_end("failure", {}, "survival.45")
		_die("43", avatar.position, avatar.facing, "survival.gate_died")      # no sceptre to spend: his head falls
		return
	# everything reddens at the doorway: him (as drawn) and every sceptre on his back; then he and the spent
	# sceptre crumble away together, and the sceptres he keeps stay (red, out of sight while he is the mummy)
	var spent: MoveableObject = _carried.pop_back()     # the door has taken it; it is still on his back for a moment
	_spent45 = spent
	var s := _loose_worshipper()
	spent.worn_z_index = GATE_Z             # above the black door, so that they are seen going red against it
	for obj in _carried:
		obj.worn_z_index = GATE_Z
	var t := create_tween()
	t.tween_interval(CRUMBLE_WAIT)
	t.tween_callback(func():
		if run != _run:
			return
		spent.set_meta("crumble", _crumble(spent.sprite, func(): spent.sprite.visible = false))
		_crumble(s)
		for obj in _carried:
			var red := obj.sprite.create_tween()
			red.tween_property(obj.sprite, "modulate", UI.inked(UI.RED), CRUMBLE_RED)
			obj.set_meta("crumble", red))
	t.tween_interval(CRUMBLE_RED + CRUMBLE_TIME + 0.2)
	t.tween_callback(func():
		if run == _run:
			_fade_dark(1.0))
	t.tween_interval(DARK + 0.2)
	t.tween_callback(func():
		if run != _run:
			return
		gate_used = true
		if is_instance_valid(_dying):
			_dying.queue_free()
		_dying = null
		for obj in _carried:
			obj.sprite.visible = false
		_put_door(false)
		avatar.min_x = min_x()
		avatar.position.x = $Figures/Spell45/Mummy.global_position.x
		_fade_dark(0.0)
		_rock_mummy(run))


## He is the mummy now, rocking in Anubis's hands, wider and wider. Tapping [space] (the tm sign, "not",
## flashes with each tap) fast enough steadies it; past MUMMY_FALL it falls over and its head comes off. Once the swing
## is wide enough, a gap opens between Anubis's forward arm and its wig (drawn so in the art).
func _rock_mummy(run: int) -> void:
	_swing = MUMMY_START
	_rock_phase = 0.0
	_update_camera(1.0)              # the view moves once to the mummy, then holds (minigame view)
	get_tree().create_timer(DARK + 0.1).timeout.connect(func():   # (back from the dark first)
		if run != _run:
			return
		mode = Mode.MUMMY
		_mummy_waiting = true
		$Figures/Spell45/Mummy.z_index = widen.layer.z_index + 1   # it may fall into the room opened out
		widen.open(45)
		hud.say_instructions("Scribe", _hints.text("survival.45", "instructions"), "minigame", func(): return mode == Mode.MUMMY))


## [enter]: the swaying begins.
func _begin45() -> void:
	if not _mummy_waiting:
		return
	_mummy_waiting = false
	Sound.play("minigame.begin")
	TRACE.attempt_live("survival.45")


## Before [enter] he sways as he will at the start, without growing, and nothing can topple or steady him.
func _idle45(delta: float) -> void:
	_rock_phase = fmod(_rock_phase + TAU * delta / MUMMY_PERIOD, TAU)
	_sway45()


func _rock45(delta: float) -> void:
	_swing += MUMMY_GROW * delta
	_rock_phase = fmod(_rock_phase + TAU * delta / MUMMY_PERIOD, TAU)
	var lean := _sway45()
	if _swing >= MUMMY_FALL and lean > 0.0:
		_fall45()
	elif _swing <= MUMMY_STILL:
		_steady45()


func _sway45() -> float:
	var lean := sin(_rock_phase)
	$Figures/Spell45/Mummy.rotation = _swing * lean * (1.0 if lean > 0.0 else MUMMY_BACK)
	return lean


## How near the swing is to falling: 0 at MUMMY_STILL (steady), 1 at MUMMY_FALL.
func _gauge_share() -> float:
	return clampf((_swing - MUMMY_STILL) / (MUMMY_FALL - MUMMY_STILL), 0.0, 1.0)


## How steady it is: 0 at MUMMY_FALL, 1 at MUMMY_STILL.
func _gauge_fill() -> float:
	return 1.0 - _gauge_share()


## The frame's colour: ink, red below GAUGE_DANGER of steady.
func _gauge_frame() -> Color:
	return UI.RED if _gauge_fill() < GAUGE_DANGER else UI.INK


## The ink hatching, diagonal ("/") as the plates shade, as one picture the size of the bar's inside; the bar shows its
## bottom part, so the lines hold still while it fills.
func _gauge_hatching() -> ImageTexture:
	var inside := Vector2i(GAUGE_SIZE) - Vector2i(2 * GAUGE_FRAME, 2 * GAUGE_FRAME)
	var image := Image.create(inside.x, inside.y, false, Image.FORMAT_RGBA8)
	for y in inside.y:
		for x in inside.x:
			var along := (x + y + 1.0) / sqrt(2.0)       # px across the lines, from the top left
			if fposmod(along, GAUGE_HATCH + GAUGE_HATCH_GAP) < GAUGE_HATCH:
				image.set_pixel(x, y, UI.INK)
	return ImageTexture.create_from_image(image)


## The bar: a papyrus box, hatching rising from its foot, a line along the top of the hatching, and the frame over it.
func _draw_gauge() -> void:
	if _gauge_hatch == null:
		_gauge_hatch = _gauge_hatching()
	_gauge.draw_rect(Rect2(Vector2.ZERO, GAUGE_SIZE), UI.PAPYRUS)
	var inside := Rect2(Vector2(GAUGE_FRAME, GAUGE_FRAME), GAUGE_SIZE - Vector2(2 * GAUGE_FRAME, 2 * GAUGE_FRAME))
	var rise := roundf(inside.size.y * _gauge_fill())
	if rise > 0.0:
		_gauge.draw_texture_rect_region(_gauge_hatch, Rect2(inside.position.x, inside.end.y - rise, inside.size.x, rise),
			Rect2(0.0, inside.size.y - rise, inside.size.x, rise))
	_gauge.draw_rect(Rect2(inside.position.x, inside.end.y - maxf(0.0, rise - GAUGE_CAP) - GAUGE_CAP, inside.size.x, GAUGE_CAP), UI.INK)
	_gauge.draw_style_box(UI.box(Color(0, 0, 0, 0), _gauge_frame(), GAUGE_FRAME, 0, 0), Rect2(Vector2.ZERO, GAUGE_SIZE))


## Each tap of [space] (not a held key repeating) steadies it; clicks do nothing.
func _mummy_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		click_tm()


## One tap of [space]: the tm sign flashes red, and a little comes off the mummy's swing.
func click_tm() -> void:
	if mode != Mode.MUMMY or _mummy_waiting:
		return
	TRACE.click("spell45_tm", "puzzle_affordance", true)
	_swing = maxf(0.0, _swing - MUMMY_CLICK)
	var tm: Sprite2D = pieces.spell45_tm
	if _tm_flash:
		_tm_flash.kill()          # one flash at a time: an older fade must not pull a new click's red back to white
	tm.modulate = UI.inked(UI.RED)
	_tm_flash = tm.create_tween()
	_tm_flash.tween_interval(TM_HOLD)
	_tm_flash.tween_property(tm, "modulate", Color.WHITE, TM_FADE)


func _steady45() -> void:
	TRACE.attempt_end("win", {}, "survival.45")
	mode = Mode.SCENE
	_set_hover("")
	var run := _run
	var mummy: Node2D = $Figures/Spell45/Mummy
	var t := create_tween()
	t.tween_property(mummy, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		for glowing in [pieces.spell45_mummy_body, pieces.spell45_mummy_head, figures["spell45_mummy"]]:   # the mummy and Anubis
			UI.success_flash(glowing)
		widen.close())
	t.tween_interval(0.8)
	t.tween_callback(func():
		if run == _run:
			_fade_dark(1.0))
	t.tween_interval(DARK + 0.2)
	t.tween_callback(func():
		if run == _run:
			_enter46())


## It falls over forward, away from Anubis, against the frame line, and its head comes off. With a sceptre left he is back
## at the black door as the worshipper (going in again costs one); with none, he dies.
func _fall45() -> void:
	TRACE.attempt_end("failure", {}, "survival.45")
	mode = Mode.SCENE
	_set_hover("")
	var run := _run
	var mummy: Node2D = $Figures/Spell45/Mummy
	var head: Sprite2D = pieces.spell45_mummy_head
	# it leans on the 44|45 line where it is now (pushed out with the vignette)
	var wall: float = widen.cell.y - widen.DOUBLE + widen.WIDEN * widen.amount
	var rest := asin(clampf((wall - mummy.global_position.x) / MUMMY_LEAN, 0.0, 1.0))
	var t := create_tween()
	t.tween_property(mummy, "rotation", rest, 0.25 + 0.3 * rest).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# the blow: the line knocks the head off, and it falls like a thrown thing while the body settles
	t.tween_callback(func():
		_knock_off_head(wall)
		_head_tween.finished.connect(func(): _after_fall45(run)))
	t.tween_property(mummy, "rotation", rest - 0.03, 0.08)
	t.tween_property(mummy, "rotation", rest, 0.08)


## Its head lies still: with a sceptre left he is taken back to the door, with none he crumbles and dies.
func _after_fall45(run: int) -> void:
	var head: Sprite2D = pieces.spell45_mummy_head
	var t := create_tween()
	t.tween_interval(0.6)
	if _carried.is_empty():
		t.tween_callback(func():
			if run == _run:
				_crumble(pieces.spell45_mummy_body)
				_crumble(head))
		t.tween_interval(1.9)
		t.tween_callback(func():
			if run != _run:
				return
			hud.say("Scribe", _hints.message("survival.died"))
			_after_death())
		return
	t.tween_callback(func():
		if run == _run:
			_fade_dark(1.0))
	t.tween_interval(DARK + 0.2)
	t.tween_callback(func():
		if run == _run:
			_back_to_door("fell"))


## Its head, knocked off by the blow against the line at `wall`: it keeps what the fall gave it, bounces on the ground
## and rolls to rest, turning as far as it travels. (The path is worked out once, in small steps, then played.)
func _knock_off_head(wall: float) -> void:
	var head: Sprite2D = pieces.spell45_mummy_head
	Sound.play("survival.head_drop")
	var size := head.texture.get_size()
	var from: Vector2 = head.global_transform * (size / 2.0)
	var turn_from := head.global_rotation
	head.reparent($Figures/Spell45)
	head.z_index = widen.layer.z_index + 1
	head.offset = -size / 2.0                 # it turns about its middle
	head.global_position = from
	_head_path = _head_fall_path(from, wall - size.x / 2.0, widen.GROUND - size.x / 2.0)
	var journey := PackedFloat32Array([0.0])      # how far it has travelled by each point: it turns in step with that
	for i in range(1, _head_path.size()):
		journey.append(journey[i - 1] + _head_path[i].distance_to(_head_path[i - 1]))
	_head_turns = PackedFloat32Array()
	for i in _head_path.size():
		_head_turns.append(turn_from + (HEAD_TURN - turn_from) * journey[i] / maxf(journey[journey.size() - 1], 1.0))
	if is_instance_valid(_head_tween):
		_head_tween.kill()
	_head_tween = head.create_tween()
	_head_tween.tween_method(_play_head, 0.0, float(_head_path.size() - 1), (_head_path.size() - 1) * HEAD_STEP)


func _play_head(i: float) -> void:
	var k := clampi(int(i), 0, _head_path.size() - 1)
	var head: Sprite2D = pieces.spell45_mummy_head
	head.global_position = _head_path[k]
	head.rotation = _head_turns[k]


## Where a head knocked off at `from` goes: thrown back from the line (`max_x` is the furthest its middle may be to the
## right) and up by HEAD_KICK, falling under HEAD_GRAVITY, bouncing on the ground (`ground_y`: its middle, lying on its
## side) and rolling to rest. One point per HEAD_STEP.
func _head_fall_path(from: Vector2, max_x: float, ground_y: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var at := Vector2(minf(from.x, max_x), from.y)
	var v := HEAD_KICK
	for _step in 600:
		out.append(at)
		v.y += HEAD_GRAVITY * HEAD_STEP
		at += v * HEAD_STEP
		if at.x > max_x:
			at.x = max_x
			v.x = -absf(v.x) * HEAD_BOUNCE
		if at.y >= ground_y:
			at.y = ground_y
			if v.y > 60.0:
				v.y = -v.y * HEAD_BOUNCE
			else:
				v.y = 0.0
				v.x *= exp(-HEAD_ROLL_DRAG * HEAD_STEP)
				if absf(v.x) < 3.0:
					break
	out.append(at)
	return out


func _leave45() -> void:
	TRACE.attempt_end("quit", {}, "survival.45")
	_mummy_waiting = false
	mode = Mode.SCENE
	_set_hover("")
	_stop_crumble(_spent45)
	_carried.append(_spent45)
	_spent45.sprite.material = null
	_spent45.sprite.modulate = Color.WHITE
	_spent45.sprite.visible = true
	_spent45.worn_z_index = 0
	_spent45 = null
	var run := _run
	_fade_dark(1.0).tween_callback(func():
		if run == _run:
			_back_to_door("left"))


## After a fall: the mummy stands in Anubis's hands again, and he stands before the black door.
func _back_to_door(feedback: String) -> void:
	_reset_mummy()
	widen.close(true)
	gate_used = false
	_put_door(true)
	var door: Rect2 = $Figures/Spell44/DoorDark.get_global_rect()
	avatar.position.x = door.get_center().x
	avatar.min_x = _gate_barrier()
	avatar.max_x = max_x()
	avatar.facing = -1
	avatar.modulate = Color.WHITE
	avatar.visible = true
	_was_x = avatar.position.x
	_set_look("43")
	_mend_carried()
	_fade_dark(0.0).tween_callback(func():
		mode = Mode.WALK
		avatar.keys = true
		hud.say("Scribe", _hints.text("survival.45", "feedback", feedback)))


## The sceptres on his back are whole and in view again (they crumbled with him at the gate).
func _mend_carried() -> void:
	for obj in _carried:
		_stop_crumble(obj)
		obj.sprite.visible = not claimed
		obj.sprite.modulate = Color.WHITE
		obj.sprite.material = null
		obj.worn_z_index = 0


## The mummy as drawn: upright in Anubis's hands, its head on.
func _reset_mummy() -> void:
	if is_instance_valid(_head_tween):
		_head_tween.kill()
	$Figures/Spell45/Mummy.rotation = 0.0
	$Figures/Spell45/Mummy.z_index = 0
	_swing = 0.0
	for key in ["spell45_mummy_body", "spell45_mummy_head", "spell45_tm"]:
		pieces[key].material = null
		pieces[key].modulate = Color.WHITE
	var head: Sprite2D = pieces.spell45_mummy_head
	if head.get_parent() != $Figures/Spell45/Mummy:
		head.reparent($Figures/Spell45/Mummy)
		$Figures/Spell45/Mummy.move_child(head, 0)
	head.offset = Vector2.ZERO
	head.position = _head_at
	head.rotation = 0.0
	head.z_index = 0


func _enter46() -> void:
	var drawn: Dictionary = level.figures.spell46_staff_bearer
	avatar.position.x = drawn.x + drawn.w / 2.0
	avatar.facing = -1
	avatar.max_x = LINE_45_46 - HALF
	avatar.modulate = Color.WHITE
	avatar.visible = true
	_set_look("48")
	_mend_carried()
	_was_x = avatar.position.x
	_fade_dark(0.0).tween_callback(func():
		mode = Mode.WALK
		avatar.keys = true
		hud.say("Scribe", _hints.text("survival.45", "success")))


# ---------------------------------------------------------------- 51–52: upside down

func _flip_input(event: InputEvent) -> void:
	var h: float = avatar.sprite.texture.get_height()
	if event is InputEventMouseMotion:
		var point: Vector2 = get_canvas_transform().affine_inverse() * (event as InputEventMouseMotion).position
		var progress := clampf((_flip_from - point.y) / h, 0.0, 1.0)
		avatar.upturn = lerpf(-1.0, 1.0, progress)
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var up: bool = avatar.upturn > 0.0
		var run := _run
		mode = Mode.SCENE
		var t := create_tween()
		t.tween_property(avatar, "upturn", 1.0 if up else -1.0, 0.2)
		t.tween_callback(func():
			if run != _run:
				return
			upside = not up
			mode = Mode.WALK
			avatar.keys = true
			if up:
				hud.say("Scribe", _hints.text("survival.51", "success")))


func _eat_filth() -> void:
	# What eating filth looks like is not decided yet: for now he reddens, loses a sceptre and is
	# set upright.
	upside = false
	if _carried.is_empty():
		_die("48", avatar.position, avatar.facing)
		return
	_lose_sceptre()
	hud.say("Scribe", _hints.text("survival.51", "feedback", "filth"))
	var t := create_tween()
	t.tween_property(avatar, "modulate", UI.inked(UI.RED), 0.2)
	t.tween_property(avatar, "modulate", Color.WHITE, 0.6)


# ---------------------------------------------------------------- 57: catching the water

## The tray comes out of the tree from where its hand is drawn: its tip first.
func _set_tray(share: float) -> void:
	var sprite: Sprite2D = pieces.spell57_tray
	var it: Dictionary = level.pieces.spell57_tray
	var w: float = it.w * clampf(share, 0.0, 1.0)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(it.w - w, 0, w, it.h)
	sprite.position.x = it.x
	sprite.visible = w > 0.5


func _start57() -> void:
	if mode != Mode.WALK or _solved.has(57):
		return
	TRACE.attempt_open("survival.57")
	_set_hover("")      # the stream's hover glow (the pointer is still over it) does not stay on through the game
	_place_at_stand(57)
	widen.close(true)
	_update_camera(1.0)
	mode = Mode.WATER57
	avatar.stop()
	_stop_bend_tween()
	_bend = 0.0
	_bend_v = 0.0
	_set_bend(0.0)
	widen.open(57)
	_become57()
	STREAM.set_share(pieces.spell57_stream, 0.0)      # no water until [enter]
	_stream_wait = STREAM57_RUN
	_set_fray(0.0)
	_bend_waiting = true
	_trace_lifting = false
	hud.say_instructions("Scribe", _hints.text("survival.57", "instructions"), "minigame", func(): return mode == Mode.WATER57)


## [enter]: the water begins; the key that began it lifts nothing until it is let go.
func _begin57() -> void:
	if not _bend_waiting:
		return
	_bend_waiting = false
	_bending = true
	_lift_ready = false
	_told57.clear()
	Sound.play("minigame.begin")
	Sound.play("survival.water")
	TRACE.attempt_live("survival.57")


func _water57(delta: float) -> void:
	if not _bending:
		return
	var held := Input.is_action_pressed("ui_accept")
	if not held:
		_lift_ready = true
	var lift := held and _lift_ready
	if lift and not _trace_lifting:
		TRACE.action("survival.57", "lift")
	_trace_lifting = lift
	_bend_v = clampf(_bend_v + (BEND_LIFT if lift else -BEND_SINK) * delta, -BEND_SPEED, BEND_SPEED)
	_bend += _bend_v * delta
	if _bend <= BEND_LOW or _bend >= BEND_HIGH:
		_bend = clampf(_bend, BEND_LOW, BEND_HIGH)
		_bend_v = 0.0
	_set_bend(_bend)
	_stream_wait = maxf(0.0, _stream_wait - delta)
	STREAM.set_share(pieces.spell57_stream, 1.0 - _stream_wait / STREAM57_RUN)      # it runs down from the vase
	if _stream_wait > 0.0:
		return       # the water has not reached his hands yet
	_set_fray(move_toward(_fray, 1.0 if absf(_bend) >= BEND_WINDOW else 0.0, FRAY_RATE * delta))
	if absf(_bend) < BEND_WINDOW:
		_tray = minf(1.0, _tray + delta / TRAY_FILL)
		_tray_best = maxf(_tray_best, _tray)
		if _tray > 0.15:
			_say57("catching")
	else:
		_say57("low" if _bend < 0.0 else "high")
		_tray = maxf(_tray_best * TRAY_KEEP, _tray - TRAY_DRAIN * delta)
		# his hands miss the stream: it drips off its end and splashes over him or onto the ground
		_drip_clock -= delta
		while _drip_clock <= 0.0:
			_drip_clock += DROP_EVERY
			var it: Dictionary = level.pieces.spell57_stream
			var end := Vector2(it.x + it.w * 0.75 + randf_range(-6.0, 6.0), it.y + it.h - 4.0)
			_drops.append({"pos": end, "vel": Vector2(randf_range(-15.0, 15.0), 40.0), "life": 1.5, "kind": "fall"})
	_set_tray(_tray)
	if _tray >= 1.0:
		_solve57()


## A 57 feedback line, once an attempt (as the procession's water jar).
func _say57(key: String) -> void:
	if _told57.has(key):
		return
	_told57[key] = true
	hud.say("Scribe", _hints.text("survival.57", "feedback", key), "minigame")


## The drops off the 57 stream (as the procession's water jar): falling ones splash into a few
## small ones where they meet his body or the ground.
func _move_drops(delta: float) -> void:
	if _drops.is_empty():
		return
	var man: Sprite2D = pieces.spell57_man
	var waist := _waist()
	var bend: float = (man.material as ShaderMaterial).get_shader_parameter("bend")
	var fresh: Array = []
	for d in _drops:
		d.vel += Vector2(0.0, DROP_FALL * delta)
		d.pos += d.vel * delta
		d.life -= delta
		if d.kind != "fall":
			continue
		var px := Vector2i(_unbent(d.pos, waist, bend) - man.global_position + Vector2(BEND_PAD, BEND_PAD))
		var on_him := man.visible and px.x >= 0 and px.y >= 0 and px.x < _man_image.get_width() \
			and px.y < _man_image.get_height() and _man_image.get_pixelv(px).a > 0.3
		if on_him or d.pos.y >= float(level.ground):
			d.life = 0.0
			for i in 3:
				fresh.append({"pos": d.pos, "vel": Vector2(randf_range(-60.0, 60.0), randf_range(-140.0, -60.0)), "life": 0.35, "kind": "splash"})
	_drops = _drops.filter(func(d): return d.life > 0.0) + fresh
	_drop_layer.queue_redraw()


## Where a point of the bent 57 man is in his drawing as drawn (as bend.gdshader maps it).
static func _unbent(p: Vector2, waist: Vector2, bend: float) -> Vector2:
	var q := p - waist
	var w := smoothstep(0.0, BEND_BAND, q.x * sin(bend) - q.y * cos(bend))   # along his bent spine
	return waist + q.rotated(-bend * w)


func _waist() -> Vector2:
	return $Figures/Spell57/Waist.global_position


func _set_fray(k: float) -> void:
	_fray = k
	(pieces.spell57_stream.material as ShaderMaterial).set_shader_parameter("fray", k)


func _set_bend(a: float) -> void:
	(pieces.spell57_man.material as ShaderMaterial).set_shader_parameter("bend", a)


func _draw_drops() -> void:
	for d in _drops:
		var r := 2.2 if d.kind == "fall" else 1.4
		_drop_layer.draw_circle(d.pos, r, Color(UI.INK, clampf(d.life * 3.0, 0.0, 0.85)))


func _stop_bend_tween() -> void:
	if _bend_tween:
		_bend_tween.kill()
		_bend_tween = null


## He is the bending man: the avatar fades into him (he is not drawn before).
func _become57() -> void:
	_stop_man57()
	var man: Sprite2D = pieces.spell57_man
	man.visible = true
	man.modulate.a = 0.0
	_man57 = create_tween()
	_man57.tween_property(avatar, "modulate:a", 0.0, 0.4)
	_man57.parallel().tween_property(man, "modulate:a", 1.0, 0.4)
	_man57.tween_callback(func(): avatar.visible = false)


func _stop_man57() -> void:
	if _man57:
		_man57.kill()
		_man57 = null


func _solve57() -> void:
	TRACE.attempt_end("win", {}, "survival.57")
	_solved[57] = true
	_bending = false
	_set_fray(0.0)
	_bend_waiting = false
	mode = Mode.SCENE
	hud.end_instructions()
	hud.say("Scribe", _hints.text("survival.57", "success"))
	hud.flash_success()
	UI.success_flash(pieces.spell57_man)
	UI.success_flash(pieces.spell57_tray)
	_bend_tween = create_tween()
	_bend_tween.tween_method(_set_bend, _bend, 0.0, 0.3)
	var run := _run
	var t := create_tween()
	t.tween_interval(GLOW_WAIT)         # the man and the water glow green, then he is back beside the man, who stays
	t.tween_callback(func():
		if run != _run:
			return
		widen.close()
		_stand_at(57)
		breaths.give_sail(pieces.breath_loc1.texture, pieces.spell57_man.global_position + pieces.spell57_man.texture.get_size() / 2.0))


## [esc]: the man fades away and he stands where he was, the game not kept.
func _leave57() -> void:
	TRACE.attempt_end("quit", {}, "survival.57")
	STREAM.set_share(pieces.spell57_stream, 0.15)
	_set_fray(0.0)
	_bending = false
	_bend_waiting = false
	hud.end_instructions()
	mode = Mode.SCENE
	widen.close()
	_bend_tween = create_tween()
	_bend_tween.tween_method(_set_bend, _bend, 0.0, 0.2)
	_stop_man57()
	var man: Sprite2D = pieces.spell57_man
	var run := _run
	_man57 = create_tween()
	_man57.tween_property(man, "modulate:a", 0.0, 0.3)
	_man57.tween_callback(func():
		if run == _run:
			man.visible = false
			_stand_at(57))


func stand_marker(sp: int) -> Marker2D:
	return get_node("Figures/Spell%d/AvatarStand" % sp)


func _place_at_stand(sp: int) -> void:
	var marker := stand_marker(sp)
	avatar.position.x = marker.global_position.x
	avatar.facing = int(marker.get_meta("facing"))
	avatar.sprite.flip_h = avatar.facing != avatar.drawn_facing
	_was_x = avatar.position.x


## The walker fades back in beside the scene.
## He appears at the stand of spell `sp` and then can walk; `then` is called once he has appeared.
func _stand_at(sp: int, then := Callable()) -> void:
	_place_at_stand(sp)
	avatar.visible = true
	avatar.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(avatar, "modulate:a", 1.0, 0.4)
	t.tween_callback(func():
		mode = Mode.WALK
		avatar.keys = true
		if then.is_valid():
			then.call())


# ---------------------------------------------------------------- 59: the water lines

var _next := 0
var _win59: Tween                ## 59's win: he fades into the seated man and back (stopped by a restart)
var _clock59 := 0.0              ## s, the clock the lines' flashes and idle blink keep (scaled with the game)
var _lit59 := {}                 ## water line key -> _clock59 until which it flashes red
var _zoom59 := {}                ## the camera moving in on the lines or back out: {t, z, p, in}
var _entry59 := 0                ## bumped each time the zoom is entered or left: an older entry's timers do nothing


## The water line under `point`, as "#key", or "".
func _line_at(point: Vector2) -> String:
	for key in LINE_ORDER:
		if _descriptions.hit(pieces[key], point):
			return "#" + key
	return ""


func _flash_line(key: String, seconds: float) -> void:
	_lit59[key] = _clock59 + seconds


## A line's own note (its place in the order it must be clicked in), rung as the line is clicked or shown.
func _note59(key: String) -> void:
	var i := LINE_ORDER.find(key)
	if i >= 0:
		Sound.play(NOTE_IDS[i])


## One step of the order's sequence: the line flashes and rings its note.
func _ring_line59(key: String) -> void:
	_flash_line(key, FLASH)
	_note59(key)


## Each line is red while it flashes; while 59 is unsolved and he walks, all six pulse red together, as the 47 seat
## and 50 knife signs (and Dangers' heka signs) do.
func _paint59(delta: float) -> void:
	_clock59 += delta
	var pulsing := not _solved.has(59) and mode == Mode.WALK and not _sequence_busy
	var pulse := 0.5 + 0.5 * sin(_clock59 * 5.0) if pulsing else 0.0      # the same rate
	for key in LINE_ORDER:
		var lit := _clock59 < float(_lit59.get(key, -1.0))
		pieces[key].modulate = UI.inked(UI.RED) if lit else Color.WHITE.lerp(UI.inked(UI.RED), pulse)


## The tree, while 59 is unsolved: its line, and the lines play their order (all six, each in turn, all six).
func _show_order59() -> void:
	if mode != Mode.WALK or _solved.has(59) or _sequence_busy:
		return
	hud.say(_descriptions.line("spell59_tree").speaker, _hints.text("survival.59", "feedback", "pattern"))
	_play_sequence()


func _play_sequence() -> void:
	_sequence_busy = true
	var run := _run
	var t := create_tween()
	t.tween_callback(func():
		for key in LINE_ORDER:
			_flash_line(key, FLASH))
	t.tween_interval(FLASH + FLASH_GAP)
	for key in LINE_ORDER:
		t.tween_callback(_ring_line59.bind(key))
		t.tween_interval(FLASH + FLASH_GAP)
	t.tween_callback(func():
		for key in LINE_ORDER:
			_flash_line(key, FLASH))
	t.tween_interval(FLASH)
	t.tween_callback(func():
		if run == _run:
			_sequence_busy = false)


## A water line clicked: the camera moves in on the 59 caption, the six lines flash once together, then wait for his clicks.
func _enter59() -> void:
	if mode != Mode.WALK or _solved.has(59) or _sequence_busy:
		return
	TRACE.attempt_open("survival.59")
	_set_hover("")
	_place_at_stand(59)
	mode = Mode.LINES59
	avatar.keys = false
	avatar.stop()
	_next = 0
	_sequence_busy = true
	_zoom59 = {"t": 0.0, "z": camera.zoom.x, "p": camera.position, "in": true}
	hud.say_instructions("Scribe", _hints.text("survival.59", "instructions"), "minigame", func(): return mode == Mode.LINES59)
	_entry59 += 1
	var entry := _entry59
	var t := create_tween()
	t.tween_interval(ZOOM59)
	t.tween_callback(func():
		if entry == _entry59:
			for key in LINE_ORDER:
				_flash_line(key, FLASH))
	t.tween_interval(FLASH)
	t.tween_callback(func():
		if entry == _entry59:
			_sequence_busy = false
			TRACE.attempt_live("survival.59"))


## The camera moves back out and he walks again ([esc], or a wrong line).
func _leave59(outcome: String) -> void:
	if mode != Mode.LINES59:
		return
	TRACE.attempt_end(outcome, {"reason": "wrong_line"} if outcome == "failure" else {}, "survival.59")
	_entry59 += 1
	_zoom_out59()
	mode = Mode.WALK
	avatar.keys = true
	_next = 0
	_sequence_busy = false
	_set_hover("")


func _zoom_out59() -> void:
	_zoom59 = {"t": 0.0, "z": camera.zoom.x, "p": camera.position, "in": false}


func _line59(key: String) -> void:
	if mode != Mode.LINES59 or _sequence_busy:
		return
	_flash_line(key, 0.25)
	_note59(key)
	if key != LINE_ORDER[_next]:
		_leave59("failure")
		hud.say("Scribe", _hints.text("survival.59", "feedback", "wrong"))
		Sound.play("survival.sizzle")
		return
	_next += 1
	if _next == LINE_ORDER.size():
		_entry59 += 1
		_zoom_out59()
		_solve59()


## The whole 59 caption, with its six lines, framed between the HUD's bars: [zoom, camera position].
func _lines59_view() -> Array:
	var caption: Sprite2D = figures.spell59_caption_1071
	var r := caption.get_global_transform() * caption.get_rect()
	for key in LINE_ORDER:
		var s: Sprite2D = pieces[key]
		r = r.merge(s.get_global_transform() * s.get_rect())
	var vp := get_viewport_rect().size
	var top: float = hud.top_height()
	var bottom: float = hud.bottom_height()
	var z := minf((vp.y - top - bottom - 2.0 * ZOOM59_MARGIN) / r.size.y, (vp.x - 2.0 * ZOOM59_MARGIN) / r.size.x) * ZOOM59_CLOSER
	return [z, Vector2(r.get_center().x, r.get_center().y + (bottom - top) / 2.0 / z)]


## In the zoom the camera holds on the lines; going in and coming out, it eases between that and the walking view.
func _camera59(delta: float) -> void:
	var z: float
	var p: Vector2
	if mode == Mode.LINES59:
		var v := _lines59_view()
		z = v[0]
		p = v[1]
	else:
		super._update_camera(delta)
		z = camera.zoom.x
		p = camera.position
	if not _zoom59.is_empty():
		_zoom59.t += delta
		var k := smoothstep(0.0, ZOOM59, _zoom59.t)
		z = lerpf(_zoom59.z, z, k)
		p = _zoom59.p.lerp(p, k)
		if _zoom59.t >= ZOOM59 and not _zoom59.in:
			_zoom59 = {}
	camera.zoom = Vector2(z, z)
	camera.position = p


func _solve59() -> void:
	TRACE.attempt_end("win", {}, "survival.59")
	_solved[59] = true
	mode = Mode.SCENE
	avatar.keys = false
	avatar.stop()
	_place_at_stand(59)
	var stream: Sprite2D = pieces.spell59_stream
	var man: Sprite2D = pieces.spell59_seated_man
	var run := _run
	var t := create_tween()           # he becomes the seated man, the water flows, the scene glows green, he is back
	_win59 = t
	t.tween_property(avatar, "modulate:a", 0.0, 0.4)
	man.visible = true
	man.modulate.a = 0.0
	t.parallel().tween_property(man, "modulate:a", 1.0, 0.4)
	t.tween_callback(func(): avatar.visible = false)
	STREAM.run(t, stream)
	t.tween_callback(func(): UI.success_flash(man))
	t.tween_interval(GLOW_WAIT)
	t.tween_callback(func():
		if run == _run:
			_stand59())


## He stands beside the chair again, and the water's reward, a sail, flies to him from the seated man's hands.
func _stand59() -> void:
	_stand_at(59)
	var man: Sprite2D = pieces.spell59_seated_man
	breaths.give_sail(pieces.breath_loc1.texture, man.global_position + man.texture.get_size() / 2.0)   # 59's caption has no breath sign: the water gives one


# ---------------------------------------------------------------- debug playtest (the debug menu, T)

## In the order the games are played: past the mummy, the blocks, the two tables, the two tree games, the sails, the ending.
func playtest_actions() -> Array:
	return [
		["Setup: past the mummy (45), two sceptres on his back", debug_past_mummy],
		["Complete execution blocks (50)", debug_complete50],
		["Complete offering table, first game (52)", debug_complete_table.bind(52)],
		["Complete offering table, second game (53)", debug_complete_table.bind(53)],
		["Complete sycamore goddess, first tree game (57)", debug_complete57],
		["Complete sycamore goddess, second tree game (59)", debug_complete59],
		["Setup: all seven sails of breath in his hands", debug_give_sails],
		["Complete Survival: play the ending (63)", debug_ending63],
	]


## The debug setups work from walking, past the gate (nothing needs its gate used first).
func _debug_walking() -> bool:
	if mode != Mode.WALK:
		return false
	gate_used = true
	avatar.min_x = min_x()
	return true


## Setup: he has been through the gate and steadied the mummy (45): one sceptre is spent, two are on his back, the door
## stands open, and he walks on the far side, where `_enter46` puts him after the game.
func debug_past_mummy() -> void:
	if mode != Mode.WALK or gate_used:
		return
	_take_sceptres()
	while _carried.size() > 2:
		_carried.pop_back().sprite.visible = false
	_put_door(false)
	gate_used = true
	avatar.min_x = min_x()
	_enter46()


## Setup: all seven sails of breath are in his hands, ready to give to the raised hands.
func debug_give_sails() -> void:
	if _debug_walking():
		breaths.give_all()


## Complete: the offering table game of spell `sp` (52 or 53) is won at once: he takes his seat first if he is not in it.
func debug_complete_table(sp: int) -> void:
	if tables.g.is_empty():
		if _solved.has(sp) or not _debug_walking():
			return
		tables.start(sp)
		await get_tree().create_timer(0.6).timeout      # (the seat transition)
	tables.debug_complete(sp)


## Complete: the sycamore game (57) is won at once: he begins it first if he is not in it.
func debug_complete57() -> void:
	if mode == Mode.WALK:
		if _solved.has(57) or not _debug_walking():
			return
		_start57()
		await get_tree().create_timer(0.6).timeout
	if mode != Mode.WATER57:
		return
	if _bend_waiting:
		_begin57()
	_solve57()


## Complete: the water signs (59) are won at once, as if the lines had been touched in their order.
func debug_complete59() -> void:
	if _solved.has(59) or not _debug_walking():
		return
	_place_at_stand(59)
	TRACE.attempt_open("survival.59")
	_sequence_busy = false
	_solve59()


## Complete: every game that has a win is marked won (their pictures are left as they are) and the ending begins.
func debug_ending63() -> void:
	if mode != Mode.WALK or ending.active:
		return
	for n in ending.GAMES:
		_solved[n] = true
	breaths.fill_all()
	gate_used = true
	avatar.min_x = min_x()
	ending.begin()


## The debug menu's shared Complete level waits while the ending plays (it would cut it short).
func playtest_is_finishing() -> bool:
	return ending.active


## Complete: the execution blocks (50) are won at once: the game begins first (past the gate), as the tables' do.
func debug_complete50() -> void:
	if _solved.has(50) or not _debug_walking():
		return
	blocks.start()
	blocks.begin_play()
	blocks.debug_complete()


## The tests' way into the blocks: he stands before the middle execution block (past the gate) and the game begins
## (no wait for [enter]). Not in the debug menu.
func debug_setup50() -> void:
	if mode != Mode.WALK or _solved.has(50):
		return
	gate_used = true
	avatar.min_x = min_x()
	blocks.start()
	blocks.begin_play()
