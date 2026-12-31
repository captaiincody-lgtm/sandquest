import { rgb } from './raster.js';
// 16x16 item and skill icons, drawn from simple shapes and outlined automatically.
const mix = (h, f) => { const c = rgb(h); return '#' + c.map((v) => Math.max(0, Math.min(255, Math.round(f < 1 ? v * f : v + (255 - v) * (f - 1)))).toString(16).padStart(2, '0')).join(''); };
class Grid {
  constructor() { this.g = Array.from({ length: 256 }, () => null); }
  p(x, y, c) { x = Math.round(x); y = Math.round(y); if (x >= 0 && y >= 0 && x < 16 && y < 16) this.g[y * 16 + x] = c; return this; }
  r(x, y, w, h, c) { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) this.p(x + i, y + j, c); return this; }
  l(x0, y0, x1, y1, c, t = 1) { const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)) || 1; for (let i = 0; i <= n; i++) this.r(Math.round(x0 + (x1 - x0) * i / n), Math.round(y0 + (y1 - y0) * i / n), t, t, c); return this; }
  o(cx, cy, rx, ry, c, lit = true) { for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) { const a = (x + 0.5 - cx) / rx, b = (y + 0.5 - cy) / ry; if (a * a + b * b <= 1) { const s = -a * 0.6 - b * 0.8; this.p(x, y, !c ? null : lit ? (s > 0.45 ? mix(c, 1.3) : s < -0.4 ? mix(c, 0.72) : c) : c); } } return this; }
}
const K = {
  sword: (g, a, b) => g.l(5, 10, 12, 2, a, 2).l(6, 10, 13, 3, mix(a, 0.75)).l(3, 8, 7, 12, '#e8c15a', 2).l(1, 13, 3, 11, b, 2),
  dagger: (g, a, b) => g.l(6, 9, 11, 4, a, 2).l(4, 8, 7, 11, '#e8c15a', 2).l(2, 12, 4, 10, b, 2),
  bow: (g, a, b) => { for (let i = -6; i <= 6; i++) g.r(11 - (i * i) / 6, 7 + i, 2, 1, a); return g.l(5, 1, 5, 13, b); },
  staff: (g, a, b) => g.l(3, 13, 9, 6, a, 2).o(11, 4.5, 3, 3, b),
  wand: (g, a, b) => g.l(3, 13, 9, 7, a, 2).o(11, 5, 2, 2, b).p(13, 2, '#fff').p(8, 3, '#fff'),
  glove: (g, a, b) => g.r(4, 3, 7, 7, a).r(11, 5, 2, 4, a).r(4, 10, 7, 3, b).r(5, 3, 1, 5, mix(a, 0.7)).r(7, 3, 1, 5, mix(a, 0.7)).r(9, 3, 1, 5, mix(a, 0.7)),
  pistol: (g, a, b) => g.r(6, 4, 9, 2, a).r(6, 6, 7, 1, mix(a, 0.7)).l(3, 11, 6, 5, b, 3).r(8, 7, 1, 2, '#e8c15a'),
  shield: (g, a, b) => g.o(8, 7.5, 6, 6.5, b).o(8, 7.5, 4.6, 5, a).o(8, 7.5, 1.6, 1.6, b),
  quiver: (g, a, b) => g.l(4, 11, 8, 5, a, 4).l(9, 5, 11, 2, b, 2).l(11, 6, 13, 4, b, 1).l(5, 9, 8, 12, mix(a, 0.6)),
  book: (g, a, b) => g.r(3, 2, 10, 12, a).r(11, 3, 2, 10, '#efe6cf').r(4, 2, 1, 12, mix(a, 0.6)).o(8, 7.5, 2, 2, b),
  compass: (g, a, b) => g.o(8, 8, 6, 6, a).o(8, 8, 4.4, 4.4, '#f6eeda', false).l(6, 10, 8, 8, '#4a4f5a').l(8, 7, 10, 5, b, 1),
  helm: (g, a, b) => g.o(8, 7.5, 5.5, 5.5, a).r(3, 8, 11, 3, a).r(4, 11, 3, 2, a).r(10, 11, 3, 2, a).r(3, 7, 11, 1, b).r(5, 9, 7, 2, '#2a1d2b'),
  crown: (g, a, b) => g.r(2, 9, 12, 4, a).l(2, 4, 4, 9, a, 2).l(7, 2, 7, 9, a, 2).l(12, 4, 11, 9, a, 2).r(2, 11, 12, 1, b).p(5, 10, '#ff5a7a').p(8, 10, '#62b4ff').p(11, 10, '#ff5a7a').p(8, 1, b),
  chest: (g, a, b) => g.r(4, 3, 8, 11, a).r(1, 3, 3, 5, a).r(12, 3, 3, 5, a).r(6, 2, 4, 2, null).r(4, 10, 8, 1, b).r(7, 4, 1, 6, b).r(1, 7, 3, 1, b).r(12, 7, 3, 1, b),
  legs: (g, a, b) => g.r(4, 2, 8, 4, a).r(4, 6, 3, 8, a).r(9, 6, 3, 8, a).r(4, 2, 8, 1, b).r(4, 9, 3, 1, b).r(9, 9, 3, 1, b),
  boots: (g, a, b) => g.r(3, 3, 4, 8, a).r(2, 10, 5, 3, a).r(9, 3, 4, 8, a).r(9, 10, 6, 3, a).r(3, 3, 4, 2, b).r(9, 3, 4, 2, b).r(2, 13, 5, 1, b).r(9, 13, 6, 1, b),
  cape: (g, a, b) => { for (let y = 3; y < 14; y++) g.r(5 - y / 4, y, 6 + y / 2, 1, a); return g.r(4, 2, 8, 2, b).l(6, 5, 5, 13, mix(a, 0.75)).l(10, 5, 11, 13, mix(a, 0.75)); },
  ring: (g, a, b) => g.o(8, 9.5, 4.8, 4.8, a).o(8, 9.5, 2.8, 2.8, null).o(8, 3.8, 2.4, 2.4, b),
  necklace: (g, a, b) => g.o(8, 6, 6, 5.5, a).o(8, 5, 4.8, 4.8, null).r(2, 0, 12, 3, null).o(8, 12, 2.6, 2.6, b),
  fangneck: (g, a, b) => g.o(8, 6, 6, 5.5, '#6b4a34').o(8, 5, 4.8, 4.8, null).r(2, 0, 12, 3, null).l(7, 10, 8, 14, a, 2).l(4, 9, 5, 12, a).l(12, 9, 11, 12, a).p(8, 10, b),
  earring: (g, a, b) => g.o(5, 9, 3, 3.5, a).o(5, 9, 1.4, 1.8, null).o(11, 9, 3, 3.5, a).o(11, 9, 1.4, 1.8, null).o(5, 4, 1.5, 1.5, b).o(11, 4, 1.5, 1.5, b),
  goggles: (g, a, b) => g.r(1, 6, 14, 3, a).o(5, 8, 3.6, 3.6, a).o(11, 8, 3.6, 3.6, a).o(5, 8, 2.1, 2.1, b).o(11, 8, 2.1, 2.1, b),
  gel: (g, a, b) => g.o(8, 9.5, 6, 4.8, a).o(6, 7, 1.8, 1.2, b, false),
  gem: (g, a, b) => g.o(8, 8, 5.6, 5.6, a).l(4, 9, 10, 4, b, 2).l(8, 12, 12, 8, '#fff2b0', 1).p(6, 5, '#fff'),
  tail: (g, a, b) => g.l(3, 12, 8, 12, a, 2).l(8, 12, 11, 8, a, 2).l(11, 8, 8, 5, a, 2).l(8, 5, 11, 2, b, 1),
  pelt: (g, a, b) => g.r(4, 4, 8, 8, a).r(2, 3, 3, 3, a).r(11, 3, 3, 3, a).r(2, 11, 3, 3, a).r(11, 11, 3, 3, a).r(6, 5, 4, 6, b).r(7, 2, 2, 2, a),
  fang: (g, a, b) => g.l(5, 3, 7, 9, a, 4).l(8, 9, 10, 13, a, 2).l(5, 3, 7, 11, b),
  log: (g, a, b) => g.l(3, 9, 9, 5, a, 5).o(11.5, 7, 2.6, 3, b).o(11.5, 7, 1.2, 1.4, a, false).l(3, 10, 8, 7, mix(a, 0.7)),
  ore: (g, a, b) => g.o(8, 9, 6, 5, a).o(5, 7, 1.5, 1.3, b).o(10, 9, 2, 1.6, b).o(7, 12, 1.4, 1, b),
  herb: (g, a, b) => g.l(8, 14, 8, 5, b).o(5, 9, 2.6, 1.8, a).o(11, 8, 2.6, 1.8, a).o(8, 4, 2, 2.8, a).l(4, 9, 7, 10, b),
  fish: (g, a, b) => g.o(8.5, 8, 5, 3.4, a).o(8.5, 9.5, 4, 1.6, b, false).l(1, 5, 4, 8, a, 2).l(1, 10, 4, 8, a, 2).p(11, 7, '#2a1d2b'),
  potion: (g, a, b) => g.o(8, 10, 4.8, 4.4, a).r(6, 3, 4, 4, '#dfeef2').r(6, 1, 4, 2, '#a9713f').o(6, 9, 1.2, 1.4, b, false).r(7, 6, 2, 2, a),
  dye: (g, a, b) => g.r(4, 5, 8, 9, '#dfeef2').r(5, 7, 6, 6, a).r(5, 7, 6, 1, b).r(6, 2, 4, 3, '#6b4a34'),
  bundle: (g, a, b) => { for (let i = 0; i < 6; i++) g.l(3 + i * 2, 1 + (i * 3) % 4, 6 + i * 0.7, 8, i % 2 ? a : mix(a, 0.8), 2).l(6 + i * 0.7, 8, 3 + i * 2, 14, i % 2 ? a : mix(a, 0.7), 2); return g.r(5, 7, 7, 3, b); },
  wrap: (g, a, b) => g.o(7, 8, 5.4, 5.4, a).o(7, 8, 2.6, 2.6, mix(a, 0.7)).o(7, 8, 1.2, 1.2, '#5a4632').l(9, 13, 14, 14, a, 2).r(9, 3, 3, 3, b).r(12, 5, 2, 2, b),
  leap: (g, a, b) => g.l(2, 13, 5, 5, b, 2).l(5, 5, 10, 3, b, 2).l(10, 3, 13, 8, a, 2).l(10, 8, 13, 10, a, 2).l(15, 6, 13, 10, a, 2).r(1, 14, 7, 1, mix(b, 0.6)),
  wheel: (g, a, b) => { g.o(8, 8, 6.6, 6.6, b).o(8, 8, 5, 5, null); for (const [x, y] of [[8, 1], [14, 8], [8, 14], [1, 8]]) g.l(8, 8, x, y, a, 2); return g.o(8.5, 8.5, 2, 2, '#fff2b0'); },
  flash: (g, a, b) => g.l(11, 1, 6, 7, a, 3).l(6, 7, 10, 7, a, 2).l(10, 7, 4, 14, a, 2).l(1, 5, 4, 5, b).l(1, 9, 3, 9, b).l(12, 12, 15, 12, b),
  blink: (g, a, b) => g.o(4.5, 9, 3, 4.6, mix(b, 0.7), false).o(4.5, 9, 1.8, 3.2, null).o(11, 7, 3.4, 5, a).l(6, 3, 8, 1, '#fff').p(14, 1, '#fff').p(15, 12, '#fff').p(8, 13, '#fff'),
  recoil: (g, a, b) => g.r(5, 1, 6, 7, a).r(4, 7, 8, 2, mix(a, 1.3)).r(3, 3, 2, 3, '#a9713f').r(11, 3, 2, 3, '#a9713f').o(8, 11.5, 3.4, 3, b).o(8, 11, 1.6, 1.6, '#fff2b0').p(3, 13, b).p(13, 14, b),
  cooked: (g, a, b) => g.o(8, 11.4, 7, 2.6, '#e8e2d6').o(8, 11, 5.4, 1.6, '#b9b0a4', false).o(8.5, 8, 5, 3, a).o(8.5, 9.4, 4, 1.4, b, false).l(1, 6, 4, 8, a, 2).l(1, 11, 4, 8, a, 2).l(7, 6, 6, 10, mix(a, 0.55)).l(10, 6, 9, 10, mix(a, 0.55)).p(12, 7, '#2a1d2b').l(5, 1, 6, 4, '#fff').l(10, 0, 9, 3, '#fff'),
  skewer: (g, a, b) => { g.l(1, 15, 14, 2, '#c9a870'); for (const k of [0, 1, 2]) g.o(5.5 + k * 3, 11.2 - k * 3, 2.3, 2.1, k % 2 ? b : a); return g; },
  stew: (g, a, b) => g.o(8, 9, 6.6, 5.4, '#6a4a38').r(1, 3, 14, 5, null).o(8, 8, 6.6, 2.4, '#8a6448').o(8, 7.8, 5.2, 1.6, a, false).r(5, 7, 2, 1, b).r(9, 8, 2, 1, '#fff2d0').l(5, 1, 6, 4, '#fff').l(10, 0, 9, 4, '#fff'),
  feast: (g, a, b) => g.o(8, 12, 7.6, 2.8, '#ffcf4a').o(8, 11.4, 6, 1.7, '#b8862b', false).o(8, 8, 5.4, 3.4, a).o(8, 9.4, 4.4, 1.6, b, false).o(3.5, 10, 1.8, 1.6, '#6fae52').o(12.5, 10, 1.8, 1.6, '#6fae52').l(6, 6, 5, 10, mix(a, 0.55)).l(10, 6, 9, 10, mix(a, 0.55)).p(8, 4, '#ff5a4a').p(8, 1, '#fff').p(11, 2, '#fff'),
  coin: (g, a, b) => g.o(8, 8, 5.4, 5.4, b).o(8, 8, 4.2, 4.2, a).r(7, 5, 2, 6, b),
  axe: (g, a, b) => g.l(4, 13, 10, 3, b, 2).o(11, 5, 3.6, 3.2, a).l(13, 2, 14, 8, '#fff'),
  pick: (g, a, b) => g.l(4, 13, 9, 5, b, 2).l(4, 3, 9, 3, a, 2).l(9, 3, 13, 8, a, 2),
  shovel: (g, a, b) => g.l(12, 2, 6, 8, b, 2).l(11, 1, 14, 4, b, 1).o(4.5, 11, 3, 3.2, a).l(3, 12, 6, 9, a, 2),
  sickle: (g, a, b) => g.o(9, 6.5, 5.5, 5.5, a).o(8, 8, 4.6, 4.6, null).r(0, 5, 4, 8, null).l(3, 14, 6, 10, b, 2).l(6, 10, 8, 11, b, 1),
  claw: (g, a, b) => { for (const x of [3, 7, 11]) g.l(x + 1, 3, x - 1, 12, a, 2).p(x - 1, 13, b); return g.r(3, 2, 11, 3, b); },
  mace: (g, a, b) => g.l(3, 13, 9, 7, b, 2).o(11, 5, 3.6, 3.6, a).p(11, 1, '#fff').p(15, 5, '#fff').p(8, 3, '#fff'),
  idol: (g, a, b) => g.o(8, 5, 3.4, 3.4, a).r(5, 8, 6, 5, a).r(4, 13, 8, 2, b).p(6, 5, b).p(9, 5, b).r(7, 10, 2, 2, b),
  rod: (g, a, b) => g.l(2, 13, 12, 2, a, 1).l(3, 13, 6, 10, a, 2).l(13, 2, 13, 10, '#eee').o(13, 11, 1.4, 1.4, b),
  swirl: (g, a, b) => { for (let i = 0; i < 40; i++) { const t = i / 5, r = 1 + i / 7; g.p(7.5 + Math.cos(t) * r, 7.5 + Math.sin(t) * r, i > 22 ? a : b); } return g.o(8, 8, 1.6, 1.6, a); },
  heart: (g, a, b) => g.o(5.4, 6, 3.2, 3.2, a).o(10.6, 6, 3.2, 3.2, a).l(3, 7, 8, 12, a, 2).l(12, 7, 8, 12, a, 2).r(5, 6, 7, 4, a).p(4, 5, b).p(5, 4, b),
  arrow: (g, a, b) => g.l(2, 13, 12, 3, a).l(3, 13, 13, 3, b).l(9, 2, 13, 2, a, 2).l(13, 2, 13, 6, a, 2).l(1, 11, 3, 14, b),
  rain: (g, a, b) => { for (const [x, y] of [[4, 2], [9, 1], [13, 4], [2, 8], [7, 7], [11, 9]]) g.l(x, y, x - 2, y + 4, a).p(x - 2, y + 5, b); return g; },
  eye: (g, a, b) => g.o(8, 8, 6.6, 4, '#fff', false).o(8, 8, 2.8, 2.8, a).o(8, 8, 1.2, 1.2, b, false),
  step: (g, a, b) => g.o(5, 9, 3, 4, b).o(8, 8, 3, 4.6, mix(a, 0.6)).o(11, 7, 3, 5, a).p(11, 5, '#fff').p(12, 5, '#fff'),
  fan: (g, a, b) => { for (let i = -2; i <= 2; i++) { const t = i * 0.42; g.l(8, 13, 8 + Math.sin(t) * 11, 13 - Math.cos(t) * 11, i % 2 ? b : a, 1); } return g.r(6, 12, 4, 2, b); },
  spark: (g, a, b) => g.l(8, 1, 8, 14, b).l(1, 8, 14, 8, b).l(4, 4, 11, 11, b).l(11, 4, 4, 11, b).o(8.5, 8.5, 2.6, 2.6, a),
  flame: (g, a, b) => g.o(8, 10, 5, 4.6, b).l(7, 2, 5, 8, b, 3).l(11, 5, 10, 9, b, 2).o(8, 11, 3, 3, a).o(8, 12, 1.4, 1.6, '#fff2b0'),
  snow: (g, a, b) => g.l(8, 1, 8, 14, a).l(2, 4, 14, 11, a).l(2, 11, 14, 4, a).p(6, 3, b).p(10, 3, b).p(6, 12, b).p(10, 12, b).o(8.5, 8, 1.6, 1.6, b),
  orb: (g, a, b) => g.o(8, 8, 6, 6, a).o(6, 6, 1.8, 1.4, b, false),
  drop: (g, a, b) => g.o(8, 10, 4.6, 4.4, a).l(7, 2, 5, 8, a, 3).l(8, 2, 9, 8, a, 2).p(6, 10, b).p(6, 11, b),
  bomb: (g, a, b) => g.o(7.5, 9.5, 5.2, 5.2, a).l(11, 5, 13, 2, '#a9713f').o(13.5, 2, 1.5, 1.5, b),
  anchor: (g, a, b) => g.l(7, 4, 7, 12, a, 2).r(4, 5, 8, 2, a).o(8, 2.8, 2, 2, a).l(2, 9, 6, 13, b, 2).l(13, 9, 9, 13, b, 2).r(6, 12, 4, 2, b),
  greatsword: (g, a, b) => g.l(4, 9, 11, 2, a, 3).l(11, 1, 13, 1, a, 2).l(6, 10, 13, 3, mix(a, 0.75), 1).l(2, 7, 7, 13, '#e8c15a', 2).l(1, 14, 3, 11, b, 2),
  crossbow: (g, a, b) => g.l(2, 13, 10, 5, a, 2).l(4, 12, 6, 14, a, 2).l(4, 1, 9, 3, b, 2).l(9, 3, 12, 6, b, 2).l(12, 6, 14, 11, b, 2).l(4, 2, 13, 11, '#efe6cf').l(9, 6, 13, 2, '#fff2cf'),
  shroom: (g, a, b) => g.o(8, 6.5, 6.4, 4.8, a).r(2, 9, 12, 3, null).r(6, 8, 4, 6, b).p(5, 5, b).p(9, 4, b).p(11, 7, b).p(7, 7, b),
  spear: (g, a, b) => g.l(1, 14, 11, 4, a, 2).l(10, 6, 13, 9, '#e8c15a').l(11, 5, 15, 1, b, 2).l(12, 2, 14, 4, b, 1),
  star: (g, a, b) => g.l(8, 0, 6, 8, a, 2).l(15, 8, 8, 6, a, 2).l(7, 15, 9, 8, a, 2).l(0, 7, 8, 9, a, 2).o(8, 8, 3.4, 3.4, a).o(8, 8, 1.3, 1.3, b, false),
  wing: (g, a, b) => { for (let i = 0; i < 6; i++) g.l(3 + i, 3 + i * 0.5, 5 + i * 1.9, 14 - i * 1.6, i % 2 ? b : a, 2); return g.l(2, 3, 13, 5, a, 2); },
  barrel: (g, a, b) => g.o(8, 8, 5, 6.8, a).r(3, 3, 10, 10, a).r(3, 4, 10, 1, b).r(3, 11, 10, 1, b).l(8, 2, 11, 0, '#efe6cf').p(12, 0, '#ff8a2e'),
  cutgem: (g, a, b) => g.r(4, 4, 8, 8, a),
  purse: (g, a, b) => g.o(8, 10, 5.8, 4.8, a).r(5, 3, 6, 3, a).r(5, 5, 6, 1, b).l(4, 2, 6, 4, a).l(11, 2, 9, 4, a).o(8, 10.5, 2, 2, b),
  flask: (g, a, b) => g.o(8, 10.5, 4, 4.4, a).r(7, 3, 2, 5, a).r(6, 1, 4, 2, b).r(4, 6, 8, 1, b).p(3, 4, b).p(12, 4, b).p(8, 10, '#fff').p(8, 9, '#fff').p(7, 10, '#fff').p(9, 10, '#fff').p(8, 11, '#fff'),
  chestbox: (g, a, b) => g.r(2, 5, 12, 9, a).r(2, 4, 12, 3, mix(a, 1.2)).r(2, 7, 12, 1, b).r(7, 6, 2, 4, b),
};
export const SHAPES = Object.keys(K);
// The 16-unit silhouettes keep their readability at HUD scale. Paint the
// bevels, engraved details and edge lighting on a separate 32px grid.
export function drawIcon([shape, a, b], id = '') {
  const c = document.createElement('canvas'); c.width = c.height = 32;
  const g = new Grid(), ink = '#251931', gold = '#ffbf53', light = '#fff6cf';
  b ||= mix(a, .6);
  K[shape](g,a,b);
  const pixels = Array(1024).fill(null);
  const at = (x,y) => x>=0 && x<32 && y>=0 && y<32 ? pixels[y*32+x] : null;
  function rect(x,y,w,h,col) {
    for(let j=y;j<y+h;j++) for(let i=x;i<x+w;i++)
      if(i>=1 && i<31 && j>=1 && j<31) pixels[j*32+i]=col;
  }
  function facet(x,y,r,col) {
    for(let j=-r;j<=r;j++) {
      const n=r-Math.abs(j);
      rect(x-n,y+j,n+1,1,mix(col,j<0?1.35:.87));
      rect(x+1,y+j,n,1,mix(col,j<0?1.07:.64));
    }
    rect(x-1,y-1,2,1,light);
  }
  function star(x,y) {rect(x-2,y,5,1,light);rect(x,y-2,1,5,light);}
  function disk(x,y,r,col) {
    for(let j=-r;j<=r;j++){
      const w=Math.floor(Math.sqrt((r+.3)**2-j*j));
      rect(x-w,y+j,w*2+1,1,col);
    }
  }
  for(let j=0;j<16;j++)for(let i=0;i<16;i++)rect(i*2,j*2,2,2,g.g[j*16+i]);
  if(shape==='coin'){
    pixels.fill(null);
    disk(16,17,12,b); disk(16,15,12,a); disk(16,15,10,b);disk(16,15,9,a);
    for(let i=0;i<12;i++)rect(15+Math.round(Math.cos(i*Math.PI/6)*11),14+Math.round(Math.sin(i*Math.PI/6)*11),2,2,i<6?b:light);
    facet(16,15,7,b);facet(16,15,4,mix(a,1.15));star(9,6);
  }
  if(shape==='potion'){
    pixels.fill(null);
    disk(16,19,10,'#c4e7f4');disk(16,19,9,'#637aa2');
    rect(12,6,8,7,'#9ad2de');rect(13,2,6,5,'#ab653c');rect(10,6,12,3,'#d8f5f7');
    for(let j=-4;j<9;j++){let w=Math.floor(Math.sqrt(76-j*j));rect(16-w,19+j,2*w+1,1,j===-4?b:j>4?mix(a,.76):a);}
    rect(11,10,10,2,gold);rect(10,17,2,5,light);rect(12,15,2,2,light);rect(19,23,2,2,b);rect(17,20,1,1,light);
  }
  if(shape==='gem'){pixels.fill(null);facet(16,16,13,b);facet(16,16,9,a);facet(16,16,5,b);star(11,9);}
  if(shape==='cutgem'){ // a brilliant: flat table on top, facets running to a point
    pixels.fill(null);
    for(let j=0;j<7;j++)rect(8-j,5+j,16+j*2,1,mix(a,j<2?1.45:1.15));
    for(let j=0;j<16;j++)rect(2+Math.round(j*.88),12+j,28-2*Math.round(j*.88),1,mix(a,.95-j*.015));
    for(let j=0;j<16;j++){const w=14-Math.round(j*.88);rect(16+Math.round(w*.35),12+j,Math.max(1,Math.round(w*.65)),1,mix(b,1.25));rect(16-Math.round(w*.35),12+j,Math.max(1,Math.round(w*.35)),1,mix(a,1.3));}
    rect(2,11,28,1,mix(b,1.05));rect(10,6,8,2,light);
    for(let j=0;j<6;j++){rect(10-j,6+j,1,1,mix(b,1.2));rect(21+j,6+j,1,1,mix(b,1.2));}
    star(9,9);
  }
  if(shape==='sword'||shape==='dagger'){
    if(id==='chieftain_cleaver')for(let i=0;i<13;i++)rect(11+i,16-i,6,5,a);
    for(let i=0;i<(shape==='sword'?14:10);i++)rect(12+i,19-i,1,2,light);
    facet(11,21,4,gold);facet(11,21,2,b);rect(3,26,3,3,gold);
  }
  if(shape==='staff'||shape==='wand'){facet(22,9,6,gold);facet(22,9,4,b);star(19,6);rect(7,24,4,2,gold);}
  if(shape==='chest'){rect(13,8,6,2,b);rect(11,10,10,1,b);rect(9,20,14,3,'#573147');facet(16,21,3,gold);}
  if(shape==='helm'){rect(15,5,2,11,b);facet(16,14,3,gold);rect(15,17,2,6,a);}
  if(shape==='boots'||shape==='legs')for(let x of [10,22])facet(x,shape==='boots'?12:19,2,gold);
  if(shape==='ring'||shape==='necklace'){const y=shape==='ring'?7:24;facet(16,y,6,a);facet(16,y,4,b);star(14,y-2);}
  if(shape==='shield'||shape==='book')facet(16,15,5,b);
  if(shape==='bow'){rect(21,12,4,7,b);rect(10,14,18,1,light);facet(27,14,2,gold);}
  if(id==="long_draw"){star(24,7);rect(3,18,13,1,"#8becff");rect(6,21,8,1,"#8becff");}
  if(shape==='chestbox'){for(let x of [7,22])rect(x,8,3,20,b);facet(16,15,4,gold);}
  if(shape==='cape') {rect(8,6,16,2,b);facet(16,8,4,gold);}
  if(shape==='glove')for(let i=0;i<4;i++)rect(9+4*i,9,2,2,gold);
  if(shape==='herb')for(const [x,y] of [[8,9],[22,7],[15,13]])facet(x,y,2,'#eda6ff');
  if(id.startsWith('grubtooth_')||['gutstring_greatbow','bonecharm_wand','hexroot_staff','brasstooth_knuckles','warren_thunderer','chieftain_cleaver'].includes(id))star(6,5);
  const ctx=c.getContext('2d');
  for(let y=0;y<32;y++)for(let x=0;x<32;x++){
    const base=at(x,y), up=at(x,y-1), left=at(x-1,y), down=at(x,y+1), right=at(x+1,y);
    let col;
    if(!base){
      if(!(up||left||down||right||at(x-1,y-1)||at(x+1,y-1)))continue;
      col=ink;
    } else {
      const f=(!up||!left)?1.31:(!down||!right)?.58:up!==base?1.17:down!==base?.72:(x+y<26?1.06:x+y>37?.87:1);
      const [r,g,b]=rgb(mix(base,f));
      col='rgb('+[r,g,Math.min(255,b+(f<1?10:0))].join(',')+')';
    }
    ctx.fillStyle=col;ctx.fillRect(x,y,1,1);
  }
  return c;
}
