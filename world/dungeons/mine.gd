extends RefCounted
## Glimmerdeep Mine, where the goblins used to live. Nothing to beat and nobody in charge: just ore, and a few things that bite.
##
##  CRYSTAL GROTTO --- SILVER DEEP --- OLD GOBLIN DIG
##                         |
##      TIN DRIFT --- COPPER HALL --- IRON VAULT
##                         |
##                        ADIT
const KIND := "mine"
const NAME := "Glimmerdeep Mine"
const SUB := "Mining, from copper to crystal"
const START := Vector2(0.5, 58)
const FACE := PI
const PAR := 1e9
const TIPS := []
const CAVE := {
	"id": "mine", "look": "mine", "square": false, "floor": 1.0, "hall": 2.7, "buried": true,
	"box": Rect2(-62, -34, 124, 112), "tiles": ["cave", "caverock"], "hill": ["forest", "rock"], "fog": "#141628", "glow": "#c4d0f0", "ambient": "#8a94c4",
	"rooms": [[0, 62, 8, 6, 1], [0, 38, 13, 9, 1], [-35, 34, 11, 7, 3], [35, 31, 12, 8, 2], [0, 2, 14, 10, 4], [-34, -8, 11, 9, 6], [34, -6, 11, 7, 5]],
	"halls": [[[0, 62], [0, 38], 1.0, 1.0], [[-8, 37], [-29, 34], 1.0, 3.0], [[8, 36], [28, 32], 1.0, 2.0], [[0, 30], [0, 11], 1.0, 4.0], [[-9, 0], [-28, -7], 4.0, 6.0], [[9, 0], [28, -5], 4.0, 5.0]],
}
const ROOMS := [["The Adit", 0, 62, 9], ["Copper Hall", 0, 38, 14], ["Tin Drift", -35, 34, 12], ["Iron Vault", 35, 31, 13], ["Silver Deep", 0, 2, 15], ["Crystal Grotto", -34, -8, 12], ["Old Goblin Dig", 34, -6, 12]]
const GATHER := [
	{"kind": "mining", "x": 0, "z": 38, "r": 11, "count": 8}, {"kind": "tin", "x": -35, "z": 34, "r": 9.5, "count": 7}, {"kind": "iron", "x": 35, "z": 31, "r": 10.5, "count": 8},
	{"kind": "silver", "x": 0, "z": 2, "r": 12.5, "count": 8}, {"kind": "geode", "x": -34, "z": -8, "r": 9.5, "count": 6}, {"kind": "iron", "x": 34, "z": -6, "r": 9.5, "count": 3}, {"kind": "silver", "x": 34, "z": -6, "r": 9.5, "count": 3},
]
const SPAWNS := [
	{"mob": "giant_rat", "x": -35, "z": 34, "r": 7, "count": 3, "respawn": 45, "clear": 20}, {"mob": "giant_rat", "x": 35, "z": 31, "r": 8, "count": 3, "respawn": 45, "clear": 20},
	{"mob": "goblin_rogue", "x": 34, "z": -6, "r": 7, "count": 2, "respawn": 60, "clear": 20}, {"mob": "goblin_warrior", "x": 34, "z": -6, "r": 7, "count": 2, "respawn": 60, "clear": 20},
]
const MOBS := []
const HORNS := {}
const PITS := []
const PILLARS := []
const GADGETS := [{"kind": "exit", "x": -4.6, "z": 66.6, "turn": 2.5}]
const CHESTS := [{"id": "c_mine_dig", "x": 41, "z": -11, "loot": ["echo_studs", "health_potion", "health_potion"], "coins": 500}]
const HOARDS := []
const GOALS := []

static func keep_off(_x: float, _z: float) -> bool: return false
static func raw_height(x: float, z: float) -> float: return 22.0 + WorldMap.noise(x * 0.1, z * 0.1) * 3.0
static func pick_tile(_x: float, _z: float) -> String: return "rock"
