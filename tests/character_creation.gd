extends Node
## Run with godot --headless res://tests/character_creation.tscn
var failures := 0
var picked := {}

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _ready() -> void:
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	Sfx._music.stop()
	var title := TitleScreen.new()
	title.theme = Kit.theme()
	title.chosen.connect(func(character): picked = character)
	add_child(title)
	for page in ["home", "load", "new"]:
		title.go(page)
		await get_tree().process_frame
		await get_tree().process_frame
		check(title._root.size.x <= title.size.x and title._root.size.y <= title.size.y, page + " screen overflow")
		check(title._sky.dim == (page != "home"), page + " background dimming")
		check(title._sky.size == title.size, page + " background coverage")
		if page == "home":
			check(title.find_child("Sandquest", true, false) is TextureRect, "Missing title logo")
	await get_tree().process_frame
	for cls in Classes.ALL:
		var before := title._variant_for(cls)
		var card := title._root.find_child("Class_" + cls, true, false) as Tile
		card.pressed.emit()
		check(title._variant_for(cls) == before, "Changed appearance when switching class")
		for style in ["male", "female"]:
			var option := title._root.find_child("Look_" + cls + "_" + style, true, false) as Button
			option.pressed.emit()
			await get_tree().process_frame
			await get_tree().process_frame
			check(title._root.size.x <= title.size.x and title._root.size.y <= title.size.y, "Creation UI overflow")
			picked = {}
			var begin := title._root.find_child("Begin", true, false) as Button
			var box := title._root.find_child("NameBox", true, false) as LineEdit
			check(begin.disabled, "Could begin without a name")
			begin.pressed.emit()
			check(picked.is_empty(), "Began without a name")
			box.text = "  Rook "
			box.text_changed.emit(box.text)
			check(not begin.disabled, "Name not accepted")
			begin.pressed.emit()
			check(picked.get("name") == "Rook", "Wrong name")
			check(picked.get("cls") == cls and picked.get("variant") == style, "Wrong character selected")
			if picked.is_empty(): continue
			Game.p = picked.duplicate(true)
			Hero.recalc()
			for stat in ["hp", "res", "atk", "def", "crit", "critDmg"]:
				var l := title._root.find_child("Start_" + stat, true, false) as Label
				check(l.text == Stats.value(stat, Game.stats[stat]), "Incorrect " + stat + " for " + cls)
			var loaded := Game.upgrade(bytes_to_var(var_to_bytes(picked)))
			check(loaded.variant == style, "Save round trip changed appearance")
			var folder := "creator/woman" if style=="female" else "creator/man"
			for slot in ["head","chest","legs"]:
				check(loaded.equip[slot].id=="first_"+cls+"_"+slot,"Starter gear "+slot)
			for dye in ["", "dye_ember", "dye_frost", "dye_midnight"]:
				loaded.dyes = {"outfit": dye} if dye else {}
				var layer: String = folder
				for back in [true, false]:
					check(Doll.layers(loaded, back, "base")[0].get_slice("#",0) == layer, "Missing body layer " + layer)
				var sheets := ["base", "tools"]
				for weapon in Classes.ALL[cls].weapons: sheets.append("attack_" + Classes.WEAPONS[weapon].get("sheet", weapon))
				for sheet in sheets:
					var path: String = Doll.DIR + layer + "/" + sheet + ".png"
					check(ResourceLoader.exists(path), path)
	var other := title._root.find_child("Look_fighter_male", true, false) as Button
	other.pressed.emit()
	check(title._pick == "fighter" and title._variant_for("fighter") == "male", "Icon on inactive class")
	check(title._variant_for("pirate") == "female", "Changed a different class")
	title._root.find_child("Customize",true,false).pressed.emit()
	for key in Doll.OPTIONS:
		title._root.find_child("Next_"+key,true,false).pressed.emit()
	for i in 3: await get_tree().process_frame
	check(title._root.size.x<=title.size.x and title._root.size.y<=title.size.y,"Customization overflow "+str(title._root.size))
	var preview := title._root.find_child("Preview",true,false) as PaperDoll
	check(preview.who.equip.is_empty(),"Base preview")
	title._root.find_child("Outfit",true,false).pressed.emit()
	title._root.find_child("Done",true,false).pressed.emit()
	Game.p=title._draft("fighter")
	for key in Doll.OPTIONS: check(Game.p.features[key]==1,"Selection lost "+key)
	check(Net._clean(Net.card()).features==Game.p.features,"Party appearance")
	check(Game.upgrade(bytes_to_var(var_to_bytes(Game.p))).features==Game.p.features,"Appearance round trip")
	for hair in Doll.OPTIONS.hair.size():
		Game.p.features.hair = hair
		var bald: bool = Doll.OPTIONS.hair[hair] == "Bald"
		var expected := 7 if bald else 8
		for ears in Doll.OPTIONS.ears.size():
			Game.p.features.ears = ears
			for mouth in Doll.OPTIONS.mouth.size():
				Game.p.features.mouth = mouth
				var label := "%s / %s / %s" % [Doll.OPTIONS.hair[hair], Doll.OPTIONS.ears[ears], Doll.OPTIONS.mouth[mouth]]
				check(Doll.stack(Game.p, "idle", 0).size() == expected, "Missing layers for " + label)
				check(Net._clean(Net.card()).features == Game.p.features, "Party appearance for " + label)
				check(Game.upgrade(bytes_to_var(var_to_bytes(Game.p))).features == Game.p.features, "Saved appearance for " + label)
	for cue in Sfx.SCORES:
		Sfx._transition(cue)
		check(Sfx._music.stream.get_length()>44 and Sfx._music.stream.loop,"Music "+cue)
	var selection := title._pick
	title.go("settings")
	for i in 5: await get_tree().process_frame
	check(title._root.size.x <= title.size.x and title._root.size.y <= title.size.y, "Settings overflow %s" % title._root.size)
	title._root.find_child("ControlsGuide", true, false).pressed.emit()
	for i in 4: await get_tree().process_frame
	check(not title._root.find_child("Outlook", true, false).is_visible_in_tree(), "Controls page")
	title.go("new")
	await get_tree().process_frame
	check(title._pick == selection and title._variant_for("pirate") == "female", "Settings changed appearance")
	var legacy := Game.new_character("fighter")
	legacy.erase("variant")
	check(Game.upgrade(legacy).variant == "male", "Missing legacy appearance")
	await get_tree().create_timer(0.35).timeout
	print("Character creation: 10 choices, %d failures" % failures)
	get_tree().quit(1 if failures else 0)
