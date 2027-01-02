extends "res://tests/playtest.gd"
## The second half of tier 2: skill points to level 50, mastered skills, each class's last passive, and the second row of keys.
##   godot --headless --fixed-fps 60 -- --mastery
var stage: Node3D
func _ready() -> void:
	main = get_parent()
	await frames(5)
	await _points()
	await _masters()
	await _combos()
	await _tips()
	await _odds()
	await _keys()
	end()
	print("MASTERY: %d problems" % fails)
	await _finish()

func _finished(job: String) -> void:
	stage = await _platform(job)
	Game.p.level = Jobs.DONE
	for id in Classes.of(Game.p).skills: Game.p.skills[id] = Classes.cap(id)
	Game.p.elixirs.crit = -1000.0 # no luck in any of this
	Hero.changed()
	Game.p.res = Game.stats.res
	Game.player.invuln = 1e6

func _foe(at: Vector3) -> Mob:
	var m := dummy("coyote", Vector3(0, 60.1, 0) + at)
	m.process_mode = Node.PROCESS_MODE_DISABLED
	m.facing = 0.0
	return m
func _clear() -> void:
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	var p := Game.player
	p.global_position = Vector3(0, 60.05, 0)
	p.velocity = Vector3.ZERO
	p._push = Vector3.ZERO
	p._dash_t = 0
	p.act = {}
	p.cooldowns.clear()
	p.boons.clear()
	p.reload(true)
	p._last_attack = -9.0
	Game.p.res = Game.stats.res
	await frames(3)
func _lost(m: Mob) -> float: return 1e6 - m.hp
## What one hit of 100% comes to.
func _unit(opt: Dictionary) -> float:
	var m := _foe(Vector3(0, 0, -3))
	for i in 40: Combat.strike(m, opt.merged({"mult": 1.0, "light": true}), Vector3(0, 60, 0))
	var d := _lost(m) / 40
	Game.mobs.erase(m)
	m.queue_free()
	return d

func _points() -> void:
	print("Skill points")
	for job in Jobs.ALL:
		await start(Jobs.ALL[job].from)
		quiet()
		var learn := func(): for id in Classes.of(Game.p).skills: while Game.p.sp > 0 and Game.p.skills.get(id, 0) < Classes.cap(id): Hero.learn(id)
		while Game.p.level < Jobs.AT: Hero.gain_exp(Hero.exp_need(Game.p.level))
		learn.call()
		Hero.advance(job)
		while Game.p.level < Jobs.DONE - 1: Hero.gain_exp(Hero.exp_need(Game.p.level))
		learn.call()
		var short: int = Classes.of(Game.p).skills.filter(func(id): return Game.p.skills.get(id, 0) < Classes.cap(id)).size()
		Hero.gain_exp(Hero.exp_need(Game.p.level))
		learn.call()
		var own: Array = Jobs.ALL[job].skills
		check(short == 1 and Game.p.sp == 0 and Classes.of(Game.p).skills.all(func(id): return Game.p.skills.get(id, 0) == Classes.cap(id)) and own.size() == 6 and own.filter(func(id): return Classes.SKILLS[id].has("master")).size() == 1, "%s: everything at level %d exactly, mastery included" % [Jobs.ALL[job].name, Jobs.DONE])
		for id in own:
			if not ResourceLoader.exists("res://assets/icons/%s.png" % Classes.picture(id, 6 if Classes.SKILLS[id].has("master") else 5)): check(false, "no icon for " + id)

func _masters() -> void:
	print("Mastered skills")
	for job in Jobs.ALL:
		await _finished(job)
		var id: String = Jobs.ALL[job].skills.filter(func(q): return Classes.SKILLS[q].has("master"))[0]
		var q := Classes.face(id, 6)
		var unit := _unit({"skill": id})
		var near: float = {"ballista_shot": 1.6, "windmill": 1.3, "bullet_storm": 1.2, "assassinate": 15.0, "flurry": 14.0}.get(id, 2.6)
		await _clear()
		var m := _foe(Vector3(0, 0, -near))
		var side := _foe(Vector3({"bulwark_slam": 6.5, "rampage": 4.2, "tidal_burst": 7.6, "radiant_burst": 6.5, "powder_keg": 11.0, "hawk_strike": 4.2, "bullet_storm": 15.0}.get(id, 3.0), 0, -near if id in ["radiant_burst", "hawk_strike", "powder_keg"] else -0.5))
		await frames(3)
		Game.p.binds = [id]
		Game.p.hp = 1.0
		Input.action_press("skill_1")
		await frames(250)
		Input.action_release("skill_1")
		await frames(330)
		var did := _lost(m) / unit
		var want: float = q.power * q.get("times", 1) * (1.0 + Game.stats.hawk / 200.0 if id == "hawk_strike" else 1.0) + (4.0 if id == "hawk_strike" else 0.0) # it also hunts in between
		if id in ["windmill", "ballista_shot", "bullet_storm"]: check(did > q.power * 1.9, "%s: %s for %.0f%% to one close by" % [Jobs.ALL[job].name, q.name, did * 100])
		else: check(did > want * 0.8 and did < want * (2.0 if id in ["flurry", "assassinate"] else 1.4), # a thief also gets more from behind
			 "%s: %s does %.0f%% in all, %.0f%% promised" % [Jobs.ALL[job].name, q.name, did * 100, want * 100])
		if id not in ["thousand_thrusts", "ballista_shot", "rain_of_ruin", "flurry", "windmill", "assassinate", "cinder_cyclone", "rushing_barrage"]: check(_lost(side) > 0, "    and reaches as far as it says")
		if id == "radiant_burst": check(Game.p.hp > Game.stats.hp * 0.06, "    and heals")
		stage.queue_free()

func _combos() -> void:
	print("Longer combos")
	for q in [["rogue", 7], ["brawler", 7], ["blaze_mage", 4], ["blitz_mage", 4]]:
		await _finished(q[0])
		await _clear()
		var m := _foe(Vector3(0, 0, -1.8))
		var others := [_foe(Vector3(3, 0, -4)), _foe(Vector3(-3, 0, -4))]
		var steps := Classes.combo(Game.p, Hero.weapon_type())
		check(steps.size() == q[1], "%s: %d in a row" % [Jobs.ALL[q[0]].name, steps.size()])
		var had := 0.0
		var hits := []
		hits.resize(q[1])
		hits.fill(0)
		Input.action_press("attack")
		for i in 400:
			await frames(1)
			hits[Game.player._combo] += roundi(_lost(m) - had)
			had = _lost(m)
			if hits[-1] > 0: break
		Input.action_release("attack")
		await frames(40)
		check(hits.all(func(n): return n > 0) and hits[-1] > hits[0] * 1.5, "    %s" % [hits])
		if q[0] == "blitz_mage": check(others.all(func(o): return _lost(o) > 0), "    the last one jumps to others")
		if q[0] == "rogue": check(m.wounds() > 4, "    and leaves %d wounds" % m.wounds())
		stage.queue_free()
	for q in [["spearman", 4], ["bowman", 4]]:
		await _finished(q[0])
		await _clear()
		var m := _foe(Vector3(0, 0, -5))
		await frames(10)
		await tap("jump")
		await frames(14)
		Input.action_press("attack")
		var most := 0
		var flipped := false
		var t := 0
		while t < 300 and (t < 20 or not Game.player.is_on_floor()):
			t += 1
			most = maxi(most, Game.player._flown)
			flipped = flipped or Game.player.wheel > 0
			await frames(1)
		Input.action_release("attack")
		await frames(20)
		check(most == q[1] and _lost(m) > 0, "%s: %d in the air over %.1f s, %d damage" % [Jobs.ALL[q[0]].name, most, t / 60.0, _lost(m)])
		if q[0] == "spearman": check(Combat.flat_dist(Game.player.global_position, m.global_position) < 2.6, "    and comes down on the target")
		else: check(flipped and Game.player.global_position.z > 0.6, "    and flips away")
		check(t < 180, "    it doesn't keep you up there")
		await frames(60)
		check(Game.player._flown == 0, "    landing starts it over")
		stage.queue_free()

func _tips() -> void:
	print("Tips, bullets and bombs")
	for job in ["longbowman", "gunslinger"]:
		await _finished(job)
		var kinds := []
		for i in 5:
			kinds.append(Game.player.tip())
			var m := _foe(Vector3(0, 0, -3))
			Combat.strike(m, {"mult": 1.0, "light": true}, Vector3(0, 60, 0))
			if not m.ails.has(Game.player.tip()) and not Game.player.tip() in ["dragon"]: check(false, "no mark from " + Game.player.tip())
			Game.mobs.erase(m)
			m.queue_free()
			await tap("tip")
			await frames(3)
		check(kinds == Jobs.SKILLS[Jobs.knack(Game.p, "tips")].tips and Game.player.tip() == kinds[0], "%s: Z goes through %s and back" % [Jobs.ALL[job].name, ", ".join(kinds)])
		stage.queue_free()
	await _finished("bomber")
	for kind in ["cluster", "napalm", "bugs"]:
		await _clear()
		check(Game.player.tip() == kind, kind)
		var m := _foe(Vector3(0, 0, -7) if kind != "bugs" else Vector3(4, 0, -9))
		await frames(4)
		await tap("attack")
		await frames(50)
		var first := _lost(m)
		await frames(330)
		check(_lost(m) > 0 and (kind != "napalm" or _lost(m) > first * 1.2), "    %d at once, %d in all" % [first, _lost(m)])
		await tap("tip")
	stage.queue_free()

func _odds() -> void:
	print("The rest")
	await _finished("knight")
	check(is_equal_approx(Game.player.blocks(), 0.7), "a Knight's shield takes 70%")
	stage.queue_free()
	await _finished("crossbowman")
	await _clear()
	var m := _foe(Vector3(0, 0, -5))
	await frames(3)
	var clip := Game.player.clip
	await tap("attack")
	await frames(50)
	var unit := _unit({})
	check(_lost(m) > unit * 2.3 * 1.8 and Game.player.clip == clip - 1, "two bolts for the price of one: %.0f%%" % (_lost(m) / unit * 100))
	stage.queue_free()
	await _finished("cleric")
	await _clear()
	m = _foe(Vector3(6, 0, 0))
	Game.p.binds = ["mending_light"]
	await tap("skill_1")
	await frames(40)
	check(_lost(m) > 0, "healing hurts what's hostile: %d" % _lost(m))
	stage.queue_free()
	await _finished("ninja")
	await _clear()
	await tap("heavy_attack")
	Input.action_press("move_up")
	var run := 0.0
	while Game.player.act:
		await frames(1)
		run = maxf(run, Vector2(Game.player.velocity.x, Game.player.velocity.z).length())
	Input.action_release("move_up")
	check(run > Player.RUN * (1 + Game.stats.speed / 100.0) * 0.8, "a Ninja barely slows down to throw (%.1f m/s)" % run)
	check(Jobs.ALL.ninja.mods.speed + 50 <= Game.stats.speed, "a Ninja runs 50%% faster (%d%% in all)" % Game.stats.speed)
	stage.queue_free()
	for boss in [false, true]:
		await _finished("stalker")
		await _clear()
		m = _foe(Vector3(0, 0, -2.4))
		m.state = "idle"
		if boss: m.def.boss = {}
		await frames(2)
		check(Game.player.quarry() == null, "no backstab standing up")
		Input.action_press("sneak")
		await frames(4)
		check(Game.player.quarry() == m, "but there is one from a crawl")
		await tap("heavy_attack")
		await frames(40)
		Input.action_release("sneak")
		var deep := _lost(m)
		Game.mobs.erase(m)
		await _clear()
		m = _foe(Vector3(0, 0, -2.4))
		m.state = "idle"
		if boss: m.def.boss = {}
		Game.player.ambush = Game.time + 5
		Combat.strike(m, {"mult": Classes.weapon(Game.p, "shortsword", true).mult, "light": true}, Vector3(0, 60, 0))
		check(absf(deep / _lost(m) - (2.5 if boss else 2.0)) < 0.45, "%d, against %d for a plain sneak attack" % [deep, _lost(m)])
		stage.queue_free()

func _keys() -> void:
	print("The second row of keys")
	await _finished("blitz_mage")
	check(Game.p.binds.size() == 12, "twelve keys")
	Game.p.binds.fill("")
	Hero.bind("chain_lightning", 0)
	Hero.bind("glacial_lances", 6)
	await _clear()
	await tap("hotbar")
	check(Game.p.bar == 1, "Alt shows the second row")
	await tap("skill_1")
	await frames(3)
	check(Game.player.cooldowns.has("glacial_lances") and not Game.player.cooldowns.has("chain_lightning"), "and 1 is now the other skill")
	await frames(40)
	await tap("hotbar")
	await tap("skill_1")
	await frames(3)
	check(Game.player.cooldowns.has("chain_lightning"), "Alt goes back")
	var old := Game.p.duplicate(true)
	old.binds = old.binds.slice(0, 6)
	for k in ["bar", "tip", "chosen"]: old.erase(k)
	old = Game.upgrade(old)
	check(old.binds.size() == 12 and old.bar == 0 and old.tip == 0, "an older save gets the row too")
	main.menu.open()
	main.menu.page = "skills"
	for id in Jobs.ALL.blitz_mage.skills:
		main.menu._advanced = true
		main.menu._skill_type = Classes.SKILLS[id].type
		main.menu._skill_id = id
		main.menu.render()
		await frames(2)
	Game.p.skills.tidal_burst = 5
	Game.p.sp = 1
	main.menu._skill_type = "active"
	main.menu._skill_id = "tidal_burst"
	main.menu.render()
	await frames(2)
	check(main.menu.find_child("Mastery", true, false) != null, "the Skills page shows what it becomes")
	main.menu.find_child("RankUp", true, false).pressed.emit()
	await frames(2)
	check(Game.p.skills.tidal_burst == 6 and Game.p.sp == 0 and main.menu.find_child("RankUp", true, false) == null, "and one more point masters it")
	main.menu.close()
	stage.queue_free()
