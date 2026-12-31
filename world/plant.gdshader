shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 tint : source_color = vec3(1.0);
uniform sampler2D tex : source_color, filter_nearest, repeat_disable;
uniform float sway = 0.08;
void vertex() {
	// Rotate around the rooted Y axis. Preserve instance scale and the gather nudge.
	vec3 w = MODEL_MATRIX[3].xyz;
	vec3 right = transpose(mat3(MODEL_MATRIX)) * INV_VIEW_MATRIX[0].xyz;
	right.y = 0.0;
	float wind = sin(TIME * 1.7 + w.x * 0.6 + w.z * 0.4) * sway;
	VERTEX.xz = normalize(right.xz) * (VERTEX.x + wind * VERTEX.y);
}
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.a < 0.5) discard;
	ALBEDO = (c.rgb * mix(vec3(0.63, 0.73, 0.78), vec3(1.0), smoothstep(0.0, 0.38, 1.0 - UV.y))) * tint;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
