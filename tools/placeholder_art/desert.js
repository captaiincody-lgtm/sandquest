// Monsters of the Sunscar. Same frames and rules as the others: contact is local attack frame 4.
import { ell, ball, dot, rod, turn, move, rotX, rotY, rotZ } from './raster.js';
import { goblin, GOB, GEAR, rig, body, pose } from './foes.js';
const TAU = Math.PI * 2, D = Math.PI / 180, S = Math.sin, C = Math.cos, ink = '#261933', ivory = '#fff1c6', gold = '#ffc84a', sand = '#ecc98a', teal = '#2f9c96';
const scaled = (q, k) => q.map((v) => ({ ...v, c: v.c.map((n) => n * k), A: v.A && v.A.map((n) => n * k) }));

function dirt(r, hgt, n, t = 0) { // a ring of thrown sand
  const q = [];
  for (let i = 0; i < n; i++) { const a = i / n * TAU + t; q.push(ell([S(a) * r, 0.06 + hgt * 0.3 * (i % 3), C(a) * r], [0.34, 0.14 + hgt * 0.35, 0.34], i % 2 ? sand : '#d9ac6c')); }
  return q;
}
function worm(a, f) {
  if (a === 'move' || (a === 'attack' && f < 4)) { // only the sand gives it away
    const bulge = a === 'move' ? 0.34 + 0.09 * S(f / 10 * TAU) : [0.2, 0.32, 0.46, 0.62][f], q = [];
    for (let i = 0; i < 5; i++) { const w = a === 'move' ? 0.78 - i * 0.13 : 1.05 - i * 0.2; q.push(ell([a === 'move' ? 0.1 * S(f / 10 * TAU + i) : 0, 0, a === 'move' ? 0.5 - i * 0.62 : 0], [w, bulge * (1 - i * 0.12), w], i % 2 ? sand : '#dcb176')); }
    if (a === 'attack') { q.push(...dirt(0.95 + f * 0.1, 0.14 + f * 0.1, 11, f)); for (let i = 0; i < 6; i++) { const r = i * 1.05 + f; q.push(...rod([S(r) * 0.2, bulge * 0.95, C(r) * 0.2], [S(r) * 0.85, bulge * 0.4, C(r) * 0.85], 0.05, 0.04, '#7a4a30')); } }
    return q;
  }
  const up = a === 'attack' ? [0, 0, 0, 0, 3.5, 3.6, 3.1, 2.9, 1.5][f] : a === 'hurt' ? 2.3 : 2.5 + 0.1 * S(f / 8 * TAU);
  const t = a === 'attack' ? f * 1.2 : f / 8 * TAU, sway = a === 'attack' ? (f < 6 ? 0.05 : 0.3) : a === 'hurt' ? 0.5 : 0.22, curl = a === 'attack' ? [0, 0, 0, 0, 0.05, 0.5, 0.75, 0.85, 0.8][f] : a === 'hurt' ? -0.7 : 0.75;
  const q = dirt(0.82, a === 'attack' && f < 6 ? 0.5 : 0.12, 12, t * 0.2), n = 13; let last;
  for (let i = 0; i <= n; i++) {
    const u = i / n, p = [S(t + u * 2.6) * sway * u, up * u - Math.max(0, u - 0.62) * curl * 1.4, curl * u * u * 1.35], r = 0.64 - 0.16 * u + (i % 2 ? 0.05 : 0);
    q.push(ell(p, [r, 0.24, r], i % 2 ? '#b8704a' : '#d9935f'), ell([p[0], p[1], p[2] + r * 0.32], [r * 0.72, 0.2, r * 0.76], '#f0c79a'));
    if (i % 3 === 1) for (const s of [-1, 1]) q.push(...rod([p[0] + s * r * 0.8, p[1], p[2] - 0.05], [p[0] + s * (r + 0.26), p[1] + 0.16, p[2] - 0.16], 0.09, 0.015, '#7a4632'));
    last = p;
  }
  const open = a === 'attack' ? (f < 6 ? 1 : 0.6) : a === 'hurt' ? 0.8 : 0.45 + 0.1 * S(t), tilt = a === 'attack' && f === 4 ? -1.35 : -0.25 - 0.3 * (1 - curl), head = [];
  head.push(ell([0, 0, 0.08], [0.56, 0.56, 0.34], '#c67c50'), ell([0, 0, 0.32], [0.46 * (0.6 + open * 0.4), 0.46 * (0.6 + open * 0.4), 0.16], '#6b1f33'), ell([0, 0, 0.42], [0.26 * open + 0.06, 0.26 * open + 0.06, 0.08], ink));
  for (let i = 0; i < 10; i++) { const r = i / 10 * TAU, R = 0.5; head.push(...rod([S(r) * R, C(r) * R, 0.26], [S(r) * R * (0.9 - open * 0.28), C(r) * R * (0.9 - open * 0.28), 0.56 + open * 0.05], 0.085, 0.015, ivory)); if (i % 2) head.push(ball([S(r) * 0.55, C(r) * 0.55, 0.02], 0.055, '#ffd23d')); }
  return [...q, ...move(turn(head, rotX(tilt)), [last[0], last[1] + 0.1, last[2] + 0.12])];
}

function cactoid(a, f) {
  const G = '#5a9c4a', L = '#79bd5c', K = '#3c7340', run = a === 'move', t = f / (run ? 10 : 8) * TAU, asleep = a === 'idle' && f === 0;
  const puff = a === 'attack' ? [1.0, 1.06, 1.14, 1.2, 0.94, 0.94, 0.97, 1, 1][f] : 1, squat = a === 'attack' ? [0.96, 0.9, 0.84, 0.8, 1.12, 1.08, 1.02, 1, 1][f] : a === 'hurt' ? 0.92 : run ? 1 + 0.04 * S(2 * t) : 1;
  const low = run || a === 'attack' || a === 'hurt' ? 0.22 : 0, q = [], y = (v) => low + v * squat;
  for (let i = 0; i < 8; i++) q.push(ell([0, y(0.18 + i * 0.29), 0], [0.4 * puff, 0.27, 0.4 * puff], i % 2 ? G : '#569648'));
  for (let i = 0; i < 9; i++) { const r = i / 9 * TAU; q.push(...rod([S(r) * 0.38 * puff, y(0.15), C(r) * 0.38 * puff], [S(r) * 0.36 * puff, y(2.2), C(r) * 0.36 * puff], 0.05, 0.05, i % 2 ? L : K)); }
  q.push(ell([0, y(2.32), 0], [0.34 * puff, 0.24, 0.34 * puff], L));
  for (let i = 0; i < 6; i++) q.push(ball([S(i) * 0.12, y(2.55) + (i % 2) * 0.05, C(i) * 0.12], 0.085, i % 2 ? '#ff7a8a' : '#ff5a6e'));
  q.push(ball([0, y(2.62), 0], 0.06, gold));
  for (const s of [-1, 1]) { // arms
    const sw = run ? S(t) * s * 0.35 : a === 'attack' ? [0.1, 0.3, 0.5, 0.55, -0.9, -0.8, -0.4, -0.1, 0][f] : a === 'hurt' ? -0.5 : asleep ? 0 : 0.05 * S(t + s), h0 = y(s > 0 ? 1.05 : 1.4), ex = s * 0.86, up = 0.75 * C(sw), out = s * 0.75 * S(-Math.min(0, sw)) + (sw > 0 ? -s * sw * 0.25 : 0);
    q.push(...rod([s * 0.3, h0, 0], [ex, h0 + 0.03, 0.02], 0.2, 0.2, G), ...rod([ex, h0, 0.02], [ex + out, h0 + up, 0.05 + Math.max(0, sw) * 0.3], 0.21, 0.19, L), ball([ex + out, h0 + up + 0.05, 0.05 + Math.max(0, sw) * 0.3], 0.19, L));
    if (low) { const st = run ? S(t + (s > 0 ? Math.PI : 0)) : 0; q.push(...rod([s * 0.2, 0.42, 0], [s * 0.26, 0.1 + Math.max(0, C(t + (s > 0 ? Math.PI : 0))) * (run ? 0.18 : 0), st * 0.34], 0.17, 0.14, K), ell([s * 0.27, 0.08 + Math.max(0, C(t + (s > 0 ? Math.PI : 0))) * (run ? 0.18 : 0), st * 0.34 + 0.08], [0.17, 0.08, 0.22], '#7a5236')); }
    if (!asleep) q.push(ell([s * 0.15, y(1.72), 0.36 * puff], [0.1, a === 'hurt' ? 0.03 : 0.12, 0.06], ink), ball([s * 0.15, y(1.72), 0.41 * puff], 0.055, '#ffe04a'), ...rod([s * 0.05, y(1.83), 0.4 * puff], [s * 0.27, y(1.93), 0.33 * puff], 0.035, 0.04, K));
  }
  if (!asleep) { const m = a === 'attack' && f > 2 ? 0.16 : 0.06; q.push(ell([0, y(1.42), 0.38 * puff], [0.17, m, 0.06], ink)); for (let i = -1; i <= 1; i++) q.push(ball([i * 0.1, y(1.42) + m * 0.6, 0.42 * puff], 0.035, ivory)); }
  for (let i = 0; i < 26; i++) { const r = i * 2.4, h = y(0.35 + (i % 9) * 0.23), R = 0.42 * puff, l = a === 'attack' && f >= 2 && f <= 3 ? 0.24 : a === 'attack' && f >= 4 && f <= 5 ? 0.02 : 0.12; q.push(...rod([S(r) * R, h, C(r) * R], [S(r) * (R + l), h + 0.03, C(r) * (R + l)], 0.022, 0.014, ivory)); }
  return q;
}

function vulture(a, f) {
  const run = a === 'move', t = f / (run ? 10 : 8) * TAU, dive = a === 'attack';
  const flap = dive ? [0.5, 0.95, 1.2, 1.3, -0.2, -0.3, -0.7, 0.2, 0.6][f] : a === 'hurt' ? [1.1, 0.4][f] : S(t) * 0.75 + 0.2, fold = dive && (f === 4 || f === 5) ? 0.55 : 1;
  const pitch = dive ? [-0.1, -0.25, -0.35, -0.4, 0.55, 0.45, 0.1, 0, 0][f] : run ? 0.3 : -0.1, y = 1.05 - (dive ? 0 : 0.09 * S(t)), q = [], B = '#5a4038', W = '#47322f', E = '#8a6450';
  q.push(ell([0, 0, -0.05], [0.34, 0.33, 0.56], B), ell([0, -0.1, 0.12], [0.28, 0.26, 0.36], '#6f5146'));
  for (let i = 0; i < 9; i++) { const r = i / 9 * TAU; q.push(ell([S(r) * 0.2, 0.2 + C(r) * 0.17, 0.42], [0.13, 0.13, 0.13], i % 2 ? '#f6ead2' : '#e2d2b4')); }
  q.push(...rod([0, 0.24, 0.45], [0, 0.4, 0.78], 0.11, 0.095, '#e0907a'), ell([0, 0.45, 0.88], [0.15, 0.145, 0.17], '#e88f78'), ...rod([0, 0.42, 1.0], [0, 0.38, 1.2], 0.085, 0.05, '#ffcf6a'), ...rod([0, 0.38, 1.2], [0, 0.26, 1.24], 0.05, 0.02, '#6b4a34'));
  for (const s of [-1, 1]) {
    q.push(ball([s * 0.115, 0.49, 0.95], 0.05, ink), ball([s * 0.125, 0.5, 0.97], 0.028, '#ffe04a'));
    let p = [s * 0.26, 0.12, 0.08], ang = flap;
    for (let k = 0; k < 3; k++) { // three-part wing, feathers trailing
      const len = [0.62, 0.62, 0.5][k] * fold, e = [p[0] + s * C(ang) * len, p[1] + S(ang) * len, p[2] - (1 - fold) * 0.75 + (k === 0 ? 0.05 : -0.05)];
      q.push(...rod(p, e, 0.115 - k * 0.02, 0.095 - k * 0.02, W));
      for (let j = 0; j < 4; j++) { const u = (j + 0.5) / 4, b = p.map((v, i) => v + (e[i] - v) * u), L = 0.62 + k * 0.08; q.push(...rod(b, [b[0] + s * 0.1 * k, b[1] - 0.05, b[2] - L], 0.085, 0.045, (j + k) % 2 ? E : B), ball([b[0] + s * 0.1 * k, b[1] - 0.05, b[2] - L - 0.03], 0.05, ink)); }
      p = e; ang -= 0.42 * (flap > 0 ? 1 : -0.4);
    }
    const lead = dive && f >= 3 && f <= 5 ? 0.55 : 0; q.push(...rod([s * 0.14, -0.25, -0.05], [s * 0.16, -0.5 + lead * 0.35, 0.05 + lead], 0.07, 0.05, '#e0b060'));
    for (let j = -1; j <= 1; j++) q.push(...rod([s * 0.16, -0.5 + lead * 0.35, 0.05 + lead], [s * 0.16 + j * 0.09, -0.6 + lead * 0.35, 0.2 + lead], 0.035, 0.012, ink));
  }
  for (let j = -2; j <= 2; j++) q.push(...rod([j * 0.05, 0, -0.5], [j * 0.15, -0.06, -1.0], 0.085, 0.05, j % 2 ? E : W));
  return move(turn(q, rotX(pitch)), [0, y, 0]);
}

function beetle(a, f) {
  const run = a === 'move', t = f / (run ? 10 : 8) * TAU, at = a === 'attack', y = 0.6 + (at ? [0, -0.05, -0.1, -0.12, 0.12, 0.06, 0, 0, 0][f] : 0.02 * S(t)), tip = at ? [0.05, 0.14, 0.24, 0.28, -0.25, -0.14, 0, 0, 0][f] : a === 'hurt' ? -0.2 : 0, q = [];
  q.push(ell([0, 0, -0.22], [0.76, 0.52, 0.86], '#f2ae2c'), ell([0, 0.12, -0.26], [0.68, 0.48, 0.76], '#ffc93e'), ell([0, -0.2, 0], [0.62, 0.26, 0.9], '#6b4326'), ell([0, 0.05, 0.56], [0.56, 0.4, 0.38], '#e39a26'), ell([0, -0.02, 0.92], [0.34, 0.27, 0.26], '#8a5a2c'));
  for (let i = 0; i < 12; i++) q.push(ball([0, 0.12 + 0.49 * S(0.35 + i * 0.22), -0.26 + 0.78 * C(0.35 + i * 0.22)], 0.045, '#8a4f1c')); // the seam between the wing cases
  for (const s of [-1, 1]) {
    for (let i = 0; i < 3; i++) q.push(ell([s * (0.34 + i * 0.05), 0.42 - i * 0.12, -0.05 - i * 0.28], [0.12, 0.07, 0.15], '#fff0a8'));
    for (let i = 0; i < 5; i++) q.push(ball([s * 0.62, 0.02 + 0.04 * (i % 2), 0.28 - i * 0.24], 0.06, '#2fb0a2'));
    q.push(ball([s * 0.24, 0.1, 1.05], 0.075, ink), ball([s * 0.25, 0.13, 1.09], 0.035, '#ff5a4a'), ...rod([s * 0.16, -0.1, 1.1], [s * 0.3, -0.12, 1.36], 0.06, 0.05, '#5a3520'), ...rod([s * 0.3, -0.12, 1.36], [s * (at && f > 3 && f < 6 ? 0.04 : 0.14), -0.1, 1.54], 0.05, 0.02, '#5a3520'));
    q.push(...rod([s * 0.16, 0.18, 1.06], [s * 0.42, 0.42, 1.3], 0.025, 0.02, '#5a3520'), ball([s * 0.43, 0.43, 1.31], 0.05, gold));
  }
  q.push(...rod([0, 0.2, 0.98], [0, 0.56, 1.34], 0.13, 0.07, '#ffd65a'), ...rod([0, 0.56, 1.34], [0, 0.86, 1.36], 0.07, 0.02, '#fff0b0'));
  const top = move(turn(q, rotX(tip)), [0, y, 0]);
  for (const s of [-1, 1]) for (let i = 0; i < 3; i++) { const ph = t + (i % 2) * Math.PI + (s > 0 ? Math.PI : 0), st = run ? S(ph) * 0.2 : 0, up = run ? Math.max(0, C(ph)) * 0.16 : 0, z = 0.5 - i * 0.5; top.push(...rod([s * 0.5, y - 0.15, z], [s * 0.95, y + 0.1 + up, z + st * 0.6 + (1 - i) * 0.1], 0.1, 0.08, '#7a4a24'), ...rod([s * 0.95, y + 0.1 + up, z + st * 0.6 + (1 - i) * 0.1], [s * 1.12, 0.06 + up, z + st + (1 - i) * 0.2], 0.075, 0.03, '#5a3520')); }
  return top;
}

function sphinx(a, f) {
  const run = a === 'move', t = f / (run ? 10 : 8) * TAU, at = a === 'attack', idle = a === 'idle', q = [], F = '#d9a955', B = '#f0cd86', M = '#b9843c', blue = '#2b5fae', stripe = '#ffd15a';
  const rear = at ? [0.05, 0.14, 0.24, 0.3, -0.2, -0.14, -0.04, 0, 0][f] : a === 'hurt' ? 0.16 : 0, y = 1.0 + (idle ? 0.02 * S(t) : run ? 0.05 * C(2 * t) : 0) - (at ? [0.04, 0.08, 0.1, 0.1, 0, 0, 0.04, 0.02, 0][f] : 0);
  q.push(ell([0, 0, -0.5], [0.46, 0.5, 0.85], F), ell([0, -0.12, -0.3], [0.42, 0.42, 0.9], B), ell([0, 0.12, 0.35], [0.54, 0.58, 0.52], F), ell([0, 0.02, 0.62], [0.4, 0.46, 0.3], B), ell([0, 0.08, -1.12], [0.42, 0.45, 0.36], F));
  q.push(...rod([0, 0.4, 0.42], [0, 0.85, 0.62], 0.32, 0.25, F), ell([0, 1.16, 0.7], [0.31, 0.36, 0.3], '#e2b064'));
  q.push(ell([0, 1.36, 0.62], [0.42, 0.28, 0.38], blue), ell([0, 1.2, 0.44], [0.47, 0.42, 0.3], blue), ell([0, 1.42, 0.78], [0.35, 0.09, 0.25], stripe));
  for (let i = 0; i < 6; i++) for (const s of [-1, 1]) q.push(ell([s * (0.42 + i * 0.024), 1.32 - i * 0.15, 0.56 + i * 0.035], [0.13, 0.085, 0.24], i % 2 ? stripe : blue)); // the headcloth falls in bands
  q.push(...rod([0, 0.95, 0.96], [0, 0.62, 1.04], 0.075, 0.095, blue), ball([0, 0.6, 1.05], 0.09, stripe), ...rod([0, 1.46, 0.98], [0, 1.72, 1.06], 0.07, 0.05, stripe), ell([0, 1.77, 1.06], [0.1, 0.08, 0.06], '#2f9c96'));
  for (const s of [-1, 1]) q.push(ell([s * 0.125, 1.2, 0.955], [0.09, 0.055, 0.04], '#fffbe8'), ball([s * 0.125, 1.2, 0.985], 0.042, at ? '#ff4a3c' : '#2fd0c0'), ...rod([s * 0.03, 1.27, 0.98], [s * 0.25, 1.29, 0.87], 0.022, 0.022, ink), ...rod([s * 0.2, 1.18, 0.93], [s * 0.31, 1.12, 0.82], 0.02, 0.02, ink), ell([s * 0.44, 0.22, 0.45], [0.16, 0.3, 0.32], F));
  q.push(ell([0, 1.1, 1.0], [0.05, 0.1, 0.06], '#c98f45'), ell([0, 0.98, 0.985], [0.1, at && f > 2 && f < 6 ? 0.07 : 0.025, 0.03], '#8a3a34'));
  for (let i = -3; i <= 3; i++) q.push(ball([i * 0.13, 0.46 - Math.abs(i) * -0.05, 0.86 - Math.abs(i) * 0.08], 0.085, i % 2 ? '#2f9c96' : stripe)); // collar
  const top = move(turn(q, rotX(-rear), [0, 0, -0.9]), [0, y, 0]);
  for (const s of [-1, 1]) for (const z of [0.52, -1.0]) {
    const front = z > 0, ph = t + (s < 0 ? Math.PI : 0) + (front ? 0 : 2.6), st = run ? S(ph) * 0.42 : 0, up = run ? Math.max(0, C(ph)) * 0.26 : 0, hit = front && s > 0 && at ? [0.2, 0.55, 0.9, 1.0, 0.25, 0.1, 0, 0, 0][f] : 0, fwd = front && s > 0 && at ? [0, 0.1, 0.2, 0.25, 0.9, 0.8, 0.4, 0.1, 0][f] : 0;
    const sh = [s * 0.36, y - 0.02 + (front ? rear * 1.2 : 0), z], foot = [s * 0.4, 0.12 + up + hit, z + st + fwd], knee = [s * 0.4, (sh[1] + foot[1]) / 2 + 0.05, (sh[2] + foot[2]) / 2 + (front ? 0.08 : -0.14)];
    top.push(...rod(sh, knee, front ? 0.22 : 0.29, 0.17, F), ...rod(knee, foot, 0.165, 0.14, M), ell([foot[0], foot[1] - 0.02, foot[2] + 0.12], [0.2, 0.13, 0.27], B), ell([knee[0], foot[1] + 0.2, foot[2]], [0.175, 0.06, 0.175], stripe));
    for (let j = -1; j <= 1; j++) top.push(...rod([foot[0] + j * 0.1, foot[1] - 0.03, foot[2] + 0.32], [foot[0] + j * 0.11, foot[1] - 0.07, foot[2] + 0.46], 0.04, 0.012, ivory));
  }
  let p = [0, y + 0.2, -1.4]; for (let i = 1; i <= 9; i++) { const u = i / 9, n = [0.35 * S(t * (run ? 1 : 1) - u * 2.4) * u, y + 0.2 + 0.75 * u * u - 0.25 * S(u * Math.PI), -1.4 - 0.75 * u]; top.push(...rod(p, n, 0.075, 0.07, F)); p = n; } top.push(ell(p, [0.15, 0.19, 0.15], '#7a4a28'));
  return scaled(top, 1.42);
}

const TAN = { ...GOB, skin: '#d9a566', hair: '#d9a566', trim: '#7a3f34', legs: '#8a5a3a', boots: '#5a3425' };
const scarf = (c) => (g) => [...rod([0, 1.16, -0.18], [0.12, 0.98 + (g.p.lean || 0) * 0.004, -0.5], 0.1, 0.04, c), ...rod([0, 1.16, -0.18], [-0.1, 0.86 + (g.p.lean || 0) * 0.006, -0.56], 0.09, 0.03, c)];

// The warlord: twice the shoulders, a sword in each fist.
function warlord(a, f) {
  const drink = a === 'drink', base = pose('dual', a === 'move' ? 'run' : drink ? 'idle' : a, drink ? 0 : f);
  const p = { ...base };
  if (drink) { // reach, tip back, gulp, throw, flex
    p.armL = [{ a: 40, s: 20 }, { a: 95, s: -6 }, { a: 142, s: -14 }, { a: 150, s: -15 }, { a: 154, s: -15 }, { a: 150, s: -15 }, { a: 100, s: 50 }, { a: 120, s: 70 }][f];
    p.armR = f === 7 ? { a: 120, s: 70 } : { a: 20, s: 26 }; p.lean = [4, 0, -8, -14, -18, -16, 6, -10][f]; p.w = f === 7 ? 190 : 60; p.twist = f === 6 ? 25 : 0;
  }
  if (!drink && a !== 'attack') { p.armR = { ...p.armR, s: p.armR.s + 14 }; p.armL = { ...p.armL, s: p.armL.s + 14 }; }
  const g = rig(p), skin = '#c98f4a', dark = '#a06a34', q = [], HY = 1.46, k = 1.56;
  for (const s of [g.R, g.L]) s.hand = [s.hand[0] * 1.32, s.hand[1], s.hand[2] * 1.1], s.sh = [s.sh[0] * 1.42, s.sh[1] + 0.03, s.sh[2]];
  const L = { ...TAN, skin, hair: skin, main: skin, trim: '#e0a83c', legs: '#6b2f2a', boots: '#4b2a1e' };
  q.push(ell([0, 0.98, 0], [0.46, 0.26, 0.27], skin), ell([0, 1.13, -0.05], [0.4, 0.16, 0.22], dark), ell([0, 0.66, 0], [0.33, 0.12, 0.25], '#7a3f34'), ball([0, 0.66, 0.24], 0.085, gold));
  for (const s of [-1, 1]) {
    q.push(ell([s * 0.19, 1.0, 0.19], [0.21, 0.155, 0.13], '#dba35c'), ball([s * 0.105, 0.82, 0.215], 0.07, '#dba35c'), ball([s * 0.1, 0.7, 0.215], 0.062, skin));
    const arm = s < 0 ? g.R : g.L, mid = arm.sh.map((v, i) => v * 0.5 + arm.hand[i] * 0.5);
    q.push(ball(arm.sh, 0.215, '#dba35c'), ...rod(arm.sh, mid, 0.165, 0.18, skin), ...rod(mid, arm.hand, 0.15, 0.125, dark), ball(arm.hand, 0.145, skin), ball(arm.hand.map((v, i) => v * 0.78 + mid[i] * 0.22), 0.155, gold));
    q.push(...rod([s * 0.4, 1.2, 0], [s * 0.66, 1.4, -0.06], 0.14, 0.02, gold), ell([s * 0.44, 1.17, 0], [0.2, 0.13, 0.2], '#8c2f2f'));
    q.push(...rod([s * 0.2, HY + 0.24, 0.06], [s * 0.46, HY + 0.46, 0.04], 0.115, 0.08, '#8a6a4a'), ...rod([s * 0.46, HY + 0.46, 0.04], [s * 0.42, HY + 0.8, 0.08], 0.08, 0.015, '#f2e2bd'));
    q.push(...rod([s * 0.12, HY + 0.07, 0.34], [s * 0.25, HY + 0.13, 0.25], 0.04, 0.05, '#4b2a1e'), ...rod([s * 0.12, HY - 0.2, 0.27], [s * 0.14, HY - 0.03, 0.36], 0.05, 0.01, ivory), ...rod([s * 0.28, HY, 0], [s * 0.62, HY + 0.08, -0.12], 0.11, 0.03, skin), dot([s * 0.12 - 0.02, HY + 0.02, 0.33], drink || a === 'attack' ? '#ff5a3c' : '#ffe04a', 2, 2));
  }
  q.push(ell([0, HY + 0.2, -0.02], [0.35, 0.12, 0.33], '#8c2f2f'), ell([0, HY + 0.19, 0.05], [0.33, 0.06, 0.31], gold), ball([0, HY + 0.2, 0.36], 0.075, teal));
  const fall = GEAR.cape(g, '#8c2f2f', gold).slice(1);
  const blade = (h, w, side) => { const v = [S(side), -C(w) * C(side), S(w) * C(side)], at = (t, u = 0) => [h[0] + v[0] * t, h[1] + v[1] * t + S(w) * u, h[2] + v[2] * t + C(w) * u]; const o = [...rod(at(-0.18), at(0.1), 0.05, 0.05, '#4b2a1e'), ball(at(-0.2), 0.075, gold), ...rod(at(0.12, -0.17), at(0.12, 0.17), 0.055, 0.055, gold)]; for (let i = 0; i <= 26; i++) { const u = i / 26, wd = (0.055 + 0.05 * S(u * 2.4)) * (u > 0.82 ? (1.02 - u) / 0.2 : 1) + 0.008, bow = 0.16 * u * u; o.push(ball(at(0.2 + u * 1.06, bow), wd, '#cfd8dc'), ball(at(0.2 + u * 1.06, bow + wd * 0.9), wd * 0.55, '#ffffff'), ball(at(0.2 + u * 1.06, bow - wd * 0.9), wd * 0.5, '#8496a2')); } return o; };
  const wR = p.w * D, sd = (p.side || 0) * D, arms = blade(g.R.hand, wR, -sd);
  if (!drink) arms.push(...blade(g.L.hand, wR, sd)); else if (f < 6) arms.push(ell([g.L.hand[0], g.L.hand[1] + 0.06, g.L.hand[2] + 0.1], [0.13, 0.15, 0.13], '#9be04a'), ...rod([g.L.hand[0], g.L.hand[1] + 0.02, g.L.hand[2] + 0.12], [g.L.hand[0] * 0.55, g.L.hand[1] + 0.04, g.L.hand[2] + 0.18], 0.06, 0.05, '#dff5c0'));
  return scaled([...body(L, g), ...fall, ...g.up(q), ...g.up(arms)], k);
}

export const DESERT = {
  cactoid: { cell: 120, frame: cactoid }, vulture: { cell: 120, frame: vulture }, sand_worm: { cell: 176, frame: worm }, golden_beetle: { cell: 120, frame: beetle }, sphinx: { cell: 188, frame: sphinx },
  sandgoblin_rogue: { frame: goblin({ k: 0.93, arms: 'daggers', horns: true, tint: ['#dfe7ec'], look: { ...TAN, main: '#a8433a', scarf: '#a8433a' }, extra: scarf('#c9503f'), wear: (g) => g.up([ell([0, 1.34, 0.12], [0.315, 0.12, 0.26], '#c9503f')]) }) },
  sandgoblin_ranger: { frame: goblin({ k: 0.95, arms: 'bow', horns: true, look: { ...TAN, main: '#e8d6b0', vest: '#2f7f7a', trim: '#7a3f34', band: '#2f9c96' }, extra: scarf('#2f9c96'), wear: (g) => GEAR.quiver(g, '#7a3f34', '#ffcf6a') }) },
  sandgoblin_tank: { frame: goblin({ k: 1.12, arms: 'hammer', horns: true, mace: [0.5, 0.17, '#b8752f'], look: { ...TAN, skin: '#c48f52', hair: '#c48f52', main: '#b8752f' }, wear: (g) => [...GEAR.chest(g, '#c98a3c', '#7a4a24', true), ...GEAR.shield(g, '#c98a3c', '#2f9c96'), ...g.up([ell([0, 1.62, -0.03], [0.4, 0.22, 0.38], '#c98a3c'), ...rod([0, 1.66, 0.36], [0, 1.4, 0.38], 0.05, 0.04, '#7a4a24')])] }) },
  sandgoblin_mage: { frame: goblin({ k: 0.95, arms: 'staff', horns: true, tint: ['#ff8a3c', '#ffcf4a'], look: { ...TAN, main: '#5b3f86', trim: '#ffcf4a', legs: '#5b3f86' }, extra: () => [ell([0, 1.13, 0], [0.33, 0.1, 0.27], '#ffcf4a'), ball([0, 1.72, 0.3], 0.07, '#ff6a4a')], wear: (g) => [...g.up([ell([0, 0.66, 0], [0.34, 0.2, 0.28], '#5b3f86')]), ...g.low([ell([0, 0.42, 0], [0.37, 0.28, 0.3], '#4a3270'), ell([0, 0.2, 0], [0.4, 0.07, 0.33], '#ffcf4a')]), ...GEAR.hood(g, '#5b3f86')] }) },
  sandgoblin_chieftain: { cell: 152, more: [['drink', 8]], frame: warlord },
};
