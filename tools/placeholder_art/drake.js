// The Cinder Drake: not a dragon yet. About a buffalo's size, all neck and elbows, with wings it hasn't grown into.
// Draws assets/sprites/creatures/cinder_drake.png. Run from anywhere: node tools/placeholder_art/drake.js
import { writeFileSync } from 'node:fs';
import { deflateSync, crc32 } from 'node:zlib';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ell, ball, rod, turn, move, rotX, drawFrame } from './raster.js';
const TAU = 2 * Math.PI, S = Math.sin, C = Math.cos;
const HIDE = '#b9462f', BACK = '#7c2a33', PALE = '#f2bd72', HORN = '#fff0c4', SKIN = '#8d2f43', SKIN2 = '#c25a4c', INK = '#261933', EYE = '#ffe14a', FIRE = '#ff9a2e';
const at = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);

function drake(a, f) {
  const idle = a === 'idle', run = a === 'move', hit = a === 'attack', t = TAU * f / (run ? 10 : 8), q = [];
  // 0-3 rear back and breathe in, 4-5 throw the head forward, 6-8 settle
  const rear = hit ? [.06, .16, .27, .32, -.16, -.12, -.04, 0, 0][f] : a === 'hurt' ? [.2, .1][f] : 0;
  const reach = hit ? [-.06, -.16, -.26, -.3, .36, .32, .16, .06, 0][f] : 0;
  const lift = hit ? [.06, .2, .34, .4, -.34, -.3, -.12, -.03, 0][f] : idle ? .03 * S(t) : run ? .05 * C(2 * t) : .1;
  const jaw = hit ? [.1, .15, .3, .4, 1, .95, .4, .1, 0][f] : a === 'hurt' ? .6 : 0;
  const open = hit ? [.25, .5, .8, .95, 1, .85, .6, .35, .15][f] : run ? .24 + .12 * S(2 * t) : .1 + .035 * S(t);
  const y = 1.3 + (idle ? .02 * S(t) : run ? .05 * C(2 * t) : 0) - (hit ? [.03, .06, .08, .08, .05, .04, .03, .01, 0][f] : 0);
  // trunk: deep chest, narrow waist
  q.push(ell([0, 0, .42], [.47, .53, .6], HIDE), ell([0, .03, -.25], [.38, .42, .62], HIDE), ell([0, .05, -.85], [.41, .43, .46], HIDE));
  q.push(ell([0, -.17, .42], [.4, .42, .56], PALE), ell([0, -.13, -.3], [.3, .31, .58], PALE), ell([0, .3, -.1], [.25, .22, 1.05], BACK));
  for (const s of [-1, 1]) q.push(ell([s * .38, .1, .55], [.22, .36, .33], HIDE), ell([s * .33, .05, -.86], [.22, .35, .36], HIDE));
  // neck in a loose S, belly plates up the front
  const n = []; for (let i = 0; i <= 9; i++) { const u = i / 9; n.push([.05 * S(t - u * 2) * u * (idle || run ? 1 : 0), .22 + u * (.98 + lift * .85) - .1 * S(u * Math.PI), .78 + u * (.5 + reach) + .2 * S(u * Math.PI)]); }
  for (let i = 0; i < 9; i++) { const r = .32 - i * .016; q.push(...rod(n[i], n[i + 1], r, r - .016, HIDE)); q.push(ell([n[i][0], n[i][1] - .07, n[i][2] + r * .62], [r * .62, .085, r * .5], i % 2 ? PALE : '#dd9b57')); if (i) q.push(...rod([n[i][0], n[i][1] + r * .6, n[i][2] - r * .72], [n[i][0], n[i][1] + r * .6 + .17, n[i][2] - r * .72 - .15], .075, .014, '#efa04a')); }
  // head
  const H = n[9], tip = hit && f > 3 && f < 6 ? -.18 : 0, head = [], X = H[0], Y = H[1] + .08, Z = H[2] + .12;
  head.push(ell([X, Y, Z], [.27, .245, .31], HIDE), ell([X, Y + .1, Z - .04], [.215, .17, .27], BACK), ...rod([X, Y - .02, Z + .18], [X, Y - .055, Z + .62], .175, .115, HIDE), ell([X, Y + .01, Z + .63], [.125, .085, .1], BACK));
  const drop = .1 + jaw * .22; head.push(...rod([X, Y - .13, Z + .1], [X, Y - drop - .07, Z + .54], .125, .075, PALE));
  if (jaw > .2) { head.push(ell([X, Y - .08 - jaw * .09, Z + .42], [.1, .05 + .07 * jaw, .2], '#4a1324')); if (hit && f < 6) head.push(ball([X, Y - .1 - jaw * .06, Z + .3 + (f > 3 ? .24 : 0)], f > 3 ? .13 : .07 + f * .014, FIRE), ball([X, Y - .09 - jaw * .06, Z + .36 + (f > 3 ? .26 : 0)], f > 3 ? .085 : .04, '#fff3b0')); }
  for (const s of [-1, 1]) {
    head.push(ell([X + s * .195, Y + .065, Z + .16], [.06, .07, .075], INK), ball([X + s * .215, Y + .075, Z + .185], .046, idle && f === 6 ? BACK : EYE), ...rod([X + s * .09, Y + .16, Z + .27], [X + s * .25, Y + .165, Z + .02], .045, .06, BACK));
    head.push(...rod([X + s * .14, Y + .17, Z - .14], [X + s * .23, Y + .36, Z - .36], .085, .055, '#c9a77a'), ...rod([X + s * .23, Y + .36, Z - .36], [X + s * .21, Y + .5, Z - .6], .055, .014, HORN), ...rod([X + s * .24, Y - .04, Z - .1], [X + s * .44, Y + .02, Z - .3], .09, .016, SKIN2), ball([X + s * .06, Y + .05, Z + .7], .028, INK));
    for (let j = 0; j < 3; j++) head.push(...rod([X + s * (.1 - j * .008), Y - .1, Z + .34 + j * .12], [X + s * (.1 - j * .008), Y - .19, Z + .35 + j * .12], .025, .008, HORN));
  }
  q.push(...turn(head, rotX(-tip * 2.2 - rear * .5 + .12), [X, Y, Z]));
  // spines down the back
  for (let i = 0; i < 8; i++) { const z = .55 - i * .22, h = .24 - Math.abs(i - 2) * .017; q.push(...rod([0, .46 - .012 * i, z], [0, .46 + h, z - .15], .085, .014, '#efa04a')); }
  // wings: arm, three fingers and the skin between, small for its size
  for (const s of [-1, 1]) {
    const root = [s * .3, .42, .32], flap = run ? .1 * S(2 * t) : 0;
    const elbow = at([s * .5, .78, -.22], [s * .98, 1.05 + flap, .1], open), wrist = at([s * .44, .98, .22], [s * 1.5, 1.52 + flap, .28], open);
    const tips = [at([s * .42, .42, -1.18], [s * 2.1, 1.02 + flap, -.2], open), at([s * .46, .22, -.92], [s * 1.72, .58 + flap, -.62], open), at([s * .46, .16, -.56], [s * 1.12, .38, -.74], open)];
    q.push(...rod(root, elbow, .13, .085, HIDE), ...rod(elbow, wrist, .085, .07, HIDE), ...rod(wrist, [wrist[0] + s * .03, wrist[1] + .17, wrist[2] + .12], .045, .01, HORN));
    for (const p of tips) q.push(...rod(wrist, p, .045, .018, BACK));
    const edge = [...tips, [s * .3, .34, -.6]];
    for (let k = 0; k < 3; k++) for (let i = 0; i <= 7; i++) for (let j = 1; j < 6; j++) { const u = j / 6, mid = at(edge[k], edge[k + 1], u), sag = .2 * S(u * Math.PI) * (i / 7), p = at(at(wrist, root, k === 2 ? u * .8 : 0), mid, (i / 7) * (1 - sag)); q.push(ell(p, [.085, .085, .085], (i + k) % 3 ? SKIN : SKIN2)); }
  }
  const body = move(turn(q, rotX(-rear), [0, 0, -.95]), [0, y, 0]);
  // legs
  for (const s of [-1, 1]) for (const front of [true, false]) {
    const z = front ? .55 : -.92, ph = ((t + (s < 0 ? Math.PI : 0) + (front ? 0 : Math.PI + .5)) % TAU) / Math.PI;
    const st = run ? (ph < 1 ? -C(Math.PI * ph) : 3 - 2 * ph) * .46 : 0, up = run ? Math.max(0, S(Math.PI * ph)) * .3 : 0;
    const paw = hit && front ? [.06, .2, .36, .44, .02, 0, 0, 0, 0][f] * (s > 0 ? 1 : .6) : 0, fwd = hit && front ? [0, .03, .06, .08, .34, .3, .15, .05, 0][f] : 0;
    const hip = [s * .4, y + .02 + (front ? rear * 1.35 : 0), z], foot = [s * .5, .1 + up + paw, z + st + fwd + (front ? .06 : .1)], knee = [s * .52, (hip[1] + foot[1]) * .5 + .04, (hip[2] + foot[2]) * .5 + (front ? -.15 : .2)], hock = front ? foot : [s * .5, foot[1] + .3, foot[2] - .2];
    body.push(...rod(hip, knee, front ? .2 : .27, .14, HIDE));
    if (front) body.push(...rod(knee, foot, .135, .105, BACK)); else body.push(...rod(knee, hock, .14, .095, HIDE), ...rod(hock, foot, .095, .09, BACK));
    body.push(ell([foot[0], foot[1] - .01, foot[2] + .1], [.17, .1, .23], BACK));
    for (let j = -1; j <= 1; j++) body.push(...rod([foot[0] + j * .1, foot[1] - .02, foot[2] + .27], [foot[0] + j * .115, foot[1] - .06, foot[2] + .42], .045, .012, HORN));
  }
  // tail, ending in a spade
  let p = [0, y + .05, -1.2];
  for (let i = 1; i <= 12; i++) { const u = i / 12, sway = S(t - u * 2.6) * (run ? .22 : .32) + (hit ? [.1, .25, .4, .45, -.5, -.4, -.2, -.1, 0][f] : 0), k = [sway * u, y + .05 - .62 * u + .5 * u * u + (hit ? rear * -.4 * u : 0), -1.2 - 1.35 * u], r = .3 * (1 - u) + .055; body.push(...rod(p, k, r, r * .9, HIDE)); if (i < 11) body.push(...rod([k[0], k[1] + r * .7, k[2]], [k[0], k[1] + r * .7 + .13, k[2] - .12], .05, .01, '#efa04a')); p = k; }
  body.push(ell([p[0], p[1], p[2] - .12], [.23, .07, .2], SKIN2), ...rod([p[0], p[1], p[2] - .2], [p[0], p[1] + .02, p[2] - .46], .1, .012, SKIN2));
  return body;
}

const COLS = [['idle', 8], ['move', 10], ['attack', 9], ['hurt', 2]], CELL = 176, W = COLS.reduce((n, c) => n + c[1], 0) * CELL, HT = CELL * 8, img = new Uint8ClampedArray(W * HT * 4);
let k = 0;
for (const [anim, count] of COLS) for (let f = 0; f < count; f++, k++) { const q = drake(anim, f); for (let d = 0; d < 8; d++) drawFrame(img, W, k * CELL, d * CELL, q, d * Math.PI / 4, false, false, false, CELL, 24); }
const raw = Buffer.alloc((W * 4 + 1) * HT); for (let y = 0; y < HT; y++) Buffer.from(img.buffer, y * W * 4, W * 4).copy(raw, y * (W * 4 + 1) + 1);
const chunk = (name, d) => { const b = Buffer.concat([Buffer.from(name), d]), o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE(crc32(b) >>> 0, b.length + 4); return o; }, head = Buffer.alloc(13); head.writeUInt32BE(W); head.writeUInt32BE(HT, 4); head[8] = 8; head[9] = 6;
writeFileSync(join(dirname(fileURLToPath(import.meta.url)), '../../assets/sprites/creatures/cinder_drake.png'), Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
