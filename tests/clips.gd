extends "res://tests/playtest.gd"
## Plays one class through a short staged fight, for tools/clips.sh to film. --class=fighter, or a tier 2 class: --class=knight
func hold(a: String, n: int) -> void:
	Input.action_press(a)
	await frames(n)
	Input.action_release(a)

func _ready() -> void:
	main = get_parent()
	await frames(5)
	var cls := "fighter"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--class="): cls = a.trim_prefix("--class=")
	Mob.superior_rate = 0.0
	if Jobs.ALL.has(cls):
		await _job(cls)
		return
	await start(cls)
	main.hud.modulate.a = 0.0
	quiet()
	for m in Game.mobs: m.global_position.y = -60
	var p := Game.player
	await warp(4, -44)
	Game.p.level = 7
	for id in Classes.ALL[cls].skills: Game.p.skills[id] = 1
	Hero.recalc()
	Game.p.binds = Classes.ALL[cls].skills.filter(func(q): return Classes.SKILLS[q].type == "active") + ["", "", "", ""]
	Game.p.res = 1e3
	Game.cam_yaw = 0.35
	Game.cam_pitch = 0.36
	Game.cam_dist = 7.2
	var far: float = 3.2 if cls in ["fighter", "thief", "pirate"] else 7.5
	var foes := []
	var ring := func(n: int):
		for i in n:
			var a := p.look() + (i - (n - 1) / 2.0) * 0.55
			var m := Mob.spawn(["slime", "coyote", "wolf"][i % 3], {"x": p.global_position.x, "z": p.global_position.z, "r": 3, "called": true, "leash": 90.0})
			var at := p.global_position + Combat.dir(a) * (far + 1.5 * (i % 2))
			m.global_position = Vector3(at.x, WorldMap.height(at.x, at.z) + 0.1, at.z)
			m.hp = 140
			m.def = m.def.duplicate()
			m.def.hp = 140
			m.def.atk = 1
			foes.append(m)
	await frames(20)
	print("ACTION at frame ", Engine.get_frames_drawn())
	Input.action_press("move_up")
	await frames(26)
	ring.call(3)
	await frames(8)
	Input.action_release("move_up")
	await hold("attack", 80)
	await tap("heavy_attack")
	await frames(56)
	if cls != "pirate":
		await tap("swap")
		await frames(14)
		await hold("attack", 66)
	ring.call(4)
	await tap("skill_1")
	await frames(62)
	Game.p.res = 1e3
	await tap("skill_2")
	await frames(96)
	Input.action_press("move_up")
	for k in 2: # and their way of getting about
		if cls == "fighter": await hold("jump", 26)
		else:
			await tap("jump")
			await frames(14)
			await tap("jump")
		await frames(44)
	Input.action_release("move_up")
	await frames(6)
	get_tree().quit()

## The tier 2 classes: a combo, a heavy, then every skill.
func _job(job: String) -> void:
	var q: Dictionary = Jobs.ALL[job]
	await start(q.from)
	main.hud.modulate.a = 0.0
	quiet()
	for m in Game.mobs: m.global_position.y = -60
	var p := Game.player
	await warp(4, -44)
	Game.p.level = 22
	Hero.advance(job)
	for id in q.skills: Game.p.skills[id] = 1
	Hero.changed()
	var acts: Array = q.skills.filter(func(id): return Classes.SKILLS[id].type == "active")
	Game.p.binds = (acts + ["", "", "", ""]).slice(0, 6)
	Game.cam_yaw = 0.35
	Game.cam_pitch = 0.4
	var w := Classes.weapon(Game.p, Hero.weapon_type())
	var far := 3.0 if w.kind == "melee" else 7.5
	Game.cam_dist = 8.2 if w.kind == "melee" else 9.5
	var foes := []
	var ring := func(n: int):
		for m in foes: if is_instance_valid(m) and m.alive(): m.damage(99999, 0, 0, 0, 0)
		foes.clear()
		for i in n:
			var a := p.look() + (i - (n - 1) / 2.0) * 0.5
			var m := Mob.spawn(["wolf", "coyote", "goblin_warrior"][i % 3], {"x": p.global_position.x, "z": p.global_position.z, "r": 3, "called": true, "leash": 90.0})
			var at := p.global_position + Combat.dir(a) * (far + 1.4 * (i % 2))
			m.global_position = Vector3(at.x, WorldMap.height(at.x, at.z) + 0.1, at.z)
			m.def = m.def.duplicate()
			m.def.hp = 1500
			m.hp = 1500
			m.def.atk = 1
			m.def.speed *= 0.5
			foes.append(m)
	await frames(20)
	for m in get_tree().get_nodes_in_group("temporary"): if m is Loot: m.queue_free()
	print("ACTION at frame ", Engine.get_frames_drawn())
	ring.call(3)
	await frames(10)
	await hold("attack", 74)
	await tap("heavy_attack")
	await frames(62)
	for i in acts.size():
		ring.call(5)
		Game.p.res = 1e3
		await frames(8)
		await tap("skill_%d" % (i + 1))
		await frames(112 if q.from == "magician" and job != "blitz_mage" else 94)
	await frames(10)
	get_tree().quit()
