shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Light of a break caught by the damp air around it: one wide, very soft disc.

instance uniform vec3 middle = vec3(0.0);
instance uniform vec3 light = vec3(0.0);
instance uniform float radius = 100.0;

varying vec2 across;

void vertex() {
	vec3 seen = (VIEW_MATRIX * vec4(middle, 1.0)).xyz;
	seen.xy += VERTEX.xy * radius;
	across = VERTEX.xy;
	POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
}

void fragment() {
	float d = dot(across, across);
	float glow = exp(-d * 5.5) * smoothstep(1.0, 0.3, d);
	ALBEDO = light * glow;
}
