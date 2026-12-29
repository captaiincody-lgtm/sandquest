import * as THREE from 'three';
import { G } from '../core/game.js';
import { sheet } from '../art/index.js';
import { ORIGIN, FRAME } from '../art/raster.js';
import { height } from '../world/map.js';
import { ground } from '../world/collide.js';

const shadowTex = (() => { const c = document.createElement('canvas'); c.width = c.height = 16; const x = c.getContext('2d'); x.fillStyle = '#1b1430'; for (let j = 0; j < 16; j++) for (let i = 0; i < 16; i++) if (Math.hypot(i - 7.5, j - 7.5) < 7.5) x.fillRect(i, j, 1, 1); const t = new THREE.CanvasTexture(c); t.magFilter = THREE.NearestFilter; return t; })();
const shadowGeo = new THREE.PlaneGeometry(1, 1).rotateX(-Math.PI / 2);
const shadowMat = new THREE.MeshBasicMaterial({ map: shadowTex, transparent: true, opacity: 0.38, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -4, polygonOffsetUnits: -4 });

function flashMat(map) {
  const m = new THREE.MeshBasicMaterial({ map, alphaTest: 0.5, side: THREE.DoubleSide }); m.userData = { flash: { value: 0 }, tint: { value: new THREE.Color(1, 1, 1) } };
  m.onBeforeCompile = (s) => { s.uniforms.flash = m.userData.flash; s.uniforms.tint = m.userData.tint; s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nuniform float flash; uniform vec3 tint;').replace('#include <alphatest_fragment>', '#include <alphatest_fragment>\ndiffuseColor.rgb = mix(diffuseColor.rgb, tint, flash);'); };
  m.customProgramCacheKey = () => 'sprite-flash'; return m;
}
// A flat pixel sprite that always turns to the camera and picks one of 8 facings.
export class Sprite {
  constructor(id, dye, { scale = 1, shadow = 1 } = {}) {
    this.scale = scale; this.geo = new THREE.PlaneGeometry(3, 3); this.geo.translate(0, 1.5 - (FRAME - ORIGIN[1]) / FRAME * 3, 0);
    this.mesh = new THREE.Mesh(this.geo, flashMat(null)); this.shadow = new THREE.Mesh(shadowGeo, shadowMat); this.shadow.scale.setScalar(shadow * 1.15); this.shadow.renderOrder = 1; G.scene.add(this.mesh, this.shadow);
    this.anim = 'idle'; this.t = 0; this.fix = null; this.setSheet(id, dye);
  }
  setSheet(id, dye) { this.sheet = sheet(id, dye); this.mesh.material.map = this.sheet.tex; this.mesh.material.needsUpdate = true; this.cell = ''; }
  play(anim, frame = null, rate = 1) { if (anim !== this.anim) { this.anim = anim; this.t = 0; } this.fix = frame; this.rate = rate; }
  flash(v, color = 0xffffff) { this.mesh.material.userData.flash.value = v; this.mesh.material.userData.tint.value.set(color); }
  update(dt, x, y, z, facing) {
    const L = this.sheet.layout, a = L[this.anim]; this.t += dt * (this.rate || 1);
    const f = this.fix ?? Math.floor(this.t * a.fps) % a.n, row = ((Math.round((facing - G.cam.yaw) / (Math.PI / 4)) % 8) + 8) % 8, col = a.from + f, k = col + ',' + row;
    if (k !== this.cell) { this.cell = k; const e = 0.0002, u0 = col / L.cols + e, u1 = (col + 1) / L.cols - e, v1 = 1 - row / 8 - e, v0 = 1 - (row + 1) / 8 + e, uv = this.geo.attributes.uv; uv.setXY(0, u0, v1); uv.setXY(1, u1, v1); uv.setXY(2, u0, v0); uv.setXY(3, u1, v0); uv.needsUpdate = true; }
    this.mesh.position.set(x, y, z); this.mesh.rotation.y = G.cam.yaw;
    const st = Math.min(1.25, 1 / Math.cos(G.cam.pitch * 0.9)); this.mesh.scale.set(this.scale, this.scale * st, this.scale);
    const gy = ground(x, z, y); this.shadow.position.set(x, gy + 0.05, z); this.shadow.rotation.set(0, 0, 0);
    if (gy < height(x, z) + 0.05) { this.shadow.rotation.x = Math.atan((height(x, z - 0.4) - height(x, z + 0.4)) / 0.8); this.shadow.rotation.z = Math.atan((height(x + 0.4, z) - height(x - 0.4, z)) / 0.8); }
  }
  set visible(v) { this.mesh.visible = this.shadow.visible = v; }
  dispose() { G.scene.remove(this.mesh, this.shadow); this.geo.dispose(); this.mesh.material.dispose(); }
}
