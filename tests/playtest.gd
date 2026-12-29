extends Node
## Plays the game by itself and reports anything broken. From the project folder:
##   godot --headless --fixed-fps 60 -- --playtest
## It uses its own characters and removes them afterwards.
var fails := 0
var main: Node

func check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FAIL  ") + what)
	if not ok: fails += 1
func frames(n: int) -> void: for i in n: await get_tree().physics_frame
func tap(a: String) -> void:
	Input.action_press(a)
	await frames(2)
	Input.action_release(a)
	await frames(1)
func warp(x: float, z: float) -> void:
	Game.player.global_position = Vector3(x, WorldMap.height(x, z) + 0.1, z)
	Game.player.velocity = Vector3.ZERO
	await frames(3)
func start(cls: String) -> void:
	if Game.playing: end()
	await frames(2)
	main.play(Game.new_character(cls))
	await frames(5)
func end() -> void:
	var id: String = Game.p.id
	main.stop()
	Game.delete_save(id)
## Walks toward a point with the real movement keys. Returns how far off we ended up.
func walk(x: float, z: float, jump_at := 0.0, limit := 1500) -> float:
	var p := Game.player
	Input.action_press("move_up")
	for i in limit:
		var d := Combat.flat_dist(p.global_position, Vector3(x, 0, z))
		if d < 0.35: break
		Game.cam_yaw = atan2(p.global_position.x - x, p.global_position.z - z)
		if jump_at and p.is_on_floor() and d < jump_at and d > 0.8: Input.action_press("jump")
		else: Input.action_release("jump")
		await frames(1)
	Input.action_release("move_up")
	Input.action_release("jump")
	await frames(12)
	return Combat.flat_dist(p.global_position, Vector3(x, 0, z))

func _ready() -> void:
	main = get_parent()
	await frames(5)
	await _roads()
	await _climbs()
	await _classes()
	await _fights()
	await _cave()
	await _gathering()
	await _digging()
	await _gear_and_shop()
	await _saving()
	end()
	print("PLAYTEST: %s" % ("all good" if fails == 0 else "%d problems" % fails))
	get_tree().quit(1 if fails else 0)

func quiet() -> void:
	for m in Game.mobs: m.process_mode = Node.PROCESS_MODE_DISABLED

func _roads() -> void:
	print("Walking every road")
	await start("fighter")
	quiet()
	for q in {"meadow": [[2, -30], [2, -50]], "ruins": [[30, 2], [56, -9]], "flats": [[-26, -14], [-48, -36]], "grove": [[-28, 14], [-46, 29]], "quarry": [[14, 26], [22, 46], [42, 44], [54, 48]], "glade": [[30, 2], [56, -9], [54, -36], [58, -62]],
		"duskwood": [[2, -30], [2, -54], [0, -82], [-4, -110]], "hollow": [[2, -30], [2, -54], [0, -82], [-4, -112], [-38, -108], [-68, -112]], "rise": [[2, -30], [2, -54], [0, -82], [-4, -112], [30, -112], [58, -117]], "cave": [[-28, 14], [-47, 30], [-66, 24], [-80, 22], [-90, 22]]}.values():
		await warp(2.5, 3)
		var off := 0.0
		for w in q: off = maxf(off, await walk(w[0], w[1]))
		check(off < 1.0, "road to %s (off by %.1f)" % [q[-1], off])
	await warp(3, 41)
	for z in range(42, 67): await walk(1.5 + sin(z * 0.4) * 0.8, z, 0, 200)
	check(Combat.flat_dist(Game.player.global_position, Vector3(1.5, 0, 66)) < 2.5, "causeway to the lake island")
	await warp(10, 50)
	await walk(10, 68, 0, 500)
	check(Game.player.global_position.y > -2.4, "deep water stops you (y %.1f)" % Game.player.global_position.y)

func _climbs() -> void:
	print("Climbing to hidden chests")
	await warp(-75, -54)
	for q in [[5.6, 5], [5.4, 1.6], [5.4, -1.8], [4.6, -5.2], [1, -5], [1.3, -0.5]]: await walk(-84 + q[0], -62 + q[1], 3.4, 400)
	var y := Game.player.global_position.y - WorldMap.height(-84, -62)
	check(absf(y - 6) < 0.4, "mesa top (height %.1f)" % y)
	await warp(71, -17)
	for q in [[-3.1, 3.2], [-3, 1], [-0.8, 1.2]]: await walk(74 + q[0], -24 + q[1], 2.8, 400)
	y = Game.player.global_position.y - WorldMap.height(74, -24)
	check(y > 2.2, "tower top (height %.1f)" % y)
	for c in Game.things.filter(func(t): return t is Chest):
		Game.player.global_position = c.global_position + Vector3(0, 0.3, 1.0)
		await frames(20)
		await tap("interact")
		check(Game.p.chests.has(c.data.id), "chest " + c.data.id)
		await frames(130)
	check(Hero.count("wayfarer_charm") == 1 and Hero.count("scout_goggles") == 1, "chest loot reached the bag")

func _classes() -> void:
	print("Every attack and skill")
	for cls in Classes.ALL:
		for w in Classes.ALL[cls].weapons:
			await start(cls)
			if Hero.weapon_type() != w: for b in Game.p.bag.duplicate(): if Items.ALL[b.id].get("weapon", "") == w: Hero.equip(b)
			var acts := ["attack", "heavy_attack", "skill_1", "skill_2"]
			for id in Classes.ALL[cls].skills: Game.p.skills[id] = 1
			var n := 0
			for id in Classes.ALL[cls].skills: if Classes.SKILLS[id].type == "active": Game.p.binds[n] = id; n += 1
			Hero.recalc()
			var out := []
			for a in acts:
				var m: Mob = Game.mobs.filter(func(q): return q.id == "coyote" and q.alive())[0]
				for o in Game.mobs: if o != m: o.global_position.y = -40; o.process_mode = Node.PROCESS_MODE_DISABLED
				m.hp = m.def.hp
				m.stun = 4
				Game.p.res = Game.stats.res
				await warp(m.global_position.x, m.global_position.z + 1.7)
				Game.player.facing = PI
				var was := m.hp
				await tap(a)
				await frames(100)
				out.append(int(was - maxf(m.hp, 0)))
				check(m.hp < was, "%s %s %s" % [cls, w, a])
				await frames(40)
			print("        damage: ", out)

## Fights `kills` of one monster by walking up and holding attack, no dodging, potions or skills. Returns [kills, seconds, lowest health].
func brawl(cls: String, id: String, kills: int, level := 1, gear := [], seconds := 150, careful := false) -> Array:
	await start(cls)
	Game.p.level = level
	for g in gear: Hero.add_item(g); Hero.equip({"id": g, "plus": 0})
	Hero.recalc()
	Game.p.hp = Game.stats.hp
	var roll_t := 0
	if careful:
		Hero.add_item("health_potion", 5)
		Game.p.equip.main.plus = 3
		var k := 0
		for q in Classes.ALL[cls].skills:
			Game.p.skills[q] = 2 if Classes.SKILLS[q].type == "active" else 1
			if Classes.SKILLS[q].type == "active": Game.p.binds[k] = q; k += 1
		Hero.recalc()
		Game.p.hp = Game.stats.hp
	var low := 1.0
	var t := 0
	var z: Dictionary = WorldMap.SPAWNS.filter(func(q): return q.mob == id)[0]
	await warp(z.x, z.z + 3)
	var far: float = {"ranger": 10.0, "magician": 9.0}.get(cls, 1.8)
	while Game.p.best[id].kills < kills and t < 60 * seconds and Game.player.dead <= 0:
		var me := Game.player.global_position
		var near: Array = Game.mobs.filter(func(m): return m.id == id and m.alive())
		near.sort_custom(func(q, w): return Combat.flat_dist(q.global_position, me) < Combat.flat_dist(w.global_position, me))
		if near:
			var d := Combat.flat_dist(near[0].global_position, me)
			Game.cam_yaw = Combat.angle_to(near[0].global_position, me)
			if d > far: Input.action_press("move_up")
			else: Input.action_release("move_up")
			if d < far + 2: Input.action_press("attack")
			else: Input.action_release("attack")
		if careful: # rolls away from wind-ups, uses skills, drinks when hurt
			if roll_t > 0:
				roll_t -= 1
				if roll_t == 0: for a in ["roll", "move_left"]: Input.action_release(a)
			elif Game.mobs.any(func(m): return m.alive() and m.state == "windup" and m._t < 0.17 and Combat.flat_dist(m.global_position, me) < (6.0 if m.def.has("boss") else 4.0)):
				Input.action_release("attack")
				for a in ["roll", "move_left"]: Input.action_press(a)
				roll_t = 14
			if t % 40 == 0: Input.action_press("skill_%d" % (1 + (t / 40) % 2))
			elif t % 40 == 3: for a in ["skill_1", "skill_2"]: Input.action_release(a)
			if Game.p.hp < Game.stats.hp * 0.45 and Hero.count("health_potion") and t % 60 == 0: Hero.use_item({"id": "health_potion", "plus": 0})
		await frames(1)
		t += 1
		low = minf(low, Game.p.hp / Game.stats.hp)
	for a in ["move_up", "attack", "roll", "move_left", "skill_1", "skill_2"]: Input.action_release(a)
	return [Game.p.best[id].kills, t / 60, roundi(low * 100)]

func _fights() -> void:
	print("Difficulty")
	for cls in ["fighter", "ranger", "magician"]:
		var r := await brawl(cls, "slime", 3)
		check(r[0] >= 3, "level 1 %s can handle slimes: %d kills, %ds, lowest health %d%%" % [cls, r[0], r[1], r[2]])
		r = await brawl(cls, "coyote", 12)
		check(r[0] < 12 and Game.player.dead > 0, "level 1 %s can't farm coyotes: fell after %d" % [cls, r[0]])

func _cave() -> void:
	print("Grubtooth Warren")
	await start("fighter")
	quiet()
	var heard := []
	var listen := func(a, b, _c): heard.append(a + ": " + b)
	Game.banner.connect(listen)
	await warp(-78, 22)
	check(world().cave.inside == 0.0, "daylight outside")
	await walk(-97, 22)
	await frames(60)
	check(heard.any(func(q): return "entered a dungeon" in q), "walking in announces the dungeon")
	check(world().cave.inside > 0.5, "it gets dark inside")
	for q in [[-103, 22, "gatehouse"], [-110, 20.4, "first hall"], [-117, 20.5, "great hall"], [-117.8, 27, "south hall"], [-112.5, 40, "rogues' den"], [-117.8, 27, "south hall"], [-117, 20, "great hall"], [-117.4, 14, "great hall"], [-118.7, 8, "north hall"], [-116.5, -3, "archery range"], [-127, -3.1, "west hall"], [-137, -1, "guard post"], [-139.6, 8, "long hall"], [-140.4, 20, "long hall"], [-141, 27, "throne room"]]:
		var off := await walk(q[0], q[1], 0, 900)
		var up := world().ray(Game.player.global_position + Vector3.UP, Game.player.global_position + Vector3.UP * 14)
		var eye: Vector3 = main.camera.global_position
		check(off < 1.5 and up and WorldMap.roofed(q[0], q[1]), "%s (off by %.1f, ceiling %.1f m up)" % [q[2], off, up.position.y - Game.player.global_position.y if up else -1.0])
		check(eye.y < WorldMap.ceiling(eye.x, eye.z) + 0.5, "camera stays under the ceiling")
	Game.banner.disconnect(listen)
	check(WorldMap.CAVE.rooms.size() >= 5, "%d rooms" % WorldMap.CAVE.rooms.size())
	check(Game.things.filter(func(t): return t is Chest and WorldMap.roofed(t.global_position.x, t.global_position.z)).size() == 2, "two treasure chests")
	for k in ["rogue", "warrior", "tank", "ranger", "chieftain"]: check(Game.mobs.any(func(m): return m.id == "goblin_" + k and WorldMap.roofed(m.global_position.x, m.global_position.z)), "goblin %s lives there" % k)
	for m in Game.mobs: if m.zone.has("respawn"): check(m.global_position.y < 3 and m.global_position.y > 0.5, "%s stands on the cave floor" % m.id)
	check(Game.things.all(func(t): return t is Chest or t is Hoard or not WorldMap.near_cave(t.global_position.x, t.global_position.z)), "nothing else spawned in the mountain")
	print("The Chieftain")
	for cls in Classes.ALL:
		for w in Classes.ALL[cls].weapons:
			await start(cls)
			if Hero.weapon_type() != w: for b in Game.p.bag.duplicate(): if Items.ALL[b.id].get("weapon", "") == w: Hero.equip(b)
			var hoard: Hoard = Game.things.filter(func(t): return t is Hoard)[0]
			var boss: Mob = Game.mobs.filter(func(m): return m.def.has("boss"))[0]
			check(not hoard.visible and not hoard.ready_to_use, "hoard hidden at first") if cls == "fighter" else null
			await warp(-143, 30)
			Game.player.invuln = 999
			await frames(30)
			boss.damage(roundi(boss.def.hp * 0.4), 0, 0, 0, 0)
			await frames(20)
			if cls == "fighter": check(Game.mobs.any(func(m): return m.zone.has("called")), "he calls for help")
			boss.damage(9999, 0, 0, 0, 0)
			await frames(150)
			check(hoard.visible and hoard.ready_to_use, "the hoard rises")
			await warp(-145, 33)
			await frames(5)
			await tap("interact")
			await frames(160)
			var prize := Items.hoard_weapon(cls, w)
			check(Hero.count(prize) == 1 and Items.ALL[prize].weapon == w, "%s with %s gets %s" % [cls, w, Items.ALL[prize].name])
			Hero.equip({"id": prize, "plus": 0})
			check(("weapon/" + prize) in Doll.layers(Game.p, false, "base"), "and it shows in hand")

func world() -> World: return Game.world

func _gathering() -> void:
	print("Gathering")
	await start("thief")
	quiet()
	for s in WorldMap.GATHER:
		var ns: Array = Game.things.filter(func(t): return t is GatherNode and t.skill == s.skill)
		check(ns.size() >= s.count - 2, "%d %s nodes" % [ns.size(), s.skill])
		var done := false
		for n in ns:
			for k in 10:
				var r := 3.4 if s.skill == "fishing" else 1.6
				await warp(n.global_position.x + sin(k * 0.63) * r, n.global_position.z + cos(k * 0.63) * r)
				await frames(8)
				if Game.player.target != n: continue
				await tap("interact")
				if not Game.player.act: continue
				await frames(40)
				check(Game.player.doll.anim == Life.ALL[s.skill].anim, "%s shows its tool (%s)" % [s.skill, Game.player.doll.anim])
				await frames(260)
				done = Game.p.life[s.skill].exp > 0 and Hero.count(Life.ALL[s.skill].item) > 0
				check(done, "%s gives %s" % [s.skill, Life.ALL[s.skill].item])
				check(not n.ready_to_use, "node used up")
				await frames(60 * 13)
				check(n.ready_to_use, "node grew back")
				break
			if done: break
		if not done: check(false, "could not use any %s node" % s.skill)

func _digging() -> void:
	print("Digging")
	var spots: Array = Game.things.filter(func(t): return t is DigSpot)
	check(spots.size() == Life.DIG_SPOTS, "%d dig spots" % spots.size())
	var dry := spots.all(func(s): return s.global_position.y > WorldMap.WATER)
	check(dry, "all on dry land")
	var ok := 0
	var first: DigSpot = spots[0]
	var old := first.global_position
	for s in spots:
		var was: Vector3 = s.global_position
		var coins: int = Game.p.coins
		await warp(was.x, was.z + 1.4)
		await frames(10)
		if Game.player.target != s: continue
		await tap("interact")
		await frames(330)
		if Game.p.coins > coins and not s.ready_to_use: ok += 1
	check(ok >= spots.size() - 2, "%d of %d dug up treasure (bag %s)" % [ok, spots.size(), Game.p.bag.map(func(b): return "%s x%d" % [b.id, b.n])])
	await frames(60 * 95)
	check(first.ready_to_use and first.global_position.distance_to(old) > 5,  "dug spots move somewhere new")
	var tally := {}
	for i in 20000:
		var g: String = DigSpot.pick()[0]
		tally[g] = tally.get(g, 0) + 1
	print("        20,000 picks: ", tally)

func _gear_and_shop() -> void:
	print("Gear, shop and menus")
	await start("magician")
	Game.p.coins = 100000
	Game.p.level = 5
	Hero.recalc()
	for id in Items.ALL:
		if Items.ALL[id].tab == "equipment" and not Items.ALL[id].has("classes") and Items.ALL[id].slot != "ring": Hero.add_item(id)
	for b in Game.p.bag.duplicate(): if Items.ALL[b.id].tab == "equipment" and not Items.ALL[b.id].has("weapon"): Hero.equip(b)
	var plain := Doll.textures(Game.new_character("magician"), "idle", 0)
	var geared := Doll.textures(Game.p, "idle", 0)
	check(geared.size() > plain.size() and geared.size() <= 12, "worn gear adds layers (%d to %d)" % [plain.size(), geared.size()])
	for a in Doll.PLAYER_ANIMS: check(Doll.textures(Game.p, a, 4).size() >= geared.size() - 2, "gear shows during " + a)
	var menu: Menu = main.menu
	menu.open()
	for p in Menu.PAGES: menu.go(p); await get_tree().process_frame
	menu.close()
	menu.open("shop")
	for p in Menu.SHOP: menu.go(p); await get_tree().process_frame
	Hero.add_item("oak_log", 99)
	Hero.add_item("copper_ore", 99)
	menu.go("upgrade")
	var atk: float = Game.stats.atk
	menu._do_upgrade()
	check(Game.p.equip.main.plus == 1 and Game.stats.atk > atk, "weapon upgrade raises attack")
	menu._buy("leather_cap")
	menu._sell_some({"id": "oak_log", "plus": 0}, 5)
	menu.close()
	check(Hero.count("leather_cap") >= 1, "buying and selling")

func _saving() -> void:
	print("Saving")
	Game.save()
	var id: String = Game.p.id
	var before := var_to_str(Game.p)
	var s: Dictionary = Game.saves().filter(func(q): return q.id == id)[0]
	check(var_to_str(s) == before, "save file matches the character")
	main.stop()
	main.play(Game.upgrade(s))
	await frames(5)
	check(Game.p.equip.main.plus == 1, "loads back in")
	Game.player.hurt(1e6, Vector3.ZERO)
	check(Game.player.dead > 0, "you can fall")
	await frames(200)
	check(Game.player.dead <= 0 and Game.p.hp == Game.stats.hp, "and wake at your waystone")
