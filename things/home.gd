class_name Home extends Node3D
## The house, built from House.now(): whichever parts are up, in whatever wood, with whatever has been put in it. Everything is in the
## house's own space: +z is the front, the ground is 0 and the floors are at UP. It's rebuilt from scratch whenever anything changes.
const UP := 0.5
const HALL := Rect2(-9, -7, 18, 14)
const WEST := Rect2(-19, -6, 10, 11)
const EAST := Rect2(9, -6, 10, 11)
const BACK := Rect2(-7, -17, 14, 10)
const TALL := 4.8          ## hall walls
const LOW := 3.9           ## wings
const SNUG := 3.4          ## back chambers, whose roof tucks under the hall's eaves
const PEAK := Vector2(13.5, -13.5) ## the tower
const TOP := 8.6           ## its upper floor
var _seen := 0
var _solid: StaticBody3D
var _b: Shapes.Batch
var _things: Array[Thing] = []
var _ink := {}

func _ready() -> void: refresh()
func _exit_tree() -> void: pass

func refresh() -> void:
	var h := House.now()
	if h.is_empty(): h = {"parts": {}, "finish": {}, "spots": {}}
	var mark := hash([h.parts.keys(), h.finish, h.spots])
	if mark == _seen: return
	_seen = mark
	for c in get_children(): c.queue_free()
	for t in _things:
		Game.world.things.erase(t)
		Game.things.erase(t)
		t.queue_free()
	_things.clear()
	_solid = StaticBody3D.new()
	_solid.collision_layer = World.PROPS
	add_child(_solid)
	_b = Shapes.Batch.new()
	var has := func(k: String) -> bool: return h.parts.has(k)
	_ink = {}
	for s in House.SURFACES: _ink[s] = Color(House.WOODS[House.wood(s)].ink)
	var estate := preload("res://things/estate.gd").new(self)
	if has.call("court"):
		estate.manor()
	else:
		if has.call("foundation"): _base(HALL)
		if has.call("floor"): _boards(HALL)
		if has.call("frame"): _frame(HALL, TALL)
		if has.call("walls"): _hall_walls(has)
		if has.call("roof"): _gable(HALL, TALL, 5.0, true, has.call("walls"))
		if has.call("hearth"): _hearth()
		if has.call("porch"): _porch()
		elif has.call("foundation"): _ramp(Vector2(-1.6, 7), Vector2(1.6, 9.2))
		if has.call("kitchen"): _wing(WEST, has)
		if has.call("workshop"): _wing(EAST, has)
		if has.call("chambers"): _chambers(has)
		estate.cottage()
	if has.call("cellar"): estate.cellar()
	if has.call("tower"): _tower()
	if has.call("garden"): _garden()
	var m := MeshInstance3D.new()
	m.mesh = _b.mesh(estate.palette().merged({"floorwood": Shapes.tinted("boards", _ink.floor), "wallwood": Shapes.tinted("boards", _ink.walls), "trim": Shapes.tinted("boards", Color(_ink.trim).darkened(0.42)), "shingle": Shapes.tinted("shingle", Color(_ink.roof).darkened(0.18)), "stone": Shapes.tinted("ruin", Color("#f0e8ea")), "pane": Fx.flat(Color(0.75, 0.93, 1.0, 0.28)), "white": Shapes.tinted("plaster", Color("#fff6e8")), "red": Shapes.tinted("plaster", Color("#c84a40")), "blue": Shapes.tinted("plaster", Color("#4a7ac0")), "green": Shapes.tinted("plaster", Color("#5a9a50")), "chalk": Fx.flat(Color(1, 1, 1, 0.5))}))
	add_child(m)
	for k in House.SPOTS: if has.call(House.SPOTS[k][3]): _spot(k, h.spots.get(k, ""))

# ---------- Pieces ----------
func _block(at: Vector3, size: Vector3, basis_ := Basis()) -> void:
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	c.transform = Transform3D(basis_, at)
	_solid.add_child(c)
## A box with its middle at `at`, seen and solid.
func _box(id: String, at: Vector3, size: Vector3, solid := true) -> void:
	_b.add(id, Shapes.box(size.x, size.y, size.z), at.x, at.y - size.y / 2, at.z)
	if solid: _block(at, size)
## A solid with four corners below and the same four above, each at its own height.
func _slab(id: String, low: Array, high: Array) -> void:
	var mid := Vector3.ZERO
	for p in low + high: mid += p / 8.0
	var tris := PackedVector3Array()
	for q in [[low[0], low[1], low[2], low[3]], [high[0], high[1], high[2], high[3]], [low[0], low[1], high[1], high[0]], [low[1], low[2], high[2], high[1]], [low[2], low[3], high[3], high[2]], [low[3], low[0], high[0], high[3]]]:
		for t in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
			var n: Vector3 = (t[2] - t[0]).cross(t[1] - t[0])
			if n.dot(t[0] - mid) < 0: t = [t[0], t[2], t[1]]
			tris.append_array(t)
	_b.add(id, tris)
	var c := CollisionShape3D.new()
	var s := ConvexPolygonShape3D.new()
	s.points = PackedVector3Array(low + high)
	c.shape = s
	_solid.add_child(c)

func _base(r: Rect2) -> void:
	var m := r.get_center()
	_box("stone", Vector3(m.x, -0.04, m.y), Vector3(r.size.x + 0.7, 0.92, r.size.y + 0.7))
func _boards(r: Rect2) -> void:
	var m := r.get_center()
	_box("floorwood", Vector3(m.x, UP - 0.035, m.y), Vector3(r.size.x + 0.2, 0.09, r.size.y + 0.2))
func _ramp(a: Vector2, b: Vector2) -> void:
	_slab("stone", [Vector3(a.x, -0.4, a.y), Vector3(b.x, -0.4, a.y), Vector3(b.x, -0.4, b.y), Vector3(a.x, -0.4, b.y)], [Vector3(a.x, UP - 0.01, a.y), Vector3(b.x, UP - 0.01, a.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, b.y)])

func _frame(r: Rect2, tall: float) -> void:
	for x in [r.position.x, r.end.x]: for z in [r.position.y, r.end.y]: _box("trim", Vector3(x, UP + tall / 2, z), Vector3(0.5, tall, 0.5))
	for x in [r.position.x, r.end.x]: _b.add("trim", Shapes.box(0.4, 0.42, r.size.y + 0.5), x, UP + tall - 0.3, r.get_center().y)
	for z in [r.position.y, r.end.y]: _b.add("trim", Shapes.box(r.size.x + 0.5, 0.42, 0.4), r.get_center().x, UP + tall - 0.3, z)
	if r != HALL: return
	for x in [-4.5, 0.0, 4.5]: # tie beams and king posts, high enough to swing a greatsword under
		_b.add("trim", Shapes.box(0.34, 0.36, 14.0), x, UP + tall - 0.25, 0)
		_b.add("trim", Shapes.box(0.28, 4.6, 0.28), x, UP + tall, 0)
		for s in [-1, 1]:
			_b.add("trim", Shapes.box(0.24, 2.7, 0.24), x, UP + tall, s * 0.3, 0, s * 0.9)
			if x == 0.0: continue # the doorways
			_box("trim", Vector3(x, UP + tall / 2, s * 7.0), Vector3(0.36, tall, 0.5))

## A straight wall with holes in it. `holes` are [where along it, width, sill, top, "door" or "window"], from the left end.
func _wall(a: Vector2, b: Vector2, tall: float, holes: Array, glazed: bool) -> void:
	var long := a.distance_to(b)
	var along := a.y == b.y
	var put := func(id: String, from: float, to: float, y0: float, y1: float, thick: float, solid: bool):
		if to - from < 0.02 or y1 - y0 < 0.02: return
		var m := a.lerp(b, (from + to) / 2 / long)
		_box(id, Vector3(m.x, UP + (y0 + y1) / 2, m.y), Vector3(to - from, y1 - y0, thick) if along else Vector3(thick, y1 - y0, to - from), solid)
	holes.sort_custom(func(p, q): return p[0] < q[0])
	var x := 0.0
	for h in holes:
		var l: float = h[0] - h[1] / 2
		var r: float = h[0] + h[1] / 2
		put.call("wallwood", x, l, 0.0, tall, 0.3, true)
		put.call("wallwood", l, r, h[3], tall, 0.3, true)
		put.call("wallwood", l, r, 0.0, h[2], 0.3, true)
		x = r
		if h[4] == "window":
			var m := a.lerp(b, h[0] / long)
			_block(Vector3(m.x, UP + (h[2] + h[3]) / 2, m.y), Vector3(h[1], h[3] - h[2], 0.2) if along else Vector3(0.2, h[3] - h[2], h[1]))
		if not glazed: continue
		for e in [l - 0.1, r + 0.1]: put.call("trim", e - 0.11, e + 0.11, h[2] - 0.12, h[3] + 0.12, 0.46, false)
		put.call("trim", l - 0.3, r + 0.3, h[3], h[3] + 0.22, 0.5, false)
		if h[4] == "window":
			put.call("trim", l - 0.3, r + 0.3, h[2] - 0.2, h[2], 0.66, false)
			put.call("pane", l, r, h[2], h[3], 0.05, false)
			put.call("trim", h[0] - 0.05, h[0] + 0.05, h[2], h[3], 0.1, false)
			put.call("trim", l, r, (h[2] + h[3]) / 2 - 0.04, (h[2] + h[3]) / 2 + 0.04, 0.1, false)
	put.call("wallwood", x, long, 0.0, tall, 0.3, true)
	put.call("stone", 0.0, long if holes.all(func(h): return h[4] != "door") else 0.0, 0.0, 0.5, 0.4, false) # a stone skirting where nobody walks through

func _hall_walls(has: Callable) -> void:
	var g: bool = has.call("doors")
	var win := [1.3, 3.5, "window"]
	_wall(Vector2(-9, 7), Vector2(9, 7), TALL, [[2.9, 2.2] + win, [6.0, 1.6] + win, [9.0, 3.2, 0.0, 3.4, "door"], [12.0, 1.6] + win, [15.1, 2.2] + win], g)
	_wall(Vector2(-9, -7), Vector2(9, -7), TALL, ([[9.0, 2.8, 0.0, 3.0, "door"]] if has.call("chambers") else [[6.4, 2.0] + win, [9.0, 1.4] + win]), g)
	for s in [[-9, "kitchen"], [9, "workshop"]]: _wall(Vector2(s[0], -7), Vector2(s[0], 7), TALL, [[7.0, 2.8, 0.0, 3.2, "door"]] if has.call(s[1]) else [[3.6, 2.0] + win, [7.0, 2.0] + win, [10.4, 2.0] + win], g)
	if not g: return
	for s in [-1, 1]: # the front doors, standing open
		_b.add("trim", Shapes.box(0.12, 3.3, 1.6), s * 1.72, UP, 7.9).add("wallwood", Shapes.box(0.15, 1.2, 1.1), s * 1.72, UP + 1.8, 7.9).add("wallwood", Shapes.box(0.15, 1.1, 1.1), s * 1.72, UP + 0.3, 7.9).add("gold", Shapes.blob(0.09, 1, 0), s * 1.6, UP + 1.6, 8.5)
		_block(Vector3(s * 1.74, UP + 1.65, 7.9), Vector3(0.16, 3.3, 1.6))

## A pitched roof over a room, its ridge along x or z, with the triangles under it if the walls are up.
func _gable(r: Rect2, tall: float, rise: float, along_x: bool, ends: bool, out := 1.0) -> void:
	var m := r.get_center()
	var span := r.size.y if along_x else r.size.x
	var long := (r.size.x if along_x else r.size.y) + out * 1.3
	var half := span / 2
	var tip := Vector2(half + out, rise * (half + out) / half)
	var base := UP + tall
	var turn := 0.0 if along_x else PI / 2
	var spin := Basis(Vector3.UP, turn)
	for s in [-1, 1]:
		var a := atan2(rise, half)
		var mid := Vector3(0, base + rise - tip.y / 2 + 0.16, s * tip.x / 2)
		var at := Vector3(m.x, 0, m.y) + spin * mid
		var tilt := spin * Basis(Vector3.RIGHT, s * a)
		for q in [["shingle", 0.2, 0.1], ["trim", 0.08, -0.06]]:
			_b.add(q[0], Transform3D(tilt, at + tilt * Vector3(0, q[2] - q[1] / 2, 0)) * Shapes.box(long - (0.3 if q[0] == "trim" else 0.0), q[1], tip.length()))
		_block(at, Vector3(long, 0.3, tip.length()), tilt)
		var eave := Vector3(m.x, 0, m.y) + spin * Vector3(0, base + rise - tip.y - 0.02, s * tip.x)
		_b.add("trim", Transform3D(spin, eave) * Shapes.box(long, 0.24, 0.2))
	_b.add("trim", Transform3D(spin, Vector3(m.x, base + rise + 0.14, m.y)) * Shapes.box(long + 0.1, 0.26, 0.4))
	if not ends: return
	for s in [-1, 1]:
		var far: float = ((r.size.x if along_x else r.size.y) / 2) * s
		_b.add("wallwood", Transform3D(Basis(Vector3.UP, turn + PI / 2), Vector3(m.x, base, m.y) + spin * Vector3(far, 0, 0)) * Shapes.roof(span, rise, 0.3))
		_block(Vector3(m.x, base + rise * 0.3, m.y) + spin * Vector3(far, 0, 0), Vector3(0.3, rise * 0.6, span * 0.6), spin)

func _lamp(at: Vector3, reach: float, power := 1.0) -> void:
	_b.add("metal", Shapes.cyl(0.03, 0.03, 1.2, 5), at.x, at.y + 0.2, at.z).add("lantern", Shapes.cyl(0.22, 0.26, 0.4, 6), at.x, at.y - 0.2, at.z).add("gold", Shapes.cyl(0.3, 0.06, 0.16, 6), at.x, at.y + 0.2, at.z)
	var l := OmniLight3D.new()
	l.position = at + Vector3.DOWN * 0.4
	l.light_color = Color("#ffc98a")
	l.omni_range = reach
	l.light_energy = power
	add_child(l)

func _hearth() -> void:
	var x := 5.2
	_box("stone", Vector3(x, UP + 0.18, -5.7), Vector3(4.0, 0.36, 2.2))
	for s in [-1, 1]: _box("stone", Vector3(x + s * 1.45, UP + 1.3, -6.1), Vector3(0.7, 2.6, 1.5))
	_box("stone", Vector3(x, UP + 2.75, -6.1), Vector3(3.9, 0.7, 1.6))
	_b.add("trim", Shapes.box(4.3, 0.2, 1.9), x, UP + 3.1, -6.05)
	_box("stone", Vector3(x, UP + 6.4, -6.4), Vector3(2.0, 7.0, 1.2))
	_box("stone", Vector3(x, UP + 10.0, -6.4), Vector3(2.4, 0.4, 1.6))
	_b.add("slate", Shapes.box(2.2, 2.3, 0.2), x, UP + 0.3, -6.75)
	for i in 3: _b.add("bark", Shapes.cyl(0.15, 0.15, 1.5, 6), x - 0.75 + i * 0.1, UP + 0.5 + (0.24 if i == 1 else 0.0), -6.0 + (i - 1) * 0.3, 0, 0, -PI / 2)
	for i in 7: _b.add("ember", Shapes.cyl(0.24 - (i % 3) * 0.05, 0.02, 0.7 + 0.3 * (i % 3), 5), x - 0.6 + i * 0.2, UP + 0.5, -6.0 + 0.14 * (i % 2), i)
	for i in 3: _b.add(["gold", "copper", "blue"][i], Shapes.cyl(0.16, 0.1, 0.34, 7), x - 1.2 + i * 1.1, UP + 3.3, -5.9)
	var l := OmniLight3D.new()
	l.position = Vector3(x, UP + 1.3, -4.9)
	l.light_color = Color("#ff9a4a")
	l.omni_range = 9
	l.light_energy = 1.3
	add_child(l)
	_lamp(Vector3(0, UP + 3.6, 0), 13, 0.9)

func _porch() -> void:
	_box("stone", Vector3(0, -0.04, 9.5), Vector3(13.0, 0.92, 4.6))
	_box("floorwood", Vector3(0, UP - 0.035, 9.5), Vector3(12.8, 0.09, 4.6))
	_ramp(Vector2(-2.0, 11.7), Vector2(2.0, 13.9))
	for x in [-6.1, -2.3, 2.3, 6.1]: _box("trim", Vector3(x, UP + 1.6, 11.4), Vector3(0.32, 3.2, 0.32))
	_slab("shingle", [Vector3(-7, UP + 4.1, 7.1), Vector3(7, UP + 4.1, 7.1), Vector3(7, UP + 3.1, 12.3), Vector3(-7, UP + 3.1, 12.3)], [Vector3(-7, UP + 4.35, 7.1), Vector3(7, UP + 4.35, 7.1), Vector3(7, UP + 3.35, 12.3), Vector3(-7, UP + 3.35, 12.3)])
	_b.add("trim", Shapes.box(12.6, 0.26, 0.26), 0, UP + 3.0, 11.4)
	for s in [-1, 1]:
		_box("trim", Vector3(s * 4.2, UP + 0.95, 11.4), Vector3(3.6, 0.12, 0.16))
		_block(Vector3(s * 4.2, UP + 0.5, 11.4), Vector3(3.6, 1.0, 0.16))
		_box("trim", Vector3(s * 6.1, UP + 0.95, 9.4), Vector3(0.16, 0.12, 3.9))
		_block(Vector3(s * 6.1, UP + 0.5, 9.4), Vector3(0.16, 1.0, 3.9))
		for i in 7: _b.add("trim", Shapes.box(0.09, 0.9, 0.09), s * (2.7 + i * 0.5), UP, 11.4)
		for i in 7: _b.add("trim", Shapes.box(0.09, 0.9, 0.09), s * 6.1, UP, 7.7 + i * 0.55)
		_b.add("lantern", Shapes.box(0.26, 0.36, 0.26), s * 2.3, UP + 2.3, 11.7).add("metal", Shapes.box(0.34, 0.07, 0.34), s * 2.3, UP + 2.66, 11.7)

func _wing(r: Rect2, has: Callable) -> void:
	var s := signf(r.get_center().x)
	_base(r)
	_boards(r)
	_frame(Rect2(r.position + Vector2(0.0 if s < 0 else 0.0, 0), r.size), LOW)
	var g: bool = has.call("doors")
	var win := [1.3, 3.1, "window"]
	_wall(Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), LOW, [[3.0, 1.8] + win, [7.0, 1.8] + win], g)
	_wall(r.position, Vector2(r.end.x, r.position.y), LOW, [[2.6, 1.4] + win, [7.4, 1.4] + win], g)
	var far: float = r.position.x if s < 0 else r.end.x
	_wall(Vector2(far, r.position.y), Vector2(far, r.end.y), LOW, [[3.3, 1.8] + win, [7.7, 1.8] + win], g)
	_gable(r, LOW, 3.3, true, true, 0.7)
	_lamp(Vector3(r.get_center().x, UP + 3.0, r.get_center().y), 10, 0.9)
	if s < 0: # kitchen: a counter along the front windows, pots and a strip of tile
		_box("trim", Vector3(-10.6, UP + 0.5, 4.3), Vector3(2.4, 1.0, 1.0))
		_b.add("white", Shapes.box(2.5, 0.1, 1.1), -10.6, UP + 1.0, 4.3)
		for i in 4: _b.add(["copper", "metal", "red", "blue"][i], Shapes.cyl(0.17, 0.2, 0.26, 8), -11.4 + i * 0.5, UP + 1.1, 4.3)
	else: # workshop: tools on the wall and offcuts on the floor
		_b.add("planks", Shapes.box(3.6, 1.3, 0.1), 14.5, UP + 1.5, -5.75)
		for i in 6: _b.add("metal" if i % 2 else "darkwood", Shapes.box(0.12, 0.7 + 0.2 * (i % 3), 0.08), 13.0 + i * 0.6, UP + 1.7, -5.66)
		for i in 5: _b.add("planks", Shapes.box(0.5, 0.1, 1.6 - i * 0.2), 10.1, UP + i * 0.11, 3.6, i * 0.1)

func _chambers(has: Callable) -> void:
	_base(BACK)
	_boards(BACK)
	_frame(BACK, SNUG)
	var g: bool = has.call("doors")
	var win := [1.2, 2.8, "window"]
	_wall(BACK.position, Vector2(7, -17), SNUG, [[2.6, 1.6] + win, [7.0, 1.6] + win, [11.4, 1.6] + win], g)
	for x in [-7.0, 7.0]: _wall(Vector2(x, -17), Vector2(x, -7), SNUG, [[2.6, 1.6] + win, [7.0, 1.6] + win], g)
	var r := Rect2(BACK.position, BACK.size)
	_gable(r, SNUG, 1.45, false, true, 0.6)
	_lamp(Vector3(0, UP + 2.9, -12), 10, 0.8)

func _tower() -> void:
	var P := Vector3(PEAK.x, 0, PEAK.y)
	var ring := func(a: float, r: float, y: float) -> Vector3: return P + Vector3(sin(a) * r, y, cos(a) * r)
	_b.add("stone", Shapes.cyl(4.7, 4.5, 0.95, 10), P.x, -0.5, P.z)
	var c := CollisionShape3D.new()
	var disc := CylinderShape3D.new()
	disc.radius = 4.5
	disc.height = 0.95
	c.shape = disc
	c.position = P + Vector3.UP * (UP - 0.05 - 0.475)
	_solid.add_child(c)
	_b.add("floorwood", Shapes.cyl(4.1, 4.1, 0.06, 10), P.x, UP - 0.05, P.z)
	_ramp(Vector2(P.x - 1.1, P.z + 4.3), Vector2(P.x + 1.1, P.z + 6.0))
	for i in 10: # the walls, with a doorway in front and slits higher up
		var a := i * TAU / 10
		var wide := 2.0 * 4.1 * tan(PI / 10) + 0.12
		var face := Basis(Vector3.UP, a)
		var put := func(id: String, off: Vector3, size: Vector3):
			var at: Vector3 = P + face * (Vector3(0, 0, 4.1) + off)
			_b.add(id, Transform3D(face, at - Vector3.UP * size.y / 2) * Shapes.box(size.x, size.y, size.z))
			_block(at, size, face)
		if i == 0:
			put.call("stone", Vector3(0, UP + 5.35, 0), Vector3(wide, 5.3, 0.4))
			for s in [-1, 1]: put.call("stone", Vector3(s * (wide / 2 - 0.3), UP + 1.35, 0), Vector3(0.6, 2.7, 0.4))
			_b.add("trim", Transform3D(face, P + Vector3(0, UP + 2.65, 4.15)) * Shapes.box(wide - 0.5, 0.24, 0.6))
		elif i % 3 == 0:
			put.call("stone", Vector3(0, UP + 1.9, 0), Vector3(wide, 3.8, 0.4))
			put.call("stone", Vector3(0, UP + 6.6, 0), Vector3(wide, 2.8, 0.4))
			for s in [-1, 1]: put.call("stone", Vector3(s * (wide / 2 - 0.5), UP + 4.5, 0), Vector3(1.0, 1.4, 0.4))
		else: put.call("stone", Vector3(0, UP + 4.0, 0), Vector3(wide, 8.0, 0.4))
		_b.add("trim", Transform3D(face, P + face * Vector3(0, UP + 7.9, 4.15)) * Shapes.box(wide + 0.1, 0.24, 0.6))
	# A ramp winding up inside: one and a half turns, and the upper floor leaves room for the last of it
	var steps := 36
	var turns := TAU * 1.5
	for i in steps:
		var a0 := PI * 0.3 + turns * i / steps
		var a1 := PI * 0.3 + turns * (i + 1.0) / steps
		var y0 := lerpf(UP, TOP, float(i) / steps)
		var y1 := lerpf(UP, TOP, (i + 1.0) / steps)
		_slab("floorwood", [ring.call(a0, 2.0, y0 - 0.25), ring.call(a0, 3.85, y0 - 0.25), ring.call(a1, 3.85, y1 - 0.25), ring.call(a1, 2.0, y1 - 0.25)], [ring.call(a0, 2.0, y0), ring.call(a0, 3.85, y0), ring.call(a1, 3.85, y1), ring.call(a1, 2.0, y1)])
		if i % 3 == 0: _b.add("trim", Shapes.box(0.12, 1.0, 0.12), ring.call(a0, 2.05, 0).x, y0, ring.call(a0, 2.05, 0).z)
	_b.add("trim", Shapes.cyl(0.3, 0.3, TOP - UP, 8), P.x, UP, P.z)
	var post := CollisionShape3D.new()
	var pole := CylinderShape3D.new()
	pole.radius = 0.35
	pole.height = TOP - UP
	post.shape = pole
	post.position = P + Vector3.UP * (TOP + UP) / 2
	_solid.add_child(post)
	var last := PI * 0.3 + turns
	for i in 18:
		var a0 := last + i * TAU / 18
		var a1 := last + (i + 1) * TAU / 18
		var near := 0.05 if i < 10 else 0.0
		if i < 10: _slab("floorwood", [ring.call(a0, near, TOP - 0.2), ring.call(a0, 4.2, TOP - 0.2), ring.call(a1, 4.2, TOP - 0.2), ring.call(a1, near, TOP - 0.2)], [ring.call(a0, near, TOP), ring.call(a0, 4.2, TOP), ring.call(a1, 4.2, TOP), ring.call(a1, near, TOP)])
		else: _slab("floorwood", [ring.call(a0, 0.05, TOP - 0.2), ring.call(a0, 1.9, TOP - 0.2), ring.call(a1, 1.9, TOP - 0.2), ring.call(a1, 0.05, TOP - 0.2)], [ring.call(a0, 0.05, TOP), ring.call(a0, 1.9, TOP), ring.call(a1, 1.9, TOP), ring.call(a1, 0.05, TOP)])
	for i in 10:
		var a := i * TAU / 10
		var face := Basis(Vector3.UP, a)
		_b.add("trim", Transform3D(face, P + face * Vector3(0, TOP + 0.9, 4.15)) * Shapes.box(2.75, 0.14, 0.2))
		_block(P + face * Vector3(0, TOP + 0.55, 4.15), Vector3(2.75, 1.1, 0.2), face)
		_b.add("trim", Transform3D(Basis(Vector3.UP, a + PI / 10), ring.call(a + PI / 10, 4.35, TOP - 0.3)) * Shapes.box(0.26, 3.4, 0.26))
		for s in [-1, 0, 1]: _b.add("trim", Transform3D(face, P + face * Vector3(s * 0.65, TOP, 4.15)) * Shapes.box(0.09, 0.95, 0.09))
	_b.add("shingle", Shapes.cyl(5.4, 0.05, 5.0, 10), P.x, TOP + 2.9, P.z).add("trim", Shapes.cyl(5.1, 5.1, 0.12, 10), P.x, TOP + 2.8, P.z).add("gold", Shapes.cyl(0.12, 0.02, 1.3, 6), P.x, TOP + 7.7, P.z).add("red", Shapes.box(1.2, 0.6, 0.06), P.x + 0.65, TOP + 8.1, P.z)
	_lamp(P + Vector3.UP * (TOP + 2.3), 9, 0.7)

func _garden() -> void:
	var r := Rect2(-25, -30, 50, 48) if House.built("court") else Rect2(-25, -20, 50, 38)
	var post := func(x: float, z: float, turn: float):
		_b.add("white", Shapes.box(0.16, 1.2, 0.16), x, -0.1, z).add("white", Shapes.cyl(0.13, 0.01, 0.16, 4), x, 1.1, z, PI / 4)
		for y in [0.35, 0.8]: _b.add("white", Transform3D(Basis(Vector3.UP, turn), Vector3(x, y, z)) * Shapes.box(2.0, 0.12, 0.08))
		for o in [-0.66, -0.33, 0.33, 0.66]: _b.add("white", Transform3D(Basis(Vector3.UP, turn), Vector3(x, 0, z) + Basis(Vector3.UP, turn) * Vector3(o, 0, 0)) * Shapes.box(0.13, 1.0, 0.06))
	for i in 26:
		var x := r.position.x + i * 2.0
		post.call(x, r.position.y, 0.0)
		if absf(x) > 2.5: post.call(x, r.end.y, 0.0)
	for i in range(1, int(r.size.y/2)): for x in [r.position.x, r.end.x]: post.call(x, r.position.y + i * 2.0, PI / 2)
	_block(Vector3(0, 0.5, r.position.y), Vector3(r.size.x, 1.3, 0.2))
	for s in [-1, 1]:
		_block(Vector3(s * 14.0, 0.5, r.end.y), Vector3(22.0, 1.3, 0.2))
		_block(Vector3(s * 25.0, 0.5, r.get_center().y), Vector3(0.2, 1.3, r.size.y))
		_b.add("trim", Shapes.box(0.3, 3.2, 0.3), s * 2.6, 0, r.end.y)
		for z in [15.2, 11.2]: # beds on both sides of the walk
			_b.add("stone", Shapes.box(6.4, 0.45, 2.2), s * 11.5, -0.1, z).add("soil", Shapes.box(6.0, 0.1, 1.8), s * 11.5, 0.33, z)
			for i in 14:
				var x: float = s * 11.5 - 2.7 + (i % 7) * 0.9
				_b.add("leaf", Shapes.blob(0.26, 0.9, 0), x, 0.5, z - 0.45 + (i / 7) * 0.9, i).add(["red", "white", "gold", "blue"][(i + int(z)) % 4], Shapes.blob(0.15, 0.8, 0), x + 0.05, 0.8 + 0.1 * (i % 3), z - 0.4 + (i / 7) * 0.9)
			_block(Vector3(s * 11.5, 0.1, z), Vector3(6.4, 0.6, 2.2))
		_box("trim", Vector3(s * 6.4, 0.5, 15.0), Vector3(2.4, 0.14, 0.7))
		seat(Vector3(s * 6.4, 0, 15.0), 0.0)
		_b.add("trim", Shapes.box(2.4, 0.7, 0.12), s * 6.4, 0.55, 14.6)
		for o in [-0.9, 0.9]: _b.add("metal", Shapes.box(0.12, 0.55, 0.6), s * 6.4 + o, 0, 15.0)
	_b.add("trim", Shapes.box(6.2, 0.3, 0.4), 0, 3.1, r.end.y)
	for i in 9: _b.add("leaf", Shapes.blob(0.42, 0.7, 0), -2.8 + i * 0.7, 3.35 + 0.1 * (i % 2), r.end.y, i).add("red" if i % 2 else "white", Shapes.blob(0.13, 0.9, 0), -2.7 + i * 0.7, 3.6, r.end.y + 0.25)
	for i in 8: _b.add("stone", Shapes.cyl(0.75, 0.7, 0.1, 7), 0.15 * (i % 2), -0.03, 14.6 + i * 1.2, i) # stepping stones to the gate

class Seat extends Thing:
	var festival := false
	func label() -> String: return "Sit and eat a festival meal" if festival else "Sit down"
	func interact() -> void:
		Home.take_seat(self, festival)

const FEAST := {"speed":10, "defPct":25, "atkPct":15, "coin":5, "exp":5}
static func take_seat(chair: Thing, festival: bool) -> void:
	var p:=Game.player
	if not p or p.dead>0 or p.swimming: return
	var dir:=chair.global_basis.z.normalized()
	var where:=chair.global_position+dir*0.16+Vector3.UP*0.06
	var stand:=p.global_position
	p.sit(where,atan2(dir.x,dir.z))
	p.act.stand=stand
	if not festival: return
	Game.p.buffs["meal"]={"id":"anglers_stew","name":"Festival feast","plus":0,"stats":FEAST.duplicate(),"left":1800.0,"full":1800.0}
	Hero.changed()
	Game.banner.emit("Festival feast · 30 min","+10% speed   +25% defense   +15% attack   +5% coins and EXP",Color("#ffda89"))
	Sfx.play("drink",-4)

func seat(at:Vector3,angle:float,festival:=false) -> void:
	var t:=Seat.new()
	t.festival=festival
	t.reach=1.95
	t.dot_size=0
	_things.append(t)
	Game.world._place(t,to_global(at))
	t.rotation.y=rotation.y+angle

# ---------- Furniture ----------
## Half width, half depth and height, for bumping into. The rug has none.
const BULK := {"bench": [1.3, 0.6, 1.0], "cauldron": [1.1, 0.8, 1.2], "stove": [1.1, 0.7, 1.4], "wheel": [0.9, 0.7, 1.2], "anvil": [0.6, 0.45, 1.1], "loom": [1.1, 0.6, 1.9], "table": [1.9, 0.75, 0.9], "armchair": [0.65, 0.6, 1.0], "bed": [1.15, 1.5, 0.8], "shelf": [1.1, 0.35, 2.4], "lamp": [0.25, 0.25, 1.9], "plant": [0.4, 0.4, 1.0], "rack": [1.1, 0.35, 1.8], "tank": [1.0, 0.45, 1.5], "trophy": [0.9, 0.4, 2.0], "throne": [0.85, 0.75, 1.6]}
func _spot(k: String, what: String) -> void:
	var q: Array = House.SPOTS[k]
	var at := Transform3D(Basis(Vector3.UP, q[2]), House.spot_position(k) + Vector3.UP * 0.02)
	var t := Worktable.new(House.FURNISH[what].get("skill", "") if what else "", k, what)
	Game.world.add_child(t)
	t.global_position = to_global(at.origin)
	t.rotation.y = rotation.y + q[2]
	Game.world.things.append(t)
	_things.append(t)
	if not what:
		for s in [-1, 1]:
			_b_later(at, Vector3(0, 0, s * 0.7), Vector3(1.5, 0.03, 0.06))
			_b_later(at, Vector3(s * 0.75, 0, 0), Vector3(0.06, 0.03, 1.46))
		return
	var m := MeshInstance3D.new()
	m.mesh = piece(what, _ink)
	m.transform = at
	add_child(m)
	if what == "lamp": _glow(at.origin + Vector3.UP * 1.9)
	if BULK.has(what): _block(at * Vector3(0, BULK[what][2] / 2, 0), Vector3(BULK[what][0] * 2, BULK[what][2], BULK[what][1] * 2), at.basis)
func _glow(at: Vector3) -> void:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = Color("#ffd8a0")
	l.omni_range = 6
	l.light_energy = 0.8
	add_child(l)
## Chalk on the floor where something could go.
func _b_later(at: Transform3D, off: Vector3, size: Vector3) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = Fx.flat(Color(1, 1, 1, 0.55))
	m.transform = at * Transform3D(Basis(), off)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

static func piece(what: String, ink := {}) -> ArrayMesh:
	var b := Shapes.Batch.new()
	var legs := func(x: float, z: float, h: float, t := 0.14): for s in [-1, 1]: for e in [-1, 1]: b.add("trim", Shapes.box(t, h, t), s * x, 0, e * z)
	match what:
		"bench":
			legs.call(1.1, 0.42, 0.9, 0.2)
			b.add("wood", Shapes.box(2.6, 0.16, 1.2), 0, 0.86, 0).add("trim", Shapes.box(2.2, 0.1, 0.9), 0, 0.25, 0).add("metal", Shapes.box(0.34, 0.3, 0.34), -1.1, 1.0, 0.4).add("metal", Shapes.box(1.0, 0.03, 0.2), 0.3, 1.03, 0.1, 0.4).add("trim", Shapes.box(0.25, 0.08, 0.25), 0.8, 1.02, -0.1).add("wood", Shapes.box(1.2, 0.08, 0.3), -0.2, 1.02, -0.35, -0.1)
			for i in 3: b.add("wood", Shapes.box(1.6, 0.09, 0.22), 0.1, 0.36 + i * 0.1, 0.1, i * 0.05)
		"cauldron":
			legs.call(0.9, 0.5, 0.8)
			b.add("wood", Shapes.box(2.2, 0.14, 1.3), 0, 0.8, 0).add("metal", Shapes.cyl(0.3, 0.46, 0.5, 10), -0.4, 0.95, 0.05).add("glow", Shapes.cyl(0.4, 0.4, 0.05, 10), -0.4, 1.4, 0.05)
			for i in 5: b.add(["red", "blue", "green", "glow", "gold"][i], Shapes.blob(0.13, 1.2, 0), 0.25 + (i % 3) * 0.32, 1.1, -0.35 + (i / 3) * 0.5).add("white", Shapes.cyl(0.05, 0.04, 0.14, 5), 0.25 + (i % 3) * 0.32, 1.2, -0.35 + (i / 3) * 0.5)
			b.add("trim", Shapes.box(2.2, 0.08, 0.3), 0, 1.75, -0.5).add("trim", Shapes.box(0.1, 1.0, 0.1), -1.0, 0.8, -0.55).add("trim", Shapes.box(0.1, 1.0, 0.1), 1.0, 0.8, -0.55)
			for i in 6: b.add(["green", "gold", "red"][i % 3], Shapes.cyl(0.1, 0.08, 0.26, 6), -0.85 + i * 0.33, 1.83, -0.5)
		"stove":
			b.add("stone", Shapes.box(2.2, 1.0, 1.3), 0, 0, 0).add("slate", Shapes.box(2.3, 0.12, 1.4), 0, 1.0, 0).add("ember", Shapes.box(0.8, 0.42, 0.05), -0.4, 0.25, 0.66).add("metal", Shapes.box(0.95, 0.07, 0.1), -0.4, 0.7, 0.68)
			b.add("metal", Shapes.cyl(0.28, 0.32, 0.32, 9), -0.5, 1.12, 0.1).add("red", Shapes.cyl(0.26, 0.26, 0.04, 9), -0.5, 1.4, 0.1).add("copper", Shapes.cyl(0.3, 0.34, 0.12, 9), 0.5, 1.12, 0.2).add("trim", Shapes.box(0.1, 0.06, 0.7), 0.5, 1.18, 0.7).add("stone", Shapes.box(0.6, 2.4, 0.5), 0.6, 1.1, -0.4)
		"wheel":
			b.add("trim", Shapes.box(1.7, 0.85, 1.1), 0, 0, 0).add("wood", Shapes.box(1.9, 0.12, 1.3), 0, 0.85, 0).add("stone", Shapes.cyl(0.42, 0.42, 0.14, 14), -0.25, 1.4, 0.07, 0, -PI / 2)
			for s in [-1, 1]: b.add("metal", Shapes.box(0.08, 0.6, 0.08), -0.25, 0.95, s * 0.2)
			for i in 4: b.add(["red", "blue", "green", "glow"][i], Shapes.cyl(0.11, 0.02, 0.18, 6), 0.35 + (i % 2) * 0.3, 0.97, -0.2 + (i / 2) * 0.35)
		"anvil":
			b.add("bark", Shapes.cyl(0.5, 0.42, 0.55, 9), 0, 0, 0).add("metal", Shapes.box(0.5, 0.2, 0.42), 0, 0.55, 0).add("metal", Shapes.box(0.34, 0.2, 0.3), 0, 0.72, 0).add("metal", Shapes.box(1.1, 0.26, 0.44), 0, 0.9, 0).add("metal", Shapes.cyl(0.2, 0.02, 0.5, 6), 0.55, 1.05, 0, 0, 0, -PI / 2).add("trim", Shapes.box(0.08, 0.08, 0.7), -0.15, 1.18, 0.1, 0.4).add("metal", Shapes.box(0.3, 0.16, 0.16), -0.02, 1.16, 0.4, 0.4)
		"loom":
			for s in [-1, 1]: b.add("trim", Shapes.box(0.14, 2.0, 0.14), s * 1.0, 0, -0.3).add("trim", Shapes.box(0.14, 0.14, 1.2), s * 1.0, 0.7, 0)
			for y in [0.7, 1.9]: b.add("trim", Shapes.box(2.1, 0.14, 0.14), 0, y, -0.3)
			for i in 15: b.add("white", Shapes.box(0.03, 1.2, 0.03), -0.84 + i * 0.12, 0.75, -0.3)
			for i in 6: b.add(["red", "gold", "blue"][i % 3], Shapes.box(1.76, 0.09, 0.05), 0, 0.84 + i * 0.1, -0.28)
			b.add("trim", Shapes.box(1.5, 0.1, 0.4), 0, 0.5, 0.6)
		"table":
			legs.call(1.6, 0.5, 0.8, 0.18)
			b.add("wood", Shapes.box(3.8, 0.14, 1.5), 0, 0.78, 0).add("red", Shapes.box(3.9, 0.02, 0.5), 0, 0.925, 0)
			for i in 3: b.add("white", Shapes.cyl(0.22, 0.24, 0.03, 9), -1.2 + i * 1.2, 0.93, 0.5)
			b.add("gold", Shapes.cyl(0.14, 0.05, 0.3, 6), 0, 0.93, 0).add("lantern", Shapes.cyl(0.05, 0.05, 0.3, 5), 0, 1.2, 0).add("copper", Shapes.cyl(0.34, 0.4, 0.14, 9), 1.1, 0.93, 0)
			for i in 4: b.add("red" if i % 2 else "gold", Shapes.blob(0.12, 0.9, 0), 1.0 + (i % 2) * 0.2, 1.12, -0.08 + (i / 2) * 0.18)
			for s in [-1, 1]: b.add("wood", Shapes.box(3.0, 0.1, 0.4), 0, 0.44, s * 1.1).add("trim", Shapes.box(0.12, 0.44, 0.36), -1.2, 0, s * 1.1).add("trim", Shapes.box(0.12, 0.44, 0.36), 1.2, 0, s * 1.1)
		"armchair": b.add("red", Shapes.box(1.2, 0.5, 1.1), 0, 0.1, 0).add("red", Shapes.box(1.2, 1.0, 0.28), 0, 0.5, -0.42).add("red", Shapes.box(0.26, 0.4, 1.0), -0.5, 0.5, 0).add("red", Shapes.box(0.26, 0.4, 1.0), 0.5, 0.5, 0).add("white", Shapes.box(0.66, 0.16, 0.7), 0, 0.6, 0.06).add("trim", Shapes.box(1.3, 0.12, 1.2), 0, 0, 0)
		"bed":
			b.add("trim", Shapes.box(2.3, 0.35, 3.0), 0, 0.1, 0).add("white", Shapes.box(2.1, 0.3, 2.8), 0, 0.42, 0).add("blue", Shapes.box(2.2, 0.16, 1.9), 0, 0.68, 0.45).add("white", Shapes.box(0.85, 0.2, 0.5), -0.5, 0.72, -1.05).add("white", Shapes.box(0.85, 0.2, 0.5), 0.5, 0.72, -1.05).add("wood", Shapes.box(2.3, 1.3, 0.14), 0, 0.1, -1.48)
			for s in [-1, 1]: for e in [-1, 1]: b.add("trim", Shapes.box(0.16, 2.5, 0.16), s * 1.1, 0, e * 1.45)
			b.add("blue", Shapes.box(2.5, 0.1, 3.2), 0, 2.5, 0).add("gold", Shapes.box(2.56, 0.07, 3.26), 0, 2.44, 0)
		"shelf":
			b.add("trim", Shapes.box(2.2, 2.4, 0.08), 0, 0, -0.3)
			for s in [-1, 1]: b.add("wood", Shapes.box(0.1, 2.4, 0.6), s * 1.06, 0, 0)
			for j in 5: b.add("wood", Shapes.box(2.2, 0.08, 0.6), 0, j * 0.58, 0)
			for j in 4: for i in 11:
				if (i * 7 + j * 3) % 8 == 0: continue
				b.add(["red", "blue", "green", "gold", "white"][(i * 3 + j) % 5], Shapes.box(0.13, 0.34 + 0.05 * ((i + j) % 3), 0.34), -0.86 + i * 0.17, 0.08 + j * 0.58, 0.02)
		"rug":
			b.add("fur", Shapes.cyl(1.0, 0.95, 0.06, 9), 0, 0, 0).add("fur", Shapes.cyl(0.5, 0.45, 0.07, 8), 0, 0, 0.95)
			for s in [-1, 1]: for e in [-1, 1]: b.add("fur", Shapes.box(0.5, 0.06, 0.9), s * 0.95, 0, e * 0.7, s * e * 0.8)
			b.add("fur", Shapes.blob(0.38, 0.8, 1), 0, 0.2, 1.5).add("darkwood", Shapes.blob(0.1, 1, 0), 0, 0.24, 1.86)
			for s in [-1, 1]: b.add("fur", Shapes.blob(0.13, 1, 0), s * 0.26, 0.48, 1.38)
		"lamp": b.add("metal", Shapes.cyl(0.26, 0.2, 0.08, 8), 0, 0, 0).add("metal", Shapes.cyl(0.04, 0.04, 1.6, 6), 0, 0, 0).add("lantern", Shapes.cyl(0.34, 0.2, 0.42, 8), 0, 1.55, 0)
		"plant":
			b.add("roof", Shapes.cyl(0.24, 0.36, 0.5, 8), 0, 0, 0)
			for i in 9: b.add("leaf", Shapes.box(0.14, 0.95, 0.03), 0, 0.45, 0, i * 0.7, 0.35 + 0.28 * (i % 3))
		"rack":
			b.add("trim", Shapes.box(2.2, 1.7, 0.1), 0, 0.1, -0.25).add("wood", Shapes.box(2.3, 0.12, 0.6), 0, 0.1, 0)
			for i in 5: b.add("metal", Shapes.box(0.1, 1.1, 0.05), -0.85 + i * 0.42, 0.5, 0.0, 0, 0, 0.05 * (i - 2)).add("gold", Shapes.box(0.32, 0.07, 0.09), -0.85 + i * 0.42, 0.5, 0.0).add("red" if i % 2 else "blue", Shapes.box(0.08, 0.3, 0.08), -0.85 + i * 0.42, 0.22, 0.0)
		"tank":
			b.add("trim", Shapes.box(2.0, 0.7, 0.9), 0, 0, 0).add("water", Shapes.box(1.9, 0.72, 0.8), 0, 0.72, 0).add("trim", Shapes.box(2.0, 0.08, 0.9), 0, 1.46, 0).add("sand", Shapes.box(1.92, 0.12, 0.82), 0, 0.7, 0)
			for i in 5: b.add(["gold", "red", "white"][i % 3], Shapes.blob(0.1, 0.8, 0), -0.7 + i * 0.35, 0.98 + 0.1 * (i % 3), 0.41).add(["gold", "red", "white"][i % 3], Shapes.cyl(0.07, 0.01, 0.12, 4), -0.82 + i * 0.35, 0.98 + 0.1 * (i % 3), 0.41, 0, 0, PI / 2)
			for i in 4: b.add("leaf", Shapes.box(0.06, 0.45, 0.02), -0.8 + i * 0.5, 0.76, 0.42)
		"trophy":
			b.add("trim", Shapes.box(1.7, 0.5, 0.8), 0, 0, 0).add("gold", Shapes.box(0.8, 0.16, 0.05), 0, 0.2, 0.42).add("wood", Shapes.cyl(0.62, 0.62, 0.1, 9), 0, 1.35, -0.2, 0, PI / 2).add("red", Shapes.blob(0.42, 0.9, 1), 0, 1.35, 0.12).add("red", Shapes.box(0.36, 0.28, 0.62), 0, 1.1, 0.5).add("trim", Shapes.box(0.2, 0.9, 0.2), 0, 0.45, -0.25)
			for s in [-1, 1]: b.add("gold", Shapes.blob(0.09, 1, 0), s * 0.2, 1.48, 0.44).add("white", Shapes.cyl(0.11, 0.01, 0.62, 6), s * 0.26, 1.6, 0.0, 0, -0.5, -s * 0.5)
			for i in 4: b.add("white", Shapes.cyl(0.04, 0.0, 0.12, 4), -0.14 + i * 0.09, 1.1, 0.8, 0, PI)
		"throne":
			b.add("trim", Shapes.box(1.7, 0.3, 1.5), 0, 0, 0).add("wood", Shapes.box(1.4, 0.5, 1.1), 0, 0.3, 0).add("red", Shapes.box(1.0, 0.12, 0.9), 0, 0.8, 0.06).add("wood", Shapes.box(1.4, 1.9, 0.22), 0, 0.3, -0.55).add("red", Shapes.box(1.0, 1.1, 0.08), 0, 0.9, -0.42)
			for s in [-1, 1]: b.add("wood", Shapes.box(0.22, 0.5, 1.1), s * 0.62, 0.75, 0).add("gold", Shapes.blob(0.14, 1, 0), s * 0.62, 1.3, 0.5)
			for i in 5: b.add("white", Shapes.cyl(0.1, 0.01, 0.4 + 0.16 * (2 - absi(i - 2)), 5), -0.56 + i * 0.28, 2.2, -0.55)
	var wood: Color = ink.get("walls", Color("#c08a58"))
	var trim: Color = ink.get("trim", Color("#c08a58"))
	return b.mesh({"wood": Shapes.tinted("boards", wood.lightened(0.08)), "trim": Shapes.tinted("boards", trim.darkened(0.45)), "stone": Shapes.tinted("ruin", Color("#f0e8ea")), "white": Shapes.tinted("plaster", Color("#fff6e8")), "red": Shapes.tinted("plaster", Color("#b8403c")), "blue": Shapes.tinted("plaster", Color("#4a70b8")), "green": Shapes.tinted("plaster", Color("#5a9a50")), "fur": Shapes.tinted("plaster", Color("#7a5236")), "glow": Fx.flat(Color("#8dffb0"))})
