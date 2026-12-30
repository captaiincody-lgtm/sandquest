extends Node
## Run after import with godot --headless res://tests/creature_motion.tscn
var failures := 0
var frames := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _ready() -> void:
	# Let the audio server release startup playback during this headless test.
	Sfx._music.stop()
	var forward := Vector3.BACK * 5
	check(is_equal_approx(Doll.stride(forward * .4, 5, 0), .4), "Walk speed")
	check(Doll.stride(forward, 5, 0) == 1, "Chase speed")
	check(Doll.stride(-forward, 5, 0) == -1, "Retreat speed")
	check(Doll.stride(Vector3.UP * 8, 5, 0) == 0, "No stride against walls")
	for i in 30:
		check(Doll.cycle_frame(-i / 16.0, 16, 10) == posmod(-i, 10), "Reverse wrap")
	for id in Monsters.ALL.keys() + Doll.NPCS:
		var sheet := Doll.creature_sheet(id)
		if not sheet:
			check(false, "Missing sheet for " + id)
			continue
		var image := sheet.get_image()
		if image.is_compressed(): image.decompress()
		var side := image.get_height() / 8
		var doll := Doll.new(id)
		var column := 0
		for action in doll.anims:
			var data: Array = doll.anims[action]
			check(column == data[1], id + " has a gap before " + action)
			column += data[2]
		check(image.get_size() == Vector2i(column, 8) * side, "Wrong size for " + id)
		for row in 8:
			for x in column:
				var cell := image.get_region(Rect2i(x * side, row * side, side, side))
				var bounds := cell.get_used_rect()
				check(bounds.has_area() and Rect2i(1, 1, side-2, side-2).encloses(bounds),
					"%s row %d frame %d is blank or touches an edge" % [id, row, x])
				frames += 1
		doll.free()
		await get_tree().process_frame
	print("Creature motion: %d frames, %d failures" % [frames, failures])
	get_tree().quit(1 if failures else 0)
