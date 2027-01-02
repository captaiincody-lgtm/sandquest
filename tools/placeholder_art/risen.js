// What gets up when you've been chopping, mining, fishing, picking or digging, and Scorchmaw, the red worm.
// Everything in the KEY color is painted over in the game with the color of the wood, ore, fish or plant (see doll.gdshader).
// Draws assets/sprites/creatures/{ore_golem,treant,tidecrab,bloomkin,mimic,scorchmaw}.png. Run from anywhere: node tools/placeholder_art/risen.js
import { writeFileSync } from 'node:fs';
import { deflateSync, crc32 } from 'node:zlib';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ell, ball, rod, turn, move, rotX, rotY, rotZ, drawFrame } from './raster.js';
const TAU = 2 * Math.PI, S = Math.sin, C = Math.cos, KEY = '#ff28ff', INK = '#261933', IVORY = '#fff1c6', GOLD = '#ffc84a', EYE = '#fff6b0';
// The two-legged ones share a skeleton: [swing of each arm, lean, crouch] for every frame
const ARM = [0.5, 1.3, 2.2, 2.7, -0.2, -0.35, -0.1, 0.1, 0], LEAN = [-.05, -.12, -.2, -.24, .42, .4, .2, .08, 0], DIP = [.04, .08, .05, 0, .3, .28, .16, .06, 0];
function pose(a, f) {
  const t = TAU * f / (a === 'move' ? 10 : 8), hit = a === 'attack', run = a === 'move', down = a === 'spent';
  return { t, hit, run, down, arm: hit ? ARM[f] : down ? .7 : a === 'hurt' ? -.6 : 0, lean: hit ? LEAN[f] : down ? .5 : a === 'hurt' ? -.25 : 0, dip: hit ? DIP[f] : down ? .36 + .03 * f : run ? .05 * C(2 * t) : .03 * S(t), lit: !down };
}
function legs(q, p, w, len, r, col, foot) {
  for (const s of [-1, 1]) {
    const ph = ((p.t + (s < 0 ? Math.PI : 0)) % TAU) / Math.PI, st = p.run ? (ph < 1 ? -C(Math.PI * ph) : 3 - 2 * ph) * .42 : 0, up = p.run ? Math.max(0, S(Math.PI * ph)) * .26 : 0;
    q.push(...rod([s * w, len - p.dip * .8, 0], [s * (w + .08), .2 + up, st + (p.down ? .3 : 0)], r, r * .9, col), ell([s * (w + .08), .13 + up, st + .1 + (p.down ? .3 : 0)], [r * 1.25, .15, r * 1.5], foot));
  }
}
function golem(a, f) {
  const p = pose(a, f), ST = '#7c748c', DK = '#5c5570', LT = '#9a92a8', b = [], q = [];
  legs(q, p, .38, .85, .25, DK, ST);
  b.push(ell([0, 1.0, 0], [.55, .4, .45], DK), ell([0, 1.5, 0], [.82, .58, .58], ST), ell([-.3, 1.72, .18], [.42, .34, .38], LT), ell([.36, 1.3, .22], [.36, .3, .32], LT));
  b.push(ell([0, 2.12, .2], [.36, .32, .34], ST), ell([0, 2.3, .14], [.4, .16, .34], DK)); // head under a heavy brow
  if (p.lit) for (const s of [-1, 1]) b.push(ell([s * .15, 2.12, .5], [.075, .06, .06], EYE)); else for (const s of [-1, 1]) b.push(ell([s * .15, 2.1, .52], [.08, .025, .04], INK));
  for (const [x, y, z, h, r, tx, tz] of [[-.5, 1.95, -.2, .75, .17, -.35, -.3], [.48, 1.95, -.22, .62, .15, .35, -.3], [0, 2.05, -.36, .85, .19, 0, -.45], [-.25, 1.45, .5, .3, .15, -.1, .5], [.3, 1.62, .48, .26, .12, .2, .5], [.02, 1.18, .46, .22, .11, 0, .5]]) b.push(...rod([x, y, z], [x + tx * h, y + h * .8, z + tz * h], r, .03, KEY));
  for (const s of [-1, 1]) {
    const sw = p.run ? S(p.t) * s * .6 : p.arm + (p.hit ? 0 : .05 * S(p.t)), sh = [s * .82, 1.78, .05], el = [s * 1.1, 1.78 - .55 * C(sw), .05 + .55 * S(sw)], ha = [s * 1.05, el[1] - .5 * C(sw * 1.15), el[2] + .5 * S(sw * 1.15) + .1];
    b.push(ell(sh, [.34, .34, .34], LT), ...rod(sh, el, .2, .19, DK), ...rod(el, ha, .22, .28, ST), ell(ha, [.35, .32, .35], ST), ...rod([ha[0] + s * .16, ha[1] + .05, ha[2]], [ha[0] + s * .44, ha[1] + .24, ha[2]], .12, .02, KEY));
  }
  return [...q, ...move(turn(b, rotX(p.lean), [0, .9, 0]), [0, -p.dip, 0])];
}
function treant(a, f) {
  const p = pose(a, f), B = '#7a5238', D = '#573826', L = '#9a6d48', b = [], q = [];
  for (let i = 0; i < 6; i++) { const r = i * TAU / 6 + .5, w = p.run ? .14 * S(p.t + i * 2) : 0; q.push(...rod([S(r) * .2, .55 - p.dip * .5, C(r) * .2], [S(r) * (.62 + w), .06 + Math.max(0, w), C(r) * (.62 + w)], .17, .05, i % 2 ? D : B)); }
  b.push(...rod([0, .5, 0], [0, 1.75, 0], .42, .34, B), ...rod([-.2, .6, .25], [-.15, 1.7, .22], .1, .08, L), ...rod([.24, .6, .2], [.2, 1.6, .2], .09, .07, D));
  if (p.lit) for (const s of [-1, 1]) b.push(ell([s * .15, 1.5, .35], [.1, .13, .06], INK), ball([s * .15, 1.5, .4], .05, EYE)); else for (const s of [-1, 1]) b.push(ell([s * .15, 1.48, .37], [.1, .03, .05], INK));
  b.push(ell([0, 1.16, .39], [.17, p.hit && f > 3 && f < 6 ? .16 : .06, .06], INK), ...rod([0, 1.4, .36], [0, 1.27, .5], .06, .03, L));
  for (let i = 0; i < 8; i++) { const r = i * TAU / 8 + .2, w = .03 * S(p.t + i); b.push(ell([S(r) * .62, 2.15 + w + .12 * (i % 2), C(r) * .55 - .06], [.42, .36, .4], KEY)); }
  b.push(ell([0, 2.52, -.05], [.62, .44, .58], KEY), ell([.2, 2.84, 0], [.36, .28, .34], KEY));
  for (const s of [-1, 1]) {
    const sw = p.run ? S(p.t) * s * .5 : p.arm + .06 * S(p.t), sh = [s * .36, 1.62, .05], el = [s * .88, 1.7 - .35 * C(sw), .05 + .5 * S(sw)], ha = [s * 1.02, el[1] - .6 * C(sw), el[2] + .6 * S(sw) + .06];
    b.push(...rod(sh, el, .15, .12, B), ...rod(el, ha, .12, .1, D)); for (let j = -1; j <= 1; j++) b.push(...rod(ha, [ha[0] + j * .17, ha[1] - .28 * C(sw), ha[2] + .28 * S(sw) + .08], .06, .02, L)); b.push(ell([el[0], el[1] + .12, el[2]], [.24, .2, .22], KEY));
  }
  return [...q, ...move(turn(b, rotX(p.lean * .8), [0, .5, 0]), [0, -p.dip * .6, 0])];
}
function crab(a, f) {
  const p = pose(a, f), SH = KEY, W = '#dff4ff', D = '#3f5f86', J = '#5f86b4', b = [], q = [], y = .72 - p.dip * .6;
  for (const s of [-1, 1]) for (let i = 0; i < 3; i++) { const z = .35 - i * .38, w = p.run ? .16 * S(p.t + i * 2 + s) : 0, k = [s * (1.0 + .05 * i), y + .22, z + w]; q.push(...rod([s * .5, y, z], k, .12, .1, J), ...rod(k, [s * (1.32 + .06 * i), .05 + Math.max(0, w), z + w * 1.6], .1, .03, D)); }
  b.push(ell([0, y + .1, -.05], [.86, .5, .66], SH), ell([0, y - .06, .1], [.74, .32, .6], W), ell([0, y + .42, -.1], [.56, .3, .44], SH));
  for (const [x, z, r] of [[-.34, -.1, .13], [.3, .1, .11], [.05, -.34, .14], [.46, -.25, .09], [-.1, .2, .08]]) b.push(ell([x, y + .6 - Math.abs(x) * .3, z], [r, r * .8, r], W)); // barnacles
  for (const s of [-1, 1]) {
    b.push(...rod([s * .2, y + .25, .5], [s * .25, y + .56 - (p.down ? .22 : 0), .62], .06, .05, J)); if (p.lit) b.push(ball([s * .25, y + .6, .64], .11, IVORY), ball([s * .25, y + .61, .73], .055, INK)); else b.push(ball([s * .25, y + .36, .64], .1, D));
    const up = p.hit ? [.3, .7, 1.1, 1.25, -.1, -.1, .05, .1, 0][f] : p.down ? -.45 : .12 + .05 * S(p.t + s), fw = p.hit ? [0, 0, -.1, -.1, .62, .55, .3, .1, 0][f] : 0, el = [s * 1.02, y + .2 + up * .4, .5], c = [s * .8, y + .3 + up, .92 + fw], gape = p.hit && f < 4 ? .2 : .08;
    b.push(...rod([s * .66, y + .05, .32], el, .15, .15, J), ...rod(el, c, .15, .2, J), ell(c, [.3, .25, .3], SH), ...rod([c[0] - s * .05, c[1] + .1 + gape, c[2] + .15], [c[0] - s * .18, c[1] + .1 + gape * 1.4, c[2] + .58], .15, .04, SH), ...rod([c[0], c[1] - .12 - gape * .4, c[2] + .15], [c[0] - s * .12, c[1] - .08 - gape * .6, c[2] + .52], .11, .03, W));
  }
  return [...q, ...turn(b, rotX(p.lean * .35), [0, y, 0])];
}
function bloom(a, f) {
  const p = pose(a, f), G = '#4f8f46', D = '#356a3a', L = '#82c25c', b = [], q = [], hit = p.hit, back = hit ? [-.1, -.25, -.4, -.45, .75, .7, .35, .1, 0][f] : p.down ? .8 : a === 'hurt' ? -.4 : .08 * S(p.t), tall = 1.55 - p.dip * .9;
  for (let i = 0; i < 6; i++) { const r = i * TAU / 6, w = p.run ? .16 * S(p.t + i * 2) : .03 * S(p.t + i); q.push(...rod([S(r) * .15, .3, C(r) * .15], [S(r) * .5, .28 + w * .5, C(r) * .5], .13, .1, D), ...rod([S(r) * .5, .28 + w * .5, C(r) * .5], [S(r) * (.9 + w), .05, C(r) * (.9 + w)], .1, .03, G)); }
  q.push(ell([0, .36, 0], [.36, .28, .36], D));
  const head = [0, .4 + tall * C(back * .6), .1 + tall * S(back * .6)]; q.push(...rod([0, .4, 0], [0, .4 + tall * .55, back * .25], .17, .14, G), ...rod([0, .4 + tall * .55, back * .25], head, .14, .15, L));
  for (const s of [-1, 1]) { const sw = p.run ? S(p.t) * s * .4 : p.arm * .8 + .08 * S(p.t + s), m = [s * .55, 1.15 - p.dip + .2 * S(sw), .15 + .3 * S(sw)], e = [s * .95, m[1] + .35 * C(sw) * (hit ? 1 : .4), m[2] + .55 * S(sw)]; q.push(...rod([s * .12, 1.0 - p.dip * .6, .05], m, .09, .09, G), ...rod(m, e, .09, .05, L), ell(e, [.26, .09, .2], L), ell([e[0] + s * .12, e[1] + .04, e[2] + .08], [.18, .06, .14], G)); }
  const open = p.down ? .35 : hit && f < 4 ? .6 : 1; // petals round a face
  for (let k = 0; k < 2; k++) for (let i = 0; i < 8; i++) { const r = i * TAU / 8 + k * .39, R = (k ? .48 : .66) * open + .1; b.push(ell([S(r) * R, C(r) * R, -.06 + k * .1 + (1 - open) * .5], [.25, .25, .1 + (1 - open) * .3], KEY)); }
  b.push(ell([0, 0, .16], [.4, .4, .22], '#f2c14e'), ell([0, 0, .24], [.32, .32, .18], '#8a5a2e'));
  if (p.lit) for (const s of [-1, 1]) b.push(ball([s * .13, .08, .41], .075, EYE)); else for (const s of [-1, 1]) b.push(ell([s * .13, .05, .41], [.08, .025, .04], INK));
  b.push(ell([0, -.14, .4], [.17, hit && f > 3 && f < 6 ? .13 : .05, .05], INK));
  return [...q, ...move(turn(b, rotX(-.15 + back * .9), [0, 0, 0]), head)];
}
function mimic(a, f) {
  const p = pose(a, f), W = '#8d5a36', D = '#633c28', E = '#7d5638', M = '#9a6d48', b = [], q = [], hop = p.run ? Math.max(0, S(p.t)) * .45 : p.hit ? [0, .02, .1, .2, .25, .05, 0, 0, 0][f] : 0, gape = p.hit ? [.3, .6, .95, 1.15, .1, .15, .5, .4, .3][f] : p.down ? .05 : a === 'hurt' ? .8 : .32 + .08 * S(p.t);
  for (let i = 0; i < 9; i++) { const r = i * TAU / 9 + f * .1; q.push(ell([S(r) * .95, .08, C(r) * .8], [.34, .2 + .05 * (i % 3), .32], i % 2 ? E : M)); }
  for (let x = -4; x <= 4; x++) for (const [y, c] of [[.25, D], [.5, W], [.75, W]]) b.push(ell([x * .18, y, 0], [.14, .17, .52], c));
  for (const x of [-.55, .55]) for (const y of [.25, .5, .78]) b.push(ell([x, y, .02], [.1, .17, .56], KEY)); // iron bands in the color of the ground's flag
  b.push(ell([0, .8, .08], [.68, .1, .42], INK), ell([0, .86, .32], [.34, .06, .3], '#d2546a'));
  for (let i = -3; i <= 3; i++) b.push(...rod([i * .2, .88, .5], [i * .2, 1.07, .52], .06, .012, IVORY));
  const lid = []; for (let x = -4; x <= 4; x++) for (const [y, r] of [[1.0, .5], [1.18, .4]]) lid.push(ell([x * .18, y, 0], [.14, .15, r], W));
  for (const x of [-.55, .55]) lid.push(ell([x, 1.12, .02], [.1, .22, .54], KEY)); lid.push(ell([0, 1.06, .5], [.13, .17, .1], GOLD), ell([0, 1.03, .6], [.045, .08, .04], INK));
  for (let i = -3; i <= 3; i++) lid.push(...rod([i * .2 + .1, .94, .48], [i * .2 + .1, .76, .5], .055, .012, IVORY));
  if (p.lit) for (const s of [-1, 1]) lid.push(ball([s * .3, 1.3, .32], .12, IVORY), ball([s * .3, 1.31, .42], .06, INK));
  b.push(...turn(lid, rotX(-gape), [0, .92, -.48]));
  for (const s of [-1, 1]) { const sw = p.arm * .7 + .1 * S(p.t + s), e = [s * 1.12, .72 + .3 * S(sw), .2 + .35 * S(sw)], h = [s * 1.15, e[1] - .2 + .5 * Math.max(0, S(sw)), e[2] + .42]; b.push(...rod([s * .72, .5, 0], e, .16, .16, E), ...rod(e, h, .17, .24, M)); for (let j = -1; j <= 1; j++) b.push(...rod(h, [h[0] + j * .13, h[1] - .05, h[2] + .32], .07, .02, IVORY)); }
  return [...q, ...move(turn(b, rotX(p.lean * .6), [0, .2, -.3]), [0, hop - p.dip * .35, 0])];
}
// Scorchmaw: a worm the color of hot iron, with horns like a bull's and a furnace down its throat
function maw(a, f) {
  const R1 = '#c02a2c', R2 = '#8a1826', PL = '#3c2030', BEL = '#f08a3c', FI = '#ffb02e', HOT = '#fff0a0', sand = '#ecc98a', q = [], dirt = (r, h, n, t) => { for (let i = 0; i < n; i++) { const k = i / n * TAU + t; q.push(ell([S(k) * r, .06 + h * .3 * (i % 3), C(k) * r], [.36, .14 + h * .35, .36], i % 3 ? sand : i % 2 ? '#d9ac6c' : '#7a4a30')); } };
  if (a === 'move' || (a === 'attack' && f < 4)) {
    const bulge = a === 'move' ? .42 + .1 * S(f / 10 * TAU) : [.26, .42, .6, .8][f];
    for (let i = 0; i < 6; i++) { const w = a === 'move' ? .95 - i * .13 : 1.2 - i * .2; q.push(ell([a === 'move' ? .12 * S(f / 10 * TAU + i) : 0, 0, a === 'move' ? .7 - i * .46 : 0], [w, bulge * (1 - i * .12), w], i % 2 ? sand : '#c98a54')); }
    if (a === 'move') for (const s of [-1, 1]) q.push(...rod([s * .42, .28, .85], [s * .7, .66, .55], .15, .1, PL), ...rod([s * .7, .66, .55], [s * .62, 1.0, .2], .1, .02, IVORY)); // the horns ride above the sand
    else { dirt(1.1 + f * .1, .16 + f * .12, 12, f); for (let i = 0; i < 6; i++) { const r = i * 1.05 + f; q.push(...rod([S(r) * .2, bulge, C(r) * .2], [S(r) * .95, bulge * .4, C(r) * .95], .07, .05, FI)); } }
    return q;
  }
  const up = a === 'attack' ? [0, 0, 0, 0, 3.5, 3.55, 3.0, 2.85, 1.6][f] : a === 'hurt' ? 2.4 : 2.6 + .1 * S(f / 8 * TAU), t = a === 'attack' ? f * 1.2 : f / 8 * TAU, sway = a === 'attack' ? (f < 6 ? .05 : .3) : a === 'hurt' ? .5 : .2, curl = a === 'attack' ? [0, 0, 0, 0, .1, .6, .8, .85, .8][f] : a === 'hurt' ? -.6 : .75;
  dirt(.98, a === 'attack' && f < 6 ? .55 : .14, 13, t * .2); let last; const n = 13;
  for (let i = 0; i <= n; i++) {
    const u = i / n, p = [S(t + u * 2.6) * sway * u, up * u - Math.max(0, u - .62) * curl * 1.4, curl * u * u * 1.35], r = .74 - .17 * u + (i % 2 ? .05 : 0);
    q.push(ell(p, [r, .25, r], i % 2 ? R2 : R1), ell([p[0], p[1], p[2] + r * .34], [r * .7, .2, r * .76], i % 2 ? BEL : '#c8582c'));
    if (i % 2) for (const s of [-1, 1]) q.push(...rod([p[0] + s * r * .75, p[1], p[2] - .1], [p[0] + s * (r + .36), p[1] + .24, p[2] - .26], .12, .015, PL)); if (i % 2 === 0) q.push(...rod([p[0], p[1], p[2] - r * .85], [p[0], p[1] + .24, p[2] - r - .34], .12, .015, PL));
    last = p;
  }
  const open = a === 'attack' ? (f < 6 ? 1 : .8) : a === 'hurt' ? .8 : .5 + .1 * S(t), tilt = a === 'attack' && f === 4 ? -1.2 : -.2 - .3 * (1 - curl), h = [];
  h.push(ell([0, 0, .06], [.66, .62, .4], R1), ell([0, .22, .02], [.6, .44, .4], R2), ell([0, 0, .36], [.5 * (.6 + open * .4), .48 * (.6 + open * .4), .16], '#5a1020'), ell([0, 0, .45], [.34 * open + .06, .34 * open + .06, .09], FI), ell([0, 0, .5], [.19 * open + .03, .19 * open + .03, .08], HOT));
  for (let i = 0; i < 10; i++) { const r = i / 10 * TAU, R = .54; h.push(...rod([S(r) * R, C(r) * R, .3], [S(r) * R * (.9 - open * .28), C(r) * R * (.9 - open * .28), .66 + open * .05], .1, .015, IVORY)); }
  for (const s of [-1, 1]) { h.push(ball([s * .42, .42, .26], .1, '#ffe14a'), ball([s * .43, .43, .34], .045, INK)); h.push(...rod([s * .46, .36, -.02], [s * .98, .62, -.02], .19, .15, PL), ...rod([s * .98, .62, -.02], [s * 1.18, 1.08, .18], .15, .09, '#8a6a5a'), ...rod([s * 1.18, 1.08, .18], [s * 1.02, 1.5, .46], .09, .015, IVORY)); }
  return [...q, ...move(turn(h, rotX(tilt)), [last[0], last[1] + .12, last[2] + .14])];
}
function sheet(name, fn, CELL, cols) {
  const W = cols.reduce((n, c) => n + c[1], 0) * CELL, HT = CELL * 8, img = new Uint8ClampedArray(W * HT * 4); let k = 0;
  for (const [anim, count] of cols) for (let f = 0; f < count; f++, k++) { const q = fn(anim, f); for (let d = 0; d < 8; d++) drawFrame(img, W, k * CELL, d * CELL, q, d * Math.PI / 4, false, false, false, CELL, 24); }
  const raw = Buffer.alloc((W * 4 + 1) * HT); for (let y = 0; y < HT; y++) Buffer.from(img.buffer, y * W * 4, W * 4).copy(raw, y * (W * 4 + 1) + 1);
  const chunk = (n, d) => { const b = Buffer.concat([Buffer.from(n), d]), o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE(crc32(b) >>> 0, b.length + 4); return o; }, head = Buffer.alloc(13); head.writeUInt32BE(W); head.writeUInt32BE(HT, 4); head[8] = 8; head[9] = 6;
  writeFileSync(join(dirname(fileURLToPath(import.meta.url)), `../../assets/sprites/creatures/${name}.png`), Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
}
const COLS = [['idle', 8], ['move', 10], ['attack', 9], ['hurt', 2]], DOWN = [...COLS, ['spent', 2]];
for (const [n, fn] of [['ore_golem', golem], ['treant', treant], ['tidecrab', crab], ['bloomkin', bloom], ['mimic', mimic]]) sheet(n, fn, 112, DOWN);
sheet('scorchmaw', maw, 176, COLS);
