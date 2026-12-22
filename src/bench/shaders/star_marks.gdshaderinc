// The twelve patterns that tell star colours apart without hue. p runs from -1 to 1.
// Same order as StarColours.Mark. Returns 1 on the mark.

// Colour of a star that changes: halves for two colours, three slices for three.
vec3 stage_paint(vec2 p, vec3 first, vec3 second, vec3 third, float has_second, float has_third) {
	float along = smoothstep(-0.03, 0.03, p.x);
	vec3 halves = mix(first, second, has_second * along);
	float down = p.y - abs(p.x) * 0.577;
	return mix(halves, third, has_third * smoothstep(-0.03, 0.03, down));
}

float mark_edge(float d) {
	float w = max(fwidth(d), 0.02);
	return 1.0 - smoothstep(-w, w, d);
}

float mark_box(vec2 p, vec2 b) {
	vec2 q = abs(p) - b;
	return max(q.x, q.y);
}

float star_mark(int id, vec2 p) {
	float r = length(p);
	float a = atan(p.x, -p.y);
	switch (id) {
		case 0: return mark_edge(r - 0.3);
		case 1: return mark_edge(mark_box(p, vec2(0.6, 0.16)));
		case 2: return mark_edge(min(mark_box(p, vec2(0.55, 0.13)), mark_box(p, vec2(0.13, 0.55))));
		case 3: return mark_edge(abs(r - 0.42) - 0.12);
		case 4: {
			float k = abs(fract(a / 6.2831853 * 5.0 + 0.5) - 0.5) * 2.0;
			return mark_edge(r - mix(0.62, 0.25, k));
		}
		case 5: return mark_edge(max(abs(p.x) * 0.866 - p.y * 0.5, p.y) - 0.3);
		case 6: return mark_edge(abs(p.y - sin(p.x * 6.5) * 0.17) - 0.11 + max(abs(p.x) - 0.6, 0.0));
		case 7: return mark_edge(abs(mark_box(p, vec2(0.36))) - 0.1);
		case 8: return mark_edge(abs(p.x) + abs(p.y) - 0.5);
		case 9: {
			vec2 q = vec2(abs(p.x), -p.y + 0.1) * 1.55;
			float d = q.x * q.x + pow(q.y - sqrt(q.x + 0.001) * 0.62, 2.0) - 0.36;
			return mark_edge(d * 0.6);
		}
		case 10: return mark_edge(max(r - 0.5, p.x));
		case 12: return mark_edge(length(vec2(abs(p.x) - 0.3, p.y)) - 0.17);
		case 13: return mark_edge(mark_box(vec2(p.x, abs(p.y) - 0.24), vec2(0.5, 0.11)));
		case 14: {
			vec2 q = vec2(p.x + p.y, p.y - p.x) * 0.7071;
			return mark_edge(min(mark_box(q, vec2(0.55, 0.12)), mark_box(q, vec2(0.12, 0.55))));
		}
		case 15: {
			float k = abs(fract(a / 6.2831853 * 3.0) - 0.5) * 6.2831853 / 3.0;
			return mark_edge(length(vec2(sin(k), cos(k)) * r - vec2(0.0, 0.34)) - 0.16);
		}
		case 16: return mark_edge(max(r - 0.52, 0.42 - length(p - vec2(0.26, -0.1))));
		case 17: return mark_edge(mark_box(p, vec2(0.36)));
		case 18: return mark_edge(r - 0.48);
	}
	return 0.0;
}
