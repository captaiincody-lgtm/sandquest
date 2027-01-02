class_name Canopy extends Cave
## The forest round the Ladder Tree, and the top of it. Below the leaves it's as dim and green as the Jadewood. Above them is the sky, a sea of
## treetops, and enough solid leaf to walk about on. The course itself is in world/dungeons/canopy.gd and things/treetop.gd.
const GIRTH := 4.6
static func info() -> Dictionary: return WorldMap.info("canopy")
## How high the leaves are here: level round the camp, the chest and the way up, and lumpy everywhere else.
static func top(x: float, z: float) -> float:
	var I := info()
	var calm := 1.0
	for g in I.GADGETS: if g.get("y", 0.0) > I.CROWN: calm = minf(calm, smoothstep(5.0, 9.0, Vector2(x - g.x, z - g.z).length()))
	calm = minf(calm, smoothstep(I.GAP + 1.0, I.GAP + 4.0, Vector2(x, z).distance_to(I.HOLE)))
	return I.CROWN + 0.3 + calm * WorldMap.noise(x * 0.3 + 9, z * 0.3 + 4) * 1.25
static func holds(x: float, z: float) -> bool: return Vector2(x, z).length() < info().WIDE + sin(atan2(z, x) * 7.0) * 1.2 and Vector2(x, z).distance_to(info().HOLE) > info().GAP

func _shell() -> void: pass # no rock over this one: the leaves are the ceiling
func _furnish() -> void:
	var I := info()
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	# the tree
	var b := Shapes.Batch.new()
	var was := Vector3(0, 0.5, 0)
	for i in 13:
		var at := Vector3(sin(i * 0.8) * 0.18, 2.0 + (i + 1) * 4.9, cos(i * 0.9) * 0.18)
		Jade.strut(b, "giantbark", was, at, GIRTH - i * 0.15, GIRTH - (i + 1) * 0.15, 14)
		was = at
	for i in 7: # what's left of the crown, above the leaves
		var a := i * TAU / 7
		Jade.strut(b, "giantbark", was + Vector3.DOWN * 2.5, was + Vector3(cos(a) * 3.6, 1.6 + i % 3, sin(a) * 3.6), 0.9, 0.2, 7)
		b.add("leaf", Shapes.blob(1.7, 0.7, 1), was.x + cos(a) * 4.0, was.y + 2.4 + i % 3, was.z + sin(a) * 4.0, i)
	for i in 9:
		var a := i * TAU / 9 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		Jade.root(b, d * 3.6 + Vector3.UP * 3.2, d * (7.5 + i % 3) + Vector3.UP * 1.2, 1.1, 0.5)
	var trunk := b.node()
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trunk)
	for i in 6: Game.world.pillar(0, 0, GIRTH - i * 0.36, 2.0 + i * 10.6 - 1, 2.0 + (i + 1) * 10.6)
	# the rest of the forest
	var put := [[], [], []]
	for i in 15:
		var a := i * 2.399 + 0.5
		var d := 27.0 + 2.1 * i
		var s := rng.randf_range(1.0, 1.35)
		put[i % 3].append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(s, 1.44, s)), Vector3(cos(a) * d, 2, sin(a) * d)))
		Game.world.pillar(cos(a) * d, sin(a) * d, 2.9 * s, 0, 44)
	for k in 3: Game.world._many(Jade.giant_mesh(k), put[k])
	var f := Shapes.Batch.new()
	for i in 46:
		var a := i * 2.399
		var d := 9.0 + 47.0 * sqrt(i / 46.0)
		var at := Vector2(cos(a), sin(a)) * d
		if at.distance_to(I.START) < 7 or I.GADGETS.any(func(g): return g.has("x") and g.get("y", 2.0) < 5 and at.distance_to(Vector2(g.x, g.z)) < 3): continue
		match i % 4:
			0: f.add("rock", Shapes.blob(rng.randf_range(0.6, 1.5), 0.7, 0), at.x, 2.2, at.y, a)
			1:
				f.add("plaster", Shapes.cyl(0.2, 0.15, 1.1, 7), at.x, 1.95, at.y).add("glowcapskin", Shapes.cyl(0.75, 0.2, 0.45, 9), at.x, 2.95, at.y)
			_: for k in 5: f.add("jadefern", Shapes.box(1.3, 0.02, 0.4), at.x + cos(k * 1.26) * 0.55, 2.35, at.y + sin(k * 1.26) * 0.55, -k * 1.26, 0, 0.5)
	_lay(f)
	for q in [[0, 16], [-15, -9], [15, -9], [22, 17], [-22, 17]]: _ray(q[0], q[1])
	_leaves(I)
	_roofing(I)
	_sea(rng)

## A shaft of sun that found a way down.
func _ray(x: float, z: float) -> void:
	var m := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 1.0
	tube.bottom_radius = 2.2
	tube.height = 58
	tube.cap_top = false
	tube.cap_bottom = false
	tube.radial_segments = 9
	m.mesh = tube
	m.material_override = Fx.flat(Color("#f0ffb8", 0.07))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = Vector3(x, 30.5, z)
	add_child(m)

## The part you can walk on.
func _leaves(I: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	var n := int(I.WIDE) + 3
	for i in range(-n, n): for j in range(-n, n):
		if not holds(i + 0.5, j + 0.5): continue
		var q := []
		for c in [[0, 0], [1, 0], [0, 1], [1, 1]]: q.append(Vector3(i + c[0], top(i + c[0], j + c[1]), j + c[1]))
		for k in [0, 1, 2, 2, 1, 3]:
			st.set_uv(Vector2(q[k].x, q[k].z) / 2.0)
			st.set_color(Color.WHITE * (0.72 + 0.4 * WorldMap.noise(q[k].x * 0.3 + 9, q[k].z * 0.3 + 4)))
			st.add_vertex(q[k])
			faces.append(q[k])
		for e in [[0, 1, 0, -1], [3, 2, 0, 1], [2, 0, -1, 0], [1, 3, 1, 0]]: # skirts where it ends
			if holds(i + 0.5 + e[2], j + 0.5 + e[3]): continue
			var a: Vector3 = q[e[0]]
			var z: Vector3 = q[e[1]]
			for v in [a, z, a + Vector3.DOWN * 0.9, z, z + Vector3.DOWN * 0.9, a + Vector3.DOWN * 0.9]:
				st.set_uv(Vector2(v.x + v.z, v.y) / 2.0)
				st.set_color(Color(0.7, 0.7, 0.7))
				st.add_vertex(v)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var skin: StandardMaterial3D = Shapes.surface("leaf", true).duplicate()
	skin.cull_mode = BaseMaterial3D.CULL_DISABLED
	skin.albedo_color = Color("#d4f0a0")
	m.material_override = skin
	add_child(m)
	var body := StaticBody3D.new()
	body.collision_layer = World.PROPS
	var c := CollisionShape3D.new()
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(faces)
	c.shape = s
	body.add_child(c)
	add_child(body)
	var b := Shapes.Batch.new() # bushes round the rim and the hole, and a few flowers
	for i in 54:
		var a := i * TAU / 54
		var d: float = I.WIDE + sin(a * 7.0) * 1.2 + 0.6
		b.add("leaf" if i % 3 else "pine", Shapes.blob(1.0 + 0.4 * (i % 4), 0.55, 1), cos(a) * d, I.CROWN - 0.4, sin(a) * d, i)
	for i in 16:
		var a := i * TAU / 16
		var at: Vector2 = I.HOLE + Vector2.from_angle(a) * (I.GAP + 0.55)
		if at.length() > 4.6: b.add("leaf", Shapes.blob(0.6, 0.45, 1), at.x, I.CROWN + 0.1, at.y, i)
	for i in 70:
		var a := i * 2.399
		var d := 4.0 + 18.5 * sqrt(i / 70.0)
		var x := cos(a) * d
		var z := sin(a) * d
		if not holds(x, z) or Vector2(x, z).distance_to(I.HOLE) < I.GAP + 1.6 or I.GADGETS.any(func(g): return g.get("y", 0.0) > I.CROWN and Vector2(x - g.x, z - g.z).length() < 4.2): continue
		if i % 3: for k in 3: b.add("leaf", Shapes.box(0.5, 0.02, 0.16), x + cos(k * 2.1) * 0.2, top(x, z) + 0.12, z + sin(k * 2.1) * 0.2, -k * 2.1, 0, 0.6)
		else: b.add("plaster" if i % 2 else "poppy", Shapes.blob(0.13, 0.7, 0), x, top(x, z) + 0.26, z).add("moss", Shapes.cyl(0.02, 0.02, 0.26, 4), x, top(x, z), z)
	var node := b.node()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

## Leaves against the light, as you see them from underneath. Open where you come up.
func _roofing(I: Dictionary) -> void:
	for layer in [["canopy", -4.5, 13.0, "#d8f0b0"], ["canopy_high", -2.0, 19.0, "#f0ffd8"]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(-16, 16): for j in range(-16, 16):
			var mid := Vector2(i + 0.5, j + 0.5) * 5.0
			if mid.length() > 74 or mid.distance_to(I.HOLE) < 8.4: continue
			for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var x: float = (i + c[0]) * 5.0
				var z: float = (j + c[1]) * 5.0
				st.set_uv(Vector2(x, z) / layer[2])
				st.add_vertex(Vector3(x, I.CROWN + layer[1] + WorldMap.noise(x * 0.06 + 3, z * 0.06) * 1.5, z))
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/tiles/%s.png" % layer[0])
		m.albedo_color = Color(layer[3])
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.4
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)

## Every other tree in the forest, from above.
func _sea(rng: RandomNumberGenerator) -> void:
	for kind in [["leaf", "#b8e88a", 260], ["pine", "#8fd08a", 240], ["leaf", "#ffd0a0", 26]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Shapes.Batch.new().add(kind[0], Shapes.blob(1.0, 1.0, 1), 0, 0, 0).mesh()
		mm.instance_count = kind[2]
		for i in kind[2]:
			var a := rng.randf() * TAU
			var s := rng.randf_range(5.0, 9.5)
			var d: float = info().WIDE + 2.5 + s + 150.0 * pow(rng.randf(), 0.8)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a).scaled(Vector3(s, s * 0.55, s)), Vector3(cos(a) * d, info().CROWN - 3.4 - s * 0.16 + rng.randf() * 1.6 + d * 0.02, sin(a) * d)))
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = Shapes.tinted(kind[0], Color(kind[1]))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
