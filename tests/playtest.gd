extends Node
const Estate = preload("res://things/estate.gd")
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
	Life.wakes = 0.0
	main._deeds = 1e9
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
	if "--estate" in OS.get_cmdline_user_args():
		await _homestead()
		print("ESTATE: %d problems" % fails)
		await _finish()
		return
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
	if "--news" in OS.get_cmdline_user_args():
		await _news()
		end()
		print("NEWS: %d problems" % fails)
		await _finish()
		return
	if "--field" in OS.get_cmdline_user_args():
		await _field()
		end()
		print("FIELD: %d problems" % fails)
		await _finish()
		return
	if "--places" in OS.get_cmdline_user_args():
		await _mine()
		await _course()
		await _pets()
		end()
		print("PLACES: %d problems" % fails)
		await _finish()
		return
	if "--dungeons" in OS.get_cmdline_user_args():
		await _dungeons()
		await _no_falling_out()
		end()
		print("DUNGEONS: %d problems" % fails)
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
	if "--sandband" in OS.get_cmdline_user_args():
		await _sandband()
		end()
		print("SAND BAND: %d problems" % fails)
		await _finish()
		return
	if "--desert-attacks" in OS.get_cmdline_user_args():
		await _desert_attacks()
		end()
		print("DESERT ATTACKS: %d problems" % fails)
		await _finish()
		return
	if "--chief" in OS.get_cmdline_user_args():
		await _chief()
		if "--arena" not in OS.get_cmdline_user_args(): await _boss_warren()
		end()
		print("CHIEF: %d problems" % fails)
		await _finish()
		return
	if "--encores" in OS.get_cmdline_user_args():
		await _second_acts()
		end()
		print("ENCORES: %d problems" % fails)
		await _finish()
		return
	if "--worm" in OS.get_cmdline_user_args():
		await _worm()
		end()
		print("WORM: %d problems" % fails)
		await _finish()
		return
	if "--warlord" in OS.get_cmdline_user_args():
		await _warlord()
		end()
		print("WARLORD: %d problems" % fails)
		await _finish()
		return
	if "--sphinx" in OS.get_cmdline_user_args():
		await _sphinx()
		end()
		print("SPHINX: %d problems" % fails)
		await _finish()
		return
	if "--alpha" in OS.get_cmdline_user_args():
		await _alpha()
		end()
		print("ALPHA: %d problems" % fails)
		await _finish()
		return
	if "--starters" in OS.get_cmdline_user_args():
		await _starters()
		end()
		print("STARTERS: %d problems" % fails)
		await _finish()
		return
	if "--movement" in OS.get_cmdline_user_args():
		await _movement()
		end()
		print("MOVEMENT: %d problems" % fails)
		await _finish()
		return
	if "--pirates" in OS.get_cmdline_user_args():
		await _jobs(["brawler","gunslinger","bomber"])
		end()
		print("PIRATES: %d problems" % fails)
		await _finish()
		return
	if "--mages" in OS.get_cmdline_user_args():
		await _jobs(["blaze_mage","blitz_mage","cleric"])
		end()
		print("MAGES: %d problems" % fails)
		await _finish()
		return
	if "--thieves" in OS.get_cmdline_user_args():
		await _jobs(["rogue","ninja","stalker"])
		end()
		print("THIEVES: %d problems" % fails)
		await _finish()
		return
	if "--rangers" in OS.get_cmdline_user_args():
		await _jobs(["crossbowman","bowman","longbowman"])
		end()
		print("RANGERS: %d problems" % fails)
		await _finish()
		return
	if "--fighters" in OS.get_cmdline_user_args():
		await _jobs(["knight","spearman","berserker"])
		end()
		print("FIGHTERS: %d problems" % fails)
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
	await _dungeons()
	await _gathering()
	await _digging()
	await _news()
	await _gear_and_shop()
	await _saving()
	await _to_the_desert()
	await _desert_sights()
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

func _starters() -> void:
	var ranges := {"shield_bash":2.9,"whirlwind":2.6,"piercing_shot":8.0,"arrow_rain":6.4,
		"shadowstep":5.0,"fan_of_knives":4.0,"fireball":6.7,"frost_nova":3.4,
		"cannonball":9.5,"anchor_slam":3.2}
	for cls in Classes.ALL:
		await start(cls)
		quiet()
		var p := Game.player
		var stage := world().block(0,0,90,90,58,60)
		for id in Classes.ALL[cls].skills:
			if not ranges.has(id): continue
			for mob in Game.mobs: mob.queue_free()
			Game.mobs.clear()
			p.global_position=Vector3(0,60.1,0)
			p.velocity=Vector3.ZERO
			p.facing=PI
			p.invuln=100
			Game.cam_yaw=0
			Game.p.res=Game.stats.res
			Game.p.skills[id]=1
			Game.p.binds=[id,"","","","",""]
			var target := dummy("coyote",Vector3(0,60.1,-ranges[id]))
			await frames(10)
			var hits := 0
			var hp := target.hp
			var posed := false
			await tap("skill_1")
			for i in 138:
				await frames(1)
				if target.hp<hp: hits+=1
				hp=target.hp
				if p.doll.anim==JobSkills.STARTER_MOVES[id]: posed=true
			check(posed and hits>0,id+" pose and damage ("+str(hits)+" hits)")
			if id=="arrow_rain": check(hits==Skills.WAVES,"Six rain impacts")
			check(not Game.fx.get_children().any(func(n): return n is Fx.StarterArt),id+" effects retire")
		stage.queue_free()

func _movement() -> void:
	var skills := {"fighter":"leap","ranger":"cartwheel","thief":"flash_step","magician":"blink","pirate":"recoil"}
	for cls in skills:
		await start(cls)
		quiet()
		var stage := world().block(0,0,90,90,58,60)
		var p := Game.player
		var id: String = skills[cls]
		Game.p.skills[id] = 1
		Game.cam_yaw = 0.0
		p.global_position = Vector3(0,60.1,0)
		p.velocity = Vector3.ZERO
		p.facing = PI/2
		await frames(10)
		var seen := {}
		var highest := p.global_position.y
		for i in 135:
			if i==5 or (i==21 and id!="leap"): Input.action_press("jump")
			if (i==8 and id!="leap") or i==27: Input.action_release("jump")
			if i==14: Input.action_press("move_right")
			if i==55: Input.action_release("move_right")
			await frames(1)
			highest = maxf(highest,p.global_position.y)
			for art in Game.fx.get_children():
				if art is Fx.MovementArt and not seen.has(art.kind):
					seen[art.kind] = art.vertices.size()>0 and art.shades.size()==art.vertices.size()
		var expected: Array = {"leap":["charge","leap","landing"],"blink":["blink_in","blink_out"],"recoil":["recoil","tumble"]}.get(id,[id])
		check(expected.all(func(k): return seen.get(k,false)),id+" effects "+str(seen.keys()))
		check(highest>60.5 and p.is_on_floor() and p.wheel==0 and not p.tumble,id+" lands upright")
		check(not Game.fx.get_children().any(func(n): return n is Fx.MovementArt),id+" effects retire")
		if id=="blink":
			check(not Utility.blink(p),"Blink respects cooldown")
			p.cooldowns.clear()
			await tap("jump")
			await frames(11)
			var y := p.global_position.y
			await tap("jump")
			check(p.global_position.y>y+4.5,"Stationary aerial Blink goes up")
		if id=="cartwheel":
			Utility.cartwheel(p)
			await frames(3)
			var wheel := Game.fx.get_child(-1) as Fx.MovementArt
			Game.cam_yaw += PI
			await frames(3)
			check(wheel!=null and p.doll.anim=="cartwheel" and p.doll.flip==0 and is_equal_approx(wheel.rotation.y,p._visual_heading()),"Wheel trail keeps its direction when the camera turns")
			Game.cam_yaw = 0
			await frames(40)
			JobSkills.evasive_volley(p,1,1,null)
			await frames(3)
			check(p.doll.flip*Player.flip_sign(p.facing,true)>0,"Evasive Volley still flips backward")
		stage.queue_free()

func _roads() -> void:
	print("Walking every road")
	await start("fighter")
	quiet()
	for q in {"meadow": [[2, -30], [2, -50]], "ruins": [[30, 2], [56, -9]], "flats": [[-26, -14], [-48, -36]], "grove": [[-28, 14], [-46, 29]], "quarry": [[14, 26], [22, 46], [42, 44], [54, 48]], "glade": [[30, 2], [56, -9], [54, -36], [58, -62]],
		"duskwood": [[2, -30], [2, -54], [0, -82], [-4, -110]], "hollow": [[2, -30], [2, -54], [0, -82], [-4, -112], [-38, -108], [-68, -112]], "rise": [[2, -30], [2, -54], [0, -82], [-4, -112], [30, -112], [58, -117]], "cave": [[-28, 14], [-47, 30], [-66, 24], [-80, 22], [-90, 22]]}.values():
		var out := Vector2(q[0][0], q[0][1]).normalized() * 6.4 # clear of the portal in the middle
		await warp(out.x, out.y)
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
				if a == "heavy_attack" and Game.player.has_shield(): Hero.unequip("off") # or it would be a block
				await tap(a)
				await frames(100)
				out.append(int(was - maxf(m.hp, 0)))
				check(m.hp < was, "%s %s %s" % [cls, w, a])
				await frames(40)
			print("        damage: ", out)

## Fights `kills` of one monster by walking up and holding attack, no dodging, potions or skills. Returns [kills, seconds, lowest health].
func brawl(cls: String, id: String, kills: int, level := 1, gear := [], seconds := 150, careful := false) -> Array:
	await start(cls)
	if level >= 10: gear = gear + [Spoils.weapons("tomb" if level >= 20 else "warren", Game.p).filter(func(k): return Items.ALL[k].weapon == Hero.weapon_type())[0]]
	if not WorldMap.SPAWNS.any(func(q): return q.mob == id): await cross("jadewood" if level >= 20 else "sunscar")
	Game.p.level = level
	if level >= 20: Hero.advance(Jobs.of(cls)[0])
	for g in gear: Hero.add_item(g); Hero.equip({"id": g, "plus": 0})
	Hero.recalc()
	Game.p.hp = Game.stats.hp
	var roll_t := 0
	var drink := "spirit_potion" if level >= 20 else "greater_potion" if level >= 10 else "health_potion"
	if careful:
		Hero.add_item(drink, 5)
		Game.p.equip.main.plus = 3 if level < 20 else 4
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
	await enter("warren")
	quiet()
	await frames(200)
	var ceil_ := WorldMap.ceiling(p.global_position.x, p.global_position.z)
	check(Utility.above(p.global_position) == null or Utility.above(p.global_position).y + 1.6 < ceil_, "never blinks into a ceiling")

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
	var before := p.doll.fixed
	Game.cam_yaw = PI
	await frames(4)
	check(p.doll.anim=="cartwheel" and p.doll.flip==0 and p.doll.fixed>before, "Camera turn preserves cartwheel direction")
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
	check(Hero.count("grilled_trout") == 3 and Hero.count("lake_trout") == 0 and Game.p.life.cooking.exp == (48 if Game.p.life.cooking.lv == 1 else 48 - Life.need(1)), "three trout cooked over oak")
	Game.p.hp = 20.0
	await tap("heal")
	check(Game.p.hp > 65 and Hero.count("grilled_trout") + Hero.count("health_potion") == 5, "and R eats or drinks what you have")

## Scuffles against dungeon walls, which used to squeeze you out under the floor.
func _no_falling_out() -> void:
	print("Staying in the world")
	await start("thief")
	await enter("warren")
	Game.p.skills.shadowstep = 1
	Game.p.binds[0] = "shadowstep"
	Game.stats.atk = 1.0
	var p := Game.player
	var inside: Array = Game.mobs.filter(func(m): return not Game.delve.pit(m._home.x, m._home.z, -3.0) and not m.zone.has("horn"))
	for m in Game.mobs: m.hp = 1e9
	var fell := 0
	var spots := inside.map(func(m): return m._home)
	for run in 70:
		p.global_position = spots[run % spots.size()] + Vector3(randf_range(-2, 2), 0.2, randf_range(-2, 2))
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
	check(Life.RARE_FISH.size() > 5 and not Player.HEALS.is_empty() and not Player.TONICS.is_empty(), "the tables made from the item list aren't empty: %d rare fish, %d healing, %d restoring" % [Life.RARE_FISH.size(), Player.HEALS.size(), Player.TONICS.size()])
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
	for i in 6000:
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
	check(cuts > 150 and cuts < 400, "about %d cuts to reach level 100" % cuts)
	# sockets
	p.coins = 0
	check(Hero.add_socket(p.equip.main) == null and not p.equip.main.has("gems"), "a socket costs something")
	p.coins = 2000000
	for id in ["copper_ore", "tin_ore", "iron_ore", "silver_ore"]: Hero.add_item(id, 60)
	for i in 3: Hero.add_socket(p.equip.main)
	check(p.equip.main.gems == [{}, {}, {}] and Hero.add_socket(p.equip.main) == null and p.coins == 2000000 - 55100, "a sword takes three and no more, for 1 silver, 50 silver and 5 gold")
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
	for i in 1200: if Gems.find(Gems.MINE, Vector3(200, 0, 200)): mined += 1
	check(mined > 0 and mined < 15, "%d from 1200 veins" % mined)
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
	for id in Monsters.ALL: check(Monsters.NATURE.has(id) and (Monsters.NATURE[id].get("weak", []) + Monsters.NATURE[id].get("strong", [])).all(func(e): return Gems.ELEMENTS.has(e)), "%s: weak to %s" % [Monsters.ALL[id].name, ", ".join(Monsters.NATURE[id].get("weak", ["nothing"]))])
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
	Hero.unequip("off") # with a shield it would be a block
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

## Loot, blocking, party skills, pits, getting unstuck and the drake.
## Levels, potions, chests, achievements, what wakes up, the worm, the second act and the homestead.
func _news() -> void:
	await _small_rules()
	await _wakings()
	await _scorchmaw()
	await _second_acts()
	await _homestead()

func _small_rules() -> void:
	print("Small rules")
	await start("fighter")
	quiet()
	var p := Game.p
	p.hp = 5.0
	Game.player.invuln = 1e9
	Hero.add_item("health_potion", 5)
	var had := Hero.count("health_potion")
	await frames(130)
	p.hp = 5.0
	for i in 6: await tap("heal")
	check(Hero.count("health_potion") == had - 1, "mashing R drinks one potion")
	await frames(122)
	p.hp = 5.0
	await tap("heal")
	check(Hero.count("health_potion") == had - 2, "and two seconds later, another")
	check(Gems.socket_cost(p.equip.main.id, 0).coins == 100 and Gems.socket_cost(p.equip.main.id, 1).coins == 5000 and Gems.socket_cost(p.equip.main.id, 2).coins == 50000, "sockets cost 1 silver, 50 silver and 5 gold")
	check("level 1" in Life.prompt("mining") and "level" in Life.prompt("fieldstone"), "nodes say what level they are")
	# stalls are solid all the way round
	for k in Game.things.filter(func(t): return t is Keeper):
		var through := 0
		for a in 8:
			var way := Combat.dir(a * TAU / 8)
			var mid: Vector3 = k.global_position + Combat.dir(k._rest) * 0.4
			var end_ := await shove(mid + way * 4.5 + Vector3.UP * 0.3, mid - way * 4.5, 1.2)
			if Combat.flat_dist(end_, mid) < 0.9: through += 1
		check(through == 0, "nobody walks through %s's stall" % k.who.name)
		await warp(k.global_position.x + sin(k._rest) * 2.4, k.global_position.z + cos(k._rest) * 2.4)
		await frames(8)
		check(Game.player.target == k, "but you can trade with %s over the counter" % k.who.name)
	# achievements
	p.best.slime.kills = 99
	Deeds.look()
	check(not Deeds.done("slimes") and Deeds.mine() == "Fighter", "99 slimes is not 100, and a fighter starts out as one")
	var coins: int = p.coins
	Hero.record_kill("slime")
	Deeds.look()
	check(Deeds.done("slimes") and p.coins == coins + Deeds.ALL.slimes.coins, "the hundredth pays")
	Deeds.wear("slimes")
	check(Deeds.mine() == "Slimebane" and Net.card().title == "slimes" and Net._clean(Net.card()).title == "Slimebane", "and its title shows to friends")
	check(Net._clean({"title": "nonsense", "tag": "boo"}).title == "" and Net._clean({"title": 7, "tag": "nope"}).tag == "", "made-up titles and tags are dropped")
	for id in Deeds.ALL:
		var d: Dictionary = Deeds.ALL[id]
		Deeds.count(id)
		if d.has("sticker") and not Stickers.ALL.has(d.sticker): check(false, id + " gives a sticker that isn't there")
		if d.of[0] == "kills": for m in d.of[1]: if not Monsters.ALL.has(m): check(false, id + " counts " + m)
		if d.of[0] == "life" and not Life.ALL.has(d.of[1]): check(false, id + " counts " + d.of[1])
	# nametags
	p.stickers = {"hot_stuff": 1, "royal_decree": 1}
	check(not Stickers.toggle("hot_stuff"), "a nametag sticker has to be on the bag first")
	p.pack = [{"id": "hot_stuff", "at": Vector3.ZERO, "n": Vector3.BACK, "turn": 0.0, "size": 0.6}, {"id": "royal_decree", "at": Vector3.ZERO, "n": Vector3.BACK, "turn": 0.0, "size": 0.6}]
	Stickers.toggle("hot_stuff")
	Stickers.toggle("royal_decree")
	check(Stickers.tag() == "royal_decree" and Stickers.active().is_empty() and Net._clean(Net.card()).tag == "royal_decree", "one nametag at a time, and it isn't an effect")
	main.menu.open()
	for k in ["deeds", "stickers", "life", "bestiary"]:
		main.menu.go(k)
		await frames(3)
	check(main.menu._root != null, "the new pages open")
	main.menu.close()
	# a dungeon's own chest is full again every run, and the ones outside aren't
	p.chests = []
	var c := Chest.new({"id": "test", "loot": [], "coins": 5, "x": 0, "z": 0})
	world()._place(c, Vector3(0, 30, 0))
	c.interact()
	c.reset()
	check(not c.ready_to_use, "outside, a chest opens once")
	world().things.erase(c)
	c.queue_free()
	for run in 2:
		await enter("warren")
		quiet()
		var all := Game.things.filter(func(t): return t is Chest or t is Hoard)
		var open := all.filter(func(t): return t is Chest and not t.ready_to_use)
		check(open.is_empty(), "run %d: %d chests in the Warren, none of them empty" % [run + 1, all.size()])
		for t in all: if t is Chest: t.interact()
		Delve.take({"id": "health_potion", "n": 1})
		await cross("hearthlands")

func _wakings() -> void:
	print("What wakes up")
	await start("fighter")
	quiet()
	var p := Game.p
	p.level = 20
	Hero.changed()
	Game.player.invuln = 1e9
	# a Superior node
	var node: GatherNode = Game.things.filter(func(t): return t is GatherNode and t.kind == "mining")[0]
	node.enrich(true)
	check("Superior" in node.label() and node.scale.x > 1.2, "a Superior vein looks and reads like one")
	var xp: int = p.life.mining.exp
	node.finish()
	await frames(150)
	check(Hero.find({"id": "copper_ore"}).n >= 3 and (Hero.find({"id": "copper_ore", "plus": 1}) != null or Hero.find({"id": "copper_ore", "plus": 2}) != null), "it gives three times the ore and a better piece")
	check(p.life.mining.lv > 1 or p.life.mining.exp >= xp + 72, "and three times the XP")
	check(not node.rich or node.ready_to_use == false, "then it's spent")
	# better materials
	p.bag = []
	Hero.add_item("oak_log", 2, 1)
	Hero.add_item("oak_log", 1, 2)
	check(Hero.count("oak_log") == 0 and Items.title({"id": "oak_log", "plus": 2}) == "Perfect Oak Log" and Items.sell_price({"id": "oak_log", "plus": 1}) == 4 * Items.ALL.oak_log.value, "better logs are kept apart and sell for more")
	check(Hero.work_down({"id": "oak_log", "plus": 1}, 2) and Hero.work_down({"id": "oak_log", "plus": 2}) and Hero.count("oak_log") == 16, "and work down into ordinary ones")
	check(Life.speed(20) > Life.speed(20, 19) and Life.double(50, 1) <= 0.5 and Life.superior(99) <= 0.15 and Life.perfect(99) <= 0.03 and Life.triple(99) <= 0.3, "low nodes go faster, within limits")
	# gather one thing by hand, and it gets up
	for skill in Monsters.RISEN: for k in Life.tiers(skill):
		var d := Monsters.risen(k)
		if d.layers < 3 or d.layers > 5 or d.hp <= 0 or d.level < 2: check(false, "%s makes an odd monster" % k)
	Life.wakes = 1.0
	var tree: GatherNode = Game.things.filter(func(t): return t is GatherNode and t.kind == "lumberjacking" and t.ready_to_use)[0]
	await warp(tree.position.x + 1.3, tree.position.z + 1.0)
	for m in Game.mobs: m.queue_free()
	Game.mobs.clear()
	await tap("interact")
	for i in 400:
		await frames(1)
		if Game.mobs: break
	Life.wakes = 0.0
	if not Game.mobs: return check(false, "the oak gets up")
	var g: Mob = Game.mobs[0]
	check(g.def.name == "Oak Treant" and g.left == 3 and g.fighting(), "the oak gets up: %s, level %d, %d layers" % [g.def.name, g.def.level, g.left])
	Game.player.invuln = 0
	p.hp = 1e9
	var hp: float = p.hp
	for i in 600:
		await frames(1)
		if p.hp < hp: break
	check(p.hp < hp, "and hits back")
	Game.player.invuln = 1e9
	await frames(20)
	var sizes := [g.grow]
	p.bag = []
	for layer in [2, 1]:
		while g.state == "windup" or g.state == "strike": await frames(1)
		g.damage(99999, 0, 0, 0, 0)
		await frames(6)
		check(g.alive() and g.state == "spent" and not g.hittable(), "an empty bar puts it down, not out")
		if layer == 2: # left alone, it mends
			g._t = 0.05
			await frames(10)
			check(g.state != "spent" and g.left == 3 and absf(g.hp - g.def.hp * 0.5) < 2, "leave it and it mends half a layer")
			g.damage(99999, 0, 0, 0, 0)
			await frames(6)
		Game.player.global_position = g.global_position + Vector3(1.6, 0.2, 0)
		await frames(8)
		check(Game.player.target is Husk, "there's something to chop (%s)" % [Game.player.target.label() if Game.player.target else "nothing"])
		await tap("interact")
		for i in 400:
			await frames(1)
			if g.state != "spent": break
		await frames(40)
		sizes.append(g.grow)
		check(g.left == layer and g.hp == g.def.hp and g.fighting(), "one layer off, and it's up again")
	check(sizes[0] > sizes[1] and sizes[1] > sizes[2], "smaller each time %s" % [sizes.map(func(v): return snappedf(v, 0.01))])
	xp = p.life.lumberjacking.exp + p.life.lumberjacking.lv * 100000
	var kills: int = p.best.treant.kills
	g.damage(99999, 0, 0, 0, 0)
	check(not g.alive() and p.best.treant.kills == kills + 1, "the last layer is the end of it")
	check(p.life.lumberjacking.exp + p.life.lumberjacking.lv * 100000 > xp, "it teaches Lumberjacking")
	var pile := get_tree().get_nodes_in_group("temporary").filter(func(n): return n is Loot and n.item == "oak_log")
	check(pile.any(func(l): return l.amount >= 12 and l.plus == 0) and pile.any(func(l): return l.plus == 1), "and leaves a pile of oak, some of it Superior")
	check(not Game.things.any(func(t): return t is Husk), "nothing is left to chop")
	for i in 6: Mob.rise("mining", Game.player.global_position)
	check(Game.mobs.filter(func(m): return m.alive() and m.zone.has("node")).size() <= 3, "no more than three are ever about")

func _scorchmaw() -> void:
	print("Scorchmaw")
	await veteran("fighter", 20)
	await cross("sunscar")
	var w := boss_of("scorchmaw")
	for m in Game.mobs: if m != w: m.process_mode = Node.PROCESS_MODE_DISABLED
	check(w.def.level == 18 and w.buried() == false, "it waits above the sand, level 18")
	await warp(w.global_position.x - 9, w.global_position.z)
	Game.player.invuln = 1e9
	var moves := {}
	var hidden := 0
	var open := 0
	var shots := 0
	for i in 60 * 70:
		await frames(1)
		if w.state == "windup": moves[w._move] = true
		if w.buried(): hidden += 1
		elif w.fighting(): open += 1
		shots = maxi(shots, get_tree().get_nodes_in_group("temporary").filter(func(n): return n is Shot).size())
		if i % 400 == 0: Game.player.global_position = w.global_position + Combat.dir(i) * (4 if i % 800 else 10) + Vector3.UP * 0.3
	check(moves.size() == 5, "it uses every move it has %s" % [moves.keys()])
	check(open > 600 and hidden > 200, "it's under the sand %d%% of the time and in the open %d%%" % [hidden * 100 / 4200, open * 100 / 4200])
	check(shots >= 3, "it spits fire")
	Game.player.invuln = 0
	Game.p.hp = Game.stats.hp
	w.stun = 0
	Mob.zone_hits("cone", Game.player.global_position - Combat.dir(0) * 3, 10, w.might(), 18, 0, "fire")
	check(Game.p.hp < Game.stats.hp, "its fire burns")
	Game.player.invuln = 1e9
	var kills: int = Game.p.best.scorchmaw.kills
	w.damage(1e6, 0, 0, 0, 0)
	check(Game.p.best.scorchmaw.kills == kills + 1, "and it can be beaten")

func _second_acts() -> void:
	for q in [["warren", "goblin_chieftain", "deathless_chieftain"], ["tomb", "sandgoblin_chieftain", "sunken_king"], ["jianmu", "xiangliu", "gonggong"]]:
		print("After the last boss: ", q[0])
		await veteran("fighter", 24)
		for tier in [4, 5]:
			Game.travel.emit("%s:%d" % [q[0], tier], WorldMap.info(q[0]).START, 0.0)
			await frames(3)
			while main.crossing: await frames(1)
			for m in Game.mobs: if not m.def.has("boss"): m.process_mode = Node.PROCESS_MODE_DISABLED
			Game.player.invuln = 1e9
			var b := boss_of(q[1])
			await warp(b.global_position.x + (28 if q[0] == "jianmu" else 1), b.global_position.z + (0 if q[0] == "jianmu" else 6))
			var was: Dictionary = b.def
			if b.def.has("heads"):
				for h in b._heads(): h.damage(1e8, 0, 0, 0, 0)
			else: b.damage(1e8, 0, 0, 0, 0)
			await frames(60 * 8)
			var up := Game.mobs.filter(func(m): return m.id == q[2])
			if tier == 4:
				check(up.is_empty() and delve().did("done"), "on Tier IV it's over")
				await cross("hearthlands")
				continue
			check(up.size() == 1 and delve().did("done"), "on Tier V something gets up, and the chest is already yours")
			if up.is_empty(): continue
			var k: Mob = up[0]
			check(k.def.hp > was.hp * 1.5 and k.def.atk > was.atk and (k.def.size > was.size or was.has("heads")), "bigger, tougher and harder: level %d, %d HP" % [k.def.level, k.def.hp])
			var moves := {}
			for i in 60 * 60:
				await frames(1)
				if k.state == "windup": moves[k._move] = true
				if i % 500 == 0: Game.player.global_position = Vector3(k.zone.x, 0, k.zone.z) + Combat.dir(i) * (3 if i % 1000 else 8) + Vector3.UP * (WorldMap.height(k.zone.x, k.zone.z) + 0.3)
			check(moves.size() >= 5, "it has more tricks %s" % [moves.keys()])
			var coins: int = Game.p.coins
			Game.p.stickers = {}
			k.damage(1e9, 0, 0, 0, 0)
			check(Game.p.best[q[2]].kills == 1 and Game.p.coins > coins and delve().did("encore"), "it pays when it falls")
			for i in 240:
				await frames(1)
				if main.menu.mode == "haul": break
			check(main.menu.mode == "haul" and main.menu.queue.haul.haul.size() >= 1, "and shows you what you got")
			main.menu.close()
			await cross("hearthlands")
	var got := {}
	WorldMap.use("warren:5")
	for id in Spoils.ENCORE: for s in Spoils.ENCORE[id].stickers: got[s[0]] = Stickers.ALL[s[0]].from
	check(got.size() == 6 and got.values().all(func(v): return v.ends_with("_encore")) and not Stickers.from("warren").has("ghostlight"), "its stickers come from nowhere else")
	WorldMap.use("hearthlands")

func _homestead() -> void:
	print("The homestead")
	await start("fighter")
	if main.menu.visible: main.menu.close() # the chest you left behind came home, and showed itself
	quiet()
	var p := Game.p
	Game.player.invuln = 1e9
	var out := Portal.exit("homestead", "greengate")
	await warp(20, 131)
	Game.cam_yaw = 0.0
	Input.action_press("move_down")
	for i in 400:
		await frames(1)
		if main.crossing or WorldMap.id == "homestead": break
	Input.action_release("move_down")
	while main.crossing: await frames(1)
	check(WorldMap.id == "homestead", "the south gate leads to %s" % WorldMap.NAME)
	if WorldMap.id != "homestead": await cross("homestead")
	check(Game.mobs.is_empty(), "nothing here wants to fight")
	check(Game.things.any(func(t): return t is GatherNode and t.kind == "fieldstone") and Game.things.any(func(t): return t is Worktable), "there's stone to mine and a table to work at")
	# boards, at the table
	Hero.add_item("oak_log", 400)
	Hero.add_item("copper_ore", 60)
	main.menu.open()
	main.menu.page = "life"
	main.menu._trade = "carpentry"
	var saw: Dictionary = Life.RECIPES.filter(func(r): return r.out == "oak_log_plank")[0]
	main.menu._batch = 10
	main.menu._brew(saw)
	check(Hero.count("oak_log_plank") == 0, "no sawing out in a field")
	main.menu.close()
	await warp(15, -28.6)
	await frames(8)
	await tap("interact")
	check(main.menu.visible and main.menu._trade == "carpentry", "the table opens Carpentry")
	main.menu._batch = 200
	main.menu._brew(saw)
	check(Hero.count("oak_log_plank") == 200 and Hero.count("oak_log") == 0 and p.life.carpentry.lv > 5, "400 logs make 200 boards, and a carpenter of you (level %d)" % p.life.carpentry.lv)
	main.menu._choose_brew(Life.RECIPES.find(Life.RECIPES.filter(func(r): return r.out == "copper_nails")[0]))
	main.menu._batch = 50
	main.menu._brew(Life.RECIPES[main.menu._recipe])
	check(Hero.count("copper_nails") == 400, "and 50 ore make 400 nails")
	main.menu.close()
	# the house, piece by piece
	await warp(-7, -27)
	await frames(8)
	await tap("interact")
	check(main.menu.mode == "house", "the board shows the plans")
	p.coins = 200
	Hero.add_item("fieldstone", 30)
	check(not House.contribute("part:floor"), "no floor before a foundation")
	check(House.contribute("part:foundation") and p.coins == 0 and Hero.count("fieldstone") == 0 and not House.built("foundation"), "half the stone goes in, and stays in")
	p.coins = 1000
	Hero.add_item("fieldstone", 100)
	main.menu.render()
	main.menu._root.find_child("GiveAll", true, false).pressed.emit()
	check(House.built("foundation") and p.coins == 700 and Hero.count("fieldstone") == 70, "the rest finishes it, and no more is taken than it needs")
	main.menu.close()
	p.coins = 150000000
	p.life.carpentry.lv = 22
	for id in Items.ALL: if id.ends_with("_plank") or id in ["fieldstone", "copper_nails", "iron_fittings", "silver_ore", "sunsteel_ore", "sageleaf"]: Hero.add_item(id, 3000)
	for k in House.PARTS:
		if k == "court": break
		if not House.built(k): check(House.contribute("part:" + k) and House.built(k), "builds the " + House.PARTS[k].name.to_lower())
		await frames(3)
	check(p.house.fund.is_empty(), "nothing is left half paid")
	check(House.contribute("finish:floor:maple_log") and House.wood("floor") == "maple_log", "maple floors")
	House.choose("floor", "oak_log")
	check(House.wood("floor") == "oak_log" and House.finished("finish:floor:maple_log"), "and back to oak, with the maple kept")
	for s in House.SPOTS:
		if not House.built(House.SPOTS[s][3]): continue
		for f in House.FURNISH:
			var key := "spot:%s:%s" % [s, f]
			if House.FURNISH[f].kind != House.SPOTS[s][4] or House.SPOTS.keys().find(s) % 6 != House.FURNISH.keys().filter(func(g): return House.FURNISH[g].kind == House.FURNISH[f].kind).find(f) % 6: continue
			for id in House.FURNISH[f].mats: Hero.add_item(id, House.FURNISH[f].mats[id])
			if not House.finished(key) and not House.now().spots.has(s): House.contribute(key)
	await frames(5)
	check(p.house.spots.size() == House.SPOTS.values().filter(func(v): return House.built(v[3])).size(), "every spot can be filled (%d)" % p.house.spots.size())
	# walk in the front door, through every room, and up the tower
	await warp(0, -16)
	check(await walk(0, -6.4, 0, 600) < 1.5, "up the steps and in at the front door")
	for q in [["the kitchen", [[3, 2], [11, 2]]], ["the hall again", [[3, 2], [3, 5]]], ["the workshop", [[-3, 2], [-11, 2]]], ["back", [[-3, 2], [-2, 6.5]]], ["the chambers", [[0, 7.6], [0, 11.4]]]]:
		var off := 0.0
		for at in q[1]: off = await walk(at[0], at[1], 0, 500)
		check(off < 1.2 and Game.player.global_position.y > 1.3, "into %s (%.1f m off)" % [q[0], off])
	await warp(-13.5, 8.8)
	await walk(-13.5, 12.0, 0, 400)
	var mid := Vector3(-Home.PEAK.x, 0, 2 - Home.PEAK.y)
	var high := 0.0
	for i in 44: # round and round
		var a := PI * 0.3 + PI + i * TAU * 1.5 / 40
		await walk(mid.x + sin(a) * 3.0, mid.z + cos(a) * 3.0, 0, 60)
		high = maxf(high, Game.player.global_position.y)
	check(high > 9.2, "all the way up the tower (%.1f m)" % high)
	var furnished: Dictionary = p.house.spots.duplicate()
	for k in ["court", "library", "banquet", "stars"]:
		check(House.contribute("part:" + k) and House.built(k), "estate " + k)
		await frames(3)
	check(p.house.spots == furnished, "renovation keeps furniture")
	var home: Home = Game.world.home
	check(WorldMap.SIZE == 400 and WorldMap.span("hearthlands") == 320, "larger homestead only")
	var grove = Game.world.grove
	var young := -1
	for i in grove.at.size():
		if grove.at[i].basis.get_scale().x < 0.85 and not grove.old_growth.has(i):
			young = i
			break
	check(young >= 0 and not grove.old_growth.is_empty(), "mixed tree sizes")
	if young >= 0 and not grove.old_growth.is_empty():
		var veteran = grove.old_growth.keys()[0]
		grove.stir(grove.at[young].origin)
		grove.stir(grove.at[veteran].origin)
		check(grove._awake.has(young) and not grove._awake.has(veteran), "only young trees offer chopping")
	var springs = home.get_children().filter(func(o): return o.get_script() == preload("res://things/fountain.gd"))
	check(springs.size()==1 and springs[0].clock>0, "fountain running")
	var chairs = home._things.filter(func(o): return o is Home.Seat and not o.festival)
	if chairs:
		var previous = p.buffs.get("meal",{}).get("name","")
		chairs[0].interact()
		await frames(3)
		check(Game.player.act.get("type")=="sit" and previous==p.buffs.get("meal",{}).get("name",""), "ordinary chair keeps meal")
		await tap("move_up")
	var seats = home._things.filter(func(o): return o is Home.Seat and o.festival)
	check(seats.size()==8, "eight festival seats")
	if seats:
		Game.player.global_position = seats[0].global_position - seats[0].global_basis.z * 1.3
		seats[0].interact()
		await frames(5)
		check(Game.player.act.get("type")=="sit" and Game.player.global_position.distance_to(seats[0].global_position)<0.4, "remain seated")
		check(p.buffs.meal.stats==Home.FEAST and p.buffs.meal.left>1790, "festival meal")
		await tap("move_up")
		check(Game.player.act.get("type")!="sit", "leave chair")
	var hatch = home._things.filter(func(o): return o is Estate.Hatch)
	check(hatch.size()==2, "both cellar passages")
	if hatch.size()==2:
		hatch[0].interact()
		await frames(15)
		check(House.in_cellar(Game.player.global_position) and Game.player.is_on_floor(), "land inside the cellar")
		hatch[1].interact()
		await frames(15)
		check(Game.player.global_position.y > 1.4, "return from cellar")
	for n in 3:
		Game.player.global_position = home.to_global(Vector3(-16.3, 0.62+n*4.5, -4.15))
		Game.player.velocity = Vector3.ZERO
		await frames(6)
		await walk(16.3,16.2,0,440)
		check(Game.player.global_position.y > 5.9+4.5*n, "climb flight %d to %s" % [n+1, Game.player.global_position])
	# a worktable of your own
	var t: Worktable = Game.things.filter(func(w): return w is Worktable and w.spot and w.skill == "cooking")[0]
	Game.player.global_position = t.global_position + Vector3(0, 0.1, -1.5)
	await frames(6)
	check(House.bonus("cooking") == House.BONUS and House.bonus("alchemy") in [0.0, House.BONUS] and t.label().begins_with("Use the"), "a stove at home teaches more")
	House.clear(t.spot)
	await frames(3)
	check(House.bonus("cooking") == 0.0 or Game.things.any(func(w): return w is Worktable and w.skill == "cooking"), "until you take it away")
	Game.player.global_position = Vector3(0, 1.6, 4)
	await frames(5)
	Game.save()
	var back: Dictionary = Game.saves().filter(func(q): return q.id == p.id)[0].duplicate(true)
	check(back.house == p.house and back.map == "homestead", "it's all in the save")
	end()
	await frames(3)
	while WorldMap.id != "hearthlands" or main._cover.visible: await frames(1)
	await main.play(Game.upgrade(back))
	await frames(10)
	check(WorldMap.id == "homestead" and Game.player.global_position.y > 1.3 and Combat.flat_dist(Game.player.global_position, Vector3(0, 0, 4)) < 1.5, "and you wake up in your own hall")
	check(House.clean({"parts": {"moat": 1, "roof": true}, "finish": {"floor": "gold"}, "owned": {}, "spots": {"hall1": "bed", "hall2": "dragon"}, "fund": {"part:walls": {"coins": 5, "oak_log": 9}}}) == {"parts": {"roof": true}, "finish": {}, "owned": {}, "spots": {"hall1": "bed"}, "fund": {"part:walls": {"coins": 5}}}, "nonsense from elsewhere is thrown out")

func _field() -> void:
	if "--pits" not in OS.get_cmdline_user_args(): await _field_rules()
	await _pits()
func _field_rules() -> void:
	print("Loot and credit")
	await start("fighter")
	quiet()
	var p := Game.player
	await warp(20, 12)
	var loot := func() -> Array: return get_tree().get_nodes_in_group("temporary").filter(func(n): return n is Loot and not n.is_queued_for_deletion())
	var xp: int = Game.p.exp
	Net.share("slime", p.global_position + Vector3(60, 0, 0), false, false)
	check(Game.p.exp > xp and loot.call().is_empty() and Game.p.best.slime.kills == 0, "a friend's kill far off is worth EXP, and nothing else")
	Net.share("slime", p.global_position + Vector3(20, 0, 0), false, false)
	check(not loot.call().is_empty() and Game.p.best.slime.kills == 0, "a close one drops loot, but isn't yours for mastery")
	Net.share("slime", p.global_position + Vector3(20, 0, 0), false, true)
	check(Game.p.best.slime.kills == 1, "a hit of your own makes it count")
	for l in loot.call(): l._t = Loot.LASTS - 1.0
	await frames(90)
	check(loot.call().is_empty(), "loot is gone after %d seconds" % Loot.LASTS)
	Loot.drop("moonpelt_cloak", 1, p.global_position + Vector3(20, 0, 0))
	for l in loot.call(): l._t = Loot.LASTS + 1.0
	await frames(5)
	check(loot.call().size() == 1, "but something rare waits for three minutes")
	for l in loot.call(): l.queue_free()
	print("Blocking")
	Game.p.level = 10
	Hero.changed()
	check(p.has_shield(), "the fighter starts with a shield")
	await tap("heavy_attack")
	check(not p.act, "so there's no heavy attack")
	Input.action_press("heavy_attack")
	await frames(4)
	check(p.blocking and p.doll.bashing, "holding the button raises it")
	var hits := [0.0, 0.0]
	var clean := 0
	for i in 400:
		Game.p.hp = Game.stats.hp
		p.invuln = 0
		if p.hurt(40, p.global_position + Vector3.BACK):
			hits[0] += Game.stats.hp - Game.p.hp
			hits[1] += 1
		else: clean += 1
	Input.action_release("heavy_attack")
	await frames(4)
	p.invuln = 0
	Game.p.hp = Game.stats.hp
	p.hurt(40, p.global_position + Vector3.BACK)
	var open: float = Game.stats.hp - Game.p.hp
	check(absf(hits[0] / hits[1] / open - 0.5) < 0.08, "it takes half of every hit (%.1f of %.1f)" % [hits[0] / hits[1], open])
	check(clean > 25 and clean < 75, "and %d of 400 were perfect" % clean)
	Hero.unequip("off")
	await tap("heavy_attack")
	check(p.act.get("type") == "heavy", "without a shield, heavy attacks are back")
	print("Party skills")
	for cls in Classes.ALL:
		var id := Hero.party_skill(cls)
		check(Classes.SKILLS[id].max == 10 and ResourceLoader.exists("res://assets/icons/%s.png" % id), "%s has %s" % [cls, Classes.SKILLS[id].name])
	Game.p.skills.hold_the_line = 10
	var bare: float = Hero.stats_for(Game.p.merged({"skills": {}}, true)).def
	Hero.changed()
	check(Game.stats.def > bare * 1.15, "your own counts for you (%d, then %d defense)" % [bare, Game.stats.def])
	print("Unstuck and the map key")
	await warp(70, 4)
	p.unstick()
	await frames(200)
	check(Combat.flat_dist(p.global_position, Vector3(6, 0, 10.8)) < 3, "outside, it takes you to the nearest waystone you know (%s)" % p.global_position.round())
	var key := InputEventAction.new()
	key.action = "map"
	key.pressed = true
	main._unhandled_input(key)
	await frames(3)
	check(main.menu.visible and main.menu.page == "map", "M opens the map")
	main.menu.close()
	print("The Cinder Drake")
	await veteran("fighter", 24)
	quiet()
	p = Game.player
	await warp(101, 109)
	var d := Mob.spawn("cinder_drake", {"x": 101, "z": 101, "r": 1, "leash": 200.0})
	d.join()
	var saw := {}
	var hurt_by := {}
	for i in 60 * 75:
		p.invuln = minf(p.invuln, 0.1)
		if p.dead > 0: p.revive()
		if Game.p.hp < Game.stats.hp - 1 and d._move: hurt_by[d._move] = true
		Game.p.hp = Game.stats.hp
		d.hp = d.def.hp
		if d.state == "windup" and d._move: saw[d._move] = true
		if i % 500 == 300: await warp(101 + 11 * sin(i), 101 + 11 * cos(i)) # back off, so it uses what it has for that
		await frames(1)
		if saw.size() >= 6 and hurt_by.size() >= 4: break
	check(saw.size() == 6, "it uses everything it has: %s" % ", ".join(saw.keys()))
	check(hurt_by.size() >= 3, "and it hurts: %s" % ", ".join(hurt_by.keys()))
	d.superior = false
	d.blame(p)
	d.damage(99999, 0, 0, 0, 0)
	await frames(60)
	check(Game.p.best.cinder_drake.kills == 1 and (loot.call().any(func(l): return l.item == "drake_scale") or Hero.count("drake_scale")), "it drops its scales")
func _pits() -> void:
	print("Pits")
	await start("fighter")
	var p := Game.player
	for trip in ["warren", "tomb", "course"]:
		if trip != "warren": await veteran("fighter", 24)
		if main.menu.visible: main.menu.close()
		await enter(trip)
		quiet()
		for m in Game.mobs: m.queue_free()
		Game.mobs.clear()
		p = Game.player
		p.invuln = 1e9
		for g in Game.delve.gadgets: if g is Climbing.Steps:
			await warp(g.spec.at[0][0], g.spec.at[0][1])
			var floor_y := WorldMap.height(g.spec.at[1][0], g.spec.at[1][1])
			var foot := Vector2(g.spec.at[0][0], g.spec.at[0][1])
			for a in 16: # somewhere on the floor beside the first one
				var q := foot + Vector2.from_angle(a * TAU / 16) * 1.9
				if absf(WorldMap.height(q.x, q.y) - g.spec["from"]) < 0.3 and Utility.fits(Vector3(q.x, WorldMap.height(q.x, q.y) + 0.1, q.y)):
					await warp(q.x, q.y)
					break
			var began := p.global_position
			for tries in 3:
				for q in g.spec.at: await hop(q[0], q[1])
				if absf(p.global_position.y - g.spec.to) < 0.5: break
			check(began.y < g.spec.to - 3.0 and absf(p.global_position.y - g.spec.to) < 0.5, "%s: up the steps at %d, %d, from %.1f to %.1f (floor %.1f)" % [trip, g.spec.at[0][0], g.spec.at[0][1], began.y, p.global_position.y, floor_y])
			var last: Array = g.spec.at[-1]
			var out := Vector2.ZERO
			for a in 16: # every way that's level ground, and then the middle of them
				var q := Vector2(last[0], last[1]) + Vector2.from_angle(a * TAU / 16) * 2.6
				if absf(WorldMap.height(q.x, q.y) - g.spec.to) < 0.5 and Utility.fits(Vector3(q.x, WorldMap.height(q.x, q.y) + 0.15, q.y)): out += Vector2.from_angle(a * TAU / 16)
			if out: out = Vector2(last[0], last[1]) + out.normalized() * 2.6
			var off := await walk(out.x, out.y, 0, 120)
			check(out != Vector2.ZERO and off < 0.8 and p.is_on_floor() and absf(p.global_position.y - g.spec.to) < 0.7, "and you walk off the top onto solid ground (%.1f off %s, at %s)" % [off, out, p.global_position])
		p.global_position = Vector3(WorldMap.info(trip).PITS[0][0], 0, WorldMap.info(trip).PITS[0][1] + 3)
		p.global_position.y = WorldMap.height(p.global_position.x, p.global_position.z) + 0.1
		p.unstick()
		await frames(200)
		check(Combat.flat_dist(p.global_position, Game.delve.wake()) < 2.5, "%s: Unstuck takes you to the last fire or the door" % trip)
		main.menu.open_map()
		await frames(4)
		check(main.menu._view.zoom >= 1.4 and Rect2(Vector2.ZERO, main.menu._view.size).grow(4).encloses(Rect2((MapArt.extent(trip).position - main.menu._view.middle()) * main.menu._view.zoom + main.menu._view.size / 2, MapArt.extent(trip).size * main.menu._view.zoom)), "%s: M shows all of it at once (zoom %.1f)" % [trip, main.menu._view.zoom])
		main.menu.close()
## A running jump onto something.
func hop(x: float, z: float) -> void:
	var p := Game.player
	for i in 90:
		if p.is_on_floor(): break
		await frames(1)
	Game.cam_yaw = atan2(p.global_position.x - x, p.global_position.z - z)
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	await frames(12)
	Input.action_press("move_up")
	for i in 50:
		Game.cam_yaw = atan2(p.global_position.x - x, p.global_position.z - z)
		await frames(1)
		if Combat.flat_dist(p.global_position, Vector3(x, 0, z)) < 0.25: break
	Input.action_release("move_up")
	await frames(10)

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
		for kind in ["active", "passive", "party"]:
			menu._skill_type = kind
			menu.render()
			await get_tree().process_frame
	menu.close()
	var old := Game.new_character("ranger")
	old.level = 14
	old.sp = 2
	old.erase("job")
	old.erase("aura")
	check(Game.upgrade(old).sp == 12 and old.job == "", "a level 14 save is owed 10 more points")
	check(Game.upgrade(old).sp == 12, "once")

func _jobs(only := []) -> void:
	print("Tier 2 classes")
	for job in Jobs.ALL:
		if only and job not in only: continue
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
			if how[0] == "heavy_attack" and p.has_shield(): Hero.unequip("off") # or it would be a block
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

func _sandband() -> void:
	await veteran("fighter", 13)
	quiet()
	var p := Game.player
	var stage := world().block(0,0,90,90,58,60)
	await frames(3)
	# Role, range, special slot, release effect, number of releases.
	var cases := {
		"knife":[0,3.2,-1,"cut",2], "vanish":[0,5.6,0,"enter",1], "cross":[0,6.2,1,"cross",1],
		"draw":[1,7.6,-1,"reed",3], "rain":[1,7.3,0,"shaft",4],
		"hammer":[2,3.7,-1,"crush",1], "quake":[2,6.4,0,"quake",1], "rally":[2,6.8,1,"banner",2],
		"kindle":[3,7.6,-1,"ember",1], "hex":[3,7.1,-1,"spire",1], "ward":[3,7.6,0,"aegis",1]}
	for move: String in cases:
		var spec: Array = cases[move]
		var a := Mob.spawn(Fx.Sandband.ROLES[spec[0]],{"x":0,"z":0,"r":3})
		a.process_mode = Node.PROCESS_MODE_DISABLED
		p.global_position=Vector3(0,60.05,0)
		p.velocity=Vector3.ZERO
		p.facing=PI
		_sturdy()
		p.invuln=0
		a.global_position=Vector3(0,60.05,-spec[1])
		a._home=a.global_position
		a.foe=p
		a.facing=0
		a.state="chase"
		a._cd=0
		a._next_art=0
		a._rest.fill(10.0)
		if spec[2]>=0: a._rest[spec[2]]=0.0
		if move=="hex": a._casts=1
		var ally: Mob
		if move in ["ward","rally"]:
			ally=Mob.spawn("sandgoblin_rogue",{"x":0,"z":0,"r":3})
			ally.process_mode=Node.PROCESS_MODE_DISABLED
			ally.global_position=Vector3(0,60.05,-3.4)
			ally.state="chase"
			ally.foe=p
			ally.hp-=10
			ally.facing=0
			ally.doll.play("idle",0)
		var seen := {}
		var contacts := []
		var fired := {}
		var planted := true
		var sustained := false
		for i in (404 if move=="ward" else 142):
			if i==12: a.process_mode=Node.PROCESS_MODE_INHERIT
			await frames(1)
			if move=="ward" and ally.warded>0:
				# The fixture is frozen so tick the buff as the live mob would.
				ally.warded-=1.0/60
				if i==300: sustained=is_instance_valid(ally._aegis)
			if move=="quake" and (a.air>.01 or absf(a.position.z+spec[1])>.25): planted=false
			if i>16 and a.state=="chase": a.process_mode=Node.PROCESS_MODE_DISABLED
			for node in Game.fx.get_children():
				if node is Fx.Sandband and node.vertices.size()>0:
					if node.kind=="pierce" and not seen.has(node.get_instance_id()):
						contacts.append(a.position.z-p.position.z)
						seen[node.get_instance_id()]=true
					seen[node.kind]=true
					if node.kind==spec[3]: fired[node.get_instance_id()]=true
			for shot in get_tree().get_nodes_in_group("temporary"):
				if shot is Shot and shot._style==spec[3]: fired[shot.get_instance_id()]=true
		check(seen.has(move) and fired.size()==spec[4], "%s produced %d %s" % [move,fired.size(),spec[3]])
		if move=="knife": check(contacts.size()==2 and contacts[0]<0 and contacts[1]>0,"Two hits from opposite sides "+str(contacts))
		if move=="quake": check(planted and seen.has("fault") and Game.p.hp<1e6,"Grounded rupture reaches target")
		if ally:
			if move=="ward": check(sustained and not is_instance_valid(ally._aegis),"Orbit lasts through buff and clears at expiry")
			else: check(ally.spurred>0,"Rally applied to ally")
			Game.mobs.erase(ally)
			ally.queue_free()
		Game.mobs.erase(a)
		a.queue_free()
		await frames(30)
	stage.queue_free()

func _desert_attacks() -> void:
	await veteran("fighter", 11)
	quiet()
	var p := Game.player
	var stage := world().block(0,0,90,90,58,60)
	await frames(3)
	var strikes := {"burst":"quills","volley":"quills","spring":"bloom","swoop":"claws","gust":"wind","dive":"talons"}
	for move: String in strikes:
		var cactus := move in ["burst","volley","spring"]
		var a := Mob.spawn("cactoid" if cactus else "vulture", {"x":0,"z":0,"r":3})
		a.process_mode = Node.PROCESS_MODE_DISABLED
		p.global_position = Vector3(0,60.05,0)
		p.velocity = Vector3.ZERO
		p.facing = PI
		_sturdy()
		p.invuln = 0
		var distance: float = {"burst":3.2,"volley":8.0,"spring":6.8,"swoop":3.8,"gust":4.1,"dive":7.6}[move]
		a.global_position = Vector3(0,60.05,-distance)
		a._home = a.global_position
		a.foe = p
		a.facing = 0
		a.state = "chase"
		a._cd = 0
		a._next_art = 0
		a._rest.fill(10.0)
		if move in ["spring","dive"]: a._rest[0] = 0.0
		if move in ["gust","volley"]: a._rest[1] = 0.0
		var seen := {}
		var shots := {}
		var burst_angle := 0.0
		var peak := 0.0
		var prev := a.air
		var biggest_drop := 0.0
		for i in 142:
			if i==12: a.process_mode = Node.PROCESS_MODE_INHERIT
			await frames(1)
			if i>16 and a.state=="chase": a.process_mode = Node.PROCESS_MODE_DISABLED
			peak = maxf(peak,a.air)
			biggest_drop = maxf(biggest_drop,prev-a.air)
			prev = a.air
			for node in Game.fx.get_children():
				if node is Fx.DesertArt and node.vertices.size()>0:
					seen[node.kind] = true
					if node.kind=="burst": burst_angle = node.rotation.y
			for shot in get_tree().get_nodes_in_group("temporary"):
				if shot is Shot and shot._style=="spine": shots[shot.get_instance_id()] = shot.rotation.y
		check(seen.has(move) and seen.has(strikes[move]), move+" warning and strike")
		if move in ["burst","volley"]:
			check(shots.size()==(12 if move=="burst" else 5), "%s launched %d spines" % [move,shots.size()])
		if move=="burst":
			var aligned := true
			for angle in shots.values():
				if absf(wrapf(angle-burst_angle,-PI/12,PI/12))>.001: aligned = false
			check(aligned, "All radial spines follow the warning")
		if move=="dive": check(peak>3 and biggest_drop<.4, "Vulture arcs down without snapping")
		if move=="gust": check(Game.p.hp<1e6, "Gust hits in its marked cone")
		Game.mobs.erase(a)
		a.queue_free()
		await frames(40)
	for angle: float in [.79,.81]:
		var origin := Vector3(0,60,0)
		p.global_position = origin+Combat.dir(angle)*5
		p.invuln = 0
		_sturdy()
		Mob.zone_hits("gust",origin,7,20,11,0.0)
		check((Game.p.hp<1e6)==(angle<.8), "Gust boundary at %.2f radians" % angle)
	stage.queue_free()

func _worm() -> void:
	await veteran("fighter", 12)
	quiet()
	var p := Game.player
	var stage := world().block(0,0,90,90,58,60)
	await frames(3)
	for move in ["ambush","ripple"]:
		var a := Mob.spawn("sand_worm", {"x":0,"z":0,"r":3})
		p.global_position = Vector3(0,60.05,0)
		p.velocity = Vector3.ZERO
		p.facing = PI
		_sturdy()
		p.invuln = 0
		a.global_position = Vector3(0,60.05,-8)
		a._home = a.global_position
		a.foe = p
		a.state = "chase"
		a._cd = 0
		a._next_art = 10 if move=="ambush" else 0
		if move=="ripple": a._rest.fill(0.0) # Skip the randomized spawn cooldown for this cast.
		var seen := {}
		var exposed := false
		var windup := false
		var closed := false
		var hp: float = Game.p.hp
		for i in (335 if move=="ambush" else 145):
			await frames(1)
			if a.state=="windup" and not windup:
				windup = true
				check(a.hittable()==(move=="ripple"), move+" windup vulnerability")
			if a.state=="recover" and a.hittable(): exposed = true
			if exposed and a.buried():
				closed = true
				a._cd = 10
				a._next_art = 10
			for node in Game.fx.get_children():
				if node is Fx.WormArt and node.vertices.size()>0 and not seen.has(node.get_instance_id()):
					seen[node.get_instance_id()] = node.kind
		var effects := seen.values()
		check(windup and exposed and closed and effects.has("sink"), move+" surfaces and burrows again")
		check(Game.p.hp < hp, move+" deals damage")
		if move=="ambush":
			check(effects.count("wake")>=5 and effects.count("ambush")==1 and effects.count("breach")==1, "Approach and eruption")
		else:
			check(effects.count("ripple")==5 and effects.count("spout")==5, "Five warnings and five blasts")
		Game.mobs.erase(a)
		a.queue_free()
		await frames(40)
	stage.queue_free()

func _chief() -> void:
	await veteran("fighter", 9)
	quiet()
	var p := Game.player
	var a := Mob.spawn("goblin_chieftain", {"x":0,"z":0,"r":3})
	a.process_mode = Node.PROCESS_MODE_DISABLED
	var stage := world().block(0,0,90,90,58,60)
	for move in ["swing","slam","charge","dazed","rally","second"]:
		var attack: String = "charge" if move=="dazed" else move
		var call_wave: bool = move in ["rally","second"]
		var dist := 9.0 if attack=="charge" else (2.5 if attack=="swing" else 3.9)
		p.global_position = Vector3(0,60.05,0)
		p.velocity = Vector3.ZERO
		p.facing = PI
		_sturdy()
		p.invuln = 100 if move=="dazed" else 0
		a.global_position = Vector3(0,60.05,-dist)
		a._home = a.global_position
		a.velocity = Vector3.ZERO
		a.foe = p
		a.facing = 0
		a.stun = 0
		a.state = "chase"
		a._moves = a.def.boss.near.find(attack)
		a._fars = 0
		a._cd = 10 if call_wave else 0
		var seen := {}
		var arrivals := {}
		for i in 135:
			if i==10:
				if call_wave: a.hp = a.def.hp*(.64 if move=="rally" else .31)
				a.process_mode = Node.PROCESS_MODE_INHERIT
			if move=="dazed" and i==68: a._stagger()
			await frames(1)
			if i>15 and a.state=="chase" and move!="dazed": a.process_mode = Node.PROCESS_MODE_DISABLED
			for node in Game.fx.get_children():
				if node is Fx.WarrenArt and not node.is_queued_for_deletion() and node.vertices.size()>0:
					seen[node.kind] = true
					if node.kind=="arrival": arrivals[node] = true
		if call_wave: check(seen.has("rally") and arrivals.size()==2, move + " calls two helpers")
		elif move=="dazed": check(seen.has("dazed"), "Pillar stagger")
		else: check(seen.has(attack) and seen.has(attack+"_hit"), move + " warning and release")
		a.process_mode = Node.PROCESS_MODE_DISABLED
		await frames(36)
	stage.queue_free()

func _warlord() -> void:
	await veteran("fighter", 15)
	quiet()
	var p := Game.player
	var a := Mob.spawn("sandgoblin_chieftain", {"x":0,"z":0,"r":3})
	a.process_mode = Node.PROCESS_MODE_DISABLED
	var stage := world().block(0,0,90,90,58,60)
	for move in ["swing","charge","whirl","drink","big_swing","big_charge","big_whirl","dazed"]:
		var attack: String = move.trim_prefix("big_") if move!="dazed" else "charge"
		var dist := 9.0 if attack=="charge" else (4.2 if a.grow>1 else 2.65)
		p.global_position = Vector3(0,60.05,0)
		p.velocity = Vector3.ZERO
		p.facing = PI
		_sturdy()
		p.invuln = 100 if move=="dazed" else 0
		a.global_position = Vector3(0,60.05,-dist)
		a._home = a.global_position
		a.velocity = Vector3.ZERO
		a.foe = p
		a.facing = 0
		a.state = "chase"
		a._moves = a.def.boss.near.find(attack)
		a._fars = a.def.boss.far.find(attack)
		a._cd = 10 if move=="drink" else 0
		var seen := {}
		var lingering_charge := false
		var impacts := {}
		var length := 216 if move=="drink" else (162 if attack=="whirl" else 122)
		for i in length:
			if i==10:
				if move=="drink": a.hp = a.def.hp*.45
				a.process_mode = Node.PROCESS_MODE_INHERIT
			if move=="dazed" and i==68: a._stagger()
			await frames(1)
			if i>15 and a.state=="chase" and move not in ["drink","dazed"]:
				a.process_mode = Node.PROCESS_MODE_DISABLED
			for node in Game.fx.get_children():
				if node is Fx.WarlordArt and not node.is_queued_for_deletion() and node.vertices.size()>0:
					seen[node.kind] = true
					if node.kind=="slam":
						if not impacts.has(node): impacts[node] = node.global_position
						elif impacts[node]!=node.global_position: check(false, "Slam moved after contact")
					if move=="dazed" and i>70 and node.kind=="charge_hit": lingering_charge = true
		check(not impacts.is_empty(), "%s grounded impact" % move)
		if move=="drink":
			check(seen.has("drink") and seen.has("grow") and a.grow==2, "Potion and growth")
		elif move=="dazed":
			check(seen.has("charge_hit") and seen.has("dazed") and not lingering_charge, "Stagger replaces charge trails with stars")
		else: check(seen.has(attack) and seen.has(attack+"_hit"), "%s warning and strike" % move)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		await frames(48)
	stage.queue_free()

func _sphinx() -> void:
	await veteran("fighter", 14)
	await cross("sunscar")
	quiet()
	var p := Game.player
	var a := boss_of("sphinx")
	var stage := world().block(0,0,90,90,58,60)
	for move in ["swing","slam","pounce","gaze","storm","echo"]:
		var dist := 9.0 if move in ["pounce","gaze","echo"] else (3.0 if move=="swing" else 4.3)
		p.global_position = Vector3(0,60.05,0)
		p.velocity = Vector3.ZERO
		p.facing = PI
		p.invuln = 100
		a.global_position = Vector3(0,60.05,-dist)
		a._home = a.global_position
		a.velocity = Vector3.ZERO
		a.foe = p
		a.facing = 0
		a.state = "chase"
		var attack: String = "gaze" if move=="echo" else move
		a._moves = a.def.boss.near.find(attack)
		a._fars = a.def.boss.far.find(attack)
		a._cd = 10 if move=="storm" else 0
		var seen := {}
		var bolts := {}
		for i in (168 if attack=="gaze" else 132):
			if i==10:
				if move=="storm": a.hp = a.def.hp*.45
				a.process_mode = Node.PROCESS_MODE_INHERIT
			await frames(1)
			if i>15 and a.state=="chase": a.process_mode = Node.PROCESS_MODE_DISABLED
			for node in Game.fx.get_children():
				if node is Fx.SphinxArt and node.vertices.size()>0: seen[node.kind] = true
			for node in get_tree().get_nodes_in_group("temporary"):
				if node is Shot and node._style=="sunbolt": bolts[node.get_instance_id()] = true
		if move=="storm":
			check(a._turned and seen.has("storm") and world().weather.blowing, "Sphinx storm transition")
		else:
			check(seen.has(move) and seen.has(attack+"_hit"), "Sphinx %s warning and impact" % move)
		if attack=="gaze": check(bolts.size()==(13 if move=="echo" else 7), "%s fired %d solar bolts" % [move, bolts.size()])
		a.process_mode = Node.PROCESS_MODE_DISABLED
		await frames(48)
	stage.queue_free()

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
	menu._buy_stock("vigor_tonic", 2, 8)
	menu._sell_some({"id": "wolf_pelt", "plus": 0}, 3)
	menu.close()
	check(Hero.count("vigor_tonic") == 4 and Game.p.coins == 100 - 16 + 3 * Items.ALL.wolf_pelt.value, "sells potions and buys pelts")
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
	for id in ["spellwoven_chest", "spellwoven_feet"]: Hero.add_item(id)
	Game.p.level = 5
	for id in ["spellwoven_chest", "spellwoven_feet"]: Hero.equip({"id": id})
	check(not Hero.paint("chest", "dye_frost"), "no dye, no color")
	Hero.add_item("dye_frost")
	Hero.add_item("dye_ember")
	Hero.paint("chest", "dye_frost")
	Hero.paint("feet", "dye_ember")
	Hero.paint("head", "dye_ember")
	var l := Doll.layers(Game.p, false, "base")
	check(l.has("worn/leather_vest#2") and l.has("worn/leather_boots#1") and l.has("creator/cap#1") and l.has("creator/man#32"), "each piece takes its own dye")
	check(Hero.count("dye_frost") == 1, "and the dye isn't used up")

func _fights() -> void:
	print("Difficulty")
	for cls in ["fighter", "ranger", "magician"]:
		var r := await brawl(cls, "slime", 3)
		check(r[0] >= 3, "level 1 %s can handle slimes: %d kills, %ds, lowest health %d%%" % [cls, r[0], r[1], r[2]])
		r = await brawl(cls, "coyote", 12)
		check(r[0] < 12 and Game.player.dead > 0, "level 1 %s can't farm coyotes: fell after %d" % [cls, r[0]])

## Steps into a dungeon the way the door does.
func enter(id: String) -> void:
	var m := WorldMap.info(id)
	Game.travel.emit(id + {"warren": ":3", "tomb": ":2"}.get(id, ""), m.START, m.FACE) # the tiers closest to what its monsters are listed as
	await frames(2)
	while main.crossing: await frames(1)
	await frames(5)
func delve() -> Delve: return Game.delve
func enter_again(id: String) -> void:
	await cross("hearthlands")
	await enter(id)
func gadget(id: String) -> Gadget: return delve().gadgets.filter(func(g): return g.id == id)[0]
## Walks to a gadget and presses F on it.
func use(id: String) -> void:
	var g := gadget(id)
	var side := Combat.dir(g.rotation.y) * 1.6
	await warp(g.position.x + side.x, g.position.z + side.z)
	Game.player.global_position.y = WorldMap.ground(g.position.x + side.x, g.position.z + side.z) + 0.1
	await frames(6)
	await tap("interact")
	await frames(4)
func slay(which: Callable) -> int:
	var n := 0
	for m: Mob in Game.mobs.duplicate():
		if m.alive() and which.call(m):
			m.damage(999999, 0, 0, 0, 0)
			n += 1
	await frames(2)
	return n
## Beats an ambush, wave by wave. Returns how many monsters came.
func outlast(id: String) -> int:
	var n := 0
	for i in 60 * 20:
		await frames(1)
		n += await slay(func(m): return m.zone.has("called_up"))
		if delve().did(id): break
	return n
func trek(points: Array) -> void:
	for q in points:
		var off := await walk(q[0], q[1], 0, 900)
		check(off < 1.6, "walks to %s (off by %.1f%s)" % [q[2] if q.size() > 2 else q, off, "" if off < 1.6 else " at %s" % Game.player.global_position])

func _dungeons() -> void:
	print("Dungeon doors")
	await start("fighter")
	quiet()
	Game.player.invuln = 1e9
	await warp(0, 8)
	await frames(4)
	Game.player.invuln = 0
	await walk(0, 3.0, 0, 200)
	await frames(30)
	check(not main.menu.visible, "walking up to the portal in town leaves you alone")
	await tap("interact")
	check(main.menu.mode == "dungeon" and main.menu.visible and main.menu.queue.dungeon == "warren", "and F opens the dungeon's page")
	check(main.menu.queue.tier == 1, "at the tier for your level")
	main.menu.find_child("Tier2", true, false).pressed.emit()
	main.menu.find_child("EnterDungeon", true, false).pressed.emit()
	await frames(2)
	while main.crossing: await frames(1)
	await frames(5)
	check(WorldMap.id == "warren" and delve() != null, "going in takes you to a place of its own")
	check(world().mood.inside > 0.9, "and it's dark in there")
	check(Game.p.map == "hearthlands" and Vector2(Game.p.pos.x, Game.p.pos.z).distance_to(Vector2(0, 0)) < 6, "the save keeps you by the portal")
	check(WorldMap.tier == 2 and Game.mobs.filter(func(m): return m.id == "goblin_warrior" and not m.superior).all(func(m): return m.def.level == 3), "at the tier you picked, with its goblins at level 3")
	var first := delve()
	delve().put("lever_w", true)
	Game.player.invuln = 1e9
	Game.cam_yaw = Combat.angle_to(Vector3(-4.4, 0, 111.3), Game.player.global_position)
	Input.action_press("move_up")
	for i in 200:
		await frames(1)
		if main.crossing: break
	Input.action_release("move_up")
	while main.crossing: await frames(1)
	await frames(10)
	check(WorldMap.id == "hearthlands" and Combat.flat_dist(Game.player.global_position, Vector3.ZERO) < 7 and WorldMap.tier == 0, "the arch inside leads back to town")
	await enter("warren")
	check(delve() != first and not delve().did("lever_w") and not is_instance_valid(first), "the next visit is a new copy")
	await _warren()
	await _traps()
	await _boss_warren()
	await _tomb()
	await _boss_tomb()
	await _boxes()
	await _backpack()
	await _mine()
	await _course()
	await _pets()

func _warren() -> void:
	print("Grubtooth Warren")
	quiet()
	var p := Game.player
	p.invuln = 1e9
	var m := WorldMap.info("warren")
	check(Game.mobs.size() == m.MOBS.size() and Game.mobs.size() > 60, "%d monsters in %d rooms" % [Game.mobs.size(), m.ROOMS.size()])
	var astray := Game.mobs.filter(func(q): return absf(q.global_position.y - world().floor_at(q.global_position + Vector3.UP)) > 0.7 or Vector2(q.global_position.x - q.zone.x, q.global_position.z - q.zone.z).length() > 1.6)
	check(astray.is_empty(), "everyone stands where they were put %s" % [astray.map(func(q): return [q.def.name, q.global_position.round()])])
	await slay(func(q): return q.zone.room in ["guard", "kennel", "gallery"])
	await trek([[0, 92, "guardpost"], [0, 73]])
	var off := await walk(0, 60, 0, 200)
	check(off > 5, "the yard gate holds")
	await trek([[0, 80], [-12, 81], [-24, 79.4], [-43, 77.4, "kennels"]])
	await use("lever_w")
	check(delve().did("lever_w"), "the west lever moves")
	await frames(60)
	check(delve().busy("hounds") and not gadget("g_hounds").open, "and springs an ambush behind you")
	var came := await outlast("hounds")
	await frames(80)
	check(came == 6 and gadget("g_hounds").open, "beating all %d of them lifts the gate" % came)
	await warp(-30, 78)
	await trek([[-24, 79.4], [-10, 82], [8, 82], [24.5, 83.4, "the spike hall"], [29.6, 84], [39, 84, "over the bridge"], [44, 88.6]])
	await use("lever_e")
	await frames(90)
	check(gadget("g_yard").open, "both levers lift the yard gate")
	await warp(0, 72)
	await slay(func(q): return q.zone.room in ["hearth", "run", "jail", "bones", "store", "quarter"] and not q.zone.has("key"))
	await trek([[0, 58, "the great hearth"], [-2, 54], [-7, 46], [-13, 46], [-25, 46], [-27, 49.6, "an alcove"], [-28, 46.4], [-39, 45], [-40, 42.6, "the other alcove"], [-41, 45], [-52, 46], [-62, 46, "jail"], [-62, 30], [-60, 22, "bone pantry"]])
	await slay(func(q): return q.zone.get("key", "") == "key_jail")
	check(delve().did("key_jail") and not delve().did("clear_none"), "the jailer drops his key")
	await warp(13, 47)
	await trek([[30, 46], [50, 46.4, "powder store"], [59, 45]])
	off = await walk(70, 42, 0, 200)
	check(off > 4, "the cracked wall is in the way")
	await warp(52, 47)
	for g in delve().gadgets: if g is Gadget.Keg and Vector2(g.position.x - 60.2, g.position.z - 44).length() < 1: g.touched("hit")
	await frames(100)
	check(delve().did("crack_e"), "a keg brings it down")
	await trek([[60, 45.4], [70, 42], [80, 40, "quartermaster"]])
	await slay(func(q): return q.zone.get("key", "") == "key_store")
	await frames(90)
	check(gadget("g_hall").open, "two keys open the hall")
	await warp(0, 33)
	await slay(func(q): return q.zone.room == "chasm")
	await trek([[0, 27], [0, 17.6], [-5, 16.4], [-5, -0.6, "over the chasm"], [0, -3], [0, -12], [0, -21, "drum hall"]])
	await frames(40)
	check(delve().busy("drums") and not gadget("g_drum_s").open and not gadget("g_drum_n").open, "the drum hall shuts you in")
	came = await outlast("drums")
	await frames(90)
	check(came == 12 and gadget("g_drum_n").open, "three waves, %d monsters, then the way on opens" % came)
	await trek([[0, -30], [0, -44, "the last fire"], [0, -58], [0, -66, "the throne room"]])
	check(delve().goal().begins_with("Defeat the Goblin"), "all that's left is: %s" % delve().goal())

	print("  ledges")
	for q in [[6, 78, -0.6, 78, "the guardpost's perch"], [9, 38, 1.4, 38, "the horn's ledge"], [44, 37, 52.2, 37, "a store shelf"], [52, 55, 44.2, 55, "the other shelf"], [86, 38, 78.8, 38, "the quartermaster's"], [44.4, 80, 44.4, 88, "the gallery's"], [0, -91, 0, -85, "the throne"]]:
		await warp(q[2], q[3])
		var from := p.global_position.y
		await walk(q[0], q[1], 0, 400)
		check(p.global_position.y > from + 0.6, "you can walk up to %s (%.1f m)" % [q[4], p.global_position.y - from])

func _traps() -> void:
	print("Traps")
	await veteran("fighter", 10)
	for id in ["tomb", "warren"]:
		if id == "tomb": await cross("sunscar")
		await enter(id)
		await frames(60 * 15)
		check(Game.delve.left() == Game.delve.total(), "%s: left alone, nobody falls in a hole" % id)
	# and led round by the nose, from the far side of the gallery's pit
	Game.player.invuln = 1e9
	await warp(26, 88)
	await frames(60 * 6)
	print("        chased over the bridge: %d of %d still up" % [Game.mobs.filter(func(m): return m.alive() and m.zone.room == "gallery").size(), WorldMap.info("warren").MOBS.filter(func(q): return q[0] == "gallery").size()])
	await enter_again("warren")
	Game.player.invuln = 0
	quiet()
	var p := Game.player
	var hp: float = Game.p.hp
	await warp(18, 82.8)
	for i in 200: await frames(1)
	check(Game.p.hp < hp - 10, "spikes come up under you (lost %d)" % (hp - Game.p.hp))
	Game.p.hp = Game.stats.hp
	await warp(-24, 46)
	for i in 330:
		await frames(1)
		if Game.p.hp < Game.stats.hp * 0.8: break
	check(Game.p.hp < Game.stats.hp * 0.8 and p.global_position.x > -24.5, "a boulder flattens you and carries you down the hall")
	await warp(-27, 51.6)
	p.invuln = 0
	Game.p.hp = Game.stats.hp
	for i in 600: await frames(1)
	check(Game.p.hp >= Game.stats.hp - 1, "an alcove is safe from all of them")
	await warp(29.4, 88)
	await frames(10)
	Game.p.hp = Game.stats.hp
	p.invuln = 0
	p.global_position = Vector3(34, 6.5, 91)
	await frames(120)
	check(p.global_position.y < 2 and Game.p.hp >= Game.stats.hp - 1, "falling in a pit costs nothing, and you're down there (%s)" % p.global_position.round())
	# monsters fall too
	await warp(29, 84)
	p.invuln = 1e9
	var guard: Mob = Game.mobs.filter(func(m): return m.zone.room == "gallery" and m.id == "goblin_warrior")[0]
	guard.process_mode = Node.PROCESS_MODE_INHERIT
	guard.global_position = Vector3(32.5, 6.1, 84)
	await frames(5)
	guard.damage(1, PI, 30, 0, 0)
	for i in 120: await frames(1)
	check(not is_instance_valid(guard) or not guard.alive(), "a good shove sends a goblin off the bridge")
	# kegs, by hitting one
	await warp(-4.2, 84.6)
	var near := Game.mobs.filter(func(m): return m.zone.room == "guard").slice(0, 2)
	for i in 2: near[i].global_position = Vector3(-6.2 + i * 1.4, 1.1, 81.2)
	var had: float = near.reduce(func(t, m): return t + m.hp, 0.0)
	Game.cam_yaw = 0
	p.facing = PI
	Combat.melee(p.global_position, PI, 2.4, 120, {"mult": 0.01})
	await frames(90)
	check(near.size() > 0 and near.reduce(func(t, m): return t + maxf(0, m.hp), 0.0) < had * 0.6, "hitting a keg blows up the goblins around it")
	check(not delve().gadgets.any(func(g): return g is Gadget.Keg and g.visible and Combat.flat_dist(g.position, Vector3(-4.2, 0, 83)) < 1), "and the keg is gone")
	# the horn
	var caller: Mob = Game.mobs.filter(func(m): return m.zone.has("horn"))[0]
	var count := Game.mobs.size()
	caller.process_mode = Node.PROCESS_MODE_INHERIT
	await warp(4, 48)
	caller.join()
	await frames(60 * 4)
	check(Game.mobs.size() == count + 4, "a horn left alone brings four more")
	for m in Game.mobs: m.process_mode = Node.PROCESS_MODE_DISABLED
	for g in delve().gadgets: if g is Gadget.Camp: check(WorldMap.pocket(g.position.x, g.position.z) < -1.0 and g.position.y < WorldMap.ground(g.position.x, g.position.z) + 0.1, "%s burns clear of the walls" % g.id)
	# fires
	await slay(func(m): return m.zone.has("called_up") or m.zone.get("room", "") == "hearth")
	await warp(3.6, 53.6)
	Game.p.hp = 5
	await tap("interact")
	check(Game.p.hp > 5 and delve().flags.camp == "camp_hearth", "a fire heals you")
	await warp(-40, 78)
	p.invuln = 0
	p.hurt(1e6, Vector3.ZERO)
	await frames(60 * 4)
	check(p.dead <= 0 and Combat.flat_dist(p.global_position, Vector3(3.6, 0, 55)) < 3 and WorldMap.id == "warren", "and it's where you wake up")
	check(delve().flags.falls >= 1, "the fall is counted")

func _boss_warren() -> void:
	print("The Chieftain")
	await veteran("fighter", 9)
	await enter("warren")
	quiet()
	await slay(func(m): return m.zone.room == "throne" and not m.zone.has("boss"))
	var p := Game.player
	p.invuln = 1e9
	var boss := boss_of("goblin_chieftain")
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	await warp(-9, -64)
	boss.join()
	boss.global_position = Vector3(-9, WorldMap.height(-9, -76) + 0.1, -76)
	await frames(2)
	boss.facing = 0.0 # you were beyond the pillar when he set off
	boss.state = "strike"
	boss._move = "charge"
	boss._t = 0.5
	boss._strike_time = 0.5
	var dazed := false
	for i in 40:
		await frames(1)
		dazed = dazed or boss.stun > 2.0
	check(dazed and boss.ailing("expose"), "charging into a pillar leaves him dazed and open")
	boss.damage(500, 0, 0, 0, 0)
	var hurt_ := boss.hp
	p.invuln = 0
	p.hurt(1e6, Vector3.ZERO)
	await frames(60 * 4)
	check(hurt_ < boss.def.hp and boss.hp == boss.def.hp, "falling to him means starting the fight over")
	delve().clock = 300.0
	await slay(func(m): return not m.zone.has("boss"))
	var hoard: Hoard = Game.things.filter(func(t): return t is Hoard)[0]
	check(not hoard.visible, "no hoard yet")
	await warp(0, -76)
	await slay(func(_m): return true)
	await frames(160)
	check(hoard.visible and hoard.ready_to_use, "his hoard rises")
	check(delve().did("done") and delve().boxes().size() == 3, "a fast, thorough run earns %s" % [delve().boxes()])
	check(Game.p.delves.warren.clears == 1 and Game.p.delves.warren.best > 0, "the clear is on record (%s)" % Delve.clock_text(Game.p.delves.warren.best))
	await warp(0, -78)
	await frames(5)
	await tap("interact")
	await frames(200)
	check(Hero.count("warren_box") == 3, "three Material Boxes, in one stack")
	check(main.menu.mode == "haul" and main.menu.queue.haul.tier == 3 and delve().claimed, "and a page that shows what was in it")
	check(Game.p.delves.warren.tiers[3].clears == 1 and Game.p.coins > 80, "the tier's own record, and %s" % Coins.text(Game.p.coins))
	main.menu.close()
	await warp(0, -61)
	await walk(0, -58.4)
	await frames(20)
	while main.crossing: await frames(1)
	check(WorldMap.id == "hearthlands", "a second arch opens by the throne")

func _tomb() -> void:
	print("Pyramid of the Sunken King")
	await veteran("fighter", 14)
	await cross("sunscar")
	quiet()
	world().weather.process_mode = Node.PROCESS_MODE_DISABLED
	await warp(-93, 12)
	await frames(4)
	await walk(-88.7, 12, 0, 200)
	await tap("interact")
	check(main.menu.mode == "dungeon" and main.menu.queue.dungeon == "tomb", "Amberwell has a portal too")
	main.menu.close()
	await enter("tomb")
	quiet()
	var p := Game.player
	p.invuln = 1e9
	var info := WorldMap.info("tomb")
	check(Game.mobs.size() == info.MOBS.size() and Game.mobs.size() > 50, "%d monsters in %d rooms" % [Game.mobs.size(), info.ROOMS.size()])
	var astray := Game.mobs.filter(func(q): return absf(q.global_position.y - world().floor_at(q.global_position + Vector3.UP)) > 0.7 or Vector2(q.global_position.x - q.zone.x, q.global_position.z - q.zone.z).length() > 1.6)
	check(astray.is_empty(), "everyone stands where they were put %s" % [astray.map(func(q): return [q.def.name, q.global_position.round()])])
	await slay(func(q): return q.zone.room in ["ante", "embalm", "signs", "pit", "gallery", "treasury", "rest"])
	await trek([[-76, 14], [-76, 3, "antechamber"], [-76, -16], [-76, -33, "embalmers' room"]])
	await frames(20)
	var order: Array = delve().flags.rite_order
	var painted: Array = delve().gadgets.filter(func(g): return g is Gadget.Mural)[0]._shown
	check(order.size() == 4 and painted == order, "the wall shows today's order %s" % [order])
	await trek([[-70, -36], [-48, -36, "past the flames"]])
	var plates: Array = info.GADGETS.filter(func(q): return q.kind == "rite")[0].plates
	var step := func(i: int):
		await warp(-34, -36)
		await frames(15)
		await warp(plates[i][0], plates[i][1])
		await frames(16)
	await step.call(order[0])
	check(delve().flags.rite_n == 1, "the first right plate lights up")
	await step.call(order[2])
	check(delve().flags.rite_n == 0 and Game.mobs.filter(func(m): return m.zone.has("called_up")).size() == 2, "a wrong one puts them out and wakes two guards")
	await slay(func(m): return m.zone.has("called_up"))
	for i in order: await step.call(i)
	await frames(80)
	check(delve().did("rite") and gadget("g_rite").open, "all four in order open the way")
	await warp(-22, -36)
	await trek([[-12, -36], [6, -36, "the sand pit"], [6, -51, "the shrine"], [6, -40], [22, -36], [40, -36, "guards' vault"]])
	await slay(func(q): return q.zone.room == "vault")
	await frames(80)
	await trek([[48, -33], [48, -22], [48, -12], [41.6, -8.4], [41.6, 0, "along the walkway"], [54.4, 0], [54.4, 16.6], [48, 20, "past the long gallery"], [48, 36, "treasury"]])
	await use("lever_sun")
	await frames(90)
	check(gadget("g_sun").open, "the sun disc turns the door")
	await warp(38.5, 44)
	await trek([[30, 44], [14, 44, "the crypt"]])
	await frames(40)
	check(delve().busy("crypt") and not gadget("g_sun").open, "the crypt shuts behind you")
	var came := await outlast("crypt")
	await frames(90)
	check(came == 11 and gadget("g_crypt").open, "%d of the dead king's guards later, it opens" % came)
	# the vizier and his idols
	await warp(-12, 44)
	await trek([[-24, 44, "the vizier's room"]])
	var vizier: Mob = Game.mobs.filter(func(m): return m.zone.get("elite", "") == "Vizier Khet")[0]
	check(vizier.def.name == "Vizier Khet" and vizier.superior and vizier.shielded(), "Vizier Khet hides behind two idols")
	var full := vizier.hp
	Combat.strike(vizier, {"mult": 5.0}, p.global_position)
	var soft := full - vizier.hp
	await slay(func(q): return q.zone.room == "vizier" and q != vizier) # nobody to hit by accident
	await get_tree().create_timer(0.3, true, false, true).timeout # let the hit's slow motion pass
	for id in ["idol_n", "idol_s"]:
		var g := gadget(id)
		await warp(g.position.x + Combat.dir(g.rotation.y).x * 1.7, g.position.z + Combat.dir(g.rotation.y).z * 1.7)
		for i in 8:
			if delve().did(id): break
			Combat.melee(p.global_position, Combat.angle_to(p.global_position, g.position), 2.4, 120, {"mult": 0.001})
			await frames(12)
		check(delve().did(id), "%s breaks" % id)
	vizier.hp = full
	Combat.strike(vizier, {"mult": 5.0}, p.global_position)
	check(not vizier.shielded() and full - vizier.hp > soft * 4, "without them he takes %d instead of %d" % [full - vizier.hp, soft])
	await slay(func(q): return q.zone.room == "vizier")
	await frames(80)
	await warp(-32, 34)
	await trek([[-32, 29.5], [-32, 24], [-35.6, 24.4, "an alcove"], [-32, 23], [-32, 17.4], [-28.4, 17.4], [-32, 16], [-32, 10.6], [-36, 4, "king's rest"], [-24, 2], [-10, 2], [0, -2, "the sun court"]])
	check(not gadget("g_court").open, "the last door waits for the court to fall quiet")
	await slay(func(q): return q.zone.room == "court")
	await frames(90)
	check(delve().did("clear_court") and gadget("g_court").open, "then opens")
	await warp(17, 2)
	await trek([[30, 2, "the lift"]])
	await tap("interact")
	await frames(20)
	check(p.global_position.y > 47 and not WorldMap.inside(p.global_position), "which carries you up to the summit (%.0f m)" % p.global_position.y)
	await frames(60)
	check(world().mood.inside < 0.05, "in broad daylight")

func _boss_tomb() -> void:
	print("The Warlord")
	quiet()
	var p := Game.player
	await slay(func(m): return m.zone.get("room", "") == "summit" and not m.zone.has("boss"))
	var boss := boss_of("sandgoblin_chieftain")
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	await warp(104, -100)
	p.invuln = 1e9
	await frames(60)
	check(boss.grow == 1.0 and not boss.shielded(), "he starts at his own size, idols asleep")
	var calm: float = boss.def.speed
	boss.damage(roundi(boss.def.hp * 0.52), 0, 0, 0, 0)
	var drank := false
	for i in 420:
		await frames(1)
		drank = drank or boss.state == "drink"
		if boss.grow >= 2.0: break
	check(drank and boss.grow == 2.0 and boss.power == 2.0 and boss.haste == 1.5, "at half health he drinks, doubles in size and speeds up from %.1f to %.1f" % [calm, calm * boss.haste])
	check(delve().did("rage") and boss.shielded(), "and the summit wakes: two idols shield him")
	var jet: Traps.Jet = delve().gadgets.filter(func(g): return g is Traps.Jet and g.spec.has("when"))[0]
	var fire := false
	for i in 330:
		await frames(1)
		fire = fire or jet._fire.visible
	check(fire, "and fire crosses the floor")
	for id in ["idol_w", "idol_e"]: for i in 5: gadget(id).touched("hit")
	check(not boss.shielded(), "breaking the idols opens him up")
	p.invuln = 0
	_sturdy()
	var lost := 0.0
	for i in 900:
		var was: float = Game.p.hp
		await frames(1)
		lost = maxf(lost, was - Game.p.hp)
	check(lost > 0, "he lands hits at that size (hardest %d)" % lost)
	p.invuln = 1e9
	var hoard: Hoard = Game.things.filter(func(t): return t is Hoard)[0]
	boss.damage(99999, 0, 0, 0, 0)
	await frames(170)
	check(hoard.visible and hoard.ready_to_use, "his hoard rises")
	await warp(104, -101.6)
	await frames(5)
	await tap("interact")
	await frames(220)
	check(Hero.count("tomb_box") >= 1 and main.menu.mode == "haul", "with %d boxes in it" % Hero.count("tomb_box"))
	main.menu.close()
	_check_spoils()

## Every class and tier 2 class can roll something it can use, and nothing it can't.
func _check_spoils() -> void:
	print("  chests")
	var was := Game.p
	for d in ["warren", "tomb"]:
		for cls in Classes.ALL:
			for job in [""] + Jobs.ALL.keys().filter(func(k): return Jobs.ALL[k].from == cls):
				Game.p = Game.new_character(cls)
				Game.p.level = 30
				Game.p.job = job
				var t := Spoils.table(d, 5)
				var bad := t.filter(func(q): return q.kind in ["weapon", "armor"] and Hero.why_not(q.id))
				check(bad.is_empty() and t.filter(func(q): return q.kind == "armor").size() == 5 and (t.any(func(q): return q.kind == "weapon") or d == "warren" and job), "%s %s: %d weapons and a set in the %s" % [cls, job, t.filter(func(q): return q.kind == "weapon").size(), d])
	Game.p = Game.new_character("fighter")
	seed(5)
	var hits := 0
	for i in 20000: hits += Spoils.roll("warren", 1).filter(func(q): return q.kind == "armor").size()
	check(absf(hits / 100000.0 - Spoils.PIECE) < 0.004, "rolls match the odds on the page (%.2f%%)" % (hits / 1000.0))
	check(Spoils.RARE[4] <= 1.3 and Spoils.level("warren", 1) == 1, "odds only creep up, and tier 1 starts at level 1")
	for t in range(1, 5): check(Spoils.coins("tomb", t + 1) > Spoils.coins("tomb", t) and Monsters.tiered("sand_worm", "tomb", t + 1).hp > Monsters.tiered("sand_worm", "tomb", t).hp, "tier %d is harder and pays more" % (t + 1))
	Game.p = was
	Hero.recalc()

func _mine() -> void:
	print("Glimmerdeep Mine")
	if main.menu.visible: main.menu.close()
	await start("fighter")
	quiet()
	await warp(-84, 22)
	await walk(-88.6, 22)
	await tap("interact")
	while main.crossing: await frames(1)
	await frames(5)
	check(WorldMap.id == "mine" and WorldMap.tier == 0 and Game.mobs.size() == 10, "the old cave is a mine, with %d pests" % Game.mobs.size())
	var nodes := Game.things.filter(func(t): return t is GatherNode)
	var short := WorldMap.GATHER.filter(func(g): return nodes.filter(func(n): return n.kind == g.kind).size() < g.count)
	check(short.is_empty() and nodes.all(func(n): return WorldMap.roofed(n.position.x, n.position.z)), "%d veins, all of them in rooms" % nodes.size())
	Game.p.life.mining.lv = 9
	var geode: GatherNode = nodes.filter(func(n): return n.kind == "geode")[0]
	for i in 24:
		geode.ready_to_use = true
		geode.reward()
	await frames(150)
	check(Game.p.bag.any(func(b): return Items.ALL[b.id].has("element")), "some geodes hold a raw gem")
	await cross("hearthlands")

func _course() -> void:
	print("Trial of the Pyramid")
	await veteran("fighter", 12)
	await cross("sunscar")
	world().weather.process_mode = Node.PROCESS_MODE_DISABLED
	quiet()
	await warp(66, -8)
	await walk(72.6, -8)
	await tap("interact")
	check(main.menu.mode == "dungeon" and main.menu.queue.dungeon == "course", "the pyramid's door starts the course")
	main.menu.find_child("EnterDungeon", true, false).pressed.emit()
	await frames(2)
	while main.crossing: await frames(1)
	await frames(5)
	var p := Game.player
	check(WorldMap.id == "course" and Game.mobs.is_empty(), "no monsters in there")
	await walk(0, 54.4)
	for q in [[0, 48.8], [2.8, 45.2], [0, 41.5]]: check(await walk(q[0], q[1], 4.0) < 0.9 and p.global_position.y > 19.5, "jumps to the stone at %s" % [q])
	p.global_position = Vector3(5, 20, 38)
	await frames(100)
	check(p.global_position.y < 16 and Game.p.hp >= Game.stats.hp - 1, "a fall costs nothing but the climb")
	var raft: Gadget = delve().gadgets.filter(func(g): return g is Climbing.Drift)[0]
	p.global_position = raft.spot(delve().clock) + Vector3.UP * 0.1
	var was := p.global_position.x
	await frames(60)
	check(absf(p.global_position.x - was) > 1.0 and absf(p.global_position.x - raft.spot(delve().clock).x) < 0.6, "a drifting slab carries you")
	var slab: Gadget = delve().gadgets.filter(func(g): return g is Climbing.Crumble)[0]
	p.global_position = slab.position + Vector3.UP * 0.1
	await frames(80)
	check(p.global_position.y < slab.position.y - 0.3 or p.global_position.x < 21, "a cracked one gives way")
	# a blade, with and without the feet for it
	Game.p.life.agility.lv = 1
	Game.p.hp = Game.stats.hp
	var hits := [0, 0]
	seed(3)
	for round_ in 2:
		Game.p.life.agility.lv = [0, 25][round_]
		for i in 200:
			p.invuln = 0
			Delve._missed = -9.0
			Game.p.hp = Game.stats.hp
			p.dead = 0
			hits[round_] += int(Delve.sting(0.01, p.global_position + Vector3.RIGHT))
	check(hits[0] == 200 and hits[1] > 70 and hits[1] < 130, "Agility 25 makes half the traps miss (%s of 200)" % [hits])
	Game.p.life.agility = {"lv": 1, "exp": 0}
	p.invuln = 1e9
	var box: Gadget = gadget("t8")
	await warp(box.position.x - 1.2, box.position.z)
	await frames(6)
	await tap("interact")
	await frames(90)
	check(delve().found.size() == 1, "a treasure on the way")
	var coins: int = Game.p.coins
	await warp(76, -135.4)
	await frames(6)
	await tap("interact")
	await frames(80)
	check(main.menu.mode == "haul" and Game.p.life.agility.lv == 3 and Game.p.life.agility.exp == 180 - Life.need(1) - Life.need(2) and Game.p.coins > coins + 400, "the vault pays out and teaches Agility")
	main.menu.find_child("Home", true, false).pressed.emit()
	await frames(2)
	while main.crossing: await frames(1)
	check(WorldMap.id == "sunscar", "and it's back out the front door")
	await cross("hearthlands")

func _pets() -> void:
	print("Companions and sets")
	await start("thief")
	quiet()
	Hero.add_item("nibs")
	Hero.use_item({"id": "nibs"})
	await frames(5)
	var pet: Companion = Game.player.pet
	await warp(0, 20)
	await frames(60)
	check(is_instance_valid(pet) and Combat.flat_dist(pet.global_position, Game.player.global_position) < 3, "Nibs comes along")
	await walk(8, 24)
	await frames(60)
	check(Combat.flat_dist(pet.global_position, Game.player.global_position) < 3, "and keeps up")
	Hero.remove_item({"id": "nibs"})
	await frames(3)
	check(Game.p.pet == "" and not is_instance_valid(pet), "and stays behind when you give him away")
	Game.p.level = 12
	for s in Outfits.SLOTS: Hero.add_item("hexweaver_" + s)
	Hero.add_item("iron_helm")
	check(not Hero.can_wear("iron_helm") and not Hero.can_wear("leather_vest") and Hero.can_wear("hexweaver_chest") and not Hero.can_wear("howling_helm") and Hero.can_wear("howling_helm_light"), "thieves wear light armor and nothing heavier")
	check(Items.ALL.keys().all(func(k): return Items.ALL[k].get("slot", "") not in Outfits.SLOTS or Items.ALL[k].has("armor") or Items.ALL[k].has("starter")), "every piece of armor has a type, starter clothes aside")
	for kin in Outfits.RARES:
		var three: Array = Outfits.TYPES.keys().map(func(t): return Items.ALL[Outfits.fit(kin, {"cls": {"light": "thief", "medium": "pirate", "heavy": "fighter"}[t]})])
		if three[0].armor != "light" or three[1].armor != "medium" or three[2].armor != "heavy" or not (three[0].stats.get("def", 0) <= three[1].stats.get("def", 0) and three[1].stats.get("def", 0) < three[2].stats.def): check(false, "%s in three types: %s" % [kin, three.map(func(q): return q.stats)])
		for a in three: for b in three: if a != b and b.stats.keys().all(func(k): return a.stats.get(k, 0) >= b.stats[k]): check(false, "%s %s is better than %s in everything %s" % [a.name, a.stats, b.name, b.stats])
	Game.stats.find = 1e6 # every roll comes up
	Mob.spoils("bear", Game.player.global_position)
	await frames(150)
	check(Game.p.best.bear.found.get("bearhide_cuirass", 0) == 1 and Hero.count("bearhide_cuirass") == 0, "one on the bear's page")
	Hero.recalc()
	check(Hero.count("bearhide_cuirass_light") == 1, "a thief finds the light one")
	for s in Outfits.SLOTS: Hero.equip({"id": "hexweaver_" + s, "plus": 0})
	check(Outfits.bonus(Game.p).get("atkPct", 0) == 9 and Game.stats.resRegen > 3, "five pieces earn the whole bonus: %s" % [Outfits.bonus(Game.p)])
	var old := Game.new_character("magician")
	old.erase("fitted")
	old.bag = [{"id": "gorehorn_helm", "n": 1, "plus": 0}, {"id": "gorehorn_helm_light", "n": 1, "plus": 0}]
	old.equip.chest = {"id": "iron_cuirass", "plus": 0}
	Game.upgrade(old)
	check(old.equip.chest.id == "spellwoven_chest", "an old save's iron turns into the same piece in its own type")
	check(old.bag.size() == 1 and old.bag[0].id == "gorehorn_helm_light" and old.bag[0].n == 2, "and so do rares in the bag")

## Takes hold of a box's lid and lifts it this far, the way a mouse would, then lets go.
func heft(o: BoxOpening, by: float) -> void:
	var at := o.grip()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = at
	o._on_crate(click)
	for i in 41:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		move.position = at + Vector2.UP * by * BoxOpening.PULL * i / 40.0
		if not o.opened: o._on_crate(move)
		await get_tree().process_frame
	click = click.duplicate()
	click.pressed = false
	click.position = at + Vector2.UP * by * BoxOpening.PULL
	o._on_crate(click)

func _boxes() -> void:
	print("Material Boxes")
	await start("ranger")
	quiet()
	var m: Menu = main.menu
	Hero.add_item("warren_box", 3)
	check(Hero.used("consumables") == 3, "boxes stack in the bag") # with the potions and tonics
	m.open()
	m.page = "inventory"
	m.bag_tab = "consumables"
	m._inspected = "warren_box"
	m.render()
	m.find_child("OpenBox", true, false).pressed.emit()
	await frames(3)
	var o: BoxOpening = m.find_child("BoxOpening", true, false)
	var inside := Stickers.sealed("warren_box").duplicate(true)
	await heft(o, 0.35)
	check(o.lift > 0.25 and not o.opened and Hero.count("warren_box") == 3, "lifting the lid a little shows light, not prizes")
	await frames(120)
	check(o.lift == 0.0 and not o.opened, "and it drops shut when you let go")
	m.close()
	m.open_box("warren_box")
	await frames(3)
	check(Stickers.sealed("warren_box") == inside, "backing out doesn't change what's inside")
	o = m.find_child("BoxOpening", true, false)
	await heft(o, 0.8)
	await frames(200)
	check(o.opened and Hero.count("warren_box") == 2, "a good lift opens it")
	check(o.prizes.filter(func(q): return q.has("sticker")).size() >= 1 and Game.p.stickers.size() >= 1, "there's a sticker in it")
	check(o.prizes.all(func(q): return q.has("sticker") or Hero.count(q.id) >= q.n), "and the rest is in your bag")
	check(m.find_child("OpenAnother", true, false) != null, "the next one is a click away")
	m.close()
	for id in Stickers.BOXES:
		var tiers := {}
		var worth := 0
		for i in 3000:
			for q in Stickers.fill(id):
				if q.has("sticker"):
					tiers[Stickers.ALL[q.sticker].rarity] = tiers.get(Stickers.ALL[q.sticker].rarity, 0) + 1
					if Stickers.ALL[q.sticker].from not in [Stickers.BOXES[id].dungeon, "both"]: check(false, "%s came out of the wrong box" % q.sticker)
				else: worth += Items.sell_price({"id": q.id, "plus": 0}) * q.n
		check(tiers.size() == 5 and tiers.common > tiers.uncommon and tiers.uncommon > tiers.rare and tiers.rare > tiers.epic and tiers.epic > tiers.legendary, "%s: 3000 boxes, worth %d each, stickers %s" % [id, worth / 3000, tiers])

func _backpack() -> void:
	print("Stickers")
	for id in Stickers.ALL:
		if not ResourceLoader.exists("res://assets/stickers/%s.png" % id): check(false, id + " has no picture")
		for part in Stickers.ALL[id].fx: if part.kind not in ["halo", "ring", "wings", "disc", "beam"] and not Flair.ART.has(part.art) and not Flair.CHEST_ART.has(part.art): check(false, "%s has no %s" % [id, part.art])
	Game.p.stickers = {"golden_scarab": 2, "night_owl": 1, "boo": 1, "eye_see_you": 1}
	Game.p.pack = []
	Game.p.flair = []
	var m: Menu = main.menu
	m.page = "stickers"
	m.open()
	await frames(4)
	var s: StickerBook = m.find_child("StickerBook", true, false)
	var mid := s._view.size / 2
	var put := func(id: String, at: Vector2):
		s._take(id)
		var hit := s._ray(at)
		if hit: s.stick(hit[0], hit[1])
	put.call("golden_scarab", mid)
	put.call("night_owl", mid + Vector2(40, 60))
	put.call("boo", mid + Vector2(-50, 40))
	check(Game.p.pack.size() == 3 and Stickers.spare("golden_scarab") == 1 and Stickers.spare("boo") == 0, "stickers go on the bag, one copy each")
	check(Stickers.active() == ["golden_scarab", "night_owl", "boo"] and Game.player.flair.on == Stickers.active(), "the first three effects switch on by themselves")
	put.call("eye_see_you", mid + Vector2(0, -60))
	check(not Stickers.toggle("eye_see_you"), "a fourth has to wait")
	Stickers.toggle("boo")
	check(Stickers.toggle("eye_see_you") and Stickers.active() == ["golden_scarab", "night_owl", "eye_see_you"], "until you turn one off")
	check(s._bag._stuck.size() == 4 and s._bag._stuck.all(func(q): return q.mesh.get_surface_count() == 1), "every sticker is cut to fit the cloth")
	var hit := s._ray(mid)
	s.chosen = Backpack.under(Game.p.pack, hit[0], hit[1])
	check(s.chosen == 0, "clicking a stuck one picks it")
	s._peel()
	check(Game.p.pack.size() == 3 and Stickers.spare("golden_scarab") == 2 and "golden_scarab" not in Stickers.active(), "peeling it off gives it back, and its effect goes with it")
	m.close()
	Game.save()
	var back: Dictionary = Game.saves().filter(func(q): return q.id == Game.p.id)[0]
	check(back.pack == Game.p.pack and back.flair == Game.p.flair, "the bag is saved as you left it")
	check(Net.card().flair == Stickers.active() and Net._clean({"flair": ["boo", "nonsense", 7, "night_owl"]}).flair == ["boo", "night_owl"], "friends are told which effects to draw")
	for id in Stickers.ALL: # wear everything once, on the move
		Game.player.flair.wear([id])
		Input.action_press("move_up")
		await frames(12)
		Input.action_release("move_up")
	check(true, "all %d effects run" % Stickers.ALL.size())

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
	check(ok >= spots.size() - 4, # others can stand in the way
		 "%d of %d dug up treasure (bag %s)" % [ok, spots.size(), Game.p.bag.map(func(b): return "%s x%d" % [b.id, b.n])])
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
		if Doll.PLAYER_ANIMS[a][0] in ["thrust","swing","sweep","archery","blades","casting","fists","powder","martial","salvo","veil","brawl","wheel"]: continue # Class-specific poses, tested in player_motion.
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
	menu._buy("homespun_head")
	menu._sell_some({"id": "oak_log", "plus": 0}, 5)
	menu.close()
	check(Hero.owns("homespun_head"), "buying and selling")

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
	var town := [[-110, 13], [-91.5, 6.6], [-82, 6.8], [-64, 8]] # round the portal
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

## Enough health to stand there and take it.
func _sturdy() -> void:
	Game.stats.hp = 1e6
	Game.p.hp = 1e6

func boss_of(id: String) -> Mob: return Game.mobs.filter(func(m): return m.id == id)[0]

func _desert_tricks() -> void:
	print("Desert monsters")
	await veteran("ranger", 14)
	await cross("sunscar")
	world().weather.process_mode = Node.PROCESS_MODE_INHERIT
	var p := Game.player
	for id in ["rogue", "ranger", "tank", "mage"]: for i in 2: Mob.spawn("sandgoblin_" + id, {"x": -20, "z": 40, "r": 8}) # up from the pyramid for the afternoon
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
	crew[0].damage(1, 0, 0, 0, 0) # a rogue might flip clear of a real swing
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
	check(world().weather.gust(Vector3(-86, 1, 14)) == Vector3.ZERO, "but not in town")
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
	check(Game.p.coins > coins + 100, "a cache pays out")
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
