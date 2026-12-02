// A soft glow around a drawing, for what the pointer is over (and, in pale green, for what a
// task just set right: UI.success_flash). Drawn behind the sprite, on a
// quad grown by `pad` texture px all round so the glow can spill past the drawing's edges.
shader_type canvas_item;

// Hover colors are UI.GLOW and success is UI.SUCCESS_GLOW, set in UI.glow_material. Unknown levels use default_color.
uniform vec4 default_color : source_color = vec4(1.0, 0.76, 0.28, 0.6);
uniform vec4 procession : source_color = vec4(1.0, 0.76, 0.28, 0.6);
uniform vec4 success : source_color;   // UI.SUCCESS_GLOW: transparent dull olive green
uniform int level : hint_enum("Default", "Procession", "Success") = 0;
uniform float pad = 9.0;                       // texture px the glow reaches out (UI.GLOW_REACH, UI.SUCCESS_GLOW_REACH)
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0); // the drawing's UV rect (an AtlasTexture's region)
uniform float strength = 0.0;                  // 0..1, faded in and out
// Up to two more drawings glow as one with this (UI.glow_include): each with its size in pixels (0: none) and the map
// from this drawing's pixels to its own (p = x * px.x + y * px.y + o).
uniform sampler2D extra : filter_linear;
uniform vec2 extra_size = vec2(0.0);
uniform vec2 extra_x;
uniform vec2 extra_y;
uniform vec2 extra_o;
uniform sampler2D extra_b : filter_linear;
uniform vec2 extra_b_size = vec2(0.0);
uniform vec2 extra_b_x;
uniform vec2 extra_b_y;
uniform vec2 extra_b_o;
uniform vec2 tex_px = vec2(1.0);               // this drawing's size in pixels
uniform float quad_pad = 0.0;                  // the quad is grown by at least this much (a part sticking out of the drawing)

void vertex() {
	vec2 corner = (UV - region.xy) / region.zw * 2.0 - 1.0;    // -1 or 1 at each corner
	float grow = max(pad, quad_pad);
	VERTEX += corner * grow;
	UV += corner * grow * TEXTURE_PIXEL_SIZE;
}

// The ink of the drawings taken in (UI.glow_include) at `px`, in this drawing's pixels (0 where there are none).
float parts(vec2 px) {
	float a = 0.0;
	if (extra_size.x > 0.0) {
		vec2 e = (extra_x * px.x + extra_y * px.y + extra_o) / extra_size;
		if (all(greaterThanEqual(e, vec2(0.0))) && all(lessThanEqual(e, vec2(1.0)))) {
			a = max(a, textureLod(extra, e, 0.0).a);
		}
	}
	if (extra_b_size.x > 0.0) {
		vec2 e = (extra_b_x * px.x + extra_b_y * px.y + extra_b_o) / extra_b_size;
		if (all(greaterThanEqual(e, vec2(0.0))) && all(lessThanEqual(e, vec2(1.0)))) {
			a = max(a, textureLod(extra_b, e, 0.0).a);
		}
	}
	return a;
}

float ink(sampler2D tex, vec2 uv) {
	vec2 inside = step(region.xy, uv) * step(uv, region.xy + region.zw);
	return max(texture(tex, uv).a * inside.x * inside.y, parts(uv * tex_px));
}

void fragment() {
	float a = 0.0;
	for (int i = 0; i < 16; i++) {
		float ang = float(i) * 0.3927;
		vec2 dir = vec2(cos(ang), sin(ang));
		for (int j = 1; j <= 3; j++) {
			float r = float(j) / 3.0;
			a = max(a, ink(TEXTURE, UV + dir * r * pad * TEXTURE_PIXEL_SIZE) * (1.0 - r * 0.85));
		}
	}
	a = max(a, ink(TEXTURE, UV));
	vec4 glow = default_color;
	if (level == 1) {
		glow = procession;
	} else if (level == 2) {
		glow = success;
	}
	// Never over a taken-in drawing's own ink: that may be drawn before this glow (a jar, listed before the woman who holds it),
	// and a glow over ink washes it out. Round it and through its gaps the glow still shows, as behind any drawing.
	float cover = parts(UV * tex_px);
	COLOR = vec4(glow.rgb, glow.a * a * strength * (1.0 - cover));
}
