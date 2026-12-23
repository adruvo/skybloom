shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Every star of every shell as one instance: a trail ribbon and a head. Nothing moves on the CPU.
// The vertex shader places each point of the trail from the time alone.
//
// Instance data (see BloomBuffer): matrix column 0 velocity, column 1 seed / ignite / strength,
// column 2 birth / end / drag, column 3 origin (the node adds the mortar), colour the packed kind
// with the rank of an added point behind the point of the first number.

#include "ballistics.gdshaderinc"

global uniform float sky_time;
// 1 normal, 0 photosensitivity mode: no strobe, soft break flash.
global uniform float flash_limit;

// When this shell left the mortar, and the share of the added points that is drawn.
instance uniform float launched = 0.0;
instance uniform float share = 1.0;

// 0 a few shells, 1 a sky full of them. Then everything that nobody can tell apart any more
// gives way: the second layer of sparks, the outer glow of the heads, long tails of faint stars.
uniform float crowd = 0.0;
// Light of a head compared with one star that flies alone; tails follow it part of the way.
uniform float heads = 1.0;
// 1 when far more shells burn than any eye can tell apart. Only calm mode gives way to it.
uniform float flood = 0.0;

const float SMALLEST_PIXELS = 1.25;
// Radius of the smallest head in pixels: in the air, and in the mirror that the waves smear.
const float SMALLEST_HEAD = 3.0;
const float SMALLEST_HEAD_IN_WATER = 1.5;
const float HEAD_REACH = 2.6;
// Share of the reach that is still drawn in a full sky.
const float CROWD_REACH = 0.48;
// Stars weaker than this keep only so many seconds of their tail in a full sky, and all tails
// so much of their width.
const float FAINT = 0.45;
const float CROWD_TAIL = 0.28;
const float CROWD_WIDTH = 0.8;
// The waves smear the mirror anyway, so only the stars that lead leave a tail in the water.
const float MIRROR_TAIL_FROM = 0.5;
// Glowing charcoal and metal: what every star leaves behind, whatever its own colour.
const vec3 HOT_GRAIN = vec3(1.0, 0.66, 0.30);
const vec3 COLD_GRAIN = vec3(0.85, 0.20, 0.045);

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
	vec3 origin = MODEL_MATRIX[3].xyz;
	float birth = MODEL_MATRIX[2].x;
	float end = MODEL_MATRIX[2].y;
	float drag = MODEL_MATRIX[2].z;
	seed = MODEL_MATRIX[1].x;
	float ignite = MODEL_MATRIX[1].y;
	float strength = MODEL_MATRIX[1].z;
	family = int(COLOR.r);
	colour_a = COLOURS[int(COLOR.g + 0.5)];
	colour_b = COLOURS[int(COLOR.b + 0.5)];
	colour_c = COLOURS[int(COLOR.a + 0.5)];
	shape = FAMILY_0[family];
	grains = FAMILY_1[family];
	vec4 fall = FAMILY_2[family];
	float age = sky_time - launched - birth;
	life = vec4(ignite, end, age, strength);
	float linger = grains.x > 0.0 ? shape.x : 0.12;
	bool is_in_water = CAMERA_POSITION_WORLD.y < 0.0;
	bool is_faint_in_water = is_in_water && VERTEX.z < 0.5 && strength < MIRROR_TAIL_FROM;

	bool is_spare = fract(COLOR.r) > share;

	if (age < ignite || age > end + linger || is_faint_in_water || is_spare) {
		POSITION = vec4(0.0, 0.0, -2.0, 1.0);
	} else {
		bool is_head = VERTEX.z > 0.5;
		float newest = min(age, end);
		float reach_back = shape.x;
		if (strength < FAINT) {
			reach_back = mix(shape.x, min(shape.x, CROWD_TAIL), crowd);
		}
		float back = is_head ? 0.0 : reach_back * pow(VERTEX.y, 1.4);
		float t = max(newest - back, ignite);
		float grain_age = age - t;
		vec3 place = shed_grain(origin, velocity, drag, t, grain_age, fall);
		vec3 seen = (VIEW_MATRIX * vec4(place, 1.0)).xyz;
		float pixel = -seen.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
		float level = star_light(ignite, end, age);
		if (is_head) {
			float size = shape.y * (family == FLASH ? strength : 0.6 + 0.4 * min(strength, 1.0));
			float smallest = is_in_water ? SMALLEST_HEAD_IN_WATER : SMALLEST_HEAD;
			float radius = max(size * HEAD_REACH, pixel * smallest);
			head_level = level * pow(size * HEAD_REACH / radius, 2.0);
			seen.xy += VERTEX.xy * radius * mix(1.0, CROWD_REACH, crowd);
			across = VERTEX.xy;
			trail = vec4(0.0, 0.0, -1.0, radius);
		} else {
			vec3 ahead = shed_grain(origin, velocity, drag, t + 0.03, max(grain_age - 0.03, 0.0), fall);
			vec3 along = (VIEW_MATRIX * vec4(ahead, 1.0)).xyz - seen;
			vec3 side = cross(along, seen);
			side = dot(side, side) > 1e-8 ? normalize(side) : vec3(1.0, 0.0, 0.0);
			// The burning streak tapers to a thread; sparks need room to scatter.
			float wide = grains.w * mix(1.0, CROWD_WIDTH, crowd) * (0.5 + 0.65 * smoothstep(0.0, shape.x, grain_age));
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
		// Calm: the same grains glow and fade, without the spark.
		float spark = mix(0.0, 7.0 * exp(-since * since), flash_limit);
		bright = spark + mix(0.8, 0.12, flash_limit) * exp(-trail.y * 3.0);
	} else {
		float keeps = grains.z * (0.35 + 1.1 * random.y);
		bright = exp(-trail.y / keeps) * (0.55 + 0.9 * random.z);
		bright *= 0.75 + 0.25 * flash_limit * sin(trail.y * (30.0 + 40.0 * random.x));
	}
	return spot * bright;
}

float strobe_level(float hz) {
	float beat = fract(life.z * hz * (0.75 + 0.5 * seed) + seed * 7.0);
	float hard = smoothstep(0.0, 0.05, beat) * (1.0 - smoothstep(0.16, 0.26, beat));
	// Hundreds of blinking stars over each other are one big flash; in a full sky they glimmer.
	hard = mix(hard, 0.22 + 0.4 * hard, crowd);
	return mix(0.28, hard, flash_limit);
}

// Share of the break flash that is left when the sky is full: sixty of them would be a strobe.
const float CROWD_FLASH = 0.15;
// Seconds a break needs to reach full light in a full sky.
const float CROWD_RISE = 0.35;
const float CALM_SWELL = 1.6;
const float CALM_HEAD = 0.4;
const float CALM_LIGHT = 0.36;
const float CALM_FLOOD = 0.85;

// Burning is never even: two slow waves, a quick one, and a star about to die sputters.
float flicker(float t) {
	float wave = 0.80 + 0.12 * sin(t * (17.0 + 9.0 * seed) + seed * 90.0);
	wave += 0.10 * sin(t * 31.0 + seed * 41.0) + 0.08 * sin(t * 53.0 + seed * 23.0);
	float dying = smoothstep(0.62, 0.95, t / life.y);
	float sputter = hash3(floor(t * 26.0) + seed * 311.0).x;
	return mix(1.0, wave * mix(1.0, 0.25 + 1.3 * sputter * sputter, dying), flash_limit);
}

vec3 head() {
	float d = dot(across, across);
	float edge = max(1.0 - d, 0.0);
	float drawn = mix(1.0, CROWD_REACH, crowd);
	d *= drawn * drawn;
	if (family == FLASH) {
		vec3 burst = mix(vec3(1.0, 0.93, 0.80), colour_a, 0.35);
		vec3 light = burst * (3.0 * exp(-d * 60.0) + 0.55 * exp(-d * 9.0) + 0.10 * edge) * edge;
		return light * shape.z * head_level * life.w * mix(0.012, mix(1.0, CROWD_FLASH, crowd), flash_limit);
	}
	float core = exp(-d * 85.0);
	float corona = exp(-d * 22.0);
	float halo = exp(-d * 5.0) * edge;
	vec3 colour = stage_colour(life.z);
	float along = (life.z - life.x) / (life.y - life.x);
	// White hot when it lights, its own colour for most of its life, ember red at the end.
	float hot = mix(mix(0.70, 0.4, crowd) * flash_limit, 0.12, smoothstep(0.0, 0.3, along));
	colour = mix(colour, colour * vec3(1.0, 0.55, 0.32), smoothstep(0.72, 1.0, along) * 0.8);
	vec3 light = mix(colour, vec3(1.0, 0.97, 0.90), hot) * core * 4.2;
	light += colour * (corona * 0.8 + halo * 0.05);
	float start = mix(1.5, 0.35 + 0.6 * smoothstep(0.0, CROWD_RISE, life.z - life.x), crowd);
	light *= flicker(life.z) * mix(mix(0.75, start, flash_limit), 0.75, smoothstep(0.0, 0.7, along));
	if (family == CRACKLE_BIT) {
		light *= mix(0.12, 1.0, flash_limit);
	}
	// Calm: many heads crossing one place blink there, however steady each of them is.
	light *= mix(CALM_HEAD, heads, flash_limit);
	return light * edge * shape.z * head_level * life.w;
}

vec3 tail() {
	float fresh = 1.0 - clamp(trail.y / shape.x, 0.0, 1.0);
	vec3 colour = stage_colour(trail.x);
	float lit = star_light(life.x, life.y, trail.x);
	// The streak: bright behind the head, a cooling thread further back.
	float narrow = across.x / mix(0.16, 0.8, fresh * fresh);
	float profile = exp(-narrow * narrow * 3.5) * (1.0 - across.x * across.x);
	float cooling = clamp(trail.y / (shape.x * 0.55), 0.0, 1.0);
	vec3 burning = mix(colour, HOT_GRAIN * dot(colour, vec3(0.4)), cooling * 0.65);
	vec3 light = burning * shape.w * profile * (0.03 * fresh + 0.55 * pow(fresh, 7.0));
	if (grains.x > 0.0) {
		float sum = grain_light(grains.x, 1.0);
		if (crowd < 1.0) {
			sum += grain_light(grains.x * 0.61, 2.0) * (1.0 - crowd);
		}
		sum *= mix(1.0, 1.6, crowd);
		float cold = clamp(trail.y / (grains.z * 2.0), 0.0, 1.0);
		vec3 grain = mix(mix(colour, HOT_GRAIN, 0.22), mix(colour, vec3(1.0), 0.12) * COLD_GRAIN, cold);
		light += grain * sum * smoothstep(0.0, 0.25, fresh) * 1.35;
	}
	return light * lit * head_level * life.w * mix(1.0, heads, 0.6 * flash_limit);
}

// Photosensitivity mode: a hundred stars leaving one point are a flash even when each is
// steady, so there they swell slowly and stay dimmer.
float calm_level() {
	float slow = min(CALM_SWELL, 0.45 * (life.y - life.x));
	float swell = smoothstep(0.0, slow, life.z - life.x);
	return mix(CALM_LIGHT * swell * mix(1.0, CALM_FLOOD, flood), 1.0, flash_limit);
}

void fragment() {
	vec3 light = trail.z < 0.0 ? head() : tail();
	float hz = FAMILY_2[family].z;
	ALBEDO = light * (hz > 0.0 ? strobe_level(hz) : 1.0) * calm_level();
}
