shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Everything in the bay that never moves, in one material (see OneSurface). COLOR holds half
// the tint and a sixteenth of the glow, UV2 the texture layer and the metres one tile covers.

uniform sampler2DArray colours : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray roughs : hint_roughness_r, repeat_enable, filter_linear_mipmap_anisotropic;

// 0 in photosensitivity mode: snow then throws back less of every burst.
global uniform float flash_limit;
// How much of everything that looks up is white.
uniform float snow = 0.0;
// How green the grass on the hills is.
uniform float green = 0.0;
// The lamp of the lighthouse.
uniform float beacon = 1.0;

const float GROUND = 1.0;
const float DECK = 9.0;
const float IRON = 11.0;
const vec3 SNOW = vec3(0.52, 0.59, 0.68);
// Metres from one drift to the next. Three sizes that never meet again, so no hill shows a tile.
const vec3 DRIFTS = vec3(23.0, 6.1, 1.7);
// The ground picture covers so many metres. Everything else of that layer, trees and sand, has less.
const float HILLS = 30.0;
// Grass, times the ground picture. It has no sheen: on something so dark the sheen is all one sees,
// and then every cold burst turns the hills into snow.
const vec3 BROWN_GRASS = vec3(8.5, 2.9, 2.1);
const vec3 GREEN_GRASS = vec3(5.2, 4.3, 1.3);
const float GRASS_SHEEN = 0.03;
// Glow of the lamp room; nothing else in the bay is as bright.
const float BEACON = 10.0;
// The sky lights open snow a little from everywhere.
const float SKYLIGHT = 0.017;
const float CALM_SNOW = 0.55;
// People walk in the middle of the pier.
const float TRODDEN = 3.0;
const float PLAIN_ROUGH = 0.18;

varying flat float layer;
varying vec3 place;
varying float up;
varying flat float hills;
varying flat float burning;

float hash(vec2 at) {
	at = fract(at * vec2(0.1031, 0.1130));
	at += dot(at, at.yx + 33.33);
	return fract((at.x + at.y) * at.x);
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = smoothstep(0.0, 1.0, at - cell);
	float low = mix(hash(cell), hash(cell + vec2(1.0, 0.0)), part.x);
	float high = mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), part.x);
	return mix(low, high, part.y);
}

// Where the wind has put more snow, 0 to 1. The small ones fade before they would flicker far away.
float drifts(vec2 at) {
	float far = max(length(dFdx(at)), length(dFdy(at)));
	vec3 seen = 1.0 - smoothstep(0.3, 0.9, far / DRIFTS);
	float sum = 0.5;
	sum += (noise(at / DRIFTS.x) - 0.5) * 0.7 * seen.x;
	sum += (noise(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * at / DRIFTS.y) - 0.5) * 0.6 * seen.y;
	sum += (noise(mat2(vec2(0.6, -0.8), vec2(0.8, 0.6)) * at / DRIFTS.z) - 0.5) * 0.4 * seen.z;
	return smoothstep(0.2, 0.8, sum);
}

void vertex() {
	layer = floor(UV2.x + 0.5);
	hills = step(HILLS, UV2.y) * step(abs(layer - GROUND), 0.5);
	UV /= UV2.y;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	COLOR = vec4(pow(COLOR.rgb * 2.0, vec3(2.2)), COLOR.a * 16.0);
	burning = COLOR.a > BEACON ? beacon : 1.0;
	COLOR.rgb = mix(COLOR.rgb, mix(BROWN_GRASS, GREEN_GRASS, green), hills);
}

void fragment() {
	vec3 at = vec3(UV, layer);
	vec3 painted = texture(colours, at).rgb;
	float rough = texture(roughs, at).r;
	NORMAL_MAP = texture(normals, at).xyz;
	bool plain = layer < 0.5;
	NORMAL_MAP_DEPTH = plain ? 0.0 : 1.0;
	ROUGHNESS = plain ? PLAIN_ROUGH : rough;
	SPECULAR = mix(0.5, GRASS_SHEEN, hills);
	METALLIC = layer == IRON ? 0.8 : 0.0;
	float glow = COLOR.a;
	ALBEDO = COLOR.rgb * (plain ? vec3(1.0) : painted) * (glow > 0.0 ? 0.3 : 1.0);
	// A lamp is brightest where one looks through it straight, so round paper looks round.
	EMISSION = COLOR.rgb * glow * burning * mix(0.3, 1.0, smoothstep(0.1, 0.95, abs(dot(NORMAL, VIEW))));
	if (snow > 0.0 && glow == 0.0) {
		float drift = drifts(place.xz);
		float lies = smoothstep(0.3, 0.7, up + (drift - 0.5) * 0.4 - (1.0 - snow) * 0.4);
		if (layer == DECK) {
			float edge = smoothstep(TRODDEN, TRODDEN + 1.6, abs(place.x) + drift);
			lies *= mix(smoothstep(0.55, 0.9, drift) * 0.7, 1.0, edge);
		}
		vec3 white = SNOW * (0.85 + 0.3 * drift) * mix(CALM_SNOW, 1.0, flash_limit);
		ALBEDO = mix(ALBEDO, white, lies);
		EMISSION += SNOW * SKYLIGHT * lies;
		ROUGHNESS = mix(ROUGHNESS, 0.85, lies);
		SPECULAR = mix(SPECULAR, 0.5, lies);
		METALLIC *= 1.0 - lies;
		NORMAL_MAP_DEPTH *= 1.0 - 0.75 * lies;
	}
}
