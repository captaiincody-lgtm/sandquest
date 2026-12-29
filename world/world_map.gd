class_name WorldMap
## The hand-placed part of the world: regions, spawns, gathering areas, chests, waystones and paths.
## x runs west to east, z runs north to south. The map spans -HALF..HALF on both.
const SIZE := 320
const HALF := 160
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
	{"id": "duskwood", "name": "Duskwood", "x": -4, "z": -112, "r": 30, "tile": "deepwood", "sub": "Wolves, level 4"},
	{"id": "hollow", "name": "Howling Hollow", "x": -72, "z": -112, "r": 24, "tile": "deepwood", "sub": "Direwolves, level 6"},
	{"id": "rise", "name": "Bearclaw Rise", "x": 66, "z": -118, "r": 20, "tile": "deepwood", "sub": "Bears, level 8"},
	{"id": "stones", "name": "The Leaning Stones", "x": -74, "z": 86, "r": 14, "tile": "meadow", "sub": "Nobody remembers who leaned them"},
]

const SPAWNS := [
	{"mob": "slime", "x": 2, "z": -54, "r": 22, "count": 11},
	{"mob": "giant_rat", "x": 66, "z": -12, "r": 20, "count": 9},
	{"mob": "coyote", "x": -68, "z": -48, "r": 26, "count": 9},
	{"mob": "wolf", "x": -4, "z": -114, "r": 24, "count": 10},
	{"mob": "direwolf", "x": -73, "z": -113, "r": 19, "count": 6},
	{"mob": "bear", "x": 66, "z": -119, "r": 15, "count": 5},
	# Grubtooth Warren. Goblins only come back after `respawn` seconds, and never while you're close.
	{"mob": "goblin_warrior", "x": -103, "z": 22, "r": 4.5, "count": 2, "respawn": 150},
	{"mob": "goblin_rogue", "x": -121, "z": 18, "r": 6.5, "count": 2, "respawn": 150},
	{"mob": "goblin_warrior", "x": -121, "z": 18, "r": 6, "count": 1, "respawn": 150},
	{"mob": "goblin_ranger", "x": -123, "z": 18, "r": 5, "count": 1, "respawn": 150},
	{"mob": "goblin_rogue", "x": -112, "z": 42, "r": 5.5, "count": 3, "respawn": 150},
	{"mob": "goblin_ranger", "x": -116, "z": -7, "r": 5, "count": 3, "respawn": 150},
	{"mob": "goblin_warrior", "x": -116, "z": -5, "r": 5, "count": 1, "respawn": 150},
	{"mob": "goblin_tank", "x": -139, "z": 0, "r": 5, "count": 2, "respawn": 150},
	{"mob": "goblin_ranger", "x": -141, "z": -2, "r": 4, "count": 1, "respawn": 150},
	{"mob": "goblin_chieftain", "x": -143, "z": 33, "r": 1.5, "count": 1, "respawn": 300},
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
	{"id": "duskwood", "name": "Duskwood", "x": 5, "z": -84},
	{"id": "warren", "name": "Warren Gate", "x": -77, "z": 27.5},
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
	[[-4, -112], [30, -112], [60, -117]],
	[[-48, 30], [-66, 24], [-80, 22], [-92, 22]],
]

const TILES := ["grass", "meadow", "forest", "dirt", "path", "sand", "redsand", "gravel", "rock", "redrock", "moss", "deepwood", "cave", "caverock"]

## The goblin cave is part of the land: rooms and halls carved into a mountain, which gets its own surface on top.
## Rooms are [x, z, radius, ceiling height]. Halls join two points. The roof starts west of `mouth`.
const CAVE := {
	"id": "warren", "name": "Grubtooth Warren", "sub": "You have entered a dungeon. Goblins, levels 5 to 8", "floor": 1.0, "mouth": -93, "hall": 2.7,
	"rooms": [[-103, 22, 7, 6.5], [-121, 18, 9, 7.5], [-112, 42, 8, 6.5], [-116, -6, 8, 7], [-139, 0, 8, 7], [-141, 33, 11.5, 10]],
	"halls": [[[-80, 22], [-103, 22]], [[-103, 22], [-121, 18]], [[-121, 18], [-112, 42]], [[-121, 18], [-116, -6]], [[-116, -6], [-139, 0]], [[-139, 0], [-141, 33]]],
}

static var _h := PackedFloat32Array()
static var _t := PackedByteArray()
static var _top := PackedFloat32Array() # the land as seen from outside, with the cave still covered
static var _roof := PackedByteArray()    # 1 where a point is under the mountain
static var _cells: PackedVector4Array # path segments as ax, az, dx, dz

static var _named := {}
static func region(id: String) -> Dictionary:
	if _named.is_empty():
		var d := {}
		for r in REGIONS: d[r.id] = r
		_named = d
	return _named.get(id, {})

static func region_at(x: float, z: float) -> Dictionary:
	if roofed(x, z): return CAVE
	for r in REGIONS: if Vector2(x - r.x, z - r.z).length() < r.r: return r
	return {}

static func _to_line(x: float, z: float, a: Array, b: Array) -> float:
	var p := Vector2(x, z)
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a[0], a[1]), Vector2(b[0], b[1])))
static func _by_cave(x: float, z: float) -> bool: return x < -62 and z > -32 and z < 66
## Distance to the nearest carved room or hall. Negative inside one.
static func pocket(x: float, z: float) -> float:
	var wob := (noise(x * 0.35 + 7, z * 0.35) - 0.5) * 1.7
	var d := 1e9
	for r in CAVE.rooms: d = minf(d, Vector2(x - r[0], z - r[1]).length() - r[2] + wob)
	for h in CAVE.halls: d = minf(d, _to_line(x, z, h[0], h[1]) - CAVE.hall + wob * 0.4)
	return d
## True under the mountain, where the cave is.
static func roofed(x: float, z: float) -> bool:
	if not _by_cave(x, z) or _roof.is_empty(): return false
	return _roof[clampi(roundi(z) + HALF, 0, SIZE) * (SIZE + 1) + clampi(roundi(x) + HALF, 0, SIZE)] == 1
## True on or right beside the cave's mountain, where nothing should be placed on the surface.
static func near_cave(x: float, z: float) -> bool: return _by_cave(x, z) and x < CAVE.mouth + 6 and pocket(x, z) < 13
static func ceiling(x: float, z: float) -> float:
	var c := 4.6
	for r in CAVE.rooms: c = maxf(c, lerpf(r[3], 4.6, smoothstep(r[2] - 4.0, r[2] + 1.0, Vector2(x - r[0], z - r[1]).length())))
	return CAVE.floor + c + (noise(x * 0.5, z * 0.5) - 0.5) * 1.3
static func top(i: int, j: int) -> float: return _top[clampi(j, 0, SIZE) * (SIZE + 1) + clampi(i, 0, SIZE)]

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

static func _reaches(x: float, z: float, id: String, outer: float) -> bool:
	var r := region(id)
	return Vector2(x - r.x, z - r.z).length_squared() < pow(r.r * outer, 2)

## The shape of the land. Edit this and the REGIONS table to reshape the world.
static func _raw_height(x: float, z: float) -> float:
	var h := maxf(noise(x * 0.022 + 9, z * 0.022 + 4) * 8.0 - 2.6 + noise(x * 0.07, z * 0.07) * 1.5, -0.5)
	h = _flat(h, x, z, "hearthmere", 0.5, 0.95, 1.6)
	if _reaches(x, z, "ruins", 1.3): h = _flat(h, x, z, "ruins", 1.2 + noise(x * 0.1, z * 0.1) * 0.6, 0.75, 1.3)
	h = _flat(h, x, z, "quarry", 0.2, 0.8, 1.25)
	if _reaches(x, z, "glade", 1.3): h = _flat(h, x, z, "glade", 2.0 + noise(x * 0.08, z * 0.08), 0.7, 1.3)
	if _reaches(x, z, "flats", 1.3): h = _flat(h, x, z, "flats", 1.6 + noise(x * 0.06, z * 0.06) * 2.0, 0.7, 1.3)
	h = _flat(h, x, z, "stones", 3.4, 0.6, 1.6)
	if _reaches(x, z, "duskwood", 1.3): h = _flat(h, x, z, "duskwood", 1.8 + noise(x * 0.06, z * 0.06) * 2.6, 0.8, 1.3)
	if _reaches(x, z, "hollow", 1.3): h = _flat(h, x, z, "hollow", 0.4 + noise(x * 0.08, z * 0.08) * 1.4, 0.7, 1.3)
	if _reaches(x, z, "rise", 1.6): h = _flat(h, x, z, "rise", 4.6 + noise(x * 0.09, z * 0.09) * 1.2, 0.7, 1.6)
	if absf(x) < 48 and z > 24 and z < 112:
		var ld := Vector2(x * 0.9, z - 68.0).length() + (noise(x * 0.12, z * 0.12) - 0.5) * 5.0
		h = lerpf(-3.6, lerpf(0.0, h, smoothstep(23.0, 36.0, ld)), smoothstep(13.0, 24.0, ld))
		h = lerpf(0.1, h, smoothstep(3.5, 6.0, Vector2(x, z - 69.0).length())) # the island
		if absf(x - 1.5) < 5 and z > 40 and z < 68: # shallow causeway to it
			h = maxf(h, lerpf(-1.65, h, smoothstep(1.4, 3.0, absf(x - 1.5 - sin(z * 0.4) * 0.8))))
	var e := maxf(absf(x), absf(z)) - 140.0 + (noise(x * 0.08, z * 0.08) - 0.5) * 7.0
	if e > 0: h += pow(e / 10.0, 2) * 7.0
	if _by_cave(x, z):
		var lane := _to_line(x, z, CAVE.halls[0][0], CAVE.halls[0][1])
		h = lerpf(CAVE.floor, h, smoothstep(4.0, 13.0, Vector2(maxf(0, absf(x + 82) - 4), z - 22).length()))
		var under := maxf(pocket(x, z), x - CAVE.mouth)
		h = maxf(h, lerpf(CAVE.floor + 11.0 + noise(x * 0.12, z * 0.12) * 5.0, h, smoothstep(3.0, 11.0, under)))
		if x > CAVE.mouth: h = lerpf(CAVE.floor, h, smoothstep(2.6, 5.4, lane)) # the cutting that leads in
	return h

static func _pick_tile(x: float, z: float) -> String:
	var h := height(x, z)
	var s := slope(x, z)
	var wob := (noise(x * 0.2 + 50, z * 0.2) - 0.5) * 7.0
	var fl := region("flats")
	var red: bool = Vector2(x - fl.x, z - fl.z).length() + wob < fl.r * 1.12
	var mid := Vector2(x, z).length()
	if _by_cave(x, z) and [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(-0.4, 0.4), Vector2(0.4, 0.4)].any(func(o): return roofed(x + o.x, z + o.y)): return "caverock" if s > 0.95 else "cave"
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
	region("") # fill the lookup before the worker threads need it
	for p in PATHS: for i in p.size() - 1: _cells.append(Vector4(p[i][0], p[i][1], p[i + 1][0] - p[i][0], p[i + 1][1] - p[i][1]))
	_top = _by_rows(SIZE + 1, func(j):
		var a := PackedFloat32Array()
		for i in SIZE + 1: a.append(_raw_height(i - HALF, j - HALF))
		return a, PackedFloat32Array())
	_roof.resize(_top.size())
	_h = _top.duplicate()
	for j in range(HALF - 31, HALF + 66):
		for i in range(3, HALF + CAVE.mouth + 1):
			if pocket(i - HALF, j - HALF) >= 0: continue
			_roof[j * (SIZE + 1) + i] = 1
			_h[j * (SIZE + 1) + i] = CAVE.floor + noise(i * 0.4, j * 0.4) * 0.16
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
