extends "res://tests/playtest.gd"
## Climbs the Ladder Tree for real, one jump at a time, then falls off it, rides a vine, sits by the fire and opens the vault.
##   godot --headless --fixed-fps 60 -- --canopy
func _ready() -> void:
	main = get_parent()
	await frames(5)
	await start("fighter") # the class with no second jump
	await _door()
	await _climb()
	await _top()
	end()
	print("CANOPY: %d problems" % fails)
	await _finish()

func arrive() -> void:
	await frames(2)
	while main.crossing: await frames(1)
	await frames(5)

func _door() -> void:
	print("The Ladder Tree")
	Game.p.level = 20
	Hero.recalc()
	await cross("jadewood")
	quiet()
	var q := WorldMap.door("canopy")
	check(q.map == "jadewood", "its door is in the Jadewood")
	var step := WorldMap.doorstep("canopy")
	await warp(step.x + sin(q.turn) * 3, step.y + cos(q.turn) * 3)
	await walk(q.x + sin(q.turn) * 2.4, q.z + cos(q.turn) * 2.4, 0, 200)
	await tap("interact")
	check(main.menu.mode == "dungeon" and main.menu.queue.dungeon == "canopy", "you can walk up to it, and F starts the course")
	main.menu.find_child("EnterDungeon", true, false).pressed.emit()
	await arrive()
	check(WorldMap.id == "canopy" and Game.mobs.is_empty() and WorldMap.inside(Game.player.global_position), "it's dim at the bottom, and nobody's in there")

func steer(to: Vector3) -> void: Game.cam_yaw = atan2(Game.player.global_position.x - to.x, Game.player.global_position.z - to.z)
func halt() -> void:
	Input.action_release("move_up")
	Input.action_release("jump")
## One jump, off the edge of whatever's `half` wide at `from`. True if it lands.
func leap(from: Vector3, half: float, to: Vector3, wide: float, moving := Callable()) -> bool:
	var p := Game.player
	var left := false
	for i in 260:
		if moving.is_valid(): to = moving.call()
		steer(to)
		if Combat.flat_dist(p.global_position, to) > 0.25: Input.action_press("move_up")
		else: Input.action_release("move_up")
		if p.is_on_floor() and not left and Combat.flat_dist(p.global_position, from) > half - 0.4 and to.y > from.y - 0.1: Input.action_press("jump")
		else: Input.action_release("jump")
		if not p.is_on_floor(): left = true
		await frames(1)
		if p.is_on_floor() and absf(p.global_position.y - to.y) < 0.35 and Combat.flat_dist(p.global_position, to) < wide:
			halt()
			return true
		if p.global_position.y < minf(from.y, to.y) - 3: break
	halt()
	return false

func _climb() -> void:
	var p := Game.player
	var at := Vector3(0, 2, 12)
	var half := 0.1
	await walk(1.5, 12)
	at = p.global_position
	var n := 0
	var wide := {"deck": 3.0, "beam": 0.8, "drift": 1.6}
	for g in WorldMap.info("canopy").GADGETS:
		if g.kind not in ["shelf", "pad", "deck", "crumble", "cap", "beam", "drift"] or g.get("side", false): continue
		n += 1
		var to := Vector3(g.get("x", 0), g.y, g.get("z", 0))
		var ok := false
		var tries := 0
		while not ok and tries < 4:
			tries += 1
			if tries > 1:
				p.global_position = at + Vector3.UP * 0.1
				p.velocity = Vector3.ZERO
				await frames(190)
			match g.kind:
				"drift":
					var raft: Gadget = delve().gadgets.filter(func(t): return t is Climbing.Drift and t.spec == g)[0]
					while raft.spot(delve().clock).distance_to(raft.spot(-g.get("lead", 0.0))) > 0.4: await frames(1)
					ok = await leap(at, half, raft.spot(delve().clock), 1.4, func(): return raft.spot(delve().clock))
					if ok:
						var far := Vector3(g.to[0], g.y, g.to[1])
						while raft.spot(delve().clock).distance_to(far) > 0.5: await frames(1)
						to = raft.spot(delve().clock)
						ok = Combat.flat_dist(p.global_position, to) < 1.6
				"beam":
					var end_ := Vector3(g.to[0], g.to[1], g.to[2])
					if Combat.flat_dist(at, to) > half + 0.3: await leap(at, half, to, 0.8)
					p.invuln = 99
					await walk(end_.x, end_.z, 0, 400)
					ok = absf(p.global_position.y - end_.y) < 0.6 and Combat.flat_dist(p.global_position, end_) < 0.9
					p.invuln = 0
					to = end_
				_:
					ok = await leap(at, half, to, g.get("half", 1.1) + 0.15)
					if g.kind == "cap" and ok: await frames(2)
		if not ok or tries > 1: check(ok, "%d: %s at %.1f m%s" % [n, g.kind, to.y, "" if ok else ", standing at %s" % p.global_position])
		if not ok: p.global_position = to + Vector3.UP * 0.1
		at = to
		half = {"beam": 0.5, "drift": 1.5, "crumble": 1.1}.get(g.kind, g.get("half", 1.0))
		if g.kind in ["shelf", "pad", "deck"]: await frames(8)
	check(true, "%d pieces climbed, to %.1f m" % [n, p.global_position.y])
	check(delve().perch == 5, "every platform counted")
	var hole: Vector2 = WorldMap.info("canopy").HOLE
	var away := (Vector2(at.x, at.z) - hole).normalized() * 7.0 + hole
	check(await leap(at, half, Vector3(away.x, Canopy.top(away.x, away.y), away.y), 2.6), "and out through the hole in the leaves")
	await frames(60)
	check(not WorldMap.inside(p.global_position) and Game.world.mood.inside < 0.1, "into the sun")

func _top() -> void:
	var p := Game.player
	var I := WorldMap.info("canopy")
	Game.p.hp = Game.stats.hp
	p.global_position = Vector3(0, 70, 30)
	await frames(260)
	check(p.global_position.y < 6 and p.is_on_floor() and Game.p.hp >= Game.stats.hp - 1, "sixty meters down, and not a scratch (%s)" % p.global_position)
	var vine: Thing = Game.things.filter(func(t): return t is Treetop.Vine)[0]
	await warp(vine.position.x + 1.2, vine.position.z + 1.2)
	await frames(6)
	await tap("interact")
	await frames(10)
	check(p.global_position.distance_to(delve().roost) < 1.0 and p.global_position.y > 45, "a vine takes you back to the last platform")
	var h: Thing = Game.things.filter(func(t): return t is Treetop.Hearth)[0]
	p.global_position = h.position + Vector3(4.6, 0.4, 0)
	await frames(20)
	var seat: Thing = Game.things.filter(func(t): return t is Treetop.Seat)[0]
	await walk(seat.position.x, seat.position.z, 0, 150)
	await tap("interact")
	await frames(20)
	check(p.act.get("type") == "sit", "F sits you down")
	var speed: float = Game.stats.speed
	await frames(200)
	check(Game.p.buffs.has("canopy_rest") and Game.stats.speed == speed + 10 and Game.stats.coin >= 10 and Game.stats.exp >= 10 and Game.p.buffs.canopy_rest.left > 1790, "half an hour of +10% speed, coins and EXP")
	Input.action_press("move_up")
	await frames(20)
	halt()
	check(not p.act, "and you can get up again")
	for g in I.GADGETS: if g.kind == "cache":
		var c: Thing = gadget(g.id)
		var inward := Vector3(-g.x, 0, -g.z).normalized() * 0.6
		p.global_position = Vector3(g.x, g.y + 0.1, g.z) + inward
		await frames(12)
		await tap("interact")
		await frames(20)
		check(delve().found.has(g.id), "treasure %s opens" % g.id)
	var coins: int = Game.p.coins
	p.global_position = Vector3(-2, 61, -11.6)
	await frames(20)
	await tap("interact")
	await frames(80)
	check(main.menu.mode == "haul" and Game.p.delves.canopy.clears == 1 and Game.p.coins > coins + 40000, "the vault pays out (%s)" % Coins.text(Game.p.coins - coins))
	check(Game.p.life.agility.lv >= 5, "and teaches Agility, level %d" % Game.p.life.agility.lv)
	main.menu.find_child("Home", true, false).pressed.emit()
	await arrive()
	check(WorldMap.id == "jadewood" and not WorldMap.inside(Game.player.global_position), "and it's back to the foot of the tree")
