shader_type spatial;
// Light standing up out of a well: slow rays that fade with height.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float power = 0.5;
void fragment() {
	float up = 1.0 - clamp(UV.y * 2.0, 0.0, 1.0); // the side of a cylinder only uses the top half of its texture
	float a = UV.x * 6.28318;
	float rays = 0.55 + 0.25 * sin(a * 7.0 + TIME * 0.5) + 0.2 * sin(a * 11.0 - TIME * 0.8 + 2.0);
	ALBEDO = mix(vec3(1.0, 0.72, 0.2), vec3(1.0, 0.95, 0.7), rays);
	ALPHA = clamp(rays * power * 1.3 * pow(1.0 - up, 1.3) * smoothstep(0.0, 0.04, up), 0.0, 1.0);
}
