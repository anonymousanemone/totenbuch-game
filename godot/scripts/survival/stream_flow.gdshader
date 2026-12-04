// The 57 stream: the drawing sways a little as it runs, more toward its end, and where his hands
// miss it (`fray` 1) its end breaks into short runs that fall apart instead of landing as one
// stiff column. Only the drawing's own pixels move or fade; nothing is painted over it.
shader_type canvas_item;

uniform float sway = 1.2;      // px the stream's end drifts either way
uniform float speed = 3.0;     // rad per s of the sway
uniform float fray = 0.0;      // 0 landing in his hands, 1 missing them

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	float down = clamp(UV.y, 0.0, 1.0);                       // 0 at the vase, 1 at the end
	float drift = sin(TIME * speed + down * 5.0) * sway * down * (1.0 + 2.0 * fray);
	vec4 col = texture(TEXTURE, UV + vec2(drift / size.x, 0.0));
	// the broken-up end: runs of water and gaps that slide down the stream
	float cell = floor(UV.x * size.x * 0.5 + down * size.y * 0.09 - TIME * 14.0);
	float gap = fract(sin(cell * 12.9898) * 43758.5453);
	float hold = smoothstep(0.35, 0.9, down) * fray;
	col.a *= 1.0 - hold * step(0.45, gap);
	COLOR = col * tint;
}
