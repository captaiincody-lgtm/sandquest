class_name Tomb extends Cave
## Pyramid of the Sunken King: what fills the halls. Rooms and doors are in the map's CAVE.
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
	var b := Shapes.Batch.new()
	# 1 Antechamber
	_sconce(b, 83, -13.2)
	_sconce(b, 83, -2.8)
	_sconce(b, 93.4, -13.2)
	_urn(b, 93.6, -3)
	_urn(b, 92.7, -2.4, "gold", 0.8)
	_coffin(b, 88, -14.2, 0, true)
	_coffin(b, 88, -1.8, PI, true)
	# 2 Hall of pillars
	for q in [[103, -13], [103, -3], [113, -13], [113, -3]]: _post(b, q[0], q[1], 7.6)
	_brazier(b, 108, -8)
	for q in [[100.4, -15.6], [115.6, -15.6], [100.4, -0.4], [115.6, -0.4]]: _sconce(b, q[0], q[1])
	# 3 Embalmers' room
	_coffin(b, 104.6, -31, 0)
	_coffin(b, 111.4, -34.6, 0)
	_sconce(b, 102.4, -36.6)
	_sconce(b, 113.6, -25.4)
	for q in [[102.2, -26], [103.2, -25.3], [114, -36.8]]: _urn(b, q[0], q[1], "turquoise" if q[0] > 103 else "gold")
	# 4 Treasury
	_sconce(b, 102.4, 20.6)
	_sconce(b, 113.6, 20.6)
	_sconce(b, 102.4, 9.4)
	for q in [[104.6, 19.8, 0.7], [111.6, 19.4, 0.85], [113.2, 13, 0.6]]: b.add("gold", Shapes.blob(q[2] + 0.5, q[2] * 0.6, 1), q[0], _y(q[0], q[1]), q[1])
	for q in [[102.2, 15.6], [113.8, 16.4], [106, 21.2]]: _urn(b, q[0], q[1], "gold")
	# 5 Guards' vault
	for q in [[127, -27], [135, -27], [127, -35]]: _post(b, q[0], q[1], 6.6)
	_sconce(b, 124.6, -37.4)
	_sconce(b, 137.4, -24.6)
	_sconce(b, 124.6, -24.6)
	_coffin(b, 131, -37.6, 0, true)
	_coffin(b, 137.8, -31, -PI / 2, true)
	_sconce(b, 133.2, -14, 10)
	# 6 The Sunken King's hall
	for q in [[122.4, -1.4], [139.8, -1.4], [122.4, 17.4], [139.8, 17.4]]: _brazier(b, q[0], q[1])
	for q in [[124.4, 4], [124.4, 12], [128, 18.6], [134.6, 18.6]]: _coffin(b, q[0], q[1], PI / 2 if q[1] < 18 else PI, true)
	var y := _y(140.6, 8)
	b.add("paving", Shapes.box(3.2, 0.4, 7), 141, y - 0.1, 8).add("gold", Shapes.box(0.4, 4.6, 3.0), 142.2, y + 0.3, 8).add("turquoise", Shapes.box(0.3, 3.4, 2.2), 141.95, y + 0.8, 8).add("sandstone", Shapes.box(1.4, 1.0, 1.9), 141.3, y + 0.3, 8).add("gold", Shapes.cyl(1.2, 1.2, 0.3, 16), 142.1, y + 5.4, 8, 0, 0, PI / 2)
	for s in [-1, 1]:
		b.add("gold", Shapes.box(1.4, 0.2, 0.3), 141.2, y + 1.6, 8 + s * 0.95)
		for i in 3: b.add("gold", Shapes.blob(0.55 - i * 0.1, 0.5, 1), 140.8 - i * 0.7, y - 0.05, 8 + s * (3.6 + i * 0.5))
	Game.world.block(141.6, 8, 1.0, 1.8, 0, y + 4)
	Game.world.harden(b)
	var node := b.node()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
