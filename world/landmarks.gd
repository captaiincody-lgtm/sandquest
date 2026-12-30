extends RefCounted
## Decorative geometry uses existing supports and never consumes the gameplay RNG.

static func tower(b: Shapes.Batch) -> void:
	var north := WorldMap.height(74, -25.7) + 4.1
	var east := WorldMap.height(75.7, -24) + 5.1
	# Broken battlements on the two tall walls. Leave the west steps open.
	b.add("brick", Shapes.box(4.15, 0.24, 0.83), 74, north - 0.21, -25.7)
	b.add("brick", Shapes.box(0.83, 0.24, 4.15), 75.7, east - 0.21, -24)
	for i in 3:
		b.add("ruin", Shapes.box(0.72, 0.82 - i * 0.21, 0.65), 72.4 + i * 1.28, north, -25.7)
		b.add("ruin", Shapes.box(0.65, 0.41 + i * 0.24, 0.74), 75.7, east, -22.5 - i * 1.44)
	for i in 7:
		var length := 0.36 + 0.22 * ((i * 5) % 6)
		b.add("leaf", Shapes.box(0.18, length, 0.12), 72.26 + i * 0.24, north - length, -25.26)
	for i in 3:
		b.add("moss", Shapes.box(4.05, 0.12, 4.05), 74, WorldMap.height(74, -24) + 2.13 + i * 0.15, -24)
	# The old watch light faces the town road.
	b.add("darkwood", Shapes.box(0.25, 1.62, 0.25), 75.7, east + 0.36, -22.5)
	b.add("metal", Shapes.box(0.76, 0.12, 0.76), 75.7, east + 1.9, -22.5)
	b.add("lantern", Shapes.box(0.48, 0.67, 0.48), 75.7, east + 2, -22.5)
	b.add("slate", Shapes.roof(0.92, 0.49, 0.87), 75.7, east + 2.66, -22.5)

static func hoist(b: Shapes.Batch, x: float, y: float, z: float) -> void:
	# Timber winding gear sunk into a quarry rim boulder.
	for side in [-1, 1]:
		for end in [-1, 1]:
			b.add("darkwood", Shapes.box(0.29, 4.5, 0.29), x + side * 0.84, y, z + end * 0.86, 0, -end * 0.19)
		b.add("planks", Shapes.box(0.36, 0.27, 1.65), x + side * 0.84, y + 2.25, z)
		b.add("metal", Shapes.cyl(0.66, 0.66, 0.15, 12), x + side * 0.56, y + 4.39, z, 0, 0, -PI / 2)
	b.add("planks", Shapes.cyl(0.44, 0.44, 1.15, 10), x - 0.55, y + 4.39, z, 0, 0, -PI / 2)
	b.add("metal", Shapes.cyl(0.12, 0.12, 2.38, 8), x - 1.19, y + 4.39, z, 0, 0, -PI / 2)
	b.add("darkwood", Shapes.box(2.12, 0.26, 0.31), x, y + 4.53, z)
	b.add("darkwood", Shapes.box(0.22, 0.21, 3.48), x, y + 4.75, z + 1.07)
	b.add("metal", Shapes.cyl(0.046, 0.046, 2.1, 6), x, y + 2.68, z + 2.67)
	b.add("planks", Shapes.cyl(0.35, 0.44, 0.59, 8), x, y + 2.12, z + 2.67)
	for up in [2.17, 2.62]:
		b.add("metal", Shapes.cyl(0.45, 0.45, 0.073, 8), x, y + up, z + 2.67)

static func crown(b: Shapes.Batch, x: float, y: float, z: float, s: float) -> void:
	# Wind-eroded hoodoos. The wide caps sit on the existing outcrops.
	b.add("redrock", Shapes.cyl(s * 0.59, s * 0.36, s * 1.88, 7), x, y + s, z)
	b.add("redsand", Shapes.cyl(s * 0.51, s * 0.48, s * 0.12, 7), x, y + s * 2.1, z)
	b.add("redrock", Shapes.cyl(s * 0.57, s * 0.76, s * 0.39, 7), x, y + s * 2.79, z)
	b.add("redsand", Shapes.cyl(s * 0.77, s * 0.65, s * 0.15, 7), x, y + s * 3.18, z)

static func monolith(b: Shapes.Batch, base: Vector3, ht: float, yaw: float, rx: float, rz: float, index: int) -> void:
	# Keep each inlay flush on its tilted stone. The lit face points into the ring.
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, rz) * Basis(Vector3.RIGHT, rx)
	var add := func(tile: String, size: Vector3, offset: Vector3):
		var p := base + basis * offset
		b.add(tile, Shapes.box(size.x, size.y, size.z), p.x, p.y, p.z, yaw, rx, rz)
	add.call("moss", Vector3(1.4, ht, 0.9), Vector3.ZERO)
	add.call("ruin", Vector3(1.5, 0.28, 1.02), Vector3(0, ht - 0.25, 0))
	add.call("slate", Vector3(0.83, 1.32, 0.09), Vector3(0, ht - 1.75, -0.46))
	for i in 5:
		var dx := 0.135 * (2 - absi(i - 2))
		for side in [-1, 1]:
			if dx == 0 and side == 1: continue
			add.call("lantern", Vector3(0.14, 0.14, 0.055), Vector3(side * dx, ht - 1.45 + i * 0.135, -0.518))
	for i in 1 + index % 3:
		add.call("copper", Vector3(0.16, 0.14, 0.055), Vector3(0, ht - 1.65 - i * 0.18, -0.518))

static func shore(b: Shapes.Batch) -> void:
	# Paired posts trace the shallow causeway. Keep the crossing clear.
	for z in [52, 57, 62]:
		var center := 1.5 + sin(z * 0.4) * 0.8
		for side in [-1, 1]:
			var x: float = center + side * 1.66
			var y := WorldMap.height(x, z) - 0.19
			var top := WorldMap.WATER + 0.73
			b.add("darkwood", Shapes.cyl(0.13, 0.1, top - y, 7), x, y, z)
			b.add("planks", Shapes.cyl(0.13, 0.13, 0.15, 7), x, top - 0.19, z)
			b.add("lantern", Shapes.cyl(0.092, 0.08, 0.13, 6), x, top, z)
			b.add("metal", Shapes.cyl(0.14, 0.05, 0.1, 6), x, top + 0.13, z)
	# Small clustered lily pads along shallow margins, away from fishing depths.
	var rng := RandomNumberGenerator.new()
	rng.seed = 703
	for i in 320:
		var x := rng.randf_range(-23, 23)
		var z := rng.randf_range(47, 89)
		var depth := WorldMap.WATER - WorldMap.height(x, z)
		if depth < 0.22 or depth > 0.69 or absf(x - 1.5) < 4: continue
		for j in 3:
			var px := x + cos(i + j * 2.1) * 0.32
			var pz := z + sin(i + j * 2.1) * 0.32
			var y := WorldMap.WATER + 0.018
			b.add("leaf", Shapes.cyl(0.25 - j * 0.04, 0.25 - j * 0.04, 0.035, 8), px, y, pz)
			if j == 0 and i % 2 == 0:
				for k in 5:
					b.add("plaster", Shapes.blob(0.077, 0.75, 0), px + cos(k * 1.257) * 0.08, y + 0.08, pz + sin(k * 1.257) * 0.08)
				b.add("lantern", Shapes.blob(0.066, 0.9, 0), px, y + 0.11, pz)

static func mesa(b: Shapes.Batch, x: float, y: float, z: float) -> void:
	# Sediment layers wrap the core. Eroded fins occupy the south and west faces.
	b.trim = true
	for level in [1.37, 1.62, 3.85, 5.51]:
		b.add("redsand", Shapes.box(7.13, 0.13, 7.13), x, y + level, z)
	b.trim = false
	for i in 5:
		var height := 2.3 + sin(i * 2.4) * 1.18
		var offset := -2.65 + i * 1.28
		for p in [Vector2(offset, 3.25), Vector2(-3.25, offset)]:
			b.add("redrock", Shapes.cyl(1.05, 0.54, height + 0.7, 7), x + p.x, y - 0.7, z + p.y, i)
			b.add("redsand", Shapes.cyl(0.56, 0.49, 0.13, 7), x + p.x, y + height, z + p.y, i)
