shader_type sky;
uniform vec3 haze = vec3(0.761, 0.863, 0.902);
uniform vec3 zenith = vec3(0.20, 0.48, 0.78);
uniform vec3 far = vec3(0.66, 0.76, 0.85);
uniform vec3 near = vec3(0.56, 0.71, 0.79);
uniform float clouds = 1.0;
uniform float depth = 2.2; // 1 shows the colors above as they are, higher is deeper
uniform float ramp = 0.78; // how high the haze reaches
// Dust, water or darkness in front of the whole sky.
uniform vec3 veil = vec3(1.0);
uniform float veiled = 0.0;
uniform float leaves = 0.0; // 1 covers the whole sky in branches: the Jadewood

float hash_cell(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float cloud_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash_cell(i), hash_cell(i + vec2(1, 0)), f.x),
		mix(hash_cell(i + vec2(0, 1)), hash_cell(i + vec2(1, 1)), f.x), f.y);
}

// Layers of leaves, each one farther up, with the light getting in where they all part.
vec3 canopy(vec3 ray, float up) {
	vec3 mist = haze;
	vec2 p = ray.xz / (up + 0.22);
	float sway = floor(TIME * 3.0) / 3.0;
	vec3 c = mix(vec3(0.58, 0.86, 0.44), vec3(0.98, 1.0, 0.72), smoothstep(0.45, 0.75, cloud_noise(p * 1.3 + 4.0)));
	for (int i = 0; i < 4; i++) {
		float f = float(i);
		vec2 q = floor((p * (5.2 - f * 1.05) + vec2(f * 7.3, f * 3.1) + 0.03 * f * sin(sway + f)) * 7.0) / 7.0;
		float d = cloud_noise(q * 1.1) * 0.5 + cloud_noise(q * 3.3) * 0.34 + cloud_noise(q * 7.0) * 0.16;
		float edge = 0.40 + 0.045 * f;
		vec3 leaf = mix(vec3(0.30, 0.55, 0.27), vec3(0.06, 0.20, 0.17), f / 3.0);
		if (d > edge) c = leaf * (d < edge + 0.05 ? 1.45 : 0.82 + 0.5 * cloud_noise(q * 9.0));
	}
	// the great boughs, spreading from overhead
	float a = atan(p.x, p.y);
	float r = length(p);
	float bough = abs(sin(a * 3.5 + cloud_noise(vec2(r * 1.4, a * 2.0)) * 1.8));
	if (bough < 0.05 + 0.07 / (r + 0.5)) c = mix(vec3(0.13, 0.11, 0.13), vec3(0.25, 0.20, 0.18), step(0.03, bough));
	// far trunks standing in the mist
	float band = floor(atan(ray.x, ray.z) * 26.0);
	float w = hash_cell(vec2(band, 3.0));
	if (w > 0.45 && up < 0.5) c = mix(c, mix(far, near, w), smoothstep(0.5, 0.1, up));
	return mix(mist, c, smoothstep(0.0, 0.2, up));
}

void sky() {
	// Quantize directions in 3D to avoid a vertical seam where the panorama wraps.
	vec3 ray = floor(EYEDIR * 196.0 + 0.5) / 196.0;
	float up = max(ray.y, 0.0);
	float band = floor(22.0 * up) / 22.0;
	vec3 c = mix(haze, zenith, smoothstep(0.0, ramp, band));
	float sun = length(ray - normalize(vec3(0.41, 0.77, 0.49)));
	c += vec3(0.26, 0.19, 0.08) * (1.0 - smoothstep(0.04, 0.36, sun));
	if (sun < 0.068) c = vec3(1.0, 0.96, 0.78);

	// Two distant ridgelines, with a clear band of mist at the waterline.
	vec2 horizon = ray.xz;
	float ridge = cloud_noise(horizon * 9.0) * 0.11 + cloud_noise(horizon * 31.0) * 0.045;
	if (up < ridge) c = far;
	if (up < cloud_noise(horizon * 16.0 + 6.0) * 0.074) c = near;
	c = mix(haze, c, smoothstep(0.0, 0.085, up));

	vec2 p = ray.xz * (4.2 / (up + 0.36)) + vec2(floor(TIME * 3.0) * 0.006, 0.0);
	float density = cloud_noise(p) * 0.68 + cloud_noise(p * 3.6) * 0.32;
	density *= smoothstep(0.095, 0.18, up) * mix(0.7, 1.0, clouds);
	if (density > 0.57) {
		float edge = cloud_noise(p + vec2(0.045, 0.065)) * 0.68 + cloud_noise(p * 3.6 + 0.18) * 0.32;
		c = edge < 0.56 ? vec3(1.0, 0.97, 0.86) : (density > 0.64 ? vec3(0.99, 0.99, 1.0) : vec3(0.83, 0.89, 0.96));
	}
	if (leaves > 0.5) c = canopy(ray, up);
	COLOR = mix(pow(c, vec3(depth)), veil, veiled);
}
