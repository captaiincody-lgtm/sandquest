class_name DungeonDoor extends Thing
## The way into a dungeon, out in the world. Every party that goes in gets a copy of its own. Listed in each map's DOORS.
var data: Dictionary
func _init(d: Dictionary) -> void:
	data = d
	reach = 4.2
	dot = Color("#ff9a6b")
	dot_size = 2
	rotation.y = d.turn
func label() -> String: return "Enter the " + WorldMap.info(data.to).NAME
func label_height() -> float: return 3.0
func interact() -> void: Game.door_opened.emit(data.to)

func _ready() -> void:
	var b := Shapes.Batch.new()
	var dark := Shapes.Batch.new()
	if data.to == "warren": # a timber frame with somebody's trophies on it
		for s in [-1, 1]:
			b.add("darkwood", Shapes.box(0.5, 4.6, 0.5), s * 2.75, -0.2, 0).add("darkwood", Shapes.box(0.3, 1.7, 0.3), s * 2.1, 3.1, 0, 0, 0, s * 0.8)
			b.add("darkwood", Shapes.cyl(0.12, 0.09, 1.9, 6), s * 3.5, 0, 1.6).add("metal", Shapes.cyl(0.14, 0.24, 0.26, 7), s * 3.5, 1.85, 1.6).add("ember", Shapes.cyl(0.19, 0.03, 0.55, 6), s * 3.5, 2.05, 1.6)
			b.add("bone", Shapes.cyl(0.14, 0.02, 1.0, 5), s * 0.4, 4.75, 0.35, 0, 0, -s * 0.9)
			b.add("rock", Shapes.blob(1.2, 1.1, 0), s * 3.6, 0.6, -0.9).add("rock", Shapes.blob(0.9, 1.0, 0), s * 3.3, 2.4, -1.1).add("rock", Shapes.blob(1.3, 0.9, 0), s * 2.0, 4.9, -1.2)
		b.add("darkwood", Shapes.box(7, 0.55, 0.6), 0, 4.2).add("bone", Shapes.blob(0.5, 0.95, 0), 0, 4.5, 0.35)
		dark.add("darkwood", Shapes.box(5.2, 4.3, 0.1), 0, 0, -0.5)
	else: # the porch around it is part of the desert
		b.add("gold", Shapes.box(6.2, 0.2, 0.5), 0, 4.7, 0).add("paving", Shapes.box(6.2, 0.16, 2.6), 0, -0.08, 0.6)
		for s in [-1, 1]: b.add("turquoise", Shapes.box(0.2, 4.7, 0.5), s * 2.9)
		dark.add("darkwood", Shapes.box(6.0, 4.8, 0.1), 0, 0, -0.4)
	add_child(b.node())
	var hole := dark.node()
	hole.material_override = Fx.flat(Color("#07060c"))
	add_child(hole)
	var glow := OmniLight3D.new()
	glow.light_color = Color("#ff9a4a")
	glow.omni_range = 9
	glow.light_energy = 1.6
	glow.position = Vector3(0, 2.6, 2.2)
	add_child(glow)
	Game.world.block(position.x, position.z, 3.0, 0.3, position.y - 1, position.y + 5, data.turn)

func _process(delta: float) -> void:
	var p := Game.player
	if p and Combat.flat_dist(p.global_position, global_position) < 36 and randf() < delta * 7: # cold air rolls out of it
		Game.fx.burst(global_transform * Vector3(randf_range(-2.2, 2.2), 0.2, 0.2), ["#8f86a8", "#b8b0cc"], 1, {"grav": -0.2, "speed": 0.7, "up": 0.4, "life": 1.5, "size": 0.2})
