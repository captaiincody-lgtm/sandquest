class_name ChestBox extends Node3D
## The treasure chest model, shared by hidden chests and buried ones.
var _lid: MeshInstance3D
var _opening: Tween

func _init() -> void:
	var b := Shapes.Batch.new()
	var l := Shapes.Batch.new()
	b.add("darkwood", Shapes.box(1.12, 0.12, 0.76))
	b.add("gold", Shapes.box(1.16, 0.055, 0.8), 0, 0.09)
	for s in [-1, 1]:
		for i in 3:
			var y := 0.14 + i * 0.12
			b.add("planks", Shapes.box(1.08, 0.114, 0.07), 0, y, s * 0.34)
			b.add("planks", Shapes.box(0.07, 0.114, 0.62), s * 0.505, y)
		b.add("darkwood", Shapes.box(1.12, 0.065, 0.11), 0, 0.49, s * 0.34)
		b.add("darkwood", Shapes.box(0.1, 0.065, 0.58), s * 0.51, 0.49)
		for side in [-1, 1]:
			b.add("darkwood", Shapes.box(0.115, 0.42, 0.105), s * 0.48, 0.115, side * 0.335)
			b.add("gold", Shapes.box(0.08, 0.43, 0.048), s * 0.36, 0.13, side * 0.38)
			for y in [0.2, 0.46]:
				b.add("metal", Shapes.blob(0.028, 1, 0), s * 0.36, y, side * 0.409)
	b.add("darkwood", Shapes.box(0.94, 0.03, 0.63), 0, 0.12)
	for i in 3:
		var depth := 0.79 - i * i * 0.082
		l.add("darkwood" if i == 0 else "planks", Shapes.box(1.12, 0.105, depth), 0, i * 0.1, 0.375)
		for s in [-1, 1]:
			l.add("gold", Shapes.box(0.088, 0.12, depth + 0.028), s * 0.36, i * 0.1 - 0.008, 0.375)
	l.add("gold", Shapes.box(0.205, 0.24, 0.06), 0, -0.13, 0.795)
	l.add("deepwood", Shapes.box(0.12, 0.12, 0.022), 0, -0.095, 0.83, 0, 0, PI / 4)
	l.add("stonegem", Shapes.blob(0.064, 1, 0), 0, -0.01, 0.85)
	add_child(b.node())
	_lid = l.node()
	_lid.position = Vector3(0, 0.555, -0.375)
	add_child(_lid)

func set_open(v: bool) -> void:
	if _opening: _opening.kill()
	_lid.rotation.x = -1.9 if v else 0.0

func swing_open() -> void:
	set_open(false)
	_opening = create_tween()
	_opening.tween_property(_lid, "rotation:x", -0.11, 0.055)
	_opening.tween_property(_lid, "rotation:x", -2.02, 0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_opening.tween_property(_lid, "rotation:x", -1.9, 0.12).set_trans(Tween.TRANS_SINE)
