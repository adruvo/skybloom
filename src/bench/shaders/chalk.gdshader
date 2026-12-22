shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Slate with a drawing on it. The drawing comes from a viewport; chalk only sticks to the
// high grains of the stone and glows a little, so it can be read by night.

uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D drawing : source_color, filter_linear_mipmap;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;

void fragment() {
	vec4 chalk = texture(drawing, UV);
	float sticks = smoothstep(0.2, 0.55, texture(grain, UV * 3.0).r + chalk.a * 0.25);
	float amount = chalk.a * (0.6 + 0.4 * sticks);
	vec3 paint = chalk.rgb / max(chalk.a, 0.001);
	ALBEDO = mix(texture(stone, UV * 0.8 + 0.1).rgb * 0.8, paint, amount);
	EMISSION = paint * amount * 0.34;
	ROUGHNESS = mix(0.62, 0.95, amount);
}
