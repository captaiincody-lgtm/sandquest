// The wild and goblin monsters. They keep their own simple skeleton, separate from characters.js,
// so changing the player's motion never disturbs them. Sheets: 15 columns (idle 4, move 6, attack 4, hurt 1), 8 facings.
// Big monsters use 72 px frames instead of 48 at the same pixel scale.
import { ell, ball, dot, rod, turn, move, rotX, rotY, drawFrame } from './raster.js';
const D = Math.PI / 180;
const MOB = [['idle', 4], ['move', 6], ['attack', 4], ['hurt', 1]];
const STEEL = '#dfe7ec', WOOD = '#8a5a34';

function weapon(type, h, w, side, [T, U] = []) { // h: hand position, w: pitch angle, side: sideways lean
  const v = [Math.sin(side), -Math.cos(w) * Math.cos(side), Math.sin(w) * Math.cos(side)];
  const at = (t) => [h[0] + v[0] * t, h[1] + v[1] * t, h[2] + v[2] * t];
  switch (type) {
    case 'sword': return [...rod(at(-0.1), at(0.08), 0.05, 0.05, WOOD), ball(at(0.12), 0.1, '#e8c15a'), ...rod(at(0.2), at(T && U ? 1.12 : 0.98), U ? 0.11 : 0.075, U ? 0.08 : 0.045, T || STEEL), ...(U ? [ball(at(0.45), 0.15, U), ball(at(1.05), 0.12, T)] : [])];
    case 'daggers': return [ball(at(0.06), 0.075, '#e8c15a'), ...rod(at(0.12), at(U ? 0.66 : 0.52), U ? 0.085 : 0.065, 0.035, T || STEEL), ...(U ? [ball(at(0.06), 0.1, U)] : [])];
    case 'staff': return [...rod(at(-0.55), at(0.72), 0.05, 0.06, U ? '#4b3624' : WOOD), ball(at(0.88), U ? 0.2 : 0.16, T || '#62b4ff'), ...(U ? [ball([at(0.74)[0] - 0.16, ...at(0.8).slice(1)], 0.09, U), ball([at(0.74)[0] + 0.16, ...at(0.8).slice(1)], 0.09, U)] : [])];
    case 'wand': return [...rod(at(0), at(0.42), 0.045, 0.035, U || '#e8d6a0'), ball(at(0.5), U ? 0.13 : 0.09, T || '#d98bff')];
    case 'pistol': return [...rod(at(-0.02), at(0.14), 0.07, 0.07, WOOD), ...rod(at(0.12), at(U ? 0.62 : 0.48), U ? 0.075 : 0.055, U ? 0.1 : 0.055, T || '#8fa0ad'), ...(U ? [ball(at(0.3), 0.1, U)] : [])];
    case 'gloves': return [ball(h, 0.17, '#d2483f')];
    case 'hammer': return [...rod(at(-0.1), at(0.5), 0.045, 0.045, WOOD), ell(at(0.55), [0.12, 0.13, 0.2], '#7d8994')];
  }
  return [];
}

// Works out where every joint is for a pose. `up` places upper-body shapes, `low` places legs.
function rig(p) {
  const arm = (s, a) => { // s: -1 right, 1 left
    const sh = [s * 0.31, 1.06, 0], sp = (a.s || 0) * D, an = a.a * D, l = 0.44;
    return { sh, hand: [sh[0] + s * Math.sin(sp) * l, sh[1] - Math.cos(an) * Math.cos(sp) * l, sh[2] + Math.sin(an) * Math.cos(sp) * l] };
  };
  const cr = p.crouch || 0, leg = (s) => { const a = (s < 0 ? p.legs[0] : p.legs[1]) * D, hip = [s * 0.14, 0.56 - cr, 0], k = Math.max(0, -Math.sin(a)) * 0.16; return { hip, foot: [s * 0.14, Math.max(0.08, 0.56 - cr - Math.cos(a) * 0.46 + k), Math.sin(a) * 0.46] }; };
  const all = (q) => (p.roll ? move(turn(q, rotX(p.roll * D), [0, 0.8, 0]), [0, -0.28, 0]) : q);
  return { p, R: arm(-1, p.armR), L: arm(1, p.armL), legs: [leg(-1), leg(1)], low: (q) => all(q), up: (q) => all(move(turn(turn(q, rotY((p.twist || 0) * D)), rotX((p.lean || 0) * D), [0, 0.6, 0]), [0, (p.y || 0) - cr, 0])) };
}
const HY = 1.46;
function hair(L) { return [ell([0, HY + 0.11, -0.06], [0.36, 0.28, 0.34], L.hair), ell([0, HY - 0.02, -0.14], [0.35, 0.32, 0.25], L.hair)]; }
function body(L, g) {
  const up = [];
  up.push(ell([0, 0.86, 0], [0.29, 0.33, 0.21], L.main), ell([0, 0.62, 0], [0.27, 0.09, 0.2], L.trim));
  for (const a of [g.R, g.L]) up.push(...rod(a.sh, a.hand, 0.11, 0.09, L.main), ball(a.hand, 0.105, L.skin));
  if (L.vest) up.push(ell([0.15, 0.88, 0], [0.17, 0.31, 0.225], L.vest), ell([-0.15, 0.88, 0], [0.17, 0.31, 0.225], L.vest));
  if (L.apron) up.push(ell([0, 0.72, 0.06], [0.26, 0.36, 0.2], L.apron));
  if (L.pauldron) up.push(ball(g.R.sh, 0.16, L.pauldron), ball(g.L.sh, 0.16, L.pauldron));
  if (L.scarf) up.push(ell([0, 1.14, 0], [0.24, 0.1, 0.22], L.scarf));
  up.push(ell([0, HY, 0], [0.33, 0.32, 0.31], L.skin), dot([-0.11, HY - 0.02, 0.31], '#2a1d2b', 1, 2), dot([0.13, HY - 0.02, 0.31], '#2a1d2b', 1, 2));
  if (L.patch) up.push(dot([0.1, HY + 0.02, 0.31], '#2a1d2b', 3, 2));
  up.push(...hair(L)); if (!L.flat) up.push(ball([-0.16, HY + 0.23, 0.18], 0.13, L.hair), ball([0.06, HY + 0.26, 0.2], 0.12, L.hair), ball([0.2, HY + 0.18, 0.16], 0.11, L.hair));
  if (L.band) up.push(ell([0, HY + 0.1, 0], [0.365, 0.045, 0.345], L.band));
  if (L.beard) up.push(ell([0, HY - 0.2, 0.2], [0.24, 0.22, 0.16], L.hair));
  const low = []; for (const q of g.legs) low.push(...rod(q.hip, q.foot, 0.13, 0.1, L.legs), ell([q.foot[0], q.foot[1], q.foot[2] + 0.05], [0.12, 0.1, 0.17], L.boots));
  return [...g.low(low), ...g.up(up)];
}
// Everything worn or held. Each returns shapes for one layer.
const GEAR = {
  hood: (g, a) => g.up([ell([0, HY + 0.08, -0.08], [0.4, 0.37, 0.37], a), ...rod([0, HY + 0.32, -0.22], [0, HY + 0.12, -0.5], 0.15, 0.05, a)]),
  cap: (g, a, b) => g.up([ell([0, HY + 0.14, -0.02], [0.41, 0.33, 0.4], a), ell([0, HY + 0.06, -0.12], [0.4, 0.3, 0.3], a), ell([0, HY + 0.09, 0], [0.425, 0.05, 0.415], b), ball([0, HY + 0.47, -0.02], 0.07, b)]),
  helm: (g, a, b) => g.up([ell([0, HY + 0.13, -0.02], [0.42, 0.37, 0.41], a), ell([0, HY - 0.05, -0.12], [0.41, 0.36, 0.33], a), ell([0, HY + 0.1, 0], [0.435, 0.05, 0.425], b), ...rod([0, HY + 0.47, 0.18], [0, HY + 0.46, -0.3], 0.07, 0.07, b), ...rod([0, HY + 0.1, 0.4], [0, HY - 0.08, 0.36], 0.045, 0.04, b)]),
  crown: (g, a, b) => { const q = []; for (let i = 0; i < 20; i++) { const t = i / 20 * Math.PI * 2, x = Math.sin(t) * 0.36, z = Math.cos(t) * 0.34; q.push(ball([x, HY + 0.24, z], 0.075, b)); if (i % 4 === 0) q.push(...rod([x, HY + 0.28, z], [x * 1.1, HY + 0.58, z * 1.1], 0.08, 0.04, a)); } return g.up(q); },
  necklace: (g, a, b) => g.up([...rod([-0.17, 1.12, 0.12], [0, 0.96, 0.24], 0.035, 0.035, a), ...rod([0.17, 1.12, 0.12], [0, 0.96, 0.24], 0.035, 0.035, a), ball([0, 0.93, 0.26], 0.075, b)]),
  cape: (g, a, b) => { const q = [ell([0, 1.12, -0.06], [0.3, 0.09, 0.22], b)], f = g.p.flow || 0; for (let i = 0; i <= 12; i++) { const t = i / 12; q.push(ell([0, 1.08 - t * (0.92 - f * 0.45), -0.23 - t * (0.1 + f * 0.75) - (g.p.crouch || 0) * t * 0.4], [0.27 + t * 0.13, 0.085, 0.06], i > 10 ? b : a)); } return g.up(q); },
  chest: (g, a, b, metal) => { const q = [ell([0, 0.87, 0], [0.33, 0.35, 0.25], a), ell([0, 0.63, 0], [0.32, 0.08, 0.245], b)]; for (const s of [g.R, g.L]) { const m = s.sh.map((v, i) => v + (s.hand[i] - v) * 0.5); q.push(...rod(s.sh, m, 0.14, 0.13, a), ball(s.sh, metal ? 0.2 : 0.165, metal ? b : a)); } if (metal) q.push(ell([0, 0.95, 0.12], [0.2, 0.16, 0.15], '#d3dde4')); else q.push(...rod([0, 1.08, 0.2], [0, 0.72, 0.25], 0.035, 0.035, b)); return g.up(q); },
  gloves: (g, a, b) => { const q = []; for (const s of [g.R, g.L]) { const m = s.hand.map((v, i) => v + (s.sh[i] - v) * 0.32); q.push(ball(s.hand, 0.135, a), ...rod(s.hand, m, 0.12, 0.135, b)); } return g.up(q); },
  shield: (g, a, b) => { const h = g.L.hand, c = [h[0] + 0.1, h[1] + 0.05, h[2] + 0.06]; return g.up(move(turn([ell([0, 0, 0], [0.31, 0.34, 0.06], a), ell([0, 0, 0.05], [0.1, 0.1, 0.06], b)], rotY(35 * D)), c)); },
  quiver: (g, a, b) => g.up([...rod([0.16, 0.72, -0.27], [-0.14, 1.2, -0.29], 0.1, 0.11, a), ball([-0.18, 1.3, -0.29], 0.075, b), ball([-0.1, 1.31, -0.29], 0.06, b)]),
};
function held(type, g, tint = []) {
  const p = g.p, w = p.w * D, side = -(p.side || 0) * D, h = g.R.hand;
  if (type === 'gloves') return g.up([ball(g.R.hand, tint[0] ? 0.2 : 0.17, tint[0] || '#d2483f'), ball(g.L.hand, tint[0] ? 0.2 : 0.17, tint[0] || '#d2483f'), ...(tint[1] ? [...rod(g.R.hand, [g.R.hand[0], g.R.hand[1], g.R.hand[2] + 0.24], 0.08, 0.03, tint[1]), ...rod(g.L.hand, [g.L.hand[0], g.L.hand[1], g.L.hand[2] + 0.24], 0.08, 0.03, tint[1])] : [])]);
  if (type !== 'bow') return g.up(weapon(type, h, w, side, tint));
  const c = g.L.hand, bend = p.draw || 0, pts = [], up = [];
  for (let i = -5; i <= 5; i++) { const t = i / 5; pts.push([c[0], c[1] + t * 0.62, c[2] + 0.1 - t * t * 0.26]); }
  for (let i = 0; i < 10; i++) up.push(...rod(pts[i], pts[i + 1], tint[0] ? 0.075 : 0.05, tint[0] ? 0.075 : 0.05, tint[0] || WOOD));
  if (tint[1]) up.push(ball(pts[0], 0.1, tint[1]), ball(pts[10], 0.1, tint[1]), ball(c, 0.1, tint[1]));
  const mid = [c[0], c[1], c[2] - 0.14 - bend * 0.4]; up.push(...rod(pts[0], mid, 0.02, 0.02, '#eee'), ...rod(mid, pts[10], 0.02, 0.02, '#eee'));
  if (bend) up.push(...rod(mid, [c[0], c[1], c[2] + 0.3], 0.03, 0.03, '#ffe0a0'));
  return g.up(up);
}
const HOLD = { sword: 112, daggers: 78, bow: 90, staff: 180, wand: 120, gloves: 90, pistol: 80, hammer: 60 };
const A = (ar, w, twist, lean, al, x = {}) => ({ armR: { a: ar[0], s: ar[1] }, armL: { a: al[0], s: al[1] }, w, twist, lean, legs: [-24, 24], ...x });
const SWINGS = {
  sword: { attack: [A([120, 45], 190, -45, -4, [50, 10], { side: 40 }), A([95, 20], 95, 5, 8, [30, 20], { side: 20 }), A([80, -25], 85, 50, 12, [10, 30], { side: -45 }), A([45, 5], 100, 20, 5, [30, 15])],
    heavy: [A([165, 10], 235, -20, -12, [60, 10]), A([175, 5], 205, -10, -6, [50, 10]), A([75, 0], 72, 15, 30, [20, 30]), A([50, 0], 55, 10, 22, [25, 20])] },
  daggers: { attack: [A([60, 40], 90, -40, 5, [80, 10]), A([100, -10], 90, 35, 14, [20, 40]), A([30, 40], 80, -35, 14, [100, -10]), A([40, 20], 80, 0, 6, [40, 20])],
    heavy: [A([20, 60], 60, -10, -10, [20, 60]), A([60, 60], 90, 0, 0, [60, 60], { side: 40 }), A([90, -20], 90, 0, 30, [90, -20], { side: -30 }), A([60, 0], 85, 0, 18, [60, 0])] },
  gloves: { attack: [A([20, 25], 90, -40, 4, [95, 0]), A([95, -8], 90, 40, 16, [50, 10]), A([50, 10], 90, -40, 16, [98, -8]), A([80, 0], 90, 0, 6, [90, 0])],
    heavy: [A([-30, 25], 90, -60, 0, [100, 0]), A([-45, 25], 90, -70, -6, [100, 0]), A([105, -5], 90, 55, 28, [10, 30]), A([90, 0], 90, 30, 14, [40, 20])] },
  bow: { attack: [A([80, -5], 90, 0, 0, [90, 0], { draw: 0.3 }), A([88, 5], 90, 0, -3, [90, 0], { draw: 1 }), A([70, 30], 90, 0, 3, [90, 0]), A([40, 15], 90, 0, 0, [70, 5])],
    heavy: [A([80, 0], 90, 0, -4, [92, 0], { draw: 0.6 }), A([90, 10], 90, 0, -8, [95, 0], { draw: 1.1 }), A([60, 50], 90, 0, 6, [92, 0]), A([40, 20], 90, 0, 0, [80, 0])] },
  staff: { attack: [A([110, 15], 200, -25, -6, [40, 20]), A([90, 0], 130, 15, 8, [80, 10]), A([85, 0], 105, 20, 10, [90, 10]), A([60, 5], 150, 5, 2, [30, 10])],
    heavy: [A([160, 10], 180, 0, -8, [150, 15]), A([170, 5], 180, 0, -10, [165, 10]), A([85, 0], 100, 10, 20, [90, 10]), A([65, 5], 140, 5, 8, [50, 10])] },
  wand: { attack: [A([130, 25], 190, -25, -4, [10, 20]), A([95, 0], 100, 15, 6, [10, 25]), A([85, -5], 80, 25, 8, [10, 25]), A([50, 5], 110, 5, 0, [5, 10])],
    heavy: [A([165, 25], 210, -30, -8, [30, 30]), A([150, 40], 200, -35, -8, [40, 30]), A([90, -10], 90, 30, 16, [20, 30]), A([60, 0], 100, 10, 6, [10, 15])] },
  pistol: { attack: [A([85, 0], 90, 0, 0, [10, 20]), A([92, 0], 92, 0, 4, [10, 20]), A([118, 0], 130, -8, -8, [10, 25]), A([70, 5], 95, 0, 0, [5, 15])],
    heavy: [A([85, 0], 90, 0, 4, [80, -10]), A([90, 0], 90, 0, 8, [85, -10]), A([130, 5], 145, -15, -16, [40, 30]), A([75, 5], 95, 0, 0, [20, 15])] },
};
const RUN = [0, 1, 2, 3, 4, 5].map((i) => Math.sin((i / 6) * Math.PI * 2));
// attack 0-1 wind up, 2 strikes, 3 recovers
function pose(w, anim, f) {
  const rest = { a: 24, s: 12 }, base = { armR: rest, armL: { ...rest }, w: HOLD[w] ?? 90, legs: [-6, 6], twist: 0, lean: 0 };
  if (anim === 'idle') return { ...base, y: [0, -0.02, -0.045, -0.02][f], flow: [0, 0.02, 0.04, 0.02][f] };
  if (anim === 'run') { const s = RUN[f]; return { ...base, legs: [s * 48, -s * 48], armR: { a: 18 - s * 32, s: 14 }, armL: { a: 18 + s * 32, s: 14 }, lean: 12, twist: s * 10, y: Math.abs(s) * 0.08 - 0.03, flow: 0.55 + Math.abs(s) * 0.2 }; }
  if (anim === 'hurt') return { ...base, legs: [-20, 25], armR: { a: 50, s: 45 }, armL: { a: 50, s: 45 }, lean: -20 };
  if (w === 'hammer') return { flow: 0.2, ...[A([150, 5], 205, -14, -8, [40, 10]), A([172, 5], 225, -18, -12, [50, 10]), A([64, 0], 74, 16, 28, [30, 20]), A([58, 0], 70, 10, 18, [30, 15])][f] };
  return { flow: 0.2, ...SWINGS[w].attack[f] };
}

function beast(o, anim, f) {
  let s = 0, y = 0, lean = 0, z = 0, jaw = 0, tail = 0;
  if (anim === 'idle') { y = [0, -0.015, -0.03, -0.015][f]; tail = [0, 10, 0, -10][f]; }
  if (anim === 'move') { s = RUN[f]; y = Math.abs(s) * 0.1; lean = -s * 9; tail = s * 20; }
  if (anim === 'attack') { lean = [14, 18, -20, -4][f]; y = [-0.1, -0.14, 0.18, 0][f]; z = [-0.12, -0.2, 0.3, 0.1][f]; jaw = [0, 0, 1, 0.4][f]; }
  if (anim === 'hurt') { lean = -14; y = 0.05; }
  const P = [], l = o.leg, by = l + o.body[1] * 0.7;
  P.push(ell([0, by, -0.05], [o.body[0], o.body[1], o.body[2]], o.col), ell([0, by - 0.07, 0], [o.body[0] * 0.85, o.body[1] * 0.82, o.body[2] * 0.88], o.belly), ell([0, by + 0.06, o.body[2] * 0.45], [o.body[0] * 1.02, o.body[1] * 0.98, o.body[2] * 0.5], o.col));
  if (o.mane) P.push(ell([0, by + 0.16, 0.05], [0.12, 0.18, 0.42], o.mane));
  const hz = o.body[2] + o.neck, hy = by + o.headUp;
  P.push(...rod([0, by + 0.05, o.body[2] * 0.6], [0, hy, hz], o.body[0] * 0.8, 0.17, o.col), ell([0, hy, hz], o.head, o.col), ...rod([0, hy - 0.06, hz + 0.12], [0, hy - 0.1 , hz + o.snout], 0.13, 0.07, o.col), ball([0, hy - 0.07, hz + o.snout + 0.05], 0.05, '#2a1d2b'));
  if (jaw) P.push(...rod([0, hy - 0.14, hz + 0.1], [0, hy - 0.14 - jaw * 0.12, hz + o.snout - 0.05], 0.08, 0.05, '#b5453f'));
  P.push(dot([-o.head[0] * 0.75, hy + 0.09, hz + o.head[2] * 0.72], o.eye, 1, 2), dot([o.head[0] * 0.75, hy + 0.09, hz + o.head[2] * 0.72], o.eye, 1, 2));
  for (const x of [-1, 1]) {
    if (o.round) P.push(ell([x * 0.33, hy + 0.33, hz - 0.1], [0.15, 0.16, 0.08], o.col), ell([x * 0.33, hy + 0.33, hz - 0.03], [0.09, 0.1, 0.05], o.inner));
    else P.push(...rod([x * 0.13, hy + 0.14, hz - 0.06], [x * 0.17, hy + 0.42, hz - 0.1], 0.1, 0.03, o.col));
    for (const q of [-1, 1]) { const a = s * x * q * 40 * D, top = [x * o.body[0] * 0.62, by - 0.08, q * o.body[2] * 0.62]; P.push(...rod(top, [top[0], Math.max(0.05, by - 0.08 - Math.cos(a) * (by - 0.14)), top[2] + Math.sin(a) * l], o.legR * 1.35, o.legR * 0.85, o.legCol || o.col)); }
  }
  let t = [0, by + 0.05, -o.body[2]];
  for (let i = 0; i < 4; i++) { const n = [t[0] + Math.sin((tail + i * tail) * D) * 0.2, t[1] + o.tailUp * (i < 2 ? -1 : 0.6) * 0.1, t[2] - (o.tailLen ?? 0.2)]; P.push(...rod(t, n, o.tail[0] + (o.tail[1] - o.tail[0]) * i / 4, o.tail[0] + (o.tail[1] - o.tail[0]) * (i + 1) / 4, i > 2 && o.tip ? o.tip : o.tailCol)); t = n; }
  return move(turn(P, rotX(lean * D), [0, l, 0]), [0, y, z]);
}
const WOLF = { col: '#8d95a3', belly: '#d9dce2', leg: 0.5, legR: 0.08, body: [0.25, 0.28, 0.53], neck: 0.12, headUp: 0.28, head: [0.23, 0.22, 0.24], snout: 0.36, eye: '#ffd23d', mane: '#5d6472', tail: [0.1, 0.17], tailUp: 0.7, tailCol: '#7d8593', tip: '#4a505c' };
const DIRE = { col: '#4b4a5e', belly: '#7f7d92', leg: 0.74, legR: 0.12, body: [0.38, 0.42, 0.78], neck: 0.16, headUp: 0.36, head: [0.34, 0.32, 0.34], snout: 0.5, eye: '#ff5136', mane: '#26252f', tail: [0.13, 0.24], tailUp: 0.7, tailCol: '#3f3e50', tip: '#1e1d26' };
const BEAR = { col: '#7a5233', belly: '#94694a', leg: 0.5, legR: 0.17, legCol: '#5f3e26', body: [0.58, 0.6, 0.86], neck: 0.06, headUp: 0.06, head: [0.42, 0.38, 0.38], snout: 0.5, eye: '#1c1322', round: true, inner: '#b58a64', tail: [0.13, 0.1], tailLen: 0.02, tailUp: 0, tailCol: '#7a5233' };
const goblin = (o) => (a, f) => {
  const g = rig(pose(o.arms, a === 'move' ? 'run' : a, f)), L = o.look, ears = [];
  for (const s of [-1, 1]) ears.push(...rod([s * 0.28, HY, -0.02], [s * 0.66, HY + 0.14, -0.1], 0.11, 0.03, L.skin));
  ears.push(ball([0, HY - 0.07, 0.33], 0.07, L.skin), dot([-0.11, HY, 0.33], '#ffe04a', 2, 2), dot([0.12, HY, 0.33], '#ffe04a', 2, 2));
  const q = [...body(L, g), ...g.up(ears), ...o.wear(g), ...(o.arms === 'hammer' ? g.up(mace(g.R.hand, g.p.w * D, o.mace)) : held(o.arms, g, o.tint))], k = o.k;
  return q.map((v) => ({ ...v, c: v.c.map((n) => n * k), A: v.A && v.A.map((n) => n * k) }));
};
function mace(h, w, [len, r, col]) { const at = (t) => [h[0], h[1] - Math.cos(w) * t, h[2] + Math.sin(w) * t], q = [...rod(at(-0.14), at(len), 0.055, 0.055, WOOD), ball(at(len + r * 0.6), r, col)]; for (const s of [-1, 1]) q.push(ball([h[0] + s * r * 0.95, ...at(len + r * 0.6).slice(1)], 0.07, '#efe6cf')); return q; }
const GOB = { skin: '#79b04a', hair: '#79b04a', trim: '#5a3b24', legs: '#5d4a3a', boots: '#4b3624', flat: true };
export const FOES = {
  wolf: { frame: (a, f) => beast(WOLF, a, f) }, direwolf: { size: 72, frame: (a, f) => beast(DIRE, a, f) }, bear: { size: 72, frame: (a, f) => beast(BEAR, a, f) },
  goblin_rogue: { frame: goblin({ k: 0.86, arms: 'daggers', look: { ...GOB, main: '#4a3f5e', scarf: '#9a3d3d' }, wear: (g) => GEAR.hood(g, '#4a3f5e') }) },
  goblin_warrior: { frame: goblin({ k: 0.94, arms: 'sword', tint: ['#c2b8a6'], look: { ...GOB, main: '#8a5534', pauldron: '#8d9298', band: '#c23b32' }, wear: () => [] }) },
  goblin_tank: { frame: goblin({ k: 1.06, arms: 'hammer', mace: [0.5, 0.15, '#6f7780'], look: { ...GOB, skin: '#689a45', hair: '#689a45', main: '#6f7780' }, wear: (g) => [...GEAR.helm(g, '#7e878f', '#5a3b24'), ...GEAR.chest(g, '#7e878f', '#565e66', true), ...GEAR.shield(g, '#6d747c', '#c23b32'), ...GEAR.shield(g, '#8a5a34', '#c23b32').slice(1)] }) },
  goblin_ranger: { frame: goblin({ k: 0.9, arms: 'bow', look: { ...GOB, main: '#7a7a3a', trim: '#4b3624' }, wear: (g) => [...GEAR.cap(g, '#6b5a34', '#c9a25a'), ...GEAR.quiver(g, '#5a3b24', '#e8e0c8')] }) },
  goblin_chieftain: { size: 72, frame: goblin({ k: 1.5, arms: 'hammer', mace: [0.62, 0.2, '#4d545c'], look: { ...GOB, skin: '#5f8f3c', hair: '#5f8f3c', main: '#7a3a2c', trim: '#e8c15a', pauldron: '#efe6cf' }, wear: (g) => [...GEAR.cape(g, '#8c2f2f', '#efe6cf'), ...GEAR.crown(g, '#efe6cf', '#b8862b'), ...GEAR.gloves(g, '#5a3b24', '#b8862b'), ...GEAR.necklace(g, '#5a3b24', '#efe6cf')] }) },
};

export function drawFoes(save) {
  for (const [id, c] of Object.entries(FOES)) {
    const S = c.size || 48, W = 15 * S, img = new Uint8ClampedArray(W * S * 8 * 4); let k = 0;
    for (const [anim, n] of MOB) for (let f = 0; f < n; f++, k++) { const q = c.frame(anim, f); for (let d = 0; d < 8; d++) drawFrame(img, W, k * S, d * S, q, d * Math.PI / 4, false, false, false, S); }
    save('sprites/creatures/' + id, W, S * 8, img);
  }
}
// Named weapons reuse the shape of their type with new colors and a heavier build.
export function reforge(shapes, [main, accent]) {
  const lum = (h) => { const v = parseInt(h.length === 4 ? h.slice(1).replace(/./g, '$&$&') : h.slice(1), 16); return ((v >> 16) * 0.3 + ((v >> 8) & 255) * 0.59 + (v & 255) * 0.11) / 255; };
  return shapes.map((p) => (!p.own || p.dot ? p : { ...p, col: p.col === WOOD ? accent : lum(p.col) > 0.42 ? main : accent, A: p.A.map((v) => v * 1.3) }));
}
