import { G, clamp } from './game.js';
import { settings } from './settings.js';
export const KEYS = {
  up: 'KeyW', down: 'KeyS', left: 'KeyA', right: 'KeyD', attack: 'KeyZ', heavy: 'KeyX', roll: 'KeyC', jump: 'Space', menu: 'Tab',
  interact: 'KeyF', potion: 'KeyR', tonic: 'KeyT', camLeft: 'KeyQ', camRight: 'KeyE',
};
const held = new Set(), pressed = new Set();
export const down = (a) => held.has(KEYS[a]);
export const hit = (a) => pressed.has(KEYS[a] || a);
export const endFrame = () => pressed.clear();
export const releaseAll = () => { held.clear(); pressed.clear(); };
let onKey = () => {}; export const setKeyHandler = (f) => (onKey = f);
export const locked = () => !!document.pointerLockElement;
export const unlock = () => { if (locked()) document.exitPointerLock(); };

export function initInput(canvas) {
  addEventListener('keydown', (e) => {
    if (e.target.matches?.('input,select') && e.code !== 'Tab' && e.code !== 'Escape') return;
    if (G.playing && ['Tab', 'Space', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'].includes(e.code)) e.preventDefault();
    if (e.repeat) return;
    if (onKey(e.code, e)) return;
    held.add(e.code); pressed.add(e.code);
  });
  addEventListener('keyup', (e) => held.delete(e.code));
  addEventListener('blur', releaseAll);
  let drag = null;
  const look = (dx, dy) => { const s = 0.0028 * settings.sens; G.cam.yaw -= dx * s; G.cam.pitch = clamp(G.cam.pitch + dy * s, 0.12, 1.15); };
  canvas.addEventListener('pointerdown', (e) => {
    if (!G.playing || G.paused) return;
    if (locked()) { const k = e.button === 0 ? KEYS.attack : e.button === 2 ? KEYS.heavy : null; if (k) { held.add(k); pressed.add(k); } return; }
    drag = [e.clientX, e.clientY];
    try { const r = canvas.requestPointerLock?.(); r?.catch?.(() => {}); } catch { /* drag to look still works */ }
  });
  addEventListener('pointerup', (e) => { drag = null; held.delete(e.button === 0 ? KEYS.attack : KEYS.heavy); });
  addEventListener('pointermove', (e) => {
    if (!G.playing || G.paused) return;
    if (locked()) look(clamp(e.movementX, -120, 120), clamp(e.movementY, -120, 120));
    else if (drag) { look((e.clientX - drag[0]) * 1.6, (e.clientY - drag[1]) * 1.6); drag = [e.clientX, e.clientY]; }
  });
  canvas.addEventListener('contextmenu', (e) => e.preventDefault());
  canvas.addEventListener('wheel', (e) => { e.preventDefault(); G.cam.dist = clamp(G.cam.dist + Math.sign(e.deltaY) * 0.8, 4.5, 16); }, { passive: false });
}
export function updateCameraKeys(dt) {
  if (down('camLeft') || held.has('ArrowLeft')) G.cam.yaw -= dt * 2.4;
  if (down('camRight') || held.has('ArrowRight')) G.cam.yaw += dt * 2.4;
  if (held.has('ArrowUp')) G.cam.pitch = clamp(G.cam.pitch - dt * 1.2, 0.12, 1.15);
  if (held.has('ArrowDown')) G.cam.pitch = clamp(G.cam.pitch + dt * 1.2, 0.12, 1.15);
}
