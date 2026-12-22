shader_type canvas_item;
// Paper that has been through something: an oven, a tea cup, a pocket, a baker.

uniform vec2 paper_size = vec2(900.0, 600.0);
// Share of the paper that the fire took from the lower right corner, and from all edges.
uniform float burnt : hint_range(0.0, 1.0) = 0.0;
uniform float singed : hint_range(0.0, 1.0) = 0.0;
// A cup stood here.
uniform float tea : hint_range(0.0, 1.0) = 0.0;
// Folded so many times each way.
uniform vec2 folds = vec2(0.0);
uniform float flour : hint_range(0.0, 1.0) = 0.0;

const vec3 CHAR = vec3(0.075, 0.05, 0.035);
const vec3 SCORCH = vec3(0.36, 0.21, 0.09);
const vec3 TEA = vec3(0.50, 0.31, 0.13);

varying vec2 at;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float cloud(vec2 p) {
	vec2 cell = floor(p);
	vec2 part = smoothstep(0.0, 1.0, fract(p));
	float low = mix(hash(cell), hash(cell + vec2(1.0, 0.0)), part.x);
	float high = mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), part.x);
	return mix(low, high, part.y);
}

float rough(vec2 p) {
	return cloud(p) * 0.55 + cloud(p * 2.7 + 3.1) * 0.3 + cloud(p * 7.0 + 9.4) * 0.15;
}

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec4 paper = COLOR;
	float grain = rough(at * 0.028);
	if (paper.a > 0.5) {
		float fire = 1e5;
		if (burnt > 0.0) {
			vec2 corner = vec2(paper_size.x - at.x, at.y);
			fire = length(corner * vec2(1.0, 1.25)) - burnt * 420.0 - (grain - 0.5) * 95.0;
		}
		if (singed > 0.0) {
			vec2 inside = min(at, paper_size - at);
			fire = min(fire, min(inside.x, inside.y) + 5.0 - singed * 26.0 * grain * 1.6);
		}
		paper.rgb = mix(SCORCH, paper.rgb, smoothstep(6.0, 62.0, fire + grain * 24.0));
		paper.rgb = mix(CHAR, paper.rgb, smoothstep(1.0, 15.0, fire));
		paper.a *= smoothstep(-1.0, 1.0, fire);
		if (tea > 0.0) {
			vec2 way = at - vec2(paper_size.x * 0.86, paper_size.y * 0.2);
			float away = length(way) + (grain - 0.5) * 7.0;
			float ring = smoothstep(9.0, 0.0, abs(away - 88.0)) * (0.55 + 0.45 * cloud(way * 0.02));
			float inner = smoothstep(90.0, 60.0, away) * 0.16;
			float drop = smoothstep(13.0, 9.0, length(at - paper_size * vec2(0.73, 0.075)));
			paper.rgb = mix(paper.rgb, TEA, tea * min(ring * 0.5 + inner + drop * 0.34, 0.6));
		}
		if (folds.x > 0.0) {
			vec2 step_of = paper_size / (folds + 1.0);
			vec2 near = abs(at - round(at / step_of) * step_of);
			vec2 real = step(vec2(1.0), round(at / step_of)) * step(round(at / step_of), folds);
			vec2 line = (1.0 - smoothstep(0.0, 2.2, near)) * real;
			vec2 shade = (1.0 - smoothstep(0.0, 34.0, near)) * real;
			paper.rgb *= 1.0 - 0.07 * max(shade.x, shade.y) - 0.14 * max(line.x, line.y);
		}
		if (flour > 0.0) {
			vec2 way = (at - paper_size * vec2(0.93, 0.52)) / vec2(34.0, 46.0);
			float thumb = smoothstep(1.15, 0.75, length(way) + (grain - 0.5) * 0.7);
			float lines = 0.72 + 0.28 * sin(length(way * vec2(1.0, 0.8)) * 26.0);
			float dust = smoothstep(0.64, 0.9, rough(at * 0.06 + 40.0));
			paper.rgb = mix(paper.rgb, vec3(1.0), flour * min(thumb * lines * 0.75 + dust * 0.4, 0.8));
		}
	}
	COLOR = paper;
}
