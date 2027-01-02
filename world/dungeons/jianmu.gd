extends RefCounted
## The Hollow Jianmu: the climb up the inside of the tree that holds up the sky. Every room is higher than the one before it.
##
##     KNOT ===== HEARTWOOD ======= NEST
##      |            |                 \\
##   HANGING        hollow             SLUICE  (a drop, and things that spit)
##   GALLERY                              |
##      \\                            SCRIPTORIUM  (the doors shut, four waves)
##     SAPWELL                           /
##      /                         LAST LANDING
##   TAPROOT HALL     CROWN POOL =====/
##      |             (36 meters up, full of water, and not empty)
##     door
const NAME := "The Hollow Jianmu"
const SUB := "Serpents, all the way up"
const START := Vector2(-92, 65)
const FACE := PI
const KIND := "dungeon"
const LEVELS := [22, 25, 28, 31, 34]
const BASE := 26
const INK := ["#08281e", "#2fae74", "#e8ffb0"]
const PAR := 1020.0
const BOX := "jianmu_box"
const BLURB := "A tree so old that it went hollow before anyone had thought of axes. Something very large found the top of it, and it rains in there now."
const TIPS := ["Water, then poison, or the other way about, sets off an Acid Tide. Dodge at least one of them", "Look up. Some of the vines have opinions", "A Bruiser isn't finished when it falls over. Step back", "At the top, a head that bites stays down for a moment. That's when to hit it", "In the pool? Run for the edge, where the wood slopes up"]

const CAVE := {
	"id": "jianmu", "look": "jianmu", "square": false, "floor": 1.0, "hall": 2.7, "buried": true,
	"box": Rect2(-112, -100, 200, 226), "tiles": ["heartwood", "heartbark"], "hill": ["jademoss", "rock"], "fog": "#1c1a14", "glow": "#dccfa0", "ambient": "#8a9a6c",
	"rooms": [[-92, 62, 7, 7, 1], [-92, 30, 11, 9, 3], [-62, 6, 13, 10, 6], [-86, -32, 12, 10, 10], [-50, -52, 10, 8, 13], [-8, -42, 15, 13, 16], [-8, -76, 7, 7, 17], [34, -50, 14, 11, 20], [66, -18, 13, 11, 24], [62, 22, 12, 9, 28], [34, 46, 8, 8, 31], [-14, 84, 34, 26, 36]],
	"halls": [[[-92.0, 56.2], [-92.0, 39.8], 1.0, 3.0], [[-84.3, 23.9], [-71.2, 13.4], 3.0, 6.0], [[-68.3, -4.0], [-80.2, -22.9], 6.0, 10.0, 3.0], [[-76.6, -37.2], [-57.7, -47.7], 10.0, 13.0], [[-41.4, -50.0], [-21.4, -45.2], 13.0, 16.0], [[-8.0, -55.8], [-8.0, -70.2], 16.0, 17.0, 2.1], [[5.6, -44.6], [21.4, -47.6], 16.0, 20.0, 3.0], [[43.1, -40.9], [57.7, -26.3], 20.0, 24.0, 3.0], [[64.8, -6.3], [63.1, 11.3], 24.0, 28.0], [[53.8, 29.0], [39.2, 41.6], 28.0, 31.0], [[28.7, 50.2], [11.7, 63.6], 31.0, 36.0, 3.2]],
	"shelves": [[62.0, -18, 1.5, 8.4, 24], [66, -19.5, 2.6, 1.5, 24], [66, -18, 7.4, 8.2, 17.5], [-19.5, -39.6, 2.6, 2.8, 20.5]],
	"dark": 19.0, "bowl": [-14, 84, 20.6, 24.6, 2.8],
}
## The pool at the top: middle, height of the rim, and every raft as [x, z, half width].
const POOL := Vector3(-14, 36, 84)
const WATERLINE := 34.3
const RAFTS := [[-2.2, 88.3, 2.75], [-7.7, 94.9, 2.75], [-16.2, 96.4, 2.75], [-23.7, 92.1, 2.75], [-26.6, 84.0, 2.75], [-23.7, 75.9, 2.75], [-16.2, 71.6, 2.75], [-7.7, 73.1, 2.75], [-2.2, 79.7, 2.75], [5.2, 85.7, 2.75], [1.3, 95.8, 2.75], [-7.5, 102.2, 2.75], [-18.4, 102.8, 2.75], [-27.8, 97.5, 2.75], [-32.9, 87.8, 2.75], [-32.0, 77.0, 2.75], [-25.4, 68.4, 2.75], [-15.1, 64.7, 2.75], [-4.6, 67.2, 2.75], [3.0, 74.9, 2.75]]
const PITS := [[66, -18, 7.4, 8.2]]
const WALKWAYS := [[62.0, -18, 1.5, 8.4], [66, -19.5, 2.6, 1.5]]
const ROOMS := [["Root Gate", -92, 62, 8], ["Taproot Hall", -92, 30, 12], ["The Sapwell", -62, 6, 14], ["The Hanging Gallery", -86, -32, 13], ["The Knot", -50, -52, 11], ["Heartwood", -8, -42, 16], ["A Hollow in the Wood", -8, -76, 8], ["The Nest", 34, -50, 15], ["The Sluice", 66, -18, 14], ["The Scriptorium", 62, 22, 13], ["The Last Landing", 34, 46, 9], ["The Crown Pool", -14, 84, 36]]

const MOBS := [
	["tap", "tengshe", -95, 33, {}],
	["tap", "tengshe", -88, 27, {}],
	["tap", "tengshe", -92, 23.5, {}],
	["tap", "jiangshi_archer", -86, 23, {"face": -0.8}],
	["sap", "jiangshi_bruiser", -64, 8, {"face": -1.0}],
	["sap", "jiangshi_bruiser", -57, 1, {"face": -1.0}],
	["sap", "jiangshi_archer", -53, 7, {"face": -1.4}],
	["sap", "jiangshi_archer", -61, -3.5, {"face": -0.6}],
	["sap", "jiangshi_caster", -54.5, 13, {"face": -1.9}],
	["gallery", "tengshe", -90, -28, {}],
	["gallery", "tengshe", -82, -30, {}],
	["gallery", "tengshe", -88, -36, {}],
	["gallery", "tengshe", -80, -37, {}],
	["gallery", "tengshe", -93, -34, {}],
	["gallery", "tengshe", -85, -24.5, {}],
	["gallery", "jiangshi_archer", -79, -31, {"face": -1.4}],
	["knot", "jiangshi_caster", -46.5, -54, {"face": -1.3, "elite": "Scribe Moyan", "key": "key_knot"}],
	["knot", "jiangshi_bruiser", -51, -47.5, {"face": -1.2}],
	["knot", "jiangshi_bruiser", -53, -57, {"face": -1.0}],
	["knot", "tengshe", -50, -52, {}],
	["heart", "aqua_centipede", -8, -42, {"face": -1.5}],
	["heart", "jiangshi_bruiser", -2, -36, {"face": -1.6}],
	["heart", "jiangshi_archer", 2, -47, {"face": -1.4}],
	["heart", "jiangshi_archer", -4, -31, {"face": -2.2}],
	["heart", "jiangshi_caster", 3, -41, {"face": -1.5}],
	["heart", "tengshe", -15, -36, {}],
	["heart", "tengshe", -14, -49, {}],
	["vault", "tengshe", -8, -73, {}],
	["vault", "tengshe", -5, -78, {}],
	["nest", "aqua_centipede", 36, -54, {"face": -1.2, "elite": "Old Hundredfold", "key": "key_nest"}],
	["nest", "aqua_centipede", 39, -44, {"face": -1.8}],
	["nest", "tengshe", 30, -46, {}],
	["nest", "tengshe", 29, -55, {}],
	["nest", "tengshe", 36, -59, {}],
	["nest", "tengshe", 41, -50, {}],
	["sluice", "jiangshi_archer", 76, -19, {"face": -1.9}],
	["sluice", "jiangshi_archer", 67, -7.5, {"face": -2.6}],
	["sluice", "jiangshi_caster", 74.5, -11, {"face": -2.2}],
	["sluice", "jiangshi_bruiser", 61, -7.8, {"face": 3.0}],
	["sluice", "tengshe", 56, -16, {}],
	["sluice", "tengshe", 66, -28.6, {}],
	["landing", "jiangshi_bruiser", 36, 44, {"face": 1.0}],
	["landing", "jiangshi_caster", 31, 49, {"face": 1.0}],
	["crown", "xiangliu", -14, 84, {"face": 0.9, "boss": true}],
	["crown", "xiangliu_head", -5.6, 84.1, {"head": 0}],
	["crown", "xiangliu_head", -7.7, 89.5, {"head": 1}],
	["crown", "xiangliu_head", -12.7, 92.3, {"head": 2}],
	["crown", "xiangliu_head", -18.3, 91.2, {"head": 3}],
	["crown", "xiangliu_head", -21.9, 86.7, {"head": 4}],
	["crown", "xiangliu_head", -21.8, 81.0, {"head": 5}],
	["crown", "xiangliu_head", -18.1, 76.7, {"head": 6}],
	["crown", "xiangliu_head", -12.4, 75.8, {"head": 7}],
	["crown", "xiangliu_head", -7.5, 78.7, {"head": 8}],
]
const HORNS := {}

const GADGETS := [
	{"kind": "exit", "x": -95.6, "z": 65.2, "turn": 2.4},
	{"kind": "camp", "id": "camp_door", "x": -88.4, "z": 64.6},
	{"kind": "lever", "id": "lever_sap", "x": -52.4, "z": 1.4, "turn": -1.2, "say": "Turn the sap valve"},
	{"kind": "gate", "id": "g_sap", "x": -74.2, "z": -13.4, "turn": -2.580, "wide": 3.4, "open": ["lever_sap"], "say": "Sap has sealed it. There's a valve somewhere in the Sapwell"},
	{"kind": "camp", "id": "camp_gallery", "x": -93.6, "z": -25.6},
	{"kind": "gate", "id": "g_knot", "x": -31.4, "z": -47.6, "turn": 1.335, "wide": 3.0, "open": ["key_knot"], "say": "Locked. The scribe keeps the key under his hat"},
	{"kind": "boulder", "from": [-20, -45], "to": [-43, -50.6], "every": 4.6, "size": 1.25, "speed": 8.0},
	{"kind": "steps", "at": [[-14.0, -33.0], [-15.4, -34.4], [-16.6, -36.0]], "from": 16.2, "to": 19.7},
	{"kind": "camp", "id": "camp_hollow", "x": -11.6, "z": -78.6},
	{"kind": "gate", "id": "g_nest", "x": 50.4, "z": -33.6, "turn": 0.785, "wide": 3.4, "open": ["key_nest"], "say": "Locked. Something with a great many legs is wearing the key"},
	{"kind": "jet", "x": 55.0, "z": -12.6, "turn": 1.2, "reach": 6.0, "beat": [3.2, 1.2, 0.0]},
	{"kind": "jet", "x": 59.4, "z": -28.6, "turn": 0.6, "reach": 7.0, "beat": [3.2, 1.2, 1.1]},
	{"kind": "jet", "x": 76.6, "z": -24.6, "turn": -0.9, "reach": 6.0, "beat": [3.2, 1.2, 2.0]},
	{"kind": "jet", "x": 78.0, "z": -15.0, "turn": -1.7, "reach": 6.0, "beat": [3.2, 1.2, 0.6]},
	{"kind": "steps", "at": [[69.6, -11.4], [71.4, -11.4], [71.8, -13.2], [71.8, -15.1], [71.8, -17.0]], "from": 17.5, "to": 24.0},
	{"kind": "lever", "id": "lever_sluice", "x": 76.4, "z": -12.0, "turn": -2.2, "say": "Drop the sluice"},
	{"kind": "gate", "id": "g_sluice", "x": 64.0, "z": 2.5, "turn": -0.096, "wide": 3.0, "open": ["lever_sluice"], "shut": ["scrolls"], "say": "Water is holding it shut. The sluice is across the gap"},
	{"kind": "ambush", "id": "scrolls", "x": 62, "z": 22, "r": 7, "gates": ["g_sluice", "g_scrolls"], "waves": [[["tengshe", 56, 18], ["tengshe", 68, 18], ["tengshe", 62, 29], ["tengshe", 56, 27]], [["jiangshi_bruiser", 54, 22], ["jiangshi_bruiser", 70, 22], ["jiangshi_archer", 62, 31]], [["jiangshi_caster", 55, 29], ["jiangshi_caster", 69, 29], ["jiangshi_archer", 54, 17], ["jiangshi_archer", 70, 17], ["tengshe", 62, 15]], [["aqua_centipede", 62, 30], ["jiangshi_bruiser", 54, 20], ["jiangshi_caster", 70, 20]]]},
	{"kind": "gate", "id": "g_scrolls", "x": 46.5, "z": 35.3, "turn": -0.859, "wide": 3.0, "open": ["scrolls"], "shut": ["scrolls"], "say": "Every charm on it says the same thing: not yet"},
	{"kind": "camp", "id": "camp_landing", "x": 38.5, "z": 48.5},
	{"kind": "gate", "id": "g_crown", "x": 20.2, "z": 56.9, "turn": -0.903, "wide": 3.6, "open": ["clear_landing"], "say": "It opens when the landing falls quiet"},
	{"kind": "exit", "x": -1.8, "z": 56.6, "turn": 0.4, "when": "done"},
]
const PILLARS := []
const CHESTS := [
	{"id": "c_jianmu_ledge", "x": -20.2, "z": -40.8, "loot": ["rootbound_ring", "spirit_potion", "spirit_tonic"], "coins": 70000},
	{"id": "c_jianmu_hollow", "x": -8, "z": -80.6, "loot": ["sapglass_ring", "spirit_potion", "spirit_potion"], "coins": 90000},
]
const HOARDS := [{"boss": "xiangliu", "x": 15.2, "z": 79.9, "turn": -1.43, "title": "the serpent's hoard", "sub": "Nine lifetimes of swallowed treasure wash up on the bark"}]
const GOALS := [["lever_sap", "Find the sap valve in the Sapwell"], ["key_knot", "Climb through the Hanging Gallery and take the scribe's key"], ["key_nest", "Cross the Heartwood and take the key from the thing in the nest"], ["lever_sluice", "Cross the gap and drop the sluice"], ["scrolls", "Survive the Scriptorium"], ["clear_landing", "Clear the last landing"], ["done", "Cut off all nine of Xiangliu's heads"]]

static func keep_off(_x: float, _z: float) -> bool: return false
static func raw_height(_x: float, _z: float) -> float: return 62.0
static func pick_tile(_x: float, _z: float) -> String: return "jademoss"
