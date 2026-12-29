// Shared live state. Everything that needs saving is inside G.p (plain JSON).
export const G = {
  p: null, stats: {}, time: 0, playing: false, paused: false,
  player: null, mobs: [], shots: [], loot: [], nodes: [], chests: [], stones: [], npcs: [],
  scene: null, camera: null, cam: { yaw: 0, pitch: 0.5, dist: 9 },
  timers: [], shake: 0, hitstop: 0,
};
export const after = (sec, fn) => G.timers.push({ at: G.time + sec, fn });
export const rand = (a, b) => a + Math.random() * (b - a);
export const randi = (a, b) => Math.floor(rand(a, b + 1));
export const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
export const lerp = (a, b, t) => a + (b - a) * t;
export const angDiff = (a, b) => { let d = (a - b) % (Math.PI * 2); if (d > Math.PI) d -= Math.PI * 2; if (d < -Math.PI) d += Math.PI * 2; return d; };
export const dist2 = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);
