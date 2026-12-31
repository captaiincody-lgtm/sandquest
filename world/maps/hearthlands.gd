extends RefCounted
## The first map: Hearthmere and the lands around it. x runs west to east, z runs north to south.
const NAME := "The Hearthlands"
const SUB := "Levels 1 to 9"
const START := Vector2(1, 10)
const SMITH := Vector2(-9, -7)
const SMITH_ID := "brannoc"
## Everyone else with a stall. Who they are is in things/keeper.gd.
const KEEPERS := [{"id": "tilly", "x": 9.5, "z": -3.5, "turn": -0.9}, {"id": "orrin", "x": -12.5, "z": 0, "turn": 1.57}]

const REGIONS := [
	{"id": "hearthmere", "name": "Hearthmere", "x": 0, "z": 0, "r": 24, "tile": "grass", "sub": "A quiet town with a loud blacksmith"},
	{"id": "meadow", "name": "Jellygrass Meadow", "x": 2, "z": -54, "r": 27, "tile": "meadow", "sub": "Slimes, level 1"},
	{"id": "ruins", "name": "Gnawed Ruins", "x": 66, "z": -12, "r": 25, "tile": "moss", "sub": "Giant Rats, level 2"},
	{"id": "flats", "name": "Redfang Flats", "x": -66, "z": -46, "r": 32, "tile": "redsand", "sub": "Coyotes, level 3"},
	{"id": "grove", "name": "Oakwhisper Grove", "x": -58, "z": 34, "r": 24, "tile": "forest", "sub": "Lumberjacking"},
	{"id": "quarry", "name": "Old Quarry", "x": 62, "z": 50, "r": 21, "tile": "gravel", "sub": "Mining"},
	{"id": "lake", "name": "Mirror Lake", "x": 0, "z": 68, "r": 27, "tile": "grass", "sub": "Fishing"},
	{"id": "glade", "name": "Sageleaf Glade", "x": 60, "z": -76, "r": 19, "tile": "forest", "sub": "Foraging"},
	{"id": "duskwood", "name": "Duskwood", "x": -4, "z": -112, "r": 30, "tile": "deepwood", "sub": "Wolves, level 4"},
	{"id": "hollow", "name": "Howling Hollow", "x": -72, "z": -112, "r": 24, "tile": "deepwood", "sub": "Direwolves, level 6"},
	{"id": "rise", "name": "Bearclaw Rise", "x": 66, "z": -118, "r": 20, "tile": "deepwood", "sub": "Bears, level 8"},
	{"id": "moonhowl", "name": "Moonhowl Clearing", "x": -37, "z": -82, "r": 14, "tile": "deepwood", "sub": "Field boss: the Alpha Wolf, level 9. Bring friends"},
	{"id": "stones", "name": "The Leaning Stones", "x": -74, "z": 86, "r": 14, "tile": "meadow", "sub": "Nobody remembers who leaned them"},
	{"id": "gate", "name": "Sunward Gate", "x": 132, "z": 12, "r": 13, "tile": "sand", "sub": "The road ends at a door. Beyond it: level 10 and up"},
]

const SPAWNS := [
	{"mob": "slime", "x": 2, "z": -54, "r": 22, "count": 11},
	{"mob": "giant_rat", "x": 66, "z": -12, "r": 20, "count": 9},
	{"mob": "coyote", "x": -68, "z": -48, "r": 26, "count": 9},
	{"mob": "wolf", "x": -4, "z": -114, "r": 24, "count": 10},
	{"mob": "direwolf", "x": -73, "z": -113, "r": 19, "count": 6},
	{"mob": "coyote", "x": 94, "z": 34, "r": 9, "count": 4},
	{"mob": "wolf", "x": 118, "z": -4, "r": 9, "count": 4},
	{"mob": "bear", "x": 66, "z": -119, "r": 15, "count": 5},
	{"mob": "alpha_wolf", "x": -37, "z": -82, "r": 2, "count": 1, "respawn": 60, "clear": 24, "leash": 40},
	# Grubtooth Warren. Goblins only come back after `respawn` seconds, and only once you're `clear` meters away (32 unless set).
	{"mob": "goblin_warrior", "x": -103, "z": 22, "r": 4.5, "count": 2, "respawn": 150},
	{"mob": "goblin_rogue", "x": -121, "z": 18, "r": 6.5, "count": 2, "respawn": 150},
	{"mob": "goblin_warrior", "x": -121, "z": 18, "r": 6, "count": 1, "respawn": 150},
	{"mob": "goblin_ranger", "x": -123, "z": 18, "r": 5, "count": 1, "respawn": 150},
	{"mob": "goblin_rogue", "x": -112, "z": 42, "r": 5.5, "count": 3, "respawn": 150},
	{"mob": "goblin_ranger", "x": -116, "z": -7, "r": 5, "count": 3, "respawn": 150},
	{"mob": "goblin_warrior", "x": -116, "z": -5, "r": 5, "count": 1, "respawn": 150},
	{"mob": "goblin_tank", "x": -139, "z": 0, "r": 5, "count": 2, "respawn": 150},
	{"mob": "goblin_ranger", "x": -141, "z": -2, "r": 4, "count": 1, "respawn": 150},
	{"mob": "goblin_chieftain", "x": -143, "z": 33, "r": 1.5, "count": 1, "respawn": 60, "clear": 18},
]

const GATHER := [
	{"kind": "lumberjacking", "x": -58, "z": 34, "r": 19, "count": 11},
	{"kind": "mining", "x": 62, "z": 50, "r": 16, "count": 10},
	{"kind": "fishing", "x": 0, "z": 68, "r": 20, "count": 7},
	{"kind": "foraging", "x": 60, "z": -76, "r": 15, "count": 11},
	{"kind": "tin", "x": 62, "z": 50, "r": 18, "count": 5},
	{"kind": "iron", "x": 66, "z": -12, "r": 24, "count": 6},
	{"kind": "silver", "x": 66, "z": -118, "r": 19, "count": 6},
	{"kind": "perch", "x": 0, "z": 68, "r": 22, "count": 4},
	{"kind": "pike", "x": 0, "z": 68, "r": 22, "count": 4},
	{"kind": "sturgeon", "x": 0, "z": 68, "r": 22, "count": 3},
	{"kind": "redcap", "x": -58, "z": 34, "r": 21, "count": 7},
	{"kind": "moonpetal", "x": -4, "z": -112, "r": 27, "count": 8},
	{"kind": "starroot", "x": 66, "z": -118, "r": 19, "count": 6},
]

const STONES := [
	{"id": "hearthmere", "name": "Hearthmere", "x": 6, "z": 9},
	{"id": "meadow", "name": "Jellygrass Meadow", "x": -6, "z": -31},
	{"id": "ruins", "name": "Gnawed Ruins", "x": 43, "z": -7},
	{"id": "flats", "name": "Redfang Flats", "x": -45, "z": -27.5},
	{"id": "lake", "name": "Mirror Lake", "x": 24, "z": 47},
	{"id": "duskwood", "name": "Duskwood", "x": 5, "z": -84},
	{"id": "warren", "name": "Warren Gate", "x": -77, "z": 27.5},
	{"id": "gate", "name": "Sunward Gate", "x": 126, "z": 6},
]

## "y" is height above the ground, for chests that sit on top of something.
const CHESTS := [
	{"id": "c_ruins", "x": 74, "z": -24, "y": 2.6, "loot": ["mossy_band", "dye_midnight"], "coins": 60},
	{"id": "c_mesa", "x": -84, "z": -62, "y": 6, "loot": ["scout_goggles", "dye_ember"], "coins": 150},
	{"id": "c_stones", "x": -74, "z": 86, "loot": ["wayfarer_charm"], "coins": 100},
	{"id": "c_lake", "x": 0, "z": 69, "loot": ["dye_frost"], "coins": 120},
	{"id": "c_glade", "x": 69, "z": -88, "loot": ["copper_studs"], "coins": 80},
	{"id": "c_warren_den", "x": -113, "z": 47, "loot": ["echo_studs", "health_potion", "vigor_tonic"], "coins": 400},
	{"id": "c_warren_range", "x": -116.5, "z": -11, "loot": ["grubtooth_loop", "health_potion", "health_potion"], "coins": 600},
]

const PATHS := [
	[[0, 0], [2, -30], [2, -54]],
	[[0, 0], [30, 2], [58, -10]],
	[[0, 0], [-26, -14], [-48, -36]],
	[[0, 0], [-28, 14], [-48, 30]],
	[[0, 0], [14, 26], [22, 46]],
	[[22, 46], [42, 44], [56, 48]],
	[[58, -10], [54, -36], [58, -64]],
	[[2, -54], [0, -82], [-4, -112]],
	[[-4, -112], [-38, -108], [-70, -112]],
	[[2, -54], [-16, -70], [-30, -80]],
	[[-4, -112], [30, -112], [60, -117]],
	[[-48, 30], [-66, 24], [-80, 22], [-92, 22]],
	[[30, 2], [48, 18], [70, 22], [92, 16], [112, 20], [133, 12]],
]


## Doors to other maps. "turn" is the way you face when you step out. "to" is [map, portal id].
const PORTALS := [{"id": "sunward", "x": 138.5, "z": 12, "turn": -PI / 2, "to": ["sunscar", "homeward"], "text": "To the Sunscar, level 10+"}]
## Boss chests. They rise when the boss falls.
const HOARDS := [{"boss": "goblin_chieftain", "x": -147.5, "z": 33, "turn": PI / 2, "title": "the Chieftain's hoard", "sub": "His hoard rises from the floor"}]
const TOWN := {"x": 0, "z": 0, "r": 27}
const LAKE := Vector2(0, 68) # middle of the 64 x 60 sheet of water
## Tall grass that falls to any attack. It grows in patches on these tiles.
const BRUSH := {"look": "tallgrass", "patches": 130, "on": ["grass", "meadow", "forest", "deepwood", "moss"], "chips": ["#86c261", "#5f9a47", "#b6e07a"]}
const DIG := {"digging": 16, "mossy_mound": 7, "old_grave": 6, "lost_strongbox": 5}
const SKY := {"haze": "#c2dce6", "zenith": "#337ac7", "far": "#a8c2d9", "near": "#8fb5c9", "clouds": 1.0, "ramp": 0.78, "depth": 2.2, "sun": "#fff0d0", "ambient": "#cfdcf0"}
const STORMS := false

## The goblin cave is part of the land: rooms and halls carved into a mountain, which gets its own surface on top.
## Rooms are [x, z, radius, ceiling height]. Halls join two points. The roof starts west of `mouth`.
const CAVE := {
	"id": "warren", "name": "Grubtooth Warren", "sub": "You have entered a dungeon. Goblins, levels 5 to 8", "floor": 1.0, "mouth": -93, "side": 1, "hall": 2.7,
	"box": Rect2(-157, -32, 95, 98), "tiles": ["cave", "caverock"], "hill": ["forest", "rock"], "fog": "#17131f", "glow": "#c9bedb", "ambient": "#8d84b8",
	"rooms": [[-103, 22, 7, 6.5], [-121, 18, 9, 7.5], [-112, 42, 8, 6.5], [-116, -6, 8, 7], [-139, 0, 8, 7], [-141, 33, 11.5, 10]],
	"halls": [[[-80, 22], [-103, 22]], [[-103, 22], [-121, 18]], [[-121, 18], [-112, 42]], [[-121, 18], [-116, -6]], [[-116, -6], [-139, 0]], [[-139, 0], [-141, 33]]],
}

## The shape of the land. Edit this function and the REGIONS table to reshape the world.
static func raw_height(x: float, z: float) -> float:
	var h := maxf(WorldMap.noise(x * 0.022 + 9, z * 0.022 + 4) * 8.0 - 2.6 + WorldMap.noise(x * 0.07, z * 0.07) * 1.5, -0.5)
	h = WorldMap._flat(h, x, z, "hearthmere", 0.5, 0.95, 1.6)
	if WorldMap._reaches(x, z, "ruins", 1.3): h = WorldMap._flat(h, x, z, "ruins", 1.2 + WorldMap.noise(x * 0.1, z * 0.1) * 0.6, 0.75, 1.3)
	h = WorldMap._flat(h, x, z, "quarry", 0.2, 0.8, 1.25)
	if WorldMap._reaches(x, z, "glade", 1.3): h = WorldMap._flat(h, x, z, "glade", 2.0 + WorldMap.noise(x * 0.08, z * 0.08), 0.7, 1.3)
	if WorldMap._reaches(x, z, "flats", 1.3): h = WorldMap._flat(h, x, z, "flats", 1.6 + WorldMap.noise(x * 0.06, z * 0.06) * 2.0, 0.7, 1.3)
	h = WorldMap._flat(h, x, z, "stones", 3.4, 0.6, 1.6)
	if x > 100 and absf(z - 12) < 40: h = WorldMap._flat(h, x, z, "gate", 1.4, 0.8, 1.7)
	if WorldMap._reaches(x, z, "duskwood", 1.3): h = WorldMap._flat(h, x, z, "duskwood", 1.8 + WorldMap.noise(x * 0.06, z * 0.06) * 2.6, 0.8, 1.3)
	if WorldMap._reaches(x, z, "hollow", 1.3): h = WorldMap._flat(h, x, z, "hollow", 0.4 + WorldMap.noise(x * 0.08, z * 0.08) * 1.4, 0.7, 1.3)
	if WorldMap._reaches(x, z, "rise", 1.6): h = WorldMap._flat(h, x, z, "rise", 4.6 + WorldMap.noise(x * 0.09, z * 0.09) * 1.2, 0.7, 1.6)
	if absf(x) < 48 and z > 24 and z < 112:
		var ld := Vector2(x * 0.9, z - 68.0).length() + (WorldMap.noise(x * 0.12, z * 0.12) - 0.5) * 5.0
		h = lerpf(-3.6, lerpf(0.0, h, smoothstep(23.0, 36.0, ld)), smoothstep(13.0, 24.0, ld))
		h = lerpf(0.1, h, smoothstep(3.5, 6.0, Vector2(x, z - 69.0).length())) # the island
		if absf(x - 1.5) < 5 and z > 40 and z < 68: # shallow causeway to it
			h = maxf(h, lerpf(-1.65, h, smoothstep(1.4, 3.0, absf(x - 1.5 - sin(z * 0.4) * 0.8))))
	var e := maxf(absf(x), absf(z)) - 140.0 + (WorldMap.noise(x * 0.08, z * 0.08) - 0.5) * 7.0
	if e > 0: h += pow(e / 10.0, 2) * 7.0 * (smoothstep(5.0, 12.0, absf(z - 12)) if x > 100 and x < 146 else 1.0) # a gap for the gate
	if WorldMap._by_cave(x, z):
		var lane := WorldMap._to_line(x, z, CAVE.halls[0][0], CAVE.halls[0][1])
		h = lerpf(CAVE.floor, h, smoothstep(4.0, 13.0, Vector2(maxf(0, absf(x + 82) - 4), z - 22).length()))
		var under := maxf(WorldMap.pocket(x, z), x - CAVE.mouth)
		h = maxf(h, lerpf(CAVE.floor + 11.0 + WorldMap.noise(x * 0.12, z * 0.12) * 5.0, h, smoothstep(3.0, 11.0, under)))
		if x > CAVE.mouth: h = lerpf(CAVE.floor, h, smoothstep(2.6, 5.4, lane)) # the cutting that leads in
	return h

static func pick_tile(x: float, z: float) -> String:
	var h := WorldMap.height(x, z)
	var s := WorldMap.slope(x, z)
	var wob := (WorldMap.noise(x * 0.2 + 50, z * 0.2) - 0.5) * 7.0
	var fl := WorldMap.region("flats")
	var red: bool = Vector2(x - fl.x, z - fl.z).length() + wob < fl.r * 1.12
	var mid := Vector2(x, z).length()
	if s > 0.95: return "redrock" if red else "rock"
	if h < WorldMap.WATER + 0.75 and Vector2(x, z - 68).length() < 44: return "sand"
	if mid + wob * 0.3 < 6.5: return "path"
	if WorldMap.path_dist(x, z) < 1.7: return "path" if mid < 24 else ("redsand" if red else ("sand" if x > 124 else "dirt"))
	for r in REGIONS:
		if r.tile != "grass" and Vector2(x - r.x, z - r.z).length() + wob < r.r:
			if r.tile == "moss": return "moss" if WorldMap.noise(x * 0.3, z * 0.3) > 0.42 else "grass"
			return r.tile
	return "forest" if WorldMap.noise(x * 0.05 + 20, z * 0.05) > 0.62 else "grass"
