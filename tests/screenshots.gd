extends Node
## Saves pictures of the game to the user data folder: godot -- --screenshots
var main: Node
func snap(n: String) -> void:
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://shot_%s.png" % n)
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
	Game.mobs.filter(func(m): return m.def.has("boss"))[0].damage(99999, 0, 0, 0, 0)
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
