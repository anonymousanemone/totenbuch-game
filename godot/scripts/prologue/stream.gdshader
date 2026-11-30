shader_type canvas_item;

## The stream runs down the scroll: `reveal` (0 to 1, top to bottom) shows it, and a slow shimmer runs through it.
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float flow_speed = 2.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float shimmer = 0.85 + 0.15 * sin(UV.y * 40.0 - TIME * flow_speed * 6.0);
	c.a *= step(UV.y, reveal) * shimmer;
	COLOR = c;
}
