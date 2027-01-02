class_name Brush extends Node3D
## Tall grass you can cut with any attack. It nearly always gives fiber, sometimes a coin, and grows back.
const CARDS := 5          ## in one clump
const HEIGHT := 1.3
const FIBER := 0.92
const COIN := 0.2
const CELL := 4.0

var at: PackedVector3Array = []
var up: Array[bool] = []
var _grid := {}
var _mm := MultiMesh.new()
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	var look: Dictionary = WorldMap.BRUSH
	_rng.seed = 41
	for n in look.patches * 12:
		if at.size() >= look.patches * 3.5: break
		var mid := Vector2(_rng.randf_range(-146, 146), _rng.randf_range(-146, 146))
		if not _grows(mid.x, mid.y): continue
		for i in _rng.randi_range(2, 5):
			var p := mid + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.0, 2.4)
			if not _grows(p.x, p.y): continue
			var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
			if not _grid.has(key): _grid[key] = []
			_grid[key].append(at.size())
			at.append(Vector3(p.x, WorldMap.height(p.x, p.y), p.y))
			up.append(true)
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = World.plant_mesh(look.look, HEIGHT)
	_mm.instance_count = at.size() * CARDS
	for i in at.size(): _draw_clump(i, 1.0)
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _grows(x: float, z: float) -> bool:
	if WorldMap.tile_at(x, z) not in WorldMap.BRUSH.on or WorldMap.near_cave(x, z): return false
	if Vector2(x, z).distance_to(WorldMap.SMITH) < 5: return false
	if WorldMap.land.has_method("bare") and WorldMap.land.bare(x, z): return false
	if (WorldMap.STONES + WorldMap.CHESTS + WorldMap.PORTALS).any(func(q): return Vector2(q.x - x, q.z - z).length() < 3.5): return false
	var y := WorldMap.height(x, z)
	return y > WorldMap.WATER + 0.2 and WorldMap.slope(x, z) < 0.6 and WorldMap.path_dist(x, z) > 1.8 and not get_parent().blocked(Vector3(x, y + 0.7, z), 0.6)

func _draw_clump(i: int, tall: float) -> void:
	for k in CARDS:
		var a := k * TAU / CARDS + i
		var size := (0.82 + 0.3 * fmod(i * 0.37 + k * 0.61, 1.0)) * (1.0 if tall == 1.0 else 0.9)
		var off := Vector3(cos(a), 0, sin(a)) * (0.34 if k else 0.0)
		_mm.set_instance_transform(i * CARDS + k, Transform3D(Basis.from_scale(Vector3(size, size * tall, size)), at[i] + off + Vector3.DOWN * 0.04))

## Cuts every clump in reach. Leave out the arc to cut all around.
func cut(from: Vector3, reach: float, facing := 0.0, degrees := 360.0) -> int:
	var n := 0
	var r := reach + 0.45
	for cx in range(floori((from.x - r) / CELL), floori((from.x + r) / CELL) + 1):
		for cz in range(floori((from.z - r) / CELL), floori((from.z + r) / CELL) + 1):
			for i in _grid.get(Vector2i(cx, cz), []):
				var d := Combat.flat_dist(from, at[i])
				if not up[i] or d > r or absf(at[i].y - from.y) > 2.0: continue
				if degrees < 360 and d > 0.8 and absf(angle_difference(facing, Combat.angle_to(from, at[i]))) > deg_to_rad(degrees) / 2 + 0.2: continue
				_fall(i)
				n += 1
	if n: Sfx.play("pick")
	return n

func _fall(i: int) -> void:
	up[i] = false
	_draw_clump(i, 0.16)
	Game.fx.burst(at[i] + Vector3.UP * 0.6, WorldMap.BRUSH.chips, 14, {"speed": 2.6, "up": 4.0, "size": 0.13, "life": 0.6, "spread": 0.35})
	if randf() < FIBER: Loot.drop("fiber", 1, at[i])
	if randf() < COIN: Loot.drop_coins(maxi(1, roundi(randi_range(1, 4) * (1 + Game.stats.coin / 100.0))), at[i])
	Game.after(randf_range(60, 100), _grow.bind(i))

func _grow(i: int) -> void:
	if Combat.flat_dist(Game.player.global_position, at[i]) < 9:
		Game.after(8, _grow.bind(i)) # not while you're standing there
		return
	up[i] = true
	_draw_clump(i, 1.0)

func reset() -> void:
	for i in at.size():
		if not up[i]:
			up[i] = true
			_draw_clump(i, 1.0)
