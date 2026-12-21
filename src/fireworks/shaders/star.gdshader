shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Every star of a shell as one instance: a trail ribbon and a head. Nothing moves on the CPU.
// The vertex shader places each point of the trail from the time alone.
//
// Instance data (see BloomBuffer): matrix column 0 velocity, column 1 origin,
// column 2 birth / end / drag, column 3 seed / ignite / strength, colour the packed kind.

#include "ballistics.gdshaderinc"

global uniform float sky_time;
// 1 normal, 0 photosensitivity mode: no strobe, soft break flash.
global uniform float flash_limit;
instance uniform vec3 mortar = vec3(0.0);
instance uniform float launched = 0.0;

const float SMALLEST_PIXELS = 1.25;
const vec3 COOL_GRAIN = vec3(1.0, 0.42, 0.13);

varying flat vec4 shape;
varying flat vec4 grains;
varying flat vec3 colour_a;
varying flat vec3 colour_b;
varying flat vec3 colour_c;
varying flat vec4 life;
varying flat float seed;
varying flat int family;
varying vec4 trail;
varying vec2 across;
varying float head_level;

vec3 stage_colour(float t) {
	if (family != CHANGING) {
		return colour_a;
	}
	float lit = (t - life.x) / (life.y - life.x) + (seed - 0.5) * 0.05;
	if (colour_b == colour_c) {
		return mix(colour_a, colour_b, smoothstep(0.42, 0.48, lit));
	}
	vec3 early = mix(colour_a, colour_b, smoothstep(0.30, 0.36, lit));
	return mix(early, colour_c, smoothstep(0.63, 0.69, lit));
}

vec3 shed_grain(vec3 origin, vec3 velocity, float drag, float t, float age, vec4 fall) {
	vec3 place = star_position(origin, velocity, drag, t);
	if (fall.w > 0.0) {
		place += star_sway(fall.w, SWAY_HZ[family], seed, t);
	}
	place += star_velocity(velocity, drag, t) * fall.x * (1.0 - exp(-3.0 * age)) / 3.0;
	place.y -= fall.y * (age - (1.0 - exp(-2.0 * age)) * 0.5);
	return place + WIND * age * 0.6;
}

void vertex() {
	vec3 velocity = MODEL_MATRIX[0].xyz;
	vec3 origin = MODEL_MATRIX[1].xyz + mortar;
	float birth = MODEL_MATRIX[2].x;
	float end = MODEL_MATRIX[2].y;
	float drag = MODEL_MATRIX[2].z;
	seed = MODEL_MATRIX[3].x;
	float ignite = MODEL_MATRIX[3].y;
	float strength = MODEL_MATRIX[3].z;
	family = int(COLOR.r + 0.5);
	colour_a = COLOURS[int(COLOR.g + 0.5)];
	colour_b = COLOURS[int(COLOR.b + 0.5)];
	colour_c = COLOURS[int(COLOR.a + 0.5)];
	shape = FAMILY_0[family];
	grains = FAMILY_1[family];
	vec4 fall = FAMILY_2[family];
	float age = sky_time - launched - birth;
	life = vec4(ignite, end, age, strength);
	float linger = grains.x > 0.0 ? shape.x : 0.12;

	if (age < ignite || age > end + linger) {
		POSITION = vec4(0.0, 0.0, -2.0, 1.0);
	} else {
		bool is_head = VERTEX.z > 0.5;
		float newest = min(age, end);
		float back = is_head ? 0.0 : shape.x * pow(VERTEX.y, 1.4);
		float t = max(newest - back, ignite);
		float grain_age = age - t;
		vec3 place = shed_grain(origin, velocity, drag, t, grain_age, fall);
		vec3 seen = (VIEW_MATRIX * vec4(place, 1.0)).xyz;
		float pixel = -seen.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
		float level = star_light(ignite, end, age);
		if (is_head) {
			float size = shape.y * (family == FLASH ? strength : 1.0);
			float radius = max(size * 1.9, pixel * 2.2);
			head_level = level * pow(size * 1.9 / radius, 2.0);
			seen.xy += VERTEX.xy * radius;
			across = VERTEX.xy;
			trail = vec4(0.0, 0.0, -1.0, radius);
		} else {
			vec3 ahead = shed_grain(origin, velocity, drag, t + 0.03, max(grain_age - 0.03, 0.0), fall);
			vec3 along = (VIEW_MATRIX * vec4(ahead, 1.0)).xyz - seen;
			vec3 side = cross(along, seen);
			side = dot(side, side) > 1e-8 ? normalize(side) : vec3(1.0, 0.0, 0.0);
			float wide = grains.w * (0.35 + 0.65 * smoothstep(0.0, shape.x, grain_age) + 0.15);
			float half_width = max(wide, pixel * SMALLEST_PIXELS);
			head_level = wide / half_width;
			seen += side * VERTEX.x * half_width;
			across = vec2(VERTEX.x, pixel);
			float pace = length(star_velocity(velocity, drag, t));
			trail = vec4(t, grain_age, pace, half_width);
		}
		POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
	}
}

vec3 hash3(float n) {
	return fract(sin(vec3(n, n + 1.7, n + 3.1) * 12.9898) * vec3(43758.5453, 22578.1459, 19642.3490));
}

// Light of the glowing grains near this point. Each grain has its own place, brightness and
// lifetime, fixed at the moment it was shed, so grains hang in the air while the star flies on.
float grain_light(float rate, float salt) {
	float cell = trail.x * rate;
	float id = floor(cell);
	vec3 random = hash3(id + salt * 71.3 + floor(seed * 977.0));
	float length_of_cell = max(trail.z, 1.5) / rate;
	float pixel = across.y;
	float grain = max(grains.y * (0.55 + 0.9 * random.z), pixel * 0.75);
	float along = (fract(cell) - 0.25 - 0.5 * random.y) * length_of_cell;
	float lengthwise = min(grain, length_of_cell * 0.4);
	float room = max(trail.w - grain, 0.0);
	float sideways = across.x * trail.w - (random.x * 2.0 - 1.0) * room;
	float spot = exp(-(along * along) / (lengthwise * lengthwise) - (sideways * sideways) / (grain * grain));
	float bright;
	if (family == GLITTER) {
		float delay = 0.25 + 1.0 * random.y;
		float since = (trail.y - delay) / 0.09;
		bright = 7.0 * exp(-since * since) + 0.12 * exp(-trail.y * 3.0);
	} else {
		float keeps = grains.z * (0.35 + 1.1 * random.y);
		bright = exp(-trail.y / keeps) * (0.55 + 0.9 * random.z);
		bright *= 0.75 + 0.25 * sin(trail.y * (30.0 + 40.0 * random.x));
	}
	return spot * bright;
}

float strobe_level(float hz) {
	float beat = fract(life.z * hz * (0.75 + 0.5 * seed) + seed * 7.0);
	float hard = smoothstep(0.0, 0.05, beat) * (1.0 - smoothstep(0.16, 0.26, beat));
	return mix(0.28, hard, flash_limit);
}

void fragment() {
	vec3 light = vec3(0.0);
	float strobe = FAMILY_2[family].z > 0.0 ? strobe_level(FAMILY_2[family].z) : 1.0;
	if (trail.z < 0.0) {
		float d = dot(across, across);
		if (d > 1.0) {
			discard;
		}
		float edge = 1.0 - d;
		float core = exp(-d * 26.0);
		float halo = exp(-d * 6.0) * edge;
		float flicker = 0.86 + 0.14 * sin(life.z * 47.0 + seed * 90.0);
		vec3 colour = stage_colour(life.z);
		light = mix(colour, vec3(1.0), 0.16) * core * 1.6 + colour * halo * 0.3;
		light *= shape.z * head_level * mix(1.0, flicker, flash_limit) * strobe;
		if (family == CRACKLE_BIT) {
			light *= mix(0.3, 1.0, flash_limit);
		}
		if (family == FLASH) {
			light = vec3(1.0, 0.9, 0.72) * (exp(-d * 9.0) + 0.35 * halo) * edge;
			light *= shape.z * head_level * mix(0.12, 1.0, flash_limit);
		}
	} else {
		float fresh = 1.0 - clamp(trail.y / shape.x, 0.0, 1.0);
		vec3 colour = stage_colour(trail.x);
		float profile = exp(-across.x * across.x * 5.0) * (1.0 - across.x * across.x);
		float lit = star_light(life.x, life.y, trail.x);
		light = colour * shape.w * profile * (0.35 * fresh + 0.65 * pow(fresh, 4.0)) * fresh * lit * strobe;
		if (grains.x > 0.0) {
			float sum = grain_light(grains.x, 1.0) + grain_light(grains.x * 0.61, 2.0);
			vec3 cooled = mix(colour, colour * COOL_GRAIN, clamp(trail.y / (grains.z * 2.2), 0.0, 1.0));
			light += mix(cooled, vec3(1.0, 0.8, 0.5), 0.12) * sum * smoothstep(0.0, 0.25, fresh) * lit * 2.6;
		}
		light *= head_level;
	}
	ALBEDO = light * life.w;
}
