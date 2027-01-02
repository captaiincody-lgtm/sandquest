class_name JobSkills
## What each tier 2 skill does. `m` is the damage multiplier at its rank, `rank` the rank itself, and `t` whoever you were aiming at.
## Most are built from Weave.cast, which also shows them to friends.
static func cast(id: String, p: Player, m: float) -> void:
	var rank: int = Game.p.skills.get(id, 1)
	var t: Mob = p._aimed if is_instance_valid(p._aimed) and p._aimed.hittable() else null
	Callable(JobSkills, id).call(p, m, rank, t)

static func _o(id: String, m: float, more := {}) -> Dictionary: return {"skill": id, "mult": m}.merged(more, true)
static func _hand(p: Player, up := 0.95) -> Vector3: return p.global_position + Combat.dir(p.facing) * 0.5 + Vector3.UP * up
## Where a spell goes: your target, or a spot ahead.
static func _spot(p: Player, t: Mob, ahead := 6.0) -> Vector3:
	var at := t.global_position if t else p.global_position + Combat.dir(p.facing) * ahead
	at.y = Game.world.floor_at(at + Vector3.UP)
	return at
## `n` times, `gap` seconds apart, while you're standing.
static func _beats(p: Player, n: int, gap: float, fn: Callable, first := 0.01) -> void:
	for i in n: Game.after(first + i * gap, func(): if p.dead <= 0: fn.call(i))
static func _slash(p: Player, reach: float, degrees: float, ink: String, opt: Dictionary) -> void:
	Game.fx.arc(p.global_position + Vector3.UP * 0.8, p.facing, reach, degrees, Color(ink), 0.2, 0.45)
	Combat.melee(p.global_position, p.facing, reach, degrees, opt)
## Damages whatever you pass through on a dash.
static func _through(p: Player, sec: float, r: float, opt: Dictionary) -> void:
	var hit := []
	_beats(p, int(sec / 0.03), 0.03, func(_i):
		for q: Mob in Game.mobs.duplicate():
			if q in hit or not q.hittable() or Combat.flat_dist(q.global_position, p.global_position) > r + 0.4 * q.girth(): continue
			if opt.skill == "shield_charge":
				Game.fx.fighter("collision",q.global_position,p.facing)
				if hit.is_empty(): _shake(.23)
			hit.append(q)
			Combat.strike(q, opt, p.global_position - Combat.dir(p.facing)))
static func _shake(v := 0.3) -> void: Game.add_shake(v)

# Seconds from the gameplay event. Long sequences can outlive the input lock.
const SKILL_TIMES := {
	"shield_bash":.39,"whirlwind":.75,"piercing_shot":.33,"arrow_rain":.52,
	"shadowstep":.37,"fan_of_knives":.42,"fireball":.44,"frost_nova":.46,
	"cannonball":.38,"anchor_slam":.69,
	"rushing_barrage":.89, "ground_pound":.74, "cyclone_kick":.94,
	"fan_the_hammer":.92, "bullet_storm":1.12, "dead_eye":.87,
	"carpet_bomb":.55, "powder_keg":.49, "minefield":.47,
	"wildfire":.42,"toxic_cloud":.41,"cinder_cyclone":.54,
	"chain_lightning":.37,"glacial_lances":.31,"tidal_burst":.46,
	"mending_light":.52,"blessing":.62,"condemn":.38,"radiant_burst":.5,
	"flurry":.81,"open_wounds":.39,"blade_dance":.7,
	"shuriken_spray":.28,"windmill":.37,"smoke_bomb":.38,
	"black_mist":.55,"assassinate":.34,"night_bloom":.52,
	"ballista_shot":.34, "explosive_bolt":.28, "repeater":1.52,
	"arrow_fan":.28, "hawk_strike":.42, "evasive_volley":.5,
	"skypiercer":.36, "rain_of_ruin":.41, "pinning_shot":.28,
	"shield_wall":.28, "shield_charge":.36, "bulwark_slam":.28,
	"piercing_lunge":.36, "thousand_thrusts":.91, "skyfall":.91,
	"blood_frenzy":.28, "earthsplitter":.28, "rampage":2.0
}
## The ones that run longer, or to a different beat, once they're mastered.
const MASTER_TIMES := {"thousand_thrusts":1.05,"rampage":4.0,"flurry":.93,"rushing_barrage":1.38,"bullet_storm":1.24}
const MASTER_BEATS := {"rushing_barrage":[11,.11,.01],"bullet_storm":[24,.047,.01]}
static func mastered(id: String) -> bool: return Classes.mastered(id,Game.p.get("skills",{}).get(id,0))
static func lasts(id: String) -> float: return MASTER_TIMES[id] if MASTER_TIMES.has(id) and mastered(id) else SKILL_TIMES[id]
static func rhythm_of(id: String) -> Array: return MASTER_BEATS[id] if MASTER_BEATS.has(id) and mastered(id) else PIRATE_BEATS[id]
## [how many, seconds apart]
static func thrusts() -> Array: return [12,1.0/12] if mastered("thousand_thrusts") else [8,THRUST_GAP]
static func stabs() -> Array: return [12,.06] if mastered("flurry") else [8,FLURRY_GAP]
const THRUST_GAP := .11
const RAMPAGE_GAP := .28

const REPEATER_GAP := .15
const RANGER_POSES := {
	"ballista_shot":"siege", "explosive_bolt":"bolt_shot", "repeater":"bolt_shot",
	"arrow_fan":"triple_shot", "hawk_strike":"hawk_call", "evasive_volley":"snap_shot",
	"skypiercer":"loft", "rain_of_ruin":"loft", "pinning_shot":"full_draw"
}

# Four anticipation beats, then release and recovery on the casting sheets.
const MAGE_POSES := {
	"wildfire":["fire_surge",[0,1,2,3,4,5,6,7]],
	"toxic_cloud":["ember_cast",[0,1,1,2,3,3,4,5]],
	"cinder_cyclone":["fire_surge",[0,1,2,3,4,3,4,7]],
	"chain_lightning":["storm_cast",[0,1,2,2,3,4,3,5]],
	"glacial_lances":["spark_cast",[0,1,1,2,3,3,4,5]],
	"tidal_burst":["storm_cast",[0,1,1,2,3,3,4,5]],
	"mending_light":["sun_cast",[0,0,1,1,2,2,1,0]],
	"blessing":["sun_smite",[0,1,2,2,3,3,3,7]],
	"condemn":["sun_smite",[0,1,2,3,4,5,6,7]],
	"radiant_burst":["sun_cast",[0,1,2,2,3,3,4,5]]
}

const FLURRY_GAP := .075
const DANCE_GAP := .16
const THIEF_POSES := {
	"flurry":"quick_cut","open_wounds":"scissor_cut","blade_dance":"blade_turn",
	"shuriken_spray":"star_cast","windmill":"star_cast","smoke_bomb":"smoke_drop",
	"black_mist":"unfurl","assassinate":"low_lunge","night_bloom":"unfurl"
}

static func thief_pose(id: String,t: float) -> Array:
	var pose: String = THIEF_POSES[id]
	var duration: float = lasts(id)
	if id=="flurry":
		if t<.13: return ["low_lunge",mini(3,int(clampf((t+.18)/.31,0,1)*4))]
		var cycle: float=(t-.13)/stabs()[1]
		var last: int=stabs()[0]-1
		var cut := mini(last,floori(cycle))
		var frame: int = [4,5,2,3][int(fposmod(cycle,1.0)*4)]
		if cut==last: frame=4+mini(3,int((cycle-last)*1.8))
		return ["return_cut" if cut%2 else "quick_cut",frame]
	if id=="blade_dance" and t>=0:
		# Player.spin already rotates the body. Alternate the reach on each beat.
		return [pose,[4,5,6,3][floori(t*4/DANCE_GAP)%4]]
	if id=="black_mist":
		return [pose,[0,1,2,3,2,1,1,0][Player.strike_frame(t+.18,.18,duration+.18)]]
	var contact := .31 if id=="open_wounds" else .18
	var f := Player.strike_frame(t+.18,contact,duration+.18)
	if id=="windmill": f=[0,2,2,3,4,4,5,7][f]
	return [pose,f]

# Poses follow the same clock as the hit callbacks, including the delayed slam.
const PIRATE_BEATS := {
	"rushing_barrage":[8,.095,.01], "fan_the_hammer":[12,.065,.01],
	"bullet_storm":[16,.06,.01], "dead_eye":[6,.12,.1]
}
const PIRATE_CASTS := {"carpet_bomb":"lob","powder_keg":"keg_toss","minefield":"lob"}

static func pirate_pose(id: String,t: float) -> Array:
	if id=="ground_pound":
		if t<0: return ["hammer_drop",clampi(int((t+.18)*16),0,2)]
		return ["hammer_drop",3 if t<.31 else 4 if t<.42 else 5 if t<.48 else 6 if t<.62 else 7]
	if id=="cyclone_kick":
		if t<0: return ["roundhouse",clampi(int((t+.18)*22),0,3)]
		return ["roundhouse",4+int(t*12)%2 if t<.8 else 6 if t<.87 else 7]
	if PIRATE_CASTS.has(id):
		return [PIRATE_CASTS[id],Player.strike_frame(t+.18,.18,lasts(id)+.18)]
	if not PIRATE_BEATS.has(id): return []
	var b := rhythm_of(id)
	var phase: float=(t-b[2])/b[1]
	var index := clampi(floori(phase+.0001),0,b[0]-1)
	var move := "draw_left" if index%2 else "draw_right"
	if id=="rushing_barrage": move="uppercut" if index==7 else "hammer_drop" if index==10 else "lead" if index%2 else "rush_fist"
	if id=="bullet_storm": move="double_shot"
	if phase<0: return [move,clampi(int((t+.18)*3/(.18+b[2])),0,2)]
	var dt: float=t-b[2]-index*b[1]
	if move=="uppercut": return [move,4+clampi(int(dt*19),0,3)]
	if move=="hammer_drop": return [move,4+clampi(int(dt*14),0,3)]
	if index==b[0]-1: return [move,3+clampi(int(dt*17),0,2)]
	return [move,3 if dt<b[1]*.36 else 4 if dt<b[1]*.68 else 2]

const STARTER_MOVES := {
	"shield_bash":"brace","whirlwind":"attack","piercing_shot":"full_draw","arrow_rain":"loft",
	"shadowstep":"low_lunge","fan_of_knives":"blade_turn","fireball":"fire_surge",
	"frost_nova":"storm_cast","cannonball":"draw_right","anchor_slam":"hammer_drop"
}

static func starter_pose(id: String,t: float) -> Array:
	var move: String = STARTER_MOVES[id]
	var f := Player.strike_frame(t+.18,.18,lasts(id)+.18)
	match id:
		"shield_bash":
			f=[0,1,1,2,3,4,5,2][Player.strike_frame(t+.18,.28,.57)]
		"whirlwind":
			if t>=0: f=[4,5,6,3][floori(t*4/Skills.SPIN_GAP)%4]
		"frost_nova","cannonball": f=[0,1,1,2,3,4,4,5][f]
		"anchor_slam":
			if t>=0: f=3 if t<.26 else 4 if t<Skills.DROP else 5 if t<.46 else 6 if t<.58 else 7
	return [move,f]

static func skill_pose(id: String,t: float) -> Array:
	if STARTER_MOVES.has(id): return starter_pose(id,t)
	var pirate := pirate_pose(id,t)
	if pirate: return pirate
	if MAGE_POSES.has(id):
		var keys: Array = MAGE_POSES[id]
		var f := Player.strike_frame(t+.18,.18,lasts(id)+.18)
		return [keys[0],keys[1][f]]
	if THIEF_POSES.has(id): return thief_pose(id,t)
	if not RANGER_POSES.has(id): return fighter_pose(id,t)
	var pose: String = RANGER_POSES[id]
	if id == "repeater" and t>=.01:
		var cycle := (t-.01)/REPEATER_GAP
		if cycle>=9: return [pose,4+mini(3,int((cycle-9)*4))]
		return [pose,[4,5,6,2,3][int(fposmod(cycle,1.0)*5)]]
	var frame := Player.strike_frame(t+.18,.18,lasts(id)+.18)
	if id=="repeater": frame=mini(3,frame)
	return [pose,frame]

static func fighter_pose(id: String, t: float) -> Array:
	var lead := clampf(1.0+t/.18,0,1)
	var recover := clampf(t/.28,0,1)
	match id:
		"shield_wall","shield_charge":
			if t < 0: return ["brace",mini(2,int(lead*3))]
			if id == "shield_charge" and t < .30: return ["brace",[4,3,5,3][int(t*28)%4]]
			return ["brace",3 if t < (.33 if id == "shield_charge" else .23) else 2]
		"bulwark_slam":
			return ["shield_drop",Player.strike_frame(t+.18,.18,.46)]
		"piercing_lunge":
			return ["lance",mini(3,int(lead*4)) if t < 0 else 4+clampi(int((t-.24)/.04),0,3)]
		"thousand_thrusts":
			if t < .01: return ["jab",mini(3,int(lead*4))]
			var cycle: float=(t-.01)/thrusts()[1]
			var last: int=thrusts()[0]-1
			var beat := mini(last,floori(cycle))
			var frame: int = [4,5,2,3][int(fposmod(cycle,1.0)*4)]
			if beat == last: frame = 4+mini(3,int((cycle-last)*3.5))
			return ["jab_high" if beat%2 else "jab",frame]
		"skyfall":
			if t < 0: return ["plunge",int(lead>=.43)]
			if t < .66: return ["plunge",2+mini(5,int(t/.11))]
			return ["plunge",8 if t < .83 else 9]
		"blood_frenzy":
			return ["rupture",mini(2,int(lead*3)) if t < 0 else [2,3,2,1,0][mini(4,int(recover*5))]]
		"earthsplitter":
			return ["rupture",Player.weapon_frame("rupture",t+.18,.18,.46)]
		"rampage":
			if t < 0: return ["hew",mini(3,int(lead*4))]
			return ["maul",floori(t*8/RAMPAGE_GAP)%8]
	return []

# ---------- Knight ----------
static func shield_wall(p: Player, m: float, _r: int, _t: Mob) -> void:
	Game.fx.fighter("shield_wall",p.global_position,p.facing,0,p)
	p.grant("wall", 6)
	Game.fx.ring(p.global_position, 9, Color("#8fb0d8"), 0.6)
	Game.pop(p.global_position + Vector3.UP * 2.6, "Come on, then!", Color("#ffe08a"), 1.1)
	Sfx.play("guard")
	Combat.melee(p.global_position, 0, 9, 360, _o("shield_wall", m, {"knock": 0.0, "light": true}))
static func shield_charge(p: Player, m: float, _r: int, _t: Mob) -> void:
	p.dash(30, 0.3)
	p.invuln = maxf(p.invuln, 0.35)
	Sfx.play("earthcast")
	_through(p, 0.33, 1.7, _o("shield_charge", m, {"knock": 8.0, "stun": 1.4}))
	_beats(p, 6, 0.05, func(i):
		Game.fx.fighter("shield_charge",p.global_position,p.facing)
		if i == 5: Game.fx.fighter("collision",p.global_position+Combat.dir(p.facing)*1.35,p.facing))
static func bulwark_slam(p: Player, m: float, r: int, _t: Mob) -> void:
	var far := 7.0 if r > 5 else 5.0
	if r > 5:
		for i in 9: Game.fx.fighter("earthsplitter", p.global_position + Combat.dir(i * TAU / 9) * 5.2, i * TAU / 9)
		_shake(0.5)
	Game.fx.fighter("bulwark_slam",p.global_position,p.facing,0,p)
	Weave.cast("nova", p.global_position, p.facing, ["#8fb0d8", "#ffe08a"], _o("bulwark_slam", m, {"knock": 5.0, "slow": 3.0, "stun": 0.6}), {"big": far / 3.6})

# ---------- Spearman ----------
static func piercing_lunge(p: Player, m: float, _r: int, _t: Mob) -> void:
	Game.fx.fighter("piercing_lunge",p.global_position,p.facing,0,p)
	p.dash(33, 0.28)
	p.invuln = maxf(p.invuln, 0.32)
	Sfx.play("blade")
	_through(p, 0.31, 1.5, _o("piercing_lunge", m, {"knock": 2.0}))
	Game.fx.bolt(_hand(p), p.global_position + Combat.dir(p.facing) * 9 + Vector3.UP * 0.9, Color("#c8fff0"))
static func thousand_thrusts(p: Player, m: float, _r: int, _t: Mob) -> void:
	var n: int = thrusts()[0]
	var reach := 6.0 if n > 8 else 4.6
	_beats(p, n, thrusts()[1], func(i):
		var a := p.facing + (randf() - 0.5) * 0.5
		Game.fx.fighter("thousand_thrusts",p.global_position,a,i)
		Game.fx.bolt(_hand(p), p.global_position + Combat.dir(a) * reach + Vector3.UP * randf_range(0.5, 1.4), Color("#fff2b0" if i % 2 else "#8fe8d0"))
		Combat.melee(p.global_position, p.facing, reach, 62, _o("thousand_thrusts", m, {"knock": 0.8, "light": i < n - 1}))
		Sfx.play("blade"))
static func skyfall(p: Player, m: float, _r: int, t: Mob) -> void:
	Game.fx.fighter("skyfall",p.global_position,p.facing,0,p)
	var at := _spot(p, t, 5)
	var d := minf(12, Combat.flat_dist(p.global_position, at))
	p.velocity.y = 10.5
	p.invuln = maxf(p.invuln, 0.8)
	p.dash(d / 0.62, 0.62)
	Sfx.play("jump")
	Game.after(0.66, func():
		if p.dead > 0: return
		p.velocity.y = minf(p.velocity.y, -20)
		var impact := Vector3(p.global_position.x, Game.world.floor_at(p.global_position), p.global_position.z)
		Game.fx.fighter("landing",impact,p.facing)
		Weave.cast("nova", impact, p.facing, ["#ff4a6e", "#ffe08a"], _o("skyfall", m, {"knock": 6.0, "stun": 0.5}), {"big": 1.15}))

# ---------- Berserker ----------
static func blood_frenzy(p: Player, _m: float, r: int, _t: Mob) -> void:
	Game.fx.fighter("blood_frenzy",p.global_position,p.facing,0,p)
	Game.p.hp = maxf(1, Game.p.hp - Game.stats.hp * 0.1)
	p.grant("frenzy", 7.0 + r)
	Game.fx.burst(p.global_position + Vector3.UP, ["#ff3a3a", "#8a1020"], 40, {"speed": 5.0, "up": 6.0})
	Game.fx.ring(p.global_position, 3, Color("#ff3a3a"), 0.5)
	Sfx.play("roar")
	_shake()
static func earthsplitter(p: Player, m: float, _r: int, _t: Mob) -> void:
	Weave.cast("spikes", p.global_position, p.facing, ["#d8432a", "#ffb14a"], _o("earthsplitter", m, {"knock": 5.0, "stun": 0.4}), {"big": 1.2})
	Sfx.play("earthcast")
	_shake(0.45)
static func _carnage(p: Player, m: float) -> void:
	var key := p.hold
	var going := [true] # shared by every beat
	_beats(p, 14, RAMPAGE_GAP, func(i):
		if not going[0]: return
		if i > 3 and (Game.menu_open or not Input.is_action_pressed(key)): # let go, after a second of it at the least
			going[0] = false
			p.spin = 0.0
			p.boons.erase("carnage")
			if p._skill_tail == "rampage": p._skill_tail = ""
			return
		p.spin = RAMPAGE_GAP + 0.05
		p.grant("carnage", RAMPAGE_GAP + 0.05)
		Game.fx.fighter("rampage",p.global_position,p.facing)
		_slash(p, 4.6, 360, "#ff6a4a" if i % 2 else "#ffb0a0", _o("rampage", m, {"knock": 2.0, "light": true}))
		Sfx.play("blade"))
static func rampage(p: Player, m: float, r: int, _t: Mob) -> void:
	if r > 5: return _carnage(p, m)
	p.spin = 2.0
	_beats(p, 7, RAMPAGE_GAP, func(_i):
		Game.fx.fighter("rampage",p.global_position,p.facing)
		_slash(p, 3.9, 360, "#ffb0a0", _o("rampage", m, {"knock": 2.0, "light": true}))
		Sfx.play("blade"))

# ---------- Crossbowman ----------
static func ballista_shot(p: Player, m: float, r: int, _t: Mob) -> void:
	for turn in [-0.3, 0.0, 0.3] if r > 5 else [0.0]: Shot.fire("arrow", _hand(p), p.facing + turn, {"speed": 60.0, "range": 32.0, "pierce": 99, "scale": 3.4, "opt": _o("ballista_shot", m, {"knock": 24.0})})
	p.shove(p.facing + PI, 9)
	Sfx.play("cannon")
	_shake(0.45)
static func explosive_bolt(p: Player, m: float, _r: int, _t: Mob) -> void:
	Shot.fire("arrow", _hand(p), p.facing, {"speed": 48.0, "range": 24.0, "splash": 4.0, "scale": 1.8, "tint": "#ff8a2e", "opt": _o("explosive_bolt", m, {"knock": 9.0})})
	Sfx.play("cannon")
static func repeater(p: Player, m: float, _r: int, _t: Mob) -> void:
	p.reload(true)
	_beats(p, 10, REPEATER_GAP, func(_i):
		p._aim(20)
		Shot.fire("arrow", _hand(p), p.facing + randf_range(-0.05, 0.05), {"speed": 52.0, "range": 20.0, "pierce": 1, "scale": 1.2, "opt": _o("repeater", m, {"knock": 4.0, "light": true})})
		Sfx.play("bowshot"))

# ---------- Bowman ----------
static func arrow_fan(p: Player, m: float, _r: int, _t: Mob) -> void:
	for i in 9: Shot.fire("arrow", _hand(p), p.facing + (i - 4) * 0.14, {"speed": 36.0, "range": 18.0, "pierce": 1, "opt": _o("arrow_fan", m, {"knock": 3.0, "light": i % 3 > 0})})
	Sfx.play("bowshot")
static func hawk_strike(p: Player, m: float, r: int, t: Mob) -> void:
	Sfx.play("rare")
	if is_instance_valid(p.hawk): p.hawk.strike(_spot(p, t, 8), 4.5 if r > 5 else 3.5, _o("hawk_strike", m * (1.0 + Game.stats.get("hawk", 0.0) / 200.0), {"knock": 5.0, "stun": 1.2}), 3 if r > 5 else 1)
static func evasive_volley(p: Player, m: float, _r: int, _t: Mob) -> void:
	p.velocity.y = 6.5
	p.shove(p.facing + PI, 26)
	p.invuln = maxf(p.invuln, 0.45)
	p._wheel_sign = Player.flip_sign(p.facing-Game.cam_yaw,true)
	p.wheel = 1.0
	p.zip = Utility.ZIP_TIME
	Sfx.play("jump")
	for i in 5: Shot.fire("arrow", _hand(p, 1.2), p.facing + (i - 2) * 0.1, {"speed": 38.0, "range": 18.0, "opt": _o("evasive_volley", m, {"knock": 4.0, "light": i > 0})})

# ---------- Longbowman ----------
static func skypiercer(p: Player, m: float, _r: int, t: Mob) -> void:
	var at := _spot(p,t,14)
	var angle := Combat.angle_to(p.global_position,at) if t else p.facing
	p.facing = angle
	var drop := Vector2(maxf(.25,Combat.flat_dist(p.global_position,at)-.5),at.y-p.global_position.y)
	Shot.fire("arrow", _hand(p), angle, {"drop":drop,"speed": 80.0, "range": 48.0, "pierce": 99, "scale": 2.6, "tint": "#c8d8ff", "opt": _o("skypiercer", m, {"knock": 6.0})})
	Game.fx.ring(p.global_position + Vector3.UP * 0.6, 2, Color("#c8d8ff"), 0.3)
	Sfx.play("bowshot")
	_shake()
static func rain_of_ruin(p: Player, m: float, r: int, t: Mob) -> void:
	var center := _spot(p,t,14)
	Game.fx.ranger("rain_mark",center,p.facing)
	Weave.cast("rain", center, p.facing, ["#c8d8ff", "#ffe08a"], _o("rain_of_ruin", m, {"knock": 1.0, "slow": 0.8, "light": true}), {"big": 2.25, "focused": 1, "count": 14} if r > 5 else {"big": 1.5, "focused": 1})
	Sfx.play("bowshot")
static func pinning_shot(p: Player, m: float, _r: int, t: Mob) -> void:
	Shot.fire("arrow", _hand(p), p.facing, {"speed": 64.0, "range": 38.0, "splash": 3.0, "scale": 1.6, "tint": "#8fe9ff", "opt": _o("pinning_shot", m, {"knock": 0.0, "stun": 2.0, "slow": 5.0})})
	Sfx.play("bowshot")

# ---------- Rogue ----------
static func _close_in(p: Player, t: Mob, within := 12.0) -> void:
	if not t or Combat.flat_dist(p.global_position, t.global_position) > within: return
	var d := Combat.flat_dist(p.global_position, t.global_position) - 1.3
	if d > 0: p.dash(d / 0.12, 0.12)
static func flurry(p: Player, m: float, r: int, t: Mob) -> void:
	_close_in(p, t, 18.0 if r > 5 else 12.0)
	var n: int = stabs()[0]
	_beats(p, n, stabs()[1], func(i):
		if is_instance_valid(t): p.facing = Combat.angle_to(p.global_position, t.global_position)
		Game.fx.thief("flurry",p.global_position,p.facing,i)
		_slash(p, 2.6, 70 + i % 2 * 50, "#ffb0c0" if i % 2 else "#ffffff", _o("flurry", m, {"knock": 0.3, "light": i < n - 1}))
		Sfx.play("blade"), 0.13)
static func open_wounds(p: Player, m: float, _r: int, t: Mob) -> void:
	_close_in(p, t)
	Game.after(0.13, func():
		Game.fx.thief("open_wounds",p.global_position,p.facing)
		var near := t if is_instance_valid(t) and t.hittable() else Combat.aim(p.global_position, p.facing, 3.5)
		Game.fx.arc(p.global_position + Vector3.UP * 0.9, p.facing, 3, 100, Color("#ff2a4a"), 0.3, 0.3)
		if near == null or Combat.flat_dist(near.global_position, p.global_position) > 4.5: return
		Combat.strike(near, _o("open_wounds", m * (1.0 + 0.15 * near.wounds()), {"knock": 2.0}), p.global_position)
		Sfx.play("crit")
		_shake())
static func blade_dance(p: Player, m: float, _r: int, _t: Mob) -> void:
	p.spin = 0.7
	_beats(p, 4, DANCE_GAP, func(i):
		Game.fx.thief("blade_dance",p.global_position,p.facing,i)
		_slash(p, 3.6, 360, "#ffb0c0", _o("blade_dance", m, {"knock": 0.8, "light": true}))
		Sfx.play("blade"))

# ---------- Ninja ----------
static func shuriken_spray(p: Player, m: float, _r: int, _t: Mob) -> void:
	for i in 11: Shot.fire("star", _hand(p), p.facing + (i - 5) * 0.17, {"speed": 32.0, "range": 13.0, "pierce": 1, "opt": _o("shuriken_spray", m, {"knock": 1.5, "light": i % 4 > 0})})
	Sfx.play("shadow")
static func windmill(p: Player, m: float, r: int, _t: Mob) -> void:
	for turn in [-0.4, 0.0, 0.4] if r > 5 else [0.0]: Shot.fire("star", _hand(p), p.facing + turn, {"speed": 44.0 if r > 5 else 22.0, "range": 13.0, "pierce": 999, "scale": 4.0, "back": true, "opt": _o("windmill", m, {"knock": 2.0})})
	Sfx.play("heavy")
static func smoke_bomb(p: Player, m: float, _r: int, _t: Mob) -> void:
	Game.fx.thief("smoke_bomb",p.global_position,p.facing)
	Combat.melee(p.global_position, 0, 4.5, 360, _o("smoke_bomb", m, {"knock": 1.0, "stun": 2.0}))
	Weave.cast("cloud", p.global_position, 0, ["#4a4458", "#6a6480"], {}, {"big": 1.0, "life": 4.0})
	p.grant("smoke", 4)
	Net.forget(p)
	Sfx.play("shadow")

# ---------- Stalker ----------
static func black_mist(p: Player, _m: float, r: int, _t: Mob) -> void:
	Game.fx.thief("black_mist",p.global_position,p.facing,0,p)
	p.grant("mist", 7.0 + r)
	Game.fx.burst(p.global_position + Vector3.UP * 0.8, ["#1a1426", "#4a3468", "#0c0a14"], 50, {"speed": 3.0, "up": 3.0, "grav": -1.0, "life": 1.0, "size": 0.24})
	Sfx.play("shadow")
static func assassinate(p: Player, m: float, r: int, t: Mob) -> void:
	var puff := func(): Game.fx.burst(p.global_position + Vector3.UP * 0.8, ["#1a1426", "#7d55a8"], 20, {"grav": -2.0, "speed": 2.0})
	puff.call()
	Game.fx.thief("vanish",p.global_position,p.facing)
	Sfx.play("shadow")
	if t == null or Combat.flat_dist(t.global_position, p.global_position) > (20 if r > 5 else 14): return p.dash(26, 0.2)
	var unseen := t.unaware()
	var to := t.global_position - Combat.dir(t.facing) * (1.2 + 0.3 * t.girth()) + Vector3.UP * 0.3
	if not Utility.fits(to): to = t.global_position + Vector3.UP * 0.3
	if Utility.fits(to): p.global_position = to
	p.facing = Combat.angle_to(p.global_position, t.global_position)
	p.invuln = maxf(p.invuln, 0.4)
	puff.call()
	Game.fx.thief("assassinate",p.global_position,p.facing)
	_slashless(p)
	Combat.strike(t, _o("assassinate", m, {"knock": 1.0, "stun": 0.8}), p.global_position)
	if unseen: p.cooldowns["assassinate"] = Game.time + 0.4
static func _slashless(p: Player) -> void: Game.fx.arc(p.global_position + Vector3.UP * 0.9, p.facing, 2.8, 120, Color("#b98aff"), 0.28, 0.25)
static func night_bloom(p: Player, m: float, _r: int, _t: Mob) -> void:
	Sfx.play("shadow")
	Game.fx.thief("night_bloom",p.global_position,p.facing)
	Weave.cast("nova", p.global_position, p.facing, ["#7d55a8", "#1d1628"], _o("night_bloom", m, {"knock": 3.0}), {"big": 1.25})
	for i in 12: Game.fx.bolt(p.global_position + Vector3.UP * 0.4, p.global_position + Combat.dir(i * TAU / 12) * 4.5 + Vector3.UP * 1.2, Color("#a56bff"))

# ---------- Blaze Mage ----------
static func wildfire(p: Player, m: float, _r: int, t: Mob) -> void:
	Weave.cast("pool", _spot(p, t, 7), p.facing, ["#ff5a1a", "#ffb03a", "#ff8a2e"], _o("wildfire", m, {"knock": 0.0, "light": true}), {"big": 1.3, "life": 8.0, "mage": 1})
	Sfx.play("cinder")
static func toxic_cloud(p: Player, m: float, _r: int, t: Mob) -> void:
	Weave.cast("cloud", _spot(p, t, 7), p.facing, ["#5fae3a", "#9ae05a", "#3f7a3a"], _o("toxic_cloud", m, {"knock": 0.0, "slow": 0.8, "light": true}), {"big": 1.0, "life": 10.0, "mage": 1})
	Sfx.play("surf")
static func cinder_cyclone(p: Player, m: float, r: int, _t: Mob) -> void:
	Weave.cast("vortex", p.global_position + Combat.dir(p.facing) * 3, p.facing, ["#ff7a3a", "#e4fff4", "#ffc84a"], _o("cinder_cyclone", m, {"knock": 3.0, "light": true}), {"big": 1.275 if r > 5 else 0.85, "life": 7.9 if r > 5 else 6.0, "mage": 1, "roll": 2.6})
	Sfx.play("cinder")

# ---------- Blitz Mage ----------
static func chain_lightning(p: Player, m: float, _r: int, t: Mob) -> void:
	Weave.cast("chain", p.global_position, p.facing, ["#ffe14a", "#ffffff"], _o("chain_lightning", m, {"knock": 1.0, "stun": 0.3, "light": true}), {"target": t, "hops": 8, "beat": 0.05})
	Sfx.play("cinder")
static func glacial_lances(p: Player, m: float, _r: int, t: Mob) -> void:
	var taken := []
	for i in 6:
		var to: Mob = t if i == 0 and t else Combat.near(p.global_position, 18, taken)
		if to == null: to = t if t else Combat.near(p.global_position, 18)
		if to: taken.append(to)
		var a := Combat.angle_to(p.global_position, to.global_position) if to else p.facing + (i - 2.5) * 0.14
		Shot.fire("lance", _hand(p, 1.3), a, {"speed": 58.0, "range": 20.0, "pierce": 1, "opt": _o("glacial_lances", m, {"knock": 1.0, "slow": 2.5, "stun": 1.0 if randf() < 0.25 else 0.0, "light": i > 0})})
	Sfx.play("frostcast")
static func tidal_burst(p: Player, m: float, r: int, _t: Mob) -> void:
	var far := 8.0 if r > 5 else 6.0
	Game.fx.mage("tidal_burst",p.global_position,p.facing,Vector3(far/6.0,2.0,far/6.0) if r > 5 else Vector3.ONE)
	Weave.cast("nova", p.global_position, p.facing, ["#4f9dff", "#c8f0ff"], _o("tidal_burst", m, {"knock": 9.0}), {"big": far / 3.6})
	Game.fx.ring(p.global_position, far, Color("#4f9dff"), 0.6)
	Sfx.play("surf")

# ---------- Cleric ----------
## Holy Wrath: what healing does to everything hostile around you.
static func _wrath(p: Player) -> void:
	var k := Jobs.at("holy_wrath")
	if k.is_empty(): return
	Game.fx.ring(p.global_position, 7, Color("#ffe08a"), 0.45)
	Combat.melee(p.global_position, 0, 7, 360, {"mult": k[0], "element": "holy", "knock": 1.0, "light": true})
static func mending_light(p: Player, _m: float, r: int, _t: Mob) -> void:
	Game.fx.mage("mending_light",p.global_position,p.facing)
	Net.aid("heal", p.global_position, 14, (0.19 + 0.05 * r) * (1.0 + Game.stats.get("mend", 0.0) / 100.0), Game.stats.hp)
	Game.fx.ring(p.global_position, 14, Color("#fff0a8"), 0.7)
	_wrath(p)
	Game.fx.burst(p.global_position + Vector3.UP, ["#fff0a8", "#9aff9a"], 40, {"speed": 6.0, "up": 6.0, "grav": -2.0, "life": 0.9})
	Sfx.play("bless")
static func blessing(p: Player, _m: float, r: int, _t: Mob) -> void:
	Game.fx.mage("blessing",p.global_position,p.facing)
	Net.aid("blessing", p.global_position, 14, 16.0 + 4 * r, 0.0)
	Game.fx.ring(p.global_position, 14, Color("#ffd23d"), 0.7)
	Sfx.play("bless")
static func condemn(p: Player, m: float, _r: int, t: Mob) -> void:
	var at := _spot(p, t)
	Game.fx.mage("condemn",at,p.facing)
	Game.fx.ring(at, 5, Color("#a56bff"), 0.5)
	Game.fx.ring(at, 3, Color("#fff0a8"), 0.5)
	for q: Mob in Game.mobs.duplicate(): if q.hittable() and Combat.flat_dist(q.global_position, at) < 5 + 0.4 * q.girth(): Combat.strike(q, _o("condemn", m, {"knock": 0.5, "slow": 5.0, "light": true, "marks": {"expose": 1.0, "holy": 0.01}}), p.global_position)
	Sfx.play("bless")
static func radiant_burst(p: Player, m: float, r: int, t: Mob) -> void:
	Sfx.play("bless")
	var at := _spot(p, t)
	Game.fx.mage("radiant_burst",at,p.facing,Vector3(1.55,1.3,1.55) if r > 5 else Vector3.ONE)
	if r > 5:
		Net.aid("heal", at, 7, 0.07, Game.stats.hp)
		_wrath(p)
	for i in 3: Game.fx.bolt(at + Vector3(randf_range(-0.6, 0.6), 8, randf_range(-0.6, 0.6)), at, Color("#fff6cf"))
	Weave.cast("nova", at, p.facing, ["#fff0a8", "#ffffff"], _o("radiant_burst", m, {"knock": 4.0}), {"big": 7.0 / 3.6 if r > 5 else 1.25})

# ---------- Brawler ----------
static func rushing_barrage(p: Player, m: float, r: int, t: Mob) -> void:
	if r > 5: return _beatdown(p, m, t)
	Sfx.play("punch")
	var rhythm := rhythm_of("rushing_barrage")
	_beats(p,rhythm[0],rhythm[1],func(i):
		if is_instance_valid(t): p.facing = Combat.angle_to(p.global_position, t.global_position)
		var last: bool = i == 7
		Game.fx.pirate("knockout" if last else "rushing_barrage",_hand(p),p.facing,i)
		p.dash(9, 0.08)
		_slash(p, 2.9 if last else 2.4, 120, "#ffb14a", _o("rushing_barrage", m * (3.0 if last else 1.0), {"knock": 11.0 if last else 0.6, "stun": 0.8 if last else 0.0, "light": not last}))
		Sfx.play("heavy" if last else "hit"))
## Seven on the move, one up, and three more on the way back down.
static func _beatdown(p: Player, m: float, t: Mob) -> void:
	Sfx.play("punch")
	var rhythm := rhythm_of("rushing_barrage")
	_beats(p,rhythm[0],rhythm[1],func(i):
		if is_instance_valid(t): p.facing = Combat.angle_to(p.global_position, t.global_position)
		var up: bool = i == 7
		var last: bool = i == 10
		Game.fx.pirate("knockout" if up or last else "rushing_barrage",_hand(p),p.facing,i)
		if i < 8: p.dash(9, 0.08)
		if up:
			p.velocity.y = 9.5
			for q: Mob in Game.mobs: if q.hittable() and not q.def.has("boss") and Combat.flat_dist(q.global_position, p.global_position) < 2.9 + 0.4 * q.girth() and absf(angle_difference(p.facing, Combat.angle_to(p.global_position, q.global_position))) < 1.1: q.toss(rhythm[1] * 3)
			_shake(0.25)
		if last:
			p.velocity.y = -16.0
			p.invuln = maxf(p.invuln, 0.25)
			Game.fx.fighter("landing", Vector3(p.global_position.x, Game.world.floor_at(p.global_position), p.global_position.z) + Combat.dir(p.facing) * 1.4, p.facing)
			_shake(0.5)
		_slash(p, 2.9 if i > 6 else 2.4, 120, "#ffb14a", _o("rushing_barrage", m, {"knock": 9.0 if last else 0.6, "stun": 1.0 if last else (0.5 if up else 0.0), "light": not (up or last)}))
		Sfx.play("heavy" if up or last else "hit"))
static func ground_pound(p: Player, m: float, _r: int, _t: Mob) -> void:
	p.velocity.y = 7
	Sfx.play("earthcast")
	Game.after(0.42, func():
		if p.dead > 0: return
		p.velocity.y = -16
		Game.fx.pirate("ground_pound",Vector3(p.global_position.x,Game.world.floor_at(p.global_position),p.global_position.z),p.facing)
		Weave.cast("nova", Vector3(p.global_position.x, Game.world.floor_at(p.global_position), p.global_position.z), p.facing, ["#d39a4a", "#ffe0a8"], _o("ground_pound", m, {"knock": 4.0, "stun": 1.5}), {"big": 5.0 / 3.6})
		_shake(0.6))
static func cyclone_kick(p: Player, m: float, _r: int, _t: Mob) -> void:
	p.spin = 0.8
	p.invuln = maxf(p.invuln, 0.25)
	_beats(p, 5, 0.16, func(_i):
		var w: Variant = p.wish()
		p._dash = Combat.dir(w if w != null else p.look()) * 7.5
		p._dash_t = 0.16
		Game.fx.pirate("cyclone_kick",p.global_position,p.facing)
		_slash(p, 3.1, 360, "#e4fff4", _o("cyclone_kick", m, {"knock": 2.5, "light": true}))
		Sfx.play("punch"))

# ---------- Gunslinger ----------
static func muzzle(p: Player, side := 0.0) -> void:
	Game.fx.burst(_hand(p, 1.05) + Combat.dir(p.facing) * 0.4 + Combat.dir(p.facing + PI / 2) * side, ["#fff2b0", "#ffb03a"], 7, {"speed": 3.5, "up": 1.2, "size": 0.15, "life": 0.14, "grav": 0.0, "spread": 0.05})
static func fan_the_hammer(p: Player, m: float, _r: int, _t: Mob) -> void:
	var rhythm := rhythm_of("fan_the_hammer")
	_beats(p,rhythm[0],rhythm[1],func(i):
		p._aim(20)
		muzzle(p, 0.22 if i % 2 else -0.22)
		Shot.fire("bullet", _hand(p), p.facing + randf_range(-0.07, 0.07), {"speed": 56.0, "range": 20.0, "opt": _o("fan_the_hammer", m, {"knock": 2.5, "light": i % 3 > 0})})
		_shake(0.16)
		Sfx.play("bullet"))
static func bullet_storm(p: Player, m: float, r: int, _t: Mob) -> void:
	p.spin = 1.15 if r > 5 else 1.0
	var rhythm := rhythm_of("bullet_storm")
	_beats(p,rhythm[0],rhythm[1],func(i):
		for s in 2:
			var a: float = i * TAU / 8.0 + s * PI + i * 0.1
			Shot.fire("bullet", p.global_position + Combat.dir(a) * 0.5 + Vector3.UP * 0.95, a, {"speed": 50.0 if r > 5 else 44.0, "range": 18.0 if r > 5 else 12.0, "pierce": 1, "opt": _o("bullet_storm", m, {"knock": 3.0, "light": true})})
		if i % 2 == 0: Sfx.play("bullet")
		_shake(0.14))
static func dead_eye(p: Player, m: float, _r: int, t: Mob) -> void:
	var rhythm := rhythm_of("dead_eye")
	_beats(p,rhythm[0],rhythm[1],func(i):
		var seen := Game.mobs.filter(func(q): return q.hittable() and not q.dormant() and Combat.flat_dist(q.global_position, p.global_position) < 22 and q._sees(p))
		if seen.is_empty(): return
		seen.sort_custom(func(a, b): return Combat.flat_dist(a.global_position, p.global_position) < Combat.flat_dist(b.global_position, p.global_position))
		var q: Mob = t if i == 0 and is_instance_valid(t) and t in seen else seen[i % seen.size()]
		p.facing = Combat.angle_to(p.global_position, q.global_position)
		muzzle(p, 0.22 if i % 2 else -0.22)
		Game.fx.bolt(_hand(p), q.global_position + Vector3.UP * (0.8 + q.air), Color("#ffd98a"))
		Game.fx.pirate("dead_eye",q.global_position+Vector3.UP*(.8+q.air),p.facing)
		Combat.strike(q, _o("dead_eye", m, {"knock": 4.0}), p.global_position)
		_shake(0.25)
		Sfx.play("cannon"), rhythm[2])

# ---------- Bomber ----------
static func carpet_bomb(p: Player, m: float, _r: int, _t: Mob) -> void:
	var from := p.global_position
	var a := p.facing
	_beats(p, 6, 0.13, func(i):
		var at: Vector3 = from + Combat.dir(a) * (3.0 + i * 2.6)
		at.y = Game.world.floor_at(at + Vector3.UP * 1.5)
		Combat.blast(at, 2.7, _o("carpet_bomb", m, {"knock": 6.0, "light": i > 0}), "#ff9a3d"), 0.15)
	Sfx.play("cannon")
static func powder_keg(p: Player, m: float, r: int, t: Mob) -> void:
	Weave.cast("keg", _spot(p, t, 5), p.facing, ["#ff9a3d", "#8a5534"], _o("powder_keg", m, {"knock": 12.0, "stun": 0.8}), {"big": 2.0, "life": 1.5, "powder":1, "skull":1} if r > 5 else {"big": 1.0, "life": 2.0, "powder":1})
	Sfx.play("cannon")
static func minefield(p: Player, m: float, _r: int, _t: Mob) -> void:
	for i in 6:
		var at := p.global_position + Combat.dir(p.facing + i * TAU / 6) * (3.4 if i % 2 else 2.2)
		at.y = Game.world.floor_at(at + Vector3.UP)
		Weave.cast("mine", at, 0, ["#ff5a3a", "#3b3f4a"], _o("minefield", m, {"knock": 7.0}), {"big": 1.0, "life": 12.0, "powder":1})
	Sfx.play("thud")
