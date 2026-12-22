shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// An unlit star: charcoal and metal salt pressed together with rice paste. Dark, rough, and
// only tinted with the colour it will burn in. INSTANCE_CUSTOM.rgb is the second colour of a
// changing star; the whole part of a is the mark, the rest how much metal glints in it. A
// negative number means a ghost. COLOR.a holds the third colour plus one, over 32.

#include "star_marks.gdshaderinc"

uniform float show_marks = 1.0;
// A painted seal on a label instead of a star: clean colour, always with its mark.
uniform float is_seal = 0.0;
uniform vec3 paints[32];
uniform vec3 charcoal : source_color = vec3(0.075, 0.068, 0.064);
varying vec3 spot;
varying flat vec4 custom;
varying flat float number;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

// Smooth noise of the lumps and hard noise of the single grains.
float lumps(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float low = mix(mix(hash(cell), hash(cell + vec3(1, 0, 0)), f.x), mix(hash(cell + vec3(0, 1, 0)), hash(cell + vec3(1, 1, 0)), f.x), f.y);
	float high = mix(mix(hash(cell + vec3(0, 0, 1)), hash(cell + vec3(1, 0, 1)), f.x), mix(hash(cell + vec3(0, 1, 1)), hash(cell + vec3(1, 1, 1)), f.x), f.y);
	return mix(low, high, f.z);
}

void vertex() {
	spot = VERTEX;
	custom = INSTANCE_CUSTOM;
	number = float(INSTANCE_ID % 97) * 7.3;
}

void fragment() {
	float ghost = step(custom.a, -0.5);
	int mark = int(abs(custom.a) + 0.02) - 1;
	float glint = fract(abs(custom.a) + 0.001) * 2.0;
	int third = int(COLOR.a * 32.0 + 0.5) - 1;
	float has_second = step(0.001, dot(custom.rgb, vec3(1.0)));
	vec3 last = paints[max(third, 0)];
	vec3 tint = stage_paint(spot.xz, COLOR.rgb, custom.rgb, last, has_second, third >= 0 ? 1.0 : 0.0);
	vec3 place = spot + number;
	float rough_a = lumps(place * 4.5);
	float grain = hash(floor(place * 15.0));
	float fine = hash(floor(place * 34.0));
	// Coal shows where the powder is worn off: on low places and in single grains.
	float powder = smoothstep(0.18, 0.62, rough_a * 0.65 + grain * 0.45);
	vec3 body = mix(charcoal, tint * 0.34, 0.12 + 0.7 * powder);
	body *= 0.6 + 0.55 * fine;
	body = mix(body, tint * 0.9 + 0.02, step(0.92, grain) * 0.7);
	float shine = step(1.0 - 0.055 * glint, hash(floor(place * 27.0) + 5.0));
	float sign_here = star_mark(mark, spot.xz * 1.35) * max(step(0.1, spot.y) * show_marks, is_seal);
	float light = dot(tint, vec3(0.3, 0.6, 0.1));
	vec3 ink = is_seal > 0.5 && light > 0.16 ? tint * 0.1 : vec3(0.72, 0.69, 0.6);
	vec3 base = mix(body, tint, is_seal);
	ALBEDO = mix(mix(base, vec3(0.75), shine * (1.0 - is_seal)), ink, sign_here * mix(0.8, 1.0, is_seal));
	METALLIC = shine * (1.0 - is_seal);
	ROUGHNESS = mix(mix(0.96, 0.25, shine), 0.6, is_seal);
	vec3 bump = vec3(grain - 0.5, fine - 0.5, rough_a - 0.5) * (1.0 - is_seal);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(bump, 0.0)).xyz * 0.34);
	EMISSION = tint * ghost * 0.9;
	if (ghost > 0.5 && fract((FRAGCOORD.x + FRAGCOORD.y) * 0.25) < 0.5) {
		discard;
	}
}
