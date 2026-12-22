shader_type canvas_item;
render_mode unshaded;
// A long exposure: every point keeps the brightest light it has seen.

uniform sampler2D so_far : filter_nearest;
uniform sampler2D frame : filter_nearest;

void fragment() {
	COLOR = vec4(max(texture(so_far, UV).rgb, texture(frame, UV).rgb), 1.0);
}
