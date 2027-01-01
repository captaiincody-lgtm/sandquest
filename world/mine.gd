class_name Mine extends Cave
## Timber props, rails, lanterns and crystals. Rooms are in world/dungeons/mine.gd, in the same order as here.
func _furnish() -> void:
	var C := WorldMap.CAVE
	var R: Array = C.rooms
	var b := Shapes.Batch.new()
	for k in R.size():
		_round(R[k], [3, 4, 3, 4, 5, 2, 4][k], 1.0, func(x, z, _a): _torch(b, x, z), k * 0.9)
		_round(R[k], 1, 1.6, func(x, z, a): _cart(b, x, z, a), k * 1.7 + 2)
		_round(R[k], 2, 1.3, func(x, z, _a): _barrel(b, x, z), k * 2.3 + 1)
		_round(R[k], 1, 1.4, func(x, z, a): _crate(b, x, z, 0.9, a), k * 1.1 + 3)
	_round(R[5], 7, 1.1, func(x, z, a): _crystal(b, x, z, a, 1.0), 0.4)
	_round(R[5], 5, 2.3, func(x, z, a): _crystal(b, x, z, a, 0.6), 2.0)
	_round(R[4], 2, 1.2, func(x, z, a): _crystal(b, x, z, a, 0.7), 1.1)
	_round(R[6], 1, 2.0, func(x, z, a): _tent(b, x, z, a), 1.0)
	_round(R[6], 2, 1.5, func(x, z, _a): _bones(b, x, z), 2.2)
	var glow := OmniLight3D.new()
	glow.light_color = Color("#c080ff")
	glow.omni_range = 17
	glow.light_energy = 1.7
	glow.position = Vector3(R[5][0], R[5][4] + 4, R[5][1])
	add_child(glow)
	for h in C.halls: # props and rails down every tunnel
		var a := Vector2(h[0][0], h[0][1])
		var z := Vector2(h[1][0], h[1][1])
		var n := int(a.distance_to(z) / 1.0)
		var turn := atan2(z.x - a.x, z.y - a.y)
		var side := Vector2(cos(turn), -sin(turn))
		for i in n:
			var p := a.lerp(z, (i + 0.5) / n)
			var y := _y(p.x, p.y)
			b.add("planks", Shapes.box(1.7, 0.07, 0.26), p.x, y - 0.02, p.y, turn)
			for s in [-1, 1]: b.add("metal", Shapes.box(0.09, 0.1, 1.06), p.x + side.x * s * 0.55, y + 0.04, p.y + side.y * s * 0.55, turn)
			if i % 6 != 3 or R.any(func(r): return Vector2(r[0], r[1]).distance_to(p) < r[2] + 0.5): continue
			for s in [-1, 1]:
				b.add("darkwood", Shapes.box(0.34, 3.6, 0.34), p.x + side.x * s * 2.25, y - 0.1, p.y + side.y * s * 2.25, turn)
			b.add("darkwood", Shapes.box(5.0, 0.36, 0.4), p.x, y + 3.4, p.y, turn)
	_lay(b)

func _cart(b: Shapes.Batch, x: float, z: float, a: float) -> void:
	var y := _y(x, z)
	b.add("planks", Shapes.box(1.4, 0.75, 1.0), x, y + 0.35, z, a).add("metal", Shapes.box(1.5, 0.12, 1.1), x, y + 1.05, z, a)
	for i in 4: b.add("copper" if i % 2 else "rock", Shapes.blob(0.3, 0.9, 0), x + cos(i * 1.7) * 0.35, y + 1.15, z + sin(i * 1.7) * 0.22)
	for s in [-1, 1]: b.add("metal", Shapes.cyl(0.22, 0.22, 1.1, 9), x + cos(a) * s * 0.45 - sin(a) * 0.55, y + 0.22, z - sin(a) * s * 0.45 - cos(a) * 0.55, a, PI / 2)
	Game.world.pillar(x, z, 0.75, y, y + 1.2)
func _crystal(b: Shapes.Batch, x: float, z: float, a: float, s: float) -> void:
	var y := _y(x, z)
	for i in 5:
		var lean := 0.0 if i == 0 else 0.5
		b.add("stonegem", Shapes.cyl(0.3 * s, 0.05, (2.3 - i * 0.28) * s, 5), x + cos(i * 1.9) * 0.3 * s * float(i > 0), y - 0.1, z + sin(i * 1.9) * 0.3 * s * float(i > 0), a + i * 1.9, 0, -lean)
	Game.world.pillar(x, z, 0.55 * s, y, y + 1.6 * s)
