shader_type spatial;
render_mode specular_disabled, cull_disabled;
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D bed : filter_linear, repeat_disable;
varying vec2 lake_pos;

void vertex() {
	lake_pos = VERTEX.xz;
}

void fragment() {
	// Two stepped currents. Only occasional intersecting crests catch the sun.
	float tick = floor(TIME * 5.0);
	vec2 uv = UV * vec2(32.0, 30.0);
	vec2 drift = vec2(tick, floor(3.0 * sin(tick * 0.08))) / 32.0;
	vec3 pool = texture(tex, uv + drift).rgb;
	vec3 ripple = texture(tex, uv * vec2(0.5, 0.75) - drift.yx).rgb;
	float flash = step(0.68, pool.g * ripple.g);
	vec2 pixel = floor(lake_pos * 12.0) / 12.0;
	float depth = texture(bed, pixel * 4.0 / vec2(257.0, 241.0) + 0.5).r * 2.4;
	float shallows = 1.0 - smoothstep(0.45, 1.65, depth);
	vec3 water = mix(pool, ripple, 0.32);
	water = mix(water * vec3(0.56, 0.72, 0.93), water + vec3(0.07, 0.23, 0.09), shallows);
	float wave = sin(dot(pixel, vec2(2.1, 1.5)) + tick * 0.32);
	float foam = 1.0 - step(0.085 + 0.043 * wave + 0.08 * ripple.g, depth);
	ALBEDO = mix(water + flash * vec3(0.36, 0.25, 0.19), vec3(0.79, 0.98, 0.94), foam);
	if (!FRONT_FACING) { // from below: a bright, rippling ceiling
		ALBEDO = mix(vec3(0.16, 0.45, 0.55), vec3(0.62, 0.93, 0.92), step(0.52, pool.g * ripple.g + 0.12 * wave));
		NORMAL = -NORMAL;
	}
	ALPHA = !FRONT_FACING ? 0.8 : min(1.0, 0.86 - 0.23 * shallows + 0.19 * flash + 0.32 * foam);
}
