import { height, HALF, WATER } from './map.js';
import { clamp } from '../core/game.js';
// Upright cylinders and axis-aligned boxes. Anything shorter than your feet can be stood on.
const CELL = 8, grid = new Map(), key = (i, j) => i * 1000 + j;
export function addCollider(c) {
  const rx = c.r ?? c.hx, rz = c.r ?? c.hz;
  for (let i = Math.floor((c.x - rx - 1) / CELL); i <= Math.floor((c.x + rx + 1) / CELL); i++) for (let j = Math.floor((c.z - rz - 1) / CELL); j <= Math.floor((c.z + rz + 1) / CELL); j++) { const k = key(i, j); if (!grid.has(k)) grid.set(k, []); grid.get(k).push(c); }
  return c;
}
export const near = (x, z) => grid.get(key(Math.floor(x / CELL), Math.floor(z / CELL))) || [];
const inside = (c, x, z, pad) => c.r != null ? Math.hypot(x - c.x, z - c.z) < c.r + pad : Math.abs(x - c.x) < c.hx + pad && Math.abs(z - c.z) < c.hz + pad;
export const blockedAt = (x, y, z, pad = 0) => near(x, z).some((c) => !c.off && y < c.top && inside(c, x, z, pad));
export function ground(x, z, y) { let g = height(x, z); for (const c of near(x, z)) if (!c.off && c.top <= y + 0.45 && c.top > g && inside(c, x, z, 0.12)) g = c.top; return g; }
export function moveBody(e, dx, dz, r = 0.35, swim = false) {
  const len = Math.hypot(dx, dz); if (len < 1e-6) return;
  const steps = Math.ceil(len / 0.3);
  for (let s = 0; s < steps; s++) {
    const ok = (x, z) => { const h = height(x, z), up = h - Math.max(height(e.x, e.z), 0 - 99); return (h <= e.y + 0.02 || up <= (len / steps) * 1.15) && (swim || h > WATER - 0.62); };
    let nx = e.x + dx / steps, nz = e.z + dz / steps;
    if (!ok(nx, nz)) { if (ok(nx, e.z)) nz = e.z; else if (ok(e.x, nz)) nx = e.x; else { nx = e.x; nz = e.z; } }
    for (const c of near(nx, nz)) {
      if (c.off || e.y >= c.top - 0.45) continue;
      if (c.r != null) { const ox = nx - c.x, oz = nz - c.z, d = Math.hypot(ox, oz) || 0.001, m = c.r + r; if (d < m) { nx = c.x + ox / d * m; nz = c.z + oz / d * m; } }
      else { const ox = nx - c.x, oz = nz - c.z, px = c.hx + r - Math.abs(ox), pz = c.hz + r - Math.abs(oz); if (px > 0 && pz > 0) { if (px < pz) nx = c.x + Math.sign(ox || 1) * (c.hx + r); else nz = c.z + Math.sign(oz || 1) * (c.hz + r); } }
    }
    e.x = clamp(nx, -HALF + 3, HALF - 3); e.z = clamp(nz, -HALF + 3, HALF - 3);
  }
}
