class_name Tomb extends Cave
## What fills the Pyramid of the Sunken King. Rooms are in world/dungeons/tomb.gd, in the same order as here.
func _urn(b: Shapes.Batch, x: float, z: float, id := "turquoise", s := 1.0) -> void:
	var y := _y(x, z)
	b.add(id, Shapes.cyl(0.24 * s, 0.4 * s, 0.6 * s, 9), x, y, z).add(id, Shapes.cyl(0.4 * s, 0.2 * s, 0.35 * s, 9), x, y + 0.6 * s, z).add("gold", Shapes.cyl(0.24 * s, 0.26 * s, 0.1 * s, 9), x, y + 0.93 * s, z)
	Game.world.pillar(x, z, 0.4 * s, y, y + 1.0 * s)
func _post(b: Shapes.Batch, x: float, z: float, ht: float) -> void:
	var y := _y(x, z)
	b.add("paving", Shapes.box(1.7, 0.4, 1.7), x, y - 0.05, z).add("tombwall", Shapes.cyl(0.62, 0.55, ht, 10), x, y + 0.3, z).add("gold", Shapes.cyl(0.67, 0.67, 0.15, 10), x, y + 1.2, z).add("turquoise", Shapes.cyl(0.56, 0.95, 0.7, 8), x, y + ht - 1.0, z).add("paving", Shapes.box(1.8, 0.35, 1.8), x, y + ht - 0.3, z)
	Game.world.pillar(x, z, 0.75, y, y + ht)
func _coffin(b: Shapes.Batch, x: float, z: float, turn: float, upright := false) -> void:
	var y := _y(x, z)
	if upright: b.add("gold", Shapes.box(1.2, 2.5, 0.6), x, y, z, turn).add("turquoise", Shapes.box(0.9, 1.6, 0.68), x, y + 0.2, z, turn).add("gold", Shapes.blob(0.36, 1.1, 1), x, y + 2.05, z, turn)
	else: b.add("paving", Shapes.box(1.7, 0.85, 3.2), x, y - 0.05, z, turn).add("gold", Shapes.box(1.35, 0.35, 2.8), x, y + 0.8, z, turn).add("turquoise", Shapes.box(0.8, 0.12, 1.6), x, y + 1.13, z, turn)
	Game.world.pillar(x, z, 0.75 if upright else 1.35, y, y + (2.5 if upright else 1.2))
func _sconce(b: Shapes.Batch, x: float, z: float, reach := 12.0) -> void:
	var y := _y(x, z)
	b.add("sandstone", Shapes.cyl(0.4, 0.26, 1.2, 8), x, y, z).add("gold", Shapes.cyl(0.26, 0.5, 0.3, 9), x, y + 1.15, z).add("ember", Shapes.cyl(0.38, 0.05, 0.65, 7), x, y + 1.35, z)
	_light(Vector3(x, y + 2.4, z), reach)
	Game.world.pillar(x, z, 0.42, y, y + 1.6)

func _furnish() -> void:
	var R: Array = WorldMap.CAVE.rooms
	var b := Shapes.Batch.new()
	var sconce := func(x, z, _a): _sconce(b, x, z)
	for q in [[0, 4], [1, 4], [2, 6], [3, 5], [4, 2], [5, 4], [7, 5], [8, 6], [9, 5], [12, 4], [13, 6], [14, 3], [15, 2]]: _round(R[q[0]], q[1], 0.9, sconce, q[0] * 0.8 + 0.5)
	for k in [0, 1, 2, 3, 5, 7, 8, 9, 12, 13]:
		_round(R[k], 2, 0.9, func(x, z, a): _coffin(b, x, z, a, true), k * 1.3 + 2)
		_round(R[k], 3, 0.8, func(x, z, _a): _urn(b, x, z, "turquoise" if int(x) % 2 else "gold", 0.8 + fmod(absf(x), 0.4)), k * 2.1 + 1)
	# Embalmers' Room: the slabs they worked on
	for q in [[-81, -29.6], [-71, -29.6]]: _coffin(b, q[0], q[1], PI / 2)
	# Hall of Signs: four posts round the plates
	for q in [[-34, -44.4], [-34, -27.6]]: _post(b, q[0], q[1], 7.8)
	# The Sand Pit: what the worms left
	for q in [[0, -31, 0.5], [9, -42.6, 2.2], [13.4, -36, 1.2]]: _rib(b, q[0], q[1], q[2])
	for q in [[2, -28, 1.8], [-3, -43, 1.5], [15, -40, 1.4]]: b.add("dune", Shapes.blob(q[2], 0.28, 1), q[0], _y(q[0], q[1]), q[1])
	# Guards' Vault
	for q in [[43, -36], [52, -44.6], [52, -27.4]]: _post(b, q[0], q[1], 6.8) if _clear(q[0], q[1], 0.6) else null
	# The Long Gallery: light from below
	for q in [[41.4, 21], [54.6, 21], [41.4, -13], [54.6, -13]]: _sconce(b, q[0], q[1], 13)
	# Treasury
	for i in 11:
		var x := 48 + cos(i * 2.4) * (4.5 + i % 4)
		var z := 44 + sin(i * 2.4) * (4.5 + i % 4)
		if _clear(x, z, 0.8): b.add("gold", Shapes.blob(0.6 + (i % 3) * 0.25, 0.5, 1), x, _y(x, z), z, i)
	# The Crypt: rows of coffins, and not all of them shut
	for x in [4, 16]: for z in [39, 49]: _coffin(b, x, z, PI / 2)
	# King's Rest and the Sun Court
	_brazier(b, -32, 7.4)
	for q in [[-1, -5], [-1, 9], [10, -5.4], [10, 7.6]]: _post(b, q[0], q[1], 7.6) if _clear(q[0], q[1], 0.6) else null
	_brazier(b, 6, 2)
	crown(b, WorldMap.land.TOP, WorldMap.land.SUMMIT)
	for q in [[-19, 6], [19, 6], [-19, -14], [19, -14]]: Game.world.block(WorldMap.land.TOP.x + q[0], WorldMap.land.TOP.y + q[1], 0.9, 0.9, 40, 54)
	for s in 4: # nobody leaves the summit by jumping
		var out := Vector2.from_angle(s * PI / 2) * 20.8
		Game.world.block(WorldMap.land.TOP.x + out.x, WorldMap.land.TOP.y + out.y, 0.3 if s % 2 == 0 else 21.0, 21.0 if s % 2 == 0 else 0.3, 40, 60)
	_lay(b)

func _rib(b: Shapes.Batch, x: float, z: float, turn: float) -> void:
	var y := _y(x, z)
	for i in 4: for s in [-1, 1]:
		var o := Vector2(s * 0.8, -1.2 + i * 0.8).rotated(-turn)
		b.add("bone", Shapes.cyl(0.13, 0.03, 1.5 - absf(i - 1.5) * 0.2, 5), x + o.x, y - 0.1, z + o.y, turn, 0, s * -0.45)

## The open top of the pyramid: a broken parapet, corner obelisks, an empty throne, and the golden cap lying where it fell.
## The desert's own pyramid wears one too.
static func crown(b: Shapes.Batch, C: Vector2, y: float, size := 20.4) -> void:
	for side in 4:
		var out := Vector2.from_angle(side * PI / 2)
		var along := out.orthogonal()
		var n := int(size * 2 / 3.2)
		for i in n:
			if (i * 5 + side * 3) % 7 == 0: continue
			var p := C + out * (size - 0.6) + along * (i - (n - 1) / 2.0) * 3.2
			b.add("sandstone", Shapes.box(3.0, 0.7 + 0.3 * ((i * 3 + side) % 3), 0.8), p.x, y - 0.1, p.y, -side * PI / 2 + PI / 2)
	for q in [[-0.93, 0.29], [0.93, 0.29], [-0.93, -0.69], [0.93, -0.69]]:
		var p := C + Vector2(q[0], q[1]) * size
		b.add("paving", Shapes.box(2.0, 0.5, 2.0), p.x, y - 0.1, p.y).add("sandstone", Shapes.cyl(0.85, 0.55, 5.4, 4), p.x, y + 0.4, p.y, PI / 4).add("gold", Shapes.cyl(0.58, 0.02, 0.9, 4), p.x, y + 5.8, p.y, PI / 4)
	var cap := C + Vector2(-0.66, 0.7) * size
	b.add("gold", Shapes.cyl(3.0, 0.05, 3.0, 4), cap.x, y + 0.9, cap.y, 0.5, 0, 1.0)
	var t := C + Vector2(0, -0.86 * size)
	b.add("paving", Shapes.box(5.4, 0.4, 3.2), t.x, y - 0.1, t.y).add("gold", Shapes.box(2.6, 4.2, 0.4), t.x, y + 0.3, t.y - 1).add("turquoise", Shapes.box(1.9, 3.0, 0.3), t.x, y + 0.8, t.y - 0.75).add("sandstone", Shapes.box(1.8, 1.0, 1.3), t.x, y + 0.3, t.y - 0.1)
