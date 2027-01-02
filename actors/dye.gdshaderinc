// Recolors a sprite layer with a dye, keeping its shading. Used on worn gear. A class's own clothes have hand-dyed sheets.
// Codes 1 to 3 match Items.DYES: ember, frost, midnight. 4 and up are armor sets and dungeon weapons, which borrow other gear's
// art: see "hue" in data/outfits.gd. tools/placeholder_art/outfits.py colors their icons from the same table. Colors are sRGB.
vec3 dyed(vec3 c, float code) {
	vec3 lo = vec3(0.26, 0.07, 0.08), mid = vec3(0.87, 0.33, 0.17), hi = vec3(1.0, 0.82, 0.55);
	int n = int(code + 0.5);
	// The body uses a warm skin ramp and a cyan iris key. Keep outlines and linen intact.
	if (n >= 80) {
		vec3 locks[7] = {vec3(.54,.25,.19),vec3(.18,.15,.21),vec3(.94,.64,.24),vec3(.84,.82,.91),vec3(.78,.18,.09),vec3(.51,.24,.62),vec3(.12,.55,.52)};
		if (c.r > c.b * 1.32) return clamp(locks[clamp(n-80,0,6)] * (c.r/.54) + vec3(max(0.,c.g-.32)*.35),vec3(0.),vec3(1.));
		return c;
	}
	if (n >= 32) {
		vec3 eyes[6] = {vec3(.19,.63,1.),vec3(.2,.8,.37),vec3(1.,.68,.12),vec3(.78,.45,1.),vec3(.59,.31,.17),vec3(.7,.95,1.)};
		vec3 skin[6] = {vec3(1.,.73,.56),vec3(1.,.84,.75),vec3(.9,.62,.38),vec3(.74,.42,.26),vec3(.53,.28,.19),vec3(.34,.17,.13)};
		if (c.r<.1 && c.g>.8 && c.b>.8) return eyes[(n-32)%6];
		if (c.r>c.b*1.27 && c.g>c.b*.99 && c.r>c.g*1.12) return min(vec3(1.),skin[(n-32)/6]*c/vec3(1.,.73,.56));
		return c;
	}
	if (n == 2) { lo = vec3(0.14, 0.23, 0.40); mid = vec3(0.50, 0.75, 0.91); hi = vec3(0.96, 1.0, 1.0); }
	else if (n == 3) { lo = vec3(0.07, 0.06, 0.15); mid = vec3(0.31, 0.26, 0.54); hi = vec3(0.72, 0.64, 1.0); }
	else if (n == 4) { lo = vec3(0.27, 0.22, 0.20); mid = vec3(0.68, 0.60, 0.48); hi = vec3(0.95, 0.90, 0.78); } // homespun
	else if (n == 5) { lo = vec3(0.12, 0.15, 0.22); mid = vec3(0.38, 0.45, 0.56); hi = vec3(0.74, 0.80, 0.86); } // militia
	else if (n == 6) { lo = vec3(0.13, 0.08, 0.30); mid = vec3(0.38, 0.32, 0.78); hi = vec3(0.74, 0.84, 1.0); } // spellwoven
	else if (n == 7) { lo = vec3(0.13, 0.08, 0.07); mid = vec3(0.38, 0.24, 0.19); hi = vec3(0.86, 0.72, 0.52); } // studded
	else if (n == 8) { lo = vec3(0.45, 0.20, 0.24); mid = vec3(0.94, 0.66, 0.50); hi = vec3(1.0, 0.95, 0.82); } // sunsilk
	else if (n == 9) { lo = vec3(0.28, 0.11, 0.07); mid = vec3(0.70, 0.38, 0.20); hi = vec3(0.98, 0.78, 0.50); } // dunehide
	else if (n == 10) { lo = vec3(0.09, 0.14, 0.10); mid = vec3(0.30, 0.45, 0.28); hi = vec3(0.88, 0.94, 0.70); } // ironjaw
	else if (n == 11) { lo = vec3(0.12, 0.09, 0.12); mid = vec3(0.36, 0.38, 0.20); hi = vec3(0.96, 0.74, 0.32); } // cutpurse
	else if (n == 12) { lo = vec3(0.13, 0.06, 0.20); mid = vec3(0.45, 0.20, 0.52); hi = vec3(0.66, 1.0, 0.48); } // hexweaver
	else if (n == 13) { lo = vec3(0.40, 0.16, 0.06); mid = vec3(0.96, 0.66, 0.16); hi = vec3(1.0, 0.98, 0.76); } // sun guard
	else if (n == 14) { lo = vec3(0.04, 0.12, 0.17); mid = vec3(0.10, 0.44, 0.46); hi = vec3(1.0, 0.84, 0.42); } // dune stalker
	else if (n == 15) { lo = vec3(0.16, 0.24, 0.46); mid = vec3(0.86, 0.86, 0.84); hi = vec3(1.0, 0.99, 0.90); } // high priest
	else if (n == 19) { lo = vec3(0.10, 0.24, 0.22); mid = vec3(0.42, 0.78, 0.62); hi = vec3(0.94, 1.0, 0.90); } // jadesilk
	else if (n == 20) { lo = vec3(0.10, 0.14, 0.20); mid = vec3(0.34, 0.46, 0.52); hi = vec3(0.84, 0.92, 0.90); } // mistwalker
	else if (n == 21) { lo = vec3(0.22, 0.06, 0.09); mid = vec3(0.66, 0.16, 0.16); hi = vec3(1.0, 0.80, 0.42); } // red lamellar
	else if (n == 22) { lo = vec3(0.03, 0.16, 0.14); mid = vec3(0.08, 0.50, 0.40); hi = vec3(0.98, 0.86, 0.46); } // ninescale
	else if (n == 23) { lo = vec3(0.08, 0.06, 0.18); mid = vec3(0.26, 0.24, 0.50); hi = vec3(0.62, 1.0, 0.70); } // serpent stalker
	else if (n == 24) { lo = vec3(0.42, 0.30, 0.46); mid = vec3(0.95, 0.86, 0.90); hi = vec3(1.0, 0.98, 0.86); } // immortal
	else if (n == 25) { lo = vec3(0.05, 0.25, 0.18); mid = vec3(0.25, 0.78, 0.52); hi = vec3(1.0, 0.93, 0.62); } // gold on jade
	else if (n == 26) { lo = vec3(0.30, 0.04, 0.08); mid = vec3(0.90, 0.26, 0.18); hi = vec3(1.0, 0.88, 0.48); } // vermilion
	else if (n == 27) { lo = vec3(0.14, 0.16, 0.40); mid = vec3(0.56, 0.70, 0.96); hi = vec3(1.0, 1.0, 1.0); } // moonlight
	float l = dot(c, vec3(0.3, 0.55, 0.15));
	if (n >= 16 && n <= 18) { // the other types of a monster rare keep their colors, leaning toward linen, hide or steel
		vec3 lean = n == 16 ? vec3(1.12, 1.02, 1.18) : (n == 17 ? vec3(1.08, 0.86, 0.62) : vec3(0.84, 0.94, 1.1));
		return clamp(mix(c, lean * (l * 0.9 + 0.08), 0.45), 0.0, 1.0);
	}
	vec3 r = l < 0.5 ? mix(lo, mid, l * 2.0) : mix(mid, hi, l * 2.0 - 1.0);
	return mix(c, r, n > 3 ? 0.76 : 0.9); // sets keep some of their trim
}
