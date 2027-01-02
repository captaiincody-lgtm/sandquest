extends "res://tests/playtest.gd"
## Every item has a tab, plain text, glowing plates in the pyramid, loot that comes to you, colors, hidden armor, the smaller money and foraging.
##     godot --headless --fixed-fps 60 -- --upkeep
func _ready() -> void:
	main = get_parent()
	await frames(5)
	await start("fighter")
	var p := Game.p
	print("Bag")
	for id in Items.ALL: check(Items.TABS.has(Items.ALL[id].tab), id + " has a tab") if not Items.TABS.has(Items.ALL[id].tab) else null
	for k in Life.NODES:
		for f in ["item", "rare"]:
			var id: String = Life.NODES[k].get(f, "")
			if id and not Items.ALL[id].has("element"): check(Items.ALL[id].tab == "materials", "%s goes under Materials, %s" % [Items.ALL[id].name, Items.shelf(id)])
	check(Items.shelf("lake_trout") == "Fish" and Items.shelf("moon_koi") == "Fish" and Items.shelf("fiber") == "Plants" and Items.shelf("oak_log_plank") == "Boards and parts" and Items.shelf("beast_bones") == "Bones", "each on its own shelf")
	p.bag = []
	for id in Items.ALL: if Items.ALL[id].tab == "materials": for plus in 3: Hero.add_item(id, 2, plus)
	check(Hero.used("materials") > Hero.BAG_SLOTS and not Hero.full("lake_trout"), "%d kinds of them, and always room for more" % Hero.used("materials"))
	main.menu.bag_tab = "materials"
	main.menu.open("menu")
	main.menu.go("inventory")
	await frames(3)
	check(main.menu.find_child("Supply_lake_trout", true, false) != null, "the fish are there to see")
	main.menu.close()
	p.bag = []
	# a fish, all the way from the water to the bag
	var water: GatherNode = Game.things.filter(func(t): return t is GatherNode and t.kind == "fishing")[0]
	water.reward()
	await frames(90)
	check(Hero.count("lake_trout") + Hero.count("moon_trout") > 0, "a catch lands in the bag")
	print("Text")
	for id in Monsters.ALL: check(not Monsters.ALL[id].has("desc") and not Monsters.ALL[id].get("boss", {}).has("title") and not "," in Monsters.ALL[id].name, "%s is only a name" % Monsters.ALL[id].name)
	for id in Items.ALL:
		var d: Dictionary = Items.ALL[id]
		if d.tab in ["materials", "valuables", "consumables"] and Items.describe(id) == "": check(false, id + " says what it's for")
	print("Money")
	check(Gems.PRICE == [100, 5000, 50000] and Monsters.ALL.slime.coins[1] < 10, "sockets, slimes")
	var old := p.duplicate(true)
	old.erase("minted")
	old.coins = 1000000
	old.tithed = 50000
	old.house.fund = {"part:walls": {"coins": 1000, "oak_log_plank": 4}}
	old.faith = {"gods": {"aurelle": {"tier": 2, "fund": 1000}}, "donors": {"Cody": 9000}}
	var now: Dictionary = Game.upgrade(old)
	check(now.coins == 100000 and now.tithed == 5000 and now.house.fund["part:walls"] == {"coins": 100, "oak_log_plank": 4} and now.faith.gods.aurelle == {"tier": 2, "fund": 100} and now.faith.donors.Cody == 900, "an old save's money shrinks with the prices")
	check(Game.upgrade(now).coins == 100000, "only once")
	for w in Keeper.WHO: for s in Keeper.WHO[w].stock: if s[1] <= Items.sell_price({"id": s[0]}): check(false, s[0] + " could be bought and sold back")
	print("Colors")
	var seen := {}
	for m in Game.mobs: if m.id == "slime": seen[m.def.name] = m
	check(seen.size() == 6, "slimes of %s" % [seen.keys()])
	for n in seen: check(seen[n].element() == seen[n].shade.hits and seen[n].takes(seen[n].shade.weak[0]) == Monsters.WEAK and seen[n].takes(seen[n].shade.hits) == Monsters.STRONG, "%s: %s, weak to %s" % [n, seen[n].shade.hits, seen[n].shade.weak])
	var one: Mob = seen["Blue Slime"] if seen.has("Blue Slime") else seen.values()[0]
	one.dress(true)
	check(one.def.name == "Superior Blue Slime" and one.def.level == 2, "and a Superior one keeps its color's name")
	one.dress(false)
	for id in Monsters.SHADES: check(Monsters.ALL.has(id) and Monsters.SHADES[id].size() > 1, "%s comes in %d colors" % [id, Monsters.SHADES[id].size()])
	print("Hidden armor")
	p.equip.head = {"id": "iron_helm", "plus": 0}
	p.equip.chest = {"id": "iron_cuirass", "plus": 0}
	Hero.changed()
	var def: float = Game.stats.def
	var shown := Doll.layers(p, false, "base")
	Hero.conceal(["head"], true)
	check(Doll.layers(p, false, "base") != shown and not Doll.layers(p, false, "base").any(func(l): return "iron_helm" in l) and Doll.layers(p, false, "base").any(func(l): return "iron_cuirass" in l), "the helm goes and the cuirass stays")
	check(Game.stats.def == def, "and it still protects you")
	check(Net._clean(Net.card()).hidden == ["head"] and Net._clean({"hidden": ["moat", 3]}).hidden == [], "friends see it that way too")
	Hero.conceal(Items.HIDES, false)
	check(Doll.layers(p, false, "base") == shown, "and back")
	print("Foraging")
	var here := {}
	var garden := WorldMap.region("garden")
	for t in Game.things: if t is GatherNode and t.skill == "foraging" and Vector2(t.position.x - garden.x, t.position.z - garden.z).length() < garden.r: here[t.kind] = here.get(t.kind, 0) + 1
	check(here.size() == 4 and here.values().reduce(func(a, b): return a + b, 0) >= 26, "the Wild Garden grows %s" % here)
	print("The pyramid")
	await cross("course")
	Game.player.invuln = 1e9
	await frames(10)
	var plates := Game.delve.gadgets.filter(func(g): return g is Climbing.Sunplate)
	check(plates.size() == 4, "four glowing plates")
	for g in plates:
		for side in 4: # from anywhere near it on the floor
			var q := Vector2(g.position.x, g.position.z) + Vector2.from_angle(side * PI / 2) * 2.4
			if absf(WorldMap.height(q.x, q.y) - g.position.y) > 0.4: continue
			await warp(q.x, q.y)
			for n in 20: # let go the moment it throws you
				if g._up >= 0: break
				await walk(g.position.x, g.position.z, 0, 4)
			await frames(100)
			check(Game.player.is_on_floor() and Game.player.global_position.distance_to(g._to) < 0.7, "up from %s (%s)" % [q.round(), Game.player.global_position.round()])
	for g in Game.delve.gadgets: # the pillars are solid all the way down
		if not g is Climbing.Stone: continue
		var foot := WorldMap.height(g.position.x, g.position.z)
		if g.spec.y - foot < 2.5: continue
		var hit := world().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(g.position.x + 2.2, (foot + g.spec.y) / 2, g.position.z), Vector3(g.position.x, (foot + g.spec.y) / 2, g.position.z)))
		if hit.is_empty(): check(false, "the pillar at %s is hollow" % g.position)
	print("Loot")
	await cross("warren")
	quiet()
	Game.player.invuln = 1e9
	var start := Game.player.global_position
	var had: int = p.coins
	Loot.drop_coins(50, Vector3(0, 8, -24))
	Loot.drop("bear_claw", 2, Vector3(-62, 8, 46))
	await frames(60 * 70)
	check(Hero.count("bear_claw") == 0 and Game.world.get_children().any(func(l): return l is Loot and l.item == "bear_claw"), "what you walked past is still there over a minute later")
	Game.delve.put("done", {"time": 1.0, "falls": 0, "slain": 0, "total": 0})
	await frames(60 * 8)
	check(Hero.count("bear_claw") == 2 and p.coins == had + 50 and Game.player.global_position.distance_to(start) < 3, "and when the boss falls it all comes to you")
	print("UPKEEP: %d problems" % fails)
	get_tree().quit()
