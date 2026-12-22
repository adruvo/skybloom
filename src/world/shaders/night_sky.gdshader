shader_type sky;
render_mode use_quarter_res_pass;
// Late dusk over the bay: a warm rest of the day low on one side, stars above, a small moon.

uniform vec3 zenith : source_color = vec3(0.010, 0.022, 0.048);
uniform vec3 middle : source_color = vec3(0.022, 0.070, 0.105);
uniform vec3 horizon : source_color = vec3(0.075, 0.165, 0.190);
uniform vec3 afterglow : source_color = vec3(0.78, 0.36, 0.22);
uniform float glow_strength = 0.30;
uniform vec3 glow_direction = vec3(-0.75, 0.0, -0.66);
uniform vec3 moon_direction = vec3(0.42, 0.31, -0.85);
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

void sky() {
	vec3 way = EYEDIR;
	float up = max(way.y, 0.0);
	vec3 colour = mix(horizon, middle, smoothstep(0.0, 0.22, up));
	colour = mix(colour, zenith, smoothstep(0.12, 0.75, up));
	float side = max(dot(normalize(vec3(way.x, 0.0, way.z)), normalize(glow_direction)), 0.0);
	float low = exp(-up * 13.0);
	colour += afterglow * glow_strength * pow(side, 3.0) * low;
	vec2 plane = way.xz / (up + 0.22);
	float veil = texture(clouds, plane * 0.055).r * 0.65 + texture(clouds, plane * 0.17 + 0.3).r * 0.35;
	veil = smoothstep(0.50, 0.82, veil) * smoothstep(0.02, 0.16, up);
	if (!AT_CUBEMAP_PASS) {
		colour += stars(way) * smoothstep(0.05, 0.40, up) * (1.0 - veil * 0.85);
	}
	vec3 lit_cloud = mix(horizon * 0.75, afterglow * 0.55, pow(side, 2.0) * low * 1.6);
	colour = mix(colour, lit_cloud, veil * 0.42);
	float moon = dot(way, normalize(moon_direction));
	colour += vec3(0.95, 0.93, 0.84) * smoothstep(0.99997, 0.999982, moon) * 0.8;
	colour += vec3(0.30, 0.36, 0.40) * pow(max(moon, 0.0), 900.0) * 0.16;
	colour += vec3(0.12, 0.17, 0.20) * pow(max(moon, 0.0), 30.0) * 0.16;
	COLOR = colour;
}
