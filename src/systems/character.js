import { G } from '../core/game.js';
import { CLASSES, SKILLS } from '../data/classes.js';
import { ITEMS, itemStats, itemName, RARITY } from '../data/items.js';
import { MONSTERS, RANKS, COIN_PER_RANK } from '../data/monsters.js';
import { LIFE, lifeNeed } from '../data/life.js';
import { sfx } from '../core/audio.js';
import { bus } from '../ui/bus.js';

export const BAG_SLOTS = 50;
export const expNeed = (lv) => Math.round(50 * Math.pow(lv, 1.55));
export function recalc() {
  const p = G.p, c = CLASSES[p.cls], s = { hp: 0, res: 0, atk: 0, def: 0, crit: 0, critDmg: 0, atkSpeed: 0, speed: 0, hpRegen: 0, resRegen: 0, coin: 0, lifesteal: 0, range: 0, heavy: 0, backstab: 0, rollCd: 0, atkPct: 0, defPct: 0, hpPct: 0, resPct: 0 };
  const add = (o, k = 1) => { for (const n in o) s[n] += o[n] * k; };
  add(c.base); add(c.grow, p.level - 1);
  for (const it of Object.values(p.equip)) if (it) add(itemStats(it));
  for (const id in p.skills) if (SKILLS[id].type === 'passive') add(SKILLS[id].mods, p.skills[id]);
  s.atk = Math.round(s.atk * (1 + s.atkPct / 100)); s.def = Math.round(s.def * (1 + s.defPct / 100)); s.hp = Math.round(s.hp * (1 + s.hpPct / 100)); s.res = Math.round(s.res * (1 + s.resPct / 100));
  G.stats = s; p.hp = Math.min(p.hp, s.hp); p.res = Math.min(p.res, s.res); return s;
}
export const weaponType = () => { const w = G.p.equip.main; return w ? ITEMS[w.id].weapon : CLASSES[G.p.cls].weapons[0]; };
export function gainExp(n) {
  const p = G.p; p.exp += n; let up = false;
  while (p.exp >= expNeed(p.level)) { p.exp -= expNeed(p.level); p.level++; p.sp++; up = true; }
  if (up) { recalc(); p.hp = G.stats.hp; p.res = G.stats.res; sfx('level'); bus.emit('level', p.level); }
}
// Inventory
export const canStack = (a, b) => a.id === b.id && (a.plus || 0) === (b.plus || 0);
export function addItem(id, n = 1, plus = 0) {
  const b = G.p.bag, s = b.find((q) => canStack(q, { id, plus }));
  if (s) { s.n += n; return true; }
  if (b.length >= BAG_SLOTS) return false;
  b.push({ id, n, plus }); return true;
}
export function removeItem(inst, n = 1) { const b = G.p.bag, i = b.findIndex((q) => canStack(q, inst)); if (i < 0 || b[i].n < n) return false; b[i].n -= n; if (!b[i].n) b.splice(i, 1); return true; }
export const count = (id) => G.p.bag.filter((q) => q.id === id).reduce((a, q) => a + q.n, 0);
export const hasMats = (m) => Object.entries(m).every(([id, n]) => count(id) >= n);
export const takeMats = (m) => Object.entries(m).forEach(([id, n]) => removeItem({ id, plus: 0 }, n));
// Equipment
export function slotsFor(id) { const d = ITEMS[id]; if (d.slot === 'ring') return ['ring1', 'ring2', 'ring3', 'ring4']; return d.offhand ? ['main', 'off'] : [d.slot]; }
export const canWear = (id) => { const d = ITEMS[id]; return d.tab === 'equipment' && (!d.classes || d.classes.includes(G.p.cls)) && (d.level || 1) <= G.p.level; };
export const whyNot = (id) => { const d = ITEMS[id]; return d.classes && !d.classes.includes(G.p.cls) ? `${CLASSES[d.classes[0]].name} only` : (d.level || 1) > G.p.level ? `Needs level ${d.level}` : ''; };
export function equip(inst, slot) {
  const e = G.p.equip, opts = slotsFor(inst.id); if (!canWear(inst.id)) { sfx('deny'); bus.emit('toast', whyNot(inst.id)); return; }
  slot = slot && opts.includes(slot) ? slot : opts.find((s) => !e[s]) || opts[0];
  const it = { id: inst.id, plus: inst.plus || 0 }, old = e[slot]; removeItem(it); e[slot] = it;
  if (old) addItem(old.id, 1, old.plus);
  sfx('equip'); changed();
}
export function unequip(slot) { const it = G.p.equip[slot]; if (!it) return; if (!addItem(it.id, 1, it.plus)) { sfx('deny'); bus.emit('toast', 'Your bag is full'); return; } G.p.equip[slot] = null; sfx('equip'); changed(); }
export function changed() { recalc(); G.player?.refreshLook(); }
export function useItem(inst) {
  const d = ITEMS[inst.id], p = G.p;
  if (d.dye) { p.dye = p.dye === inst.id ? null : inst.id; sfx('equip'); changed(); return true; }
  if (!d.use) return false;
  if ((d.use.hp && p.hp >= G.stats.hp) || (d.use.res && p.res >= G.stats.res)) { sfx('deny'); bus.emit('toast', d.use.hp ? 'Already at full health' : 'Already full'); return false; }
  if (d.use.hp) p.hp = Math.min(G.stats.hp, p.hp + d.use.hp); if (d.use.res) p.res = Math.min(G.stats.res, p.res + d.use.res);
  removeItem(inst); sfx('drink'); bus.emit('used', d); return true;
}
// Skills
export function learn(id) {
  const p = G.p, s = SKILLS[id], r = p.skills[id] || 0; if (!p.sp || r >= s.max) { sfx('deny'); return; }
  p.sp--; p.skills[id] = r + 1; if (s.type === 'active' && !r && !p.binds.includes(id)) { const i = p.binds.indexOf(null); if (i >= 0) p.binds[i] = id; } sfx('rank'); changed();
}
export function bind(id, i) { const b = G.p.binds, was = b.indexOf(id); if (was === i) b[i] = null; else { if (was >= 0) b[was] = b[i]; b[i] = id; } sfx('click'); }
// Bestiary mastery
export const rankOf = (id) => { const e = G.p.best[id].exp; let r = 0; while (r < RANKS.length - 1 && e >= RANKS[r + 1].at) r++; return r; };
export const coinBonus = (id) => rankOf(id) * COIN_PER_RANK;
export function recordKill(id) { const b = G.p.best[id], was = rankOf(id); b.kills++; b.exp++; const now = rankOf(id); if (now > was) { sfx('rank'); bus.emit('rank', { mob: MONSTERS[id].name, rank: RANKS[now].name, bonus: coinBonus(id) }); } }
export function gainLife(skill, n) { const l = G.p.life[skill]; l.exp += n; while (l.exp >= lifeNeed(l.lv)) { l.exp -= lifeNeed(l.lv); l.lv++; sfx('rank'); bus.emit('banner', { title: `${LIFE[skill].name} ${l.lv}`, sub: 'Life skill level up' }); } }
export const lootLine = (inst, n) => ({ id: inst.id, text: `${itemName(inst)}${n > 1 ? ' x' + n : ''}`, color: RARITY[ITEMS[inst.id].rarity] });
