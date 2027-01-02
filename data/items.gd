class_name Items
## Every item. Icons come from assets/icons/<id>.png. Values are in copper.
## Gear shows on the character when assets/sprites/player/worn/<id>/ exists.

const SLOTS := {
	"head": "Head",
	"eyes": "Eyes",
	"ears": "Earrings",
	"neck": "Necklace",
	"cape": "Cape",
	"chest": "Chest",
	"gloves": "Gloves",
	"main": "Main hand",
	"off": "Off hand",
	"legs": "Legs",
	"feet": "Feet",
	"ring1": "Ring 1",
	"ring2": "Ring 2",
	"ring3": "Ring 3",
	"ring4": "Ring 4",
}

const RARITY := {
	"common": "#d9d3cf",
	"uncommon": "#8bd66f",
	"rare": "#62b4ff",
	"epic": "#d98bff",
	"legendary": "#ffb14a",
}

const TABS := {
	"equipment": "Equipment",
	"consumables": "Consumables",
	"valuables": "Valuables",
	"cosmetics": "Cosmetics",
}

const LISTED := {
	"first_fighter_head": {"name": "Squire Cap", "tab": "equipment", "slot": "head", "stats": {}, "value": 1, "rarity": "common", "starter": "cap", "hue": 1},
	"first_fighter_chest": {"name": "Squire Shirt", "tab": "equipment", "slot": "chest", "stats": {}, "value": 1, "rarity": "common", "starter": "shirt", "hue": 1},
	"first_fighter_legs": {"name": "Squire Pants", "tab": "equipment", "slot": "legs", "stats": {}, "value": 1, "rarity": "common", "starter": "pants", "hue": 1},
	"first_ranger_head": {"name": "Scout Cap", "tab": "equipment", "slot": "head", "stats": {}, "value": 1, "rarity": "common", "starter": "cap", "hue": 10},
	"first_ranger_chest": {"name": "Scout Shirt", "tab": "equipment", "slot": "chest", "stats": {}, "value": 1, "rarity": "common", "starter": "shirt", "hue": 10},
	"first_ranger_legs": {"name": "Scout Pants", "tab": "equipment", "slot": "legs", "stats": {}, "value": 1, "rarity": "common", "starter": "pants", "hue": 10},
	"first_thief_head": {"name": "Runner Cap", "tab": "equipment", "slot": "head", "stats": {}, "value": 1, "rarity": "common", "starter": "cap", "hue": 3},
	"first_thief_chest": {"name": "Runner Shirt", "tab": "equipment", "slot": "chest", "stats": {}, "value": 1, "rarity": "common", "starter": "shirt", "hue": 3},
	"first_thief_legs": {"name": "Runner Pants", "tab": "equipment", "slot": "legs", "stats": {}, "value": 1, "rarity": "common", "starter": "pants", "hue": 3},
	"first_magician_head": {"name": "Apprentice Cap", "tab": "equipment", "slot": "head", "stats": {}, "value": 1, "rarity": "common", "starter": "cap", "hue": 6},
	"first_magician_chest": {"name": "Apprentice Shirt", "tab": "equipment", "slot": "chest", "stats": {}, "value": 1, "rarity": "common", "starter": "shirt", "hue": 6},
	"first_magician_legs": {"name": "Apprentice Pants", "tab": "equipment", "slot": "legs", "stats": {}, "value": 1, "rarity": "common", "starter": "pants", "hue": 6},
	"first_pirate_head": {"name": "Deckhand Cap", "tab": "equipment", "slot": "head", "stats": {}, "value": 1, "rarity": "common", "starter": "cap", "hue": 14},
	"first_pirate_chest": {"name": "Deckhand Shirt", "tab": "equipment", "slot": "chest", "stats": {}, "value": 1, "rarity": "common", "starter": "shirt", "hue": 14},
	"first_pirate_legs": {"name": "Deckhand Pants", "tab": "equipment", "slot": "legs", "stats": {}, "value": 1, "rarity": "common", "starter": "pants", "hue": 14},
	"training_sword": {"name": "Training Sword", "tab": "equipment", "slot": "main", "stats": {"atk": 6}, "value": 20, "rarity": "common", "weapon": "sword", "classes": ["fighter"]},
	"hunting_bow": {"name": "Hunting Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 6}, "value": 20, "rarity": "common", "weapon": "bow", "classes": ["ranger"]},
	"rusty_dagger": {"name": "Rusty Dagger", "tab": "equipment", "slot": "main", "stats": {"atk": 4, "crit": 1}, "value": 20, "rarity": "common", "weapon": "daggers", "classes": ["thief"], "offhand": true},
	"gnarled_staff": {"name": "Gnarled Staff", "tab": "equipment", "slot": "main", "stats": {"atk": 7}, "value": 20, "rarity": "common", "weapon": "staff", "classes": ["magician"]},
	"willow_wand": {"name": "Willow Wand", "tab": "equipment", "slot": "main", "stats": {"atk": 6, "resRegen": 1}, "value": 20, "rarity": "common", "weapon": "wand", "classes": ["magician"]},
	"brawler_wraps": {"name": "Brawler's Wraps", "tab": "equipment", "slot": "main", "stats": {"atk": 6, "atkSpeed": 3}, "value": 20, "rarity": "common", "weapon": "gloves", "classes": ["pirate"]},
	"flintlock": {"name": "Old Flintlock", "tab": "equipment", "slot": "off", "stats": {"atk": 3, "crit": 2}, "value": 20, "rarity": "common", "weapon": "pistol", "classes": ["pirate"]},
	"wooden_shield": {"name": "Wooden Shield", "tab": "equipment", "slot": "off", "stats": {"def": 4}, "value": 15, "rarity": "common", "classes": ["fighter"]},
	"leather_quiver": {"name": "Leather Quiver", "tab": "equipment", "slot": "off", "stats": {"atk": 1, "crit": 2}, "value": 15, "rarity": "common", "classes": ["ranger"]},
	"worn_tome": {"name": "Worn Tome", "tab": "equipment", "slot": "off", "stats": {"res": 15}, "value": 15, "rarity": "common", "classes": ["magician"]},
	"lucky_compass": {"name": "Lucky Compass", "tab": "equipment", "slot": "neck", "stats": {"coin": 5}, "value": 15, "rarity": "common", "classes": ["pirate"]},
	"leather_cap": {"armor": "medium", "name": "Leather Cap", "tab": "equipment", "slot": "head", "stats": {"def": 2, "hp": 8}, "value": 60, "rarity": "common", "shop": true},
	"leather_vest": {"armor": "medium", "name": "Leather Vest", "tab": "equipment", "slot": "chest", "stats": {"def": 4, "hp": 12}, "value": 120, "rarity": "common", "shop": true},
	"leather_breeches": {"armor": "medium", "name": "Leather Breeches", "tab": "equipment", "slot": "legs", "stats": {"def": 3, "hp": 8}, "value": 90, "rarity": "common", "shop": true},
	"leather_boots": {"armor": "medium", "name": "Leather Boots", "tab": "equipment", "slot": "feet", "stats": {"def": 1, "speed": 2}, "value": 70, "rarity": "common", "shop": true},
	"leather_gloves": {"armor": "medium", "name": "Leather Gloves", "tab": "equipment", "slot": "gloves", "stats": {"def": 1, "atkSpeed": 2}, "value": 70, "rarity": "common", "shop": true},
	"traveler_cape": {"name": "Traveler's Cape", "tab": "equipment", "slot": "cape", "stats": {"def": 1, "hp": 15}, "value": 150, "rarity": "common", "shop": true},
	"iron_helm": {"armor": "heavy", "name": "Iron Helm", "tab": "equipment", "slot": "head", "stats": {"def": 5, "hp": 20}, "value": 600, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_cuirass": {"armor": "heavy", "name": "Iron Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 9, "hp": 30}, "value": 1100, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_greaves": {"armor": "heavy", "name": "Iron Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 7, "hp": 20}, "value": 850, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_sabatons": {"armor": "heavy", "name": "Iron Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 4, "speed": 3}, "value": 650, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_gauntlets": {"armor": "heavy", "name": "Iron Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"def": 4, "atk": 2}, "value": 650, "rarity": "uncommon", "shop": true, "level": 4},
	"copper_studs": {"name": "Copper Studs", "tab": "equipment", "slot": "ears", "stats": {"res": 10, "resRegen": 0.5}, "value": 200, "rarity": "uncommon"},
	"scout_goggles": {"name": "Scout's Goggles", "tab": "equipment", "slot": "eyes", "stats": {"crit": 3, "range": 5}, "value": 300, "rarity": "uncommon"},
	"mossy_band": {"name": "Mossy Band", "tab": "equipment", "slot": "ring", "stats": {"hpRegen": 1}, "value": 200, "rarity": "uncommon"},
	"wayfarer_charm": {"name": "Wayfarer's Charm", "tab": "equipment", "slot": "neck", "stats": {"speed": 4, "hp": 10}, "value": 300, "rarity": "uncommon"},
	"ratcatcher_signet": {"name": "Ratcatcher's Signet", "tab": "equipment", "slot": "ring", "stats": {"crit": 6, "atkSpeed": 6, "coin": 15}, "value": 30000, "rarity": "epic", "desc": "The guild stopped asking how many."},
	"moonpelt_cloak": {"name": "Moonpelt Cloak", "tab": "equipment", "slot": "cape", "stats": {"atk": 10, "def": 6, "speed": 8}, "value": 50000, "rarity": "epic", "desc": "Silver fur that never gathers dust."},
	"slime_king_crown": {"name": "Crown of the Slime King", "tab": "equipment", "slot": "head", "stats": {"hp": 120, "def": 12, "hpRegen": 5}, "value": 150000, "rarity": "legendary", "desc": "Still wobbling. Still regal."},
	"plaguefang_pendant": {"name": "Plaguefang Pendant", "tab": "equipment", "slot": "neck", "stats": {"atk": 14, "lifesteal": 6, "crit": 5}, "value": 200000, "rarity": "legendary", "desc": "It bites back on your behalf."},
	"nightstalker_eyes": {"name": "Eyes of the Night Stalker", "tab": "equipment", "slot": "eyes", "stats": {"atk": 16, "critDmg": 40, "crit": 8}, "value": 300000, "rarity": "legendary", "desc": "Everything warm glows."},
	"slime_gel": {"name": "Slime Gel", "tab": "valuables", "value": 2, "desc": "Cold, clingy and oddly useful.", "rarity": "common"},
	"rat_tail": {"name": "Giant Rat Tail", "tab": "valuables", "value": 4, "desc": "Longer than you would like.", "rarity": "common"},
	"coyote_pelt": {"name": "Coyote Pelt", "tab": "valuables", "value": 9, "desc": "Coarse, warm fur.", "rarity": "common"},
	"coyote_fang": {"name": "Coyote Fang", "tab": "valuables", "value": 12, "desc": "Sharp enough to respect.", "rarity": "uncommon"},
	"prismatic_core": {"name": "Prismatic Slime Core", "tab": "valuables", "value": 20000, "desc": "Collectors pay absurd sums for these.", "rarity": "epic"},
	"oak_log": {"name": "Oak Log", "tab": "valuables", "value": 3, "desc": "Used to upgrade weapons, and to cook on.", "rarity": "common"},
	"copper_ore": {"name": "Copper Ore", "tab": "valuables", "value": 4, "desc": "Used to upgrade weapons.", "rarity": "common"},
	"sageleaf": {"name": "Sageleaf", "tab": "valuables", "value": 3, "desc": "Brew it into potions from Life Skills.", "rarity": "common"},
	"lake_trout": {"name": "Raw Lake Trout", "tab": "valuables", "value": 4, "desc": "Slippery, and not safe to eat until it's cooked.", "rarity": "common"},
	"grilled_trout": {"name": "Grilled Trout", "tab": "consumables", "value": 10, "desc": "Restores 50 HP.", "rarity": "common", "use": {"hp": 50}, "food": true, "brew": {"hpRegen": 0.5}, "minutes": 10},
	"trout_skewers": {"name": "Trout Skewers", "tab": "consumables", "value": 20, "desc": "Restores 85 HP.", "rarity": "common", "use": {"hp": 85}, "food": true, "brew": {"hpRegen": 0.8}, "minutes": 10},
	"maple_trout": {"name": "Maple-Smoked Trout", "tab": "consumables", "value": 32, "desc": "Restores 125 HP.", "rarity": "uncommon", "use": {"hp": 125}, "food": true, "brew": {"hpRegen": 1.2}, "minutes": 10},
	"anglers_stew": {"name": "Angler's Stew", "tab": "consumables", "value": 55, "desc": "Restores 175 HP.", "rarity": "uncommon", "use": {"hp": 175}, "food": true, "brew": {"hpRegen": 1.6, "resRegen": 0.5}, "minutes": 10},
	"roast_carp": {"name": "Roast Gilded Carp", "tab": "consumables", "value": 95, "desc": "Restores 240 HP.", "rarity": "uncommon", "use": {"hp": 240}, "food": true, "brew": {"hpRegen": 2.2}, "minutes": 10},
	"kings_feast": {"name": "Sunken King's Feast", "tab": "consumables", "value": 260, "desc": "Restores 380 HP.", "rarity": "rare", "use": {"hp": 380}, "food": true, "brew": {"hpRegen": 3, "hpPct": 5, "atkPct": 3}, "minutes": 10},
	"elm_log": {"name": "Elm Log", "tab": "valuables", "value": 6, "desc": "Pale and even. Good for skewers.", "rarity": "common"},
	"maple_log": {"name": "Redmaple Log", "tab": "valuables", "value": 10, "desc": "Smokes sweet over a cookfire.", "rarity": "common"},
	"pine_log": {"name": "Duskpine Log", "tab": "valuables", "value": 15, "desc": "Sticky with resin and burns hot.", "rarity": "common"},
	"fiber": {"name": "Fiber", "tab": "valuables", "value": 1, "desc": "Tough strands of tall grass. Twist it into wraps with Alchemy.", "rarity": "common"},
	"herb_wrap": {"name": "Herbal Wrap", "tab": "consumables", "value": 8, "desc": "Restores 40 HP.", "rarity": "common", "use": {"hp": 40}},
	"health_potion": {"name": "Health Potion", "tab": "consumables", "value": 15, "desc": "Restores 60 HP.", "rarity": "common", "use": {"hp": 60}},
	"vigor_tonic": {"name": "Vigor Tonic", "tab": "consumables", "value": 15, "desc": "Restores 50 MP, SP or FP.", "rarity": "common", "use": {"res": 50}},
	"dye_ember": {"name": "Ember Dye", "tab": "cosmetics", "value": 500, "desc": "Colors any piece you wear, as often as you like. Choose the pieces in Cosmetics.", "rarity": "rare", "dye": true},
	"dye_frost": {"name": "Frost Dye", "tab": "cosmetics", "value": 500, "desc": "Colors any piece you wear, as often as you like. Choose the pieces in Cosmetics.", "rarity": "rare", "dye": true},
	"dye_midnight": {"name": "Midnight Dye", "tab": "cosmetics", "value": 500, "desc": "Colors any piece you wear, as often as you like. Choose the pieces in Cosmetics.", "rarity": "rare", "dye": true},
	"worn_idol": {"name": "Worn Idol", "tab": "valuables", "value": 120, "desc": "Somebody buried this on purpose.", "rarity": "uncommon"},
	"jeweled_brooch": {"name": "Jeweled Brooch", "tab": "valuables", "value": 1500, "desc": "The pin is bent. The rubies are not.", "rarity": "rare"},
	"pearl_drops": {"name": "Pearl Drops", "tab": "equipment", "slot": "ears", "stats": {"hp": 25, "crit": 3, "coin": 5}, "value": 900, "rarity": "rare", "desc": "Still packed with dirt. Still lovely."},
	"buried_signet": {"name": "Buried Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 4, "def": 4, "hp": 20}, "value": 1200, "rarity": "rare", "desc": "The crest has worn smooth."},
	# Monster rares, cave finds and the Chieftain's hoard ("hoard" names the boss whose chest holds the weapon)
	"wolf_pelt": {"name": "Wolf Pelt", "tab": "valuables", "value": 16, "desc": "Thick winter coat.", "rarity": "common"},
	"dire_fang": {"name": "Dire Fang", "tab": "valuables", "value": 38, "desc": "As long as your hand.", "rarity": "uncommon"},
	"bear_claw": {"name": "Bear Claw", "tab": "valuables", "value": 55, "desc": "Heavy, hooked and slightly sticky.", "rarity": "uncommon"},
	"goblin_trinket": {"name": "Goblin Trinket", "tab": "valuables", "value": 28, "desc": "String, teeth and somebody's button.", "rarity": "common"},
	"grubtooth_loop": {"name": "Grubtooth Loop", "tab": "equipment", "slot": "ring", "stats": {"atk": 4, "crit": 3}, "value": 900, "rarity": "rare", "desc": "Bent out of a spoon by someone very proud of it."},
	"echo_studs": {"name": "Echo Studs", "tab": "equipment", "slot": "ears", "stats": {"res": 25, "resRegen": 1.5, "crit": 2}, "value": 900, "rarity": "rare", "desc": "They hum when you stand still underground."},
	"winterfang": {"name": "Winterfang", "tab": "equipment", "slot": "neck", "stats": {"atk": 10, "crit": 5, "atkSpeed": 4}, "value": 70000, "rarity": "epic", "desc": "Cold to the touch, even in August."},
	"packleader_mantle": {"name": "Packleader's Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 18, "def": 12, "hp": 80, "speed": 10}, "value": 350000, "rarity": "legendary", "desc": "Others fall in step behind it."},
	"direclaw_gauntlets": {"name": "Direclaw Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"atk": 14, "atkSpeed": 8, "def": 6}, "value": 120000, "rarity": "epic", "desc": "Your handshake is no longer welcome."},
	"howling_helm": {"name": "Howling Helm", "tab": "equipment", "slot": "head", "stats": {"atk": 20, "def": 18, "hp": 120, "critDmg": 30}, "value": 500000, "rarity": "legendary", "desc": "Wind through the ear holes does the rest."},
	"clawmarked_ring": {"name": "Claw-Marked Ring", "tab": "equipment", "slot": "ring", "stats": {"hp": 120, "def": 8, "hpRegen": 3}, "value": 180000, "rarity": "epic", "desc": "The bear missed. Barely."},
	"bearhide_cuirass": {"name": "Bearhide Cuirass", "tab": "equipment", "slot": "chest", "stats": {"hp": 320, "def": 30, "hpRegen": 6}, "value": 700000, "rarity": "legendary", "desc": "Warm. Terribly, terribly warm."},
	"pickpocket_gloves": {"name": "Pickpocket's Gloves", "tab": "equipment", "slot": "gloves", "stats": {"coin": 25, "atkSpeed": 6, "crit": 5}, "value": 90000, "rarity": "epic", "desc": "The fingertips are worn through from use."},
	"shadowstitch_cape": {"name": "Shadowstitch Cape", "tab": "equipment", "slot": "cape", "stats": {"speed": 14, "backstab": 25, "crit": 10, "rollCd": 20}, "value": 400000, "rarity": "legendary", "desc": "Sewn in the dark, by feel."},
	"warpaint_greaves": {"name": "Warpaint Greaves", "tab": "equipment", "slot": "legs", "stats": {"atk": 10, "def": 14, "hp": 50}, "value": 90000, "rarity": "epic", "desc": "The paint is mostly paint."},
	"gorehorn_helm": {"name": "Gorehorn Helm", "tab": "equipment", "slot": "head", "stats": {"atk": 22, "def": 14, "hp": 90, "lifesteal": 3}, "value": 420000, "rarity": "legendary", "desc": "Doorways are now your enemy."},
	"bulwark_sabatons": {"name": "Bulwark Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 16, "hp": 70, "speed": 3}, "value": 110000, "rarity": "epic", "desc": "They do not step back."},
	"unbroken_cuirass": {"name": "Unbroken Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 40, "hp": 180, "atk": 8}, "value": 550000, "rarity": "legendary", "desc": "Every dent is somebody else's broken sword."},
	"fletcher_goggles": {"name": "Fletcher's Goggles", "tab": "equipment", "slot": "eyes", "stats": {"range": 15, "crit": 7, "atk": 6}, "value": 90000, "rarity": "epic", "desc": "One lens is scratched with a tiny crosshair."},
	"hawkfeather_charm": {"name": "Hawkfeather Charm", "tab": "equipment", "slot": "neck", "stats": {"crit": 12, "critDmg": 35, "range": 10}, "value": 420000, "rarity": "legendary", "desc": "It turns to face the wind, and your target."},
	"chieftain_signet": {"name": "Chieftain's Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 16, "hp": 60, "coin": 20}, "value": 150000, "rarity": "epic", "desc": "The seal is a thumbprint. A big one."},
	"crown_of_teeth": {"name": "Crown of Teeth", "tab": "equipment", "slot": "head", "stats": {"atk": 28, "def": 20, "hp": 150, "crit": 8, "coin": 20}, "value": 900000, "rarity": "legendary", "desc": "Please do not ask whose."},
	"chieftain_cleaver": {"name": "Chieftain's Cleaver", "tab": "equipment", "slot": "main", "stats": {"atk": 22, "def": 8, "heavy": 20}, "value": 25000, "rarity": "legendary", "desc": "Too heavy for a goblin. Nobody told him.", "weapon": "sword", "classes": ["fighter"], "hoard": "goblin_chieftain"},
	"gutstring_greatbow": {"name": "Gutstring Greatbow", "tab": "equipment", "slot": "main", "stats": {"atk": 22, "range": 15, "critDmg": 25}, "value": 25000, "rarity": "legendary", "desc": "It thrums a half second before you let go.", "weapon": "bow", "classes": ["ranger"], "hoard": "goblin_chieftain"},
	"grubtooth_shiv": {"name": "Grubtooth Shiv", "tab": "equipment", "slot": "main", "stats": {"atk": 18, "crit": 7, "backstab": 20}, "value": 25000, "rarity": "legendary", "desc": "Something green keeps dripping off it. Fits either hand.", "weapon": "daggers", "classes": ["thief"], "hoard": "goblin_chieftain", "offhand": true},
	"hexroot_staff": {"name": "Hexroot Staff", "tab": "equipment", "slot": "main", "stats": {"atk": 24, "res": 50, "heavy": 15}, "value": 25000, "rarity": "legendary", "desc": "The root is still growing.", "weapon": "staff", "classes": ["magician"], "hoard": "goblin_chieftain"},
	"bonecharm_wand": {"name": "Bonecharm Wand", "tab": "equipment", "slot": "main", "stats": {"atk": 21, "resRegen": 4, "atkSpeed": 12}, "value": 25000, "rarity": "legendary", "desc": "It whispers spell names, mostly wrong.", "weapon": "wand", "classes": ["magician"], "hoard": "goblin_chieftain"},
	"brasstooth_knuckles": {"name": "Brasstooth Knuckles", "tab": "equipment", "slot": "main", "stats": {"atk": 21, "atkSpeed": 12, "lifesteal": 2}, "value": 25000, "rarity": "legendary", "desc": "Bites on the backswing too.", "weapon": "gloves", "classes": ["pirate"], "hoard": "goblin_chieftain"},
	"warren_thunderer": {"name": "Warren Thunderer", "tab": "equipment", "slot": "off", "stats": {"atk": 12, "crit": 8, "heavy": 20}, "value": 25000, "rarity": "legendary", "desc": "Goblin engineering. Stand to one side.", "weapon": "pistol", "classes": ["pirate"], "hoard": "goblin_chieftain"},
	# The Sunscar, level 10 and up. "tier": 2 weapons are upgraded with desert materials.
	"ironpalm_log": {"name": "Ironpalm Log", "tab": "valuables", "value": 30, "desc": "Rings when you knock on it. Upgrades level 10 weapons.", "rarity": "common"},
	"sunsteel_ore": {"name": "Sunsteel Ore", "tab": "valuables", "value": 38, "desc": "Warm even at midnight. Upgrades level 10 weapons.", "rarity": "common"},
	"sunbloom": {"name": "Sunbloom", "tab": "valuables", "value": 28, "desc": "Brew it into greater potions from Life Skills.", "rarity": "common"},
	"gilded_carp": {"name": "Raw Gilded Carp", "tab": "valuables", "value": 40, "desc": "The scales come off in little coins. Cook it first.", "rarity": "common"},
	"greater_potion": {"name": "Greater Health Potion", "tab": "consumables", "value": 120, "desc": "Restores 180 HP.", "rarity": "uncommon", "use": {"hp": 180}},
	"greater_tonic": {"name": "Greater Vigor Tonic", "tab": "consumables", "value": 120, "desc": "Restores 130 MP, SP or FP.", "rarity": "uncommon", "use": {"res": 130}},
	"cactus_flesh": {"name": "Cactus Flesh", "tab": "valuables", "value": 70, "desc": "Mostly water. Partly regret.", "rarity": "common"},
	"vulture_plume": {"name": "Vulture Plume", "tab": "valuables", "value": 85, "desc": "Long, black and faintly judgmental.", "rarity": "common"},
	"worm_tooth": {"name": "Worm Tooth", "tab": "valuables", "value": 130, "desc": "One of several hundred.", "rarity": "uncommon"},
	"gilded_shell": {"name": "Gilded Shell", "tab": "valuables", "value": 420, "desc": "Real gold leaf, grown not hammered.", "rarity": "uncommon"},
	"sunbleached_charm": {"name": "Sun-Bleached Charm", "tab": "valuables", "value": 150, "desc": "Sand Goblins trade these like secrets.", "rarity": "common"},
	"riddle_stone": {"name": "Riddle Stone", "tab": "valuables", "value": 900, "desc": "A question is carved on it. The answer is on the back.", "rarity": "uncommon"},
	"cracked_canopic": {"name": "Cracked Canopic Jar", "tab": "valuables", "value": 1400, "desc": "Empty. Probably best that way.", "rarity": "uncommon"},
	"lapis_scarab": {"name": "Lapis Scarab", "tab": "valuables", "value": 9000, "desc": "Blue as the only cloud in a week.", "rarity": "rare"},
	"sunsteel_helm": {"armor": "heavy", "name": "Sunsteel Helm", "tab": "equipment", "slot": "head", "stats": {"def": 11, "hp": 55}, "value": 16000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_cuirass": {"armor": "heavy", "name": "Sunsteel Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 19, "hp": 85}, "value": 30000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_greaves": {"armor": "heavy", "name": "Sunsteel Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 15, "hp": 60}, "value": 23000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_sabatons": {"armor": "heavy", "name": "Sunsteel Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 9, "speed": 4, "hp": 20}, "value": 17000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_gauntlets": {"armor": "heavy", "name": "Sunsteel Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"def": 9, "atk": 6}, "value": 17000, "rarity": "rare", "shop": "zahra", "level": 10},
	"duneweave_cape": {"name": "Duneweave Cape", "tab": "equipment", "slot": "cape", "stats": {"def": 6, "hp": 60, "speed": 2}, "value": 14000, "rarity": "rare", "shop": "zahra", "level": 10},
	"drowned_pearl": {"name": "Drowned Pearl", "tab": "equipment", "slot": "neck", "stats": {"hp": 110, "hpRegen": 4, "res": 30}, "value": 9000, "rarity": "rare", "desc": "It was worth holding your breath for.", "level": 10},
	"wormglass_studs": {"name": "Wormglass Studs", "tab": "equipment", "slot": "ears", "stats": {"crit": 6, "critDmg": 15, "hp": 30}, "value": 7000, "rarity": "rare", "desc": "Sand, melted by something passing underneath.", "level": 10},
	"lookout_lenses": {"name": "Lookout's Lenses", "tab": "equipment", "slot": "eyes", "stats": {"range": 12, "crit": 5, "atk": 5}, "value": 7000, "rarity": "rare", "desc": "Good for storms, distances and card games.", "level": 10},
	"kings_scarab": {"name": "King's Scarab", "tab": "equipment", "slot": "ring", "stats": {"atk": 9, "def": 9, "hp": 50}, "value": 9000, "rarity": "rare", "desc": "It scuttles a little when you sleep.", "level": 10},
	"sunken_signet": {"name": "Sunken Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 12, "crit": 5}, "value": 9000, "rarity": "rare", "desc": "The Sunken King signed everything twice.", "level": 10},
	"needleguard_ring": {"name": "Needleguard Ring", "tab": "equipment", "slot": "ring", "stats": {"def": 16, "hp": 90, "atk": 6}, "value": 260000, "rarity": "epic", "desc": "Shake hands left-handed."},
	"saguaro_crown": {"name": "Saguaro Crown", "tab": "equipment", "slot": "head", "stats": {"hp": 260, "def": 26, "hpRegen": 10}, "value": 900000, "rarity": "legendary", "desc": "Flowers once a year, on your birthday."},
	"carrion_plume": {"name": "Carrion Plume", "tab": "equipment", "slot": "neck", "stats": {"atk": 17, "speed": 6, "crit": 6}, "value": 280000, "rarity": "epic", "desc": "It always points at the weakest person in the room."},
	"buzzard_cloak": {"name": "Buzzard King's Cloak", "tab": "equipment", "slot": "cape", "stats": {"atk": 26, "speed": 14, "crit": 10, "rollCd": 15}, "value": 1000000, "rarity": "legendary", "desc": "You could swear it flaps on its own."},
	"wormtooth_band": {"name": "Wormtooth Band", "tab": "equipment", "slot": "ring", "stats": {"atk": 18, "lifesteal": 3}, "value": 320000, "rarity": "epic", "desc": "Still hungry."},
	"duneswallower_plate": {"name": "Duneswallower Plate", "tab": "equipment", "slot": "chest", "stats": {"hp": 420, "def": 44, "atk": 14}, "value": 1300000, "rarity": "legendary", "desc": "Ringed, segmented and roomy."},
	"gilded_scarab": {"name": "Perfect Gilded Scarab", "tab": "valuables", "value": 400000, "desc": "Not a scratch on it. A fortune with legs.", "rarity": "epic"},
	"scarab_greaves": {"name": "Scarab Regent's Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 34, "hp": 200, "coin": 40}, "value": 1200000, "rarity": "legendary", "desc": "They jingle when you walk. That is the idea."},
	"riddler_eyes": {"name": "Riddler's Eyes", "tab": "equipment", "slot": "eyes", "stats": {"atk": 22, "crit": 10, "range": 10}, "value": 400000, "rarity": "epic", "desc": "You see the answer and forget the question."},
	"sphinx_nemes": {"name": "Nemes of the Sphinx", "tab": "equipment", "slot": "head", "stats": {"atk": 36, "def": 26, "hp": 200, "critDmg": 40}, "value": 1600000, "rarity": "legendary", "desc": "Worn by something that never once blinked first."},
	"jackal_sandals": {"name": "Jackal Sandals", "tab": "equipment", "slot": "feet", "stats": {"speed": 12, "rollCd": 20, "crit": 5}, "value": 260000, "rarity": "epic", "desc": "The sand never quite touches you."},
	"mirage_veil": {"name": "Mirage Veil", "tab": "equipment", "slot": "cape", "stats": {"speed": 16, "backstab": 40, "crit": 14, "atk": 12}, "value": 1000000, "rarity": "legendary", "desc": "From behind, nobody is there."},
	"sunpierce_lens": {"name": "Sunpierce Lens", "tab": "equipment", "slot": "eyes", "stats": {"range": 20, "crit": 10, "atk": 12}, "value": 280000, "rarity": "epic", "desc": "Ground from a single grain, over a lifetime."},
	"falconer_grips": {"name": "Falconer's Grips", "tab": "equipment", "slot": "gloves", "stats": {"atkSpeed": 14, "atk": 18, "crit": 8}, "value": 950000, "rarity": "legendary", "desc": "Talon-scarred on the left hand only."},
	"bronzebound_greaves": {"name": "Bronzebound Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 30, "hp": 130}, "value": 300000, "rarity": "epic", "desc": "Green at the hinges, stubborn everywhere else."},
	"bastion_helm": {"name": "Bastion Helm", "tab": "equipment", "slot": "head", "stats": {"def": 44, "hp": 320}, "value": 1100000, "rarity": "legendary", "desc": "A small fort with a chinstrap."},
	"hexglass_studs": {"name": "Hexglass Studs", "tab": "equipment", "slot": "ears", "stats": {"res": 70, "resRegen": 5, "atk": 10}, "value": 280000, "rarity": "epic", "desc": "They whisper corrections."},
	"suncaller_mantle": {"name": "Suncaller's Mantle", "tab": "equipment", "slot": "chest", "stats": {"atk": 34, "res": 120, "def": 18, "hp": 120}, "value": 1200000, "rarity": "legendary", "desc": "Noon follows you around."},
	"warlord_seal": {"name": "Warlord's Seal", "tab": "equipment", "slot": "ring", "stats": {"atk": 26, "hp": 110, "critDmg": 20}, "value": 500000, "rarity": "epic", "desc": "Signs treaties by denting them."},
	"colossus_gauntlets": {"name": "Colossus Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"atk": 38, "hp": 220, "def": 18, "heavy": 25}, "value": 2000000, "rarity": "legendary", "desc": "One size larger than you, always."},
	"dynasty_khopesh": {"name": "Dynasty Khopesh", "tab": "equipment", "slot": "main", "stats": {"atk": 63, "def": 14, "heavy": 25}, "value": 180000, "rarity": "legendary", "desc": "Curved to hook a shield and everything behind it.", "weapon": "sword", "classes": ["fighter"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"horizon_bow": {"name": "Horizon Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 63, "range": 20, "critDmg": 35}, "value": 180000, "rarity": "legendary", "desc": "Aim where the sky starts.", "weapon": "bow", "classes": ["ranger"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"scorpion_fang": {"name": "Scorpion Fang", "tab": "equipment", "slot": "main", "stats": {"atk": 51, "crit": 10, "backstab": 30}, "value": 180000, "rarity": "legendary", "desc": "Sold in pairs. Never found in pairs. Fits either hand.", "weapon": "daggers", "classes": ["thief"], "offhand": true, "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"sunken_scepter": {"name": "Sunken Scepter", "tab": "equipment", "slot": "main", "stats": {"atk": 69, "res": 90, "heavy": 20}, "value": 180000, "rarity": "legendary", "desc": "He ruled with it for a day and a half.", "weapon": "staff", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"ankh_wand": {"name": "Wand of Second Noon", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "resRegen": 7, "atkSpeed": 15}, "value": 180000, "rarity": "legendary", "desc": "It is always a little too bright.", "weapon": "wand", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"pharaoh_fists": {"name": "Pharaoh's Fists", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "atkSpeed": 15, "lifesteal": 3}, "value": 180000, "rarity": "legendary", "desc": "Buried with him in case of visitors.", "weapon": "gloves", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"sandblaster": {"name": "The Sandblaster", "tab": "equipment", "slot": "off", "stats": {"atk": 34, "crit": 12, "heavy": 25}, "value": 180000, "rarity": "legendary", "desc": "Packed with desert. Plenty more where that came from.", "weapon": "pistol", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	# Second weapons, gathering, fish, meals, potions, gems, purses and elixirs. Consumables can be better than plain: see QUALITY.
	"training_greatsword": {"name": "Training Greatsword", "tab": "equipment", "slot": "main", "stats": {"atk": 8}, "value": 20, "rarity": "common", "weapon": "greatsword", "classes": ["fighter"]},
	"hunting_crossbow": {"name": "Hunting Crossbow", "tab": "equipment", "slot": "main", "stats": {"atk": 7}, "value": 20, "rarity": "common", "weapon": "crossbow", "classes": ["ranger"]},
	"throwing_knives": {"name": "Throwing Knives", "tab": "equipment", "slot": "main", "stats": {"atk": 5, "crit": 1}, "value": 20, "rarity": "common", "weapon": "knives", "classes": ["thief"]},
	"warren_splitter": {"name": "Warren Splitter", "tab": "equipment", "slot": "main", "stats": {"atk": 28, "heavy": 25}, "value": 25000, "rarity": "legendary", "weapon": "greatsword", "classes": ["fighter"], "desc": "It took two goblins to carry and one to regret.", "hoard": "goblin_chieftain"},
	"grubtooth_arbalest": {"name": "Grubtooth Arbalest", "tab": "equipment", "slot": "main", "stats": {"atk": 25, "critDmg": 30}, "value": 25000, "rarity": "legendary", "weapon": "crossbow", "classes": ["ranger"], "desc": "The trigger is a jawbone. It bites.", "hoard": "goblin_chieftain"},
	"fingerbone_fan": {"name": "Fingerbone Fan", "tab": "equipment", "slot": "main", "stats": {"atk": 19, "crit": 8, "atkSpeed": 6}, "value": 25000, "rarity": "legendary", "weapon": "knives", "classes": ["thief"], "desc": "Ten of them. Best not to count the donors.", "hoard": "goblin_chieftain"},
	"sun_kings_verdict": {"name": "Sun King's Verdict", "tab": "equipment", "slot": "main", "stats": {"atk": 78, "heavy": 35, "hp": 60}, "value": 180000, "rarity": "legendary", "weapon": "greatsword", "classes": ["fighter"], "desc": "Every ruling was final.", "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"scorpion_ballista": {"name": "Scorpion Ballista", "tab": "equipment", "slot": "main", "stats": {"atk": 70, "critDmg": 45, "range": 10}, "value": 180000, "rarity": "legendary", "weapon": "crossbow", "classes": ["ranger"], "desc": "Meant for walls. Nobody told the walls.", "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"mirage_needles": {"name": "Mirage Needles", "tab": "equipment", "slot": "main", "stats": {"atk": 54, "crit": 12, "atkSpeed": 10}, "value": 180000, "rarity": "legendary", "weapon": "knives", "classes": ["thief"], "desc": "You throw three. They see six.", "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"tin_ore": {"name": "Tin Ore", "tab": "valuables", "value": 8, "desc": "Soft and bright. Alchemists grind it into quick potions.", "rarity": "common"},
	"iron_ore": {"name": "Iron Ore", "tab": "valuables", "value": 13, "desc": "Heavy for its size. Ground up, it stiffens a potion.", "rarity": "common"},
	"silver_ore": {"name": "Silver Ore", "tab": "valuables", "value": 20, "desc": "Tarnishes if you stare at it. Prized by alchemists.", "rarity": "common"},
	"turquoise": {"name": "Raw Turquoise", "tab": "valuables", "value": 50, "desc": "A piece of sky that fell in the sand.", "rarity": "common"},
	"obsidian_shard": {"name": "Obsidian Shard", "tab": "valuables", "value": 66, "desc": "Sharp on every side, including the inside.", "rarity": "common"},
	"sunstone": {"name": "Sunstone", "tab": "valuables", "value": 88, "desc": "Still warm from a day a thousand years ago.", "rarity": "common"},
	"acacia_log": {"name": "Sun Acacia Log", "tab": "valuables", "value": 40, "desc": "Burns slow and smells of honey.", "rarity": "common"},
	"bloodwood_log": {"name": "Bloodwood Log", "tab": "valuables", "value": 54, "desc": "The sap is red. Probably just sap.", "rarity": "common"},
	"petrified_log": {"name": "Petrified Log", "tab": "valuables", "value": 72, "desc": "Half wood, half stone, all stubborn.", "rarity": "common"},
	"redcap": {"name": "Redcap", "tab": "valuables", "value": 7, "desc": "Fine in a potion. Less fine in a salad.", "rarity": "common"},
	"moonpetal": {"name": "Moonpetal", "tab": "valuables", "value": 12, "desc": "Opens only where wolves have howled.", "rarity": "common"},
	"starroot": {"name": "Starroot", "tab": "valuables", "value": 18, "desc": "Pull gently. It pulls back.", "rarity": "common"},
	"ember_aloe": {"name": "Ember Aloe", "tab": "valuables", "value": 38, "desc": "Soothes burns it probably caused.", "rarity": "common"},
	"ghost_orchid": {"name": "Ghost Orchid", "tab": "valuables", "value": 52, "desc": "You can see the dunes through its petals.", "rarity": "common"},
	"sun_lotus": {"name": "Sun Lotus", "tab": "valuables", "value": 70, "desc": "Turns to follow you once the sun is down.", "rarity": "common"},
	"moon_trout": {"name": "Raw Moon Trout", "tab": "valuables", "value": 60, "desc": "Silver to the bone. Use it in place of Lake Trout for a superior meal.", "rarity": "rare", "rare_of": "lake_trout"},
	"banded_perch": {"name": "Raw Banded Perch", "tab": "valuables", "value": 8, "desc": "Striped, spiny and suspicious. Cook it first.", "rarity": "common"},
	"ruby_perch": {"name": "Raw Ruby Perch", "tab": "valuables", "value": 64, "desc": "Red as a warning. Use it in place of Banded Perch for a superior meal.", "rarity": "rare", "rare_of": "banded_perch"},
	"needle_pike": {"name": "Raw Needle Pike", "tab": "valuables", "value": 14, "desc": "Mostly teeth, then more fish. Cook it first.", "rarity": "common"},
	"king_pike": {"name": "Raw King Pike", "tab": "valuables", "value": 112, "desc": "It has a crest, and it knows it. Use it in place of Needle Pike for a superior meal.", "rarity": "rare", "rare_of": "needle_pike"},
	"old_sturgeon": {"name": "Raw Old Sturgeon", "tab": "valuables", "value": 22, "desc": "Older than the town. Cook it first.", "rarity": "common"},
	"ancient_sturgeon": {"name": "Raw Ancient Sturgeon", "tab": "valuables", "value": 176, "desc": "Older than the lake. Use it in place of Old Sturgeon for a superior meal.", "rarity": "rare", "rare_of": "old_sturgeon"},
	"sun_carp": {"name": "Raw Sun Carp", "tab": "valuables", "value": 320, "desc": "It glows in the bucket. Use it in place of Gilded Carp for a superior meal.", "rarity": "rare", "rare_of": "gilded_carp"},
	"sandfin": {"name": "Raw Sandfin", "tab": "valuables", "value": 52, "desc": "Swims in water, but only when it has to. Cook it first.", "rarity": "common"},
	"glass_sandfin": {"name": "Raw Glass Sandfin", "tab": "valuables", "value": 416, "desc": "You can read through it. Use it in place of Sandfin for a superior meal.", "rarity": "rare", "rare_of": "sandfin"},
	"mirage_eel": {"name": "Raw Mirage Eel", "tab": "valuables", "value": 70, "desc": "It was never quite where you cast. Cook it first.", "rarity": "common"},
	"storm_eel": {"name": "Raw Storm Eel", "tab": "valuables", "value": 560, "desc": "Hold it with a dry glove. Use it in place of Mirage Eel for a superior meal.", "rarity": "rare", "rare_of": "mirage_eel"},
	"pharaoh_koi": {"name": "Raw Pharaoh Koi", "tab": "valuables", "value": 95, "desc": "Expects to be addressed properly. Cook it first.", "rarity": "common"},
	"celestial_koi": {"name": "Raw Celestial Koi", "tab": "valuables", "value": 760, "desc": "Stars move under its scales. Use it in place of Pharaoh Koi for a superior meal.", "rarity": "rare", "rare_of": "pharaoh_koi"},
	"buttered_perch": {"name": "Buttered Perch", "tab": "consumables", "value": 26, "rarity": "common", "use": {"hp": 105}, "food": true, "brew": {"hpRegen": 1.0}, "minutes": 10},
	"stuffed_pike": {"name": "Stuffed Pike", "tab": "consumables", "value": 44, "rarity": "uncommon", "use": {"hp": 155}, "food": true, "brew": {"hpRegen": 1.4}, "minutes": 10},
	"sturgeon_steaks": {"name": "Sturgeon Steaks", "tab": "consumables", "value": 70, "rarity": "uncommon", "use": {"hp": 205}, "food": true, "brew": {"hpRegen": 1.8, "hpPct": 4}, "minutes": 10},
	"sandfin_tagine": {"name": "Sandfin Tagine", "tab": "consumables", "value": 180, "rarity": "uncommon", "use": {"hp": 310}, "food": true, "brew": {"hpRegen": 3.0, "defPct": 6}, "minutes": 10},
	"smoked_eel": {"name": "Smoked Mirage Eel", "tab": "consumables", "value": 320, "rarity": "rare", "use": {"hp": 450}, "food": true, "brew": {"hpRegen": 4.0, "atkPct": 5}, "minutes": 10},
	"pharaohs_banquet": {"name": "Pharaoh's Banquet", "tab": "consumables", "value": 480, "rarity": "rare", "use": {"hp": 600}, "food": true, "brew": {"hpRegen": 5.0, "hpPct": 8}, "minutes": 10},
	"swiftfoot": {"name": "Swiftfoot Draught", "tab": "consumables", "value": 40, "rarity": "uncommon", "brew": {"speed": 10}, "minutes": 10},
	"ironhide": {"name": "Ironhide Potion", "tab": "consumables", "value": 55, "rarity": "uncommon", "brew": {"defPct": 20}, "minutes": 10},
	"featherstep": {"name": "Featherstep Brew", "tab": "consumables", "value": 60, "rarity": "uncommon", "brew": {"jump": 30}, "minutes": 10},
	"warriors_draught": {"name": "Warrior's Draught", "tab": "consumables", "value": 85, "rarity": "uncommon", "brew": {"atkPct": 10}, "minutes": 15},
	"keen_eye": {"name": "Keen Eye Philter", "tab": "consumables", "value": 95, "rarity": "uncommon", "brew": {"crit": 8, "critDmg": 15}, "minutes": 15},
	"scholars_infusion": {"name": "Scholar's Infusion", "tab": "consumables", "value": 120, "rarity": "uncommon", "brew": {"exp": 15}, "minutes": 15},
	"midas_draught": {"name": "Midas Draught", "tab": "consumables", "value": 150, "rarity": "uncommon", "brew": {"coin": 25, "find": 15}, "minutes": 20},
	"sunfire_tonic": {"name": "Sunfire Tonic", "tab": "consumables", "value": 340, "rarity": "rare", "brew": {"atkPct": 16, "atkSpeed": 6}, "minutes": 20},
	"stoneblood": {"name": "Stoneblood Elixir", "tab": "consumables", "value": 360, "rarity": "rare", "brew": {"hpPct": 15, "defPct": 20}, "minutes": 20},
	"mirage_philter": {"name": "Mirage Philter", "tab": "consumables", "value": 420, "rarity": "rare", "brew": {"speed": 16, "jump": 40}, "minutes": 25},
	"sages_insight": {"name": "Sage's Insight", "tab": "consumables", "value": 520, "rarity": "rare", "brew": {"exp": 25}, "minutes": 25},
	"pharaohs_fortune": {"name": "Pharaoh's Fortune", "tab": "consumables", "value": 640, "rarity": "rare", "brew": {"coin": 50, "find": 30}, "minutes": 30},
	# Gems. A cut one keeps its quality in "plus": see data/gems.gd.
	"sapphire": {"name": "Sapphire", "tab": "valuables", "value": 150, "rarity": "uncommon", "element": "water", "desc": "Blue, cold and worth a good dinner."},
	"aquamarine": {"name": "Aquamarine", "tab": "valuables", "value": 150, "rarity": "uncommon", "element": "ice", "desc": "Leaves a ring of frost on whatever you set it on."},
	"tigers_eye": {"name": "Tiger's Eye", "tab": "valuables", "value": 150, "rarity": "uncommon", "element": "earth", "desc": "It blinks. Everyone agrees not to discuss it."},
	"emerald": {"name": "Emerald", "tab": "valuables", "value": 180, "rarity": "uncommon", "element": "poison", "desc": "Greener than anybody watching you hold it."},
	"ruby": {"name": "Ruby", "tab": "valuables", "value": 200, "rarity": "rare", "element": "fire", "desc": "Sellers call the color \"pigeon blood\". Pigeons object."},
	"topaz": {"name": "Topaz", "tab": "valuables", "value": 200, "rarity": "rare", "element": "lightning", "desc": "Rub it on a sleeve and stand well back."},
	"diamond": {"name": "Diamond", "tab": "valuables", "value": 400, "rarity": "rare", "element": "air", "desc": "Scratches everything, including friendships."},
	"opal": {"name": "Opal", "tab": "valuables", "value": 450, "rarity": "rare", "element": "holy", "desc": "Every color at once, and somehow polite about it."},
	"onyx": {"name": "Onyx", "tab": "valuables", "value": 450, "rarity": "rare", "element": "dark", "desc": "So dark it seems to have a hole in it."},
	"dragonstone": {"name": "Dragonstone", "tab": "valuables", "value": 1200, "rarity": "epic", "element": "dragon", "desc": "Something is asleep in the middle of it."},
	"cut_sapphire": {"name": "Sapphire", "tab": "valuables", "value": 150, "rarity": "uncommon", "element": "water"},
	"cut_aquamarine": {"name": "Aquamarine", "tab": "valuables", "value": 150, "rarity": "uncommon", "element": "ice"},
	"cut_tigers_eye": {"name": "Tiger's Eye", "tab": "valuables", "value": 150, "rarity": "uncommon", "element": "earth"},
	"cut_emerald": {"name": "Emerald", "tab": "valuables", "value": 180, "rarity": "uncommon", "element": "poison"},
	"cut_ruby": {"name": "Ruby", "tab": "valuables", "value": 200, "rarity": "rare", "element": "fire"},
	"cut_topaz": {"name": "Topaz", "tab": "valuables", "value": 200, "rarity": "rare", "element": "lightning"},
	"cut_diamond": {"name": "Diamond", "tab": "valuables", "value": 400, "rarity": "rare", "element": "air"},
	"cut_opal": {"name": "Opal", "tab": "valuables", "value": 450, "rarity": "rare", "element": "holy"},
	"cut_onyx": {"name": "Onyx", "tab": "valuables", "value": 450, "rarity": "rare", "element": "dark"},
	"cut_dragonstone": {"name": "Dragonstone", "tab": "valuables", "value": 1200, "rarity": "epic", "element": "dragon"},
	"warren_box": {"name": "Grubtooth Material Box", "tab": "consumables", "value": 900, "rarity": "rare", "box": "warren", "desc": "Nailed shut by goblins and packed by somebody with taste. Materials, something finer, and always a sticker."},
	"tomb_box": {"name": "Sunken Material Box", "tab": "consumables", "value": 7000, "rarity": "epic", "box": "tomb", "desc": "Sealed with the Sunken King's own wax. Desert materials, something finer, and always a sticker."},
	"purse_tiny": {"name": "Tiny Coin Purse", "tab": "consumables", "value": 40, "rarity": "common", "purse": [20, 60]},
	"purse_small": {"name": "Small Coin Purse", "tab": "consumables", "value": 150, "rarity": "uncommon", "purse": [90, 220]},
	"purse_moderate": {"name": "Moderate Coin Purse", "tab": "consumables", "value": 650, "rarity": "uncommon", "purse": [400, 900]},
	"purse_big": {"name": "Big Coin Purse", "tab": "consumables", "value": 3700, "rarity": "rare", "purse": [2500, 5000]},
	"purse_huge": {"name": "Huge Coin Purse", "tab": "consumables", "value": 22000, "rarity": "epic", "purse": [15000, 30000]},
	"elixir_hp": {"name": "Elixir of Vitality", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"hp": 5}},
	"elixir_res": {"name": "Elixir of Spirit", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"res": 3}},
	"elixir_atk": {"name": "Elixir of Might", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"atk": 1}},
	"elixir_def": {"name": "Elixir of Guard", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"def": 1}},
	"elixir_crit": {"name": "Elixir of Precision", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"crit": 0.5}},
	"elixir_critdmg": {"name": "Elixir of Ruin", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"critDmg": 2}},
	"elixir_atkspeed": {"name": "Elixir of Tempo", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"atkSpeed": 1}},
	"elixir_speed": {"name": "Elixir of Haste", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"speed": 0.5}},
	"elixir_hpregen": {"name": "Elixir of Mending", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"hpRegen": 0.2}},
	"elixir_resregen": {"name": "Elixir of Flow", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"resRegen": 0.3}},
	"elixir_coin": {"name": "Elixir of Greed", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"coin": 2}},
	"elixir_lifesteal": {"name": "Elixir of Hunger", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"lifesteal": 0.2}},
	"elixir_range": {"name": "Elixir of Reach", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"range": 1}},
	"elixir_heavy": {"name": "Elixir of Weight", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"heavy": 2}},
	"elixir_backstab": {"name": "Elixir of Malice", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"backstab": 2}},
	"elixir_rollcd": {"name": "Elixir of Reflex", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"rollCd": 2}},
	"elixir_exp": {"name": "Elixir of Memory", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"exp": 0.5}},
	"elixir_find": {"name": "Elixir of Fortune", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"find": 1}},
	"elixir_jump": {"name": "Elixir of Lightness", "tab": "consumables", "value": 25000, "rarity": "legendary", "elixir": {"jump": 1}},
	# What you are handed when you take a tier 2 class
	"oathkeeper": {"name": "Oathkeeper", "tab": "equipment", "slot": "main", "stats": {"atk": 58, "def": 14, "hp": 60}, "value": 4000, "rarity": "epic", "desc": "It has never been drawn first.", "weapon": "sword", "classes": ["fighter"], "tier": 2, "level": 20},
	"vanguard_spear": {"name": "Vanguard Spear", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "critDmg": 15}, "value": 4000, "rarity": "epic", "desc": "Nine feet of keeping them over there.", "weapon": "spear", "classes": ["fighter"], "tier": 2, "level": 20},
	"ravager": {"name": "Ravager", "tab": "equipment", "slot": "main", "stats": {"atk": 76, "heavy": 15}, "value": 4000, "rarity": "epic", "desc": "The notch is where the last owner tried to parry.", "weapon": "greatsword", "classes": ["fighter"], "tier": 2, "level": 20},
	"siegebreaker": {"name": "Siegebreaker", "tab": "equipment", "slot": "main", "stats": {"atk": 70, "heavy": 12}, "value": 4000, "rarity": "epic", "desc": "Built for gates. Works on everything softer.", "weapon": "crossbow", "classes": ["ranger"], "tier": 2, "level": 20},
	"falconers_bow": {"name": "Falconer's Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "atkSpeed": 6, "speed": 3}, "value": 4000, "rarity": "epic", "desc": "There are talon marks on the grip.", "weapon": "bow", "classes": ["ranger"], "tier": 2, "level": 20},
	"stormreach": {"name": "Stormreach", "tab": "equipment", "slot": "main", "stats": {"atk": 68, "critDmg": 20}, "value": 4000, "rarity": "epic", "desc": "Taller than you. It would like you to notice.", "weapon": "longbow", "classes": ["ranger"], "tier": 2, "level": 20},
	"twinfang": {"name": "Twinfang", "tab": "equipment", "slot": "main", "stats": {"atk": 40, "crit": 5}, "value": 4000, "rarity": "epic", "desc": "Sold in pairs, stolen in pairs.", "weapon": "daggers", "classes": ["thief"], "tier": 2, "level": 20, "offhand": true},
	"moonlit_tanto": {"name": "Moonlit Tanto", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "crit": 5}, "value": 4000, "rarity": "epic", "desc": "Comes with a pouch of shurikens and no instructions.", "weapon": "tanto", "classes": ["thief"], "tier": 2, "level": 20},
	"hushblade": {"name": "Hushblade", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "crit": 4, "speed": 2}, "value": 4000, "rarity": "epic", "desc": "It makes no sound leaving the sheath. Or arriving.", "weapon": "shortsword", "classes": ["thief"], "tier": 2, "level": 20},
	"cinderstaff": {"name": "Cinderstaff", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "res": 60, "resRegen": 2}, "value": 4000, "rarity": "epic", "desc": "Do not lean it against anything.", "weapon": "staff", "classes": ["magician"], "tier": 2, "level": 20},
	"stormwand": {"name": "Stormwand", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "atkSpeed": 8, "resRegen": 3}, "value": 4000, "rarity": "epic", "desc": "Your hair will settle down eventually.", "weapon": "wand", "classes": ["magician"], "tier": 2, "level": 20},
	"dawn_scepter": {"name": "Dawn Scepter", "tab": "equipment", "slot": "main", "stats": {"atk": 62, "hp": 80, "resRegen": 3}, "value": 4000, "rarity": "epic", "desc": "Warm at one end, heavy at the other.", "weapon": "scepter", "classes": ["magician"], "tier": 2, "level": 20},
	"titan_wraps": {"name": "Titan Wraps", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "hp": 80, "atkSpeed": 4}, "value": 4000, "rarity": "epic", "desc": "The knuckles are sewn over with iron.", "weapon": "gloves", "classes": ["pirate"], "tier": 2, "level": 20},
	"twin_revolver": {"name": "Twin Revolver", "tab": "equipment", "slot": "off", "stats": {"atk": 34, "crit": 4}, "value": 4000, "rarity": "epic", "desc": "One of two. The other one is louder.", "weapon": "pistol", "classes": ["pirate"], "tier": 2, "level": 20},
	"powder_barrel": {"name": "Powder Barrel", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "heavy": 10}, "value": 4000, "rarity": "epic", "desc": "Strap it on your back and try not to think about it.", "weapon": "barrel", "classes": ["pirate"], "tier": 2, "level": 20},
	"alphafang_ring": {"name": "Alphafang Ring", "tab": "equipment", "slot": "ring", "stats": {"atk": 13, "crit": 5, "speed": 4}, "value": 160000, "rarity": "epic", "desc": "It was pulled out of something that got away."},
	"first_howl_collar": {"name": "Collar of the First Howl", "tab": "equipment", "slot": "neck", "stats": {"atk": 22, "crit": 10, "critDmg": 25, "speed": 6}, "value": 600000, "rarity": "legendary", "desc": "When you speak, dogs three valleys over sit down."},
	"emberheart_ring": {"name": "Emberheart Ring", "tab": "equipment", "slot": "ring", "stats": {"atk": 30, "crit": 7, "heavy": 12}, "value": 900000, "rarity": "epic", "desc": "Warm all year. Don't wear it near hay."},
	"drakewing_mantle": {"name": "Drakewing Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 38, "def": 20, "crit": 10, "speed": 12}, "value": 2200000, "rarity": "legendary", "look": "buzzard_cloak", "hue": 1, "desc": "It grew out of these. You won't."},
	"drake_scale": {"name": "Drake Scale", "tab": "valuables", "value": 1100, "rarity": "rare", "desc": "Still shedding its baby scales. They stop swords anyway."},
	"alpha_pelt": {"name": "Alpha Pelt", "tab": "valuables", "value": 320, "rarity": "uncommon", "desc": "Black, silver, and heavy as a drowned rug."},
	# The tomb's weapons for tier 2 classes
	"pharaohs_lance": {"name": "Lance of the First Dawn", "tab": "equipment", "slot": "main", "stats": {"atk": 76, "critDmg": 25, "hp": 60}, "value": 220000, "rarity": "legendary", "desc": "It was never thrown. Everyone else was.", "weapon": "spear", "classes": ["fighter"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 13},
	"ray_of_noon": {"name": "Ray of Noon", "tab": "equipment", "slot": "main", "stats": {"atk": 78, "critDmg": 35, "range": 12}, "value": 220000, "rarity": "legendary", "desc": "Shadows lean away from it.", "weapon": "longbow", "classes": ["ranger"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 13},
	"asps_kiss": {"name": "Asp's Kiss", "tab": "equipment", "slot": "main", "stats": {"atk": 74, "crit": 11, "atkSpeed": 6}, "value": 220000, "rarity": "legendary", "desc": "A queen asked for it by name.", "weapon": "tanto", "classes": ["thief"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 14},
	"jackals_hush": {"name": "Jackal's Hush", "tab": "equipment", "slot": "main", "stats": {"atk": 74, "crit": 8, "backstab": 35}, "value": 220000, "rarity": "legendary", "desc": "For weighing hearts, in a hurry.", "weapon": "shortsword", "classes": ["thief"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 14},
	"crook_of_kings": {"name": "Crook of Kings", "tab": "equipment", "slot": "main", "stats": {"atk": 72, "hp": 140, "resRegen": 6}, "value": 220000, "rarity": "legendary", "desc": "He called it shepherding.", "weapon": "scepter", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 15},
	"canopic_keg": {"name": "Canopic Keg", "tab": "equipment", "slot": "main", "stats": {"atk": 76, "heavy": 25, "hp": 60}, "value": 220000, "rarity": "legendary", "desc": "The fifth jar. It held his temper.", "weapon": "barrel", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 15},
	# Dungeon treasures, worth a great deal and good for nothing else
	"gold_tooth": {"name": "The Chieftain's Gold Tooth", "tab": "valuables", "value": 4500, "desc": "He had it in for years. He has it out now.", "rarity": "rare"},
	"stolen_regalia": {"name": "Stolen Regalia", "tab": "valuables", "value": 18000, "desc": "A scepter, a sash and a very small crown, all from different kingdoms.", "rarity": "epic"},
	"grubtooth_idol": {"name": "Solid Gold Grub", "tab": "valuables", "value": 75000, "desc": "The goblins prayed to it. It seems to have worked for somebody.", "rarity": "legendary"},
	"funeral_mask": {"name": "Gilded Funeral Mask", "tab": "valuables", "value": 60000, "desc": "A good likeness, they say, though nobody who said so had met him.", "rarity": "rare"},
	"star_lapis": {"name": "The Star of Lapis", "tab": "valuables", "value": 190000, "desc": "Hold it up and it has its own night inside.", "rarity": "epic"},
	"heart_of_the_king": {"name": "Heart of the Sunken King", "tab": "valuables", "value": 750000, "desc": "Ruby, the size of a fist. It is warm, and it keeps time.", "rarity": "legendary"},
	# Little companions. They follow you about and do nothing useful whatsoever: see actors/companion.gd
	"oak_log_plank": {"name": "Oak Boards", "tab": "valuables", "value": 8, "desc": "Sawn, planed and ready to build with.", "rarity": "common"},
	"elm_log_plank": {"name": "Elm Boards", "tab": "valuables", "value": 18, "desc": "Sawn, planed and ready to build with.", "rarity": "common"},
	"maple_log_plank": {"name": "Redmaple Boards", "tab": "valuables", "value": 34, "desc": "Sawn, planed and ready to build with.", "rarity": "common"},
	"pine_log_plank": {"name": "Duskpine Boards", "tab": "valuables", "value": 60, "desc": "Sawn, planed and ready to build with.", "rarity": "uncommon"},
	"ironpalm_log_plank": {"name": "Ironpalm Boards", "tab": "valuables", "value": 150, "desc": "Sawn, planed and ready to build with.", "rarity": "uncommon"},
	"acacia_log_plank": {"name": "Sun Acacia Boards", "tab": "valuables", "value": 280, "desc": "Sawn, planed and ready to build with.", "rarity": "uncommon"},
	"bloodwood_log_plank": {"name": "Bloodwood Boards", "tab": "valuables", "value": 520, "desc": "Sawn, planed and ready to build with.", "rarity": "rare"},
	"petrified_log_plank": {"name": "Petrified Boards", "tab": "valuables", "value": 900, "desc": "Sawn, planed and ready to build with.", "rarity": "rare"},
	"copper_nails": {"name": "Copper Nails", "tab": "valuables", "value": 2, "desc": "A house is mostly these.", "rarity": "common"},
	"iron_fittings": {"name": "Iron Fittings", "tab": "valuables", "value": 60, "desc": "Hinges, brackets and one ring nobody can explain.", "rarity": "uncommon"},
	"fieldstone": {"name": "Fieldstone", "tab": "valuables", "value": 3, "desc": "Farmers curse it. Builders don't.", "rarity": "common"},
	"scorched_horn": {"name": "Scorched Horn", "tab": "valuables", "value": 2600, "desc": "Still too hot to hold at the thick end.", "rarity": "rare"},
	"maw_band": {"name": "Maw Band", "tab": "equipment", "slot": "ring", "stats": {"atk": 33, "crit": 8, "hp": 90}, "value": 1100000, "rarity": "epic", "desc": "A tooth-ring from something with too many of both."},
	"furnace_heart": {"name": "Furnace Heart", "tab": "equipment", "slot": "neck", "stats": {"atk": 42, "crit": 12, "heavy": 20, "hpRegen": 8}, "value": 2600000, "rarity": "legendary", "desc": "It beats once an hour. You'll know when."},
	"gravelight_studs": {"name": "Gravelight Studs", "tab": "equipment", "slot": "ears", "stats": {"atk": 18, "crit": 6, "hp": 60}, "value": 420000, "rarity": "epic", "desc": "You can hear him muttering, if you hold still."},
	"deathless_mantle": {"name": "Deathless Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 24, "def": 22, "hp": 160, "hpRegen": 6}, "value": 1400000, "rarity": "legendary", "look": "buzzard_cloak", "hue": 2, "desc": "He wore it into the ground. It didn't mind."},
	"kings_signet": {"name": "King's Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 46, "crit": 10, "heavy": 16}, "value": 3200000, "rarity": "epic", "desc": "Pressed into wax, it still gives orders."},
	"eclipse_mantle": {"name": "Eclipse Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 58, "def": 28, "crit": 14, "speed": 14}, "value": 7500000, "rarity": "legendary", "look": "buzzard_cloak", "hue": 3, "desc": "Noon goes a little dim when you walk past."},
	"stoneheart_ring": {"name": "Stoneheart Ring", "tab": "equipment", "slot": "ring", "stats": {"def": 10, "hp": 80, "atk": 8}, "value": 120000, "rarity": "epic", "desc": "Something you were mining was using it."},
	"worldroot_charm": {"name": "Worldroot Charm", "tab": "equipment", "slot": "neck", "stats": {"hp": 140, "def": 14, "hpRegen": 6, "atk": 14}, "value": 400000, "rarity": "legendary", "desc": "It has taken root twice. You keep having to ask it nicely."},
	"mortimer": {"name": "Mortimer", "tab": "cosmetics", "value": 400000, "desc": "A very small deathless king. He has been dead for ages and is thrilled to be out.", "rarity": "legendary", "pet": {"sheet": "deathless_chieftain", "size": 0.21, "hue": 0.0, "call": "Mortimer, a pocket-sized undying king"}},
	"kinglet": {"name": "Kinglet", "tab": "cosmetics", "value": 1200000, "desc": "The Sunken King's youngest. Nobody told him about the thousand years.", "rarity": "legendary", "pet": {"sheet": "sunken_king", "size": 0.17, "hue": 0.0, "call": "Kinglet, heir to a great deal of sand"}},
	"nibs": {"name": "Nibs", "tab": "cosmetics", "value": 20000, "desc": "The smallest goblin in the Warren. He has decided you're in charge.", "rarity": "legendary", "pet": {"sheet": "goblin_warrior", "size": 0.5, "hue": 0.0, "call": "Nibs, the littlest goblin"}},
	"riddlet": {"name": "Riddlet", "tab": "cosmetics", "value": 120000, "desc": "A sphinx kitten. She has one riddle so far, and she's forgotten the answer.", "rarity": "legendary", "pet": {"sheet": "sphinx", "size": 0.27, "hue": 0.0, "call": "Riddlet, a sphinx kitten"}},
}
static var ALL: Dictionary = Outfits.with_rares(LISTED.merged(Outfits.items()))

const MAX_PLUS := 10

## How good a potion or meal came out, kept in the same "plus" that weapons use. Rare fish make meals Superior, and a perfect
## cook with a rare fish makes them Extravagant.
## Logs, ore and plants can turn up Superior or Perfect. They sell for more, and one works down into several ordinary ones.
const RAW := ["oak_log", "elm_log", "maple_log", "pine_log", "ironpalm_log", "acacia_log", "bloodwood_log", "petrified_log", "copper_ore", "tin_ore", "iron_ore", "silver_ore", "sunsteel_ore", "turquoise", "obsidian_shard", "sunstone", "sageleaf", "redcap", "moonpetal", "starroot", "sunbloom", "ember_aloe", "ghost_orchid", "sun_lotus", "fieldstone"]
const GRADES := ["", "Superior", "Perfect"]
const WORTH := [1, 3, 10]    ## ordinary ones in each
const QUALITY := {"brew": ["", "Potent"], "food": ["", "Perfect", "Superior", "Extravagant"]}
const POTENCY := {"brew": [1.0, 1.4], "food": [1.0, 1.35, 1.6, 2.2]}
const LASTS := {"brew": [1.0, 1.5], "food": [1.0, 1.5, 1.5, 2.5]}
static func _grade(inst: Dictionary) -> Array:
	var kind := "food" if ALL[inst.id].get("food", false) else "brew"
	return [kind, clampi(inst.get("plus", 0), 0, QUALITY[kind].size() - 1)]

## What eating or drinking this does: maybe "hp" and "res" restored, and "stats" that last for "minutes".
static func effect(inst: Dictionary) -> Dictionary:
	var d: Dictionary = ALL[inst.id]
	var g := _grade(inst)
	var k: float = POTENCY[g[0]][g[1]]
	var out := {}
	for s in d.get("use", {}): out[s] = roundi(d.use[s] * k)
	if d.has("brew"):
		out.stats = {}
		for s in d.brew: out.stats[s] = snappedf(d.brew[s] * k, 0.1)
		out.minutes = roundi(d.minutes * LASTS[g[0]][g[1]])
	return out

## The pieces that can be dyed. "outfit" is your class's own clothes.
const DYE_PARTS := {"outfit": "Outfit", "head": "Head", "eyes": "Eyes", "neck": "Necklace", "cape": "Cape", "chest": "Chest", "gloves": "Gloves", "legs": "Legs", "feet": "Feet", "main": "Weapon", "off": "Off hand"}
## Number in the recoloring shader (actors/dye.gdshaderinc) for each dye.
const DYES := {"dye_ember": 1, "dye_frost": 2, "dye_midnight": 3}

## What going from +n to +(n + 1) costs.
static func upgrade_cost(n: int, id := "") -> Dictionary:
	if id and ALL[id].get("tier", 1) > 1:
		var m := {"sunsteel_ore": 2 + n, "ironpalm_log": 1 + n}
		if n >= 3 and n < 6: m["cactus_flesh"] = 3 + n
		if n >= 6 and n < 8: m["worm_tooth"] = 3 + n
		if n >= 8: m["sunbleached_charm"] = 6 + n
		return {"coins": roundi(900.0 * pow(n + 1, 1.9)), "mats": m}
	var mats := {"copper_ore": 2 + n, "oak_log": 1 + n}
	if n >= 3 and n < 6: mats["slime_gel"] = 4 + n * 2
	if n >= 6 and n < 8: mats["rat_tail"] = 6 + n
	if n >= 8: mats["coyote_fang"] = 4 + n
	return {"coins": roundi(30.0 * pow(n + 1, 1.9)), "mats": mats}

## A copy of one of these: what it is, its upgrades, and any sockets.
static func one(inst: Dictionary) -> Dictionary:
	var out := {"id": inst.id, "plus": inst.get("plus", 0)}
	if inst.get("gems"): out.gems = inst.gems.duplicate(true)
	return out

static func stats_of(inst: Dictionary) -> Dictionary:
	var s: Dictionary = ALL[inst.id].get("stats", {}).duplicate()
	var p: int = inst.get("plus", 0)
	if p and s.has("atk"): s.atk = roundi(s.atk * (1 + 0.15 * p) + p)
	return s

## An item's description, naming your class's own resource.
static func describe(id: String, plus := 0) -> String:
	var d: Dictionary = ALL[id]
	if Gems.is_cut(id): return "In a weapon: %s. In armor: %s." % [Gems.line({"id": id, "plus": plus}, true), Gems.line({"id": id, "plus": plus}, false)]
	if d.has("element"): return "%s A raw %s gem. Cut it under Life, Gemcutting, then set it in a weapon or armor." % [d.desc, Gems.ELEMENTS[d.element].name.to_lower()]
	if d.has("brew") or (d.has("use") and plus):
		var e := effect({"id": id, "plus": plus})
		var parts := []
		if e.has("hp"): parts.append("Restores %d HP." % e.hp)
		if e.has("res"): parts.append("Restores %d MP, SP or FP." % e.res)
		if e.has("stats"): parts.append("%s for %d minutes." % [Stats.summary(e.stats), e.minutes])
		return _mine(" ".join(parts))
	if plus and id in RAW: return "Worth %d of the ordinary kind. Sell it for a good price, or work it down. %s" % [WORTH[plus], d.desc]
	if d.has("purse"): return "Open it for coins. The higher your level, the more it holds."
	if d.has("elixir"): return "Drink it to gain %s for good." % Stats.summary(d.elixir)
	return _mine(d.get("desc", ""))
static func _mine(text: String) -> String: return text.replace("MP, SP or FP", Classes.ALL[Game.p.cls].resource if Game.p.has("cls") else "MP, SP or FP")

static func title(inst: Dictionary) -> String:
	if Gems.is_cut(inst.id): return "%s %s" % [Gems.QUALITY[inst.get("plus", 0)], ALL[inst.id].name]
	if ALL[inst.id].has("element"): return "Raw " + ALL[inst.id].name
	if ALL[inst.id].tab == "consumables":
		var g := _grade(inst)
		return (QUALITY[g[0]][g[1]] + " " + ALL[inst.id].name).strip_edges()
	if inst.id in RAW: return (GRADES[clampi(inst.get("plus", 0), 0, 2)] + " " + ALL[inst.id].name).strip_edges()
	return ALL[inst.id].name + (" +%d" % inst.plus if inst.get("plus", 0) else "")

## True if the blacksmith on this map stocks it. "shop" is true for Brannoc, or another smith's id.
static func sold_here(id: String) -> bool:
	var by: Variant = ALL[id].get("shop", false)
	return by == WorldMap.SMITH_ID if by is String else by and WorldMap.SMITH_ID in ["", "brannoc"]

static func color(id: String) -> Color:
	return Color(RARITY[ALL[id].rarity])

static func sell_price(inst: Dictionary) -> int:
	var d: Dictionary = ALL[inst.id]
	if Gems.is_cut(inst.id): return roundi(d.value * sqrt(Gems.might(inst.get("plus", 0))))
	if inst.id in RAW: return roundi(d.value * [1, 4, 14][clampi(inst.get("plus", 0), 0, 2)])
	return maxi(1, floori(d.value * (0.4 if d.get("shop", false) else 1.0) * (1 + inst.get("plus", 0) * 0.3)))
