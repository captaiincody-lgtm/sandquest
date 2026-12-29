// Every stat an item, passive or class can grant. `pct` only affects how it is displayed.
export const STATS = {
  hp: { name: 'Max HP' },
  res: { name: 'Max resource' },
  atk: { name: 'Attack' },
  def: { name: 'Defense' },
  crit: { name: 'Crit chance', pct: true },
  critDmg: { name: 'Crit damage', pct: true },
  atkSpeed: { name: 'Attack speed', pct: true },
  speed: { name: 'Move speed', pct: true },
  hpRegen: { name: 'HP / sec' },
  resRegen: { name: 'Resource / sec' },
  coin: { name: 'Coin gain', pct: true },
  lifesteal: { name: 'Lifesteal', pct: true },
  range: { name: 'Attack range', pct: true },
  heavy: { name: 'Heavy attack damage', pct: true },
  backstab: { name: 'Damage from behind', pct: true },
  rollCd: { name: 'Faster dodge recovery', pct: true },
  atkPct: { name: 'Attack', pct: true, hidden: true },
  defPct: { name: 'Defense', pct: true, hidden: true },
  hpPct: { name: 'Max HP', pct: true, hidden: true },
  resPct: { name: 'Max resource', pct: true, hidden: true },
};
const num = (v) => (Math.abs(v % 1) > 0.001 ? v.toFixed(1) : String(Math.round(v)));
export const fmtStat = (k, v) => `${v >= 0 ? '+' : ''}${num(v)}${STATS[k].pct ? '%' : ''} ${STATS[k].name}`;
export const fmtVal = (k, v) => `${num(v)}${STATS[k].pct ? '%' : ''}`;
