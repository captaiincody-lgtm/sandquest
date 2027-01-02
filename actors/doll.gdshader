shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
global uniform vec4 daylight; // dims characters inside the cave
// Stacks up to 14 sprite layers (body, armor, weapon...) in order, bottom first.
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
uniform sampler2D l12 : source_color, filter_nearest, hint_default_transparent;
uniform sampler2D l13 : source_color, filter_nearest, hint_default_transparent;
#include "res://actors/dye.gdshaderinc"
uniform float dyes[14]; // which dye each layer wears, 0 for none
uniform vec4 stain = vec4(0.0); // node golems: what the key color turns into
uniform float hue = 0.0; // turns every color, for Superior monsters
uniform vec4 coat = vec4(0.0, 1.0, 1.0, 0.0); // another color of the same monster: how far round the color wheel (0 to 1), saturation, brightness, and 1 for on
uniform vec2 key = vec2(0.0, 1.0); // which hue that applies to, and how far either side of it. 1 is everything
uniform vec4 wash : source_color = vec4(0.0); // and a color laid over the top, keeping the shading. a is how much
uniform int count = 1;
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0); // frame origin and size within the sheet
uniform vec3 tint : source_color = vec3(1.0);
uniform float flash = 0.0;
uniform float dissolve = 0.0;
vec3 to_srgb(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }
vec4 worn(vec4 b, int i) { return dyes[i] > 0.5 && b.a > 0.5 ? vec4(pow(dyed(to_srgb(b.rgb), dyes[i]), vec3(2.2)), b.a) : b; }
vec4 over(vec4 a, vec4 b) { return b.a > 0.5 ? b : a; }
vec3 to_hsv(vec3 c) {
	vec4 p = mix(vec4(c.bg, -1.0, 2.0 / 3.0), vec4(c.gb, 0.0, -1.0 / 3.0), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-6)), d / (q.x + 1e-6), q.x);
}
vec3 to_rgb(vec3 c) { return c.z * mix(vec3(1.0), clamp(abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0), c.y); }
vec3 coated(vec3 c) {
	if (coat.w > 0.5) {
		vec3 h = to_hsv(c);
		float off = abs(fract(h.x - key.x + 0.5) - 0.5);
		if (key.y >= 1.0 || (off < key.y && h.y > 0.15)) c = min(vec3(1.0), to_rgb(vec3(fract(h.x + coat.x), min(1.0, h.y * coat.y), h.z * coat.z)));
	}
	if (wash.a > 0.0) c = mix(c, min(vec3(1.0), pow(wash.rgb, vec3(1.0 / 2.2)) * (dot(c, vec3(0.3, 0.55, 0.15)) * 1.5 + 0.06)), wash.a);
	return c;
}
// A turn round the gray axis, with the colors pushed up a little
vec3 turned(vec3 c, float a) { const vec3 k = vec3(0.57735); vec3 r = c * cos(a) + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - cos(a)); float l = dot(r, vec3(0.333)); return max(vec3(0.0), mix(vec3(l), r, 1.6)) + vec3(0.02, 0.0, 0.03); }
void fragment() {
	vec2 uv = cell.xy + clamp(UV, 0.001, 0.999) * cell.zw;
	vec4 c = worn(texture(l0, uv), 0);
	if (count > 1) c = over(c, worn(texture(l1, uv), 1));
	if (count > 2) c = over(c, worn(texture(l2, uv), 2));
	if (count > 3) c = over(c, worn(texture(l3, uv), 3));
	if (count > 4) c = over(c, worn(texture(l4, uv), 4));
	if (count > 5) c = over(c, worn(texture(l5, uv), 5));
	if (count > 6) c = over(c, worn(texture(l6, uv), 6));
	if (count > 7) c = over(c, worn(texture(l7, uv), 7));
	if (count > 8) c = over(c, worn(texture(l8, uv), 8));
	if (count > 9) c = over(c, worn(texture(l9, uv), 9));
	if (count > 10) c = over(c, worn(texture(l10, uv), 10));
	if (count > 11) c = over(c, worn(texture(l11, uv), 11));
	if (count > 12) c = over(c, worn(texture(l12, uv), 12));
	if (count > 13) c = over(c, worn(texture(l13, uv), 13));
	if (c.a < 0.5) discard;
	if (stain.a > 0.5 && c.g < 0.42 * min(c.r, c.b) && abs(c.r - c.b) < 0.3 * c.r) c.rgb = min(vec3(1.0), stain.rgb * max(c.r, c.b) * 1.05);
	if (hue != 0.0) c.rgb = pow(turned(to_srgb(c.rgb), hue), vec3(2.2));
	if (coat.w > 0.5 || wash.a > 0.0) c.rgb = pow(coated(to_srgb(c.rgb)), vec3(2.2));
	ALBEDO = mix(c.rgb * daylight.rgb, tint, flash);
	if (dissolve > 0.0) {
		vec2 block = floor(UV * 32.0);
		float noise = fract(dot(mod(block, 17.0), vec2(0.38197, 0.72361)));
		float edge = (1.0 - UV.y) * 0.65 + noise * 0.35 - dissolve;
		if (edge < 0.0) discard;
		if (edge < 0.09) ALBEDO = vec3(1.0, 0.82, 0.52);
	}
}
