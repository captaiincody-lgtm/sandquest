class_name ChestBox extends Node3D
## The treasure chest model, shared by hidden chests and buried ones.
var _lid: MeshInstance3D
func _init() -> void:
	add_child(Shapes.Batch.new().add("darkwood", Shapes.box(1.1, 0.55, 0.75)).add("metal", Shapes.box(0.2, 0.3, 0.8), 0, 0.3, 0).add("metal", Shapes.box(1.16, 0.08, 0.8), 0, 0.5, 0).node())
	_lid = Shapes.Batch.new().add("darkwood", Shapes.box(1.1, 0.35, 0.75), 0, 0, 0.375).add("metal", Shapes.box(0.2, 0.37, 0.8), 0, 0, 0.375).node()
	_lid.position = Vector3(0, 0.57, -0.375)
	add_child(_lid)
func set_open(v: bool) -> void: _lid.rotation.x = -1.9 if v else 0.0
func swing_open() -> void: create_tween().tween_property(_lid, "rotation:x", -1.9, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
