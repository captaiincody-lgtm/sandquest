shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// A slow, chunky whirlpool.
void fragment() {
	vec2 p = floor(UV * vec2(36.0, 46.0)) / vec2(36.0, 46.0) - 0.5;
	p.x *= 0.78;
	float t = floor(TIME * 10.0) / 10.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float arm = sin(a * 3.0 + r * 21.0 - t * 2.6) * 0.5 + 0.5;
	float rim = smoothstep(0.25, 0.52, max(abs(p.x) * 1.28, abs(p.y)));
	vec3 c = mix(vec3(0.16, 0.07, 0.3), vec3(0.58, 0.33, 0.88), step(0.45, arm));
	c = mix(c, vec3(1.0, 0.83, 0.55), step(0.86, arm + rim * 0.3));
	c += vec3(0.6, 0.5, 0.4) * (1.0 - smoothstep(0.0, 0.16, r));
	ALBEDO = pow(c, vec3(2.2));
	ALPHA = 0.93;
}
