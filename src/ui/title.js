import { CLASSES, RESOURCES } from '../data/classes.js';
import { listSaves, deleteSave } from '../core/save.js';
import { sheet } from '../art/index.js';
import { iconURL } from '../art/index.js';
import { sfx } from '../core/audio.js';
let el, pick = 'fighter', start, load, raf = 0, arm = null;
export function initTitle(root, onNew, onLoad) {
  start = onNew; load = onLoad; el = document.createElement('div'); el.id = 'title'; root.append(el);
  el.addEventListener('click', (e) => { const b = e.target.closest('[data-t]'); if (!b) return; const { t, v } = b.dataset; sfx('click');
    if (t === 'pick') { pick = v; render(); el.querySelector(`[data-v="${v}"]`).focus(); } if (t === 'go') start(pick); if (t === 'load') load(listSaves().find((s) => s.id === v)); if (t === 'del') { if (arm === v) { deleteSave(v); arm = null; } else arm = v; render(); } });
}
const who = (c) => `${c}_${CLASSES[c].weapons[0]}`;
export function showTitle(on) { el.hidden = !on; cancelAnimationFrame(raf); if (on) { arm = null; render(); tick(); } }
function render() {
  const c = CLASSES[pick], saves = listSaves();
  el.innerHTML = `<header><h1>Sandquest</h1>${saves.length ? `<div class="saves">${saves.map((s) => `<div><button data-t="load" data-v="${s.id}"><canvas data-c="${s.cls}" width="48" height="48"></canvas><span>Continue<small>${CLASSES[s.cls].name}, level ${s.level}</small></span></button><button class="del" data-t="del" data-v="${s.id}">${arm === s.id ? 'Delete for good?' : 'Delete'}</button></div>`).join('')}</div>` : ''}</header>
  <main><div class="classes" role="group" aria-label="Class">${Object.entries(CLASSES).map(([k, q]) => `<button data-t="pick" data-v="${k}" class="${k === pick ? 'on' : ''}" style="--c:${q.color}" aria-pressed="${k === pick}"><canvas data-c="${k}" width="48" height="48"></canvas><b>${q.name}</b></button>`).join('')}</div>
  <div class="info" style="--c:${c.color}"><div><h2>${c.name}</h2><p>${c.blurb}</p><p><b>${c.weaponText}</b>, powered by <b style="color:${RESOURCES[c.resource].color}">${c.resource}</b></p></div><ul>${c.skills.filter((s) => s.type === 'active').map((s) => `<li><img alt="" src="${iconURL(s.id, s.icon)}"><span><b>${s.name}</b><small>${s.desc}</small></span></li>`).join('')}</ul><button class="primary" data-t="go">Begin as ${c.name}</button></div></main>`;
}
function tick() {
  raf = requestAnimationFrame(tick); const t = performance.now() / 1000;
  el.querySelectorAll('canvas[data-c]').forEach((c) => { const on = c.closest('.on'), sh = sheet(who(c.dataset.c)), n = sh.size, a = sh.layout[on ? 'run' : 'idle'], f = a.from + Math.floor(t * a.fps) % a.n, row = on ? Math.floor(t * 1.3) % 8 : 0, k = f + ',' + row; if (c.k === k) return; c.k = k; const x = c.getContext('2d'); if (c.width !== n) c.width = c.height = n; x.clearRect(0, 0, n, n); x.drawImage(sh.canvas, f * n, row * n, n, n, 0, 0, n, n); });
}
