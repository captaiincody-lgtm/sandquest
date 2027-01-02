class_name SiteBoard extends Thing
## The building plans, pinned up in front of the plot.
func _init() -> void:
	reach = 3.0
	dot = Color("#ffe08a")
	dot_size = 2
func _ready() -> void:
	var b := Shapes.Batch.new()
	for s in [-1, 1]: b.add("darkwood", Shapes.box(0.16, 2.3, 0.16), s * 1.0, -0.2, 0)
	b.add("planks", Shapes.box(2.4, 1.35, 0.12), 0, 0.75, 0).add("darkwood", Shapes.box(2.7, 0.14, 0.5), 0, 2.15, 0.1)
	for q in [[-0.6, 0.95, 0.85, 0.9], [0.5, 1.2, 0.8, 0.6], [0.55, 0.85, 0.7, 0.28]]: b.add("paper", Shapes.box(q[2], q[3], 0.03), q[0], q[1], 0.08)
	for q in [[-0.6, 1.25, 0.5, 0.04], [-0.6, 1.5, 0.04, 0.3], [-0.4, 1.4, 0.04, 0.34], [-0.8, 1.4, 0.04, 0.34], [0.5, 1.5, 0.5, 0.03], [0.5, 1.38, 0.4, 0.03], [0.55, 0.98, 0.45, 0.03]]: b.add("ink", Shapes.box(q[2], q[3], 0.02), q[0], q[1], 0.11)
	var m := MeshInstance3D.new()
	m.mesh = b.mesh({"paper": Shapes.tinted("plaster", Color("#fff3d8")), "ink": Shapes.tinted("plaster", Color("#3a6aa8"))})
	add_child(m)
	Game.world.block(global_position.x, global_position.z, 1.2, 0.2, global_position.y - 1, global_position.y + 2.2, rotation.y)
func label() -> String: return "Look at the house plans"
func label_height() -> float: return 2.7
func interact() -> void: Game.house_opened.emit("")
