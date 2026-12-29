import * as THREE from 'three';
import { G, rand } from '../core/game.js';
import { ground } from '../world/collide.js';
import { iconTexture } from '../art/index.js';
import { ITEMS, RARITY } from '../data/items.js';
import { COINS, split } from '../core/coins.js';
import { addItem, lootLine } from '../systems/character.js';
import { sfx } from '../core/audio.js';
import { bus } from '../ui/bus.js';
const geo = new THREE.PlaneGeometry(1, 1).translate(0, 0.5, 0), matCache = {};
const mat = (key, spec) => (matCache[key] ||= new THREE.MeshBasicMaterial({ map: iconTexture(key, spec), alphaTest: 0.5, side: THREE.DoubleSide }));
const RANGE = 3; let fullAt = -9;
function spawn(o, x, y, z, material, size) {
  const m = new THREE.Mesh(geo, material); m.scale.setScalar(size); G.scene.add(m); const a = rand(0, 6.28), s = rand(1, 3);
  G.loot.push(Object.assign(o, { m, x, y: y + 0.6, z, vx: Math.cos(a) * s, vz: Math.sin(a) * s, vy: rand(4, 6.5), t: 0, size }));
  if (o.id && ['epic', 'legendary'].includes(ITEMS[o.id].rarity)) { o.beam = new THREE.Mesh(new THREE.BoxGeometry(0.3, 9, 0.3).translate(0, 4.5, 0), new THREE.MeshBasicMaterial({ color: RARITY[ITEMS[o.id].rarity], transparent: true, opacity: 0.45, depthWrite: false })); G.scene.add(o.beam); }
}
export const dropItem = (id, n, x, y, z) => spawn({ id, n }, x, y, z, mat(id, ITEMS[id].icon), 0.75);
export function dropCoins(n, x, y, z) {
  for (const [tier, q] of split(n)) { const parts = Math.min(q, 4); let left = q; for (let i = 0; i < parts; i++) { const k = i === parts - 1 ? left : Math.floor(q / parts); left -= k; const c = COINS[tier]; spawn({ coins: k * c.worth }, x, y, z, mat('coin' + tier, ['coin', c.color, shade(c.color)]), 0.5); } }
}
const shade = (h) => '#' + [1, 3, 5].map((i) => Math.round(parseInt(h.slice(i, i + 2), 16) * 0.65).toString(16).padStart(2, '0')).join('');
const kill = (i) => { const l = G.loot[i]; G.scene.remove(l.m); if (l.beam) G.scene.remove(l.beam); G.loot.splice(i, 1); };
export const clearLoot = () => { while (G.loot.length) kill(0); };
export function updateLoot(dt) {
  const pl = G.player;
  for (let i = G.loot.length - 1; i >= 0; i--) {
    const l = G.loot[i]; l.t += dt; const dx = pl.x - l.x, dy = pl.y + 0.8 - l.y, dz = pl.z - l.z, d = Math.hypot(dx, dy, dz);
    if (l.zoom) {
      l.zoom += dt; const v = 7 + l.zoom * 45; l.x += dx / d * Math.min(d, v * dt); l.y += dy / d * Math.min(d, v * dt); l.z += dz / d * Math.min(d, v * dt);
      if (d < 0.5 + v * dt) {
        if (l.coins) { G.p.coins += l.coins; sfx('coin'); bus.emit('coins', l.coins); kill(i); continue; }
        if (addItem(l.id, l.n)) { sfx(ITEMS[l.id].rarity === 'common' ? 'pickup' : 'rare'); bus.emit('loot', lootLine({ id: l.id }, l.n)); kill(i); continue; }
        l.zoom = 0; l.t = 0; l.vy = 3; if (G.time - fullAt > 4) { fullAt = G.time; bus.emit('toast', 'Your bag is full'); sfx('deny'); }
      }
    } else {
      l.vy -= 20 * dt; l.x += l.vx * dt; l.z += l.vz * dt; l.y += l.vy * dt; const g = ground(l.x, l.z, l.y) + 0.05;
      if (l.y < g) { l.y = g; l.vy = Math.abs(l.vy) > 2 ? -l.vy * 0.4 : 0; l.vx *= 0.5; l.vz *= 0.5; }
      if (l.t > 0.7 && d < RANGE && !pl.dead) l.zoom = 0.001;
      if (l.t > 180 && !l.beam) { kill(i); continue; }
    }
    l.m.position.set(l.x, l.y + (l.zoom ? 0 : Math.max(0, Math.sin(l.t * 3)) * 0.12), l.z); l.m.rotation.y = G.cam.yaw; l.m.scale.setScalar(l.size * (l.zoom ? Math.max(0.5, Math.min(1, d / 2)) : 1));
    if (l.beam) { l.beam.position.set(l.x, l.y, l.z); l.beam.rotation.y = l.t; }
  }
}
