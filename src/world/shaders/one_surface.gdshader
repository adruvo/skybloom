shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Everything in the bay that never moves, in one material (see OneSurface). COLOR holds half
// the tint and a sixteenth of the glow, UV2 the texture layer and the metres one tile covers.

uniform sampler2DArray colours : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray roughs : hint_roughness_r, repeat_enable, filter_linear_mipmap_anisotropic;

const float IRON = 11.0;
const float PLAIN_ROUGH = 0.18;

varying flat float layer;

void vertex() {
	layer = floor(UV2.x + 0.5);
	UV /= UV2.y;
	COLOR = vec4(pow(COLOR.rgb * 2.0, vec3(2.2)), COLOR.a * 16.0);
}

void fragment() {
	vec3 at = vec3(UV, layer);
	vec3 painted = texture(colours, at).rgb;
	float rough = texture(roughs, at).r;
	NORMAL_MAP = texture(normals, at).xyz;
	bool plain = layer < 0.5;
	NORMAL_MAP_DEPTH = plain ? 0.0 : 1.0;
	ROUGHNESS = plain ? PLAIN_ROUGH : rough;
	METALLIC = layer == IRON ? 0.8 : 0.0;
	float glow = COLOR.a;
	ALBEDO = COLOR.rgb * (plain ? vec3(1.0) : painted) * (glow > 0.0 ? 0.3 : 1.0);
	EMISSION = COLOR.rgb * glow;
}
