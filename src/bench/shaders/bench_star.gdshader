shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// An unlit star on the bench: a rough ball of pressed powder. INSTANCE_CUSTOM.rgb is the
// second colour of a changing star, a holds the mark. A negative mark means a ghost.

#include "star_marks.gdshaderinc"

uniform float show_marks = 1.0;
varying vec3 spot;
varying flat vec4 custom;

float grit(vec3 p) {
	return fract(sin(dot(floor(p * 26.0), vec3(12.99, 78.23, 37.71))) * 43758.5);
}

void vertex() {
	spot = VERTEX;
	custom = INSTANCE_CUSTOM;
	VERTEX *= 1.0 + 0.05 * (grit(VERTEX * 0.35) - 0.5);
}

void fragment() {
	float ghost = step(custom.a, -0.5);
	int mark = int(abs(custom.a) + 0.25) - 1;
	float second = smoothstep(-0.03, 0.03, spot.x) * step(0.001, dot(custom.rgb, vec3(1.0)));
	vec3 base = mix(COLOR.rgb, custom.rgb, second);
	float sign_here = star_mark(mark, spot.xz * 1.25) * step(0.0, spot.y) * show_marks;
	float light = dot(base, vec3(0.3, 0.6, 0.1));
	vec3 ink = light > 0.22 ? base * 0.12 : base * 0.2 + vec3(0.75, 0.7, 0.6);
	ALBEDO = mix(base * (0.82 + 0.3 * grit(spot)), ink, sign_here);
	ROUGHNESS = 0.92;
	EMISSION = base * ghost * 0.55;
	if (ghost > 0.5 && fract((FRAGCOORD.x + FRAGCOORD.y) * 0.25) < 0.45) {
		discard;
	}
}
