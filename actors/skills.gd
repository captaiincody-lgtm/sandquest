class_name Skills
## What each active skill does. `m` is the damage multiplier at its current rank.
## Add one by adding an entry in Classes.SKILLS and a function here with the same name.
static func cast(id: String, p: Player, m: float) -> void:
	if Jobs.SKILLS.has(id): JobSkills.cast(id, p, m)
	else: Callable(Skills, id).call(p, m)
	Weave.trigger(p, "main")

static func _muzzle(p: Player) -> Vector3: return p.global_position + Combat.dir(p.facing) * 0.5 + Vector3.UP * 0.95

const SPIN_GAP := .18
const DROP := .38
const RAIN_DELAY := .15
const RAIN_GAP := .22
const WAVES := 6

static func shield_bash(p: Player, m: float) -> void:
	p.dash(9, 0.16)
	Game.after(0.1, func():
		Game.fx.starter("shield_bash",p.global_position,p.facing)
		Game.fx.arc(p.global_position + Vector3.UP * 0.8, p.facing, 3, 120, Color("#ffe08a"), 0.25, 0.2)
		Combat.melee(p.global_position, p.facing, 3, 140, {"skill": "shield_bash", "mult": m, "knock": 7.0, "stun": 1.5})
		Sfx.play("earthcast"))

static func whirlwind(p: Player, m: float) -> void:
	p.spin = 0.75
	for i in 4: Game.after(i * SPIN_GAP + 0.01, func():
		if p.dead > 0: return
		Game.fx.starter("whirlwind",p.global_position,p.facing)
		Game.fx.arc(p.global_position + Vector3.UP * 0.8, 0, 3.4, 360, Color.WHITE, 0.2, 0.55)
		Combat.melee(p.global_position, 0, 3.4, 360, {"skill": "whirlwind", "mult": m, "knock": 1.5})
		Sfx.play("blade"))

static func piercing_shot(p: Player, m: float) -> void:
	Shot.fire("arrow", _muzzle(p), p.facing, {"speed": 46.0, "range": 26.0, "pierce": 99, "scale": 2.0, "opt": {"skill": "piercing_shot", "mult": m, "knock": 5.0}})
	Sfx.play("bowshot")

static func arrow_rain(p: Player, m: float) -> void:
	var t := Combat.aim(p.global_position, p.facing, 18)
	var at := t.global_position if t else p.global_position + Combat.dir(p.facing) * 8
	if WorldMap.height(at.x, at.z) > p.global_position.y + 4: at = p.global_position
	at.y = Game.world.floor_at(at)
	Game.fx.starter("arrow_rain",at,p.facing)
	for i in WAVES: Game.after(RAIN_DELAY + i * RAIN_GAP, func():
		Game.fx.ring(at, 3.6, Color("#cfe6a8"), 0.25)
		for k in 8: Game.fx.burst(at + Vector3(randf_range(-2.6, 2.6), 4, randf_range(-2.6, 2.6)), ["#ffe7b8"], 1, {"speed": 0.0, "up": -14.0, "size": 0.16, "life": 0.35, "grav": 20.0})
		for q: Mob in Game.mobs.duplicate(): if Combat.flat_dist(q.global_position, at) < 3.9: Combat.strike(q, {"skill": "arrow_rain", "mult": m, "knock": 0.3, "slow": 0.4, "light": true}, at)
		Sfx.play("bowshot"))

static func shadowstep(p: Player, m: float) -> void:
	var puff := func(): Game.fx.burst(p.global_position + Vector3.UP * 0.8, ["#3a2a52", "#7d55a8"], 18, {"grav": -2.0, "speed": 2.0})
	var t := Combat.aim(p.global_position, p.facing, 13, 1.4)
	Game.fx.starter("vanish",p.global_position,p.facing)
	puff.call()
	Sfx.play("shadow")
	if t:
		var to := t.global_position - Combat.dir(t.facing) * 1.4 + Vector3.UP * 0.3
		if not Utility.fits(to): to = p.global_position if not Utility.fits(t.global_position + Vector3.UP * 0.3) else t.global_position + Vector3.UP * 0.3
		p.global_position = to
		p.facing = Combat.angle_to(to, t.global_position)
		Game.fx.starter("shadowstep",p.global_position,p.facing)
		Combat.strike(t, {"skill": "shadowstep", "mult": m, "knock": 1.0, "stun": 0.6}, p.global_position)
		Game.fx.arc(p.global_position + Vector3.UP * 0.8, p.facing, 2.4, 150, Color("#c9a6f0"), 0.2)
	else: p.dash(26, 0.2)
	p.invuln = maxf(p.invuln, 0.35)
	puff.call()

static func fan_of_knives(p: Player, m: float) -> void:
	Game.fx.starter("fan_of_knives",p.global_position,p.facing)
	for i in 12: Shot.fire("knife", p.global_position + Vector3.UP * 0.95, p.facing + i * PI / 6, {"speed": 24.0, "range": 9.0, "pierce": 1, "opt": {"skill": "fan_of_knives", "mult": m, "knock": 1.5}})
	Sfx.play("shadow")

static func fireball(p: Player, m: float) -> void:
	Shot.fire("fire", _muzzle(p), p.facing, {"speed": 20.0, "range": 18.0, "splash": 3.2, "scale": 1.2, "opt": {"skill": "fireball", "mult": m, "knock": 6.0}})
	Sfx.play("cinder")

static func frost_nova(p: Player, m: float) -> void:
	Game.fx.starter("frost_nova",p.global_position,p.facing)
	Game.fx.eruption(p.global_position, "frost", 5.0)
	Game.fx.ring(p.global_position, 5, Color("#c8f0ff"), 0.5)
	Game.fx.burst(p.global_position + Vector3.UP * 0.4, ["#c8f0ff", "#ffffff", "#7cc4ff"], 40, {"speed": 9.0, "up": 4.0, "size": 0.18})
	Combat.melee(p.global_position, 0, 5, 360, {"skill": "frost_nova", "mult": m, "knock": 2.0, "slow": 4.0})
	Sfx.play("frostcast")

static func cannonball(p: Player, m: float) -> void:
	Game.fx.starter("cannonball",_muzzle(p),p.facing)
	Shot.fire("ball", _muzzle(p), p.facing, {"speed": 17.0, "range": 22.0, "rise": 5.0, "grav": 16.0, "splash": 3.4, "scale": 1.3, "opt": {"skill": "cannonball", "mult": m, "knock": 11.0}})
	Sfx.play("cannon")

static func anchor_slam(p: Player, m: float) -> void:
	p.velocity.y = 6
	Sfx.play("surf")
	var at := p.global_position + Combat.dir(p.facing) * 1.6
	at.y = Game.world.floor_at(at + Vector3.UP * 0.5)
	Game.fx.anchor(at, p.facing, DROP)
	Game.after(DROP, func():
		if p.dead>0: return
		Game.fx.starter("anchor_slam",at,p.facing)
		Combat.blast(at, 4.4, {"skill": "anchor_slam", "mult": m, "knock": 3.0, "stun": 1.2}, "#8fd0e0"))
