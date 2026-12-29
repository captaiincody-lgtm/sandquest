import { G } from '../core/game.js';
import { CLASSES, SKILLS, RESOURCES, WEAPONS } from '../data/classes.js';
import { ITEMS, SLOTS, TABS, RARITY, itemStats, itemName, upgradeCost, MAX_PLUS } from '../data/items.js';
import { STATS, fmtStat, fmtVal } from '../data/stats.js';
import { MONSTERS, RANKS, RARE_RATE, SUPER_RATE } from '../data/monsters.js';
import { LIFE, RECIPES, lifeNeed, lifeSpeed, lifeDouble } from '../data/life.js';
import * as C from '../systems/character.js';
import { skillPower } from '../systems/skills.js';
import { coinHTML } from '../core/coins.js';
import { itemIcon, iconURL, sheet } from '../art/index.js';
import { settings, setSetting } from '../core/settings.js';
import { sfx } from '../core/audio.js';
import { bus } from './bus.js';

const PAGES = { equipment: 'Equipment', inventory: 'Inventory', skills: 'Skills', life: 'Life Skills', bestiary: 'Bestiary', settings: 'Settings' };
let el, tip, page = 'equipment', mode = null, slot = null, bagTab = 'equipment', beast = 'slime', shopTab = 'upgrade', picked = null, onQuit = () => {};
export const menuOpen = () => !!mode;
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const nm = (i) => `<span style="color:${RARITY[ITEMS[i.id].rarity]}">${esc(itemName(i))}</span>`;
const cell = (i, act, extra = '') => `<button class="cell r-${ITEMS[i.id].rarity} ${ITEMS[i.id].tab === 'equipment' && !C.canWear(i.id) ? 'no' : ''}" data-act="${act}" data-id="${i.id}" data-plus="${i.plus || 0}" data-tip="${i.id}|${i.plus || 0}" ${extra} aria-label="${esc(itemName(i))}"><img alt="" src="${itemIcon(i.id)}">${i.plus ? `<b class="plus">+${i.plus}</b>` : ''}${i.n > 1 ? `<b class="n">${i.n}</b>` : ''}</button>`;
const have = (m) => Object.entries(m).map(([id, n]) => { const h = C.count(id); return `<span class="mat ${h >= n ? '' : 'lack'}" data-tip="${id}|0"><img alt="" src="${itemIcon(id)}">${ITEMS[id].name} ${h}/${n}</span>`; }).join('');

export function initMenu(root, quit) {
  onQuit = quit; el = document.createElement('div'); el.id = 'menu'; el.hidden = true; tip = document.createElement('div'); tip.id = 'tip'; tip.hidden = true; root.append(el, tip);
  el.addEventListener('click', (e) => { const b = e.target.closest('[data-act]'); if (!b) { if (e.target === el) closeMenu(); return; } act(b.dataset, e); });
  el.addEventListener('input', (e) => { const k = e.target.dataset.set; if (!k) return; const v = e.target.type === 'range' ? +e.target.value : isNaN(+e.target.value) ? e.target.value : +e.target.value; setSetting(k, v); const o = e.target.parentElement.querySelector('output'); if (o) o.textContent = v + (e.target.dataset.unit || ''); });
  el.addEventListener('pointermove', (e) => { const t = e.target.closest('[data-tip]'); if (!t) { tip.hidden = true; return; } const [id, plus, on] = t.dataset.tip.split('|'); if (tip.dataset.k !== t.dataset.tip || tip.hidden) { tip.dataset.k = t.dataset.tip; tip.innerHTML = tipHTML({ id, plus: +plus }, on); tip.hidden = false; } const w = tip.offsetWidth, h = tip.offsetHeight; tip.style.left = Math.min(innerWidth - w - 8, e.clientX + 18) + 'px'; tip.style.top = Math.max(8, Math.min(innerHeight - h - 8, e.clientY + 14)) + 'px'; });
  el.addEventListener('pointerleave', () => (tip.hidden = true)); el.addEventListener('pointerover', (e) => { const s = e.target.closest('[data-slot]'); el.querySelectorAll('.lines .hot').forEach((l) => l.classList.remove('hot')); if (s) el.querySelectorAll(`.lines [data-l="${s.dataset.slot}"]`).forEach((l) => l.classList.add('hot')); });
  addEventListener('resize', () => mode === 'menu' && page === 'equipment' && lines());
}
function tipHTML(i, on) {
  const d = ITEMS[i.id], st = itemStats(i), why = d.tab === 'equipment' ? C.whyNot(i.id) : '';
  let cmp = ''; if (d.tab === 'equipment' && !on && !why) { const s = C.slotsFor(i.id), cur = s.every((k) => G.p.equip[k]) ? G.p.equip[s[0]] : null; if (cur) { const o = itemStats(cur), ks = [...new Set([...Object.keys(st), ...Object.keys(o)])].map((k) => [k, (st[k] || 0) - (o[k] || 0)]).filter((q) => q[1]); cmp = `<p class="dim">Compared to ${esc(itemName(cur))}</p>` + ks.map(([k, v]) => `<p class="${v > 0 ? 'good' : 'bad'}">${fmtStat(k, v)}</p>`).join(''); } }
  return `<h4>${nm(i)}</h4><p class="dim">${d.tab === 'equipment' ? (d.weapon ? WEAPONS[d.weapon].label : SLOTS[d.slot] || 'Ring') : TABS[d.tab].replace(/s$/, '')}</p>${Object.entries(st).map(([k, v]) => `<p>${fmtStat(k, v)}</p>`).join('')}${d.desc ? `<p class="desc">${d.desc}</p>` : ''}${why ? `<p class="bad">${why}</p>` : ''}${cmp}<p class="worth">Sells for ${coinHTML(sellPrice(i))}</p>`;
}
export const sellPrice = (i) => Math.max(1, Math.floor(ITEMS[i.id].value * (ITEMS[i.id].shop ? 0.4 : 1) * (1 + (i.plus || 0) * 0.3)));

export function openMenu(m = 'menu') { mode = m; G.paused = true; el.hidden = false; slot = null; picked = null; document.exitPointerLock?.(); sfx('click'); render(); }
export function closeMenu() { mode = null; G.paused = false; el.hidden = true; tip.hidden = true; sfx('click'); }
export function menuKey(code) {
  if (code === 'Tab' || code === 'Escape') { closeMenu(); return true; }
  if (code === 'KeyQ' || code === 'KeyE') { const d = code === 'KeyE' ? 1 : -1, ks = mode === 'menu' ? Object.keys(PAGES) : ['upgrade', 'armor', 'sell'], cur = mode === 'menu' ? page : shopTab, n = ks[(ks.indexOf(cur) + d + ks.length) % ks.length]; if (mode === 'menu') { page = n; slot = null; } else shopTab = n; sfx('click'); render(); return true; }
  return true;
}
function act(d) {
  const p = G.p, i = d.id && { id: d.id, plus: +(d.plus || 0) }; tip.hidden = true;
  switch (d.act) {
    case 'close': return closeMenu();
    case 'page': page = d.v; slot = null; sfx('click'); break;
    case 'slot': slot = slot === d.slot ? null : d.slot; sfx('click'); break;
    case 'wear': C.equip(i, d.to || undefined); break;
    case 'unequip': C.unequip(d.slot); break;
    case 'bag': bagTab = d.v; sfx('click'); break;
    case 'use': if (ITEMS[i.id].tab === 'equipment') C.equip(i); else if (!C.useItem(i) && ITEMS[i.id].tab === 'valuables') { sfx('deny'); } break;
    case 'learn': C.learn(d.id); break;
    case 'bind': C.bind(d.id, +d.n); break;
    case 'brew': { const r = RECIPES[+d.n]; if (p.life[r.skill].lv < r.level || !C.hasMats(r.mats) || !(C.takeMats(r.mats), C.addItem(r.out))) { sfx('deny'); break; } C.gainLife(r.skill, r.exp); sfx('drink'); break; }
    case 'beast': beast = d.v; sfx('click'); break;
    case 'full': document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen?.().catch?.(() => {}); return;
    case 'quit': closeMenu(); onQuit(); return;
    case 'shop': shopTab = d.v; sfx('click'); break;
    case 'pick': picked = { ...i, slot: d.slot || null }; sfx('click'); break;
    case 'upgrade': { const c = upgradeCost(picked.plus); if (picked.plus >= MAX_PLUS || p.coins < c.coins || !C.hasMats(c.mats)) { sfx('deny'); break; } if (!picked.slot && !C.removeItem(picked)) break; p.coins -= c.coins; C.takeMats(c.mats); picked.plus++; if (picked.slot) p.equip[picked.slot].plus = picked.plus; else C.addItem(picked.id, 1, picked.plus); C.changed(); sfx('upgrade'); break; }
    case 'buy': { const it = ITEMS[d.id]; if (p.coins < it.value) { sfx('deny'); break; } if (!C.addItem(d.id)) { sfx('deny'); break; } p.coins -= it.value; sfx('coin'); if (C.canWear(d.id) && !p.equip[it.slot]) C.equip({ id: d.id, plus: 0 }); break; }
    case 'sell': { const b = p.bag.find((q) => C.canStack(q, i)); if (!b) break; const n = d.all ? b.n : 1; p.coins += sellPrice(i) * n; C.removeItem(b, n); sfx('coin'); break; }
  }
  render();
}
function render() {
  const keep = [...el.querySelectorAll('[data-scroll]')].map((s) => [s.dataset.scroll, s.scrollTop]), focus = document.activeElement?.dataset?.act && JSON.stringify(document.activeElement.dataset);
  if (mode === 'shop') el.innerHTML = shop();
  else el.innerHTML = `<div class="win"><nav>${Object.entries(PAGES).map(([k, v]) => `<button data-act="page" data-v="${k}" class="${k === page ? 'on' : ''}">${v}${k === 'skills' && G.p.sp ? `<b class="pip">${G.p.sp}</b>` : ''}</button>`).join('')}<button class="x" data-act="close" aria-label="Close menu">Tab ✕</button></nav><div class="page ${page}">${{ equipment, inventory, skills, life, bestiary, settings: options }[page]()}</div></div>`;
  for (const [k, t] of keep) { const s = el.querySelector(`[data-scroll="${k}"]`); if (s) s.scrollTop = t; }
  if (focus) [...el.querySelectorAll('[data-act]')].find((b) => JSON.stringify(b.dataset) === focus)?.focus({ preventScroll: true });
  if (mode === 'menu' && page === 'equipment') { avatar(); lines(); } if (mode === 'menu' && page === 'bestiary') portraits();
}

// ---------- Equipment ----------
const LEFT = ['eyes', 'neck', 'cape', 'main', 'gloves', 'ring1', 'ring2'], RIGHT = ['head', 'ears', 'chest', 'off', 'ring3', 'ring4', 'legs', 'feet'];
// Where each slot sits on the body, in placeholder-frame pixels (48 x 48, front view).
const ANCHOR = { head: [25, 12], eyes: [22, 20.5], ears: [29.5, 21.5], neck: [24, 25.2], cape: [18.5, 26.5], chest: [25, 29], gloves: [16.8, 32.5], main: [15.6, 34], off: [32.5, 33], ring1: [16.2, 33.2], ring2: [17, 33.8], ring3: [31.5, 33.6], ring4: [31.2, 34.2], legs: [26, 37], feet: [26.5, 41] };
function equipment() {
  const e = G.p.equip, s = G.stats, c = CLASSES[G.p.cls];
  const sl = (k) => `<button class="slot ${slot === k ? 'on' : ''} ${e[k] ? 'r-' + ITEMS[e[k].id].rarity : 'empty'}" data-act="slot" data-slot="${k}" ${e[k] ? `data-tip="${e[k].id}|${e[k].plus}|1"` : ''}><span class="ic">${e[k] ? `<img alt="" src="${itemIcon(e[k].id)}">${e[k].plus ? `<b class="plus">+${e[k].plus}</b>` : ''}` : ''}</span><small>${SLOTS[k]}</small></button>`;
  let side;
  if (slot) {
    const fit = G.p.bag.filter((b) => ITEMS[b.id].tab === 'equipment' && C.slotsFor(b.id).includes(slot)), cur = e[slot];
    side = `<h3>${SLOTS[slot]}</h3>${cur ? `<div class="row now"><img alt="" src="${itemIcon(cur.id)}"><div>${nm(cur)}<small>${Object.entries(itemStats(cur)).map(([k, v]) => fmtStat(k, v)).join(', ')}</small></div><button data-act="unequip" data-slot="${slot}">Unequip</button></div>` : '<p class="dim">Nothing equipped.</p>'}<h4>In your bag</h4><div class="list" data-scroll="fit">${fit.map((i) => `<button class="row pick ${C.canWear(i.id) ? '' : 'no'}" data-act="wear" data-id="${i.id}" data-plus="${i.plus}" data-to="${slot}" data-tip="${i.id}|${i.plus}"><img alt="" src="${itemIcon(i.id)}"><div>${nm(i)}<small>${C.whyNot(i.id) || Object.entries(itemStats(i)).map(([k, v]) => fmtStat(k, v)).join(', ')}</small></div></button>`).join('') || `<p class="dim">Nothing for this slot yet. ${['head', 'chest', 'legs', 'feet', 'gloves', 'cape'].includes(slot) ? 'Brannoc in Hearthmere sells some.' : 'Try hidden chests and rare monster drops.'}</p>`}</div>`;
  } else side = `<h3>${c.name}, level ${G.p.level}</h3><dl>${Object.entries(STATS).filter(([k, v]) => !v.hidden && (s[k] || ['hp', 'res', 'atk', 'def', 'crit'].includes(k))).map(([k, v]) => `<dt>${k === 'res' ? 'Max ' + c.resource : v.name}</dt><dd>${fmtVal(k, s[k])}</dd>`).join('')}</dl><p class="dim">Pick a slot to change what's in it.</p>`;
  return `<div class="doll"><div class="col">${LEFT.map(sl).join('')}</div><div class="body"><canvas id="avatar"></canvas></div><div class="col right">${RIGHT.map(sl).join('')}</div><svg class="lines"></svg></div><aside>${side}</aside>`;
}
function avatar() { const c = el.querySelector('#avatar'), sh = sheet(`${G.p.cls}_${C.weaponType()}`, G.p.dye), n = sh.size; c.width = c.height = n; c.getContext('2d').drawImage(sh.canvas, 0, 0, n, n, 0, 0, n, n); }
function lines() {
  const svg = el.querySelector('.lines'), D = el.querySelector('.doll').getBoundingClientRect(), a = el.querySelector('#avatar').getBoundingClientRect(); let h = '';
  el.querySelectorAll('.slot').forEach((b) => { const k = b.dataset.slot, r = b.querySelector('.ic').getBoundingClientRect(), left = LEFT.includes(k), x0 = (left ? r.right : r.left) - D.left, y0 = r.top + r.height / 2 - D.top, x1 = a.left - D.left + ANCHOR[k][0] / 48 * a.width, y1 = a.top - D.top + ANCHOR[k][1] / 48 * a.height, bend = x0 + (left ? 1 : -1) * 26; const on = slot === k ? ' on' : ''; h += `<g data-l="${k}" class="${on}"><polyline points="${x0},${y0} ${bend},${y0} ${x1},${y1}"/><rect x="${x1 - 4}" y="${y1 - 4}" width="8" height="8"/></g>`; });
  svg.innerHTML = h;
}
// ---------- Inventory ----------
function inventory() {
  const bag = G.p.bag, mine = bag.filter((b) => ITEMS[b.id].tab === bagTab), free = C.BAG_SLOTS - bag.length;
  const hint = { equipment: 'Click to equip.', consumables: 'Click to use.', valuables: 'Sell these to Brannoc, or spend them on upgrades and brewing.', cosmetics: 'Click a dye to wear it. Click again to take it off.' }[bagTab];
  return `<div class="sub">${Object.entries(TABS).map(([k, v]) => `<button data-act="bag" data-v="${k}" class="${k === bagTab ? 'on' : ''}">${v}<small>${bag.filter((b) => ITEMS[b.id].tab === k).length}</small></button>`).join('')}<span class="grow"></span><span>${bag.length} / ${C.BAG_SLOTS} slots</span>${coinHTML(G.p.coins)}</div><div class="grid" data-scroll="bag">${mine.map((i) => cell(i, 'use', G.p.dye === i.id ? 'style="outline:3px solid #ffb14a"' : '')).join('')}${'<div class="cell void"></div>'.repeat(free)}</div><p class="dim">${hint}</p>`;
}
// ---------- Skills ----------
function skills() {
  const p = G.p, c = CLASSES[p.cls], card = (s) => { const r = p.skills[s.id] || 0, max = r >= s.max, pas = s.type === 'passive', eff = (k) => pas ? Object.entries(s.mods).map(([n, v]) => fmtStat(n, v * k)).join(', ') : `${Math.round(skillPower(s, k) * 100)}% attack damage`;
    return `<article class="${r ? '' : 'off'}"><img alt="" src="${iconURL(s.id, s.icon)}"><div><h4>${s.name}</h4><div class="pips">${Array.from({ length: s.max }, (_, i) => `<i class="${i < r ? 'f' : ''}"></i>`).join('')}</div><p>${s.desc}</p><p class="eff">${r ? `Now: ${eff(r)}` : ''}${!max ? `${r ? '<br>' : ''}Next: ${eff(r + 1)}` : ''}</p>${pas ? '' : `<p class="dim">${s.cost} ${c.resource}, ${s.cd}s cooldown</p>`}${!pas && r ? `<div class="keys">Key ${[0, 1, 2, 3, 4, 5].map((n) => `<button data-act="bind" data-id="${s.id}" data-n="${n}" class="${p.binds[n] === s.id ? 'on' : ''}">${n + 1}</button>`).join('')}</div>` : ''}</div>${max ? '<span class="done">Max</span>' : `<button class="learn" data-act="learn" data-id="${s.id}" ${p.sp ? '' : 'disabled'}>${r ? 'Rank up' : 'Learn'}</button>`}</article>`; };
  return `<div class="sub"><b class="big">${p.sp}</b> skill point${p.sp === 1 ? '' : 's'} to spend<span class="grow"></span><span style="color:${RESOURCES[c.resource].color}">${c.name} uses ${c.resource}</span></div><div class="two" data-scroll="sk"><section><h3>Active</h3>${c.skills.filter((s) => s.type === 'active').map(card).join('')}</section><section><h3>Passive</h3>${c.skills.filter((s) => s.type === 'passive').map(card).join('')}</section></div>`;
}
// ---------- Life skills ----------
function life() {
  return `<div class="lifes">${Object.entries(LIFE).map(([k, l]) => { const s = G.p.life[k], n = lifeNeed(s.lv); return `<article><img alt="" src="${iconURL(k, l.icon)}"><div><h4>${l.name} <b>${s.lv}</b></h4><div class="meter"><i style="width:${s.exp / n * 100}%"></i><span>${s.exp} / ${n}</span></div><p>${l.node}: ${ITEMS[l.item].name} (${C.count(l.item)} held)</p><p class="dim">${l.where}</p><p class="dim">${Math.round((lifeSpeed(s.lv) - 1) * 100)}% faster, ${Math.round(lifeDouble(s.lv) * 100)}% chance of double</p></div></article>`; }).join('')}</div><h3>Brewing</h3><div class="recipes">${RECIPES.map((r, n) => { const ok = G.p.life[r.skill].lv >= r.level; return `<div class="row"><img alt="" src="${itemIcon(r.out)}"><div>${nm({ id: r.out })} <small>${ITEMS[r.out].desc}</small><div>${have(r.mats)}</div></div><button data-act="brew" data-n="${n}" ${ok && C.hasMats(r.mats) ? '' : 'disabled'}>${ok ? 'Brew' : `Herblore ${r.level}`}</button></div>`; }).join('')}</div>`;
}
// ---------- Bestiary ----------
const rate = (r) => (r < 0.01 ? `1 in ${Math.round(1 / r)}` : `${Math.round(r * 100)}%`);
function bestiary() {
  const m = MONSTERS[beast], b = G.p.best[beast], r = C.rankOf(beast), nx = RANKS[r + 1], drops = [...m.drops.map((d) => [d.id, d.rate, '']), [m.rare, RARE_RATE, 'Rare'], [m.superRare, SUPER_RATE, 'Super rare']];
  return `<div class="beasts" data-scroll="b">${Object.entries(MONSTERS).map(([k, q]) => `<button data-act="beast" data-v="${k}" class="${k === beast ? 'on' : ''}"><canvas data-mob="${k}"></canvas><span>${q.name}<small>Level ${q.level}</small></span><b class="rank">${RANKS[C.rankOf(k)].name}</b></button>`).join('')}</div>
  <div class="entry" data-scroll="e"><div class="top"><canvas data-mob="${beast}"></canvas><div><h3>${m.name}</h3><p>${m.desc}</p><dl class="mini4">${[['Level', m.level], ['HP', m.hp], ['Attack', m.atk], ['Defense', m.def], ['EXP', m.exp], ['Speed', m.speed]].map(([a, v]) => `<div><dt>${a}</dt><dd>${v}</dd></div>`).join('')}</dl><p>Coins ${coinHTML(m.coins[0])} to ${coinHTML(m.coins[1])}</p></div></div>
  <h4>Mastery</h4><ol class="ranks">${RANKS.map((q, i) => `<li class="${i < r ? 'past' : i === r ? 'on' : ''}">${q.name}</li>`).join('')}</ol><div class="meter"><i style="width:${nx ? (b.exp - RANKS[r].at) / (nx.at - RANKS[r].at) * 100 : 100}%"></i><span>${nx ? `${b.exp} / ${nx.at} rank EXP` : 'Mastered'}</span></div><p><b class="good">+${C.coinBonus(beast)}% coins</b> from ${m.name}s, ${b.kills} defeated.${nx ? ` Next rank: +${(r + 1) * 10}%.` : ''}</p>
  <h4>Drops</h4>${drops.map(([id, q, t]) => `<div class="row" data-tip="${id}|0"><img alt="" src="${itemIcon(id)}"><div>${nm({ id })}${t ? `<small>${t}</small>` : ''}</div><span class="rate">${rate(q)}</span><span class="dim got">${b.found[id] ? `Found ${b.found[id]}` : 'Not found'}</span></div>`).join('')}</div>`;
}
function portraits() { el.querySelectorAll('[data-mob]').forEach((c) => { const s = sheet(c.dataset.mob), n = s.size; c.width = c.height = n; c.getContext('2d').drawImage(s.canvas, 0, n, n, n, 0, 0, n, n); }); }
// ---------- Settings ----------
function options() {
  const sl = (k, l, a, b, st, u) => `<label>${l}<input id="set-${k}" type="range" min="${a}" max="${b}" step="${st}" value="${settings[k]}" data-set="${k}" data-unit="${u}"><output>${settings[k]}${u}</output></label>`, op = (k, l, o) => `<label>${l}<select id="set-${k}" data-set="${k}">${o.map(([v, t]) => `<option value="${v}" ${String(settings[k]) === String(v) ? 'selected' : ''}>${t}</option>`).join('')}</select></label>`;
  return `<div class="two"><section><h3>Sound</h3>${sl('music', 'Music volume', 0, 100, 5, '%')}${sl('sfx', 'Sound effects', 0, 100, 5, '%')}<h3>Camera</h3>${sl('sens', 'Mouse sensitivity', 0.3, 2.5, 0.1, 'x')}${sl('fov', 'Field of view', 40, 75, 1, '°')}${op('shake', 'Screen shake', [['on', 'On'], ['off', 'Off']])}</section>
  <section><h3>Graphics</h3>${op('pixel', 'Pixel size', [[1, 'Sharp'], [2, 'Pixelated'], [3, 'Chunky']])}${op('shadows', 'Shadows', [['on', 'On'], ['off', 'Off']])}${op('foliage', 'Grass and flowers', [['off', 'None'], ['low', 'Some'], ['high', 'Lots']])}${op('view', 'View distance', [[60, 'Near'], [110, 'Medium'], [180, 'Far']])}<label>Display<button data-act="full">Toggle fullscreen</button></label></section></div>
  <h3>Controls</h3><div class="keysheet">${[['W A S D', 'Move'], ['Z', 'Attack (or left click)'], ['X', 'Heavy attack (or right click)'], ['C', 'Dodge roll'], ['Space', 'Jump'], ['1 to 6', 'Skills'], ['F', 'Interact and gather'], ['R', 'Use healing item'], ['T', 'Use tonic'], ['Q E, arrows, mouse', 'Camera'], ['Wheel', 'Zoom'], ['Tab', 'Menu']].map(([a, b]) => `<div><kbd>${a}</kbd>${b}</div>`).join('')}</div><button class="primary" data-act="quit">Save + Quit</button>`;
}
// ---------- Blacksmith ----------
function shop() {
  const p = G.p; let body;
  if (shopTab === 'upgrade') {
    const ws = [...['main', 'off'].filter((s) => p.equip[s] && ITEMS[p.equip[s].id].weapon).map((s) => ({ ...p.equip[s], slot: s })), ...p.bag.filter((b) => ITEMS[b.id].weapon).map((b) => ({ ...b, slot: '' }))];
    if (!picked || !ws.some((w) => w.id === picked.id && w.plus === picked.plus && (w.slot || null) === (picked.slot || null))) picked = ws[0] ? { id: ws[0].id, plus: ws[0].plus, slot: ws[0].slot || null } : null;
    const c = picked && upgradeCost(picked.plus), max = picked && picked.plus >= MAX_PLUS, a = picked && itemStats(picked), b = picked && !max && itemStats({ ...picked, plus: picked.plus + 1 });
    body = `<div class="list">${ws.map((w) => `<button class="row pick ${w.id === picked.id && w.plus === picked.plus && (w.slot || null) === picked.slot ? 'on' : ''}" data-act="pick" data-id="${w.id}" data-plus="${w.plus}" data-slot="${w.slot}"><img alt="" src="${itemIcon(w.id)}"><div>${nm(w)}<small>${w.slot ? SLOTS[w.slot] : 'In bag'}</small></div></button>`).join('')}</div>${picked ? `<div class="forge"><img alt="" src="${itemIcon(picked.id)}"><h3>${nm(picked)}</h3>${max ? '<p>This is as good as it gets. For now.</p>' : `<p class="jump">Attack ${a.atk} <i></i> <b class="good">${b.atk}</b></p><div>${have(c.mats)}</div><p>${coinHTML(c.coins)}</p><button class="primary" data-act="upgrade" ${p.coins >= c.coins && C.hasMats(c.mats) ? '' : 'disabled'}>Upgrade to +${picked.plus + 1}</button><p class="dim">Upgrades never fail.</p>`}</div>` : ''}`;
  } else if (shopTab === 'armor') body = `<div class="wares" data-scroll="w">${Object.values(ITEMS).filter((i) => i.shop).map((i) => `<div class="row" data-tip="${i.id}|0"><img alt="" src="${itemIcon(i.id)}"><div>${nm(i)}<small>${C.whyNot(i.id) || SLOTS[i.slot]}${C.count(i.id) || Object.values(p.equip).some((e) => e?.id === i.id) ? ', owned' : ''}</small></div><button data-act="buy" data-id="${i.id}" ${p.coins >= i.value ? '' : 'disabled'}>${coinHTML(i.value)}</button></div>`).join('')}</div>`;
  else body = `<div class="wares" data-scroll="s">${p.bag.map((i) => `<div class="row" data-tip="${i.id}|${i.plus}"><img alt="" src="${itemIcon(i.id)}"><div>${nm(i)}<small>${i.n} held</small></div><button data-act="sell" data-id="${i.id}" data-plus="${i.plus}">${coinHTML(sellPrice(i))}</button>${i.n > 1 ? `<button data-act="sell" data-all="1" data-id="${i.id}" data-plus="${i.plus}">All</button>` : ''}</div>`).join('') || '<p class="dim">Your bag is empty.</p>'}</div>`;
  const say = { upgrade: "I don't sell blades. I make yours worth keeping.", armor: 'Leather for the careful, iron for the stubborn.', sell: 'Let me see what you dragged in.' }[shopTab];
  return `<div class="win shop"><nav>${[['upgrade', 'Upgrade weapon'], ['armor', 'Buy armor'], ['sell', 'Sell']].map(([k, v]) => `<button data-act="shop" data-v="${k}" class="${k === shopTab ? 'on' : ''}">${v}</button>`).join('')}<button class="x" data-act="close" aria-label="Close shop">Tab ✕</button></nav><div class="sub"><b>Brannoc</b> <span>${say}</span><span class="grow"></span>${coinHTML(p.coins)}</div><div class="page ${shopTab}">${body}</div></div>`;
}
bus.on('shop', () => openMenu('shop'));
