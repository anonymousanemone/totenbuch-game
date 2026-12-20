// Apep's body, rippling (spell 39): each column of the drawing is lifted by the waves running
// along him from the tail, each a raised-cosine hump. The drawing is only shifted, never redrawn.
// A medium wave also carries a red mark on its crest: the red fills his body between its outlines
// round the crest, and moves with the wave (it is painted where the body's own fill is, in the body's frame).
shader_type canvas_item;

const int WAVES = 4;
uniform vec4 waves[WAVES];        // (crest x, height, half-width, -) in texture pixels; height 0 = none
uniform vec4 marks[WAVES];        // (crest x, centre y, radius, on) in texture pixels; on 0 = no mark
uniform vec4 mark_color : source_color;     // set by Apep from UI.RED
uniform sampler2D body_fill : filter_nearest; // 1 where his body lies between its outlines, else 0 (same frame as the body)

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float lift(float x) {
	float h = 0.0;
	for (int i = 0; i < WAVES; i++) {
		vec4 w = waves[i];
		float d = (x - w.x) / max(w.z, 1.0);
		if (abs(d) < 1.0) {
			h += w.y * 0.5 * (1.0 + cos(PI * d));
		}
	}
	return h;
}

bool on_mark(vec2 at) {
	for (int i = 0; i < WAVES; i++) {
		vec4 m = marks[i];
		if (m.w > 0.5 && distance(at, m.xy) <= m.z) {
			return true;
		}
	}
	return false;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 px = UV * size;
	vec2 src = vec2(px.x, px.y + lift(px.x));
	vec4 col = vec4(0.0);
	if (src.y < size.y) {
		col = texture(TEXTURE, src / size);
		if (texture(body_fill, src / size).r > 0.5 && on_mark(src)) {
			col = vec4(mark_color.rgb, 1.0);
		}
	}
	COLOR = col * tint;
}
