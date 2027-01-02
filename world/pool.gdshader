shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Still water with slow ripples, for springs and the serpent's pool.
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.5, 0.9, 0.85);
uniform float murk = 0.72;
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	float tick = floor(TIME * 5.0);
	vec2 drift = vec2(tick, floor(3.0 * sin(tick * 0.07))) / 64.0;
	vec3 a = texture(tex, at * 0.4 + drift).rgb;
	vec3 b = texture(tex, at * 0.23 - drift.yx).rgb;
	float shine = step(0.62, a.g * b.g * 1.25);
	ALBEDO = tint * (0.45 + 0.75 * a.g) + shine * vec3(0.30, 0.34, 0.28);
	EMISSION = tint * 0.12;
	ALPHA = min(1.0, murk + 0.2 * shine);
}
