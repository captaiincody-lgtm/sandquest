extends Node
## godot --headless res://tests/treasure.tscn
var failures := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		push_error(what)

func _ready() -> void:
	Sfx._music.stop()
	var count := 0
	for file in DirAccess.get_files_at("res://assets/icons"):
		if not file.ends_with(".png"): continue
		var tex: Texture2D = load("res://assets/icons/" + file)
		check(tex != null and tex.get_size() == Vector2(32, 32), file)
		count += 1
	check(count >= Items.ALL.size(), "Missing icons")
	for kind in Shot.LOOKS:
		var model := Shot.model(kind)
		check(model.mesh.get_surface_count() > 0, kind)
		for i in model.mesh.get_surface_count():
			check(model.mesh.surface_get_material(i) != null, kind + " material")
		model.free()
	var stone := Waystone.new({"id": "test"})
	stone._build()
	check(not stone._known() and not stone._runes.visible, "Stone before character selection")
	var low := stone._heart.position.y
	stone._animate(0.0, 1.0)
	check(stone._runes.visible and stone._heart.position.y > low, "Stone awakening")
	stone.free()
	var chest := ChestBox.new()
	add_child(chest)
	chest.swing_open()
	var fx := Fx.new()
	add_child(fx)
	fx.arc(Vector3.ZERO, 0, 3.0, 360, Color.RED, 0.6, 0.05)
	var warning: MeshInstance3D = fx.get_child(-1)
	fx.impact(Vector3.ZERO, true, false)
	fx.impact(Vector3.ZERO, false, true)
	fx.ring(Vector3.ZERO, 1.0, Color.CYAN)
	for weapon in ["sword","gloves","daggers"]:
		for heavy in [false,true]:
			fx.swing(Vector3.ZERO, 0.0, 2.5, 130, weapon, heavy, heavy)
			var strike: MeshInstance3D = fx.get_child(-1)
			check(strike.mesh.get_surface_count() == 1 and strike.mesh.get_aabb().size.z > 0, weapon + " trail")
	for element in ["fire","frost","bolt","spark"]:
		fx.eruption(Vector3.ZERO,element,3.0)
	await get_tree().create_timer(0.45).timeout
	check(is_equal_approx(chest._lid.rotation.x, -1.9), "Chest hinge")
	check(is_instance_valid(warning) and warning.scale == Vector3.ONE, "Slam warning size")
	chest.swing_open()
	chest.set_open(false)
	await get_tree().create_timer(0.45).timeout
	check(is_zero_approx(chest._lid.rotation.x), "Reset interrupted opening")
	check(fx.get_child_count() == 1, "Transient meshes should expire")
	fx.motes(Vector3.ZERO,Color.WHITE,1.0)
	check(fx._p.size() == 24, "Death motes")
	fx.eruption(Vector3.ZERO,"fire",3.2)
	fx.clear()
	await get_tree().process_frame
	check(fx.get_child_count() == 1 and fx._p.is_empty(), "Map change clears combat effects")
	print("Treasure: %d icons, %d projectile types, %d failures" % [count, Shot.LOOKS.size(), failures])
	get_tree().quit(1 if failures else 0)
