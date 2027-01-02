extends "res://tests/playtest.gd"
## Several copies of the game playing together. Run tests/party.sh, which starts one host and two guests.
## They meet through small files in the folder given with --meet=.
var folder := ""
var me := ""

func note(what: String, text := "x") -> void:
	var f := FileAccess.open(folder + "/" + what, FileAccess.WRITE)
	f.store_string(text)
	f.close()
func seen(what: String) -> bool: return FileAccess.file_exists(folder + "/" + what)
func until(fn: Callable, what: String, sec := 40.0) -> bool:
	var end_at := Time.get_ticks_msec() + int(sec * 1000)
	while not fn.call() and Time.get_ticks_msec() < end_at: await get_tree().process_frame
	check(fn.call(), "%s: %s" % [me, what])
	return fn.call()
## Everyone waits here for everyone.
func meet(what: String) -> void:
	note(what + "." + me)
	await until(func(): return ["host", "ann", "bob"].all(func(w): return seen(what + "." + w)), "all reached " + what, 60)

func _ready() -> void:
	main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--meet="): folder = a.trim_prefix("--meet=")
		if a.begins_with("--as="): me = a.trim_prefix("--as=")
	await frames(5)
	_codes()
	await start({"host": "fighter", "ann": "ranger", "bob": "magician"}[me])
	Game.p.name = me.capitalize()
	Game.p.level = {"host": 30, "ann": 1, "bob": 12}[me]
	Hero.changed()
	Game.p.hp = Game.stats.hp
	if me == "host": await _host()
	else: await _guest()
	end()
	print("PARTY %s: %s" % [me, "all good" if fails == 0 else "%d problems" % fails])
	await _finish()

func _codes() -> void:
	var c: String = Net.make_code("192.168.1.20", "81.2.69.142", Net.PORT + 3)
	check(c.length() == 19 and Net.read_code(c) == [["81.2.69.142", Net.PORT + 3], ["192.168.1.20", Net.PORT + 3]], "%s: a code holds both addresses (%s)" % [me, c])
	check(Net.read_code(" " + c.to_lower().replace("-", " ") + " ") == Net.read_code(c), "%s: spaces and small letters are fine" % me)
	check(Net.read_code(c, PackedStringArray(["192.168.1.7"]))[0][0] == "192.168.1.20", "%s: at home it tries the home address first" % me)
	var slips := 0
	for i in c.length(): if c[i] != "-" and Net.read_code(c.substr(0, i) + ("7" if c[i] != "7" else "8") + c.substr(i + 1)): slips += 1
	check(slips <= 1, "%s: a mistyped letter is caught (%d of 16 slip through)" % [me, slips])
	check(Net.read_code("100.64.0.9:25000") == [["100.64.0.9", 25000]] and Net.read_code("10.0.0.4") == [["10.0.0.4", Net.PORT]] and Net.read_code("hello").is_empty() and Net.read_code("").is_empty(), "%s: plain addresses work, nonsense doesn't" % me)

func target_mob() -> Mob:
	for m in Game.mobs: if m.id == "coyote" and m.alive() and Combat.flat_dist(m.global_position, Vector3(4, 0, 12)) < 24: return m
	return null

func _host() -> void:
	Net.host()
	check(Net.hosting() and Net.code.length() == 19, "host: a party opens")
	var port := Net._port
	for a in OS.get_cmdline_user_args(): if a.begins_with("--through="): port = int(a.trim_prefix("--through="))
	note("code", "127.0.0.1:%d" % port)
	await until(func(): return Net.crew.size() == 2 and Net.allies.values().all(func(a): return a.here), "both friends arrive")
	check(Net.crew.values().map(func(f): return f.name).has("Ann"), "host: names come across")
	await until(func(): return main.hud._party.rows.size() == 2 and main.hud._party.rows.values().all(func(r): return r.here and not r.face.is_empty()), "both portraits appear")
	await meet("together")
	await _ground()
	# a tough coyote among everyone
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	await warp(20, 12)
	Game.player.invuln = 9999
	await get_tree().create_timer(2.0).timeout
	var pet := Mob.spawn("coyote", {"x": 4, "z": 12, "r": 1, "leash": 200.0})
	pet.hp = 1e5
	pet.def = pet.def.duplicate()
	pet.def.hp = 1e5
	note("pet")
	await until(func(): return is_instance_valid(pet.foe) and pet.foe is Ally and Net.crew[pet.foe.peer].name == "Ann" and pet.fighting(), "it goes for Ann, who is nearest")
	await until(func(): return pet.hp < 1e5 - 1, "her arrows hurt it here")
	await until(func(): return seen("ann_bitten"), "it bites her", 60)
	await until(func(): return is_instance_valid(pet.foe) and pet.foe is Ally and Net.crew[pet.foe.peer].name == "Bob", "then it turns on Bob, who hit it last")
	# what you wear, how you move, and a rare find
	Hero.add_item("dye_frost")
	Hero.paint("outfit", "dye_frost")
	Settings.values.crawl_toggle = true
	Game.player.sneaking = true
	Mob.superior_rate = 1.0
	Mob.spawn("slime", {"x": 22, "z": 14, "r": 1})
	Mob.superior_rate = 0.0
	await until(func(): return Net.crew.values().any(func(c): return c.job == "cleric"), "knows a friend is a Cleric")
	Game.p.hp = 10.0
	note("hurt")
	await until(func(): return Game.p.hp > Game.stats.hp * 0.15, "and is healed by them", 20)
	await meet("dressed")
	Game.player.sneaking = false
	await until(func(): return pet.ails.has("poison") and pet.ails.has("ice"), "a friend's gems leave their mark here")
	await meet("fought")
	pet.def.hp = 40
	pet.hp = 1
	var kills: int = Game.p.best.coyote.kills
	pet.blame(Game.player)
	pet.damage(50, 0, 0, 0, 0)
	check(Game.p.best.coyote.kills == kills + 1, "host: the kill counts here")
	await meet("killed")
	var lone := Mob.spawn("giant_rat", {"x": 8, "z": 16, "r": 1})
	await get_tree().create_timer(1.0).timeout
	lone.blame(Game.player)
	lone.damage(9999, 0, 0, 0, 0)
	check(Game.p.best.giant_rat.kills == 1, "host: a rat of their own")
	await meet("lone")
	# storms and portals
	await until(func(): return WorldMap.id == "sunscar" and not main.crossing, "Ann's portal takes everyone to the desert", 60)
	await until(func(): return Net.allies.values().all(func(a): return a.here), "the others turn up too", 60)
	await meet("desert")
	Game.player.invuln = 9999
	Game.world.weather.start()
	await meet("storm")
	Game.world.weather.obey(false, Vector3.RIGHT)
	Net.tell_storm()
	await meet("calm")
	await until(func(): return Net.allies.values().any(func(a): return a.dead > 0), "Ann is seen to fall")
	await until(func(): return main.hud._party.rows.values().any(func(r): return r.fallen), "HUD marks the fallen teammate", 3)
	await until(func(): return Net.allies.values().all(func(a): return a.dead <= 0), "and to get up")
	await meet("risen")
	# a dungeon, together
	await until(func(): return WorldMap.id == "tomb" and not main.crossing, "Ann's door takes everyone into the pyramid", 60)
	Game.player.invuln = 1e9
	quiet()
	await until(func(): return Net.allies.values().all(func(a): return a.here), "the others are in here too", 60)
	Game.delve.put("rite_order", [2, 0, 3, 1])
	Game.delve.put("key_vault", true)
	await meet("delving")
	await until(func(): return Game.delve.did("lever_sun"), "a lever Ann pulls moves here", 20)
	await until(func(): return Game.delve.flags.get("camp", "") == "camp_shrine", "a fire Bob lights burns here", 20)
	check(Net.crew.values().any(func(c): return c.flair == ["golden_scarab"]), "host: Ann's sticker effect comes across")
	await meet("pulled")
	await until(func(): return Game.delve.flags.get("falls", 0) == 1, "Bob's fall is counted", 20)
	await meet("fallen")
	for m: Mob in Game.mobs.duplicate(): if m.zone.has("boss"): m.damage(999999, 0, 0, 0, 0)
	await meet("won")
	await until(func(): return WorldMap.id == "sunscar" and not main.crossing, "and out again, together", 60)
	await until(func(): return Net.allies.values().all(func(a): return a.here), "everyone", 60)
	check(Hero.count("tomb_box") >= 1, "%s: has a box from their own chest" % me)
	if main.menu.visible: main.menu.close()
	await meet("outside")
	await _nine_heads()
	await _home_together()
	await until(func(): return Net.crew.size() == 1, "Bob leaves")
	await until(func(): return main.hud._party.rows.size() == 1, "HUD removes Bob")
	main.menu.open()
	check(not get_tree().paused, "host: the menu doesn't pause the world for friends")
	main.menu.close()
	await get_tree().create_timer(2.0).timeout
	Net.stop()
	check(Net.state == Net.OFF and Net.allies.is_empty(), "host: the party closes")
	main.menu.open()
	check(get_tree().paused, "host: alone, the menu pauses again")
	main.menu.close()

## Trees, ore and dig spots are in the same places for everyone, and one person's harvest is everyone's.
func _ground() -> void:
	await get_tree().create_timer(1.5).timeout
	var lines := []
	for t in Game.things: if (t is GatherNode or t is DigSpot) and not t.key.begins_with("t"): lines.append("%s %s %.1f %.1f" % [t.key, t.kind, t.position.x, t.position.z])
	lines.sort()
	note("soil." + me, "\n".join(lines))
	await meet("mapped")
	var theirs := ["host", "ann", "bob"].map(func(w): return FileAccess.get_file_as_string(folder + "/soil." + w))
	check(lines.size() > 90 and theirs[0] == theirs[1] and theirs[0] == theirs[2], "%s: all %d nodes and dig spots are where everyone else has them" % [me, lines.size()])
	var ore: GatherNode = Game.world.patch("n14")
	var tree: GatherNode = Game.world.patch("t40")
	if me == "ann":
		ore.finish()
		tree.finish()
		Game.things.filter(func(t): return t is DigSpot)[0].finish()
	await until(func(): return not ore.ready_to_use and not tree.ready_to_use and not Game.things.filter(func(t): return t is DigSpot)[0].ready_to_use, "what Ann took is gone here too", 10)
	check(Game.world.patch("n15").ready_to_use, "%s: and nothing else is" % me)
	await meet("reaped")
	check(Game.p.bag.filter(func(b): return b.id == ore.spec.item).is_empty() == (me != "ann") or me == "ann", "%s: only Ann has the ore" % me)

func _guest() -> void:
	await until(func(): return seen("code"), "the host is up", 60)
	if me == "bob": await get_tree().create_timer(1.5).timeout
	Net.join(FileAccess.get_file_as_string(folder + "/code"))
	await until(func(): return Net.guest() and Net.crew.size() == 2 and not main.crossing, "joins, and meets both others")
	await until(func(): return Game.mobs.size() > 3 and Game.mobs.all(func(m): return m.mirrored), "sees the host's monsters (%d)" % Game.mobs.size())
	check(Net.crew[1].name == "Host" and Net.crew[1].level == 30, "%s: knows the host" % me)
	await meet("together")
	await _ground()
	Game.player.invuln = 9999
	await warp(4 if me == "ann" else 12, 20 if me == "ann" else 26)
	await until(func(): return seen("pet"), "the coyote is let out")
	if not await until(func(): return target_mob() != null, "sees it"): return
	var p := Game.player
	var kills: int = Game.p.best.coyote.kills
	var aim_at := func(): if target_mob(): Game.cam_yaw = Combat.angle_to(p.global_position, target_mob().global_position) + PI
	if me == "ann":
		var end_at := Time.get_ticks_msec() + 6000
		while Time.get_ticks_msec() < end_at:
			aim_at.call()
			await tap("attack")
		p.invuln = 0
		var hp: float = Game.p.hp
		await until(func(): return Game.p.hp < hp - 1 or p.dead > 0, "gets bitten", 40)
		print("        bitten for %d of %d" % [hp - Game.p.hp, Game.stats.hp])
		p.invuln = 9999
		note("ann_bitten")
	else:
		await until(func(): return seen("ann_bitten"), "waits for Ann", 80)
		var end_at := Time.get_ticks_msec() + 9000
		while Time.get_ticks_msec() < end_at:
			aim_at.call()
			await tap("attack")
	await until(func(): return Net.crew[1].dyes.get("outfit") == "dye_frost" and Net.allies[1].doll.who.dyes.get("outfit") == "dye_frost", "sees the host's new dye")
	await until(func(): return Net.allies[1].sneaking, "sees the host crawl")
	await until(func(): return Game.mobs.any(func(m): return m.id == "slime" and m.superior and m.def.level == 2), "sees a Superior slime as one")
	if me == "bob": # a Cleric looks after the host
		Game.p.level = 22
		Hero.advance("cleric")
		Game.p.skills.mending_light = 5
		Game.p.binds[0] = "mending_light"
		await until(func(): return seen("hurt"), "sees the host is hurt")
		await warp(20, 17)
		Game.p.res = 300.0
		await frames(5)
		await tap("skill_1")
		Game.p.skills.radiant_burst = 6 # and shows off something mastered
		Game.p.skills.holy_wrath = 5
		Game.p.binds[1] = "radiant_burst"
		await frames(50)
		await tap("skill_2")
		await frames(40)
		for i in 5:
			Weave.cast("bug", p.global_position + Vector3(3, 0, 2), 0.0, ["#b9f27c", "#3b3f4a"], {"mult": 1.0, "knock": 1.0}, {"life": 2.0})
			Weave.cast("keg", p.global_position + Vector3(-3, 0, 2), 0.0, ["#ff9a3d", "#8a5534"], {"mult": 0.1, "knock": 0.0}, {"big": 2.0, "life": 1.5, "powder": 1, "skull": 1})
			await get_tree().create_timer(1.0).timeout
	else:
		await until(func(): return Game.world.find_children("*", "", false, false).any(func(n): return n is Weave and n.ghost and n.form == "bug"), "sees a friend's bug", 60)
		await until(func(): return Game.world.find_children("*", "", false, false).any(func(n): return n is Weave and n.ghost and n.skull and n.big == 2.0), "and a mastered keg, skull and all")
	if me != "bob": await until(func(): return Net.crew.values().any(func(c): return c.job == "cleric"), "knows who's a Cleric")
	await meet("dressed")
	if me == "bob": # poison and ice in his weapon
		Game.p.equip.main.gems = [{"id": "cut_emerald", "plus": 3}, {"id": "cut_aquamarine", "plus": 3}]
		Hero.changed()
		var end_at := Time.get_ticks_msec() + 7000
		while Time.get_ticks_msec() < end_at:
			aim_at.call()
			await tap("attack")
	else:
		await until(func(): return target_mob() and target_mob().ailing("poison"), "sees it poisoned", 30)
	await meet("fought")
	await until(func(): return Game.p.best.coyote.kills > kills, "shares the kill")
	await until(func(): return get_tree().get_nodes_in_group("temporary").any(func(n): return n is Loot) or Game.p.coins > 0, "and has loot of their own")
	var xp: int = Game.p.exp + Game.p.level * 100000
	await meet("killed")
	await until(func(): return Game.p.exp + Game.p.level * 100000 > xp, "gets EXP for the host's rat")
	check(Game.p.best.giant_rat.kills == 0, "%s: but no mastery, having never touched it" % me)
	await meet("lone")
	if me == "ann":
		var out := Portal.exit("sunscar", load(WorldMap.MAPS.sunscar).get_script_constant_map().PORTALS[0].id)
		Game.travel.emit("sunscar", out[0], out[1])
	await until(func(): return WorldMap.id == "sunscar" and not main.crossing, "arrives in the desert", 60)
	await warp(-44, -26) # nothing lives near enough to the gate to be sent
	await until(func(): return Net.allies.values().all(func(a): return a.here) and Game.mobs.size() > 0, "with friends and monsters", 30)
	print("        friends here: %s, monsters: %d" % [Net.allies.values().map(func(a): return a.here), Game.mobs.size()])
	await get_tree().create_timer(2.0).timeout
	check(Net.allies.values().all(func(a): return a._since < 0.6) and Game.mobs.all(func(m): return m._heard < 0.6) and Game.mobs.size() > 3, "%s: updates still flow after loading a map" % me)
	await meet("desert")
	p.invuln = 9999
	await until(func(): return Game.world.weather.blowing, "the storm reaches everyone")
	await meet("storm")
	await until(func(): return not Game.world.weather.blowing, "and blows out for everyone")
	await meet("calm")
	if me == "ann":
		p.invuln = 0
		p.hurt(1e6, Vector3.ZERO)
		check(p.dead > 0, "ann: falls")
		await until(func(): return p.dead <= 0, "gets up", 10)
		check(WorldMap.id == "sunscar", "ann: on the same map as everyone, though her waystone is elsewhere")
		p.invuln = 9999
	else: await until(func(): return Net.allies.values().any(func(a): return a.dead > 0), "sees Ann fall")
	await meet("risen")
	await _company(me)
	if me == "ann":
		Game.p.stickers = {"golden_scarab": 1}
		Game.p.pack = [{"id": "golden_scarab", "at": Vector3.ZERO, "n": Vector3.BACK, "turn": 0.0, "size": 0.6}]
		Stickers.toggle("golden_scarab")
		Game.door_opened.emit("tomb")
		main.menu.find_child("Tier3", true, false).pressed.emit()
		main.menu.find_child("EnterDungeon", true, false).pressed.emit()
	await until(func(): return WorldMap.id == "tomb" and not main.crossing, "goes into the pyramid with the party", 60)
	p.invuln = 1e9
	await until(func(): return Net.allies.values().all(func(a): return a.here) and Game.mobs.size() > 0, "with friends and monsters", 30)
	await meet("delving")
	await until(func(): return Game.delve.did("key_vault") and Game.delve.flags.get("rite_order", []) == [2, 0, 3, 1] and gadget("g_vault").open, "sees the gate the host opened")
	if me == "ann": await use("lever_sun")
	else:
		await warp(4.4, -53.4)
		await frames(6)
		await tap("interact")
	await until(func(): return Game.delve.did("lever_sun") and gadget("g_sun").open, "sees the sun disc turn")
	await until(func(): return Game.delve.flags.get("camp", "") == "camp_shrine", "sees the fire lit")
	await warp(40, -36)
	await until(func(): return Game.mobs.any(func(m): return m.def.name == "Sergeant Amon"), "knows the sergeant by name", 20)
	await meet("pulled")
	if me == "bob":
		p.invuln = 0
		p.hurt(1e7, Vector3.ZERO)
		await until(func(): return p.dead <= 0, "wakes up", 10)
		check(Combat.flat_dist(p.global_position, Vector3(4.4, 0, -55)) < 3, "bob: by the fire he lit")
		p.invuln = 1e9
	await meet("fallen")
	await warp(104, -92)
	await until(func(): return Game.delve.did("done"), "hears the Warlord fall")
	check(WorldMap.tier == 3 and Game.mobs.all(func(m): return m.def.level >= 16), "%s: at the tier Ann picked" % me)
	await until(func(): return Game.things.any(func(t): return t is Hoard and t.ready_to_use), "and gets a hoard of their own", 20)
	if me == "bob": # the others leave theirs, and it comes along anyway
		Game.things.filter(func(t): return t is Hoard)[0].interact()
		await until(func(): return main.menu.mode == "haul", "bob: sees what was in it")
		main.menu.close()
	check(Game.p.delves.tomb.clears == 1, "%s: the clear counts" % me)
	await meet("won")
	if me == "ann":
		var way := WorldMap.door("tomb")
		Game.travel.emit(way.map, WorldMap.doorstep("tomb"), way.turn)
	await until(func(): return WorldMap.id == "sunscar" and not main.crossing, "back outside", 60)
	await until(func(): return Net.allies.values().all(func(a): return a.here), "with everyone", 60)
	check(Hero.count("tomb_box") >= 1, "%s: has a box from their own chest" % me)
	if main.menu.visible: main.menu.close()
	await meet("outside")
	await _nine_heads()
	await _home_together()
	if me == "bob":
		await get_tree().create_timer(1.0).timeout
		Net.stop()
		check(Net.crew.is_empty(), "bob: leaves")
	else: await until(func(): return Net.state == Net.OFF, "is let go when the host closes")
	await frames(5)
	check(Game.mobs.is_empty() and not House.built("foundation") and Game.world.home.find_children("*", "StaticBody3D", true, false).filter(func(b): return b.get_child_count() > 0 and not b.is_queued_for_deletion()).is_empty(), "%s: sees their own empty plot again (%d)" % [me, Game.mobs.size()])

func both(what: String) -> void:
	note("co_" + what + "." + me)
	await until(func(): return ["ann", "bob"].all(func(w): return seen("co_" + what + "." + w)), "both reached " + what, 60)

## Ann and Bob look each other over, hi-five, and trade.
func _company(me: String) -> void:
	await warp(-100 if me == "ann" else -101.5, 12)
	await both("together")
	if me in ["ann", "bob"]:
		var them := "bob" if me == "ann" else "ann"
		var id: int = Net.crew.keys().filter(func(k): return Net.crew[k].name.to_lower() == them)[0]
		await until(func(): return Combat.flat_dist(Net.allies[id].global_position, Game.player.global_position) < 2.4, "%s: stands by %s" % [me, them])
		await frames(6)
		check(Game.player.target == Net.allies[id], "%s: can press F on %s" % [me, them])
		Friends.look(id)
		await until(func(): return Friends.seen.has(id), "%s: sees %s's gear" % [me, them])
		check(Friends.seen[id].gear.has("main") and Friends.seen[id].stats.hp > 50, "%s: and their stats" % me)
		if me == "ann": Friends.ask(id, "five")
		else:
			await until(func(): return Friends.wants(id) == "five", "bob: is offered a hi-five")
			Net.allies[id].interact()
		await until(func(): return Game.player.act.get("type") == "emote", "%s: hi-fives" % me)
		await until(func(): return Game.player.act.get("type") != "emote", "and is done")
		# a trade: a socketed vest and 500 coins for ten logs
		Game.p.coins = 1000
		if me == "ann": Hero.add_item("sunsilk_chest", 1, 0, [{"id": "cut_ruby", "plus": 2}])
		else: Hero.add_item("oak_log", 30)
		await both("stocked")
		if me == "ann": Friends.ask(id, "trade")
		else:
			await until(func(): return Friends.wants(id) == "trade", "bob: is asked to trade")
			Friends.ask(id, "trade")
		await until(func(): return not Friends.trade.is_empty() and main.menu.mode == "trade", "%s: at the table" % me)
		if me == "ann":
			Friends.put(Hero.find({"id": "sunsilk_chest", "gems": [{"id": "cut_ruby", "plus": 2}]}), 1)
			Friends.put_coins(500)
		else: Friends.put(Hero.find({"id": "oak_log"}), 20)
		await until(func(): return Friends.trade.theirs.items.size() == 1, "%s: sees the offer" % me)
		await both("offered")
		if me == "ann": Friends.accept()
		else:
			await until(func(): return Friends.trade.their_ok == 1, "bob: sees Ann accept")
			Friends.put({"id": "oak_log"}, -10) # a switch at the last moment
		await until(func(): return Friends.trade.ok == 0 and Friends.trade.their_ok == 0, "%s: a change takes back the yes" % me)
		await both("switched")
		Friends.accept()
		await until(func(): return Friends.trade.stage == 2, "%s: gets a last look" % me)
		Friends.accept()
		await until(func(): return Friends.trade.is_empty(), "%s: the trade goes through" % me)
		if me == "ann": check(Hero.count("oak_log") == 10 and Hero.count("sunsilk_chest") == 0 and Game.p.coins == 500, "ann: ten logs, and the vest is gone")
		else: check(Hero.find({"id": "sunsilk_chest", "gems": [{"id": "cut_ruby", "plus": 2}]}) != null and Hero.count("oak_log") == 20 and Game.p.coins == 1500, "bob: a vest with its ruby, and 500 coins")
		if me == "bob": Friends.follow(id)
	await both("traded")
	if me == "ann":
		await warp(-112, 12)
		await both("off")
		await both("followed")
	else:
		await both("off")
		if me == "bob":
			await until(func(): return Net.allies.values().any(func(a): return a.who.name.to_lower() == "ann" and Combat.flat_dist(a.global_position, Game.player.global_position) < 3.2), "bob: follows Ann", 20)
			Friends.following = 0
		await both("followed")

## The host's house, which friends can add to, and something that gets up among the trees.
func _home_together() -> void:
	if me == "host":
		Game.p.title = "level_20"
		Game.p.deeds.level_20 = 1
		Game.p.stickers.hot_stuff = 1
		Game.p.pack.append({"id": "hot_stuff", "at": Vector3.ZERO, "n": Vector3.BACK, "turn": 0.0, "size": 0.6})
		Stickers.toggle("hot_stuff")
		var out := Portal.exit("homestead", "greengate")
		Game.travel.emit("homestead", out[0], out[1])
	await until(func(): return WorldMap.id == "homestead" and not main.crossing and Game.world.home != null, "goes to the host's homestead", 60)
	Game.player.invuln = 1e9
	await until(func(): return Net.allies.values().all(func(a): return a.here), "with everyone", 60)
	await meet("homestead")
	if me != "host": check(Net.crew[1].title == "Hero" and Net.crew[1].tag == "hot_stuff", "%s: sees the host's title and nametag" % me)
	check(not House.built("foundation"), "%s: an empty plot" % me)
	Game.p.coins = 400
	Game.p.bag = Game.p.bag.filter(func(b): return b.id != "fieldstone")
	Hero.add_item("fieldstone", 40)
	await meet("carrying")
	if me == "ann": check(House.contribute("part:foundation"), "ann: hands in all she has")
	await until(func(): return House.given("part:foundation").get("fieldstone", 0) == 40, "sees Ann's stone on the pile", 20)
	await meet("gave")
	if me == "bob":
		check(House.contribute("part:foundation"), "bob: hands in the rest")
	await until(func(): return House.built("foundation"), "Bob's finishes it", 20)
	await get_tree().create_timer(0.5).timeout
	check(Game.world.home.find_children("*", "StaticBody3D", true, false).size() > 0 and Hero.count("fieldstone") == {"host": 40, "ann": 0, "bob": 20}[me] and Game.p.coins >= {"host": 400, "ann": 0, "bob": 300}[me], "%s: it stands here, and nobody gave more than it took" % me)
	check(Game.p.house.parts.has("foundation") == (me == "host"), "%s: it's the host's house" % me)
	await meet("founded")
	# a node comes back Superior for everyone
	var node: GatherNode = Game.world.patch("n3")
	if me == "host":
		Net.took("n3", 1.0, Game.player.global_position, true)
		node.use_up(1.0, Game.player.global_position, true)
	await until(func(): return node.ready_to_use and node.rich, "the same tree grows back Superior", 12)
	# something gets up, Ann works it, and everyone shares
	await meet("rich")
	await warp({"host": 2.0, "ann": 4.5, "bob": -1.0}[me], -62.0)
	await meet("gathered")
	if me == "bob": Net.rouse("redmaple", Vector3(2, WorldMap.height(2, -66), -66))
	await until(func(): return Game.mobs.any(func(m): return m.def.name == "Redmaple Treant"), "a treant gets up", 15)
	var g: Mob = Game.mobs.filter(func(m): return m.def.name == "Redmaple Treant")[0]
	Game.p.life.lumberjacking.lv = 10
	await meet("awake")
	if me == "host":
		g.process_mode = Node.PROCESS_MODE_INHERIT
		g.blame(Game.player)
		g.damage(1e6, 0, 0, 0, 0)
	await until(func(): return Game.things.any(func(t): return t is Husk), "it goes down, and can be worked", 12)
	if me == "ann":
		var h: Husk = Game.things.filter(func(t): return t is Husk)[0]
		h.finish()
	await until(func(): return is_instance_valid(g) and g.state != "spent" and g.layers() == 2, "Ann takes a layer off it", 15)
	await meet("carved")
	if me == "host":
		for i in 2:
			g.damage(1e6, 0, 0, 0, 0)
			if i == 0:
				await frames(10)
				g.carved()
				await frames(10)
	var lv: int = Game.p.life.lumberjacking.exp + Game.p.life.lumberjacking.lv * 100000
	await until(func(): return Game.p.life.lumberjacking.exp + Game.p.life.lumberjacking.lv * 100000 >= lv and get_tree().get_nodes_in_group("temporary").any(func(n): return n is Loot and n.item == "maple_log") or Hero.count("maple_log") > 0, "and everyone gets a share of the maple", 15)
	await meet("felled")
	await _gods_together()
	await _up_together()

## The host's gods. Ann gives, and everyone is better off.
func _gods_together() -> void:
	var speed: float = Game.stats.speed
	check(Worship.tier("sorrel") == 0, "%s: nobody has given anything yet" % me)
	Game.p.coins = 50000
	await meet("purses")
	if me == "ann": check(Worship.give("sorrel", 45000) == 45000 and Game.p.coins == 5000, "ann: gives to the god of the road")
	await until(func(): return Worship.tier("sorrel") >= 2 and is_equal_approx(Game.stats.speed, speed + 0.2 * Worship.tier("sorrel")), "everyone walks a little faster", 15)
	await get_tree().create_timer(0.5).timeout
	check(Worship.now().donors.size() == 1 and Worship.now().donors.values()[0] == 45000, "%s: and Ann's name is on the list" % me)
	check(Game.p.faith.gods.has("sorrel") == (me == "host"), "%s: they're the host's gods" % me)
	await meet("prayed")

## The top of the Ladder Tree, where three of them share a fire.
func _up_together() -> void:
	if me == "host": Game.travel.emit("canopy", WorldMap.info("canopy").START, WorldMap.info("canopy").FACE)
	await until(func(): return WorldMap.id == "canopy" and not main.crossing, "goes to the Ladder Tree", 60)
	await until(func(): return Net.allies.values().all(func(a): return a.here), "with everyone", 60)
	await meet("roots")
	var logs := Game.things.filter(func(t): return t is Treetop.Seat)
	var mine: Thing = logs[{"host": 0, "ann": 2, "bob": 4}[me]]
	Game.player.global_position = mine.position + Vector3.UP * 0.3
	Game.player.reset_physics_interpolation()
	await frames(20)
	mine.interact()
	await until(func(): return Game.p.buffs.has("canopy_rest"), "sits down and warms up", 12)
	await until(func(): return Net.allies.values().all(func(a): return logs.any(func(l): return Combat.flat_dist(l.position, a.global_position) < 0.5) and a.doll.anim == "jump"), "and sees the others sitting", 12)
	await meet("sat")
	if me == "host":
		var out := Portal.exit("homestead", "greengate")
		Game.travel.emit("homestead", out[0], out[1])
	await until(func(): return WorldMap.id == "homestead" and not main.crossing and Game.world.home != null, "and back to the homestead", 60)
	await until(func(): return Net.allies.values().all(func(a): return a.here), "all of them", 60)
	await meet("back")

## Xiangliu, seen from three rafts at once. Only the host runs it: the others see heads, necks and water.
func _nine_heads() -> void:
	if me == "host": Game.travel.emit("jianmu:2", WorldMap.info("jianmu").START, WorldMap.info("jianmu").FACE)
	await until(func(): return WorldMap.id == "jianmu" and not main.crossing, "goes up the Jianmu", 60)
	Game.player.invuln = 1e9
	await until(func(): return Net.allies.values().all(func(a): return a.here), "with everyone", 60)
	await meet("jianmu")
	var raft: Array = WorldMap.land.RAFTS[{"host": 8, "ann": 0, "bob": 7}[me]]
	Game.player.global_position = Vector3(raft[0], 36.4, raft[1])
	Game.player.reset_physics_interpolation()
	var heads := func() -> Array: return Game.mobs.filter(func(m): return m.def.has("part") and m.alive())
	await until(func(): return heads.call().size() == 9 and Game.mobs.any(func(m): return m.id == "xiangliu"), "nine heads and a body", 20)
	await until(func(): return heads.call().any(func(m): return m.state in ["windup", "strike"]), "one of them strikes", 20)
	check(Game.world.get_children().any(func(n): return n is Jianmu and n._necks.visible_instance_count > 100), "%s: on the end of a neck" % me)
	check(Game.player.global_position.y > 35.5, "%s: still on the raft" % me)
	await meet("heads")
	if me == "ann": heads.call()[0].damage(1e7, 0, 0, 0, 0)
	await until(func(): return heads.call().size() == 8, "Ann takes one off", 15)
	await meet("severed")
	if me == "bob": heads.call()[0].damage(50.0, 0, 0, 0, 0)
	await get_tree().create_timer(1.0).timeout
	if me == "host": for m in heads.call():
		m.blame(Game.player)
		m.damage(1e7, 0, 0, 0, 0)
	await until(func(): return heads.call().is_empty() and Game.delve.did("done"), "and the rest come off", 20)
	await until(func(): return Game.p.best.get("xiangliu", {}).get("kills", 0) == 1, "it counts for everyone", 15)
	print("        %s: %s, bag %s" % [me, Game.p.best.get("xiangliu"), Hero.count("serpent_scale")])
	await meet("quiet")
	# the bones are everyone's own, and so are blessings
	await until(func(): return Hero.count("sacred_bones") + get_tree().get_nodes_in_group("temporary").filter(func(n): return n is Loot and n.item == "sacred_bones").size() > 0, "%s: gets their own sacred bones" % me, 10)
	if me == "ann":
		check(Devotion.ask("traveler") and Game.stats.speed >= 6, "ann: is blessed")
	await meet("blessed")
	if me != "ann": check(not Devotion.active("traveler"), "%s: and only Ann is" % me)
