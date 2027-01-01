import { armor } from "./warren.js";
// Draws every placeholder PNG into ../../assets. Needs only Node, no packages: `node generate.js`
// It never overwrites a file you've painted: anything whose contents differ from the last generated version is left alone.
import { writeFileSync, mkdirSync, existsSync, readFileSync } from 'node:fs';
import { deflateSync, crc32 } from 'node:zlib';
import { createHash } from 'node:crypto';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { drawFrame, PLAYER_FRAME } from './raster.js';
import * as C from './characters.js';
import { drawFoes, FOES } from './foes.js';
import { DESERT } from './desert.js';
import { desert } from './sunscar.js';
import { ITEMS, SKILLS, LIFE, DYES, COINS } from './catalog.js';

// Just enough of a canvas for the tile and icon painters.
globalThis.document = { createElement: () => { const c = { width: 0, height: 0 }; let d; c.data = () => (d ||= new Uint8ClampedArray(c.width * c.height * 4)); c.getContext = () => ({ set fillStyle(v) { this.c = v[0] === '#' ? (v.length < 6 ? [1, 2, 3].map((i) => parseInt(v[i] + v[i], 16)) : [1, 3, 5].map((i) => parseInt(v.slice(i, i + 2), 16))) : v.match(/\d+/g).map(Number); }, fillRect(x, y, w, h) { const a = c.data(); for (let j = Math.floor(y); j < y + h; j++) for (let i = Math.floor(x); i < x + w; i++) if (i >= 0 && j >= 0 && i < c.width && j < c.height) { const o = (j * c.width + i) * 4; a[o] = this.c[0]; a[o + 1] = this.c[1]; a[o + 2] = this.c[2]; a[o + 3] = 255; } } }); return c; } };
const { TILES, PLANTS } = await import('./tiles.js'), { drawIcon } = await import('./icons.js');

function png(w, h, rgba) {
  const raw = Buffer.alloc((w * 4 + 1) * h); for (let y = 0; y < h; y++) Buffer.from(rgba.buffer, rgba.byteOffset + y * w * 4, w * 4).copy(raw, y * (w * 4 + 1) + 1);
  const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE(crc32(b) >>> 0, b.length + 4); return o; }, head = Buffer.alloc(13); head.writeUInt32BE(w); head.writeUInt32BE(h, 4); head.set([8, 6, 0, 0, 0], 8);
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}
const here = dirname(fileURLToPath(import.meta.url)), out = join(here, '../../assets'), manifest = join(here, 'generated.json'), known = existsSync(manifest) ? JSON.parse(readFileSync(manifest)) : {}, sum = (b) => createHash('md5').update(b).digest('hex');
let wrote = 0, kept = 0;
function save(name, w, h, data) { const f = join(out, name + '.png'), b = png(w, h, data); if (existsSync(f) && known[name] !== sum(readFileSync(f))) { kept++; return; } mkdirSync(dirname(f), { recursive: true }); writeFileSync(f, b); known[name] = sum(b); wrote++; }
// --only=id,id draws just those pieces of gear or weapons
const only = process.argv.find((a) => a.startsWith('--only='))?.slice(7).split(',');
const canvas = (name, c) => save(name, c.width, c.height, c.data());
function sheet(name, cols, frame, layered = false, seam = false) {
  if (process.argv.includes("--wheel") && cols !== C.WHEEL) return;
  if (process.argv.includes("--martial") && cols !== C.MARTIAL) return;
  if (process.argv.includes("--pirates") && ![C.FISTS,C.POWDER].includes(cols)) return;
  if (process.argv.includes("--casting") && cols !== C.CASTS) return;
  if (process.argv.includes("--brawl") && cols !== C.BRAWL) return;
  if (process.argv.includes("--veil") && cols !== C.VEIL) return;
  if (process.argv.includes("--blades") && cols !== C.BLADES) return;
  if (process.argv.includes("--salvo") && cols !== C.SALVO) return;
  if (process.argv.includes("--archery") && cols !== C.ARCHERY) return;
  if (process.argv.includes("--fury") && cols !== C.FURY) return;
  if (process.argv.includes("--swing") && cols !== C.REAP && cols !== C.FURY) return;
  if (process.argv.includes("--thrust") && cols !== C.THRUST) return;
  if (only && !only.includes(name.split("/")[3])) return;
  if (process.argv.includes("--water") && cols !== C.WATER) return;
  if (process.argv.includes("--icons") || process.argv.includes("--cave")) return;
  if (process.argv.includes('--creatures') && !name.startsWith('sprites/creatures/')) return;
  const detail = /^sprites\/player\/(body|clothes)\//.test(name);
  const id = name.split("/")[3];
  const northern = armor.has(id) || !!ITEMS[id]?.held || desert.has(id);
  if (process.argv.includes("--warren") && (!northern || desert.has(id))) return;
  if (process.argv.includes('--desert') && !desert.has(id) && !name.endsWith('sandsmith')) return;
  if (process.argv.includes('--heroes') && !detail) return;
  const player = name.startsWith("sprites/player/"), FRAME = detail || northern ? 96 : player ? PLAYER_FRAME : 88;
  const n = cols.reduce((a, c) => a + c[1], 0), W = n * FRAME, img = new Uint8ClampedArray(W * FRAME * 8 * 4); let k = 0;
  for (const [anim, count] of cols) for (let f = 0; f < count; f++, k++) { const q = frame(anim, f); for (let d = 0; d < 8; d++) drawFrame(img, W, k * FRAME, d * FRAME, q, d * Math.PI / 4, layered, seam, player, FRAME, 27); }
  save(name, W, FRAME * 8, img);
}
const set = (dir, weapons, fn, tools, seam) => {
  for (const [key,cols,type] of [['brawl',C.BRAWL,'gloves'],['fists',C.FISTS,'gloves'],['powder',C.POWDER,'pistol']]) {
    if (dir.endsWith('/powder_barrel') ? key==='powder' : weapons.includes(type))
      sheet(dir+'/'+key,cols,(a,f)=>fn(key,a,f),!!seam || seam===0,!!seam);
  }
  if (weapons.includes('staff') || weapons.includes('wand'))
    sheet(dir+'/casting', C.CASTS, (a,f) => fn('casting',a,f), !!seam || seam === 0, !!seam);
  if (weapons.includes('daggers') && (!dir.includes('/weapon/') || dir.endsWith('/daggers') ||
      ['sword','dagger'].includes(ITEMS[dir.split('/').pop()]?.icon?.[0]))) {
    sheet(dir+'/blades', C.BLADES, (a,f) => fn('blades',a,f), !!seam || seam === 0, !!seam);
    sheet(dir+'/veil', C.VEIL, (a,f) => fn('veil',a,f), !!seam || seam === 0, !!seam);
  }
  if (weapons.includes('bow') && (!dir.includes('/body/') || dir.includes('/body/ranger')))
    sheet(dir+'/salvo', C.SALVO, (a,f) => fn('salvo',a,f), !!seam || seam === 0, !!seam);
  if (weapons.includes('bow') && (!dir.includes('/body/') || dir.includes('/body/ranger')))
    sheet(dir+'/archery', C.ARCHERY, (a,f) => fn('archery',a,f), !!seam || seam === 0, !!seam);
  const spearLayer = /\/body\/fighter/.test(dir) || dir.endsWith('/weapon/vanguard_spear') ||
      (dir.includes('/worn/') && weapons.includes('sword'));
  if (spearLayer)
    sheet(dir+'/sweep', C.REAP, (a,f) => fn('swing',a,f), !!seam || seam === 0, !!seam);
  if ((spearLayer && !dir.includes('/weapon/')) || ITEMS[dir.split('/').pop()]?.icon?.[0] === 'greatsword')
    sheet(dir+'/swing', C.FURY, (a,f) => fn('swing',a,f), !!seam || seam === 0, !!seam);
  if (spearLayer)
    sheet(dir+'/thrust', C.THRUST, (a,f) => fn('thrust',a,f), !!seam || seam === 0, !!seam);
  if (spearLayer || ITEMS[dir.split('/').pop()]?.icon?.[0] === 'greatsword')
    sheet(dir+'/martial', C.MARTIAL, (a,f) => fn('martial',a,f), !!seam || seam === 0, !!seam);
  const worn = ITEMS[dir.split('/').pop()]?.worn?.[0];
  if (!dir.includes('/weapon/') && !['dagger_off','shield','book','quiver'].includes(worn)) {
    if (weapons.includes('bow')) sheet(dir+'/wheel', C.WHEEL, (a,f)=>fn('wheel',a,f), !!seam, !!seam);
    sheet(`${dir}/water`, C.WATER, (a, f) => fn(weapons[0], a, f), !!seam, !!seam);
  }
  sheet(`${dir}/base`, C.BASE, (a, f) => fn(weapons[0], a, f), !!seam || seam === 0, !!seam); if (tools) sheet(`${dir}/tools`, C.TOOLS, (a, f) => fn('sword', a, f), !!seam || seam === 0, !!seam); for (const w of weapons) sheet(`${dir}/attack_${w}`, C.ATTACK, (a, f) => fn(w, a, f), !!seam || seam === 0, !!seam); };

const P = 'sprites/player';
for (const [cls, ws] of Object.entries(C.CLASS_WEAPONS)) for (const [tag, dye] of [['', null], ...Object.entries(DYES).map(([k, d]) => ['@' + k, d])]) {
  set(`${P}/body/${cls}${tag}`, ws, (w, a, f) => C.bodyFrame(cls, w, a, f, dye), true);
  set(`${P}/body/${cls}_female${tag}`, ws, (w, a, f) => C.bodyFrame(cls, w, a, f, dye, true), true);
  for (const slot in C.DRESS[cls] || {}) set(`${P}/clothes/${cls}_${slot}${tag}`, ws, (w, a, f) => C.dressFrame(cls, slot, w, a, f, dye), true, 1);
}
for (const [id, it] of Object.entries(ITEMS)) if (it.worn) set(`${P}/worn/${id}`, it.only ? C.CLASS_WEAPONS[it.only] : C.ALL_WEAPONS, (w, a, f) => C.gearFrame(it.worn, w, a, f, id), !it.only || it.back, 1);
for (const [id, it] of Object.entries(ITEMS)) if (it.held) set(`${P}/weapon/${id}`, [it.held[0]], (q, a, f) => C.weaponFrame(q, a, f, id), false, 0);
for (const w of C.ALL_WEAPONS) set(`${P}/weapon/${w}`, [w], (q, a, f) => C.weaponFrame(q, a, f, q === 'casting' ? (w === 'staff' ? 'gnarled_staff' : 'willow_wand') : false), false, 0);
sheet(`${P}/tool/tools`, C.TOOLS, C.toolFrame, true);
if (!only && !process.argv.includes("--wheel") && !process.argv.includes("--brawl") && !process.argv.includes("--veil") && !process.argv.includes("--salvo") && !process.argv.includes("--martial") && !process.argv.includes("--pirates") && !process.argv.includes("--casting") && !process.argv.includes("--blades") && !process.argv.includes("--archery") && !process.argv.includes("--fury") && !process.argv.includes("--swing") && !process.argv.includes("--thrust") && !process.argv.includes("--water") && !process.argv.includes("--cave") && !process.argv.includes("--warren") && !process.argv.includes("--player") && !process.argv.includes("--heroes")) {
  for (const [id, c] of Object.entries(C.CREATURES)) sheet('sprites/creatures/' + id, c.cols, c.frame);
  if (!process.argv.includes("--icons")) drawFoes(save, process.argv.includes('--desert') ? [DESERT] : [FOES, DESERT]);
  if (!process.argv.includes('--creatures')) {
    if (!process.argv.includes("--icons")) for (const [k, f] of Object.entries({ ...TILES, ...PLANTS })) canvas('tiles/' + k, f());
    for (const [id, i] of [...Object.entries(ITEMS), ...Object.entries(SKILLS), ...Object.entries(LIFE)]) canvas('icons/' + id, drawIcon(i.icon || i, id));
    COINS.forEach(([a, b], i) => canvas('icons/coin_' + i, drawIcon(["coin", a, b], "coin_" + i)));
  }
}
if (process.argv.includes("--warren") || process.argv.includes("--cave")) {
  for (const k of ["deepwood","cave","caverock","bone","hide","gold"]) canvas("tiles/" + k, TILES[k]());
}
writeFileSync(manifest, JSON.stringify(known, null, 1));
console.log(`${wrote} images written, ${kept} hand-painted files left alone`);
