import * as THREE from 'three';
import { CHARACTERS } from './characters.js';
import { TILES, PLANTS } from './tiles.js';
import { drawIcon } from './icons.js';
import { drawFrame, FRAME } from './raster.js';
import { ITEMS } from '../data/items.js';

// Any PNG in art/custom replaces the generated placeholder with the same path. See docs/ART.md.
const files = import.meta.glob('/art/custom/**/*.png', { eager: true, query: '?url', import: 'default' });
const custom = {};
export async function loadCustomArt() {
  await Promise.all(Object.entries(files).map(([path, url]) => new Promise((ok) => {
    const img = new Image(); img.onerror = ok;
    img.onload = () => { const c = document.createElement('canvas'); c.width = img.width; c.height = img.height; c.getContext('2d').drawImage(img, 0, 0); custom[path.replace('/art/custom/', '').replace('.png', '')] = c; ok(); };
    img.src = url;
  })));
}
const pixelTex = (canvas, repeat) => {
  const t = new THREE.CanvasTexture(canvas); t.colorSpace = THREE.SRGBColorSpace; t.magFilter = THREE.NearestFilter;
  if (repeat) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.minFilter = THREE.NearestMipmapLinearFilter; t.anisotropy = 4; } else { t.minFilter = THREE.NearestFilter; t.generateMipmaps = false; }
  return t;
};

export function buildSheet(id, dye) {
  const { layout, frame } = CHARACTERS[id], W = layout.cols * FRAME, c = document.createElement('canvas'); c.width = W; c.height = 8 * FRAME;
  const x = c.getContext('2d'), img = x.createImageData(W, c.height);
  for (const [anim, a] of Object.entries(layout)) if (anim !== 'cols') for (let f = 0; f < a.n; f++) {
    const prims = frame(anim, f, dye);
    for (let d = 0; d < 8; d++) drawFrame(img.data, W, (a.from + f) * FRAME, d * FRAME, prims, d * Math.PI / 4);
  }
  x.putImageData(img, 0, 0); return c;
}
const sheets = {};
// Returns { canvas, tex, layout, size } where size is the frame edge in pixels.
export function sheet(id, dyeId) {
  const key = id + (dyeId ? '@' + dyeId : '');
  if (sheets[key]) return sheets[key];
  const own = custom['sprites/' + key] || custom['sprites/' + id], canvas = own || buildSheet(id, dyeId && ITEMS[dyeId].dye), layout = CHARACTERS[id].layout;
  return (sheets[key] = { canvas, tex: pixelTex(canvas), layout, size: canvas.height / 8 });
}
const tiles = {};
export const tileCanvas = (id) => custom['tiles/' + id] || (TILES[id] || PLANTS[id])();
export const tile = (id) => (tiles[id] ||= pixelTex(tileCanvas(id), !PLANTS[id]));
const icons = {}, urls = {}, iconTex = {};
export const iconCanvas = (key, spec) => (icons[key] ||= custom['icons/' + key] || drawIcon(spec));
export const iconURL = (key, spec) => (urls[key] ||= iconCanvas(key, spec).toDataURL());
export const itemIcon = (id) => iconURL(id, ITEMS[id].icon);
export const iconTexture = (key, spec) => (iconTex[key] ||= pixelTex(iconCanvas(key, spec)));
