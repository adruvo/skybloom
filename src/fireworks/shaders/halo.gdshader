shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Light of a break caught by the damp air around it: one wide, very soft disc for each of the
// brightest bursts.

uniform vec3 burst_place[8];
uniform vec3 burst_glow[8];
uniform float burst_radius[8];

varying vec2 across;
varying flat vec3 light;

void vertex() {
	vec3 seen = (VIEW_MATRIX * vec4(burst_place[INSTANCE_ID], 1.0)).xyz;
	seen.xy += VERTEX.xy * burst_radius[INSTANCE_ID];
	light = burst_glow[INSTANCE_ID];
	across = VERTEX.xy;
	POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
}

void fragment() {
	float d = dot(across, across);
	float glow = exp(-d * 5.5) * smoothstep(1.0, 0.3, d);
	ALBEDO = light * glow;
}
