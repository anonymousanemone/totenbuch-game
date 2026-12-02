// The sun's rays at the Prologue's ending: they become opaque from the top and spread to the bottom. `front` is the world
// y the reveal has reached (everything above it is drawn, with a soft edge `soft` px deep).
shader_type canvas_item;

uniform float front = -1000000.0;
uniform float soft = 90.0;
varying float world_y;

void vertex() {
	world_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.a *= clamp((front - world_y) / soft, 0.0, 1.0);
	COLOR = c;
}
