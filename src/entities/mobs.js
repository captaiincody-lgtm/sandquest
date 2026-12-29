import { G, rand, randi, angDiff, dist2, after } from '../core/game.js';
import { MONSTERS, RARE_RATE, SUPER_RATE } from '../data/monsters.js';
import { Sprite } from './sprite.js';
import { burst } from './fx.js';
import { dropItem, dropCoins } from './loot.js';
import { height, WATER, slopeAt } from '../world/map.js';
import { moveBody, blockedAt } from '../world/collide.js';
import { facingOf } from '../systems/combat.js';
import { gainExp, recordKill, coinBonus } from '../systems/character.js';
import { floatText } from '../ui/overlay.js';
import { bus } from '../ui/bus.js';

export class Mob {
  constructor(id, zone) { this.id = id; this.def = MONSTERS[id]; this.zone = zone; this.sp = new Sprite(id, null, { scale: this.def.size, shadow: this.def.size * 1.1 }); this.place(); }
  place() {
    const z = this.zone; let x, y, n = 0; do { const a = rand(0, 6.28), d = Math.sqrt(Math.random()) * z.r; x = z.x + Math.cos(a) * d; y = z.z + Math.sin(a) * d; } while (++n < 40 && (height(x, y) < WATER || slopeAt(x, y) > 0.7 || blockedAt(x, height(x, y) + 0.5, y, 0.8) || (G.player && Math.hypot(G.player.x - x, G.player.z - y) < 10)));
    Object.assign(this, { x, z: y, hx: x, hz: y, y: height(x, y), hp: this.def.hp, dead: 0, facing: rand(0, 6.28), state: 'idle', t: rand(0.5, 3), kx: 0, kz: 0, stun: 0, slow: 0, hurtT: 0, cd: 0, seen: 0, hop: 0, vy: 0, lift: 0 }); this.sp.visible = true; this.sp.flash(0);
  }
  calm() { if (!this.dead) { this.state = 'home'; this.seen = 0; } }
  damage(n, dir, knock, stun, slow) {
    this.hp -= n; this.hurtT = 0.16; this.seen = G.time; const k = knock * (this.def.size > 1 ? 0.85 : 1); this.kx += Math.sin(dir) * k * 1.8; this.kz += Math.cos(dir) * k * 1.8; if (stun) { this.stun = Math.max(this.stun, stun); this.state = 'chase'; } if (slow) this.slow = Math.max(this.slow, slow);
    if (this.state === 'windup' && knock >= 5) { this.state = 'chase'; this.cd = 0.6; } if (['idle', 'walk', 'home'].includes(this.state)) this.state = 'chase';
    for (const m of G.mobs) if (m !== this && m.id === this.id && !m.dead && m.def.level > 1 && dist2(m, this) < 6 && m.state === 'idle') m.state = 'chase'; // packs help each other
    if (this.hp <= 0) this.die();
  }
  die() {
    const d = this.def, p = G.p; this.dead = 0.001; this.sp.play('hurt', 0); burst(this.x, this.y + 0.6, this.z, [d.color, '#ffffff'], 22, { speed: 5, up: 5 });
    recordKill(this.id); dropCoins(Math.max(1, Math.round(randi(...d.coins) * (1 + coinBonus(this.id) / 100) * (1 + G.stats.coin / 100))), this.x, this.y, this.z);
    const got = (id, n = 1) => { dropItem(id, n, this.x, this.y, this.z); const f = p.best[this.id].found; f[id] = (f[id] || 0) + n; };
    for (const r of d.drops) if (Math.random() < r.rate) got(r.id, r.n ? randi(...r.n) : 1);
    for (const [id, rate] of [[d.rare, RARE_RATE], [d.superRare, SUPER_RATE]]) if (Math.random() < rate) { got(id); bus.emit('rare', id); }
    floatText(this.x, this.y + 2, this.z, `+${d.exp} EXP`, '#bfa6ff', 0.85); gainExp(d.exp); after(rand(9, 14), () => { if (G.mobs.includes(this)) this.place(); });
  }
  walk(dir, v, dt) { const s = v * (this.slow > 0 ? 0.4 : 1); this.facing += angDiff(dir, this.facing) * Math.min(1, dt * 10); if (this.def.move === 'hop') { this.hop = (this.hop + dt * 1.6) % 1; const air = this.hop > 0.15 && this.hop < 0.85; if (!air) return; moveBody(this, Math.sin(this.facing) * s * 1.4 * dt, Math.cos(this.facing) * s * 1.4 * dt, 0.4); } else moveBody(this, Math.sin(this.facing) * s * dt, Math.cos(this.facing) * s * dt, 0.4); }
  update(dt) {
    if (this.dead) { this.dead += dt; if (this.dead < 0.45) { this.sp.flash(0.7); this.sp.mesh.scale.y *= 0.9; this.sp.update(dt, this.x, this.y - this.dead, this.z, this.facing); } else this.sp.visible = false; return; }
    const p = G.player, d = this.def, far = dist2(this, p); if (far > 70) { this.sp.visible = false; return; } this.sp.visible = true;
    this.cd -= dt; this.t -= dt; this.hurtT -= dt; this.slow -= dt; let anim = 'idle', frame = null, moving = false;
    if (Math.abs(this.kx) + Math.abs(this.kz) > 0.2) { moveBody(this, this.kx * dt, this.kz * dt, 0.4); const f = 1 - Math.min(1, dt * 7); this.kx *= f; this.kz *= f; }
    for (const m of G.mobs) if (m !== this && !m.dead) { const q = dist2(m, this); if (q < 1 && q > 0.01) moveBody(this, (this.x - m.x) / q * dt * 1.6, (this.z - m.z) / q * dt * 1.6, 0.4); }
    if (this.stun > 0) { this.stun -= dt; anim = 'hurt'; frame = 0; }
    else {
      const home = Math.hypot(this.x - this.hx, this.z - this.hz);
      switch (this.state) {
        case 'idle': case 'walk':
          if (this.t <= 0) { this.state = this.state === 'idle' ? 'walk' : 'idle'; this.t = rand(1, 3.2); this.dir = home > 6 ? Math.atan2(this.hx - this.x, this.hz - this.z) : rand(0, 6.28); }
          if (this.state === 'walk') { this.walk(this.dir, d.speed * 0.4, dt); moving = true; }
          if (far < d.aggro && !p.dead && Math.abs(p.y - this.y) < 3.5) { this.state = 'chase'; this.cd = 0.4; floatText(this.x, this.y + 1.9, this.z, '!', '#ffd23d', 1.4); } break;
        case 'chase':
          if (p.dead || home > this.zone.r + 16 || (far > d.aggro * 2 && G.time - this.seen > 5)) { this.state = 'home'; break; }
          if (far < d.reach && this.cd <= 0) { this.state = 'windup'; this.t = d.windup; this.facing = facingOf(this, p); break; }
          if (far > d.reach * 0.75) { this.walk(facingOf(this, p), d.speed, dt); moving = true; } else this.facing += angDiff(facingOf(this, p), this.facing) * Math.min(1, dt * 8); break;
        case 'windup': anim = 'attack'; frame = this.t > d.windup * 0.5 ? 0 : 1; if (this.t <= 0) { this.state = 'strike'; this.t = d.lunge ? 0.26 : 0.16; this.landed = false; } break;
        case 'strike': anim = 'attack'; frame = 2; moveBody(this, Math.sin(this.facing) * (d.lunge || 5) * dt, Math.cos(this.facing) * (d.lunge || 5) * dt, 0.4);
          if (!this.landed && dist2(this, p) < 1.25 * d.size && Math.abs(p.y - this.y) < 1.2) { this.landed = p.hurt(d.atk * rand(0.9, 1.1), this); }
          if (this.t <= 0) { this.state = 'recover'; this.t = 0.35; } break;
        case 'recover': anim = 'attack'; frame = 3; if (this.t <= 0) { this.state = 'chase'; this.cd = d.cooldown * rand(0.8, 1.2); } break;
        case 'home': this.walk(Math.atan2(this.hx - this.x, this.hz - this.z), d.speed * 1.2, dt); moving = true; this.hp = Math.min(d.hp, this.hp + d.hp * dt * 0.4); if (home < 1.5) { this.state = 'idle'; this.t = 1; } break;
      }
    }
    if (moving) { anim = 'move'; if (d.move === 'hop') frame = Math.min(5, Math.floor(this.hop * 6)); }
    if (this.hurtT > 0) { anim = 'hurt'; frame = 0; }
    this.y = height(this.x, this.z); this.sp.play(anim, frame, this.slow > 0 ? 0.4 : 1);
    if (this.hurtT > 0) this.sp.flash(0.75); else if (this.state === 'windup') this.sp.flash(0.25 + 0.25 * Math.sin(G.time * 30), 0xff4a3c); else if (this.slow > 0) this.sp.flash(0.35, 0x7cc4ff); else this.sp.flash(0);
    this.sp.update(dt, this.x, this.y, this.z, this.facing);
  }
}
