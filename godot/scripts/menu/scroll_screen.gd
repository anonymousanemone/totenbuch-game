## The map: every scene on one register of the scroll, reading right to left between its double rules,
## the acts captioned above their cards. The chosen scene's name is the tag on the strip's band, with
## what it is and Play / View beside it. The register scrolls sideways (wheel, arrows, or a card taking focus).
## The saved scene is written by .claude/skills/build-levels/build_scroll_map.py; the earlier map is in archive/.
extends ColorRect

const TRACE := preload("res://scripts/playtest_trace.gd")
signal back_requested
signal settings_requested

const WHEEL_STEP := 120.0
const LONG := 120               ## a description longer than this is set small, to fit the strip
const PROCESSION_FOOTER_MIN := 154.0

var chosen := ""
var cards: Array[Control] = []    ## every scene's card, in playing order
@onready var levels: ScrollContainer = $Levels
@onready var count: Label = $Count
@onready var chosen_name: Label = $Footer/Tag/Name
@onready var chosen_about: Label = $Footer/Selection/About
@onready var chosen_go: Button = $Footer/Selection/Play
@onready var chosen_view: Button = $Footer/Selection/View


## The scene's palette is painted before any child's _ready reads it (UI.paint).
func _enter_tree() -> void:
	UI.paint(self)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	levels.clip_contents = true
	var acts := $Levels/Acts
	for act in acts.get_children():
		if act is VBoxContainer and not Scroll.includes_act(act.name.trim_prefix("Act")):
			act.hide()
			# The authored register puts a gap immediately before each numbered act.
			acts.get_child(act.get_index() - 1).hide()
	for c in acts.find_children("*", "Control", true, false):
		if c.has_meta("key") and Scroll.includes_scene(c.get_meta("key")):
			cards.append(c)
	cards.sort_custom(func(a, b): return _index(a.get_meta("key")) < _index(b.get_meta("key")))
	for button in [$Header/Row/Back, $Header/Row/Settings]:
		for signal_name in ["mouse_entered", "focus_entered"]:
			button.connect(signal_name, func(): button.modulate = UI.ICON_HOVER)
		for signal_name in ["mouse_exited", "focus_exited"]:
			button.connect(signal_name, func(): button.modulate = Color.WHITE)
	$Header/Row/Back.pressed.connect(_back)
	$Header/Row/Settings.pressed.connect(func(): settings_requested.emit())
	chosen_go.pressed.connect(func():
		TRACE.click("play:" + chosen, "map")
		Scroll.open(chosen))
	chosen_view.pressed.connect(func():
		TRACE.click("view:" + chosen, "map")
		Scroll.open(chosen, true))
	# Play is red with light text throughout; View's hover text follows its focus
	chosen_view.focus_entered.connect(func(): chosen_view.add_theme_color_override("font_hover_color", UI.LIGHTTEXT))
	chosen_view.focus_exited.connect(func(): chosen_view.add_theme_color_override("font_hover_color", UI.TAG))
	for card in cards:
		var key: String = card.get_meta("key")
		card.focus_entered.connect(choose.bind(key))
		card.gui_input.connect(_card_input.bind(card, key))
	levels.gui_input.connect(_wheel)
	get_viewport().size_changed.connect(_resize)
	refresh()


func _index(key: String) -> int:
	for i in Scroll.SCENES.size():
		if Scroll.SCENES[i].key == key:
			return i
	return -1


func card(key: String) -> Control:
	for entry in cards:
		if entry.get_meta("key") == key:
			return entry
	return null


func _back() -> void:
	if back_requested.get_connections().is_empty():
		get_tree().change_scene_to_file("res://scenes/menu.tscn")
	else:
		back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().current_scene == self and event.is_action_pressed("ui_cancel"):
		_back()
		get_viewport().set_input_as_handled()


func _card_input(event: InputEvent, which: Control, key: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		TRACE.click(key, "map")
		choose(key)
	elif event.is_action_pressed("ui_accept"):
		TRACE.click(key, "map")
		choose(key)
		which.accept_event()
		if not chosen_go.disabled:     # Enter is the Play / Continue / Play again button
			chosen_go.pressed.emit()


## The wheel moves along the scroll: down (or right) goes on, to the left; up goes back.
func _wheel(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	var step := 0.0
	match event.button_index:
		MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT:
			step = -WHEEL_STEP
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT:
			step = WHEEL_STEP
		_:
			return
	levels.scroll_horizontal += int(step * maxf(event.factor, 1.0))
	levels.accept_event()


## Refresh state on the saved cards without replacing their layout or artwork; the chosen scene comes into view.
func refresh() -> void:
	count.text = "%d of %d scenes restored" % [Scroll.restored_count(), cards.size()]
	if chosen == "":
		chosen = Scroll.current()
		if chosen == "":
			chosen = cards[0].get_meta("key")
	for c in cards:
		var key: String = c.get_meta("key")
		var pic: TextureRect = c.get_node("Frame/Picture")
		var done: bool = key in Scroll.restored and Scroll.is_built(key)
		var inked := Scroll.is_open(key)   # what can be played is in dark ink: restored levels and the next one (in debug every made one); view-only and later levels are grayed
		pic.self_modulate.a = 1.0 if inked else 0.22
		pic.get_node("Restored").visible = done
		pic.get_node("Current").visible = key == Scroll.current()
		c.get_node("Title").add_theme_color_override("font_color", UI.INK if inked else UI.RULE)
	choose(chosen)
	_show_card.call_deferred(chosen)


## The one button's word: Continue for a level left partway (even one finished before), else Play again for a finished
## one, else Play.
func play_text(key: String) -> String:
	if Scroll.has_partial(key):
		return "Continue"
	return "Play again" if key in Scroll.restored else "Play"


func choose(key: String) -> void:
	if card(key) == null:
		return
	chosen = key
	for c in cards:
		var frame: PanelContainer = c.get_node("Frame")
		var box := UI.box(UI.PAPYRUS, UI.TAG if c.get_meta("key") == key else UI.PAPYRUS, 4, 4, 4)
		frame.add_theme_stylebox_override("panel", box)
	var entry := Scroll.scene(key)
	chosen_name.text = entry.title
	$Footer/Tag.reset_size()
	chosen_about.text = entry.about
	chosen_about.set_meta("font_size", UI.BIG if entry.about.length() <= LONG else UI.SMALL)   # as the mockup: a long description in small type
	_resize()
	chosen_go.disabled = not Scroll.is_open(key)
	chosen_view.visible = Scroll.can_view(key)
	if not Scroll.is_viewable(key):
		chosen_go.text = "Not yet made"
	elif Scroll.is_open(key):
		chosen_go.text = play_text(key)
	elif not Scroll.is_built(key):
		chosen_go.text = "View only"
	else:
		chosen_go.text = "Locked"


## Scroll the register so the card is in the middle of the view.
func _show_card(key: String) -> void:
	var c := card(key)
	var x := c.global_position.x - levels.global_position.x + levels.scroll_horizontal
	levels.scroll_horizontal = int(x + c.size.x / 2.0 - levels.size.x / 2.0)


func _resize() -> void:
	var viewport := get_viewport_rect().size
	var compact := viewport.x < 1000.0 or viewport.y < 650.0
	for label in find_children("*", "Label", true, false):
		if label.has_meta("font_size"):
			var original: int = label.get_meta("font_size")
			label.add_theme_font_size_override("font_size", maxi(UI.SMALL, original / 2) if compact else original)
	var narrow_procession := chosen == "procession" and viewport.x < 800.0
	$Footer.offset_top = -PROCESSION_FOOTER_MIN if narrow_procession else -120.0
	levels.offset_bottom = $Footer.offset_top - 54.0
	for button in [chosen_go, chosen_view]:
		button.add_theme_font_size_override("font_size", UI.SMALL if compact else UI.BIG)
		button.custom_minimum_size = Vector2(125 if narrow_procession else 160, 40) if compact else Vector2(240, 52)
	chosen_view.custom_minimum_size.x = 0.0   # View is as wide as its word; Play keeps the wide button, and the description the rest
	$Footer/Tag.reset_size()
