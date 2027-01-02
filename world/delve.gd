class_name Delve extends Node3D
## One trip through a dungeon. A new one is made every time the party steps in, and forgotten when they leave.
## `flags` is everything that has happened: levers pulled, keys taken, ambushes sprung. The host decides them and passes them on,
## and every gate, trap and idol only looks at them. A flag is true or "done" when finished, "on" while it's happening.
var flags := {}
var clock := 0.0              ## seconds since the party came in, the same for everyone. The traps run on it
var gadgets: Array[Gadget] = []
var info := {}
var horde := {}               ## room -> how many of its monsters still stand. Host only
var slain := 0
var claimed := false         ## you've opened the last chest. Everyone has their own
var perch := 0              ## how many platforms up a climb you've been, and where the last one is
var roost := Vector3.ZERO
var found := {}              ## treasures you've picked up along a course
var _ambush := {}             ## ambush id -> {"wave": n, "mobs": [...], "wait": seconds}
var _step := {}               ## who is standing on which plate
var _guards: Array = []       ## called by a wrong plate
var _sense := 0.0
var _ledges := []             ## bridges: [x, z, half width, half length]

func _ready() -> void:
	info = WorldMap.info(WorldMap.id)
	_ledges = info.get("WALKWAYS", []).duplicate()

func _patrol_marks() -> void:
	for mark in info.get("PATROL_MARKS",[]):
		var paint := Fx.Sandband.new("pigment",[])
		add_child(paint)
		paint.global_position=Vector3(mark[0],WorldMap.ground(mark[0],mark[1]),mark[1])
		paint.rotation.y=mark[3]
		var ink := Color("#b35432") if info.CAVE.id=="tomb" else Color("#995434")
		paint.rune(mark[2],Vector3.ZERO,Vector3.RIGHT*mark[4],Vector3.FORWARD*mark[4],ink)
		# Conform each stroke to the floor, including sloping cavern triangles.
		for i in paint.vertices.size():
			var q := paint.to_global(paint.vertices[i])
			q.y=WorldMap.ground(q.x,q.z)+.045
			paint.vertices[i]=paint.to_local(q)
		paint.upload()

func furnish() -> void:
	_patrol_marks()
	for spec in info.GADGETS:
		if spec.kind in ["bridge", "stone"]: _ledges.append([spec.x, spec.z, spec.hx, spec.hz])
		if spec.kind == "ambush": continue
		if spec.kind != "kegs":
			_add(Gadget.make(spec), spec)
			continue
		for i in spec.at.size():
			var one := {"kind": "keg", "id": "keg%d" % gadgets.size(), "x": spec.at[i][0], "z": spec.at[i][1]}
			if spec.has("again"): one.again = spec.again
			_add(Gadget.make(one), one)
	for q in info.PILLARS: Game.world.pillar(q[0], q[1], 1.15, WorldMap.height(q[0], q[1]) - 1, WorldMap.height(q[0], q[1]) + 9)

func _add(g: Thing, spec: Dictionary) -> void:
	Game.world._place(g, Vector3(spec.x, spec.get("y", WorldMap.ground(spec.x, spec.z)), spec.z) if spec.has("x") else Vector3.ZERO)
	if g is Gadget:
		gadgets.append(g)
		g.refresh(false)

# ---------- What has happened ----------
func did(flag: String) -> bool:
	var v: Variant = flags.get(flag)
	return v is Dictionary or (v is bool and v) or (v is String and v == "done")
func busy(flag: String) -> bool:
	var v: Variant = flags.get(flag)
	return v is String and v == "on"

## Something happened. Host only, except while catching up.
func put(flag: String, v: Variant) -> void:
	if Net.guest(): return
	note(flag, v)
	if Net.on(): Net._flag.rpc(flag, v)
func note(flag: String, v: Variant) -> void:
	flags[flag] = v
	for g in gadgets: g.refresh(true)
	if flag == "done" and v is Dictionary: _finished(v)
## Someone used, hit or fell into something.
func touch(id: String, how := "use") -> void:
	if Net.guest():
		Net._touch.rpc_id(1, id, how)
		return
	if id == "fall":
		flags.falls = flags.get("falls", 0) + 1
		return
	for g in gadgets:
		if g.id != id: continue
		g.touched(how)
		return
## A friend who just arrived gets the whole story.
func catch_up(all: Dictionary, t: float) -> void:
	flags = all
	clock = t
	for g in gadgets: g.refresh(false)

## Everything still to do, as one line for the HUD. A mine has nothing to do but dig.
func goal() -> String:
	if info.KIND == "course": return "Take the way out, or go again" if claimed else info.get("GOAL", "Climb to the vault")
	if busy("encore"): return "Defeat the last boss, or take your chest and leave"
	for q in info.GOALS: if not did(q[0]): return q[1]
	return "Open your chest" if info.KIND == "dungeon" and not claimed else "Take the portal home, or go again"
func total() -> int: return info.MOBS.size()
func left() -> int: return Game.mobs.filter(func(m): return m.alive() and m.zone.has("room")).size() if Net.guest() else total() - slain

# ---------- Monsters ----------
func fill() -> void:
	horde = {}
	slain = 0
	for i in info.MOBS.size():
		var q: Array = info.MOBS[i]
		if q[4].has("key") and did(q[4].key) or (q[4].has("boss") or q[4].has("head")) and did("done"): # taking over from a host who left
			slain += 1
			continue
		horde[q[0]] = horde.get(q[0], 0) + 1
		Mob.spawn(q[1], berth(i))
	if busy("encore"): # the host left in the middle of it
		var q: Array = info.MOBS.filter(func(m): return m[4].has("boss"))[0]
		_raise(q[2], q[3])
## On the highest tier, something worse gets up once the last boss is down. The chest is yours either way.
const WAIT := 6.0
func _second_act() -> void:
	if WorldMap.tier < Spoils.TIERS or not Spoils.ENCORE.has(WorldMap.id) or flags.has("encore"): return
	put("encore", "on")
	var who: String = Spoils.ENCORE[WorldMap.id].boss
	var q: Array = info.MOBS.filter(func(m): return m[4].has("boss"))[0]
	var at := Vector3(q[2], WorldMap.height(q[2], q[3]), q[3])
	Net.speak("mob", at, func():
		for i in 4: Game.after(i * 1.3 + 0.6, _rumble.bind(i, at, who))
		tell("Something is coming", "There's one more boss", Color(Monsters.ALL[who].color)))
	Game.after(WAIT, _raise.bind(q[2], q[3]))
func _rumble(i: int, at: Vector3, who: String) -> void:
	Game.add_shake(0.3 + i * 0.12)
	Sfx.play("thud" if i < 3 else "roar")
	Game.fx.burst(at + Vector3.UP * 0.3, [Monsters.ALL[who].color, "#ffffff", "#2c2636"], 24 + i * 10, {"speed": 4.0 + i, "up": 6.0 + i, "size": 0.2, "life": 0.9})
	Game.fx.ring(at, 2.0 + i * 1.5, Color(Monsters.ALL[who].color), 0.6)
func _raise(x: float, z: float) -> void:
	if Net.guest() or did("encore"): return
	var m := Mob.spawn(Spoils.ENCORE[WorldMap.id].boss, {"x": x, "z": z, "r": 0.5, "once": true, "encore": true, "leash": 60.0, "face": 0.0})
	m.join()
	m._cd = 1.6
	tell(m.def.name, "Level %d" % m.def.level, Color(m.def.color))

static func berth(i: int) -> Dictionary:
	var q: Array = WorldMap.info(WorldMap.id).MOBS[i]
	return {"x": q[2], "z": q[3], "r": 0.3, "once": true, "room": q[0], "spot": i, "leash": 14.0}.merged(q[4])

func _send(kind: String, x: float, z: float) -> Mob:
	var m := Mob.spawn(kind, {"x": x, "z": z, "r": 0.8, "once": true, "called_up": true, "leash": 60.0})
	m.join()
	Net.speak("mob", m.global_position, func():
		Game.fx.burst(m.global_position + Vector3.UP * 0.6, ["#5a4a52", "#8a8590", "#ffb14a"], 16, {"up": 5.0})
		Sfx.play("growl"))
	return m

## One of the dungeon's monsters fell.
func lost(m: Mob) -> void:
	if Net.guest(): return
	if m.zone.has("encore"): put("encore", true)
	if not m.zone.has("room"): return
	slain += 1
	if m.zone.has("key"):
		put(m.zone.key, true)
		tell("%s dropped a key" % m.def.name, "Use it on a locked gate", Color("#ffd98a"))
	horde[m.zone.room] -= 1
	if horde[m.zone.room] <= 0: put("clear_" + m.zone.room, true)
	if m.zone.has("boss"):
		put("done", {"time": clock, "falls": flags.get("falls", 0), "slain": slain, "total": total()})
		_second_act()

func tell(a: String, b: String, c: Color) -> void:
	Game.banner.emit(a, b, c)
	Net.speak("mob", Game.player.global_position, func(): Net.tell("banner", [a, b, c], true))

## A horn blower gets three seconds to finish. Kill it, stun it or knock it about first.
func horn(m: Mob) -> void:
	Game.pop(m.global_position + Vector3.UP * 2.6, "Raises a horn!", Color("#ff9a4a"), 1.4)
	Sfx.play("growl")
	for i in 3: Game.after(i * 0.9 + 0.5, func(): if is_instance_valid(m) and m.alive() and m.stun <= 0: Game.fx.arc(m.global_position + Vector3.UP * 0.2, 0, 1.5 + i, 360, Color("#ffb14a"), 0.5, 0.8))
	var had := m.hp
	Game.after(3.2, func():
		if not is_instance_valid(m) or not m.alive() or m.stun > 0: return
		if m.hp < had * 0.6:
			Game.pop(m.global_position + Vector3.UP * 2.4, "Out of breath", Color("#cfe6ff"), 1.1)
			return
		Sfx.play("roar")
		tell("The horn sounds", "More are coming", Color("#ff9a7a"))
		for q in info.HORNS[m.zone.horn]: _send(q[0], q[1], q[2]))

# ---------- Every tick ----------
func _physics_process(delta: float) -> void:
	if not Game.playing or not Game.player or Net.main.crossing: return
	clock += delta
	_watch_your_step()
	if Net.guest(): return
	_sense -= delta
	if _sense <= 0:
		_sense = 0.2
		for spec in info.GADGETS: if spec.kind == "ambush": _spring(spec)
		_rites()
	if Net.heroes().all(func(h): return h.dead > 0): _wipe()

## An ambush: the gates drop, waves come one after another, then the gates lift.
func _spring(spec: Dictionary) -> void:
	if did(spec.id): return
	var a: Dictionary = _ambush.get(spec.id, {})
	if not a:
		var ready_: bool = did(spec.on) if spec.has("on") else Net.heroes().any(func(h): return h.dead <= 0 and Combat.flat_dist(h.global_position, Vector3(spec.x, 0, spec.z)) < spec.r)
		if not ready_: return
		_ambush[spec.id] = {"wave": -1, "mobs": [], "wait": 1.4}
		put(spec.id, "on")
		tell("Ambush!", "Defeat them all to open the gates", Color("#ff9a7a"))
		return
	if a.mobs.any(func(m): return is_instance_valid(m) and m.alive()): return
	a.wait -= 0.2
	if a.wait > 0: return
	a.wave += 1
	a.wait = 1.0
	if a.wave >= spec.waves.size():
		_ambush.erase(spec.id)
		put(spec.id, "done")
		Net.speak("mob", Game.player.global_position, func(): Sfx.play("discover"))
		return
	a.mobs = spec.waves[a.wave].map(func(q): return _send(q[0], q[1], q[2]))

## Four plates and one right order, drawn fresh for every trip.
func _rites() -> void:
	for spec in info.GADGETS:
		if spec.kind != "rite" or did(spec.id): continue
		if not flags.has(spec.id + "_order"):
			var order := range(spec.plates.size())
			order.shuffle()
			put(spec.id + "_order", order)
			put(spec.id + "_n", 0)
		for h in Net.heroes():
			var on := -1
			for i in spec.plates.size(): if absf(h.global_position.x - spec.plates[i][0]) < 1.0 and absf(h.global_position.z - spec.plates[i][1]) < 1.0 and h.global_position.y < WorldMap.height(h.global_position.x, h.global_position.z) + 0.4: on = i
			var who: int = h.get_instance_id()
			if _step.get(who, -1) == on: continue
			_step[who] = on
			if on < 0: continue
			var n: int = flags[spec.id + "_n"]
			var order: Array = flags[spec.id + "_order"]
			if order.slice(0, n).has(on): continue # already lit
			var at := Vector3(spec.plates[on][0], h.global_position.y, spec.plates[on][1])
			Net.speak("mob", at, func(): Sfx.play("spark" if order[n] == on else "deny"))
			if order[n] == on:
				put(spec.id + "_n", n + 1)
				if n + 1 == order.size():
					put(spec.id, true)
					tell("The signs agree", "A gate opens to the east", Color("#ffe08a"))
			else:
				put(spec.id + "_n", 0)
				if not _guards.any(func(m): return is_instance_valid(m) and m.alive()): _guards = spec.wrong.map(func(q): return _send(q[0], q[1], q[2]))
				tell("Wrong sign", "Wrong order. Guards are coming", Color("#ff9a7a"))

## Everybody is down, so the fight they lost starts over.
func _wipe() -> void:
	for id in _ambush.keys():
		for m in _ambush[id].mobs: _dismiss(m)
		_ambush.erase(id)
		put(id, "")
	for m in _guards: _dismiss(m)
	_guards = []
	for m: Mob in Game.mobs.duplicate():
		if m.zone.has("called") or m.zone.has("called_up"): _dismiss(m)
		elif m.def.has("heads"): _regrow(m)
		elif (m.zone.has("boss") or m.zone.has("encore")) and m.hp < m.def.hp:
			m.place()
			m.reset_physics_interpolation()
			for g in gadgets: g.restore()
			put("rage", false)
## Xiangliu gets its heads back.
func _regrow(body: Mob) -> void:
	var had := 0
	for m: Mob in Game.mobs.duplicate(): if m.zone.has("head"):
		had += int(m.alive())
		_dismiss(m)
	var back := 0
	for i in info.MOBS.size(): if info.MOBS[i][4].has("head"):
		Mob.spawn(info.MOBS[i][1], berth(i))
		back += 1
	slain -= back - had
	horde[body.zone.room] += back - had
	body.place()
func _dismiss(m: Variant) -> void:
	if not is_instance_valid(m) or not m.alive(): return
	Game.mobs.erase(m)
	m.queue_free()

# ---------- Falling ----------
## Over a pit or its crumbling lip, with nothing to stand on.
func pit(x: float, z: float, room := 0.0) -> bool:
	for q in info.PITS:
		if absf(x - q[0]) > q[2] + 1.0 - room or absf(z - q[1]) > q[3] + 1.0 - room: continue # the land takes a meter to drop
		return not _ledges.any(func(w): return absf(x - w[0]) <= w[2] + 0.1 and absf(z - w[1]) <= w[3] + 0.1)
	return false
## Down one, from ground that was at height `from`. Monsters don't climb out.
func fallen(at: Vector3, from: float) -> bool: return at.y < from - 3.0 and pit(at.x, at.z)

## A pit is only a detour: nothing hurts you, and there are steps up the side.
func _watch_your_step() -> void:
	var down := Game.player.is_on_floor() and pit(Game.player.global_position.x, Game.player.global_position.z, 1.0) and Game.player.global_position.y < WorldMap.height(Game.player.global_position.x, Game.player.global_position.z) + 1.0
	if down and not _below: Game.toast.emit("Step on a glowing plate to get back up" if gadgets.any(func(g): return g is Climbing.Sunplate) else "Climb the broken pillars to get back up")
	_below = down if Game.player.is_on_floor() else _below
var _below := false

## Where you wake up: beside the last fire anyone lit, or just inside the door.
func wake() -> Vector3:
	var at: Vector2 = info.START
	for g in gadgets:
		if g.id != flags.get("camp", ""): continue
		for a in 8: # whichever side of the fire has room
			var q := Vector2(g.position.x, g.position.z) + Vector2.from_angle(PI / 2 + a * PI / 4) * 1.8
			if absf(WorldMap.height(q.x, q.y) - g.position.y) > 0.6 or not Utility.fits(Vector3(q.x, WorldMap.height(q.x, q.y) + 0.1, q.y)): continue
			at = q
			break
	return Vector3(at.x, WorldMap.height(at.x, at.y) + 0.1, at.y)

## A trap catches you for a share of your health, whatever you're wearing. Returns true if it did. Agility makes some of them miss.
static var _missed := -9.0
static func sting(share: float, from: Vector3, elem := "") -> bool:
	var p := Game.player
	if Game.time - _missed < 0.7: return false # that one already went by
	if p.invuln <= 0 and p.dead <= 0 and from != p.global_position and randf() < Life.dodge(Game.p.life.agility.lv):
		_missed = Game.time
		Game.pop(p.global_position + Vector3.UP * 2.2, "Missed you!", Color("#8df0c0"), 1.0)
		Sfx.play("roll")
		return false
	share *= 1.0 - minf(0.6, Devotion.perk("trap"))
	return Net.speak_for(p.global_position, func(): return p.hurt(Game.stats.hp * share * (60 + Game.stats.def * 2) / 60.0, from, 0, elem))
## And monsters for a share of theirs. Bosses mostly shrug it off.
static func bite(m: Mob, share: float, from: Vector3, knock := 3.0) -> void:
	if m.mirrored or not m.hittable(): return
	var n := maxi(1, roundi(m.def.hp * share * (0.12 if m.def.has("boss") else 1.0) * Net.toughness()))
	Net.speak("mob", m.global_position, func():
		Game.pop(m.global_position + Vector3.UP * 1.6 * m.girth(), str(n), Color("#ffb14a"), 1.1)
		m.damage(n, Combat.angle_to(from, m.global_position), knock, 0, 0))

## A boss threw its weight about, and kegs don't like that. Host only.
func jolt(at: Vector3, radius: float) -> void:
	for g in gadgets: if g is Gadget.Keg and Combat.flat_dist(g.position, at) < radius: g.touched("hit")
## A pillar right in the way of something heading along `facing`.
func pillar(at: Vector3, facing: float) -> bool: return info.PILLARS.any(func(q): return Vector2(at.x - q[0], at.z - q[1]).length() < 3.2 and absf(angle_difference(facing, atan2(q[0] - at.x, q[1] - at.z))) < 0.8)

# ---------- The end ----------
## Everything in your chest, rolled for you alone and put straight in your bag. Returns what it was, for the page that shows it:
## [{"id" or "sticker", "n", "plus", "kind"}], the best of it first, then the materials.
func claim() -> Dictionary:
	if claimed or not did("done"): return {}
	claimed = true
	var id := WorldMap.id
	var tier := WorldMap.tier
	var why := boxes()
	var haul := []
	for q in Spoils.roll(id, tier, Game.stats.find):
		if q.kind == "sticker": haul.append({"kind": q.kind, "sticker": q.id, "n": 1, "first": Stickers.owned(q.id) == 0})
		else: haul.append({"kind": q.kind, "id": q.id, "n": 1, "plus": Spoils.plus(tier) if q.kind == "weapon" else 0, "first": not Hero.owns(q.id)})
	haul.append({"kind": "box", "id": info.BOX, "n": why.size()})
	for i in 2:
		var m := Stickers._draw(Stickers.BOXES[info.BOX].plenty, haul.map(func(h): return h.get("id", "")))
		haul.append({"kind": "always", "id": m.id, "n": m.n})
	haul.append({"kind": "always", "id": "greater_potion" if Spoils.level(id, tier) >= 10 else "health_potion", "n": 2})
	var coins := roundi(Spoils.coins(id, tier) * randf_range(0.85, 1.15) * (1.0 + Game.stats.coin / 100.0))
	var xp := roundi(Spoils.xp(id, tier) * (1.0 + Game.stats.exp / 100.0))
	for h in haul: take(h)
	Game.p.coins += coins
	Hero.gain_exp(xp)
	Game.save()
	return {"dungeon": id, "tier": tier, "haul": haul, "coins": coins, "exp": xp, "why": why, "time": flags.done.time}
## Into the bag or the sticker book, or at your feet if there's no room.
static func take(h: Dictionary) -> void:
	if h.has("sticker"): return Stickers.gain(h.sticker)
	if not Hero.add_item(h.id, h.n, h.get("plus", 0)):
		if Game.player: Loot.drop(h.id, h.n, Game.player.global_position)

func boxes() -> Array:
	var d: Dictionary = flags.get("done", {})
	var why := ["Dungeon cleared"]
	if d.get("time", 1e9) <= info.PAR: why.append("Under %d minutes" % (info.PAR / 60))
	if d.get("slain", 0) >= d.get("total", 1): why.append("Every monster beaten")
	return why
func _finished(d: Dictionary) -> void:
	var mine: Dictionary = Game.p.delves.get(WorldMap.id, {"clears": 0, "best": 0.0})
	mine.clears += 1
	mine.best = d.time if mine.best <= 0 else minf(mine.best, d.time)
	var t: Dictionary = mine.get("tiers", {})
	var old: Dictionary = t.get(WorldMap.tier, {"clears": 0, "best": 0.0})
	t[WorldMap.tier] = {"clears": old.clears + 1, "best": d.time if old.best <= 0 else minf(old.best, d.time)}
	mine.tiers = t
	Game.p.delves[WorldMap.id] = mine

static func clock_text(sec: float) -> String: return "%d:%02d" % [int(sec) / 60, int(sec) % 60]
