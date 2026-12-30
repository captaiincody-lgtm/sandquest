shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// Streaks of sand in a box that follows the player. Each instance's origin is a random point in that box.
uniform vec3 wind = vec3(1.0, 0.0, 0.0);
uniform vec3 around = vec3(0.0);
uniform float now = 0.0;
uniform float amount = 0.0;
const vec3 BOX = vec3(34.0, 9.0, 34.0);
varying float fade;
void vertex() {
	vec3 seed = MODEL_MATRIX[3].xyz;
	float pace = 17.0 + 12.0 * fract(seed.x * 7.3 + seed.z * 3.1);
	vec3 p = seed * BOX + wind * now * pace + vec3(0.0, sin(now * 3.0 + seed.y * 40.0) * 0.35, 0.0);
	p = mod(p - around + BOX * 0.5, BOX) - BOX * 0.5;
	p.y += 3.2;
	vec3 at = p + around;
	vec3 side = normalize(cross(wind, normalize(INV_VIEW_MATRIX[3].xyz - at)));
	vec3 w = at + wind * VERTEX.x * (0.6 + seed.y) + side * VERTEX.y * (0.7 + 1.6 * seed.z);
	fade = (1.0 - smoothstep(12.0, 17.0, length(p.xz))) * step(seed.x * 0.98, amount);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	ALBEDO = vec3(1.0, 0.9, 0.7);
	ALPHA = fade * 0.8;
}
