// icon: [shape, mainColor, accentColor] -> drawn by src/art/icons.js unless art/custom/icons/<id>.png exists.
// Values are in copper. 100 copper = 1 silver, 100 silver = 1 gold, and so on.
export const SLOTS = {
  head: 'Head', eyes: 'Eyes', ears: 'Earrings', neck: 'Necklace', cape: 'Cape', chest: 'Chest', gloves: 'Gloves',
  main: 'Main hand', off: 'Off hand', legs: 'Legs', feet: 'Feet',
  ring1: 'Ring 1', ring2: 'Ring 2', ring3: 'Ring 3', ring4: 'Ring 4',
};
export const RARITY = { common: '#d9d3cf', uncommon: '#8bd66f', rare: '#62b4ff', epic: '#d98bff', legendary: '#ffb14a' };
export const TABS = { equipment: 'Equipment', consumables: 'Consumables', valuables: 'Valuables', cosmetics: 'Cosmetics' };

const I = {};
const eq = (id, name, slot, icon, stats, value, extra = {}) => (I[id] = { id, name, tab: 'equipment', slot, icon, stats, value, rarity: 'common', ...extra });
const wp = (id, name, weapon, cls, icon, stats, value, extra = {}) => eq(id, name, 'main', icon, stats, value, { weapon, classes: [cls], ...extra });

// Starting weapons and off-hands
wp('training_sword', 'Training Sword', 'sword', 'fighter', ['sword', '#dfe7ec', '#a9713f'], { atk: 6 }, 20);
wp('hunting_bow', 'Hunting Bow', 'bow', 'ranger', ['bow', '#a9713f', '#eee'], { atk: 6 }, 20);
wp('rusty_dagger', 'Rusty Dagger', 'daggers', 'thief', ['dagger', '#c9a58f', '#6b4a34'], { atk: 4, crit: 1 }, 20, { offhand: true });
wp('gnarled_staff', 'Gnarled Staff', 'staff', 'magician', ['staff', '#8a5a34', '#62b4ff'], { atk: 7 }, 20);
wp('willow_wand', 'Willow Wand', 'wand', 'magician', ['wand', '#c9b07a', '#d98bff'], { atk: 6, resRegen: 1 }, 20);
wp('brawler_wraps', "Brawler's Wraps", 'gloves', 'pirate', ['glove', '#d8c7a4', '#d2483f'], { atk: 6, atkSpeed: 3 }, 20);
wp('flintlock', 'Old Flintlock', 'pistol', 'pirate', ['pistol', '#8fa0ad', '#8a5a34'], { atk: 6, crit: 2 }, 20);
eq('wooden_shield', 'Wooden Shield', 'off', ['shield', '#a9713f', '#8fa0ad'], { def: 4 }, 15, { classes: ['fighter'] });
eq('leather_quiver', 'Leather Quiver', 'off', ['quiver', '#8a5a34', '#eee'], { atk: 1, crit: 2 }, 15, { classes: ['ranger'] });
eq('worn_tome', 'Worn Tome', 'off', ['book', '#4468c9', '#e8c15a'], { res: 15 }, 15, { classes: ['magician'] });
eq('lucky_compass', 'Lucky Compass', 'off', ['compass', '#e8c15a', '#d2483f'], { coin: 5 }, 15, { classes: ['pirate'] });

// Sold by the blacksmith
const L = ['#a06a3c', '#6e4524'], F = ['#aebbc6', '#6f7d89'];
eq('leather_cap', 'Leather Cap', 'head', ['helm', ...L], { def: 2, hp: 8 }, 60, { shop: true });
eq('leather_vest', 'Leather Vest', 'chest', ['chest', ...L], { def: 4, hp: 12 }, 120, { shop: true });
eq('leather_breeches', 'Leather Breeches', 'legs', ['legs', ...L], { def: 3, hp: 8 }, 90, { shop: true });
eq('leather_boots', 'Leather Boots', 'feet', ['boots', ...L], { def: 1, speed: 2 }, 70, { shop: true });
eq('leather_gloves', 'Leather Gloves', 'gloves', ['glove', ...L], { def: 1, atkSpeed: 2 }, 70, { shop: true });
eq('traveler_cape', "Traveler's Cape", 'cape', ['cape', '#4f8a7b', '#2f5a50'], { def: 1, hp: 15 }, 150, { shop: true });
const u = { shop: true, rarity: 'uncommon', level: 4 };
eq('iron_helm', 'Iron Helm', 'head', ['helm', ...F], { def: 5, hp: 20 }, 600, u);
eq('iron_cuirass', 'Iron Cuirass', 'chest', ['chest', ...F], { def: 9, hp: 30 }, 1100, u);
eq('iron_greaves', 'Iron Greaves', 'legs', ['legs', ...F], { def: 7, hp: 20 }, 850, u);
eq('iron_sabatons', 'Iron Sabatons', 'feet', ['boots', ...F], { def: 4, speed: 3 }, 650, u);
eq('iron_gauntlets', 'Iron Gauntlets', 'gloves', ['glove', ...F], { def: 4, atk: 2 }, 650, u);

// Found in hidden chests
eq('copper_studs', 'Copper Studs', 'ears', ['earring', '#d98a4e', '#ffd9a8'], { res: 10, resRegen: 0.5 }, 200, { rarity: 'uncommon' });
eq('scout_goggles', "Scout's Goggles", 'eyes', ['goggles', '#8a5a34', '#8fe0ff'], { crit: 3, range: 5 }, 300, { rarity: 'uncommon' });
eq('mossy_band', 'Mossy Band', 'ring', ['ring', '#8fa0ad', '#58c65a'], { hpRegen: 1 }, 200, { rarity: 'uncommon' });
eq('wayfarer_charm', "Wayfarer's Charm", 'neck', ['necklace', '#e8c15a', '#62b4ff'], { speed: 4, hp: 10 }, 300, { rarity: 'uncommon' });

// Monster rares
eq('ratcatcher_signet', "Ratcatcher's Signet", 'ring', ['ring', '#e8c15a', '#d2483f'], { crit: 6, atkSpeed: 6, coin: 15 }, 30000, { rarity: 'epic', desc: 'The guild stopped asking how many.' });
eq('moonpelt_cloak', 'Moonpelt Cloak', 'cape', ['cape', '#b9c4dd', '#6f7ba3'], { atk: 10, def: 6, speed: 8 }, 50000, { rarity: 'epic', desc: 'Silver fur that never gathers dust.' });
eq('slime_king_crown', 'Crown of the Slime King', 'head', ['crown', '#7ee06a', '#f2c84b'], { hp: 120, def: 12, hpRegen: 5 }, 150000, { rarity: 'legendary', desc: 'Still wobbling. Still regal.' });
eq('plaguefang_pendant', 'Plaguefang Pendant', 'neck', ['fangneck', '#efe6cf', '#8bd66f'], { atk: 14, lifesteal: 6, crit: 5 }, 200000, { rarity: 'legendary', desc: 'It bites back on your behalf.' });
eq('nightstalker_eyes', 'Eyes of the Night Stalker', 'eyes', ['goggles', '#2a2433', '#ffd23d'], { atk: 16, critDmg: 40, crit: 8 }, 300000, { rarity: 'legendary', desc: 'Everything warm glows.' });

const it = (tab, id, name, icon, value, desc, extra = {}) => (I[id] = { id, name, tab, icon, value, desc, rarity: 'common', ...extra });
it('valuables', 'slime_gel', 'Slime Gel', ['gel', '#7ee06a', '#d8ffc9'], 2, 'Cold, clingy and oddly useful.');
it('valuables', 'rat_tail', 'Giant Rat Tail', ['tail', '#d99a94', '#a3625d'], 4, 'Longer than you would like.');
it('valuables', 'coyote_pelt', 'Coyote Pelt', ['pelt', '#c08a52', '#e8cfa4'], 9, 'Coarse, warm fur.');
it('valuables', 'coyote_fang', 'Coyote Fang', ['fang', '#efe6cf', '#b8a988'], 12, 'Sharp enough to respect.', { rarity: 'uncommon' });
it('valuables', 'prismatic_core', 'Prismatic Slime Core', ['gem', '#ff9ad5', '#8fe0ff'], 20000, 'Collectors pay absurd sums for these.', { rarity: 'epic' });
it('valuables', 'oak_log', 'Oak Log', ['log', '#a9713f', '#e0b680'], 3, 'Used to upgrade weapons.');
it('valuables', 'copper_ore', 'Copper Ore', ['ore', '#8b8580', '#e08a4c'], 4, 'Used to upgrade weapons.');
it('valuables', 'sageleaf', 'Sageleaf', ['herb', '#6fbf73', '#3f8a52'], 3, 'Brew it into potions from Life Skills.');
it('consumables', 'lake_trout', 'Lake Trout', ['fish', '#7fb2c9', '#e8d9b8'], 4, 'Restores 25 HP.', { use: { hp: 25 } });
it('consumables', 'health_potion', 'Health Potion', ['potion', '#e2453f', '#ffd0c9'], 15, 'Restores 60 HP.', { use: { hp: 60 } });
it('consumables', 'vigor_tonic', 'Vigor Tonic', ['potion', '#f0a63c', '#fff0c9'], 15, 'Restores 50 MP, SP or FP.', { use: { res: 50 } });
it('cosmetics', 'dye_ember', 'Ember Dye', ['dye', '#e2572c', '#ffcf8a'], 500, 'Recolors your outfit. Use again to remove.', { rarity: 'rare', dye: ['#e2572c', '#6d241d'] });
it('cosmetics', 'dye_frost', 'Frost Dye', ['dye', '#a9dcf5', '#fff'], 500, 'Recolors your outfit. Use again to remove.', { rarity: 'rare', dye: ['#a9dcf5', '#4c7fa8'] });
it('cosmetics', 'dye_midnight', 'Midnight Dye', ['dye', '#3a3358', '#8f7ce0'], 500, 'Recolors your outfit. Use again to remove.', { rarity: 'rare', dye: ['#3a3358', '#8f7ce0'] });
export const ITEMS = I;

// Weapon upgrades. Returns what going from +n to +(n+1) costs.
export const MAX_PLUS = 10;
export const upgradeCost = (n) => ({
  coins: Math.round(30 * Math.pow(n + 1, 1.9)),
  mats: {
    copper_ore: 2 + n, oak_log: 1 + n,
    ...(n >= 3 && n < 6 ? { slime_gel: 4 + n * 2 } : {}),
    ...(n >= 6 && n < 8 ? { rat_tail: 6 + n } : {}),
    ...(n >= 8 ? { coyote_fang: 4 + n } : {}),
  },
});
export const itemStats = (inst) => {
  const d = I[inst.id], s = { ...(d.stats || {}) }, p = inst.plus || 0;
  if (p && s.atk) s.atk = Math.round(s.atk * (1 + 0.15 * p) + p);
  return s;
};
export const itemName = (inst) => I[inst.id].name + (inst.plus ? ` +${inst.plus}` : '');
