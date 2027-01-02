class_name Utility
## Each class's movement skill, all on Space. Magicians can also blink from a number key.
## They're tuned to gain about the same ground over a few seconds: roughly 8 m per 3 s on top of a sprint.
const AIR := ["cartwheel", "flash_step", "blink", "recoil"]
const COIL := 0.3          ## seconds Leap takes to charge
const LEAP_UP := 13.6      ## 2.5 times the height of a jump
const LEAP_ON := 4.2
const WHEEL_ON := 1.2
const ZIP := 1.2           ## the speed boost after a cartwheel
const ZIP_TIME := 3.0
const FLASH_ON := 4.2
const RECOIL_ON := 2.0
const TUMBLE := {"type": "roll", "dur": 0.62, "speed": 17.0, "fade": 0.35}
const BLINK_ON := 8.0
const BLINK_UP := 5.0

## The movement skill you've learned, or "".
static func known() -> String:
	for id in Classes.ALL[Game.p.cls].skills:
		if Classes.SKILLS[id].type == "utility" and Game.p.skills.get(id, 0): return id
	return ""

## Returns true if it went off.
static func use(id: String, p: Player) -> bool:
	match id:
		"cartwheel": cartwheel(p)
		"flash_step": flash_step(p)
		"recoil": recoil(p)
		"blink": return blink(p)
		_: return false
	return true

static func _way(p: Player) -> Vector3:
	var w: Variant = p.wish()
	if w != null: p.facing = w
	return Combat.dir(p.facing)

static func _kick(p: Player, up: float, on: float) -> void:
	p.velocity.y = up
	p.surge = _way(p) * on

# ---------- Fighter ----------
static func ready(p: Player) -> void:
	Sfx.play("pick")
	Game.fx.movement("charge",p.global_position,p.facing,p)
	Game.fx.ring(p.global_position, 1.1, Color("#ffd98a"), 0.3)

static func leap(p: Player) -> void:
	_kick(p, Player.leap_height(LEAP_UP), LEAP_ON)
	Game.fx.movement("leap",p.global_position,p.facing,p)
	p._coyote = 0
	p.sneaking = false
	Sfx.play("jump")
	Sfx.play("swing")
	Game.fx.ring(p.global_position, 2.2, Color("#ffd98a"), 0.35)
	Game.fx.burst(p.global_position, ["#d8c8a8", "#ffd98a"], 18, {"speed": 4.5, "up": 2.5})
	Game.add_shake(0.12)

# ---------- Ranger ----------
static func cartwheel(p: Player) -> void:
	_kick(p, Player.leap_height(Player.JUMP), WHEEL_ON)
	p.zip = ZIP_TIME
	p._wheel_sign = 0.0
	p._wheel_heading = p.facing
	p.wheel = 1.0
	Game.fx.movement("cartwheel",p.global_position,p.facing,p)
	Sfx.play("roll")
	Game.fx.burst(p.global_position + Vector3.UP * 0.5, ["#8fd06a", "#d8f5b0"], 14, {"speed": 3.0, "up": 2.0, "grav": 5.0})

# ---------- Thief ----------
static func flash_step(p: Player) -> void:
	_kick(p, Player.leap_height(Player.JUMP), FLASH_ON)
	Game.fx.movement("flash_step",p.global_position,p.facing,p)
	var at := p.global_position
	var back := Combat.dir(p.facing + PI)
	Sfx.play("step")
	Sfx.play("spark")
	Game.fx.impact(at + Vector3.UP * 0.1 + back * 0.2, true, false)
	Game.fx.arc(at + Vector3.UP * 0.1, p.facing, 1.3, 360, Color("#fff6d8"), 0.22, 0.5)
	Game.fx.burst(at + back * 0.2, ["#ffffff", "#fff2b0", "#c9a6f0"], 26, {"speed": 6.0, "up": 1.0, "size": 0.15, "life": 0.3, "grav": 2.0})

# ---------- Pirate ----------
static func recoil(p: Player) -> void:
	_kick(p, Player.leap_height(Player.JUMP), RECOIL_ON)
	p.tumble = true
	Game.fx.movement("recoil",p.global_position,p.facing,p)
	var at := p.global_position
	Sfx.play("boom")
	Game.add_shake(0.25)
	Game.fx.burst(at + Vector3.DOWN * 0.5, ["#ffc84a", "#ff8a2e", "#fff2b0"], 16, {"speed": 3.0, "up": -7.0, "size": 0.2, "life": 0.35})
	Game.fx.burst(at + Vector3.DOWN * 0.4, ["#8a8590", "#c9c2bb", "#5a5562"], 16, {"speed": 3.5, "up": 0.6, "size": 0.26, "life": 0.7, "grav": -1.0})
	var b := Shapes.Batch.new()
	b.add("slate", Shapes.cyl(0.3, 0.2, 0.75, 9), 0, -0.75).add("metal", Shapes.cyl(0.35, 0.35, 0.14, 9), 0, -0.78).add("metal", Shapes.blob(0.21, 0.8, 0), 0, 0.02)
	for s in [-1, 1]: b.add("planks", Shapes.cyl(0.24, 0.24, 0.1, 9), s * 0.3, -0.25, 0, 0, 0, -PI / 2)
	var gun := b.node()
	gun.position = at + Vector3.UP * 0.1
	gun.rotation.y = p.facing
	gun.add_to_group("temporary")
	Game.world.add_child(gun)
	var t := gun.create_tween().set_parallel()
	t.tween_property(gun, "position:y", at.y - 0.9, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(gun, "scale", Vector3.ONE * 0.01, 0.16).set_delay(0.28)
	t.chain().tween_callback(gun.queue_free)

## The long roll out of a Recoil, if you're heading somewhere as you land. Standing still, you just land.
static func tumble(p: Player) -> void:
	if p.wish() == null: return
	_way(p)
	p.act = TUMBLE.merged({"t": 0.0})
	Game.fx.movement("tumble",p.global_position,p.facing,p)
	p.invuln = maxf(p.invuln, 0.4)
	Sfx.play("roll")
	Game.fx.burst(p.global_position, ["#d8c8a8"], 10, {"speed": 3.0, "up": 2.0})

# ---------- Magician ----------
static func blink(p: Player) -> bool:
	if p.cooldowns.get("blink", 0.0) > Game.time: return false
	var w: Variant = p.wish()
	var up: bool = w == null and not p.is_on_floor()
	if w != null: p.facing = w
	var to: Variant = above(p.global_position) if up else beyond(p.global_position, p.facing)
	if to == null:
		Sfx.play("deny")
		Game.toast.emit("No room to blink there")
		return false
	p.cooldowns.blink = Game.time + Classes.SKILLS.blink.cd
	_shimmer(p.global_position)
	Game.fx.movement("blink_out",p.global_position,p.facing,p)
	p.global_position = to
	p.velocity.y = 2.0 if up else maxf(0.0, p.velocity.y)
	p.invuln = maxf(p.invuln, 0.25)
	p.reset_physics_interpolation()
	_shimmer(to)
	Game.fx.movement("blink_in",p.global_position,p.facing,p)
	Sfx.play("frost")
	Sfx.play("step")
	return true

static func _shimmer(at: Vector3) -> void:
	Game.fx.burst(at + Vector3.UP * 0.8, ["#7cc4ff", "#e8f6ff", "#4f6fd0"], 22, {"speed": 2.2, "up": 2.4, "grav": -2.0, "spread": 0.35})
	Game.fx.arc(at + Vector3.UP * 0.8, 0, 1.0, 360, Color("#9ad4ff"), 0.25, 0.6)

## Farthest spot ahead with room to stand, walls or no walls. Null if there isn't one.
static func beyond(from: Vector3, facing: float) -> Variant:
	var d := BLINK_ON
	while d >= 1.5:
		var at := from + Combat.dir(facing) * d
		var ground := WorldMap.height(at.x, at.z)
		if maxf(absf(at.x), absf(at.z)) < WorldMap.HALF - 4 and ground < from.y + 2.0: # a cliff that high is solid rock
			at.y = maxf(from.y, ground) + 0.05
			for lift in [0.0, 0.3, 0.7, 1.2]: if fits(at + Vector3.UP * lift): return at + Vector3.UP * lift
		d -= 0.25
	return null

static func above(from: Vector3) -> Variant:
	var d := BLINK_UP
	while d >= 1.0:
		if fits(from + Vector3.UP * d): return from + Vector3.UP * d
		d -= 0.25
	return null

static func fits(at: Vector3) -> bool:
	if WorldMap.roofed(at.x, at.z) and at.y + 1.7 > WorldMap.ceiling(at.x, at.z): return false
	var q := PhysicsShapeQueryParameters3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.33
	s.height = 1.46
	q.shape = s
	q.transform.origin = at + Vector3.UP * 0.77
	q.collision_mask = World.SOLID
	return Game.world.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

# ---------- Trails ----------
static func streak(p: Player, delta: float) -> void:
	if randf() > delta * 32: return
	var c: Array = {"fighter": ["#ffd98a", "#f0a860"], "ranger": ["#8fd06a", "#d8f5b0"], "thief": ["#c9a6f0", "#fff2b0"]}.get(Game.p.cls, ["#ffc84a", "#c9c2bb"])
	Game.fx.burst(p.global_position + Vector3.UP * randf_range(0.2, 1.2), c, 1, {"speed": 0.3, "up": 0.3, "grav": 0.0, "size": 0.14, "life": 0.35, "spread": 0.2})
