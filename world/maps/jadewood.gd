extends RefCounted
## The fourth map: the Jadewood, for level 20 and up. A forest so tall and so thick that nobody under it has ever seen the sky.
## You arrive from the desert in the west. The Jianmu, the tree that holds everything else up, stands in the east.
const NAME := "The Jadewood"
const SUB := "Level 20 and up"
const START := Vector2(-131, 6)
const SMITH := Vector2(-94, -5)
const SMITH_ID := "meilin"
const KEEPERS := [{"id": "ping", "x": -74, "z": -5, "turn": -0.5}, {"id": "shen", "x": -95, "z": 18, "turn": 2.3}]

## The Offering Well: middle, how wide its rim is and how high. What it does is in things/offering_well.gd.
const WELLS := [{"x": -96.5, "z": 8.5, "r": 2.5, "rim": 0.5}]
const REGIONS := [
	{"id": "jadebrook", "name": "Jadebrook", "x": -84, "z": 6, "r": 25, "tile": "jadegrass", "sub": "Lanterns, tea, and something down the middle of the square"},
	{"id": "moongate", "name": "Moon Gate", "x": -132, "z": 6, "r": 13, "tile": "jadegrass", "sub": "The road back to the Sunscar"},
	{"id": "whisper", "name": "Whispering Bamboo", "x": -44, "z": -66, "r": 28, "tile": "jadegrass", "sub": "Jingwei, level 21. Mind the pebbles"},
	{"id": "hollow", "name": "Talisman Hollow", "x": -46, "z": 80, "r": 27, "tile": "jademoss", "sub": "Wupo, level 24. She knew you were coming"},
	{"id": "pond", "name": "Moonmirror Pond", "x": 10, "z": 4, "r": 26, "tile": "jadegrass", "sub": "Fishing. It reflects a moon you can't see"},
	{"id": "shrine", "name": "Shrine of the Four Guardians", "x": 66, "z": 36, "r": 31, "tile": "jadegrass", "sub": "Sacred Beasts, level 26 to 28, and very good hot springs"},
	{"id": "weald", "name": "The Gnarled Weald", "x": 34, "z": -98, "r": 31, "tile": "jademoss", "sub": "Shuyao, level 29. Some of the trees are listening"},
	{"id": "foxfire", "name": "Foxfire Glade", "x": 114, "z": 112, "r": 20, "tile": "jademoss", "sub": "Field boss: Jiuwei, level 30. It's snowing in here"},
	{"id": "galecrest", "name": "Galecrest Terrace", "x": 112, "z": -108, "r": 20, "tile": "flagstone", "sub": "Field boss: Dijiang, level 31. Hold on to something"},
	{"id": "jianmu", "name": "The Jianmu", "x": 122, "z": -10, "r": 25, "tile": "jademoss", "sub": "The tree that holds the sky up. It's hollow"},
	{"id": "ladder", "name": "The Ladder Tree", "x": -3, "z": -69, "r": 13, "tile": "jademoss", "sub": "Somebody hammered rungs into it. They only go up"},
	{"id": "jadecut", "name": "Jadecut Terraces", "x": -112, "z": -88, "r": 18, "tile": "gravel", "sub": "Mining"},
	{"id": "mistgarden", "name": "Mistgarden", "x": -112, "z": 92, "r": 17, "tile": "jademoss", "sub": "Foraging"},
	{"id": "hermitage", "name": "The Empty Hermitage", "x": -34, "z": -130, "r": 11, "tile": "jadegrass", "sub": "The kettle is still warm"},
	{"id": "teahouse", "name": "Teahouse at the End of the Road", "x": 36, "z": 126, "r": 12, "tile": "jadegrass", "sub": "Closed for the century"},
]

## The guardians each keep to their own side of the shrine.
const SPAWNS := [
	{"mob": "jingwei", "x": -44, "z": -66, "r": 25, "count": 12},
	{"mob": "wupo", "x": -46, "z": 80, "r": 23, "count": 9},
	{"mob": "white_tiger", "x": 45, "z": 36, "r": 6, "count": 2},
	{"mob": "azure_dragon", "x": 87, "z": 36, "r": 6, "count": 2},
	{"mob": "vermilion_bird", "x": 66, "z": 57, "r": 6, "count": 2},
	{"mob": "black_tortoise", "x": 66, "z": 15, "r": 6, "count": 2},
	{"mob": "shuyao", "x": 34, "z": -98, "r": 27, "count": 8},
	{"mob": "nine_tails", "x": 114, "z": 112, "r": 2, "count": 1, "respawn": 90, "clear": 30, "leash": 48},
	{"mob": "dijiang", "x": 112, "z": -108, "r": 2, "count": 1, "respawn": 90, "clear": 30, "leash": 48},
]

const GATHER := [
	{"kind": "jade", "x": -112, "z": -88, "r": 16, "count": 10},
	{"kind": "cinnabar", "x": -112, "z": -88, "r": 19, "count": 6},
	{"kind": "cinnabar", "x": 66, "z": 36, "r": 30, "count": 4},
	{"kind": "moonsilver", "x": 34, "z": -98, "r": 30, "count": 5},
	{"kind": "moonsilver", "x": 112, "z": -108, "r": 24, "count": 4},
	{"kind": "dragonvein", "x": 112, "z": -108, "r": 27, "count": 5},
	{"kind": "dragonvein", "x": 114, "z": 112, "r": 25, "count": 4},
	{"kind": "moon_koi", "x": 10, "z": 4, "r": 22, "count": 3},
	{"kind": "immortal_peach", "x": -34, "z": -130, "r": 15, "count": 4},
	{"kind": "immortal_peach", "x": -2, "z": -62, "r": 17, "count": 5},
	{"kind": "jadefin", "x": 10, "z": 4, "r": 22, "count": 6},
	{"kind": "lanternfish", "x": 10, "z": 4, "r": 22, "count": 4},
	{"kind": "dragonfish", "x": 10, "z": 4, "r": 22, "count": 3},
	{"kind": "lingzhi", "x": -112, "z": 92, "r": 15, "count": 10},
	{"kind": "ginseng", "x": -112, "z": 92, "r": 18, "count": 5},
	{"kind": "ginseng", "x": -46, "z": 80, "r": 26, "count": 5},
	{"kind": "snow_lotus", "x": 66, "z": 36, "r": 29, "count": 5},
	{"kind": "snow_lotus", "x": 114, "z": 112, "r": 24, "count": 4},
]

const STONES := [
	{"id": "moongate", "name": "Moon Gate", "x": -128, "z": 12},
	{"id": "jadebrook", "name": "Jadebrook", "x": -76, "z": 15},
	{"id": "moonpond", "name": "Moonmirror Pond", "x": -14, "z": 26},
	{"id": "fourguard", "name": "Shrine of the Four Guardians", "x": 33, "z": 40},
	{"id": "weald", "name": "The Gnarled Weald", "x": 26, "z": -63},
	{"id": "foxfire", "name": "Foxfire Glade", "x": 90, "z": 96},
	{"id": "galecrest", "name": "Galecrest Terrace", "x": 88, "z": -92},
]

const CHESTS := [
	{"id": "c_jade_pond", "x": 10, "z": 4, "loot": ["moongate_pendant", "spirit_potion", "spirit_potion"], "coins": 60000},
	{"id": "c_jade_hermit", "x": -38, "z": -134, "loot": ["hermits_spectacles", "spirit_tonic"], "coins": 45000},
	{"id": "c_jade_tea", "x": 40, "z": 130.5, "loot": ["tea_masters_studs", "crane_tea"], "coins": 45000},
	{"id": "c_jade_stump", "x": -132, "z": -36, "y": 8.6, "loot": ["purse_huge", "purse_huge", "spirit_potion", "tiger_balm"], "coins": 80000},
]

const PATHS := [
	[[-134, 6], [-110, 8], [-84, 6]],
	[[-84, 6], [-58, 10], [-30, 26], [-8, 36], [18, 38], [40, 36], [58, 36]],
	[[-52, 13.4], [-50, -12], [-46, -40]],
	[[-30, 26], [-38, 44], [-44, 60]],
	[[-50, -12], [-20, -34], [8, -44], [24, -60], [30, -76]],
	[[8, -44], [44, -36], [74, -28], [94, -18]],
	[[74, -28], [80, -58], [86, -82], [100, -98]],
	[[58, 62], [72, 80], [88, 94], [102, 104]],
	[[66, 48], [60, 60], [58, 62]],
	[[-84, 6], [-92, -24], [-104, -50], [-110, -74]],
	[[-84, 6], [-94, 36], [-106, 60], [-110, 78]],
	[[8, -44], [4, -52], [0, -60]],
	[[-44, -40], [-44, -88], [-36, -118]],
	[[-8, 36], [6, 70], [24, 100], [33, 116]],
]

const PORTALS := [{"id": "moongate", "x": -138.5, "z": 6, "turn": PI / 2, "to": ["sunscar", "eastward"], "text": "To the Sunscar"}]
const DOORS := [{"to": "jianmu", "x": -84, "z": 6, "turn": -PI / 2}, {"to": "canopy", "x": -2, "z": -66, "turn": 0.4}]
const TOWN := {"x": -84, "z": 6, "r": 30}
const LAKE := Vector2(10, 4)
const BRUSH := {"look": "jadebrush", "patches": 150, "on": ["jadegrass", "jademoss"], "chips": ["#2f9a5c", "#6cd87c", "#1f6a4a"]}
const DIG := {"ancestor_urn": 12, "talisman_chest": 7, "emperors_cache": 5, "dragon_hoard": 4}
## "leaves" closes the sky over with branches: see world/sky.gdshader.
const SKY := {"haze": "#699c82", "zenith": "#1f4a3c", "far": "#3f6e62", "near": "#2c5450", "clouds": 0.0, "ramp": 0.6, "depth": 1.25, "sun": "#f2ffc8", "ambient": "#a8dcc4", "light": 0.58, "leaves": 1.0}

## Hot springs: [x, z, radius]. Standing in one mends you, as long as nothing's after you.
const SPRINGS := [[50, 20, 4.4], [56, 13.5, 2.6], [83, 20, 3.8], [84, 54, 4.6], [78, 60, 2.6], [47, 54, 3.6]]
const TREE := Vector2(122, -10)   ## the Jianmu
const GIRTH := 14.0

static func keep_off(x: float, z: float) -> bool: return Vector2(x, z).distance_to(TREE) < 21.0

## No tall grass in the springs or on the floor of the forge.
static func bare(x: float, z: float) -> bool:
	return Vector2(x, z).distance_to(SMITH + Vector2(-3, -3.4)) < 6.5 or SPRINGS.any(func(s): return Vector2(x - s[0], z - s[1]).length() < s[2] + 1.0)

static func raw_height(x: float, z: float) -> float:
	var h := 0.9 + WorldMap.noise(x * 0.018 + 11, z * 0.018 + 63) * 6.5 + WorldMap.noise(x * 0.07 + 5, z * 0.07) * 0.9
	var ridge := 1.0 - absf(2.0 * WorldMap.noise(x * 0.03 + 9, z * 0.03 + 40) - 1.0) # old roots, long since grown over
	h += pow(ridge, 6.0) * 2.4
	h = lerpf(minf(h, 2.6), h, smoothstep(2.0, 14.0, WorldMap.path_dist(x, z)))
	h = WorldMap._flat(h, x, z, "jadebrook", 1.0, 0.95, 1.5)
	h = WorldMap._flat(h, x, z, "moongate", 1.2, 0.8, 1.7)
	if WorldMap._reaches(x, z, "whisper", 1.3): h = WorldMap._flat(h, x, z, "whisper", 1.6 + WorldMap.noise(x * 0.08, z * 0.08) * 1.8, 0.7, 1.3)
	if WorldMap._reaches(x, z, "hollow", 1.35): h = WorldMap._flat(h, x, z, "hollow", 0.3 + WorldMap.noise(x * 0.09, z * 0.09) * 1.0, 0.8, 1.35)
	h = WorldMap._flat(h, x, z, "shrine", 2.4, 0.95, 1.35)
	if WorldMap._reaches(x, z, "weald", 1.3): h = WorldMap._flat(h, x, z, "weald", 1.2 + WorldMap.noise(x * 0.1, z * 0.1) * 1.6, 0.75, 1.3)
	h = WorldMap._flat(h, x, z, "foxfire", 1.8, 0.95, 1.5)
	h = WorldMap._flat(h, x, z, "galecrest", 6.5, 0.95, 1.9)
	h = WorldMap._flat(h, x, z, "jianmu", 2.0, 0.9, 1.3)
	if WorldMap._reaches(x, z, "jadecut", 1.4): h = WorldMap._flat(h, x, z, "jadecut", 1.0 + floorf(clampf((-76 - z) / 6.0, 0, 3)) * 1.1, 0.85, 1.4)
	if WorldMap._reaches(x, z, "mistgarden", 1.3): h = WorldMap._flat(h, x, z, "mistgarden", 0.8 + WorldMap.noise(x * 0.1, z * 0.1) * 0.7, 0.7, 1.3)
	h = WorldMap._flat(h, x, z, "ladder", 1.8, 0.9, 1.5)
	h = WorldMap._flat(h, x, z, "hermitage", 2.0, 0.8, 1.6)
	h = WorldMap._flat(h, x, z, "teahouse", 1.6, 0.8, 1.6)
	var od := Vector2(x - LAKE.x, z - LAKE.y).length()
	if od < 36:
		od += (WorldMap.noise(x * 0.14, z * 0.14) - 0.5) * 4.0
		h = lerpf(0.2, h, smoothstep(23.0, 34.0, od))
		h = lerpf(-2.4, h, smoothstep(17.5, 23.0, od))
		h = lerpf(-7.5, h, smoothstep(7.0, 12.0, od))
	var e := maxf(absf(x), absf(z)) - 140.0 + (WorldMap.noise(x * 0.08, z * 0.08) - 0.5) * 7.0
	if e > 0: h += pow(e / 10.0, 2) * 8.0 * (smoothstep(5.0, 12.0, absf(z - 6)) if x < -100 and x > -146 else 1.0)
	return h

static func pick_tile(x: float, z: float) -> String:
	var s := WorldMap.slope(x, z)
	if s > 1.05: return "rock"
	var od := Vector2(x - LAKE.x, z - LAKE.y).length()
	if od < 30 and WorldMap.height(x, z) < WorldMap.WATER + 0.5: return "moss"
	var wob := (WorldMap.noise(x * 0.2 + 50, z * 0.2) - 0.5) * 9.0
	if Vector2(x - TOWN.x, z - TOWN.z).length() + wob * 0.25 < 10.5: return "flagstone"
	var g := Vector2(x - 66, z - 36)
	if g.length() + wob * 0.3 < 10.5 or (absf(g.length() - 21.0) < 1.3 and WorldMap.noise(x * 0.5, z * 0.5) > 0.32): return "flagstone"
	if (absf(g.x) < 1.7 or absf(g.y) < 1.7) and g.length() < 21: return "flagstone" if WorldMap.noise(x * 0.5, z * 0.5) > 0.25 else "jadegrass"
	if WorldMap.path_dist(x, z) < 1.5: return "flagstone" if WorldMap.noise(x * 0.35, z * 0.35) > 0.36 else "deepwood"
	for r in REGIONS:
		if r.tile not in ["jadegrass"] and Vector2(x - r.x, z - r.z).length() + wob < r.r: return r.tile if r.tile != "flagstone" or WorldMap.noise(x * 0.3, z * 0.3) > 0.3 else "jadegrass"
	return "jademoss" if WorldMap.noise(x * 0.035 + 20, z * 0.035 + 4) > 0.6 else "jadegrass"
