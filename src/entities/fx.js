import * as THREE from 'three';
import { G, rand } from '../core/game.js';
import { height } from '../world/map.js';
// Pixel-cube particles, slash arcs and rings.
const MAX = 500, P = []; let im; const m = new THREE.Matrix4(), col = new THREE.Color(), arcs = [];
export function initFx() { im = new THREE.InstancedMesh(new THREE.BoxGeometry(1, 1, 1), new THREE.MeshBasicMaterial(), MAX); im.frustumCulled = false; im.count = 0; for (let i = 0; i < MAX; i++) im.setColorAt(i, col); G.scene.add(im); }
export function burst(x, y, z, colors, n = 10, { speed = 4, up = 3, size = 0.12, life = 0.5, grav = 12, spread = 0.2 } = {}) {
  if (!Array.isArray(colors)) colors = [colors];
  for (let i = 0; i < n && P.length < MAX; i++) { const a = rand(0, 6.28), s = rand(0.2, 1) * speed; P.push({ x: x + rand(-spread, spread), y: y + rand(-spread, spread), z: z + rand(-spread, spread), vx: Math.cos(a) * s, vy: rand(0.2, 1) * up, vz: Math.sin(a) * s, c: colors[i % colors.length], s: size * rand(0.6, 1.3), t: 0, life: life * rand(0.6, 1.2), grav }); }
}
export function arc(x, y, z, facing, range, deg, color, life = 0.18, inner = 0.45) {
  const L = deg * Math.PI / 180, g = new THREE.RingGeometry(range * inner, range, deg > 300 ? 28 : 12, 1, -L / 2, L).rotateX(-Math.PI / 2); // starts along +x
  const o = new THREE.Mesh(g, new THREE.MeshBasicMaterial({ color, transparent: true, opacity: 0.8, side: THREE.DoubleSide, depthWrite: false })); o.position.set(x, y, z); o.rotation.y = facing - Math.PI / 2; G.scene.add(o); arcs.push({ o, t: 0, life });
}
export const ring = (x, z, r, color, life = 0.4) => arc(x, height(x, z) + 0.25, z, 0, r, 360, color, life, 0.82);
export function updateFx(dt) {
  for (let i = P.length - 1; i >= 0; i--) { const p = P[i]; p.t += dt; if (p.t > p.life) { P.splice(i, 1); continue; } p.vy -= p.grav * dt; p.x += p.vx * dt; p.y += p.vy * dt; p.z += p.vz * dt; const h = height(p.x, p.z) + 0.05; if (p.y < h && p.grav > 0) { p.y = h; p.vy *= -0.3; p.vx *= 0.6; p.vz *= 0.6; } }
  im.count = P.length; P.forEach((p, i) => { const s = p.s * (1 - (p.t / p.life) ** 3); m.makeScale(s, s, s).setPosition(p.x, p.y, p.z); im.setMatrixAt(i, m); im.setColorAt(i, col.set(p.c)); }); im.instanceMatrix.needsUpdate = true; im.instanceColor.needsUpdate = true;
  for (let i = arcs.length - 1; i >= 0; i--) { const a = arcs[i]; a.t += dt; const k = a.t / a.life; if (k >= 1) { G.scene.remove(a.o); a.o.geometry.dispose(); a.o.material.dispose(); arcs.splice(i, 1); continue; } a.o.material.opacity = 0.8 * (1 - k); a.o.scale.setScalar(0.85 + k * 0.2); }
}
