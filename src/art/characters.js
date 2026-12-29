import { ell, ball, dot, rod, turn, move, rotX, rotY, rotZ } from './raster.js';
const D = Math.PI / 180;

// Column layout of each sprite sheet. Rows are the 8 facings:
// 0 toward camera, 1 down-right, 2 right, 3 up-right, 4 away, 5 up-left, 6 left, 7 down-left.
const layout = (list) => { let c = 0; const o = { cols: 0 }; for (const [k, n, fps] of list) { o[k] = { from: c, n, fps }; c += n; } o.cols = c; return o; };
export const HUMAN = layout([['idle', 4, 4], ['run', 6, 11], ['attack', 4, 0], ['heavy', 4, 0], ['roll', 4, 0], ['jump', 1, 1], ['hurt', 1, 1]]);
export const MOB = layout([['idle', 4, 4], ['move', 6, 10], ['attack', 4, 0], ['hurt', 1, 1]]);
export const NPC = layout([['idle', 4, 3], ['work', 4, 4]]);

const LOOKS = {
  fighter: { skin: '#f0bd94', hair: '#7a4326', main: '#d2483f', trim: '#e8c15a', legs: '#4a4552', boots: '#6e4524', pauldron: '#b4c0ca', band: '#e8c15a' },
  ranger: { skin: '#e8b088', hair: '#c98f45', main: '#5b9c46', trim: '#8a5a34', legs: '#7c5c3e', boots: '#5a3b24', hood: true, quiver: true },
  thief: { skin: '#f0c4a0', hair: '#ded6ea', main: '#6d4896', trim: '#d2483f', legs: '#302a3c', boots: '#241f2e', scarf: '#d2483f' },
  magician: { skin: '#f4ceac', hair: '#f0dc9a', main: '#4468c9', trim: '#e8c15a', legs: '#33488c', boots: '#4b3a60', robe: true, wizard: true },
  pirate: { skin: '#d69a6c', hair: '#2f2530', main: '#f1e6d2', trim: '#c78a2c', legs: '#4a3f63', boots: '#4b2f1f', bandana: '#c93b3b', vest: '#7a4a1e', patch: true },
  blacksmith: { skin: '#c98d64', hair: '#8d8a88', main: '#a4552f', trim: '#5a3b24', legs: '#4d4a55', boots: '#33261f', beard: true, apron: '#6b4a34', big: 1.12 },
};
const STEEL = '#dfe7ec', WOOD = '#8a5a34';

function weapon(type, h, w, side) { // h: hand position, w: pitch angle, side: sideways lean
  const v = [Math.sin(side), -Math.cos(w) * Math.cos(side), Math.sin(w) * Math.cos(side)];
  const at = (t) => [h[0] + v[0] * t, h[1] + v[1] * t, h[2] + v[2] * t];
  switch (type) {
    case 'sword': return [...rod(at(-0.1), at(0.08), 0.05, 0.05, WOOD), ball(at(0.12), 0.1, '#e8c15a'), ...rod(at(0.2), at(0.98), 0.075, 0.045, STEEL)];
    case 'daggers': return [ball(at(0.06), 0.075, '#e8c15a'), ...rod(at(0.12), at(0.52), 0.065, 0.035, STEEL)];
    case 'staff': return [...rod(at(-0.55), at(0.72), 0.05, 0.06, WOOD), ball(at(0.88), 0.16, '#62b4ff')];
    case 'wand': return [...rod(at(0), at(0.42), 0.045, 0.035, '#e8d6a0'), ball(at(0.5), 0.09, '#d98bff')];
    case 'pistol': return [...rod(at(-0.02), at(0.14), 0.07, 0.07, WOOD), ...rod(at(0.12), at(0.48), 0.055, 0.055, '#8fa0ad')];
    case 'gloves': return [ball(h, 0.17, '#d2483f')];
    case 'hammer': return [...rod(at(-0.1), at(0.5), 0.045, 0.045, WOOD), ell(at(0.55), [0.12, 0.13, 0.2], '#7d8994')];
  }
  return [];
}

function human(L, p, wtype) {
  const H = p.armR, arm = (s, a) => { // s: -1 right, 1 left
    const sh = [s * 0.31, 1.06, 0], sp = (a.s || 0) * D, an = a.a * D, l = 0.44;
    const hand = [sh[0] + s * Math.sin(sp) * l, sh[1] - Math.cos(an) * Math.cos(sp) * l, sh[2] + Math.sin(an) * Math.cos(sp) * l];
    return { hand, prims: [...rod(sh, hand, 0.11, 0.09, L.main), ball(hand, 0.105, L.skin)], sh };
  };
  const R = arm(-1, H), Lf = arm(1, p.armL), up = [];
  up.push(ell([0, 0.86, 0], [0.29, 0.33, 0.21], L.main), ell([0, 0.62, 0], [0.27, 0.09, 0.2], L.trim), ...R.prims, ...Lf.prims);
  if (L.vest) up.push(ell([0.15, 0.88, 0], [0.17, 0.31, 0.225], L.vest), ell([-0.15, 0.88, 0], [0.17, 0.31, 0.225], L.vest));
  if (L.apron) up.push(ell([0, 0.72, 0.06], [0.26, 0.36, 0.2], L.apron));
  if (L.pauldron) up.push(ball(R.sh, 0.16, L.pauldron), ball(Lf.sh, 0.16, L.pauldron));
  if (L.scarf) up.push(ell([0, 1.14, 0], [0.24, 0.1, 0.22], L.scarf), ...rod([0.08, 1.12, -0.2], [0.14, 0.8, -0.36], 0.08, 0.05, L.scarf));
  if (L.quiver) up.push(...rod([0.16, 0.72, -0.24], [-0.14, 1.2, -0.26], 0.1, 0.11, WOOD), ball([-0.18, 1.3, -0.26], 0.07, '#eee'));
  // head
  const hy = 1.46;
  up.push(ell([0, hy, 0], [0.33, 0.32, 0.31], L.skin), dot([-0.11, hy - 0.02, 0.31], '#2a1d2b', 1, 2), dot([0.13, hy - 0.02, 0.31], '#2a1d2b', 1, 2));
  if (L.patch) up.push(dot([0.1, hy + 0.02, 0.31], '#2a1d2b', 3, 2));
  if (L.hood) up.push(ell([0, hy + 0.07, -0.07], [0.37, 0.35, 0.34], L.main), ...rod([0, hy + 0.3, -0.22], [0, hy + 0.12, -0.46], 0.14, 0.05, L.main), ell([0, hy + 0.2, 0.17], [0.23, 0.1, 0.15], L.hair));
  else {
    up.push(ell([0, hy + 0.11, -0.06], [0.36, 0.28, 0.34], L.hair), ell([0, hy - 0.02, -0.14], [0.35, 0.32, 0.25], L.hair));
    if (!L.wizard && !L.bandana) up.push(ball([-0.16, hy + 0.23, 0.18], 0.13, L.hair), ball([0.06, hy + 0.26, 0.2], 0.12, L.hair), ball([0.2, hy + 0.18, 0.16], 0.11, L.hair));
  }
  if (L.band) up.push(ell([0, hy + 0.1, 0], [0.365, 0.045, 0.345], L.band));
  if (L.bandana) up.push(ell([0, hy + 0.17, 0], [0.365, 0.22, 0.345], L.bandana), ball([0.1, hy + 0.06, -0.36], 0.09, L.bandana), ...rod([0.12, hy + 0.04, -0.38], [0.2, hy - 0.16, -0.44], 0.06, 0.04, L.bandana));
  if (L.wizard) up.push(ell([0, hy + 0.2, 0], [0.56, 0.06, 0.52], L.main), ell([0, hy + 0.27, 0], [0.35, 0.08, 0.33], L.trim), ...rod([0, hy + 0.3, 0], [0.06, hy + 0.78, -0.16], 0.31, 0.05, L.main));
  if (L.beard) up.push(ell([0, hy - 0.2, 0.2], [0.24, 0.22, 0.16], L.hair));
  // weapons
  const w = p.w * D, side = (p.side || 0) * D;
  if (wtype === 'bow') {
    const c = Lf.hand, bend = p.draw || 0, pts = [];
    for (let i = -5; i <= 5; i++) { const t = i / 5; pts.push([c[0], c[1] + t * 0.62, c[2] + 0.1 - t * t * 0.26]); }
    for (let i = 0; i < 10; i++) up.push(...rod(pts[i], pts[i + 1], 0.05, 0.05, WOOD));
    const mid = [c[0], c[1], c[2] - 0.14 - bend * 0.4];
    up.push(...rod(pts[0], mid, 0.02, 0.02, '#eee'), ...rod(mid, pts[10], 0.02, 0.02, '#eee'));
    if (bend) up.push(...rod(mid, [c[0], c[1], c[2] + 0.3], 0.03, 0.03, '#ffe0a0'));
  } else {
    up.push(...weapon(wtype, R.hand, w, -side));
    if (wtype === 'daggers' || wtype === 'gloves') up.push(...weapon(wtype, Lf.hand, (p.w2 ?? p.w) * D, side));
    if (wtype === 'sword') { const c = [Lf.hand[0] + 0.1, Lf.hand[1] + 0.05, Lf.hand[2] + 0.06], r = rotY(35 * D); up.push(...turn([ell([0, 0, 0], [0.3, 0.33, 0.06], '#a9713f'), ell([0, 0, 0.05], [0.1, 0.1, 0.06], '#b4c0ca')], r).map((q) => move([q], c)[0])); }
  }
  const lean = turn(turn(up, rotY((p.twist || 0) * D)), rotX((p.lean || 0) * D), [0, 0.6, 0]);
  const legs = [];
  if (L.robe) { legs.push(ell([0, 0.42, 0], [0.3, 0.38, 0.25], L.main), ell([0, 0.17, 0], [0.34, 0.16, 0.29], L.main), ell([0, 0.06, 0], [0.35, 0.05, 0.3], L.trim)); }
  for (const s of [-1, 1]) {
    const a = (s < 0 ? p.legs[0] : p.legs[1]) * D, hip = [s * 0.14, 0.56, 0], k = Math.max(0, -Math.sin(a)) * 0.16;
    const foot = [s * 0.14, 0.56 - Math.cos(a) * 0.46 + k, Math.sin(a) * 0.46];
    if (!L.robe) legs.push(...rod(hip, foot, 0.13, 0.1, L.legs));
    legs.push(ell([foot[0], Math.max(0.08, foot[1]), foot[2] + 0.05], [0.12, 0.1, 0.17], L.boots));
  }
  let all = [...legs, ...move(lean, [0, p.y || 0, 0])];
  if (p.roll) all = move(turn(all, rotX(p.roll * D), [0, 0.8, 0]), [0, -0.28, 0]);
  if (L.big) all = all.map((q) => ({ ...q, c: q.c.map((v) => v * L.big), A: q.A && q.A.map((v) => v * L.big) }));
  return all;
}

const REST = {
  sword: { armR: { a: 22, s: 12 }, armL: { a: 38, s: 10 }, w: 112 }, daggers: { armR: { a: 30, s: 14 }, armL: { a: 30, s: 14 }, w: 78 },
  bow: { armR: { a: 8, s: 10 }, armL: { a: 42, s: 12 }, w: 90 }, staff: { armR: { a: 48, s: 12 }, armL: { a: 4, s: 10 }, w: 180 },
  wand: { armR: { a: 38, s: 12 }, armL: { a: 4, s: 10 }, w: 120 }, gloves: { armR: { a: 78, s: 0 }, armL: { a: 92, s: 0 }, w: 90 },
  pistol: { armR: { a: 28, s: 12 }, armL: { a: 0, s: 10 }, w: 80 }, hammer: { armR: { a: 20, s: 12 }, armL: { a: 0, s: 12 }, w: 60 },
};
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

function pose(w, anim, f) {
  const r = REST[w], base = { ...r, legs: [-6, 6], twist: 0, lean: 0 };
  if (anim === 'idle') return { ...base, y: [0, -0.02, -0.045, -0.02][f] };
  if (anim === 'run') { const s = RUN[f]; return { ...base, legs: [s * 48, -s * 48], armR: { a: r.armR.a * 0.6 - s * 30, s: 14 }, armL: { a: r.armL.a * 0.6 + s * 30, s: 14 }, lean: 12, twist: s * 10, y: Math.abs(s) * 0.08 - 0.03 }; }
  if (anim === 'roll') return { ...base, legs: [75, 60], armR: { a: 80, s: 0 }, armL: { a: 80, s: 0 }, lean: 50, roll: [25, 115, 205, 295][f], y: -0.12 };
  if (anim === 'jump') return { ...base, legs: [40, -35], armR: { a: r.armR.a + 40, s: 40 }, armL: { a: r.armL.a + 30, s: 45 }, lean: 6 };
  if (anim === 'hurt') return { ...base, legs: [-20, 25], armR: { a: 50, s: 45 }, armL: { a: 50, s: 45 }, lean: -20 };
  if (anim === 'work') return [A([150, 5], 200, -10, -4, [70, 0]), A([165, 5], 215, -10, -6, [70, 0]), A([62, 0], 78, 10, 20, [70, 0]), A([70, 0], 90, 5, 16, [70, 0])][f];
  return SWINGS[w][anim][f];
}

function slime(anim, f) {
  let sq = 1, y = 0, z = 0;
  if (anim === 'idle') sq = [1, 0.94, 0.88, 0.94][f];
  if (anim === 'move') { sq = [0.72, 1.18, 1.12, 1.02, 1.1, 0.8][f]; y = [0, 0.12, 0.38, 0.45, 0.25, 0][f]; }
  if (anim === 'attack') { sq = [0.62, 0.58, 1.1, 0.8][f]; z = [-0.1, -0.15, 0.4, 0.15][f]; y = [0, 0, 0.2, 0][f]; }
  if (anim === 'hurt') sq = 0.7;
  const w = 0.6 / Math.sqrt(sq), h = 0.52 * sq, cy = h * 0.82 + y, eye = (x) => { const ey = cy + h * 0.18; return [x, ey, z + w * 0.95]; };
  return [ell([0, cy, z], [w, h, w], '#7ee06a'), ell([0, Math.max(0.08, cy - h * 0.7), z], [w * 0.92, h * 0.28, w * 0.92], '#5cc152'),
    ell([-0.17, cy + h * 0.62, z + 0.12], [0.16, 0.08, 0.12], '#d8ffc9'), dot(eye(-0.2), '#21402a', 2, 3), dot(eye(0.17), '#21402a', 2, 3), dot([-0.03, cy - h * 0.08, z + w], '#21402a', 2, 1)];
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
    if (o.round) P.push(ell([x * 0.19, hy + 0.2, hz - 0.08], [0.14, 0.15, 0.05], o.col), ell([x * 0.19, hy + 0.2, hz - 0.04], [0.09, 0.1, 0.04], o.inner));
    else P.push(...rod([x * 0.13, hy + 0.14, hz - 0.06], [x * 0.17, hy + 0.42, hz - 0.1], 0.1, 0.03, o.col));
    for (const q of [-1, 1]) { const a = s * x * q * 40 * D, top = [x * o.body[0] * 0.62, by - 0.08, q * o.body[2] * 0.62]; P.push(...rod(top, [top[0], Math.max(0.05, by - 0.08 - Math.cos(a) * (by - 0.14)), top[2] + Math.sin(a) * l], o.legR * 1.35, o.legR * 0.85, o.legCol || o.col)); }
  }
  let t = [0, by + 0.05, -o.body[2]];
  for (let i = 0; i < 4; i++) { const n = [t[0] + Math.sin((tail + i * tail) * D) * 0.2, t[1] + o.tailUp * (i < 2 ? -1 : 0.6) * 0.1, t[2] - 0.2]; P.push(...rod(t, n, o.tail[0] + (o.tail[1] - o.tail[0]) * i / 4, o.tail[0] + (o.tail[1] - o.tail[0]) * (i + 1) / 4, i > 2 && o.tip ? o.tip : o.tailCol)); t = n; }
  return move(turn(P, rotX(lean * D), [0, l, 0]), [0, y, z]);
}
const RAT = { col: '#9b8780', belly: '#cbb7ab', leg: 0.2, legR: 0.07, legCol: '#d99a94', body: [0.32, 0.32, 0.46], neck: 0.02, headUp: 0.06, head: [0.23, 0.22, 0.26], snout: 0.34, eye: '#d2263a', round: true, inner: '#e8aaa2', tail: [0.07, 0.03], tailUp: 0.6, tailCol: '#d99a94' };
const COY = { col: '#c08a52', belly: '#ead3ab', leg: 0.46, legR: 0.075, body: [0.23, 0.26, 0.5], neck: 0.12, headUp: 0.3, head: [0.21, 0.2, 0.22], snout: 0.36, eye: '#ffd23d', mane: '#7d5532', tail: [0.09, 0.15], tailUp: 1, tailCol: '#a87543', tip: '#5a3b24' };

// id -> { layout, frame(anim, i) -> shapes }
export const CHARACTERS = {
  slime: { layout: MOB, frame: slime },
  giant_rat: { layout: MOB, frame: (a, f) => beast(RAT, a, f) },
  coyote: { layout: MOB, frame: (a, f) => beast(COY, a, f) },
  blacksmith: { layout: NPC, frame: (a, f) => human(LOOKS.blacksmith, pose('hammer', a, f), 'hammer') },
};
const COMBOS = { fighter: ['sword'], ranger: ['bow'], thief: ['daggers'], magician: ['staff', 'wand'], pirate: ['gloves', 'pistol'] };
for (const [cls, ws] of Object.entries(COMBOS)) for (const w of ws)
  CHARACTERS[`${cls}_${w}`] = { layout: HUMAN, frame: (a, f, dye) => human(dye ? { ...LOOKS[cls], main: dye[0], trim: dye[1], ...(LOOKS[cls].vest ? { vest: dye[0], main: LOOKS[cls].main } : {}) } : LOOKS[cls], pose(w, a, f), w) };
