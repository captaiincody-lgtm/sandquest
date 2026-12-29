import * as THREE from 'three';
import { G, rand, angDiff, dist2 } from '../core/game.js';
import { recalc } from './character.js';
import { burst, arc, ring } from '../entities/fx.js';
import { height } from '../world/map.js';
import { blockedAt } from '../world/collide.js';
import { sfx } from '../core/audio.js';
import { floatText } from '../ui/overlay.js';

export const alive = (m) => !m.dead && m.hp > 0;
export const facingOf = (a, b) => Math.atan2(b.x - a.x, b.z - a.z);
// Nearest enemy near the direction you are aiming; anything within arm's reach counts.
export function aimTarget(from, dir, range, cone = 1.1) {
  let best = null, bs = 1e9;
  for (const m of G.mobs) { if (!alive(m)) continue; const d = dist2(from, m); if (d > range) continue; const a = Math.abs(angDiff(facingOf(from, m), dir)); if (a > cone && d > 3) continue; const s = d + a * 5; if (s < bs) { bs = s; best = m; } }
  return best;
}
export function strike(m, { mult = 1, knock = 2, stun = 0, slow = 0, from = G.player, light = false } = {}) {
  if (!alive(m)) return;
  const s = G.stats, crit = Math.random() * 100 < s.crit, dir = facingOf(from, m), behind = Math.cos(m.facing - dir) > 0.35;
  let dmg = s.atk * mult * rand(0.92, 1.08) - m.def.def * 0.6; if (crit) dmg *= 1.5 + s.critDmg / 200; if (behind) dmg *= 1 + s.backstab / 100; dmg = Math.max(1, Math.round(dmg));
  m.damage(dmg, dir, knock, stun, slow);
  floatText(m.x, m.y + 1.5 * m.def.size, m.z, dmg, crit ? '#ffd23d' : '#ffffff', crit ? 1.45 : 1);
  burst(m.x, m.y + 0.7, m.z, [m.def.color, '#ffffff'], crit ? 14 : 7, { speed: 4 }); sfx(crit ? 'crit' : 'hit');
  if (s.lifesteal) G.p.hp = Math.min(s.hp, G.p.hp + dmg * s.lifesteal / 100);
  if (!light) { G.hitstop = Math.max(G.hitstop, crit ? 0.06 : 0.035); G.shake = Math.max(G.shake, crit ? 0.22 : 0.1); }
}
export function melee(o, range, deg, opt) {
  let n = 0; const half = deg * Math.PI / 360;
  for (const m of [...G.mobs]) { const d = dist2(o, m); if (!alive(m) || d > range + 0.45 * m.def.size || Math.abs(m.y - o.y) > 2.2) continue; if (deg < 360 && d > 0.8 && Math.abs(angDiff(facingOf(o, m), o.facing)) > half + 0.2) continue; strike(m, opt); n++; }
  return n;
}
export function blast(x, z, r, opt, color = '#ff9a3d') { const o = { x, z }; const y = height(x, z); ring(x, z, r, color, 0.35); burst(x, y + 0.6, z, [color, '#fff2b0', '#5a4a52'], 26, { speed: 8, up: 7, size: 0.2, life: 0.6 }); sfx('boom'); G.shake = Math.max(G.shake, 0.35); for (const m of [...G.mobs]) if (alive(m) && dist2(o, m) < r + 0.4) strike(m, { ...opt, from: o }); }

const box = new THREE.BoxGeometry(1, 1, 1), M = (c) => new THREE.MeshBasicMaterial({ color: c });
const LOOK = { arrow: [[0.07, 0.07, 0.9], M('#ffe7b8'), '#fff2cf'], bolt: [[0.34, 0.34, 0.34], M('#7cc4ff'), '#7cc4ff'], spark: [[0.22, 0.22, 0.22], M('#e2a6ff'), '#e2a6ff'], bullet: [[0.13, 0.13, 0.34], M('#ffd98a'), '#c9c2bb'], fire: [[0.5, 0.5, 0.5], M('#ff8a2e'), '#ffc84a'], knife: [[0.08, 0.05, 0.55], M('#eaf2f5'), '#b79ad6'], ball: [[0.5, 0.5, 0.5], M('#3b3f4a'), '#8a8078'] };
export function shoot(kind, { x, y, z, angle, speed = 20, range = 15, vy = 0, grav = 0, pierce = 0, splash = 0, scale = 1, opt = {} }) {
  const [s, m, trail] = LOOK[kind], o = new THREE.Mesh(box, m); o.scale.set(...s.map((v) => v * scale)); G.scene.add(o);
  G.shots.push({ o, x, y, z, vx: Math.sin(angle) * speed, vz: Math.cos(angle) * speed, vy, grav, left: range, pierce, splash, trail, opt, hit: new Set(), tt: 0, scale });
}
export const clearShots = () => { G.shots.forEach((s) => G.scene.remove(s.o)); G.shots.length = 0; };
export function updateShots(dt) {
  for (let i = G.shots.length - 1; i >= 0; i--) {
    const s = G.shots[i]; let end = false; const sp = Math.hypot(s.vx, s.vz), n = Math.max(1, Math.ceil(sp * dt / 0.4));
    for (let k = 0; k < n && !end; k++) {
      const h = dt / n; s.x += s.vx * h; s.z += s.vz * h; s.vy -= s.grav * h; s.y += s.vy * h; s.left -= sp * h;
      const gy = height(s.x, s.z); if (!s.grav && s.y < gy + 0.45) s.y = gy + 0.45; // straight shots hug rising ground
      if (s.left <= 0 || s.y < gy + 0.1 || blockedAt(s.x, s.y, s.z)) { end = true; break; }
      for (const m of G.mobs) if (alive(m) && !s.hit.has(m) && Math.hypot(m.x - s.x, m.z - s.z) < 0.6 * m.def.size + 0.15 * s.scale && s.y > m.y - 0.3 && s.y < m.y + 1.9) { s.hit.add(m); if (s.splash) { end = true; break; } strike(m, { ...s.opt, from: { x: s.x - s.vx, z: s.z - s.vz } }); if (s.pierce-- <= 0) { end = true; break; } }
    }
    s.tt -= dt; if (s.tt <= 0) { s.tt = 0.03; burst(s.x, s.y, s.z, s.trail, 1, { speed: 0.3, up: 0.3, size: 0.12 * s.scale, life: 0.25, grav: 0, spread: 0.05 }); }
    if (end) { if (s.splash) blast(s.x, s.z, s.splash, s.opt, s.trail); else burst(s.x, s.y, s.z, s.trail, 5, { speed: 2, up: 2 }); G.scene.remove(s.o); G.shots.splice(i, 1); continue; }
    s.o.position.set(s.x, s.y, s.z); s.o.rotation.set(0, Math.atan2(s.vx, s.vz), 0);
  }
}
export { arc, recalc };
