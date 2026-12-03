## The pause box over a level: "Paused" with the title page's boxed buttons, two to a row (Resume, the red
## one, Restart, Settings, Menu), in the star border on the same dim as the intro card. Settings opens the
## Settings box in its place; ← Back returns. [enter] or [esc] resumes; [esc] in Settings steps back.
## The words Resume and Paused are the draft's own: the game had no text for them yet.
extends ColorRect

signal resumed
signal restart_requested
signal menu_requested
signal reset_confirmed          ## Yes to "Are you sure you want to reset all progress?"

const STAR_BOX := preload("res://scripts/star_box.gd")
const SETTINGS_BOX := preload("res://scripts/settings_box.gd")

var _pause: Control
var _settings: Control
var _resume: Button
var _settings_button: Button
var _buttons: Array[Button] = []


func _init() -> void:
	color = Color(UI.DIM, 0.72)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_pause = STAR_BOX.new()
	center.add_child(_pause)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 0)
	_pause.add_child(content)
	content.add_child(UI.heading("Paused"))
	var gap := Control.new()
	gap.custom_minimum_size.y = SETTINGS_BOX.GAP_AFTER_HEADING
	content.add_child(gap)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	content.add_child(grid)
	_resume = _button(grid, "Resume", true, resumed.emit)
	_button(grid, "Restart", false, restart_requested.emit)
	_settings_button = _button(grid, "Settings", false, _show_settings)
	_button(grid, "Menu", false, menu_requested.emit)
	_settings = SETTINGS_BOX.new()
	_settings.visible = false
	center.add_child(_settings)
	_settings.back_requested.connect(func(): _show_pause(_settings_button))
	_settings.reset_confirmed.connect(reset_confirmed.emit)


## Narrow windows: the buttons shrink to what the window leaves room for, and so does Settings.
func fit(viewport_width: float) -> void:
	var button_width := clampf((viewport_width - 80.0 - 2.0 * STAR_BOX.INSET - 16.0) / 2.0, 100.0, 240.0)
	for button in _buttons:
		button.custom_minimum_size.x = button_width
	_settings.fit(viewport_width)


## Opens on the pause view, the keyboard on Resume.
func open() -> void:
	visible = true
	_show_pause(_resume)


func close() -> void:
	visible = false


## [enter] and [esc] resume; in Settings [esc] steps back (first putting a reset question away). True if used.
func handle_key(event: InputEventKey) -> bool:
	var enter := event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER
	if _settings.visible:
		if event.keycode == KEY_ESCAPE:
			_settings.escape()
			return true
		return false
	if enter or event.keycode == KEY_ESCAPE:
		resumed.emit()
		return true
	return false


func _show_pause(focus: Button) -> void:
	_pause.visible = true
	_settings.visible = false
	focus.grab_focus.call_deferred()


func _show_settings() -> void:
	_pause.visible = false
	_settings.visible = true
	_settings.open()


func _button(grid: GridContainer, text: String, main: bool, on_press: Callable) -> Button:
	var b := UI.boxed_button(text, main)
	b.custom_minimum_size = Vector2(240, 52)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(on_press)
	grid.add_child(b)
	_buttons.append(b)
	return b
