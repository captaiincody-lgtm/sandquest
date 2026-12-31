// Recolors a sprite layer with a dye, keeping its shading. Used on worn gear. A class's own clothes have hand-dyed sheets.
// Codes match Items.DYES: 1 ember, 2 frost, 3 midnight. Colors in and out are sRGB.
vec3 dyed(vec3 c, float code) {
	vec3 lo = vec3(0.26, 0.07, 0.08), mid = vec3(0.87, 0.33, 0.17), hi = vec3(1.0, 0.82, 0.55);
	if (code > 2.5) { lo = vec3(0.07, 0.06, 0.15); mid = vec3(0.31, 0.26, 0.54); hi = vec3(0.72, 0.64, 1.0); }
	else if (code > 1.5) { lo = vec3(0.14, 0.23, 0.40); mid = vec3(0.50, 0.75, 0.91); hi = vec3(0.96, 1.0, 1.0); }
	float l = dot(c, vec3(0.3, 0.55, 0.15));
	vec3 r = l < 0.5 ? mix(lo, mid, l * 2.0) : mix(mid, hi, l * 2.0 - 1.0);
	return mix(c, r, 0.9);
}
