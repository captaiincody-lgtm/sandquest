extends Node
## godot --headless res://tests/interface.tscn
var failures := 0
var pages := 0
var menu := Menu.new()

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func layout(page: String) -> void:
	for i in 4: await get_tree().process_frame
	var window: Control = menu._root.get_child(0).get_child(0)
	check(menu.get_global_rect().encloses(window.get_global_rect()), page + " window overflow " + str(window.size))
	for sc in window.find_children("*", "ScrollContainer", true, false):
		if not sc.is_visible_in_tree() or not sc.get_child_count(): continue
		check(sc.get_child(0).size.x <= sc.size.x + 1, page + " horizontal overflow " + str(sc.get_child(0).size.x) + "/" + str(sc.size.x))
	pages += 1

func check_preview() -> void:
	var before := Game.p.duplicate(true)
	var bar := menu._root.find_child("PoseBar", true, false)
	bar.get_child(0).pressed.emit()
	check(menu._doll.row == 7, "Turn left wraps around")
	for row in 8:
		bar.get_child(5).pressed.emit()
		check(menu._doll.row == row, "Turn right to facing %d" % row)
	bar.get_child(2).pressed.emit()
	check(menu._doll.anim == "run", "Run pose")
	var weapon: Dictionary = Classes.WEAPONS[Hero.weapon_type()]
	for i in [3, 4]:
		bar.get_child(i).pressed.emit()
		var swing: Dictionary = weapon if i == 3 else weapon.heavy
		var speed: float = 1.0 + Game.stats.atkSpeed / 100.0
		check(menu._doll.frame_override == 0, "Start at windup")
		menu._preview_motion(swing.hit / speed)
		check(menu._doll.frame_override == 4, "Contact at the weapon's hit time")
		menu._preview_motion((swing.time - swing.hit) / speed + 0.1)
		check(menu._doll.anim == "idle" and menu._doll.frame_override == -1, "Rest between strikes")
	menu.render()
	check(menu._doll.anim == "heavy" and menu._doll.row == 7, "Keep preview after rebuild")
	check(get_tree().paused and Game.p == before, "Preview must leave the game paused and character untouched")
	menu._pose_changed("idle")
	menu._turn(1)

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	Game.p = Game.new_character("fighter", "female")
	Game.p.level = 12
	Game.p.sp = 5
	Game.p.coins = 1023456
	Game.p.exp = 184
	Hero.recalc()
	for id in ["oak_log","copper_ore","sageleaf","lake_trout","dye_ember","dye_midnight"]:
		Hero.add_item(id, 12)
	for id in Items.ALL:
		if Items.ALL[id].tab == "equipment": Hero.add_item(id)
	check(Game.p.bag.size() == Hero.BAG_SLOTS, "Test needs a full inventory")
	menu.theme = Kit.theme()
	add_child(menu)
	menu.open()
	for page in Menu.PAGES:
		menu.go(page)
		await layout(page)
		if page == "inventory":
			for tab in Items.TABS:
				menu.bag_tab = tab
				menu.render()
				await layout(tab)
				for cell in menu._root.find_children("*", "PanelContainer", true, false):
					if cell is Tile: cell.focus_entered.emit()
				await layout(tab)
		if page == "equipment":
			check_preview()
			for slot in Items.SLOTS:
				menu.slot = slot
				menu.render()
				await layout(slot)
	menu.close()
	menu.open("shop")
	for page in Menu.SHOP:
		menu.go(page)
		await layout(page)
	menu.close()
	Sfx._music.stop()
	await get_tree().create_timer(0.4).timeout
	print("Interface: %d layouts, %d failures" % [pages, failures])
	get_tree().quit(1 if failures else 0)
