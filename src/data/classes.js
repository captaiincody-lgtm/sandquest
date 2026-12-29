// Classes, their weapons and their skills. Add a class by adding an entry here
// and a look for it in src/art/characters.js.
export const RESOURCES = {
  MP: { name: 'MP', color: '#4f8dff' },
  SP: { name: 'SP', color: '#58c65a' },
  FP: { name: 'FP', color: '#ff9a3d' },
};

// time/hit are seconds; mult scales Attack. Heavy attacks override the light values.
export const WEAPONS = {
  sword:   { label: 'Sword',   kind: 'melee', range: 2.5, arc: 130, time: 0.4, hit: 0.16, mult: 1, knock: 3,
             heavy: { time: 0.8, hit: 0.42, mult: 2.4, range: 2.9, arc: 170, knock: 8 } },
  daggers: { label: 'Daggers', kind: 'melee', range: 2.1, arc: 120, time: 0.27, hit: 0.1, mult: 0.68, knock: 1.5,
             heavy: { time: 0.55, hit: 0.26, mult: 1.9, range: 2.4, arc: 140, knock: 4 } },
  gloves:  { label: 'Gloves',  kind: 'melee', range: 2.0, arc: 110, time: 0.29, hit: 0.11, mult: 0.74, knock: 2.5,
             heavy: { time: 0.65, hit: 0.34, mult: 2.2, range: 2.3, arc: 110, knock: 11 } },
  bow:     { label: 'Bow',     kind: 'ranged', range: 20, time: 0.48, hit: 0.26, mult: 0.95, knock: 2, proj: 'arrow', speed: 30,
             heavy: { time: 0.95, hit: 0.62, mult: 2.3, knock: 6, pierce: 3, speed: 40 } },
  staff:   { label: 'Staff',   kind: 'ranged', range: 15, time: 0.55, hit: 0.28, mult: 1.1, knock: 2, proj: 'bolt', speed: 19,
             heavy: { time: 1.0, hit: 0.6, mult: 2.0, knock: 6, splash: 2.6, scale: 1.8 } },
  wand:    { label: 'Wand',    kind: 'ranged', range: 14, time: 0.32, hit: 0.14, mult: 0.66, knock: 1, proj: 'spark', speed: 24,
             heavy: { time: 0.7, hit: 0.35, mult: 0.75, knock: 3, count: 3, spread: 14 } },
  pistol:  { label: 'Pistol',  kind: 'ranged', range: 17, time: 0.52, hit: 0.16, mult: 1.1, knock: 3, proj: 'bullet', speed: 48,
             heavy: { time: 0.95, hit: 0.4, mult: 0.62, knock: 7, count: 5, spread: 9, range: 9 } },
};

const P = (id, name, icon, mods, desc) => ({ id, name, icon, type: 'passive', max: 5, mods, desc });
const A = (id, name, icon, cost, cd, power, desc) => ({ id, name, icon, type: 'active', max: 5, cost, cd, power, desc });

export const CLASSES = {
  fighter: {
    name: 'Fighter', resource: 'SP', color: '#d2483f', weaponText: 'Sword and shield',
    blurb: 'Sturdy front-liner. Wide swings, strong defense.',
    base: { hp: 130, res: 60, atk: 9, def: 8, crit: 5, critDmg: 50, resRegen: 4, hpRegen: 0.6 },
    grow: { hp: 16, res: 3, atk: 2, def: 1.6 },
    weapons: ['sword'],
    start: { equip: { main: 'training_sword', off: 'wooden_shield' }, bag: [] },
    skills: [
      A('shield_bash', 'Shield Bash', ['shield', '#7f95a8', '#e8c15a'], 15, 5, [1.6, 0.25], 'Slam forward, hitting everything ahead and stunning it for 1.5s.'),
      A('whirlwind', 'Whirlwind', ['swirl', '#e6edf2', '#d2483f'], 25, 8, [0.7, 0.12], 'Spin in place, striking all enemies around you 4 times.'),
      P('sword_mastery', 'Sword Mastery', ['sword', '#dfe7ec', '#e8c15a'], { atkPct: 5 }, 'Your sword work hits harder.'),
      P('iron_skin', 'Iron Skin', ['chest', '#9aa9b5', '#66727d'], { defPct: 8, hp: 10 }, 'Shrug off more of every hit.'),
      P('second_wind', 'Second Wind', ['heart', '#58c65a', '#fff'], { hpRegen: 0.8 }, 'Recover health constantly.'),
    ],
  },
  ranger: {
    name: 'Ranger', resource: 'FP', color: '#5b9c46', weaponText: 'Bow',
    blurb: 'Long reach and steady crits. Keep your distance.',
    base: { hp: 95, res: 80, atk: 10, def: 4, crit: 12, critDmg: 60, resRegen: 5, hpRegen: 0.4 },
    grow: { hp: 11, res: 4, atk: 2.2, def: 1 },
    weapons: ['bow'],
    start: { equip: { main: 'hunting_bow', off: 'leather_quiver' }, bag: [] },
    skills: [
      A('piercing_shot', 'Piercing Shot', ['arrow', '#ffd98a', '#ff9a3d'], 18, 4, [2.2, 0.35], 'Loose an arrow that passes through every enemy in line.'),
      A('arrow_rain', 'Arrow Rain', ['rain', '#cfe6a8', '#5b9c46'], 30, 10, [0.6, 0.1], 'Arrows pour down on the target area for 6 waves.'),
      P('eagle_eye', 'Eagle Eye', ['eye', '#ffd98a', '#3a2b20'], { crit: 3 }, 'Find the weak points.'),
      P('long_draw', 'Long Draw', ['bow', '#a9713f', '#eee'], { range: 5, heavy: 6 }, 'More reach, and heavier heavy shots.'),
      P('fleet_foot', 'Fleet Foot', ['boots', '#5b9c46', '#3d6b30'], { speed: 3 }, 'Move faster.'),
    ],
  },
  thief: {
    name: 'Thief', resource: 'SP', color: '#7d55a8', weaponText: 'Dual daggers',
    blurb: 'Blinding attack speed. Best from behind.',
    base: { hp: 90, res: 70, atk: 9, def: 4, crit: 15, critDmg: 70, resRegen: 6, hpRegen: 0.4, speed: 6 },
    grow: { hp: 11, res: 3, atk: 2.1, def: 1 },
    weapons: ['daggers'],
    start: { equip: { main: 'rusty_dagger', off: 'rusty_dagger' }, bag: [] },
    skills: [
      A('shadowstep', 'Shadowstep', ['step', '#7d55a8', '#1d1628'], 18, 5, [2, 0.3], 'Vanish and reappear behind your target with a stab.'),
      A('fan_of_knives', 'Fan of Knives', ['fan', '#dfe7ec', '#7d55a8'], 22, 6, [0.9, 0.15], 'Throw 12 knives in every direction.'),
      P('backstab', 'Backstab', ['dagger', '#dfe7ec', '#d2483f'], { backstab: 12 }, 'Hits from behind deal extra damage.'),
      P('nimble', 'Nimble', ['boots', '#7d55a8', '#4b3069'], { rollCd: 10, speed: 1.5 }, 'Dodge again sooner.'),
      P('keen_edge', 'Keen Edge', ['spark', '#fff2b0', '#e8c15a'], { critDmg: 10 }, 'Crits cut deeper.'),
    ],
  },
  magician: {
    name: 'Magician', resource: 'MP', color: '#4468c9', weaponText: 'Staff or wand',
    blurb: 'Big blasts, thin robes. Starts with both weapons.',
    base: { hp: 80, res: 120, atk: 11, def: 2, crit: 6, critDmg: 50, resRegen: 6, hpRegen: 0.3 },
    grow: { hp: 9, res: 8, atk: 2.6, def: 0.7 },
    weapons: ['staff', 'wand'],
    start: { equip: { main: 'gnarled_staff', off: 'worn_tome' }, bag: ['willow_wand'] },
    skills: [
      A('fireball', 'Fireball', ['flame', '#ffb03a', '#e2452c'], 25, 3.5, [2.4, 0.4], 'Hurl a fireball that explodes on impact.'),
      A('frost_nova', 'Frost Nova', ['snow', '#c8f0ff', '#4f8dff'], 30, 8, [1.5, 0.25], 'Freeze the ground around you, slowing enemies for 4s.'),
      P('spell_power', 'Spell Power', ['spark', '#c8f0ff', '#4f8dff'], { atkPct: 6 }, 'All your magic hits harder.'),
      P('arcane_mind', 'Arcane Mind', ['orb', '#4f8dff', '#c8f0ff'], { resPct: 8 }, 'A deeper mana pool.'),
      P('mana_flow', 'Mana Flow', ['drop', '#4f8dff', '#fff'], { resRegen: 1.2 }, 'Mana returns faster.'),
    ],
  },
  pirate: {
    name: 'Pirate', resource: 'FP', color: '#c78a2c', weaponText: 'Gloves or pistol',
    blurb: 'Fists up close, lead from afar. Starts with both weapons.',
    base: { hp: 110, res: 80, atk: 10, def: 5, crit: 8, critDmg: 60, resRegen: 5, hpRegen: 0.5 },
    grow: { hp: 13, res: 4, atk: 2.2, def: 1.2 },
    weapons: ['gloves', 'pistol'],
    start: { equip: { main: 'brawler_wraps', off: 'lucky_compass' }, bag: ['flintlock'] },
    skills: [
      A('cannonball', 'Cannonball', ['bomb', '#4a4f5a', '#ff9a3d'], 25, 6, [2.3, 0.4], 'Lob a cannonball that blasts enemies away.'),
      A('anchor_slam', 'Anchor Slam', ['anchor', '#8fa0ad', '#5f6d78'], 25, 7, [1.8, 0.3], 'Bring down an anchor, stunning everything nearby for 1.2s.'),
      P('swashbuckler', 'Swashbuckler', ['glove', '#c78a2c', '#7a4a1e'], { atkSpeed: 4 }, 'Attack faster with fists or pistol.'),
      P('sea_legs', 'Sea Legs', ['heart', '#d2483f', '#fff'], { hpPct: 5 }, 'More health.'),
      P('plunder', 'Plunder', ['coin', '#f2c84b', '#b8862b'], { coin: 6 }, 'Find more coin in every pocket.'),
    ],
  },
};
export const SKILLS = {};
for (const c of Object.values(CLASSES)) for (const s of c.skills) SKILLS[s.id] = s;
