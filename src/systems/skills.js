import { G, after, dist2, rand } from '../core/game.js';
import { CLASSES, SKILLS } from '../data/classes.js';
import { aimTarget, facingOf, melee, strike, blast, shoot, alive } from './combat.js';
import { arc, ring, burst } from '../entities/fx.js';
import { height } from '../world/map.js';
import { moveBody } from '../world/collide.js';
import { sfx } from '../core/audio.js';
import { bus } from '../ui/bus.js';
// What each active skill does. `m` is the damage multiplier at its current rank.
const muzzle = (p) => ({ x: p.x + Math.sin(p.facing) * 0.5, y: p.y + 0.95, z: p.z + Math.cos(p.facing) * 0.5, angle: p.facing });
const FX = {
  shield_bash(p, m) { p.dash(9, 0.16); after(0.1, () => { arc(p.x, p.y + 0.8, p.z, p.facing, 3, 120, '#ffe08a', 0.25, 0.2); melee(p, 3, 140, { mult: m, knock: 7, stun: 1.5 }); sfx('heavy'); }); },
  whirlwind(p, m) { p.spin = 0.75; for (let i = 0; i < 4; i++) after(i * 0.18, () => { if (p.dead) return; arc(p.x, p.y + 0.8, p.z, p.facing, 3.4, 360, '#ffffff', 0.2, 0.55); melee(p, 3.4, 360, { mult: m, knock: 1.5 }); sfx('swing'); }); },
  piercing_shot(p, m) { shoot('arrow', { ...muzzle(p), speed: 46, range: 26, pierce: 99, scale: 2, opt: { mult: m, knock: 5 } }); sfx('arrow'); },
  arrow_rain(p, m) {
    const t = aimTarget(p, p.facing, 18), x = t ? t.x : p.x + Math.sin(p.facing) * 8, z = t ? t.z : p.z + Math.cos(p.facing) * 8;
    for (let i = 0; i < 6; i++) after(0.15 + i * 0.22, () => { ring(x, z, 3.6, '#cfe6a8', 0.25); for (let k = 0; k < 8; k++) burst(x + rand(-2.6, 2.6), height(x, z) + 4, z + rand(-2.6, 2.6), '#ffe7b8', 1, { speed: 0, up: -14, size: 0.16, life: 0.35, grav: 20 }); for (const q of [...G.mobs]) if (alive(q) && Math.hypot(q.x - x, q.z - z) < 3.9) strike(q, { mult: m, knock: 0.3, light: true, slow: 0.4 }); sfx('arrow'); });
  },
  shadowstep(p, m) {
    const t = aimTarget(p, p.facing, 13, 1.4); burst(p.x, p.y + 0.8, p.z, ['#3a2a52', '#7d55a8'], 18, { grav: -2, speed: 2 }); sfx('step');
    if (t) { p.x = t.x; p.z = t.z; p.y = t.y + 0.2; moveBody(p, -Math.sin(t.facing) * 1.4, -Math.cos(t.facing) * 1.4); p.facing = facingOf(p, t); strike(t, { mult: m, knock: 1, stun: 0.6 }); arc(p.x, p.y + 0.8, p.z, p.facing, 2.4, 150, '#c9a6f0', 0.2); } else p.dash(26, 0.2);
    p.inv = Math.max(p.inv, 0.35); burst(p.x, p.y + 0.8, p.z, ['#3a2a52', '#7d55a8'], 18, { grav: -2, speed: 2 });
  },
  fan_of_knives(p, m) { for (let i = 0; i < 12; i++) shoot('knife', { ...muzzle(p), x: p.x, z: p.z, angle: p.facing + i * Math.PI / 6, speed: 24, range: 9, pierce: 1, opt: { mult: m, knock: 1.5 } }); sfx('swing'); },
  fireball(p, m) { shoot('fire', { ...muzzle(p), speed: 20, range: 18, splash: 3.2, scale: 1.2, opt: { mult: m, knock: 6 } }); sfx('bolt'); },
  frost_nova(p, m) { ring(p.x, p.z, 5, '#c8f0ff', 0.5); burst(p.x, p.y + 0.4, p.z, ['#c8f0ff', '#ffffff', '#7cc4ff'], 40, { speed: 9, up: 4, size: 0.18 }); melee(p, 5, 360, { mult: m, knock: 2, slow: 4 }); sfx('frost'); },
  cannonball(p, m) { shoot('ball', { ...muzzle(p), speed: 17, range: 22, vy: 5, grav: 16, splash: 3.4, scale: 1.3, opt: { mult: m, knock: 11 } }); sfx('boom'); },
  anchor_slam(p, m) { p.vy = 6; after(0.38, () => { if (!p.dead) { blast(p.x, p.z, 4.4, { mult: m, knock: 3, stun: 1.2 }, '#8fd0e0'); } }); sfx('jump'); },
};
export const skillPower = (s, r) => s.power[0] + s.power[1] * (Math.max(1, r) - 1);
export function castSkill(i) {
  const p = G.player, id = G.p.binds[i]; if (!id) return; const s = SKILLS[id], r = G.p.skills[id] || 0; if (!r || p.busy()) return;
  if ((p.cds[id] || 0) > G.time) return;
  if (G.p.res < s.cost) { sfx('deny'); bus.emit('toast', `Not enough ${CLASSES[G.p.cls].resource}`); p.cds[id] = 0; return; }
  G.p.res -= s.cost; p.cds[id] = G.time + s.cd; p.aim(16); p.act = { type: 'skill', t: 0, dur: 0.46, hit: 0.18, done: false, fire: () => FX[id](p, skillPower(s, r)) };
}
