shader_type spatial;
render_mode specular_disabled, diffuse_lambert, fog_disabled;
// The bay. Reflection comes from a mirrored camera that draws sky, fireworks and town; the
// waves smear it downward the way real water stretches lights.

global uniform float sky_time;
uniform sampler2D mirror : source_color, filter_linear_mipmap, repeat_disable, hint_default_black;
uniform sampler2D waves : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 deep : source_color = vec3(0.006, 0.022, 0.030);
uniform vec3 shallow : source_color = vec3(0.012, 0.055, 0.062);
uniform float calm = 1.0;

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
}
