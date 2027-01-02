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

## Pieces you can wear without showing them. An off hand only counts when it isn't a weapon.
const HIDES := ["head", "eyes", "neck", "cape", "chest", "gloves", "legs", "feet", "off"]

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
	"materials": "Materials",
	"valuables": "Valuables",
	"gems": "Gems",
	"cosmetics": "Cosmetics",
}

## Tabs without slots. Gems and materials pile up as high as you like.
const LOOSE := ["gems", "materials"]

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
	"training_sword": {"name": "Training Sword", "tab": "equipment", "slot": "main", "stats": {"atk": 6}, "value": 6, "rarity": "common", "weapon": "sword", "classes": ["fighter"]},
	"hunting_bow": {"name": "Hunting Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 6}, "value": 6, "rarity": "common", "weapon": "bow", "classes": ["ranger"]},
	"rusty_dagger": {"name": "Rusty Dagger", "tab": "equipment", "slot": "main", "stats": {"atk": 4, "crit": 1}, "value": 6, "rarity": "common", "weapon": "daggers", "classes": ["thief"], "offhand": true},
	"gnarled_staff": {"name": "Gnarled Staff", "tab": "equipment", "slot": "main", "stats": {"atk": 7}, "value": 6, "rarity": "common", "weapon": "staff", "classes": ["magician"]},
	"willow_wand": {"name": "Willow Wand", "tab": "equipment", "slot": "main", "stats": {"atk": 6, "resRegen": 1}, "value": 6, "rarity": "common", "weapon": "wand", "classes": ["magician"]},
	"brawler_wraps": {"name": "Brawler's Wraps", "tab": "equipment", "slot": "main", "stats": {"atk": 6, "atkSpeed": 3}, "value": 6, "rarity": "common", "weapon": "gloves", "classes": ["pirate"]},
	"flintlock": {"name": "Old Flintlock", "tab": "equipment", "slot": "off", "stats": {"atk": 3, "crit": 2}, "value": 6, "rarity": "common", "weapon": "pistol", "classes": ["pirate"]},
	"wooden_shield": {"name": "Wooden Shield", "tab": "equipment", "slot": "off", "stats": {"def": 4}, "value": 5, "rarity": "common", "classes": ["fighter"]},
	"leather_quiver": {"name": "Leather Quiver", "tab": "equipment", "slot": "off", "stats": {"atk": 1, "crit": 2}, "value": 5, "rarity": "common", "classes": ["ranger"]},
	"worn_tome": {"name": "Worn Tome", "tab": "equipment", "slot": "off", "stats": {"res": 15}, "value": 5, "rarity": "common", "classes": ["magician"]},
	"lucky_compass": {"name": "Lucky Compass", "tab": "equipment", "slot": "neck", "stats": {"coin": 5}, "value": 5, "rarity": "common", "classes": ["pirate"]},
	"leather_cap": {"armor": "medium", "name": "Leather Cap", "tab": "equipment", "slot": "head", "stats": {"def": 2, "hp": 8}, "value": 10, "rarity": "common", "shop": true},
	"leather_vest": {"armor": "medium", "name": "Leather Vest", "tab": "equipment", "slot": "chest", "stats": {"def": 4, "hp": 12}, "value": 16, "rarity": "common", "shop": true},
	"leather_breeches": {"armor": "medium", "name": "Leather Breeches", "tab": "equipment", "slot": "legs", "stats": {"def": 3, "hp": 8}, "value": 13, "rarity": "common", "shop": true},
	"leather_boots": {"armor": "medium", "name": "Leather Boots", "tab": "equipment", "slot": "feet", "stats": {"def": 1, "speed": 2}, "value": 11, "rarity": "common", "shop": true},
	"leather_gloves": {"armor": "medium", "name": "Leather Gloves", "tab": "equipment", "slot": "gloves", "stats": {"def": 1, "atkSpeed": 2}, "value": 11, "rarity": "common", "shop": true},
	"traveler_cape": {"name": "Traveler's Cape", "tab": "equipment", "slot": "cape", "stats": {"def": 1, "hp": 15}, "value": 19, "rarity": "common", "shop": true},
	"iron_helm": {"armor": "heavy", "name": "Iron Helm", "tab": "equipment", "slot": "head", "stats": {"def": 5, "hp": 20}, "value": 64, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_cuirass": {"armor": "heavy", "name": "Iron Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 9, "hp": 30}, "value": 110, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_greaves": {"armor": "heavy", "name": "Iron Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 7, "hp": 20}, "value": 89, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_sabatons": {"armor": "heavy", "name": "Iron Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 4, "speed": 3}, "value": 69, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_gauntlets": {"armor": "heavy", "name": "Iron Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"def": 4, "atk": 2}, "value": 69, "rarity": "uncommon", "shop": true, "level": 4},
	"copper_studs": {"name": "Copper Studs", "tab": "equipment", "slot": "ears", "stats": {"res": 10, "resRegen": 0.5}, "value": 24, "rarity": "uncommon"},
	"scout_goggles": {"name": "Scout's Goggles", "tab": "equipment", "slot": "eyes", "stats": {"crit": 3, "range": 5}, "value": 34, "rarity": "uncommon"},
	"mossy_band": {"name": "Mossy Band", "tab": "equipment", "slot": "ring", "stats": {"hpRegen": 1}, "value": 24, "rarity": "uncommon"},
	"wayfarer_charm": {"name": "Wayfarer's Charm", "tab": "equipment", "slot": "neck", "stats": {"speed": 4, "hp": 10}, "value": 34, "rarity": "uncommon"},
	"ratcatcher_signet": {"name": "Ratcatcher's Signet", "tab": "equipment", "slot": "ring", "stats": {"crit": 6, "atkSpeed": 6, "coin": 15}, "value": 3000, "rarity": "epic"},
	"moonpelt_cloak": {"name": "Moonpelt Cloak", "tab": "equipment", "slot": "cape", "stats": {"atk": 10, "def": 6, "speed": 8}, "value": 5000, "rarity": "epic"},
	"slime_king_crown": {"name": "Crown of the Slime King", "tab": "equipment", "slot": "head", "stats": {"hp": 120, "def": 12, "hpRegen": 5}, "value": 15000, "rarity": "legendary"},
	"plaguefang_pendant": {"name": "Plaguefang Pendant", "tab": "equipment", "slot": "neck", "stats": {"atk": 14, "lifesteal": 6, "crit": 5}, "value": 20000, "rarity": "legendary"},
	"nightstalker_eyes": {"name": "Eyes of the Night Stalker", "tab": "equipment", "slot": "eyes", "stats": {"atk": 16, "critDmg": 40, "crit": 8}, "value": 30000, "rarity": "legendary"},
	"slime_gel": {"name": "Slime Gel", "tab": "valuables", "value": 1, "rarity": "common"},
	"rat_tail": {"name": "Giant Rat Tail", "tab": "valuables", "value": 2, "rarity": "common"},
	"coyote_pelt": {"name": "Coyote Pelt", "tab": "valuables", "value": 4, "rarity": "common"},
	"coyote_fang": {"name": "Coyote Fang", "tab": "valuables", "value": 4, "rarity": "uncommon"},
	"prismatic_core": {"name": "Prismatic Slime Core", "tab": "valuables", "value": 2000, "rarity": "epic"},
	"oak_log": {"name": "Oak Log", "tab": "materials", "value": 2, "rarity": "common"},
	"copper_ore": {"name": "Copper Ore", "tab": "materials", "value": 2, "rarity": "common"},
	"sageleaf": {"name": "Sageleaf", "tab": "materials", "value": 2, "rarity": "common"},
	"lake_trout": {"name": "Raw Lake Trout", "tab": "materials", "value": 2, "rarity": "common"},
	"grilled_trout": {"name": "Grilled Trout", "tab": "consumables", "value": 4, "desc": "Restores 50 HP.", "rarity": "common", "use": {"hp": 50}, "food": true, "brew": {"hpRegen": 0.5}, "minutes": 10},
	"trout_skewers": {"name": "Trout Skewers", "tab": "consumables", "value": 6, "desc": "Restores 85 HP.", "rarity": "common", "use": {"hp": 85}, "food": true, "brew": {"hpRegen": 0.8}, "minutes": 10},
	"maple_trout": {"name": "Maple-Smoked Trout", "tab": "consumables", "value": 7, "desc": "Restores 125 HP.", "rarity": "uncommon", "use": {"hp": 125}, "food": true, "brew": {"hpRegen": 1.2}, "minutes": 10},
	"anglers_stew": {"name": "Angler's Stew", "tab": "consumables", "value": 10, "desc": "Restores 175 HP.", "rarity": "uncommon", "use": {"hp": 175}, "food": true, "brew": {"hpRegen": 1.6, "resRegen": 0.5}, "minutes": 10},
	"roast_carp": {"name": "Roast Gilded Carp", "tab": "consumables", "value": 14, "desc": "Restores 240 HP.", "rarity": "uncommon", "use": {"hp": 240}, "food": true, "brew": {"hpRegen": 2.2}, "minutes": 10},
	"kings_feast": {"name": "Sunken King's Feast", "tab": "consumables", "value": 30, "desc": "Restores 380 HP.", "rarity": "rare", "use": {"hp": 380}, "food": true, "brew": {"hpRegen": 3, "hpPct": 5, "atkPct": 3}, "minutes": 10},
	# Bones, one kind for each sort of monster. What they're worth to a well is in data/devotion.gd
	"gel_bones": {"name": "Gel Bones", "tab": "materials", "value": 2, "rarity": "common"},
	"beast_bones": {"name": "Beast Bones", "tab": "materials", "value": 4, "rarity": "common"},
	"demihuman_bones": {"name": "Demi-Human Bones", "tab": "materials", "value": 5, "rarity": "common"},
	"hollow_core": {"name": "Hollow Core", "tab": "materials", "value": 6, "rarity": "uncommon"},
	"heartroot": {"name": "Knotted Heartroot", "tab": "materials", "value": 7, "rarity": "common"},
	"hollow_bones": {"name": "Hollow Bones", "tab": "materials", "value": 8, "rarity": "common"},
	"carapace": {"name": "Carapace", "tab": "materials", "value": 8, "rarity": "common"},
	"cursed_bones": {"name": "Cursed Bones", "tab": "materials", "value": 10, "rarity": "uncommon"},
	"ancient_bones": {"name": "Ancient Bones", "tab": "materials", "value": 12, "rarity": "rare"},
	"dragon_bones": {"name": "Dragon Bones", "tab": "materials", "value": 14, "rarity": "rare"},
	"sacred_bones": {"name": "Sacred Bones", "tab": "materials", "value": 11, "rarity": "uncommon"},
	"elm_log": {"name": "Elm Log", "tab": "materials", "value": 3, "rarity": "common"},
	"maple_log": {"name": "Redmaple Log", "tab": "materials", "value": 4, "rarity": "common"},
	"pine_log": {"name": "Duskpine Log", "tab": "materials", "value": 5, "rarity": "common"},
	"fiber": {"name": "Fiber", "tab": "materials", "value": 1, "rarity": "common"},
	"herb_wrap": {"name": "Herbal Wrap", "tab": "consumables", "value": 4, "desc": "Restores 40 HP.", "rarity": "common", "use": {"hp": 40}},
	"health_potion": {"name": "Health Potion", "tab": "consumables", "value": 5, "desc": "Restores 60 HP.", "rarity": "common", "use": {"hp": 60}},
	"vigor_tonic": {"name": "Vigor Tonic", "tab": "consumables", "value": 5, "desc": "Restores 50 MP, SP or FP.", "rarity": "common", "use": {"res": 50}},
	"dye_ember": {"name": "Ember Dye", "tab": "cosmetics", "value": 54, "desc": "Colors any piece you wear, as often as you like. Choose the pieces in Cosmetics.", "rarity": "rare", "dye": true},
	"dye_frost": {"name": "Frost Dye", "tab": "cosmetics", "value": 54, "desc": "Colors any piece you wear, as often as you like. Choose the pieces in Cosmetics.", "rarity": "rare", "dye": true},
	"dye_midnight": {"name": "Midnight Dye", "tab": "cosmetics", "value": 54, "desc": "Colors any piece you wear, as often as you like. Choose the pieces in Cosmetics.", "rarity": "rare", "dye": true},
	"worn_idol": {"name": "Worn Idol", "tab": "valuables", "value": 16, "rarity": "uncommon"},
	"jeweled_brooch": {"name": "Jeweled Brooch", "tab": "valuables", "value": 150, "rarity": "rare"},
	"pearl_drops": {"name": "Pearl Drops", "tab": "equipment", "slot": "ears", "stats": {"hp": 25, "crit": 3, "coin": 5}, "value": 94, "rarity": "rare"},
	"buried_signet": {"name": "Buried Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 4, "def": 4, "hp": 20}, "value": 120, "rarity": "rare"},
	# Monster rares, cave finds and the Chieftain's hoard ("hoard" names the boss whose chest holds the weapon)
	"wolf_pelt": {"name": "Wolf Pelt", "tab": "valuables", "value": 5, "rarity": "common"},
	"dire_fang": {"name": "Dire Fang", "tab": "valuables", "value": 8, "rarity": "uncommon"},
	"bear_claw": {"name": "Bear Claw", "tab": "valuables", "value": 10, "rarity": "uncommon"},
	"goblin_trinket": {"name": "Goblin Trinket", "tab": "valuables", "value": 7, "rarity": "common"},
	"grubtooth_loop": {"name": "Grubtooth Loop", "tab": "equipment", "slot": "ring", "stats": {"atk": 4, "crit": 3}, "value": 94, "rarity": "rare"},
	"echo_studs": {"name": "Echo Studs", "tab": "equipment", "slot": "ears", "stats": {"res": 25, "resRegen": 1.5, "crit": 2}, "value": 94, "rarity": "rare"},
	"winterfang": {"name": "Winterfang", "tab": "equipment", "slot": "neck", "stats": {"atk": 10, "crit": 5, "atkSpeed": 4}, "value": 7000, "rarity": "epic"},
	"packleader_mantle": {"name": "Packleader's Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 18, "def": 12, "hp": 80, "speed": 10}, "value": 35000, "rarity": "legendary"},
	"direclaw_gauntlets": {"name": "Direclaw Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"atk": 14, "atkSpeed": 8, "def": 6}, "value": 12000, "rarity": "epic"},
	"howling_helm": {"name": "Howling Helm", "tab": "equipment", "slot": "head", "stats": {"atk": 20, "def": 18, "hp": 120, "critDmg": 30}, "value": 50000, "rarity": "legendary"},
	"clawmarked_ring": {"name": "Claw-Marked Ring", "tab": "equipment", "slot": "ring", "stats": {"hp": 120, "def": 8, "hpRegen": 3}, "value": 18000, "rarity": "epic"},
	"bearhide_cuirass": {"name": "Bearhide Cuirass", "tab": "equipment", "slot": "chest", "stats": {"hp": 320, "def": 30, "hpRegen": 6}, "value": 70000, "rarity": "legendary"},
	"pickpocket_gloves": {"name": "Pickpocket's Gloves", "tab": "equipment", "slot": "gloves", "stats": {"coin": 25, "atkSpeed": 6, "crit": 5}, "value": 9000, "rarity": "epic"},
	"shadowstitch_cape": {"name": "Shadowstitch Cape", "tab": "equipment", "slot": "cape", "stats": {"speed": 14, "backstab": 25, "crit": 10, "rollCd": 20}, "value": 40000, "rarity": "legendary"},
	"warpaint_greaves": {"name": "Warpaint Greaves", "tab": "equipment", "slot": "legs", "stats": {"atk": 10, "def": 14, "hp": 50}, "value": 9000, "rarity": "epic"},
	"gorehorn_helm": {"name": "Gorehorn Helm", "tab": "equipment", "slot": "head", "stats": {"atk": 22, "def": 14, "hp": 90, "lifesteal": 3}, "value": 42000, "rarity": "legendary"},
	"bulwark_sabatons": {"name": "Bulwark Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 16, "hp": 70, "speed": 3}, "value": 11000, "rarity": "epic"},
	"unbroken_cuirass": {"name": "Unbroken Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 40, "hp": 180, "atk": 8}, "value": 55000, "rarity": "legendary"},
	"fletcher_goggles": {"name": "Fletcher's Goggles", "tab": "equipment", "slot": "eyes", "stats": {"range": 15, "crit": 7, "atk": 6}, "value": 9000, "rarity": "epic"},
	"hawkfeather_charm": {"name": "Hawkfeather Charm", "tab": "equipment", "slot": "neck", "stats": {"crit": 12, "critDmg": 35, "range": 10}, "value": 42000, "rarity": "legendary"},
	"chieftain_signet": {"name": "Chieftain's Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 16, "hp": 60, "coin": 20}, "value": 15000, "rarity": "epic"},
	"crown_of_teeth": {"name": "Crown of Teeth", "tab": "equipment", "slot": "head", "stats": {"atk": 28, "def": 20, "hp": 150, "crit": 8, "coin": 20}, "value": 90000, "rarity": "legendary"},
	"chieftain_cleaver": {"name": "Chieftain's Cleaver", "tab": "equipment", "slot": "main", "stats": {"atk": 22, "def": 8, "heavy": 20}, "value": 2500, "rarity": "legendary", "weapon": "sword", "classes": ["fighter"], "hoard": "goblin_chieftain"},
	"gutstring_greatbow": {"name": "Gutstring Greatbow", "tab": "equipment", "slot": "main", "stats": {"atk": 22, "range": 15, "critDmg": 25}, "value": 2500, "rarity": "legendary", "weapon": "bow", "classes": ["ranger"], "hoard": "goblin_chieftain"},
	"grubtooth_shiv": {"name": "Grubtooth Shiv", "tab": "equipment", "slot": "main", "stats": {"atk": 18, "crit": 7, "backstab": 20}, "value": 2500, "rarity": "legendary", "weapon": "daggers", "classes": ["thief"], "hoard": "goblin_chieftain", "offhand": true},
	"hexroot_staff": {"name": "Hexroot Staff", "tab": "equipment", "slot": "main", "stats": {"atk": 24, "res": 50, "heavy": 15}, "value": 2500, "rarity": "legendary", "weapon": "staff", "classes": ["magician"], "hoard": "goblin_chieftain"},
	"bonecharm_wand": {"name": "Bonecharm Wand", "tab": "equipment", "slot": "main", "stats": {"atk": 21, "resRegen": 4, "atkSpeed": 12}, "value": 2500, "rarity": "legendary", "weapon": "wand", "classes": ["magician"], "hoard": "goblin_chieftain"},
	"brasstooth_knuckles": {"name": "Brasstooth Knuckles", "tab": "equipment", "slot": "main", "stats": {"atk": 21, "atkSpeed": 12, "lifesteal": 2}, "value": 2500, "rarity": "legendary", "weapon": "gloves", "classes": ["pirate"], "hoard": "goblin_chieftain"},
	"warren_thunderer": {"name": "Warren Thunderer", "tab": "equipment", "slot": "off", "stats": {"atk": 12, "crit": 8, "heavy": 20}, "value": 2500, "rarity": "legendary", "weapon": "pistol", "classes": ["pirate"], "hoard": "goblin_chieftain"},
	# The Sunscar, level 10 and up. "tier": 2 weapons are upgraded with desert materials.
	"ironpalm_log": {"name": "Ironpalm Log", "tab": "materials", "value": 7, "rarity": "common"},
	"sunsteel_ore": {"name": "Sunsteel Ore", "tab": "materials", "value": 8, "rarity": "common"},
	"sunbloom": {"name": "Sunbloom", "tab": "materials", "value": 7, "rarity": "common"},
	"gilded_carp": {"name": "Raw Gilded Carp", "tab": "materials", "value": 8, "rarity": "common"},
	"greater_potion": {"name": "Greater Health Potion", "tab": "consumables", "value": 16, "desc": "Restores 180 HP.", "rarity": "uncommon", "use": {"hp": 180}},
	"greater_tonic": {"name": "Greater Vigor Tonic", "tab": "consumables", "value": 16, "desc": "Restores 130 MP, SP or FP.", "rarity": "uncommon", "use": {"res": 130}},
	"cactus_flesh": {"name": "Cactus Flesh", "tab": "valuables", "value": 11, "rarity": "common"},
	"vulture_plume": {"name": "Vulture Plume", "tab": "valuables", "value": 13, "rarity": "common"},
	"worm_tooth": {"name": "Worm Tooth", "tab": "valuables", "value": 17, "rarity": "uncommon"},
	"gilded_shell": {"name": "Gilded Shell", "tab": "valuables", "value": 46, "rarity": "uncommon"},
	"sunbleached_charm": {"name": "Sun-Bleached Charm", "tab": "valuables", "value": 19, "rarity": "common"},
	"riddle_stone": {"name": "Riddle Stone", "tab": "valuables", "value": 94, "rarity": "uncommon"},
	"cracked_canopic": {"name": "Cracked Canopic Jar", "tab": "valuables", "value": 140, "rarity": "uncommon"},
	"lapis_scarab": {"name": "Lapis Scarab", "tab": "valuables", "value": 900, "rarity": "rare"},
	"sunsteel_helm": {"armor": "heavy", "name": "Sunsteel Helm", "tab": "equipment", "slot": "head", "stats": {"def": 11, "hp": 55}, "value": 1600, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_cuirass": {"armor": "heavy", "name": "Sunsteel Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 19, "hp": 85}, "value": 3000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_greaves": {"armor": "heavy", "name": "Sunsteel Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 15, "hp": 60}, "value": 2300, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_sabatons": {"armor": "heavy", "name": "Sunsteel Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 9, "speed": 4, "hp": 20}, "value": 1700, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_gauntlets": {"armor": "heavy", "name": "Sunsteel Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"def": 9, "atk": 6}, "value": 1700, "rarity": "rare", "shop": "zahra", "level": 10},
	"duneweave_cape": {"name": "Duneweave Cape", "tab": "equipment", "slot": "cape", "stats": {"def": 6, "hp": 60, "speed": 2}, "value": 1400, "rarity": "rare", "shop": "zahra", "level": 10},
	"drowned_pearl": {"name": "Drowned Pearl", "tab": "equipment", "slot": "neck", "stats": {"hp": 110, "hpRegen": 4, "res": 30}, "value": 900, "rarity": "rare", "level": 10},
	"wormglass_studs": {"name": "Wormglass Studs", "tab": "equipment", "slot": "ears", "stats": {"crit": 6, "critDmg": 15, "hp": 30}, "value": 700, "rarity": "rare", "level": 10},
	"lookout_lenses": {"name": "Lookout's Lenses", "tab": "equipment", "slot": "eyes", "stats": {"range": 12, "crit": 5, "atk": 5}, "value": 700, "rarity": "rare", "level": 10},
	"kings_scarab": {"name": "King's Scarab", "tab": "equipment", "slot": "ring", "stats": {"atk": 9, "def": 9, "hp": 50}, "value": 900, "rarity": "rare", "level": 10},
	"sunken_signet": {"name": "Sunken Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 12, "crit": 5}, "value": 900, "rarity": "rare", "level": 10},
	"needleguard_ring": {"name": "Needleguard Ring", "tab": "equipment", "slot": "ring", "stats": {"def": 16, "hp": 90, "atk": 6}, "value": 26000, "rarity": "epic"},
	"saguaro_crown": {"name": "Saguaro Crown", "tab": "equipment", "slot": "head", "stats": {"hp": 260, "def": 26, "hpRegen": 10}, "value": 90000, "rarity": "legendary"},
	"carrion_plume": {"name": "Carrion Plume", "tab": "equipment", "slot": "neck", "stats": {"atk": 17, "speed": 6, "crit": 6}, "value": 28000, "rarity": "epic"},
	"buzzard_cloak": {"name": "Buzzard King's Cloak", "tab": "equipment", "slot": "cape", "stats": {"atk": 26, "speed": 14, "crit": 10, "rollCd": 15}, "value": 100000, "rarity": "legendary"},
	"wormtooth_band": {"name": "Wormtooth Band", "tab": "equipment", "slot": "ring", "stats": {"atk": 18, "lifesteal": 3}, "value": 32000, "rarity": "epic"},
	"duneswallower_plate": {"name": "Duneswallower Plate", "tab": "equipment", "slot": "chest", "stats": {"hp": 420, "def": 44, "atk": 14}, "value": 130000, "rarity": "legendary"},
	"gilded_scarab": {"name": "Perfect Gilded Scarab", "tab": "valuables", "value": 40000, "rarity": "epic"},
	"scarab_greaves": {"name": "Scarab Regent's Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 34, "hp": 200, "coin": 40}, "value": 120000, "rarity": "legendary"},
	"riddler_eyes": {"name": "Riddler's Eyes", "tab": "equipment", "slot": "eyes", "stats": {"atk": 22, "crit": 10, "range": 10}, "value": 40000, "rarity": "epic"},
	"sphinx_nemes": {"name": "Nemes of the Sphinx", "tab": "equipment", "slot": "head", "stats": {"atk": 36, "def": 26, "hp": 200, "critDmg": 40}, "value": 160000, "rarity": "legendary"},
	"jackal_sandals": {"name": "Jackal Sandals", "tab": "equipment", "slot": "feet", "stats": {"speed": 12, "rollCd": 20, "crit": 5}, "value": 26000, "rarity": "epic"},
	"mirage_veil": {"name": "Mirage Veil", "tab": "equipment", "slot": "cape", "stats": {"speed": 16, "backstab": 40, "crit": 14, "atk": 12}, "value": 100000, "rarity": "legendary"},
	"sunpierce_lens": {"name": "Sunpierce Lens", "tab": "equipment", "slot": "eyes", "stats": {"range": 20, "crit": 10, "atk": 12}, "value": 28000, "rarity": "epic"},
	"falconer_grips": {"name": "Falconer's Grips", "tab": "equipment", "slot": "gloves", "stats": {"atkSpeed": 14, "atk": 18, "crit": 8}, "value": 95000, "rarity": "legendary"},
	"bronzebound_greaves": {"name": "Bronzebound Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 30, "hp": 130}, "value": 30000, "rarity": "epic"},
	"bastion_helm": {"name": "Bastion Helm", "tab": "equipment", "slot": "head", "stats": {"def": 44, "hp": 320}, "value": 110000, "rarity": "legendary"},
	"hexglass_studs": {"name": "Hexglass Studs", "tab": "equipment", "slot": "ears", "stats": {"res": 70, "resRegen": 5, "atk": 10}, "value": 28000, "rarity": "epic"},
	"suncaller_mantle": {"name": "Suncaller's Mantle", "tab": "equipment", "slot": "chest", "stats": {"atk": 34, "res": 120, "def": 18, "hp": 120}, "value": 120000, "rarity": "legendary"},
	"warlord_seal": {"name": "Warlord's Seal", "tab": "equipment", "slot": "ring", "stats": {"atk": 26, "hp": 110, "critDmg": 20}, "value": 50000, "rarity": "epic"},
	"colossus_gauntlets": {"name": "Colossus Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"atk": 38, "hp": 220, "def": 18, "heavy": 25}, "value": 200000, "rarity": "legendary"},
	"dynasty_khopesh": {"name": "Dynasty Khopesh", "tab": "equipment", "slot": "main", "stats": {"atk": 63, "def": 14, "heavy": 25}, "value": 18000, "rarity": "legendary", "weapon": "sword", "classes": ["fighter"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"horizon_bow": {"name": "Horizon Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 63, "range": 20, "critDmg": 35}, "value": 18000, "rarity": "legendary", "weapon": "bow", "classes": ["ranger"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"scorpion_fang": {"name": "Scorpion Fang", "tab": "equipment", "slot": "main", "stats": {"atk": 51, "crit": 10, "backstab": 30}, "value": 18000, "rarity": "legendary", "weapon": "daggers", "classes": ["thief"], "offhand": true, "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"sunken_scepter": {"name": "Sunken Scepter", "tab": "equipment", "slot": "main", "stats": {"atk": 69, "res": 90, "heavy": 20}, "value": 18000, "rarity": "legendary", "weapon": "staff", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"ankh_wand": {"name": "Wand of Second Noon", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "resRegen": 7, "atkSpeed": 15}, "value": 18000, "rarity": "legendary", "weapon": "wand", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"pharaoh_fists": {"name": "Pharaoh's Fists", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "atkSpeed": 15, "lifesteal": 3}, "value": 18000, "rarity": "legendary", "weapon": "gloves", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"sandblaster": {"name": "The Sandblaster", "tab": "equipment", "slot": "off", "stats": {"atk": 34, "crit": 12, "heavy": 25}, "value": 18000, "rarity": "legendary", "weapon": "pistol", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	# Second weapons, gathering, fish, meals, potions, gems, purses and elixirs. Consumables can be better than plain: see QUALITY.
	"training_greatsword": {"name": "Training Greatsword", "tab": "equipment", "slot": "main", "stats": {"atk": 8}, "value": 6, "rarity": "common", "weapon": "greatsword", "classes": ["fighter"]},
	"hunting_crossbow": {"name": "Hunting Crossbow", "tab": "equipment", "slot": "main", "stats": {"atk": 7}, "value": 6, "rarity": "common", "weapon": "crossbow", "classes": ["ranger"]},
	"throwing_knives": {"name": "Throwing Knives", "tab": "equipment", "slot": "main", "stats": {"atk": 5, "crit": 1}, "value": 6, "rarity": "common", "weapon": "knives", "classes": ["thief"]},
	"warren_splitter": {"name": "Warren Splitter", "tab": "equipment", "slot": "main", "stats": {"atk": 28, "heavy": 25}, "value": 2500, "rarity": "legendary", "weapon": "greatsword", "classes": ["fighter"], "hoard": "goblin_chieftain"},
	"grubtooth_arbalest": {"name": "Grubtooth Arbalest", "tab": "equipment", "slot": "main", "stats": {"atk": 25, "critDmg": 30}, "value": 2500, "rarity": "legendary", "weapon": "crossbow", "classes": ["ranger"], "hoard": "goblin_chieftain"},
	"fingerbone_fan": {"name": "Fingerbone Fan", "tab": "equipment", "slot": "main", "stats": {"atk": 19, "crit": 8, "atkSpeed": 6}, "value": 2500, "rarity": "legendary", "weapon": "knives", "classes": ["thief"], "hoard": "goblin_chieftain"},
	"sun_kings_verdict": {"name": "Sun King's Verdict", "tab": "equipment", "slot": "main", "stats": {"atk": 78, "heavy": 35, "hp": 60}, "value": 18000, "rarity": "legendary", "weapon": "greatsword", "classes": ["fighter"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"scorpion_ballista": {"name": "Scorpion Ballista", "tab": "equipment", "slot": "main", "stats": {"atk": 70, "critDmg": 45, "range": 10}, "value": 18000, "rarity": "legendary", "weapon": "crossbow", "classes": ["ranger"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"mirage_needles": {"name": "Mirage Needles", "tab": "equipment", "slot": "main", "stats": {"atk": 54, "crit": 12, "atkSpeed": 10}, "value": 18000, "rarity": "legendary", "weapon": "knives", "classes": ["thief"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 12},
	"tin_ore": {"name": "Tin Ore", "tab": "materials", "value": 4, "rarity": "common"},
	"iron_ore": {"name": "Iron Ore", "tab": "materials", "value": 5, "rarity": "common"},
	"silver_ore": {"name": "Silver Ore", "tab": "materials", "value": 6, "rarity": "common"},
	"turquoise": {"name": "Raw Turquoise", "tab": "materials", "value": 9, "rarity": "common"},
	"obsidian_shard": {"name": "Obsidian Shard", "tab": "materials", "value": 11, "rarity": "common"},
	"sunstone": {"name": "Sunstone", "tab": "materials", "value": 13, "rarity": "common"},
	"acacia_log": {"name": "Sun Acacia Log", "tab": "materials", "value": 8, "rarity": "common"},
	"bloodwood_log": {"name": "Bloodwood Log", "tab": "materials", "value": 10, "rarity": "common"},
	"petrified_log": {"name": "Petrified Log", "tab": "materials", "value": 11, "rarity": "common"},
	"redcap": {"name": "Redcap", "tab": "materials", "value": 3, "rarity": "common"},
	"moonpetal": {"name": "Moonpetal", "tab": "materials", "value": 4, "rarity": "common"},
	"starroot": {"name": "Starroot", "tab": "materials", "value": 5, "rarity": "common"},
	"ember_aloe": {"name": "Ember Aloe", "tab": "materials", "value": 8, "rarity": "common"},
	"ghost_orchid": {"name": "Ghost Orchid", "tab": "materials", "value": 9, "rarity": "common"},
	"sun_lotus": {"name": "Sun Lotus", "tab": "materials", "value": 11, "rarity": "common"},
	"moon_trout": {"name": "Raw Moon Trout", "tab": "materials", "value": 10, "rarity": "rare", "rare_of": "lake_trout"},
	"banded_perch": {"name": "Raw Banded Perch", "tab": "materials", "value": 4, "rarity": "common"},
	"ruby_perch": {"name": "Raw Ruby Perch", "tab": "materials", "value": 11, "rarity": "rare", "rare_of": "banded_perch"},
	"needle_pike": {"name": "Raw Needle Pike", "tab": "materials", "value": 5, "rarity": "common"},
	"king_pike": {"name": "Raw King Pike", "tab": "materials", "value": 16, "rarity": "rare", "rare_of": "needle_pike"},
	"old_sturgeon": {"name": "Raw Old Sturgeon", "tab": "materials", "value": 6, "rarity": "common"},
	"ancient_sturgeon": {"name": "Raw Ancient Sturgeon", "tab": "materials", "value": 22, "rarity": "rare", "rare_of": "old_sturgeon"},
	"sun_carp": {"name": "Raw Sun Carp", "tab": "materials", "value": 36, "rarity": "rare", "rare_of": "gilded_carp"},
	"sandfin": {"name": "Raw Sandfin", "tab": "materials", "value": 9, "rarity": "common"},
	"glass_sandfin": {"name": "Raw Glass Sandfin", "tab": "materials", "value": 46, "rarity": "rare", "rare_of": "sandfin"},
	"mirage_eel": {"name": "Raw Mirage Eel", "tab": "materials", "value": 11, "rarity": "common"},
	"storm_eel": {"name": "Raw Storm Eel", "tab": "materials", "value": 60, "rarity": "rare", "rare_of": "mirage_eel"},
	"pharaoh_koi": {"name": "Raw Pharaoh Koi", "tab": "materials", "value": 14, "rarity": "common"},
	"celestial_koi": {"name": "Raw Celestial Koi", "tab": "materials", "value": 80, "rarity": "rare", "rare_of": "pharaoh_koi"},
	"buttered_perch": {"name": "Buttered Perch", "tab": "consumables", "value": 6, "rarity": "common", "use": {"hp": 105}, "food": true, "brew": {"hpRegen": 1.0}, "minutes": 10},
	"stuffed_pike": {"name": "Stuffed Pike", "tab": "consumables", "value": 8, "rarity": "uncommon", "use": {"hp": 155}, "food": true, "brew": {"hpRegen": 1.4}, "minutes": 10},
	"sturgeon_steaks": {"name": "Sturgeon Steaks", "tab": "consumables", "value": 11, "rarity": "uncommon", "use": {"hp": 205}, "food": true, "brew": {"hpRegen": 1.8, "hpPct": 4}, "minutes": 10},
	"sandfin_tagine": {"name": "Sandfin Tagine", "tab": "consumables", "value": 22, "rarity": "uncommon", "use": {"hp": 310}, "food": true, "brew": {"hpRegen": 3.0, "defPct": 6}, "minutes": 10},
	"smoked_eel": {"name": "Smoked Mirage Eel", "tab": "consumables", "value": 36, "rarity": "rare", "use": {"hp": 450}, "food": true, "brew": {"hpRegen": 4.0, "atkPct": 5}, "minutes": 10},
	"pharaohs_banquet": {"name": "Pharaoh's Banquet", "tab": "consumables", "value": 52, "rarity": "rare", "use": {"hp": 600}, "food": true, "brew": {"hpRegen": 5.0, "hpPct": 8}, "minutes": 10},
	"swiftfoot": {"name": "Swiftfoot Draught", "tab": "consumables", "value": 8, "rarity": "uncommon", "brew": {"speed": 10}, "minutes": 10},
	"ironhide": {"name": "Ironhide Potion", "tab": "consumables", "value": 10, "rarity": "uncommon", "brew": {"defPct": 20}, "minutes": 10},
	"featherstep": {"name": "Featherstep Brew", "tab": "consumables", "value": 10, "rarity": "uncommon", "brew": {"jump": 30}, "minutes": 10},
	"warriors_draught": {"name": "Warrior's Draught", "tab": "consumables", "value": 13, "rarity": "uncommon", "brew": {"atkPct": 10}, "minutes": 15},
	"keen_eye": {"name": "Keen Eye Philter", "tab": "consumables", "value": 14, "rarity": "uncommon", "brew": {"crit": 8, "critDmg": 15}, "minutes": 15},
	"scholars_infusion": {"name": "Scholar's Infusion", "tab": "consumables", "value": 16, "rarity": "uncommon", "brew": {"exp": 15}, "minutes": 15},
	"midas_draught": {"name": "Midas Draught", "tab": "consumables", "value": 19, "rarity": "uncommon", "brew": {"coin": 25, "find": 15}, "minutes": 20},
	"sunfire_tonic": {"name": "Sunfire Tonic", "tab": "consumables", "value": 38, "rarity": "rare", "brew": {"atkPct": 16, "atkSpeed": 6}, "minutes": 20},
	"stoneblood": {"name": "Stoneblood Elixir", "tab": "consumables", "value": 40, "rarity": "rare", "brew": {"hpPct": 15, "defPct": 20}, "minutes": 20},
	"mirage_philter": {"name": "Mirage Philter", "tab": "consumables", "value": 46, "rarity": "rare", "brew": {"speed": 16, "jump": 40}, "minutes": 25},
	"sages_insight": {"name": "Sage's Insight", "tab": "consumables", "value": 56, "rarity": "rare", "brew": {"exp": 25}, "minutes": 25},
	"pharaohs_fortune": {"name": "Pharaoh's Fortune", "tab": "consumables", "value": 68, "rarity": "rare", "brew": {"coin": 50, "find": 30}, "minutes": 30},
	# Gems. A cut one keeps its quality in "plus": see data/gems.gd.
	"sapphire": {"name": "Sapphire", "tab": "gems", "value": 19, "rarity": "uncommon", "element": "water"},
	"aquamarine": {"name": "Aquamarine", "tab": "gems", "value": 19, "rarity": "uncommon", "element": "ice"},
	"tigers_eye": {"name": "Tiger's Eye", "tab": "gems", "value": 19, "rarity": "uncommon", "element": "earth"},
	"emerald": {"name": "Emerald", "tab": "gems", "value": 22, "rarity": "uncommon", "element": "poison"},
	"ruby": {"name": "Ruby", "tab": "gems", "value": 24, "rarity": "rare", "element": "fire"},
	"topaz": {"name": "Topaz", "tab": "gems", "value": 24, "rarity": "rare", "element": "lightning"},
	"diamond": {"name": "Diamond", "tab": "gems", "value": 44, "rarity": "rare", "element": "air"},
	"opal": {"name": "Opal", "tab": "gems", "value": 49, "rarity": "rare", "element": "holy"},
	"onyx": {"name": "Onyx", "tab": "gems", "value": 49, "rarity": "rare", "element": "dark"},
	"dragonstone": {"name": "Dragonstone", "tab": "gems", "value": 120, "rarity": "epic", "element": "dragon"},
	"cut_sapphire": {"name": "Sapphire", "tab": "gems", "value": 19, "rarity": "uncommon", "element": "water"},
	"cut_aquamarine": {"name": "Aquamarine", "tab": "gems", "value": 19, "rarity": "uncommon", "element": "ice"},
	"cut_tigers_eye": {"name": "Tiger's Eye", "tab": "gems", "value": 19, "rarity": "uncommon", "element": "earth"},
	"cut_emerald": {"name": "Emerald", "tab": "gems", "value": 22, "rarity": "uncommon", "element": "poison"},
	"cut_ruby": {"name": "Ruby", "tab": "gems", "value": 24, "rarity": "rare", "element": "fire"},
	"cut_topaz": {"name": "Topaz", "tab": "gems", "value": 24, "rarity": "rare", "element": "lightning"},
	"cut_diamond": {"name": "Diamond", "tab": "gems", "value": 44, "rarity": "rare", "element": "air"},
	"cut_opal": {"name": "Opal", "tab": "gems", "value": 49, "rarity": "rare", "element": "holy"},
	"cut_onyx": {"name": "Onyx", "tab": "gems", "value": 49, "rarity": "rare", "element": "dark"},
	"cut_dragonstone": {"name": "Dragonstone", "tab": "gems", "value": 120, "rarity": "epic", "element": "dragon"},
	"warren_box": {"name": "Grubtooth Material Box", "tab": "consumables", "value": 94, "rarity": "rare", "box": "warren", "desc": "Holds materials, something rarer, and a sticker."},
	"tomb_box": {"name": "Sunken Material Box", "tab": "consumables", "value": 700, "rarity": "epic", "box": "tomb", "desc": "Holds materials, something rarer, and a sticker."},
	"purse_tiny": {"name": "Tiny Coin Purse", "tab": "consumables", "value": 8, "rarity": "common", "purse": [6, 10]},
	"purse_small": {"name": "Small Coin Purse", "tab": "consumables", "value": 19, "rarity": "uncommon", "purse": [13, 26]},
	"purse_moderate": {"name": "Moderate Coin Purse", "tab": "consumables", "value": 69, "rarity": "uncommon", "purse": [44, 94]},
	"purse_big": {"name": "Big Coin Purse", "tab": "consumables", "value": 370, "rarity": "rare", "purse": [250, 500]},
	"purse_huge": {"name": "Huge Coin Purse", "tab": "consumables", "value": 2200, "rarity": "epic", "purse": [1500, 3000]},
	"elixir_hp": {"name": "Elixir of Vitality", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"hp": 5}},
	"elixir_res": {"name": "Elixir of Spirit", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"res": 3}},
	"elixir_atk": {"name": "Elixir of Might", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"atk": 1}},
	"elixir_def": {"name": "Elixir of Guard", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"def": 1}},
	"elixir_crit": {"name": "Elixir of Precision", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"crit": 0.5}},
	"elixir_critdmg": {"name": "Elixir of Ruin", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"critDmg": 2}},
	"elixir_atkspeed": {"name": "Elixir of Tempo", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"atkSpeed": 1}},
	"elixir_speed": {"name": "Elixir of Haste", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"speed": 0.5}},
	"elixir_hpregen": {"name": "Elixir of Mending", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"hpRegen": 0.2}},
	"elixir_resregen": {"name": "Elixir of Flow", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"resRegen": 0.3}},
	"elixir_coin": {"name": "Elixir of Greed", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"coin": 2}},
	"elixir_lifesteal": {"name": "Elixir of Hunger", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"lifesteal": 0.2}},
	"elixir_range": {"name": "Elixir of Reach", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"range": 1}},
	"elixir_heavy": {"name": "Elixir of Weight", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"heavy": 2}},
	"elixir_backstab": {"name": "Elixir of Malice", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"backstab": 2}},
	"elixir_rollcd": {"name": "Elixir of Reflex", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"rollCd": 2}},
	"elixir_exp": {"name": "Elixir of Memory", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"exp": 0.5}},
	"elixir_find": {"name": "Elixir of Fortune", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"find": 1}},
	"elixir_jump": {"name": "Elixir of Lightness", "tab": "consumables", "value": 2500, "rarity": "legendary", "elixir": {"jump": 1}},
	# What you are handed when you take a tier 2 class
	"oathkeeper": {"name": "Oathkeeper", "tab": "equipment", "slot": "main", "stats": {"atk": 58, "def": 14, "hp": 60}, "value": 400, "rarity": "epic", "weapon": "sword", "classes": ["fighter"], "tier": 2, "level": 20},
	"vanguard_spear": {"name": "Vanguard Spear", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "critDmg": 15}, "value": 400, "rarity": "epic", "weapon": "spear", "classes": ["fighter"], "tier": 2, "level": 20},
	"ravager": {"name": "Ravager", "tab": "equipment", "slot": "main", "stats": {"atk": 76, "heavy": 15}, "value": 400, "rarity": "epic", "weapon": "greatsword", "classes": ["fighter"], "tier": 2, "level": 20},
	"siegebreaker": {"name": "Siegebreaker", "tab": "equipment", "slot": "main", "stats": {"atk": 70, "heavy": 12}, "value": 400, "rarity": "epic", "weapon": "crossbow", "classes": ["ranger"], "tier": 2, "level": 20},
	"falconers_bow": {"name": "Falconer's Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "atkSpeed": 6, "speed": 3}, "value": 400, "rarity": "epic", "weapon": "bow", "classes": ["ranger"], "tier": 2, "level": 20},
	"stormreach": {"name": "Stormreach", "tab": "equipment", "slot": "main", "stats": {"atk": 68, "critDmg": 20}, "value": 400, "rarity": "epic", "weapon": "longbow", "classes": ["ranger"], "tier": 2, "level": 20},
	"twinfang": {"name": "Twinfang", "tab": "equipment", "slot": "main", "stats": {"atk": 40, "crit": 5}, "value": 400, "rarity": "epic", "weapon": "daggers", "classes": ["thief"], "tier": 2, "level": 20, "offhand": true},
	"moonlit_tanto": {"name": "Moonlit Tanto", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "crit": 5}, "value": 400, "rarity": "epic", "weapon": "tanto", "classes": ["thief"], "tier": 2, "level": 20},
	"hushblade": {"name": "Hushblade", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "crit": 4, "speed": 2}, "value": 400, "rarity": "epic", "weapon": "shortsword", "classes": ["thief"], "tier": 2, "level": 20},
	"cinderstaff": {"name": "Cinderstaff", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "res": 60, "resRegen": 2}, "value": 400, "rarity": "epic", "weapon": "staff", "classes": ["magician"], "tier": 2, "level": 20},
	"stormwand": {"name": "Stormwand", "tab": "equipment", "slot": "main", "stats": {"atk": 60, "atkSpeed": 8, "resRegen": 3}, "value": 400, "rarity": "epic", "weapon": "wand", "classes": ["magician"], "tier": 2, "level": 20},
	"dawn_scepter": {"name": "Dawn Scepter", "tab": "equipment", "slot": "main", "stats": {"atk": 62, "hp": 80, "resRegen": 3}, "value": 400, "rarity": "epic", "weapon": "scepter", "classes": ["magician"], "tier": 2, "level": 20},
	"titan_wraps": {"name": "Titan Wraps", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "hp": 80, "atkSpeed": 4}, "value": 400, "rarity": "epic", "weapon": "gloves", "classes": ["pirate"], "tier": 2, "level": 20},
	"twin_revolver": {"name": "Twin Revolver", "tab": "equipment", "slot": "off", "stats": {"atk": 34, "crit": 4}, "value": 400, "rarity": "epic", "weapon": "pistol", "classes": ["pirate"], "tier": 2, "level": 20},
	"powder_barrel": {"name": "Powder Barrel", "tab": "equipment", "slot": "main", "stats": {"atk": 66, "heavy": 10}, "value": 400, "rarity": "epic", "weapon": "barrel", "classes": ["pirate"], "tier": 2, "level": 20},
	"alphafang_ring": {"name": "Alphafang Ring", "tab": "equipment", "slot": "ring", "stats": {"atk": 13, "crit": 5, "speed": 4}, "value": 16000, "rarity": "epic"},
	"first_howl_collar": {"name": "Collar of the First Howl", "tab": "equipment", "slot": "neck", "stats": {"atk": 22, "crit": 10, "critDmg": 25, "speed": 6}, "value": 60000, "rarity": "legendary"},
	"emberheart_ring": {"name": "Emberheart Ring", "tab": "equipment", "slot": "ring", "stats": {"atk": 30, "crit": 7, "heavy": 12}, "value": 90000, "rarity": "epic"},
	"drakewing_mantle": {"name": "Drakewing Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 38, "def": 20, "crit": 10, "speed": 12}, "value": 220000, "rarity": "legendary", "look": "buzzard_cloak", "hue": 1},
	"drake_scale": {"name": "Drake Scale", "tab": "valuables", "value": 110, "rarity": "rare"},
	"alpha_pelt": {"name": "Alpha Pelt", "tab": "valuables", "value": 36, "rarity": "uncommon"},
	# The tomb's weapons for tier 2 classes
	"pharaohs_lance": {"name": "Lance of the First Dawn", "tab": "equipment", "slot": "main", "stats": {"atk": 76, "critDmg": 25, "hp": 60}, "value": 22000, "rarity": "legendary", "weapon": "spear", "classes": ["fighter"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 13},
	"ray_of_noon": {"name": "Ray of Noon", "tab": "equipment", "slot": "main", "stats": {"atk": 78, "critDmg": 35, "range": 12}, "value": 22000, "rarity": "legendary", "weapon": "longbow", "classes": ["ranger"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 13},
	"asps_kiss": {"name": "Asp's Kiss", "tab": "equipment", "slot": "main", "stats": {"atk": 74, "crit": 11, "atkSpeed": 6}, "value": 22000, "rarity": "legendary", "weapon": "tanto", "classes": ["thief"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 14},
	"jackals_hush": {"name": "Jackal's Hush", "tab": "equipment", "slot": "main", "stats": {"atk": 74, "crit": 8, "backstab": 35}, "value": 22000, "rarity": "legendary", "weapon": "shortsword", "classes": ["thief"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 14},
	"crook_of_kings": {"name": "Crook of Kings", "tab": "equipment", "slot": "main", "stats": {"atk": 72, "hp": 140, "resRegen": 6}, "value": 22000, "rarity": "legendary", "weapon": "scepter", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 15},
	"canopic_keg": {"name": "Canopic Keg", "tab": "equipment", "slot": "main", "stats": {"atk": 76, "heavy": 25, "hp": 60}, "value": 22000, "rarity": "legendary", "weapon": "barrel", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 20, "hue": 15},
	# Dungeon treasures, worth a great deal and good for nothing else
	"gold_tooth": {"name": "The Chieftain's Gold Tooth", "tab": "valuables", "value": 450, "rarity": "rare"},
	"stolen_regalia": {"name": "Stolen Regalia", "tab": "valuables", "value": 1800, "rarity": "epic"},
	"grubtooth_idol": {"name": "Solid Gold Grub", "tab": "valuables", "value": 7500, "rarity": "legendary"},
	"funeral_mask": {"name": "Gilded Funeral Mask", "tab": "valuables", "value": 6000, "rarity": "rare"},
	"star_lapis": {"name": "The Star of Lapis", "tab": "valuables", "value": 19000, "rarity": "epic"},
	"heart_of_the_king": {"name": "Heart of the Sunken King", "tab": "valuables", "value": 75000, "rarity": "legendary"},
	# Little companions. They follow you about and do nothing useful whatsoever: see actors/companion.gd
	"oak_log_plank": {"name": "Oak Boards", "tab": "materials", "value": 4, "rarity": "common"},
	"elm_log_plank": {"name": "Elm Boards", "tab": "materials", "value": 5, "rarity": "common"},
	"maple_log_plank": {"name": "Redmaple Boards", "tab": "materials", "value": 7, "rarity": "common"},
	"pine_log_plank": {"name": "Duskpine Boards", "tab": "materials", "value": 10, "rarity": "uncommon"},
	"ironpalm_log_plank": {"name": "Ironpalm Boards", "tab": "materials", "value": 19, "rarity": "uncommon"},
	"acacia_log_plank": {"name": "Sun Acacia Boards", "tab": "materials", "value": 32, "rarity": "uncommon"},
	"bloodwood_log_plank": {"name": "Bloodwood Boards", "tab": "materials", "value": 56, "rarity": "rare"},
	"petrified_log_plank": {"name": "Petrified Boards", "tab": "materials", "value": 94, "rarity": "rare"},
	"copper_nails": {"name": "Copper Nails", "tab": "materials", "value": 1, "rarity": "common"},
	"iron_fittings": {"name": "Iron Fittings", "tab": "materials", "value": 10, "rarity": "uncommon"},
	"fieldstone": {"name": "Fieldstone", "tab": "materials", "value": 2, "rarity": "common"},
	"scorched_horn": {"name": "Scorched Horn", "tab": "valuables", "value": 260, "rarity": "rare"},
	"maw_band": {"name": "Maw Band", "tab": "equipment", "slot": "ring", "stats": {"atk": 33, "crit": 8, "hp": 90}, "value": 110000, "rarity": "epic"},
	"furnace_heart": {"name": "Furnace Heart", "tab": "equipment", "slot": "neck", "stats": {"atk": 42, "crit": 12, "heavy": 20, "hpRegen": 8}, "value": 260000, "rarity": "legendary"},
	"gravelight_studs": {"name": "Gravelight Studs", "tab": "equipment", "slot": "ears", "stats": {"atk": 18, "crit": 6, "hp": 60}, "value": 42000, "rarity": "epic"},
	"deathless_mantle": {"name": "Deathless Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 24, "def": 22, "hp": 160, "hpRegen": 6}, "value": 140000, "rarity": "legendary", "look": "buzzard_cloak", "hue": 2},
	"kings_signet": {"name": "King's Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 46, "crit": 10, "heavy": 16}, "value": 320000, "rarity": "epic"},
	"eclipse_mantle": {"name": "Eclipse Mantle", "tab": "equipment", "slot": "cape", "stats": {"atk": 58, "def": 28, "crit": 14, "speed": 14}, "value": 750000, "rarity": "legendary", "look": "buzzard_cloak", "hue": 3},
	"stoneheart_ring": {"name": "Stoneheart Ring", "tab": "equipment", "slot": "ring", "stats": {"def": 10, "hp": 80, "atk": 8}, "value": 12000, "rarity": "epic"},
	"worldroot_charm": {"name": "Worldroot Charm", "tab": "equipment", "slot": "neck", "stats": {"hp": 140, "def": 14, "hpRegen": 6, "atk": 14}, "value": 40000, "rarity": "legendary"},
	"mortimer": {"name": "Mortimer", "tab": "cosmetics", "value": 40000, "rarity": "legendary", "pet": {"sheet": "deathless_chieftain", "size": 0.21, "hue": 0.0, "call": "Mortimer, a pocket-sized undying king"}},
	"kinglet": {"name": "Kinglet", "tab": "cosmetics", "value": 120000, "rarity": "legendary", "pet": {"sheet": "sunken_king", "size": 0.17, "hue": 0.0, "call": "Kinglet, heir to a great deal of sand"}},
	"nibs": {"name": "Nibs", "tab": "cosmetics", "value": 2000, "rarity": "legendary", "pet": {"sheet": "goblin_warrior", "size": 0.5, "hue": 0.0, "call": "Nibs, the littlest goblin"}},
	"riddlet": {"name": "Riddlet", "tab": "cosmetics", "value": 12000, "rarity": "legendary", "pet": {"sheet": "sphinx", "size": 0.27, "hue": 0.0, "call": "Riddlet, a sphinx kitten"}},
}
## Everything written out by hand. The Jadewood has a file of its own.
static var BASE: Dictionary = LISTED.merged(JadewoodItems.ALL)
static var ALL: Dictionary = Outfits.with_rares(BASE.merged(Outfits.items()))

const MAX_PLUS := 10

## How good a potion or meal came out, kept in the same "plus" that weapons use. Rare fish make meals Superior, and a perfect
## cook with a rare fish makes them Extravagant.
## Logs, ore and plants can turn up Superior or Perfect. They sell for more, and one works down into several ordinary ones.
const RAW := ["oak_log", "elm_log", "maple_log", "pine_log", "ironpalm_log", "acacia_log", "bloodwood_log", "petrified_log", "copper_ore", "tin_ore", "iron_ore", "silver_ore", "sunsteel_ore", "turquoise", "obsidian_shard", "sunstone", "sageleaf", "redcap", "moonpetal", "starroot", "sunbloom", "ember_aloe", "ghost_orchid", "sun_lotus", "fieldstone",
	"bamboo_log", "camphor_log", "spiritwood_log", "raw_jade", "cinnabar", "moonsilver_ore", "lingzhi", "spirit_ginseng", "snow_lotus", "heavenwood_log", "dragonvein_ore", "immortal_peach"]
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
	if id and ALL[id].get("tier", 1) > 2:
		var m := {"raw_jade": 2 + n, "bamboo_log": 1 + n}
		if n >= 3 and n < 6: m["spirit_plume"] = 2 + n
		if n >= 6 and n < 8: m["serpent_scale"] = 2 + n
		if n >= 8: m["spirit_bark"] = 4 + n
		return {"coins": roundi(420.0 * pow(n + 1, 1.9)), "mats": m}
	if id and ALL[id].get("tier", 1) > 1:
		var m := {"sunsteel_ore": 2 + n, "ironpalm_log": 1 + n}
		if n >= 3 and n < 6: m["cactus_flesh"] = 3 + n
		if n >= 6 and n < 8: m["worm_tooth"] = 3 + n
		if n >= 8: m["sunbleached_charm"] = 6 + n
		return {"coins": roundi(90.0 * pow(n + 1, 1.9)), "mats": m}
	var mats := {"copper_ore": 2 + n, "oak_log": 1 + n}
	if n >= 3 and n < 6: mats["slime_gel"] = 4 + n * 2
	if n >= 6 and n < 8: mats["rat_tail"] = 6 + n
	if n >= 8: mats["coyote_fang"] = 4 + n
	return {"coins": roundi(6.0 * pow(n + 1, 1.7)), "mats": mats}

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
	if d.has("element"): return "A raw %s gem. Cut it under Life, Gemcutting, then set it in a weapon or armor." % Gems.ELEMENTS[d.element].name.to_lower()
	if d.has("brew") or (d.has("use") and plus):
		var e := effect({"id": id, "plus": plus})
		var parts := []
		if e.has("hp"): parts.append("Restores %d HP." % e.hp)
		if e.has("res"): parts.append("Restores %d MP, SP or FP." % e.res)
		if e.has("stats"): parts.append("%s for %d minutes." % [Stats.summary(e.stats), e.minutes])
		return _mine(" ".join(parts))
	if plus and id in RAW: return "Worth %d of the ordinary kind. %s" % [WORTH[plus], purpose(id)]
	if d.has("purse"): return "Open it for coins. The higher your level, the more it holds."
	if d.has("elixir"): return "Drink it to gain %s for good." % Stats.summary(d.elixir)
	if d.has("pet"): return "A companion. Use it and it follows you around."
	return _mine(d.get("desc", "" if d.has("slot") or d.tab == "cosmetics" else purpose(id)))

## What something in the bag is good for.
static func purpose(id: String) -> String:
	if Devotion.worth(id): return "Offer it at an Offering Well for %d Devotion XP." % Devotion.worth(id)
	if ALL[id].has("rare_of"): return "Use it in place of %s for a superior meal." % ALL[ALL[id].rare_of].name.trim_prefix("Raw ")
	var out := []
	for kind in [["cooking", "Cook it into"], ["alchemy", "Brew it into"], ["carpentry", "Saw it into" if id.ends_with("_log") else "Make it into"]]:
		var made := Life.RECIPES.filter(func(r): return r.skill == kind[0] and r.mats.has(id)).map(func(r): return ALL[r.out].name)
		if made.size() > 3: made = made.slice(0, 2) + ["%d other things" % (made.size() - 2)]
		if made: out.append("%s %s." % [kind[1], made[0] if made.size() == 1 else ", ".join(made.slice(0, -1)) + " or " + made[-1]])
	for tier in [["chieftain_cleaver", ""], ["dynasty_khopesh", "level 10 "], ["jade_jian", "level 20 "]]:
		if range(MAX_PLUS).any(func(n): return upgrade_cost(n, tier[0]).mats.has(id)): out.append("Upgrades %sweapons." % tier[1])
	if House.uses(id): out.append("Builds the house.")
	return " ".join(out) if out else "Sell it to any merchant."

## The shelves of the Materials tab, in order.
const SHELVES := ["Wood", "Ore and stone", "Plants", "Fish", "Boards and parts", "Bones"]
static var _shelf := {}
static func shelf(id: String) -> String:
	if not _shelf:
		for k in Life.NODES:
			var n: Dictionary = Life.NODES[k]
			if n.skill == "digging": continue
			for i in [n.get("item", ""), n.get("rare", "")]: if i: _shelf[i] = {"lumberjacking": "Wood", "mining": "Ore and stone", "fishing": "Fish", "foraging": "Plants"}[n.skill]
		_shelf.fiber = "Plants"
	return _shelf.get(id, "Bones" if Devotion.worth(id) else "Boards and parts")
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
