class_name GatherNode extends Thing
## A tree, ore vein, fishing spot or bush from Life.NODES. Used up when gathered, then grows back.
const DOTS := {"lumberjacking": "#ffb84a", "mining": "#e08a4c", "fishing": "#d9f6ff", "foraging": "#d9b3ff"}
var kind: String
var spec: Dictionary
var skill: String
var _live: Node3D
var _spent: Node3D
var _shape: CollisionShape3D
var _rings: Array[MeshInstance3D] = []
var _fish: MeshInstance3D
var _seed := randf() * 6

func _init(k: String) -> void:
	kind = k
	spec = Life.NODES[k]
	skill = spec.skill
	reach = 4.2 if skill == "fishing" else 2.1
	dot = Color(spec.get("dot", DOTS[skill]))

func label() -> String: return Life.prompt(kind)
func label_height() -> float: return 1.2 if skill in ["fishing", "foraging"] else 2.6

func _ready() -> void:
	var y := position.y
	var spent := Shapes.Batch.new()
	match skill:
		"lumberjacking":
			_live = MeshInstance3D.new()
			_live.mesh = Desert.palm_mesh() if kind == "ironpalm" else World.tree_mesh("oak")
			_live.rotation.y = _seed
			spent.add("bark", Shapes.cyl(0.36, 0.33, 0.5, 9), 0, -0.1, 0)
			spent.add("planks", Shapes.cyl(0.29, 0.29, 0.025, 9), 0, 0.4, 0)
			for i in 5:
				var a := TAU * i / 5
				spent.add("bark", Shapes.cyl(0.13, 0.16, 0.44, 5), cos(a) * 0.55, -0.06, -sin(a) * 0.55, a, 0, 0.87)
			_shape = Game.world.pillar(position.x, position.z, 0.42, y - 1, y + 3)
		"mining":
			var ore := "sunsteel" if kind == "sunsteel" else "copper"
			var vein := Shapes.Batch.new()
			vein.add("rock", Shapes.blob(0.94, 0.84, 0), 0, 0.4, 0, _seed)
			vein.add("rock", Shapes.blob(0.51, 0.9, 0), 0.7, 0.21, 0.3, _seed * 2)
			for i in 6:
				var a := TAU * i / 6 + _seed
				var radius := 0.18 + 0.05 * (i % 2)
				vein.add(ore, Shapes.cyl(radius, radius * 0.72, 0.56, 5), cos(a) * 0.5, 0.63, -sin(a) * 0.5, a, 0, -0.52)
			vein.add(ore, Shapes.cyl(0.29, 0.2, 0.48, 5), 0, 0.92, 0, _seed)
			_live = vein.node()
			spent.add("rock", Shapes.blob(0.7, 0.4, 0), 0, 0.05, 0, _seed).add("rock", Shapes.blob(0.35, 0.5, 0), 0.7, 0.05, 0.3)
			_shape = Game.world.pillar(position.x, position.z, 0.8, y - 1, y + 1.3)
		"foraging":
			_live = MeshInstance3D.new()
			_live.mesh = World.plant_mesh("sunbloom" if kind == "sunbloom" else "sage", 1.38)
			_live.rotation.y = _seed
			for i in 5:
				var a := TAU * i / 5
				spent.add("pine", Shapes.cyl(0.047, 0.025, 0.26, 5), cos(a) * 0.08, -0.04, -sin(a) * 0.08, a, 0, -0.55)
		"fishing":
			position.y = WorldMap.WATER
			_live = Node3D.new()
			for i in 3:
				var r := MeshInstance3D.new()
				var t := TorusMesh.new()
				t.inner_radius = 0.85
				t.outer_radius = 1.0
				t.rings = 14
				t.ring_segments = 3
				r.mesh = t
				r.scale.y = 0.05
				r.material_override = Fx.flat(Color(0.93, 0.98, 1, 0.8))
				_live.add_child(r)
				_rings.append(r)
			_fish = MeshInstance3D.new()
			var fish := Shapes.Batch.new()
			fish.add("water", Shapes.blob(0.15, 0.82, 0), 0, 0, 0.08)
			fish.add("water", Shapes.blob(0.13, 0.77, 0), 0, 0, -0.07)
			fish.add("water", Shapes.cyl(0.12, 0.036, 0.18, 4), 0, 0, -0.33, 0, PI / 2)
			_fish.mesh = fish.mesh()
			_fish.material_override = Fx.flat(Color("#f0b640" if kind == "gilded_carp" else "#7fb2c9"))
			_live.add_child(_fish)
	_spent = spent.node()
	_spent.visible = false
	add_child(_live)
	add_child(_spent)

func interact() -> void: if Life.allowed(kind): Game.player.gather(self, kind)

func nudge() -> void:
	if skill == "fishing": return
	var t := create_tween()
	for a in [0.05, -0.04, 0.02, 0.0]: t.tween_property(_live, "rotation:z", a, 0.05)

func finish() -> void:
	var l := spec
	var p := Game.player
	var n := 2 if randf() < Life.double(Game.p.life[skill].lv) else 1
	var at := p.global_position if skill == "fishing" else global_position + Combat.dir(Combat.angle_to(global_position, p.global_position)) * 0.7
	Loot.drop(l.item, n, at, true)
	Hero.gain_life(skill, l.exp)
	Game.pop(p.global_position + Vector3.UP * 2.1, "+%d %s" % [l.exp, Life.ALL[skill].name], Color("#a9ecc0"), 0.8)
	Sfx.play("gather")
	Game.fx.burst(global_position + Vector3.UP * 0.8, l.chips, 18)
	ready_to_use = false
	_live.visible = false
	_spent.visible = true
	if skill == "mining": _shape.set_deferred("disabled", true)
	Game.after(l.respawn * randf_range(0.9, 1.2), _regrow)

func _regrow() -> void:
	if skill == "mining" and Combat.flat_dist(Game.player.global_position, global_position) < 1.4:
		Game.after(1.0, _regrow) # don't grow back on top of someone
		return
	reset()
	create_tween().tween_property(_live, "scale", Vector3.ONE, 0.3).from(Vector3.ONE * 0.01)

func reset() -> void:
	ready_to_use = true
	_live.visible = true
	_spent.visible = false
	if _shape: _shape.disabled = false

func _process(_d: float) -> void:
	if skill != "fishing" or not ready_to_use: return
	for i in 3:
		var k := fmod(Game.time * 0.5 + i / 3.0 + _seed, 1.0)
		_rings[i].scale = Vector3(0.3 + k * 1.3, 0.05, 0.3 + k * 1.3)
		_rings[i].material_override.albedo_color.a = (1 - k) * 0.9
	var k := fmod(Game.time * 0.45 + _seed, 2.4)
	_fish.visible = k < 0.6
	_fish.position = Vector3(cos(_seed) * (k - 0.3) * 2, sin(k / 0.6 * PI) * 0.8 - 0.1, sin(_seed) * (k - 0.3) * 2)
	_fish.rotation = Vector3((k - 0.3) * 4, PI / 2 - _seed, 0)
