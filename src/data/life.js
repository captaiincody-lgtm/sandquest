export const LIFE = {
  lumberjacking: { name: 'Lumberjacking', verb: 'Chop', node: 'Oak Tree', item: 'oak_log', time: 1.8, exp: 10, respawn: 9, icon: ['axe', '#aebbc6', '#a9713f'], where: 'Oakwhisper Grove, southwest', sfx: 'chop' },
  mining: { name: 'Mining', verb: 'Mine', node: 'Copper Vein', item: 'copper_ore', time: 2, exp: 12, respawn: 10, icon: ['pick', '#aebbc6', '#a9713f'], where: 'Old Quarry, southeast', sfx: 'mine' },
  fishing: { name: 'Fishing', verb: 'Fish', node: 'Fishing Spot', item: 'lake_trout', time: 2.6, exp: 14, respawn: 8, icon: ['rod', '#a9713f', '#8fe0ff'], where: 'Mirror Lake, south', sfx: 'splash' },
  herblore: { name: 'Herblore', verb: 'Pick', node: 'Sageleaf Bush', item: 'sageleaf', time: 1.2, exp: 9, respawn: 8, icon: ['herb', '#6fbf73', '#3f8a52'], where: 'Sageleaf Glade, northeast', sfx: 'pick' },
};
export const lifeNeed = (lv) => Math.round(40 * Math.pow(lv, 1.5));
export const lifeSpeed = (lv) => 1 + (lv - 1) * 0.03;   // gathering speed
export const lifeDouble = (lv) => Math.min(0.6, (lv - 1) * 0.02); // chance of double yield
export const RECIPES = [
  { skill: 'herblore', level: 1, out: 'health_potion', exp: 6, mats: { sageleaf: 3 } },
  { skill: 'herblore', level: 2, out: 'vigor_tonic', exp: 9, mats: { sageleaf: 3, slime_gel: 2 } },
];
