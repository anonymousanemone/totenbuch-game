## The Settings box, in the star border: Sound, BGM and Fullscreen (← and → step each), "Reset entire game"
## (which asks first) and ← Back. The title page and the pause box both show it; each reacts to the
## signals. Sound, BGM and Fullscreen act at once (through Scroll); a reset is only asked for here.
extends "res://scripts/star_box.gd"

signal back_requested
signal reset_confirmed          ## the player said Yes: all progress is to be cleared

const WIDTH := 600.0            ## the content is at least this wide
const QUESTION := "Are you sure you want to reset all progress?"
const TAB := 64.0               ## between the question mark and Yes, and between Yes and No
const GAP_AFTER_HEADING := 22.0 ## the rule to the first row (8 + 14, as in every popup box)
const BACK_GAP := 6.0           ## ← Back stands a little off the rows above it

var _content: VBoxContainer
var _rows: VBoxContainer
var _again: Button
var _back_row: Control
var _ask: Control
var _no: Button
var _sound_pips: Array[ColorRect] = []
var _bgm_pips: Array[ColorRect] = []
var _fullscreen_value: Label


func _init() -> void:
	super()
	_content = VBoxContainer.new()
	_content.custom_minimum_size.x = WIDTH
	_content.add_theme_constant_override("separation", 0)
	add_child(_content)
	_content.add_child(UI.heading("Settings"))
	var gap := Control.new()
	gap.custom_minimum_size.y = GAP_AFTER_HEADING
	_content.add_child(gap)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 4)
	_content.add_child(_rows)
	_rows.add_child(_setting("Sound", _pips(_sound_pips), func(d): Scroll.set_sound(Scroll.sound + d)))
	_rows.add_child(_setting("BGM", _pips(_bgm_pips), func(d): Scroll.set_bgm(Scroll.bgm + d)))
	_fullscreen_value = _label("", UI.OCHRE)
	_rows.add_child(_setting("Fullscreen", _fullscreen_value, func(_d): Scroll.set_fullscreen(not Scroll.fullscreen)))
	_again = _flat("Reset entire game", UI.TAG, UI.RED, _ask_to_reset)
	_again.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_rows.add_child(_again)
	var back := _flat("← Back", UI.INK, UI.TAG, func(): back_requested.emit())
	back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_top", int(BACK_GAP))
	margin.add_child(back)
	_back_row = margin
	_rows.add_child(_back_row)
	refresh()


## Narrow windows: the content is as wide as the window leaves room for, up to its usual width.
func fit(viewport_width: float) -> void:
	_content.custom_minimum_size.x = clampf(viewport_width - 80.0 - 2.0 * INSET, 200.0, WIDTH)


## The pips and the Fullscreen word as Scroll has them now.
func refresh() -> void:
	for i in _sound_pips.size():
		_sound_pips[i].color = UI.OCHRE if i < Scroll.sound else Color(UI.RULE, 0.35)
	for i in _bgm_pips.size():
		_bgm_pips[i].color = UI.OCHRE if i < Scroll.bgm else Color(UI.RULE, 0.35)
	_fullscreen_value.text = "On" if Scroll.fullscreen else "Off"


## The box as it opens: the reset question put away, the keyboard on the first row.
func open() -> void:
	_cancel_ask()
	refresh()


func is_asking() -> bool:
	return _ask != null


## [esc]: puts the reset question away, or, if none is up, asks to go back.
func escape() -> void:
	if _ask != null:
		_cancel_ask()
	else:
		back_requested.emit()


func _ask_to_reset() -> void:
	_again.visible = false
	_back_row.visible = false
	_ask = _question()
	_rows.add_child(_ask)
	_no.grab_focus.call_deferred()


func _cancel_ask() -> void:
	if _ask == null:
		return
	_rows.remove_child(_ask)
	_ask.queue_free()   # No (or Yes) is emitting right now
	_ask = null
	_again.visible = true
	_back_row.visible = true
	if is_inside_tree():
		_again.grab_focus.call_deferred()


## The red question, wrapped to the box's width, with Yes and No a tab after its question mark.
func _question() -> Control:
	var available := maxf(160.0, _content.size.x if _content.size.x > 0.0 else WIDTH)
	var lines: Array[String] = []
	var current := ""
	for word in QUESTION.split(" "):
		var attempt: String = word if current == "" else current + " " + word
		if current != "" and UI.FONT.get_string_size(attempt, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.BIG).x > available:
			lines.append(current)
			current = word
		else:
			current = attempt
	lines.append(current)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	for i in lines.size() - 1:
		box.add_child(_label(lines[i], UI.RED))
	var last := HBoxContainer.new()
	last.add_theme_constant_override("separation", 0)
	last.add_child(_label(lines[-1], UI.RED))
	last.add_child(_space(TAB))
	last.add_child(_flat("Yes", UI.INK, UI.TAG, func(): reset_confirmed.emit()))
	last.add_child(_space(TAB))
	_no = _flat("No", UI.INK, UI.TAG, _cancel_ask)
	last.add_child(_no)
	box.add_child(last)
	return box


## A setting: its name, and its value between ← and →, which step it.
func _setting(label: String, value: Control, step: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var name := _label(label, UI.INK)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name)
	var holder := CenterContainer.new()
	holder.custom_minimum_size.x = 220
	holder.add_child(value)
	for d in [-1, 1]:
		row.add_child(_flat("←" if d < 0 else "→", UI.INK, UI.TAG, func():
			step.call(d)
			refresh()))
		if d < 0:
			row.add_child(holder)
	return row


## Ten pips for a 0..10 setting; they are kept in `into` so `refresh` can colour them.
func _pips(into: Array[ColorRect]) -> HBoxContainer:
	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 4)
	for i in 10:
		var p := ColorRect.new()
		p.custom_minimum_size = Vector2(12, 24)
		pips.add_child(p)
		into.append(p)
	return pips


func _space(width: float) -> Control:
	var s := Control.new()
	s.custom_minimum_size.x = width
	return s


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UI.BIG)
	l.add_theme_color_override("font_color", color)
	l.set_meta("font_size", UI.BIG)
	return l


## Text that acts as a button: no box, `under` when the pointer or the keyboard is on it.
func _flat(text: String, color: Color, under: Color, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", UI.BIG)
	b.add_theme_color_override("font_color", color)
	b.add_theme_color_override("font_hover_color", under)
	b.add_theme_color_override("font_pressed_color", under)
	b.add_theme_color_override("font_focus_color", under)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(on_press)
	return b
