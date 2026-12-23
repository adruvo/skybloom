shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Smoke of the breaks. A pure function of time like the stars, lit by the bursts that are
// burning right now, so old smoke glows in the colour of the next shell.
//
// Instance data: column 0 direction * reach, column 1 first place, column 2 birth / size /
// density, column 3 seed / life / unused.

#include "ballistics.gdshaderinc"

global uniform float sky_time;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 burst_place[8];
uniform vec3 burst_light[8];
uniform vec3 night : source_color = vec3(0.020, 0.036, 0.050);

// A puff thinner than this cannot be seen any more, but it still covers half the sky.
const float THINNEST = 0.012;

varying flat vec4 puff;
// Light that reaches the puff from everywhere, and the part that has a direction (in view
// space). Worked out once per puff, not per pixel.
varying flat vec3 soft_light;
varying flat vec3 side_light;
varying flat vec3 side_from;
varying vec2 across;

void vertex() {
	float age = sky_time - MODEL_MATRIX[2].x;
	float seed = MODEL_MATRIX[3].x;
	float life = MODEL_MATRIX[3].y;
	float grown = smoothstep(0.0, 0.35, age);
	float gone = 1.0 - smoothstep(0.25, 1.0, age / life);
	float density = MODEL_MATRIX[2].z * grown * gone * gone;
	if (age < 0.0 || age > life || density < THINNEST) {
		POSITION = vec4(0.0, 0.0, -2.0, 1.0);
	} else {
		vec3 place = MODEL_MATRIX[1].xyz;
		place += MODEL_MATRIX[0].xyz * (1.0 - exp(-1.7 * age));
		place += WIND * age + vec3(0.0, 0.5, 0.0) * age;
		float size = MODEL_MATRIX[2].y * (0.45 + 0.55 * (1.0 - exp(-2.2 * age)) + 0.055 * age);
		soft_light = night;
		side_light = vec3(0.0);
		vec3 from = vec3(0.0);
		for (int i = 0; i < 8; i++) {
			vec3 to_burst = burst_place[i] - place;
			float away = length(to_burst);
			vec3 reaching = burst_light[i] / (1.0 + away * away / 1100.0);
			soft_light += reaching * 0.42;
			side_light += reaching * 0.58;
			from += to_burst / max(away, 0.01) * dot(reaching, vec3(0.33));
		}
		side_from = (VIEW_MATRIX * vec4(normalize(from + vec3(0.0, 0.0001, 0.0)), 0.0)).xyz;
		puff = vec4(seed, size, density, age);
		float turn = seed * 6.2831 + age * (seed - 0.5) * 0.12;
		vec2 corner = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * VERTEX.xy;
		vec3 seen = (VIEW_MATRIX * vec4(place, 1.0)).xyz;
		seen.xy += corner * size;
		across = VERTEX.xy;
		POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
	}
}

void fragment() {
	float d = length(across);
	if (d > 1.0) {
		discard;
	}
	vec2 drift = vec2(puff.x * 7.3, puff.x * 3.1) + vec2(0.004, 0.006) * puff.w;
	float large = texture(noise, across * 0.21 + drift).r;
	float fine = texture(noise, across * 0.63 - drift * 1.7 + large * 0.12).r;
	float body = large * 0.68 + fine * 0.32;
	float ball = 1.0 - smoothstep(0.15, 1.0, d + (0.5 - body) * 0.75);
	float cloud = ball * smoothstep(0.44, 0.80, body + ball * 0.24);
	vec3 bump = normalize(vec3(across + (vec2(large, fine) - 0.5) * 1.1, 0.75));
	float facing = max(dot(bump, side_from) * 0.7 + 0.3, 0.0);
	vec3 light = soft_light + side_light * facing;
	ALBEDO = light;
	ALPHA = clamp(cloud * puff.z, 0.0, 1.0);
}
