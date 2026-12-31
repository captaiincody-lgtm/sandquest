class_name WorldMap
## The map you are standing on. Each map is a file in world/maps/ holding its regions, spawns, chests, roads and land shape;
## `use` loads one, and everything else asks here. x runs west to east, z runs north to south, both -HALF..HALF.
const SIZE := 320
const HALF := 160
const WATER := -1.2

const MAPS := {"hearthlands": "res://world/maps/hearthlands.gd", "sunscar": "res://world/maps/sunscar.gd"}

## Where each map sits on the world map, in cards.
const PLACES := {"hearthlands": Vector2(0, 0), "sunscar": Vector2(1, 0)}

static var id := ""
static var land: GDScript
static var NAME := ""
static var SUB := ""
static var START := Vector2.ZERO
static var SMITH := Vector2.ZERO
static var SMITH_ID := ""
static var REGIONS := []
static var SPAWNS := []
static var GATHER := []
static var STONES := []
static var CHESTS := []
static var PATHS := []
static var PORTALS := []
static var HOARDS := []
static var CAVE := {}
static var TOWN := {}
static var LAKE := Vector2.ZERO
static var KEEPERS := []
static var DIG := {}
static var BRUSH := {}
static var SKY := {}
static var STORMS := false

const TILES := ["grass", "meadow", "forest", "dirt", "path", "sand", "redsand", "gravel", "rock", "redrock", "moss", "deepwood", "cave", "caverock", "dune", "paving", "sandstone", "tombfloor", "tombwall"]

static var _h := PackedFloat32Array()
static var _t := PackedByteArray()
static var _top := PackedFloat32Array() # the land as seen from outside, with the cave still covered
static var _roof := PackedByteArray()    # 1 where a point is under the mountain
static var _cells: PackedVector4Array # path segments as ax, az, dx, dz

static var _baked := {}
static var _named := {}

## Switches to a map and works out its land, or takes it from memory if you've been there.
static func use(which: String) -> void:
	if id == which: return
	id = which
	land = load(MAPS[which])
	var all := land.get_script_constant_map()
	NAME = all.NAME
	SUB = all.SUB
	START = all.START
	SMITH = all.SMITH
	SMITH_ID = all.SMITH_ID
	REGIONS = all.REGIONS
	SPAWNS = all.SPAWNS
	GATHER = all.GATHER
	STONES = all.STONES
	CHESTS = all.CHESTS
	PATHS = all.PATHS
	PORTALS = all.PORTALS
	HOARDS = all.HOARDS
	CAVE = all.CAVE
	TOWN = all.TOWN
	LAKE = all.LAKE
	KEEPERS = all.KEEPERS
	DIG = all.DIG
	BRUSH = all.BRUSH
	SKY = all.SKY
	STORMS = all.STORMS
	_named = {}
	if _baked.has(which):
		var b: Array = _baked[which]
		_h = b[0]
		_t = b[1]
		_top = b[2]
		_roof = b[3]
		_cells = b[4]
		return
	_h = PackedFloat32Array()
	_t = PackedByteArray()
	_top = PackedFloat32Array()
	_roof = PackedByteArray()
	_cells = PackedVector4Array()
	_bake()
	_baked[which] = [_h, _t, _top, _roof, _cells]

## Which map a waystone is on, and where. Empty if there's no such stone.
static func find_stone(stone: String) -> Dictionary:
	for m in MAPS: for s in load(MAPS[m]).get_script_constant_map().STONES: if s.id == stone: return {"map": m, "x": s.x, "z": s.z}
	return {}

static func region(id: String) -> Dictionary:
	if _named.is_empty():
		var d := {}
		for r in REGIONS: d[r.id] = r
		_named = d
	return _named.get(id, {})

static func region_at(x: float, z: float, y := -999.0) -> Dictionary:
	if roofed(x, z) and (y == -999.0 or y < ceiling(x, z) + 0.5): return CAVE
	for r in REGIONS: if Vector2(x - r.x, z - r.z).length() < r.r: return r
	return {}

static func _to_line(x: float, z: float, a: Array, b: Array) -> float:
	var p := Vector2(x, z)
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a[0], a[1]), Vector2(b[0], b[1])))
static func _by_cave(x: float, z: float) -> bool: return CAVE.box.has_point(Vector2(x, z))
## How far past the dungeon's door this is, going in. Negative outside.
static func depth(x: float) -> float: return (CAVE.mouth - x) * CAVE.side
## Distance to the nearest carved room or hall. Negative inside one.
static func pocket(x: float, z: float) -> float:
	if CAVE.get("square", false): # cut stone: straight walls, square rooms
		var q := 1e9
		for r in CAVE.rooms: q = minf(q, maxf(absf(x - r[0]), absf(z - r[1])) - r[2])
		for h in CAVE.halls: q = minf(q, _to_line(x, z, h[0], h[1]) - CAVE.hall)
		return q
	var wob := (noise(x * 0.35 + 7, z * 0.35) - 0.5) * 1.7
	var d := 1e9
	for r in CAVE.rooms: d = minf(d, Vector2(x - r[0], z - r[1]).length() - r[2] + wob)
	for h in CAVE.halls: d = minf(d, _to_line(x, z, h[0], h[1]) - CAVE.hall + wob * 0.4)
	return d
## True under the mountain, where the cave is.
static func roofed(x: float, z: float) -> bool:
	if not _by_cave(x, z) or _roof.is_empty(): return false
	return _roof[clampi(roundi(z) + HALF, 0, SIZE) * (SIZE + 1) + clampi(roundi(x) + HALF, 0, SIZE)] == 1
## True inside the dungeon, and not when standing on its roof.
static func inside(at: Vector3) -> bool: return roofed(at.x, at.z) and at.y < ceiling(at.x, at.z) + 0.5
## True on or right beside the cave's mountain, where nothing should be placed on the surface.
static func near_cave(x: float, z: float) -> bool:
	if CAVE.has("keep"): return CAVE.keep.has_point(Vector2(x, z))
	return _by_cave(x, z) and depth(x) > -6 and pocket(x, z) < 13
## The dungeon floor's height here. Rooms can have their own, and halls slope from one to the next.
static func floor_level(x: float, z: float) -> float:
	if not CAVE.get("square", false): return CAVE.floor
	var best := 1e9
	var y: float = CAVE.floor
	for r in CAVE.rooms:
		var d: float = maxf(absf(x - r[0]), absf(z - r[1])) - r[2]
		if d < 0: return r[4]
		if d < best:
			best = d
			y = r[4]
	for h in CAVE.halls:
		var d: float = _to_line(x, z, h[0], h[1]) - CAVE.hall
		if d >= best: continue
		best = d
		var a := Vector2(h[0][0], h[0][1])
		var b := Vector2(h[1][0], h[1][1])
		y = lerpf(h[2], h[3], clampf((Vector2(x, z) - a).dot(b - a) / a.distance_squared_to(b), 0, 1))
	return y
static func ceiling(x: float, z: float) -> float:
	var c := 4.6
	if CAVE.get("square", false):
		for r in CAVE.rooms: if maxf(absf(x - r[0]), absf(z - r[1])) < r[2] + 0.6: return r[4] + r[3]
		return floor_level(x, z) + c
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

## Works out heights and ground types once, spread over all CPU cores.
static func _bake() -> void:
	region("") # fill the lookup before the worker threads need it
	for p in PATHS: for i in p.size() - 1: _cells.append(Vector4(p[i][0], p[i][1], p[i + 1][0] - p[i][0], p[i + 1][1] - p[i][1]))
	_top = _by_rows(SIZE + 1, func(j):
		var a := PackedFloat32Array()
		for i in SIZE + 1: a.append(land.raw_height(i - HALF, j - HALF))
		return a, PackedFloat32Array())
	_roof.resize(_top.size())
	_h = _top.duplicate()
	var b: Rect2 = CAVE.box
	for j in range(int(b.position.y) + HALF, int(b.end.y) + HALF):
		for i in range(int(b.position.x) + HALF, int(b.end.x) + HALF):
			if depth(i - HALF) < 0 or pocket(i - HALF, j - HALF) >= 0: continue
			_roof[j * (SIZE + 1) + i] = 1
			_h[j * (SIZE + 1) + i] = floor_level(i - HALF, j - HALF) + noise(i * 0.4, j * 0.4) * 0.16
	for c in CAVE.get("cuts", []): # stairs under the open sky: [from, to, half width, low, high], running along x
		for j in range(int(c[0][1] - c[2]) + HALF, int(c[0][1] + c[2]) + HALF + 1):
			for i in range(int(c[0][0]) + HALF, int(c[1][0]) + HALF + 1):
				if _roof[j * (SIZE + 1) + i] == 1: continue
				_roof[j * (SIZE + 1) + i] = 2
				_h[j * (SIZE + 1) + i] = lerpf(c[3], c[4], clampf(float(i - HALF - c[0][0]) / (c[1][0] - c[0][0]), 0, 1))
	_t = _by_rows(SIZE, func(j):
		var a := PackedByteArray()
		for i in SIZE: a.append(TILES.find(_tile(i - HALF + 0.5, j - HALF + 0.5)))
		return a, PackedByteArray())

static func _tile(x: float, z: float) -> String:
	if _by_cave(x, z):
		for o in [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(-0.4, 0.4), Vector2(0.4, 0.4)]: if roofed(x + o.x, z + o.y): return CAVE.tiles[1 if slope(x, z) > 0.95 else 0]
	return land.pick_tile(x, z)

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

## Exact height of the ground's triangles, which is what bodies stand on. `height` is a smooth version of this.
static func ground(x: float, z: float) -> float:
	var X := clampf(x + HALF, 0.0, SIZE - 0.001)
	var Z := clampf(z + HALF, 0.0, SIZE - 0.001)
	var i := int(X)
	var j := int(Z)
	var u := X - i
	var v := Z - j
	if u + v < 1.0: return vert(i, j) + (vert(i + 1, j) - vert(i, j)) * u + (vert(i, j + 1) - vert(i, j)) * v
	return vert(i + 1, j + 1) + (vert(i, j + 1) - vert(i + 1, j + 1)) * (1.0 - u) + (vert(i + 1, j) - vert(i + 1, j + 1)) * (1.0 - v)

## Physics can squeeze a body through steep rock and out under the floor. Given where it was and where it ended up,
## this returns a spot that isn't inside the ground.
static func keep_out(was: Vector3, now: Vector3) -> Vector3:
	if now.y > ground(now.x, now.z) - 0.2: return now
	var floor_y := ground(was.x, was.z)
	if was.y > floor_y - 0.2: return Vector3(was.x, maxf(now.y, floor_y + 0.02), was.z)
	return Vector3(now.x, ground(now.x, now.z) + 0.05, now.z) # already under, so come up for air

static func slope(x: float, z: float) -> float:
	return Vector2(height(x + 0.5, z) - height(x - 0.5, z), height(x, z + 0.5) - height(x, z - 0.5)).length()
