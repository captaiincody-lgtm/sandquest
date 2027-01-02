extends RefCounted
## The third map: a quiet meadow south of the Hearthlands, with room for one very large house. Nothing here wants to fight you.
## The house is things/home.gd, and what it costs is data/house.gd.
const NAME := "Greenhollow"
const SUB := "No monsters. Build your house here"
const START := Vector2(0, -130)
const PLOT := Vector2(0, 2)       ## the middle of the great hall. Its front door looks north, at the road

const REGIONS := [
	{"id": "firbank", "name": "Firbank Ridge", "x": -142, "z": 127, "r": 23, "tile": "grass", "sub": "Duskpine and elm"},
	{"id": "larkspur", "name": "Larkspur Wood", "x": 144, "z": -112, "r": 21, "tile": "grass", "sub": "Oak and maple"},
	{"id": "plot", "name": "The Plot", "x": 0, "z": 0, "r": 34, "tile": "meadow", "sub": "Your house goes here"},
	{"id": "greengate", "name": "Greenhollow Gate", "x": 0, "z": -132, "r": 13, "tile": "meadow", "sub": "Back to the Hearthlands"},
	{"id": "orchard", "name": "The Old Orchard", "x": -82, "z": -30, "r": 24, "tile": "grass", "sub": "Oaks and elms"},
	{"id": "stonefield", "name": "Ploughbreaker Field", "x": 84, "z": -34, "r": 24, "tile": "grass", "sub": "Fieldstone"},
	{"id": "pond", "name": "Duckless Pond", "x": 62, "z": 70, "r": 22, "tile": "grass", "sub": "Trout"},
	{"id": "maples", "name": "Redmaple Row", "x": -66, "z": 72, "r": 24, "tile": "grass", "sub": "Redmaples"},
]
const SPAWNS := []
const GATHER := [
	{"kind": "duskpine", "x": -142, "z": 127, "r": 21, "count": 14},
	{"kind": "elm", "x": -142, "z": 127, "r": 21, "count": 7},
	{"kind": "lumberjacking", "x": 144, "z": -112, "r": 20, "count": 13},
	{"kind": "redmaple", "x": 144, "z": -112, "r": 20, "count": 7},
	{"kind": "lumberjacking", "x": -82, "z": -30, "r": 22, "count": 14},
	{"kind": "elm", "x": -82, "z": -30, "r": 23, "count": 9},
	{"kind": "fieldstone", "x": 84, "z": -34, "r": 22, "count": 18},
	{"kind": "redmaple", "x": -66, "z": 72, "r": 22, "count": 12},
	{"kind": "fishing", "x": 62, "z": 70, "r": 16, "count": 5},
	{"kind": "foraging", "x": 40, "z": -90, "r": 26, "count": 14},
]
const STONES := [{"id": "greenhollow", "name": "Greenhollow", "x": 7, "z": -30}]
const PATHS := [
	[[-46, 10], [-89, 66], [-117, 115], [-142, 127]],
	[[44, -40], [77, -82], [114, -87], [144, -112]],
	[[0, -138], [0, -100], [3, -60], [0, -22]],
	[[0, -40], [-40, -38], [-72, -32]],
	[[2, -44], [44, -40], [72, -36]],
	[[-30, -38], [-46, 10], [-58, 54]],
	[[36, -41], [48, 10], [56, 50]],
]
const PORTALS := [{"id": "greengate", "x": 0, "z": -138.5, "turn": 0.0, "to": ["hearthlands", "greenway"], "text": "To the Hearthlands"}]
const TOWN := {"x": 0, "z": 0, "r": 36}
const LAKE := Vector2(62, 70)
const BRUSH := {"look": "tallgrass", "patches": 60, "on": ["grass"], "chips": ["#86c261", "#5f9a47", "#b6e07a"]}
const DIG := {"digging": 5, "mossy_mound": 2}
const SKY := {"haze": "#d4ecdc", "zenith": "#3a8ad8", "far": "#a8d0c0", "near": "#8cc8a8", "clouds": 1.0, "ramp": 0.78, "depth": 2.0, "sun": "#fff4d8", "ambient": "#d8e6ee"}

## Nothing grows or gets buried where the house goes.
static func keep_off(x: float, z: float) -> bool: return maxf(absf(x), absf(z)) < 34

static func raw_height(x: float, z: float) -> float:
	var h := 0.6 + WorldMap.noise(x * 0.016 + 40, z * 0.016 + 12) * 5.0 + WorldMap.noise(x * 0.06, z * 0.06) * 0.6
	h = lerpf(1.0, h, smoothstep(33.0, 52.0, maxf(absf(x), absf(z))))
	h = WorldMap._flat(h, x, z, "greengate", 1.2, 0.8, 1.8)
	h = lerpf(minf(h, 3.0), h, smoothstep(2.0, 12.0, WorldMap.path_dist(x, z)))
	var od := Vector2(x - LAKE.x, z - LAKE.y).length() + (WorldMap.noise(x * 0.14, z * 0.14) - 0.5) * 5.0
	if od < 40:
		h = lerpf(0.0, h, smoothstep(20.0, 36.0, od))
		h = lerpf(-2.5, h, smoothstep(12.0, 21.0, od))
	var e := maxf(absf(x), absf(z)) - 180.0 + (WorldMap.noise(x * 0.08, z * 0.08) - 0.5) * 7.0
	if e > 0: h += pow(e / 10.0, 2) * 7.0 * (smoothstep(5.0, 12.0, absf(x)) if z < -100 and z > -146 else 1.0)
	return h

static func pick_tile(x: float, z: float) -> String:
	if WorldMap.slope(x, z) > 0.95: return "rock"
	if WorldMap.height(x, z) < WorldMap.WATER + 0.7 and Vector2(x - LAKE.x, z - LAKE.y).length() < 30: return "sand"
	if WorldMap.path_dist(x, z) < 1.6: return "dirt"
	var wob := (WorldMap.noise(x * 0.2 + 50, z * 0.2) - 0.5) * 9.0
	for r in REGIONS: if r.tile == "grass" and Vector2(x - r.x, z - r.z).length() + wob < r.r: return "grass"
	return "meadow" if WorldMap.noise(x * 0.03 + 8, z * 0.03 + 3) > 0.2 else "grass"
