const KEY = 'sandquest.settings';
export const settings = { music: 50, sfx: 70, pixel: 2, shadows: 'on', view: 110, foliage: 'high', fov: 50, sens: 1, shake: 'on' };
try { Object.assign(settings, JSON.parse(localStorage.getItem(KEY) || '{}')); } catch { /* storage unavailable */ }
const subs = [];
export const onSetting = (f) => subs.push(f);
export function setSetting(k, v) { settings[k] = v; try { localStorage.setItem(KEY, JSON.stringify(settings)); } catch { /* ignore */ } subs.forEach((f) => f(k)); }
