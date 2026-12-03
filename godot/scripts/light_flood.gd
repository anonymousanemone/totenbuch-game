## The light that closes a scene (the end of the procession, the doors of the sky, the prologue's sun): a glow
## swells from where the shader says (procession/light.gdshader: two suns; doors/slit_light.gdshader: a slit),
## with faint fine rays, and floods the screen. One full-screen rect on a canvas layer over the HUD.
## `points` returns {uniform: world point}; each frame those points are given to the shader in screen UV.
extends CanvasLayer

const RAYS := 1.6            ## s for the light to spread ...
const FLOOD := 0.9           ## ... and to fill the screen

var points := Callable()
var rect: ColorRect
var spread := 0.0            ## how far the glow reaches now (0 to 1)
var _turn := 0.0


func _init(shader: Shader) -> void:
	layer = 100              # over the HUD too
	rect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	UI.light(mat)
	rect.material = mat
	add_child(rect)
	off()


func on() -> void:
	rect.visible = true
	set_light(0.0, 0.0)


func off() -> void:
	rect.visible = false
	set_light(0.0, 0.0)


func set_light(reach: float, flood: float) -> void:
	spread = reach
	var mat := rect.material as ShaderMaterial
	mat.set_shader_parameter("spread", reach)
	mat.set_shader_parameter("flood", flood)


## Add to tween `t`: the light comes on, spreads over `rays` s, then fills the screen over `flood` s.
func swell(t: Tween, rays := RAYS, flood := FLOOD) -> void:
	t.tween_callback(func(): rect.visible = true)
	t.tween_method(func(v): set_light(v, 0.0), 0.0, 1.0, rays).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	t.tween_method(func(v): set_light(1.0, v), 0.0, 1.0, flood).set_ease(Tween.EASE_IN)


## A world point where it is on screen now, in the rect's UV.
func uv(world: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * world / get_viewport().get_visible_rect().size


func _process(delta: float) -> void:
	if not rect.visible:
		return
	_turn += delta
	var vp := get_viewport().get_visible_rect().size
	var mat := rect.material as ShaderMaterial
	mat.set_shader_parameter("aspect", vp.x / vp.y)
	mat.set_shader_parameter("turn", _turn)
	if points.is_valid():
		var at: Dictionary = points.call()
		for uniform in at:
			mat.set_shader_parameter(uniform, uv(at[uniform]))
