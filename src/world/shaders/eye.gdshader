shader_type spatial;
// An eye: a ball that looks along its own +z. Iris with fibres, dark rim, a pupil that sits
// behind the wet surface, the shadow of the lid, and a light that never leaves the eye.

uniform vec3 iris : source_color = vec3(0.35, 0.2, 0.1);
// 0 in lamplight, 1 when the sky is bright: the pupil closes.
uniform float bright : hint_range(0.0, 1.0) = 0.0;

const float IRIS = 0.56;
const vec3 WHITE = vec3(0.86, 0.82, 0.76);
const vec3 EDGE = vec3(0.62, 0.36, 0.3);

varying vec3 local;
varying vec3 eye_x;
varying vec3 eye_y;

float hash(float at) {
	return fract(sin(at * 91.17) * 4375.85);
}

float fibres(float turn, float count) {
	float cell = turn * count;
	float low = floor(cell);
	return mix(hash(mod(low, count)), hash(mod(low + 1.0, count)), smoothstep(0.0, 1.0, cell - low));
}

void vertex() {
	local = normalize(VERTEX);
	eye_x = (MODELVIEW_NORMAL_MATRIX * vec3(1.0, 0.0, 0.0));
	eye_y = (MODELVIEW_NORMAL_MATRIX * vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 way = normalize(local);
	// The iris lies a little deeper than the surface, so it shifts when seen from the side.
	vec2 seen = vec2(dot(VIEW, normalize(eye_x)), dot(VIEW, normalize(eye_y)));
	vec2 at = way.xy - seen * 0.07 * step(0.0, way.z);
	float from_middle = way.z > 0.0 ? length(at) : 2.0;
	float share = from_middle / IRIS;
	float turn = atan(at.y, at.x) / TAU + 0.5;
	float strand = fibres(turn, 46.0) * 0.6 + fibres(turn, 97.0) * 0.4;
	float pupil = mix(0.46, 0.34, bright);
	vec3 colour = iris * (0.75 + 0.75 * strand);
	colour *= 1.0 + 0.9 * smoothstep(0.25, -0.5, at.y / IRIS) * smoothstep(1.0, 0.6, share);
	colour = mix(colour, iris * iris * 0.35, smoothstep(0.72, 1.0, share));
	colour = mix(vec3(0.008), colour, smoothstep(pupil - 0.03, pupil + 0.05, share));
	vec3 white = mix(WHITE, EDGE, smoothstep(0.75, 1.02, from_middle) * 0.55);
	ALBEDO = mix(colour, white, smoothstep(0.95, 1.06, share));
	ALBEDO *= mix(0.42, 1.0, smoothstep(0.62, 0.12, way.y));
	ROUGHNESS = 0.09;
	SPECULAR = 0.6;
	vec3 lamp = normalize(vec3(-0.34, 0.4, 1.0));
	vec3 glint = normalize(vec3(0.3, -0.32, 1.0));
	float wet = smoothstep(0.983, 0.99, dot(NORMAL, lamp));
	wet += 0.28 * smoothstep(0.992, 0.997, dot(NORMAL, glint));
	EMISSION = vec3(1.0, 0.93, 0.82) * wet * 0.85;
}
