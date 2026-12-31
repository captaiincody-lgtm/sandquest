extends Node
## godot --headless res://tests/weave_art.tscn
const Art := preload("res://actors/weave_art.gd")
var failures := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		push_error(what)

func _ready() -> void:
	Sfx._music.stop()
	var fx := Fx.new()
	add_child(fx)
	var inks := ["#5fffee","#ff845c","#ae68f2"]
	var sustained := []
	for kind in Synergies.FORMS:
		var art := Art.new(kind, inks)
		if kind in ["chain","rain","spikes","nova"]:
			art.impact(Vector3.ZERO, .3, Vector3(2,0,4))
		else:
			add_child(art)
			sustained.append(art)
		art.paint(.05, {0:Vector3.UP})
		var before := art.vertices.duplicate()
		art.paint(.15, {0:Vector3.UP*1.3})
		check(art.mesh.get_surface_count() == 1 and before != art.vertices, kind + " needs moving geometry")
		check(art.vertices.size() == art.shades.size() and art.vertices.size()%3 == 0, kind + " triangle data")
		for v in art.vertices:
			if not v.is_finite():
				check(false, kind + " invalid vertex")
				break
	for i in 25: await get_tree().physics_frame
	for art in sustained: check(is_instance_valid(art), "Sustained effect expired before its attack")
	check(fx.get_child_count() == 1, "Impact mesh survived expiry")
	print("Synergy art: %d forms, %d failures" % [Synergies.FORMS.size(), failures])
	get_tree().quit(1 if failures else 0)
