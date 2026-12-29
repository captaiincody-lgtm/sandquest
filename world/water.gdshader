shader_type spatial;
render_mode specular_disabled;
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;

void fragment() {
	// Two stepped currents. Only occasional intersecting crests catch the sun.
	float tick = floor(TIME * 5.0);
	vec2 uv = UV * vec2(32.0, 30.0);
	vec2 drift = vec2(tick, floor(3.0 * sin(tick * 0.08))) / 32.0;
	vec3 pool = texture(tex, uv + drift).rgb;
	vec3 ripple = texture(tex, uv * vec2(0.5, 0.75) - drift.yx).rgb;
	float flash = step(0.68, pool.g * ripple.g);
	ALBEDO = mix(pool, ripple, 0.32) + flash * vec3(0.36, 0.25, 0.19);
	ALPHA = 0.76 + flash * 0.19;
}
