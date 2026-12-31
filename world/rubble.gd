class_name Rubble extends Brush
## What attacks can break in a dungeon, standing in for the tall grass outside.
func _ready() -> void: pass
func reset() -> void: pass
func cut(from: Vector3, reach: float, facing := 0.0, degrees := 360.0) -> int:
	var n := 0
	for g in Game.world.delve.gadgets:
		if not g.brittle: continue
		var d := Combat.flat_dist(from, g.position)
		if d > reach + g.wide or absf(g.position.y - from.y) > 2.6: continue
		if degrees < 360 and d > 1.0 and absf(angle_difference(facing, Combat.angle_to(from, g.position))) > deg_to_rad(degrees) / 2 + 0.3: continue
		if Game.time - g.struck < 0.12: continue # one swing, one hit
		g.struck = Game.time
		g.shake()
		Game.world.delve.touch(g.id, "hit")
		n += 1
	return n
