import * as THREE from 'three';
import { G, rand } from '../core/game.js';
import { LIFE } from '../data/life.js';
import { Batch, G3, tree } from '../world/build.js';
import { height, WATER, slopeAt, CHESTS, STONES, SMITH, GATHER } from '../world/map.js';
import { addCollider, blockedAt } from '../world/collide.js';
import { tile } from '../art/index.js';
import { Sprite } from './sprite.js';
import { burst } from './fx.js';
import { dropItem, dropCoins } from './loot.js';
import { sfx } from '../core/audio.js';
import { bus } from '../ui/bus.js';

const CHIP = { lumberjacking: ['#a9713f', '#e0a94e'], mining: ['#9a938f', '#e08a4c'], fishing: ['#bfe6f0', '#fff'], herblore: ['#7fd08a', '#d9b3ff'] };
const group = (b) => { const g = b.build(new THREE.Group()); G.scene.add(g); return g; };
class Node {
  constructor(skill, x, z) {
    this.skill = skill; this.x = x; this.z = z; this.y = height(x, z); this.ready = true; this.wobble = 0; this.chip = CHIP[skill]; this.reach = skill === 'fishing' ? 4.2 : 2.1; const y = this.y; let live, spent = new Batch(), c = { x: 0, z: 0 };
    if (skill === 'lumberjacking') { live = new Batch(); tree(live, 'oak', 0, 0, 0, 1.05, x); spent.add('bark', G3.cyl(0.36, 0.33, 0.5, 7), 0, -0.1, 0); this.col = addCollider({ x, z, r: 0.42, top: y + 3 }); }
    if (skill === 'mining') { live = new Batch().add('copper', G3.blob(0.95, 0.95, 0), 0, 0.45, 0, x).add('copper', G3.blob(0.55, 1, 0), 0.75, 0.25, 0.3, z); spent.add('rock', G3.blob(0.7, 0.4, 0), 0, 0.05, 0, x).add('rock', G3.blob(0.35, 0.5, 0), 0.7, 0.05, 0.3); this.col = addCollider({ x, z, r: 0.8, top: y + 1.3 }); }
    if (skill === 'herblore') { const q = new THREE.PlaneGeometry(1.5, 1.5).translate(0, 0.72, 0), m = new THREE.MeshLambertMaterial({ map: tile('sage'), alphaTest: 0.5, side: THREE.DoubleSide }); this.live = new THREE.Group(); this.live.add(new THREE.Mesh(q, m)); const r = new THREE.Mesh(q, m); r.rotation.y = Math.PI / 2; this.live.add(r); G.scene.add(this.live); }
    if (skill === 'fishing') { this.y = WATER; this.live = new THREE.Group(); this.rings = [0, 1, 2].map(() => { const r = new THREE.Mesh(new THREE.RingGeometry(0.8, 1, 14).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: '#ecfbff', transparent: true, depthWrite: false })); this.live.add(r); return r; }); this.fish = new THREE.Mesh(new THREE.BoxGeometry(0.16, 0.2, 0.5), new THREE.MeshLambertMaterial({ color: '#7fb2c9' })); this.live.add(this.fish); G.scene.add(this.live); }
    if (live) this.live = group(live); this.spent = group(spent); for (const g of [this.live, this.spent]) g.position.set(x, this.y, z); this.spent.visible = false;
  }
  get label() { return `${LIFE[this.skill].verb}: ${LIFE[this.skill].node}`; }
  use() { G.player.gather(this); }
  deplete() { this.ready = false; this.back = G.time + LIFE[this.skill].respawn * rand(0.9, 1.2); this.live.visible = false; this.spent.visible = true; if (this.col && this.skill === 'mining') this.col.off = true; burst(this.x, this.y + 1, this.z, this.chip, 18); }
  update(dt) {
    if (!this.ready) { const p = G.player; if (G.time > this.back && Math.hypot(p.x - this.x, p.z - this.z) > 1.2) { this.ready = true; this.live.visible = true; this.spent.visible = false; this.grow = 0; if (this.col) this.col.off = false; } return; }
    if (this.grow != null) { this.grow += dt * 3; const s = Math.min(1, this.grow); this.live.scale.setScalar(s); if (s >= 1) this.grow = null; }
    this.wobble -= dt; this.live.rotation.z = this.wobble > 0 ? Math.sin(this.wobble * 50) * 0.04 : 0;
    if (this.rings) { this.rings.forEach((r, i) => { const k = (G.time * 0.5 + i / 3 + this.x) % 1; r.scale.setScalar(0.3 + k * 1.3); r.material.opacity = (1 - k) * 0.9; }); r3(this.fish, this.x); }
  }
}
const r3 = (f, o) => { const k = (G.time * 0.45 + o) % 2.4; f.visible = k < 0.6; f.position.set(Math.cos(o) * (k - 0.3) * 2, Math.sin(k / 0.6 * Math.PI) * 0.8 - 0.1, Math.sin(o) * (k - 0.3) * 2); f.rotation.set((k - 0.3) * 4, Math.PI / 2 - o, 0); };

class Chest {
  constructor(d) {
    Object.assign(this, d); this.reach = 2.3; this.y = d.y ? topAt(d.x, d.z) : height(d.x, d.z); this.ready = true;
    this.base = group(new Batch().add('darkwood', G3.box(1.1, 0.55, 0.75)).add('metal', G3.box(0.2, 0.3, 0.8), 0, 0.3, 0).add('metal', G3.box(1.16, 0.08, 0.8), 0, 0.5, 0)); this.lid = group(new Batch().add('darkwood', G3.box(1.1, 0.35, 0.75), 0, 0, 0.375).add('metal', G3.box(0.2, 0.37, 0.8), 0, 0, 0.375));
    this.base.position.set(d.x, this.y, d.z); this.lid.position.set(d.x, this.y + 0.57, d.z - 0.375); addCollider({ x: d.x, z: d.z, hx: 0.5, hz: 0.35, top: this.y + 0.85 });
  }
  get label() { return 'Open chest'; }
  sync() { this.ready = !G.p.chests.includes(this.id); this.lid.rotation.x = this.ready ? 0 : -1.9; }
  use() { G.p.chests.push(this.id); this.sync(); sfx('chest'); burst(this.x, this.y + 1, this.z, ['#ffe08a', '#fff'], 24, { up: 6 }); dropCoins(this.coins, this.x, this.y + 0.6, this.z); this.loot.forEach((id) => dropItem(id, 1, this.x, this.y + 0.6, this.z)); bus.emit('chest'); }
}
import { ground } from '../world/collide.js';
const topAt = (x, z) => ground(x, z, 99);

class Waystone {
  constructor(d) { Object.assign(this, d); this.reach = 2.4; this.y = height(d.x, d.z); this.ready = true; this.g = group(new Batch().add('brick', G3.cyl(0.9, 0.8, 0.3, 8), 0, -0.05, 0).add('stonegem', G3.box(0.8, 2.3, 0.6), 0, 0.2, 0).add('brick', G3.box(1, 0.25, 0.8), 0, 2.4, 0)); this.g.position.set(d.x, this.y, d.z); addCollider({ x: d.x, z: d.z, r: 0.6, top: this.y + 2.5 }); }
  get label() { return G.p.stones.includes(this.id) ? 'Rest at waystone' : 'Awaken waystone'; }
  use() { const first = !G.p.stones.includes(this.id); if (first) G.p.stones.push(this.id); G.p.way = this.id; G.p.hp = G.stats.hp; G.p.res = G.stats.res; burst(this.x, this.y + 1.4, this.z, ['#5fe0d0', '#d8fff8'], 30, { grav: -2, speed: 2, up: 3, life: 1 }); sfx('discover'); bus.emit('toast', first ? 'Waystone awakened. You will return here if you fall.' : 'Rested. Health restored and return point set.'); bus.emit('rest'); }
  update() { if (Math.random() < 0.02) burst(this.x + rand(-0.5, 0.5), this.y + 1, this.z + rand(-0.5, 0.5), '#5fe0d0', 1, { grav: -1.5, speed: 0.2, up: 0.6, life: 1.4, size: 0.09 }); }
}
class Smith {
  constructor() { this.x = SMITH.x; this.z = SMITH.z; this.y = height(this.x, this.z); this.reach = 2.6; this.ready = true; this.name = 'Brannoc'; this.title = 'Blacksmith'; this.sp = new Sprite('blacksmith'); this.facing = 0.3; addCollider({ x: this.x, z: this.z, r: 0.45, top: this.y + 1.8 }); this.wt = 0; }
  get label() { return `Talk to ${this.name}`; }
  use() { bus.emit('shop'); }
  update(dt) { const near = Math.hypot(G.player.x - this.x, G.player.z - this.z) < 5; if (near) { this.facing = Math.atan2(G.player.x - this.x, G.player.z - this.z); this.sp.play('idle'); } else { this.facing = 2.2; this.sp.play('work'); const f = Math.floor(this.sp.t * 4) % 4; if (f === 2 && this.wt !== 2) burst(this.x + 1.3, this.y + 1.2, this.z - 1, ['#ffc84a', '#ff8a2e'], 5, { speed: 2.5 }); this.wt = f; } this.sp.update(dt, this.x, this.y, this.z, this.facing); }
}
export function spawnThings() {
  for (const g of GATHER) { const put = []; for (let n = 0; n < 600 && put.length < g.count; n++) {
    const a = rand(0, 6.28), d = Math.sqrt(Math.random()) * g.r, x = g.x + Math.cos(a) * d, z = g.z + Math.sin(a) * d, h = height(x, z);
    const ok = g.skill === 'fishing' ? h < WATER - 0.8 && h > WATER - 1.5 : slopeAt(x, z) < 0.6 && h > WATER + 0.3 && !blockedAt(x, h + 0.5, z, 1.1); if (!ok || put.some((q) => Math.hypot(q.x - x, q.z - z) < (g.skill === 'lumberjacking' ? 5 : 4))) continue; const q = new Node(g.skill, x, z); put.push(q); G.nodes.push(q); } }
  CHESTS.forEach((c) => G.chests.push(new Chest(c))); STONES.forEach((s) => G.stones.push(new Waystone(s))); G.npcs.push(new Smith());
}
export function nearest() { const p = G.player; let best = null, bd = 1e9; for (const t of [...G.npcs, ...G.chests, ...G.stones, ...G.nodes]) { if (!t.ready) continue; const d = Math.hypot(t.x - p.x, t.z - p.z); if (d < t.reach && d < bd && Math.abs(t.y - p.y) < 2.4) { bd = d; best = t; } } return best; }
export function updateThings(dt) { for (const t of [...G.nodes, ...G.stones, ...G.npcs]) t.update(dt); if (Math.random() < dt * 6) burst(G.forgePos.x, G.forgePos.y, G.forgePos.z, ['#8a8590', '#a9a4ad'], 1, { grav: -2, speed: 0.4, up: 1, size: 0.35, life: 2.2 }); G.forge.intensity = 34 + Math.sin(G.time * 13) * 4 + Math.sin(G.time * 7.3) * 5; G.water.material.map.offset.set(Math.floor(G.time * 4) / 32 / 2, Math.sin(G.time * 0.4) * 0.06); }
