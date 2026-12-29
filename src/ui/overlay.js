import * as THREE from 'three';
import { G, clamp, rand } from '../core/game.js';
import { LIFE } from '../data/life.js';
// 2D layer over the 3D view: floating numbers, enemy nameplates, gather bar and interact prompt.
let cv, x; const texts = [], v = new THREE.Vector3();
export function initOverlay(c) { cv = c; x = c.getContext('2d'); }
export function floatText(X, Y, Z, text, color, size = 1) { if (texts.length < 80) texts.push({ X: X + rand(-0.3, 0.3), Y, Z: Z + rand(-0.2, 0.2), text: String(text), color, size, t: 0 }); }
export const clearText = () => { texts.length = 0; };
function proj(X, Y, Z) { v.set(X, Y, Z).project(G.camera); return v.z > 1 ? null : [(v.x * 0.5 + 0.5) * cv.clientWidth, (-v.y * 0.5 + 0.5) * cv.clientHeight]; }
function label(s, X, Y, px, color) { x.font = `${px * 1.18}px "Jersey 15", monospace`; x.textAlign = 'center'; x.lineJoin = 'round'; x.lineWidth = Math.max(3, px * 0.24); x.strokeStyle = '#1c1322'; x.strokeText(s, X, Y); x.fillStyle = color; x.fillText(s, X, Y); }
export function drawOverlay(dt, target) {
  const d = Math.min(2, devicePixelRatio || 1), W = cv.clientWidth, H = cv.clientHeight; if (cv.width !== Math.round(W * d) || cv.height !== Math.round(H * d)) { cv.width = Math.round(W * d); cv.height = Math.round(H * d); }
  x.setTransform(d, 0, 0, d, 0, 0); x.clearRect(0, 0, W, H); if (!G.playing) return;
  for (const m of G.mobs) {
    if (m.dead) continue; const far = Math.hypot(m.x - G.player.x, m.z - G.player.z), fight = !['idle', 'walk'].includes(m.state) || m.hp < m.def.hp; if (far > (fight ? 24 : 11)) continue;
    const s = proj(m.x, m.y + 1.75 * m.def.size, m.z); if (!s) continue; const diff = m.def.level - G.p.level;
    label(`Lv${m.def.level} ${m.def.name}`, s[0], s[1], 15, diff > 1 ? '#ff8f7a' : diff < -2 ? '#c9c2bb' : '#ffffff');
    if (fight) { const w = 58, X = Math.round(s[0] - w / 2), Y = Math.round(s[1] + 5); x.fillStyle = '#1c1322'; x.fillRect(X - 2, Y - 2, w + 4, 9); x.fillStyle = '#5a3440'; x.fillRect(X, Y, w, 5); x.fillStyle = '#e5533f'; x.fillRect(X, Y, Math.round(w * clamp(m.hp / m.def.hp, 0, 1)), 5); }
  }
  for (const n of G.npcs) if (Math.hypot(n.x - G.player.x, n.z - G.player.z) < 18) { const s = proj(n.x, n.y + 2.55, n.z); if (s) { label(n.name, s[0], s[1], 17, '#ffd9a0'); label(n.title, s[0], s[1] + 15, 13, '#d9c9c0'); } }
  for (let i = texts.length - 1; i >= 0; i--) { const t = texts[i]; t.t += dt; if (t.t > 0.9) { texts.splice(i, 1); continue; } const s = proj(t.X, t.Y + t.t * 1.3, t.Z); if (!s) continue; x.globalAlpha = clamp((0.9 - t.t) * 4, 0, 1); label(t.text, s[0], s[1], 22 * t.size * (t.t < 0.08 ? 0.7 + t.t * 8 : t.t < 0.16 ? 1.34 - (t.t - 0.08) * 4.2 : 1), t.color); x.globalAlpha = 1; }
  const a = G.player.act; if (a?.type === 'gather') { const s = proj(G.player.x, G.player.y + 2.3, G.player.z); if (s) { const w = 84, X = s[0] - w / 2, Y = s[1]; x.fillStyle = '#1c1322'; x.fillRect(X - 3, Y - 3, w + 6, 14); x.fillStyle = '#4b3a55'; x.fillRect(X, Y, w, 8); x.fillStyle = '#7fd6a0'; x.fillRect(X, Y, w * clamp(a.t / a.dur, 0, 1), 8); label(LIFE[a.node.skill].name, s[0], Y - 9, 15, '#fff'); } }
  else if (target && !G.player.dead) { const s = proj(target.x, target.y + (target.sp ? 0.2 : target.skill === 'fishing' ? 1.2 : 2.6), target.z); if (s) { const X = clamp(s[0], 130, W - 130), Y = clamp(s[1], 60, H - 170); x.font = '21px "Jersey 15", monospace'; const w = x.measureText(target.label).width; x.fillStyle = '#2b1f33'; x.fillRect(X - w / 2 - 38, Y - 19, w + 56, 30); x.strokeStyle = '#8b6f94'; x.lineWidth = 2; x.strokeRect(X - w / 2 - 38, Y - 19, w + 56, 30); x.fillStyle = '#ff9a6b'; x.fillRect(X - w / 2 - 32, Y - 14, 20, 20); x.fillStyle = '#2b1f33'; x.fillText('F', X - w / 2 - 22, Y + 2); x.fillStyle = '#fff4e6'; x.fillText(target.label, X + 6, Y + 2); } }
}
