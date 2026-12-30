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
var _windup_time := 1.0
var _strike_time := 1.0
var _cd := 0.0
var _hurt := 0.0
var _dead := 0.0
var _seen := 0.0
var _hop := 0.0
var _dir := 0.0
var _landed := false
var _home := Vector3.ZERO
var _push := Vector3.ZERO
var _move := ""          ## which boss attack is coming
var _moves := 0
var _called := 0
var _stuck := 0.0
var _detour := 0.0
var _side := 1.0
var _lost := 0.0

## Creates a monster and puts it in the world.
static func spawn(kind: String, where: Dictionary) -> Mob:
	var m := Mob.new(kind, where)
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	Game.world.add_child(m)
	m.place()
	m.reset_physics_interpolation()
	Game.mobs.append(m)
	return m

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
	doll = Doll.new(id, 1.0 if def.has("frame") else def.size, def.size * 1.1, def.get("frame", 3.0))
	add_child(doll)

func alive() -> bool: return _dead <= 0 and hp > 0
## In a fight, as opposed to wandering about.
func fighting() -> bool: return alive() and not state in ["idle", "walk", "home"]
## A raised shield blocks light hits from the front.
func guards(from_angle: float, knock: float) -> bool:
	return def.has("guard") and stun <= 0 and knock < 5 and state in ["idle", "walk", "chase"] and cos(facing - from_angle) < -0.2
func _sees(p: Player) -> bool:
	return Game.world.ray(global_position + Vector3.UP * 0.9, p.global_position + Vector3.UP * 0.9, World.LAND | World.PROPS).is_empty()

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
	_called = 0
	_lost = 0.0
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
	# mid-attack they brace, so light hits no longer shove them off target
	_push += Combat.dir(a) * knock * 1.8 * (1 - def.get("weight", 0.0)) * (0.25 if state in ["windup", "strike"] else 1.0)
	if def.has("boss"): add_stun *= 0.25
	slow = maxf(slow, add_slow)
	if add_stun > 0:
		stun = maxf(stun, add_stun)
		state = "chase"
	if state == "windup" and knock >= 5 and not def.has("boss"): # heavy hits interrupt
		state = "chase"
		_cd = 0.6
	if state in ["idle", "walk", "home"]: state = "chase"
	for m in Game.mobs: if m != self and m.id == id and m.alive() and def.level > 1 and m.state in ["idle", "walk"] and Combat.flat_dist(m.global_position, global_position) < def.get("pack", 6): m.state = "chase" # packs help each other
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
	if def.has("boss"):
		for m: Mob in Game.mobs.duplicate(): if m.zone.has("called") and m.alive(): m.damage(9999, 0, 0, 0, 0)
		Game.boss_slain.emit(id)
	if zone.has("called"): # reinforcements don't come back
		Game.mobs.erase(self)
		get_tree().create_timer(0.6, false).timeout.connect(queue_free)
	else: Game.after(zone.respawn * randf_range(0.9, 1.1) if zone.has("respawn") else randf_range(9, 14), _return)

## Cave dwellers wait until you've moved on.
func _return() -> void:
	if zone.has("respawn") and Combat.flat_dist(Game.player.global_position, Vector3(zone.x, 0, zone.z)) < 32: Game.after(8, _return)
	else:
		place()
		if def.has("boss"): Game.boss_returned.emit(id)

# ---------- Boss tricks ----------
# Shared with the bestiary. Boss rage shortens the windup only.
const RECOVERY := 0.35

static func windup_seconds(spec: Dictionary, move: String) -> float:
	if move == "charge": return 0.75
	if move == "slam": return 1.05
	return spec.windup

static func strike_seconds(spec: Dictionary, move: String) -> float:
	if move == "charge": return 0.5
	return 0.26 if spec.has("lunge") else 0.16

func _pick_move(far: float) -> bool:
	if far > 5.5 and far < 12 and _sees(Game.player): _move = "charge"
	elif far < def.reach + 1.2:
		_moves += 1
		_move = "slam" if _moves % 3 == 0 else "swing"
	else: return false
	_t = windup_seconds(def, _move) * (0.75 if hp < def.hp * 0.33 else 1.0)
	if _move == "slam": Game.fx.arc(global_position + Vector3.UP * 0.2, 0, def.boss.slam, 360, Color("#ff4a3c"), _t, 0.05)
	if _move != "swing": Sfx.play("roar")
	return true
func _slam() -> void:
	var at := global_position
	Game.fx.ring(at, def.boss.slam, Color("#ffb14a"), 0.35)
	Game.fx.burst(at + Vector3.UP * 0.3, ["#857a90", "#ffb14a", "#4a4252"], 34, {"speed": 9.0, "up": 6.0, "size": 0.2})
	Sfx.play("boom")
	Game.add_shake(0.6)
	var p := Game.player
	if Combat.flat_dist(at, p.global_position) < def.boss.slam and p.global_position.y - at.y < 0.7: p.hurt(def.atk * 1.25, at) # jump it or get clear
func _call_help() -> void:
	if _called >= def.boss.calls.size() or hp > def.hp * def.boss.calls[_called]: return
	_called += 1
	Sfx.play("roar")
	Game.pop(global_position + Vector3.UP * 3.4, "To me!", Color("#ffd23d"), 1.3)
	for k in ["goblin_rogue", "goblin_warrior" if _called == 1 else "goblin_ranger"]:
		var m := Mob.spawn(k, {"x": zone.x + 3, "z": zone.z, "r": 7, "called": true})
		m.state = "chase"
		Game.fx.burst(m.global_position + Vector3.UP * 0.6, ["#5a4a52", "#8a8590"], 16)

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
				if far < def.aggro and p.dead <= 0 and absf(p.global_position.y - at.y) < 3.5 and _sees(p):
					state = "chase"
					_cd = 0.4
					Game.pop(at + Vector3.UP * 1.9, "!", Color("#ffd23d"), 1.4)
			"chase":
				if p.dead > 0 or from_home > zone.r + 16 or (far > def.aggro * 2 and Game.time - _seen > 5): state = "home"
				elif def.has("boss") and _cd <= 0 and _pick_move(far):
					state = "windup"
					facing = to_player
				elif def.has("shoots") and far < def.shoots.keep: # back off while drawing
					go = Combat.dir(to_player + PI) * def.speed * (0.4 if slow > 0 else 0.8)
					facing = to_player
					if _cd <= 0:
						state = "windup"
						_t = def.windup
				elif far < def.reach and _cd <= 0 and not def.has("boss") and (not def.has("shoots") or _sees(p)):
					state = "windup"
					_t = def.windup
					facing = to_player
				elif far > def.reach * 0.75 or (def.has("shoots") and not _sees(p)): go = _walk(to_player + (_side * 1.25 if _detour > 0 else 0.0), def.speed, delta)
				else: facing = lerp_angle(facing, to_player, minf(1, delta * 8))
				if state == "windup": _windup_time = _t
			"windup":
				anim = "attack"
				frame = clampi(int(4.0 * (1.0 - _t / _windup_time)), 0, 3)
				if _t > 0.16: facing = lerp_angle(facing, to_player, minf(1, delta * 7)) # tracks you until the last moment
				if _t <= 0:
					state = "strike"
					_t = strike_seconds(def, _move)
					_strike_time = _t
					frame = 4
					_landed = _move == "slam"
					if _move == "slam": _slam()
					if def.has("shoots"):
						_landed = true
						Shot.fire("arrow", at + Combat.dir(facing) * 0.6 + Vector3.UP * 0.8, facing + randf_range(-0.05, 0.05), {"speed": float(def.shoots.speed), "range": 20.0, "foe": def.atk * randf_range(0.9, 1.1)})
						Sfx.play("arrow")
			"strike":
				anim = "attack"
				frame = 4 if _t > _strike_time * 0.5 else 5
				go = Combat.dir(facing) * (0.0 if _move == "slam" or def.has("shoots") else (15.0 if _move == "charge" else def.get("lunge", 5)))
				if not _landed and far < 1.25 * def.size and absf(p.global_position.y - at.y) < 1.2: _landed = p.hurt(def.atk * randf_range(0.9, 1.1), at)
				if _t <= 0:
					state = "recover"
					_t = RECOVERY
			"recover":
				anim = "attack"
				frame = 6 + clampi(int(3.0 * (1.0 - _t / RECOVERY)), 0, 2)
				if _t <= 0:
					state = "chase"
					_cd = def.cooldown * randf_range(0.8, 1.2) * (0.6 if def.has("boss") and hp < def.hp * 0.33 else 1.0)
					_move = ""
			"home":
				go = _walk(Combat.angle_to(at, _home), def.speed * 1.2, delta)
				hp = minf(def.hp, hp + def.hp * delta * 0.4)
				_lost += delta
				if _lost > 8: global_position = _home + Vector3.UP * 0.2 # wedged behind something
				if from_home < 1.5:
					_lost = 0.0
					state = "idle"
					_t = 1
	if state in ["walk", "chase", "home"] and (go or (def.move == "hop" and far > def.reach * 0.75)) and anim == "idle":
		anim = "move"
		if def.move == "hop": frame = mini(9, int(_hop * 10))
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
	if def.has("boss") and state != "home": _call_help()
	# slide around walls instead of pushing at them
	_detour -= delta
	if state == "chase" and go.length() > 1 and get_real_velocity().length() < go.length() * 0.35: _stuck += delta
	else: _stuck = maxf(0, _stuck - delta)
	if _stuck > 0.25:
		_stuck = 0.0
		_side = -_side
		_detour = 0.9
	if _hurt > 0:
		anim = "hurt"
		frame = 0 if _hurt > 0.08 else 1
		doll.flash(0.75)
	elif state == "windup": doll.flash(0.25 + 0.25 * sin(Game.time * 30), Color("#ff4a3c"))
	elif slow > 0: doll.flash(0.35, Color("#7cc4ff"))
	else: doll.flash(0)
	doll.play(anim, frame, 0.4 if slow > 0 else 1.0)
	doll.tick(delta, facing, global_position.y)
