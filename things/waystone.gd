class_name Waystone extends Thing
## Heals you and becomes the place you return to if you fall.
var data: Dictionary
func _init(d: Dictionary) -> void:
	data = d
	reach = 2.4
	dot = Color("#5fe0d0")
	dot_size = 2
var _heart := Node3D.new()
var _runes: MeshInstance3D
var _wake := 0.0

func _build() -> void:
	var base := Shapes.Batch.new()
	var runes := Shapes.Batch.new()
	base.add("slate", Shapes.cyl(0.96, 0.9, 0.24, 8), 0, -0.1)
	base.add("brick", Shapes.cyl(0.79, 0.69, 0.18, 8), 0, 0.14)
	base.add("gold", Shapes.cyl(0.62, 0.6, 0.055, 8), 0, 0.32)
	base.add("slate", Shapes.cyl(0.56, 0.4, 0.41, 8), 0, 0.375)
	base.add("gold", Shapes.cyl(0.41, 0.44, 0.06, 8), 0, 0.785)
	for side in [-1, 1]:
		var x: float = side * 0.55
		base.add("slate", Shapes.box(0.22, 1.34, 0.42), x, 0.3)
		base.add("brick", Shapes.box(0.25, 0.48, 0.46), x, 0.38)
		base.add("gold", Shapes.box(0.26, 0.065, 0.47), x, 0.86)
		base.add("gold", Shapes.box(0.25, 0.07, 0.44), x, 1.62)
		base.add("brick", Shapes.cyl(0.21, 0.025, 0.54, 4), x, 1.69)
		for z in [-0.218, 0.218]:
			for j in 3:
				runes.add("stonegem", Shapes.box(0.088, 0.088, 0.024), x, 1.03 + j * 0.2, z, 0, 0, PI/4)
	add_child(base.node())
	_runes = runes.node()
	_runes.material_override = Fx.flat(Color("#8dfff3"))
	add_child(_runes)
	var crystal := Shapes.Batch.new()
	crystal.add("stonegem", Shapes.cyl(0.0, 0.35, 0.62, 5), 0, -0.62)
	crystal.add("stonegem", Shapes.cyl(0.35, 0.0, 0.62, 5))
	crystal.add("gold", Shapes.cyl(0.36, 0.36, 0.055, 5), 0, -0.027)
	_heart.add_child(crystal.node())
	add_child(_heart)
	_animate(0.0, 0.0)

func _animate(t: float, wake: float) -> void:
	_runes.visible = wake > 0.5
	_heart.scale = Vector3.ONE * lerpf(0.55, 1.0, wake)
	_heart.position.y = lerpf(1.18, 1.8 + sin(t * 2.6) * 0.075, wake)
	_heart.rotation.y = t * 0.85 * wake

func _ready() -> void:
	_build()
	_wake = 1.0 if _known() else 0.0
	Game.world.pillar(position.x, position.z, 0.6, position.y - 0.5, position.y + 2.5)
func _known() -> bool: return Game.p.get("stones", []).has(data.id)
func label() -> String: return "Rest at waystone" if _known() else "Awaken waystone"
func interact() -> void:
	Game.toast.emit("Rested. Health restored and return point set." if _known() else "Waystone awakened. You will return here if you fall.")
	if not _known(): Game.p.stones.append(data.id)
	Game.p.way = data.id
	Game.p.hp = Game.stats.hp
	Game.p.res = Game.stats.res
	Game.fx.ring(global_position, 2.0, Color("#78ffe2"), 0.65)
	Game.fx.burst(global_position + Vector3.UP * 1.4, ["#5fe0d0", "#d8fff8"], 30, {"grav": -2.0, "speed": 2.0, "up": 3.0, "life": 1.0})
	Sfx.play("discover")
	Game.save()

func _process(delta: float) -> void:
	_wake = move_toward(_wake, 1.0 if _known() else 0.0, delta * 2.2)
	_animate(Game.time, smoothstep(0.0, 1.0, _wake))
	if _wake > 0.5 and randf() < delta:
		Game.fx.burst(global_position + Vector3.UP, ["#5fe0d0"], 1, {"grav": -1.5, "speed": 0.2, "up": 0.6, "life": 1.4, "size": 0.09, "spread": 0.5})
