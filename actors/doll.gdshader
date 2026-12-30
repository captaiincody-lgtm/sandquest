shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
global uniform vec4 daylight; // dims characters inside the cave
// Stacks up to 12 sprite layers (body, armor, weapon...) in order, bottom first.
uniform sampler2D l0 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l1 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l2 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l3 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l4 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l5 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l6 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l7 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l8 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l9 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l10 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l11 : source_color, filter_nearest, hint_default_transparent;
uniform int count = 1;
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0); // frame origin and size within the sheet
uniform vec3 tint : source_color = vec3(1.0);
uniform float flash = 0.0;
uniform float dissolve = 0.0;
vec4 over(vec4 a, vec4 b) { return b.a > 0.5 ? b : a; }
void fragment() {
	vec2 uv = cell.xy + clamp(UV, 0.001, 0.999) * cell.zw;
	vec4 c = texture(l0, uv);
	if (count > 1) c = over(c, texture(l1, uv));
	if (count > 2) c = over(c, texture(l2, uv));
	if (count > 3) c = over(c, texture(l3, uv));
	if (count > 4) c = over(c, texture(l4, uv));
	if (count > 5) c = over(c, texture(l5, uv));
	if (count > 6) c = over(c, texture(l6, uv));
	if (count > 7) c = over(c, texture(l7, uv));
	if (count > 8) c = over(c, texture(l8, uv));
	if (count > 9) c = over(c, texture(l9, uv));
	if (count > 10) c = over(c, texture(l10, uv));
	if (count > 11) c = over(c, texture(l11, uv));
	if (c.a < 0.5) discard;
	ALBEDO = mix(c.rgb * daylight.rgb, tint, flash);
	if (dissolve > 0.0) {
		vec2 block = floor(UV * 32.0);
		float noise = fract(dot(mod(block, 17.0), vec2(0.38197, 0.72361)));
		float edge = (1.0 - UV.y) * 0.65 + noise * 0.35 - dissolve;
		if (edge < 0.0) discard;
		if (edge < 0.09) ALBEDO = vec3(1.0, 0.82, 0.52);
	}
}
