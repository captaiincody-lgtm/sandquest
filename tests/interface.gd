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
	for i in [3, 4]:
		var weapon: Dictionary = Classes.WEAPONS[Hero.weapon_type(i == 4)]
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

func press_button(caption: String) -> void:
	for b in menu._root.find_children("*", "Button", true, false):
		if b.text == caption:
			b.pressed.emit()
			return
	check(false, "Missing " + caption)

func check_fitting() -> void:
	Game.p = Game.new_character("magician", "female")
	Game.p.level = 18
	Game.p.bag.clear()
	Hero.add_item("bonecharm_wand", 2, 3)
	Hero.recalc()
	menu.open()
	menu.go("equipment")
	menu.slot = "main"
	menu.render()
	var before := Game.p.duplicate(true)
	var old := Game.stats.duplicate()
	press_button("Try")
	await layout("fitting")
	check(menu._doll.who.equip.main.id == "bonecharm_wand", "Preview the bag weapon")
	menu._pose_changed("attack")
	menu._preview_motion(Classes.WEAPONS.wand.hit / 1.12)
	check(menu._doll.frame_override == 4, "Use preview weapon and speed bonus")
	press_button("Equipped")
	check(menu._doll.who.equip.main.id == "gnarled_staff", "Show worn weapon")
	press_button("Preview")
	press_button("Back")
	check(Game.p == before and Game.stats == old and menu._candidate.is_empty(), "Cancel without any changes")
	press_button("Try")
	var expected := menu._projected
	press_button("Equip")
	check(Game.stats == expected and Game.p.equip.main.plus == 3, "Upgraded weapon matches projected stats")
	check(Hero.count("gnarled_staff") == 1 and Hero.count("bonecharm_wand") == 1, "Swap one item")
	Hero.add_item("buried_signet")
	menu.slot = "ring4"
	menu._try_item(Hero.find({"id": "buried_signet"}))
	check(menu._doll.who.equip.has("ring4") and not Game.p.equip.has("ring4"), "Preview fourth ring independently")
	menu.go("inventory")
	check(menu._candidate.is_empty(), "Changing pages clears fitting")
	menu.close()
	Game.p = before
	Hero.recalc()
	stuff()
	check(Hero.used("equipment") == Hero.BAG_SLOTS, "Fill bag for stack test")
	check(Hero.add_item("health_potion", 1) and Hero.add_item("fiber", 1), "Other tabs still have room")
	Hero.add_item("bonecharm_wand")
	var packed := Game.p.duplicate(true)
	Hero.equip(Game.p.bag[0], "main")
	check(Game.p == packed, "Full bag preserves both stacked and worn items")

func check_studies() -> void:
	var before := Game.p.duplicate(true)
	for id in Monsters.ALL:
		menu.beast = id
		menu.render()
		await layout(id)
		var view = menu._root.find_child("BeastStudy", true, false)
		view.set_process(false)
		view.turn(-2)
		check(view.pic.row == 7, id + " rotation")
		for action in ["idle", "move"]:
			view.select(action)
			view.advance(0.2)
			check(view.pic.anim == action and view.pic.frame_override > 0, id + " " + action)
		view.toggle_rate()
		for action in (Monsters.ALL[id].boss.near + Monsters.ALL[id].boss.far if Monsters.ALL[id].has("boss") else ["attack"]):
			view.select(action)
			var windup := Mob.windup_seconds(Monsters.ALL[id], action)
			view.advance(windup)
			check(view.pic.frame_override == 2, id + " half speed")
			view.advance(windup)
			check(view.pic.frame_override == 4, id + " " + action + " contact")
			view.advance(2 * view.strike + 0.01)
			check(view.pic.frame_override == 6, id + " recovery")
			view.advance(2 * view.rest + 0.01)
			check(view.pic.anim == "idle", id + " rest")
	check(get_tree().paused and before == Game.p, "Study must not affect the character")

func check_life() -> void:
	var before := Game.p.duplicate(true)
	for id in Life.ALL:
		menu._root.find_child("Trade_" + id, true, false).pressed.emit()
		await layout(id)
		if id == "alchemy":
			check(menu._root.find_child("Cauldron", true, false) != null, "Alchemy opens recipes")
			continue
		if id == "gemcutting":
			var bag: Array = Game.p.bag.duplicate(true)
			check(menu._root.find_children("Raw_*", "", true, false).size() == 10, "Ten kinds of gem")
			Hero.add_item("ruby", 2)
			menu.gems.raw = "ruby"
			menu.render()
			menu._root.find_child("CutGem", true, false).pressed.emit()
			check(Hero.count("ruby") == 1 and Hero.count("cut_ruby") == 1, "Cut button")
			await layout("cut gem")
			menu.gems.planning = true
			menu.render()
			await layout("synergies")
			for e in ["fire", "air", "lightning"]: menu._root.find_child("Plan_" + e, true, false).pressed.emit()
			await layout("synergy")
			check(menu._root.find_children("*", "Label", true, false).any(func(l): return l.text == "Supercell"), "Planner names a trio")
			menu.gems.planning = false
			menu.gems.plan = []
			Game.p.bag = bag
			Game.p.life.gemcutting = before.life.gemcutting.duplicate()
			menu.render()
			continue
		if id == "agility":
			check(menu._root.find_children("*", "Label", true, false).any(func(l): return l.text == WorldMap.info("course").NAME), "Agility lists its course")
			continue
		if id == "devotion":
			check(menu._root.find_children("Blessing_*", "", true, false).size() == Devotion.BLESSINGS.size(), "Devotion lists every blessing")
			continue
		if id == "cooking":
			check(menu._root.find_child("Cookfire", true, false) != null, "Cooking opens recipes")
			check(menu._root.find_children("Recipe_*", "", true, false).size() == Life.RECIPES.filter(func(q): return q.skill == "cooking").size(), "Only meals on the cooking page")
			continue
		if id == "carpentry":
			check(menu._root.find_children("Recipe_*", "", true, false).size() == Life.RECIPES.filter(func(q): return q.skill == "carpentry").size(), "Carpentry lists its boards")
			continue
		var view = menu._root.find_child("GatherStudy", true, false)
		view.set_process(false)
		check(view.skill == id and view.hero.anim == Life.ALL[id].anim, id + " tool")
		check(is_equal_approx(view.duration, Life.ALL[id].time / Life.speed(Game.p.life[id].lv)), id + " duration")
		view.sample(0.34 if id != "fishing" else 0.46)
		check(view.hero.frame_override == 4, id + " contact")
		check(view.canvas.get_used_rect().has_area(), id + " particles")
		view.sample(view.duration + 0.2)
		check(view.drop.visible, id + " reward")
		view.sample(view.duration + 0.56)
		check(not view.drop.visible and view.hero.frame_override == 0, id + " restart")
	menu.open("well")
	await layout("well")
	menu.page = "life"
	menu.open()
	check(get_tree().paused and Game.p == before, "Viewing trades must not grant rewards or alter saves")

func check_forge() -> void:
	Game.p = Game.new_character("fighter")
	Game.p.coins = 5000
	Game.p.bag.clear()
	Hero.recalc()
	menu.open("shop")
	menu.go("upgrade")
	var before := Game.p.duplicate(true)
	menu._do_upgrade()
	check(before == Game.p, "Reject missing materials")
	Hero.add_item("oak_log", 2)
	Hero.add_item("copper_ore", 4)
	Game.p.coins = 0
	before = Game.p.duplicate(true)
	menu._do_upgrade()
	check(before == Game.p, "Reject insufficient coins")
	Game.p.coins = 5000
	var old_atk: float = Game.stats.atk
	menu.render()
	press_button("Upgrade to +1")
	await layout("equipped upgrade")
	check(Game.p.equip.main.plus == 1 and Game.stats.atk > old_atk, "Recalculate worn weapon")
	check(Game.p.coins == 4994 and Hero.count("oak_log") == 1 and Hero.count("copper_ore") == 2, "Deduct one price")
	var forge = menu._root.find_child("Forge", true, false)
	forge.set_process(false)
	forge.sample(0)
	check(forge.upgraded and forge.smith.frame_override == 6, "Success starts on hammer contact")
	Hero.add_item("training_sword", 2)
	Hero.add_item("oak_log")
	Hero.add_item("copper_ore")
	stuff(["training_sword"])
	check(Hero.used("equipment") == Hero.BAG_SLOTS, "Fill the bag for forging")
	menu.picked = {"id": "training_sword", "plus": 0, "slot": ""}
	menu.render()
	await layout("full forge")
	before = Game.p.duplicate(true)
	menu._do_upgrade()
	check(before == Game.p, "Full bag cannot swallow a split stack")
	Hero.remove_item(Game.p.bag.filter(func(b): return Items.ALL[b.id].tab == "equipment" and b.id != "training_sword")[0])
	menu._do_upgrade()
	check(Hero.find({"id":"training_sword","plus":1}) != null and Hero.count("training_sword") == Hero.find({"id":"training_sword"}).n + 1, "A freed slot makes room")
	Game.p.equip.main.plus = Items.MAX_PLUS
	menu.picked = {}
	menu.render()
	await layout("max forge")
	before = Game.p.duplicate(true)
	menu._do_upgrade()
	check(Game.p == before, "Cannot exceed maximum rank")
	Game.p.bag.clear()
	Game.p.equip.clear()
	menu.render()
	await layout("empty forge")
	menu.close()

func check_shop_fitting() -> void:
	Game.p = Game.new_character("fighter", "female")
	Game.p.equip.erase("head") # Exercise buying into an empty slot after removing the starter cap.
	Game.p.level = 8
	Game.p.coins = 3000
	Game.p.equip.chest = {"id": "leather_vest", "plus": 0}
	Hero.recalc()
	menu.open("shop")
	menu.go("armor")
	var before := Game.p.duplicate(true)
	for id in Items.ALL:
		if not Items.sold_here(id): continue
		if Items.ALL[id].get("armor", "heavy") != "heavy":
			check(menu._root.find_child("Stock_" + id, true, false) == null, "Fighters aren't offered " + id)
			continue
		menu._root.find_child("Stock_" + id, true, false).pressed.emit()
		await layout("try " + id)
		var slot: String = Items.ALL[id].slot
		check(menu._doll.who.equip[slot].id == id, "Model wears " + id)
		check(menu._projected == Hero.stats_for(menu._doll.who), "Projected stats " + id)
		for sc in menu._root.find_children("*", "ScrollContainer", true, false):
			if sc.get_meta("key", "") == "":
				check(sc.get_child(0).size.y <= sc.size.y, "Comparison fits " + id)
	menu._turn(1)
	menu._pose_changed("heavy")
	menu._browse_armor("iron_cuirass")
	press_button("Equipped")
	check(menu._doll.who.equip.chest.id == "leather_vest", "Shop shows current kit")
	press_button("Preview")
	check(menu._doll.row == 1 and menu._doll.anim == "heavy", "Keep pose and facing")
	check(Game.p == before and get_tree().paused, "Shop browsing costs nothing")
	press_button("Buy for bag")
	check(Game.p.equip.chest.id == "leather_vest" and Hero.count("iron_cuirass") == 1 and Game.p.coins == 3000 - Items.ALL.iron_cuirass.value, "Occupied slot buys into bag")
	menu._browse_armor("iron_helm")
	var expected := menu._projected
	press_button("Buy and equip")
	check(Game.p.equip.head.id == "iron_helm" and Game.stats == expected and Game.p.coins == 3000 - Items.ALL.iron_cuirass.value - Items.ALL.iron_helm.value, "Buy into empty slot")
	Game.p.level = 1
	Hero.recalc()
	menu._browse_armor("iron_gauntlets")
	press_button("Buy for bag")
	check(not Game.p.equip.get("gloves") and Hero.count("iron_gauntlets") == 1, "Respect level requirements")
	Game.p.coins = 20
	menu._browse_armor("iron_greaves")
	check(menu._root.find_child("BuyArmor", true, false).disabled, "Insufficient coins")
	Game.p.coins = 9999
	stuff(["iron_greaves"])
	menu.render()
	check(menu._root.find_child("BuyArmor", true, false).disabled, "No bag space")
	menu.go("sell")
	check(menu._candidate.is_empty(), "Discard shop fitting on tab change")
	menu.close()

func check_change() -> void:
	var tray_script := preload("res://ui/coin_tray.gd")
	for amount in [0, 1, 10, 11, 100, 203, 720, 10009, 999999, 1010101010101]:
		var tray := tray_script.new(amount)
		var total := 0
		var counts := {}
		for pair in Coins.split(amount):
			total += pair[1]
			counts[pair[0]] = pair[1]
		check(tray.get_child_count() == mini(total, 10), "Change count %d" % amount)
		var shown := {}
		for coin in tray.get_children():
			var tier := int(coin.texture.resource_path.get_file().get_basename().trim_prefix("coin_"))
			shown[tier] = shown.get(tier, 0) + 1
			check(shown[tier] <= counts.get(tier, 0), "Real denominations only")
		for tier in counts:
			if counts[tier]: check(shown.has(tier), "Missing coin tier")
		if amount == 720: check(shown == {1: 3, 0: 7}, "Proportional silver and copper")
		tray.free()

func check_sales() -> void:
	Game.p = Game.new_character("fighter")
	Game.p.bag.clear()
	Game.p.coins = 95
	Hero.add_item("worn_idol", 12)
	Hero.add_item("training_sword", 1, 3)
	Hero.add_item("training_sword")
	Hero.recalc()
	menu.open("shop")
	menu.go("sell")
	var before := Game.p.duplicate(true)
	press_button("All")
	await layout("whole stack quote")
	check(menu._quantity == 12 and Game.p == before, "All only changes quantity")
	press_button("-5")
	press_button("-1")
	check(menu._quantity == 6 and Game.p == before, "Adjust a partial sale")
	menu._sell_some(menu._offer, 13)
	menu._sell_some(menu._offer, -1)
	check(Game.p == before, "Reject invalid quantities")
	press_button("Sell 6")
	await layout("sale receipt")
	check(Hero.count("worn_idol") == 6 and Game.p.coins == 95 + 6 * Items.ALL.worn_idol.value, "Partial sale credits exactly once")
	check(menu._receipt.total == 6 * Items.ALL.worn_idol.value and not menu._root.find_child("SellQuantity", true, false), "Receipt replaces sell button")
	var tray = menu._root.find_child("CoinTray", true, false)
	tray.sample(1.2)
	for coin in tray.get_children():
		check(coin.visible and Rect2(Vector2.ZERO, tray.size).encloses(coin.get_rect()), "Coins land inside tray")
	press_button("Continue")
	check(menu._quantity == 1, "Reset quantity after sale")
	press_button("Equipment")
	await layout("upgraded item sale")
	var price := Items.sell_price({"id": "training_sword", "plus": 3})
	press_button("Sell 1")
	check(Game.p.coins == 95 + 6 * Items.ALL.worn_idol.value + price and Hero.count("training_sword") == 1 and Hero.find({"id":"training_sword"}) != null, "Sell the exact upgrade rank")
	check(Game.p.equip == before.equip, "Keep equipped items")
	press_button("Cosmetics")
	await layout("empty sale category")
	check(not menu._root.find_child("SellQuantity", true, false), "No sale for empty category")
	press_button("Valuables")
	press_button("All")
	press_button("Sell 6")
	check(Hero.count("worn_idol") == 0, "Whole stack sold")
	press_button("Equipment")
	press_button("Sell 1")
	press_button("Continue")
	await layout("empty shop bag")
	check(Game.p.bag.is_empty() and menu._offer.is_empty(), "Empty bag clears offer")
	check(menu._uses("slime_gel").contains("Brew it into") and menu._uses("slime_gel").contains("Upgrades weapons"), "Show both uses")
	menu.close()

func check_wardrobe() -> void:
	Game.p = Game.new_character("magician", "female")
	Game.p.equip.chest = {"id": "iron_cuirass", "plus": 0}
	Hero.add_item("dye_frost")
	Hero.recalc()
	var before := Game.p.duplicate(true)
	var stats := Game.stats.duplicate()
	menu.open()
	menu.bag_tab = "cosmetics"
	menu.go("inventory")
	for id in ["dye_ember", "dye_midnight", "dye_frost"]:
		menu._root.find_child("Dye_" + id, true, false).pressed.emit()
		await layout(id)
		check(menu._original.who.dyes.is_empty() and menu._doll.who.dyes.outfit == id, "Preview " + id)
		if id != "dye_frost":
			menu._apply_dye()
			check(Game.p == before, "Cannot apply missing dye")
	press_button("Without armor")
	press_button("Heavy")
	menu._turn(3)
	menu._process(0.25)
	check(menu._doll.row == 3 and menu._original.row == 3, "Synchronized facing")
	check(menu._doll.anim == "heavy" and menu._original.frame_override == menu._doll.frame_override, "Synchronized attack")
	check(not menu._doll.who.equip.has("chest") and not menu._original.who.equip.has("chest"), "Only hide armor in preview")
	check(before == Game.p and stats == Game.stats, "No preview mutations")
	press_button("Apply dye")
	check(Game.p.dyes == {"outfit": "dye_frost"} and Hero.count("dye_frost") == 1, "Apply reusable dye")
	press_button("With armor")
	check(menu._original.who.equip == Game.p.equip, "Restore worn layers")
	menu._root.find_child("Dye_", true, false).pressed.emit()
	press_button("Remove dye")
	check(Game.p == before and stats == Game.stats, "Restore original outfit")
	menu.close()

## Packs every free equipment slot, so nothing else fits in that tab.
func stuff(skip := []) -> void:
	for plus in range(4, 40):
		for id in Items.ALL:
			if Hero.full("training_sword"): return
			if Items.ALL[id].tab == "equipment" and id not in skip: Hero.add_item(id, 1, plus)

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	WorldMap.use("hearthlands")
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
	stuff()
	check(Hero.used("equipment") == Hero.BAG_SLOTS and Hero.used("materials") == 4, "Test needs a full equipment tab")
	menu.theme = Kit.theme()
	add_child(menu)
	menu.open()
	for page in Menu.PAGES:
		menu.go(page)
		await layout(page)
		if page == "bestiary": await check_studies()
		if page == "life": await check_life()
		if page == "settings":
			var preview := menu._root.find_child("Outlook", true, false)
			var initial := Settings.values.duplicate()
			for k in initial:
				check(menu._root.find_child("Setting_" + k + "*", true, false) != null, "Missing setting " + k)
			press_button("Controls")
			await layout("controls")
			check(not preview.is_visible_in_tree(), "Guide hides preview")
			press_button("Back to settings")
			check(preview.is_visible_in_tree() and Settings.values == initial, "Settings remain unchanged")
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
	for id in ["warren", "tomb", "course"]:
		Game.door_opened.emit(id)
		await layout("door of " + id)
		if id == "course": continue
		for t in range(1, 6):
			menu._root.find_child("Tier%d" % t, true, false).pressed.emit()
			check(menu.queue.tier == t, "Tier %d" % t)
		await layout("tier 5 of " + id)
		menu._root.find_child("Drops", true, false).pressed.emit()
		await layout("drops of " + id)
		menu._root.find_child("Back", true, false).pressed.emit()
	Game.haul_opened.emit({"dungeon": "warren", "tier": 2, "coins": 12345, "exp": 400, "why": ["Dungeon cleared", "Under 12 minutes", "Every monster beaten"], "time": 400.0, "haul": [
		{"kind": "weapon", "id": "warren_splitter", "n": 1, "plus": 1, "first": true}, {"kind": "armor", "id": "ironjaw_chest", "n": 1, "first": true}, {"kind": "treasure", "id": "stolen_regalia", "n": 1}, {"kind": "elixir", "id": "elixir_hp", "n": 1}, {"kind": "pet", "id": "nibs", "n": 1, "first": true},
		{"kind": "sticker", "sticker": "weighed_and_found_awesome", "n": 1, "first": true}, {"kind": "box", "id": "warren_box", "n": 3}, {"kind": "always", "id": "iron_ore", "n": 12}, {"kind": "always", "id": "health_potion", "n": 2}]})
	await layout("spoils")
	Hero.add_item("warren_box", 2)
	menu.open_box("warren_box")
	await layout("sealed box")
	var o: BoxOpening = menu.find_child("BoxOpening", true, false)
	o._swing(0.5)
	await layout("lid half up")
	o._burst()
	await layout("open box")
	menu.open("shop")
	for page in Menu.SHOP:
		menu.go(page)
		await layout(page)
	menu.close()
	await check_fitting()
	await check_forge()
	await check_shop_fitting()
	check_change()
	await check_sales()
	await check_wardrobe()
	await check_skillbook()
	await check_tier_2()
	await check_cauldron()
	await check_supplies()
	Sfx._music.stop()
	await get_tree().create_timer(0.4).timeout
	print("Interface: %d layouts, %d failures" % [pages, failures])
	get_tree().quit(1 if failures else 0)

func check_skillbook() -> void:
	for cls in Classes.ALL:
		Game.p = Game.new_character(cls, "female")
		Game.p.sp = 2
		Hero.recalc()
		menu.open()
		menu.go("skills")
		var before := Game.p.duplicate(true)
		for id in Classes.ALL[cls].skills:
			menu._root.find_child("Kind_" + Classes.SKILLS[id].type, true, false).pressed.emit()
			menu._root.find_child("Skill_" + id, true, false).pressed.emit()
			await layout(id)
			check(menu._root.find_children("Skill_*", "", true, false).size() == Classes.ALL[cls].skills.filter(func(q): return Classes.SKILLS[q].type == Classes.SKILLS[id].type).size(), "Only one kind of skill listed")
			var study := menu._root.find_child("SkillStudy", true, false)
			check(study.skill == id, "Wrong study for " + id)
			for i in 48: study.sample(i*.05)
		check(Game.p == before, "Preview mutated " + cls)
		var second: String = Classes.ALL[cls].skills[1]
		menu._root.find_child("Kind_active", true, false).pressed.emit()
		menu._root.find_child("Skill_" + second, true, false).pressed.emit()
		press_button("Learn")
		press_button("6")
		press_button("Rank up")
		await layout(second + " learned")
		check(Game.p.sp == 0 and Game.p.skills.get(second) == 2 and Game.p.binds[5] == second, "Learn and bind " + second)
		menu.close()

func check_cauldron() -> void:
	Game.p = Game.new_character("fighter")
	Hero.recalc()
	check(Game.p.life.alchemy == {"lv": 1, "exp": 0}, "New alchemist")
	var old := Game.upgrade({"life": {"foraging": {"lv": 4, "exp": 16}}})
	check(old.life.alchemy.lv == 2 and old.life.foraging.exp == 16, "Keep previous unlock")
	old.life.alchemy.exp = 7
	check(Game.upgrade(old).life.alchemy.exp == 7, "Upgrade must not reset Alchemy")
	Hero.gain_life("foraging", Life.need(1)+9)
	check(Game.upgrade(Game.p).life.alchemy.lv == 1, "Foraging cannot unlock tonics")
	Hero.add_item("sageleaf", 12)
	Hero.add_item("slime_gel", 6)
	menu.open()
	menu.go("life")
	menu._root.find_child("Trade_alchemy", true, false).pressed.emit()
	await layout("cauldron")
	var tonic: Dictionary = Life.RECIPES.filter(func(r): return r.out == "vigor_tonic")[0]
	var before := Game.p.duplicate(true)
	menu._root.find_child("Recipe_vigor_tonic", true, false).pressed.emit()
	menu._brew(tonic)
	await layout("locked recipe")
	check(Game.p == before, "Locked recipe consumed materials")
	Hero.gain_life("alchemy", Life.need(1))
	Game.p.bag = Game.p.bag.filter(func(b): return b.id != "vigor_tonic")
	for i in Hero.BAG_SLOTS: Hero.add_item("grilled_trout", 1, i + 1) # odd stacks, just to fill the tab
	check(Hero.used("consumables") == Hero.BAG_SLOTS, "Fill the consumables tab")
	menu.render()
	await layout("full bag")
	before = Game.p.duplicate(true)
	menu._brew(tonic)
	check(Game.p == before, "Full bag lost ingredients")
	Game.p.bag = Game.p.bag.filter(func(b): return b.id != "grilled_trout")
	menu.render()
	press_button("Max")
	check(menu._batch == 3, "Batch must use limiting ingredient")
	press_button("Quick brew")
	await layout("batch complete")
	check(Hero.count("sageleaf") == 3 and Hero.count("slime_gel") == 0 and Hero.count(tonic.out) == 3, "Batch uses up its ingredients")
	check(Game.p.life.alchemy.exp == 54 and menu._batch == 1, "Batch XP and reset")
	before = Game.p.duplicate(true)
	menu._brew(tonic)
	check(Game.p == before, "Missing ingredient consumed remaining sage")
	menu._root.find_child("Recipe_health_potion", true, false).pressed.emit()
	press_button("Quick brew")
	check(Game.p.life.foraging == {"lv":2,"exp":9} and Game.p.life.alchemy.exp == 66, "Separate XP tracks")
	check(Hero.count("health_potion") == 4 and Hero.count("sageleaf") == 0, "Stack single potion")
	menu._root.find_child("Trade_foraging", true, false).pressed.emit()
	check(menu._root.find_child("GatherStudy", true, false) != null, "Return to gathering")
	menu.close()

func check_supplies() -> void:
	Game.p = Game.new_character("magician")
	Hero.recalc()
	Hero.add_item("vigor_tonic", 2)
	Hero.add_item("grilled_trout")
	Game.p.hp = Game.stats.hp - 11.5
	Game.p.res = Game.stats.res - 77
	menu.open()
	menu.bag_tab = "consumables"
	menu.go("inventory")
	var before := Game.p.duplicate(true)
	for id in ["grilled_trout","vigor_tonic","health_potion"]:
		menu._root.find_child("Supply_" + id, true, false).pressed.emit()
		await layout(id)
		check(Game.p == before, "Inspecting " + id + " consumed it")
	press_button("Drink")
	await layout("partial heal")
	check(Game.p.hp == Game.stats.hp and menu._recovered == 11.5 and Hero.count("health_potion") == 2, "Partial healing")
	menu._consume("health_potion")
	check(Hero.count("health_potion") == 2, "Full HP consumed potion")
	menu._root.find_child("Supply_vigor_tonic", true, false).pressed.emit()
	press_button("Drink")
	check(Game.p.res == Game.stats.res-27 and menu._recovered == 50, "Tonic gain")
	Game.p.hp -= 55
	menu._root.find_child("Supply_grilled_trout", true, false).pressed.emit()
	press_button("Eat")
	await layout("last trout")
	menu._consume("grilled_trout")
	check(Game.p.hp == Game.stats.hp-5 and Hero.count("grilled_trout") == 0, "Last fish used once")
	menu.close()
	for id in Items.ALL:
		if Items.ALL[id].tab in ["valuables", "materials"]: Hero.add_item(id, 23)
	menu.open()
	menu.bag_tab = "valuables"
	menu.go("inventory")
	before = Game.p.duplicate(true)
	for id in Items.ALL:
		if not Items.ALL[id].tab in ["valuables", "materials"]: continue
		if menu.bag_tab != Items.ALL[id].tab:
			menu.bag_tab = Items.ALL[id].tab
			menu.render()
		menu._root.find_child("Supply_" + id, true, false).pressed.emit()
		await layout(id)
		check(menu._inspected == id, "Inspect " + id)
		if id == "slime_gel" or id == "sageleaf":
			var labels := menu._root.find_children("*", "Label", true, false)
			check(labels.any(func(l): return l.text == "Vigor Tonic"), id + " brewing")
			if id == "slime_gel": check(labels.any(func(l): return l.text == "Weapon +4 to +6"), "Gel upgrade range")
	check(Game.p == before, "Inspecting materials changes inventory")
	menu.close()

func check_tier_2() -> void:
	for cls in Classes.ALL:
		for job in Jobs.of(cls):
			Game.p = Game.new_character(cls)
			Game.p.level = 20
			Hero.recalc()
			menu.open("advance")
			await layout(cls + " quest")
			var before := Game.p.duplicate(true)
			var card := menu._root.find_child("Review_" + job, true, false) as Tile
			check(card.find_children("Bonus_*", "", true, false).size() == Jobs.ALL[job].mods.size(), job + " stat list")
			var banner := card.find_child("Banner_" + job, true, false)
			banner.sample(0.0)
			var first: PackedByteArray = banner.canvas.get_data()
			banner.sample(.5)
			check(first != banner.canvas.get_data(), job + " banner animates")
			card.pressed.emit()
			check(menu.path.pick == job and menu._root.find_child("Clip", true, false) != null, job + " combat preview")
			menu._root.find_child("ComparePaths", true, false).pressed.emit()
			check(menu.path.step == "offer" and Game.p == before, job + " comparison leaves character untouched")
			menu._root.find_child("AcceptQuest", true, false).pressed.emit()
			menu._root.find_child("Path_" + job, true, false).pressed.emit()
			await layout(job + " path")
			menu._root.find_child("ChoosePath", true, false).pressed.emit()
			await layout(job + " sure")
			press_button("Go back")
			check(menu.path.step == "choose" and Game.p == before, job + " cancel")
			menu._root.find_child("ChoosePath", true, false).pressed.emit()
			menu._root.find_child("ConfirmPath", true, false).pressed.emit()
			check(Game.p.job == job, "Became a " + job)
			menu.open()
			menu.go("equipment")
			menu.slot = "main"
			menu.render()
			await layout(job + " weapon")
			menu.go("skills")
			menu._advanced = true
			menu.render()
			for id in Jobs.ALL[job].skills:
				menu._root.find_child("Kind_" + Classes.SKILLS[id].type, true, false).pressed.emit()
				menu._root.find_child("Skill_" + id, true, false).pressed.emit()
				await layout(id)
				var study := menu._root.find_child("SkillStudy", true, false)
				for i in 48: study.sample(i * 0.05)
			menu.close()
