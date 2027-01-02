class_name Hawk extends Node3D
## The Bowman's hawk. It circles, and dives at whatever its owner is fighting. A friend's hawk only looks the part.
const REST := 2.2
var keeper: Node3D
var real := true
var target: Mob
var _t := randf() * 9
var _rest := 1.0
var _state := "circle"
var _wings: Array[MeshInstance3D] = []
var _call := {}         ## a commanded strike: at, radius, opt

func _init(who: Node3D, mine := true) -> void:
	keeper = who
	real = mine

func _ready() -> void:
	add_to_group("hawks")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	var b := Shapes.Batch.new()
	b.add("wood", Shapes.blob(0.17, 0.8, 0), 0, 0, 0).add("wood", Shapes.blob(0.11, 1.0, 0), 0, 0.07, 0.2).add("beak", Shapes.cyl(0.05, 0.0, 0.14, 4), 0, 0.06, 0.28, 0, PI / 2).add("wood", Shapes.box(0.16, 0.03, 0.3), 0, 0.0, -0.3)
	var mats := {"wood": Fx.flat(Color("#7a4a2c")), "beak": Fx.flat(Color("#ffc84a")), "wing": Fx.flat(Color("#9a6238")), "tip": Fx.flat(Color("#f4e4c4"))}
	var body := MeshInstance3D.new()
	body.mesh = b.mesh(mats)
	add_child(body)
	for side in [-1, 1]:
		var w := Shapes.Batch.new()
		w.add("wing", Shapes.box(0.42, 0.03, 0.26), side * 0.24).add("tip", Shapes.box(0.22, 0.03, 0.18), side * 0.54, 0, -0.03)
		var m := MeshInstance3D.new()
		m.mesh = w.mesh(mats)
		m.position = Vector3(side * 0.08, 0.06, 0)
		add_child(m)
		_wings.append(m)
	global_position = keeper.global_position + Vector3(0.6, 3, 0)
	reset_physics_interpolation()

## Dives on a spot at once.
func strike(at: Vector3, radius: float, opt: Dictionary, times := 1) -> void:
	_call = {"at": at, "radius": radius, "opt": opt, "times": times}
	_state = "dive"

func _physics_process(delta: float) -> void:
	if not is_instance_valid(keeper) or not keeper.is_inside_tree(): return queue_free()
	_t += delta
	_rest -= delta
	visible = keeper.visible
	var home := keeper.global_position + Combat.dir(_t * 1.5) * 1.7 + Vector3.UP * (2.7 + 0.25 * sin(_t * 2.1))
	var to := home
	var pace := 9.0
	if _state == "dive":
		var end: Vector3
		if _call: end = _call.at + Vector3.UP * 0.3
		elif is_instance_valid(target) and target.hittable(): end = target.global_position + Vector3.UP * (0.8 + target.air)
		else:
			_state = "circle"
			return
		to = end
		pace = 26.0
		if global_position.distance_to(end) < 0.7: _land(end)
	elif real and _rest <= 0 and Game.stats.get("hawk", 0.0) > 0:
		target = keeper._aimed if is_instance_valid(keeper._aimed) and keeper._aimed.hittable() and keeper._aimed.fighting() else null
		if target == null: for m in Game.mobs: if m.hittable() and m.fighting() and m.foe == keeper and Combat.flat_dist(m.global_position, keeper.global_position) < 18: target = m
		if target and Combat.flat_dist(target.global_position, keeper.global_position) < 26: _state = "dive"
		else: _rest = 0.3
	var way := to - global_position
	if way.length() > 40: global_position = home
	else: global_position = global_position.move_toward(to, maxf(pace, way.length() * 2.5 if _state == "circle" else 0.0) * delta)
	if Vector2(way.x, way.z).length() > 0.1: rotation.y = lerp_angle(rotation.y, atan2(way.x, way.z), minf(1, delta * 9))
	rotation.x = -0.7 if _state == "dive" and way.y < -0.5 else 0.0
	var flap := sin(_t * (22 if _state == "circle" else 6)) * 0.55
	_wings[0].rotation.z = flap
	_wings[1].rotation.z = -flap

func _land(at: Vector3) -> void:
	_state = "circle"
	_rest = REST
	if _call: for i in _call.get("times", 1): # the first as it lands, and the rest while it tears about
		if i == 0: _rake(at, _call)
		else: Game.after(i * 0.24, _rake.bind(at, _call.merged({"opt": _call.opt.merged({"stun": 0.0, "knock": 1.0}, true)}, true)))
	if real:
		if not _call: Net.speak("hero", at, func(): Game.fx.burst(at, ["#f4e4c4", "#7a4a2c"], 10, {"speed": 3.0, "up": 3.0}))
		if not _call and is_instance_valid(target): Combat.strike(target, {"mult": Game.stats.hawk / 100.0, "knock": 1.0, "light": true, "pet": true}, global_position)
		if not _call: Sfx.play("arrow")
	_call = {}
	target = null

func _rake(at: Vector3, what: Dictionary) -> void:
	Net.speak("hero", at, func():
		Game.fx.burst(at, ["#f4e4c4", "#7a4a2c"], 10, {"speed": 3.0, "up": 3.0})
		if is_instance_valid(keeper): Game.fx.ranger("hawk_strike",at,keeper.facing)
		Game.fx.ring(at, what.radius, Color("#fff0c8"), 0.4)
		Sfx.play("boom"))
	if real: for m: Mob in Game.mobs.duplicate(): if m.hittable() and Combat.flat_dist(m.global_position, at) < what.radius + 0.4 * m.girth(): Combat.strike(m, what.opt, at - Vector3.UP * 0.2)
