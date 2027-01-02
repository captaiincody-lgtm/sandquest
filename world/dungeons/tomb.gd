extends RefCounted
## Tomb of the Sunken King, inside. The way winds east, back west and up, and a lift carries you to the summit.
##
##   EMBALMERS =flames= HALL OF SIGNS ==|== SAND PIT ==== GUARDS' VAULT        SUMMIT (off to the northeast)
##       |                                    |                |
##   ANTECHAMBER                             camp        LONG GALLERY (walkways over a pit)
##                    KING'S REST == SUN COURT == lift         |
##                         |                              TREASURY
##                     boulders                                |
##                    VIZIER'S ROOM ======== CRYPT ============+
const NAME := "Tomb of the Sunken King"
const SUB := "Sand Goblins, and their Warlord"
const START := Vector2(-75, 21)
const FACE := PI
const KIND := "dungeon"
const LEVELS := [10, 13, 16, 19, 22]
const BASE := 12
const INK := ["#2a1030", "#d98a2c", "#fff0a0"]
const PAR := 900.0
const BOX := "tomb_box"
const BLURB := "Built to keep one king in and everybody else out. The Sand Goblins moved in anyway and kept the traps running."
const TIPS := ["The walls tell you which plates to step on, and in what order", "A glowing idol shields whoever it's looking at. Break the idol", "Flames rest between breaths. So should you", "The Warlord drinks at half health. The summit wakes up when he does"]

const CAVE := {
	"id": "tomb", "look": "tomb", "square": true, "floor": 1.0, "hall": 2.7,
	"box": Rect2(-92, -64, 158, 128), "tiles": ["tombfloor", "tombwall"], "hill": ["paving", "sandstone"], "fog": "#241509", "glow": "#e0c8a8", "ambient": "#a88a68",
	"rooms": [[-76, 0, 7, 6, 1], [-76, -36, 9, 6, 3], [-34, -36, 13, 8, 5], [6, -36, 12, 7, 5], [6, -54, 4, 5, 5], [48, -36, 11, 7, 7], [48, 4, 9, 8, 7, 19], [48, 44, 11, 6, 7], [10, 44, 13, 7, 7], [-32, 44, 12, 7, 9],
		[-36.6, 24.5, 2.4, 5, 11.1], [-27.4, 17.5, 2.4, 5, 13.1], [-32, 2, 9, 6, 15], [6, 2, 13, 8, 15, 12], [30, 2, 6, 6, 15], [-76, 21, 5.5, 5.4, 1]],
	"halls": [[[-76, 15.5], [-76, 7], 1.0, 1.0], [[-76, -7], [-76, -27], 1.0, 3.0], [[-67, -36], [-47, -36], 3.0, 5.0], [[-21, -36], [-6, -36], 5.0, 5.0], [[6, -48], [6, -50], 5.0, 5.0], [[18, -36], [37, -36], 5.0, 7.0], [[48, -25], [48, -15], 7.0, 7.0], [[48, 23], [48, 33], 7.0, 7.0],
		[[37, 44], [23, 44], 7.0, 7.0], [[-3, 44], [-20, 44], 7.0, 9.0], [[-32, 32], [-32, 11], 9.0, 15.0], [[-23, 2], [-7, 2], 15.0, 15.0], [[19, 2], [24, 2], 15.0, 15.0]],
	"shelves": [[-45, -46.5, 2, 2.5, 7.4], [-45, -42.2, 2, 1.8, 7.4, 5.0, "z"], [-23, -46.5, 2, 2.5, 7.4], [-23, -42.2, 2, 1.8, 7.4, 5.0, "z"],
		[41.0, -4, 2.2, 6, 7], [48, 0, 9.2, 1.6, 7], [55.0, 8, 2.2, 9.5, 7], [48, 4, 10, 13, 0.5]],
}
const PITS := [[48, 4, 10, 13]]
## Solid ground crossing a pit, so nobody counts as having fallen while on it. Same numbers as PITS.
const WALKWAYS := [[41.0, -4, 2.2, 6], [48, 0, 9.2, 1.6], [55.0, 8, 2.2, 9.5]]
const ROOMS := [["The Porch", -76, 21, 7], ["Antechamber", -76, 0, 9], ["Embalmers' Room", -76, -36, 12], ["Hall of Signs", -34, -36, 17], ["The Sand Pit", 6, -36, 15], ["A Quiet Shrine", 6, -54, 6], ["Guards' Vault", 48, -36, 14], ["The Long Gallery", 48, 4, 20], ["Treasury", 48, 44, 14], ["The Crypt", 10, 44, 16], ["The Vizier's Room", -32, 44, 15], ["The Rolling Stair", -32, 22, 10], ["King's Rest", -32, 2, 12], ["The Sun Court", 6, 2, 16], ["The Lift", 30, 2, 8], ["The Sunken Crown", 104, -104, 24]]

const SKY := {"haze": "#f2d9ae", "zenith": "#58a8dc", "far": "#e3b98a", "near": "#cf9a6c", "clouds": 0.25, "ramp": 0.6, "depth": 1.2, "sun": "#ffeedd", "ambient": "#d6d8ea"}
const TOP := Vector2(104, -104)
const SUMMIT := 48.0

const MOBS := [
	["ante", "sandgoblin_tank", -76, -1, {"face": 0.0}], ["ante", "sandgoblin_rogue", -80, 1, {"face": 0.6}], ["ante", "sandgoblin_mage", -72, -4, {"face": 0.0}], ["ante", "sandgoblin_ranger", -80.6, -5, {"face": 0.5}],
	["embalm", "sandgoblin_mage", -80, -41, {"face": 0.0}], ["embalm", "sandgoblin_mage", -71, -41, {"face": 0.0}], ["embalm", "sandgoblin_tank", -76, -37, {"face": 0.0}], ["embalm", "sandgoblin_rogue", -82, -33, {"walk": [[-82, -33], [-70, -33]]}], ["embalm", "sandgoblin_ranger", -69.5, -31, {"face": -1.57}],
	["signs", "sandgoblin_ranger", -45, -47, {"face": 0.4}], ["signs", "sandgoblin_ranger", -23, -47, {"face": -0.4}], ["signs", "sandgoblin_rogue", -34, -40, {"walk": [[-34, -46], [-34, -26]]}], ["signs", "sandgoblin_rogue", -30, -32, {"face": -1.57}], ["signs", "sandgoblin_tank", -28, -37, {"face": -1.57}], ["signs", "sandgoblin_mage", -24, -30, {"face": -1.57}], ["signs", "sandgoblin_tank", -34, -31, {"face": -1.57}],
	["pit", "sand_worm", 2, -40, {}], ["pit", "sand_worm", 10, -32, {}], ["pit", "sand_worm", 12, -42, {}], ["pit", "golden_beetle", 14, -28, {}], ["pit", "golden_beetle", 15, -44, {}],
	["vault", "sandgoblin_tank", 53, -36, {"face": -1.57, "elite": "Sergeant Amon", "key": "key_vault"}], ["vault", "sandgoblin_mage", 56, -42, {"face": -1.57}], ["vault", "sandgoblin_mage", 56, -30, {"face": -1.57}], ["vault", "sandgoblin_ranger", 50, -44, {"face": -1.57}], ["vault", "sandgoblin_ranger", 50, -28, {"face": -1.57}], ["vault", "sandgoblin_rogue", 44, -40, {}],
	["gallery", "sandgoblin_rogue", 48, 0, {"face": -1.57}], ["gallery", "sandgoblin_tank", 54.4, 6, {"face": 3.1}], ["gallery", "sandgoblin_ranger", 45, 20, {"face": 3.1}], ["gallery", "sandgoblin_ranger", 51, 20, {"face": 3.1}], ["gallery", "sandgoblin_mage", 48, 21, {"face": 3.1}],
	["treasury", "golden_beetle", 42, 40, {}], ["treasury", "golden_beetle", 54, 40, {}], ["treasury", "golden_beetle", 42, 50, {}], ["treasury", "golden_beetle", 54, 50, {}], ["treasury", "sandgoblin_rogue", 48, 50, {"face": 3.1}], ["treasury", "sandgoblin_rogue", 51, 45, {"face": 3.1}], ["treasury", "golden_beetle", 48, 47, {}],
	["vizier", "sandgoblin_mage", -38, 44, {"face": 1.57, "elite": "Vizier Khet", "key": "key_idol", "idols": ["idol_n", "idol_s"]}], ["vizier", "sandgoblin_tank", -31, 40, {"face": 1.57}], ["vizier", "sandgoblin_tank", -31, 48, {"face": 1.57}], ["vizier", "sandgoblin_rogue", -27, 36, {}], ["vizier", "sandgoblin_rogue", -27, 52, {}], ["vizier", "sandgoblin_ranger", -41, 38, {"face": 1.57}],
	["rest", "sandgoblin_rogue", -34, 4, {"face": 0.0}], ["rest", "sandgoblin_ranger", -29, -3, {"face": 0.0}], ["rest", "sandgoblin_tank", -26, 4, {"face": -1.0}],
	["court", "sandgoblin_tank", 4, -2, {"face": -1.57}], ["court", "sandgoblin_tank", 4, 6, {"face": -1.57}], ["court", "sandgoblin_mage", 13, -6, {"face": -1.57}], ["court", "sandgoblin_mage", 13, 10, {"face": -1.57}], ["court", "sandgoblin_ranger", 16, 2, {"face": -1.57}], ["court", "sandgoblin_ranger", 10, 12, {"face": -1.57}], ["court", "sandgoblin_rogue", 0, -7, {}], ["court", "sandgoblin_rogue", 0, 11, {}],
	["summit", "vulture", 94, -100, {}], ["summit", "vulture", 114, -100, {}], ["summit", "sandgoblin_ranger", 96, -114, {"face": 0.0}], ["summit", "sandgoblin_ranger", 112, -114, {"face": 0.0}],
	["summit", "sandgoblin_chieftain", 104, -112, {"face": 0.0, "boss": true, "idols": ["idol_w", "idol_e"], "once_it": "rage"}],
]
const HORNS := {}

const GADGETS := [
	{"kind": "exit", "x": -79.4, "z": 23.6, "turn": 2.2},
	{"kind": "camp", "id": "camp_door", "x": -72.4, "z": 24.4},
	{"kind": "mural", "x": -76, "z": -44.7, "turn": 0.0, "of": "rite"},
	{"kind": "jet", "x": -61, "z": -38.7, "turn": 0.0, "reach": 5.4, "beat": [3.0, 1.3, 0.0]},
	{"kind": "jet", "x": -57, "z": -33.3, "turn": PI, "reach": 5.4, "beat": [3.0, 1.3, 1.0]},
	{"kind": "jet", "x": -53, "z": -38.7, "turn": 0.0, "reach": 5.4, "beat": [3.0, 1.3, 2.0]},
	{"kind": "rite", "id": "rite", "plates": [[-41, -41], [-27, -41], [-41, -29], [-27, -29]], "wrong": [["sandgoblin_rogue", -34, -28], ["sandgoblin_rogue", -34, -44]]},
	{"kind": "gate", "id": "g_rite", "x": -19.4, "z": -36, "turn": PI / 2, "wide": 3.0, "open": ["rite"], "say": "Four plates, one order. The embalmers wrote it on their wall"},
	{"kind": "camp", "id": "camp_shrine", "x": 4.4, "z": -55},
	{"kind": "kegs", "at": [[41, -30], [43, -43], [52.6, -40.6], [44, 47], [52, 42]]},
	{"kind": "gate", "id": "g_vault", "x": 48, "z": -23.6, "turn": 0.0, "wide": 3.0, "open": ["key_vault"], "say": "Locked. The sergeant wears the key"},
	{"kind": "jet", "x": 39.4, "z": -4, "turn": PI / 2, "reach": 5.0, "beat": [3.2, 1.2, 0.0]},
	{"kind": "jet", "x": 48, "z": -3, "turn": 0.0, "reach": 5.6, "beat": [3.2, 1.2, 1.2]},
	{"kind": "jet", "x": 56.6, "z": 5, "turn": -PI / 2, "reach": 5.0, "beat": [3.2, 1.2, 0.0]},
	{"kind": "jet", "x": 56.6, "z": 12, "turn": -PI / 2, "reach": 5.0, "beat": [3.2, 1.2, 1.6]},
	{"kind": "steps", "at": [[45.6, -5.2], [47.5, -5.2], [49.4, -5.2], [51.3, -5.2], [51.3, -7.1], [49.4, -7.1], [47.2, -9.0]], "from": 0.5, "to": 7.0},
	{"kind": "steps", "at": [[42, 14.4], [42, 12.5], [42, 10.6], [42, 8.7], [42, 6.8], [42, 4.9], [42, 2.1]], "from": 0.5, "to": 7.0},
	{"kind": "lever", "id": "lever_sun", "x": 56, "z": 53, "turn": -2.36, "say": "Turn the sun disc"},
	{"kind": "gate", "id": "g_sun", "x": 35.6, "z": 44, "turn": PI / 2, "wide": 3.0, "open": ["lever_sun"], "shut": ["crypt"], "say": "A sun disc in the treasury turns this door"},
	{"kind": "ambush", "id": "crypt", "x": 10, "z": 44, "r": 7, "gates": ["g_sun", "g_crypt"], "waves": [[["sandgoblin_rogue", 1, 36], ["sandgoblin_rogue", 1, 52], ["sandgoblin_tank", 10, 34]], [["sandgoblin_mage", 19, 36], ["sandgoblin_mage", 19, 52], ["sandgoblin_tank", 0, 44]], [["sandgoblin_ranger", 1, 36], ["sandgoblin_ranger", 1, 52], ["sandgoblin_tank", 19, 44], ["sandgoblin_rogue", 10, 53], ["sandgoblin_mage", 10, 34]]]},
	{"kind": "gate", "id": "g_crypt", "x": -4.4, "z": 44, "turn": PI / 2, "wide": 3.0, "open": ["crypt"], "shut": ["crypt"], "say": "Nobody leaves the crypt early"},
	{"kind": "idol", "id": "idol_n", "x": -39, "z": 34.4, "turn": 0.8},
	{"kind": "idol", "id": "idol_s", "x": -25, "z": 53.6, "turn": -2.4},
	{"kind": "gate", "id": "g_idol", "x": -32, "z": 30.6, "turn": 0.0, "wide": 3.0, "open": ["key_idol"], "say": "Locked. The vizier keeps this key close"},
	{"kind": "boulder", "from": [-32, 12], "to": [-32, 31], "every": 4.2, "size": 1.6, "speed": 8.5},
	{"kind": "camp", "id": "camp_rest", "x": -38.4, "z": -4},
	{"kind": "gate", "id": "g_court", "x": 21.4, "z": 2, "turn": PI / 2, "wide": 3.0, "open": ["clear_court"], "say": "It opens when the Sun Court falls quiet"},
	{"kind": "lift", "id": "lift_up", "x": 30, "z": 2, "to": [104, -88], "face": PI, "say": "Ride the lift to the summit"},
	{"kind": "lift", "id": "lift_down", "x": 104, "z": -86, "to": [27, 2], "face": -PI / 2, "say": "Ride the lift down"},
	{"kind": "camp", "id": "camp_summit", "x": 110, "z": -87},
	{"kind": "idol", "id": "idol_w", "x": 88, "z": -110, "turn": 1.2, "when": "rage"},
	{"kind": "idol", "id": "idol_e", "x": 120, "z": -110, "turn": -1.2, "when": "rage"},
	{"kind": "jet", "x": 84.6, "z": -118, "turn": PI / 2, "reach": 15.0, "beat": [5.0, 1.8, 0.0], "when": "rage"},
	{"kind": "jet", "x": 123.4, "z": -110, "turn": -PI / 2, "reach": 15.0, "beat": [5.0, 1.8, 1.2], "when": "rage"},
	{"kind": "jet", "x": 84.6, "z": -101, "turn": PI / 2, "reach": 15.0, "beat": [5.0, 1.8, 2.5], "when": "rage"},
	{"kind": "jet", "x": 123.4, "z": -94, "turn": -PI / 2, "reach": 15.0, "beat": [5.0, 1.8, 3.7], "when": "rage"},
	{"kind": "exit", "x": 98, "z": -86, "turn": PI, "when": "done"},
]
const PILLARS := []
const CHESTS := [
	{"id": "c_tomb_south", "x": 56, "z": 37, "loot": ["kings_scarab", "greater_potion", "greater_tonic"], "coins": 8000},
	{"id": "c_tomb_guard", "x": 8.8, "z": -56.6, "loot": ["sunken_signet", "greater_potion", "greater_potion"], "coins": 12000},
]
const HOARDS := [{"boss": "sandgoblin_chieftain", "x": 104, "z": -104, "turn": 0.0, "title": "the Warlord's hoard", "sub": "The Sunken King's treasure rises from the stones"}]
const GOALS := [["rite", "Read the embalmers' wall, then step on the four signs in order"], ["key_vault", "Cross the sand and take the sergeant's key"], ["lever_sun", "Cross the long gallery and turn the sun disc in the treasury"], ["crypt", "Survive the crypt"], ["key_idol", "Break the idols and take the vizier's key"], ["clear_court", "Climb the rolling stair and clear the Sun Court"], ["done", "Take the lift, and take the Warlord's crown"]]

static func keep_off(_x: float, _z: float) -> bool: return false
## The rock over the halls, the summit standing off to one side, and dunes between them.
static func raw_height(x: float, z: float) -> float:
	var crest := 1.0 - absf(2.0 * WorldMap.noise(x * 0.017 + 31, z * 0.03 + 7) - 1.0)
	var h := 1.0 + crest * crest * 7.0 + WorldMap.noise(x * 0.07 + 3, z * 0.07) * 0.8
	var out := maxf(maxf(-94.0 - x, x - 68.0), maxf(-66.0 - z, z - 66.0))
	h = maxf(h, 26.0 - maxf(0, floorf(out / 4.0)) * 3.5 if out > 0 else 26.0)
	var m := maxf(absf(x - TOP.x), absf(z - TOP.y))
	return maxf(h, SUMMIT - maxf(0, ceilf((m - 21.0) / 4.0)) * 3.5)
static func pick_tile(x: float, z: float) -> String:
	if WorldMap.height(x, z) < 12.0: return "dune"
	return "sandstone" if WorldMap.slope(x, z) > 0.95 else "paving"

# Paint left by the patrol. Keep the plate puzzle in the Hall of Signs clear.
# x, z, sign (standard, eye, fang), yaw, stroke scale
const PATROL_MARKS := [
	[-79,3,0,-.3,.21],[-73,-3,1,.2,.18],[-80,-39,1,.4,.23],[-70,-34,2,.9,.15],
	[45,-39,0,-1.4,.24],[52,-33,0,-1.7,.21],[49,40,2,-.2,.18],
	[-35,43,1,1.6,.31],[-30,48,1,1.2,.17],[-29,5,2,2.4,.15],[3,2,0,-1.6,.28]]
