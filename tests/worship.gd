extends "res://tests/playtest.gd"
## Worship Wells, the gem pouch, coin purses and where-to-find-it tooltips.
##   godot --headless --fixed-fps 60 -- --worship
func _ready() -> void:
	main = get_parent()
	await frames(5)
	await start("fighter")
	await _wells()
	await _gods()
	_sources()
	await _pouch()
	await _purses()
	end()
	print("WORSHIP: %d problems" % fails)
	await _finish()

func _wells() -> void:
	print("Worship Wells")
	for m in Worship.SITES:
		if WorldMap.id != m: await cross(m)
		quiet()
		var s: Dictionary = Worship.SITES[m]
		var w: WorshipWell = Game.things.filter(func(t): return t is WorshipWell)[0]
		var ok := false
		for k in 12:
			var d := Combat.dir(k * TAU / 12)
			await warp(s.well[0] + d.x * 4.4, s.well[1] + d.z * 4.4)
			if world().blocked(Game.player.global_position + Vector3.UP * 0.9, 0.4): continue
			await walk(s.well[0], s.well[1], 0, 60)
			if Game.player.target == w:
				ok = true
				break
		check(ok, "%s: you can walk up to the well" % WorldMap.NAME)
		await tap("interact")
		check(main.menu.visible and main.menu.mode in ["well", "worship"], "and F leans over it")
		main.menu.find_child("Side_worship", true, false).pressed.emit()
		await frames(2)
		check(main.menu.mode == "worship", "with the gods one press away")
		main.menu.find_child("Side_well", true, false).pressed.emit()
		await frames(2)
		check(main.menu.mode == "well", "and back to the offerings")
		main.menu.close()
		check(s.banners.size() == Worship.GODS.size() * 3, "three banners for each god")
		var close := 99.0
		var stuck := []
		for i in s.banners.size():
			var a := Vector2(s.banners[i][0], s.banners[i][1])
			for j in i: close = minf(close, a.distance_to(Vector2(s.banners[j][0], s.banners[j][1])))
			for up in [1.2, 2.6, 3.9]: if world().blocked(Vector3(a.x, WorldMap.height(a.x, a.y) + up, a.y), 0.6): stuck.append(i)
			for t in Game.things: if not t is DigSpot and not t is WorshipWell and Combat.flat_dist(t.global_position, Vector3(a.x, 0, a.y)) < 1.6: stuck.append(i)
		check(close > 4.0 and stuck.is_empty(), "no two closer than %.1f m, and none in a wall or a shopkeeper %s" % [close, stuck])
	await cross("hearthlands")

func _gods() -> void:
	print("The gods")
	quiet()
	var p := Game.p
	p.coins = 100
	check(Worship.give("aurelle", 0) == 0 and p.coins == 100, "giving nothing does nothing")
	p.coins = 200000000
	var flags := world().find_children("*", "", false, false).filter(func(n): return n is GodBanner and n.god == "aurelle")
	check(flags.size() == 3 and flags.all(func(f): return f._stand == null), "no banners at first")
	main.menu.open("worship")
	await frames(3)
	WorshipPage.god = "aurelle"
	main.menu.render()
	await frames(2)
	var coin: float = Game.stats.coin
	main.menu.find_child("GiveTier", true, false).pressed.emit()
	await frames(2)
	check(Worship.tier("aurelle") == 1 and p.coins == 200000000 - Worship.cost(1) and is_equal_approx(Game.stats.coin, coin + 1), "%s buys tier 1, and +1%% coins" % Coins.text(Worship.cost(1)))
	main.menu.find_child("Give_1000", true, false).pressed.emit()
	await frames(2)
	check(Worship.fund("aurelle") == 1000, "small gifts add up")
	main.menu.close()
	var total := 0
	for n in range(1, 26): total += Worship.cost(n)
	check(total > 500000 and total < 4000000, "a god costs %s from nothing to tier 25, and the last tier %s" % [Coins.text(total), Coins.text(Worship.cost(25))])
	for want in [5, 10, 15, 20, 25]:
		while Worship.tier("aurelle") < want: Worship.give("aurelle", Worship.cost(Worship.tier("aurelle") + 1) - Worship.fund("aurelle"))
		await frames(2)
		check(flags.all(func(f): return f._grade == want / 5 and f._stand != null), "tier %d: all three banners, look %d" % [want, want / 5])
	var had: int = p.coins
	check(Worship.give("aurelle", 1000000) == 0 and p.coins == had and is_equal_approx(Game.stats.coin, coin + 25), "and there it stops: +25% and not a coin more")
	var base := Game.stats.duplicate()
	for g in Worship.GODS: if g != "aurelle": p.faith.gods[g] = {"tier": 25, "fund": 0}
	Hero.recalc()
	check(is_equal_approx(Game.stats.exp, base.exp + 10) and is_equal_approx(Game.stats.speed, base.speed + 5) and is_equal_approx(Game.stats.find, base.find + 10) and Game.stats.atk <= ceilf(base.atk * 1.05) and Game.stats.hp <= ceilf(base.hp * 1.05) and is_equal_approx(Worship.perk("gather"), 0.15), "every god at the top: +10% EXP, +5% speed, +5% attack, +5% health, +10% finds, 15% faster gathering")
	p.life.mining = {"lv": 20, "exp": 0}
	Hero.gain_life("mining", 100)
	check(p.life.mining.exp == 115, "and 15% more life skill XP")
	var odd := Worship.clean({"gods": {"aurelle": {"tier": 99, "fund": -5}, "nobody": {"tier": 3}, "vey": 7}, "donors": {"A very long name indeed": 5.0, 3: 4}})
	check(odd.gods.size() == 1 and odd.gods.aurelle.tier == 25 and odd.gods.aurelle.fund == 0 and odd.donors.size() == 1, "nonsense from outside is thrown out")
	Game.save()
	var back: Dictionary = Game.upgrade(p.duplicate(true))
	check(back.faith.gods.aurelle.tier == 25 and back.faith.donors.size() == 1, "it's all in the save")
	p.faith = Worship.clean(null)
	Hero.recalc()

func _sources() -> void:
	print("Where to find it")
	var none := []
	for id in Items.ALL: if Sources.of(id).is_empty(): none.append(id)
	check(none.is_empty(), "every one of %d items says where it comes from %s" % [Items.ALL.size(), none])
	check(Sources.lines("coyote_fang")[0].begins_with("Coyote, ") and "Hearthlands" in Sources.lines("coyote_fang")[0], "coyote fangs: %s" % Sources.lines("coyote_fang")[0])
	check("Mining 30" in Sources.lines("dragonvein_ore")[0], "dragonvein ore: %s" % Sources.lines("dragonvein_ore")[0].replace("\n", ", "))
	check(Sources.lines("health_potion").size() == 4, "long lists are cut short: %s" % [Sources.lines("health_potion")])

func _pouch() -> void:
	print("The gem pouch")
	var p := Game.p
	p.bag.clear()
	for i in Hero.BAG_SLOTS: p.bag.append({"id": "slime_gel", "n": 1, "plus": i + 1})
	for g in Gems.raw(): check(Hero.add_item(g, 3), "room for %s with a full bag" % g)
	for q in 21: Hero.add_item("cut_ruby", q + 1, q)
	check(Hero.used("gems") == 31 and Hero.count("ruby") == 3, "31 kinds and nothing in the way")
	main.menu.page = "inventory"
	main.menu.bag_tab = "gems"
	main.menu.open()
	await frames(3)
	check(main.menu.find_child("GemPouch", true, false) != null and main.menu.find_child("Supply_cut_ruby20", true, false) != null and main.menu.find_child("Supply_sapphire", true, false) != null, "sorted by kind and quality")
	main.menu.find_child("Supply_cut_ruby20", true, false).pressed.emit()
	await frames(2)
	check(main.menu._inspected == "cut_ruby" and main.menu._inspected_plus == 20, "and you can look at each")
	main.menu.close()
	p.bag.clear()

func _purses() -> void:
	print("Coin purses")
	var p := Game.p
	p.level = 10
	p.coins = 0
	Hero.recalc()
	Hero.add_item("purse_tiny", 14)
	Hero.add_item("purse_big", 3)
	main.menu.bag_tab = "consumables"
	main.menu._inspect_supply("purse_tiny")
	main.menu.open()
	await frames(3)
	main.menu.find_child("OpenAll", true, false).pressed.emit()
	await frames(2)
	check(Hero.count("purse_tiny") == 0 and Hero.count("purse_big") == 3 and p.coins >= 14 * Items.ALL.purse_tiny.purse[0] * 6 and p.coins <= 14 * Items.ALL.purse_tiny.purse[1] * 6, "14 tiny purses at once: %s" % Coins.text(p.coins))
	check(main.menu.has_node("PursePour"), "and you see it happen")
	await frames(400)
	var pp: PursePour = main.menu.get_node("PursePour")
	check(pp._t > pp._end and roundi(pp._poured) == p.coins and pp._coins.all(func(c): return c.rest), "the total and the pile agree")
	pp._hurry()
	await frames(3)
	check(not main.menu.has_node("PursePour") and main.menu.visible, "a click puts it away")
	var had: int = p.coins
	main.menu._inspect_supply("purse_big")
	main.menu.render()
	await frames(2)
	main.menu.find_child("OpenPurse", true, false).pressed.emit()
	await frames(2)
	check(Hero.count("purse_big") == 2 and p.coins > had, "one at a time still works")
	main.menu.close()
	check(not main.menu.has_node("PursePour"), "closing the bag closes that too")
