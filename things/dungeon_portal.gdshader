shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// The mouth of a dungeon portal: a slow, chunky whirlpool in the dungeon's own colors, with an eye that looks back.
uniform vec3 deep : source_color = vec3(0.05, 0.12, 0.08);
uniform vec3 mid : source_color = vec3(0.25, 0.7, 0.3);
uniform vec3 bright : source_color = vec3(0.9, 1.0, 0.6);
void fragment() {
	vec2 p = (floor(UV * 52.0) + 0.5) / 52.0 - 0.5;
	float r = length(p) * 2.0;
	if (r > 1.0) discard;
	float t = floor(TIME * 12.0) / 12.0;
	float a = atan(p.y, p.x);
	float arm = sin(a * 4.0 - r * 11.0 + t * 2.2) * 0.5 + 0.5;
	float fleck = fract(sin(dot(floor((p + 0.5) * 52.0), vec2(12.99, 78.23)) + floor(t * 3.0)) * 43758.5);
	vec3 c = mix(deep, mid, step(0.5, arm) * (0.45 + 0.55 * step(0.45, r)));
	c = mix(c, bright, step(0.9, arm) * step(0.3, r));
	c = mix(c, bright, step(0.985, fleck));
	c = mix(c, deep * 0.35, 1.0 - smoothstep(0.1, 0.34, r));
	c = mix(c, bright, step(0.93, r));
	ALBEDO = c * 1.15;
}
