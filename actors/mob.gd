class_name Mob extends CharacterBody3D
## A monster. All numbers come from Monsters.ALL.
var id: String
var def: Dictionary
var zone: Dictionary
var doll: Doll
var hp := 1.0
var facing := 0.0
var state := "idle"
var stun := 0.0
var slow := 0.0
var _t := 0.0
var _cd := 0.0
var _hurt := 0.0
var _dead := 0.0
var _seen := 0.0
var _hop := 0.0
var _dir := 0.0
var _landed := false
var _home := Vector3.ZERO
var _push := Vector3.ZERO

func _init(kind: String, where: Dictionary) -> void:
	id = kind
	def = Monsters.ALL[id]
	zone = where
	collision_layer = 8
	collision_mask = World.LAND | World.PROPS
	floor_max_angle = deg_to_rad(50)
	floor_snap_length = 0.5
	var c := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = 0.4
	c.shape = s
	c.position.y = 0.4
	add_child(c)
	doll = Doll.new(id, def.size, def.size * 1.1)
	add_child(doll)

func alive() -> bool: return _dead <= 0 and hp > 0

func place() -> void:
	var spot := Vector3(zone.x, 0, zone.z)
	for n in 12:
		var q: Variant = Game.world.free_spot(zone.x, zone.z, zone.r, 0.7)
		if q == null: continue
		spot = q
		if not Game.player or Combat.flat_dist(q, Game.player.global_position) > 10: break
	global_position = spot + Vector3.UP * 0.1
	_home = spot
	hp = def.hp
	facing = randf() * TAU
	state = "idle"
	stun = 0.0
	slow = 0.0
	_dead = 0.0
	_t = randf_range(0.5, 3)
	_push = Vector3.ZERO
	velocity = Vector3.ZERO
	doll.scale = Vector3.ONE
	doll.flash(0)
	visible = true

func calm() -> void:
	if alive(): state = "home"

func damage(n: int, a: float, knock: float, add_stun: float, add_slow: float) -> void:
	hp -= n
	_hurt = 0.16
	_seen = Game.time
	_push += Combat.dir(a) * knock * 1.8
	slow = maxf(slow, add_slow)
	if add_stun > 0:
		stun = maxf(stun, add_stun)
		state = "chase"
	if state == "windup" and knock >= 5: # heavy hits interrupt
		state = "chase"
		_cd = 0.6
	if state in ["idle", "walk", "home"]: state = "chase"
	for m in Game.mobs: if m != self and m.id == id and m.alive() and def.level > 1 and m.state == "idle" and Combat.flat_dist(m.global_position, global_position) < 6: m.state = "chase" # packs help each other
	if hp <= 0: _die()

func _die() -> void:
	_dead = 0.001
	var at := global_position
	doll.play("hurt", 0)
	Game.fx.burst(at + Vector3.UP * 0.6, [def.color, "#ffffff"], 22, {"speed": 5.0, "up": 5.0})
	Hero.record_kill(id)
	Loot.drop_coins(maxi(1, roundi(randi_range(def.coins[0], def.coins[1]) * (1 + Hero.coin_bonus(id) / 100.0) * (1 + Game.stats.coin / 100.0))), at)
	var got := func(item: String, n: int):
		Loot.drop(item, n, at)
		var f: Dictionary = Game.p.best[id].found
		f[item] = f.get(item, 0) + n
	for r in def.drops: if randf() < r.rate: got.call(r.id, randi_range(r.n[0], r.n[1]) if r.has("n") else 1)
	for r in [[def.rare, Monsters.RARE_RATE], [def.superRare, Monsters.SUPER_RATE]]:
		if randf() < r[1]:
			got.call(r[0], 1)
			Sfx.play("rare")
			Game.banner.emit(Items.ALL[r[0]].name, "A rare treasure hits the ground", Items.color(r[0]))
	Game.pop(at + Vector3.UP * 2, "+%d EXP" % def.exp, Color("#bfa6ff"), 0.85)
	Hero.gain_exp(def.exp)
	Game.after(randf_range(9, 14), place)

func _walk(a: float, speed: float, delta: float) -> Vector3:
	facing = lerp_angle(facing, a, minf(1, delta * 10))
	if slow > 0: speed *= 0.4
	if def.move == "hop":
		_hop = fmod(_hop + delta * 1.6, 1.0)
		if _hop < 0.15 or _hop > 0.85: return Vector3.ZERO
		speed *= 1.4
	return Combat.dir(facing) * speed

func _physics_process(delta: float) -> void:
	if _dead > 0:
		_dead += delta
		if _dead > 0.45: visible = false
		else:
			doll.flash(0.7)
			doll.scale.y = 1 - _dead * 2
			doll.tick(delta, facing, global_position.y)
		return
	var p := Game.player
	if not p: return
	var at := global_position
	var far := Combat.flat_dist(at, p.global_position)
	visible = far < 70
	if not visible: return
	_cd -= delta
	_t -= delta
	_hurt -= delta
	slow -= delta
	var go := Vector3.ZERO
	var anim := "idle"
	var frame := -1
	var to_player := Combat.angle_to(at, p.global_position)
	if stun > 0:
		stun -= delta
		anim = "hurt"
		frame = 0
	else:
		var from_home := Combat.flat_dist(at, _home)
		match state:
			"idle", "walk":
				if _t <= 0:
					state = "walk" if state == "idle" else "idle"
					_t = randf_range(1, 3.2)
					_dir = Combat.angle_to(at, _home) if from_home > 6 else randf() * TAU
				if state == "walk": go = _walk(_dir, def.speed * 0.4, delta)
				if far < def.aggro and p.dead <= 0 and absf(p.global_position.y - at.y) < 3.5:
					state = "chase"
					_cd = 0.4
					Game.pop(at + Vector3.UP * 1.9, "!", Color("#ffd23d"), 1.4)
			"chase":
				if p.dead > 0 or from_home > zone.r + 16 or (far > def.aggro * 2 and Game.time - _seen > 5): state = "home"
				elif far < def.reach and _cd <= 0:
					state = "windup"
					_t = def.windup
					facing = to_player
				elif far > def.reach * 0.75: go = _walk(to_player, def.speed, delta)
				else: facing = lerp_angle(facing, to_player, minf(1, delta * 8))
			"windup":
				anim = "attack"
				frame = 0 if _t > def.windup * 0.5 else 1
				if _t <= 0:
					state = "strike"
					_t = 0.26 if def.has("lunge") else 0.16
					_landed = false
			"strike":
				anim = "attack"
				frame = 2
				go = Combat.dir(facing) * def.get("lunge", 5)
				if not _landed and far < 1.25 * def.size and absf(p.global_position.y - at.y) < 1.2: _landed = p.hurt(def.atk * randf_range(0.9, 1.1), at)
				if _t <= 0:
					state = "recover"
					_t = 0.35
			"recover":
				anim = "attack"
				frame = 3
				if _t <= 0:
					state = "chase"
					_cd = def.cooldown * randf_range(0.8, 1.2)
			"home":
				go = _walk(Combat.angle_to(at, _home), def.speed * 1.2, delta)
				hp = minf(def.hp, hp + def.hp * delta * 0.4)
				if from_home < 1.5:
					state = "idle"
					_t = 1
	if state in ["walk", "chase", "home"] and (go or (def.move == "hop" and far > def.reach * 0.75)) and anim == "idle":
		anim = "move"
		if def.move == "hop": frame = mini(5, int(_hop * 6))
	for m in Game.mobs: # don't stack up
		if m != self and m.alive():
			var gap := at - m.global_position
			gap.y = 0
			if gap.length_squared() < 1 and gap.length_squared() > 0.0001: go += gap.normalized() * 1.6
	go += _push
	_push = _push.move_toward(Vector3.ZERO, delta * maxf(6, _push.length() * 7))
	var next := at + go * delta * 3
	if WorldMap.height(next.x, next.z) < WorldMap.WATER - 0.1: go = Vector3.ZERO
	velocity = Vector3(go.x, velocity.y - 24 * delta if not is_on_floor() else -1.0, go.z)
	move_and_slide()
	if _hurt > 0:
		anim = "hurt"
		frame = 0
		doll.flash(0.75)
	elif state == "windup": doll.flash(0.25 + 0.25 * sin(Game.time * 30), Color("#ff4a3c"))
	elif slow > 0: doll.flash(0.35, Color("#7cc4ff"))
	else: doll.flash(0)
	doll.play(anim, frame, 0.4 if slow > 0 else 1.0)
	doll.tick(delta, facing, global_position.y)
