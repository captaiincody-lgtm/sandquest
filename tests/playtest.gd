extends Node
## Plays the game by itself and reports anything broken. From the project folder:
##   godot --headless --fixed-fps 60 -- --playtest
## Add --quick for movement, collision, chases and grass, or --desert for the second map.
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
	Mob.superior_rate = 0.0 # they have a check of their own
	if Game.playing: end()
	await frames(2)
	while main.crossing or WorldMap.id != "hearthlands": await frames(1)
	main.play(Game.new_character(cls))
	Game.p.asked = true # so the quest doesn't open over a test at level 20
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
	if "--synergies" in OS.get_cmdline_user_args():
		await _synergies()
		end()
		print("SYNERGIES: %d problems" % fails)
		await _finish()
		return
	if "--elements" in OS.get_cmdline_user_args():
		await _elements()
		_check_marks()
		end()
		print("ELEMENTS: %d problems" % fails)
		await _finish()
		return
	if "--stalls" in OS.get_cmdline_user_args():
		await _stalls()
		await cross("sunscar")
		quiet()
		await _check_counters()
		await cross("hearthlands")
		end()
		print("STALLS: %d problems" % fails)
		await _finish()
		return
	if "--water" in OS.get_cmdline_user_args():
		await veteran("ranger")
		await cross("sunscar")
		world().weather.process_mode = Node.PROCESS_MODE_DISABLED
		quiet()
		await _water()
		end()
		print("WATER: %d problems" % fails)
		await _finish()
		return
	if "--combat" in OS.get_cmdline_user_args():
		await _classes()
		end()
		print("COMBAT: %d problems" % fails)
		await _finish()
		return
	for a in OS.get_cmdline_user_args(): if a == "--quick":
		for f in [_combos, _advancement, _jobs, _job_tricks, _gems, _elements, _synergies, _sneaking, _arms, _cooking_games, _potions, _treasure, _superior, _alpha, _stalls, _dyes, _moves, _aiming, _trees, _cooking, _no_falling_out, _solid, _chases, _grass, _falling]: await f.call()
		end()
		print("PLAYTEST: %s" % ("all good" if fails == 0 else "%d problems" % fails))
		await _finish()
		return
	for a in OS.get_cmdline_user_args(): if a == "--desert":
		await _to_the_desert()
		await _desert_sights()
		await _pyramid()
		await _warlord()
		await _desert_tricks()
		await _coming_and_going()
		end()
		print("PLAYTEST: %s" % ("all good" if fails == 0 else "%d problems" % fails))
		await _finish()
		return
	await _roads()
	await _climbs()
	await _classes()
	await _moves()
	await _aiming()
	await _trees()
	await _cooking()
	await _solid()
	await _chases()
	await _grass()
	await _falling()
	await _no_falling_out()
	for f in [_combos, _advancement, _jobs, _job_tricks, _gems, _elements, _synergies, _sneaking, _arms, _cooking_games, _potions, _treasure, _superior, _alpha, _stalls, _dyes]: await f.call()
	await _fights()
	await _cave()
	await _gathering()
	await _digging()
	await _gear_and_shop()
	await _saving()
	await _to_the_desert()
	await _desert_sights()
	await _pyramid()
	await _warlord()
	await _desert_tricks()
	await _coming_and_going()
	end()
	print("PLAYTEST: %s" % ("all good" if fails == 0 else "%d problems" % fails))
	await _finish()

func _finish() -> void:
	# Let the pending title transition and audio mixer release their resources.
	await frames(8)
	Sfx._music.stop()
	for sound in Sfx._pool: sound.stop()
	await get_tree().create_timer(.5).timeout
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
	check(Game.player.swimming and Game.player.global_position.y > -2.5, "you swim in deep water (y %.1f)" % Game.player.global_position.y)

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
		for w in ["gloves"] if cls == "pirate" else Classes.ALL[cls].weapons: # a pirate fights with both at once
			await start(cls)
			if Hero.weapon_type() != w: Hero.swap()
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
				Game.cam_yaw = 0.0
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
	if level >= 10: gear = gear + [Items.hoard_weapon(cls, Hero.weapon_type())]
	if not WorldMap.SPAWNS.any(func(q): return q.mob == id): await cross("sunscar")
	Game.p.level = level
	for g in gear: Hero.add_item(g); Hero.equip({"id": g, "plus": 0})
	Hero.recalc()
	Game.p.hp = Game.stats.hp
	var roll_t := 0
	var drink := "greater_potion" if level >= 10 else "health_potion"
	if careful:
		Hero.add_item(drink, 5)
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
		var near: Array = Game.mobs.filter(func(m): return m.id == id and m.hittable())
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
			elif Game.mobs.any(func(m): return m.alive() and m.state == "windup" and m._t < (0.45 if m.def.has("burrow") or m._move in ["hex", "slam"] else 0.17) and Combat.flat_dist(m.global_position, me) < (6.0 if m.def.has("boss") else 4.0)):
				Input.action_release("attack")
				for a in ["roll", "move_left"]: Input.action_press(a)
				roll_t = 14
			if t % 40 == 0: Input.action_press("skill_%d" % (1 + (t / 40) % 2))
			elif t % 40 == 3: for a in ["skill_1", "skill_2"]: Input.action_release(a)
			if Game.p.hp < Game.stats.hp * 0.45 and Hero.count(drink) and t % 60 == 0: Hero.use_item({"id": drink, "plus": 0})
		await frames(1)
		t += 1
		low = minf(low, Game.p.hp / Game.stats.hp)
	for a in ["move_up", "attack", "roll", "move_left", "skill_1", "skill_2"]: Input.action_release(a)
	return [Game.p.best[id].kills, t / 60, roundi(low * 100)]

## Runs west to east on a clear platform high over the map, using a movement skill as often as it can. Returns [meters in 9 seconds, highest point].
func dash_for_it(cls: String, id := "") -> Array:
	await start(cls)
	quiet()
	var stage := world().block(0, 0, 140, 6, 58, 60)
	if id: Game.p.skills[id] = 1
	if id: Game.p.binds[1] = id
	Hero.recalc()
	Game.stats.speed = 0.0
	var p := Game.player
	p.global_position = Vector3(-130, 60.1, 0)
	await frames(20)
	Game.cam_yaw = -PI / 2
	for a in ["move_up", "sprint"]: Input.action_press(a)
	await frames(30)
	var from := p.global_position.x
	var top := 0.0
	for t in 540:
		var want := false
		match id:
			"": pass
			"leap": want = p.coil < Utility.COIL and (p.is_on_floor() or p.coil > 0)
			"blink": Input.action_press("skill_2") if p.cooldowns.get("blink", 0) <= Game.time else Input.action_release("skill_2")
			_: want = (p.is_on_floor() and not p.act) or (not p._air_used and p.velocity.y < 0 and not p.is_on_floor())
		if want: Input.action_press("jump")
		else: Input.action_release("jump")
		await frames(1)
		top = maxf(top, p.global_position.y - 60)
	for a in ["move_up", "sprint", "jump", "skill_2"]: Input.action_release(a)
	stage.queue_free()
	return [p.global_position.x - from, top]

func _moves() -> void:
	print("Sprinting and movement skills")
	var plain: float = (await dash_for_it("fighter"))[0]
	check(absf(plain / 9 - Player.RUN * Player.SPRINT) < 0.3, "Shift sprints at %.1f m/s" % (plain / 9))
	var went := []
	for cls in Classes.ALL:
		var id: String = Classes.ALL[cls].skills.filter(func(q): return Classes.SKILLS[q].type == "utility")[0]
		var r := await dash_for_it(cls, id)
		went.append(r[0])
		check(r[0] > plain * 1.15, "%s covers %.0f m in 9 s against %.0f, up to %.1f m high" % [id, r[0], plain, r[1]])
	check(went.max() / went.min() < 1.1, "all five cover about the same ground")
	await start("magician")
	quiet()
	Game.p.skills.blink = 1
	Game.p.binds[1] = "blink"
	var p := Game.player
	await warp(11, -4.5) # facing the back of a house 5.5 m deep
	p.facing = PI
	await tap("skill_2")
	check(p.global_position.z < -11.7, "blinks through a house (z %.1f)" % p.global_position.z)
	await frames(240)
	await warp(26, -24)
	var y := p.global_position.y
	await tap("jump")
	await frames(10)
	await tap("jump")
	check(p.global_position.y > y + 5, "blinks straight up (%.1f m)" % (p.global_position.y - y))
	p.global_position = Vector3(-103, WorldMap.height(-103, 22) + 0.1, 22)
	await frames(200)
	check(Utility.above(p.global_position) == null or Utility.above(p.global_position).y + 1.6 < WorldMap.ceiling(-103, 22), "never blinks into a ceiling")

func _aiming() -> void:
	print("Mouse aiming")
	await start("ranger")
	quiet()
	var p := Game.player
	var stage := world().block(0, 0, 60, 60, 58, 60)
	var dummy := func(x: float, z: float) -> Mob:
		var m := Mob.spawn("slime", {"x": 0, "z": 0, "r": 2, "leash": 999.0})
		m.global_position = Vector3(x, 60, z)
		m.process_mode = Node.PROCESS_MODE_DISABLED
		return m
	var ahead: Mob = dummy.call(1.0, -11)
	var behind: Mob = dummy.call(0, 5)
	p.global_position = Vector3(0, 60.1, 0)
	Game.cam_yaw = 0.0 # looking north
	Input.action_press("move_down") # backing away south, toward the other slime
	await frames(12)
	check(p.mark() == ahead, "the marker is on the one you're looking at, not the nearer one behind")
	await tap("attack")
	await frames(50)
	Input.action_release("move_down")
	check(ahead.hp < ahead.def.hp and behind.hp == behind.def.hp, "running backwards still shoots forwards")
	for e in ["attack", "heavy_attack"]: check(InputMap.action_get_events(e).all(func(q): return q is InputEventMouseButton), e + " is mouse only")
	for k in 9: main._unhandled_input(_wheel("zoom_in"))
	check(Game.first_person(), "wheel all the way in is first person")
	Game.cam_pitch = main.LOOK_UP
	await frames(4)
	check(main.camera.global_transform.basis.z.y < -0.9 and not p.doll._quad.visible, "and you can look at the sky")
	main._unhandled_input(_wheel("zoom_out"))
	await frames(30)
	check(not Game.first_person() and main.camera.global_transform.basis.z.y < -0.5 and main.camera.global_position.y > 60, "third person looks up too, without going underground")
	Game.cam_dist = 9.0
	Game.cam_pitch = 0.42
	Game.cam_yaw = 0
	p.facing = PI/2
	Utility.cartwheel(p)
	await frames(4)
	var before := p.doll.flip
	Game.cam_yaw = PI
	await frames(4)
	check(before * p.doll.flip > 0 and absf(p.doll.flip) < absf(before), "Camera turn preserves cartwheel direction")
	await frames(25)
	check(p.doll.flip == 0, "Cartwheel lands upright")
	Game.cam_yaw = 0
	for m in [ahead, behind]:
		Game.mobs.erase(m)
		m.queue_free()
	stage.queue_free()
	await start("pirate")
	check(Hero.weapon_type() == "gloves" and Hero.weapon_type(true) == "pistol", "pirates punch light and shoot heavy")
	var old := Game.new_character("pirate")
	old.equip = {"main": {"id": "warren_thunderer", "plus": 4}, "off": {"id": "lucky_compass", "plus": 0}}
	old.bag = [{"id": "brasstooth_knuckles", "n": 1, "plus": 2}]
	Game.upgrade(old)
	check(old.equip.off.id == "warren_thunderer" and old.equip.off.plus == 4 and old.equip.main.id == "brasstooth_knuckles" and old.equip.neck.id == "lucky_compass" and old.bag.is_empty(), "an old pirate's save moves the gun over and keeps everything")

func _wheel(action: String) -> InputEvent:
	var e: InputEvent = InputMap.action_get_events(action)[0].duplicate()
	e.pressed = true
	return e

func _trees() -> void:
	print("Every tree")
	await start("fighter")
	quiet()
	var g := world().grove
	check(g.at.size() > 700, "%d trees standing" % g.at.size())
	var p := Game.player
	for kind in ["elm", "redmaple", "duskpine"]:
		var spec: Dictionary = Life.NODES[kind]
		var done := false
		for i in g.at.size():
			if g.kinds[i] != kind: continue
			for k in 6:
				await warp(g.at[i].origin.x + sin(k) * 1.5, g.at[i].origin.z + cos(k) * 1.5)
				await frames(14)
				if p.target is GatherNode and p.target.kind == kind: break
			if not (p.target is GatherNode and p.target.kind == kind): continue
			var n: GatherNode = p.target
			Game.p.life.lumberjacking.lv = spec.need - 1
			await tap("interact")
			var refused := p.act.is_empty()
			Game.p.life.lumberjacking.lv = spec.need
			await tap("interact")
			for q in 400:
				await frames(1)
				if not n.ready_to_use: break
			await frames(50)
			var leaning: float = n._live.global_transform.basis.y.normalized().y
			var solid := n._shape.disabled
			await frames(120)
			done = Hero.count(spec.item) > 0
			check(refused and done, "%s needs Lumberjacking %d and gives %s" % [spec.node, spec.need, Items.ALL[spec.item].name])
			check(leaning < 0.9 and solid and not n._live.visible and n._spent.visible, "it falls over, vanishes and leaves a stump")
			break
		if not done: check(false, "could not chop a " + kind)

func _cooking() -> void:
	print("Cooking")
	await start("fighter")
	Hero.add_item("lake_trout", 3)
	Hero.add_item("oak_log", 3)
	check(not Hero.use_item(Hero.find({"id": "lake_trout"})) and Hero.count("lake_trout") == 3, "raw fish isn't food")
	var menu: Menu = main.menu
	menu.open()
	menu.go("life")
	menu._root.find_child("Trade_cooking", true, false).pressed.emit()
	menu._set_batch(3)
	menu._brew(Life.RECIPES[menu._recipe])
	menu.close()
	check(Hero.count("grilled_trout") == 3 and Hero.count("lake_trout") == 0 and Game.p.life.cooking.exp == 24, "three trout cooked over oak")
	Game.p.hp = 20.0
	await tap("heal")
	check(Game.p.hp > 65 and Hero.count("grilled_trout") + Hero.count("health_potion") == 5, "and R eats or drinks what you have")

## Scuffles against dungeon walls, which used to squeeze you out under the floor.
func _no_falling_out() -> void:
	print("Staying in the world")
	await start("thief")
	Game.p.skills.shadowstep = 1
	Game.p.binds[0] = "shadowstep"
	Game.stats.atk = 1.0
	var p := Game.player
	var inside: Array = Game.mobs.filter(func(m): return WorldMap.roofed(m._home.x, m._home.z))
	for m in Game.mobs: m.hp = 1e9
	var fell := 0
	for run in 70:
		var m: Mob = inside[run % inside.size()]
		p.global_position = m.global_position + Vector3(randf_range(-2, 2), 0.2, randf_range(-2, 2))
		if not Utility.fits(p.global_position): continue
		p.velocity = Vector3.ZERO
		for k in 4:
			_sturdy()
			Game.p.res = 99
			p.cooldowns.clear()
			Game.cam_yaw = randf() * TAU
			for a in ["move_up", "sprint"]: Input.action_press(a)
			await tap(["roll", "attack", "heavy_attack", "skill_1", "jump"].pick_random())
			await frames(20)
			for a in ["move_up", "sprint"]: Input.action_release(a)
		if p.global_position.y < -0.5: fell += 1
	check(fell == 0, "280 rolls, swings and jumps into dungeon walls: fell out %d times" % fell)

## Pushes the player from one point toward another for a while. Returns where they stop.
func shove(from: Vector3, to: Vector3, sec := 1.5) -> Vector3:
	var p := Game.player
	p.global_position = from
	p.velocity = Vector3.ZERO
	p.act = {}
	await frames(4)
	Game.cam_yaw = atan2(p.global_position.x - to.x, p.global_position.z - to.z)
	Input.action_press("move_up")
	await frames(int(sec * 60))
	Input.action_release("move_up")
	await frames(2)
	return p.global_position

func _solid() -> void:
	print("Bumping into things")
	await start("fighter")
	quiet()
	var leaks := 0
	var tried := 0
	for i in 176: # all the way round the town fence, at posts and between them
		var a := i / 176.0 * TAU
		var on := Vector3(cos(a) * 25, 0, sin(a) * 25)
		var post := roundf(a / TAU * 44) / 44 * TAU
		if WorldMap.path_dist(cos(post) * 25, sin(post) * 25) < 3.6 or WorldMap.path_dist(on.x, on.z) < 5.5: continue
		var from := on * (26.5 / 25)
		from.y = WorldMap.height(from.x, from.z) + 0.1
		if world().blocked(from + Vector3.UP * 0.8, 0.4): continue
		tried += 1
		var at := await shove(from, Vector3.ZERO, 0.6)
		if Vector2(at.x, at.z).length() < 24.6: leaks += 1
	check(tried > 60 and leaks == 0, "the town fence holds at %d of %d places" % [tried - leaks, tried])
	Game.player.global_position = Vector3(9.5, 9, -9)
	Game.player.velocity = Vector3.ZERO
	await frames(90)
	var y := Game.player.global_position.y
	check(absf(y - (0.45 + 0.4 + 3 + 2.6 * (1 - 1.5 / 4.1))) < 0.4, "you stand on the slope of a roof (y %.1f)" % y)
	var at := await shove(Vector3(11, 0.6, 1), Vector3(11, 0, -9))
	check(at.z > -6.3, "house walls are solid")
	for q in [[7, -5.4], [7.4, -6.5], [13.6, 10.4], [-9, 13.8], [-2.4, 15.6]]: check(world().blocked(Vector3(q[0], 0.9, q[1]), 0.3), "a crate is solid")
	at = await shove(Vector3(31.5, WorldMap.height(31.5, 8) + 0.1, 8), Vector3(31.5, 0, 0), 0.6)
	check(at.z > 5.3, "the signpost is solid")

func _chases() -> void:
	print("Chases")
	await start("fighter")
	quiet()
	var stage := world().block(0, 0, 140, 140, 58, 60)
	var p := Game.player
	for q in [["wolf", 9.0, false], ["wolf", 9.0, true], ["goblin_warrior", 6.0, false]]:
		var m := Mob.spawn(q[0], {"x": 0, "z": 0, "r": 5, "leash": 999.0})
		p.global_position = Vector3(0, 60.1, 20)
		m.global_position = Vector3(q[1], 60.1, 20)
		m._home = m.global_position
		m.state = "chase"
		Game.stats.hp = 1e6
		Game.p.hp = 1e6
		Input.action_press("move_up")
		if q[2]: Input.action_press("sprint")
		var burst := false
		for t in 480:
			Game.cam_yaw = t * 0.0025 + PI / 2
			burst = burst or m._burst > 0
			await frames(1)
		for a in ["move_up", "sprint"]: Input.action_release(a)
		var hit: bool = Game.p.hp < 1e6 - 5
		check(burst == m.def.has("pursuit") and hit == burst, "%s after someone %s: %s" % [q[0], "sprinting" if q[2] else "running", "sprints and lands a bite" if hit else "falls behind"])
		Game.mobs.erase(m)
		m.queue_free()
	var s := Mob.spawn("slime", {"x": 0, "z": 0, "r": 5, "leash": 20.0})
	s.global_position = Vector3(-100, 60.1, 0)
	s._home = s.global_position
	s.state = "chase"
	p.global_position = Vector3(-96, 60.1, 0)
	for i in 80: # stay just ahead, landing a tap every five seconds
		p.global_position = s.global_position + Vector3(4, 0.1, 0)
		if i % 10 == 0:
			s.hp = s.def.hp
			s.damage(1, 0, 0, 0, 0)
		await frames(30)
	var led := Combat.flat_dist(s.global_position, s._home)
	check(led > 50 and s.state == "chase", "hitting a slime now and then leads it anywhere (%.0f m so far, old limit 20)" % led)
	p.global_position = s.global_position + Vector3(40, 0.1, 0)
	await frames(60 * 14)
	check(s.state in ["home", "idle", "walk"], "leave it alone and it goes home")
	Game.mobs.erase(s)
	s.queue_free()
	stage.queue_free()

func _grass() -> void:
	print("Tall grass")
	await start("fighter")
	quiet()
	var b := world().brush
	check(b.at.size() > 300, "%d clumps" % b.at.size())
	var cut := 0
	for i in range(0, b.at.size(), 9):
		if not b.up[i]: continue
		await warp(b.at[i].x, b.at[i].z + 1.2)
		Game.cam_yaw = 0.0
		await tap("attack")
		await frames(110)
		cut += int(not b.up[i])
	var tries := ceili(b.at.size() / 9.0)
	await frames(120)
	check(cut > tries * 0.8, "one swing cuts it (%d of %d)" % [cut, tries])
	check(Hero.count("fiber") > cut * 0.7 and Game.p.coins > 0, "%d fiber and %d copper" % [Hero.count("fiber"), Game.p.coins])
	await start("ranger")
	quiet()
	await warp(b.at[0].x, b.at[0].z + 4)
	Game.cam_yaw = 0.0
	await tap("attack")
	await frames(60)
	check(b.up.has(false), "arrows cut it too")

func _falling() -> void:
	print("Falling in battle")
	await start("thief")
	Game.p.level = 5
	Game.p.exp = 200
	Game.p.coins = 10000
	Hero.recalc()
	var lost := []
	var hear := func(xp, coins): lost.append_array([xp, coins])
	Game.player_died.connect(hear)
	Game.player.hurt(99999, Vector3.ZERO)
	Game.player_died.disconnect(hear)
	var need := Hero.exp_need(5)
	check(lost and lost[0] >= floori(need * 0.05) and lost[0] <= ceili(need * 0.1) and Game.p.exp == 200 - lost[0], "falling costs %d of %d EXP" % [lost[0], need])
	check(lost[1] >= 200 and lost[1] <= 400 and Game.p.coins == 10000 - lost[1] and Game.p.level == 5, "and %d of 10,000 copper, but never a level" % lost[1])
	await frames(200)

func _sneaking() -> void:
	print("Sneaking")
	await start("thief")
	quiet()
	var p := Game.player
	var stage := world().block(0, 0, 60, 60, 58, 60)
	var guard := Mob.spawn("coyote", {"x": 0, "z": 0, "r": 2, "leash": 200.0})
	var put := func(z: float, facing: float):
		guard.place()
		guard.global_position = Vector3(0, 60, 0)
		guard._home = guard.global_position
		guard.facing = facing
		guard.state = "idle"
		guard._t = 999.0
		p.global_position = Vector3(0, 60.05, z)
		p.velocity = Vector3.ZERO
		p.invuln = 1e6
	put.call(9.0, 0.0)
	await frames(6)
	check(guard.state == "chase", "standing 9 m in front of a coyote gets you seen")
	put.call(29.0, 0.0)
	await tap("sneak")
	check(p.sneaking, "C drops you into a crawl")
	put.call(9.0, 0.0)
	await frames(120)
	check(guard.unaware() and guard.noticing == 0.0 and guard._senses.visible, "crawling there doesn't, and its awareness shows on the ground")
	put.call(4.0, PI)
	await frames(120)
	check(guard.unaware(), "nor does crawling up 4 m behind it")
	put.call(5.5, 0.0)
	await frames(20)
	var early := guard.unaware() and guard.noticing > 0.05
	await frames(150)
	check(early and guard.state != "idle", "crawling right in front of it does, after a moment")
	put.call(1.9, PI)
	p.sneaking = true
	Game.cam_yaw = 0.0
	Game.stats.crit = 0.0
	guard.def = guard.def.duplicate()
	guard.def.hp = 1e5
	guard.hp = 1e5
	await frames(4)
	await tap("attack")
	await frames(20)
	var ambush := 1e5 - guard.hp
	await frames(90) # past the surprise
	put.call(1.9, PI)
	p.sneaking = false
	guard.hp = 1e5
	await frames(4)
	Game.stats.crit = 0.0
	p._combo = 0
	await tap("attack")
	await frames(20)
	check(not p.sneaking and guard.hp < 1e5 and ambush > 1.35 * (1e5 - guard.hp), "striking from a crawl hits harder (%d, then %d)" % [ambush, 1e5 - guard.hp])
	put.call(3.0, 0.0)
	guard.state = "chase"
	p.sneaking = true
	guard._seen = -99.0
	var wall := world().block(0, 5, 8, 0.4, 60, 64)
	p.global_position = Vector3(0, 60.05, 7.5)
	guard.process_mode = Node.PROCESS_MODE_INHERIT
	for i in 300:
		guard.global_position = Vector3(0, 60, 2)
		await frames(1)
		if guard.state == "home": break
	check(guard.state in ["home", "idle"], "crawl out of sight and it gives up")
	p.sneaking = false
	Settings.values.run_toggle = true
	p.global_position = Vector3(-30, 60.05, 20)
	await tap("sprint")
	await hold_dir("move_up", 40)
	var fast := Vector2(p.velocity.x, p.velocity.z).length()
	check(p._running and fast > Player.RUN * 1.3, "Shift can be a toggle (%.1f m/s without holding it)" % fast)
	Settings.values.run_toggle = false
	Input.action_release("move_up")
	await frames(10)
	for e in [["roll", KEY_CTRL], ["sneak", KEY_C], ["swap", KEY_X]]: check(InputMap.action_get_events(e[0])[0].physical_keycode == e[1], "%s is on %s" % [e[0], OS.get_keycode_string(e[1])])
	wall.queue_free()
	stage.queue_free()
func hold_dir(a: String, n: int) -> void:
	Input.action_press(a)
	await frames(n)

func _arms() -> void:
	print("Two weapons each")
	for cls in Classes.ALL:
		await start(cls)
		quiet()
		var first := Hero.weapon_type()
		if cls == "pirate":
			check(Hero.weapon_type(true) == "pistol" and not Hero.swap(), "pirates already hold both")
			continue
		var def: float = Game.stats.def
		await tap("swap")
		var second := Hero.weapon_type()
		var tex := Doll.stack(Game.p, "attack", 0).size()
		await tap("swap")
		check(second != first and Hero.weapon_type() == first and Game.stats.def == def and tex > 1, "%s swaps between %s and %s" % [cls, first, second])
	await start("fighter")
	Hero.swap()
	check(not Game.p.equip.get("off") and Game.p.spare.off.id == "wooden_shield", "a greatsword takes both hands")
	Hero.add_item("wooden_shield")
	Hero.equip({"id": "wooden_shield"})
	check(not Game.p.equip.get("off") and Hero.count("wooden_shield") == 1, "so a shield won't go on with it")
	var old := Game.new_character("magician")
	for k in ["spare", "dyes", "buffs", "elixirs", "fish"]: old.erase(k)
	old.dye = "dye_frost"
	old.bag.append({"id": "willow_wand", "n": 1, "plus": 4})
	Game.upgrade(old)
	check(old.spare.main.id == "willow_wand" and old.spare.main.plus == 4 and not old.bag.any(func(b): return b.id == "willow_wand") and old.dyes.outfit == "dye_frost", "old saves keep their own second weapon, and their dye")
	check(Classes.SKILLS.fireball.cd < 2.5 and Classes.SKILLS.fireball.cost > 25, "skills come back sooner and cost more")

func _cooking_games() -> void:
	print("Brewing and cooking by hand")
	await start("fighter")
	quiet()
	Game.p.life.cooking.lv = 5
	Hero.add_item("sageleaf", 30)
	Hero.add_item("moon_trout", 4)
	Hero.add_item("oak_log", 9)
	var menu: Menu = main.menu
	menu.open()
	menu.go("life")
	for perfect in [true, false]:
		menu._trade = "alchemy"
		menu._choose_brew(menu._first_recipe("alchemy"))
		menu._set_batch(2)
		menu.render()
		menu._play(Life.RECIPES[menu._recipe])
		var g: CraftGame = menu._game
		g.set_process(false)
		for i in 5:
			g.needle = g.goal + (0.0 if perfect or i else 0.2)
			g.press()
		await get_tree().create_timer(1.2).timeout
	check(Hero.find({"id": "health_potion", "plus": 1}).n == 2 and Hero.find({"id": "health_potion"}).n == 5, "five perfect stops make it Potent, and one slip doesn't")
	menu._trade = "cooking"
	menu._choose_brew(menu._first_recipe("cooking"))
	for rare in [false, true]:
		for perfect in ([true] if not rare else [false, true]):
			menu._rare = rare
			if not rare: Hero.add_item("lake_trout", 2)
			menu.render()
			menu._play(Life.RECIPES[menu._recipe])
			var g: CraftGame = menu._game
			g.set_process(false)
			while not g.over:
				g.step(1.0 / 60, false)
				g.heat = clampf(g.target(), 0, 1) if perfect else 0.0
			await get_tree().create_timer(1.2).timeout
	menu.close()
	var got := []
	for q in 4: if Hero.find({"id": "grilled_trout", "plus": q}): got.append(Items.title({"id": "grilled_trout", "plus": q}))
	check(got == ["Perfect Grilled Trout", "Superior Grilled Trout", "Extravagant Grilled Trout"], "a perfect cook, a rare fish, or both: " + ", ".join(got))
	# somebody with human hands: aims with a delay and a wobble
	var wins := 0
	for n in 300:
		var g := CraftGame.new("alchemy", 0)
		while not g.over:
			var due := absf(angle_difference(g.needle, g.goal))
			g.set_block_signals(true)
			g.needle = g.goal + randfn(0.0, 0.032) * g.pace() # 32 ms of error
			g.marks.append(2 if absf(angle_difference(g.needle, g.goal)) <= g.sweet() else 1)
			g.over = g.marks.size() >= CraftGame.ROUNDS
			if due < 0: break
		wins += int(g.marks.all(func(m): return m == 2))
		g.free()
	print("        a steady hand gets a perfect brew %d%% of the time" % (wins / 3))

func _potions() -> void:
	print("Potions, meals, purses and elixirs")
	await start("fighter")
	quiet()
	Game.p.level = 20
	Hero.recalc()
	var atk: float = Game.stats.atk
	Hero.add_item("warriors_draught", 1)
	Hero.add_item("warriors_draught", 1, 1)
	Hero.use_item({"id": "warriors_draught"})
	var plain: float = Game.stats.atk
	var time: float = Game.p.buffs.warriors_draught.left
	Hero.use_item({"id": "warriors_draught", "plus": 1})
	check(plain > atk and Game.stats.atk > plain and Game.p.buffs.warriors_draught.left > time and Game.p.buffs.size() == 1, "a potion lasts %d minutes, and a Potent one is stronger and lasts %d" % [time / 60, Game.p.buffs.warriors_draught.left / 60])
	Game.p.buffs.warriors_draught.left = 0.05
	await frames(10)
	check(Game.stats.atk == atk and Game.p.buffs.is_empty(), "then it wears off")
	var p := Game.player
	var top := func() -> float:
		var y := p.global_position.y
		var best := 0.0
		await tap("jump")
		for i in 60:
			await frames(1)
			best = maxf(best, p.global_position.y - y)
		return best
	Game.p.skills.erase("leap")
	await warp(8, 16)
	await frames(30)
	var low: float = await top.call()
	Hero.add_item("featherstep")
	Hero.use_item({"id": "featherstep"})
	var high: float = await top.call()
	check(high > low * 1.2, "Featherstep jumps higher (%.1f m, then %.1f)" % [low, high])
	for r in Life.RECIPES: if Items.ALL[r.out].has("brew") and not Items.ALL[r.out].get("food", false) and (Items.ALL[r.out].minutes < 10 or Items.ALL[r.out].minutes > 30): check(false, r.out + " lasts the wrong time")
	Hero.add_item("purse_tiny")
	var coins: int = Game.p.coins
	Hero.use_item({"id": "purse_tiny"})
	check(Game.p.coins > coins and Hero.count("purse_tiny") == 0, "a purse opens for %d copper" % (Game.p.coins - coins))
	var wrong := []
	for id in Treasure.elixirs():
		var k: String = Items.ALL[id].elixir.keys()[0]
		var was: float = Game.stats[k]
		Hero.add_item(id)
		Hero.use_item({"id": id})
		if Game.stats[k] <= was: wrong.append(id)
	check(wrong.is_empty() and Treasure.elixirs().size() == Stats.ALL.values().filter(func(s): return not s.get("hidden", false) and not s.get("job", false)).size(), "%d elixirs, one for every stat, each for good" % Treasure.elixirs().size())

## A weapon full of cut gems, of these elements.
func set_with(elements: Array, q := 0, slot := "main") -> void:
	Game.p.equip[slot].gems = elements.map(func(e): return {"id": "cut_" + Gems.ELEMENTS[e].gem, "plus": q})
	Hero.changed()

func _gems() -> void:
	print("Gems")
	await start("fighter")
	quiet()
	var p := Game.p
	check(Gems.QUALITY.size() == 21 and Gems.best(1) == 0 and Gems.best(4) == 0 and Gems.best(5) == 1 and Gems.best(99) == 19 and Gems.best(100) == 20 and Gems.QUALITY[20] == "Planetary", "a quality every 5 levels, Poor to Planetary")
	check(Gems.damage(20) == 50 * Gems.damage(0) and range(20).all(func(i): return Gems.damage(i + 1) > Gems.damage(i)), "each better than the last, and Planetary is 50 times Poor")
	for k in Keeper.WHO: check(Keeper.WHO[k].stock.all(func(q): return Gems.element(q[0]) == ""), "%s sells no gems" % Keeper.WHO[k].name)
	var found := {}
	for i in 1500:
		var id := Gems.find(Gems.MOB, Game.player.global_position + Vector3(30, 0, 0))
		if id: found[id] = found.get(id, 0) + 1
		if i % 50 == 0: for l in get_tree().get_nodes_in_group("temporary"): l.queue_free()
	var n: int = found.values().reduce(func(a, b): return a + b, 0)
	check(n > 35 and n < 90 and found.size() >= 8, "%d gems of %d kinds in 1,500 kills" % [n, found.size()])
	await frames(2)
	Hero.add_item("ruby", 3)
	Hero.add_item("diamond", 1)
	var xp: int = p.life.gemcutting.exp
	check(Hero.cut_gem("ruby") and Hero.find({"id": "cut_ruby", "plus": 0}).n == 1 and (p.life.gemcutting.exp > xp or p.life.gemcutting.lv > 1), "a level 1 cutter makes a %s" % Items.title({"id": "cut_ruby", "plus": 0}))
	p.life.gemcutting.lv = 100
	Hero.cut_gem("ruby")
	check(Hero.find({"id": "cut_ruby", "plus": 20}).n == 1, "and a level 100 one a %s" % Items.title({"id": "cut_ruby", "plus": 20}))
	p.life.gemcutting = {"lv": 1, "exp": 0}
	Hero.cut_gem("diamond")
	var cuts := 0
	var lv := {"lv": 1, "exp": 0}
	while lv.lv < 100:
		lv.exp += Gems.exp_for("ruby", lv.lv)
		cuts += 1
		while lv.exp >= Life.need(lv.lv): lv.exp -= Life.need(lv.lv); lv.lv += 1
	check(cuts > 300 and cuts < 800, "about %d cuts to reach level 100" % cuts)
	# sockets
	p.coins = 0
	check(Hero.add_socket(p.equip.main) == null and not p.equip.main.has("gems"), "a socket costs something")
	p.coins = 100000
	for id in ["copper_ore", "tin_ore", "iron_ore", "silver_ore"]: Hero.add_item(id, 60)
	for i in 3: Hero.add_socket(p.equip.main)
	check(p.equip.main.gems == [{}, {}, {}] and Hero.add_socket(p.equip.main) == null and p.coins == 100000 - 1980, "a sword takes three and no more")
	Hero.add_item("leather_vest", 3)
	var vest: Dictionary = Hero.add_socket(Hero.find({"id": "leather_vest"}))
	check(Hero.find({"id": "leather_vest"}).n == 2 and vest.n == 1 and vest.gems.size() == 1, "one piece leaves its stack to be socketed")
	var other: Dictionary = Hero.add_socket(Hero.find({"id": "leather_vest"}))
	check(is_same(other, vest) and vest.n == 2, "and two alike stack again")
	Hero.add_socket(p.equip.off)
	Hero.set_gem(p.equip.main, 0, {"id": "cut_ruby", "plus": 0})
	Hero.set_gem(p.equip.main, 1, {"id": "cut_diamond", "plus": 0})
	check(Hero.elements() == {"fire": 3.0, "air": 3.0} and Synergies.of(Hero.elements().keys()).name == "Cinder Gale" and Hero.count("cut_diamond") == 0, "a ruby and a diamond make a Cinder Gale")
	Hero.set_gem(p.equip.main, 0, {"id": "cut_ruby", "plus": 20})
	check(Hero.elements().fire == 150.0 and Hero.find({"id": "cut_ruby", "plus": 0}).n == 1, "a better gem hands back the old one")
	Hero.set_gem(p.equip.off, 0, {"id": "cut_ruby", "plus": 0})
	check(Game.wards == {"fire": 3.0} and Game.stats.atk > 0, "in a shield it's resistance")
	var worn: Dictionary = p.equip.main.duplicate(true)
	Hero.swap(); Hero.swap()
	Hero.unequip("main")
	check(Hero.find(worn) != null and Hero.find({"id": worn.id}) == null, "gems stay in through swaps and the bag")
	Hero.equip(Hero.find(worn))
	Game.save()
	var id: String = p.id
	var back: Dictionary = Game.saves().filter(func(q): return q.id == id)[0]
	check(back.equip.main.gems == worn.gems, "and through a save")
	Hero.pry(p.equip.main, 1)
	check(p.equip.main.gems[1] == {} and Hero.count("cut_diamond") == 1, "they come out unharmed")
	Hero.unequip("main")
	main.menu.open("shop")
	main.menu._sell_some(Hero.find({"id": worn.id, "plus": 0, "gems": [worn.gems[0], {}, {}]}), 1)
	check(Hero.find({"id": "cut_ruby", "plus": 20}).n == 1, "selling a sword gives its gem back")
	for k in ["sockets", "upgrade", "sell"]: main.menu.go(k); await frames(2)
	main.menu.close()
	var mined := 0
	for i in 400: if Gems.find(Gems.MINE, Vector3(200, 0, 200)): mined += 1
	check(mined > 4 and mined < 36, "%d from 400 veins" % mined)
	for l in get_tree().get_nodes_in_group("temporary"): l.queue_free()

## Something that stands there and takes it.
func dummy(id: String, at: Vector3, hp := 1e6) -> Mob:
	var m := Mob.spawn(id, {"x": 0, "z": 0, "r": 2, "leash": 400.0})
	m.global_position = at
	m._home = at
	m.def = m.def.duplicate()
	m.def.hp = hp
	m.hp = hp
	m.state = "chase"
	m._cd = 1e9
	m._rest = []
	m.def.erase("arts")
	m.def.speed = 0.0
	m.def.erase("pursuit")
	return m

func _elements() -> void:
	print("Elements")
	await start("fighter")
	quiet()
	var p := Game.player
	var stage := world().block(0, 0, 60, 60, 58, 60)
	p.global_position = Vector3(0, 60.05, 0)
	p.invuln = 1e6
	Game.stats.crit = 0.0
	Game.p.level = 5 # no gap to soften it
	Hero.recalc()
	var m := dummy("coyote", Vector3(0, 60.1, 2))
	var hit := func(o := {}) -> float:
		Game.stats.crit = 0.0
		var was := m.hp
		m.facing = PI
		Combat.strike(m, {"mult": 1.0, "light": true}.merged(o), p.global_position)
		return was - m.hp
	var plain := 0.0
	for i in 20: plain += hit.call() / 20.0
	set_with(["fire"], 5)
	var hot := 0.0
	for i in 20: hot += hit.call() / 20.0
	check(absf(hot - plain - Gems.damage(5)) < 3, "a %s adds its %d on top (%.1f, then %.1f)" % [Items.title({"id": "cut_ruby", "plus": 5}), Gems.damage(5), plain, hot])
	check(m.ailing("fire"), "and sets it burning")
	set_with(["ice"], 5)
	var cold := 0.0
	for i in 20: cold += hit.call() / 20.0
	check(cold - plain > 1.3 * Gems.damage(5), "coyotes mind ice more (+%.1f)" % (cold - plain))
	check(m.stun > 0 and m.slow > 0, "enough of it freezes")
	for e in Gems.ELEMENTS:
		m.ails.clear()
		m.stun = 0
		set_with([e], 3)
		hit.call()
		check(m.ailing(e), "%s: %s" % [e, Gems.ELEMENTS[e].ail])
	for e in ["poison", "fire", "dragon"]:
		m.ails.clear()
		set_with([e], 10)
		hit.call()
		var was := m.hp
		await frames(130)
		check(m.hp < was, "%s keeps hurting (%d in 2 s)" % [e, was - m.hp])
	m.ails.clear()
	set_with([])
	var skill := {"skill": "whirlwind"}
	var bare := 0.0
	var fed := 0.0
	for i in 30: bare += hit.call(skill)
	set_with(["air", "air"], 0)
	for i in 30: fed += hit.call(skill)
	check(fed / 30 - 2 * Gems.damage(0) > bare / 30 * 1.25, "diamonds feed Whirlwind, which is air (%.1f to %.1f)" % [bare / 30, fed / 30])
	set_with([])
	# what they do to you
	Game.p.level = 15
	Hero.recalc()
	for e in Gems.ELEMENTS:
		p.revive()
		p.invuln = 0
		Game.stats.hp = 1e5
		Game.p.hp = 1e5
		p.hurt(200, Vector3(0, 60, 3), 0, e)
		var took: float = 1e5 - Game.p.hp
		var ailed := p.ails.has(e)
		p.revive()
		p.invuln = 0
		Game.p.hp = 1e5
		Game.wards = {e: 300.0}
		p.hurt(200, Vector3(0, 60, 3), 0, e)
		check(ailed and 1e5 - Game.p.hp < took * 0.8, "%s: you're %s, and 300 resistance turns %d into %d" % [e, Gems.ELEMENTS[e].ail, took, 1e5 - Game.p.hp])
		Game.wards = {}
	p.revive()
	p.invuln = 0
	Game.p.hp = 3
	p.ails = {"fire": {"left": 4.0, "full": 4.0, "per": 50.0}}
	await frames(150)
	check(Game.p.hp >= 1 and p.dead <= 0, "burning never finishes you off")
	p.shield = 50
	p.invuln = 0
	Game.p.hp = 100
	p.hurt(60, Vector3(0, 60, 3))
	check(Game.p.hp >= 99 and p.shield < 50, "a shield soaks a hit")
	for id in Monsters.ALL: check(Monsters.NATURE.has(id) and (Monsters.NATURE[id].weak + Monsters.NATURE[id].strong).all(func(e): return Gems.ELEMENTS.has(e)), "%s: weak to %s" % [Monsters.ALL[id].name, ", ".join(Monsters.NATURE[id].weak)])
	stage.queue_free()

func _check_marks() -> void:
	var mob := Mob.new("coyote", {})
	var guest := Mob.new("coyote", {})
	guest.mirrored = true
	var unique := {}
	for e in Gems.order():
		mob.ails.clear()
		mob.afflict({e: 10.0})
		guest._mask = mob.ail_mask()
		var frames_seen := {}
		for i in Doll.Marks.INTRO + Doll.Marks.FPS:
			mob._show_ails(1.0 / Doll.Marks.FPS)
			guest._show_ails(1.0 / Doll.Marks.FPS)
			var layer := mob.doll._marks._layers[0]
			var copy := guest.doll._marks._layers[0]
			check_frame(layer, copy, e)
			frames_seen[layer.texture] = true
		check(frames_seen.size() > 12, e + " animates")
		unique[hash(mob.doll._marks._layers[0].texture.get_image().get_data())] = true
	check(unique.size() == 10, "Distinct marks for every element")
	guest._mask = (1 << 10) - 1
	guest._show_ails(0.1)
	check(guest.doll._marks._layers.size() == 3, "At most three layers")
	guest._mask = 0
	guest._show_ails(0.1)
	check(guest.doll._marks._layers.all(func(l): return not l.visible), "No marks after expiry")
	mob.free()
	guest.free()

func check_frame(layer: Sprite3D, copy: Sprite3D, e: String) -> void:
	if not layer.visible or not copy.visible or layer.texture != copy.texture:
		check(false, e + " host and guest should share the same frame")

func _synergies() -> void:
	print("Synergies")
	await start("fighter")
	quiet()
	for q in Game.mobs: q.queue_free()
	Game.mobs.clear()
	var p := Game.player
	var stage := world().block(0, 0, 80, 80, 58, 60)
	var foes := [dummy("coyote", Vector3(0, 60.1, 3)), dummy("coyote", Vector3(1.6, 60.1, 4.2)), dummy("coyote", Vector3(-1.7, 60.1, 4.4))]
	var weak := []
	var lost := []
	var seen := {}
	var all := Synergies.PAIRS.keys() + Synergies.TRIOS.keys()
	var did_by := {}
	for k in all:
		if "--synergies" in OS.get_cmdline_user_args(): print("Testing ", k)
		for i in 3:
			foes[i].global_position = Vector3([0, 1.6, -1.7][i], 60.1, [3, 4.2, 4.4][i])
			foes[i].hp = 1e6
			foes[i].ails.clear()
			foes[i]._push = Vector3.ZERO
			foes[i].stun = 0
		p.global_position = Vector3(0, 60.05, 0)
		p.velocity = Vector3.ZERO
		p.facing = 0.0
		p.invuln = 1e6
		p.woven = 0.0
		p.boons.clear()
		p.shield = 0
		p.ails.clear()
		Game.p.hp = Game.stats.hp * 0.5
		Game.p.res = 0.0
		var elements := Synergies.elements_of(k)
		set_with(elements, 4)
		p._aimed = foes[0]
		Weave.trigger(p, "main")
		var marked := {}
		for i in 340:
			await get_tree().physics_frame
			for f in foes: for e in f.ails: marked[e] = true
			if i > 60 and get_tree().get_nodes_in_group("temporary").is_empty(): break
		var did: float = foes.reduce(func(t, f): return t + 1e6 - f.hp, 0.0)
		if did <= 0: weak.append(k)
		if not elements.all(func(e): return marked.has(e)): lost.append(k)
		seen[Synergies.of(elements).name] = true
		did_by[k] = did
	check(all.size() == 165 and seen.size() == 165, "%d pairs and %d trios, all different" % [Synergies.PAIRS.size(), Synergies.TRIOS.size()])
	check(weak.is_empty(), "every one does damage" + (": not " + ", ".join(weak) if weak else ""))
	check(lost.is_empty(), "with every element in it" + (": not " + ", ".join(lost) if lost else ""))
	for size in [2, 3]:
		var ks := did_by.keys().filter(func(k): return k.length() == size)
		ks.sort_custom(func(a, b): return did_by[a] < did_by[b])
		print("        weakest and strongest against three coyotes: %s ... %s" % [ks.slice(0, 5).map(func(k): return "%s %d" % [Synergies.of(Synergies.elements_of(k)).name, did_by[k]]), ks.slice(-5).map(func(k): return "%s %d" % [Synergies.of(Synergies.elements_of(k)).name, did_by[k]])])
		if "--forms" in OS.get_cmdline_user_args() and size == 2: for k in ks: print("FORM ", Synergies.PAIRS[k][1], " ", did_by[k])
	set_with(["fire", "air"], 0)
	p.woven = 0
	for i in 3:
		await tap("attack")
		await frames(26)
	check(p.woven > Game.time - 1, "the third light hit sets one off")
	p.woven = 0
	await tap("heavy_attack")
	await frames(50)
	check(p.woven > 0, "so does a heavy")
	stage.queue_free()

## A tier 2 character with every skill at rank 1.
func advanced(job: String, level := 22) -> void:
	await start(Jobs.ALL[job].from)
	quiet()
	Game.p.level = level
	check(Hero.advance(job), "%s: advances" % Jobs.ALL[job].name) if Game.p.job != job else null
	for id in Jobs.ALL[job].skills: Game.p.skills[id] = 1
	Hero.changed()

func _combos() -> void:
	print("Combos")
	for q in [["fighter", 3], ["ranger", 3], ["thief", 5], ["magician", 3], ["pirate", 3]]:
		await start(q[0])
		quiet()
		for m in Game.mobs: m.queue_free()
		Game.mobs.clear()
		var stage := world().block(0, 0, 60, 60, 58, 60)
		var p := Game.player
		p.global_position = Vector3(0, 60.05, 0)
		p.invuln = 1e6
		for w in Classes.ALL[q[0]].weapons:
			if w == "pistol": continue
			if Hero.weapon_type() != w: Hero.swap()
			var m := dummy("coyote", Vector3(0, 60.1, -1.8))
			m.def.weight = 1.0
			Game.cam_yaw = 0.0
			Game.stats.crit = 0
			await frames(50)
			var seen := []
			var swung := -9.0
			Input.action_press("attack")
			for i in 260:
				await get_tree().physics_frame
				Game.stats.crit = 0
				m.global_position = Vector3(0, 60.1, p.global_position.z - 1.8)
				m.stun = 0
				if p.act.get("type") == "attack" and p._last_attack != swung: # each swing once, however slowly time runs
					swung = p._last_attack
					seen.append(p._combo)
			Input.action_release("attack")
			check(seen.slice(0, q[1] + 1) == range(q[1]) + [0] and m.hp < 1e6, "%s, %s: %d hits, then round again" % [q[0], w, q[1]])
			Game.mobs.erase(m)
			m.queue_free()
		stage.queue_free()

func _advancement() -> void:
	print("Class Advancement")
	for cls in Classes.ALL:
		await start(cls)
		quiet()
		while Game.p.level < 20: Hero.gain_exp(Hero.exp_need(Game.p.level))
		for id in Classes.ALL[cls].skills: while Game.p.skills.get(id, 0) < Classes.SKILLS[id].max and Game.p.sp > 0: Hero.learn(id)
		check(Classes.ALL[cls].skills.all(func(id): return Game.p.skills.get(id, 0) == Classes.SKILLS[id].max) and Game.p.sp == 0, "a level 20 %s has every skill at its best, and no points over" % cls)
	var menu: Menu = main.menu
	check(not Jobs.ready({"level": 19, "job": ""}), "nothing at 19")
	Game.p.asked = false
	await frames(200)
	check(menu.visible and menu.mode == "advance" and Game.p.asked, "the quest comes up by itself")
	menu.close()
	await frames(200)
	check(not menu.visible, "and only once")
	await tap("quest")
	await get_tree().process_frame
	check(menu.visible and menu.mode == "advance", "J brings it back")
	var press := func(n: String):
		menu._root.find_child(n, true, false).pressed.emit()
	press.call("AcceptQuest")
	for k in Jobs.of("pirate"):
		press.call("Path_" + k)
		check(menu.path.pick == k, "%s can be looked at" % Jobs.ALL[k].name)
	press.call("ChoosePath")
	check(Game.p.job == "", "it asks before it's final")
	press.call("ConfirmPath")
	check(Game.p.job == "bomber" and not menu.visible and Hero.weapon_type() == "barrel" and Game.p.skills.carpet_bomb == 1, "and then you're a Bomber")
	check(Hero.count("brawler_wraps") == 1 and Hero.count("flintlock") == 1 and Hero.why_not("brawler_wraps") != "", "with the old weapons in your bag, no longer for you")
	check(not Hero.advance("brawler"), "once only")
	check(Game.p.spare.main.id == "powder_barrel" and Hero.swap(), "and a second barrel to swap to")
	menu.open()
	for k in Menu.PAGES: menu.go(k); await get_tree().process_frame
	menu.page = "skills"
	for deep in [true, false]:
		menu._advanced = deep
		for kind in ["active", "passive"]:
			menu._skill_type = kind
			menu.render()
			await get_tree().process_frame
	menu.close()
	var old := Game.new_character("ranger")
	old.level = 14
	old.sp = 2
	old.erase("job")
	check(Game.upgrade(old).sp == 5 and old.job == "", "a level 14 save is owed 3 more points")

func _jobs() -> void:
	print("Tier 2 classes")
	for job in Jobs.ALL:
		await advanced(job)
		var q: Dictionary = Jobs.ALL[job]
		for m in Game.mobs: m.queue_free()
		Game.mobs.clear()
		var stage := world().block(0, 0, 90, 90, 58, 60)
		var p := Game.player
		check(Hero.weapon_type() in q.weapons and Game.p.equip.main.id == q.gift[0], "%s holds %s" % [q.name, Items.ALL[q.gift[0]].name])
		var place := func() -> Array:
			for m in Game.mobs: m.queue_free()
			Game.mobs.clear()
			p.global_position = Vector3(0, 60.05, 0)
			p.velocity = Vector3.ZERO
			p._push = Vector3.ZERO
			Game.cam_yaw = 0.0
			Game.p.res = Game.stats.res
			Game.p.hp = Game.stats.hp * 0.5
			p.cooldowns.clear()
			p.boons.clear()
			p.act = {}
			p.invuln = 1e6
			p.reload(true)
			var out := []
			for i in 4: out.append(dummy("coyote", Vector3([0, 1.5, -1.5, 0.4][i], 60.1, [-2.6, -3.6, -3.8, -5.0][i])))
			return out
		var lost := func(foes: Array) -> float: return foes.reduce(func(t, m): return t + 1e6 - m.hp, 0.0)
		for how in [["attack", 1], ["heavy_attack", 1]]:
			var foes: Array = place.call()
			await frames(4)
			await tap(how[0])
			await frames(130)
			check(lost.call(foes) > 0, "%s %s: %d" % [q.name, how[0], lost.call(foes)])
		for id in q.skills:
			var s: Dictionary = Classes.SKILLS[id]
			if s.type != "active": continue
			var foes: Array = place.call()
			Game.p.binds = [id, "", "", "", "", ""]
			var hp: float = Game.p.hp
			await frames(8)
			await tap("skill_1")
			var most := 0
			var last_at := 0
			var had := 0.0
			for i in 720:
				await get_tree().physics_frame
				var now: float = lost.call(foes)
				if now > had + 0.5:
					had = now
					last_at = i
				most = maxi(most, foes.filter(func(m): return m.hp < 1e6).size())
				if i > 200 and get_tree().get_nodes_in_group("temporary").is_empty(): break
			var good: bool = had > 0 and most >= (1 if id in ["evasive_volley", "open_wounds", "assassinate", "flurry"] else 2)
			if s.power[0] == 0: good = p.boons.size() > 0 or Game.p.hp > hp + 5
			check(good, "    %s: %d damage to %d, over %.1f s%s" % [s.name, had, most, last_at / 60.0, ", " + ", ".join(p.boons.keys()) if p.boons else ""])
		stage.queue_free()

func _platform(job: String) -> Node3D:
	await advanced(job)
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	var stage: Node3D = world().block(0, 0, 120, 120, 58, 60)
	Game.player.global_position = Vector3(0, 60.05, 0)
	Game.player.invuln = 1e6
	Game.cam_yaw = 0.0
	return stage

func _job_tricks() -> void:
	print("What sets them apart")
	var p: Player
	var stage: Node3D
	# Crossbowman: the clip
	stage = await _platform("crossbowman")
	p = Game.player
	var m := dummy("coyote", Vector3(0, 60.1, -6))
	m.def.weight = 0.0
	await frames(4)
	Input.action_press("attack")
	await frames(75)
	check(m.global_position.z < -7, "a bolt knocks it back (%.1f m away)" % -m.global_position.z)
	var empty := false
	for i in 400:
		await get_tree().physics_frame
		if p.loading > 0: empty = true; break
	Input.action_release("attack")
	check(empty and p.clip == 0, "four bolts, then a reload")
	await frames(160)
	check(p.clip == 4, "and it's loaded again")
	# Bowman: the hawk
	stage.queue_free()
	stage = await _platform("bowman")
	p = Game.player
	m = dummy("coyote", Vector3(0, 60.1, -9))
	m.foe = p
	await frames(240)
	check(is_instance_valid(p.hawk) and m.hp < 1e6, "the hawk goes for what's after you (%d)" % (1e6 - m.hp))
	# Longbowman: reach and distance
	stage.queue_free()
	stage = await _platform("longbowman")
	p = Game.player
	m = dummy("coyote", Vector3(0, 60.1, -31))
	await frames(4)
	check(p.mark() == m, "a longbow finds a target 31 m off")
	var hit := func(m: Mob, from: float) -> float:
		var sum := 0.0
		m.ails.clear()
		for i in 25:
			m.global_position = Vector3(0, 60.1, -from)
			var was := m.hp
			Game.stats.crit = 0
			Combat.strike(m, {"mult": 1.0, "light": true}, Game.player.global_position)
			sum += was - m.hp
		return sum / 25
	var near_: float = hit.call(m, 5)
	var far_: float = hit.call(m, 32)
	check(far_ > near_ * 1.3, "and hits harder from there (%d up close, %d far off)" % [near_, far_])
	# Rogue: wounds, and tough enemies
	stage.queue_free()
	stage = await _platform("rogue")
	p = Game.player
	m = dummy("coyote", Vector3(0, 60.1, -2))
	m.def.weight = 1.0
	for i in 12: hit.call(m, 2)
	check(m.wounds() == 10, "ten wounds is the most")
	var hp0 := m.hp
	await frames(125)
	check(m.hp < hp0, "and they keep bleeding (%d in 2 s)" % (hp0 - m.hp))
	var big: float = hit.call(m, 2)
	m.def.hp = 50
	m.hp = 1e5
	m.def.erase("boss")
	check(big > 1.12 * hit.call(m, 2), "more damage to anything tougher")
	# Ninja: shurikens fly faster than the blade swings
	stage.queue_free()
	stage = await _platform("ninja")
	p = Game.player
	var blade := Classes.weapon(Game.p, "tanto")
	var stars := Classes.weapon(Game.p, "tanto", true)
	check(stars.kind == "ranged" and stars.time < blade.time and Classes.combo(Game.p, "tanto").size() < Classes.COMBOS.daggers.size() and blade.time > Classes.WEAPONS.daggers.time and blade.mult > Classes.WEAPONS.daggers.mult, "tanto: slower and harder than daggers, shorter combo, quick shurikens")
	# Stalker: hard to notice, and worse when unseen
	stage.queue_free()
	stage = await _platform("stalker")
	p = Game.player
	m = dummy("coyote", Vector3(0, 60.1, -5))
	m.state = "idle"
	m._t = 1e9
	m.facing = 0.0
	p.global_position = Vector3(0, 60.05, 0)
	await frames(60)
	check(m.unaware(), "a Stalker can stand 5 m in front of a coyote")
	m.global_position = Vector3(0, 60.1, -2.4)
	await frames(30)
	check(not m.unaware(), "but not 2.4 m")
	var seen_: float = hit.call(m, 2)
	m.state = "idle"
	m._t = 1e9
	var was_ := m.hp
	m._alerted = -9.0
	Game.stats.crit = 0
	Combat.strike(m, {"mult": 1.0, "light": true}, p.global_position)
	check(was_ - m.hp > 1.6 * seen_, "unseen, it hurts twice as much (%d, then %d)" % [seen_, was_ - m.hp])
	Game.p.binds[0] = "black_mist"
	Game.p.res = 200.0
	await frames(30)
	await tap("skill_1")
	await frames(40)
	check(p.hidden() and not p.sneaking, "mist hides you like crawling does")
	m.global_position = Vector3(0, 60.1, -9)
	m.state = "idle"
	m._t = 1e9
	await frames(20)
	check(m._senses and m._senses.visible, "and shows you what they can see")
	Input.action_press("move_down")
	await frames(40)
	var pace := Vector2(p.velocity.x, p.velocity.z).length()
	Input.action_release("move_down")
	check(pace > Player.RUN * (1 + Game.stats.speed / 100) * 1.12, "without slowing you down (%.1f m/s)" % pace)
	# Knight: the wall
	stage.queue_free()
	stage = await _platform("knight")
	p = Game.player
	var hurt := func(p: Player) -> float:
		p.revive()
		p.invuln = 0
		p.hurt(300, Vector3(0, 60, 3))
		return Game.stats.hp - Game.p.hp
	var bare: float = hurt.call(p)
	p.grant("wall", 5)
	check(hurt.call(p) < bare * 0.6, "Shield Wall takes the edge off (%d)" % bare)
	check(Game.p.equip.get("off") and Game.p.equip.off.id == "wooden_shield", "and the shield stays on")
	# Bomber: a fuse
	stage.queue_free()
	stage = await _platform("bomber")
	p = Game.player
	m = dummy("coyote", Vector3(0, 60.1, -8))
	m.def.weight = 1.0
	await frames(4)
	await tap("heavy_attack")
	await frames(76)
	var lit := get_tree().get_nodes_in_group("temporary").any(func(n): return n is Shot and n._down >= 0)
	check(lit and m.hp == 1e6, "a heavy bomb lies there first")
	await frames(80)
	check(m.hp < 1e6, "then goes off (%d)" % (1e6 - m.hp))
	m.hp = 1e6
	await tap("attack")
	await frames(60)
	check(m.hp < 1e6, "a cluster bomb bursts on contact (%d)" % (1e6 - m.hp))
	stage.queue_free()

func _treasure() -> void:
	print("Rare drop table")
	var n := 400000
	var tally := {}
	for i in n: for id in Treasure.roll(): tally[id] = tally.get(id, 0) + 1
	for q in Treasure.TABLE: print("        %s 1 in %d, meant to be 1 in %d" % [q[0], n / maxi(1, tally.get(q[0], 0)), Treasure.odds(q[0])])
	var el: int = Treasure.elixirs().reduce(func(t, k): return t + tally.get(k, 0), 0)
	check(absf(el - n / 5000.0) < 40, "elixirs drop 1 in %d" % (n / maxi(1, el)))
	check(absf(n / float(tally.purse_small) / Treasure.odds("purse_small") - 1) < 0.1, "small purses match the bestiary's odds")

func _superior() -> void:
	print("Superior monsters")
	await start("fighter")
	quiet()
	Mob.superior_rate = Monsters.SUPERIOR_RATE
	var up := 0
	var m := Mob.spawn("wolf", {"x": 0, "z": -60, "r": 5})
	for i in 5000:
		m.dress(false)
		m.place()
		up += int(m.superior)
	check(up > 60 and up < 145, "%d of 5000 spawns were Superior" % up)
	m.dress(true)
	check(m.def.name == "Superior Wolf" and m.def.level == Monsters.ALL.wolf.level + 1 and m.def.exp == Monsters.ALL.wolf.exp * 3, "%s, level %d, %d EXP" % [m.def.name, m.def.level, m.def.exp])
	Game.p.exp = 0
	Game.p.level = 40
	Hero.recalc()
	m.hp = 1
	m.damage(50, 0, 0, 0, 0)
	check(Game.p.exp >= Monsters.ALL.wolf.exp * 3 and Game.p.best.wolf.superior == 1, "it pays triple and the bestiary remembers")
	Mob.superior_rate = 0.0

func _alpha() -> void:
	print("The Alpha Wolf")
	await start("fighter")
	quiet()
	var p := Game.player
	Game.p.level = 9
	Hero.recalc()
	_sturdy()
	var a := boss_of("alpha_wolf")
	check(a.def.level == 9 and a.def.size > Monsters.ALL.bear.size, "level 9 and bigger than a bear")
	a.process_mode = Node.PROCESS_MODE_INHERIT
	await warp(-37, -77)
	var seen := {}
	var hurt_by := {}
	for i in 60 * 70:
		await frames(1)
		_sturdy()
		if a.state == "windup": seen[a._move] = 1
		if p._hurt > 0.2 and a.state == "strike": hurt_by[a._move] = 1
		if a.state == "chase" and a._cd < 0.1 and a._moves > 5 and a._fars < 4 and Combat.flat_dist(p.global_position, a.global_position) < 6: await warp(-37 + (9 if a.global_position.x < -37 else -9), -82)
		if i == 1500: a.hp = a.def.hp * 0.68
	check(["swing", "cleave", "howl", "rush", "moonfall", "pounce"].all(func(k): return seen.has(k)), "it uses every attack: " + ", ".join(seen.keys()))
	print("        hurt by ", hurt_by.keys())
	check(Game.mobs.filter(func(m): return m.zone.has("called") and m.id == "wolf").size() == 2, "two wolves answer it")
	# the red ground tells the truth
	var at := Vector3(0, 60, 0)
	var stage := world().block(0, 0, 40, 40, 58, 60)
	for q in [["cone", 7.5, Vector3(0, 60, 5), true], ["cone", 7.5, Vector3(0, 60, -5), false], ["cone", 7.5, Vector3(0, 60, 8.5), false], ["lane", 16.0, Vector3(1.2, 60, 14), true], ["lane", 16.0, Vector3(2.4, 60, 8), false], ["donut", 11.0, Vector3(0, 60, 3), false], ["donut", 11.0, Vector3(0, 60, 8), true]]:
		p.global_position = q[2]
		p.invuln = 0
		p.dead = 0
		Game.p.hp = 1e6
		Mob.zone_hits(q[0], at, q[1], 10, 9, 0.0)
		check((Game.p.hp < 1e6) == q[3], "%s at (%.1f, %.1f): %s" % [q[0], q[2].x, q[2].z, "hit" if q[3] else "safe"])
	stage.queue_free()

func _stalls() -> void:
	print("Merchants and alchemists")
	await start("ranger")
	quiet()
	await _check_counters()
	var menu: Menu = main.menu
	Game.keeper = "tilly"
	Game.p.coins = 100
	Hero.add_item("wolf_pelt", 3)
	menu.open("shop")
	menu._buy_stock("vigor_tonic", 2, 30)
	menu._sell_some({"id": "wolf_pelt", "plus": 0}, 3)
	menu.close()
	check(Hero.count("vigor_tonic") == 4 and Game.p.coins == 100 - 60 + 48, "sells potions and buys pelts")
	for w in Keeper.WHO: for q in Keeper.WHO[w].stock: if q[1] <= Items.sell_price({"id": q[0]}): check(false, "%s could be bought and sold back for profit" % q[0])
	Game.keeper = ""

func _check_counters() -> void:
	var p := Game.player
	var menu: Menu = main.menu
	var keepers: Array = Game.things.filter(func(t): return t is Keeper)
	check(keepers.size() == 2, "%d stalls in %s" % [keepers.size(), WorldMap.id])
	for k in keepers:
		var front: Vector3 = k.global_position + Vector3(0,0,2.6).rotated(Vector3.UP, k._rest)
		await warp(front.x, front.z)
		var before: float = k._stall._lamp.rotation.z
		await frames(6)
		check(not is_equal_approx(before, k._stall._lamp.rotation.z), k.id + " lantern swings")
		var found: bool = p.target == k
		await tap("interact")
		check(found and menu.visible and Game.keeper == k.id, "%s, %s, opens shop" % [k.who.name, k.who.trade])
		for tab in Menu.STALL: menu.go(tab); await get_tree().process_frame
		menu.close()

func _dyes() -> void:
	print("Dyes")
	await start("magician")
	for id in ["iron_cuirass", "leather_boots"]: Hero.add_item(id)
	Game.p.level = 5
	for id in ["iron_cuirass", "leather_boots"]: Hero.equip({"id": id})
	check(not Hero.paint("chest", "dye_frost"), "no dye, no color")
	Hero.add_item("dye_frost")
	Hero.add_item("dye_ember")
	Hero.paint("chest", "dye_frost")
	Hero.paint("feet", "dye_ember")
	Hero.paint("head", "dye_ember")
	var l := Doll.layers(Game.p, false, "base")
	check(l.has("worn/iron_cuirass#2") and l.has("worn/leather_boots#1") and l.has("clothes/magician_head@dye_ember") and l.has("body/magician"), "each piece takes its own dye")
	check(Hero.count("dye_frost") == 1, "and the dye isn't used up")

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
	for m in Game.mobs: if m.zone.has("respawn") and m.id != "alpha_wolf": check(m.global_position.y < 3 and m.global_position.y > 0.5, "%s stands on the cave floor" % m.id)
	check(Game.things.all(func(t): return t is Chest or t is Hoard or t is Portal or not WorldMap.near_cave(t.global_position.x, t.global_position.z)), "nothing else spawned in the mountain")
	print("The Chieftain")
	for cls in Classes.ALL:
		for w in ["gloves"] if cls == "pirate" else Classes.ALL[cls].weapons: # a pirate fights with both at once
			await start(cls)
			if Hero.weapon_type() != w: Hero.swap()
			var hoard: Hoard = Game.things.filter(func(t): return t is Hoard)[0]
			var boss: Mob = boss_of("goblin_chieftain")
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
			var prize := Items.hoard_weapon(cls, w)
			await warp(-145, 33)
			await frames(5)
			await tap("interact")
			await frames(160)
			check(Hero.count(prize) == 1 and Items.ALL[prize].classes.has(cls), "%s with %s gets %s" % [cls, w, Items.ALL[prize].name])
			Hero.equip({"id": prize, "plus": 0})
			check(("weapon/" + prize) in Doll.layers(Game.p, false, "base"), "and it shows in hand")

func world() -> World: return Game.world

func _gathering() -> void:
	print("Gathering")
	await start("thief")
	quiet()
	for k in Game.p.life: Game.p.life[k].lv = 20
	for s in WorldMap.GATHER: await _gather_one(s)

func _gather_one(s: Dictionary) -> void:
	var spec: Dictionary = Life.NODES[s.kind]
	var skill: String = spec.skill
	var ns: Array = Game.things.filter(func(t): return t is GatherNode and t.kind == s.kind and t.dot_range > 1)
	check(ns.size() >= s.count - 1, "%d %s nodes" % [ns.size(), s.kind])
	for n in ns:
		for k in 10:
			var r := 3.4 if skill == "fishing" else 1.6
			await warp(n.global_position.x + sin(k * 0.63) * r, n.global_position.z + cos(k * 0.63) * r)
			await frames(8)
			if Game.player.target != n: continue
			await tap("interact")
			if not Game.player.act: continue
			await frames(20)
			var tool_ok: bool = Game.player.doll.anim == Life.ALL[skill].anim
			var xp: int = Game.p.life[skill].exp
			await frames(280)
			var got: int = Hero.count(spec.item) + (Hero.count(spec.rare) if spec.has("rare") else 0)
			check(tool_ok and Game.p.life[skill].exp > xp and got > 0 and not n.ready_to_use, "%s gives %d %s" % [s.kind, got, spec.item])
			if s.kind in Life.ALL:
				await frames(60 * 13)
				check(n.ready_to_use, "node grew back")
			return
	check(false, "could not use any %s node" % s.kind)

func _digging() -> void:
	print("Digging")
	var spots: Array = Game.things.filter(func(t): return t is DigSpot)
	for k in Game.p.life: Game.p.life[k].lv = 20
	check(spots.size() == WorldMap.DIG.values().reduce(func(a, b): return a + b, 0), "%d dig spots" % spots.size())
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
	for a in Doll.PLAYER_ANIMS:
		if Doll.PLAYER_ANIMS[a][0] in ["thrust","swing","sweep","archery","blades"]: continue # Class-specific poses, tested in player_motion.
		check(Doll.textures(Game.p, a, 4).size() >= geared.size() - 2, "gear shows during " + a)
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

# ---------- The Sunscar ----------
func cross(map: String) -> void:
	var out := Portal.exit(map, "homeward" if map == "sunscar" else "sunward")
	Game.travel.emit(map, out[0], out[1])
	await frames(3)
	while main.crossing: await frames(1)
	await frames(5)

func veteran(cls: String, lv := 12) -> void:
	await start(cls)
	Game.p.level = lv
	Hero.recalc()
	Game.p.hp = Game.stats.hp

func _to_the_desert() -> void:
	print("Through the portal")
	await veteran("fighter")
	quiet()
	await warp(2.5, 3)
	var off := 0.0
	for w in [[30, 2], [48, 18], [70, 22], [92, 16], [112, 20], [131, 12.4]]: off = maxf(off, await walk(w[0], w[1]))
	check(off < 1.0, "the road east (off by %.1f)" % off)
	check(WorldMap.id == "hearthlands", "still home before the arch")
	Input.action_press("move_up")
	Game.cam_yaw = -PI / 2
	for i in 200:
		if main.crossing: break
		await frames(1)
	Input.action_release("move_up")
	while main.crossing: await frames(1)
	await frames(10)
	check(WorldMap.id == "sunscar" and Game.playing, "walking into the arch takes you to %s" % WorldMap.NAME)
	check(Game.p.map == "sunscar" and Game.player.global_position.x < -125, "and puts you at its gate")
	await frames(120)
	check(WorldMap.id == "sunscar", "without bouncing you back")

func _desert_sights() -> void:
	print("Desert roads")
	world().weather.process_mode = Node.PROCESS_MODE_DISABLED # storms bring beetles, which would knock the walker about
	quiet()
	var town := [[-110, 13], [-88.5, 14.5], [-64, 8]]
	for q in {"oasis": [[-36, -14], [10, -25]], "pyramid": [[-36, -14], [10, -25], [42, -16], [66, -9.5]], "needles": [[-36, -14], [-40, -34], [-44, -54]], "carrion": [[-60, 36], [-54, 70]], "sea": [[-36, -14], [10, -25], [22, -46], [30, -76]],
		"court": [[-36, -14], [10, -25], [42, -16], [58, 20], [64, 46], [77, 65]], "gilded": [[-60, 36], [-54, 72], [-18, 88], [16, 99]], "cut": [[-36, -14], [10, -25], [42, -16], [66, -56], [96, -76], [107, -92]]}.values():
		await warp(-130, 10)
		var off := 0.0
		for w in town + q: off = maxf(off, await walk(w[0], w[1]))
		check(off < 1.2, "road to %s (off by %.1f)" % [q[-1], off])
	for q in {"gardens": [[-85.4, -12], [-97, -34], [-110, -60]], "lookout": [[-88, 24], [-102, 50], [-114.5, 79]]}.values():
		await warp(-89, 13)
		var off := 0.0
		for w in q: off = maxf(off, await walk(w[0], w[1]))
		check(off < 1.2, "road to %s (off by %.1f)" % [q[-1], off])
	await _water()
	var p := Game.player
	print("Broken Lookout")
	quiet()
	await warp(-111, 99)
	for q in [[4.4, 2.6], [4.4, -0.6], [3.6, -3.2], [0.9, -0.2]]: await walk(-118 + q[0], 92 + q[1], 3.0, 400)
	var y := p.global_position.y - WorldMap.height(-118, 92)
	check(y > 4.1, "lookout top (height %.1f)" % y)
	for c in Game.things.filter(func(t): return t is Chest and not Game.p.chests.has(t.data.id)):
		for k in 8:
			p.global_position = c.global_position + Vector3(sin(k * 0.8) * 1.2, 0.3, cos(k * 0.8) * 1.2)
			await frames(12)
			if p.target == c: break
		await tap("interact")
		check(Game.p.chests.has(c.data.id), "chest " + c.data.id)
		await frames(100)

func _water() -> void:
	print("The sunken chest")
	await warp(10, -13)
	await walk(10, 9.5, 0, 700)
	var p := Game.player
	check(p.swimming and absf(p.global_position.y - (WorldMap.WATER - Player.FLOAT)) < 0.4, "you float (y %.1f)" % p.global_position.y)
	check(p.doll.anim == "tread", "Tread at rest")
	Input.action_press("roll")
	await frames(30)
	check(p.doll.anim == "dive", "Head-first descent")
	var ally := Ally.new(2, Game.p.duplicate(true))
	add_child(ally)
	ally.hear(p.portrait())
	check(ally.swimming and ally.doll.anim == "dive" and ally.doll.fixed == p.doll.fixed, "Ally matches dive frame")
	ally.free()
	await frames(120)
	check(p.diving() and world().mood.dive > 0.9, "C dives, and the light changes")
	check(main.camera.global_position.y < WorldMap.WATER, "the camera follows you down")
	await frames(90)
	check(p.global_position.y < -9.5 and p.air < Player.LUNGS - 2 and p.air > 8, "bottom of the shaft at %.1f m with %.0f s of air" % [WorldMap.WATER - p.global_position.y, p.air])
	Input.action_release("roll")
	await frames(2)
	await tap("interact")
	check(Game.p.chests.has("c_oasis"), "the drowned chest opens")
	Input.action_press("roll")
	await frames(120)
	Input.action_release("roll")
	check(Hero.count("drowned_pearl") == 1, "and its pearl reaches your bag")
	Input.action_press("jump")
	await frames(25)
	check(p.doll.anim == "rise", "Swim upwards")
	await frames(205)
	Input.action_release("jump")
	await frames(60)
	check(not p.diving() and p.air > 10, "Space brings you back up")
	await walk(-13, -4, 0, 900)
	check(not p.swimming and p.global_position.y > WorldMap.WATER, "and you can walk out")
	await warp(10, 10)
	p.air = 1.0
	Input.action_press("roll")
	await frames(240)
	check(Game.p.hp < Game.stats.hp * 0.9, "running out of air hurts")
	Input.action_release("roll")
	await warp(-128, 20)

func _pyramid() -> void:
	print("Pyramid of the Sunken King")
	quiet()
	var heard := []
	var listen := func(a, b, _c): heard.append(a + ": " + b)
	Game.banner.connect(listen)
	await warp(64, -9.5)
	await frames(90)
	check(world().mood.inside == 0.0, "daylight outside")
	for q in [[74, -8, ""], [84, -8, "antechamber"], [86, -21, "north stair"], [86, -34, "embalmers' room"], [99, -34, "north hall"], [112, -31.5, "hall of pillars"], [125, -34, "north hall"], [138, -34, "guards' vault"], [138, -21, "east hall"], [138, -10.5, "long gallery"], [138, 6, "treasury hall"], [138, 15, "treasury"], [138, 0, "treasury hall"], [136, -8, "long gallery"], [127, -8, "inner landing"], [127, 9, "inner landing"], [121, 9, "inner hall"], [112, 7.6, "hall of the dead"], [103, 9, "inner hall"], [97, 9, "west landing"], [97, -6, "west stair"], [97, -22, "last landing"]]:
		var off := await walk(q[0], q[1], 0, 900)
		if q[2] == "":
			check(off < 1.5, "the front door is open")
			continue
		var up := world().ray(Game.player.global_position + Vector3.UP, Game.player.global_position + Vector3.UP * 16)
		var eye: Vector3 = main.camera.global_position
		check(off < 1.5 and up and WorldMap.roofed(q[0], q[1]), "%s (off by %.1f, ceiling %.1f m up)" % [q[2], off, up.position.y - Game.player.global_position.y if up else -1.0])
		check(eye.y < WorldMap.ceiling(eye.x, eye.z) + 0.5, "camera stays under the ceiling")
	Game.banner.disconnect(listen)
	check(heard.any(func(q): return "entered a dungeon" in q) and world().mood.inside > 0.9, "it announces itself and goes dark")
	check(Game.player.global_position.y > 17, "you've climbed %.0f m inside" % Game.player.global_position.y)
	var top := 0.0
	for q in [[104, -22], [121, -22], [124, -19], [112, -8]]: top = maxf(top, await walk(q[0], q[1], 0, 900))
	await frames(60)
	check(top < 1.5 and Game.player.global_position.y > 28 and not WorldMap.inside(Game.player.global_position) and world().mood.inside < 0.05, "and out onto the summit in daylight (%.1f m up)" % Game.player.global_position.y)
	await warp(127, -8)
	Game.player.global_position.y = 29
	await frames(60)
	check(Game.player.global_position.y > 28 and not WorldMap.inside(Game.player.global_position), "the summit is solid over the rooms below")
	for k in ["rogue", "ranger", "tank", "mage", "chieftain"]: check(Game.mobs.any(func(m): return m.id == "sandgoblin_" + k and WorldMap.near_cave(m.global_position.x, m.global_position.z)), "Sand Goblin %s lives there" % k)
	for m in Game.mobs: if m.zone.has("respawn") and m.id != "sphinx" and absf(m.global_position.y - WorldMap.ground(m.global_position.x, m.global_position.z)) > 0.6: check(false, "%s stands on the floor" % m.id)
	check(Game.things.all(func(t): return t is Chest or t is Hoard or not WorldMap.near_cave(t.global_position.x, t.global_position.z) or t is Waystone), "nothing else spawned on the pyramid")

## Enough health to stand there and take it.
func _sturdy() -> void:
	Game.stats.hp = 1e6
	Game.p.hp = 1e6

func boss_of(id: String) -> Mob: return Game.mobs.filter(func(m): return m.id == id)[0]

func _warlord() -> void:
	print("The Sand Goblin Chieftain")
	for cls in Classes.ALL:
		for w in ["gloves"] if cls == "pirate" else Classes.ALL[cls].weapons:
			await veteran(cls, 14)
			if Hero.weapon_type() != w: Hero.swap()
			await cross("sunscar")
			var boss := boss_of("sandgoblin_chieftain")
			var hoard: Hoard = Game.things.filter(func(t): return t is Hoard)[0]
			await warp(112, 2)
			Game.player.invuln = 999
			await frames(60)
			if cls == "fighter":
				var calm: float = boss.def.speed
				check(boss.grow == 1.0 and boss.power == 1.0, "he starts at his own size")
				boss.damage(roundi(boss.def.hp * 0.52), 0, 0, 0, 0)
				var drank := false
				for i in 420:
					await frames(1)
					drank = drank or boss.state == "drink"
					if boss.grow >= 2.0: break
				check(drank, "at half health he stops to drink")
				check(boss.grow == 2.0 and boss.doll.size == 2.0 and boss.power == 2.0 and boss.haste == 1.5, "then doubles in size and damage, and speeds up from %.1f to %.1f" % [calm, calm * boss.haste])
				Game.player.invuln = 0
				_sturdy()
				var lost := 0.0
				for i in 900:
					var was: float = Game.p.hp
					await frames(1)
					lost = maxf(lost, was - Game.p.hp)
				check(lost > 0, "he lands hits at that size (hardest %d)" % lost)
				Game.player.invuln = 999
			boss.damage(99999, 0, 0, 0, 0)
			await frames(160)
			check(hoard.visible and hoard.ready_to_use, "the hoard rises")
			var prize := Items.hoard_weapon(cls, w, "sandgoblin_chieftain")
			await warp(117.2, -8)
			await frames(5)
			await tap("interact")
			await frames(170)
			check(Hero.count(prize) == 1 and Items.ALL[prize].classes.has(cls), "%s with %s gets %s" % [cls, w, Items.ALL[prize].name])
			Hero.equip({"id": prize, "plus": 0})
			check(("weapon/" + prize) in Doll.layers(Game.p, false, "base"), "and it shows in hand")
			if cls == "fighter":
				Game.player.invuln = 9999
				await warp(66, 0)
				var t := 0
				while not boss.alive() and t < 60 * 100:
					await frames(30)
					t += 30
				check(t > 60 * 35 and t < 60 * 80, "he is back after %d s" % (t / 60))
				check(boss.grow == 1.0 and boss.power == 1.0, "at normal size again")

func _desert_tricks() -> void:
	print("Desert monsters")
	await veteran("ranger", 14)
	await cross("sunscar")
	world().weather.process_mode = Node.PROCESS_MODE_INHERIT
	var p := Game.player
	var alone := func(id: String) -> Mob:
		var m := boss_of(id)
		for o in Game.mobs: o.process_mode = Node.PROCESS_MODE_INHERIT if o == m else Node.PROCESS_MODE_DISABLED
		return m
	var w: Mob = alone.call("sand_worm")
	p.invuln = 0
	_sturdy()
	await warp(w.global_position.x, w.global_position.z + 6)
	var saw := {}
	var hp: float = Game.p.hp
	for i in 700:
		await frames(1)
		saw[w.state] = true
		if w.state == "chase" and not saw.has("safe"):
			saw.safe = true
			var had := w.hp
			Combat.strike(w, {"mult": 50.0}, p.global_position)
			check(w.hp == had, "a buried worm can't be hit")
		if w.state == "recover": break
	check(saw.has("windup") and w.state == "recover" and w.hittable(), "it surfaces and can be hit")
	check(Game.p.hp < hp - 20, "standing in the ring hurts")
	var c: Mob = alone.call("cactoid")
	check(c.dormant(), "cactoids pose as cacti")
	await warp(c.global_position.x, c.global_position.z + 3)
	hp = Game.p.hp
	var needles := 0
	for i in 400:
		await frames(1)
		needles = maxi(needles, get_tree().get_nodes_in_group("temporary").filter(func(n): return n is Shot).size())
	check(needles >= 8 and not c.dormant(), "until you're close, then needles (%d)" % needles)
	var v: Mob = alone.call("vulture")
	check(v.air > 1, "vultures hover (%.1f m)" % v.air)
	var g: Mob = alone.call("sandgoblin_rogue")
	var dodged := 0
	for i in 40:
		g._spry = 0
		g.state = "chase"
		if g.evades(0): dodged += 1
	check(dodged > 5 and dodged < 28, "Sand Goblin rogues flip away from %d of 40 hits" % dodged)
	var m: Mob = alone.call("sandgoblin_mage")
	p.invuln = 999
	await warp(m.global_position.x + 3, m.global_position.z)
	saw = {}
	for i in 900:
		await frames(1)
		saw[m._move] = true
	check(saw.has("hex"), "mages call up the sand")
	print("Skills and teamwork")
	var used := {}
	var floor_ := world().block(0, 0, 60, 60, 58, 60) # goblins fight here, clear of the pyramid's walls
	for id in ["cactoid", "vulture", "sand_worm", "golden_beetle", "sandgoblin_rogue", "sandgoblin_ranger", "sandgoblin_tank", "sandgoblin_mage"]:
		var a: Mob = alone.call(id)
		var pal: Mob = null
		_sturdy()
		p.invuln = 0
		var indoors: bool = id.begins_with("sandgoblin")
		if indoors: a._home = Vector3(0, 60, 0)
		await warp(a._home.x + 5, a._home.z)
		a.global_position = a._home + Vector3.UP * 0.2
		if id in ["sandgoblin_tank", "sandgoblin_mage"]: # these two help a friend
			pal = Game.mobs.filter(func(q): return q.id.begins_with("sandgoblin") and q != a and q.alive() and not q.def.has("boss"))[0]
			pal.global_position = a.global_position + Vector3(1.5, 0.2, 0)
			pal.hp = pal.def.hp * 0.5
		used[id] = {}
		for i in 1700:
			if i % 240 == 0:
				if indoors: a.global_position = Vector3(0, 60.1, 0)
				p.global_position = Vector3(a.global_position.x + 5 * cos(i), 60.1 if indoors else WorldMap.height(a.global_position.x + 5 * cos(i), a.global_position.z + 5 * sin(i)) + 0.1, a.global_position.z + 5 * sin(i))
			a.hp = a.def.hp
			if a.state in ["idle", "walk", "home"]: a.join()
			if pal: pal.state = "chase"; pal.warded = minf(pal.warded, 0.1); pal.spurred = minf(pal.spurred, 0.1)
			await frames(1)
			if a._art: used[id][a._move] = true
			for q in a._rest.size(): if used[id].has(a.def.arts[q].move) and not a._art: a._rest[q] = 5.0 # let the others have a turn
			if used[id].size() >= a.def.arts.size(): break
		check(used[id].size() == a.def.arts.size(), "%s uses %s" % [a.def.name, used[id].keys()])
	floor_.queue_free()
	for o in Game.mobs: o.process_mode = Node.PROCESS_MODE_DISABLED
	var crew := Game.mobs.filter(func(q): return q.id in ["sandgoblin_rogue", "sandgoblin_tank"]).slice(0, 4)
	var stage := world().block(0, 0, 30, 30, 58, 60)
	p.global_position = Vector3(0, 60.1, 0)
	for i in crew.size():
		crew[i].process_mode = Node.PROCESS_MODE_INHERIT
		crew[i].global_position = Vector3(8 + i, 60.1, i - 2)
		crew[i]._home = crew[i].global_position
		crew[i].hp = crew[i].def.hp
		crew[i].state = "idle"
	Combat.strike(crew[0], {"mult": 0.1, "knock": 0.0}, p.global_position)
	check(crew.all(func(q): return q.fighting()), "hit one and the whole team comes")
	var widest := 0.0
	var together := 0
	for i in 500:
		await frames(1)
		_sturdy()
		var angles := crew.map(func(q): return Combat.angle_to(p.global_position, q.global_position))
		for a in angles: for b in angles: widest = maxf(widest, absf(angle_difference(a, b)))
		together = maxi(together, crew.filter(func(q): return q.state in ["windup", "strike"]).size())
	check(widest > 2.0, "they spread out to surround you (%d degrees apart)" % rad_to_deg(widest))
	check(together >= 1 and together <= 3, "and take turns, %d at most at once" % together)
	print("Wounds and level gaps")
	var hurt: Mob = crew[0]
	hurt.hp = hurt.def.hp * 0.4
	p.global_position = Vector3(20, 60.1, 20)
	hurt.calm()
	await frames(300)
	check(hurt.hp <= hurt.def.hp * 0.4, "monsters keep their wounds when they give up")
	stage.queue_free()
	for q in crew: q.place()
	Game.p.level = 4
	check(Monsters.hurts(13) > 2.4 and Monsters.shrugs(13) < 0.25, "nine levels up, a monster hits %.1fx as hard and takes %d%% damage" % [Monsters.hurts(13), 100 * Monsters.shrugs(13)])
	Game.p.level = 13
	check(Monsters.hurts(13) == 1.0 and Monsters.shrugs(10) == 1.0, "and nothing changes at your own level")
	Game.p.level = 14
	print("Sandstorm")
	await warp(-20, 40)
	var s := boss_of("sphinx")
	s.process_mode = Node.PROCESS_MODE_INHERIT
	await warp(84, 66)
	p.invuln = 999
	await frames(60)
	check(s.fighting(), "the Sphinx wakes")
	saw = {}
	for i in 1500:
		await frames(1)
		saw[s._move] = true
		if i % 200 == 100: await warp(84 + 9 * sin(i), 72 + 9 * cos(i))
	check(saw.has("pounce") and saw.has("gaze"), "it pounces and breathes fire (%s)" % [saw.keys()])
	s.damage(roundi(s.def.hp * 0.55), 0, 0, 0, 0)
	for i in 300:
		await frames(1)
		if world().weather.blowing: break
	check(world().weather.blowing, "at half health it calls a storm")
	await warp(-20, 40)
	await frames(60 * 8)
	check(world().mood.storm > 0.9 and world().env.fog_depth_end < 40, "dust closes in")
	check(world().weather.gust(p.global_position).length() > 0.3, "wind pushes you")
	check(world().weather.gust(Vector3(-86, 1, 14)) == Vector3.ZERO and world().weather.gust(Vector3(86, 1, -8)) == Vector3.ZERO, "but not in town or the pyramid")
	check(Game.mobs.filter(func(q): return q.zone.has("once")).size() >= 3, "golden beetles come up")
	world().weather._left = 0.1
	await frames(60 * 7)
	check(world().mood.storm == 0.0, "and it clears")
	check(PaperDoll.beast("slime", 0, 64) != null and Doll.creature_sheet("giant_rat") == Doll.creature_sheet("giant_rat") and Doll._sheets.has("giant_rat"), "creatures from other maps stay loaded for the bestiary")
	print("Level 10 trades")
	quiet()
	for q in WorldMap.GATHER:
		var spec: Dictionary = Life.NODES[q.kind]
		var ns: Array = Game.things.filter(func(t): return t is GatherNode and t.kind == q.kind)
		check(ns.size() >= q.count - 2, "%d of %s" % [ns.size(), spec.node])
		var done := false
		for n in ns:
			for k in 12:
				var r := 3.4 if spec.skill == "fishing" else 1.6
				await warp(n.global_position.x + sin(k * 0.52) * r, n.global_position.z + cos(k * 0.52) * r)
				await frames(8)
				if p.target != n: continue
				Game.p.life[spec.skill].lv = spec.need - 1
				await tap("interact")
				var refused := p.act.is_empty()
				Game.p.life[spec.skill].lv = spec.need
				await tap("interact")
				if not p.act: continue
				await frames(330)
				done = Hero.count(spec.item) + Hero.count(spec.get("rare", "none")) > 0
				check(refused and done, "%s needs %s %d, then gives %s" % [spec.node, spec.skill, spec.need, spec.item])
				break
			if done: break
		if not done: check(false, "could not use any " + q.kind)
	Game.p.life.digging.lv = 10
	var spots: Array = Game.things.filter(func(t): return t is DigSpot)
	check(spots.size() == WorldMap.DIG.values().reduce(func(a, b): return a + b, 0) and spots.all(func(t): return WorldMap.DIG.has(t.kind) and t.global_position.y > WorldMap.WATER and not WorldMap.near_cave(t.global_position.x, t.global_position.z)), "%d buried caches on open ground" % spots.size())
	var coins: int = Game.p.coins
	await warp(spots[0].global_position.x, spots[0].global_position.z + 1.4)
	await frames(10)
	await tap("interact")
	await frames(420)
	check(Game.p.coins > coins + 1000, "a cache pays out")
	var tier := Items.upgrade_cost(0, "dynasty_khopesh")
	check(tier.mats.has("sunsteel_ore") and Items.upgrade_cost(0, "training_sword").mats.has("copper_ore"), "level 10 weapons use desert materials")
	check(Items.sold_here("sunsteel_helm") and not Items.sold_here("iron_helm"), "Zahra sells sunsteel")
	var menu: Menu = main.menu
	menu.open("shop")
	for k in Menu.SHOP: menu.go(k); await get_tree().process_frame
	menu.close()

func _coming_and_going() -> void:
	print("Between maps")
	await warp(-100, 30)
	Game.save()
	var id: String = Game.p.id
	var s: Dictionary = Game.saves().filter(func(q): return q.id == id)[0]
	check(s.map == "sunscar", "the save remembers the map")
	main.stop()
	while WorldMap.id != "hearthlands": await frames(1)
	await frames(10)
	check(true, "the title goes back to Hearthmere")
	main.play(Game.upgrade(s))
	while not Game.playing: await frames(1)
	await frames(5)
	check(WorldMap.id == "sunscar" and Combat.flat_dist(Game.player.global_position, Vector3(-100, 0, 30)) < 1.5, "Continue puts you back in the desert")
	Game.p.way = "hearthmere"
	Game.player.invuln = 0
	Game.player.hurt(1e7, Vector3.ZERO)
	await frames(200)
	while main.crossing: await frames(1)
	await frames(10)
	check(WorldMap.id == "hearthlands" and Game.player.dead <= 0 and Game.player.global_position.length() < 20, "falling takes you to your waystone, even on another map")
	check(Game.mobs.all(func(m): return m.id != "vulture") and Game.mobs.size() > 40, "with the right monsters around")
	await cross("sunscar")
	await cross("hearthlands")
	check(Combat.flat_dist(Game.player.global_position, Vector3(134.5, 0, 12)) < 1.5, "and the portal works both ways")
