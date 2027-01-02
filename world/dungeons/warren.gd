extends RefCounted
## Grubtooth Warren, inside. North is up the page: you come in at the bottom and the Chieftain sits at the top.
##
##                    THRONE
##                       |
##                     camp
##                       |
##                   DRUM HALL        (gates drop, three waves)
##                       |
##                     CHASM          (two bridges)
##                       |
##  JAIL ==boulders== GREAT HEARTH == POWDER STORE == quartermaster
##   |                   |
##  bones                |
##  KENNELS ========= GUARDPOST ==spikes== FLETCHERS' GALLERY -- a cracked wall
##                       |
##                      door
const NAME := "Grubtooth Warren"
const SUB := "Goblins, and the one they answer to"
const START := Vector2(1, 107)
const FACE := PI
const KIND := "dungeon"
const LEVELS := [1, 3, 5, 7, 9]      ## the level each tier is meant for
const BASE := 5                       ## what an ordinary monster in here counts as. Stronger ones stay that much stronger
const INK := ["#0c2416", "#3f9a48", "#d6ff7a"] ## its portal: the deep, the swirl and the sparks
const PAR := 720.0        ## seconds. Beat it for an extra box
const BOX := "warren_box"
const BLURB := "A mountain full of goblins, and all of them were expecting someone. Two gates, a boulder run, a chasm and a chief who wears other people's teeth."
const TIPS := ["Powder kegs hurt everyone. Hit one, then step back", "Cracked walls don't like kegs", "Goblins fall off bridges as easily as you do", "Kill the horn blower before he finds his breath"]

## Rooms are [x, z, half width, ceiling height, floor, half length]. Halls are [from, to, floor at the start, floor at the end, half width].
## Shelves are raised or sunken ground: see WorldMap.floor_level.
const CAVE := {
	"id": "warren", "look": "warren", "square": false, "floor": 1.0, "hall": 2.7, "buried": true,
	"box": Rect2(-80, -104, 176, 226), "tiles": ["cave", "caverock"], "hill": ["forest", "rock"], "fog": "#17131f", "glow": "#c9bedb", "ambient": "#8d84b8",
	"rooms": [[0, 108, 7, 6, 1], [0, 82, 10, 7, 1], [-36, 78, 11, 7, 1], [36, 84, 12, 8, 6], [42, 111, 5, 5, 6], [0, 46, 14, 9, 1], [-62, 46, 11, 8, 7], [-62, 20, 8, 6, 7],
		[-27, 50.8, 2.6, 5, 3.1], [-40, 41.2, 2.6, 5, 5.2], [48, 46, 13, 8, 1], [80, 40, 10, 7, 3], [0, 8, 14, 9, 7], [0, -24, 11, 8, 7], [0, -46, 6, 6, 7], [0, -76, 20, 13, 7]],
	"halls": [[[0, 108], [0, 82], 1.0, 1.0], [[-8, 82], [-30, 78], 1.0, 1.0], [[10, 82], [24.5, 83.4], 1.0, 6.0], [[42, 94], [42, 111], 6.0, 6.0, 2.1], [[0, 74], [0, 56], 1.0, 1.0],
		[[-14, 46], [-51, 46], 1.0, 7.0, 3.2], [[-62, 37], [-62, 24], 7.0, 7.0], [[12, 46], [38, 46], 1.0, 1.0], [[61, 45], [70, 42], 1.0, 3.0], [[0, 32], [0, 22], 1.0, 7.0, 3.0],
		[[0, -4], [0, -18], 7.0, 7.0], [[0, -33], [0, -46], 7.0, 7.0], [[0, -50], [0, -60], 7.0, 7.0]],
	"shelves": [[6, 78, 2.4, 2.4, 3.6], [2, 78, 1.7, 1.5, 1.0, 3.6, "x"], [34, 84, 3, 13, 0.6], [44.4, 80, 2.5, 3, 8.4], [44.4, 84.6, 2.5, 1.7, 8.4, 6.0, "z"], [9, 38, 2.6, 2.6, 3.6], [4.7, 38, 1.8, 1.5, 1.0, 3.6, "x"],
		[44, 37, 3, 2.5, 3.4], [48.7, 37, 1.8, 1.5, 3.4, 1.0, "x"], [52, 55, 3, 2.5, 3.4], [47.3, 55, 1.8, 1.5, 1.0, 3.4, "x"], [86, 38, 2.5, 4, 5.4], [81.9, 38, 1.7, 1.6, 3.0, 5.4, "x"],
		[0, 8, 16, 6, 0.4], [0, -91, 5, 3, 7.8]],
}
## Fall in one of these and you climb out by the steps. Monsters don't. [x, z, half width, half length]
const PITS := [[34, 84, 3, 13], [0, 8, 16, 6]]
## For the map page, and the name under the minimap.
const ROOMS := [["Mudgate", 0, 108, 8], ["Guardpost", 0, 82, 11], ["Kennels", -36, 78, 12], ["Fletchers' Gallery", 38, 84, 13], ["A Dry Corner", 42, 111, 6], ["The Great Hearth", 0, 46, 15], ["The Boulder Run", -33, 46, 9], ["Jail", -62, 46, 12], ["Bone Pantry", -62, 20, 9], ["Powder Store", 48, 46, 14], ["Quartermaster", 80, 40, 11], ["The Chasm", 0, 8, 15], ["Drum Hall", 0, -24, 12], ["The Long Breath", 0, -46, 7], ["Throne of Teeth", 0, -76, 21]]

## Who stands where: [room, monster, x, z, options]. A fight in one room doesn't wake the next.
## "face" is where it looks, "walk" is a patrol, "horn" calls the monsters listed in HORNS, "elite" is a named captain and "key" is what it carries.
const MOBS := [
	["guard", "goblin_warrior", -2.5, 86, {"face": 0.0}], ["guard", "goblin_warrior", 2.5, 85, {"face": 0.0}], ["guard", "goblin_ranger", 6, 78, {"face": 0.0}], ["guard", "goblin_rogue", -6, 80, {"walk": [[-6, 76], [-6, 88]]}], ["guard", "goblin_rogue", 5, 84, {"walk": [[5, 88], [-1, 77]]}], ["guard", "goblin_tank", 0, 76.5, {"face": 0.0}], ["guard", "goblin_warrior", -7.4, 85.4, {}],
	["kennel", "coyote", -32, 82, {}], ["kennel", "coyote", -34, 73, {}], ["kennel", "giant_rat", -38, 84, {}], ["kennel", "giant_rat", -40, 82, {}], ["kennel", "giant_rat", -38, 72, {}], ["kennel", "goblin_rogue", -40, 77, {"face": 1.57}], ["kennel", "goblin_warrior", -42, 80, {"face": 1.57}], ["kennel", "coyote", -41, 73, {}],
	["gallery", "goblin_warrior", 29, 84, {"face": -1.57}], ["gallery", "goblin_warrior", 38.6, 84, {"face": -1.57}], ["gallery", "goblin_ranger", 44, 79, {"face": -1.57}], ["gallery", "goblin_ranger", 45, 81, {"face": -1.57}], ["gallery", "goblin_ranger", 40, 91, {"face": -1.57}], ["gallery", "goblin_rogue", 42, 86, {}], ["gallery", "goblin_tank", 41, 82, {"face": -1.57}],
	["hearth", "goblin_rogue", -3.5, 48, {"face": 2.4}], ["hearth", "goblin_rogue", 3, 49, {"face": -2.4}], ["hearth", "goblin_warrior", 0, 42, {"face": 0.0}], ["hearth", "goblin_warrior", -5, 43, {"face": 0.8}], ["hearth", "goblin_ranger", -8, 38, {"face": 0.3}], ["hearth", "goblin_tank", -9, 52, {"walk": [[-9, 52], [-10, 41]]}], ["hearth", "goblin_tank", 10, 49, {"walk": [[10, 49], [10, 43]]}], ["hearth", "goblin_rogue", 9, 38, {"face": 0.0, "horn": "hearth"}], ["hearth", "goblin_ranger", 6, 36.4, {"face": 0.0}], ["hearth", "goblin_warrior", 4, 41, {"face": 0.0}],
	["run", "goblin_rogue", -27, 51, {"face": 3.1}], ["run", "goblin_rogue", -40, 41, {"face": 0.0}], ["run", "goblin_ranger", -55, 49, {"face": 1.57}],
	["jail", "goblin_tank", -66, 46, {"face": 1.57, "elite": "Grizzle the Jailer", "key": "key_jail"}], ["jail", "goblin_warrior", -61, 50, {"face": 1.57}], ["jail", "goblin_warrior", -61, 42, {"face": 1.57}], ["jail", "goblin_ranger", -67, 52, {"face": 1.57}], ["jail", "goblin_ranger", -67, 40, {"face": 1.57}], ["jail", "goblin_rogue", -58, 52, {"walk": [[-58, 52], [-58, 41]]}], ["jail", "goblin_rogue", -65, 53, {"face": 2.4}],
	["bones", "giant_rat", -65, 24, {}], ["bones", "giant_rat", -60, 22, {}], ["bones", "giant_rat", -63, 18, {}], ["bones", "giant_rat", -59, 17, {}], ["bones", "giant_rat", -66, 19, {}], ["bones", "direwolf", -62, 16, {"face": 0.0}],
	["store", "goblin_warrior", 42, 45, {"face": -1.57}], ["store", "goblin_warrior", 42, 48, {"face": -1.57}], ["store", "goblin_warrior", 53, 44, {"face": -1.57}], ["store", "goblin_rogue", 54, 47, {"face": -1.57}], ["store", "goblin_rogue", 46, 51, {"walk": [[46, 51], [54, 50]]}], ["store", "goblin_ranger", 43, 37, {"face": -0.6}], ["store", "goblin_ranger", 53, 55, {"face": -2.4}], ["store", "goblin_tank", 57, 41, {"face": -1.57}], ["store", "goblin_rogue", 40, 41, {"face": -1.0}], ["store", "goblin_ranger", 58, 49, {"face": -1.57}],
	["quarter", "goblin_ranger", 86, 38, {"face": -1.57, "elite": "Old Twostring", "key": "key_store"}], ["quarter", "goblin_tank", 79, 36, {"face": -1.57}], ["quarter", "goblin_tank", 79, 44, {"face": -1.57}], ["quarter", "goblin_rogue", 84, 46, {}], ["quarter", "goblin_rogue", 84, 32, {}],
	["chasm", "goblin_warrior", -5, 8, {"face": 0.0}], ["chasm", "goblin_warrior", 5, 9, {"face": 0.0}], ["chasm", "goblin_ranger", -8, -1, {"face": 0.0}], ["chasm", "goblin_ranger", 0, -1, {"face": 0.0}], ["chasm", "goblin_ranger", 8, -1, {"face": 0.0}], ["chasm", "goblin_rogue", 9, 18, {}], ["chasm", "goblin_rogue", -9, 18, {}], ["chasm", "goblin_tank", 0, -4, {"face": 0.0}],
	["throne", "goblin_warrior", -7, -66, {"face": 0.0}], ["throne", "goblin_warrior", 7, -66, {"face": 0.0}], ["throne", "goblin_ranger", -13, -80, {"face": 0.0}], ["throne", "goblin_ranger", 13, -80, {"face": 0.0}], ["throne", "goblin_tank", 0, -72, {"face": 0.0}], ["throne", "goblin_rogue", -12, -72, {"walk": [[-12, -72], [-4, -64]]}], ["throne", "goblin_rogue", 12, -72, {"walk": [[12, -72], [4, -64]]}],
	["throne", "goblin_chieftain", 0, -87, {"face": 0.0, "boss": true}],
]
## Who comes when a horn is blown, and from where.
const HORNS := {"hearth": [["goblin_warrior", 0, 60], ["goblin_warrior", 1.5, 62], ["goblin_rogue", -1.5, 62], ["goblin_rogue", 0, 64]]}

const GADGETS := [
	{"kind": "exit", "x": -4.6, "z": 111.6, "turn": 2.4},
	{"kind": "camp", "id": "camp_door", "x": 3.6, "z": 105},
	{"kind": "kegs", "at": [[-4.2, 83], [4.6, 87.4], [38, 78], [40, 94.4], [43.4, 97], [-3, 36], [6, 53], [44, 47], [51.5, 42], [55, 49], [58.6, 46.6], [60.2, 44], [48, 49], [77, 40]]},
	{"kind": "crack", "id": "crack_s", "x": 42, "z": 100, "turn": 0.0, "wide": 2.6},
	{"kind": "crack", "id": "crack_e", "x": 63.6, "z": 44.2, "turn": 1.25, "wide": 3.4},
	{"kind": "gate", "id": "g_yard", "x": 0, "z": 68, "turn": 0.0, "wide": 3.2, "open": ["lever_w", "lever_e"], "say": "Two levers lift this gate"},
	{"kind": "lever", "id": "lever_w", "x": -45, "z": 78, "turn": PI / 2, "say": "West lever"},
	{"kind": "ambush", "id": "hounds", "on": "lever_w", "x": -36, "z": 78, "r": 14, "gates": ["g_hounds"], "waves": [[["wolf", -34, 86], ["wolf", -34, 70], ["goblin_rogue", -28, 78]], [["wolf", -28, 80], ["goblin_warrior", -28, 77], ["goblin_warrior", -30, 78]]]},
	{"kind": "gate", "id": "g_hounds", "x": -23, "z": 79.3, "turn": PI / 2, "wide": 3.2, "shut": ["hounds"]},
	{"kind": "spikes", "x": 14, "z": 82.4, "hx": 1.2, "hz": 3.2, "beat": [2.6, 1.0, 0.0]},
	{"kind": "spikes", "x": 18, "z": 82.8, "hx": 1.2, "hz": 3.2, "beat": [2.6, 1.0, 0.9]},
	{"kind": "spikes", "x": 22, "z": 83.2, "hx": 1.2, "hz": 3.2, "beat": [2.6, 1.0, 1.8]},
	{"kind": "bridge", "x": 34, "z": 84, "hx": 4.4, "hz": 1.15, "y": 6.0},
	{"kind": "steps", "at": [[32.0, 94], [32.0, 92.2], [32.0, 90.4], [32.0, 88.6], [30.9, 86.7]], "from": 0.6, "to": 6.0},
	{"kind": "steps", "at": [[36.0, 74], [36.0, 75.8], [36.0, 77.6], [36.0, 79.4], [37.1, 81.3]], "from": 0.6, "to": 6.0},
	{"kind": "lever", "id": "lever_e", "x": 46, "z": 89, "turn": -PI / 2, "say": "East lever"},
	{"kind": "camp", "id": "camp_hearth", "x": 3.6, "z": 55},
	{"kind": "boulder", "from": [-50, 46], "to": [-13, 46], "every": 4.6, "size": 1.7, "speed": 9.0},
	{"kind": "gate", "id": "g_hall", "x": 0, "z": 30.6, "turn": 0.0, "wide": 3.4, "open": ["key_jail", "key_store"], "say": "Two locks. The jailer has one key and the quartermaster has the other"},
	{"kind": "bridge", "x": -5, "z": 8, "hx": 1.15, "hz": 7.4, "y": 7.0},
	{"kind": "bridge", "x": 5, "z": 8, "hx": 1.15, "hz": 7.4, "y": 7.0},
	{"kind": "steps", "at": [[-2.7, 11.0], [-0.9, 11.0], [0.9, 11.0], [2.7, 11.0], [2.7, 12.9], [0.9, 12.9], [-1.2, 14.0]], "from": 0.4, "to": 7.0},
	{"kind": "steps", "at": [[2.7, 5.0], [0.9, 5.0], [-0.9, 5.0], [-2.7, 5.0], [-2.7, 3.1], [-0.9, 3.1], [1.2, 2.0]], "from": 0.4, "to": 7.0},
	{"kind": "ambush", "id": "drums", "x": 0, "z": -24, "r": 6, "gates": ["g_drum_s", "g_drum_n"], "waves": [[["goblin_rogue", -8, -24], ["goblin_rogue", 8, -24], ["goblin_warrior", 0, -32]], [["goblin_ranger", -8, -30], ["goblin_ranger", 8, -30], ["goblin_warrior", -6, -18], ["goblin_warrior", 6, -18]], [["goblin_tank", 0, -32], ["goblin_tank", 0, -16], ["goblin_rogue", -8, -22], ["goblin_rogue", 8, -22], ["direwolf", 0, -30]]]},
	{"kind": "gate", "id": "g_drum_s", "x": 0, "z": -11.5, "turn": 0.0, "wide": 3.2, "shut": ["drums"]},
	{"kind": "gate", "id": "g_drum_n", "x": 0, "z": -37, "turn": 0.0, "wide": 3.2, "open": ["drums"], "shut": ["drums"], "say": "The drums haven't started yet"},
	{"kind": "camp", "id": "camp_throne", "x": 3.4, "z": -46},
	{"kind": "kegs", "again": 24.0, "at": [[-15, -70], [15, -70], [-14, -86], [14, -86]]},
	{"kind": "exit", "x": 0, "z": -58.5, "turn": 0.0, "when": "done"},
]
## Pillars the Chieftain can be made to run into: [x, z].
const PILLARS := [[-9, -70], [9, -70], [-9, -82], [9, -82]]
const CHESTS := [
	{"id": "c_warren_den", "x": -62, "z": 14.6, "loot": ["echo_studs", "health_potion", "vigor_tonic"], "coins": 400},
	{"id": "c_warren_range", "x": 42, "z": 113.4, "loot": ["grubtooth_loop", "health_potion", "health_potion"], "coins": 600},
]
const HOARDS := [{"boss": "goblin_chieftain", "x": 0, "z": -80, "turn": 0.0, "title": "the Chieftain's hoard", "sub": "His hoard rises from the floor"}]
## What to do next. The first one that isn't done is shown.
const GOALS := [["lever_w", "Find the west lever, past the kennels"], ["lever_e", "Find the east lever, past the spikes"], ["key_jail", "Take the jailer's key, up the boulder run"], ["key_store", "Blast through the powder store for the quartermaster's key"], ["drums", "Cross the chasm to the drum hall"], ["done", "Put an end to the Chieftain"]]

static func keep_off(_x: float, _z: float) -> bool: return false
static func raw_height(x: float, z: float) -> float: return 22.0 + WorldMap.noise(x * 0.1, z * 0.1) * 3.0
static func pick_tile(_x: float, _z: float) -> String: return "rock"

# Faded versions of the same signs in the old goblin stronghold.
const PATROL_MARKS := [
	[-3,84,0,.2,.19],[39,81,2,-1,.17],[-5,45,0,-.7,.23],[-60,49,2,1,.16],
	[77,43,1,.5,.21],[3,-22,0,.3,.26],[-5,-72,0,-.4,.24],[5,-72,0,.4,.24]]
