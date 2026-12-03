## The menus: the title page, the map of the scroll, and the settings.
## Title and map layouts are saved in menu.tscn and scroll.tscn; Scroll supplies game state.
## `-- --level=procession` (any scene's key) skips straight to that scene; `-- --screen=map` (or
## settings, finish) opens that page and `-- --screenshot=path.png` saves a frame and quits.
extends Control

const TRACE := preload("res://scripts/playtest_trace.gd")
const PUZZLES := preload("res://scripts/puzzles.gd")
const SETTINGS_BOX := preload("res://scripts/settings_box.gd")
const DIM := UI.DIM

var _frontispiece: TextureRect
var _settings_box: Control          ## the Settings box (settings_box.gd)
var _title: Control
var _map: Control
var _settings: Control
var _cards: HBoxContainer         ## the map's register: its acts and their cards
var _chosen: String:
	get:
		return _map.chosen
	set(value):
		_map.chosen = value
var _chosen_go: Button
var trace_directory := ""         ## where Download trace saves off the web; empty is the Downloads folder
var _record: Button               ## Record session / Download trace, when the playable list asks for it
var _record_note: Label
var _finish: ColorRect            ## the page after the last built level, when the playable list asks for it
var _finish_download: Button
var _finish_note: Label


## The scene's palette is painted before any child's _ready reads it (UI.paint).
func _enter_tree() -> void:
	UI.paint(self)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--level="):
			var key := a.trim_prefix("--level=")
			if Scroll.includes_scene(key):
				Scroll.open.call_deferred(key, "--view" in args)
				return
	_title = $Title
	_map = $Scroll
	_frontispiece = $Title/Frame/Center/Content/ArtFrame/Frontispiece
	_cards = $Scroll/Levels/Acts
	_chosen_go = $Scroll/Footer/Selection/Play
	_map.back_requested.connect(func(): _show(_title))
	_map.settings_requested.connect(func(): _show(_settings))
	var buttons := $Title/Frame/Center/Content/Buttons
	buttons.get_node("Play").disabled = _play_key() == ""
	buttons.get_node("Play").pressed.connect(func():
		TRACE.click("play", "hud")
		Scroll.open(_play_key()))
	buttons.get_node("TheScroll").pressed.connect(func():
		TRACE.click("map", "hud")
		_show(_map))
	buttons.get_node("Settings").pressed.connect(func():
		TRACE.click("settings", "hud")
		_show(_settings))
	buttons.get_node("Quit").pressed.connect(func():
		TRACE.click("quit", "hud")
		get_tree().quit())
	buttons.get_node("Quit").visible = not OS.has_feature("web")   # a browser tab cannot be quit from inside
	for name in ["TheScroll", "Settings", "Quit"]:
		var button: Button = buttons.get_node(name)
		button.focus_entered.connect(func(): button.add_theme_color_override("font_hover_color", UI.LIGHTTEXT))
		button.focus_exited.connect(func(): button.add_theme_color_override("font_hover_color", UI.TAG))
	_build_finish()
	_build_record(buttons)
	_settings = _build_settings()
	_show(_title)
	if Scroll.show_finish:
		Scroll.show_finish = false
		_show(_finish)
	get_viewport().size_changed.connect(_resize_menu)
	_resize_menu()
	for a in args:
		if a.begins_with("--screen="):
			match a.trim_prefix("--screen="):
				"map": _show(_map)
				"settings": _show(_settings)
				"finish": _show(_finish)
		elif a.begins_with("--screenshot="):
			await get_tree().create_timer(0.5).timeout
			get_viewport().get_texture().get_image().save_png(a.trim_prefix("--screenshot="))
			get_tree().quit()


## Esc steps back: in the settings it puts a reset question away first, from anything else it goes to the title page.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _settings.visible:
			_settings_box.escape()
		else:
			_show(_title)


## The title page, or the map; settings open over the title page.
func _show(page: Control) -> void:
	_title.visible = page in [_title, _settings]
	_finish.visible = page == _finish
	_map.visible = page == _map
	_settings.visible = page == _settings
	if page == _settings:
		_settings_box.open()
	for button in _title.find_children("*", "BaseButton", true, false):
		button.focus_mode = Control.FOCUS_ALL if page == _title else Control.FOCUS_NONE
	for button in _finish.find_children("*", "BaseButton", true, false):
		button.focus_mode = Control.FOCUS_ALL if page == _finish else Control.FOCUS_NONE
	if page == _finish:
		_finish_download.disabled = not TRACE.recording()
		_finish_note.text = "" if TRACE.recording() else PUZZLES.message("finish.not_recorded")
	if page == _map:
		_refresh_map()
	_resize_menu.call_deferred()
	_focus_page.call_deferred(page)


## A new game starts at the first built level; otherwise resume the first unfinished built chapter.
func _play_key() -> String:
	var current: String = Scroll.current()
	return current if current != "" else Scroll.first_built()


func _refresh_map() -> void:
	_map.refresh()


func _choose(key: String) -> void:
	_map.choose(key)


# ---------------------------------------------------------------- record and finish

## Record session starts a trace; the same button then reads Download trace and saves it.
func _build_record(buttons: GridContainer) -> void:
	if not Scroll.record:
		return
	_record = _copy_button(buttons.get_node("Settings"), "Record session")
	buttons.add_child(_record)
	_record.pressed.connect(func():
		if TRACE.recording():
			TRACE.click("download_trace", "hud")
			_save_trace(_record_note)
		elif not TRACE.start_session():
			_record_note.text = PUZZLES.message("session.not_started")
		_refresh_record()
		_record.release_focus())
	_record.focus_entered.connect(func(): _record.add_theme_color_override("font_hover_color", UI.LIGHTTEXT))
	_record.focus_exited.connect(func(): _record.add_theme_color_override("font_hover_color", UI.TAG))
	_record_note = _label("", UI.SMALL, UI.OCHRE)
	_record_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_record_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	buttons.get_parent().add_child(_record_note)
	_refresh_record()


func _refresh_record() -> void:
	if _record == null:
		return
	var on: bool = TRACE.recording()
	_record.text = "Download trace" if on else "Record session"
	if on:
		_record_note.text = PUZZLES.message("session.recording")


func _save_trace(note: Label) -> void:
	var saved: String = TRACE.download(trace_directory)
	note.text = PUZZLES.message("session.saved") % saved.get_file() if saved != "" else PUZZLES.message("session.failed")


## The title page's frame and picture with "You finished!" and a Download playtrace button.
func _build_finish() -> void:
	_finish = _title.duplicate(Node.DUPLICATE_GROUPS | Node.DUPLICATE_SCRIPTS)
	_finish.name = "Finish"
	_finish.visible = false
	var content: VBoxContainer = _finish.get_node("Frame/Center/Content")
	content.get_node("Heading").text = PUZZLES.message("finish.heading")
	content.get_node("Subtitle").visible = false
	content.get_node("Credit").visible = false
	var grid: GridContainer = content.get_node("Buttons")
	_finish_download = grid.get_node("Play")
	var back: Button = grid.get_node("TheScroll")
	for child in grid.get_children():
		if child != _finish_download and child != back:
			grid.remove_child(child)
			child.free()
	grid.columns = 1
	_finish_download.text = "Download playtrace"
	back.text = "Back"
	_finish_download.pressed.connect(func():
		TRACE.click("download_trace", "hud")
		_save_trace(_finish_note)
		_finish_download.disabled = true
		_finish_download.release_focus())
	back.pressed.connect(func(): _show(_title))
	for button in [_finish_download, back]:
		button.focus_entered.connect(func(): button.add_theme_color_override("font_hover_color", UI.LIGHTTEXT))
		button.focus_exited.connect(func(): button.add_theme_color_override("font_hover_color", UI.TAG))
	_finish_note = _label("", UI.SMALL, UI.OCHRE)
	_finish_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_finish_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_finish_note)
	add_child(_finish)


## A copy of a title-page button, with its look and none of its connections.
func _copy_button(source: Button, text: String) -> Button:
	var copy: Button = source.duplicate(Node.DUPLICATE_GROUPS | Node.DUPLICATE_SCRIPTS)
	copy.text = text
	copy.name = text.replace(" ", "")
	copy.disabled = false
	return copy


# ---------------------------------------------------------------- settings

## Settings over the dimmed title page, in the star border (settings_box.gd).
func _build_settings() -> Control:
	var page := _fill(DIM)
	page.mouse_filter = Control.MOUSE_FILTER_STOP
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_child(center)
	_settings_box = SETTINGS_BOX.new()
	center.add_child(_settings_box)
	_settings_box.back_requested.connect(func(): _show(_title))
	_settings_box.reset_confirmed.connect(func():
		Scroll.begin_again()
		_chosen = ""
		_settings_box.open())
	return page


# ---------------------------------------------------------------- small pieces

func _fill(color: Color, parent: Control = self) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.set_meta("font_size", size)
	return l


func _focus_page(page: Control) -> void:
	for button in page.find_children("*", "BaseButton", true, false):
		if button.is_visible_in_tree() and not button.disabled:
			button.grab_focus()
			return


func _resize_menu() -> void:
	var viewport := get_viewport_rect().size
	var compact := viewport.x < 1000.0 or viewport.y < 650.0
	var image_height := clampf(viewport.y - 380.0, 80.0, 210.0)
	_frontispiece.custom_minimum_size = Vector2(image_height * 360.0 / 210.0, image_height)
	_finish.get_node("Frame/Center/Content/ArtFrame/Frontispiece").custom_minimum_size = _frontispiece.custom_minimum_size
	_settings_box.fit(viewport.x)
	for label in find_children("*", "Label", true, false):
		if _map.is_ancestor_of(label):
			continue
		if label.has_meta("font_size"):
			var original: int = label.get_meta("font_size")
			label.add_theme_font_size_override("font_size", maxi(UI.SMALL, original / 2) if compact else original)
	for button in find_children("*", "Button", true, false):
		if _map.is_ancestor_of(button):
			continue
		button.add_theme_font_size_override("font_size", UI.SMALL if compact else UI.BIG)
		if button.custom_minimum_size.x > 0.0:
			button.custom_minimum_size.x = 160.0 if compact else 240.0
			button.custom_minimum_size.y = 40.0 if compact else 52.0
