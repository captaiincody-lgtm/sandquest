shader_type sky;
// Banded blue sky with chunky pixel clouds.
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	float up = clamp(EYEDIR.y, 0.0, 1.0);
	float band = floor(up * 14.0) / 14.0;
	vec3 c = mix(vec3(0.72, 0.863, 0.918), vec3(0.302, 0.561, 0.82), clamp(band * 1.9, 0.0, 1.0));
	vec2 p = vec2(atan(EYEDIR.x, EYEDIR.z) * 9.0 + TIME * 0.01, EYEDIR.y * 26.0);
	p = floor(p * 9.0) / 9.0;
	float d = n(p * vec2(0.55, 0.8)) * 0.65 + n(p * vec2(1.7, 2.1)) * 0.35;
	float m = smoothstep(0.08, 0.16, up) * (1.0 - smoothstep(0.4, 0.62, up));
	if (d * m > 0.6) c = vec3(1.0); else if (d * m > 0.56) c = vec3(0.863, 0.925, 0.95);
	COLOR = pow(c, vec3(2.2));
}
