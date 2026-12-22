shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Falling snow. Every flake has its place in a box around the camera; what leaves it on one
// side comes in again on the other.

global uniform float sky_time;
uniform vec3 box = vec3(26.0, 14.0, 26.0);
uniform vec3 lamps[2];

// The wall of the workshop: it does not snow behind it.
const float WALL = 21.6;
const float NEAREST = 2.6;
const float SMALLEST_PIXELS = 1.1;
const vec3 NIGHT = vec3(0.24, 0.30, 0.36);
const vec3 LAMP = vec3(1.0, 0.62, 0.32);

varying vec2 across;
varying flat vec4 shine;

void vertex() {
	vec3 home = MODEL_MATRIX[3].xyz;
	float slow = fract(home.x * 7.31 + home.z * 3.17);
	float phase = home.y * 5.0 + slow * 6.2831;
	vec3 fallen = vec3(-0.35, -(0.7 + 0.7 * slow), 0.2) * sky_time;
	fallen.xz += vec2(sin(sky_time * 0.9 + phase), cos(sky_time * 0.7 + phase)) * 0.35;
	vec3 place = mod(home + fallen - CAMERA_POSITION_WORLD, box) - box * 0.5 + CAMERA_POSITION_WORLD;
	float away = distance(place, CAMERA_POSITION_WORLD);
	if (place.z > WALL || place.y < 0.0 || away < NEAREST) {
		POSITION = vec4(0.0, 0.0, -2.0, 1.0);
	} else {
		vec3 seen = (VIEW_MATRIX * vec4(place, 1.0)).xyz;
		float size = 0.012 + 0.014 * slow;
		float pixel = -seen.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
		float radius = max(size, pixel * SMALLEST_PIXELS);
		vec3 light = NIGHT;
		for (int i = 0; i < 2; i++) {
			vec3 to_lamp = lamps[i] - place;
			light += LAMP * 0.8 / (1.0 + dot(to_lamp, to_lamp) * 0.35);
		}
		float edge = smoothstep(0.0, 3.0, box.z * 0.5 - away);
		shine = vec4(light, edge * min(size / radius, 1.0) * 0.85);
		seen.xy += VERTEX.xy * radius;
		across = VERTEX.xy;
		POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
	}
}

void fragment() {
	float soft = 1.0 - smoothstep(0.2, 1.0, length(across));
	ALBEDO = shine.rgb;
	ALPHA = soft * shine.a;
}
