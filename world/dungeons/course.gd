extends RefCounted
## The Trial of the Pyramid: an Agility course. Jump, dodge and climb from the front door to the vault, as often as you like.
## Everything's height is given outright, because most of it hangs over a drop. A plain running jump clears 4.4 m and climbs 1.5.
##
##                                                     VAULT
##                                                       |   boulders
##   STILL ROOM == THE COLLAPSE and the blades == WELL OF THE SUN
##       |
##   DRIFTING STONES
##       |
##   BREATHING HALL   (spikes and flames)
##       |
##   STEPPING STONES
##       |
##     PORCH
const KIND := "course"
const NAME := "Trial of the Pyramid"
const SUB := "An Agility course"
const START := Vector2(0, 69)
const FACE := PI
const LEVEL := 10
const PAR := 300.0
const CACHES := 8
const INK := ["#2a1030", "#d98a2c", "#fff0a0"]
const BLURB := "Jump, dodge and climb to the vault. There are no monsters."
const TIPS := ["A fall costs no health. Glowing plates at the bottom of each pit throw you back up to the start of the room", "Cracked slabs hold for less than a second", "Treasures sit off the main path. Higher Agility puts more in them"]
const CAVE := {
	"id": "course", "look": "course", "square": true, "floor": 20.0, "hall": 2.7, "buried": true,
	"box": Rect2(-18, -148, 116, 230), "tiles": ["tombfloor", "tombwall"], "hill": ["paving", "sandstone"], "fog": "#2c1a10", "glow": "#f0d8b0", "ambient": "#b89a78",
	"rooms": [[0, 70, 7, 6, 20, 7], [0, 38, 11, 10, 20, 18], [0, -2, 8, 7, 20, 14], [0, -44, 12, 11, 20, 20], [0, -78, 8, 7, 20, 8], [36, -78, 20, 11, 20, 8], [76, -78, 14, 22, 20, 14],
		[76, -99, 5, 6, 32.0, 5], [70.6, -110, 2.4, 5, 33.8, 2.0], [81.4, -117, 2.4, 5, 35.7, 2.0], [76, -134, 11, 9, 38, 9]],
	"halls": [[[0, 64], [0, 54], 20.0, 20.0], [[0, 21], [0, 10], 20.0, 20.0], [[0, -15], [0, -26], 20.0, 20.0], [[0, -62], [0, -72], 20.0, 20.0], [[7, -78], [18, -78], 20.0, 20.0], [[54, -78], [64, -78], 20.0, 20.0],
		[[76, -90], [76, -96], 32.0, 32.0], [[76, -103], [76, -126], 32.0, 38.0, 3.2]],
	"shelves": [[0, 38, 12, 14, 14.5], [0, -44, 13, 16, 14.5], [36, -78, 16, 9, 14.5], [76, -91.4, 3.5, 2.4, 32.0]],
}
const PITS := [[0, 38, 12, 14], [0, -44, 13, 16], [36, -78, 16, 9]]
const ROOMS := [["The Porch", 0, 70, 9], ["Stepping Stones", 0, 38, 19], ["Breathing Hall", 0, -2, 15], ["Drifting Stones", 0, -44, 21], ["A Still Room", 0, -78, 10], ["The Collapse", 36, -78, 20], ["Well of the Sun", 76, -78, 17], ["The Landing", 76, -99, 6], ["The Long Way Up", 76, -114, 12], ["The Vault", 76, -134, 12]]
const MOBS := []
const HORNS := {}
const PILLARS := []
const CHESTS := []
const HOARDS := []
const GOALS := []

const GADGETS := [
	{"kind": "exit", "x": -4.9, "z": 75, "turn": 2.35},
	{"kind": "camp", "id": "camp_door", "x": 4.6, "z": 66},
	# Stepping Stones
	{"kind": "stone", "x": 0, "z": 48.8, "hx": 1.3, "hz": 1.3, "y": 20.0},
	{"kind": "stone", "x": 2.8, "z": 45.2, "hx": 1.1, "hz": 1.1, "y": 20.6},
	{"kind": "stone", "x": 0, "z": 41.5, "hx": 1.1, "hz": 1.1, "y": 21.2},
	{"kind": "stone", "x": -3.0, "z": 38.0, "hx": 1.1, "hz": 1.1, "y": 21.8},
	{"kind": "stone", "x": -0.4, "z": 34.2, "hx": 1.1, "hz": 1.1, "y": 22.3},
	{"kind": "stone", "x": 2.6, "z": 30.6, "hx": 1.1, "hz": 1.1, "y": 21.6},
	{"kind": "stone", "x": 0, "z": 27.0, "hx": 1.2, "hz": 1.2, "y": 20.8},
	{"kind": "stone", "x": 7.6, "z": 44.6, "hx": 1.1, "hz": 1.1, "y": 21.2},
	{"kind": "stone", "x": -7.8, "z": 38.6, "hx": 1.1, "hz": 1.1, "y": 22.6},
	{"kind": "cache", "id": "t1", "x": 8.1, "z": 44.6, "y": 21.2, "turn": -PI / 2},
	{"kind": "cache", "id": "t2", "x": -8.3, "z": 38.6, "y": 22.6, "turn": PI / 2},
	{"kind": "steps", "at": [[-8.8, 42.4], [-8.8, 44.3], [-8.8, 46.2], [-8.8, 48.1], [-8.8, 50.0], [-8.8, 52.4]], "from": 14.5, "to": 20.0},
	{"kind": "sunplate", "x": 5.6, "z": 49.4, "to": [5.6, 54.2]},
	{"kind": "sunplate", "x": -4.6, "z": 49.4, "to": [-4.6, 54.2]},
	# Breathing Hall
	{"kind": "spikes", "x": 0, "z": 5.6, "hx": 7.5, "hz": 0.9, "beat": [2.6, 1.0, 0.0]},
	{"kind": "jet", "x": -7.0, "z": 2.4, "turn": PI / 2, "reach": 13.4, "beat": [3.2, 1.3, 0.0]},
	{"kind": "spikes", "x": 0, "z": -0.6, "hx": 7.5, "hz": 0.9, "beat": [2.6, 1.0, 1.3]},
	{"kind": "jet", "x": 7.0, "z": -3.6, "turn": -PI / 2, "reach": 13.4, "beat": [3.2, 1.3, 1.1]},
	{"kind": "spikes", "x": 0, "z": -6.6, "hx": 7.5, "hz": 0.9, "beat": [2.2, 0.9, 0.5]},
	{"kind": "jet", "x": -7.0, "z": -9.6, "turn": PI / 2, "reach": 13.4, "beat": [2.8, 1.2, 2.0]},
	{"kind": "cache", "id": "t3", "x": 6.8, "z": 2.4, "turn": -PI / 2},
	{"kind": "camp", "id": "camp_hall", "x": 5.4, "z": -13.4},
	# Drifting Stones
	{"kind": "drift", "from": [-4.5, -31.8], "to": [4.5, -31.8], "every": 6.0, "y": 20.0, "half": 1.5},
	{"kind": "stone", "x": 0, "z": -36.4, "hx": 1.2, "hz": 1.2, "y": 20.4},
	{"kind": "drift", "from": [-3.4, -39.6], "to": [-3.4, -47.4], "every": 7.0, "y": 20.5, "half": 1.5},
	{"kind": "stone", "x": -0.4, "z": -51.2, "hx": 1.2, "hz": 1.2, "y": 20.8},
	{"kind": "drift", "from": [5.0, -56.3], "to": [-5.0, -56.3], "every": 5.6, "y": 20.6, "half": 1.5},
	{"kind": "stone", "x": 4.0, "z": -39.2, "hx": 1.0, "hz": 1.0, "y": 21.2},
	{"kind": "stone", "x": 7.6, "z": -42.8, "hx": 1.1, "hz": 1.1, "y": 22.0},
	{"kind": "cache", "id": "t4", "x": 8.1, "z": -43.2, "y": 22.0, "turn": -PI / 2},
	{"kind": "steps", "at": [[-9.4, -38.4], [-9.4, -36.5], [-9.4, -34.6], [-9.4, -32.7], [-9.4, -30.8], [-9.4, -28.4]], "from": 14.5, "to": 20.0},
	{"kind": "sunplate", "x": 7.8, "z": -30.8, "to": [7.8, -26.0]},
	# A Still Room
	{"kind": "camp", "id": "camp_still", "x": -4.6, "z": -82},
	{"kind": "cache", "id": "t5", "x": -6.6, "z": -75, "turn": PI / 2},
	# The Collapse
	{"kind": "crumble", "x": 22.8, "z": -78, "y": 20.0},
	{"kind": "crumble", "x": 26.8, "z": -76.8, "y": 20.3},
	{"kind": "stone", "x": 34.6, "z": -77.4, "hx": 4.6, "hz": 1.3, "y": 20.4},
	{"kind": "blade", "x": 32.0, "z": -77.4, "y": 20.4, "turn": PI / 2, "every": 2.9},
	{"kind": "blade", "x": 36.6, "z": -77.4, "y": 20.4, "turn": PI / 2, "every": 2.9, "lead": 0.9},
	{"kind": "crumble", "x": 42.6, "z": -78.6, "y": 20.4},
	{"kind": "crumble", "x": 46.4, "z": -77.6, "y": 20.8},
	{"kind": "crumble", "x": 50.0, "z": -78.4, "y": 20.4},
	{"kind": "stone", "x": 39.6, "z": -82.4, "hx": 1.1, "hz": 1.1, "y": 21.2},
	{"kind": "cache", "id": "t6", "x": 39.6, "z": -82.9, "y": 21.2},
	{"kind": "steps", "at": [[28.8, -84.2], [26.9, -84.2], [25.0, -84.2], [23.1, -84.2], [21.2, -83.6], [20.0, -81.4]], "from": 14.5, "to": 20.0},
	{"kind": "sunplate", "x": 22.6, "z": -72.4, "to": [18.0, -72.6]},
	# Well of the Sun: nine stones up, two of them cracked
	{"kind": "camp", "id": "camp_well", "x": 66.4, "z": -72},
	{"kind": "stone", "x": 68.1, "z": -73.7, "hx": 1.2, "hz": 1.2, "y": 21.3},
	{"kind": "stone", "x": 71.0, "z": -70.5, "hx": 1.2, "hz": 1.2, "y": 22.5},
	{"kind": "stone", "x": 75.1, "z": -69.0, "hx": 1.2, "hz": 1.2, "y": 23.7},
	{"kind": "crumble", "x": 79.4, "z": -69.7, "y": 24.9},
	{"kind": "stone", "x": 83.0, "z": -72.3, "hx": 1.2, "hz": 1.2, "y": 26.1},
	{"kind": "stone", "x": 84.9, "z": -76.3, "hx": 1.2, "hz": 1.2, "y": 27.3},
	{"kind": "crumble", "x": 84.4, "z": -80.7, "y": 28.5},
	{"kind": "stone", "x": 81.9, "z": -84.2, "hx": 1.2, "hz": 1.2, "y": 29.7},
	{"kind": "stone", "x": 78.0, "z": -86.4, "hx": 1.1, "hz": 1.1, "y": 30.9},
	{"kind": "stone", "x": 88.0, "z": -73.6, "hx": 1.0, "hz": 1.0, "y": 27.0},
	{"kind": "cache", "id": "t7", "x": 88.4, "z": -73.2, "y": 27.0, "turn": -PI / 2},
	# The Long Way Up
	{"kind": "camp", "id": "camp_landing", "x": 79.6, "z": -96.4},
	{"kind": "boulder", "from": [76, -125], "to": [76, -101], "every": 3.8, "size": 1.6, "speed": 9.0},
	{"kind": "cache", "id": "t8", "x": 82.6, "z": -117, "turn": -PI / 2},
	# The Vault
	{"kind": "prize", "x": 76, "z": -138, "turn": 0.0},
	{"kind": "exit", "x": 69, "z": -138, "turn": 0.7, "when": "done"},
]

static func keep_off(_x: float, _z: float) -> bool: return false
static func raw_height(_x: float, _z: float) -> float: return 62.0
static func pick_tile(_x: float, _z: float) -> String: return "rock"
