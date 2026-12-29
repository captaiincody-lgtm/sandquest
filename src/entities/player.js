import { G, clamp, angDiff, after } from '../core/game.js';
import { down, hit } from '../core/input.js';
import { WEAPONS } from '../data/classes.js';
import { ITEMS } from '../data/items.js';
import { LIFE, lifeSpeed, lifeDouble } from '../data/life.js';
import { Sprite } from './sprite.js';
import { burst, arc } from './fx.js';
import { dropItem } from './loot.js';
import { ground, moveBody } from '../world/collide.js';
import { height, WATER, STONES } from '../world/map.js';
import { aimTarget, facingOf, melee, shoot } from '../systems/combat.js';
import { castSkill } from '../systems/skills.js';
import { weaponType, useItem, gainLife } from '../systems/character.js';
import { floatText } from '../ui/overlay.js';
import { bus } from '../ui/bus.js';
import { sfx } from '../core/audio.js';

const RUN = 6.2, JUMP = 8.6, GRAV = 24;
export class Player {
  constructor(x, z) { Object.assign(this, { x, z, y: height(x, z), vy: 0, facing: Math.PI, inv: 0, act: null, queue: null, cds: {}, combo: 0, rollAt: 0, air: false, coyote: 0, dead: 0, kx: 0, kz: 0, hurtT: 0, spin: 0, stepT: 0, name: 'player' }); this.sp = null; this.refreshLook(); }
  refreshLook() { const id = `${G.p.cls}_${weaponType()}`, k = id + (G.p.dye || ''); if (k === this.look) return; this.look = k; if (this.sp) this.sp.setSheet(id, G.p.dye); else this.sp = new Sprite(id, G.p.dye); }
  busy() { return this.dead || (this.act && this.act.type !== 'gather'); }
  wish() { let x = (down('right') ? 1 : 0) - (down('left') ? 1 : 0), z = (down('down') ? 1 : 0) - (down('up') ? 1 : 0); if (!x && !z) return null; return G.cam.yaw + Math.atan2(x, z); }
  aim(range) { const w = this.wish(), t = aimTarget(this, w ?? this.facing, range); this.target = t; this.facing = t ? facingOf(this, t) : w ?? this.facing; return t; }
  dash(speed, time) { this.dashV = speed; this.dashT = time; this.dashA = this.facing; }
  attack(heavy) {
    const wt = weaponType(), base = WEAPONS[wt], w = heavy ? { ...base, ...base.heavy } : base, sp = 1 + G.stats.atkSpeed / 100, range = w.range * (1 + G.stats.range / 100);
    const t = this.aim(w.kind === 'melee' ? range + 2 : range); this.combo = this.act || G.time - this.lastAtk < 0.5 ? (this.combo + 1) % 3 : 0; const flip = this.combo % 2;
    if (w.kind === 'melee' && t && Math.hypot(t.x - this.x, t.z - this.z) > 1.4) this.dash(heavy ? 9 : 6, 0.12);
    this.act = { type: heavy ? 'heavy' : 'attack', t: 0, dur: w.time / sp, hit: w.hit / sp, done: false, fire: () => {
      const mult = w.mult * (heavy ? 1 + G.stats.heavy / 100 : 1) * (this.combo === 2 && !heavy ? 1.25 : 1), opt = { mult, knock: w.knock };
      if (w.kind === 'melee') { arc(this.x, this.y + 0.75 + flip * 0.2, this.z, this.facing, range, w.arc, heavy ? '#ffe08a' : '#ffffff', heavy ? 0.24 : 0.16); melee(this, range, w.arc, opt); sfx(heavy ? 'heavy' : 'swing'); if (heavy) G.shake = Math.max(G.shake, 0.18); return; }
      if (this.target && !this.target.dead) this.facing = facingOf(this, this.target);
      const n = w.count || 1; for (let i = 0; i < n; i++) shoot(w.proj, { x: this.x + Math.sin(this.facing) * 0.5, y: this.y + 0.95, z: this.z + Math.cos(this.facing) * 0.5, angle: this.facing + (i - (n - 1) / 2) * (w.spread || 0) * Math.PI / 180, speed: w.speed, range, pierce: w.pierce || 0, splash: w.splash || 0, scale: w.scale || 1, opt }); sfx(w.proj);
    } };
    this.lastAtk = G.time + w.time;
  }
  roll() { if (G.time < this.rollAt || this.dead) return; const w = this.wish(); if (w != null) this.facing = w; this.act = { type: 'roll', t: 0, dur: 0.44 }; this.inv = Math.max(this.inv, 0.34); this.rollAt = G.time + 0.44 + 0.35 / (1 + G.stats.rollCd / 100 * 2); this.queue = null; sfx('roll'); burst(this.x, this.y + 0.1, this.z, '#d8c8a8', 6, { speed: 2, up: 1.5 }); }
  hurt(dmg, from) {
    if (this.inv > 0 || this.dead) return false; dmg = Math.max(1, Math.round(dmg * 60 / (60 + G.stats.def * 2))); G.p.hp -= dmg; this.inv = 0.6; this.hurtT = 0.22; const a = facingOf(from, this); this.kx = Math.sin(a) * 6; this.kz = Math.cos(a) * 6; if (this.act?.type === 'gather') this.act = null;
    G.shake = 0.35; sfx('hurt'); floatText(this.x, this.y + 2, this.z, dmg, '#ff6a5e', 1.15); burst(this.x, this.y + 0.9, this.z, '#ff6a5e', 8); bus.emit('hurt');
    if (G.p.hp <= 0) { G.p.hp = 0; this.dead = 0.001; this.act = null; sfx('die'); bus.emit('died'); after(2.8, () => this.respawn()); }
    return true;
  }
  respawn() { const s = STONES.find((q) => q.id === G.p.way) || STONES[0]; Object.assign(this, { x: s.x, z: s.z + 1.8, dead: 0, vy: 0, inv: 2, act: null }); this.y = height(this.x, this.z); G.p.hp = G.stats.hp; G.p.res = G.stats.res; for (const m of G.mobs) m.calm(); bus.emit('respawn'); }
  gather(node) { const l = LIFE[node.skill]; this.facing = facingOf(this, node); this.act = { type: 'gather', node, t: 0, dur: l.time / lifeSpeed(G.p.life[node.skill].lv), tick: 0 }; }
  finishGather(node) {
    const l = LIFE[node.skill], n = Math.random() < lifeDouble(G.p.life[node.skill].lv) ? 2 : 1; const a = facingOf(node, this), d = node.skill === 'fishing' ? 0.9 : 0.6;
    const px = node.skill === 'fishing' ? this.x : node.x + Math.sin(a) * d, pz = node.skill === 'fishing' ? this.z : node.z + Math.cos(a) * d; dropItem(l.item, n, px, Math.max(this.y, height(px, pz)), pz); gainLife(node.skill, l.exp); floatText(this.x, this.y + 2.1, this.z, `+${l.exp} ${l.name}`, '#a9ecc0', 0.8); sfx('gather'); node.deplete();
  }
  update(dt) {
    const s = G.stats, p = G.p; this.inv -= dt; this.hurtT -= dt; this.spin -= dt; p.played += dt;
    if (this.dead) { this.dead += dt; this.sp.play('hurt', 0); this.fall(dt); this.sp.flash(Math.min(0.6, this.dead * 0.3), 0x2a1d2b); this.sp.update(dt, this.x, this.y, this.z, this.facing); return; }
    p.hp = Math.min(s.hp, p.hp + s.hpRegen * dt); p.res = Math.min(s.res, p.res + s.resRegen * dt);
    if (hit('roll')) this.roll();
    if (hit('attack')) this.queue = ['attack', G.time]; else if (hit('heavy')) this.queue = ['heavy', G.time];
    for (let i = 0; i < 6; i++) if (hit('Digit' + (i + 1)) || hit('Numpad' + (i + 1))) this.queue = ['skill', G.time, i];
    if (hit('potion')) this.quick(['lake_trout', 'health_potion'], 'hp'); if (hit('tonic')) this.quick(['vigor_tonic'], 'res');
    if (!this.busy()) { if (this.queue && G.time - this.queue[1] < 0.35) { const [k, , i] = this.queue; this.queue = null; this.act = null; k === 'skill' ? castSkill(i) : this.attack(k === 'heavy'); } else if (down('attack')) this.attack(false); }
    const w = this.wish(), a = this.act; let sp = RUN * (1 + s.speed / 100), mv = 0;
    if (a?.type === 'gather' && (w != null || hit('jump'))) this.act = null;
    if (this.act) {
      const A = this.act; A.t += dt;
      if (A.type === 'roll') { const v = 12 * (1 - A.t / A.dur * 0.45); moveBody(this, Math.sin(this.facing) * v * dt, Math.cos(this.facing) * v * dt); }
      else if (A.type === 'gather') { const l = LIFE[A.node.skill]; A.tick -= dt; if (A.tick <= 0) { A.tick = 0.5; sfx(l.sfx); burst(A.node.x, A.node.y + 0.8, A.node.z, A.node.chip, 5, { speed: 2.5 }); A.node.wobble = 0.25; } if (!A.node.ready) this.act = null; else if (A.t >= A.dur) { this.act = null; this.finishGather(A.node); } }
      else { sp *= A.type === 'heavy' ? 0.25 : 0.45; if (!A.done && A.t >= A.hit) { A.done = true; A.fire(); } }
      if (this.act && A.type !== 'gather' && A.t >= A.dur) this.act = null;
    }
    if (w != null && this.act?.type !== 'roll') { const slow = height(this.x, this.z) < WATER - 0.1 && this.y < WATER ? 0.65 : 1; moveBody(this, Math.sin(w) * sp * slow * dt, Math.cos(w) * sp * slow * dt); mv = 1; if (!this.act) this.facing += angDiff(w, this.facing) * Math.min(1, dt * 18); }
    if (this.dashT > 0) { this.dashT -= dt; moveBody(this, Math.sin(this.dashA) * this.dashV * dt, Math.cos(this.dashA) * this.dashV * dt); }
    if (Math.abs(this.kx) + Math.abs(this.kz) > 0.1) { moveBody(this, this.kx * dt, this.kz * dt); this.kx *= 1 - Math.min(1, dt * 9); this.kz *= 1 - Math.min(1, dt * 9); }
    this.coyote = this.air ? this.coyote - dt : 0.1; if (hit('jump') && this.coyote > 0 && this.act?.type !== 'roll') { this.vy = JUMP; this.air = true; this.coyote = 0; sfx('jump'); }
    this.fall(dt);
    // animation
    const S = this.sp, A = this.act;
    if (A && A.type === 'roll') S.play('roll', Math.min(3, Math.floor(A.t / A.dur * 4)));
    else if (A && A.type === 'gather') { const q = (A.t % 0.5) / 0.5; S.play('attack', q < 0.4 ? 0 : q < 0.55 ? 1 : q < 0.8 ? 2 : 3); }
    else if (A) S.play(A.type === 'attack' ? 'attack' : 'heavy', A.t < A.hit * 0.6 ? 0 : A.t < A.hit ? 1 : A.t < A.hit + (A.dur - A.hit) * 0.6 ? 2 : 3);
    else if (this.hurtT > 0) S.play('hurt', 0); else if (this.air) S.play('jump', 0); else if (mv) { S.play('run', null, 1 + s.speed / 100); this.stepT -= dt; if (this.stepT < 0) { this.stepT = 0.27; burst(this.x, this.y + 0.05, this.z, this.y < WATER ? '#bfe6f0' : '#d8c8a8', 2, { speed: 1, up: 1.4, size: 0.1, life: 0.3 }); } } else S.play('idle');
    if (this.spin > 0) { this.facing += dt * 24; S.play('attack', 1); }
    S.flash(this.hurtT > 0 ? 0.65 : 0); S.mesh.visible = !(this.inv > 0 && this.hurtT <= 0 && this.act?.type !== 'roll' && Math.floor(G.time * 18) % 2); S.update(dt, this.x, this.y, this.z, this.facing);
  }
  fall(dt) { this.vy -= GRAV * dt; this.y += this.vy * dt; const g = ground(this.x, this.z, this.y - this.vy * dt); if (this.y <= g || (!this.air && this.vy <= 0 && this.y - g < 0.35)) { if (this.air && this.vy < -7) { sfx('land'); burst(this.x, g, this.z, '#d8c8a8', 6, { speed: 2.4, up: 1.4 }); } this.y = g; this.vy = 0; this.air = false; } else this.air = true; }
  quick(ids, stat) { const it = G.p.bag.find((b) => ids.includes(b.id)); if (!it) { bus.emit('toast', stat === 'hp' ? 'No healing items' : 'No tonics'); sfx('deny'); return; } if (useItem(it)) { const d = ITEMS[it.id]; floatText(this.x, this.y + 2, this.z, '+' + d.use[stat], stat === 'hp' ? '#7ee08a' : '#8fc7ff', 1); burst(this.x, this.y + 0.8, this.z, stat === 'hp' ? '#7ee08a' : '#8fc7ff', 12, { grav: -3, speed: 1.4, up: 2 }); } }
}
export { clamp };
