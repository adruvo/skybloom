shader_type spatial;
// The outside of the open half. Where the hand works close to the near wall, the paper turns
// into a fine grid of dots, so that no star hides behind it.

uniform sampler2D colour : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rough : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float tiles = 1.0;
// Place of the hand on the screen, 0 to 1, and how far around it one can see through.
uniform vec2 hand = vec2(-1.0);
uniform float reach = 0.11;

void fragment() {
	vec2 off = SCREEN_UV - hand;
	off.x *= VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	float open = 1.0 - smoothstep(reach * 0.45, reach, length(off));
	vec2 grid = mod(FRAGCOORD.xy, 4.0);
	float dots = fract(dot(floor(grid), vec2(0.25, 0.6875)) + 0.03);
	if (dots < open * 0.82) {
		discard;
	}
	vec2 at = UV * tiles;
	ALBEDO = texture(colour, at).rgb * tint.rgb * COLOR.rgb;
	NORMAL_MAP = texture(bumps, at).rgb;
	ROUGHNESS = texture(rough, at).g;
}
