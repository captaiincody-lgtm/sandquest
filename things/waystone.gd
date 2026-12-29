class_name Waystone extends Thing
## Heals you and becomes the place you return to if you fall.
var data: Dictionary
func _init(d: Dictionary) -> void:
	data = d
	reach = 2.4
	dot = Color("#5fe0d0")
	dot_size = 2
func _ready() -> void:
	add_child(Shapes.Batch.new().add("brick", Shapes.cyl(0.9, 0.8, 0.3, 8), 0, -0.05, 0).add("stonegem", Shapes.box(0.8, 2.3, 0.6), 0, 0.2, 0).add("brick", Shapes.box(1, 0.25, 0.8), 0, 2.4, 0).node())
	Game.world.pillar(position.x, position.z, 0.6, position.y - 0.5, position.y + 2.5)
func _known() -> bool: return Game.p.stones.has(data.id)
func label() -> String: return "Rest at waystone" if _known() else "Awaken waystone"
func interact() -> void:
	Game.toast.emit("Rested. Health restored and return point set." if _known() else "Waystone awakened. You will return here if you fall.")
	if not _known(): Game.p.stones.append(data.id)
	Game.p.way = data.id
	Game.p.hp = Game.stats.hp
	Game.p.res = Game.stats.res
	Game.fx.burst(global_position + Vector3.UP * 1.4, ["#5fe0d0", "#d8fff8"], 30, {"grav": -2.0, "speed": 2.0, "up": 3.0, "life": 1.0})
	Sfx.play("discover")
	Game.save()
func _process(delta: float) -> void:
	if randf() < delta: Game.fx.burst(global_position + Vector3.UP, ["#5fe0d0"], 1, {"grav": -1.5, "speed": 0.2, "up": 0.6, "life": 1.4, "size": 0.09, "spread": 0.5})
