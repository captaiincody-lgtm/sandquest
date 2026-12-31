extends RefCounted
## The second map: the Sunscar, a desert for level 10 and up. You arrive in the west and the pyramid stands in the east.
const NAME := "The Sunscar"
const SUB := "Level 10 and up"
const START := Vector2(-131, 10)
const SMITH := Vector2(-93, 1)
const SMITH_ID := "zahra"
const KEEPERS := [{"id": "dov", "x": -79, "z": 5, "turn": -0.8}, {"id": "nefra", "x": -95, "z": 21, "turn": 2.4}]

const REGIONS := [
	{"id": "amberwell", "name": "Amberwell", "x": -86, "z": 12, "r": 24, "tile": "dune", "sub": "Last shade before the deep sand"},
	{"id": "homeward", "name": "Homeward Gate", "x": -132, "z": 10, "r": 13, "tile": "dune", "sub": "The road back to the Hearthlands"},
	{"id": "needles", "name": "The Needles", "x": -44, "z": -62, "r": 28, "tile": "redsand", "sub": "Cactus monsters, level 10"},
	{"id": "carrion", "name": "Carrion Shelf", "x": -52, "z": 80, "r": 26, "tile": "redsand", "sub": "Vultures, level 11"},
	{"id": "oasis", "name": "Mirage Oasis", "x": 10, "z": 10, "r": 26, "tile": "grass", "sub": "Fishing, Ironpalms and very deep water"},
	{"id": "sea", "name": "The Swallowing Sea", "x": 32, "z": -94, "r": 34, "tile": "dune", "sub": "Sand worms, level 12. Walk softly"},
	{"id": "gilded", "name": "Gilded Hollow", "x": 24, "z": 104, "r": 25, "tile": "dune", "sub": "Golden beetles, level 13"},
	{"id": "court", "name": "The Riddler's Court", "x": 84, "z": 72, "r": 22, "tile": "paving", "sub": "The Sphinx, level 14. It is not in the mood"},
	{"id": "cut", "name": "Sunsteel Cut", "x": 112, "z": -100, "r": 18, "tile": "gravel", "sub": "Mining"},
	{"id": "gardens", "name": "Thirsting Gardens", "x": -112, "z": -72, "r": 17, "tile": "redsand", "sub": "Foraging"},
	{"id": "summit", "name": "The Sunken Crown", "x": 112, "z": -8, "r": 17, "tile": "paving", "sub": "The top of the pyramid. Its warlord likes the view"},
	{"id": "lookout", "name": "Broken Lookout", "x": -118, "z": 92, "r": 13, "tile": "dune", "sub": "Somebody watched for something here"},
]

const SPAWNS := [
	{"mob": "cactoid", "x": -44, "z": -62, "r": 24, "count": 11},
	{"mob": "vulture", "x": -52, "z": 80, "r": 22, "count": 8},
	{"mob": "sand_worm", "x": 32, "z": -94, "r": 29, "count": 7},
	{"mob": "golden_beetle", "x": 24, "z": 104, "r": 20, "count": 8},
	{"mob": "sphinx", "x": 84, "z": 74, "r": 2, "count": 1, "respawn": 60, "clear": 30, "leash": 90},
	# The pyramid. Same rules as the Warren: Sand Goblins return after `respawn` seconds, once you're `clear` meters away.
	{"mob": "sandgoblin_tank", "x": 86, "z": -8, "r": 4, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_rogue", "x": 86, "z": -8, "r": 4, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_mage", "x": 86, "z": -34, "r": 4, "count": 2, "respawn": 150},
	{"mob": "sandgoblin_tank", "x": 86, "z": -34, "r": 4, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_rogue", "x": 112, "z": -34, "r": 4, "count": 2, "respawn": 150},
	{"mob": "sandgoblin_ranger", "x": 112, "z": -34, "r": 4, "count": 2, "respawn": 150},
	{"mob": "sandgoblin_tank", "x": 138, "z": -34, "r": 4, "count": 2, "respawn": 150},
	{"mob": "sandgoblin_mage", "x": 138, "z": -34, "r": 4, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_ranger", "x": 138, "z": -8, "r": 4, "count": 2, "respawn": 150},
	{"mob": "sandgoblin_rogue", "x": 138, "z": 16, "r": 3.5, "count": 2, "respawn": 150},
	{"mob": "sandgoblin_tank", "x": 112, "z": 12, "r": 5, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_mage", "x": 112, "z": 12, "r": 5, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_ranger", "x": 112, "z": 12, "r": 5, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_rogue", "x": 97, "z": 8, "r": 2, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_tank", "x": 97, "z": -22, "r": 2, "count": 1, "respawn": 150},
	{"mob": "sandgoblin_chieftain", "x": 112, "z": -6, "r": 1.5, "count": 1, "respawn": 60, "clear": 18, "leash": 40},
]

const GATHER := [
	{"kind": "ironpalm", "x": 10, "z": 10, "r": 27, "count": 10},
	{"kind": "gilded_carp", "x": 10, "z": 10, "r": 19, "count": 6},
	{"kind": "sunsteel", "x": 112, "z": -100, "r": 15, "count": 10},
	{"kind": "sunbloom", "x": -112, "z": -72, "r": 14, "count": 10},
	{"kind": "acacia", "x": -52, "z": 80, "r": 25, "count": 7},
	{"kind": "bloodwood", "x": -112, "z": -72, "r": 17, "count": 5},
	{"kind": "petrified", "x": 84, "z": 72, "r": 26, "count": 6},
	{"kind": "turquoise", "x": 112, "z": -100, "r": 18, "count": 6},
	{"kind": "obsidian", "x": -44, "z": -62, "r": 26, "count": 6},
	{"kind": "sunstone", "x": 24, "z": 104, "r": 23, "count": 6},
	{"kind": "sandfin", "x": 10, "z": 10, "r": 20, "count": 4},
	{"kind": "eel", "x": 10, "z": 10, "r": 20, "count": 3},
	{"kind": "koi", "x": 10, "z": 10, "r": 20, "count": 3},
	{"kind": "ember_aloe", "x": -44, "z": -62, "r": 26, "count": 7},
	{"kind": "ghost_orchid", "x": -118, "z": 92, "r": 20, "count": 6},
	{"kind": "sun_lotus", "x": 10, "z": 10, "r": 28, "count": 6},
]

const STONES := [
	{"id": "homeward", "name": "Homeward Gate", "x": -128, "z": 16},
	{"id": "amberwell", "name": "Amberwell", "x": -78, "z": 20},
	{"id": "oasis", "name": "Mirage Oasis", "x": -10, "z": -14},
	{"id": "court", "name": "The Riddler's Court", "x": 60, "z": 48},
	{"id": "pyramid", "name": "Pyramid Steps", "x": 66, "z": 2},
]

## "y" is height above the ground, for chests that sit on top of something.
const CHESTS := [
	{"id": "c_oasis", "x": 10, "z": 10, "loot": ["drowned_pearl", "greater_potion", "greater_potion"], "coins": 9000},
	{"id": "c_bones", "x": 62, "z": -112, "loot": ["wormglass_studs"], "coins": 5000},
	{"id": "c_lookout", "x": -118, "z": 92, "y": 4.4, "loot": ["lookout_lenses", "greater_tonic"], "coins": 4000},
	{"id": "c_tomb_south", "x": 138, "z": 20, "loot": ["kings_scarab", "greater_potion", "greater_tonic"], "coins": 8000},
	{"id": "c_tomb_guard", "x": 112, "z": 17.6, "loot": ["sunken_signet", "greater_potion", "greater_potion"], "coins": 12000},
]

const PATHS := [
	[[-134, 10], [-110, 13], [-86, 12]],
	[[-86, 12], [-64, 8], [-36, -14], [10, -25], [42, -16], [78, -8]],
	[[-36, -14], [-40, -34], [-44, -56]],
	[[-64, 8], [-60, 36], [-54, 72]],
	[[10, -25], [22, -46], [30, -78]],
	[[42, -16], [58, 20], [64, 46], [78, 66]],
	[[-54, 72], [-18, 88], [18, 100]],
	[[42, -16], [66, -56], [96, -76], [108, -94]],
	[[-86, 12], [-85, -14], [-97, -34], [-110, -62]],
	[[-86, 12], [-102, 50], [-115, 80]],
]

## Doors to other maps. "turn" is the way you face when you step out. "to" is [map, portal id].
const PORTALS := [{"id": "homeward", "x": -138.5, "z": 10, "turn": PI / 2, "to": ["hearthlands", "sunward"], "text": "To the Hearthlands"}]
## Boss chests. They rise when the boss falls.
const HOARDS := [{"boss": "sandgoblin_chieftain", "x": 120, "z": -8, "turn": -PI / 2, "title": "the Warlord's hoard", "sub": "The Sunken King's treasure rises from the stones"}]
const TOWN := {"x": -86, "z": 12, "r": 30}
const LAKE := Vector2(10, 10)
const BRUSH := {"look": "drygrass", "patches": 80, "on": ["dune", "redsand", "sand", "grass"], "chips": ["#e2c078", "#c9a25a", "#f4dfa0"]}
const DIG := {"buried_cache": 12, "caravan_wreck": 6, "priests_cache": 5, "royal_cache": 4}
const SKY := {"haze": "#f2d9ae", "zenith": "#58a8dc", "far": "#e3b98a", "near": "#cf9a6c", "clouds": 0.25, "ramp": 0.6, "depth": 1.2, "sun": "#ffeedd", "ambient": "#d6d8ea"}
const STORMS := true

## The pyramid. It is stepped land on the outside, with square halls cut through it. The door faces west, and the way winds up:
## round the outside, back along the middle, then an open stair to the summit.
const APEX := Vector2(112, -8)
const BASE := 36.0
const SUMMIT := 28.5
## Rooms are [x, z, half width, ceiling height, floor]. Halls are [from, to, floor at the start, floor at the end].
const CAVE := {
	"id": "pyramid", "name": "Pyramid of the Sunken King", "sub": "You have entered a dungeon. Sand Goblins, levels 12 to 15", "floor": 1.0, "mouth": 77, "side": -1, "hall": 2.7, "square": true,
	"box": Rect2(76, -45, 74, 75), "keep": Rect2(62, -58, 100, 100), "tiles": ["tombfloor", "tombwall"], "hill": ["paving", "sandstone"], "fog": "#241509", "glow": "#e0c8a8", "ambient": "#a88a68",
	"rooms": [[86, -8, 6, 6, 1.0], [86, -34, 6, 6, 3.5], [112, -34, 6, 6.4, 6.0], [138, -34, 6, 6, 7.6], [138, -8, 6, 5.4, 8.4], [138, 16, 5.5, 5.2, 8.4], [127, -8, 3.4, 5.2, 8.4], [127, 8, 3.4, 5.2, 10.4], [112, 12, 7, 5.6, 11.6], [97, 8, 3.4, 5.2, 12.8], [97, -22, 3.4, 5.2, 18.2]],
	"halls": [[[70, -8], [82, -8], 1.0, 1.0], [[86, -14], [86, -28], 1.0, 3.5], [[92, -34], [106, -34], 3.5, 6.0], [[118, -34], [132, -34], 6.0, 7.6], [[138, -28], [138, -14], 7.6, 8.4], [[138, -2], [138, 10.5], 8.4, 8.4], [[132, -8], [130.4, -8], 8.4, 8.4], [[127, -4.6], [127, 4.6], 8.4, 10.4], [[123.6, 9], [119, 9], 10.4, 11.6], [[105, 9], [100.4, 9], 11.6, 12.8], [[97, 4.6], [97, -18.6], 12.8, 18.2]],
	"cuts": [[[101, -22], [123, -22], 2, 18.2, SUMMIT]],
}

static func in_pyramid(x: float, z: float) -> float: return BASE - maxf(absf(x - APEX.x), absf(z - APEX.y))

## The shape of the land. Edit this function and the REGIONS table to reshape the world.
static func raw_height(x: float, z: float) -> float:
	var crest := 1.0 - absf(2.0 * WorldMap.noise(x * 0.017 + 31, z * 0.03 + 7) - 1.0) # long dune ridges, running east to west
	var tall := 6.0 + WorldMap.noise(x * 0.012 + 80, z * 0.012 + 5) * 9.0 # some stretches pile up higher than others
	var h := 0.4 + crest * crest * tall + WorldMap.noise(x * 0.07 + 3, z * 0.07) * 0.8
	h = lerpf(minf(h, 0.9 + crest * 1.6), h, smoothstep(3.0, 19.0, WorldMap.path_dist(x, z))) # roads keep to the gaps
	h = WorldMap._flat(h, x, z, "amberwell", 0.6, 0.95, 1.5)
	h = WorldMap._flat(h, x, z, "homeward", 1.2, 0.8, 1.6)
	if WorldMap._reaches(x, z, "needles", 1.3): h = WorldMap._flat(h, x, z, "needles", 1.4 + WorldMap.noise(x * 0.07, z * 0.07) * 1.8, 0.7, 1.3)
	if WorldMap._reaches(x, z, "carrion", 1.3): h = WorldMap._flat(h, x, z, "carrion", 2.4 + WorldMap.noise(x * 0.06, z * 0.06) * 2.2, 0.7, 1.3)
	if WorldMap._reaches(x, z, "sea", 1.2): h = WorldMap._flat(h, x, z, "sea", 0.9 + sin(x * 0.22 + sin(z * 0.09) * 2.0) * 0.5 + 0.5, 0.8, 1.2)
	h = WorldMap._flat(h, x, z, "gilded", 0.6, 0.6, 1.5)
	h = WorldMap._flat(h, x, z, "court", 1.6, 0.9, 1.35)
	h = WorldMap._flat(h, x, z, "cut", 0.8, 0.8, 1.3)
	if WorldMap._reaches(x, z, "gardens", 1.3): h = WorldMap._flat(h, x, z, "gardens", 1.0 + WorldMap.noise(x * 0.1, z * 0.1) * 0.6, 0.7, 1.3)
	h = WorldMap._flat(h, x, z, "lookout", 2.6, 0.7, 1.7)
	var od := Vector2(x - LAKE.x, z - LAKE.y).length() # the oasis: a shelf to fish from, then a shaft straight down
	if od < 34:
		od += (WorldMap.noise(x * 0.16, z * 0.16) - 0.5) * 3.0
		h = lerpf(0.3, h, smoothstep(24.0, 33.0, od))
		h = lerpf(-2.3, h, smoothstep(17.0, 22.0, od))
		h = lerpf(-11.0, h, smoothstep(10.5, 14.0, od))
	var e := maxf(absf(x), absf(z)) - 141.0 + (WorldMap.noise(x * 0.08, z * 0.08) - 0.5) * 7.0
	if e > 0: h += pow(e / 10.0, 2) * 8.0 * (smoothstep(5.0, 12.0, absf(z - 10)) if x < -100 and x > -146 else 1.0)
	var d := in_pyramid(x, z)
	if d > -24: h = lerpf(1.0, h, smoothstep(9.0, 24.0, -d)) # no dune close enough to jump on from
	if d > 0: h = minf(SUMMIT, 11.0 + floorf((d - 0.01) / 4.0) * 3.5)
	return h

static func pick_tile(x: float, z: float) -> String:
	var s := WorldMap.slope(x, z)
	if in_pyramid(x, z) > -0.6: return "sandstone" if s > 0.95 else "paving"
	if s > (1.6 if absf(x) < 138 and absf(z) < 138 else 0.95): return "redrock"
	var wob := (WorldMap.noise(x * 0.2 + 50, z * 0.2) - 0.5) * 7.0
	var od := Vector2(x - LAKE.x, z - LAKE.y).length() + wob * 0.6
	if WorldMap.height(x, z) < WorldMap.WATER + 0.9 and od < 30: return "sand"
	if od < 25: return "grass"
	if Vector2(x - TOWN.x, z - TOWN.z).length() + wob * 0.3 < 9: return "paving"
	if x > 58 and x < 77 and absf(z + 8) < 4.5: return "paving" # the processional way
	if WorldMap.path_dist(x, z) < 1.7: return "redsand" if WorldMap.noise(x * 0.4, z * 0.4) > 0.35 else "dirt"
	for r in REGIONS:
		if r.tile not in ["dune", "grass"] and Vector2(x - r.x, z - r.z).length() + wob < r.r:
			return r.tile if r.tile != "paving" or WorldMap.noise(x * 0.3, z * 0.3) > 0.3 else "dune"
	return "redsand" if WorldMap.noise(x * 0.045 + 20, z * 0.045) > 0.66 else "dune"
