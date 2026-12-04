## Colours live in ui.gd: a scene names them in `palette` metadata and `UI.paint` applies them; the shared
## shaders take theirs from `UI` helpers. The played scenes and the shaders hold no palette colour of their own.
extends SceneTree

const PLAYED_SCENES := ["scroll", "menu", "procession", "dangers", "survival", "prologue"]
const SKIPPED_KEYS := ["modulate", "self_modulate", "debug_color"]
const SHADERS := {
	"res://scripts/papyrus.gdshader": ["base", "fibre"],
	"res://scripts/figure.gdshader": ["base", "fibre", "ink"],
	"res://scripts/procession/light.gdshader": ["light", "core"],
	"res://scripts/doors/slit_light.gdshader": ["light", "core"],
	"res://scripts/dangers/dissolve.gdshader": ["rim"],
}
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, description: String) -> void:
	print(("PASS " if condition else "FAIL ") + description)
	if not condition:
		failures.append(description)


func _is_palette(r: float, g: float, b: float) -> bool:
	var others := UI.NAMES.values() + [Color("e7d6ae")]   # the old scroll paper
	for color: Color in others:
		if absf(r - color.r) < 1.5 / 255.0 and absf(g - color.g) < 1.5 / 255.0 and absf(b - color.b) < 1.5 / 255.0:
			return true
	return false


func _run() -> void:
	# UI.paint applies a node's, a style box's and a theme's names
	var holder := Node.new()
	var rect := ColorRect.new()
	rect.set_meta("palette", {"color": "INK"})
	var label := Label.new()
	label.set_meta("palette", {"theme_override_colors/font_color": ["TAG", 0.5]})
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.set_meta("palette", {"bg_color": "PAPYRUS", "border_color": ["DARK_PAPYRUS", 0.5]})
	panel.add_theme_stylebox_override("panel", style)
	var themed := Control.new()
	var theme := Theme.new()
	theme.set_meta("palette", {"Button/colors/font_color": "LIGHTTEXT"})
	themed.theme = theme
	for node in [rect, label, panel, themed]:
		holder.add_child(node)
	UI.paint(holder)
	expect(rect.color == UI.INK, "a node's named colour is applied")
	expect(label.get_theme_color("font_color") == Color(UI.TAG, 0.5), "a named colour with an opacity is applied to a theme override")
	expect(style.bg_color == UI.PAPYRUS and style.border_color == Color(UI.DARK_PAPYRUS, 0.5), "a style box's named colours are applied")
	expect(theme.get_color("font_color", "Button") == UI.LIGHTTEXT, "a theme's named colour is applied")
	holder.free()

	# every button's hover fill is its own fill, lightened the one way
	var hover_style := StyleBoxFlat.new()
	hover_style.set_meta("palette", {"bg_color": {"hover": "TAG"}})
	var hover_holder := Node.new()
	var hover_panel := PanelContainer.new()
	hover_panel.add_theme_stylebox_override("panel", hover_style)
	hover_holder.add_child(hover_panel)
	UI.paint(hover_holder)
	expect(hover_style.bg_color == UI.hover_shade(UI.TAG) and UI.hover_shade(UI.TAG) != UI.TAG, "a named hover fill is that fill, lightened")
	hover_holder.free()
	expect(UI.hover_shade(UI.DARK_PAPYRUS) == UI.DARK_PAPYRUS.lerp(UI.LIGHTTEXT, UI.HOVER_SHADE), "the hover shade lightens a fill toward the light text colour")
	for main in [false, true]:
		var button := UI.boxed_button("x", main)
		var base: Color = (button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color
		expect((button.get_theme_stylebox("hover") as StyleBoxFlat).bg_color == UI.hover_shade(base)
				and (button.get_theme_stylebox("pressed") as StyleBoxFlat).bg_color == UI.hover_shade(base),
				"a %s boxed button lightens its own fill under the pointer" % ("main" if main else "plain"))
		button.free()
	var themed_button := UI.theme()
	expect((themed_button.get_stylebox("hover", "Button") as StyleBoxFlat).bg_color == UI.hover_shade(UI.PAPYRUS), "the theme's button lightens papyrus under the pointer")

	# the shared shaders get their colours from the UI helpers
	var paper := ShaderMaterial.new()
	paper.shader = load("res://scripts/figure.gdshader")
	UI.paper(paper)
	expect(paper.get_shader_parameter("base") == UI.PAPYRUS and paper.get_shader_parameter("fibre") == UI.FIBRE
			and paper.get_shader_parameter("ink") == UI.INK, "UI.paper gives a figure the scroll paper, its fibre and the ink")
	var other := ShaderMaterial.new()
	other.shader = load("res://scripts/glow.gdshader")
	UI.paper(other)
	expect(other.get_shader_parameter("base") == null, "UI.paper leaves other shaders alone")
	var light := ShaderMaterial.new()
	UI.light(light)
	expect(light.get_shader_parameter("light") == UI.LIGHT and light.get_shader_parameter("core") == UI.LIGHT_CORE, "UI.light gives the warm light")
	var rim := ShaderMaterial.new()
	UI.dissolve(rim)
	expect(rim.get_shader_parameter("rim") == UI.RED, "UI.dissolve gives exactly UI.RED")

	# no palette colour written out in the played scenes or in the shaders
	var regex := RegEx.create_from_string("^([\\w/]+) = Color\\(([0-9.]+), ([0-9.]+), ([0-9.]+), ([0-9.]+)\\)")
	for scene in PLAYED_SCENES:
		var written := 0
		for line in FileAccess.get_file_as_string("res://scenes/%s.tscn" % scene).split("\n"):
			var m := regex.search(line)
			if m != null and not m.get_string(1) in SKIPPED_KEYS \
					and _is_palette(float(m.get_string(2)), float(m.get_string(3)), float(m.get_string(4))):
				written += 1
		expect(written == 0, "%s.tscn writes no palette colour by hand" % scene)
	for path in SHADERS:
		var source := FileAccess.get_file_as_string(path)
		var defaults := 0
		for uniform in SHADERS[path]:
			if RegEx.create_from_string("uniform vec4 %s\\b[^;]*=" % uniform).search(source) != null:
				defaults += 1
		expect(defaults == 0, "%s has no colour of its own" % path.get_file())

	print("PALETTE REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)
