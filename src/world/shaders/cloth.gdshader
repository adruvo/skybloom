shader_type spatial;
render_mode diffuse_burley;
// Cloth: a weave or stitches, the soft creases of something that was sat in, and the fuzz that
// catches the light where the cloth turns away. Without the fuzz wool looks like rubber.

uniform sampler2D weave : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D weave_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D creases : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D creases_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.5);
// Metres per tile.
uniform float weave_size = 0.12;
uniform float crease_size = 0.46;
uniform float relief : hint_range(0.0, 2.0) = 1.0;
uniform float crease_depth : hint_range(0.0, 2.0) = 0.7;
uniform float fuzz : hint_range(0.0, 1.0) = 0.6;

varying float share;

void vertex() {
	// A different piece of the crease picture for every part, so sleeves do not match.
	share = fract(dot(MODEL_MATRIX[3].xyz, vec3(7.3, 3.1, 5.7)) * 0.13);
}

void fragment() {
	vec2 near = UV / weave_size;
	vec2 wide = UV / crease_size + vec2(share, share * 1.7);
	vec3 thread = texture(weave, near).rgb;
	float fold = texture(creases, wide).r;
	ALBEDO = tint * thread * COLOR.rgb * mix(1.0, fold, 0.6);
	vec2 fine = texture(weave_normal, near).xy * 2.0 - 1.0;
	vec2 soft = texture(creases_normal, wide).xy * 2.0 - 1.0;
	vec2 both = fine * relief + soft * crease_depth;
	NORMAL_MAP = vec3(both * 0.5 + 0.5, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = 0.95;
	SPECULAR = 0.18;
	RIM = fuzz;
	RIM_TINT = 0.75;
}
