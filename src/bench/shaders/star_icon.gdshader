shader_type canvas_item;
// A star of the shelf as an icon: the same ball and the same mark as on the bench.

#include "star_marks.gdshaderinc"

uniform vec4 paint : source_color = vec4(1.0);
uniform vec4 second : source_color = vec4(0.0);
uniform vec4 third : source_color = vec4(0.0);
uniform int mark = 0;
uniform float show_marks = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ball = 1.0 - smoothstep(0.92 - fwidth(r), 0.92, r);
	vec3 base = stage_paint(p, paint.rgb, second.rgb, third.rgb, second.a, third.a);
	float shade = 0.62 + 0.5 * clamp(dot(normalize(vec3(p, sqrt(max(1.0 - r * r, 0.0)))), normalize(vec3(-0.5, -0.7, 0.8))), 0.0, 1.0);
	float light = dot(base, vec3(0.3, 0.6, 0.1));
	vec3 ink = light > 0.3 ? base * 0.18 : mix(base, vec3(1.0), 0.75);
	float sign_here = star_mark(mark, p * 1.12) * show_marks;
	COLOR = vec4(mix(base * shade, ink, sign_here), ball);
}
