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

## opt: mult, knock, stun, slow, light (no hitstop)
static func strike(m: Mob, opt: Dictionary, from: Vector3) -> void: Net.speak("hero", m.global_position, _strike.bind(m, opt, from))
static func _strike(m: Mob, opt: Dictionary, from: Vector3) -> void:
	if not m.hittable(): return
	var s := Game.stats
	var crit: bool = randf() * 100 < s.crit
	var a := angle_to(from, m.global_position)
	if m.evades(a): return
	var dmg: float = s.atk * opt.get("mult", 1.0) * randf_range(0.92, 1.08) - m.def.def * 0.6
	if crit: dmg *= 1.0 + s.critDmg / 100.0
	if cos(m.facing - a) > 0.35: dmg *= 1.0 + s.backstab / 100.0
	var ambushed: bool = m.off_guard() and Game.player.ambush > Game.time
	if ambushed:
		dmg *= AMBUSH
		Game.pop(m.global_position + Vector3.UP * (2.2 * m.girth() + m.air), "Ambush", Color("#8fe0ff"), 1.05)
	var guarded := m.guards(a, opt.get("knock", 2.0))
	if guarded: dmg *= 1.0 - m.def.guard
	dmg *= Monsters.shrugs(m.def.level)
	if m.warded > 0: dmg *= 0.5
	var n := maxi(1, roundi(dmg))
	var at := m.global_position
	m.blame(Game.player)
	m.damage(n, a, opt.get("knock", 2.0), opt.get("stun", 0.0), opt.get("slow", 0.0))
	Game.pop(at + Vector3.UP * (1.5 * m.girth() + m.air), str(n), Color("#ffd23d") if crit else Color.WHITE, 1.45 if crit else 1.0)
	Game.fx.impact(at + Vector3.UP * (0.76 * m.girth() + m.air), crit, guarded)
	Game.fx.burst(at + Vector3.UP * 0.7, [m.def.color, "#ffffff"], 14 if crit else 7)
	Sfx.play("guard" if guarded else ("crit" if crit else "hit"))
	if guarded: Game.pop(at + Vector3.UP * 2.1, "Guarded", Color("#b9c4cc"), 0.8)
	if s.lifesteal: Game.p.hp = minf(s.hp, Game.p.hp + n * s.lifesteal / 100.0)
	if not opt.get("light", false):
		Game.hitstop(0.06 if crit else 0.035)
		Game.add_shake(0.22 if crit else 0.1)

static func melee(at: Vector3, facing: float, reach: float, degrees: float, opt: Dictionary) -> void:
	Game.world.brush.cut(at, reach, facing, degrees)
	for m: Mob in Game.mobs.duplicate():
		var d := flat_dist(at, m.global_position)
		if not m.hittable() or d > reach + 0.45 * m.girth() or absf(m.global_position.y - at.y) > 2.2: continue
		if degrees < 360 and d > 0.8 and absf(angle_difference(facing, angle_to(at, m.global_position))) > deg_to_rad(degrees) / 2 + 0.2: continue
		strike(m, opt, at)

## `ghost` blasts belong to a friend, whose own computer works out what they hit.
static func blast(at: Vector3, radius: float, opt: Dictionary, color := "#ff9a3d", ghost := false) -> void:
	Game.fx.ring(at, radius, Color(color), 0.35)
	Game.fx.burst(at + Vector3.UP * 0.6, [color, "#fff2b0", "#5a4a52"], 26, {"speed": 8.0, "up": 7.0, "size": 0.2, "life": 0.6})
	Sfx.play("boom")
	Game.add_shake(0.35)
	if ghost: return
	Game.world.brush.cut(at, radius)
	for m: Mob in Game.mobs.duplicate(): if flat_dist(at, m.global_position) < radius + 0.4: strike(m, opt, at)
