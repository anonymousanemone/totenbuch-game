## Screen-space interface: a title bar and the scribe's strip under the scene, both deep papyrus
## and each set off from the scene by the scroll's own frame band. The strip shows the current
## message, its speaker tag, carried items, and the Journal and Hint buttons. The Journal opens
## over the scene. Built in code so the level scenes stay small. Each level passes its own titles and texts
## to setup(). Its look (palette, font, band, icons) is in ui.gd.
extends CanvasLayer

const TRACE := preload("res://scripts/playtest_trace.gd")
signal hint_pressed
signal restart_pressed
signal menu_pressed

const PUZZLES := preload("res://scripts/puzzles.gd")
const STAR_BOX := preload("res://scripts/star_box.gd")
const PAUSE_BOX := preload("res://scripts/pause_box.gd")
const TOP_BAR := 46.0         ## the title bar, without its band
const MESSAGE_SECONDS := 5.0
const AFTER_DRAG_SECONDS := 3.0
const MESSAGE_FADE := 0.25
const STRIP := 130.0          ## the scribe's strip, its band included
const BOXED := false          ## the band also down the screen's sides and along its bottom, round the strip
const EDGE := 12.0            ## that band, which has ink only on the strip's side
const TAG_H := 32.0           ## the speaker's tag, centred on the band
const OVERLAY_W := 900.0      ## the intro and outro cards' text, at most this wide (at the dialogue size)
const INTRO_GAP := 22.0       ## the intro card's double rule to its text (8 + 14, as in the pause box and Settings)
const INTRO_BUTTON_GAP := 4   ## added to the 16 px the text label keeps below its last line: 20 px from the last line to the Play button

## Keys are written in brackets ("hold [shift]"); these are shown as written, not read as BBCode
## tags ("[s]" would otherwise start a strikethrough).
const FOCUS_FADE := 0.8       ## s a tutorial highlight takes to fade away once its step is done
const HINT_FLASH := 1.25      ## s of one red pulse of the Hint button (Dangers' signs pulse at 5 rad/s)
const FOCUS_SHADER := """shader_type canvas_item;
uniform vec2 size_px;
uniform vec4 holes[3];             // screen centre and local half size (0: none)
uniform vec4 hole_basis[3];        // screen offsets to local offsets, packed by column
uniform vec4 dim : source_color;
uniform float fade = 1.0;          // 1: fully dark, 0: gone
uniform bool masked;               // a figure (drawn by figure.gdshader) stands above the dark: only its own outline is lit
uniform sampler2D mask : filter_linear;
uniform vec4 mask_rect;            // the figure's rect in its own pixels
uniform vec2 mask_x;               // screen px -> the figure's px: local = mask_x * p.x + mask_y * p.y + mask_o
uniform vec2 mask_y;
uniform vec2 mask_o;
uniform bool mask_flip;

float figure(vec2 p) {
	if (!masked) {
		return 0.0;
	}
	vec2 uv = (mask_x * p.x + mask_y * p.y + mask_o - mask_rect.xy) / mask_rect.zw;
	if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
		return 0.0;
	}
	vec4 t = texture(mask, vec2(mask_flip ? 1.0 - uv.x : uv.x, uv.y));   // figure.gdshader's texture: R = ink, G = inside
	return t.g > 0.5 ? 1.0 : t.r;
}

void fragment() {
	vec2 p = UV * size_px;
	float lit = figure(p);
	for (int i = 0; i < 3; i++) {
		if (holes[i].z > 0.0 && holes[i].w > 0.0) {
			mat2 to_local = mat2(hole_basis[i].xy, hole_basis[i].zw);
			lit = max(lit, step(length(to_local * (p - holes[i].xy) / holes[i].zw), 1.0));   // a hard edge
		}
	}
	COLOR = vec4(dim.rgb, dim.a * fade * (1.0 - lit));
}
"""
const KEY_NAMES :=["space", "shift", "esc", "←", "→", "↑", "↓", "w", "a", "s", "d"]

var _level: Node
var _cfg: Dictionary
var _root: Control
var _say: RichTextLabel
var _tag: PanelContainer
var _tag_label: Label
var _journal_page: Control
var _journal_grid: GridContainer
var _journal_title: Label
var _journal_empty: Label
var _held: TextureRect
var _intro: Control
var _outro: Control
var _pause: Control            ## the pause box (pause_box.gd)
var _outro_text: RichTextLabel
var _text := ""
var _journal_entries := {}
var _journal_scroll: ScrollContainer
var _overlay_layouts: Array = []
var _revision := 0
var _title_label: Label
var _expiry: Tween
var _description_item: MoveableObject
var _instructions := {}
var _showing_instructions := false
var _flash: Tween              ## a success line turning green and back
var _hint_box: Control         ## the Hint button with its word
var _strip: Control            ## the bottom strip: the speaker's tag, the line and Hint, above the tutorial's dark
var _focused := false          ## the tutorial's dark is up (or, once released, fading out)
var _forced := false           ## the screen above the strip is blocked until `release_focus`
var _focus_world: ColorRect    ## the dark, under the strip; made on the first `focus`
var _focus_fade: Tween
var _focus_figure: Sprite2D    ## the sprite whose outline is lit; followed every frame, so a fading outline does not stay behind
var _hint_flash: Tween


## cfg keys: title, journal_hint, intro_title, intro_body, outro_title.
func setup(level: Node, cfg: Dictionary) -> void:
	Sound.play("level.enter")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_level = level
	_trace_open_visit()
	if Scroll.viewing:
		cfg = cfg.duplicate()
		cfg.intro_body = PUZZLES.message("view.intro")
	_cfg = cfg
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UI.theme()
	add_child(_root)
	_build_top_bar()
	_build_strip()
	_build_journal_page()
	_held = TextureRect.new()
	_held.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_held.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_held.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_held.modulate.a = 0.9
	_held.visible = false
	_root.add_child(_held)
	_intro = _build_intro(cfg.intro_title, cfg.intro_body, _enter_intro)
	_intro.visible = true
	_outro = _build_overlay(cfg.outro_title, "", "Go on", _go_on)
	_outro_text = _outro.find_child("Body", true, false)
	_build_pause()
	get_viewport().size_changed.connect(_resize_hud)
	_resize_hud.call_deferred()
	_sync_pause()
	if "--journal" in OS.get_cmdline_user_args():   # dev: open the Journal (for a screenshot)
		toggle_journal.call_deferred(true)


# ---------------------------------------------------------------- API used by the level

func top_height() -> float:
	return TOP_BAR + UI.BAND


## How far the speaker's tag reaches up above the strip (it sits centred on the strip's band).
func tag_reach() -> float:
	return (TAG_H - UI.BAND) / 2.0


func bottom_height() -> float:
	return STRIP


func is_blocking() -> bool:
	return _intro.visible or _outro.visible or _journal_page.visible or _pause.visible or _forced


## Darkens the screen above the bottom strip (the strip, with the speaker's tag, the line and Hint, stays lit). `force`
## also blocks everything above the strip and pauses the game, until `release_focus`. What stays lit is set by
## `set_focus_world`. While it is up the Hint button is greyed out, unless `force` (the step that is about Hint), when it
## flashes red.
func focus(force := false) -> void:
	if _focus_fade != null:
		_focus_fade.kill()
		_focus_fade = null
	if _focus_world == null:
		_focus_world = ColorRect.new()
		_focus_world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var shader := Shader.new()
		shader.code = FOCUS_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("dim", Color(UI.DIM, 0.72))
		_focus_world.material = mat
		_root.add_child(_focus_world)
		_root.move_child(_focus_world, _strip.get_index())
	_focused = true
	_forced = force
	set_hint_enabled(force)      # Hint can be pressed only in the forced step, which is about it
	flash_hint(force)
	_focus_world.mouse_filter = Control.MOUSE_FILTER_STOP if force else Control.MOUSE_FILTER_IGNORE
	_focus_world.show()
	(_focus_world.material as ShaderMaterial).set_shader_parameter("fade", 1.0)
	set_focus_world()
	_sync_pause()


## What the dark leaves lit: up to three scene spotlights and the outline of `figure`.
## It can be called while the dark is fading out.
func set_focus_world(spotlights: Array = [], figure: Sprite2D = null) -> void:
	if _focus_world == null or not _focus_world.visible:
		return
	var mat := _focus_world.material as ShaderMaterial
	mat.set_shader_parameter("size_px", _root.size)
	var holes := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
	var hole_basis := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
	for i in mini(spotlights.size(), 3):
		var spotlight: TextureRect = spotlights[i]
		var frame := spotlight.get_global_transform_with_canvas()
		var half := spotlight.size * 0.5
		var center := frame * half
		var back := frame.affine_inverse()
		holes[i] = Vector4(center.x, center.y, half.x, half.y)
		hole_basis[i] = Vector4(back.x.x, back.x.y, back.y.x, back.y.y)
	mat.set_shader_parameter("holes", holes)
	mat.set_shader_parameter("hole_basis", hole_basis)
	_focus_figure = figure
	mat.set_shader_parameter("masked", figure != null)
	_follow_focus_figure()


func _follow_focus_figure() -> void:
	if _focus_figure == null or not is_instance_valid(_focus_figure) or _focus_world == null:
		return
	var mat := _focus_world.material as ShaderMaterial
	var back := _focus_figure.get_global_transform_with_canvas().affine_inverse()
	var rect := _focus_figure.get_rect()
	mat.set_shader_parameter("mask", _focus_figure.texture)
	mat.set_shader_parameter("mask_rect", Vector4(rect.position.x, rect.position.y, rect.size.x, rect.size.y))
	mat.set_shader_parameter("mask_x", back.x)
	mat.set_shader_parameter("mask_y", back.y)
	mat.set_shader_parameter("mask_o", back.origin)
	mat.set_shader_parameter("mask_flip", _focus_figure.flip_h)


## The dark fades away over `FOCUS_FADE` (at once when `fade` is false) and the game is given back.
func release_focus(fade := true) -> void:
	if not _focused:       # already released: any fade in progress carries on
		if not fade and _focus_world != null:
			if _focus_fade != null:
				_focus_fade.kill()
				_focus_fade = null
			_focus_world.hide()
		return
	var was_forced := _forced
	_focused = false
	_forced = false
	set_hint_enabled(true)
	flash_hint(false)
	_focus_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if fade and _focus_world.visible:
		var mat := _focus_world.material as ShaderMaterial
		_focus_fade = create_tween()
		_focus_fade.tween_method(func(a: float) -> void: mat.set_shader_parameter("fade", a), 1.0, 0.0, FOCUS_FADE)
		_focus_fade.tween_callback(func() -> void:
			_focus_world.hide()
			_focus_figure = null)
	else:
		_focus_world.hide()
		_focus_figure = null
	if was_forced:
		_sync_pause()


func is_focused() -> bool:
	return _focused


## The Hint button can be pressed, or is greyed out and does nothing (during the tutorial steps that are not about it).
func set_hint_enabled(enabled: bool) -> void:
	(_hint_box.get_child(0) as TextureButton).disabled = not enabled
	_hint_box.modulate = Color.WHITE if enabled else Color(1.0, 1.0, 1.0, 0.45)


## The Hint button (its sign and its word) flashes red until `flash_hint(false)`, as Dangers' heka signs do: ink pulsing
## to red and back.
func flash_hint(on: bool) -> void:
	if _hint_flash != null:
		_hint_flash.kill()
		_hint_flash = null
	var button := _hint_box.get_child(0) as TextureButton
	var word := _hint_box.get_child(1) as Label
	button.self_modulate = Color.WHITE
	word.add_theme_color_override("font_color", UI.OCHRE)
	if not on:
		return
	var tint := func(u: float) -> void:
		var pulse := 0.5 + 0.5 * sin(u * TAU)
		button.self_modulate = Color.WHITE.lerp(UI.inked(UI.RED), pulse)
		word.add_theme_color_override("font_color", UI.OCHRE.lerp(UI.RED, pulse))
	_hint_flash = create_tween().set_loops()
	_hint_flash.tween_method(tint, 0.0, 1.0, HINT_FLASH)


func dismiss_intro() -> void:
	_intro.visible = false
	_sync_pause()


func reset_view() -> void:
	release_focus(false)
	set_hint_enabled(true)
	flash_hint(false)
	_revision += 1
	_instructions.clear()
	_show_line("", "", "default")
	_journal_entries.clear()
	for c in _journal_grid.get_children():
		c.queue_free()
	_journal_empty.visible = true
	_journal_title.text = "JOURNAL"
	_journal_page.visible = false
	_outro.visible = false
	_sync_pause()


func say(who: String, text: String, category := "default", seconds := MESSAGE_SECONDS,
		item: MoveableObject = null) -> void:
	_revision += 1
	_show_line(who, text, category)
	if who == "Hint" or category == "hint" or seconds < 0.0:
		return
	if is_instance_valid(item) and item.transport_mode == MoveableObject.TransportMode.DRAG_DROP:
		_description_item = item
		item.state_changed.connect(_description_state_changed)
		if item.state == MoveableObject.State.HELD:
			return
	_start_expiry(seconds)


func say_instructions(who: String, text: String, category := "default", active := Callable()) -> void:
	if active.is_valid():
		set_instructions(who, text, category, active)
	say(who, text, category, -1.0)
	_showing_instructions = active.is_valid()


func set_instructions(who: String, text: String, category: String, active: Callable) -> void:
	_instructions = {"who": who, "text": text, "category": category, "active": active}


func _description_state_changed(previous: MoveableObject.State, current: MoveableObject.State) -> void:
	if current == MoveableObject.State.HELD:
		_cancel_expiry()
	elif previous == MoveableObject.State.HELD:
		_start_expiry(AFTER_DRAG_SECONDS)


func _cancel_expiry() -> void:
	if _expiry:
		_expiry.kill()
		_expiry = null
	_tag.modulate.a = 1.0
	_say.modulate.a = 1.0


func _start_expiry(seconds: float) -> void:
	_cancel_expiry()
	_expiry = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	_expiry.tween_interval(seconds)
	_expiry.tween_property(_tag, "modulate:a", 0.0, MESSAGE_FADE)
	_expiry.parallel().tween_property(_say, "modulate:a", 0.0, MESSAGE_FADE)
	_expiry.tween_callback(_finish_expiry)


func _finish_expiry() -> void:
	_expiry = null
	if not _instructions.is_empty() and _instructions.active.is_valid() and _instructions.active.call():
		_show_line(_instructions.who, _instructions.text, _instructions.category)
		_showing_instructions = true
	else:
		_instructions.clear()
		_show_line("", "", "default")


func _process(_delta: float) -> void:
	if _focus_world != null and _focus_world.visible:
		_follow_focus_figure()
	if not _instructions.is_empty() and (not _instructions.active.is_valid() or not _instructions.active.call()):
		end_instructions()


func end_instructions() -> void:
	if _instructions.is_empty():
		return
	var showing := _showing_instructions
	_instructions.clear()
	if showing:
		_start_expiry(0.0)


func _show_line(who: String, text: String, category: String) -> void:
	_showing_instructions = false
	_cancel_expiry()
	if is_instance_valid(_description_item):
		_description_item.state_changed.disconnect(_description_state_changed)
	_description_item = null
	# Hint-button messages take precedence over the surrounding gameplay context.
	if who == "Hint":
		category = "hint"
	var color: Color = UI.TAG_HINT if category == "hint" else UI.TAG_MINIGAME if category == "minigame" else UI.TAG
	_tag.add_theme_stylebox_override("panel", UI.box(color, UI.INK, 4, 12, 0))
	_tag_label.add_theme_color_override("font_color", UI.INK if category == "hint" else UI.CREAM)
	if _flash:
		_flash.kill()
		_say.remove_theme_color_override("default_color")
	_text = UI.plain(text)
	_tag_label.text = who
	_tag.visible = who != ""
	_say.text = _keys(_text)   # always at the dialogue size (two font pixels to a screen pixel), never paged


## The line just said is a success: it turns green and back to ink, in time with the success glow.
func flash_success() -> void:
	Sound.play("success")
	var tint := func(c: Color) -> void: _say.add_theme_color_override("default_color", c)
	_flash = create_tween()
	_flash.tween_method(tint, UI.INK, UI.SUCCESS_INK, UI.SUCCESS_IN).set_trans(Tween.TRANS_SINE)
	_flash.tween_method(tint, UI.SUCCESS_INK, UI.INK, UI.SUCCESS_OUT).set_trans(Tween.TRANS_SINE)


func _sync_pause() -> void:
	var blocked := is_blocking()
	if _focus_world != null and _focused:
		_focus_world.visible = not (_intro.visible or _outro.visible or _journal_page.visible or _pause.visible)
	if get_tree().paused and not blocked:
		# A key used while reading must not become a movement/exit on resume.
		for action in ["ui_left", "ui_right", "ui_up", "ui_down", "ui_accept"]:
			Input.action_release(action)
	if blocked:
		TRACE.reset_exploration()
	get_tree().paused = blocked


## Deferred messages are discarded when an interaction, reset, or later line supersedes them.
func say_later(who: String, text: String, seconds: float, category := "default") -> void:
	var revision := _revision
	await get_tree().create_timer(seconds, false).timeout
	if revision == _revision:
		say(who, text, category)


func show_outro_later(body: String, seconds: float) -> void:
	var revision := _revision
	await get_tree().create_timer(seconds, false).timeout
	if revision == _revision:
		show_outro(body)


## The piece follows the pointer at roughly its on-screen size.
func update_held(piece: String, tex: Texture2D, zoom: float) -> void:
	_held.visible = piece != ""
	if piece == "":
		return
	_held.texture = tex
	_held.size = tex.get_size() * zoom * 0.8
	_held.position = _root.get_local_mouse_position() + Vector2(14, 10)


func add_journal_entry(label: String, note: String, tex: Texture2D, count: int, total: int, id := "", speaker := "") -> void:
	_journal_empty.visible = false
	_journal_title.text = "Journal · %d/%d" % [count, total]
	if id == "":
		id = label
	if speaker == "":
		speaker = label
	if _journal_entries.has(id):
		var old: Dictionary = _journal_entries[id]
		old.label.text = label
		old.picture.texture = tex
		old.text = note
		old.speaker = speaker
		return
	var entry := VBoxContainer.new()
	entry.custom_minimum_size.x = 112
	entry.mouse_filter = Control.MOUSE_FILTER_STOP
	entry.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UI.box(UI.DARK_PAPYRUS, UI.RULE, 2, 4, 4))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := TextureRect.new()
	pic.texture = tex
	pic.custom_minimum_size = Vector2(104, 72)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(pic)
	var name_label := Label.new()
	name_label.text = label
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.custom_minimum_size.x = 112
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entry.add_child(frame)
	entry.add_child(name_label)
	_journal_entries[id] = {"node": entry, "label": name_label, "picture": pic, "text": note, "speaker": speaker}
	entry.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var observed: Dictionary = _journal_entries[id]
			say(observed.speaker, observed.text))
	_journal_grid.add_child(entry)
	_journal_grid.move_child(entry, 0)


func show_outro(body: String) -> void:
	Sound.play("level.complete")
	var next := Scroll.next_built(_level.scene_file_path.get_file().get_basename())
	var destination: String = "Next: [b]%s[/b]." % next.title if not next.is_empty() else "Return to the scroll."
	_outro_text.text = _keys(body + "\n\n" + destination)
	_outro.visible = true
	_resize_hud.call_deferred()
	_sync_pause()


## The Journal opens over the scene; [j] or the button toggles it, [esc] or a click beside it closes it.
func toggle_journal(open := not _journal_page.visible) -> void:
	if _journal_page.visible != open:
		TRACE.click("journal", "hud")
		Sound.play("journal.open" if open else "journal.close")
		TRACE.event("journal", {"open": open})
	_journal_page.visible = open
	_sync_pause()


func _enter_intro() -> void:
	TRACE.click("enter", "hud")
	dismiss_intro()


func _go_on() -> void:
	TRACE.click("go_on", "hud")
	Scroll.finish(_level.scene_file_path.get_file().get_basename())


func _trace_open_visit() -> void:
	if not _level.scene_file_path.is_empty():
		TRACE.open_visit(_level.scene_file_path.get_file().get_basename(), Scroll.viewing, _level)


func _restart() -> void:
	TRACE.click("restart", "hud")
	TRACE.close_visit("restart")
	restart_pressed.emit()
	_trace_open_visit()


func _menu() -> void:
	TRACE.click("menu", "hud")
	TRACE.close_visit("menu")
	menu_pressed.emit()


## The pause box: the menu icon opens it, and so does [esc] when nothing in the level used the key (Scroll passes it on).
func open_pause() -> void:
	if is_blocking() or _pause.visible:
		return
	TRACE.click("pause", "hud")
	_pause.open()
	_sync_pause()


func close_pause() -> void:
	if not _pause.visible:
		return
	_pause.close()
	_sync_pause()


func _build_pause() -> void:
	_pause = PAUSE_BOX.new()
	_root.add_child(_pause)
	_pause.resumed.connect(close_pause)
	_pause.restart_requested.connect(func():
		close_pause()
		_restart())
	_pause.menu_requested.connect(_menu)
	_pause.reset_confirmed.connect(func():
		Scroll.begin_again()
		_menu())
	Scroll.open_pause = open_pause


func _hint() -> void:
	TRACE.click("hint", "hud")
	Sound.play("hint")
	TRACE.event("hint_request", {"puzzle_action": true})
	hint_pressed.emit()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if _pause.visible:
		if _pause.handle_key(event):
			get_viewport().set_input_as_handled()
		return
	if _intro.visible or _outro.visible:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] or (_intro.visible and event.keycode == KEY_ESCAPE):
			if _intro.visible:
				_enter_intro()
			else:
				_go_on()
			get_viewport().set_input_as_handled()
		return
	if _journal_page.visible and event.keycode in [KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN, KEY_HOME, KEY_END]:
		match event.keycode:
			KEY_UP: _journal_scroll.scroll_vertical -= 70
			KEY_DOWN: _journal_scroll.scroll_vertical += 70
			KEY_PAGEUP: _journal_scroll.scroll_vertical -= 240
			KEY_PAGEDOWN: _journal_scroll.scroll_vertical += 240
			KEY_HOME: _journal_scroll.scroll_vertical = 0
			KEY_END: _journal_scroll.scroll_vertical = int(_journal_scroll.get_v_scroll_bar().max_value)
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_ESCAPE and _journal_page.visible:
		toggle_journal(false)
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- building

func _build_top_bar() -> void:
	var bar := ColorRect.new()
	bar.color = UI.DARK_PAPYRUS
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = TOP_BAR
	_root.add_child(bar)
	UI.band(bar, "band_top", Control.PRESET_BOTTOM_WIDE, Rect2(0, 0, 0, UI.BAND))
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 16
	row.offset_right = -16
	row.add_theme_constant_override("separation", 22)
	bar.add_child(row)
	var title := Label.new()
	_title_label = title
	title.text = _cfg.title
	title.add_theme_font_size_override("font_size", UI.BIG)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	row.add_child(spacer)
	row.add_child(UI.icon_button("restart", "Restart", _restart))
	row.add_child(UI.icon_button("menu", "Menu", open_pause))


## The strip: deep papyrus under the band (and, if BOXED, inside it along the screen's edges), the
## line said with its speaker's tag on the band, what you carry, Journal and Hint.
func _build_strip() -> void:
	var strip := ColorRect.new()
	strip.color = UI.DARK_PAPYRUS
	strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top = -STRIP
	_root.add_child(strip)
	_strip = strip
	UI.band(strip, "band_top", Control.PRESET_TOP_WIDE, Rect2(0, 0, 0, UI.BAND))
	var edge := EDGE if BOXED else 0.0
	if BOXED:
		UI.band(strip, "band_bottom", Control.PRESET_BOTTOM_WIDE, Rect2(0, -EDGE, 0, 0))
		UI.band(strip, "band_left", Control.PRESET_LEFT_WIDE, Rect2(0, UI.BAND, EDGE, -EDGE))
		UI.band(strip, "band_right", Control.PRESET_RIGHT_WIDE, Rect2(-EDGE, UI.BAND, 0, -EDGE))

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = edge + 28
	row.offset_right = -edge - 16
	row.offset_top = UI.BAND + 8
	row.offset_bottom = -edge - 8
	row.add_theme_constant_override("separation", 24)
	strip.add_child(row)

	# what is said, centred in the strip
	_say = _rich(UI.DIALOGUE)
	_say.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_say.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_say.add_theme_constant_override("line_separation", 0)
	_say.add_theme_constant_override("paragraph_separation", 0)
	row.add_child(_say)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	buttons.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hint_box = _labelled_button("hint", "hint", "", _hint)
	buttons.add_child(_hint_box)
	row.add_child(buttons)

	# the speaker's tag sits on the band
	_tag = PanelContainer.new()
	_tag.add_theme_stylebox_override("panel", UI.box(UI.TAG, UI.INK, 4, 12, 0))
	_tag.custom_minimum_size.y = TAG_H
	_tag.position = Vector2(edge + 24, (UI.BAND - TAG_H) / 2.0)
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.visible = false
	_tag_label = Label.new()
	_tag_label.add_theme_color_override("font_color", UI.CREAM)
	_tag_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tag.add_child(_tag_label)
	strip.add_child(_tag)


## The Journal: a page over the scene, between the title bar and the strip.
func _build_journal_page() -> void:
	_journal_page = ColorRect.new()
	(_journal_page as ColorRect).color = UI.DIM
	_journal_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	_journal_page.offset_top = top_height()
	_journal_page.offset_bottom = -STRIP
	_journal_page.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal_page.visible = false
	_journal_page.gui_input.connect(func(e):    # a click beside the page closes it
		if e is InputEventMouseButton and e.pressed:
			toggle_journal(false))
	_root.add_child(_journal_page)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_journal_page.add_child(center)
	var sheet := PanelContainer.new()
	sheet.add_theme_stylebox_override("panel", UI.box(UI.PAPYRUS, UI.INK, 4, 28, 20))
	center.add_child(sheet)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	sheet.add_child(v)
	var head := HBoxContainer.new()
	_journal_title = Label.new()
	_journal_title.text = "JOURNAL"
	_journal_title.add_theme_font_size_override("font_size", UI.BIG)
	_journal_title.add_theme_color_override("font_color", UI.TAG)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var close := Label.new()
	close.text = "↑↓ scroll · j/esc close"
	close.add_theme_color_override("font_color", UI.OCHRE)
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_journal_title)
	head.add_child(spacer)
	head.add_child(close)
	v.add_child(head)
	var rule := ColorRect.new()
	rule.color = UI.INK
	rule.custom_minimum_size.y = 4
	v.add_child(rule)
	_journal_empty = Label.new()
	_journal_empty.text = _cfg.get("journal_hint", "")
	_journal_empty.add_theme_color_override("font_color", UI.OCHRE)
	v.add_child(_journal_empty)
	var scroll := ScrollContainer.new()
	_journal_scroll = scroll
	scroll.custom_minimum_size = Vector2(600, 280)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_journal_grid = GridContainer.new()
	_journal_grid.columns = 7
	_journal_grid.add_theme_constant_override("h_separation", 22)
	_journal_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_journal_grid)
	v.add_child(scroll)


func _build_overlay(title: String, body: String, button: String, on_press: Callable) -> Control:
	var dim := ColorRect.new()
	dim.color = Color(UI.DIM, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.visible = false
	_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.box(UI.PAPYRUS, UI.INK, 4, 36, 30))
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	panel.add_child(v)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", UI.BIG)
	t.add_theme_color_override("font_color", UI.TAG)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var b := _rich(UI.DIALOGUE)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.name = "Body"
	b.custom_minimum_size.x = OVERLAY_W
	b.text = _keys(body)
	scroll.add_child(b)
	_overlay_layouts.append({"scroll": scroll, "body": b, "title": t})
	var btn := Button.new()
	btn.text = button
	btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	btn.add_theme_font_size_override("font_size", UI.BIG)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(on_press)
	var button_margin := MarginContainer.new()
	button_margin.add_theme_constant_override("margin_top", 6)
	button_margin.add_child(btn)
	v.add_child(button_margin)
	_overlay_layouts[-1]["button"] = btn
	return dim


## The level's intro card, in the star border: the level's title over the shared double rule, the instructions at the
## dialogue size, 900 px wide, and the red Play button. [enter], [space] and the click play; [esc] leaves.
func _build_intro(title: String, body: String, on_press: Callable) -> Control:
	var dim := ColorRect.new()
	dim.color = Color(UI.DIM, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.visible = false
	_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var box := STAR_BOX.new()
	center.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	box.add_child(v)
	var head := UI.heading(title)
	v.add_child(head)
	var gap := Control.new()
	gap.custom_minimum_size.y = INTRO_GAP
	v.add_child(gap)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(scroll)
	var b := _rich(UI.DIALOGUE)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.name = "Body"
	b.custom_minimum_size.x = OVERLAY_W
	b.text = _keys(body)
	scroll.add_child(b)
	var btn := UI.boxed_button("Play", true)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(on_press)
	var button_margin := MarginContainer.new()
	button_margin.add_theme_constant_override("margin_top", INTRO_BUTTON_GAP)
	button_margin.add_child(btn)
	v.add_child(button_margin)
	_overlay_layouts.append({"scroll": scroll, "body": b, "title": head.get_child(0), "button": btn, "stars": true})
	return dim


## An icon button with a small word under it (the Journal's count, "hint").
func _labelled_button(icon: String, word: String, tip: String, on_press: Callable) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var b := UI.icon_button(icon, tip, on_press)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER   # signs centre on one line, the words sit below
	var l := Label.new()
	l.text = word
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", UI.OCHRE)
	v.add_child(b)
	v.add_child(l)
	return v


## `text` with its bracketed key names escaped for BBCode.
static func _keys(text: String) -> String:
	text = text.replace("\n\n", "\n")
	text = text.replace("[b]", "[color=#%s]" % UI.TAG.to_html(false)).replace("[/b]", "[/color]")
	text = text.replace("[i]", "[color=#%s]" % UI.OCHRE.to_html(false)).replace("[/i]", "[/color]")
	for k in KEY_NAMES:
		text = text.replace("[%s]" % k, "[lb]%s[rb]" % k)
	return text


func _rich(size: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _resize_hud() -> void:
	var viewport := get_viewport().get_visible_rect().size
	_title_label.add_theme_font_size_override("font_size", UI.SMALL if viewport.x < 900.0 else UI.BIG)
	_pause.fit(viewport.x)
	var journal_width := clampf(viewport.x - 100.0, 240.0, 960.0)
	_journal_scroll.custom_minimum_size = Vector2(journal_width, clampf(viewport.y - top_height() - STRIP - 150.0, 80.0, 380.0))
	_journal_grid.columns = maxi(1, floori((journal_width + 22.0) / 134.0))
	for layout in _overlay_layouts:
		var starred: bool = layout.get("stars", false)
		var width := clampf(viewport.x - (2.0 * STAR_BOX.INSET + 40.0 if starred else 120.0), 200.0, OVERLAY_W)
		layout.body.custom_minimum_size.x = width
		layout.title.custom_minimum_size.x = width
		var available: float = viewport.y - 142.0 - layout.title.get_combined_minimum_size().y - layout.button.get_combined_minimum_size().y
		if starred:   # the box's margins and border, the rules, the gaps, one tile of rounding, and a little air
			available = viewport.y - 2.0 * STAR_BOX.INSET - STAR_BOX.TILE - 16.0 - 8.0 - INTRO_GAP - INTRO_BUTTON_GAP - 16.0 \
					- layout.title.get_combined_minimum_size().y - layout.button.get_combined_minimum_size().y
		var height: float = minf(maxf(40.0, available), layout.body.get_content_height() + (0.0 if starred else 8.0))
		layout.scroll.custom_minimum_size = Vector2(width, maxf(40.0, height))


func _exit_tree() -> void:
	if Scroll.open_pause == open_pause:
		Scroll.open_pause = Callable()
	get_tree().paused = false
