## The look shared by the HUD and the menus: the palette, the pixel font, square panels, the
## scroll's frame band, and bare pixel icons that act as buttons. Old Fax is a pixel font: 16 px
## is one font pixel to a screen pixel, 32 px two.
class_name UI
extends RefCounted

const FONT := preload("res://assets/fonts/OldFax.ttf")
const BIG := 32
const SMALL := 16
const DIALOGUE := 32
const BAND := 16.0            ## the frame band's thickness

const PAPYRUS := Color("e2d0a6")     ## the scene's papyrus: pages
const DARK_PAPYRUS := Color("cbb07c") ## dark papyrus: bars, strips, buttons
const INK := Color("2e1d10")
const RULE := Color("8f7142")
const OCHRE := Color("62380e")
const TAG := Color("963e28")         ## speakers' tags, headings, the main button
const TAG_MINIGAME := Color("456137") ## minigame instructions, clues and feedback
const TAG_HINT := Color("d2ad46")     ## Hint-button messages; the band in the Journal's border
const LIGHTTEXT := Color("f1e7cd")
const FIBRE := Color("785929")       ## the fibres and blotches in the scroll paper (the paper itself is PAPYRUS)
const LIGHT := Color("fff2c7")       ## the warm light of the finale (Procession) and of the slit in the doors
const LIGHT_CORE := Color("fffae6")  ## the heart of that light

# Display colors and ink multipliers are deliberately separate.
const RED := Color("b55b3c")         ## the red: anything red ends exactly this, at 100%
const DARK_RED := Color("751c18")    ## the selected spear band (Dangers 41)
const ICON_HOVER := Color(OCHRE.r / INK.r, OCHRE.g / INK.g, OCHRE.b / INK.b)   ## an icon button's ink turns OCHRE while the pointer or focus is on it (the modulate that does it, as `inked` makes one)
## Faint ink: dark red-brown at 25% opacity. It marks where a piece is to be dragged.
const FAINT_INK := Color("571d0a", 0.25)
const HOVER_SHADE := 0.25     ## how far a button's fill moves toward LIGHTTEXT (lightens) while the pointer is on it
const GLOW := Color(1.0, 0.76, 0.28, 0.6)   ## the hover glow, gold (#ffc247), opacity in the colour: every level
const GLOW_REACH := 9.0       ## texture px the hover glow reaches out, everywhere
## Matches the level selector in glow.gdshader.
enum Glow { DEFAULT, PROCESSION, SUCCESS }
const SUCCESS_GLOW := Color(156.0 / 255.0, 184.0 / 255.0, 79.0 / 255.0, 0.4)  ## light green #9cb84f (the midterm's), opacity in the colour: every level
const SUCCESS_GLOW_REACH := 20.0   ## texture px the success glow reaches out, everywhere
const SUCCESS_IN := 0.8       ## s for a success glow to come up ...
const SUCCESS_OUT := 3.2      ## ... and to fade
const HOVER_FADE := 0.15      ## s for a hover glow to fade in (Dangers and Procession fade it out over the same time)
const SUCCESS_INK := Color("74886a")  ## a success line in the strip turns this green, then back to ink
const DIM := Color(0.12, 0.08, 0.04, 0.5)
const GLOW_SHADER := preload("res://scripts/glow.gdshader")

const IMAGES := "res://assets/ui/%s.png"

## The palette by name: what a scene's `palette` metadata names (see `paint`).
const NAMES := {
	"INK": INK, "PAPYRUS": PAPYRUS, "DARK_PAPYRUS": DARK_PAPYRUS, "RULE": RULE, "OCHRE": OCHRE, "TAG": TAG,
	"LIGHTTEXT": LIGHTTEXT, "RED": RED, "FIBRE": FIBRE,
}
const PAPER_SHADER := "res://scripts/papyrus.gdshader"
const FIGURE_SHADER_PATH := "res://scripts/figure.gdshader"
const SHAKE_REST := "shake_rest"    ## meta: the rest rotation a shaken drawing returns to
const SHAKE_TWEEN := "shake_tween"  ## meta: the shake running on a drawing


## A button's fill under the pointer: its own fill, lightened toward LIGHTTEXT by `HOVER_SHADE`. Every button shares this one rule.
static func hover_shade(fill: Color) -> Color:
	return fill.lerp(LIGHTTEXT, HOVER_SHADE)


## The modulate that turns a drawing in ink into `color` exactly (its alpha is kept). Palette
## colours are shown as they are; a sprite drawn in ink is tinted with `UI.inked(UI.RED)`.
static func inked(color: Color) -> Color:
	return Color(color.r / INK.r, color.g / INK.g, color.b / INK.b, color.a)


## A palette colour by name: "INK", ["DARK_PAPYRUS", 0.5] for that colour at that opacity, or {"hover": "TAG"} for
## that colour lightened for a button under the pointer.
static func named(spec) -> Color:
	if spec is Dictionary:   # {"hover": "TAG"}: that fill, lightened for a button under the pointer
		return hover_shade(NAMES[spec.hover])
	if spec is Array:
		return Color(NAMES[spec[0]], spec[1])
	return NAMES[spec]


## A scene never writes a palette colour out. A node, style box, theme or material names it in its
## `palette` metadata ({"color": "INK"}, {"bg_color": ["DARK_PAPYRUS", 0.5]}, a theme's
## "Button/colors/font_color", a material's "shader_parameter/x"), and the scene's script calls this
## on its root once. It also gives the paper and figure shaders their colours (`paper`).
static func paint(root: Node) -> void:
	_paint_node(root, {})


static func _paint_node(node: Node, done: Dictionary) -> void:
	_apply(node, done)
	if node is CanvasItem:
		var material = (node as CanvasItem).material
		if material is ShaderMaterial:
			_apply(material, done)
			paper(material)
	if node is Control:
		var control := node as Control
		for property in control.get_property_list():
			if String(property.name).begins_with("theme_override_styles/"):
				_apply(control.get(property.name), done)
		if control.theme != null:
			_paint_theme(control.theme, done)
	for child in node.get_children():
		_paint_node(child, done)


static func _paint_theme(theme: Theme, done: Dictionary) -> void:
	_apply(theme, done)
	for type in theme.get_type_list():
		for style in theme.get_stylebox_list(type):
			_apply(theme.get_stylebox(style, type), done)


static func _apply(object: Object, done: Dictionary) -> void:
	if object == null or not object.has_meta("palette") or done.has(object.get_instance_id()):
		return
	done[object.get_instance_id()] = true
	var spec: Dictionary = object.get_meta("palette")
	for key in spec:
		var color := named(spec[key])
		if object is Theme:   # "Button/colors/font_color"
			var parts: PackedStringArray = String(key).split("/")
			(object as Theme).set_color(parts[2], parts[0], color)
		else:
			object.set(key, color)


## The scroll paper's colours for a papyrus or figure material: the paper is `PAPYRUS`, so a figure
## filled with it hides the lines behind it. Any other material is left alone.
static func paper(material: ShaderMaterial) -> void:
	if material.shader == null:
		return
	var path := material.shader.resource_path
	if path == PAPER_SHADER or path == FIGURE_SHADER_PATH:
		material.set_shader_parameter("base", PAPYRUS)
		material.set_shader_parameter("fibre", FIBRE)
	if path == FIGURE_SHADER_PATH:
		material.set_shader_parameter("ink", INK)


## The warm light of the finale and of the slit of light, for `light.gdshader` and `slit_light.gdshader`.
static func light(material: ShaderMaterial) -> void:
	material.set_shader_parameter("light", LIGHT)
	material.set_shader_parameter("core", LIGHT_CORE)


## The red rim of a crumbling drawing, for `dissolve.gdshader`: exactly `RED`.
static func dissolve(material: ShaderMaterial) -> void:
	material.set_shader_parameter("rim", RED)


## Only walking and reading a restored scroll (`Scroll.viewing`, looked up by name so this script
## compiles before the autoloads exist).
static func viewing() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	return tree != null and tree.root.has_node("Scroll") and tree.root.get_node("Scroll").viewing


## A tiled run of the frame band (`image` in assets/ui), laid along one side of `parent`. While only walking and
## reading a restored scroll it is the band's `_view` image (the fourth border of art/border-tiles.png) where there is one.
static func band(parent: Control, image: String, preset: int, offsets: Rect2) -> void:
	var t := TextureRect.new()
	t.texture = load(IMAGES % (image + "_view" if viewing() and ResourceLoader.exists(IMAGES % (image + "_view")) else image))
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_preset(preset)
	t.offset_left = offsets.position.x
	t.offset_top = offsets.position.y
	t.offset_right = offsets.size.x
	t.offset_bottom = offsets.size.y
	parent.add_child(t)


## A bare pixel icon (assets/ui/icon_<icon>.png) that acts as a button.
static func icon_button(icon: String, tip: String, on_press: Callable, keyboard := false) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load(IMAGES % ("icon_" + icon))
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_ALL if keyboard else Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(on_press)
	b.mouse_entered.connect(func(): b.modulate = ICON_HOVER)
	b.mouse_exited.connect(func(): b.modulate = Color.WHITE)
	b.focus_entered.connect(func(): b.modulate = ICON_HOVER)
	b.focus_exited.connect(func(): b.modulate = Color.WHITE)
	return b


## A square-cornered panel: fill, border, and padding.
static func box(bg: Color, border: Color, border_w: int, pad_x := 8, pad_y := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	return s


## The heading of the popup boxes (intro, pause, Settings), the same in each: `title` in tag red over a
## double rule, a 4 px line, a 4 px gap and a 4 px line. Its label is the first child.
static func heading(title: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", BIG)
	label.add_theme_color_override("font_color", TAG)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.set_meta("font_size", BIG)
	v.add_child(label)
	for i in 2:
		var rule := ColorRect.new()
		rule.color = INK
		rule.custom_minimum_size.y = 4
		v.add_child(rule)
	return v


## A boxed button as the title page's: dark papyrus in a 4 px ink border, lightened under the pointer (`hover_shade`),
## red when it has the keyboard's focus. `main` is the red one (the title page's Play), lightened the same way.
static func boxed_button(text: String, main := false) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", BIG)
	b.set_meta("font_size", BIG)
	b.add_theme_stylebox_override("normal", box(TAG if main else DARK_PAPYRUS, INK, 4, 16, 8))
	b.add_theme_stylebox_override("hover", box(hover_shade(TAG if main else DARK_PAPYRUS), INK, 4, 16, 8))
	b.add_theme_stylebox_override("pressed", box(hover_shade(TAG if main else DARK_PAPYRUS), INK, 4, 16, 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new() if main else box(TAG, INK, 4, 16, 8))
	b.add_theme_color_override("font_color", LIGHTTEXT if main else INK)
	b.add_theme_color_override("font_hover_color", LIGHTTEXT if main else TAG)
	b.add_theme_color_override("font_pressed_color", LIGHTTEXT if main else TAG)
	b.add_theme_color_override("font_focus_color", LIGHTTEXT)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


static func theme() -> Theme:
	var th := Theme.new()
	th.default_font = FONT
	th.default_font_size = SMALL
	th.set_constant("line_spacing", "Label", 6)
	th.set_constant("line_separation", "RichTextLabel", 6)
	th.set_constant("paragraph_separation", "RichTextLabel", 10)
	th.set_color("font_color", "Label", INK)
	th.set_color("default_color", "RichTextLabel", INK)
	th.set_color("font_color", "Button", INK)
	th.set_color("font_hover_color", "Button", INK)
	th.set_color("font_pressed_color", "Button", INK)
	th.set_color("font_focus_color", "Button", INK)
	th.set_stylebox("normal", "Button", box(PAPYRUS, INK, 4, 16, 8))
	th.set_stylebox("hover", "Button", box(hover_shade(PAPYRUS), INK, 4, 16, 8))
	th.set_stylebox("pressed", "Button", box(DARK_PAPYRUS, INK, 4, 16, 8))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())   # menu buttons turn red instead (menu.gd)
	th.set_stylebox("panel", "TooltipPanel", box(PAPYRUS, INK, 2, 8, 4))
	th.set_color("font_color", "TooltipLabel", INK)
	return th


static func glow_material(texture: Texture2D, level: Glow = Glow.DEFAULT) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = GLOW_SHADER
	mat.set_shader_parameter("level", level)
	mat.set_shader_parameter("default_color", GLOW)
	mat.set_shader_parameter("procession", GLOW)
	mat.set_shader_parameter("success", SUCCESS_GLOW)
	mat.set_shader_parameter("pad", SUCCESS_GLOW_REACH if level == Glow.SUCCESS else GLOW_REACH)
	mat.set_shader_parameter("strength", 0.0)
	if texture is AtlasTexture:
		var atlas := texture as AtlasTexture
		var whole: Vector2 = atlas.atlas.get_size()
		var rect: Rect2 = atlas.region
		mat.set_shader_parameter("region", Vector4(rect.position.x / whole.x, rect.position.y / whole.y, rect.size.x / whole.x, rect.size.y / whole.y))
	return mat


## A glow behind part of a sprite's drawing: `region` in the sprite's px (in the frame it shows,
## if it is a sheet; the sprite not centred). Part for whole: a figure in the strip, or one figure
## of a sprite that holds several. An optional texture supplies the already-cropped drawing.
## Added under `sprite`, so it moves with it; its strength starts at 0.
static func part_glow(sprite: Sprite2D, region: Rect2, level: Glow = Glow.DEFAULT, texture: Texture2D = null) -> Sprite2D:
	if texture == null:
		var cell := sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes)
		var rect := Rect2(region.position + Vector2(sprite.frame_coords) * cell, region.size)
		texture = WebScrollTexture.region(sprite.texture, rect)
	var g := Sprite2D.new()
	g.texture = texture
	g.centered = false
	g.position = region.position
	g.show_behind_parent = true
	g.material = glow_material(texture, level)
	sprite.add_child(g)
	return g


## A glow behind a sprite's whole drawing (the frame it shows, if it is a sheet, following it as
## the frame changes). Added under `sprite`; its strength starts at 0.
static func sprite_glow(sprite: Sprite2D, level: Glow = Glow.DEFAULT) -> Sprite2D:
	var g := Sprite2D.new()
	g.material = glow_material(sprite.texture, level)
	g.show_behind_parent = true
	g.texture = sprite.texture
	g.centered = sprite.centered
	g.offset = sprite.offset
	g.flip_h = sprite.flip_h
	g.hframes = sprite.hframes
	g.vframes = sprite.vframes
	sprite.add_child(g)
	if sprite.hframes * sprite.vframes == 1:
		return g
	var follow := func() -> void:
		g.frame = sprite.frame
		var n := Vector2(sprite.hframes, sprite.vframes)
		(g.material as ShaderMaterial).set_shader_parameter("region", Vector4(sprite.frame_coords.x / n.x, sprite.frame_coords.y / n.y, 1.0 / n.x, 1.0 / n.y))
	follow.call()
	sprite.frame_changed.connect(follow)
	g.tree_exiting.connect(func() -> void: sprite.frame_changed.disconnect(follow))
	return g


## Makes glow `g` (of one sprite) take in the drawing of `part`, another sprite lying on it (it may be turned), so the two
## glow as one shape: one glow, not two stacked ones that are brighter where they overlap.
static func glow_include(g: Sprite2D, part: Sprite2D) -> void:
	var whole := g.get_parent() as Sprite2D
	var to_part := part.global_transform.affine_inverse() * whole.global_transform * Transform2D(0.0, whole.get_rect().position)
	var mat := g.material as ShaderMaterial
	var taken = mat.get_shader_parameter("extra_size")
	var slot := "extra" if taken == null or (taken as Vector2).x == 0.0 else "extra_b"    # two can be taken in
	mat.set_shader_parameter(slot, part.texture)
	mat.set_shader_parameter(slot + "_size", part.texture.get_size())
	mat.set_shader_parameter(slot + "_x", to_part.x)
	mat.set_shader_parameter(slot + "_y", to_part.y)
	mat.set_shader_parameter(slot + "_o", to_part.origin - part.get_rect().position)
	mat.set_shader_parameter("tex_px", whole.texture.get_size())
	# the quad must reach as far as the part sticks out of the whole's drawing (the jar's top above the woman)
	var size := whole.texture.get_size()
	var rect := part.get_rect()
	var sticks := 0.0
	for corner in [rect.position, rect.position + Vector2(rect.size.x, 0.0), rect.position + Vector2(0.0, rect.size.y), rect.end]:
		var at: Vector2 = to_part.affine_inverse() * corner
		sticks = maxf(sticks, maxf(maxf(-at.x, -at.y), maxf(at.x - size.x, at.y - size.y)))
	var reach := float(mat.get_shader_parameter("pad")) + sticks
	var grown = mat.get_shader_parameter("quad_pad")
	if grown == null or reach > float(grown):
		mat.set_shader_parameter("quad_pad", reach)


## What is under the pointer glows: the pale hover glow of the explorable levels, faded in over
## `HOVER_FADE`. The caller frees it (or its sprite does) when the pointer moves on.
static func hover_glow(sprite: Sprite2D) -> Sprite2D:
	var g := sprite_glow(sprite, Glow.PROCESSION)
	g.set_meta("hover", true)
	glow_step(g.create_tween(), g, 0.0, 1.0, HOVER_FADE)
	for flash in sprite.get_children():
		if flash.has_meta("flash"):
			_yield_to_flash(g, flash)
	return g


## A success flash is on the drawing: its hover glow is hidden until the flash is over.
static func _yield_to_flash(hover: Sprite2D, flash: Sprite2D) -> void:
	hover.visible = false
	var ref: WeakRef = weakref(hover)       # the hover glow may be freed before the flash is
	flash.tree_exited.connect(func() -> void:
		var glow = ref.get_ref()
		if glow != null:
			glow.visible = true)


## Add a step to tween `t` that moves glow `g`'s `strength` from `from` to `to` over `seconds`. The
## one place a glow's strength is tweened: the hover glows, the success flash and the creatures' glows.
static func glow_step(t: Tween, g: Sprite2D, from: float, to: float, seconds: float) -> MethodTweener:
	var mat := g.material as ShaderMaterial
	return t.tween_method(func(strength: float) -> void: mat.set_shader_parameter("strength", strength), from, to, seconds)


## A task done: the drawings it set right glow pale green for a moment (`success` in glow.gdshader).
static func success_flash(sprite: Sprite2D) -> void:
	flash_glow(sprite_glow(sprite, Glow.SUCCESS))


## Bring a glow (made at strength 0) up and fade it out again, then free it. While it shows, the hover glow of the same
## drawing is hidden: the success glow overtakes it.
static func flash_glow(g: Sprite2D) -> void:
	g.set_meta("flash", true)
	for hover in g.get_parent().get_children():
		if hover.has_meta("hover"):
			_yield_to_flash(hover, g)
	var t := g.create_tween()
	glow_step(t, g, 0.0, 1.0, SUCCESS_IN).set_trans(Tween.TRANS_SINE)
	glow_step(t, g, 1.0, 0.0, SUCCESS_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_callback(g.queue_free)


static func flash(node: CanvasItem) -> void:
	success_flash(node as Sprite2D)


## A short shake of a drawing: it turns `steps` times, a `turn` radian either side of its rest rotation, then comes back to
## exactly that rest. Dangers' donkey and the Prologue's loose signs share it. A shake already running on `n` is stopped
## and the drawing set back to its rest first, so a shake never leaves it turned.
static func shake(n: Node2D, turn := 0.04, steps := 4, step_time := 0.05) -> void:
	if not shaking(n):
		n.set_meta(SHAKE_REST, n.rotation)
	still(n)
	var rest: float = n.get_meta(SHAKE_REST)
	var t := n.create_tween()
	n.set_meta(SHAKE_TWEEN, t)
	for i in steps:
		t.tween_property(n, "rotation", rest + (turn if i % 2 == 0 else -turn), step_time)
	t.tween_property(n, "rotation", rest, step_time)


## Stops a shake running on `n` and sets it back to its rest rotation (a drag starts from the rest transform).
static func still(n: Node2D) -> void:
	if shaking(n):
		(n.get_meta(SHAKE_TWEEN) as Tween).kill()
		n.rotation = n.get_meta(SHAKE_REST)


static func shaking(n: Node2D) -> bool:
	return n.has_meta(SHAKE_TWEEN) and (n.get_meta(SHAKE_TWEEN) as Tween).is_valid()


static func plain(text: String) -> String:
	return text.replace("[b]", "").replace("[/b]", "").replace("[i]", "").replace("[/i]", "")
