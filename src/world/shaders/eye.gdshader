shader_type spatial;
// An eye: a ball that looks along its own +z.

uniform vec3 iris : source_color = vec3(0.35, 0.2, 0.1);
// 0 in lamplight, 1 when the sky is bright: the pupil closes.
uniform float bright : hint_range(0.0, 1.0) = 0.0;

#include "eye.gdshaderinc"

varying vec3 local;
varying vec3 eye_x;
varying vec3 eye_y;

void vertex() {
	local = normalize(VERTEX);
	eye_x = (MODELVIEW_NORMAL_MATRIX * vec3(1.0, 0.0, 0.0));
	eye_y = (MODELVIEW_NORMAL_MATRIX * vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec2 seen = vec2(dot(VIEW, normalize(eye_x)), dot(VIEW, normalize(eye_y)));
	ALBEDO = eye_colour(normalize(local), seen, iris, bright);
	ROUGHNESS = EYE_ROUGH;
	SPECULAR = EYE_SHINE;
	EMISSION = eye_light(NORMAL);
}
