class_name Warren extends Cave
## What the goblins keep in the Grubtooth Warren. Rooms are in world/dungeons/warren.gd, in the same order as here.
func _furnish() -> void:
	var R: Array = WorldMap.CAVE.rooms
	var b := Shapes.Batch.new()
	var torch := func(x, z, _a): _torch(b, x, z)
	for q in [[0, 3], [1, 4], [2, 4], [3, 4], [4, 1], [5, 6], [6, 4], [7, 2], [10, 5], [11, 3], [12, 5], [13, 5], [14, 2]]: _round(R[q[0]], q[1], 1.1, torch, q[0] * 0.9)
	for r in R.slice(0, 15): # odds and ends along the walls
		if r[2] < 5: continue
		var k: int = R.find(r)
		_round(r, 2, 1.5, func(x, z, a): _crate(b, x, z, 0.9, a), k * 1.7 + 1)
		_round(r, 1, 1.3, func(x, z, _a): _barrel(b, x, z), k * 2.3 + 2)
		_round(r, 1, 1.9, func(x, z, _a): _bones(b, x, z), k * 1.1 + 3)
		_round(r, 2, 0.9, func(x, z, _a): _spike(b, x, z, 0.8 + (k % 3) * 0.2), k * 3.1)
	# Mudgate: skulls over the way in
	for s in [-1, 1]: _totem(b, s * 3.4, 102.6)
	# Guardpost: a barricade to fight round
	_barricade(b, -3, 88.4, 0.12)
	_barricade(b, 3.4, 88.8, -0.15)
	# Kennels: cages, some of them open
	for q in [[-31, 86, 0.4], [-36, 87.6, 0.0], [-41, 86.2, -0.5], [-31, 70, 2.7], [-37, 68.6, 3.1]]: _cage(b, q[0], q[1], q[2])
	# Fletchers' Gallery: targets on the far wall
	for q in [[39.6, 73.4], [46.6, 77]]: _target(b, q[0], q[1])
	# The Great Hearth: the fire everybody sits round
	_brazier(b, 0, 46)
	for a in [0.6, 2.6, 4.6]: b.add("planks", Shapes.box(2.2, 0.35, 0.5), cos(a) * 3.2, _y(0, 46) + 0.05, 46 + sin(a) * 3.2, -a + PI / 2)
	for q in [[-6.6, 55.6, 2.5], [8.4, 54.6, 3.6]]: _tent(b, q[0], q[1], q[2])
	_barricade(b, 0, 38, 0.0)
	# Jail
	for q in [[-70.4, 43, 1.57], [-70.6, 49, 1.57], [-57, 54.6, 3.1], [-57, 37.6, 0.0]]: _cage(b, q[0], q[1], q[2])
	# Bone Pantry
	for i in 9: _bones(b, -62 + cos(i * 2.4) * 5.6, 19 + sin(i * 2.4) * 5)
	# Powder Store: racks, and a lot of rope
	for q in [[49, 41, 0.1], [40, 52, 1.2]]: _rack(b, q[0], q[1], q[2])
	# Quartermaster
	_rack(b, 77, 47.4, 0.2)
	_rack(b, 80, 32.6, 3.0)
	for q in [[88.4, 44.6, 0.42], [87.4, 45.8, 0.3]]: b.add("gold", Shapes.blob(q[2] + 0.35, q[2], 1), q[0], _y(q[0], q[1]), q[1])
	# Drum Hall
	for i in 4:
		var a := PI / 4 + i * PI / 2
		_drum(b, cos(a) * 8.2, -24 + sin(a) * 8.2)
	# Throne of Teeth
	for q in WorldMap.info("warren").PILLARS: _pillar(b, q[0], q[1])
	for q in [[-17, -76], [17, -76], [-7, -93.4], [7, -93.4], [-12, -62.4], [12, -62.4]]: _brazier(b, q[0], q[1])
	var ty := _y(0, -92)
	b.add("brick", Shapes.box(5, 0.5, 2.4), 0, ty - 0.1, -92.4).add("darkwood", Shapes.box(1.7, 0.9, 1.3), 0, ty + 0.4, -92.7).add("hide", Shapes.box(2, 2.8, 0.4), 0, ty + 0.4, -93.3)
	for s in [-1, 1]:
		b.add("bone", Shapes.cyl(0.2, 0.03, 2.2, 6), s * 0.9, ty + 2.6, -93.2, 0, 0, -s * 0.4).add("gold", Shapes.box(0.24, 0.16, 1.2), s * 0.85, ty + 1.3, -92.6)
		_totem(b, s * 4.2, -91.8)
	Game.world.block(0, -92.7, 1.6, 1.0, 0, ty + 3)
	for q in [[-15, -84], [16, -66], [-16.5, -68], [15, -88]]: _bones(b, q[0], q[1])
	_lay(b)

func _barricade(b: Shapes.Batch, x: float, z: float, turn: float) -> void:
	var y := _y(x, z)
	b.add("darkwood", Shapes.box(3.4, 0.24, 0.24), x, y + 0.75, z, turn)
	for i in 6:
		var o := -1.5 + i * 0.6
		b.add("planks", Shapes.cyl(0.1, 0.02, 1.7, 5), x + cos(turn) * o, y - 0.05, z - sin(turn) * o, turn, 0.6 if i % 2 else -0.6)
	Game.world.block(x, z, 1.7, 0.4, y - 1, y + 1.1, turn, Game.world.small)
func _cage(b: Shapes.Batch, x: float, z: float, turn: float) -> void:
	var y := _y(x, z)
	b.add("darkwood", Shapes.box(2.4, 0.14, 2.0), x, y, z, turn).add("darkwood", Shapes.box(2.4, 0.14, 2.0), x, y + 1.8, z, turn)
	for i in 6: for s in [-1, 1]:
		var p := Vector2(-1.1 + i * 0.44, s * 0.92).rotated(-turn)
		b.add("metal", Shapes.box(0.08, 1.8, 0.08), x + p.x, y, z + p.y, turn)
	Game.world.block(x, z, 1.2, 1.0, y - 1, y + 1.9, turn)
func _target(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.add("planks", Shapes.cyl(0.8, 0.8, 0.2, 12), x, y + 1.3, z, 0, PI / 2).add("roof", Shapes.cyl(0.5, 0.5, 0.06, 12), x, y + 1.3, z + 0.2, 0, PI / 2).add("plaster", Shapes.cyl(0.22, 0.22, 0.06, 10), x, y + 1.3, z + 0.26, 0, PI / 2).add("darkwood", Shapes.box(0.15, 1.4, 0.15), x, y, z - 0.1)
	Game.world.pillar(x, z, 0.5, y - 1, y + 2)
func _rack(b: Shapes.Batch, x: float, z: float, turn: float) -> void:
	var y := _y(x, z)
	for s in [-1, 1]: b.add("darkwood", Shapes.box(0.16, 1.7, 0.6), x + cos(turn) * s * 1.2, y, z - sin(turn) * s * 1.2, turn)
	for up in [0.3, 1.0, 1.6]: b.add("planks", Shapes.box(2.6, 0.1, 0.6), x, y + up, z, turn)
	for i in 4: b.add("metal" if i % 2 else "roof", Shapes.cyl(0.14, 0.12, 0.4, 7), x + cos(turn) * (-0.9 + i * 0.6), y + (0.4 if i % 2 else 1.1), z - sin(turn) * (-0.9 + i * 0.6))
	Game.world.block(x, z, 1.3, 0.35, y - 1, y + 1.7, turn)
func _drum(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.add("darkwood", Shapes.cyl(0.85, 1.0, 1.1, 12), x, y, z).add("hide", Shapes.cyl(1.02, 1.0, 0.1, 12), x, y + 1.1, z)
	for up in [0.12, 0.9]: b.add("roof", Shapes.cyl(1.02, 1.02, 0.1, 12), x, y + up, z)
	Game.world.pillar(x, z, 0.95, y - 1, y + 1.2)
## A tooth of rock from floor to ceiling, banded with iron. The Chieftain has dented all of them.
func _pillar(b: Shapes.Batch, x: float, z: float) -> void:
	var y := _y(x, z)
	b.trim = true # the Delve makes these solid
	b.add("caverock", Shapes.cyl(1.6, 1.05, 4.2, 8), x, y - 0.3, z).add("caverock", Shapes.cyl(1.05, 1.9, 9, 8), x, y + 3.9, z).add("metal", Shapes.cyl(1.42, 1.36, 0.3, 8), x, y + 1.1, z).add("metal", Shapes.cyl(1.2, 1.14, 0.3, 8), x, y + 2.6, z)
	for i in 4: b.add("bone", Shapes.cyl(0.12, 0.01, 0.7, 5), x + cos(i * PI / 2 + 0.6) * 1.3, y + 2.0, z + sin(i * PI / 2 + 0.6) * 1.3, -i * PI / 2 - 0.6, 0, -1.2)
	b.trim = false
