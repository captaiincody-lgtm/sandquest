shader_type canvas_item;
// A layer drawn with a red modulate above 1 is dyed: 2 is ember, 3 is frost, 4 is midnight.
#include "res://actors/dye.gdshaderinc"
varying flat vec4 raw;
uniform vec4 stain = vec4(0.0);
uniform float hue = 0.0; // turns every color, for Superior monsters
vec3 turned(vec3 c, float a) { const vec3 k = vec3(0.57735); vec3 r = c * cos(a) + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - cos(a)); float l = dot(r, vec3(0.333)); return max(vec3(0.0), mix(vec3(l), r, 1.6)) + vec3(0.02, 0.0, 0.03); }
void vertex() { raw = COLOR; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	COLOR = raw.r > 1.5 ? vec4(dyed(t.rgb, floor(raw.r - 0.5)), t.a) : t * raw;
	if (stain.a > 0.5 && COLOR.g < 0.42 * min(COLOR.r, COLOR.b) && abs(COLOR.r - COLOR.b) < 0.3 * COLOR.r) COLOR.rgb = min(vec3(1.0), stain.rgb * max(COLOR.r, COLOR.b) * 1.05);
	if (hue != 0.0) COLOR.rgb = turned(COLOR.rgb, hue);
}
