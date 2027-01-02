class_name Grove extends Node3D
## Every tree on the map. They're drawn in bulk, and a tree becomes a real GatherNode the first time you walk up to it.
const NEAR := 3.4
const CELL := 6.0
var kinds: Array[String] = []
var at: Array[Transform3D] = []
var shapes: Array[CollisionShape3D] = []
var _slot: Array[int] = []        ## where each tree sits in its kind's MultiMesh
var old_growth := {}
var _awake := {}                  ## tree -> GatherNode
var _grid := {}
var _mm := {}

static func mesh_of(kind: String) -> ArrayMesh: return Desert.palm_mesh() if kind == "ironpalm" else Jade.bamboo_mesh() if kind == "bamboo" else World.tree_mesh(Life.NODES[kind].get("look", "oak"), Life.NODES[kind].get("tint", ""))

## Adds a tree with its trunk already solid.
func plant(kind: String, where: Transform3D, trunk: CollisionShape3D) -> void:
	var key := Vector2i(floori(where.origin.x / CELL), floori(where.origin.z / CELL))
	if not _grid.has(key): _grid[key] = []
	_grid[key].append(at.size())
	kinds.append(kind)
	at.append(where)
	shapes.append(trunk)

## Call once everything is planted.
func grow() -> void:
	var by := {}
	for i in at.size():
		if not by.has(kinds[i]): by[kinds[i]] = []
		_slot.append(by[kinds[i]].size())
		by[kinds[i]].append(at[i])
	for k in by: _mm[k] = Game.world._many(mesh_of(k), by[k]).multimesh

## Trees within reach of `pos` turn into things you can chop.
func stir(pos: Vector3) -> void:
	for cx in range(floori((pos.x - NEAR) / CELL), floori((pos.x + NEAR) / CELL) + 1):
		for cz in range(floori((pos.z - NEAR) / CELL), floori((pos.z + NEAR) / CELL) + 1):
			for i in _grid.get(Vector2i(cx, cz), []):
				if not _awake.has(i) and Combat.flat_dist(pos, at[i].origin) < NEAR: _wake(i)

func rouse(i: int) -> void: if i >= 0 and i < at.size() and not _awake.has(i): _wake(i)
func _wake(i: int) -> void:
	if old_growth.has(i): return
	var n := GatherNode.new(kinds[i])
	n.standing = at[i].basis
	n.trunk = shapes[i]
	n.dot_range = 0.0 # a pin for every tree would bury the minimap
	_awake[i] = n
	Game.world._list(n, "t%d" % i)
	_mm[kinds[i]].set_instance_transform(_slot[i], Transform3D(Basis.from_scale(Vector3.ONE * 0.001), at[i].origin + Vector3.DOWN * 5))
	Game.world._place(n, at[i].origin)
