class_name GodBanner extends Node3D
## A god's banner in a town. Nothing stands here until the god reaches tier 5, and every 5 tiers after that it's finer.
var god: String
var _stand: Node3D
var _grade := -1

func _init(g: String, turn: float) -> void:
	god = g
	rotation.y = turn

func _ready() -> void:
	Game.faith_changed.connect(func(): if is_inside_tree(): refresh(true))
func _enter_tree() -> void: refresh.call_deferred() # it may have changed while you were on another map

func refresh(live := false) -> void:
	var now := Worship.grade(god)
	if now == _grade or not is_inside_tree(): return
	var grew := live and now > _grade
	_grade = now
	if _stand: _stand.queue_free()
	_stand = null
	if now == 0: return
	_stand = Node3D.new()
	add_child(_stand)
	var b := Shapes.Batch.new()
	var trim := "gold" if now >= 3 else "copper" if now == 2 else "darkwood"
	b.add("rock", Shapes.cyl(0.36, 0.28, 0.26, 8), 0, -0.06).add("darkwood", Shapes.cyl(0.075, 0.06, 4.3, 7), 0, 0)
	b.add(trim, Shapes.box(1.5, 0.09, 0.09), 0, 3.96, 0.1).add(trim, Shapes.cyl(0.1, 0.02, 0.4, 6), 0, 4.28)
	for s in [-1, 1]: b.add(trim, Shapes.blob(0.085, 1, 0), s * 0.76, 4.0, 0.1)
	if now >= 4: b.add("gold", Shapes.cyl(0.14, 0.14, 0.1, 8), 0, 1.0).add("gold", Shapes.cyl(0.14, 0.14, 0.1, 8), 0, 3.6)
	_stand.add_child(b.node())
	var q := PlaneMesh.new()
	q.orientation = PlaneMesh.FACE_Z
	q.size = Vector2(1.25, 2.5)
	q.subdivide_depth = 8
	var cloth := MeshInstance3D.new()
	cloth.mesh = q
	cloth.position = Vector3(0, 2.72, 0.14)
	var m := ShaderMaterial.new()
	m.shader = preload("res://things/banner.gdshader")
	m.set_shader_parameter("tex", load("res://assets/worship/%s_%d.png" % [god, now]))
	m.set_shader_parameter("glow", 0.55 if now >= 5 else 0.12)
	m.set_shader_parameter("lead", position.x + position.z)
	cloth.material_override = m
	_stand.add_child(cloth)
	if not grew: return
	_stand.scale = Vector3(1, 0.05, 1)
	create_tween().tween_property(_stand, "scale:y", 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Game.fx.burst(global_position + Vector3.UP * 2.6, [Worship.GODS[god].ink, "#ffffff"], 30, {"up": 4.0, "speed": 2.5, "life": 1.0})

func _process(delta: float) -> void:
	if _grade < Worship.TIERS / Worship.STEP or not Game.player or randf() > delta * 2.0 or Combat.flat_dist(Game.player.global_position, global_position) > 26: return
	Game.fx.burst(global_position + Vector3(randf_range(-0.6, 0.6), randf_range(1.6, 3.9), 0.2), [Worship.GODS[god].ink], 1, {"grav": -0.5, "speed": 0.2, "up": 0.4, "life": 1.8, "size": 0.09})
