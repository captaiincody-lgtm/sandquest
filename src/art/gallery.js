// Open the dev server with ?art to see every placeholder and save it as a PNG.
import { CHARACTERS } from './characters.js';
import { TILES, PLANTS } from './tiles.js';
import { sheet, tileCanvas, iconCanvas } from './index.js';
import { ITEMS } from '../data/items.js';
import { SKILLS } from '../data/classes.js';
import { LIFE } from '../data/life.js';
export function allArt() {
  const out = [];
  for (const id in CHARACTERS) out.push(['sprites/' + id, sheet(id).canvas]);
  for (const id of [...Object.keys(TILES), ...Object.keys(PLANTS)]) out.push(['tiles/' + id, tileCanvas(id)]);
  for (const [set, pre] of [[ITEMS, ''], [SKILLS, ''], [LIFE, '']]) for (const [id, d] of Object.entries(set)) out.push(['icons/' + pre + id, iconCanvas(id, d.icon)]);
  return out;
}
export function gallery(root) {
  document.body.style.cssText = 'overflow:auto;background:#3b3442;color:#fff;font:14px sans-serif;margin:16px';
  for (const [name, c] of allArt()) {
    const d = document.createElement('div'); d.style.cssText = 'display:inline-block;margin:8px;vertical-align:top';
    const a = document.createElement('a'); a.href = c.toDataURL(); a.download = name.split('/')[1] + '.png'; a.textContent = name; a.style.cssText = 'display:block;color:#ffb38f';
    c.style.cssText = `image-rendering:pixelated;zoom:${c.width > 300 ? 1 : c.width > 20 ? 3 : 4}`; d.append(a, c); root.append(d);
  }
}
