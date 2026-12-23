// How an eye looks, for whoever stands at the counter and for the crowd: iris with fibres, dark rim, a
// pupil that sits behind the wet surface, the shadow of the lid, and a light that never leaves it.

const float IRIS = 0.56;
const vec3 WHITE = vec3(0.86, 0.82, 0.76);
const vec3 EDGE = vec3(0.62, 0.36, 0.3);
const float EYE_ROUGH = 0.09;
const float EYE_SHINE = 0.6;
const vec3 EYE_LAMP = vec3(1.0, 0.93, 0.82);

float hash(float at) {
	return fract(sin(at * 91.17) * 4375.85);
}

float fibres(float turn, float count) {
	float cell = turn * count;
	float low = floor(cell);
	return mix(hash(mod(low, count)), hash(mod(low + 1.0, count)), smoothstep(0.0, 1.0, cell - low));
}

// way: place on the ball, which looks along +z. seen: how far to the side and above the viewer is.
// tone: the iris. day: 0 in lamplight, 1 when the sky is bright and the pupil closes.
vec3 eye_colour(vec3 way, vec2 seen, vec3 tone, float day) {
	// The iris lies a little deeper than the surface, so it shifts when seen from the side.
	vec2 at = way.xy - seen * 0.07 * step(0.0, way.z);
	float from_middle = way.z > 0.0 ? length(at) : 2.0;
	float share = from_middle / IRIS;
	float turn = atan(at.y, at.x) / TAU + 0.5;
	float strand = fibres(turn, 46.0) * 0.6 + fibres(turn, 97.0) * 0.4;
	float pupil = mix(0.46, 0.34, day);
	vec3 colour = tone * (0.75 + 0.75 * strand);
	colour *= 1.0 + 0.9 * smoothstep(0.25, -0.5, at.y / IRIS) * smoothstep(1.0, 0.6, share);
	colour = mix(colour, tone * tone * 0.35, smoothstep(0.72, 1.0, share));
	colour = mix(vec3(0.008), colour, smoothstep(pupil - 0.03, pupil + 0.05, share));
	vec3 white = mix(WHITE, EDGE, smoothstep(0.75, 1.02, from_middle) * 0.55);
	vec3 all = mix(colour, white, smoothstep(0.95, 1.06, share));
	return all * mix(0.42, 1.0, smoothstep(0.62, 0.12, way.y));
}

// The lamp and the sky in the wet surface.
vec3 eye_light(vec3 normal) {
	vec3 lamp = normalize(vec3(-0.34, 0.4, 1.0));
	vec3 glint = normalize(vec3(0.3, -0.32, 1.0));
	float wet = smoothstep(0.983, 0.99, dot(normal, lamp));
	wet += 0.28 * smoothstep(0.992, 0.997, dot(normal, glint));
	return EYE_LAMP * wet * 0.85;
}
