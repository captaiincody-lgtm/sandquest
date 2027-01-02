class_name Desert extends RefCounted
## Everything standing in the Sunscar except the pyramid's insides: Amberwell, the oasis, the Sphinx's court, bones and cacti.
var w: World
func _init(world: World) -> void: w = world
func h(x: float, z: float) -> float: return WorldMap.height(x, z)
func r(a := 0.0, b := 1.0) -> float: return w.r(a, b)

func build() -> void:
	_amberwell()
	_court()
	_bones()
	_lookout()
	_porch()
	_furrows()
	_overgrown()
	_scatter()

# ---------- Shared shapes ----------
static var _palm: ArrayMesh
## Shared by the scenery and Ironpalms. Keep the base at the chopping pivot.
static func palm_mesh() -> ArrayMesh:
	if _palm: return _palm
	var b := Shapes.Batch.new()
	b.add("bark", Shapes.cyl(0.42, 0.24, 0.5, 8), 0, -0.15, 0)
	var at := Vector3.ZERO
	for i in 9: # a leaning, ringed trunk
		b.add("bark", Shapes.cyl(0.2 - i * 0.007, 0.255 - i * 0.008, 0.44, 7), at.x, at.y + 0.1, 0, i * 0.6, 0, -0.03 * i)
		at += Vector3(0.018 * i, 0.4, 0)
	for i in 9:
		var a := i * TAU / 9
		var up := 0.42 if i % 2 else 0.1
		var from := at
		for k in 4: # each frond bends down as it goes out
			var pitch := up - k * 0.42
			var d := Vector3(cos(a) * cos(pitch), sin(pitch), -sin(a) * cos(pitch))
			var mid := from + d * 0.32
			b.add("palmleaf", Shapes.box(0.68, 0.05, [0.3, 0.52, 0.46, 0.22][k]), mid.x, mid.y, mid.z, a, 0, pitch)
			from += d * 0.62
	for i in 4: b.add("planks", Shapes.blob(0.15, 1.1, 0), at.x + cos(i * 1.7) * 0.24, at.y - 0.14, sin(i * 1.7) * 0.24)
	_palm = b.mesh()
	return _palm

## The ordinary, harmless kind.
static func cactus_mesh() -> ArrayMesh:
	var b := Shapes.Batch.new()
	b.add("cactus", Shapes.cyl(0.36, 0.33, 2.3, 8), 0, -0.1).add("cactus", Shapes.blob(0.34, 0.7, 1), 0, 2.2)
	for q in [[0.72, 0.95, 0.8], [-0.66, 1.25, 0.6]]:
		b.add("cactus", Shapes.cyl(0.17, 0.17, absf(q[0]), 7), 0, q[1], 0, 0, 0, -PI / 2 * signf(q[0]))
		b.add("cactus", Shapes.cyl(0.19, 0.17, q[2], 7), q[0], q[1] - 0.1).add("cactus", Shapes.blob(0.18, 0.8, 0), q[0], q[1] + q[2] - 0.1)
	b.add("roof", Shapes.blob(0.13, 0.7, 0), 0.05, 2.5)
	return b.mesh()

func _obelisk(b: Shapes.Batch, x: float, z: float, s := 1.0) -> void:
	var y := h(x, z)
	b.add("paving", Shapes.box(1.7 * s, 0.5, 1.7 * s), x, y - 0.15, z).add("sandstone", Shapes.cyl(0.72 * s, 0.5 * s, 4.6 * s, 4), x, y + 0.3, z, PI / 4).add("gold", Shapes.cyl(0.52 * s, 0.02, 0.8 * s, 4), x, y + 0.3 + 4.6 * s, z, PI / 4)
	w.pillar(x, z, 0.75 * s, y - 1, y + 5 * s)

func _column(b: Shapes.Batch, x: float, z: float, ht: float) -> void:
	var y := h(x, z)
	b.add("paving", Shapes.box(1.7, 0.4, 1.7), x, y - 0.1, z).add("sandstone", Shapes.cyl(0.62, 0.55, ht, 10), x, y + 0.2, z).add("gold", Shapes.cyl(0.66, 0.66, 0.14, 10), x, y + 0.9, z)
	if ht > 3.5: b.add("turquoise", Shapes.cyl(0.56, 0.95, 0.7, 8), x, y + ht + 0.1, z).add("paving", Shapes.box(1.8, 0.3, 1.8), x, y + ht + 0.75, z)
	w.pillar(x, z, 0.7, y - 1, y + ht)

# ---------- Amberwell ----------
## A flat-roofed adobe house: rounded parapet, beam ends, a shaded door and small deep windows.
func _adobe(b: Shapes.Batch, x: float, z: float, wide: float, deep: float, ht: float, ry: float, o := {}) -> void:
	var y := 0.5
	var f := Vector2(sin(ry), cos(ry))
	var s := Vector2(cos(ry), -sin(ry))
	var put := func(id: String, g: PackedVector3Array, side: float, up: float, out: float, rx := 0.0, rz := 0.0):
		b.add(id, g, x + s.x * side + f.x * out, y + up, z + s.y * side + f.y * out, ry, rx, rz)
	put.call("sandstone", Shapes.box(wide + 0.35, 0.7, deep + 0.35), 0, -0.3, 0)
	put.call("adobe", Shapes.box(wide, ht, deep), 0, 0.2, 0)
	for q in [[0, deep / 2, wide + 0.2, 0.42], [0, -deep / 2, wide + 0.2, 0.42], [wide / 2, 0, 0.42, deep + 0.2], [-wide / 2, 0, 0.42, deep + 0.2]]: put.call("adobe", Shapes.box(q[2], 0.55, q[3]), q[0], ht + 0.05, q[1]) # parapet
	b.trim = true
	for a in [-1, 1]:
		for c in [-1, 1]: put.call("adobe", Shapes.blob(0.42, 0.8, 1), a * wide / 2, ht + 0.6, c * deep / 2)
	for i in int(wide / 1.1): put.call("darkwood", Shapes.cyl(0.11, 0.11, 0.75, 6), -wide / 2 + 0.75 + i * 1.1, ht - 0.35, deep / 2 - 0.1, PI / 2)
	put.call("darkwood", Shapes.box(1.25, 2.1, 0.14), 0, 0.15, deep / 2 + 0.03)
	put.call("turquoise", Shapes.box(1.62, 0.2, 0.22), 0, 2.2, deep / 2 + 0.05)
	for a in [-1, 1]:
		put.call("turquoise", Shapes.box(0.19, 2.2, 0.22), a * 0.72, 0.1, deep / 2 + 0.05)
		put.call("darkwood", Shapes.box(0.85, 0.95, 0.12), a * wide * 0.33, 1.25, deep / 2 + 0.02)
		put.call("lantern", Shapes.box(0.62, 0.7, 0.1), a * wide * 0.33, 1.37, deep / 2 + 0.06)
		put.call("darkwood", Shapes.box(0.08, 0.8, 0.12), a * wide * 0.33, 1.32, deep / 2 + 0.09)
	b.trim = false
	if o.has("dome"):
		put.call("adobe", Shapes.cyl(1.75, 1.7, 0.7, 14), 0, ht + 0.1, 0)
		put.call("turquoise", Shapes.blob(1.7, 0.9, 2), 0, ht + 0.8, 0)
		put.call("gold", Shapes.cyl(0.1, 0.02, 0.9, 6), 0, ht + 2.2, 0)
	if o.has("upper"): # a second storey set back, with stairs up the side
		put.call("adobe", Shapes.box(wide * 0.5, 2.2, deep * 0.62), -wide * 0.2, ht + 0.1, -deep * 0.14)
		put.call("adobe", Shapes.box(wide * 0.5 + 0.2, 0.4, deep * 0.62 + 0.2), -wide * 0.2, ht + 2.2, -deep * 0.14)
		put.call("lantern", Shapes.box(0.6, 0.7, 0.1), -wide * 0.2, ht + 0.9, deep * 0.17 + 0.03)
		for i in 7: put.call("sandstone", Shapes.box(1.0, 0.45 + i * ht / 7.0, 0.55), wide / 2 + 0.5, -0.1, deep / 2 - 0.4 - i * 0.55)
	if o.has("awning"):
		put.call(o.awning, Shapes.box(3.2, 0.07, 1.9), 0, 2.62, deep / 2 + 0.95, 0.2)
		for a in [-1, 1]: put.call("darkwood", Shapes.box(0.12, 2.35, 0.12), a * 1.5, 0, deep / 2 + 1.8)

func _stall(b: Shapes.Batch, x: float, z: float, ry: float, cloth: String, wares: String) -> void:
	var y := h(x, z)
	var f := Vector2(sin(ry), cos(ry))
	var s := Vector2(cos(ry), -sin(ry))
	for a in [-1, 1]:
		for c in [-1, 1]: b.add("darkwood", Shapes.box(0.13, 2.3 + c * -0.2, 0.13), x + s.x * a * 1.4 + f.x * c * 0.9, y, z + s.y * a * 1.4 + f.y * c * 0.9, ry)
	b.add(cloth, Shapes.box(3.3, 0.08, 2.4), x, y + 2.3, z, ry, 0.2).add("planks", Shapes.box(2.9, 0.9, 0.8), x + f.x * 0.4, y - 0.05, z + f.y * 0.4, ry)
	for i in 7: b.add(wares, Shapes.blob(0.17, 0.85, 0), x + s.x * (i * 0.4 - 1.2) + f.x * (0.3 + (i % 2) * 0.25), y + 0.97, z + s.y * (i * 0.4 - 1.2) + f.y * (0.3 + (i % 2) * 0.25), i)

func _amberwell() -> void:
	var b := Shapes.Batch.new()
	var y := 0.6
	_adobe(b, -76.5, 1.5, 7, 6, 3.2, 0, {"awning": "awning"})
	_adobe(b, -70.5, 21, 6.5, 6, 3.4, -PI / 2, {"dome": true})
	_adobe(b, -84, 28, 7.5, 6, 3.1, PI, {"upper": true, "awning": "awning2"})
	_adobe(b, -97.5, 24, 6, 5.5, 3.0, PI * 0.5, {})
	# The forge: an open-fronted adobe hall with a cloth roof
	var x := WorldMap.SMITH.x
	var z := WorldMap.SMITH.y
	var X := x - 2.0
	var Z := z - 4.0
	b.add("sandstone", Shapes.box(9, 0.24, 7), X, y - 0.12, Z).add("adobe", Shapes.box(9, 3.3, 0.6), X, y, Z - 3.2).add("adobe", Shapes.box(0.6, 3.3, 5.5), X - 4.2, y, Z - 0.6)
	for p in [[-4.2, 3], [4.2, 3], [4.2, -3]]:
		b.add("sandstone", Shapes.box(0.62, 0.5, 0.62), X + p[0], y, Z + p[1]).add("darkwood", Shapes.box(0.32, 3.3, 0.32), X + p[0], y, Z + p[1])
		w.block(X + p[0], Z + p[1], 0.3, 0.3, 0, 4)
	for i in 5: b.add("darkwood", Shapes.box(0.18, 0.2, 7.2), X - 4 + i * 2, y + 3.3, Z)
	b.add("awning2", Shapes.box(9.4, 0.08, 4.0), X, y + 3.62, Z + 1.7, 0, 0.09).add("awning2", Shapes.box(9.4, 0.08, 3.6), X, y + 3.62, Z - 1.9, 0, -0.09)
	b.add("sandstone", Shapes.cyl(1.5, 1.25, 1.2, 10), X - 1.8, y, Z - 1.9).add("ember", Shapes.cyl(0.95, 0.9, 0.2, 10), X - 1.8, y + 1.12, Z - 1.9).add("adobe", Shapes.cyl(1.05, 0.55, 3.2, 10), X - 1.8, y + 2.1, Z - 2.4)
	b.add("metal", Shapes.box(1.2, 0.35, 0.55), x + 1.5, y + 0.75, z - 1.1).add("metal", Shapes.box(0.5, 0.4, 0.4), x + 1.5, y + 0.4, z - 1.1).add("darkwood", Shapes.cyl(0.45, 0.4, 0.45, 8), x + 1.5, y - 0.02, z - 1.1)
	for i in 3: b.add("turquoise", Shapes.cyl(0.3, 0.42, 0.75, 9), X + 2 + i * 0.85, y, Z - 2.4).add("adobe", Shapes.cyl(0.42, 0.22, 0.2, 9), X + 2 + i * 0.85, y + 0.75, Z - 2.4)
	w.block(X, Z, 4.5, 3.5, 0, y + 0.12)
	w.block(X, Z - 3.2, 4.5, 0.35, 0, 4)
	w.block(X - 4.2, Z - 0.6, 0.35, 2.7, 0, 4)
	w.pillar(X - 1.8, Z - 2.0, 1.45, 0, 4)
	w.block(x + 1.5, z - 1.1, 0.5, 0.3, 0, y + 1.1)
	w.block(X + 2.9, Z - 2.4, 1.3, 0.5, 0, y + 1.1)
	w.forge = OmniLight3D.new()
	w.forge.position = Vector3(X - 1.8, y + 2, Z - 0.6)
	w.forge.light_color = Color("#ff8a3c")
	w.forge.omni_range = 9
	w.add_child(w.forge)
	w._smoke_at = Vector3(X - 1.8, y + 5.4, Z - 2.4)
	# The Offering Well, under a little dome. The dungeon portal has the middle of town
	var WX := -82.5
	var WZ := 19.2
	b.add("sandstone", Shapes.cyl(1.7, 1.7, 0.25, 12), WX, y - 0.1, WZ).add("sandstone", Shapes.cyl(1.25, 1.2, 0.85, 12), WX, y + 0.1, WZ).add("water", Shapes.cyl(0.95, 0.95, 0.05, 12), WX, y + 0.82, WZ)
	for i in 4:
		var a := i * PI / 2 + PI / 4
		b.add("sandstone", Shapes.cyl(0.16, 0.14, 2.5, 8), WX + cos(a) * 1.35, y + 0.1, WZ + sin(a) * 1.35)
	b.add("sandstone", Shapes.cyl(1.75, 1.75, 0.25, 12), WX, y + 2.6, WZ).add("turquoise", Shapes.blob(1.5, 0.75, 2), WX, y + 2.85, WZ).add("gold", Shapes.cyl(0.09, 0.02, 0.8, 6), WX, y + 3.85, WZ)
	w.pillar(WX, WZ, 1.6, 0, y + 1.1)
	# Dov and Nefra now bring their own counters and awnings.
	_stall(b, -76, 27, PI, "awning", "leaf")
	# The town wall, open where the roads come in
	for i in 60:
		var a := i * TAU / 60
		var X2 := -86 + cos(a) * 24
		var Z2 := 12 + sin(a) * 24
		if WorldMap.path_dist(X2, Z2) < 4.2: continue
		var Y := h(X2, Z2)
		b.add("adobe", Shapes.box(2.7, 1.5 + 0.18 * sin(i * 2.3), 0.6), X2, Y - 0.3, Z2, PI / 2 - a)
		if i % 5 == 0: b.add("sandstone", Shapes.box(0.95, 2.4, 0.95), X2, Y - 0.3, Z2, PI / 2 - a).add("lantern", Shapes.box(0.4, 0.45, 0.4), X2, Y + 2.1, Z2, PI / 2 - a)
		w.block(X2, Z2, 1.35, 0.3, Y - 1, Y + 1.2 + 0.18 * sin(i * 2.3), PI / 2 - a)
	for g in [[-110, 13.2, 0.0], [-63, 8.4, 0.0]]: # gate arches over the main road
		for s in [-1, 1]:
			b.add("sandstone", Shapes.box(1.2, 4.6, 1.2), g[0], h(g[0], g[1]) - 0.3, g[1] + s * 3.0).add("turquoise", Shapes.box(1.26, 0.25, 1.26), g[0], h(g[0], g[1]) + 3.4, g[1] + s * 3.0)
			w.block(g[0], g[1] + s * 3.0, 0.6, 0.6, 0, 6)
		b.add("sandstone", Shapes.box(1.1, 0.9, 7.6), g[0], h(g[0], g[1]) + 4.2, g[1]).add("gold", Shapes.cyl(0.6, 0.6, 1.3, 12), g[0] - 0.65, h(g[0], g[1]) + 4.8, g[1], 0, 0, -PI / 2)
		w.block(g[0], g[1], 0.5, 3.8, h(g[0], g[1]) + 4.2, h(g[0], g[1]) + 5.4)
	w.harden(b)
	w.add_child(b.node())
	for q in [[-81, 15.5], [-91.5, 9.5], [-70, 12.5], [-90, 26], [-103, 6], [-68, 2]]:
		w.grove.plant("ironpalm", Transform3D(Basis(Vector3.UP, q[0]).scaled(Vector3.ONE * (1.1 + fmod(absf(q[1]), 0.3))), Vector3(q[0], h(q[0], q[1]), q[1])), w.pillar(q[0], q[1], 0.35, 0, 5))

# ---------- Landmarks ----------
func _court() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("court")
	for i in 12:
		var a := i * TAU / 12 + 0.26
		var x: float = q.x + cos(a) * 18
		var z: float = q.z + sin(a) * 18
		if WorldMap.path_dist(x, z) < 3: continue
		_column(b, x, z, [5.2, 2.1, 5.2, 3.2, 1.2, 5.2][i % 6])
	for s in [-1, 1]: # empty plinths, and the one it climbed down from
		_obelisk(b, 70 + s * 4.5, 58 - s * 3.6, 1.1)
	var y := h(98, 84)
	b.add("paving", Shapes.box(8, 1.1, 8), 96, y - 0.3, 84, 0.86).add("sandstone", Shapes.box(6.6, 0.8, 6.6), 96, y + 0.8, 84, 0.86).add("gold", Shapes.box(6.7, 0.14, 6.7), 96, y + 1.1, 84, 0.86)
	w.pillar(96, 84, 4.0, y - 1, y + 1.6)
	w.harden(b)
	w.add_child(b.node())

## Ribs of something the worms finished with.
func _bones() -> void:
	var b := Shapes.Batch.new()
	for i in 9:
		var x := 50.0 + i * 3.0
		var z := -112 + sin(i * 0.4) * 1.5
		var y := h(x, z)
		var s := 1.0 + 0.55 * sin(i / 8.0 * PI)
		b.add("bone", Shapes.blob(0.6 * s, 0.75, 0), x, y + 0.15, z, i)
		for side in [-1, 1]:
			var at := Vector3(x, y - 0.3, z + side * 2.3 * s)
			for k in 6: # each rib is a chain that curls over the top
				var bend: float = side * (0.3 - k * 0.36)
				var d := Vector3(0, cos(bend), sin(bend))
				b.add("bone", Shapes.cyl(0.26 - k * 0.028, 0.24 - k * 0.028, 0.95 * s, 6), at.x, at.y, at.z, 0, bend)
				at += d * 0.82 * s
			w.pillar(x, z + side * 2.3 * s, 0.35, y - 1, y + 2.2)
	var y := h(79.5, -110.6)
	b.add("bone", Shapes.blob(2.0, 0.85, 1), 79.5, y + 0.9, -110.6)
	for s in [-1, 1]:
		b.add("deepwood", Shapes.blob(0.5, 1, 0), 80.9, y + 1.4, -110.6 + s * 0.85)
		for i in 4: b.add("bone", Shapes.cyl(0.2, 0.02, 0.8, 5), 80.6 + i * 0.3, y - 0.1, -110.6 + s * (1.3 - i * 0.28))
	w.pillar(79.5, -110.6, 1.9, y - 1, y + 2.4)
	w.harden(b)
	w.add_child(b.node())

## Scorchmaw's ground: glass where the sand melted, ribs of things that came too close, and vents that still glow.
func _furrows() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("furrows")
	for i in 16:
		var a := i * TAU / 16 + 0.15
		var d: float = q.r * (0.9 + 0.1 * (i % 3))
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 3.2: continue
		var y := h(x, z)
		if i % 2: # horns of glass
			for k in 3: b.add("redrock", Shapes.cyl(0.55 - k * 0.12, 0.08, 2.0 + fmod(i * 1.7, 2.2) - k * 0.5, 5), x + k * 0.5, y - 0.3, z + (k - 1) * 0.6, a, 0.25 * (k - 1), 0.3)
			b.add("ember", Shapes.cyl(0.8, 0.5, 0.08, 7), x + 0.3, y - 0.02, z)
			w.pillar(x + 0.3, z, 0.7, y - 1, y + 2)
		else:
			for s in [-1, 1]: for k in 4: b.add("bone", Shapes.cyl(0.24 - k * 0.04, 0.2 - k * 0.04, 0.9, 6), x + s * (1.3 - k * k * 0.1), y - 0.2 + k * 0.78, z, 0, 0, -s * k * 0.28)
			b.add("bone", Shapes.blob(0.5, 0.8, 0), x, y + 0.1, z + 0.8)
			w.pillar(x, z, 1.1, y - 1, y + 2)
	for i in 7:
		var a := i * 2.4
		var x: float = q.x + cos(a) * (6.0 + i)
		var z: float = q.z + sin(a) * (6.0 + i)
		b.add("redrock", Shapes.cyl(0.9, 0.55, 0.3, 7), x, h(x, z) - 0.12, z, a).add("ember", Shapes.cyl(0.5, 0.5, 0.05, 7), x, h(x, z) + 0.17, z, a)
	w.harden(b)
	w.add_child(b.node())
	var glow := OmniLight3D.new()
	glow.light_color = Color("#ff6a3a")
	glow.omni_range = 18
	glow.light_energy = 0.8
	glow.position = Vector3(q.x, h(q.x, q.z) + 2.5, q.z)
	w.add_child(glow)

## The Jadewood leaking through its gate: roots under the sand, grass where there shouldn't be any, and bamboo.
func _overgrown() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("eastward")
	for i in 15:
		var a := i * 2.4
		var d := 4.5 + fmod(i * 1.9, 8.0)
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 2.4 or x > 131 and absf(z - q.z) < 7: continue
		b.add("jadegrass", Shapes.blob(0.9 + fmod(i * 0.43, 0.9), 0.16, 1), x, h(x, z), z, a)
		if i % 3 == 0:
			Jade.bamboo(b, Vector3(x, h(x, z), z), 3 + i % 3, 0.62, i)
			w.pillar(x, z, 0.5, h(x, z), h(x, z) + 3)
		elif i % 3 == 1: Jade.root(b, Vector3(x, h(x, z), z), Vector3(x + cos(a + 2) * 3.2, h(x + cos(a + 2) * 3.2, z + sin(a + 2) * 3.2), z + sin(a + 2) * 3.2), 0.26, 0.6)
	w.harden(b)
	w.add_child(b.node())

## A fallen watchtower. Hop up the rubble to the chest.
func _lookout() -> void:
	var b := Shapes.Batch.new()
	var cx := -118.0
	var cz := 92.0
	var base := h(cx, cz)
	var slab := func(x: float, z: float, wide: float, up: float):
		var y := h(x, z) - 1.0
		b.add("adobe", Shapes.box(wide, base + up - y, wide), x, y, z).add("sandstone", Shapes.box(wide + 0.08, 0.2, wide + 0.08), x, base + up - 0.2, z)
		w.block(x, z, wide / 2, wide / 2, y, base + up)
	slab.call(cx, cz, 4.4, 4.4)
	slab.call(cx + 4.4, cz + 2.4, 2.2, 1.1)
	slab.call(cx + 4.4, cz - 0.6, 2.0, 2.2)
	slab.call(cx + 3.6, cz - 3.4, 2.0, 3.3)
	for s in [-1, 1]:
		b.add("adobe", Shapes.box(0.6, 2.6 + s, 4.4), cx - 1.9, base + 4.4, cz).add("adobe", Shapes.box(4.4, 1.3, 0.5), cx, base + 4.4, cz - 1.95)
	w.block(cx - 1.9, cz, 0.3, 2.2, base + 4.4, base + 7)
	w.block(cx, cz - 1.95, 2.2, 0.25, base + 4.4, base + 5.7)
	for i in 9:
		var a := i * 2.4
		var x := cx + cos(a) * (6 + i % 4)
		var z := cz + sin(a) * (6 + i % 4)
		if absf(x - cx - 4) < 3 and absf(z - cz) < 5: continue
		b.add("adobe", Shapes.box(1.1, 0.7, 0.9), x, h(x, z) - 0.15, z, a, 0.2)
	w.harden(b)
	w.add_child(b.node())

## The pyramid's front door: pylons, braziers and a row of obelisks along the way in.
func _porch() -> void:
	var b := Shapes.Batch.new()
	var y := 1.0
	for s in [-1, 1]:
		var z: float = -8.0 + s * 5.2
		b.add("sandstone", Shapes.box(3.6, 7.4, 4.0), 74.8, y - 0.4, z).add("paving", Shapes.box(3.9, 0.5, 4.3), 74.8, y + 6.9, z).add("gold", Shapes.box(3.7, 0.22, 4.1), 74.8, y + 6.3, z)
		b.add("turquoise", Shapes.box(0.12, 3.4, 1.5), 72.95, y + 1.8, z).add("gold", Shapes.cyl(0.55, 0.55, 0.16, 12), 72.85, y + 4.6, z, 0, 0, -PI / 2)
		w.block(74.8, z, 1.8, 2.0, 0, y + 7.4)
		for x in [69.0, 63.0]: _obelisk(b, x, -8 + s * 6.0, 0.95)
		b.add("sandstone", Shapes.cyl(0.55, 0.4, 0.9, 8), 71.6, y, -8 + s * 3.4).add("metal", Shapes.cyl(0.4, 0.7, 0.4, 9), 71.6, y + 0.85, -8 + s * 3.4).add("ember", Shapes.cyl(0.55, 0.08, 0.8, 7), 71.6, y + 1.15, -8 + s * 3.4)
		w.pillar(71.6, -8 + s * 3.4, 0.55, 0, y + 1.3)
	b.add("sandstone", Shapes.box(3.2, 1.3, 7.0), 74.9, y + 4.9, -8).add("gold", Shapes.box(3.3, 0.2, 7.0), 74.9, y + 4.95, -8).add("gold", Shapes.cyl(0.95, 0.95, 0.2, 16), 73.3, y + 5.6, -8, 0, 0, -PI / 2).add("turquoise", Shapes.box(0.12, 0.4, 3.6), 73.22, y + 5.4, -8)
	w.block(74.9, -8, 1.6, 3.5, y + 4.9, y + 7)
	Tomb.crown(b, WorldMap.land.APEX, WorldMap.land.SUMMIT, 16.0)
	w.harden(b)
	w.add_child(b.node())

# ---------- Scatter ----------
func _scatter() -> void:
	var cacti := []
	var rocks := []
	var used: Array[Vector2] = []
	for i in 2400:
		var x := r(-150, 150)
		var z := r(-150, 150)
		var at := Vector2(x, z)
		var id := WorldMap.tile_at(x, z)
		var od := at.distance_to(WorldMap.LAKE)
		var grove := od < 30 and od > 21
		if WorldMap.near_cave(x, z) or WorldMap.path_dist(x, z) < 3.4 or WorldMap.slope(x, z) > 0.8 or h(x, z) < WorldMap.WATER + 0.5: continue
		if at.distance_to(Vector2(WorldMap.TOWN.x, WorldMap.TOWN.z)) < 27 or (WorldMap.STONES + WorldMap.CHESTS + WorldMap.PORTALS).any(func(q): return at.distance_to(Vector2(q.x, q.z)) < 5.5): continue
		if ["court", "sea", "lookout", "homeward", "eastward"].any(func(k): return at.distance_to(Vector2(WorldMap.region(k).x, WorldMap.region(k).z)) < WorldMap.region(k).r): continue
		if used.any(func(q): return q.distance_squared_to(at) < (8.0 if grove else 22.0)): continue
		var needles := at.distance_to(Vector2(-44, -62)) < 30
		if r() > (0.5 if grove else (0.55 if needles else (0.2 if id == "redsand" else 0.07))): continue
		used.append(at)
		var s := r(0.85, 1.3)
		var t := Transform3D(Basis(Vector3.UP, r() * TAU).scaled(Vector3.ONE * s), Vector3(x, h(x, z), z))
		if grove:
			w.grove.plant("ironpalm", t, w.pillar(x, z, 0.35, h(x, z) - 1, h(x, z) + 4))
		elif needles or r() < 0.5:
			cacti.append(t)
			w.pillar(x, z, 0.4 * s, h(x, z) - 1, h(x, z) + 2.4 * s)
		else:
			rocks.append(t.translated(Vector3.UP * 0.25 * s))
			w.pillar(x, z, 0.95 * s, h(x, z) - 1, h(x, z) + 0.9 * s)
	w._many(cactus_mesh(), cacti)
	w._many(Shapes.Batch.new().add("redrock", Shapes.blob(1.1, 0.75, 0)).mesh(), rocks)
	var b := Shapes.Batch.new() # wind-carved stacks out in the open sand
	for q in [[-20, -124, 3.0], [70, -36, 2.4], [-10, 52, 2.6], [120, 40, 3.2], [-88, -36, 2.4], [-22, 128, 2.8], [60, 124, 3.0], [128, 118, 3.4], [-132, 50, 2.6], [-70, -128, 3.2], [8, -58, 2.2], [122, -66, 2.4]]:
		var y := h(q[0], q[1]) - 0.6
		for i in 5: b.add("redrock" if i % 2 == 0 else "redsand", Shapes.cyl(q[2] * (1.0 - i * 0.14 + (0.16 if i % 2 else 0.0)), q[2] * (0.92 - i * 0.15), q[2] * 0.62, 8), q[0], y + i * q[2] * 0.6, q[1], i)
		b.add("redrock", Shapes.blob(q[2] * 0.75, 0.55, 0), q[0], y + q[2] * 3.2, q[1])
		w.pillar(q[0], q[1], q[2] * 0.95, y - 1, y + q[2] * 3)
	w.harden(b)
	w.add_child(b.node())
