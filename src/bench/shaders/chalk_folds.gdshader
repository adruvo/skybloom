shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, shadows_disabled;
// Chalk lines on the big slate that show how often the hand repeats around the bowl. The slice
// the hand works in is drawn stronger.

uniform float folds = 1.0;
uniform float hand = 0.0;
uniform float near = 0.55;
uniform float far = 0.92;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;

const float TURN = 6.2831853;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float slice = TURN / folds;
	float turn = atan(p.y, p.x) - hand;
	float off = abs(fract(turn / slice) - 0.5) * slice;
	float line = 1.0 - smoothstep(0.004, 0.011, sin(min(off, 1.57)) * r);
	float along = smoothstep(near, near + 0.02, r) * (1.0 - smoothstep(far - 0.05, far, r));
	float own = 1.0 - step(slice * 0.5, abs(mod(turn + TURN * 0.5, TURN) - TURN * 0.5));
	float arc = (1.0 - smoothstep(0.004, 0.012, abs(r - far + 0.05))) * own;
	float chalk = smoothstep(0.36, 0.66, texture(grain, UV * 5.0).r);
	ALBEDO = vec3(0.46, 0.5, 0.49);
	ALPHA = max(line * along, arc) * chalk * 0.75 * step(1.5, folds);
}
