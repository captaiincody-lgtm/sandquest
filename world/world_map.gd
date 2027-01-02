class_name WorldMap
## The map you are standing on. Each map is a file in world/maps/ holding its regions, spawns, chests, roads and land shape;
## dungeons are files in world/dungeons/, with rooms, traps and monsters instead. Every visit to one builds a new copy: see Delve.
## `use` loads one, and everything else asks here. x runs west to east, z runs north to south, both -HALF..HALF.
static var SIZE := 320
static var HALF := 160
static func span(which: String) -> int:
	return 400 if which == "homestead" else 320
const WATER := -1.2

const MAPS := {"hearthlands": "res://world/maps/hearthlands.gd", "sunscar": "res://world/maps/sunscar.gd", "homestead": "res://world/maps/homestead.gd", "jadewood": "res://world/maps/jadewood.gd"}
## Places that are made afresh each time you step in. KIND says what sort: a "dungeon" with tiers and a boss, a "mine" or a "course".
const DUNGEONS := {"warren": "res://world/dungeons/warren.gd", "tomb": "res://world/dungeons/tomb.gd", "mine": "res://world/dungeons/mine.gd", "course": "res://world/dungeons/course.gd", "jianmu": "res://world/dungeons/jianmu.gd", "canopy": "res://world/dungeons/canopy.gd"}
## The dungeon tier you're in, 1 to 5, or 0 anywhere else. A trip to one is written "warren:3".
static var tier := 0
static func place(trip: String) -> String: return trip.get_slice(":", 0)
static func exists(trip: String) -> bool:
	var which := place(trip)
	if MAPS.has(which): return trip == which
	if not DUNGEONS.has(which): return false
	return trip == which if kind(which) != "dungeon" else trip == which or (trip.get_slice_count(":") == 2 and trip.get_slice(":", 1) in ["1", "2", "3", "4", "5"])
## This very place, tier and all.
static func here() -> String: return "%s:%d" % [id, tier] if tier else id
static func kind(which: String) -> String: return info(which).get("KIND", "dungeon") if DUNGEONS.has(which) else "map"
static func file(which: String) -> String: return MAPS[which] if MAPS.has(which) else DUNGEONS[which]
static var _info := {}
static func info(trip: String) -> Dictionary:
	var which := place(trip)
	if not _info.has(which): _info[which] = BLANK.merged(load(file(which)).get_script_constant_map(), true)
	return _info[which]
## Every place there is, in an order all computers agree on.
static func names() -> Array: return MAPS.keys() + DUNGEONS.keys()
static func in_dungeon() -> bool: return DUNGEONS.has(id)
## The way into a dungeon from outside: which map it's on, where it is and which way it faces.
static func door(dungeon: String) -> Dictionary:
	for m in MAPS: for q in info(m).DOORS: if q.to == dungeon: return q.merged({"map": m})
	return {}
## Where you stand after stepping out of a dungeon.
static func doorstep(dungeon: String) -> Vector2:
	var q := door(dungeon)
	return Vector2(q.x, q.z) + Vector2(sin(q.turn), cos(q.turn)) * 4.5

## Where each map sits on the world map, in cards.
const PLACES := {"hearthlands": Vector2(0, 0), "sunscar": Vector2(1, 0), "homestead": Vector2(0, 1), "jadewood": Vector2(2, 0)}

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
static var DOORS := []
static var CAVE := {}      ## a dungeon's rooms. Empty outside
static var TOWN := {}
static var LAKE := Vector2.ZERO
static var KEEPERS := []
static var DIG := {}
static var BRUSH := {}
static var SKY := {}
static var STORMS := false

const TILES := ["grass", "meadow", "forest", "dirt", "path", "sand", "redsand", "gravel", "rock", "redrock", "moss", "deepwood", "cave", "caverock", "dune", "paving", "sandstone", "tombfloor", "tombwall", "jadegrass", "jademoss", "flagstone", "heartwood", "heartbark"]

static var _h := PackedFloat32Array()
static var _t := PackedByteArray()
static var _top := PackedFloat32Array() # the land as seen from outside, with the cave still covered
static var _roof := PackedByteArray()    # 1 where a point is under the mountain
static var _cells: PackedVector4Array # path segments as ax, az, dx, dz

static var _baked := {}
static var _named := {}

## What a map has none of unless its file says so.
const BLANK := {"SMITH": Vector2.ZERO, "SMITH_ID": "", "REGIONS": [], "SPAWNS": [], "GATHER": [], "STONES": [], "CHESTS": [], "PATHS": [], "PORTALS": [], "HOARDS": [], "DOORS": [], "CAVE": {}, "LAKE": Vector2.ZERO, "KEEPERS": [], "WELLS": [], "DIG": {}, "BRUSH": {}, "STORMS": false,
	"TOWN": {"x": 0, "z": 0, "r": 0}, "SKY": {"haze": "#c2dce6", "zenith": "#337ac7", "far": "#a8c2d9", "near": "#8fb5c9", "clouds": 1.0, "ramp": 0.78, "depth": 2.2, "sun": "#fff0d0", "ambient": "#cfdcf0"}}

## Switches to a map and works out its land, or takes it from memory if you've been there.
static func use(trip: String) -> void:
	var which := place(trip)
	tier = clampi(int(trip.get_slice(":", 1)), 1, 5) if DUNGEONS.has(which) and kind(which) == "dungeon" and ":" in trip else int(kind(which) == "dungeon")
	if id == which: return
	id = which
	SIZE = span(which)
	HALF = SIZE >> 1
	land = load(file(which))
	var all := info(which)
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
	DOORS = all.DOORS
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
	for m in MAPS: for s in info(m).STONES: if s.id == stone: return {"map": m, "x": s.x, "z": s.z}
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
static func _by_cave(x: float, z: float) -> bool: return CAVE.has("box") and CAVE.box.has_point(Vector2(x, z))
## How far outside a room's walls this is. Negative inside. Rooms are [x, z, half width, ceiling, floor, half length], and round
## ones are as long as they are wide.
static func _room(r: Array, x: float, z: float) -> float:
	if CAVE.square: return maxf(absf(x - r[0]) - r[2], absf(z - r[1]) - (r[5] if r.size() > 5 else r[2]))
	if r.size() <= 5: return Vector2(x - r[0], z - r[1]).length() - r[2]
	return (Vector2((x - r[0]) / r[2], (z - r[1]) / r[5]).length() - 1.0) * minf(r[2], r[5])
static func _hall(h: Array, x: float, z: float) -> float: return _to_line(x, z, h[0], h[1]) - (h[4] if h.size() > 4 else CAVE.hall)
## Distance to the nearest carved room or hall. Negative inside one.
static func pocket(x: float, z: float) -> float:
	var wob := 0.0 if CAVE.square else (noise(x * 0.35 + 7, z * 0.35) - 0.5) * 1.7
	var d := 1e9
	for r in CAVE.rooms: d = minf(d, _room(r, x, z) + wob)
	for h in CAVE.halls: d = minf(d, _hall(h, x, z) + wob * 0.4)
	return d
## True underground, in a room or a hall.
static func roofed(x: float, z: float) -> bool:
	if not _by_cave(x, z) or _roof.is_empty(): return false
	return _roof[clampi(roundi(z) + HALF, 0, SIZE) * (SIZE + 1) + clampi(roundi(x) + HALF, 0, SIZE)] == 1
static func inside(at: Vector3) -> bool: return roofed(at.x, at.z) and at.y < ceiling(at.x, at.z) + 0.5
## True where nothing should be placed on the surface, such as on a dungeon's mountain.
static func near_cave(x: float, z: float) -> bool: return land.keep_off(x, z)
## The dungeon floor's height here. Shelves and pits come first, then rooms, and halls slope from one room to the next.
## A shelf is [x, z, half width, half length, height]. With two more numbers it's a ramp: the height at its far end, and "x" or "z".
static func floor_level(x: float, z: float) -> float:
	for q in CAVE.get("shelves", []):
		if absf(x - q[0]) > q[2] or absf(z - q[1]) > q[3]: continue
		if q.size() < 7: return q[4]
		var k: float = (x - q[0]) / q[2] if q[6] == "x" else (z - q[1]) / q[3]
		return lerpf(q[4], q[5], k * 0.5 + 0.5)
	var best := 1e9
	var y: float = CAVE.floor
	for r in CAVE.rooms:
		var d := _room(r, x, z)
		if d < 0: return r[4] - _bowl(x, z)
		if d < best:
			best = d
			y = r[4]
	for h in CAVE.halls:
		var d := _hall(h, x, z)
		if d >= best: continue
		best = d
		var a := Vector2(h[0][0], h[0][1])
		var b := Vector2(h[1][0], h[1][1])
		y = lerpf(h[2], h[3], clampf((Vector2(x, z) - a).dot(b - a) / a.distance_squared_to(b), 0, 1))
	return y
## "bowl" sinks the middle of a room: [x, z, radius of the bottom, radius where the slope starts, depth].
static func _bowl(x: float, z: float) -> float:
	if not CAVE.has("bowl"): return 0.0
	var b: Array = CAVE.bowl
	return b[4] * (1.0 - clampf(inverse_lerp(b[2], b[3], Vector2(x - b[0], z - b[1]).length()), 0, 1))
static func ceiling(x: float, z: float) -> float:
	if CAVE.square:
		for r in CAVE.rooms: if _room(r, x, z) < 0.6: return r[4] + r[3]
		return floor_level(x, z) + 4.6
	var c := -1e9
	for r in CAVE.rooms: c = maxf(c, r[4] + lerpf(r[3], 4.6, smoothstep(-4.0, 1.0, _room(r, x, z)))) if _room(r, x, z) < 4.0 else c
	for h in CAVE.halls:
		if _hall(h, x, z) > 2.0: continue
		var a := Vector2(h[0][0], h[0][1])
		var b := Vector2(h[1][0], h[1][1])
		c = maxf(c, lerpf(h[2], h[3], clampf((Vector2(x, z) - a).dot(b - a) / a.distance_squared_to(b), 0, 1)) + 4.6)
	return (c if c > -1e8 else CAVE.floor + 4.6) + (noise(x * 0.5, z * 0.5) - 0.5) * 1.3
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
	if CAVE:
		var b: Rect2 = CAVE.box
		var dug: PackedFloat32Array = _by_rows(int(b.size.y), func(j):
			var a := PackedFloat32Array()
			for i in int(b.size.x):
				var x: float = b.position.x + i
				var z: float = b.position.y + j
				a.append(floor_level(x, z) + noise((x + HALF) * 0.4, (z + HALF) * 0.4) * 0.16 if pocket(x, z) < 0 else NAN)
			return a, PackedFloat32Array())
		for j in int(b.size.y): for i in int(b.size.x):
			var y: float = dug[j * int(b.size.x) + i]
			if is_nan(y): continue
			var at := (j + int(b.position.y) + HALF) * (SIZE + 1) + i + int(b.position.x) + HALF
			_roof[at] = 1
			_h[at] = y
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
