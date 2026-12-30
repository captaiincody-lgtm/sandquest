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
	for q in [[81.5, -12.6], [81.5, -3.4], [90.6, -12.6]]: _sconce(b, q[0], q[1])
	_urn(b, 90.8, -3.4)
	_urn(b, 90, -2.8, "gold", 0.8)
	_coffin(b, 91.4, -8, -PI / 2, true)
	# 2 Embalmers' room
	_coffin(b, 82.6, -36, 0)
	_coffin(b, 88.8, -38, PI / 2)
	_sconce(b, 81.4, -29.6)
	_sconce(b, 90.8, -38.8)
	for q in [[81.2, -39], [82, -39.2], [91, -29.4]]: _urn(b, q[0], q[1], "turquoise" if q[0] > 82 else "gold")
	# 3 Hall of pillars
	for q in [[108.6, -37.4], [108.6, -30.6], [115.4, -37.4], [115.4, -30.6]]: _post(b, q[0], q[1], 6.4)
	_brazier(b, 112, -34)
	_sconce(b, 112, -39)
	# 4 Guards' vault
	for q in [[134.6, -37.6], [141.6, -30.6]]: _post(b, q[0], q[1], 6.0)
	_sconce(b, 142.8, -38.8)
	_sconce(b, 133.2, -29.4)
	_coffin(b, 138, -39.4, 0, true)
	_coffin(b, 143.4, -34, -PI / 2, true)
	# 5 The long gallery, and the treasury below it
	_brazier(b, 142, -8)
	_sconce(b, 133.4, -12.8)
	_sconce(b, 133.4, -3.2)
	_sconce(b, 133.6, 20.2)
	_sconce(b, 142.4, 12)
	for q in [[134.4, 13.4, 0.6], [142, 19, 0.75], [141.6, 16.4, 0.5]]: b.add("gold", Shapes.blob(q[2] + 0.5, q[2] * 0.6, 1), q[0], _y(q[0], q[1]), q[1])
	for q in [[133.4, 17.6], [142.6, 14.4]]: _urn(b, q[0], q[1], "gold")
	# 6 The inner climb
	_sconce(b, 129.6, -10.6, 10)
	_sconce(b, 129.6, 10.6, 10)
	for q in [[107.4, 7.4], [116.6, 7.4], [107.4, 16.4], [116.6, 16.4]]: _post(b, q[0], q[1], 5.6)
	_brazier(b, 112, 11)
	_coffin(b, 106, 12, PI / 2, true)
	_coffin(b, 118, 12, -PI / 2, true)
	_sconce(b, 94.4, 10.6, 10)
	_sconce(b, 94.4, -5, 11)
	_sconce(b, 94.4, -24.6, 11)
	_summit(b)
	Game.world.harden(b)
	var node := b.node()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

## The open top: a broken parapet, corner obelisks, the throne, and the golden cap lying where it fell.
func _summit(b: Shapes.Batch) -> void:
	var C: Vector2 = WorldMap.land.APEX
	var y: float = WorldMap.land.SUMMIT
	for side in 4:
		var out := Vector2.from_angle(side * PI / 2)
		var along := out.orthogonal()
		for i in 9:
			var p := C + out * 15.4 + along * (i - 4) * 3.2
			if p.y < -18.5 and p.x < 125 and p.x > 99: continue # the stair comes up here
			if (i * 5 + side * 3) % 7 == 0: continue # gaps, for anyone who'd rather leave by jumping
			b.add("sandstone", Shapes.box(3.0, 0.7 + 0.5 * ((i * 3 + side) % 3) * 0.6, 0.8), p.x, y - 0.1, p.y, -side * PI / 2 + PI / 2)
	for q in [[-14, 14], [14, 14], [-14, -4], [14.6, -14.6]]:
		var p := C + Vector2(q[0], q[1])
		b.add("paving", Shapes.box(2.0, 0.5, 2.0), p.x, y - 0.1, p.y).add("sandstone", Shapes.cyl(0.85, 0.55, 5.4, 4), p.x, y + 0.4, p.y, PI / 4).add("gold", Shapes.cyl(0.58, 0.02, 0.9, 4), p.x, y + 5.8, p.y, PI / 4)
	b.add("gold", Shapes.cyl(3.0, 0.05, 3.0, 4), C.x - 9.5, y + 0.9, C.y + 9.5, 0.5, 0, 1.0) # the capstone
	b.add("paving", Shapes.box(3.2, 0.4, 5.4), C.x + 14, y - 0.1, C.y + 7).add("gold", Shapes.box(0.4, 4.2, 2.6), C.x + 15, y + 0.3, C.y + 7).add("turquoise", Shapes.box(0.3, 3.0, 1.9), C.x + 14.75, y + 0.8, C.y + 7).add("sandstone", Shapes.box(1.3, 1.0, 1.8), C.x + 14.1, y + 0.3, C.y + 7)
	for s in [-1, 1]:
		var p := C + Vector2(s * 12, 9.5 if s > 0 else -9.0)
		b.add("sandstone", Shapes.cyl(0.55, 0.4, 0.9, 8), p.x, y, p.y).add("metal", Shapes.cyl(0.4, 0.75, 0.4, 9), p.x, y + 0.85, p.y).add("ember", Shapes.cyl(0.6, 0.08, 0.85, 7), p.x, y + 1.15, p.y)
	# steps up the open stair, drawn over the slope
	for k in 22:
		var x := 101.5 + k
		b.trim = true
		b.add("paving", Shapes.box(1.02, 0.55, 5.6), x, WorldMap.height(x, -22) - 0.36, -22)
	b.trim = false
