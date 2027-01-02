extends "res://tests/party.gd"
## A full party of eight, and one more who doesn't fit. Run tests/crowd.sh.
func _ready() -> void:
	main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--meet="): folder = a.trim_prefix("--meet=")
		if a.begins_with("--as="): me = a.trim_prefix("--as=")
	var n := int(me)
	await frames(5)
	await start(Classes.ALL.keys()[n % 5])
	Game.p.name = "P" + me
	Game.p.level = 5 + n * 3
	Game.p.skills[Hero.party_skill(Game.p.cls)] = n + 1
	Hero.changed()
	if n == 0: await _hold()
	elif n == 8: await _ninth()
	else: await _one()
	end()
	print("CROWD %s: %s" % [me, "all good" if fails == 0 else "%d problems" % fails])
	await _finish()
func all(what: String) -> void:
	note(what + "." + me)
	await until(func(): return range(8).all(func(w): return seen("%s.%d" % [what, w])), "all reached " + what, 90)
func _hold() -> void:
	Net.host()
	note("code", "127.0.0.1:%d" % Net._port)
	await until(func(): return Net.crew.size() == 7 and Net.allies.values().all(func(a): return a.here), "seven friends arrive", 90)
	note("full")
	await all("in")
	check(Hero.auras().size() == 5 and Hero.auras()[Hero.party_skill("fighter")] == 6, "host: five party skills, the best of each (%s)" % Hero.auras())
	await until(func(): return seen("turned_away"), "the ninth is turned away")
	await all("counted")
	Game.player.invuln = 1e9
	Net.ask_travel("warren:2", WorldMap.info("warren").START, PI)
	await until(func(): return WorldMap.id == "warren" and not main.crossing, "into the Warren", 60)
	await until(func(): return Net.allies.values().all(func(a): return a.here), "with everyone", 60)
	var line: ENetConnection = multiplayer.multiplayer_peer.host
	line.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA)
	await get_tree().create_timer(5.0).timeout
	var rate := line.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA) / 5.0 / 1024.0
	check(rate < 500, "host: sends %d KB a second to seven friends" % rate)
	await all("down")
	await all("done")
	Net.stop()
func _one() -> void:
	await until(func(): return seen("code"), "the host is up", 60)
	await get_tree().create_timer(0.6 * int(me)).timeout
	Net.join(FileAccess.get_file_as_string(folder + "/code"))
	await until(func(): return Net.guest() and Net.crew.size() == 7 and not main.crossing, "joins, and meets seven others", 90)
	await all("in")
	check(Net.allies.values().all(func(a): return a.here), "%s: sees them all" % me)
	await all("counted")
	Game.player.invuln = 1e9
	await until(func(): return WorldMap.id == "warren" and not main.crossing, "goes along", 60)
	await until(func(): return Game.mobs.size() > 5 and Net.allies.values().all(func(a): return a.here), "with everyone", 60)
	await get_tree().create_timer(5.0).timeout
	check(Net.allies.values().all(func(a): return a._since < 0.8), "%s: updates keep coming" % me)
	await all("down")
	await all("done")
func _ninth() -> void:
	await until(func(): return seen("full"), "the party fills up", 120)
	Net.join(FileAccess.get_file_as_string(folder + "/code"))
	await until(func(): return Net.state == Net.OFF, "gets an answer")
	check("full" in Net.note, "the ninth: %s" % Net.note)
	note("turned_away")
