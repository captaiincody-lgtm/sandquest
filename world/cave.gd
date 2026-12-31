class_name Cave extends Node3D
## The inside of a dungeon: its ceiling, torchlight and mood, and helpers for furnishing it. Warren and Tomb fill in `_furnish`.
## The floor and walls are the land itself (see WorldMap.CAVE).
var inside: float:            ## 0 under the open sky, 1 underground
	get: return Game.world.mood.inside
var _torches: Array[OmniLight3D] = []
var _embers: Array[Vector3] = []
var _spark := 0.0

func _ready() -> void:
	_shell()
	_furnish()

## The ceiling, and the rock on top of it unless the dungeon is "buried" and nobody will see it.
func _shell() -> void:
	var H := WorldMap.HALF
	var out := {}
	var tris := PackedVector3Array()
	var put := func(id: String, v: Array, up: Vector3, flat: bool, tint: float):
		if not out.has(id): out[id] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
		for k in [0, 1, 2, 2, 1, 3]:
			var p: Vector3 = v[k]
			out[id][0].append(p)
			out[id][1].append(up)
			out[id][2].append((Vector2(p.x, p.z) if flat else Vector2(p.x + p.z, -p.y)) / 2.0)
			out[id][3].append(Color(tint, tint, tint))
			tris.append(p)
	var C := WorldMap.CAVE
	for j in range(int(C.box.position.y) + H, int(C.box.end.y) + H):
		for i in range(maxi(2, int(C.box.position.x) + H - 1), int(C.box.end.x) + H):
			var any := false
			for c in [[0, 0], [1, 0], [0, 1], [1, 1]]: any = any or WorldMap._roof[(j + c[1]) * (WorldMap.SIZE + 1) + i + c[0]] == 1
			if not any: continue
			var hill := []
			var roof := []
			for c in [[0, 0], [1, 0], [0, 1], [1, 1]]:
				var x: int = i + c[0]
				var z: int = j + c[1]
				hill.append(Vector3(x - H, WorldMap.top(x, z), z - H))
				roof.append(Vector3(x - H, minf(WorldMap.ceiling(x - H, z - H), WorldMap.top(x, z) - 0.6), z - H))
			var n := Vector3(hill[0].y - hill[1].y, 1, hill[0].y - hill[2].y).normalized()
			if not C.get("buried", false): put.call(C.hill[1] if n.y < 0.72 else C.hill[0], hill, n, n.y >= 0.72, 0.95)
			var m := Vector3(roof[1].y - roof[0].y, -1, roof[2].y - roof[0].y).normalized()
			put.call(C.tiles[1], [roof[1], roof[0], roof[3], roof[2]], m, true, 0.85)
	# split into pieces so each only meets a few torches
	var pieces := {}
	for id in out:
		for t in range(0, out[id][0].size(), 3):
			var p: Vector3 = out[id][0][t]
			var key := Vector2i(floori(p.x / 14.0), floori(p.z / 14.0))
			if not pieces.has(key): pieces[key] = {}
			if not pieces[key].has(id): pieces[key][id] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
			for k in 4: pieces[key][id][k].append_array(out[id][k].slice(t, t + 3))
	for key in pieces: add_child(World.surface_mesh(pieces[key]))
	var body := StaticBody3D.new()
	body.collision_layer = World.PROPS
	var shape := CollisionShape3D.new()
	var mesh := ConcavePolygonShape3D.new()
	mesh.backface_collision = true
	mesh.set_faces(tris)
	shape.shape = mesh
	body.add_child(shape)
	add_child(body)

func _y(x: float, z: float) -> float: return WorldMap.height(x, z)

func _torch(b: Shapes.Batch, x: float, z: float, reach := 12.0) -> void:
	var y := _y(x, z)
	b.add("darkwood", Shapes.cyl(0.12, 0.09, 1.9, 6), x, y, z).add("metal", Shapes.cyl(0.14, 0.24, 0.26, 7), x, y + 1.85, z).add("ember", Shapes.cyl(0.19, 0.03, 0.55, 6), x, y + 2.05, z)
	for i in 3: b.add("rock", Shapes.blob(0.17, 0.8, 0), x + cos(i * 2.1) * 0.2, y + 0.05, z + sin(i * 2.1) * 0.2)
	_light(Vector3(x, y + 2.7, z), reach)
	Game.world.pillar(x, z, 0.18, y, y + 2.2)
func _brazier(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.add("brick", Shapes.cyl(0.55, 0.42, 0.7, 8), x, y, z).add("metal", Shapes.cyl(0.5, 0.78, 0.45, 9), x, y + 0.65, z).add("ember", Shapes.cyl(0.62, 0.1, 0.85, 7), x, y + 1.0, z)
	_light(Vector3(x, y + 2.3, z), 15)
	Game.world.pillar(x, z, 0.7, y, y + 1.2)
func _light(at: Vector3, reach: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color("#ff9a4a")
	l.omni_range = reach
	l.omni_attenuation = 0.9
	l.position = at
	l.visible = false
	add_child(l)
	_torches.append(l)
	_embers.append(at)

func _crate(b: Shapes.Batch, x: float, z: float, s := 0.95, turn := 0.3) -> void:
	b.add("planks", Shapes.box(s, s, s), x, _y(x, z) - 0.03, z, turn)
	Game.world.block(x, z, s / 2, s / 2, 0, _y(x, z) + s)
func _barrel(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.add("planks", Shapes.cyl(0.42, 0.42, 1.05, 9), x, y, z)
	for up in [0.14, 0.8]: b.add("metal", Shapes.cyl(0.45, 0.45, 0.09, 9), x, y + up, z)
	Game.world.pillar(x, z, 0.45, y, y + 1.05)
func _bones(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.add("bone", Shapes.blob(0.2, 0.9, 0), x, y + 0.14, z)
	for i in 4: b.add("bone", Shapes.box(0.55, 0.08, 0.08), x + cos(i * 1.9) * 0.45, y + 0.02, z + sin(i * 1.9) * 0.45, i * 1.1)
func _spike(b: Shapes.Batch, x: float, z: float, s: float) -> void:
	b.add("caverock", Shapes.cyl(0.55 * s, 0.05, 1.9 * s, 6), x, _y(x, z) - 0.1, z, s)
	Game.world.pillar(x, z, 0.4 * s, 0, _y(x, z) + 1.5 * s)
func _tent(b: Shapes.Batch, x: float, z: float, turn: float) -> void:
	b.add("hide", Shapes.roof(2.6, 1.9, 2.8), x, _y(x, z), z, turn).add("darkwood", Shapes.box(0.1, 2.2, 0.1), x + sin(turn) * 1.42, _y(x, z), z + cos(turn) * 1.42)
	Game.world.pillar(x, z, 1.35, 0, _y(x, z) + 1.6)
func _totem(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.add("darkwood", Shapes.cyl(0.16, 0.13, 2.7, 6), x, y, z).add("bone", Shapes.blob(0.34, 0.95, 0), x, y + 2.8, z).add("darkwood", Shapes.box(1.2, 0.12, 0.12), x, y + 2.1, z, 1.2)
	for s in [-1, 1]: b.add("bone", Shapes.cyl(0.1, 0.02, 0.55, 5), x, y + 2.95, z + s * 0.25, 0, s * 0.8)
	Game.world.pillar(x, z, 0.25, y, y + 2.7)

func _furnish() -> void: pass
## True if something could stand here without being in anybody's way: off the paths between rooms, and clear of ledges and gadgets.
var _taken: Array[Vector2] = []
func _clear(x: float, z: float, room := 1.5) -> bool:
	var C := WorldMap.CAVE
	var at := Vector2(x, z)
	if WorldMap.pocket(x, z) > -0.7 or _taken.any(func(q): return q.distance_to(at) < room + 0.6): return false
	if C.halls.any(func(h): return WorldMap._hall(h, x, z) < 0.5): return false
	if C.get("shelves", []).any(func(q): return absf(x - q[0]) < q[2] + 0.7 and absf(z - q[1]) < q[3] + 0.7): return false
	var info := WorldMap.info(WorldMap.id)
	for g in info.GADGETS + info.CHESTS + info.HOARDS:
		if g.has("x") and Vector2(g.x, g.z).distance_to(at) < room + (2.4 if g.get("kind", "") in ["mural", "exit", "lift"] else 1.0): return false
		for q in g.get("plates", []) + (g.at if g.get("kind", "") == "kegs" else []): if Vector2(q[0], q[1]).distance_to(at) < room + 0.8: return false
	if info.MOBS.any(func(q): return Vector2(q[2], q[3]).distance_to(at) < 1.6): return false
	return info.PILLARS.all(func(q): return Vector2(q[0], q[1]).distance_to(at) > 2.6)
## Calls `put` with spots round the edge of a room, facing its middle, wherever there's space. Returns how many it found.
func _round(r: Array, count: int, inset: float, put: Callable, turn := 0.0) -> int:
	var n := 0
	for i in count * 3:
		if n >= count: break
		var a := turn + i * 2.399
		var x: float
		var z: float
		if WorldMap.CAVE.square: # out to the wall, then a step back
			var d := Vector2.from_angle(a)
			var half := Vector2(r[2], r[5] if r.size() > 5 else r[2]) - Vector2.ONE * inset
			d *= minf(half.x / maxf(0.001, absf(d.x)), half.y / maxf(0.001, absf(d.y)))
			x = r[0] + d.x
			z = r[1] + d.y
		else:
			x = r[0] + cos(a) * (r[2] - inset)
			z = r[1] + sin(a) * (r[2] - inset)
		if not _clear(x, z): continue
		_taken.append(Vector2(x, z))
		put.call(x, z, atan2(r[0] - x, r[1] - z))
		n += 1
	return n
## Adds a finished batch, solid and without shadows.
func _lay(b: Shapes.Batch) -> void:
	Game.world.harden(b)
	var node := b.node()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _process(delta: float) -> void:
	if not Game.playing or not Game.player: return
	var at := Game.player.global_position
	var want := 1.0 if WorldMap.inside(at) else 0.0
	if not is_equal_approx(inside, want):
		Game.world.mood.inside = move_toward(inside, want, delta * 1.6)
		Game.world.mood.refresh()
	for i in _torches.size():
		var l := _torches[i]
		l.visible = at.distance_to(_embers[i]) < 38
		if l.visible: l.light_energy = 2.3 + sin(Game.time * 11 + i * 2.3) * 0.16 + sin(Game.time * 6.1 + i) * 0.2
	_spark -= delta
	if _spark <= 0 and _embers:
		_spark = 0.05
		var ember: Vector3 = _embers.pick_random()
		if ember.distance_to(at) < 26: Game.fx.burst(ember - Vector3.UP * 0.4, ["#ffc84a", "#ff8a2e"], 1, {"grav": -2.0, "speed": 0.3, "up": 1.2, "size": 0.09, "life": 0.9})
