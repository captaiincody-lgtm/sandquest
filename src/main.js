import '@fontsource/jersey-15/latin-400.css';
import '@fontsource/pixelify-sans/latin-700.css';
import './ui/ui.css';
import * as THREE from 'three';
import { G, clamp, lerp } from './core/game.js';
import { settings, onSetting } from './core/settings.js';
import { initInput, setKeyHandler, updateCameraKeys, endFrame, releaseAll, unlock, hit } from './core/input.js';
import { initAudio } from './core/audio.js';
import { newGame, saveGame, upgradeSave } from './core/save.js';
import { loadCustomArt } from './art/index.js';
import { buildWorld } from './world/build.js';
import { SPAWNS, STONES, height } from './world/map.js';
import { blockedAt } from './world/collide.js';
import { Player } from './entities/player.js';
import { Mob } from './entities/mobs.js';
import { spawnThings, updateThings, nearest } from './entities/things.js';
import { initFx, updateFx } from './entities/fx.js';
import { updateLoot, clearLoot, dropItem } from './entities/loot.js';
import { updateShots, clearShots } from './systems/combat.js';
import { recalc, gainExp, addItem } from './systems/character.js';
import { initOverlay, drawOverlay, clearText } from './ui/overlay.js';
import { initHud, showHud, updateHud } from './ui/hud.js';
import { initMenu, openMenu, closeMenu, menuOpen, menuKey } from './ui/menu.js';
import { initTitle, showTitle } from './ui/title.js';
import { bus } from './ui/bus.js';

const app = document.getElementById('app');
let renderer, autosave = 0, prev = 0, target = null, focusY = 0;

async function boot() {
  app.innerHTML = '<canvas id="view"></canvas><canvas id="over"></canvas><div id="boot">Raising the hills…</div>';
  await Promise.all([loadCustomArt(), Promise.all(['700 20px "Pixelify Sans"', '20px "Jersey 15"'].map((f) => document.fonts.load(f))).catch(() => {})]);
  if (new URLSearchParams(location.search).has('art')) { (await import('./art/gallery.js')).gallery(app); return; }
  await new Promise((r) => setTimeout(r, 30));
  const view = document.getElementById('view');
  try { renderer = new THREE.WebGLRenderer({ canvas: view, antialias: false, powerPreference: 'high-performance' }); } catch { document.getElementById('boot').textContent = 'Sandquest needs WebGL. Try turning on hardware acceleration in your browser.'; return; }
  renderer.shadowMap.type = THREE.BasicShadowMap;
  G.scene = new THREE.Scene(); G.scene.fog = new THREE.Fog(0xb8dcea, 40, 110); G.camera = new THREE.PerspectiveCamera(50, 1, 0.1, 400);
  initInput(view); initOverlay(document.getElementById('over')); G.player = { x: 0, y: 0, z: 999 };
  buildWorld(); initFx(); spawnThings(); initHud(app); initMenu(app, quit); initTitle(app, (c) => play(newGame(c)), (s) => play(upgradeSave(s)));
  setKeyHandler((code) => { if (!G.playing) return false; if (menuOpen()) return menuKey(code); if (code === 'Tab' || code === 'Escape') { if (!G.player.dead) openMenu(); return true; } return false; });
  addEventListener('pointerdown', initAudio); addEventListener('keydown', initAudio);
  addEventListener('resize', resize); onSetting((k) => ['pixel', 'fov', 'view', 'shadows'].includes(k) && resize());
  addEventListener('beforeunload', store); document.addEventListener('visibilitychange', () => document.hidden && store());
  resize(); document.getElementById('boot').remove(); showTitle(true); requestAnimationFrame(frame);
}
function resize() {
  const w = innerWidth, h = innerHeight, c = G.camera; renderer.setPixelRatio(settings.pixel === 1 ? Math.min(2, devicePixelRatio || 1) : 1 / settings.pixel); renderer.setSize(w, h, false);
  c.aspect = w / h; c.fov = settings.fov; c.far = 420; c.updateProjectionMatrix(); G.scene.fog.near = settings.view * 0.4; G.scene.fog.far = settings.view;
  const s = settings.shadows === 'on'; if (renderer.shadowMap.enabled !== s) { renderer.shadowMap.enabled = s; G.sun.castShadow = s; G.scene.traverse((o) => o.material && (o.material.needsUpdate = true)); }
}
export function play(p) {
  G.p = p; G.timers = []; recalc(); p.hp = Math.min(p.hp, G.stats.hp) || G.stats.hp; p.res = Math.min(p.res, G.stats.res);
  const way = STONES.find((s) => s.id === p.way), at = p.pos || [way.x - (way.id === 'hearthmere' ? 5 : 2), way.z + 1]; let [x, z] = at; if (blockedAt(x, height(x, z) + 0.6, z, 0.3) && !p.pos) x -= 2;
  G.player = new Player(x, z); if (p.pos?.[2] != null) G.player.y = p.pos[2]; focusY = G.player.y; G.cam = { yaw: 0, pitch: 0.42, dist: 9 };
  G.chests.forEach((c) => c.sync()); for (const s of SPAWNS) for (let i = 0; i < s.count; i++) G.mobs.push(new Mob(s.mob, s));
  G.playing = true; G.paused = false; autosave = 0; releaseAll(); showTitle(false); showHud(true); saveGame(p); document.activeElement?.blur();
}
function store() { if (!G.playing || !G.p) return true; const pl = G.player; if (!pl.dead) G.p.pos = [pl.x, pl.z, pl.y]; return saveGame(G.p); }
function quit() {
  store(); G.playing = false; G.mobs.forEach((m) => m.sp.dispose()); G.mobs.length = 0; G.player.sp.dispose(); clearLoot(); clearShots(); clearText(); G.timers = []; unlock();
  G.player = { x: 0, y: 0, z: 999 }; showHud(false); showTitle(true);
}
bus.on('rest', store); bus.on('chest', store);

function camera(dt) {
  const c = G.camera;
  if (!G.playing) { const a = performance.now() / 1000 * 0.05; c.position.set(Math.sin(a) * 27, 12, Math.cos(a) * 27); c.lookAt(0, 1.5, 0); G.cam.yaw = a; G.cam.pitch = 0.3; G.sun.position.set(18, 34, 22); G.sun.target.position.set(0, 0, 0); G.sky.position.copy(c.position); return; }
  const p = G.player, k = G.cam; focusY = lerp(focusY, p.y, Math.min(1, dt * 9)); const tx = p.x, ty = focusY + 1.35, tz = p.z, cp = Math.cos(k.pitch), d = [Math.sin(k.yaw) * cp, Math.sin(k.pitch), Math.cos(k.yaw) * cp];
  let L = k.dist; for (let t = 1.2; t < k.dist; t += 0.3) { const X = tx + d[0] * t, Y = ty + d[1] * t, Z = tz + d[2] * t; if (blockedAt(X, Y, Z, 0.15)) { L = Math.max(2.2, t - 0.4); break; } }
  k.cur = k.cur == null ? L : L < k.cur ? lerp(k.cur, L, Math.min(1, dt * 14)) : lerp(k.cur, L, Math.min(1, dt * 3));
  const X = tx + d[0] * k.cur, Z = tz + d[2] * k.cur, Y = Math.max(ty + d[1] * k.cur, height(X, Z) + 0.6), s = settings.shake === 'on' ? G.shake : 0; G.shake = Math.max(0, G.shake - dt * 1.6);
  c.position.set(X, Y, Z); c.lookAt(tx, ty, tz); if (s) { c.position.x += (Math.random() - 0.5) * s; c.position.y += (Math.random() - 0.5) * s; }
  G.sun.target.position.set(Math.round(tx), Math.round(ty), Math.round(tz)); G.sun.position.copy(G.sun.target.position).add(new THREE.Vector3(18, 34, 22)); G.sky.position.set(X, Y, Z);
}
export function step(dt) {
  if (G.playing && !G.paused) {
    if (G.hitstop > 0) { G.hitstop -= dt; dt *= 0.08; }
    G.time += dt; for (let i = G.timers.length - 1; i >= 0; i--) if (G.timers[i]?.at <= G.time) G.timers.splice(i, 1)[0].fn();
    updateCameraKeys(dt); target = nearest(); if (hit('interact') && target && !G.player.busy() && G.player.act?.node !== target) { target.use(); target = null; }
    G.player.update(dt); for (const m of [...G.mobs]) m.update(dt); updateShots(dt); updateLoot(dt); updateThings(dt); updateFx(dt);
    if ((autosave += dt) > 20) { autosave = 0; store(); }
  } else if (!G.playing) { G.time += dt; updateThings(dt); updateFx(dt); }
  endFrame();
}
function frame(now) {
  requestAnimationFrame(frame); const dt = clamp((now - prev) / 1000, 0, 0.05); prev = now;
  step(dt); camera(dt); renderer.render(G.scene, G.camera); if (G.playing) updateHud(); drawOverlay(G.paused ? 0 : dt, G.paused ? null : target);
}
// Handy in the browser console while you're experimenting, e.g. SQ.give('slime_king_crown') or SQ.exp(500)
window.SQ = { G, give: (id, n = 1) => addItem(id, n), exp: gainExp, coins: (n) => (G.p.coins += n), heal: () => { G.p.hp = G.stats.hp; G.p.res = G.stats.res; }, warp: (x, z) => { G.player.x = x; G.player.z = z; G.player.y = height(x, z) + 1; }, drop: (id) => dropItem(id, 1, G.player.x + 1, G.player.y, G.player.z), stats: recalc, play, newGame, step, openMenu, closeMenu };
boot();
