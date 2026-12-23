shader_type sky;
// Late dusk over the bay: a warm rest of the day low on one side, stars above, a small moon.

uniform vec3 zenith : source_color = vec3(0.010, 0.022, 0.048);
uniform vec3 middle : source_color = vec3(0.022, 0.070, 0.105);
uniform vec3 horizon : source_color = vec3(0.075, 0.165, 0.190);
uniform vec3 afterglow : source_color = vec3(0.78, 0.36, 0.22);
uniform float glow_strength = 0.30;
uniform vec3 glow_direction = vec3(-0.75, 0.0, -0.66);
uniform vec3 moon_direction = vec3(0.42, 0.31, -0.85);
// 1: the sun is about to come up.
uniform float dawn : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

vec3 stars(vec3 way) {
	vec3 sum = vec3(0.0);
	for (int layer = 0; layer < 2; layer++) {
		float density = layer == 0 ? 95.0 : 190.0;
		vec3 cell = way * density;
		vec3 id = floor(cell);
		float pick = hash13(id + float(layer) * 17.0);
		float chance = layer == 0 ? 0.975 : 0.985;
		if (pick > chance) {
			vec3 offset = vec3(hash13(id + 3.1), hash13(id + 7.7), hash13(id + 11.3)) * 0.5 + 0.25;
			float d = length(fract(cell) - offset);
			float size = 0.10 + 0.12 * hash13(id + 5.0);
			float bright = pow(hash13(id + 9.0), 3.0) * 1.6 + 0.12;
			vec3 tint = mix(vec3(0.75, 0.86, 1.0), vec3(1.0, 0.88, 0.7), hash13(id + 13.0));
			sum += tint * bright * smoothstep(size, 0.0, d);
		}
	}
	return sum;
}

// A moon two days before full with its dark plains. The angle comes from the cross product: near the middle
// the cosine is too coarse for a round edge. Near the edge of a wide view a real disc is stretched
// to an egg, so it is measured in pixels and stays round.
vec3 moon_disc(vec3 way) {
	vec3 to = normalize(moon_direction);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to));
	vec3 top = cross(to, right);
	vec2 at = vec2(dot(way, right), dot(way, top)) / 0.0115;
	mat2 pixel = mat2(dFdx(at), dFdy(at));
	if (dot(way, to) < 0.99) {
		return vec3(0.0);
	}
	at = inverse(pixel) * at * sqrt(abs(determinant(pixel)));
	at.y *= sign(pixel[1].y);
	float away = length(at);
	float disc = smoothstep(1.0, 0.94, away);
	vec3 face = vec3(at, sqrt(max(1.0 - away * away, 0.0)));
	float lit = smoothstep(-0.10, 0.45, dot(face, normalize(vec3(-0.40, 0.18, 0.90))));
	float plains = texture(clouds, at * 0.085 + vec2(0.31, 0.62)).r;
	float shade = mix(0.52, 1.0, smoothstep(0.38, 0.62, plains));
	return vec3(0.95, 0.93, 0.84) * disc * (lit * shade * 0.78 + 0.012);
}

const vec3 DAWN_ZENITH = vec3(0.115, 0.225, 0.340);
const vec3 DAWN_MIDDLE = vec3(0.360, 0.440, 0.480);
const vec3 DAWN_HORIZON = vec3(0.900, 0.560, 0.360);

void sky() {
	vec3 way = EYEDIR;
	float up = max(way.y, 0.0);
	vec3 zenith_now = mix(zenith, DAWN_ZENITH, dawn);
	vec3 middle_now = mix(middle, DAWN_MIDDLE, dawn);
	vec3 horizon_now = mix(horizon, DAWN_HORIZON, dawn);
	vec3 colour = mix(horizon_now, middle_now, smoothstep(0.0, 0.22, up));
	colour = mix(colour, zenith_now, smoothstep(0.12, 0.75, up));
	float side = max(dot(normalize(vec3(way.x, 0.0, way.z)), normalize(glow_direction)), 0.0);
	float low = exp(-up * 13.0);
	colour += afterglow * (glow_strength + dawn * 1.1) * pow(side, 3.0) * low;
	vec2 plane = way.xz / (up + 0.22);
	float veil = texture(clouds, plane * 0.055).r * 0.65 + texture(clouds, plane * 0.17 + 0.3).r * 0.35;
	veil = smoothstep(0.50, 0.82, veil) * smoothstep(0.02, 0.16, up);
	if (!AT_CUBEMAP_PASS) {
		colour += stars(way) * smoothstep(0.05, 0.40, up) * (1.0 - veil * 0.85) * (1.0 - dawn);
	}
	vec3 lit_cloud = mix(horizon_now * 0.75, afterglow * 0.55, pow(side, 2.0) * low * 1.6);
	lit_cloud = mix(lit_cloud, vec3(0.95, 0.58, 0.42), dawn * 0.7);
	colour = mix(colour, lit_cloud, veil * 0.42);
	float moon = dot(way, normalize(moon_direction));
	if (!AT_CUBEMAP_PASS) {
		colour += moon_disc(way) * (1.0 - 0.8 * dawn);
	}
	colour += vec3(0.30, 0.36, 0.40) * pow(max(moon, 0.0), 900.0) * 0.16 * (1.0 - dawn);
	colour += vec3(0.12, 0.17, 0.20) * pow(max(moon, 0.0), 30.0) * 0.16 * (1.0 - dawn);
	COLOR = colour;
}
