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
	"flintlock": {"name": "Old Flintlock", "tab": "equipment", "slot": "main", "stats": {"atk": 6, "crit": 2}, "value": 20, "rarity": "common", "weapon": "pistol", "classes": ["pirate"]},
	"wooden_shield": {"name": "Wooden Shield", "tab": "equipment", "slot": "off", "stats": {"def": 4}, "value": 15, "rarity": "common", "classes": ["fighter"]},
	"leather_quiver": {"name": "Leather Quiver", "tab": "equipment", "slot": "off", "stats": {"atk": 1, "crit": 2}, "value": 15, "rarity": "common", "classes": ["ranger"]},
	"worn_tome": {"name": "Worn Tome", "tab": "equipment", "slot": "off", "stats": {"res": 15}, "value": 15, "rarity": "common", "classes": ["magician"]},
	"lucky_compass": {"name": "Lucky Compass", "tab": "equipment", "slot": "off", "stats": {"coin": 5}, "value": 15, "rarity": "common", "classes": ["pirate"]},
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
	"oak_log": {"name": "Oak Log", "tab": "valuables", "value": 3, "desc": "Used to upgrade weapons.", "rarity": "common"},
	"copper_ore": {"name": "Copper Ore", "tab": "valuables", "value": 4, "desc": "Used to upgrade weapons.", "rarity": "common"},
	"sageleaf": {"name": "Sageleaf", "tab": "valuables", "value": 3, "desc": "Brew it into potions from Life Skills.", "rarity": "common"},
	"lake_trout": {"name": "Lake Trout", "tab": "consumables", "value": 4, "desc": "Restores 25 HP.", "rarity": "common", "use": {"hp": 25}},
	"health_potion": {"name": "Health Potion", "tab": "consumables", "value": 15, "desc": "Restores 60 HP.", "rarity": "common", "use": {"hp": 60}},
	"vigor_tonic": {"name": "Vigor Tonic", "tab": "consumables", "value": 15, "desc": "Restores 50 MP, SP or FP.", "rarity": "common", "use": {"res": 50}},
	"dye_ember": {"name": "Ember Dye", "tab": "cosmetics", "value": 500, "desc": "Recolors your outfit. Use again to remove.", "rarity": "rare", "dye": true},
	"dye_frost": {"name": "Frost Dye", "tab": "cosmetics", "value": 500, "desc": "Recolors your outfit. Use again to remove.", "rarity": "rare", "dye": true},
	"dye_midnight": {"name": "Midnight Dye", "tab": "cosmetics", "value": 500, "desc": "Recolors your outfit. Use again to remove.", "rarity": "rare", "dye": true},
	"worn_idol": {"name": "Worn Idol", "tab": "valuables", "value": 120, "desc": "Somebody buried this on purpose.", "rarity": "uncommon"},
	"jeweled_brooch": {"name": "Jeweled Brooch", "tab": "valuables", "value": 1500, "desc": "The pin is bent. The rubies are not.", "rarity": "rare"},
	"pearl_drops": {"name": "Pearl Drops", "tab": "equipment", "slot": "ears", "stats": {"hp": 25, "crit": 3, "coin": 5}, "value": 900, "rarity": "rare", "desc": "Still packed with dirt. Still lovely."},
	"buried_signet": {"name": "Buried Signet", "tab": "equipment", "slot": "ring", "stats": {"atk": 4, "def": 4, "hp": 20}, "value": 1200, "rarity": "rare", "desc": "The crest has worn smooth."},
}

const MAX_PLUS := 10

## What going from +n to +(n + 1) costs.
static func upgrade_cost(n: int) -> Dictionary:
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

static func title(inst: Dictionary) -> String:
	return ALL[inst.id].name + (" +%d" % inst.plus if inst.get("plus", 0) else "")

static func color(id: String) -> Color:
	return Color(RARITY[ALL[id].rarity])

static func sell_price(inst: Dictionary) -> int:
	var d: Dictionary = ALL[inst.id]
	return maxi(1, floori(d.value * (0.4 if d.get("shop", false) else 1.0) * (1 + inst.get("plus", 0) * 0.3)))
