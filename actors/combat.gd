class_name Combat
## Hit detection and damage from the player's side.
const AMBUSH := 1.75 ## for striking out of a crawl at something that never saw you
static func angle_to(a: Vector3, b: Vector3) -> float: return atan2(b.x - a.x, b.z - a.z)
static func flat_dist(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
static func dir(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))

## Best enemy near the direction you are aiming. The angle matters most, and up close it's more forgiving.
static func aim(from: Vector3, facing: float, reach: float, cone := 0.55) -> Mob:
	var best: Mob = null
	var score := 1e9
	for m in Game.mobs:
		if not m.hittable() or m.dormant(): continue
		var d := flat_dist(from, m.global_position)
		var a := absf(angle_difference(facing, angle_to(from, m.global_position)))
		if d > reach or a > (maxf(cone, 1.5) if d < 3 else cone): continue
		if d + a * 12 < score:
			score = d + a * 12
			best = m
	return best

## opt: mult, knock, stun, slow, light (no hitstop), hand (whose gems count: "main" or "off"), skill (its id), element (if it has
## one without being a skill), bleed (times the usual wound), pet (not from you)
static func strike(m: Mob, opt: Dictionary, from: Vector3) -> void: Net.speak("hero", m.global_position, _strike.bind(m, opt, from))
static func _strike(m: Mob, opt: Dictionary, from: Vector3) -> void:
	if not m.hittable(): return
	var s := Game.stats
	var crit: bool = randf() * 100 < s.crit
	var a := angle_to(from, m.global_position)
	if m.evades(a): return
	var mult: float = opt.get("mult", 1.0)
	var dmg: float = s.atk * mult * randf_range(0.92, 1.08) - m.def.def * 0.6
	var all := _weight(m) # everything that scales the whole hit, elements included
	if crit: all *= 1.0 + s.critDmg / 100.0
	if cos(m.facing - a) > 0.35: all *= 1.0 + s.backstab / 100.0
	if s.far > 0: all *= 1.0 + s.far / 100.0 * smoothstep(8.0, 32.0, flat_dist(Game.player.global_position, m.global_position))
	if s.giant > 0 and (m.def.has("boss") or m.def.hp > s.hp): all *= 1.0 + s.giant / 100.0
	var hid: bool = m.off_guard() and Game.player.ambush > Game.time
	var ambushed: bool = hid or (s.ambush > 0 and m.off_guard()) # a Stalker needn't even hide
	if ambushed:
		all *= (AMBUSH if hid else 1.0) + s.ambush / 100.0
		Game.pop(m.global_position + Vector3.UP * (2.2 * m.girth() + m.air), "Ambush", Color("#8fe0ff"), 1.05)
	var guarded := m.guards(a, opt.get("knock", 2.0))
	if guarded: all *= 1.0 - m.def.guard
	var hand: String = opt.get("hand", "main")
	var parts := {}
	var held := Hero.elements(hand)
	for e in held: parts[e] = maxf(1.0, held[e] * mult * feels(m, e) * all)
	var coat := Game.player.coat() if not opt.get("pet", false) else "" # arrow tips and bullets
	if coat: parts[coat] = parts.get(coat, 0.0) + maxf(1.0, dmg * all * Jobs.at(Jobs.knack(Game.p, "tips"))[0] * feels(m, coat))
	var marks := parts.duplicate()
	if opt.has("skill") or opt.has("element"): # skills have an element of their own, and matching gems feed it
		var e: String = coat if coat else opt.get("element", Classes.SKILLS[opt.skill].get("element", "") if opt.has("skill") else "")
		if e:
			all *= Gems.resonance(Gems.tally(Hero.arm(hand), e)) * lerpf(1.0, feels(m, e), Monsters.ELEMENTAL)
			marks[e] = marks.get(e, 0.0) + maxf(1.0, dmg * all * 0.25)
	if m.ailing("earth"): all *= 1.15
	marks.merge(opt.get("marks", {}), true)
	if s.bleed > 0: marks.wound = maxf(1.0, dmg * all * s.bleed / 100.0 * opt.get("bleed", 1.0))
	_land(m, maxi(1, roundi(dmg * all)), parts, marks, a, opt, crit, guarded)
	if not opt.get("light", false):
		Game.hitstop(0.06 if crit else 0.035)
		Game.add_shake(0.22 if crit else 0.1)

## How much of everything you do gets through to this monster right now.
static func _weight(m: Mob) -> float:
	var k := Monsters.shrugs(m.def.level)
	if m.warded > 0: k *= 0.5
	if m.shielded(): k *= 0.1
	if m.ailing("dark"): k *= 1.12
	if m.ailing("expose"): k *= 1.2
	return k * Game.player.zeal() * Devotion.bane(m.id)
## How an element suits it: its nature, and whether it's soaked.
static func feels(m: Mob, e: String) -> float: return m.takes(e) * (1.3 if e in ["ice", "lightning"] and m.ailing("water") else 1.0)

## Damage that is only elements, from a synergy. `given` is element -> amount. o: a (which way it shoves), knock, stun, slow, boon
static func sear(m: Mob, given: Dictionary, o := {}) -> void: Net.speak("hero", m.global_position, _sear.bind(m, given, o))
static func _sear(m: Mob, given: Dictionary, o: Dictionary) -> void:
	if not m.hittable(): return
	var all := _weight(m)
	var boon: String = o.get("boon", "")
	if boon == "execute" and m.hp < m.def.hp / 3.0: all *= 1.6
	var parts := {}
	for e in given: parts[e] = maxf(1.0, given[e] * feels(m, e) * all * randf_range(0.92, 1.08))
	var marks := parts.duplicate()
	var opt := {"knock": o.get("knock", 0.5), "stun": o.get("stun", 0.0), "slow": o.get("slow", 0.0), "light": true}
	match boon:
		"freeze": if randf() < 0.4: opt.stun = 1.1
		"stun": opt.stun = 0.7
		"slow": opt.slow = 3.0
		"push": opt.knock = maxf(opt.knock, 9.0)
		"expose", "spread", "ripen": marks[boon] = 1.0
	_land(m, 0, parts, marks, o.get("a", angle_to(Game.player.global_position, m.global_position)), opt, false, false)
	if boon == "leech": Game.player.mend(minf(Game.stats.hp * 0.05, 0.06 * parts.values().reduce(func(x, y): return x + y, 0.0)))

## Takes the damage off, shows it with each element's share underneath, and leaves the elements' marks.
static func _land(m: Mob, n: int, parts: Dictionary, marks: Dictionary, a: float, opt: Dictionary, crit: bool, guarded: bool) -> void:
	var at := m.global_position
	var sum := n
	var lines := [str(n)] if n else []
	for e in Gems.order():
		if not parts.has(e): continue
		sum += roundi(parts[e])
		lines.append("%s%d" % [Gems.ink_name(e), roundi(parts[e])])
	var stun: float = opt.get("stun", 0.0)
	var knock: float = opt.get("knock", 2.0)
	if marks.has("lightning") and randf() < 0.12: stun = maxf(stun, 0.35)
	if marks.has("air") and knock < 5: knock += 2.0
	if Game.stats.dot > 0: for e in ["fire", "poison", "dragon", "wound"]: if marks.has(e): marks[e] *= 1.0 + Game.stats.dot / 100.0
	m.blame(Game.player)
	m.damage(sum, a, knock, stun, opt.get("slow", 0.0), marks)
	Game.pop(at + Vector3.UP * (1.5 * m.girth() + m.air), "\n".join(lines), Color("#ffd23d") if crit else Color.WHITE, 1.45 if crit else (1.0 if n else 0.85))
	if n:
		Game.fx.impact(at + Vector3.UP * (0.76 * m.girth() + m.air), crit, guarded)
		Game.fx.burst(at + Vector3.UP * 0.7, [m.def.color, "#ffffff"], 14 if crit else 7)
		Sfx.play("guard" if guarded else ("crit" if crit else "hit"))
	if parts: Game.fx.burst(at + Vector3.UP * (0.8 + m.air), parts.keys().map(Gems.ink_name), 3 + 2 * parts.size(), {"speed": 3.0, "up": 4.0, "size": 0.13})
	if guarded: Game.pop(at + Vector3.UP * 2.1, "Guarded", Color("#b9c4cc"), 0.8)
	Game.player.mend(sum * Game.stats.lifesteal / 100.0 + parts.get("holy", 0.0) * 0.1)
	if parts.has("lightning") and not opt.get("arced", false): _jump(m, parts.lightning * 0.5)

## Lightning reaches one more enemy.
static func _jump(m: Mob, dmg: float) -> void:
	var to := near(m.global_position, 5.0, [m])
	if to == null: return
	Game.fx.bolt(m.global_position + Vector3.UP * 0.9, to.global_position + Vector3.UP * 0.9, Gems.ink("lightning"))
	var k := {"lightning": maxf(1.0, dmg)}
	_land(to, 0, k, k, angle_to(m.global_position, to.global_position), {"knock": 0.5, "arced": true}, false, false)

## The closest monster you could hit, leaving out any in `but`.
static func near(at: Vector3, within: float, but := []) -> Mob:
	var best: Mob = null
	for m in Game.mobs:
		if not m.hittable() or m.dormant() or m in but or absf(m.global_position.y - at.y) > 4.0: continue
		var d := flat_dist(at, m.global_position)
		if d < within:
			within = d
			best = m
	return best

static func melee(at: Vector3, facing: float, reach: float, degrees: float, opt: Dictionary) -> void:
	Game.world.brush.cut(at, reach, facing, degrees)
	for m: Mob in Game.mobs.duplicate():
		var d := flat_dist(at, m.global_position)
		if not m.hittable() or d > reach + 0.45 * m.girth() or absf(m.global_position.y - at.y) > 2.2: continue
		if degrees < 360 and d > 0.8 and absf(angle_difference(facing, angle_to(at, m.global_position))) > deg_to_rad(degrees) / 2 + 0.2: continue
		strike(m, opt, at)

## `ghost` blasts belong to a friend, whose own computer works out what they hit.
static func blast(at: Vector3, radius: float, opt: Dictionary, color := "#ff9a3d", ghost := false) -> void:
	if not ghost: radius *= 1.0 + Game.stats.blast / 100.0
	if not ghost and opt.get("skill") in ["carpet_bomb","powder_keg","minefield"]:
		Game.fx.pirate("detonate",at,0.0,roundi(radius*10))
	Game.fx.ring(at, radius, Color(color), 0.35)
	Game.fx.burst(at + Vector3.UP * 0.6, [color, "#fff2b0", "#5a4a52"], 26, {"speed": 8.0, "up": 7.0, "size": 0.2, "life": 0.6})
	Sfx.play("boom")
	Game.add_shake(0.35)
	if ghost: return
	Game.world.brush.cut(at, radius)
	for m: Mob in Game.mobs.duplicate(): if flat_dist(at, m.global_position) < radius + 0.4: strike(m, opt, at)
