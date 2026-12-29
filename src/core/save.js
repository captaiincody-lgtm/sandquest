import { CLASSES } from '../data/classes.js';
import { LIFE } from '../data/life.js';
import { MONSTERS } from '../data/monsters.js';
const KEY = 'sandquest.saves';
let mem = {}; // used when the browser blocks storage
const read = () => { try { return JSON.parse(localStorage.getItem(KEY)) || mem; } catch { return mem; } };
const write = (o) => { mem = o; try { localStorage.setItem(KEY, JSON.stringify(o)); return true; } catch { return false; } };
export const listSaves = () => Object.values(read()).sort((a, b) => b.saved - a.saved);
export const saveGame = (p) => { p.saved = Date.now(); return write({ ...read(), [p.id]: JSON.parse(JSON.stringify(p)) }); };
export const deleteSave = (id) => { const o = read(); delete o[id]; write(o); };
export function newGame(cls) {
  const c = CLASSES[cls];
  return upgradeSave({
    v: 1, id: Date.now().toString(36), cls, level: 1, exp: 0, sp: 1, coins: 0, hp: 1e9, res: 1e9, played: 0,
    equip: Object.fromEntries(Object.entries(c.start.equip).map(([s, id]) => [s, { id, plus: 0 }])),
    bag: [...c.start.bag.map((id) => ({ id, n: 1, plus: 0 })), { id: 'health_potion', n: 3, plus: 0 }],
    skills: { [c.skills[0].id]: 1 }, binds: [c.skills[0].id, null, null, null, null, null],
    pos: null, way: 'hearthmere', regions: [], chests: [], stones: ['hearthmere'], dye: null,
  });
}
// Fills in anything a newer version added, so old saves keep loading.
export function upgradeSave(p) {
  p.life ||= {}; for (const k in LIFE) p.life[k] ||= { lv: 1, exp: 0 };
  p.best ||= {}; for (const k in MONSTERS) p.best[k] ||= { exp: 0, kills: 0, found: {} };
  return p;
}
