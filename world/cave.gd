class_name Cave extends Node3D
## A dungeon built into the land. The shell, light and announcements work for any map's CAVE; `_furnish` fills in this one.
## Grubtooth Warren: the mountain over the cave, its ceiling, furniture and torchlight, and the change of mood inside.
## The floor and walls are part of the land itself (see WorldMap.CAVE), so you just walk in.
var inside: float:            ## 0 outside, 1 deep inside
	get: return Game.world.mood.inside
var _torches: Array[OmniLight3D] = []
var _embers: Array[Vector3] = []
var _entered := false
var _spark := 0.0

func _ready() -> void:
	_shell()
	_furnish()

## Mountain top, ceiling, and the rock face above the entrance.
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
			if minf(WorldMap.depth(i - H), WorldMap.depth(i + 1 - H)) < 0: continue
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
			put.call(C.hill[1] if n.y < 0.72 else C.hill[0], hill, n, n.y >= 0.72, 0.95)
			var m := Vector3(roof[1].y - roof[0].y, -1, roof[2].y - roof[0].y).normalized()
			put.call(C.tiles[1], [roof[1], roof[0], roof[3], roof[2]], m, true, 0.85)
			if WorldMap.depth(i + (1 if C.side > 0 else 0) - H) == 0: # the face over the door
				if C.side > 0: put.call(C.hill[1], [hill[1], roof[1], hill[3], roof[3]], Vector3.RIGHT, false, 0.8)
				else: put.call(C.hill[1], [hill[2], roof[2], hill[0], roof[0]], Vector3.LEFT, false, 0.9)
			for e in [[0, 1], [1, 3], [3, 2], [2, 0]]: # over the way out to an open stair
				var open := 0
				for k in e:
					var g: int = WorldMap._roof[(j + k / 2) * (WorldMap.SIZE + 1) + i + k % 2]
					open = -9 if g == 1 else open + int(g == 2)
				if open == 2:
					put.call(C.hill[1], [hill[e[0]], roof[e[0]], hill[e[1]], roof[e[1]]], Vector3.UP, false, 0.9)
					put.call(C.hill[1], [hill[e[1]], roof[e[1]], hill[e[0]], roof[e[0]]], Vector3.UP, false, 0.9)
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

func _furnish() -> void:
	var b := Shapes.Batch.new()
	# Gate: timber frame, skulls and torches either side
	var mx: float = WorldMap.CAVE.mouth + 0.6
	var y := _y(mx + 2, 22)
	for s in [-1, 1]:
		b.add("darkwood", Shapes.box(0.5, 4.6, 0.5), mx, y - 0.2, 22 + s * 2.75).add("darkwood", Shapes.box(0.3, 1.7, 0.3), mx, y + 3.1, 22 + s * 2.1, 0, s * 0.8)
		Game.world.block(mx, 22 + s * 2.75, 0.3, 0.3, 0, 6)
	b.add("darkwood", Shapes.box(0.6, 0.55, 7), mx, y + 4.2, 22).add("bone", Shapes.blob(0.5, 0.95, 0), mx + 0.35, y + 4.5, 22)
	Game.world.block(mx, 22, 0.45, 3.5, y + 3.7, y + 5.2)
	for s in [-1, 1]: b.add("bone", Shapes.cyl(0.14, 0.02, 1.0, 5), mx + 0.35, y + 4.75, 22 + s * 0.4, 0, s * 0.9)
	_torch(b, -89.6, 19.6)
	_torch(b, -89.6, 24.4)
	_totem(b, -84, 18.2)
	_totem(b, -84, 25.8)
	# 1 Gatehouse
	_torch(b, -103, 27.2)
	_torch(b, -101, 17)
	_crate(b, -99.6, 26.6)
	_crate(b, -100.7, 27.3, 0.8, 0.9)
	_barrel(b, -106.2, 17.2)
	_bones(b, -105, 24.5)
	# 2 Great hall, round a cooking fire
	_brazier(b, -121, 18)
	for a in [0.6, 2.6, 4.2]: b.add("planks", Shapes.box(2.2, 0.35, 0.5), -121 + cos(a) * 3, _y(-121, 18) + 0.1, 18 + sin(a) * 3, -a + PI / 2)
	_tent(b, -126.6, 13.6, 0.8)
	_tent(b, -127, 22, 1.9)
	_torch(b, -116.6, 24.2)
	_barrel(b, -114.8, 13.2)
	_bones(b, -118.5, 13)
	# 3 Rogues' den
	_torch(b, -107, 45)
	_torch(b, -117, 40)
	_tent(b, -116, 46, 2.4)
	for q in [[-108.6, 47.2, 1.0], [-107.6, 46.6, 0.8], [-106.4, 40, 0.95]]: _crate(b, q[0], q[1], q[2], q[2] * 3)
	_barrel(b, -115.8, 37)
	# 4 Archery range
	_torch(b, -111, -9.6)
	_torch(b, -121, -9)
	for q in [[-119.5, -12], [-113.5, -12.2]]:
		var ty := _y(q[0], q[1])
		b.add("planks", Shapes.cyl(0.8, 0.8, 0.2, 12), q[0], ty + 1.3, q[1], 0, PI / 2).add("roof", Shapes.cyl(0.5, 0.5, 0.06, 12), q[0], ty + 1.3, q[1] + 0.2, 0, PI / 2).add("plaster", Shapes.cyl(0.22, 0.22, 0.06, 10), q[0], ty + 1.3, q[1] + 0.26, 0, PI / 2).add("darkwood", Shapes.box(0.15, 1.4, 0.15), q[0], ty, q[1] - 0.1)
		Game.world.pillar(q[0], q[1], 0.5, 0, ty + 2)
	_crate(b, -110, -3.4)
	_spike(b, -122, -3.4, 1.0)
	# 5 Guard post
	_torch(b, -143.6, -4)
	_torch(b, -135, -5)
	_torch(b, -141.8, 5.4)
	for q in [[-145, 0.5, 1.2], [-144.6, 2.2, 0.8], [-133.6, 4, 0.9]]: _spike(b, q[0], q[1], q[2])
	_barrel(b, -139, -6.4)
	_barrel(b, -138, -6.8)
	_bones(b, -136.4, 2.6)
	_torch(b, -138, 14.5, 9)
	# 6 Throne room
	for q in [[-135, 26], [-135, 40], [-147, 25.5], [-147, 40.5]]: _brazier(b, q[0], q[1])
	var ty := _y(-150.6, 33)
	b.add("brick", Shapes.box(2.4, 0.5, 5), -150.4, ty - 0.1, 33).add("darkwood", Shapes.box(1.3, 0.9, 1.7), -150.7, ty + 0.4, 33).add("hide", Shapes.box(0.4, 2.8, 2), -151.3, ty + 0.4, 33)
	for s in [-1, 1]:
		b.add("bone", Shapes.cyl(0.2, 0.03, 2.2, 6), -151.2, ty + 2.6, 33 + s * 0.9, 0, s * 0.4).add("gold", Shapes.box(1.2, 0.16, 0.24), -150.6, ty + 1.3, 33 + s * 0.85)
		_totem(b, -149.8, 33 + s * 3.8)
	Game.world.block(-150.6, 33, 1.2, 1.6, 0, ty + 3)
	for q in [[-139, 42.6], [-144, 42.8], [-146, 23.8]]: _bones(b, q[0], q[1])
	for q in [[-148.6, 29.6, 0.5], [-148.9, 36.6, 0.42]]: b.add("gold", Shapes.blob(q[2] + 0.35, q[2], 1), q[0], _y(q[0], q[1]), q[1])
	# hall spikes
	for q in [[-129.6, -5.4, 0.7], [-127, 0.6, 0.6], [-137.3, 9.5, 0.7]]: if WorldMap.pocket(q[0], q[1]) > -1.4: _spike(b, q[0], q[1], q[2])
	Game.world.harden(b)
	var node := b.node()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _process(delta: float) -> void:
	if not Game.playing:
		_entered = false
		return
	var p := Game.player
	var near := p != null and WorldMap._by_cave(p.global_position.x, p.global_position.z)
	var deep := p != null and WorldMap.inside(p.global_position)
	var in_by := WorldMap.depth(p.global_position.x) if p else -9.0
	var want := clampf((in_by + 1) / 8.0, 0, 1) if deep else 0.0
	if not is_equal_approx(inside, want):
		Game.world.mood.inside = move_toward(inside, want, delta * 1.6)
		Game.world.mood.refresh()
	if deep and not _entered and in_by > 2:
		_entered = true
		Sfx.play("dungeon")
		Game.banner.emit(WorldMap.CAVE.name, WorldMap.CAVE.sub, Color("#ffb38a"))
	elif _entered and not deep and (p == null or in_by < -3 or not near):
		_entered = false
		if p: Game.toast.emit("You have left the dungeon")
	for i in _torches.size():
		var l := _torches[i]
		l.visible = near and p.global_position.distance_to(_embers[i]) < 42
		if l.visible: l.light_energy = 2.3 + sin(Game.time * 11 + i * 2.3) * 0.16 + sin(Game.time * 6.1 + i) * 0.2
	_spark -= delta
	if near and _spark <= 0:
		_spark = 0.09
		var at: Vector3 = _embers.pick_random()
		if at.distance_to(p.global_position) < 26: Game.fx.burst(at - Vector3.UP * 0.4, ["#ffc84a", "#ff8a2e"], 1, {"grav": -2.0, "speed": 0.3, "up": 1.2, "size": 0.09, "life": 0.9})
