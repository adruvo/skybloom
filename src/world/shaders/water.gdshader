shader_type spatial;
render_mode specular_disabled, diffuse_lambert, fog_disabled;
// The bay. Reflection comes from a mirrored camera that draws sky, fireworks and town; the
// waves smear it downward the way real water stretches lights.

global uniform float sky_time;
// 0 in photosensitivity mode: ice then throws back less of every burst.
global uniform float flash_limit;
uniform sampler2D mirror : source_color, filter_linear_mipmap, repeat_disable, hint_default_black;
uniform sampler2D waves : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 deep : source_color = vec3(0.006, 0.022, 0.030);
uniform vec3 shallow : source_color = vec3(0.012, 0.055, 0.062);
uniform float calm = 1.0;
// 1: ice on both sides of the channel.
uniform float ice = 0.0;

// Half the width of the open channel, the same as the sheets of the boat night in town.py.
const float CHANNEL = 36.0;
// Loose plates drift this far into the channel.
const float LOOSE = 26.0;
const float PLATE = 7.5;
const vec3 BARE_ICE = vec3(0.24, 0.34, 0.41);
const vec3 SNOW_ON_ICE = vec3(0.50, 0.57, 0.66);
const float SKYLIGHT = 0.017;
const float CALM_ICE = 0.55;

varying vec3 place;

vec3 wave_normal(vec2 at, float away) {
	float t = sky_time;
	vec3 a = texture(waves, at * 0.115 + vec2(0.021, 0.013) * t).xyz * 2.0 - 1.0;
	vec3 b = texture(waves, at * 0.043 - vec2(0.010, 0.008) * t).xyz * 2.0 - 1.0;
	vec3 c = texture(waves, at * 0.0125 + vec2(-0.0035, 0.0042) * t).xyz * 2.0 - 1.0;
	float near = exp(-away / 60.0);
	vec2 slope = a.xy * 0.55 * near + b.xy * (0.35 + 0.35 * near) + c.xy * 0.5;
	return normalize(vec3(slope.x, 4.2 / calm, slope.y));
}

vec3 chance(vec2 cell) {
	vec3 mixed = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	mixed += dot(mixed, mixed.yxz + 33.33);
	return fract((mixed.xxy + mixed.yzz) * mixed.zyx);
}

// The plate of ice a place lies on. x: metres to the crack around it, y: 1 when it is there,
// z: how much snow it carries.
vec3 plate(vec2 at) {
	vec2 cell = floor(at / PLATE);
	float nearest = 1e6;
	float second = 1e6;
	vec2 home = vec2(0.0);
	vec3 luck = vec3(0.0);
	for (int i = 0; i < 9; i++) {
		vec2 other = cell + vec2(float(i % 3) - 1.0, float(i / 3) - 1.0);
		vec3 drawn = chance(other);
		vec2 middle = (other + drawn.xy) * PLATE;
		float away = distance(at, middle);
		if (away < nearest) {
			second = nearest;
			nearest = away;
			home = middle;
			luck = drawn;
		} else {
			second = min(second, away);
		}
	}
	float bay = sin(home.y * 0.021) * 9.0 + sin(home.y * 0.063 + sign(home.x)) * 5.0;
	float inside = CHANNEL + bay - abs(home.x);
	float there = step(luck.z, 1.0 - smoothstep(-4.0, LOOSE, inside));
	float gap = mix(0.12, 0.9, smoothstep(-20.0, 0.0, inside));
	return vec3((second - nearest) * 0.5 - gap, there, fract(luck.z * 7.0));
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 to_eye = CAMERA_POSITION_WORLD - place;
	float away = length(to_eye);
	vec3 eye = to_eye / away;
	vec3 normal = wave_normal(place.xz, away);
	float facing = max(dot(normal, eye), 0.0);
	float fresnel = 0.03 + 0.97 * pow(1.0 - facing, 5.0);
	fresnel = min(fresnel, 0.92);
	vec2 uv = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y);
	float bend = 0.34 / (1.0 + away * 0.012);
	vec2 push = normal.xz * vec2(0.55, 1.0) * bend;
	vec3 seen = vec3(0.0);
	float total = 0.0;
	for (int i = 0; i < 6; i++) {
		float along = (float(i) - 1.5) / 4.0;
		float weight = 1.0 - 0.13 * float(i);
		vec2 smear = vec2(0.0, along * 0.030);
		vec2 at = uv + push * (0.55 + 0.35 * along) + smear;
		seen += textureLod(mirror, clamp(at, vec2(0.002), vec2(0.998)), 0.8).rgb * weight;
		total += weight;
	}
	seen /= total;
	vec3 body = mix(deep, shallow, pow(1.0 - facing, 2.0) * 0.6 + 0.2);
	ALBEDO = body * 0.6;
	ROUGHNESS = 1.0;
	EMISSION = seen * fresnel + body * 0.25;
	if (ice > 0.0) {
		vec3 lying = plate(place.xz);
		// Far away a crack is thinner than a pixel and only darkens the ice.
		float soft = max(fwidth(place.x) + fwidth(place.z), 0.06);
		float frozen = ice * lying.y * smoothstep(-soft * 0.5, soft * 0.5, lying.x + min(soft * 0.3, 0.5));
		vec3 floe = mix(BARE_ICE, SNOW_ON_ICE, smoothstep(0.15, 0.6, lying.z));
		ALBEDO = mix(ALBEDO, floe * mix(CALM_ICE, 1.0, flash_limit), frozen);
		EMISSION = mix(EMISSION, floe * SKYLIGHT + seen * fresnel * 0.3 * (1.0 - lying.z), frozen);
	}
}
