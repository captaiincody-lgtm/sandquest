class_name Life
## Life skills. "anim" is the tool animation in the player's tools.png sheets.

const ALL := {
	"lumberjacking": {"name": "Lumberjacking", "verb": "Chop", "node": "Oak Tree", "item": "oak_log", "time": 1.8, "exp": 10, "respawn": 9, "anim": "chop", "sfx": "chop", "where": "Oakwhisper Grove, southwest", "chips": ["#a9713f", "#e0a94e"]},
	"mining": {"name": "Mining", "verb": "Mine", "node": "Copper Vein", "item": "copper_ore", "time": 2.0, "exp": 12, "respawn": 10, "anim": "mine", "sfx": "mine", "where": "Old Quarry, southeast", "chips": ["#9a938f", "#e08a4c"]},
	"fishing": {"name": "Fishing", "verb": "Fish", "node": "Fishing Spot", "item": "lake_trout", "time": 2.8, "exp": 14, "respawn": 8, "anim": "fish", "sfx": "splash", "where": "Mirror Lake, south", "chips": ["#bfe6f0", "#ffffff"]},
	"foraging": {"name": "Foraging", "verb": "Pick", "node": "Sageleaf Bush", "item": "sageleaf", "time": 1.4, "exp": 9, "respawn": 8, "anim": "forage", "sfx": "pick", "where": "Sageleaf Glade, northeast", "chips": ["#7fd08a", "#d9b3ff"]},
	"digging": {"name": "Digging", "verb": "Dig", "node": "Disturbed Earth", "time": 2.4, "exp": 20, "anim": "dig", "sfx": "dig", "where": "Anywhere. Look for cracked mounds of earth", "chips": ["#7d5638", "#93694a"]},
	"alchemy": {"name": "Alchemy", "icon": "health_potion"},
}

## Dig spots: how many exist at once, and how long before a dug one turns up somewhere else.
const DIG_SPOTS := 24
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
]

static func need(lv: int) -> int: return roundi(40.0 * pow(lv, 1.5))
static func speed(lv: int) -> float: return 1.0 + (lv - 1) * 0.03
## Chance of a double harvest, or of an extra item in a dug-up chest.
static func double(lv: int) -> float: return minf(0.6, (lv - 1) * 0.02)
