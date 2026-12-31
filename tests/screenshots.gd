extends Node
## Saves pictures of the game to the user data folder: godot -- --screenshots
var main: Node
func snap(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://shot_%s.png" % n)
	RenderingServer.render_loop_enabled = not "--fixed-fps" in OS.get_cmdline_args() # skip drawing while waiting. Needs --fixed-fps 60
func wait(s: float) -> void: await get_tree().create_timer(s, true).timeout
func warp(x: float, z: float, yaw: float, dist := 9.0) -> void:
	Game.player.global_position = Vector3(x, WorldMap.height(x, z) + 0.1, z)
	Game.player.reset_physics_interpolation()
	Game.cam_yaw = yaw
	Game.cam_dist = dist
	Game.p.hp = Game.stats.hp
	await wait(0.9)
func _ready() -> void:
	main = get_parent()
	await wait(1.0)
	await snap("title")
	var p := Game.new_character("fighter")
	p.level = 5
	p.sp = 3
	p.coins = 1023456
	p.regions = WorldMap.REGIONS.map(func(r): return r.id)
	p.best.slime = {"exp": 88, "kills": 88, "found": {"slime_gel": 61}}
	p.played = 60.0
	if "--desert" in OS.get_cmdline_user_args():
		await _desert(p)
		return
	main.play(p)
	for q in [["slime_gel", 40], ["oak_log", 12], ["copper_ore", 9], ["sageleaf", 7], ["lake_trout", 5], ["dye_ember", 1], ["iron_helm", 1], ["iron_cuirass", 1], ["iron_greaves", 1], ["iron_sabatons", 1], ["iron_gauntlets", 1], ["traveler_cape", 1], ["slime_king_crown", 1], ["ratcatcher_signet", 1]]: Hero.add_item(q[0], q[1])
	await wait(1.0)
	await snap("start")
	for id in ["iron_helm", "iron_cuirass", "iron_greaves", "iron_sabatons", "iron_gauntlets", "traveler_cape"]: Hero.equip({"id": id, "plus": 0})
	await warp(-8, -4.9, -0.3)
	await snap("smith")
	for q in ["lumberjacking", "mining", "fishing", "foraging"]:
		var n: GatherNode = Game.things.filter(func(t): return t is GatherNode and t.skill == q)[2]
		var r := 3.4 if q == "fishing" else 1.6
		var a := 0.0
		for k in 12:
			a = k * TAU / 12
			var at := n.global_position + Combat.dir(a) * r
			if WorldMap.height(at.x, at.z) > WorldMap.WATER - 0.5 and not Game.world.blocked(at + Vector3.UP, 0.4): break
		await warp(n.global_position.x + sin(a) * r, n.global_position.z + cos(a) * r, a + 1.0, 6)
		n.interact()
		await wait(0.65)
		await snap(q)
	var d: DigSpot = Game.things.filter(func(t): return t is DigSpot and WorldMap.SPAWNS.all(func(s): return Vector2(t.position.x - s.x, t.position.z - s.z).length() > s.r + 14))[0]
	await warp(d.global_position.x, d.global_position.z + 1.4, 0.9, 6)
	d.interact()
	await wait(1.15)
	await snap("dig1")
	await wait(1.75)
	await snap("dig2")
	await warp(-70, -50, 0.6, 9)
	Input.action_press("attack")
	await wait(0.6)
	await snap("fight")
	Input.action_release("attack")
	# the northern woods and the goblin cave
	for q in [["duskwood", 0, -100, 0.4, 11], ["hollow", -70, -104, 0.3, 11], ["rise", 64, -108, 0.2, 11], ["gate", -72, 22, PI / 2, 11], ["cave_1", -99, 22, PI / 2, 8], ["cave_2", -115, 21, PI / 2, 9], ["cave_3", -112, 38, PI - 0.4, 8], ["cave_4", -117, -2, 0.2, 8], ["cave_5", -134.5, -1, PI / 2, 8], ["cave_6", -134, 33, PI / 2, 9]]:
		Game.player.invuln = 99
		await warp(q[1], q[2], q[3], q[4])
		Game.player.invuln = 0
		await wait(1.4)
		await snap(q[0])
	Game.player.invuln = 99
	Game.mobs.filter(func(m): return m.id == "goblin_chieftain")[0].damage(99999, 0, 0, 0, 0)
	await warp(-142.5, 33, PI / 2, 8)
	await wait(2.6)
	await snap("hoard")
	main.menu.open()
	for k in Menu.PAGES:
		main.menu.page = k
		if k == "equipment": main.menu.slot = "head"
		main.menu.render()
		await wait(0.15)
		await snap("menu_" + k)
		main.menu.slot = ""
	main.menu.close()
	main.menu.open("shop")
	for k in Menu.SHOP:
		main.menu.go(k)
		await snap("shop_" + k)
	main.menu.close()
	var id: String = Game.p.id
	main.stop()
	Game.delete_save(id)
	get_tree().quit()

## Only the road east and the Sunscar: godot -- --screenshots --desert
func _desert(p: Dictionary) -> void:
	p.level = 14
	p.map = "hearthlands"
	p.stones = ["hearthmere"]
	main.play(p)
	for id in ["sunsteel_helm", "sunsteel_cuirass", "sunsteel_greaves", "sunsteel_sabatons", "sunsteel_gauntlets", "duneweave_cape", "dynasty_khopesh"]:
		Hero.add_item(id)
		Hero.equip({"id": id, "plus": 0})
	Game.player.invuln = 9999
	await warp(90, 20, -PI / 2 - 0.5, 11)
	await snap("d_road")
	await warp(126, 13, -PI / 2, 12)
	await snap("d_gate_out")
	Game.travel.emit("sunscar", Vector2(-134.5, 10), PI / 2)
	await wait(1.0)
	while main.crossing: await get_tree().process_frame
	await wait(0.6)
	await snap("d_arrive")
	var only := []
	for a in OS.get_cmdline_user_args(): if a.begins_with("--only="): only = a.trim_prefix("--only=").split(",")
	for q in [["d_town1", -101, 13, -PI / 2, 12], ["d_town2", -86, 20, 0.5, 13], ["d_smith", -92, 3.4, -0.2, 8], ["d_oasis", 10, -17, PI, 14], ["d_needles", -44, -56, 0.4, 11], ["d_vultures", -52, 74, PI, 11], ["d_sea", 34, -88, 0.5, 12], ["d_bones", 48, -104, -0.9, 14], ["d_beetles", 24, 98, PI, 11], ["d_court", 82, 63, PI + 0.3, 13], ["d_pyramid", 34, -16, -PI / 2, 14], ["d_door", 62, -8, -PI / 2, 12], ["d_tomb1", 82, -8, -PI / 2, 8], ["d_tomb2", 86, -24, 0.0, 8], ["d_tomb3", 107, -34, -PI / 2, 9], ["d_tomb4", 138, -22, PI, 8], ["d_tomb5", 127, -2, PI, 7], ["d_tomb6", 112, 6.5, PI, 9], ["d_tomb7", 97, 3, 0.0, 7], ["d_stair", 103, -22, -PI / 2, 8], ["d_summit", 121, -14, 0.7, 13], ["d_view", 100, -8, -PI / 2 + 0.3, 12], ["d_dunes", -20, 44, 0.8, 13], ["d_dunes2", 60, -60, 2.4, 13]]:
		if only and not q[0] in only: continue
		Game.player.invuln = 9999
		Game.cam_pitch = 0.14 if q[0] == "d_pyramid" else 0.36
		await warp(q[1], q[2], q[3], q[4])
		await wait(1.2)
		Game.p.hp = Game.stats.hp
		await snap(q[0])
	if not only or "d_warlord" in only: await _warlord_shots()
	await warp(10, 9, PI, 8)
	Input.action_press("roll")
	await wait(3.4)
	await snap("d_dive")
	Input.action_release("roll")
	Input.action_press("jump")
	await wait(3.5)
	Input.action_release("jump")
	await wait(0.6)
	await snap("d_swim")
	await warp(-20, 44, 0.8, 11)
	Game.world.weather.start()
	await wait(8.5)
	await snap("d_storm")
	main.menu.open()
	for b in ["sphinx", "sandgoblin_chieftain", "sand_worm"]:
		main.menu.beast = b
		main.menu.page = "bestiary"
		main.menu.render()
		await wait(0.5)
		await snap("d_menu_" + b)
	for k in ["life", "alchemy", "equipment"]:
		main.menu._trade = "alchemy" if k == "alchemy" else "mining"
		main.menu.page = "life" if k == "alchemy" else k
		main.menu.render()
		await wait(0.3)
		await snap("d_menu_" + k)
	main.menu.close()
	main.menu.open("shop")
	main.menu.go("armor")
	await wait(0.2)
	await snap("d_shop")
	main.menu.close()
	var id: String = Game.p.id
	main.stop()
	Game.delete_save(id)
	await wait(0.5)
	get_tree().quit()

func _warlord_shots() -> void:
	for m in Game.mobs: if m.def.has("boss"): m._cd = 0
	await warp(112, -2, 0.4, 10)
	await wait(1.0)
	await snap("d_warlord1")
	var boss: Mob = Game.mobs.filter(func(m): return m.id == "sandgoblin_chieftain")[0]
	boss.damage(int(boss.def.hp * 0.55), 0, 0, 0, 0)
	while boss.state != "drink": await get_tree().process_frame
	await wait(1.3)
	await snap("d_warlord2")
	await wait(2.6)
	Game.cam_dist = 13
	await wait(0.5)
	await snap("d_warlord3")
	boss.damage(99999, 0, 0, 0, 0)
	await wait(3.0)
	await warp(118, -8, -PI / 2, 9)
	await snap("d_hoard")
