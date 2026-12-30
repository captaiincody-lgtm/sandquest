class_name Life
## Life skills. "anim" is the tool animation in the player's tools.png sheets.

const ALL := {
	"lumberjacking": {"name": "Lumberjacking", "verb": "Chop", "node": "Oak Tree", "item": "oak_log", "time": 1.8, "exp": 10, "respawn": 9, "anim": "chop", "sfx": "chop", "where": "Oakwhisper Grove, southwest", "chips": ["#a9713f", "#e0a94e"], "leaves": ["#a9b84a", "#d8c84f"]},
	"mining": {"name": "Mining", "verb": "Mine", "node": "Copper Vein", "item": "copper_ore", "time": 2.0, "exp": 12, "respawn": 10, "anim": "mine", "sfx": "mine", "where": "Old Quarry, southeast", "chips": ["#9a938f", "#e08a4c"]},
	"fishing": {"name": "Fishing", "verb": "Fish", "node": "Fishing Spot", "item": "lake_trout", "time": 2.8, "exp": 14, "respawn": 8, "anim": "fish", "sfx": "splash", "where": "Mirror Lake, south", "chips": ["#bfe6f0", "#ffffff"]},
	"foraging": {"name": "Foraging", "verb": "Pick", "node": "Sageleaf Bush", "item": "sageleaf", "time": 1.4, "exp": 9, "respawn": 8, "anim": "forage", "sfx": "pick", "where": "Sageleaf Glade, northeast", "chips": ["#7fd08a", "#d9b3ff"]},
	"digging": {"name": "Digging", "verb": "Dig", "node": "Disturbed Earth", "time": 2.4, "exp": 20, "anim": "dig", "sfx": "dig", "where": "Anywhere. Look for cracked mounds of earth", "chips": ["#7d5638", "#93694a"]},
	"alchemy": {"name": "Alchemy", "icon": "health_potion", "verb": "Brew"},
	"cooking": {"name": "Cooking", "verb": "Cook"},
}

## Everything you can work on. The first tier is made from the table above. The rest need a skill level ("need").
static var NODES := _nodes()
## Harder nodes, easiest first. "look" is the tree mesh.
const TIER_2 := {
	"elm": {"skill": "lumberjacking", "node": "Elm", "item": "elm_log", "need": 3, "time": 2.0, "exp": 14, "respawn": 40, "look": "leaf", "where": "Meadows and hills, the Hearthlands", "chips": ["#8a6a44", "#c9a870"], "leaves": ["#5f9a47", "#86c261"]},
	"redmaple": {"skill": "lumberjacking", "node": "Redmaple", "item": "maple_log", "need": 5, "time": 2.2, "exp": 18, "respawn": 45, "look": "deadleaf", "where": "Wherever the leaves are red, the Hearthlands", "chips": ["#8a4a34", "#d08a5c"], "leaves": ["#c8562f", "#e88a3c"]},
	"duskpine": {"skill": "lumberjacking", "node": "Duskpine", "item": "pine_log", "need": 7, "time": 2.4, "exp": 22, "respawn": 50, "look": "pine", "where": "Duskwood and the high forest, north", "chips": ["#6a4a38", "#b0805a"], "leaves": ["#2f6a4a", "#4f8a5c"]},
	"ironpalm": {"skill": "lumberjacking", "node": "Ironpalm", "item": "ironpalm_log", "need": 10, "time": 2.4, "exp": 26, "respawn": 12, "where": "Mirage Oasis, the Sunscar", "chips": ["#9a6a44", "#e8b06a"], "leaves": ["#4f9448", "#95cf6a"]},
	"sunsteel": {"skill": "mining", "node": "Sunsteel Vein", "item": "sunsteel_ore", "need": 10, "time": 2.7, "exp": 31, "respawn": 13, "where": "Sunsteel Cut, the Sunscar", "chips": ["#9a7a5c", "#ffe08a"], "dot": "#ffe08a"},
	"gilded_carp": {"skill": "fishing", "node": "Gilded Carp", "item": "gilded_carp", "need": 10, "time": 3.6, "exp": 36, "respawn": 11, "where": "Mirage Oasis, the Sunscar", "chips": ["#bfe6f0", "#ffe08a"]},
	"sunbloom": {"skill": "foraging", "node": "Sunbloom", "item": "sunbloom", "need": 10, "time": 1.9, "exp": 23, "respawn": 11, "where": "Thirsting Gardens, the Sunscar", "chips": ["#ffb64a", "#ff7a4a"], "dot": "#ffb64a"},
	"buried_cache": {"skill": "digging", "node": "Buried Cache", "need": 10, "time": 3.0, "exp": 50, "where": "Anywhere in the Sunscar. Look for half-buried urns", "chips": ["#d58f5c", "#e8c88a"], "coins": [1800, 4200], "loot": [
		["sunsteel_ore", 20, 2, 4], ["ironpalm_log", 20, 2, 4], ["sunbloom", 16, 2, 4], ["greater_potion", 14, 1, 2], ["greater_tonic", 10, 1, 2],
		["cracked_canopic", 12, 1, 1], ["lapis_scarab", 3, 1, 1], ["sunken_signet", 1.2, 1, 1], ["wormglass_studs", 1.2, 1, 1], ["dye_ember", 0.7, 1, 1], ["dye_frost", 0.7, 1, 1], ["dye_midnight", 0.7, 1, 1]]},
}

static func _nodes() -> Dictionary:
	var out := {}
	for k in ALL:
		if not ALL[k].has("node"): continue # brewing and cooking happen in the menu
		out[k] = ALL[k].duplicate()
		out[k].skill = k
		out[k].need = 1
	out.digging.coins = DIG_COINS
	out.digging.loot = DIG_LOOT
	out.merge(TIER_2)
	return out

static func allowed(kind: String) -> bool:
	var n: Dictionary = NODES[kind]
	if Game.p.life[n.skill].lv >= n.need: return true
	Sfx.play("deny")
	Game.toast.emit("Needs %s %d" % [ALL[n.skill].name, n.need])
	return false

static func prompt(kind: String) -> String:
	var n: Dictionary = NODES[kind]
	return "%s: %s" % [ALL[n.skill].verb, n.node] if Game.p.life[n.skill].lv >= n.need else "%s (needs %s %d)" % [n.node, ALL[n.skill].name, n.need]

## The next harder node you haven't reached the level for, or the hardest if you've reached them all.
static func next_tier(skill: String, lv := 1) -> Dictionary:
	var best := {}
	for k in TIER_2:
		if TIER_2[k].skill != skill: continue
		best = TIER_2[k]
		if best.need > lv: break
	return best

## How long before a dug spot turns up somewhere else. How many exist is set per map.
const DIG_RESPAWN := [45.0, 90.0]
## Every buried chest has coins plus 2 picks from this list. [item, weight, min, max]
const DIG_COINS := [20, 55]
const DIG_LOOT := [
	["copper_ore", 20, 2, 4], ["oak_log", 20, 2, 4], ["sageleaf", 16, 2, 4], ["health_potion", 14, 1, 2], ["vigor_tonic", 10, 1, 2],
	["worn_idol", 12, 1, 1], ["jeweled_brooch", 3, 1, 1], ["pearl_drops", 1.6, 1, 1], ["buried_signet", 1.4, 1, 1],
	["dye_ember", 0.7, 1, 1], ["dye_frost", 0.7, 1, 1], ["dye_midnight", 0.6, 1, 1],
]

const RECIPES := [
	{"skill": "alchemy", "level": 1, "out": "health_potion", "exp": 6, "mats": {"sageleaf": 3}},
	{"skill": "alchemy", "level": 2, "out": "vigor_tonic", "exp": 9, "mats": {"sageleaf": 3, "slime_gel": 2}},
	{"skill": "alchemy", "level": 10, "out": "greater_potion", "exp": 18, "mats": {"sunbloom": 3}},
	{"skill": "alchemy", "level": 11, "out": "greater_tonic", "exp": 24, "mats": {"sunbloom": 3, "cactus_flesh": 2}},
	{"skill": "alchemy", "level": 1, "out": "herb_wrap", "exp": 4, "mats": {"fiber": 4, "sageleaf": 1}},
	{"skill": "cooking", "level": 1, "out": "grilled_trout", "exp": 8, "mats": {"lake_trout": 1, "oak_log": 1}},
	{"skill": "cooking", "level": 3, "out": "trout_skewers", "exp": 13, "mats": {"lake_trout": 2, "elm_log": 1}},
	{"skill": "cooking", "level": 5, "out": "maple_trout", "exp": 18, "mats": {"lake_trout": 2, "maple_log": 1}},
	{"skill": "cooking", "level": 7, "out": "anglers_stew", "exp": 25, "mats": {"lake_trout": 3, "pine_log": 1, "sageleaf": 2}},
	{"skill": "cooking", "level": 10, "out": "roast_carp", "exp": 34, "mats": {"gilded_carp": 1, "ironpalm_log": 1}},
	{"skill": "cooking", "level": 12, "out": "kings_feast", "exp": 48, "mats": {"gilded_carp": 2, "cactus_flesh": 2, "ironpalm_log": 1}},
]

static func need(lv: int) -> int: return roundi(40.0 * pow(lv, 1.5))
static func speed(lv: int) -> float: return 1.0 + (lv - 1) * 0.03
## Chance of a double harvest, or of an extra item in a dug-up chest.
static func double(lv: int) -> float: return minf(0.6, (lv - 1) * 0.02)
