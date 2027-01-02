extends "res://tests/playtest.gd"
## Bones, offerings at the Worship Wells and every blessing: godot --headless --fixed-fps 60 -- --devotion

func _ready() -> void:
	main = get_parent()
	await frames(5)
	await _bones()
	await _wells()
	await _blessings_work()
	await _pages()
	end()
	print("DEVOTION: %d problems" % fails)
	await _finish()

func give(id: String) -> void:
	Game.p.blessings = {}
	Game.p.vigils = {}
	Hero.recalc()
	if id: check(Devotion.ask(id), "%s: %s" % [Devotion.BLESSINGS[id].name, Devotion.describe(id)])

func _bones() -> void:
	print("Bones")
	var odd := Monsters.ALL.keys().filter(func(id): return Monsters.TAGS.get(id, []).is_empty() or Monsters.TAGS[id].any(func(t): return not Devotion.KINDS.has(t)) or not Monsters.TAGS[id].any(func(t): return Devotion.KINDS[t].has("bone")))
	check(odd.is_empty() and Monsters.TAGS.size() == Monsters.ALL.size(), "%d monsters, all tagged %s" % [Monsters.TAGS.size(), odd])
	check(Devotion.KINDS.values().all(func(k): return not k.has("bone") or Items.ALL.has(k.bone) and Devotion.BONES.has(k.bone)), "every kind of bone is an item and worth something")
	for q in [["wolf", "beast_bones"], ["goblin_tank", "demihuman_bones"], ["sandgoblin_mage", "demihuman_bones"], ["golden_beetle", "carapace"], ["aqua_centipede", "carapace"], ["white_tiger", "sacred_bones"], ["jiangshi_caster", "sacred_bones"], ["cinder_drake", "dragon_bones"], ["sunken_king", "cursed_bones"]]: check(Devotion.bone_of(q[0]) == q[1], "%s leaves %s" % q)
	await veteran("fighter", 20)
	quiet()
	Game.player.invuln = 1e9
	for q in [["slime", 1], ["bear", 1], ["alpha_wolf", 12]]:
		var m: Mob = Game.mobs.filter(func(k): return k.id == q[0])[0]
		await warp(m.global_position.x + 1, m.global_position.z)
		for l in get_tree().get_nodes_in_group("temporary"): l.queue_free()
		await frames(2)
		m.dress(false)
		var bone := Devotion.bone_of(q[0])
		var had := Hero.count(bone)
		m.damage(1e7, 0, 0, 0, 0)
		await frames(200)
		var got: int = Hero.count(bone) - had + get_tree().get_nodes_in_group("temporary").filter(func(l): return l is Loot and l.item == bone).reduce(func(t, l): return t + l.amount, 0)
		check(got == q[1], "a %s leaves %d %s" % [q[0], got, Items.ALL[bone].name])

func _wells() -> void:
	print("Offerings")
	await veteran("fighter", 20)
	for map in ["hearthlands", "sunscar", "jadewood"]:
		if WorldMap.id != map: await cross(map)
		quiet()
		var w: Array = Game.things.filter(func(t): return t is WorshipWell)
		check(w.size() == 1, "one in %s" % WorldMap.NAME)
		if w.is_empty(): continue
		var town := Vector3(WorldMap.TOWN.x, 0, WorldMap.TOWN.z)
		var at: Vector3 = w[0].global_position
		var ok := false
		for k in 12: # from any side, by walking up to it
			var d := Combat.dir(k * TAU / 12)
			await warp(at.x + d.x * 4.4, at.z + d.z * 4.4)
			if world().blocked(Game.player.global_position + Vector3.UP * 0.9, 0.4): continue
			await walk(at.x, at.z, 0, 60)
			if Game.player.target == w[0]:
				ok = true
				break
		check(ok, "you can walk up to it, %.0f m from the middle of town" % Combat.flat_dist(at, town))
		await tap("interact")
		check(main.menu.visible and main.menu.mode == "well", "and F leans over it")
		main.menu.close()
	var p := Game.p
	p.coins = 12345
	for id in Devotion.BONES: Hero.add_item(id, 3)
	main.menu.open("well")
	await frames(3)
	var xp: int = Devotion.BONES.keys().reduce(func(t, id): return t + Devotion.worth(id) * 3, 0)
	main.menu.find_child("Offer_beast_bones_1", true, false).pressed.emit()
	await frames(2)
	check(Hero.count("beast_bones") == 2 and p.life.devotion.exp == 12, "one bone, 12 XP")
	main.menu.find_child("OfferAll", true, false).pressed.emit()
	await frames(2)
	var total := func() -> int:
		var t: int = p.life.devotion.exp
		for l in range(1, p.life.devotion.lv): t += Life.need(l)
		return t
	check(Devotion.held().is_empty() and total.call() == xp, "then all the rest: %d XP, Devotion %d" % [xp, p.life.devotion.lv])
	main.menu.find_child("Tithe_10000", true, false).pressed.emit()
	await frames(2)
	check(p.coins == 2345 and total.call() == xp + 1000, "a gold coin is 1,000 XP")
	check(main.menu.find_child("Tithe_10000", true, false).disabled, "and you can't give what you haven't got")
	check(Devotion.tithe(99999) == 234 and p.coins == 5, "only whole XP is taken")
	check(Deeds.count("bones_500") == 33 and Deeds.count("tithe") == 12340, "the achievements count both")
	main.menu.close()

func _blessings_work() -> void:
	print("Blessings")
	await veteran("fighter", 20)
	quiet()
	var p := Game.p
	check(Devotion.BLESSINGS.keys().filter(Devotion.known) == ["traveler"], "one to begin with")
	check(not Devotion.ask("lightheart"), "the rest have to be earned")
	var bare: Dictionary = Game.stats.duplicate()
	give("traveler")
	check(is_equal_approx(Game.stats.speed, bare.speed + 6), "stats go up")
	check(not Devotion.ask("traveler"), "no asking twice in a row")
	Devotion.tick(299)
	check(not Devotion.ready("traveler"), "not before five minutes")
	Devotion.tick(1.1)
	check(Devotion.ready("traveler") and Devotion.active("traveler"), "then again, with half of it still to go")
	Devotion.tick(300)
	check(not Devotion.active("traveler") and is_equal_approx(Game.stats.speed, bare.speed), "ten minutes and it's over")
	p.life.devotion.lv = 60
	check(Devotion.BLESSINGS.keys().all(Devotion.known) and is_equal_approx(Devotion.power("traveler"), 1.5) and is_equal_approx(Devotion.power("guardian"), 1.0), "at 60 you have them all, and the early ones have grown")
	for id in Devotion.BLESSINGS:
		give("")
		bare = Game.stats.duplicate()
		give(id)
		for s in Devotion.BLESSINGS[id].get("stats", {}):
			var real: String = s.trim_suffix("Pct") if s in ["hpPct", "atkPct", "defPct"] else s
			check(Game.stats[real] > bare[real], "  %s %.1f to %.1f" % [real, bare[real], Game.stats[real]])
	# the ones that aren't stats
	var tree: GatherNode = Game.things.filter(func(t): return t is GatherNode and t.skill == "lumberjacking")[0]
	give("")
	Game.player.gather(tree, "lumberjacking")
	var slow: float = Game.player.act.dur
	Game.player.act = {}
	give("timber")
	Game.player.gather(tree, "lumberjacking")
	check(Game.player.act.dur < slow * 0.8, "chopping takes %.2f s, not %.2f" % [Game.player.act.dur, slow])
	Game.player.act = {}
	var doubles := func(more: float) -> float:
		var n := 0
		for i in 20000: n += int(Life.harvest(1, 1, more) > 1)
		return n / 20000.0
	check(doubles.call(Devotion.perk("double:lumberjacking")) > doubles.call(0.0) + 0.08, "and comes up double more often")
	give("artisan")
	p.life.cooking = {"lv": 1, "exp": 0}
	Hero.gain_life("cooking", 20)
	Hero.gain_life("mining", 20)
	check(p.life.cooking.exp > 23 and p.life.mining.exp == 20, "crafting teaches more (%d for 20), mining doesn't" % p.life.cooking.exp)
	give("wilds")
	check(Devotion.bane("wolf") > 1.09 and Devotion.bane("goblin_tank") == 1.0 and Devotion.bane("white_tiger") > 1.0, "one oath for the wild")
	give("exorcist")
	check(Devotion.bane("wolf") == 1.0 and Devotion.bane("goblin_tank") > 1.09, "and one for everyone else")
	var hurt := func() -> float:
		Game.player.invuln = 0
		p.hp = Game.stats.hp
		Delve._missed = -9
		p.life.agility.lv = 1
		for i in 40:
			Delve.sting(0.3, Game.player.global_position + Vector3.FORWARD)
			if p.hp < Game.stats.hp: break
			Delve._missed = -9
		return Game.stats.hp - p.hp
	give("")
	var full: float = hurt.call()
	give("footing")
	var less: float = hurt.call()
	check(less < full * 0.75, "traps hurt %d, not %d" % [less, full])
	for e in Gems.order(): # the wards
		give("")
		p.life.devotion.lv = 60
		var bare_in: float = Game.player.lets_in(e)
		give(e + "_ward")
		check(is_equal_approx(Game.player.lets_in(e), bare_in * 0.5) and Devotion.through("ice" if e != "ice" else "fire") == 1.0, "half the %s gets in" % e)
	check(Devotion.BLESSINGS.poison_ward.level <= 12 and Devotion.BLESSINGS.water_ward.level <= 12, "poison and water come early enough for the Jadewood")
	give("guardian")
	Game.player.invuln = 0
	Game.player.hurt(1e7, Vector3.ZERO)
	check(Game.player.dead <= 0 and p.hp > Game.stats.hp * 0.25 and not Devotion.active("guardian"), "the Guardian takes one killing blow")
	Game.player.invuln = 0
	Game.player.hurt(1e7, Vector3.ZERO)
	check(Game.player.dead > 0, "and only one")
	await frames(240)
	give("")
	p.life.devotion.lv = 60
	var five := ["traveler", "bulwark", "arm", "poison_ward", "water_ward"]
	for id in five: Devotion.ask(id)
	check(p.blessings.size() == 5 and not Devotion.ask("heart") and not p.vigils.has("heart"), "five at once, and no sixth")
	Devotion.drop("arm")
	check(Devotion.ask("heart") and p.blessings.size() == 5, "ending one makes room")
	Devotion.tick(301)
	check(Devotion.ask("heart"), "renewing one doesn't need any")
	var n := Devotion.ask_again()
	check(n == 4 and p.blessings.size() == 5, "and one button renews the other four")
	Devotion.tick(301)
	Devotion.tick(300)
	check(p.blessings.is_empty() and Devotion.ask_again() == 5, "or brings all five back")
	n = 5
	Game.save()
	var back: Dictionary = Game.upgrade(Game.saves().filter(func(q): return q.id == p.id)[0].duplicate(true))
	check(back.blessings.size() == n and back.vigils.size() == n and back.chosen == p.chosen and back.given == p.given, "they're in the save")
	var old := back.duplicate(true)
	for k in ["blessings", "vigils", "given"]: old.erase(k)
	old.life.erase("devotion")
	old = Game.upgrade(old)
	for id in Devotion.BLESSINGS: back.blessings[id] = 100.0
	back = Game.upgrade(back)
	check(back.blessings.size() == 5, "one from before with all of them keeps five")
	check(old.life.devotion.lv == 1 and old.blessings == {} and old.given == {}, "and an older save starts at 1")

func _pages() -> void:
	print("Pages")
	var key := InputEventAction.new()
	key.action = "bless"
	key.pressed = true
	main._unhandled_input(key)
	await frames(3)
	check(main.menu.visible and main.menu.page == "life" and main.menu._trade == "devotion", "B opens your blessings")
	for s in Devotion.SORTS:
		main.menu.find_child("Sort_" + s, true, false).pressed.emit()
		await frames(2)
		check(Devotion.BLESSINGS.keys().filter(func(id): return Devotion.BLESSINGS[id].sort == s).size() == main.menu.find_children("Blessing_*", "", true, false).size(), "filters by " + s)
	main.menu.find_child("Sort_All", true, false).pressed.emit()
	Game.p.blessings = {}
	Game.p.vigils = {}
	main.menu.render()
	await frames(2)
	main.menu.find_child("Ask_candle", true, false).pressed.emit()
	await frames(2)
	check(Devotion.active("candle") and main.menu.find_child("Ask_candle", true, false).disabled, "and asking works from there")
	for b in ["wolf", "white_tiger", "xiangliu"]:
		main.menu.beast = b
		main.menu.go("bestiary")
		await frames(2)
	main.menu.close()
