// Add a monster here, a look in src/art/characters.js, and a spawn entry in src/world/map.js.
export const MONSTERS = {
  slime: {
    name: 'Slime', level: 1, hp: 30, atk: 7, def: 0, exp: 8, coins: [2, 5], speed: 2.4, aggro: 6, reach: 1.5, windup: 0.55, cooldown: 1.7, size: 1, move: 'hop', color: '#7ee06a',
    desc: 'A blob of meadow dew that learned to hold a grudge.',
    drops: [{ id: 'slime_gel', rate: 0.6, n: [1, 2] }, { id: 'health_potion', rate: 0.04 }],
    rare: 'prismatic_core', superRare: 'slime_king_crown',
  },
  giant_rat: {
    name: 'Giant Rat', level: 2, hp: 52, atk: 11, def: 2, exp: 15, coins: [5, 11], speed: 4.3, aggro: 9, reach: 1.6, windup: 0.4, cooldown: 1.3, size: 1, move: 'run', color: '#a08c86',
    desc: 'Nests in the old ruins. Quick, and never as alone as it looks.',
    drops: [{ id: 'rat_tail', rate: 0.55 }, { id: 'health_potion', rate: 0.05 }],
    rare: 'ratcatcher_signet', superRare: 'plaguefang_pendant',
  },
  coyote: {
    name: 'Coyote', level: 3, hp: 85, atk: 16, def: 4, exp: 26, coins: [12, 22], speed: 5.4, aggro: 12, reach: 2.6, windup: 0.5, cooldown: 1.8, size: 1.1, move: 'run', lunge: 9, color: '#c08a52',
    desc: 'Hunts the red flats in pairs. Watch for the crouch before the leap.',
    drops: [{ id: 'coyote_pelt', rate: 0.5 }, { id: 'coyote_fang', rate: 0.2 }, { id: 'vigor_tonic', rate: 0.05 }],
    rare: 'moonpelt_cloak', superRare: 'nightstalker_eyes',
  },
};
export const RARE_RATE = 1 / 500, SUPER_RATE = 1 / 2500;

// Mastery: each kill gives 1 rank exp. `at` is the total needed to hold that rank.
export const RANKS = [
  ['F', 0], ['E', 10], ['D', 30], ['C', 75], ['B', 150], ['A', 300], ['S', 600], ['SS', 1200], ['SSS', 2500], ['SSS+', 5000], ['Mastered', 10000],
].map(([name, at]) => ({ name, at }));
export const COIN_PER_RANK = 10; // percent
