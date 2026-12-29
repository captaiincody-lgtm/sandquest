import * as THREE from 'three';
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js';
import { G } from '../core/game.js';
import { settings, onSetting } from '../core/settings.js';
import { tile } from '../art/index.js';
import { SIZE, HALF, WATER, REGIONS, region, SMITH, vertH, height, slopeAt, tileAt, pathDist, noise } from './map.js';
import { addCollider } from './collide.js';

let seed = 7; const R = () => ((seed = Math.imul(seed ^ (seed >>> 15), 2246822507) + 0x6d2b79f5 | 0), ((seed ^ (seed >>> 13)) >>> 0) / 4294967296);
const mats = {};
export const surf = (id, o = {}) => (mats[id + JSON.stringify(o)] ||= new THREE.MeshLambertMaterial({ map: tile(id), ...o }));

// Projects textures along the main axis of each face, so every prop keeps the same pixel size.
export function pixelUV(g) {
  g = g.index ? g.toNonIndexed() : g; const p = g.attributes.position, uv = new Float32Array(p.count * 2), a = new THREE.Vector3(), b = new THREE.Vector3(), c = new THREE.Vector3();
  for (let i = 0; i < p.count; i += 3) {
    a.fromBufferAttribute(p, i); b.fromBufferAttribute(p, i + 1); c.fromBufferAttribute(p, i + 2); const n = b.clone().sub(a).cross(c.clone().sub(a)), x = Math.abs(n.x), y = Math.abs(n.y), z = Math.abs(n.z);
    [a, b, c].forEach((v, k) => { const [s, t] = y > x && y > z ? [v.x, v.z] : x > z ? [v.z, v.y] : [v.x, v.y]; uv[(i + k) * 2] = s / 2; uv[(i + k) * 2 + 1] = t / 2; });
  }
  g.setAttribute('uv', new THREE.BufferAttribute(uv, 2)); g.computeVertexNormals(); return g;
}
export const G3 = {
  box: (w, h, d) => pixelUV(new THREE.BoxGeometry(w, h, d).translate(0, h / 2, 0)),
  cyl: (r0, r1, h, n = 7) => pixelUV(new THREE.CylinderGeometry(r1, r0, h, n).translate(0, h / 2, 0)),
  blob: (r, sy = 1, d = 1) => { const g = new THREE.IcosahedronGeometry(r, d); g.scale(1, sy, 1); return pixelUV(g); },
  roof: (w, h, d) => { const s = new THREE.Shape([[-w / 2, 0], [w / 2, 0], [0, h]].map((p) => new THREE.Vector2(...p))); return pixelUV(new THREE.ExtrudeGeometry(s, { depth: d, bevelEnabled: false }).translate(0, 0, -d / 2)); },
};
export class Batch { // collects geometry per texture and merges it into one mesh each
  constructor() { this.m = {}; }
  add(id, g, x = 0, y = 0, z = 0, ry = 0, rx = 0, rz = 0) { g = g.clone(); g.rotateX(rx); g.rotateZ(rz); g.rotateY(ry); g.translate(x, y, z); (this.m[id] ||= []).push(g); return this; }
  build(parent, shadow = true) { for (const id in this.m) { const g = mergeGeometries(this.m[id].map((q) => { q = q.index ? q.toNonIndexed() : q; for (const k in q.attributes) if (!['position', 'normal', 'uv'].includes(k)) q.deleteAttribute(k); return q; })); const m = new THREE.Mesh(g, surf(id, id === 'ember' ? { emissive: 0xff7722, emissiveIntensity: 0.9 } : {})); m.castShadow = shadow; m.receiveShadow = true; parent.add(m); } return parent; }
}

function terrain() {
  const by = {};
  const nrm = (i, j) => { const n = new THREE.Vector3(vertH(i - 1, j) - vertH(i + 1, j), 2, vertH(i, j - 1) - vertH(i, j + 1)); return n.normalize(); };
  for (let j = 0; j < SIZE; j++) for (let i = 0; i < SIZE; i++) {
    const x = i - HALF, z = j - HALF, id = tileAt(x + 0.5, z + 0.5), o = (by[id] ||= { p: [], n: [], u: [], c: [] }), cliff = id === 'rock' || id === 'redrock';
    const gx = Math.abs(vertH(i + 1, j) - vertH(i, j)), gz = Math.abs(vertH(i, j + 1) - vertH(i, j));
    for (const [a, b] of [[0, 0], [0, 1], [1, 0], [1, 0], [0, 1], [1, 1]]) {
      const h = vertH(i + a, j + b), n = nrm(i + a, j + b), X = x + a, Z = z + b, t = 0.9 + noise(X * 0.09 + 3, Z * 0.09) * 0.2;
      o.p.push(X, h, Z); o.n.push(n.x, n.y, n.z); o.c.push(t, t, t);
      o.u.push(...(cliff ? (gx > gz ? [Z / 2, h / 2] : [X / 2, h / 2]) : [X / 2, Z / 2]));
    }
  }
  for (const id in by) {
    const g = new THREE.BufferGeometry(), o = by[id]; for (const [k, a, s] of [['position', o.p, 3], ['normal', o.n, 3], ['uv', o.u, 2], ['color', o.c, 3]]) g.setAttribute(k, new THREE.Float32BufferAttribute(a, s));
    const m = new THREE.Mesh(g, surf(id, { vertexColors: true })); m.receiveShadow = true; G.scene.add(m);
  }
  const w = new THREE.Mesh(new THREE.PlaneGeometry(64, 60).rotateX(-Math.PI / 2), new THREE.MeshLambertMaterial({ map: tile('water'), transparent: true, opacity: 0.78 }));
  const uv = w.geometry.attributes.uv; for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * 32, uv.getY(i) * 30);
  w.position.set(0, WATER, 68); G.scene.add(w); G.water = w;
}

function house(b, x, z, w, d, h, ry, roof) {
  const y = 0.45, turn = Math.abs(Math.sin(ry)) > 0.5, W = turn ? d : w, D = turn ? w : d, f = [Math.sin(ry), Math.cos(ry)], s = [Math.cos(ry), -Math.sin(ry)];
  b.add('brick', G3.box(w + 0.3, 0.6, d + 0.3), x, y - 0.2, z, ry).add('plaster', G3.box(w, h, d), x, y + 0.4, z, ry).add(roof, G3.roof(w + 1.2, 2.6, d + 1), x, y + 0.4 + h, z, ry);
  const face = (o, up, g, id, t = 0.06) => b.add(id, g, x + f[0] * (d / 2 + t) + s[0] * o, y + up, z + f[1] * (d / 2 + t) + s[1] * o, ry);
  face(0, 0.1, G3.box(1.3, 2.1, 0.12), 'darkwood'); face(0, 0, G3.box(1.8, 0.35, 0.9), 'brick', 0.3);
  for (const o of [-w * 0.32, w * 0.32]) { face(o, 1.3, G3.box(1.1, 1.1, 0.1), 'darkwood'); face(o, 1.42, G3.box(0.8, 0.86, 0.14), 'water'); }
  b.add('brick', G3.box(0.8, 2.6, 0.8), x + s[0] * w * 0.28, y + h + 1, z + s[1] * w * 0.28, ry);
  addCollider({ x, z, hx: W / 2, hz: D / 2, top: y + h + 2 });
}
function town() {
  const b = new Batch();
  house(b, 11, -9, 7, 5.5, 3, 0, 'roof'); house(b, 17.5, 8.2, 6, 5, 2.8, -Math.PI / 2, 'slate'); house(b, -13, 9.5, 7, 5.5, 3.2, Math.PI / 2, 'slate'); house(b, -6, 19.5, 6.5, 5, 2.8, Math.PI, 'roof');
  // Smithy: open front, forge at the back
  const { x, z } = SMITH, y = 0.5, X = x - 2.2, Z = z - 4.2;
  b.add('brick', G3.box(9, 0.2, 7), X, y - 0.1, Z).add('brick', G3.box(9, 3.2, 0.5), X, y, Z - 3.2).add('brick', G3.box(0.5, 3.2, 4), X - 4.2, y, Z - 1.4);
  for (const [px, pz] of [[-4.2, 3], [4.2, 3], [4.2, -3]]) { b.add('darkwood', G3.box(0.4, 3.2, 0.4), X + px, y, Z + pz); addCollider({ x: X + px, z: Z + pz, hx: 0.25, hz: 0.25, top: 5 }); }
  b.add('slate', G3.roof(8.4, 2.2, 10.2), X, y + 3.2, Z, Math.PI / 2).add('brick', G3.box(2.8, 1.2, 1.6), X - 1.6, y, Z - 2.1).add('ember', G3.box(2, 0.25, 1), X - 1.6, y + 1.1, Z - 2).add('brick', G3.box(1.6, 5.4, 1), X - 1.6, y + 1.1, Z - 2.6);
  b.add('metal', G3.box(1.2, 0.35, 0.55), x + 1.5, y + 0.75, z - 1.1).add('metal', G3.box(0.5, 0.4, 0.4), x + 1.5, y + 0.4, z - 1.1).add('darkwood', G3.cyl(0.45, 0.4, 0.45, 8), x + 1.5, y - 0.02, z - 1.1);
  b.add('darkwood', G3.box(0.25, 3, 0.25), x + 4.4, y, z + 0.6).add('darkwood', G3.box(1.6, 0.18, 0.18), x + 3.7, y + 2.8, z + 0.6).add('planks', G3.box(1.2, 0.9, 0.12), x + 3.6, y + 1.75, z + 0.6).add('metal', G3.box(0.7, 0.25, 0.2), x + 3.6, y + 2.2, z + 0.6).add('metal', G3.box(0.3, 0.35, 0.2), x + 3.6, y + 1.95, z + 0.6);
  b.add('planks', G3.box(1.1, 1, 1.1), X + 3, y, Z - 1.8).add('planks', G3.cyl(0.5, 0.5, 1.1, 9), X + 1.6, y, Z - 2.3);
  addCollider({ x: X, z: Z - 3.2, hx: 4.5, hz: 0.3, top: 5 }); addCollider({ x: X - 4.2, z: Z - 1.4, hx: 0.3, hz: 2, top: 5 }); addCollider({ x: X - 1.6, z: Z - 2.1, hx: 1.4, hz: 0.9, top: 5 }); addCollider({ x: x + 1.5, z: z - 1.1, hx: 0.5, hz: 0.3, top: y + 1.1 }); addCollider({ x: X + 2.4, z: Z - 2, hx: 1.2, hz: 0.7, top: y + 1.1 });
  G.forge = new THREE.PointLight(0xff8a3c, 40, 12, 1.8); G.forge.position.set(X - 1.6, y + 2, Z - 1); G.scene.add(G.forge); G.forgePos = { x: X - 1.6, y: y + 6.8, z: Z - 2.6 };
  // Well
  b.add('brick', G3.cyl(1.2, 1.2, 0.9, 10), 0, y - 0.1, 0).add('water', G3.cyl(0.9, 0.9, 0.06, 10), 0, y + 0.8, 0).add('darkwood', G3.box(0.2, 2.2, 0.2), -1, y, 0).add('darkwood', G3.box(0.2, 2.2, 0.2), 1, y, 0).add('roof', G3.roof(1.8, 0.9, 2.8), 0, y + 2.1, 0, Math.PI / 2);
  addCollider({ x: 0, z: 0, r: 1.2, top: y + 0.8 });
  // Fences, crates, barrels
  for (let a = 0; a < 44; a++) { const t = a / 44 * Math.PI * 2, fx = Math.cos(t) * 25, fz = Math.sin(t) * 25; if (pathDist(fx, fz) < 3.6) continue; const fy = height(fx, fz); b.add('planks', G3.box(0.28, 1.2, 0.28), fx, fy - 0.1, fz).add('planks', G3.box(3.5, 0.2, 0.12), fx, fy + 0.65, fz, -t + Math.PI / 2); addCollider({ x: fx, z: fz, r: 0.9, top: fy + 1 }); }
  for (const [cx, cz, s] of [[7, -5.4, 1], [7.4, -6.5, 1], [13.6, 10.4, 0.9], [-9, 13.8, 1], [-2.4, 15.6, 0.9]]) { b.add('planks', G3.box(s, s, s), cx, y - 0.05, cz, R()); addCollider({ x: cx, z: cz, hx: s / 2, hz: s / 2, top: y + s - 0.05 }); }
  b.build(G.scene);
}
function ruins() {
  const b = new Batch(), r = region('ruins');
  const wall = (x, z, w, h, d) => { const y = height(x, z) - 0.4; b.add('ruin', G3.box(w, h, d), x, y, z); addCollider({ x, z, hx: w / 2, hz: d / 2, top: y + h }); };
  for (const [x, z, w, h, d] of [[-3.5, -10, 8, 3, 1], [-13.5, -6, 1, 2.2, 8], [8, 9, 1, 2.8, 9], [3, 13.5, 9, 1.6, 1], [13, -4, 1, 3.6, 6], [-4, 6, 4, 1.2, 1], [-15, 9, 1, 2, 6]]) wall(r.x + x, r.z + z, w, h, d);
  for (let i = 0; i < 9; i++) { const a = i * 0.7 + 0.3, x = r.x + Math.cos(a) * 17, z = r.z + Math.sin(a) * 17, h = 1.2 + R() * 3.6, y = height(x, z) - 0.2; if (pathDist(x, z) < 3.5) continue; b.add('ruin', G3.cyl(0.7, 0.62, h, 8), x, y, z).add('ruin', G3.box(1.7, 0.35, 1.7), x, y, z); if (h > 3) b.add('ruin', G3.box(1.6, 0.4, 1.6), x, y + h, z); addCollider({ x, z, r: 0.75, top: y + h + (h > 3 ? 0.4 : 0) }); }
  // Broken tower: climb the blocks to the chest
  const tx = 74, tz = -24, ty = height(tx, tz) - 0.3; wallTop(b, 'ruin', tx, tz, 4, 4, 2.6 + 0.3); wallTop(b, 'ruin', tx - 3, tz + 1, 1.8, 1.8, 1.5); wallTop(b, 'ruin', tx - 3.1, tz + 3.2, 1.6, 1.6, 0.8);
  wall(tx + 1.7, tz, 0.6, 5.4, 4); wall(tx, tz - 1.7, 4, 4.4, 0.6);
  b.build(G.scene);
}
function wallTop(b, id, x, z, w, d, h) { const y = height(x, z) - 0.3; b.add(id, G3.box(w, h, d), x, y, z); addCollider({ x, z, hx: w / 2, hz: d / 2, top: y + h }); return y + h; }
function flats() {
  const b = new Batch(), r = region('flats'), mx = -84, mz = -62;
  const base = height(mx, mz); const step = (x, z, w, top) => { const y = height(x, z) - 1; b.add('redrock', G3.box(w, base + top - y, w), x, y, z); addCollider({ x, z, hx: w / 2, hz: w / 2, top: base + top }); };
  step(mx, mz, 7, 6); step(mx + 1, mz + 1, 5, 6.001);
  // spiral of ledges, each one jump higher than the last
  step(mx + 5.6, mz + 5, 2.6, 1.1); step(mx + 5.4, mz + 1.6, 2.6, 2.2); step(mx + 5.4, mz - 1.8, 2.6, 3.3); step(mx + 4.6, mz - 5.2, 2.6, 4.4); step(mx + 1, mz - 5, 2.6, 5.3);
  for (let i = 0; i < 16; i++) { const a = R() * 6.28, d = 12 + R() * 20, x = r.x + Math.cos(a) * d, z = r.z + Math.sin(a) * d; if (pathDist(x, z) < 4 || Math.hypot(x - mx, z - mz) < 11) continue; const s = 0.8 + R() * 1.7, y = height(x, z) - 0.4; b.add('redrock', G3.blob(s, 1.3, 0), x, y + s * 0.6, z, R() * 6); addCollider({ x, z, r: s * 0.8, top: y + s * 1.7 }); }
  for (let i = 0; i < 9; i++) { const a = R() * 6.28, d = 8 + R() * 24, x = r.x + Math.cos(a) * d, z = r.z + Math.sin(a) * d; if (pathDist(x, z) < 3 || Math.hypot(x - mx, z - mz) < 9) continue; const y = height(x, z) - 0.1; b.add('leaf', G3.cyl(0.32, 0.3, 2.4, 7), x, y, z).add('leaf', G3.box(1.2, 0.35, 0.35), x + 0.5, y + 1.1, z).add('leaf', G3.box(0.35, 0.9, 0.35), x + 1, y + 1.1, z); addCollider({ x, z, r: 0.35, top: y + 2.4 }); }
  b.build(G.scene);
}
function stones() {
  const b = new Batch(), r = region('stones');
  for (let i = 0; i < 9; i++) { const a = i / 9 * 6.28, x = r.x + Math.cos(a) * 8, z = r.z + Math.sin(a) * 8, y = height(x, z) - 0.5, h = 3 + R() * 2; b.add('moss', G3.box(1.4, h, 0.9), x, y, z, -a, (R() - 0.5) * 0.35, (R() - 0.5) * 0.35); addCollider({ x, z, r: 0.75, top: y + h }); }
  b.build(G.scene);
}
export function tree(b, kind, x, y, z, s, ry) {
  if (kind === 'pine') { b.add('bark', G3.cyl(0.24 * s, 0.18 * s, 1.3 * s, 6), x, y - 0.2, z); [[1.5, 0.9, 1.9], [1.2, 1.9, 1.7], [0.8, 2.9, 1.6]].forEach(([r, h, t], i) => b.add('pine', G3.cyl(r * s, 0.12, t * s, 7), x, y + h * s, z, ry + i)); return; }
  b.add('bark', G3.cyl(0.32 * s, 0.22 * s, 2.2 * s, 7), x, y - 0.2, z);
  [[0, 2.7, 0, 1.25], [0.75, 2.3, 0.25, 0.85], [-0.6, 2.35, -0.45, 0.9], [-0.15, 3.4, 0.2, 0.8]].forEach(([a, h, c, r]) => b.add(kind, G3.blob(r * s, 0.82), x + (a * Math.cos(ry) + c * Math.sin(ry)) * s, y + h * s, z + (c * Math.cos(ry) - a * Math.sin(ry)) * s, ry));
}
function scatter() {
  const b = new Batch();
  for (let i = 0; i < 900; i++) {
    const x = (R() - 0.5) * 222, z = (R() - 0.5) * 222, id = tileAt(x, z), d = noise(x * 0.04 + 70, z * 0.04);
    if (!['grass', 'forest', 'rock', 'meadow'].includes(id) || pathDist(x, z) < 4.2 || slopeAt(x, z) > 1.3) continue;
    if (REGIONS.some((r) => Math.hypot(x - r.x, z - r.z) < r.r * (r.id === 'glade' ? 0.95 : r.id === 'grove' ? 0.92 : r.id === 'lake' ? 0.9 : 1.02))) continue;
    if (R() > (id === 'forest' ? 0.95 : d > 0.5 ? 0.7 : 0.2)) continue;
    const y = height(x, z), k = R(), s = 0.85 + R() * 0.5; if (k < 0.12) { b.add('rock', G3.blob(s * 0.9, 0.8, 0), x, y + 0.2, z, R() * 6); addCollider({ x, z, r: s * 0.75, top: y + 0.2 + s * 0.7 }); continue; }
    tree(b, id === 'forest' || y > 4 ? 'pine' : k < 0.75 ? 'leaf' : 'deadleaf', x, y, z, s, R() * 6); addCollider({ x, z, r: 0.34 * s, top: y + 3 * s });
  }
  const q = region('quarry');
  for (let i = 0; i < 26; i++) { const a = i / 26 * 6.28, d = q.r * (1 + R() * 0.12), x = q.x + Math.cos(a) * d, z = q.z + Math.sin(a) * d; if (pathDist(x, z) < 4) continue; const s = 1.5 + R() * 1.6, y = height(x, z); b.add('rock', G3.blob(s, 1.1, 0), x, y + s * 0.4, z, R() * 6); addCollider({ x, z, r: s * 0.85, top: y + s * 1.3 }); }
  b.build(G.scene);
}
let plants = [];
function foliage() {
  plants.forEach((m) => { G.scene.remove(m); m.dispose(); }); plants = []; seed = 99;
  const N = { off: 0, low: 5000, high: 14000 }[settings.foliage]; if (!N) return;
  const a = new THREE.PlaneGeometry(1, 1).translate(0, 0.5, 0), g = mergeGeometries([0, 1, 2, 3].map((k) => a.clone().rotateY(k * Math.PI / 2))); const n = g.attributes.normal; for (let i = 0; i < n.count; i++) n.setXYZ(i, 0, 1, 0);
  const lists = { tuft: [], flower: [], dry: [] }, m = new THREE.Matrix4(), q = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0);
  for (let i = 0; i < N; i++) {
    const x = (R() - 0.5) * 215, z = (R() - 0.5) * 215, id = tileAt(x, z), y = height(x, z); if (y < WATER + 0.6) continue;
    const kind = id === 'meadow' ? (R() < 0.3 ? 'flower' : 'tuft') : id === 'grass' ? (R() < 0.05 ? 'flower' : 'tuft') : id === 'forest' ? 'tuft' : id === 'redsand' ? (R() < 0.3 ? 'dry' : 0) : 0;
    if (!kind || Math.hypot(x - SMITH.x + 2, z - SMITH.z + 4) < 6 || (id === 'grass' && noise(x * 0.15, z * 0.15) < 0.4)) continue;
    const s = 0.65 + R() * 0.5; m.compose(new THREE.Vector3(x, y - 0.05, z), q.setFromAxisAngle(up, R() * 3), new THREE.Vector3(s, s, s)); lists[kind].push(m.clone());
  }
  for (const k in lists) { const im = new THREE.InstancedMesh(g, new THREE.MeshLambertMaterial({ map: tile(k), alphaTest: 0.5 }), lists[k].length); lists[k].forEach((v, i) => im.setMatrixAt(i, v)); im.receiveShadow = true; im.frustumCulled = false; G.scene.add(im); plants.push(im); }
}
function sky() {
  const c = document.createElement('canvas'); c.width = 256; c.height = 128; const x = c.getContext('2d');
  const bands = ['#4d8fd1', '#5b9dd9', '#6babe0', '#7fbae6', '#96c9ea', '#afd7ec', '#c8e4ec']; bands.forEach((k, i) => { x.fillStyle = k; x.fillRect(0, i * 9, 256, 70); });
  seed = 31; for (let i = 0; i < 17; i++) { const cx = R() * 256 | 0, cy = 26 + R() * 26 | 0; for (let k = 0; k < 7; k++) { const w = 6 + R() * 14 | 0, X = cx + (R() - 0.5) * 22 | 0, Y = cy + (R() - 0.5) * 5 | 0; x.fillStyle = '#dcecf2'; x.fillRect(X, Y + 2, w, 2); x.fillStyle = '#ffffff'; x.fillRect(X, Y, w, 2); } }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.magFilter = THREE.NearestFilter; t.minFilter = THREE.NearestFilter;
  G.sky = new THREE.Mesh(new THREE.SphereGeometry(300, 32, 16), new THREE.MeshBasicMaterial({ map: t, side: THREE.BackSide, fog: false, depthWrite: false })); G.sky.renderOrder = -10; G.scene.add(G.sky);
}
export function buildWorld() {
  G.scene.add(new THREE.HemisphereLight(0xe4f1ff, 0x9a8a6c, 1.75));
  const s = (G.sun = new THREE.DirectionalLight(0xfff0d0, 2.1)); s.shadow.mapSize.set(2048, 2048); Object.assign(s.shadow.camera, { left: -34, right: 34, top: 34, bottom: -34, near: 1, far: 140 }); s.shadow.bias = -0.0006; s.shadow.normalBias = 0.05; G.scene.add(s, s.target);
  sky(); terrain(); town(); ruins(); flats(); stones(); scatter(); foliage();
  onSetting((k) => k === 'foliage' && foliage());
}
