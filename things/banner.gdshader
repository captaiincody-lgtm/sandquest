shader_type spatial;
// Cloth hung by its top edge, stirring more toward the bottom.
render_mode cull_disabled, specular_disabled;
uniform sampler2D tex : source_color, filter_nearest_mipmap;
uniform float glow = 0.1;
uniform float lead = 0.0;
void vertex() { VERTEX.z += sin(TIME * 1.6 + lead + UV.y * 3.2) * 0.13 * UV.y * UV.y + 0.05 * sin(TIME * 2.7 + lead + UV.x * 4.0) * UV.y; }
void fragment() {
	vec4 c = texture(tex, FRONT_FACING ? UV : vec2(1.0 - UV.x, UV.y));
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb;
	EMISSION = c.rgb * glow;
}
