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

const float GROUND = 1.0;
const float DECK = 9.0;
const float IRON = 11.0;
const vec3 SNOW = vec3(0.52, 0.59, 0.68);
// The darkest and the lightest green of the ground picture; between them lie the drifts.
const vec2 DRIFTS = vec2(0.026, 0.039);
// The sky lights open snow a little from everywhere.
const float SKYLIGHT = 0.017;
const float CALM_SNOW = 0.55;
// People walk in the middle of the pier.
const float TRODDEN = 3.0;
const float PLAIN_ROUGH = 0.18;

varying flat float layer;
varying vec3 place;
varying float up;

void vertex() {
	layer = floor(UV2.x + 0.5);
	UV /= UV2.y;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	COLOR = vec4(pow(COLOR.rgb * 2.0, vec3(2.2)), COLOR.a * 16.0);
}

void fragment() {
	vec3 at = vec3(UV, layer);
	vec3 painted = texture(colours, at).rgb;
	float rough = texture(roughs, at).r;
	NORMAL_MAP = texture(normals, at).xyz;
	bool plain = layer < 0.5;
	NORMAL_MAP_DEPTH = plain ? 0.0 : 1.0;
	ROUGHNESS = plain ? PLAIN_ROUGH : rough;
	METALLIC = layer == IRON ? 0.8 : 0.0;
	float glow = COLOR.a;
	ALBEDO = COLOR.rgb * (plain ? vec3(1.0) : painted) * (glow > 0.0 ? 0.3 : 1.0);
	// A lamp is brightest where one looks through it straight, so round paper looks round.
	EMISSION = COLOR.rgb * glow * mix(0.3, 1.0, smoothstep(0.1, 0.95, abs(dot(NORMAL, VIEW))));
	if (snow > 0.0 && glow == 0.0) {
		float drift = smoothstep(DRIFTS.x, DRIFTS.y, texture(colours, vec3(place.xz * 0.13, GROUND)).g);
		float lies = smoothstep(0.3, 0.7, up + (drift - 0.5) * 0.4 - (1.0 - snow) * 0.4);
		if (layer == DECK) {
			float edge = smoothstep(TRODDEN, TRODDEN + 1.6, abs(place.x) + drift);
			lies *= mix(smoothstep(0.55, 0.9, drift) * 0.7, 1.0, edge);
		}
		vec3 white = SNOW * (0.85 + 0.3 * drift) * mix(CALM_SNOW, 1.0, flash_limit);
		ALBEDO = mix(ALBEDO, white, lies);
		EMISSION += SNOW * SKYLIGHT * lies;
		ROUGHNESS = mix(ROUGHNESS, 0.85, lies);
		METALLIC *= 1.0 - lies;
		NORMAL_MAP_DEPTH *= 1.0 - 0.75 * lies;
	}
}
