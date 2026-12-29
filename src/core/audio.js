import { settings, onSetting } from './settings.js';
// All sound is synthesized, so there are no audio files to manage yet.
let ctx, sfxBus, musBus, noiseBuf;
export function initAudio() {
  if (ctx) { ctx.resume(); return; }
  try { ctx = new (window.AudioContext || window.webkitAudioContext)(); } catch { return; }
  sfxBus = ctx.createGain(); musBus = ctx.createGain(); sfxBus.connect(ctx.destination); musBus.connect(ctx.destination);
  noiseBuf = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate); const d = noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  vol(); onSetting(vol); next = ctx.currentTime + 0.3; setInterval(schedule, 120);
}
const vol = () => { sfxBus.gain.value = (settings.sfx / 100) ** 1.5 * 0.9; musBus.gain.value = (settings.music / 100) ** 1.5 * 0.5; };
function tone(type, f0, f1, dur, v = 0.2, delay = 0, bus = sfxBus) {
  const t = ctx.currentTime + delay, o = ctx.createOscillator(), g = ctx.createGain(); o.type = type; o.frequency.setValueAtTime(f0, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f1), t + dur);
  g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(0.001, t + dur); o.connect(g).connect(bus); o.start(t); o.stop(t + dur + 0.02);
}
function noise(f, dur, v = 0.2, type = 'bandpass', delay = 0, f1) {
  const t = ctx.currentTime + delay, s = ctx.createBufferSource(), b = ctx.createBiquadFilter(), g = ctx.createGain(); s.buffer = noiseBuf; b.type = type; b.frequency.setValueAtTime(f, t); if (f1) b.frequency.exponentialRampToValueAtTime(f1, t + dur);
  g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(0.001, t + dur); s.connect(b).connect(g).connect(sfxBus); s.start(t, Math.random() * 0.5); s.stop(t + dur + 0.02);
}
const arp = (notes, step, type = 'square', v = 0.09) => notes.forEach((n, i) => tone(type, n, n, step * 2.2, v, i * step));
const S = {
  swing: () => noise(900, 0.14, 0.22, 'bandpass', 0, 2600), heavy: () => noise(500, 0.24, 0.34, 'bandpass', 0, 1800),
  hit: () => { noise(700, 0.09, 0.4, 'lowpass'); tone('square', 210, 90, 0.09, 0.13); }, crit: () => { noise(1200, 0.12, 0.4); tone('square', 420, 110, 0.14, 0.16); tone('triangle', 1300, 900, 0.1, 0.12); },
  hurt: () => { tone('sawtooth', 220, 80, 0.2, 0.18); noise(400, 0.12, 0.25, 'lowpass'); }, die: () => arp([330, 277, 220, 165], 0.16, 'triangle', 0.2),
  jump: () => tone('triangle', 260, 520, 0.13, 0.14), land: () => noise(260, 0.07, 0.2, 'lowpass'), roll: () => noise(500, 0.2, 0.2, 'bandpass', 0, 250),
  arrow: () => { noise(2200, 0.1, 0.18, 'bandpass', 0, 900); tone('triangle', 320, 160, 0.09, 0.16); }, bolt: () => tone('triangle', 500, 900, 0.16, 0.16), spark: () => tone('sine', 900, 1500, 0.1, 0.13),
  bullet: () => { noise(1400, 0.16, 0.45, 'lowpass', 0, 200); tone('square', 160, 50, 0.1, 0.16); }, boom: () => { noise(500, 0.45, 0.6, 'lowpass', 0, 60); tone('sine', 120, 35, 0.4, 0.35); },
  frost: () => { noise(5000, 0.4, 0.14, 'highpass'); arp([1568, 1319, 1047], 0.05, 'sine', 0.1); }, step: () => { noise(3000, 0.25, 0.12, 'bandpass', 0, 400); },
  coin: () => { tone('square', 1319, 1319, 0.05, 0.05); tone('square', 1760, 1760, 0.12, 0.05, 0.05); }, pickup: () => tone('triangle', 620, 930, 0.09, 0.13),
  chop: () => { noise(420, 0.09, 0.4, 'lowpass'); tone('triangle', 190, 110, 0.07, 0.18); }, mine: () => { tone('square', 1500, 1200, 0.06, 0.07); noise(2600, 0.05, 0.2); }, splash: () => noise(900, 0.25, 0.22, 'bandpass', 0, 300), pick: () => noise(2400, 0.08, 0.18),
  gather: () => arp([523, 784], 0.07, 'triangle', 0.14), click: () => tone('square', 700, 620, 0.03, 0.045), equip: () => { noise(1800, 0.07, 0.2); tone('triangle', 400, 500, 0.08, 0.12); }, deny: () => tone('square', 170, 130, 0.12, 0.09),
  drink: () => [0, 1, 2].forEach((i) => tone('sine', 300 + i * 90, 460 + i * 90, 0.08, 0.16, i * 0.09)), upgrade: () => { [0, 0.16, 0.32].forEach((d) => { tone('square', 1150, 900, 0.07, 0.1, d); noise(3000, 0.05, 0.25, 'bandpass', d); }); setTimeout(() => arp([523, 659, 784, 1047], 0.07), 460); },
  level: () => arp([392, 523, 659, 784, 1047], 0.09, 'square', 0.1), rank: () => arp([659, 784, 988, 1319], 0.08, 'triangle', 0.18), rare: () => arp([523, 659, 784, 1047, 1319, 1568], 0.1, 'square', 0.1),
  chest: () => { noise(300, 0.2, 0.25, 'lowpass'); arp([440, 554, 659, 880], 0.09, 'triangle', 0.17); }, discover: () => arp([294, 440, 587, 740], 0.18, 'triangle', 0.18),
};
export const sfx = (n) => { if (ctx && settings.sfx > 0) try { S[n]?.(); } catch { /* audio is optional */ } };
export const ui = () => sfx('click');

// Music: a slow four-chord wander with a melody that varies each pass.
let next = 0, beat = 0;
const mtof = (m) => 440 * 2 ** ((m - 69) / 12);
const CH = [[50, 57, 62, 66], [47, 54, 59, 62], [43, 50, 55, 59], [45, 52, 57, 61]], SCALE = [74, 76, 78, 81, 83, 86];
let mel = 2;
function schedule() {
  if (ctx.state !== 'running') return;
  while (next < ctx.currentTime + 0.4) {
    const d = next - ctx.currentTime, bar = Math.floor(beat / 8) % 4, st = beat % 8, ch = CH[bar];
    if (st === 0) tone('triangle', mtof(ch[0] - 12), mtof(ch[0] - 12), 2.2, 0.3, d, musBus);
    tone('triangle', mtof(ch[[0, 2, 1, 3, 2, 1, 3, 2][st]] + 12), mtof(ch[[0, 2, 1, 3, 2, 1, 3, 2][st]] + 12), 0.6, 0.09, d, musBus);
    if (Math.floor(beat / 32) % 3 !== 2 && (st === 0 || (st % 2 === 0 && Math.random() < 0.55))) { mel = Math.max(0, Math.min(5, mel + [-1, 1, -2, 2, 1][Math.random() * 5 | 0])); tone('square', mtof(SCALE[mel]), mtof(SCALE[mel]), 0.7, 0.045, d, musBus); }
    next += 0.33; beat++;
  }
}
