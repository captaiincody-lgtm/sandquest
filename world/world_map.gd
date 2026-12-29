class_name WorldMap
## The hand-placed part of the world: regions, spawns, gathering areas, chests, waystones and paths.
## x runs west to east, z runs north to south. The map spans -HALF..HALF on both.
const SIZE := 240
const HALF := 120
const WATER := -1.2
const SMITH := Vector2(-9, -7)

const REGIONS := [
	{"id": "hearthmere", "name": "Hearthmere", "x": 0, "z": 0, "r": 24, "tile": "grass", "sub": "A quiet town with a loud blacksmith"},
	{"id": "meadow", "name": "Jellygrass Meadow", "x": 2, "z": -54, "r": 27, "tile": "meadow", "sub": "Slimes, level 1"},
	{"id": "ruins", "name": "Gnawed Ruins", "x": 66, "z": -12, "r": 25, "tile": "moss", "sub": "Giant Rats, level 2"},
	{"id": "flats", "name": "Redfang Flats", "x": -66, "z": -46, "r": 32, "tile": "redsand", "sub": "Coyotes, level 3"},
	{"id": "grove", "name": "Oakwhisper Grove", "x": -58, "z": 34, "r": 24, "tile": "forest", "sub": "Lumberjacking"},
	{"id": "quarry", "name": "Old Quarry", "x": 62, "z": 50, "r": 21, "tile": "gravel", "sub": "Mining"},
	{"id": "lake", "name": "Mirror Lake", "x": 0, "z": 68, "r": 27, "tile": "grass", "sub": "Fishing"},
	{"id": "glade", "name": "Sageleaf Glade", "x": 60, "z": -76, "r": 19, "tile": "forest", "sub": "Foraging"},
	{"id": "stones", "name": "The Leaning Stones", "x": -74, "z": 86, "r": 14, "tile": "meadow", "sub": "Nobody remembers who leaned them"},
]

const SPAWNS := [
	{"mob": "slime", "x": 2, "z": -54, "r": 22, "count": 11},
	{"mob": "giant_rat", "x": 66, "z": -12, "r": 20, "count": 9},
	{"mob": "coyote", "x": -68, "z": -48, "r": 26, "count": 9},
]

const GATHER := [
	{"skill": "lumberjacking", "x": -58, "z": 34, "r": 19, "count": 11},
	{"skill": "mining", "x": 62, "z": 50, "r": 16, "count": 10},
	{"skill": "fishing", "x": 0, "z": 68, "r": 20, "count": 7},
	{"skill": "foraging", "x": 60, "z": -76, "r": 15, "count": 11},
]

const STONES := [
	{"id": "hearthmere", "name": "Hearthmere", "x": 6, "z": 9},
	{"id": "meadow", "name": "Jellygrass Meadow", "x": -6, "z": -31},
	{"id": "ruins", "name": "Gnawed Ruins", "x": 43, "z": -7},
	{"id": "flats", "name": "Redfang Flats", "x": -45, "z": -27.5},
	{"id": "lake", "name": "Mirror Lake", "x": 24, "z": 47},
]

## "y" is height above the ground, for chests that sit on top of something.
const CHESTS := [
	{"id": "c_ruins", "x": 74, "z": -24, "y": 2.6, "loot": ["mossy_band", "dye_midnight"], "coins": 60},
	{"id": "c_mesa", "x": -84, "z": -62, "y": 6, "loot": ["scout_goggles", "dye_ember"], "coins": 150},
	{"id": "c_stones", "x": -74, "z": 86, "loot": ["wayfarer_charm"], "coins": 100},
	{"id": "c_lake", "x": 0, "z": 69, "loot": ["dye_frost"], "coins": 120},
	{"id": "c_glade", "x": 69, "z": -88, "loot": ["copper_studs"], "coins": 80},
]

const PATHS := [
	[[0, 0], [2, -30], [2, -54]],
	[[0, 0], [30, 2], [58, -10]],
	[[0, 0], [-26, -14], [-48, -36]],
	[[0, 0], [-28, 14], [-48, 30]],
	[[0, 0], [14, 26], [22, 46]],
	[[22, 46], [42, 44], [56, 48]],
	[[58, -10], [54, -36], [58, -64]],
]

const TILES := ["grass", "meadow", "forest", "dirt", "path", "sand", "redsand", "gravel", "rock", "redrock", "moss"]

static var _h := PackedFloat32Array()
static var _t := PackedByteArray()
static var _cells: PackedVector4Array # path segments as ax, az, dx, dz

static func region(id: String) -> Dictionary:
	for r in REGIONS: if r.id == id: return r
	return {}

static func region_at(x: float, z: float) -> Dictionary:
	for r in REGIONS: if Vector2(x - r.x, z - r.z).length() < r.r: return r
	return {}

static func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return float((h ^ (h >> 16)) & 0xffffffff) / 4294967296.0

## Smooth value noise, 0 to 1.
static func noise(x: float, y: float) -> float:
	var X := floori(x)
	var Y := floori(y)
	var u := x - X
	var v := y - Y
	u = u * u * (3.0 - 2.0 * u)
	v = v * v * (3.0 - 2.0 * v)
	return lerpf(lerpf(_hash(X, Y), _hash(X + 1, Y), u), lerpf(_hash(X, Y + 1), _hash(X + 1, Y + 1), u), v)

## Distance to the nearest path, with a wobbly edge.
static func path_dist(x: float, z: float) -> float:
	var best := 1e9
	for s in _cells:
		var t := clampf(((x - s.x) * s.z + (z - s.y) * s.w) / (s.z * s.z + s.w * s.w), 0.0, 1.0)
		best = minf(best, Vector2(x - s.x - s.z * t, z - s.y - s.w * t).length())
	return best + (noise(x * 0.25, z * 0.25) - 0.5) * 2.0

static func _flat(h: float, x: float, z: float, id: String, to: float, inner: float, outer: float) -> float:
	var r := region(id)
	var d := Vector2(x - r.x, z - r.z).length()
	return h if d > r.r * outer else lerpf(to, h, smoothstep(r.r * inner, r.r * outer, d))

## The shape of the land. Edit this and the REGIONS table to reshape the world.
static func _raw_height(x: float, z: float) -> float:
	var h := maxf(noise(x * 0.022 + 9, z * 0.022 + 4) * 8.0 - 2.6 + noise(x * 0.07, z * 0.07) * 1.5, -0.5)
	h = _flat(h, x, z, "hearthmere", 0.5, 0.95, 1.6)
	h = _flat(h, x, z, "ruins", 1.2 + noise(x * 0.1, z * 0.1) * 0.6, 0.75, 1.3)
	h = _flat(h, x, z, "quarry", 0.2, 0.8, 1.25)
	h = _flat(h, x, z, "glade", 2.0 + noise(x * 0.08, z * 0.08), 0.7, 1.3)
	h = _flat(h, x, z, "flats", 1.6 + noise(x * 0.06, z * 0.06) * 2.0, 0.7, 1.3)
	h = _flat(h, x, z, "stones", 3.4, 0.6, 1.6)
	if absf(x) < 48 and z > 24 and z < 112:
		var ld := Vector2(x * 0.9, z - 68.0).length() + (noise(x * 0.12, z * 0.12) - 0.5) * 5.0
		h = lerpf(-3.6, lerpf(0.0, h, smoothstep(23.0, 36.0, ld)), smoothstep(13.0, 24.0, ld))
		h = lerpf(0.1, h, smoothstep(3.5, 6.0, Vector2(x, z - 69.0).length())) # the island
		if absf(x - 1.5) < 5 and z > 40 and z < 68: # shallow causeway to it
			h = maxf(h, lerpf(-1.65, h, smoothstep(1.4, 3.0, absf(x - 1.5 - sin(z * 0.4) * 0.8))))
	var e := maxf(absf(x), absf(z)) - 100.0 + (noise(x * 0.08, z * 0.08) - 0.5) * 7.0
	if e > 0: h += pow(e / 10.0, 2) * 7.0
	return h

static func _pick_tile(x: float, z: float) -> String:
	var h := height(x, z)
	var s := slope(x, z)
	var wob := (noise(x * 0.2 + 50, z * 0.2) - 0.5) * 7.0
	var fl := region("flats")
	var red: bool = Vector2(x - fl.x, z - fl.z).length() + wob < fl.r * 1.12
	var mid := Vector2(x, z).length()
	if s > 0.95: return "redrock" if red else "rock"
	if h < WATER + 0.75 and Vector2(x, z - 68).length() < 44: return "sand"
	if mid + wob * 0.3 < 6.5: return "path"
	if path_dist(x, z) < 1.7: return "path" if mid < 24 else ("redsand" if red else "dirt")
	for r in REGIONS:
		if r.tile != "grass" and Vector2(x - r.x, z - r.z).length() + wob < r.r:
			if r.tile == "moss": return "moss" if noise(x * 0.3, z * 0.3) > 0.42 else "grass"
			return r.tile
	return "forest" if noise(x * 0.05 + 20, z * 0.05) > 0.62 else "grass"

## Works out heights and ground types once, spread over all CPU cores.
static func bake() -> void:
	if _t.size(): return
	for p in PATHS: for i in p.size() - 1: _cells.append(Vector4(p[i][0], p[i][1], p[i + 1][0] - p[i][0], p[i + 1][1] - p[i][1]))
	_h = _by_rows(SIZE + 1, func(j):
		var a := PackedFloat32Array()
		for i in SIZE + 1: a.append(_raw_height(i - HALF, j - HALF))
		return a, PackedFloat32Array())
	_t = _by_rows(SIZE, func(j):
		var a := PackedByteArray()
		for i in SIZE: a.append(TILES.find(_pick_tile(i - HALF + 0.5, j - HALF + 0.5)))
		return a, PackedByteArray())

static func _by_rows(n: int, fn: Callable, out: Variant) -> Variant:
	var rows := []
	rows.resize(n)
	var lock := Mutex.new()
	var id := WorkerThreadPool.add_group_task(func(j):
		var a: Variant = fn.call(j)
		lock.lock()
		rows[j] = a
		lock.unlock(), n, -1, true)
	WorkerThreadPool.wait_for_group_task_completion(id)
	for r in rows: out.append_array(r)
	return out

static func vert(i: int, j: int) -> float: return _h[clampi(j, 0, SIZE) * (SIZE + 1) + clampi(i, 0, SIZE)]
static func heights() -> PackedFloat32Array: return _h
static func tile_at(x: float, z: float) -> String: return TILES[_t[clampi(floori(z) + HALF, 0, SIZE - 1) * SIZE + clampi(floori(x) + HALF, 0, SIZE - 1)]]

static func height(x: float, z: float) -> float:
	var X := clampf(x + HALF, 0.0, SIZE - 0.001)
	var Z := clampf(z + HALF, 0.0, SIZE - 0.001)
	var i := int(X)
	var j := int(Z)
	return lerpf(lerpf(vert(i, j), vert(i + 1, j), X - i), lerpf(vert(i, j + 1), vert(i + 1, j + 1), X - i), Z - j)

static func slope(x: float, z: float) -> float:
	return Vector2(height(x + 0.5, z) - height(x - 0.5, z), height(x, z + 0.5) - height(x, z - 0.5)).length()
