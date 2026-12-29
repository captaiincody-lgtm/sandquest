import { clamp, lerp } from '../core/game.js';
// The hand-placed part of the world: regions, spawns, gathering areas, chests and waystones.
// x runs west to east, z runs north to south. The map spans -HALF..HALF on both.
export const SIZE = 240, HALF = 120, WATER = -1.2;
export const REGIONS = [
  { id: 'hearthmere', name: 'Hearthmere', x: 0, z: 0, r: 24, tile: 'grass', sub: 'A quiet town with a loud blacksmith' },
  { id: 'meadow', name: 'Jellygrass Meadow', x: 2, z: -54, r: 27, tile: 'meadow', sub: 'Slimes, level 1' },
  { id: 'ruins', name: 'Gnawed Ruins', x: 66, z: -12, r: 25, tile: 'moss', sub: 'Giant Rats, level 2' },
  { id: 'flats', name: 'Redfang Flats', x: -66, z: -46, r: 32, tile: 'redsand', sub: 'Coyotes, level 3' },
  { id: 'grove', name: 'Oakwhisper Grove', x: -58, z: 34, r: 24, tile: 'forest', sub: 'Lumberjacking' },
  { id: 'quarry', name: 'Old Quarry', x: 62, z: 50, r: 21, tile: 'gravel', sub: 'Mining' },
  { id: 'lake', name: 'Mirror Lake', x: 0, z: 68, r: 27, tile: 'grass', sub: 'Fishing' },
  { id: 'glade', name: 'Sageleaf Glade', x: 60, z: -76, r: 19, tile: 'forest', sub: 'Herblore' },
  { id: 'stones', name: 'The Leaning Stones', x: -74, z: 86, r: 14, tile: 'meadow', sub: 'Nobody remembers who leaned them' },
];
export const region = (id) => REGIONS.find((r) => r.id === id);
export const SPAWNS = [
  { mob: 'slime', x: 2, z: -54, r: 22, count: 11 },
  { mob: 'giant_rat', x: 66, z: -12, r: 20, count: 9 },
  { mob: 'coyote', x: -68, z: -48, r: 26, count: 9 },
];
export const GATHER = [
  { skill: 'lumberjacking', x: -58, z: 34, r: 19, count: 11 },
  { skill: 'mining', x: 62, z: 50, r: 16, count: 10 },
  { skill: 'fishing', x: 0, z: 68, r: 20, count: 7 },
  { skill: 'herblore', x: 60, z: -76, r: 15, count: 11 },
];
export const STONES = [
  { id: 'hearthmere', name: 'Hearthmere', x: 6, z: 9 }, { id: 'meadow', name: 'Jellygrass Meadow', x: -6, z: -31 }, { id: 'ruins', name: 'Gnawed Ruins', x: 43, z: -7 },
  { id: 'flats', name: 'Redfang Flats', x: -42, z: -30 }, { id: 'lake', name: 'Mirror Lake', x: 24, z: 47 },
];
export const CHESTS = [
  { id: 'c_ruins', x: 74, z: -24, y: 2.6, loot: ['mossy_band', 'dye_midnight'], coins: 60 },
  { id: 'c_mesa', x: -84, z: -62, y: 6, loot: ['scout_goggles', 'dye_ember'], coins: 150 },
  { id: 'c_stones', x: -74, z: 86, loot: ['wayfarer_charm'], coins: 100 },
  { id: 'c_lake', x: 0, z: 69, loot: ['dye_frost'], coins: 120 },
  { id: 'c_glade', x: 69, z: -88, loot: ['copper_studs'], coins: 80 },
];
export const SMITH = { x: -9, z: -7 };
export const PATHS = [[[0, 0], [2, -30], [2, -54]], [[0, 0], [30, 2], [58, -10]], [[0, 0], [-26, -14], [-48, -36]], [[0, 0], [-28, 14], [-48, 30]], [[0, 0], [14, 26], [22, 46]], [[22, 46], [42, 44], [56, 48]], [[58, -10], [54, -36], [58, -64]]];

const hash = (x, y) => { let h = Math.imul(x, 374761393) + Math.imul(y, 668265263); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
export function noise(x, y) { const X = Math.floor(x), Y = Math.floor(y), s = (t) => t * t * (3 - 2 * t), u = s(x - X), v = s(y - Y); return lerp(lerp(hash(X, Y), hash(X + 1, Y), u), lerp(hash(X, Y + 1), hash(X + 1, Y + 1), u), v); }
const smooth = (a, b, x) => { const t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
export function pathDist(x, z) {
  let best = 1e9;
  for (const p of PATHS) for (let i = 0; i < p.length - 1; i++) { const [a, b] = p[i], [c, d] = p[i + 1], dx = c - a, dz = d - b, t = clamp(((x - a) * dx + (z - b) * dz) / (dx * dx + dz * dz), 0, 1); best = Math.min(best, Math.hypot(x - a - dx * t, z - b - dz * t)); }
  return best + (noise(x * 0.25, z * 0.25) - 0.5) * 2;
}
function rawHeight(x, z) {
  let h = noise(x * 0.022 + 9, z * 0.022 + 4) * 8 - 2.6 + noise(x * 0.07, z * 0.07) * 1.5;
  h = Math.max(h, -0.5);
  const flat = (id, to, inner, outer) => { const r = region(id); h = lerp(to, h, smooth(r.r * inner, r.r * outer, Math.hypot(x - r.x, z - r.z))); };
  flat('hearthmere', 0.5, 0.95, 1.6); flat('ruins', 1.2 + noise(x * 0.1, z * 0.1) * 0.6, 0.75, 1.3); flat('quarry', 0.2, 0.8, 1.25); flat('glade', 2 + noise(x * 0.08, z * 0.08), 0.7, 1.3); flat('flats', 1.6 + noise(x * 0.06, z * 0.06) * 2, 0.7, 1.3); flat('stones', 3.4, 0.6, 1.6);
  const l = region('lake'), ld = Math.hypot((x - l.x) * 0.9, z - l.z) + (noise(x * 0.12, z * 0.12) - 0.5) * 5;
  h = lerp(-3.6, lerp(0, h, smooth(23, 36, ld)), smooth(13, 24, ld));
  h = lerp(0.1, h, smooth(3.5, 6, Math.hypot(x - 0, z - 69)));                              // island
  if (Math.abs(x - 1.5) < 5 && z > 40 && z < 68) h = Math.max(h, lerp(-1.65, h, smooth(1.4, 3, Math.abs(x - 1.5 - Math.sin(z * 0.4) * 0.8)))); // shallow causeway to it
  const e = Math.max(Math.abs(x), Math.abs(z)) - 100 + (noise(x * 0.08, z * 0.08) - 0.5) * 7;
  if (e > 0) h += (e / 10) ** 2 * 7;
  return h;
}
const N = SIZE + 1, H = new Float32Array(N * N);
for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) H[j * N + i] = rawHeight(i - HALF, j - HALF);
export const vertH = (i, j) => H[clamp(j, 0, N - 1) * N + clamp(i, 0, N - 1)];
export function height(x, z) { const X = clamp(x + HALF, 0, SIZE - 0.001), Z = clamp(z + HALF, 0, SIZE - 0.001), i = Math.floor(X), j = Math.floor(Z), u = X - i, v = Z - j; return lerp(lerp(vertH(i, j), vertH(i + 1, j), u), lerp(vertH(i, j + 1), vertH(i + 1, j + 1), u), v); }
export const slopeAt = (x, z) => Math.hypot(height(x + 0.5, z) - height(x - 0.5, z), height(x, z + 0.5) - height(x, z - 0.5));
export function tileAt(x, z) {
  const h = height(x, z), s = slopeAt(x, z), wob = (noise(x * 0.2 + 50, z * 0.2) - 0.5) * 7, fl = region('flats'), red = Math.hypot(x - fl.x, z - fl.z) + wob < fl.r * 1.12;
  if (s > 0.95) return red ? 'redrock' : 'rock';
  if (h < WATER + 0.75 && Math.hypot(x, z - 68) < 44) return 'sand';
  if (Math.hypot(x, z) + wob * 0.3 < 6.5) return 'path';
  if (pathDist(x, z) < 1.7) return Math.hypot(x, z) < 24 ? 'path' : red ? 'redsand' : 'dirt';
  for (const r of REGIONS) if (r.tile !== 'grass' && Math.hypot(x - r.x, z - r.z) + wob < r.r) return r.tile === 'moss' ? (noise(x * 0.3, z * 0.3) > 0.42 ? 'moss' : 'grass') : r.tile;
  return noise(x * 0.05 + 20, z * 0.05) > 0.62 ? 'forest' : 'grass';
}
export const regionAt = (x, z) => REGIONS.find((r) => Math.hypot(x - r.x, z - r.z) < r.r);
