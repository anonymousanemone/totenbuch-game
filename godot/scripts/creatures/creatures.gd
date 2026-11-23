extends Node2D

const DESCRIPTIONS := preload("res://scripts/descriptions.gd")
const HUD := preload("res://scripts/hud.gd")
const SCROLL_CAMERA := preload("res://scripts/scroll_camera.gd")

const RULE_HALF_WIDTH := 2.0
const RULE_SPACING := 8.0
const CAPTION_BOTTOM := 121.0

var _level: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/creatures/level.json"))
var _catalog := DESCRIPTIONS.new("creatures")
var _messages: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/creatures/messages.json"))
var _selected: Node2D
var _hover: Node2D
var _glows: Array[Sprite2D] = []
var _tag: PanelContainer
var _tag_label: Label
var _details: Label
var _alone: Button
var _proceed: Button
var _playfield: Rect2

@onready var _avatar: Node2D = $Avatar
@onready var _camera: Camera2D = $Camera
@onready var _creatures: Node2D = $Pieces
@onready var _start := _avatar.position


func _ready() -> void:
	_catalog.use_boxes($Hitboxes)
	_avatar.speed *= float(_level.scale)
	_avatar.bob_height *= float(_level.scale)
	_avatar.z_index = 2
	_creatures.z_index = 1
	get_viewport().size_changed.connect(_fit_frame)
	_fit_frame()
	_build_controls()
	_reset()


func _process(_delta: float) -> void:
	_set_hover(_creature_at(get_global_mouse_position()))


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var point := get_global_mouse_position()
	var creature := _creature_at(point)
	if creature != null:
		_select(creature)
	elif _playfield.has_point(point):
		_avatar.walk_to(point.x)


func _fit_frame() -> void:
	var viewport := get_viewport_rect().size
	var top: float = HUD.TOP_BAR + UI.BAND
	var span := {"left": SCROLL_CAMERA.view_left(_level), "right": SCROLL_CAMERA.view_right(_level),
		"top": SCROLL_CAMERA.VIEW_TOP, "bottom": SCROLL_CAMERA.view_height(_level)}
	SCROLL_CAMERA.follow(_camera, viewport, top, HUD.STRIP, 1.0, _level.scale, span, _level.width * 0.5)
	_camera.force_update_scroll()
	var view := SCROLL_CAMERA.visible_rect(_camera, viewport)
	var z := _camera.zoom.x
	var outer := view.grow_individual(-RULE_HALF_WIDTH, -top / z - RULE_HALF_WIDTH,
		-RULE_HALF_WIDTH, -HUD.STRIP / z - RULE_HALF_WIDTH)
	var inner := outer.grow(-RULE_SPACING)
	$Strip/OuterRule.points = _corners(outer)
	$Strip/InnerRule.points = _corners(inner)
	for rule: Line2D in [$Strip/CaptionHeader, $Strip/GroundRule, $Strip/LowerGroundRule]:
		var y := rule.points[0].y
		rule.points = PackedVector2Array([Vector2(inner.position.x, y), Vector2(inner.end.x, y)])
	_playfield = Rect2(inner.position.x, CAPTION_BOTTOM, inner.size.x, float(_level.ground) - CAPTION_BOTTOM)
	var avatar_half_width: float = _avatar.sprite.texture.get_width() * 0.5
	_avatar.min_x = inner.position.x + avatar_half_width
	_avatar.max_x = inner.end.x - avatar_half_width


func _corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])


func _creature_at(point: Vector2) -> Node2D:
	if not _playfield.has_point(point):
		return null
	for creature: Node2D in _creatures.get_children():
		if creature != _selected and _hits(creature, point):
			return creature
	return _selected if _selected != null and _hits(_selected, point) else null


func _hits(creature: Node2D, point: Vector2) -> bool:
	for sprite: Sprite2D in creature.get_children():
		if _catalog.hit(sprite, point):
			return true
	return false


func _set_hover(creature: Node2D) -> void:
	if creature == _hover:
		return
	for glow in _glows:
		var tween := glow.create_tween()
		var strength: float = glow.material.get_shader_parameter("strength")
		UI.glow_step(tween, glow, strength, 0.0, UI.HOVER_FADE)
		tween.tween_callback(glow.queue_free)
	_glows.clear()
	_hover = creature
	if _hover != null:
		for sprite: Sprite2D in _hover.get_children():
			_glows.append(UI.hover_glow(sprite))


func _select(creature: Node2D) -> void:
	if _selected != null and _selected != creature:
		_selected.return_home()
		_selected.z_index = 0
	_selected = creature
	_proceed.disabled = creature != $Pieces/min
	_tag.visible = creature != null
	if creature == null:
		_details.text = ""
		return
	creature.z_index = -1
	creature.follow(_avatar)
	_tag_label.text = _messages[String(creature.name)]
	_details.text = _catalog.text(creature.get_child(0).get_meta("registry_id"))


func _reset() -> void:
	_avatar.stop()
	_avatar.position = _start
	_avatar.facing = -1
	_select(null)


func _build_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "StageControls"
	add_child(layer)
	var chrome := Control.new()
	chrome.set_anchors_preset(Control.PRESET_FULL_RECT)
	chrome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chrome.theme = UI.theme()
	chrome.theme.set_stylebox("disabled", "Button", UI.box(Color(UI.DARK_PAPYRUS, 0.5), UI.RULE, 4, 16, 8))
	chrome.theme.set_color("font_disabled_color", "Button", UI.RULE)
	layer.add_child(chrome)

	var bar := ColorRect.new()
	bar.color = UI.DARK_PAPYRUS
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = HUD.TOP_BAR
	chrome.add_child(bar)
	UI.band(bar, "band_top", Control.PRESET_BOTTOM_WIDE, Rect2(0, 0, 0, UI.BAND))
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_FULL_RECT)
	top.offset_left = 16
	top.offset_right = -16
	top.add_theme_constant_override("separation", 22)
	bar.add_child(top)
	var title := Label.new()
	title.text = _messages.title
	title.add_theme_font_size_override("font_size", UI.BIG)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title)
	top.add_child(UI.icon_button("restart", "Restart", _reset))
	top.add_child(UI.icon_button("menu", "Menu", func(): get_tree().change_scene_to_file(Scroll.MENU)))

	var strip := ColorRect.new()
	strip.color = UI.DARK_PAPYRUS
	strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top = -HUD.STRIP
	chrome.add_child(strip)
	UI.band(strip, "band_top", Control.PRESET_TOP_WIDE, Rect2(0, 0, 0, UI.BAND))
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 28
	row.offset_top = UI.BAND + 8
	row.offset_right = -16
	row.offset_bottom = -8
	row.add_theme_constant_override("separation", 16)
	strip.add_child(row)
	_details = Label.new()
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD
	_details.add_theme_font_size_override("font_size", 24)
	row.add_child(_details)
	_alone = _strip_button(row, _messages.alone, func(): Scroll.enter_from_creatures())
	_proceed = _strip_button(row, _messages.proceed, func():
		if _selected == $Pieces/min:
			Scroll.enter_from_creatures(true))

	_tag = PanelContainer.new()
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.add_theme_stylebox_override("panel", UI.box(UI.TAG, UI.INK, 4, 12, 0))
	_tag.custom_minimum_size.y = HUD.TAG_H
	_tag.position = Vector2(24.0, (UI.BAND - HUD.TAG_H) / 2.0)
	strip.add_child(_tag)
	_tag_label = Label.new()
	_tag_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tag_label.add_theme_color_override("font_color", UI.CREAM)
	_tag.add_child(_tag_label)


func _strip_button(row: HBoxContainer, label: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	row.add_child(button)
	return button
