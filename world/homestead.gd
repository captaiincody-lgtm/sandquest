class_name Homestead extends RefCounted
## What already stood in Greenhollow before anyone built a house: the carpentry table, a signpost, wildflowers and a few big trees.
var w: World
func _init(world: World) -> void: w = world
func h(x: float, z: float) -> float: return WorldMap.height(x, z)

func build() -> void:
	var b := Shapes.Batch.new()
	# The table, and a stack of somebody else's timber
	var x := 15.0
	var z := -27.0
	var y := h(x, z)
	for q in [[-1.2, -0.5], [1.2, -0.5], [-1.2, 0.5], [1.2, 0.5]]: b.add("darkwood", Shapes.box(0.2, 0.95, 0.2), x + q[0], y - 0.05, z + q[1])
	b.add("planks", Shapes.box(3.0, 0.16, 1.4), x, y + 0.88, z).add("darkwood", Shapes.box(2.6, 0.12, 0.12), x, y + 0.3, z)
	b.add("planks", Shapes.box(1.7, 0.09, 0.4), x - 0.3, y + 1.04, z + 0.15, 0.2).add("metal", Shapes.box(0.95, 0.03, 0.2), x + 0.5, y + 1.12, z - 0.2, 0.5).add("darkwood", Shapes.box(0.26, 0.09, 0.26), x + 0.98, y + 1.1, z - 0.42, 0.5)
	b.add("metal", Shapes.box(0.3, 0.28, 0.3), x - 1.25, y + 1.0, z - 0.4).add("leaf", Shapes.blob(0.1, 1, 0), x + 1.2, y + 1.1, z + 0.4)
	w.block(x, z, 1.5, 0.7, y - 0.5, y + 1.05)
	for i in 9: b.add("bark", Shapes.cyl(0.25, 0.25, 3.0, 7), x + 3.2 + (i % 4) * 0.5 + (i / 4) * 0.25, y + 0.22 + (i / 4) * 0.42, z - 1.5, 0, PI / 2)
	w.block(x + 4.0, z, 1.1, 1.55, y - 0.5, y + 1.2)
	# Pegs and string round the plot
	for i in 28:
		var a := i * TAU / 28
		var q := Vector2(cos(a), sin(a))
		q *= 34.0 / maxf(absf(q.x), absf(q.y))
		if absf(q.x) < 4 and q.y < 0: continue
		b.add("planks", Shapes.box(0.13, 0.75, 0.13), q.x, h(q.x, q.y) - 0.1, q.y, a).add("roof", Shapes.box(0.17, 0.14, 0.17), q.x, h(q.x, q.y) + 0.5, q.y, a)
	w.harden(b)
	w.add_child(b.node())
	# Mix harvestable trees and old growth outside the plot.
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 1180:
		var p := Vector2(rng.randf_range(-178, 178), rng.randf_range(-178, 178))
		var edge := maxf(absf(p.x), absf(p.y))
		if edge < 98 and rng.randf() > 0.62: continue
		if p.length() < 39 or WorldMap.path_dist(p.x, p.y) < 5 or WorldMap.slope(p.x, p.y) > 1.1 or h(p.x, p.y) < 0.2: continue
		if WorldMap.REGIONS.any(func(r): return Vector2(p.x - r.x, p.y - r.z).length() < r.r + 2): continue
		if w.grove.at.any(func(t): return Vector2(t.origin.x - p.x, t.origin.z - p.y).length() < 5.0): continue
		var veteran := rng.randf() < 0.36
		var s := rng.randf_range(1.48, 2.14) if veteran else rng.randf_range(0.67, 1.16)
		if veteran: w.grove.old_growth[w.grove.at.size()] = true
		w.grove.plant(["lumberjacking", "elm", "redmaple", "duskpine"][rng.randi() % 4], Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(p.x, h(p.x, p.y), p.y)), w.pillar(p.x, p.y, 0.34 * s, h(p.x, p.y) - 1, h(p.x, p.y) + 3 * s))

## The things you can use, and the house itself.
func furnish() -> void:
	w._place(Worktable.new("carpentry"), Vector3(15, h(15, -27), -27))
	var board := SiteBoard.new()
	board.rotation.y = PI
	w._place(board, Vector3(-7, h(-7, -25), -25))
	w.home = Home.new()
	w.home.position = Vector3(WorldMap.land.PLOT.x, 1.0, WorldMap.land.PLOT.y)
	w.home.rotation.y = PI
	w.add_child(w.home)
	w.add_child(preload("res://world/songbirds.gd").new())
