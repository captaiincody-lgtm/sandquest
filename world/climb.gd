class_name Climb extends Tomb
## What fills the Trial of the Pyramid. Rooms are in world/dungeons/course.gd, in the same order as here.
func _furnish() -> void:
	var R: Array = WorldMap.CAVE.rooms
	var b := Shapes.Batch.new()
	var sconce := func(x, z, _a): _sconce(b, x, z, 15)
	for q in [[0, 3], [2, 2], [4, 4], [6, 5], [7, 2], [10, 6]]: _round(R[q[0]], q[1], 0.9, sconce, q[0] * 0.8 + 0.5)
	for q in [[8, 54], [-8, 54], [8.6, 22], [-8.6, 22], [9.4, -26], [-9.4, -26], [9.4, -62], [-9.4, -62], [18, -84], [18, -72], [54, -84], [54, -72]]: _sconce(b, q[0], q[1], 17)
	for k in [0, 4, 10]:
		_round(R[k], 2, 0.9, func(x, z, a): _coffin(b, x, z, a, true), k * 1.3 + 2)
		_round(R[k], 3, 0.8, func(x, z, _a): _urn(b, x, z, "turquoise" if int(x) % 2 else "gold", 0.9), k * 2.1 + 1)
	for i in 13: # a king's ransom, loose on the floor
		var at := Vector2(76, -134) + Vector2.from_angle(i * 2.4) * Vector2(6.0 + i % 4, 5.0 + i % 3)
		if _clear(at.x, at.y, 0.8): b.add("gold", Shapes.blob(0.6 + (i % 3) * 0.25, 0.5, 1), at.x, _y(at.x, at.y), at.y, i)
	# light from the bottom of the drops, and a shaft of sun down the well
	for q in [[0, 46, 12], [0, 30, 12], [0, -36, 12], [0, -52, 12], [28, -78, 12], [44, -78, 12]]: _under(Vector3(q[0], q[2], q[1]), Color("#ff7a3a"), 15)
	for y in [26, 32, 38]: _under(Vector3(76, y, -78), Color("#ffe6a0"), 18)
	_lay(b)

func _under(at: Vector3, c: Color, reach: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = reach
	l.light_energy = 1.5
	l.position = at
	add_child(l)
