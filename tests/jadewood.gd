extends "res://tests/playtest.gd"
## The Jadewood and the Hollow Jianmu, on their own: godot --headless --fixed-fps 60 -- --jadewood
## Add --wood, --beasts, --field-bosses, --tree, --serpent or --spoils for one part of it.

func _ready() -> void:
	main = get_parent()
	await frames(5)
	var parts := {"--wood": _wood, "--beasts": _beasts, "--field-bosses": _bosses, "--tree": _tree, "--serpent": _serpent, "--spoils": _spoils}
	var asked := parts.keys().filter(func(k): return k in OS.get_cmdline_user_args())
	for k in asked if asked else parts.keys(): await parts[k].call()
	end()
	print("JADEWOOD: %d problems" % fails)
	await _finish()

func _woodland_details() -> void:
	const Soundscape = preload("res://world/jade_sound.gd")
	const Garden = preload("res://world/jade_garden.gd")
	var air = world().get_children().filter(func(o): return o is JadeAir).front()
	check(world()._water.material_override.shader == preload("res://world/water.gdshader"), "Moonmirror uses the Hearthlands water shader")
	var surfaces = air.get_children().filter(func(o): return o is MeshInstance3D and o.material_override is ShaderMaterial and o.material_override.shader == preload("res://world/pool.gdshader"))
	check(surfaces.size() == WorldMap.land.SPRINGS.size()+1, "Jadebrook basin and all hot springs ripple")
	var sound = air.get_children().filter(func(o): return o is Soundscape).front()
	var garden = air.get_children().filter(func(o): return o is Garden).front()
	check(sound.layers.canopy.playing and not sound.layers.pond.playing, "forest bed at Moon Gate")
	check(Soundscape.mix_at(Vector2(50,20)).spring > 0.2, "springs have water")
	check(Soundscape.mix_at(Vector2(122,-10)).roots > 0.1, "Jianmu resonance")
	check(Soundscape.mix_at(Vector2(-44,-66)).canopy > Soundscape.mix_at(Vector2(10,4)).canopy, "canopy recedes by the pond")
	var start_pos: Vector3 = Game.player.global_position
	await warp(10,9.4)
	await frames(10)
	var before: Vector3 = garden.shoal[0].position
	await frames(12)
	check(sound.layers.pond.playing and sound.layers.pond.volume_linear>0, "pond fades in")
	check(garden.shoal.size()==9 and garden.shoal[0].visible and garden.shoal[0].position!=before, "koi swim beside the pavilion")
	await warp(-44,-66)
	await frames(12)
	check(not garden.shoal[0].visible and garden.lights.any(func(o): return o.visible), "nearby fireflies only")
	await warp(start_pos.x,start_pos.z)

func _wood() -> void:
	print("The Jadewood")
	await veteran("fighter", 24)
	Game.player.invuln = 1e9
	await cross("sunscar")
	world().weather.process_mode = Node.PROCESS_MODE_DISABLED
	quiet()
	await warp(122, 50)
	Game.cam_yaw = -PI / 2
	await walk(131, 50, 0, 300)
	Input.action_press("move_up")
	for i in 300:
		await frames(1)
		if main.crossing or WorldMap.id == "jadewood": break
	Input.action_release("move_up")
	while main.crossing: await frames(1)
	if WorldMap.id != "jadewood": print("        stuck at ", Game.player.global_position)
	check(WorldMap.id == "jadewood", "the gate in the desert leads to %s" % WorldMap.NAME)
	if WorldMap.id != "jadewood": await cross("jadewood")
	await frames(30)
	for s in WorldMap.SPAWNS:
		var here := Game.mobs.filter(func(m): return m.id == s.mob)
		check(here.size() == s.count and here.all(func(m): return absf(m.global_position.y - world().floor_at(m.global_position + Vector3.UP * 2)) < 1.6), "%d %s, standing on the ground" % [here.size(), s.mob])
	quiet()
	await _woodland_details()
	# every road, on foot
	for path in WorldMap.PATHS:
		await warp(path[0][0], path[0][1])
		if path[0] == [-84, 6]: await warp(path[0][0] + signf(path[1][0] + 84) * 4, 6 + signf(path[1][1] - 6) * 4)
		var off := 0.0
		for q in path.slice(1):
			if q == [-84, 6]: break
			off = maxf(off, await walk(q[0], q[1], 0, 1400))
		check(off < 1.2, "walks the road from %s to %s (off by %.1f at %s)" % [path[0], path[-1], off, Game.player.global_position.round()])
	# the springs
	for s in WorldMap.land.SPRINGS:
		await warp(s[0], s[1])
		await frames(10)
		var wet := Game.player.is_on_floor()
		Game.p.hp = Game.stats.hp * 0.4
		await frames(120)
		check(wet and Game.p.hp > Game.stats.hp * 0.45, "a hot spring mends you (%d%%)" % (Game.p.hp * 100 / Game.stats.hp))
	await _check_counters()
	# chests
	for c in Game.things.filter(func(t): return t is Chest):
		print("        chest ", c.data.id, " at ", c.global_position)
	# up the stump
	await warp(-120, -36)
	for k in Game.p.life: Game.p.life[k].lv = 40
	for s in WorldMap.GATHER: await _gather_one(s)
	var g: Grove = world().grove
	for k in ["bamboo", "camphor", "spiritwood", "heavenwood"]:
		check(g.kinds.count(k) >= 12, "%d %s to cut" % [g.kinds.count(k), k])
		for n in g.kinds.size(): if g.kinds[n] == k: g.rouse(n)
		for t in Game.things: if t is GatherNode and t.kind == k: t.dot_range = 9.0
		await _gather_one({"kind": k, "count": 1})
	var spots := Game.things.filter(func(t): return t is DigSpot)
	check(spots.size() == 28, "%d places to dig" % spots.size())

func _beasts() -> void:
	print("What lives there")
	await veteran("fighter", 26)
	await cross("jadewood")
	var p := Game.player
	for id in ["jingwei", "wupo", "white_tiger", "azure_dragon", "vermilion_bird", "black_tortoise", "shuyao", "tengshe", "jiangshi_bruiser", "jiangshi_archer", "jiangshi_caster", "aqua_centipede"]:
		for m in Game.mobs: m.queue_free()
		Game.mobs.clear()
		await warp(-20, 32)
		Mob.spawn(id, {"x": -20, "z": 25, "r": 3, "count": 1})
		await frames(5)
		var m: Mob = Game.mobs[0]
		m.global_position = Vector3(-20, WorldMap.height(-20, 25) + 0.2, 25)
		p.invuln = 0
		var casts := {}
		var took := 0.0
		var hits := 0
		var biggest := 0.0
		var ails := {}
		for i in 60 * 30:
			await frames(1)
			if not is_instance_valid(m) or not m.alive(): break
			if m.state == "windup": casts[m._move if m._move else "swing"] = true
			for a in p.ails if "ails" in p else {}: ails[a] = true
			if Game.p.hp < Game.stats.hp:
				var d: float = Game.stats.hp - Game.p.hp
				took += d
				if d > Game.stats.hp * 0.03: hits += 1
				biggest = maxf(biggest, d)
				Game.p.hp = Game.stats.hp
			if i % 200 == 199: await warp(-20 + randf_range(-5, 5), 32 + randf_range(-3, 3))
		check(is_instance_valid(m) and hits >= 3, "%s: %d hits in 30 s, hardest %d%%, uses %s" % [id, hits, biggest * 100 / Game.stats.hp, casts.keys()])
		if not is_instance_valid(m): continue
		p.invuln = 1e9
		var row := []
		for e in ["", "fire", "water", "earth", "air", "holy", "void", "ice", "lightning", "poison"]:
			var was := 0.0
			m.hp = m.def.hp
			was = m.hp
			m.ails = {} if "ails" in m else null
			row.append(roundi(m.nature(e) * 100) if m.has_method("nature") else -1)
		if row[0] != -1: print("        takes ", row)
		m.damage(1e7, 0, 0, 0, 0)
		await frames(40)
		check(Game.p.best[id].kills == 1, "and dies")

func _bosses() -> void:
	for q in [["nine_tails", "foxfire"], ["dijiang", "galecrest"]]:
		print(q[0])
		await veteran("fighter", 30)
		await cross("jadewood")
		var b := boss_of(q[0])
		for m in Game.mobs: if m != b: m.process_mode = Node.PROCESS_MODE_DISABLED
		await warp(b.global_position.x - 8, b.global_position.z)
		var moves := {}
		var took := 0
		var far := 0.0
		for i in 60 * 70:
			await frames(1)
			if b.state == "windup": moves[b._move] = moves.get(b._move, 0) + 1
			if Game.p.hp < Game.stats.hp: took += 1
			Game.p.hp = Game.stats.hp
			far = maxf(far, Combat.flat_dist(b.global_position, Vector3(b.zone.x, 0, b.zone.z)))
			if i % 300 == 299: await warp(b.global_position.x + cos(i) * (4 if i % 600 == 299 else 13), b.global_position.z + sin(i) * (4 if i % 600 == 299 else 13))
		check(moves.size() >= 5 and took >= 5, "moves %s, hit you %d times, strayed %.0f m" % [moves.keys(), took, far])
		Game.player.invuln = 1e9
		b.damage(1e8, 0, 0, 0, 0)
		await frames(60)
		check(Game.p.best[q[0]].kills == 1, "and falls")

func _tree() -> void:
	print("The Hollow Jianmu")
	await veteran("fighter", 26)
	await cross("jadewood")
	var p := Game.player
	p.invuln = 1e9
	quiet()
	await warp(-78, 8)
	await walk(-81, 6.6, 0, 200)
	await frames(10)
	await tap("interact")
	check(main.menu.mode == "dungeon" and main.menu.queue.dungeon == "jianmu", "the portal in the square opens the dungeon's page")
	main.menu.close()
	await enter("jianmu:2")
	quiet()
	p.invuln = 1e9
	var d := delve()
	await frames(20)
	var land := WorldMap.info("jianmu")
	check(Game.mobs.size() == land.MOBS.size(), "%d monsters in %d rooms" % [Game.mobs.size(), land.ROOMS.size()])
	var astray := Game.mobs.filter(func(q): return not q.def.has("part") and not q.def.has("heads") and not q.def.has("ceiling") and absf(q.global_position.y - world().floor_at(q.global_position + Vector3.UP)) > 0.7)
	check(astray.is_empty(), "everyone stands where they were put %s" % [astray.map(func(q): return [q.def.name, q.global_position.round()])])
	await trek([[-92, 56], [-92, 40], [-92, 31, "the taproot"], [-84, 24], [-71.5, 13.6], [-62, 7, "the Sapwell"]])
	var off := await walk(-76, -17, 0, 500)
	check(off > 2, "the gallery is shut")
	await warp(-62, 4)
	await use("lever_sap")
	await frames(90)
	check(gadget("g_sap").open, "the valve opens it")
	await warp(-64, 2)
	await trek([[-68.3, -4], [-80.2, -22.9], [-85, -31, "the Hanging Gallery"], [-77, -37], [-57.7, -47.7], [-50, -50, "the Knot"]])
	await slay(func(q): return q.zone.get("key", "") == "key_knot")
	await frames(90)
	check(gadget("g_knot").open, "the scribe's key")
	for g in d.gadgets: if g is Traps.Boulder: g.process_mode = Node.PROCESS_MODE_DISABLED
	await trek([[-41.4, -50], [-21.4, -45.2], [-10, -40, "the Heartwood"], [-8, -55], [-8, -71, "the hollow"], [-8, -55], [4, -44]])
	# up to the ledge
	await warp(-11.6, -34)
	await frames(10)
	for q in [[-14, -33], [-15.4, -34.4], [-16.6, -36.0], [-18.2, -38.0]]: await walk(q[0], q[1], 1.7, 260)
	check(p.global_position.y > 20, "three hops up to the ledge (%s)" % p.global_position)
	await warp(4, -44)
	await trek([[5.6, -44.6], [21.4, -47.6], [33, -49, "the nest"]])
	await slay(func(q): return q.zone.get("key", "") == "key_nest")
	await frames(90)
	check(gadget("g_nest").open, "the key from the nest")
	await trek([[43.1, -40.9], [56, -28, "the Sluice"]])
	p.global_position = Vector3(64.0, 24.2, -19.5)
	# the drop, and back up out of it
	p.global_position = Vector3(67, 24.5, -15)
	await frames(90)
	check(p.global_position.y < 19, "you can fall in (%.1f)" % p.global_position.y)
	await walk(68.4, -10.6, 0, 300)
	for q in [[69.6, -11.4], [71.4, -11.4], [71.8, -13.2], [71.8, -15.1], [71.8, -17.0], [75.6, -17.4]]: await walk(q[0], q[1], 1.7, 260)
	check(p.global_position.y > 23.5, "and climb back out (%.1f at %s)" % [p.global_position.y, p.global_position.round()])
	await use("lever_sluice")
	await frames(90)
	check(gadget("g_sluice").open, "the sluice drops")
	await warp(64.8, -7.5)
	await slay(func(q): return q.zone.room == "sluice")
	await trek([[64.4, -2], [63.1, 11.3], [62, 20, "the Scriptorium"]])
	await frames(40)
	check(d.busy("scrolls"), "the doors shut")
	var n := await outlast("scrolls")
	await frames(90)
	check(n == 15 and gadget("g_scrolls").open, "%d of them, in waves, then the way on" % n)
	await trek([[53.8, 29], [39.2, 41.6], [34, 46, "the last landing"]])
	off = await walk(14, 62, 0, 500)
	check(off > 2, "the last gate waits")
	await warp(33, 47)
	await slay(func(q): return q.zone.room == "landing")
	await frames(90)
	check(gadget("g_crown").open, "and opens when it's quiet")
	await trek([[28.7, 50.2], [11.7, 63.6, "the Crown Pool"]])
	# out onto the rafts, and in the water, and out again
	for m in Game.mobs: m.process_mode = Node.PROCESS_MODE_DISABLED
	var R: Array = land.RAFTS
	var was := Vector2(p.global_position.x, p.global_position.z)
	print("        on the rim at ", p.global_position)
	await walk(11.5, 70, 0, 500)
	for i in [19, 8, 0, 1, 2, 3, 4, 5, 6, 7, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9]:
		if i > 8 and i != 19: # the outer ones are reached from the ring
			var near: Array = R.slice(0, 9).reduce(func(a, b): return a if Vector2(a[0] - R[i][0], a[1] - R[i][1]).length() < Vector2(b[0] - R[i][0], b[1] - R[i][1]).length() else b)
			p.global_position = Vector3(near[0], 36.3, near[1])
			await frames(10)
		await leap(R[i][0], R[i][1])
		check(p.global_position.y > 35.4, "a leap to raft %d (%.1f m up, %.1f off)" % [i, p.global_position.y, Combat.flat_dist(p.global_position, Vector3(R[i][0], 0, R[i][1]))])
		if p.global_position.y < 35.4:
			p.global_position = Vector3(R[i][0], 36.5, R[i][1])
			await frames(20)
	p.global_position = Vector3(-4, 35.5, 84)
	await frames(60)
	check(p.global_position.y < 34, "in the water (%.1f)" % p.global_position.y)
	for a in 8:
		p.global_position = Vector3(-14 + cos(a * TAU / 8) * 15.5, 35.5, 84 + sin(a * TAU / 8) * 15.5)
		await frames(60)
		await walk(-14 + cos(a * TAU / 8) * 26.0, 84 + sin(a * TAU / 8) * 26.0, 0, 600)
		check(p.global_position.y > 35.5, "and out up the side, %d of 8 (%.1f m, at %s)" % [a + 1, p.global_position.y, p.global_position.round()])

## Runs at a point and jumps when the footing runs out.
func leap(x: float, z: float) -> void:
	var p := Game.player
	Input.action_press("move_up")
	for i in 400:
		var d := Combat.flat_dist(p.global_position, Vector3(x, 0, z))
		if d < 0.6: break
		Game.cam_yaw = atan2(p.global_position.x - x, p.global_position.z - z)
		var on := p.global_position + Combat.dir(Combat.angle_to(p.global_position, Vector3(x, 0, z))) * 0.55
		if p.is_on_floor() and world().floor_at(on + Vector3.UP * 0.5) < p.global_position.y - 0.25: Input.action_press("jump")
		else: Input.action_release("jump")
		await frames(1)
	Input.action_release("move_up")
	Input.action_release("jump")
	await frames(12)

func _serpent() -> void:
	print("Xiangliu")
	await veteran("fighter", 27)
	await enter("jianmu:2")
	var p := Game.player
	var body := boss_of("xiangliu")
	for m in Game.mobs: if not m.def.has("part") and m != body: m.queue_free()
	Game.mobs.assign(Game.mobs.filter(func(m): return m.def.has("part") or m == body))
	var R: Array = WorldMap.land.RAFTS
	p.global_position = Vector3(R[8][0], 36.4, R[8][1])
	await frames(30)
	check(body._heads().size() == 9 and body.state == "chase", "nine heads look up")
	var moves := {}
	var took := {}
	for i in 60 * 50:
		await frames(1)
		for m in body._heads(): if m.state == "windup": moves[m._move] = moves.get(m._move, 0) + 1
		if Game.p.hp < Game.stats.hp:
			took[roundi((Game.stats.hp - Game.p.hp) * 100 / Game.stats.hp)] = true
			Game.p.hp = Game.stats.hp
		if p.global_position.y < 35: p.global_position = Vector3(R[8][0], 36.4, R[8][1])
	check(moves.size() == 4 and took.size() >= 3, "moves %s, hits for %s%%" % [moves.keys(), took.keys()])
	# a real sword on a real head
	p.invuln = 1e9
	var h: Mob
	for i in 60 * 30:
		await frames(1)
		var down := body._heads().filter(func(m): return m._move == "bite" and m.state == "recover")
		if down:
			h = down[0]
			break
	check(h != null, "one bites, and stays down")
	if h:
		var hp := h.hp
		Game.cam_yaw = Combat.angle_to(h.global_position, p.global_position)
		p.global_position = h.global_position + Combat.dir(Combat.angle_to(h.global_position, p.global_position)) * 1.6 + Vector3.UP * 0.4
		Input.action_press("attack")
		await frames(70)
		Input.action_release("attack")
		check(h.hp < hp, "a sword reaches it (%d of %d)" % [hp - h.hp, h.def.hp])
	var bar := body.hp
	body._heads()[0].damage(1e7, 0, 0, 0, 0)
	await frames(30)
	check(body._heads().size() == 8 and body.hp < bar, "severed: 8 left, and the bar drops")
	# run away, and they grow back
	p.global_position = Vector3(-92, 1.5, 62)
	await frames(60 * 12)
	check(body._heads().size() == 9 or Game.mobs.filter(func(m): return m.def.has("part") and m.alive()).size() == 9, "leave, and they grow back (%d)" % Game.mobs.filter(func(m): return m.def.has("part") and m.alive()).size())
	p.global_position = Vector3(R[8][0], 36.4, R[8][1])
	await frames(60)
	body = boss_of("xiangliu")
	for k in 9:
		if not is_instance_valid(body) or body._heads().is_empty(): break
		body._heads()[0].damage(1e7, 0, 0, 0, 0)
		await frames(20)
	await frames(60 * 6)
	check(delve().did("done"), "nine heads off, and it's over")
	check(Game.p.best.get("xiangliu", {}).get("kills", 0) == 1, "it counts once (%s)" % [Game.p.best.get("xiangliu")])
	print("        menu: ", main.menu.mode, " ", main.menu.visible)
	if main.menu.visible: main.menu.close()
	p.global_position = Vector3(-5, 35, 84)
	await frames(60)
	print("        standing at ", p.global_position)
	check(await walk(11, 81, 0, 600) < 2.5, "the pool is empty, and you can walk to the hoard")
	await cross("hearthlands")

func _spoils() -> void:
	print("What you bring home")
	await veteran("fighter", 30)
	quiet()
	var known := func(id: String) -> bool: return Items.ALL.has(id) and ResourceLoader.exists("res://assets/icons/%s.png" % id)
	var lost := JadewoodItems.ALL.keys().filter(func(id): return not known.call(id))
	check(lost.is_empty(), "%d new things, all with a picture %s" % [JadewoodItems.ALL.size(), lost])
	for id in Mob.FOREST:
		var d: Dictionary = Monsters.ALL[id]
		var odd := []
		for q in d.get("drops", []): if not Items.ALL.has(q.id): odd.append(q.id)
		for k in ["rare", "superRare", "pet"]: if d.has(k):
			var v: String = d[k] if d[k] is String else d[k][0] if d[k] is Array else d[k].id
			if not Items.ALL.has(v): odd.append(v)
		if odd or not d.get("drops", []): check(false, "%s drops %s" % [id, odd])
	for r in Life.RECIPES: for id in r.mats.keys() + [r.out]: if not Items.ALL.has(id): check(false, "a recipe wants %s" % id)
	for w in House.WOODS: check(Items.ALL.has(House.plank(w)) and Items.ALL.has(w), "a house can be %s" % w)
	# everything worn together, by whoever wears it
	for q in [["fighter", "redlamellar", "ninescale"], ["ranger", "mistwalker", "serpentstalker"], ["magician", "jadesilk", "immortal"]]:
		await veteran(q[0], 30)
		quiet()
		var bare: float = Game.stats.hp
		var was := 0.0
		for s in [q[1], q[2]]:
			for slot in Outfits.SLOTS:
				var id := Outfits.id_of(s, slot)
				Hero.add_item(id)
				Hero.equip({"id": id, "plus": 0})
			Hero.recalc()
			check(Outfits.SLOTS.all(func(k): return Game.p.equip[k] and Game.p.equip[k].id.begins_with(s)) and Game.stats.hp > maxf(bare, was), "%s on a %s: %d health, %d attack" % [Outfits.SETS[s].name, q[0], Game.stats.hp, Game.stats.atk])
			was = Game.stats.hp
			for a in ["idle", "run", "jump"]: if Doll.PLAYER_ANIMS.has(a): check(Doll.textures(Game.p, a, 0).size() > 5, "drawn in " + a)
	for w in Spoils.weapons("jianmu"): check(known.call(w) and Items.ALL[w].stats.atk > 0, "%s (%d attack)" % [Items.ALL[w].name, Items.ALL[w].stats.atk])
	for id in Items.ALL: if JadewoodItems.ALL.has(id) and Items.ALL[id].has("pet"):
		Hero.add_item(id)
		Hero.use_item({"id": id, "plus": 0})
		await frames(40)
		check(Game.p.pet == id and Game.player.pet != null if "pet" in Game.player else Game.p.pet == id, "%s comes along" % Items.ALL[id].name)
	for id in Items.ALL: if JadewoodItems.ALL.has(id) and Items.ALL[id].has("minutes"):
		Hero.add_item(id)
		Hero.use_item({"id": id, "plus": 0})
		await frames(3)
	check(Game.p.buffs.size() >= 4, "everything brewed and cooked does something %s" % [Game.p.buffs.keys()])
	# up the stump
	await cross("jadewood")
	quiet()
	var y := WorldMap.height(-132, -36)
	await warp(-132 + cos(0.1) * 6.4, -36 + sin(0.1) * 6.4)
	for i in 9:
		var a := 0.4 + i * 0.56
		await walk(-132 + cos(a) * 5.1, -36 + sin(a) * 5.1, 2.4, 200)
	await walk(-132, -36, 2.4, 300)
	check(Game.player.global_position.y > y + 8, "up the fungus to the top of the stump (%.1f m)" % (Game.player.global_position.y - y))
	# the portal page and the map
	for page in ["map", "bestiary", "deeds", "life", "stickers"]:
		main.menu.open()
		if page in Menu.PAGES: main.menu.go(page)
		await frames(3)
		main.menu.close()
	main.menu.open_map()
	await frames(5)
	main.menu.close()
	for shop in ["ping", "shen"]: for s in Keeper.WHO[shop].stock: check(Items.ALL.has(s[0]) and s[1] > Items.sell_price({"id": s[0]}), "%s sells %s" % [shop, s[0]])
