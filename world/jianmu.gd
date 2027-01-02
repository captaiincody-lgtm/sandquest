class_name Jianmu extends Cave
## What fills the inside of the Jianmu, and the pool at the top with Xiangliu in it. Rooms are in world/dungeons/jianmu.gd, in the same
## order as here. Nothing burns in a tree: the light is fireflies, paper lanterns and whatever glows in the wood.
const PER := 15                ## fireflies to a light
var _flies := MultiMesh.new()
var _hubs: Array[Vector3] = []
var _pool := MeshInstance3D.new()
var _necks := MultiMesh.new()
var _decks := StaticBody3D.new() ## the rafts
var _below := 0
var _wet := 0.0
var _level := 0.0
const BEADS := 22              ## in one neck

## A swarm with a light in the middle of it.
func _swarm(x: float, z: float, up := 2.4, reach := 12.0, c := "#d8f07a") -> void:
	var at := Vector3(x, _y(x, z) + up, z)
	_light(at, reach)
	_torches[-1].light_color = Color(c)
	_embers.clear() # the base class throws sparks off these, and nothing in here is on fire
	_hubs.append(at)
func _process(delta: float) -> void:
	if not Game.playing or not Game.player: return
	var at := Game.player.global_position
	var want := 1.0 if WorldMap.inside(at) else 0.0
	if not is_equal_approx(inside, want):
		Game.world.mood.inside = move_toward(inside, want, delta * 1.6)
		Game.world.mood.refresh()
	var n := 0
	for i in _hubs.size():
		var near := at.distance_to(_hubs[i]) < 40
		_torches[i].visible = near
		if not near: continue
		_torches[i].light_energy = 1.9 + 0.35 * sin(Game.time * 1.7 + i * 1.3)
		for k in PER:
			if n >= _flies.instance_count: break
			var s := i * 7.0 + k * 2.39
			var t := Game.time * (0.35 + 0.05 * (k % 5))
			var p: Vector3 = _hubs[i] + Vector3(sin(t + s) * (0.5 + 0.13 * k), sin(t * 1.7 + s * 1.3) * 0.9, cos(t * 0.8 + s * 2.1) * (0.5 + 0.13 * k))
			var glow := maxf(0.0, sin(Game.time * 2.3 + s * 3.0))
			_flies.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * (0.05 + 0.1 * glow)), p))
			_flies.set_instance_color(n, Color("#f4ff9a").lerp(Color("#7dffb0"), 0.5 + 0.5 * sin(s)))
			n += 1
	_flies.visible_instance_count = n
	_swim(delta, at)
	_serpent()

func _mushroom(b: Shapes.Batch, x: float, z: float, s: float) -> void:
	var y := _y(x, z)
	b.add("plaster", Shapes.cyl(0.17 * s, 0.12 * s, 0.9 * s, 7), x, y - 0.05, z).add("glowcapskin", Shapes.cyl(0.62 * s, 0.16 * s, 0.38 * s, 9), x, y + 0.8 * s, z)
	b.add("plaster", Shapes.cyl(0.1 * s, 0.07 * s, 0.5 * s, 6), x + 0.5 * s, y - 0.05, z + 0.2 * s).add("glowcapskin", Shapes.cyl(0.34 * s, 0.08 * s, 0.24 * s, 8), x + 0.5 * s, y + 0.42 * s, z + 0.2 * s)
	if s > 1: Game.world.pillar(x, z, 0.3 * s, y, y + 1.0 * s)
## A rib of the tree, running up the wall and over.
func _rib(b: Shapes.Batch, r: Array, a: float) -> void:
	var d := Vector3(cos(a), 0, sin(a))
	var mid := Vector3(r[0], 0, r[1])
	var y: float = r[4]
	Jade.strut(b, "heartbark", mid + d * (r[2] + 0.1) + Vector3.UP * (y - 0.4), mid + d * (r[2] - 0.5) + Vector3.UP * (y + r[3] * 0.55), 0.75, 0.5, 7)
	Jade.strut(b, "heartbark", mid + d * (r[2] - 0.5) + Vector3.UP * (y + r[3] * 0.55), mid + d * (r[2] * 0.45) + Vector3.UP * (y + r[3] * 0.96), 0.5, 0.28, 7)
func _vines(b: Shapes.Batch, r: Array, n: int, seed_: float) -> void:
	for i in n:
		var a := i * 2.4 + seed_
		var d: float = r[2] * (0.3 + 0.55 * fmod(i * 0.618 + seed_, 1.0))
		var x: float = r[0] + cos(a) * d
		var z: float = r[1] + sin(a) * d
		var long := 1.4 + fmod(i * 1.37 + seed_, 2.6)
		var top: float = WorldMap.ceiling(x, z) + 0.2
		b.add("moss", Shapes.cyl(0.03, 0.09, long, 5), x, top - long, z)
		if i % 3 == 0: b.add("leaf", Shapes.blob(0.24, 0.7, 0), x, top - long, z)
		if i % 4 == 1: Jade.lantern(b, x, top - long + 0.15, z, 0.9)

func _furnish() -> void:
	var R: Array = WorldMap.CAVE.rooms
	var b := Shapes.Batch.new()
	for k in R.size() - 1:
		for i in 7: if WorldMap.pocket(R[k][0] + cos(i * 0.9 + k) * (R[k][2] + 1.4), R[k][1] + sin(i * 0.9 + k) * (R[k][2] + 1.4)) > 0.3: _rib(b, R[k], i * 0.9 + k)
		_vines(b, R[k], [5, 9, 12, 20, 8, 16, 5, 13, 9, 9, 6][k], k * 1.7)
		_round(R[k], [2, 4, 5, 4, 3, 6, 2, 5, 4, 4, 2][k], 1.1, func(x, z, _a): _swarm(x, z), k * 0.8 + 0.5)
		_round(R[k], [2, 3, 4, 3, 3, 4, 3, 4, 3, 2, 2][k], 1.0, func(x, z, _a): _mushroom(b, x, z, 0.8 + fmod(absf(x), 1.0)), k * 1.9 + 1)
		_round(R[k], [1, 3, 3, 4, 2, 4, 2, 4, 3, 1, 1][k], 0.9, func(x, z, a): Jade.root(b, Vector3(x, _y(x, z) + 1.6, z), Vector3(x + sin(a) * 2.6, _y(x, z) - 0.1, z + cos(a) * 2.6), 0.4, 0.5, "heartbark"), k * 2.7 + 2)
	# Sapwell: amber running down into a basin
	var w: Array = R[2]
	b.add("heartbark", Shapes.cyl(2.5, 2.3, 0.7, 12), w[0], w[4] - 0.1, w[1] - 7.5).add("amber", Shapes.cyl(2.0, 2.0, 0.06, 12), w[0], w[4] + 0.52, w[1] - 7.5)
	Game.world.pillar(w[0], w[1] - 7.5, 2.4, w[4] - 1, w[4] + 0.6)
	for i in 5: b.add("amber", Shapes.cyl(0.14 + 0.05 * (i % 2), 0.24, 5.0 + i, 6), w[0] + (i - 2) * 0.7, w[4] + 0.5, w[1] - 8.4 + absf(i - 2) * 0.2)
	_swarm(w[0], w[1] - 7.0, 2.6, 13, "#ffc25a")
	# The Knot and the Scriptorium: desks, scrolls and a great many charms
	for q in [[-44.6, -47.4, 0.8], [67.5, 14.6, -0.5], [55.4, 14.4, 0.5], [70.6, 27.2, -1.9]]:
		var y := _y(q[0], q[1])
		b.add("lacquer", Shapes.box(2.4, 0.16, 1.1), q[0], y + 0.8, q[1], q[2]).add("darklacquer", Shapes.box(0.16, 0.85, 1.0), q[0] + cos(q[2]) * 1.0, y - 0.02, q[1] - sin(q[2]) * 1.0, q[2]).add("darklacquer", Shapes.box(0.16, 0.85, 1.0), q[0] - cos(q[2]) * 1.0, y - 0.02, q[1] + sin(q[2]) * 1.0, q[2])
		for i in 4: b.add("paper", Shapes.box(0.3, 0.03, 0.8), q[0] + cos(q[2]) * (i - 1.5) * 0.5, y + 0.97, q[1] - sin(q[2]) * (i - 1.5) * 0.5, q[2] + 0.2 * sin(i * 2.0))
		Game.world.block(q[0], q[1], 1.2, 0.55, y - 1, y + 0.95, q[2])
	for k in [4, 9]:
		for i in 5:
			var a: float = i * TAU / 5 + k
			var z: float = a + 1.5
			var up: float = R[k][4] + R[k][3] * 0.62
			Jade.charms(b, Vector3(R[k][0] + cos(a) * R[k][2] * 0.86, up, R[k][1] + sin(a) * R[k][2] * 0.86), Vector3(R[k][0] + cos(z) * R[k][2] * 0.86, up, R[k][1] + sin(z) * R[k][2] * 0.86), 1.3, 0.9)
	# The Nest: eggs, and what hatched
	for i in 14:
		var a := i * 2.4
		var x: float = R[7][0] + cos(a) * (4.0 + i % 7)
		var z: float = R[7][1] + sin(a) * (4.0 + i % 7)
		if _clear(x, z, 0.9): b.add("glowcapskin" if i % 3 == 0 else "plaster", Shapes.blob(0.42 + 0.14 * (i % 3), 1.25, 1), x, _y(x, z) + 0.3, z, i)
	# The Sluice: logs across the gap
	for i in 4: b.add("giantbark", Shapes.cyl(0.42, 0.42, 16.6, 8), 62.0 - 1.1 + i * 0.74, 23.62, -26.3, 0, PI / 2)
	# The stair of shelf fungus in the Heartwood
	_mushroom(b, -11.0, -31.4, 1.5)
	_crown(b)
	_lay(b)
	var halls: Array = WorldMap.CAVE.halls
	for h in halls:
		var a := Vector2(h[0][0], h[0][1])
		var z := Vector2(h[1][0], h[1][1])
		var side := (z - a).normalized().orthogonal() * 1.9
		var n := int(a.distance_to(z) / 9.0)
		for i in n:
			var p := a.lerp(z, (i + 0.5) / n) + side * (1 if i % 2 else -1)
			_swarm(p.x, p.y, 2.2, 10)
	_flies.transform_format = MultiMesh.TRANSFORM_3D
	_flies.use_colors = true
	_flies.mesh = BoxMesh.new()
	_flies.instance_count = mini(900, _hubs.size() * PER)
	var f := MultiMeshInstance3D.new()
	f.multimesh = _flies
	f.material_override = Fx.flat(Color.WHITE, true)
	f.custom_aabb = AABB(Vector3(-160, -10, -160), Vector3(320, 90, 320))
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(f)

# ---------- The Crown Pool ----------
func _crown(b: Shapes.Batch) -> void:
	var land: GDScript = WorldMap.land
	var P: Vector3 = land.POOL
	_decks.collision_layer = World.PROPS
	_decks.collision_mask = 0
	add_child(_decks)
	b.trim = true # only the decks are solid
	for q in land.RAFTS: # rafts of bamboo on posts, lashed together
		var turn := atan2(q[0] - P.x, q[1] - P.z)
		for i in 9:
			var o := (i - 4) * 0.58
			var long := 2.0 * sqrt(maxf(0.4, q[2] * q[2] - o * o))
			var at := Vector2(o, 0).rotated(-turn)
			var d := Vector2(0, -long / 2).rotated(-turn)
			b.add("bamboo", Shapes.cyl(0.28, 0.28, long, 7), q[0] + at.x + d.x, P.y - 0.26, q[1] + at.y + d.y, turn, PI / 2)
		for s in [-1, 1]:
			var c := Vector2(0, s * 1.5).rotated(-turn)
			b.add("darklacquer", Shapes.box(4.6, 0.1, 0.16), q[0] + c.x, P.y + 0.02, q[1] + c.y, turn)
			for e in [-1, 1]:
				var g := Vector2(e * 1.7, s * 1.5).rotated(-turn)
				b.add("bamboo", Shapes.cyl(0.17, 0.17, 3.4, 6), q[0] + g.x, P.y - 3.2, q[1] + g.y)
		var deck := CylinderShape3D.new()
		deck.radius = q[2]
		deck.height = 0.5
		Game.world._shape(deck, Vector3(q[0], P.y - 0.2, q[1]), _decks)
	b.trim = false
	for i in 18: # ribs up into the dark, and lanterns on long cords
		var a := i * TAU / 18
		var d := Vector3(cos(a), 0, sin(a))
		if absf(angle_difference(a, atan2(46.0 - P.z, 34.0 - P.x))) < 0.2: continue
		Jade.strut(b, "heartbark", P + d * 34.2 - Vector3.UP * 0.5, P + d * 32.8 + Vector3.UP * 12, 1.3, 1.0, 7)
		Jade.strut(b, "heartbark", P + d * 32.8 + Vector3.UP * 12, P + d * 15 + Vector3.UP * 24.5, 1.0, 0.5, 7)
		if i % 2 == 0:
			b.trim = true
			b.add("darklacquer", Shapes.cyl(0.03, 0.03, 13.0, 4), P.x + d.x * 22, P.y + 8, P.z + d.z * 22)
			Jade.lantern(b, P.x + d.x * 22, P.y + 8.2, P.z + d.z * 22, 2.0)
			b.trim = false
			_swarm(P.x + d.x * 30.5, P.z + d.z * 30.5, 2.6, 15)
		else: _swarm(P.x + d.x * 16, P.z + d.z * 16, 7.4, 15, "#9affc8")
	for i in 12:
		var a := i * TAU / 12 + 0.1
		var q := (i + 1) * TAU / 12 + 0.1
		Jade.charms(b, P + Vector3(cos(a), 0, sin(a)) * 31 + Vector3.UP * 7.5, P + Vector3(cos(q), 0, sin(q)) * 31 + Vector3.UP * 7.5, 2.0, 1.6)
	var c := CylinderMesh.new()
	c.top_radius = 24.4
	c.bottom_radius = 24.4
	c.height = 0.02
	c.radial_segments = 40
	_pool.mesh = c
	var m := ShaderMaterial.new()
	m.shader = load("res://world/pool.gdshader")
	m.set_shader_parameter("tex", load("res://assets/tiles/water.png"))
	m.set_shader_parameter("tint", Color("#3fc8a0"))
	m.set_shader_parameter("murk", 0.8)
	_pool.material_override = m
	_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pool)
	_level = land.WATERLINE
	_pool.position = Vector3(P.x, _level, P.z)
	_necks.transform_format = MultiMesh.TRANSFORM_3D
	_necks.use_colors = true
	var bead := SphereMesh.new()
	bead.radius = 1.0
	bead.height = 2.0
	bead.radial_segments = 9
	bead.rings = 5
	_necks.mesh = bead
	_necks.instance_count = 9 * BEADS
	_necks.visible_instance_count = 0
	var n := MultiMeshInstance3D.new()
	n.multimesh = _necks
	var skin := Shapes.surface("serpent", true).duplicate()
	skin.vertex_color_is_srgb = true
	skin.albedo_color = Color(1.25, 1.25, 1.25)
	n.material_override = skin
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(P - Vector3(40, 10, 40), Vector3(80, 50, 80))
	n.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(n)

func flooded() -> bool: return _level > WorldMap.land.WATERLINE - 0.4
## Anyone wading is soaked, which is half of an Acid Tide already.
func _swim(delta: float, at: Vector3) -> void:
	var P: Vector3 = WorldMap.land.POOL
	var dry := Game.delve != null and Game.delve.did("done") # it drains once the serpent's dead
	_level = move_toward(_level, WorldMap.land.WATERLINE - (2.2 if dry else 0.0), delta * 0.5)
	_pool.visible = _level > WorldMap.land.WATERLINE - 2.1
	_pool.position.y = _level
	var p := Game.player
	var under := at.y < P.y - 0.3 # wading under a raft, you go through it instead of getting wedged
	if under != (p.get_instance_id() == _below):
		_below = p.get_instance_id() if under else 0
		if under: p.add_collision_exception_with(_decks)
		else: p.remove_collision_exception_with(_decks)
	if Combat.flat_dist(at, P) > 50: return
	if flooded() and p.dead <= 0 and Combat.flat_dist(at, P) < 24 and at.y < _level - 0.15:
		_wet -= delta
		if _wet <= 0:
			if _wet < -0.5: Game.toast.emit("Run for the edge, where the wood slopes up")
			_wet = 0.5
			p.afflict("water", 0.0, at)
			Game.fx.burst(Vector3(at.x, _level, at.z), ["#8fe8c8", "#ffffff"], 6, {"speed": 2.0, "up": 2.4, "size": 0.12})
	else: _wet = maxf(-1.0, _wet - delta)
	if randf() < delta * 5 and flooded():
		var a := randf() * TAU
		Game.fx.burst(Vector3(P.x + cos(a) * randf_range(6, 22), _level, P.z + sin(a) * randf_range(6, 22)), ["#a8ffb0"], 1, {"grav": -0.8, "speed": 0.2, "up": 0.7, "life": 1.6, "size": 0.2})

## The necks, from wherever the heads are. Everyone draws their own from the heads they can see.
func _serpent() -> void:
	var P: Vector3 = WorldMap.land.POOL
	_necks.visible_instance_count = 0
	if not Game.delve or Combat.flat_dist(Game.player.global_position, P) > 75: return
	var body: Mob = null
	var heads := {}
	for m: Mob in Game.mobs:
		if m.id == "xiangliu" and m.alive(): body = m
		elif m.id == "xiangliu_head" and m.alive(): heads[int(m.zone.get("head", 0))] = m
	if not body: return
	var n := 0
	for i in 9:
		var out := Vector3(cos(deg_to_rad(i * 40 + 1)), 0, sin(deg_to_rad(i * 40 + 1)))
		var root := Vector3(P.x, body.global_position.y + 3.9, P.z) + out * 2.1
		var m: Mob = heads.get(i)
		var tip: Vector3
		var up := 5.0
		var long := BEADS
		if m:
			var f := Combat.dir(m.facing)
			tip = m.get_global_transform_interpolated().origin + Vector3.UP * (0.95 + m.air) - f * 1.55
			up = clampf(7.5 - root.distance_to(tip) * 0.28, 1.6, 6.5)
		else: # what's left of it hangs there
			tip = root + out * 3.4 + Vector3.UP * (0.6 + 0.3 * sin(Game.time * 2.0 + i))
			up = 1.8
			long = 8
		for k in long:
			var u := float(k) / (long - 1)
			var at := root.lerp(tip, u) + Vector3.UP * sin(u * PI) * up * 0.8 + out.cross(Vector3.UP) * sin(u * 5.0 + Game.time * 1.4 + i) * 0.45 * sin(u * PI)
			var r := lerpf(0.86, 0.6, u) * (1.05 if k % 4 == 0 else 0.96)
			_necks.set_instance_transform(n, Transform3D(Basis(Vector3.UP, i + k * 0.7).scaled(Vector3(r, r * 0.95, r)), at))
			_necks.set_instance_color(n, (Color("#e86a5a") if not m and k > 3 else Color("#e8b070") if k % 4 == 0 else Color("#58d8b0")) if not m or m._hurt <= 0 else Color.WHITE)
			n += 1
	_necks.visible_instance_count = n
