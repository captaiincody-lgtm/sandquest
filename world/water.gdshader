shader_type spatial;
render_mode specular_disabled;
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
void fragment() {
	vec2 uv = UV * vec2(32.0, 30.0) + vec2(floor(TIME * 4.0) / 64.0, sin(TIME * 0.4) * 0.06);
	ALBEDO = texture(tex, uv).rgb;
	ALPHA = 0.78;
}
