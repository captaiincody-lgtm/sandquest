import { G, clamp } from '../core/game.js';
import { CLASSES, RESOURCES, SKILLS } from '../data/classes.js';
import { ITEMS, RARITY } from '../data/items.js';
import { expNeed, count } from '../systems/character.js';
import { coinHTML } from '../core/coins.js';
import { iconURL, itemIcon, sheet } from '../art/index.js';
import { weaponType } from '../systems/character.js';
import { tileAt, SIZE, HALF, regionAt, height, WATER, noise } from '../world/map.js';
import { bus } from './bus.js';
import { sfx } from '../core/audio.js';
let el, map, mapX, last = {}, mapCv, look = '';
const set = (k, v, f) => { if (last[k] !== v) { last[k] = v; f(v); } };
const q = (s) => el.querySelector(s);
export function initHud(root) {
  el = document.createElement('div'); el.id = 'hud'; el.hidden = true;
  el.innerHTML = `<div class="vitals"><div class="face"><canvas width="22" height="22"></canvas><b class="lv"></b></div><div class="bars"><div class="bar hp"><i></i><span></span></div><div class="bar res"><i></i><span></span></div><div class="purse"></div></div></div>
  <div class="skills">${[1, 2, 3, 4, 5, 6].map((n) => `<div class="sk" data-n="${n - 1}"><img alt=""><i></i><b>${n}</b><em></em></div>`).join('')}<div class="sk pot"><img alt="" src="${itemIcon('health_potion')}"><b>R</b><em></em></div><div class="sk pot"><img alt="" src="${itemIcon('vigor_tonic')}"><b>T</b><em></em></div></div>
  <div class="xp"><i></i><span></span></div><div class="mini"><canvas width="75" height="75"></canvas><span></span></div><div class="feed"></div><div class="banner"></div><div class="toast"></div><div class="veil"></div><div class="help">WASD move · Z attack · X heavy · C roll · Space jump · 1–6 skills · F interact · Tab menu<br>Click the view to steer the camera with the mouse, or use Q and E</div>`;
  root.append(el); mapX = q('.mini canvas').getContext('2d');
  map = document.createElement('canvas'); map.width = map.height = SIZE; const x = map.getContext('2d'), C = { grass: '#6da84f', meadow: '#8cc45a', forest: '#4f8344', dirt: '#b98d5e', path: '#c2b6a3', sand: '#ead29a', redsand: '#d58f5c', gravel: '#a39c98', rock: '#7d7571', redrock: '#a3532f', moss: '#9da08c' };
  for (let j = 0; j < SIZE; j++) for (let i = 0; i < SIZE; i++) { const X = i - HALF + 0.5, Z = j - HALF + 0.5; x.fillStyle = height(X, Z) < WATER ? '#4fa3c4' : C[tileAt(X, Z)]; x.fillRect(i, j, 1, 1); if (noise(X * 0.3, Z * 0.3) > 0.7) { x.fillStyle = '#0000000f'; x.fillRect(i, j, 1, 1); } }
  mapCv = map;
  let tt; bus.on('toast', (m) => { const t = q('.toast'); t.textContent = m; t.classList.add('on'); clearTimeout(tt); tt = setTimeout(() => t.classList.remove('on'), 2200); });
  let bt; const banner = ({ title, sub = '', color = '' }) => { const b = q('.banner'); b.innerHTML = `<h2></h2><p></p>`; b.firstChild.textContent = title; b.firstChild.style.color = color; b.lastChild.textContent = sub; b.classList.remove('on'); void b.offsetWidth; b.classList.add('on'); clearTimeout(bt); bt = setTimeout(() => b.classList.remove('on'), 3400); };
  bus.on('banner', banner); bus.on('level', (n) => banner({ title: `Level ${n}`, sub: '+1 skill point. Health and energy restored', color: '#ffe08a' }));
  bus.on('rank', (r) => banner({ title: `${r.mob} mastery: ${r.rank}`, sub: `+${r.bonus}% coins from ${r.mob}s`, color: '#bfa6ff' }));
  bus.on('rare', (id) => { banner({ title: ITEMS[id].name, sub: 'A rare treasure hits the ground', color: RARITY[ITEMS[id].rarity] }); sfx('rare'); });
  bus.on('died', () => { q('.veil').classList.add('on'); banner({ title: 'You fell', sub: 'Returning to your last waystone', color: '#ff8f7a' }); }); bus.on('respawn', () => q('.veil').classList.remove('on'));
  bus.on('hurt', () => { el.classList.remove('ouch'); void el.offsetWidth; el.classList.add('ouch'); });
  const feed = q('.feed'), line = (key, img, text, color, n) => { let d = [...feed.children].find((c) => c.dataset.k === key); if (!d) { d = document.createElement('div'); d.dataset.k = key; d.dataset.n = 0; feed.append(d); while (feed.children.length > 6) feed.firstChild.remove(); } d.dataset.n = +d.dataset.n + n; d.innerHTML = `${img}<span></span>`; d.lastChild.innerHTML = text(+d.dataset.n); d.style.color = color; clearTimeout(d.tm); d.tm = setTimeout(() => d.remove(), 3500); };
  bus.on('loot', (l) => line(l.id, `<img alt="" src="${itemIcon(l.id)}">`, (n) => ITEMS[l.id].name + (n > 1 ? ' x' + n : ''), l.color, l.n || 1)); bus.on('coins', (c) => line('coins', '', (n) => '+ ' + coinHTML(n), '#fff', c));
  setTimeout(() => {}, 0);
}
export function showHud(on) { el.hidden = !on; last = {}; look = ''; q('.veil').classList.remove('on'); q('.feed').innerHTML = ''; q('.banner').classList.remove('on'); if (on) { const h = q('.help'); h.classList.remove('gone'); setTimeout(() => h.classList.add('gone'), G.p.played > 60 ? 100 : 14000); } }
export function updateHud() {
  const p = G.p, s = G.stats, R = CLASSES[p.cls].resource, rc = RESOURCES[R].color;
  const id = `${p.cls}_${weaponType()}`; if (look !== id + p.dye) { look = id + p.dye; const c = q('.face canvas'), sh = sheet(id, p.dye), k = sh.size / 48, x = c.getContext('2d'); x.imageSmoothingEnabled = false; x.clearRect(0, 0, 22, 22); x.drawImage(sh.canvas, 13 * k, 7 * k, 22 * k, 22 * k, 0, 0, 22, 22); q('.res i').style.background = rc; }
  set('lv', p.level, (v) => (q('.lv').textContent = v)); set('hp', Math.ceil(p.hp) + '/' + s.hp, (v) => { q('.hp span').textContent = 'HP ' + v; q('.hp i').style.width = clamp(p.hp / s.hp, 0, 1) * 100 + '%'; });
  set('res', Math.floor(p.res) + '/' + s.res, (v) => { q('.res span').textContent = `${R} ${v}`; q('.res i').style.width = clamp(p.res / s.res, 0, 1) * 100 + '%'; }); set('coins', p.coins, (v) => (q('.purse').innerHTML = coinHTML(v)));
  set('xp', p.exp + '/' + p.level, () => { const n = expNeed(p.level); q('.xp i').style.width = p.exp / n * 100 + '%'; q('.xp span').textContent = `EXP ${p.exp} / ${n}`; });
  el.querySelectorAll('.sk[data-n]').forEach((d, i) => { const b = p.binds[i]; set('b' + i, b, () => { d.classList.toggle('empty', !b); if (b) { d.firstChild.src = iconURL(b, SKILLS[b].icon); d.title = SKILLS[b].name; } }); if (!b) return; const left = Math.max(0, (G.player.cds[b] || 0) - G.time); set('c' + i, left > 0 ? Math.ceil(left * 20) : 0, () => { d.children[1].style.height = left / SKILLS[b].cd * 100 + '%'; d.lastChild.textContent = left > 0 ? (left < 1 ? left.toFixed(1) : Math.ceil(left)) : ''; }); set('d' + i, p.res < SKILLS[b].cost, (v) => d.classList.toggle('dry', v)); });
  const pots = el.querySelectorAll('.pot em'); set('p0', count('health_potion') + count('lake_trout'), (v) => (pots[0].textContent = v)); set('p1', count('vigor_tonic'), (v) => (pots[1].textContent = v));
  const pl = G.player, X = Math.round(pl.x + HALF - 37), Z = Math.round(pl.z + HALF - 37); mapX.fillStyle = '#5d5650'; mapX.fillRect(0, 0, 75, 75); mapX.drawImage(mapCv, -X, -Z);
  const dot = (o, c, r = 1) => { mapX.fillStyle = '#1c1322'; mapX.fillRect(Math.round(o.x + HALF) - X - r, Math.round(o.z + HALF) - Z - r, r * 2 + 1, r * 2 + 1); mapX.fillStyle = c; mapX.fillRect(Math.round(o.x + HALF) - X - r + 1, Math.round(o.z + HALF) - Z - r + 1, r * 2 - 1, r * 2 - 1); };
  for (const n of G.nodes) if (n.ready) dot(n, { lumberjacking: '#ffb84a', mining: '#e08a4c', fishing: '#d9f6ff', herblore: '#d9b3ff' }[n.skill]); for (const n of G.stones) dot(n, '#5fe0d0', 2); for (const m of G.mobs) if (!m.dead) dot(m, '#ff4a3c'); for (const n of G.npcs) dot(n, '#ffe08a', 2);
  const a = pl.facing; mapX.fillStyle = '#1c1322'; mapX.fillRect(35, 35, 5, 5); mapX.fillStyle = '#fff'; mapX.fillRect(36, 36, 3, 3); mapX.fillRect(37 + Math.round(Math.sin(a) * 3), 37 + Math.round(Math.cos(a) * 3), 1, 1);
  const r = regionAt(pl.x, pl.z); set('reg', r?.id || '', () => { q('.mini span').textContent = r ? r.name : 'The Wilds'; if (r && !p.regions.includes(r.id)) { p.regions.push(r.id); if (r.id !== 'hearthmere' || p.regions.length > 1) sfx('discover'); bus.emit('banner', { title: r.name, sub: r.sub }); } });
}
