extends Node
## Run with godot --headless res://tests/player_motion.tscn
var errors := 0
var sheets := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func scan(folder: String) -> void:
	for sub in DirAccess.get_directories_at(folder):
		scan(folder.path_join(sub))
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() != "png": continue
		var path := folder.path_join(file)
		var sheet := file.get_basename()
		if sheet.begins_with("attack_"): sheet = "attack"
		var tex: Texture2D = load(path)
		sheets += 1
		check(tex != null and tex.get_width() * 8 == tex.get_height() * Doll.COLUMNS.get(sheet, -1), path)

func _ready() -> void:
	for sheet in Doll.COLUMNS:
		var end := 0
		for a in Doll.PLAYER_ANIMS.values():
			if a[0] == sheet:
				check(a[1] == end, "Gap or overlap in " + sheet)
				end += a[2]
		check(end == Doll.COLUMNS[sheet], "Missing frames in " + sheet)
	for weapon in Classes.WEAPONS:
		var spec: Dictionary = Classes.WEAPONS[weapon]
		for swing in [spec, spec.heavy]:
			for speed in [0.75, 1.0, 1.5, 2.0]:
				var hit: float = swing.hit / speed
				var duration: float = swing.time / speed
				check(Player.strike_frame(hit - 0.0001, hit, duration) == 3, weapon + " early contact")
				check(Player.strike_frame(hit, hit, duration) == 4, weapon + " late contact")
				check(Player.strike_frame(duration - 0.0001, hit, duration) == 7, weapon + " recovery")
	check(Player.water_pose(3, 0, false) == "swim", "Surface stroke")
	check(Player.water_pose(2, .45, true) == "glide", "Submerged glide")
	for cls in Classes.ALL:
		for variant in ["male","female"]:
			var hero := Game.new_character(cls, variant)
			for dye in ["", "dye_ember", "dye_frost", "dye_midnight"]:
				hero.dyes = {"outfit": dye} if dye else {}
				var layers := Doll.layers(hero, false, "water")
				check(layers[0].begins_with("body/"), "Missing swimmer")
				for layer in layers:
					check(not layer.begins_with("weapon/"), "Stowed weapon")
					if layer.begins_with("body/"):
						check(Doll.texture(layer, "water") != null, layer)
	scan(Doll.DIR)
	check(sheets > 0, "No player sheets found")
	print("Player motion: %d sheets, %d errors" % [sheets, errors])
	Sfx._music.stop()
	await get_tree().create_timer(0.4).timeout
	get_tree().quit(1 if errors else 0)
