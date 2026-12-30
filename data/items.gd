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

const ALL := {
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
	"leather_cap": {"name": "Leather Cap", "tab": "equipment", "slot": "head", "stats": {"def": 2, "hp": 8}, "value": 60, "rarity": "common", "shop": true},
	"leather_vest": {"name": "Leather Vest", "tab": "equipment", "slot": "chest", "stats": {"def": 4, "hp": 12}, "value": 120, "rarity": "common", "shop": true},
	"leather_breeches": {"name": "Leather Breeches", "tab": "equipment", "slot": "legs", "stats": {"def": 3, "hp": 8}, "value": 90, "rarity": "common", "shop": true},
	"leather_boots": {"name": "Leather Boots", "tab": "equipment", "slot": "feet", "stats": {"def": 1, "speed": 2}, "value": 70, "rarity": "common", "shop": true},
	"leather_gloves": {"name": "Leather Gloves", "tab": "equipment", "slot": "gloves", "stats": {"def": 1, "atkSpeed": 2}, "value": 70, "rarity": "common", "shop": true},
	"traveler_cape": {"name": "Traveler's Cape", "tab": "equipment", "slot": "cape", "stats": {"def": 1, "hp": 15}, "value": 150, "rarity": "common", "shop": true},
	"iron_helm": {"name": "Iron Helm", "tab": "equipment", "slot": "head", "stats": {"def": 5, "hp": 20}, "value": 600, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_cuirass": {"name": "Iron Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 9, "hp": 30}, "value": 1100, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_greaves": {"name": "Iron Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 7, "hp": 20}, "value": 850, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_sabatons": {"name": "Iron Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 4, "speed": 3}, "value": 650, "rarity": "uncommon", "shop": true, "level": 4},
	"iron_gauntlets": {"name": "Iron Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"def": 4, "atk": 2}, "value": 650, "rarity": "uncommon", "shop": true, "level": 4},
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
	"grilled_trout": {"name": "Grilled Trout", "tab": "consumables", "value": 10, "desc": "Restores 50 HP.", "rarity": "common", "use": {"hp": 50}, "food": true},
	"trout_skewers": {"name": "Trout Skewers", "tab": "consumables", "value": 20, "desc": "Restores 85 HP.", "rarity": "common", "use": {"hp": 85}, "food": true},
	"maple_trout": {"name": "Maple-Smoked Trout", "tab": "consumables", "value": 32, "desc": "Restores 125 HP.", "rarity": "uncommon", "use": {"hp": 125}, "food": true},
	"anglers_stew": {"name": "Angler's Stew", "tab": "consumables", "value": 55, "desc": "Restores 175 HP.", "rarity": "uncommon", "use": {"hp": 175}, "food": true},
	"roast_carp": {"name": "Roast Gilded Carp", "tab": "consumables", "value": 95, "desc": "Restores 240 HP.", "rarity": "uncommon", "use": {"hp": 240}, "food": true},
	"kings_feast": {"name": "Sunken King's Feast", "tab": "consumables", "value": 260, "desc": "Restores 380 HP.", "rarity": "rare", "use": {"hp": 380}, "food": true},
	"elm_log": {"name": "Elm Log", "tab": "valuables", "value": 6, "desc": "Pale and even. Good for skewers.", "rarity": "common"},
	"maple_log": {"name": "Redmaple Log", "tab": "valuables", "value": 10, "desc": "Smokes sweet over a cookfire.", "rarity": "common"},
	"pine_log": {"name": "Duskpine Log", "tab": "valuables", "value": 15, "desc": "Sticky with resin and burns hot.", "rarity": "common"},
	"fiber": {"name": "Fiber", "tab": "valuables", "value": 1, "desc": "Tough strands of tall grass. Twist it into wraps with Alchemy.", "rarity": "common"},
	"herb_wrap": {"name": "Herbal Wrap", "tab": "consumables", "value": 8, "desc": "Restores 40 HP.", "rarity": "common", "use": {"hp": 40}},
	"health_potion": {"name": "Health Potion", "tab": "consumables", "value": 15, "desc": "Restores 60 HP.", "rarity": "common", "use": {"hp": 60}},
	"vigor_tonic": {"name": "Vigor Tonic", "tab": "consumables", "value": 15, "desc": "Restores 50 MP, SP or FP.", "rarity": "common", "use": {"res": 50}},
	"dye_ember": {"name": "Ember Dye", "tab": "cosmetics", "value": 500, "desc": "Recolors your outfit. Use again to remove.", "rarity": "rare", "dye": true},
	"dye_frost": {"name": "Frost Dye", "tab": "cosmetics", "value": 500, "desc": "Recolors your outfit. Use again to remove.", "rarity": "rare", "dye": true},
	"dye_midnight": {"name": "Midnight Dye", "tab": "cosmetics", "value": 500, "desc": "Recolors your outfit. Use again to remove.", "rarity": "rare", "dye": true},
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
	"sunbleached_charm": {"name": "Sun-Bleached Charm", "tab": "valuables", "value": 150, "desc": "SandGoblins trade these like secrets.", "rarity": "common"},
	"riddle_stone": {"name": "Riddle Stone", "tab": "valuables", "value": 900, "desc": "A question is carved on it. The answer is on the back.", "rarity": "uncommon"},
	"cracked_canopic": {"name": "Cracked Canopic Jar", "tab": "valuables", "value": 1400, "desc": "Empty. Probably best that way.", "rarity": "uncommon"},
	"lapis_scarab": {"name": "Lapis Scarab", "tab": "valuables", "value": 9000, "desc": "Blue as the only cloud in a week.", "rarity": "rare"},
	"sunsteel_helm": {"name": "Sunsteel Helm", "tab": "equipment", "slot": "head", "stats": {"def": 11, "hp": 55}, "value": 16000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_cuirass": {"name": "Sunsteel Cuirass", "tab": "equipment", "slot": "chest", "stats": {"def": 19, "hp": 85}, "value": 30000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_greaves": {"name": "Sunsteel Greaves", "tab": "equipment", "slot": "legs", "stats": {"def": 15, "hp": 60}, "value": 23000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_sabatons": {"name": "Sunsteel Sabatons", "tab": "equipment", "slot": "feet", "stats": {"def": 9, "speed": 4, "hp": 20}, "value": 17000, "rarity": "rare", "shop": "zahra", "level": 10},
	"sunsteel_gauntlets": {"name": "Sunsteel Gauntlets", "tab": "equipment", "slot": "gloves", "stats": {"def": 9, "atk": 6}, "value": 17000, "rarity": "rare", "shop": "zahra", "level": 10},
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
	"dynasty_khopesh": {"name": "Dynasty Khopesh", "tab": "equipment", "slot": "main", "stats": {"atk": 42, "def": 14, "heavy": 25}, "value": 180000, "rarity": "legendary", "desc": "Curved to hook a shield and everything behind it.", "weapon": "sword", "classes": ["fighter"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
	"horizon_bow": {"name": "Horizon Bow", "tab": "equipment", "slot": "main", "stats": {"atk": 42, "range": 20, "critDmg": 35}, "value": 180000, "rarity": "legendary", "desc": "Aim where the sky starts.", "weapon": "bow", "classes": ["ranger"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
	"scorpion_fang": {"name": "Scorpion Fang", "tab": "equipment", "slot": "main", "stats": {"atk": 34, "crit": 10, "backstab": 30}, "value": 180000, "rarity": "legendary", "desc": "Sold in pairs. Never found in pairs. Fits either hand.", "weapon": "daggers", "classes": ["thief"], "offhand": true, "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
	"sunken_scepter": {"name": "Sunken Scepter", "tab": "equipment", "slot": "main", "stats": {"atk": 46, "res": 90, "heavy": 20}, "value": 180000, "rarity": "legendary", "desc": "He ruled with it for a day and a half.", "weapon": "staff", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
	"ankh_wand": {"name": "Wand of Second Noon", "tab": "equipment", "slot": "main", "stats": {"atk": 40, "resRegen": 7, "atkSpeed": 15}, "value": 180000, "rarity": "legendary", "desc": "It is always a little too bright.", "weapon": "wand", "classes": ["magician"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
	"pharaoh_fists": {"name": "Pharaoh's Fists", "tab": "equipment", "slot": "main", "stats": {"atk": 40, "atkSpeed": 15, "lifesteal": 3}, "value": 180000, "rarity": "legendary", "desc": "Buried with him in case of visitors.", "weapon": "gloves", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
	"sandblaster": {"name": "The Sandblaster", "tab": "equipment", "slot": "off", "stats": {"atk": 23, "crit": 12, "heavy": 25}, "value": 180000, "rarity": "legendary", "desc": "Packed with desert. Plenty more where that came from.", "weapon": "pistol", "classes": ["pirate"], "hoard": "sandgoblin_chieftain", "tier": 2, "level": 10},
}

const MAX_PLUS := 10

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

static func stats_of(inst: Dictionary) -> Dictionary:
	var s: Dictionary = ALL[inst.id].get("stats", {}).duplicate()
	var p: int = inst.get("plus", 0)
	if p and s.has("atk"): s.atk = roundi(s.atk * (1 + 0.15 * p) + p)
	return s

## An item's description, naming your class's own resource.
static func describe(id: String) -> String: return ALL[id].get("desc", "").replace("MP, SP or FP", Classes.ALL[Game.p.cls].resource if Game.p.has("cls") else "MP, SP or FP")

static func title(inst: Dictionary) -> String:
	return ALL[inst.id].name + (" +%d" % inst.plus if inst.get("plus", 0) else "")

## The boss chest weapon for this class. If two kinds fit, you get the one you don't own yet, then the kind you're holding.
static func hoard_weapon(cls: String, holding: String, boss := "goblin_chieftain") -> String:
	var fits := ALL.keys().filter(func(k): return ALL[k].get("hoard", "") == boss and ALL[k].classes.has(cls))
	fits.sort_custom(func(a, b): return ALL[a].weapon == holding and ALL[b].weapon != holding)
	for k in fits: if Game.p.has("bag") and not Hero.owns(k): return k
	return fits[0]

## True if the blacksmith on this map stocks it. "shop" is true for Brannoc, or another smith's id.
static func sold_here(id: String) -> bool:
	var by: Variant = ALL[id].get("shop", false)
	return by == WorldMap.SMITH_ID if by is String else by and WorldMap.SMITH_ID in ["", "brannoc"]

static func color(id: String) -> Color:
	return Color(RARITY[ALL[id].rarity])

static func sell_price(inst: Dictionary) -> int:
	var d: Dictionary = ALL[inst.id]
	return maxi(1, floori(d.value * (0.4 if d.get("shop", false) else 1.0) * (1 + inst.get("plus", 0) * 0.3)))
