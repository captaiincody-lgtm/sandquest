extends "res://tests/interface.gd"
## godot --headless res://tests/gem_art.tscn
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	WorldMap.use("hearthlands")
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	Game.p = Game.new_character("fighter")
	Hero.recalc()
	menu.theme = Kit.theme()
	add_child(menu)
	Hero.add_item("ruby", 2)
	menu.open()
	menu._trade = "gemcutting"
	menu.go("life")
	await layout("wheel")
	menu._root.find_child("CutGem", true, false).pressed.emit()
	await layout("cut")
	check(menu._root.find_child("Wheel", true, false).accent, "Missing cut flash")
	menu.gems.planning = true
	var before := Game.p.duplicate(true)
	var seen := {}
	for key in Synergies.PAIRS.keys() + Synergies.TRIOS.keys():
		var elements := Synergies.elements_of(key)
		var s := Synergies.of(elements)
		var art := GemBench.Art.new("Weave", elements.map(func(e): return "cut_" + Gems.ELEMENTS[e].gem), false, s.forms)
		for i in s.forms.size():
			seen[s.forms[i]] = true
			art.sample(i*1.6+0.3)
			var start := art.canvas.get_data()
			art.sample(i*1.6+0.8)
			check(start != art.canvas.get_data(), "Still effect " + key)
		art.free()
	check(seen.size() == Synergies.FORMS.size(), "Missing a form")
	for key in ["", "WF", "FAL", "EKH"]:
		menu.gems.plan = Synergies.elements_of(key)
		menu.render()
		await layout("planner " + key)
		if key: check(menu._root.find_child("Weave", true, false).forms == Synergies.of(menu.gems.plan).forms, "Incorrect forms")
	check(Game.p == before, "Preview modified player")
	menu.close()
	Game.p.equip.main.gems = [{}, {}, {}]
	menu.open("shop")
	menu.go("sockets")
	await layout("empty sockets")
	menu._root.find_child("Hole_1", true, false).pressed.emit()
	menu._root.find_child("Set_cut_ruby_0", true, false).pressed.emit()
	await layout("set ruby")
	check(Game.p.equip.main.gems[1].id == "cut_ruby", "Wrong socket")
	menu.close()
	Sfx._music.stop()
	await get_tree().create_timer(0.5).timeout
	print("Gem art: %d forms, %d layouts, %d failures" % [seen.size(), pages, failures])
	get_tree().quit(1 if failures else 0)
