class_name Player extends CharacterBody3D
## Movement, attacks, dodging, jumping, skills and gathering.
const RUN := 6.2
const SPRINT := 1.45
const JUMP := 8.6
const CRAWL := 0.36         ## share of a run
const LYING := -0.5        ## how far the crawling picture sits below standing height
const STEP := 0.45         ## ledges you walk straight up
const GRAVITY := 24.0
const LUNGS := 18.0        ## seconds of air
const FLOAT := 1.05        ## how deep your feet hang when you tread water

var doll: Doll
var flair := Flair.new()   ## what your stickers do
var facing := PI
var invuln := 0.0
var dead := 0.0
var spin := 0.0
var _skill_tail := ""
var _skill_age := 0.0
var cooldowns := {}      ## skill id -> Game.time when ready
var act := {}            ## what we're busy with: type, t, dur, hit, done, fire / node
var target: Node3D       ## what F would use
var _queue := []
var _combo := 0
var _last_attack := -9.0
var _roll_ready := 0.0
var _hurt := 0.0
var _push := Vector3.ZERO
var _dash := Vector3.ZERO
var _dash_t := 0.0
var _coyote := 0.0
var _landing := 0.0
var _last_step := -1
var _wheel_sign := 0.0 # Only Evasive Volley rotates the sprite.
var _wheel_heading := 0.0
var _aimed: Mob
var _squared := 0.0        ## keeps you turned toward your aim between attacks
var swimming := false
var sneaking := false      ## flat on the ground, crawling
var blocking := false      ## behind a shield
var ambush := -9.0         ## until this time, hits on anyone who hasn't noticed you land harder
var _running := false      ## sprint is toggled on
var _crawl := 0.0
var air := LUNGS
var _gasp := 0.0
var _stroke := 0.0
var surge := Vector3.ZERO  ## extra speed from a movement skill, until you land
var zip := 0.0             ## seconds of the cartwheel's speed boost left
var coil := 0.0            ## how long Leap has been charging
var tumble := false        ## roll when you next land
var wheel := 0.0           ## how much of a cartwheel is left, 1 to 0
var _air_used := false
var _line := MeshInstance3D.new()
var ails := {}             ## element -> {"left": seconds, "full": how long it was, "per": damage a second}
var boons := {}            ## what a synergy gave you -> Game.time when it ends
var shield := 0.0          ## damage it will soak up
var woven := 0.0           ## Game.time when the next synergy can go off
var _ache := 0.0

func _init() -> void:
	collision_layer = 4
	collision_mask = World.SOLID
	floor_max_angle = deg_to_rad(48)
	floor_snap_length = 0.35
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.34
	s.height = 1.5
	c.shape = s
	c.position.y = 0.75
	add_child(c)
	doll = Doll.new()
	add_child(doll)
	add_child(flair)
	flair.wear(Stickers.active())
	walk_pet.call_deferred()
	_line.mesh = ImmediateMesh.new()
	_line.top_level = true
	_line.material_override = Fx.flat(Color("#f4f0e6"))
	add_child(_line)

## Head under the surface.
func diving() -> bool: return swimming and global_position.y < WorldMap.WATER - 1.75

# Your hands are off the controls while the menu is open. With friends, the world keeps going behind it.
func _tap(what: String) -> bool: return not Game.menu_open and Input.is_action_just_pressed(what)
func _hold(what: String) -> bool: return not Game.menu_open and Input.is_action_pressed(what)

func busy() -> bool: return dead > 0 or (act and act.type != "gather")

## World angle of the held movement keys, or null.
## Brings along the companion you picked, or none.
var pet: Companion
func walk_pet() -> void:
	if is_instance_valid(pet): pet.queue_free()
	pet = null
	if Game.p.pet and Hero.count(Game.p.pet) and is_inside_tree():
		pet = Companion.new(self, Game.p.pet)
		get_parent().add_child(pet)

func wish() -> Variant:
	if Game.menu_open: return Friends.heading(self) if Friends.following else null
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if v.length() >= 0.2:
		if Friends.following: Friends.follow(Friends.following)
		return Game.cam_yaw + atan2(v.x, v.y)
	return Friends.heading(self) if Friends.following else null

## The way the camera, and so the mouse, is pointing. Attacks go this way however you're moving.
func look() -> float: return wrapf(Game.cam_yaw + PI, -PI, PI)

## Turns to what the mouse is on, snapping to an enemy close to that line.
func _aim(reach: float) -> Mob:
	_aimed = Combat.aim(global_position, look(), reach)
	facing = Combat.angle_to(global_position, _aimed.global_position) if _aimed else look()
	_squared = 0.45
	return _aimed

## What an attack right now would go for.
func mark() -> Mob:
	var w := Classes.weapon(Game.p, Hero.weapon_type())
	var reach: float = w.range * (1 + Game.stats.range / 100)
	return Combat.aim(global_position, look(), reach + 2 if w.kind == "melee" else reach)

func dash(speed: float, sec: float) -> void:
	_dash = Combat.dir(facing) * speed
	_dash_t = sec

# ---------- Actions ----------
# Keep the hit shapes in Classes.COMBOS. The trail name identifies the
# choreography, including the Rogue's circular fourth cut and final dash.
static func thief_move(job: String, step: int, heavy: bool) -> String:
	match job:
		"rogue": return "twin_cross" if heavy else ["right_fang","left_fang","twin_cross","whirl","fang_dash","twin_cross","fang_dash"][step]
		"ninja": return "star_cast" if heavy else ["moon_cut","moon_rise","moon_dash"][step]
		"stalker": return "ambush" if heavy else ["shade_rise","shade_cut","shade_dash"][step]
	return ""

static func pirate_move(job: String, step: int, heavy: bool) -> String:
	match job:
		"brawler": return "uppercut" if heavy else ["lead","cross","hook","backfist","rush_fist","hook","uppercut"][step]
		"gunslinger": return "broadside" if heavy else ["draw_right","draw_left","double_shot"][step]
		"bomber": return "keg_toss" if heavy else "lob"
	return ""

static func magic_move(job: String, heavy: bool, last: bool) -> String:
	match job:
		"blaze_mage": return "fire_surge" if heavy or last else "ember_cast"
		"blitz_mage": return "storm_cast" if heavy or last else "spark_cast"
		"cleric": return "sun_smite" if heavy else "sun_cast"
	return ""

static func ranger_move(job: String, count: int) -> String:
	match job:
		"bowman": return "triple_shot" if count == 3 else "snap_shot"
		"longbowman": return "full_draw"
		"crossbowman": return "bolt_shot"
	return ""

static func reload_frame(remaining: float, duration: float) -> int:
	return clampi(floori(8*(1.0-remaining/maxf(duration,.001))),0,7)

# Melee animation names travel through the existing swing message.
# A weapon swap can precede specialization. Grip always follows the equipped item.
static func grip_move(weapon: String, heavy: bool, last: bool, reverse: bool) -> String:
	match weapon:
		"spear": return fighter_move("spearman",heavy,last,reverse)
		"greatsword": return fighter_move("berserker",heavy,last,reverse)
	return ""

static func grip_skill(weapon: String, pose: Array) -> Array:
	if not pose or weapon not in ["spear","greatsword"]: return pose
	var anim: String=pose[0]
	if weapon=="spear" and anim in ["plunge","jab","jab_high","reap","lance"]: return pose
	if weapon=="greatsword" and anim in ["hew","backswing","maul","rupture","cleave"]: return pose
	var progress := float(pose[1])/maxi(1,Doll.PLAYER_ANIMS[anim][2]-1)
	var swing := anim in ["attack","maul","reap","cleave"]
	var next := ("reap" if swing else "lance") if weapon=="spear" else ("cleave" if swing else "rupture")
	return [next,roundi(progress*(Doll.PLAYER_ANIMS[next][2]-1))]

static func fighter_move(job: String, heavy: bool, last: bool, reverse: bool) -> String:
	match job:
		"spearman":
			if heavy: return "lance"
			if last: return "reap"
			return "jab_high" if reverse else "jab"
		"knight":
			if heavy: return "judgment"
			if last: return "sundering"
			return "riposte" if reverse else "guard_cut"
		"berserker":
			if heavy: return "rupture"
			if last: return "cleave"
			return "backswing" if reverse else "hew"
	return ""

# The spear carries through the target. Greatswords pause low after impact.
static func weapon_frame(move: String, elapsed: float, hit: float, duration: float) -> int:
	if move in ["snap_shot","triple_shot","full_draw","bolt_shot"]:
		if elapsed < hit:
			var draw := elapsed / maxf(hit,.001)
			# The crossbow starts cocked. The longbow holds at full extension.
			var ready := .35 if move == "bolt_shot" else (.68 if move == "full_draw" else .86)
			return mini(3,int(3*draw/ready))
		var recovery := (elapsed-hit)/maxf(duration-hit,.001)
		return mini(7,4+int(sqrt(recovery)*4.0)) if move != "bolt_shot" else mini(7,4+int(recovery*4.6))
	if move in ["lead","cross","hook","rush_fist","draw_right","draw_left","double_shot","broadside","ember_cast","spark_cast","storm_cast","sun_cast"]:
		# Keep the last windup frame until contact.
		if elapsed < hit:
			var lead := elapsed / maxf(hit,.001)
			return mini(2,int(lead*(4.0 if move == "spark_cast" else 3.1)))
		return mini(5,3+int(3.25*(elapsed-hit)/maxf(.001,duration-hit)))
	if move == "whirl":
		if elapsed < hit: return mini(3,int(4*elapsed/maxf(hit,.001)))
		return mini(7,4+int(4*(elapsed-hit)/maxf(.001,duration-hit)))
	if move in ["moon_cut","moon_rise","star_cast","ambush"] and elapsed < hit:
		var lead := elapsed / maxf(hit,.001)
		if lead < .16: return 0
		if lead < .34: return 1
		if lead < .81: return 2
		return 3
	if move not in ["reap","hew","backswing","cleave","rupture"]:
		return strike_frame(elapsed,hit,duration)
	if elapsed < hit:
		var t := elapsed / maxf(.001,hit)
		if move == "reap": return mini(5,int(t*6))
		# The second blow is already moving as the first one ends.
		if move == "backswing":
			if t < .08: return 0
			if t < .29: return 1
			if t < .51: return 2
			if t < .70: return 3
			if t < .86: return 4
			return 5
		if t < .16: return 0
		if t < .39: return 1
		if t < .64: return 2
		if t < .78: return 3
		if t < .90: return 4
		return 5
	var t := (elapsed-hit)/maxf(.001,duration-hit)
	if move == "reap": return mini(9,6+int(t*4.7))
	if move in ["hew","backswing"]:
		if t < .14: return 6
		if t < .40: return 7
		if t < .74: return 8
		return 9
	if t < .19: return 6
	if t < .52: return 7
	if t < .80: return 8
	return 9

static func strike_pose(move: String, frame: int, heavy: bool) -> Array:
	match move:
		"lead","cross","hook","backfist","rush_fist","uppercut": return [move,frame]
		"draw_right","draw_left","double_shot","broadside","lob","keg_toss": return [move,frame]
		"ember_cast","spark_cast","storm_cast","sun_cast","sun_smite","fire_surge": return [move,frame]
		"right_fang","moon_cut","shade_cut": return ["quick_cut",frame]
		"left_fang","moon_rise","shade_rise": return ["return_cut",frame]
		"twin_cross": return ["return_cut",[0,2,2,3,4,4,5,7][frame]]
		"whirl": return ["blade_turn",frame]
		"fang_dash","moon_dash","shade_dash": return ["low_lunge",frame]
		"ambush": return ["low_lunge",[0,1,2,2,4,5,5,7][frame]]
		"star_cast": return ["star_cast",frame]
		"riposte": return ["attack", [7,6,5,5,4,3,2,1][frame]]
		"snap_shot", "triple_shot", "full_draw", "bolt_shot": return [move,frame]
		"jab", "jab_high", "lance", "reap", "hew", "backswing", "cleave", "rupture": return [move, frame]
		"sundering": return ["heavy", [0,1,2,2,4,5,6,7][frame]]
	return ["heavy" if heavy else "attack", frame]

func attack(heavy: bool) -> void:
	var weapon := Hero.weapon_type(heavy)
	var w := Classes.weapon(Game.p, weapon, heavy)
	var aloft := not heavy and _aloft() < lofty().size()
	var steps := lofty() if aloft else Classes.combo(Game.p, weapon)
	if _needs_reload(): return
	var prey := quarry() if heavy else null
	_spring()
	_combo = (_combo + 1) % steps.size() if Game.time - _last_attack < 0.5 and not heavy else 0
	if aloft:
		_combo = _flown
		_flown += 1
	var last: bool = not heavy and _combo == steps.size() - 1
	var pace := 1.0
	if not heavy:
		w.merge(steps[_combo], true)
		w.mult *= w.get("x", 1.0)
		pace = w.get("pace", 1.0)
	var s := Game.stats
	var speed: float = (1 + s.atkSpeed / 100) * _tempo("quick") / pace
	var reach: float = w.range * (1 + s.range / 100)
	var melee: bool = w.kind == "melee"
	var hand := Hero.hand(heavy)
	var glow := Hero.elements(hand).keys().map(Gems.ink_name)
	var t := _aim(reach + 2 if melee else reach)
	if w.has("dash") and melee: dash(minf(w.dash, maxf(0.0, Combat.flat_dist(global_position, t.global_position) - 0.5 * t.girth() - 0.5) / 0.12) if t else w.dash, 0.12) # up to them, never past them
	elif melee and t and Combat.flat_dist(global_position, t.global_position) > 1.4: dash(9 if heavy else 6, 0.12)
	var opt := {"mult": w.mult * (1 + s.heavy / 100 if heavy else 1.0), "knock": float(w.knock), "stun": float(w.get("stun", 0.0)), "hand": hand}
	for k in ["element", "bleed"]: if w.has(k): opt[k] = w[k]
	if w.get("dive", false): return _dive(opt, t)
	if w.get("flip", false): _flip()
	if prey:
		var deep := Jobs.at("silencer")
		opt.mult *= deep[1] if prey.def.has("boss") else deep[0]
		opt.stun = 0.8
		Game.pop(prey.global_position + Vector3.UP * (2.7 * prey.girth() + prey.air), "Backstab", Color("#c89aff"), 1.25)
		Game.fx.thief("vanish", global_position, facing)
		var gap := Combat.flat_dist(global_position, prey.global_position) - 1.2
		if gap > 0: dash(gap / 0.12, 0.12)
		Sfx.play("shadow")
	var twin: Array = Jobs.at("double_trouble") if not heavy and Game.p.job == "crossbowman" else []
	var load := tip() if Game.p.job == "bomber" and not heavy else ""
	var weaves := heavy or last # synergies answer heavy attacks and the end of a combo
	var guns: bool = Game.p.job == "gunslinger"
	var side := 0.22 if _combo % 2 else -0.22
	var move := grip_move(weapon,heavy,last,_combo%2==1)
	if move=="": move = pirate_move(Game.p.job,_combo,heavy)
	if move == "": move = magic_move(Game.p.job,heavy,last)
	if move == "": move = thief_move(Game.p.job,_combo,heavy)
	if move == "":
		if not melee: move=ranger_move(Game.p.job,w.get("count",1))
		elif Game.p.job=="knight": move=fighter_move("knight",heavy,last,_combo%2==1)
	var trail: String = move if move else ("sword" if weapon == "scepter" else w.get("sheet", weapon))
	act = {"type": "heavy" if heavy else "attack", "move": move, "star": w.get("proj", "") == "star", "air": aloft and not w.get("flip", false), "t": 0.0, "dur": w.time / speed, "hit": w.hit / speed, "done": false, "fire": func():
		if weaves: Weave.trigger(self, hand)
		if melee:
			if glow: Game.fx.burst(global_position + Vector3.UP * 0.9 + Combat.dir(facing) * reach * 0.6, glow, 8, {"speed": 3.0, "up": 1.5, "size": 0.14, "life": 0.4, "spread": reach * 0.35, "grav": 2.0})
			Game.fx.swing(global_position + Vector3.UP * .85, facing, reach, w.arc, trail, heavy or last, _combo % 2 == 1)
			Combat.melee(global_position, facing, reach, w.arc, opt)
			if prey:
				Game.fx.thief("assassinate", global_position, facing)
				Sfx.play("crit")
			if w.has("boom"): _boom(w.boom, reach)
			Sfx.play("blade" if weapon in ["greatsword","spear"] else ("punch" if weapon=="gloves" else ("heavy" if heavy or last else "swing")))
			if move in ["cleave","rupture"]: Game.add_shake(.25 if heavy else .21)
			elif heavy or last: Game.add_shake(0.18)
			return
		if is_instance_valid(_aimed) and _aimed.alive(): facing = Combat.angle_to(global_position, _aimed.global_position)
		else: facing = look()
		if w.has("chain"): # a bolt that goes from one enemy to the next
			Weave.cast("chain", global_position, facing, ["#ffe14a", "#ffffff"], opt, {"target": _aimed, "hops": int(w.chain), "beat": 0.06})
			if not is_instance_valid(_aimed): Game.fx.bolt(global_position + Vector3.UP, global_position + Combat.dir(facing) * 8 + Vector3.UP, Color("#ffe14a"))
			Sfx.play("cinder")
			return
		var n: int = w.get("count", 1)
		var shot := {"speed": float(w.speed), "range": reach, "pierce": w.get("pierce", 0), "splash": float(w.get("splash", 0)), "scale": float(w.get("scale", 1)), "opt": opt}
		if Shot.MAGIC.has(Game.p.job):
			shot.style = Game.p.job
			if not glow: shot.tint = Shot.MAGIC[Game.p.job]
		if w.has("fuse"): shot.fuse = float(w.fuse)
		if load in ["napalm", "bugs"]:
			shot[load] = opt.mult * Jobs.at("demolitionist")[0]
			shot.tint = "#ff7a3a" if load == "napalm" else "#b9f27c"
		if w.get("lob", false): # an arc that comes down on the target
			var far := clampf(Combat.flat_dist(global_position, _aimed.global_position) if is_instance_valid(_aimed) else reach * 0.7, 2.0, minf(reach, 5.0) if load == "bugs" else reach)
			var air_time := 0.4 + far * 0.03
			shot.merge({"speed": far / air_time, "grav": 20.0, "rise": 10.0 * air_time - 0.95 / air_time, "range": far + 4.0}, true)
		if guns: # a kick you can feel
			JobSkills.muzzle(self, side)
			if move in ["double_shot","broadside"]: JobSkills.muzzle(self, -side)
			Game.add_shake(0.2 if heavy else 0.12)
		for i in n: Shot.fire(w.proj, global_position + Combat.dir(facing) * 0.5 + (Combat.dir(facing + PI / 2) * side if guns else Vector3.ZERO) + Vector3.UP * 0.95, facing + deg_to_rad((i - (n - 1) / 2.0) * w.get("spread", 0)), shot.merged({"tint": glow[i % glow.size()]} if glow else {}))
		if twin: # the same again, half a step to one side
			var beside := Combat.dir(facing + PI / 2) * 0.34
			Shot.fire(w.proj, global_position + Combat.dir(facing) * 0.5 + beside + Vector3.UP * 0.95, facing, shot.merged({"opt": opt.merged({"mult": opt.mult * twin[0], "light": true}, true)}, true).merged({"tint": glow[0]} if glow else {}))
		_spend(2 if heavy else 1)
		Sfx.play({"star": "shadow", "holy": "bless", "cluster": "swing", "bomb": "cannon","arrow":"bowshot","fire":"cinder"}.get(w.proj, w.proj))}
	_last_attack = Game.time + w.time * pace

# ---------- What a job's last passive adds ----------
var _flown := 0            ## how far into the combo in the air you are. Landing starts it over
## The combo you have off the ground, or none.
func lofty() -> Array: return Jobs.steps(Game.p, "air", Hero.weapon_type())
## The next step of it, or a number past the end while your feet are on something.
func _aloft() -> int: return _flown if not is_on_floor() and _coyote <= 0 and not swimming else 99

## Spear first, straight down onto your target or a few steps ahead. It hits when you land.
func _dive(opt: Dictionary, t: Mob) -> void:
	var drop := maxf(0.0, global_position.y - Game.world.floor_at(global_position))
	var sec := clampf(drop / 22.0, 0.12, 0.6)
	var far := clampf(Combat.flat_dist(global_position, t.global_position) - 0.9, 0.0, 9.0) if t else 3.5
	dash(far / sec, sec)
	velocity.y = -22.0
	invuln = maxf(invuln, sec)
	opt.knock = 6.0
	opt.stun = 0.5
	act = {"type": "dive", "t": 0.0, "dur": 1.5, "opt": opt}
	_last_attack = Game.time + 0.4
	Sfx.play("blade")
func _dive_lands() -> void:
	var opt: Dictionary = act.opt
	act = {"type": "landed", "t": 0.0, "dur": 0.26}
	_dash_t = 0.0
	Game.fx.fighter("landing", global_position, facing)
	Weave.trigger(self, "main")
	Weave.cast("nova", global_position, facing, ["#8fe8d0", "#fff2b0"], opt, {"big": 3.0 / 3.6})
	Game.add_shake(0.25)

## Head over heels the way you're moving, or backward if you aren't.
func _flip() -> void:
	var w: Variant = wish()
	var way: float = facing + PI if w == null else w
	var turn := angle_difference(facing, way)
	var aside := absf(turn) > PI / 4 and absf(turn) < PI * 3 / 4
	_wheel_sign = signf(-turn) if aside else flip_sign(facing - Game.cam_yaw, absf(turn) > PI / 2)
	wheel = 1.0
	velocity.y = 6.2
	shove(way, 17)
	invuln = maxf(invuln, 0.3)
	Sfx.play("jump")

## The heavy hits at the end of a longer combo.
func _boom(ink: String, reach: float) -> void:
	var at := global_position + Combat.dir(facing) * reach * 0.6
	Game.fx.ring(at, 1.9, Color(ink), 0.3)
	Game.fx.burst(at + Vector3.UP * 0.9, [ink, "#ffffff"], 26, {"speed": 6.5, "up": 4.0, "size": 0.17, "life": 0.45})
	if Game.p.job == "brawler": Game.fx.pirate("knockout", global_position + Vector3.UP * 0.95, facing)
	Game.add_shake(0.3)

## Whoever a hidden Stalker could backstab right now.
func quarry() -> Mob:
	if Game.p.job != "stalker" or not (hidden() or unseen()) or Jobs.at("silencer").is_empty() or dead > 0 or swimming: return null
	var m := Combat.aim(global_position, look(), 4.4)
	return m if m and m.unaware() and Combat.flat_dist(global_position, m.global_position) < 3.2 + 0.4 * m.girth() else null

## What Z has ready: an element for arrows and bullets, a kind of bomb for the Bomber, or "".
func tip() -> String:
	var all := tips()
	return all[posmod(Game.p.tip, all.size())] if all else ""
func tips() -> Array:
	var id := Jobs.knack(Game.p, "tips")
	return Jobs.SKILLS[id].tips if id else []
## The element on everything you shoot, or "".
func coat() -> String: return tip() if Game.p.job in ["longbowman", "gunslinger"] else ""
func _next_tip() -> void:
	var all := tips()
	if all.is_empty(): return
	Game.p.tip = posmod(Game.p.tip + 1, all.size())
	tipped = Game.time
	Sfx.play("click")
var tipped := -9.0         ## when it last changed
var hold := ""             ## the key that set off the last skill, for the ones you hold

## How far through its combo the next light attack is, for the HUD: [steps landed, steps in all].
func combo_now() -> Array:
	if _aloft() <= lofty().size() and lofty(): return [_flown, lofty().size()]
	var n := Classes.combo(Game.p, Hero.weapon_type()).size()
	return [_combo + 1 if Game.time - _last_attack < 0.5 else 0, n]

# ---------- Reloading ----------
var clip := 0             ## bolts left
var loading := 0.0        ## seconds of reloading left
func clip_size() -> int: return Jobs.ALL[Game.p.job].get("clip", 0) if Game.p.job else 0
func reload_time() -> float: return Jobs.ALL[Game.p.job].get("reload", 1.0) / (1.0 + Game.stats.reload / 100.0)
func reload(at_once := false) -> void:
	if at_once:
		clip = clip_size()
		loading = 0.0
	elif loading <= 0 and clip < clip_size():
		loading = reload_time()
		Sfx.play("click")
func _needs_reload() -> bool:
	if not clip_size(): return false
	if clip <= 0: reload()
	return loading > 0
func _spend(n: int) -> void:
	if clip_size(): clip = maxi(0, clip - n)
	if clip_size() and clip == 0: reload()
func _load(delta: float) -> void:
	if not clip_size(): return
	if loading > 0:
		loading -= delta
		if loading <= 0:
			clip = clip_size()
			Sfx.play("equip")
	elif clip < clip_size() and not act and Game.time - _last_attack > 1.0: reload() # tops up when you pause

# ---------- Boons ----------
var hawk: Hawk
## A temporary boost from Jobs.BOONS.
func grant(boon: String, sec: float) -> void:
	boons[boon] = maxf(boons.get(boon, 0.0), Game.time + sec)
	boon_lasts[boon] = sec
var boon_lasts := {}
func _tempo(what: String) -> float:
	var k := 1.0
	for b in boons: if boosted(b): k *= Jobs.BOONS[b].get(what, 1.0)
	return k
## Whether enemies have to work to notice you: crawling, or wrapped in mist.
func hidden() -> bool: return sneaking or boosted("mist")
func unseen() -> bool: return boosted("smoke")
## Share of the usual distance at which they notice you.
func hush() -> float: return 1.0 - Game.stats.get("quiet", 0.0) / 100.0

## Comes up out of a crawl to strike.
func _spring() -> void:
	if not hidden(): return
	sneaking = false
	ambush = Game.time + 1.2

func roll() -> void:
	if Game.time < _roll_ready or dead > 0: return
	sneaking = false
	var w: Variant = wish()
	if w != null: facing = w
	act = {"type": "roll", "t": 0.0, "dur": 0.44}
	invuln = maxf(invuln, 0.34)
	_roll_ready = Game.time + 0.44 + 0.35 / (1 + Game.stats.rollCd / 50)
	_queue = []
	Sfx.play("roll")
	Game.fx.burst(global_position, ["#d8c8a8"], 6, {"speed": 2.0, "up": 1.5})

func cast(i: int) -> void:
	hold = "skill_%d" % (i % Hero.KEYS + 1)
	var id := Hero.bound(i)
	if id == "" or busy() or cooldowns.get(id, 0.0) > Game.time: return
	var s := Classes.face(id, Game.p.skills.get(id, 1))
	if Game.p.res < s.cost:
		Sfx.play("deny")
		Game.toast.emit("Not enough " + Classes.ALL[Game.p.cls].resource)
		return
	if s.type == "utility":
		Utility.use(id, self)
		return
	_spring()
	Game.p.res -= s.cost
	cooldowns[id] = Game.time + s.cd
	_aim(maxf(s.get("aim", 16), Classes.weapon(Game.p, Hero.weapon_type()).range if Game.p.job == "longbowman" else 16.0))
	var power := Classes.skill_power(id, Game.p.skills[id])
	act = {"type": "skill", "id": id, "t": 0.0, "dur": 0.46, "hit": 0.18, "done": false, "fire": func(): Skills.cast(id, self, power)}

## Starts working on something from Life.NODES: a tree, ore vein, fishing spot, bush or dig spot.
func gather(node: Node3D, kind: String) -> void:
	var spec: Dictionary = Life.NODES[kind]
	var skill: String = spec.skill
	facing = Combat.angle_to(global_position, node.global_position)
	act = {"type": "gather", "node": node, "skill": skill, "spec": spec, "t": 0.0, "dur": spec.time / Life.speed(Game.p.life[skill].lv, spec.need) / (1.0 + Devotion.perk("speed:" + skill) + Worship.perk("gather")), "beat": 0}

# ---------- Blocking ----------
const BLOCKS := 0.5        ## share of a hit that a raised shield takes
const PERFECT := 0.12      ## chance that it takes all of it
func blocks() -> float: return minf(0.9, BLOCKS + Game.stats.block / 100.0)
## A Fighter with a shield on has no heavy attack. Holding the button raises the shield instead.
func has_shield() -> bool:
	var o: Variant = Game.p.equip.get("off")
	return Game.p.cls == "fighter" and o and not Items.ALL[o.id].has("weapon")
func _brace() -> void:
	blocking = has_shield() and _hold("heavy_attack") and not act and not swimming and dead <= 0
	if not blocking: return
	sneaking = false
	facing = look()

const SIP := 2.0           ## seconds between potions on the keys. One wait for both kinds
var sipped := -9.0
func quick_use(ids: Array, stat: String) -> void:
	if Game.time - sipped < SIP: return
	if Game.p[stat] >= Game.stats[stat]:
		Sfx.play("deny")
		Game.toast.emit("Already at full health" if stat == "hp" else "Already full")
		return
	for b in Game.p.bag:
		if not ids.has(b.id): continue
		var before: float = Game.p[stat]
		if Hero.use_item(b):
			sipped = Game.time
			var c := "#7ee08a" if stat == "hp" else "#8fc7ff"
			Game.pop(global_position + Vector3.UP * 2, "+" + Stats.num(Game.p[stat]-before), Color(c))
			Game.fx.burst(global_position + Vector3.UP * 0.8, [c], 12, {"grav": -3.0, "speed": 1.4, "up": 2.0})
		return
	Sfx.play("deny")
	Game.toast.emit("No healing items" if stat == "hp" else "No tonics")

# These invulnerable moves have readable silhouettes throughout the dash.
func _blink() -> bool:
	return invuln > 0 and _hurt <= 0 and act.get("type") != "roll" and wheel <= 0 and _skill_tail != "assassinate" and doll.anim not in ["brace","plunge","lance"]

## Everything friends need to draw you right now. Ally.hear reads it.
func portrait() -> Array:
	var flags := int(doll.bashing) | int(swimming) << 1 | int(dead > 0) << 2 | int(act.get("type") == "roll") << 3 | int(_hurt > 0) << 4 | int(_blink()) << 5 | int(sneaking) << 6 | int(boosted("mist")) << 7 | int(boosted("smoke")) << 8
	return [global_position, _visual_heading(), velocity, doll.anim, doll.fixed, float(doll.rate), float(doll.flip), flags, WorldMap.id, float(Game.p.hp / Game.stats.hp), float(Game.p.res / Game.stats.res)]

## Returns true if the hit landed. `level` is the attacker's, if it's a monster.
func hurt(dmg: float, from: Vector3, level := 0, elem := "") -> bool:
	if invuln > 0 or dead > 0: return false
	if level: dmg *= Monsters.hurts(level)
	dmg *= _tempo("guards")
	if blocking:
		var clean := randf() < PERFECT
		Sfx.play("guard")
		Game.fx.burst(global_position + Vector3.UP * 0.9 + Combat.dir(facing) * 0.5, ["#fff6cf", "#ffd98a", "#cfe6ff"], 22 if clean else 9, {"speed": 4.5, "up": 2.5, "size": 0.13, "life": 0.35})
		if clean:
			invuln = 0.5
			Game.pop(global_position + Vector3.UP * 2.3, "Perfect block!", Color("#ffe25a"), 1.2)
			return false
		dmg *= 1.0 - blocks()
		Game.pop(global_position + Vector3.UP * 2.5, "Blocked", Color("#b9c4cc"), 0.85)
	dmg *= 60 / (60 + Game.stats.def * (0.8 if ails.has("earth") else 1.0) * 2)
	var part := 0.0 # the element's share, less what your gems keep out
	if elem:
		part = dmg * Monsters.ELEMENTAL * lets_in(elem)
		dmg = dmg * (1.0 - Monsters.ELEMENTAL) + part
	var n := maxi(1, roundi(dmg))
	if shield > 0:
		var soaked := mini(n, ceili(shield))
		shield = maxf(0.0, shield - soaked)
		n -= soaked
		Game.pop(global_position + Vector3.UP * 2.4, "Shielded %d" % soaked, Color("#ffe08a"), 0.85)
	Game.p.hp -= n
	invuln = 0.5
	_hurt = 0.22
	sneaking = false
	_push = Combat.dir(Combat.angle_to(from, global_position)) * (2 if blocking else 6)
	if elem:
		var other: String = {"water": "poison", "poison": "water"}.get(elem, "")
		if level >= ACID_FROM and other and ails.has(other): _acid(n, from)
		else: afflict(elem, part, from)
	if act and act.type == "gather": act = {}
	Game.add_shake(0.35)
	Sfx.play("hurt")
	Game.pop(global_position + Vector3.UP * 2, str(n) + ("\n%s%s" % [Gems.ink_name(elem), Gems.ELEMENTS[elem].ail] if ails.has(elem) else ""), Color("#ff6a5e"), 1.15)
	Game.fx.burst(global_position + Vector3.UP * 0.9, ["#ff6a5e"], 8)
	Game.player_hurt.emit()
	if Game.p.hp <= 0:
		var mercy := Devotion.spare()
		if mercy > 0:
			Game.p.hp = Game.stats.hp * mercy
			invuln = 2.5
			ails = {}
			Sfx.play("rank")
			Game.banner.emit("Guardian Spirit", "You survived a killing blow. The blessing has ended", Color("#ffe9a8"))
			Game.fx.burst(global_position + Vector3.UP, ["#ffe9a8", "#ffffff"], 50, {"speed": 6.0, "up": 5.0, "size": 0.18, "life": 0.9})
			return true
		Game.p.hp = 0.0
		dead = 0.001
		ails = {}
		act = {}
		Sfx.play("die")
		var lost := Hero.fall()
		Game.player_died.emit(lost[0], lost[1])
		if Game.delve: Game.delve.touch("fall")
		Game.after(2.8, respawn)
	return true

## The share of an element that gets past your gems and blessings.
func lets_in(e: String) -> float: return Gems.through(Game.wards.get(e, 0.0)) * Devotion.through(e)

## Deep-forest monsters work water and poison together. Being caught by one while the other is still on you sets both off at once.
const ACID_FROM := 20
const ACID := 0.45 ## of the blow again
func _acid(n: int, from: Vector3) -> void:
	ails.erase("water")
	ails.erase("poison")
	var more := maxi(1, roundi(n * ACID * (lets_in("water") + lets_in("poison")) / 2))
	Game.p.hp -= mini(more, maxi(0, int(Game.p.hp) - 1)) # it hurts, but it's the blow that kills you
	Game.pop(global_position + Vector3.UP * 2.7, "Acid Tide! %d" % more, Color("#a8ff6a"), 1.3)
	Game.fx.jade("splash", global_position, 0.0, 2.2, 0.6, "poison")
	Game.fx.burst(global_position + Vector3.UP, ["#8fe04a", "#5fb8ff", "#ffffff"], 22, {"speed": 4.0, "up": 5.0, "size": 0.15})
	Sfx.play("splash")
	_push = Combat.dir(Combat.angle_to(from, global_position)) * 10

## Health back, from anything but time. Curses halve it.
func mend(n: float) -> void:
	if n > 0 and dead <= 0: Game.p.hp = minf(Game.stats.hp, Game.p.hp + n * (0.5 if ails.has("dark") else 1.0))
func boosted(boon: String) -> bool: return boons.get(boon, 0.0) > Game.time
## What a synergy or a monster's judgment does to your damage.
func zeal() -> float: return _tempo("hurts") * (0.85 if ails.has("holy") else 1.0)

const LASTS := {"ice": 2.5, "poison": 6.0, "fire": 4.0, "dragon": 4.0, "water": 4.0, "earth": 5.0, "dark": 5.0, "holy": 5.0, "air": 0.6, "lightning": 0.6}
const ACHES := {"poison": 0.08, "fire": 0.1, "dragon": 0.1} ## share of the element's damage, every second
## An element takes hold of you. Resistance shortens it as well as weakening it.
func afflict(e: String, d: float, from: Vector3) -> void:
	var k := lets_in(e)
	if e == "lightning": Game.p.res = maxf(0.0, Game.p.res - Game.stats.res * 0.08 * k)
	if e == "air": shove(Combat.angle_to(from, global_position), 16 * k)
	var left: float = LASTS[e] * k
	if left > 0.5: ails[e] = {"left": left, "full": left, "per": maxf(ACHES.get(e, 0.0) * d, ails.get(e, {}).get("per", 0.0))}

## Counts ailments down. They hurt, but they never finish you off.
func _suffer(delta: float) -> void:
	if ails.is_empty(): return
	_ache += delta
	var sum := 0.0
	var worst := ""
	for e in ails.keys():
		ails[e].left -= delta
		var per: float = ails[e].per * (2.0 if e == "dragon" and _running else 1.0)
		if per > 0 and (worst == "" or per > ails.get(worst, {}).get("per", 0.0)): worst = e
		sum += per
	if _ache >= 1.0:
		_ache = 0.0
		var n := mini(roundi(sum), int(Game.p.hp) - 1)
		if n > 0:
			Game.p.hp -= n
			Game.pop(global_position + Vector3.UP * 1.9, str(n), Gems.ink(worst), 0.8)
	for e in ails.keys(): if ails[e].left <= 0: ails.erase(e)

## Thrown back by a gust.
func shove(a: float, force: float) -> void: _push = Combat.dir(a) * force

func respawn() -> void:
	var stone := WorldMap.find_stone(Game.p.way)
	if Net.on() and stone.map != WorldMap.id and not Game.delve: # friends stick together, so wake up on this map
		stone = WorldMap.STONES[0].duplicate()
		stone.map = WorldMap.id
	if Game.delve: global_position = Game.delve.wake()
	elif stone.map == WorldMap.id: global_position = Vector3(stone.x, WorldMap.height(stone.x, stone.z + 1.8) + 0.1, stone.z + 1.8)
	else: Game.travel.emit(stone.map, Vector2(stone.x, stone.z + 1.8), 0.0)
	revive()
	for m in Game.mobs: if m.foe == self or not Net.on(): m.calm()
	Game.player_respawned.emit()

## Back to safe ground after three seconds: the last fire or the door in a dungeon, and the nearest waystone anywhere else.
var _freeing := false
func unstick() -> void:
	if _freeing or dead > 0: return
	_freeing = true
	Game.toast.emit("Back to safe ground in 3 seconds")
	await get_tree().create_timer(3.0, false).timeout
	_freeing = false
	if dead > 0 or not Game.playing or Net.main.crossing: return
	Game.fx.burst(global_position + Vector3.UP, ["#e2c4ff", "#ffffff"], 24, {"grav": -3.0, "speed": 1.4, "up": 3.0})
	global_position = haven()
	velocity = Vector3.ZERO
	_push = Vector3.ZERO
	surge = Vector3.ZERO
	_dash_t = 0.0
	act = {}
	sneaking = false
	invuln = maxf(invuln, 1.5)
	reset_physics_interpolation()
	Net.main._focus = global_position.y
	Game.fx.burst(global_position + Vector3.UP, ["#e2c4ff", "#ffffff"], 24, {"grav": -3.0, "speed": 1.4, "up": 3.0})
	Sfx.play("portal")
func haven() -> Vector3:
	if Game.delve: return Game.delve.wake()
	var best := WorldMap.START
	var far := 1e9
	for s in WorldMap.STONES:
		var d := Vector2(s.x - global_position.x, s.z - global_position.z).length()
		if s.id in Game.p.stones and d < far:
			far = d
			best = Vector2(s.x, s.z + 1.8)
	return Vector3(best.x, WorldMap.height(best.x, best.y) + 0.1, best.y)

func revive() -> void:
	ails = {}
	shield = 0.0
	reload(true)
	sneaking = false
	swimming = false
	air = LUNGS
	dead = 0.0
	blocking = false
	invuln = 2.0
	velocity = Vector3.ZERO
	Game.p.hp = Game.stats.hp
	Game.p.res = Game.stats.res

# ---------- Every frame ----------
func _nearest() -> Node3D:
	var best: Node3D = null
	var bd := 1e9
	for t in Game.things:
		if not t.ready_to_use: continue
		var d := Combat.flat_dist(t.global_position, global_position)
		if d < t.reach and d < bd and absf(t.global_position.y - global_position.y) < 2.4:
			bd = d
			best = t
	if best == null: for a: Ally in Net.allies.values(): # things first, so a friend never stands between you and a lever
		var d := Combat.flat_dist(a.global_position, global_position)
		if a.here and a.dead <= 0 and d < a.reach and d < bd and absf(a.global_position.y - global_position.y) < 1.6:
			bd = d
			best = a
	return best

## Takes a seat and stays there until you move, jump or swing at something.
func sit(at: Vector3, face: float) -> void:
	if dead > 0 or swimming: return
	act = {"type": "sit", "t": 0.0, "dur": INF, "at": at}
	facing = face
	velocity = Vector3.ZERO
	sneaking = false
	global_position = at
	Sfx.play("land", -6)

## A hi-five or a hug. Both of you step in, and each computer moves its own.
func embrace(what: String, friend: Ally) -> void:
	if dead > 0 or swimming: return
	var hug := what == "hug"
	act = {"type": "emote", "what": what, "who": friend, "t": 0.0, "dur": 2.3 if hug else 1.35, "hit": 1.0 if hug else 0.72, "done": false, "fire": func():
		if not is_instance_valid(friend): return
		var mid := (global_position + friend.global_position) / 2 + Vector3.UP * (1.3 if hug else 1.75)
		Sfx.play("rank" if hug else "crit")
		if hug: Game.fx.burst(mid, ["#ff6a8a", "#ffb0c4", "#ffffff"], 18, {"grav": -2.5, "speed": 1.1, "up": 2.0, "life": 1.3, "size": 0.16})
		else:
			Game.fx.burst(mid, ["#ffe25a", "#ffffff", "#ffb14a"], 26, {"speed": 5.0, "up": 2.5, "life": 0.5, "size": 0.14})
			Game.pop(mid + Vector3.UP * 0.4, "Nice!", Color("#ffe25a"), 1.2)}
	sneaking = false

# Used in bag order. The HUD shows whichever comes first.
static var HEALS := _restores("hp")
static var TONICS := _restores("res")
static func _restores(what: String) -> Array: return Items.BASE.keys().filter(func(k): return Items.BASE[k].get("use", {}).has(what))

func _read_input() -> void:
	if Engine.get_physics_frames() % 6 == 0: Game.world.grove.stir(global_position)
	target = _nearest() if act.get("type") not in ["emote", "sit"] else null
	if _tap("interact") and target and not busy() and act.get("node") != target: target.interact()
	if _tap("swap") and not busy(): Hero.swap()
	if swimming: # hands are full
		sneaking = false
		_queue = []
		surge = Vector3.ZERO
		tumble = false
		if _tap("heal"): quick_use(HEALS, "hp")
		return
	if _tap("roll"): roll()
	if Settings.at("crawl_toggle"):
		if _tap("sneak") and not busy(): sneaking = not sneaking
	else: sneaking = _hold("sneak") and not busy()
	if _tap("attack") and not (act.get("type") == "attack" and act.t < 0.05): _queue = ["attack", Game.time] # one click, one swing
	elif _tap("heavy_attack") and not has_shield(): _queue = ["heavy", Game.time]
	if _tap("hotbar"):
		Game.p.bar = (Game.p.bar + 1) % Hero.BARS
		_barred = Time.get_ticks_msec()
		Sfx.play("click")
	if _tap("tip"): _next_tip()
	for i in Hero.KEYS: if _tap("skill_%d" % (i + 1)): _queue = ["skill", Game.time, i + Hero.KEYS * Game.p.bar]
	if _tap("heal"): quick_use(HEALS, "hp")
	if _tap("tonic"): quick_use(TONICS, "res")
	if busy(): return
	if _queue and Game.time - _queue[1] < 0.35:
		var q := _queue
		_queue = []
		act = {}
		if q[0] == "skill": cast(q[2])
		else: attack(q[0] == "heavy")
	elif _hold("attack") and not (has_shield() and _hold("heavy_attack")): attack(false)

## Alt and Tab together leave the game. That shouldn't change your skills.
var _barred := -9999
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and Time.get_ticks_msec() - _barred < 1500 and Input.is_key_pressed(KEY_ALT):
		Game.p.bar = (Game.p.bar + 1) % Hero.BARS
		_barred = -9999

func _physics_process(delta: float) -> void: Net.speak("hero", global_position, _live.bind(delta))

func _live(delta: float) -> void:
	var s := Game.stats
	invuln -= delta
	_hurt -= delta
	_landing -= delta
	spin -= delta
	if _skill_tail:
		_skill_age += delta
		if dead > 0 or _skill_age >= JobSkills.lasts(_skill_tail): _skill_tail = ""
	Game.p.played += delta
	Hero.wear_off(delta)
	Devotion.tick(delta)
	if Engine.get_physics_frames() % 30 == 0: Hero.feel_auras()
	s = Game.stats
	_swim_check()
	if not swimming: velocity.y -= GRAVITY * delta
	if act.get("air", false): velocity.y = maxf(velocity.y, -1.2) # a combo in the air holds you up
	if dead > 0:
		_settle()
		doll.clear_marks()
		dead += delta
		velocity = Vector3(0, velocity.y, 0)
		move_and_slide()
		doll.play("hurt", 0)
		doll.flash(minf(0.6, dead * 0.3), Color("#2a1d2b"))
		doll.show_body(not Game.first_person())
		doll.tick(delta, facing, global_position.y)
		return
	Game.p.hp = minf(s.hp, Game.p.hp + s.hpRegen * delta)
	Game.p.res = minf(s.res, Game.p.res + s.resRegen * (0.5 if ails.has("water") else 1.0) * delta)
	_suffer(delta)
	if ails.is_empty() or Game.first_person(): doll.clear_marks()
	else: doll.show_marks(ails.keys(), delta)
	_read_input()
	_brace()
	var w: Variant = wish()
	if act and act.type == "gather" and (w != null or _tap("jump")): act = {}
	if act and act.type == "sit":
		global_position = act.at
		velocity = Vector3.ZERO
		if w != null or _tap("jump") or _tap("attack") or _tap("interact") and act.t > 0.3:
			global_position = act.get("stand",global_position)
			act = {}
		elif act.has("stand"):
			act.t += delta
			_animate(delta,false,s)
			return
	var speed: float = RUN * (1 + s.speed / 100)
	zip -= delta
	_squared -= delta
	if Game.first_person() and not act: facing = look()
	if zip > 0: speed *= Utility.ZIP
	if ails.has("ice"): speed *= 0.75
	speed *= _tempo("speed")
	_load(delta)
	if Game.p.job == "bowman" and not is_instance_valid(hawk):
		hawk = Hawk.new(self)
		Game.world.add_child(hawk)
	if coil > 0: speed *= 0.75
	if Settings.at("run_toggle"):
		if _tap("sprint"): _running = not _running
	else: _running = _hold("sprint")
	if _tap("sprint"): sneaking = false
	if sneaking: speed *= CRAWL
	elif blocking: speed *= 0.45
	elif _running and not act and not swimming: speed *= SPRINT
	var flat := Vector3.ZERO
	if act:
		act.t += delta
		match act.type:
			"roll": flat = Combat.dir(facing) * act.get("speed", 12.0) * (1 - act.t / act.dur * act.get("fade", 0.45))
			"gather": _work()
			"sit": pass
			"dive", "landed": speed *= 0.15
			"emote":
				if not act.done and act.t >= act.hit:
					act.done = true
					act.fire.call()
				if is_instance_valid(act.who):
					var gap := Combat.flat_dist(global_position, act.who.global_position)
					var to := Combat.angle_to(global_position, act.who.global_position)
					facing = rotate_toward(facing, to, delta * 12)
					if gap > Friends.EMOTES[act.what].gap and gap < 10: flat = Combat.dir(to) * clampf((gap - Friends.EMOTES[act.what].gap) * 4.0, 0.0, 5.0)
			_:
				if spin <= 0: speed *= (0.25 if act.type == "heavy" else 0.45) if not (Jobs.ALL.get(Game.p.job, {}).get("nimble", false) or (act.get("star", false) and Jobs.at("agile"))) else 0.85
				if not act.done and act.t >= act.hit:
					act.done = true
					act.fire.call()
		if act and act.type != "gather" and act.t >= act.dur: act = {}
	var wading := global_position.y < WorldMap.WATER and WorldMap.id != "homestead"
	if w != null and act.get("type") not in ["roll", "emote", "sit"]:
		flat = Combat.dir(w) * speed * (0.65 if wading else 1.0)
		if not act and not blocking and _squared <= 0 and not Game.first_person(): facing = rotate_toward(facing, w, delta * 14)
	if _dash_t > 0:
		_dash_t -= delta
		flat += _dash
	flat += _push + surge
	_push = _push.move_toward(Vector3.ZERO, delta * maxf(8, _push.length() * 9))
	if Game.world.weather and not swimming: flat += Game.world.weather.gust(global_position)
	if swimming: flat = _swim(delta, flat)
	else: air = minf(LUNGS, air + delta * 9)
	velocity.x = flat.x
	velocity.z = flat.z
	_coyote = 0.1 if is_on_floor() else _coyote - delta
	_jumping(delta)
	var falling := velocity.y
	var was := global_position
	move_and_slide()
	_climb(flat)
	_stay_in_the_world(was)
	if is_on_floor() and falling <= 0: _touch_down()
	if is_on_floor() and falling < -7:
		_landing = 0.085
		Sfx.play("land")
		Game.fx.burst(global_position, ["#d8c8a8"], 6, {"speed": 2.4, "up": 1.4})
	_animate(delta, w != null, s)

## Space: jump, charge a Leap, or use your class's skill in the air.
func _jumping(delta: float) -> void:
	var skill := Utility.known()
	var rolling: bool = act.get("type") == "roll"
	if coil > 0:
		if swimming or rolling or _coyote <= 0: coil = 0.0
		elif _hold("jump"):
			coil += delta
			if coil >= Utility.COIL and coil - delta < Utility.COIL: Utility.ready(self)
		else:
			if coil >= Utility.COIL: Utility.leap(self)
			else: _jump()
			coil = 0.0
	elif _tap("jump") and not swimming and not rolling:
		if _coyote > 0:
			if skill == "leap": coil = 0.001
			else: _jump()
		elif skill in Utility.AIR and not _air_used: _air_used = Utility.use(skill, self) and skill != "blink"

## What potions do to a takeoff speed. Height goes with its square.
static func leap_height(speed: float) -> float: return speed * sqrt(1.0 + Game.stats.get("jump", 0.0) / 100.0)

func _jump() -> void:
	velocity.y = leap_height(JUMP)
	sneaking = false
	_coyote = 0
	Sfx.play("jump")

func _touch_down() -> void:
	if surge and Game.p.cls=="fighter": Game.fx.movement("landing",global_position,facing,self)
	if act.get("type") == "dive": _dive_lands()
	var rolls := tumble
	_settle()
	if rolls: Utility.tumble(self)

func _settle() -> void:
	surge = Vector3.ZERO
	tumble = false
	coil = 0.0 if dead > 0 else coil
	_air_used = false
	_flown = 0

func _stay_in_the_world(was: Vector3) -> void:
	if House.in_cellar(was) and House.in_cellar(global_position): return
	var safe := WorldMap.keep_out(was, global_position)
	if safe != global_position:
		global_position = safe
		velocity.y = maxf(velocity.y, 0.0)

## Steps up onto low ledges, like a doorstep, without a jump.
func _climb(flat: Vector3) -> void:
	if not is_on_floor() or not is_on_wall() or flat.length() < 1: return
	var ahead := flat.normalized() * 0.2
	var t := global_transform
	if test_move(t, Vector3.UP * STEP): return
	t.origin.y += STEP
	if test_move(t, ahead): return
	t.origin += ahead
	var hit := KinematicCollision3D.new()
	if not test_move(t, Vector3.DOWN * STEP, hit) or hit.get_normal().y < 0.7: return
	global_position = t.origin + hit.get_travel()

func _swim_check() -> void:
	var at := global_position
	var deep := WorldMap.height(at.x, at.z) < WorldMap.WATER - FLOAT - 0.1
	if swimming and (not deep or at.y > WorldMap.WATER - 0.55):
		swimming = false
	elif not swimming and deep and at.y < WorldMap.WATER - 0.8:
		swimming = true
		_stroke = 0.0
		wheel = 0.0
		if act.get("type") != "gather": act = {}
		velocity.y *= 0.35
		Sfx.play("splash")
		Game.fx.burst(Vector3(at.x, WorldMap.WATER, at.z), ["#bfe6f0", "#ffffff"], 16, {"speed": 3.0, "up": 4.0})

## Space swims up, C swims down. Returns the sideways speed.
func _swim(delta: float, flat: Vector3) -> Vector3:
	var top := WorldMap.WATER - FLOAT
	var to_top := top - global_position.y
	var want := 0.0
	if _hold("sneak") or _hold("roll"): want = -4.2
	elif _hold("jump"): want = 4.4 if to_top > 0.15 else 0.0
	elif to_top < 0.9: want = clampf(to_top * 3.0, -1.5, 1.5)
	else: want = 0.45 # you drift up slowly
	velocity.y = lerpf(velocity.y, want, minf(1, delta * 6))
	if _tap("jump") and to_top < 0.3: # hop out at the edge
		velocity.y = 6.2
		Sfx.play("splash")
	if diving():
		air -= delta / (1.0 + Devotion.perk("lungs"))
		if randf() < delta * 5: Game.fx.burst(global_position + Vector3.UP * 1.5, ["#c8f4ff"], 1, {"grav": -7.0, "speed": 0.3, "up": 0.5, "life": 0.9, "size": 0.1})
		if air <= 0:
			_gasp -= delta
			if _gasp <= 0:
				_gasp = 1.0
				invuln = 0.0
				hurt(Game.stats.hp * 0.14 * (60 + Game.stats.def * 2) / 60, global_position + Vector3.FORWARD) # ignores armor
				_push = Vector3.ZERO
	else: air = minf(LUNGS, air + delta * 9)
	return flat * 0.68 * (1.0 + Devotion.perk("swim"))

## One beat of tool work: strike in time with the animation, and finish when the bar fills.
func _work() -> void:
	var l: Dictionary = Life.ALL[act.skill]
	var n: Node3D = act.node
	if not is_instance_valid(n) or not n.ready_to_use:
		act = {}
		return
	var beat := int(act.t / 0.6 + 0.45) if act.skill != "fishing" else int(act.t / 0.9 + 0.5)
	if beat > act.beat:
		act.beat = beat
		Sfx.play(l.sfx)
		Game.fx.burst(n.global_position + Vector3.UP * (0.9 if act.skill in ["lumberjacking", "mining"] else 0.25), act.spec.chips, 6, {"speed": 2.5})
		n.nudge()
	if act.t >= act.dur:
		act = {}
		n.finish()

# Use the actual damage or gathering beat as the boundary between windup and
# follow-through. A faster weapon scales both phases without moving the hit.
static func strike_frame(elapsed: float, hit: float, duration: float) -> int:
	if elapsed < hit:
		var lead := elapsed / maxf(hit, 0.001)
		if lead < 0.22: return 0
		if lead < 0.51: return 1
		if lead < 0.79: return 2
		return 3
	var recovery := (elapsed - hit) / maxf(duration - hit, 0.001)
	if recovery < 0.26: return 4
	if recovery < 0.45: return 5
	if recovery < 0.72: return 6
	return 7

static func gather_frame(anim: String, elapsed: float) -> int:
	if anim != "fish": return strike_frame(fmod(elapsed, 0.6) / 0.6, 0.55, 1.0)
	if elapsed < 0.5: return mini(4, int(elapsed * 10))
	return [5, 6, 7, 6][int((elapsed - 0.5) / 0.225) % 4]

static func water_pose(speed: float, vertical: float, submerged: bool) -> String:
	if vertical < -1.6: return "dive"
	if vertical > 1.6: return "rise"
	if submerged: return "glide"
	return "swim" if speed > .55 else "tread"

func _water_motion(delta: float) -> void:
	var travel := get_real_velocity()
	var speed := Vector2(travel.x, travel.z).length()
	var pose := water_pose(speed, travel.y, diving())
	var pace := 1.0
	if pose == "swim" or pose == "glide":
		pace = clampf(speed / (RUN * .68), .48, 1.5)
	# Keep the same stroke phase across the waterline and send the exact frame to allies.
	var last := floori(_stroke)
	_stroke = fposmod(_stroke + delta * Doll.PLAYER_ANIMS[pose][3] * pace, 8.0)
	var frame := floori(_stroke)
	doll.play(pose, frame)
	if pose == "swim" and frame != last and frame in [1, 5]:
		var hand := Combat.dir(facing + (PI/2 if frame == 1 else -PI/2))
		var splash := global_position + hand * .42 + Combat.dir(facing) * .5
		splash.y = WorldMap.WATER + .04
		Game.fx.burst(splash, ["#bfe6f0", "#edffff"], 3, {"speed": .65, "up": 1.6, "life": .28, "size": .065})

static func flip_sign(view_angle: float, backward: bool) -> float:
	var side := 1.0 if sin(view_angle) >= 0 else -1.0
	return -side if backward else side

func _visual_heading() -> float:
	return _wheel_heading if doll.anim=="cartwheel" else facing

func _animate(delta: float, moving: bool, s: Dictionary) -> void:
	_line.visible = false
	# The aerial is baked into the layered poses. Volley has its own backflip.
	wheel = maxf(0, wheel - delta / 0.5)
	doll.flip = wheel * TAU * _wheel_sign
	var pace := Doll.stride(get_real_velocity(), RUN, facing) if moving and is_on_floor() else 0.0
	# Recovery and repeated strikes are cosmetic. New inputs take priority.
	if act or swimming or _hurt > 0: _skill_tail = ""
	if act.get("type") == "skill" and act.done and JobSkills.SKILL_TIMES.has(act.id):
		_skill_tail = act.id
		_skill_age = act.t-act.hit
	var skill: String = act.id if act.get("type") == "skill" else _skill_tail
	var special := JobSkills.skill_pose(skill,act.t-act.hit if act else _skill_age) if skill else []
	var weapon := Hero.weapon_type()
	var both := weapon in ["spear","greatsword"]
	if both: special=grip_skill(weapon,special)
	doll.bashing = not both and (skill in ["shield_bash","shield_wall","shield_charge","bulwark_slam"] or blocking)
	doll.position.y = 0.0
	if special:
		doll.play(special[0],special[1])
	elif act:
		var k: float = act.t / act.dur
		match act.type:
			"roll": doll.play("roll", mini(7, int(k * 8)))
			"dive": doll.play("plunge", 2 + mini(5, int(act.t * 22)))
			"landed": doll.play("plunge", 8 if k < 0.6 else 9)
			"gather":
				var a: String = Life.ALL[act.skill].anim
				var frame := gather_frame(a, act.t)
				doll.play(a, frame)
				if a == "fish" and act.t >= 0.4: _draw_line(act.node.global_position, frame)
			"sit": doll.play("jump", 3) # knees bent, which is most of sitting
			"emote": # the swimmer's sheet, because everyone's hands are free in it
				if act.what == "hug": doll.play("rise", 4 if act.t < 0.35 else (3 if act.t < 0.85 else 6))
				else: doll.play("rise", 4 if act.t < 0.25 else (1 if absf(act.t - act.hit) > 0.14 else 2))
			"skill":
				if doll.bashing: doll.play("run", mini(9, int(k*10)))
				elif both:
					var attack_pose := grip_skill(weapon,["heavy",strike_frame(act.t,act.hit,act.dur)])
					doll.play(attack_pose[0],attack_pose[1])
				else: doll.play("heavy", strike_frame(act.t, act.hit, act.dur))
			_:
				var move: String = act.get("move","")
				var pose := strike_pose(move,weapon_frame(move,act.t,act.hit,act.dur),act.type != "attack")
				doll.play(pose[0],pose[1])
	elif blocking: doll.play("brace", 2)
	elif _hurt > 0: doll.play("hurt", 0 if _hurt > 0.12 else 1)
	elif swimming: _water_motion(delta)
	elif sneaking and is_on_floor():
		_crawl = fposmod(_crawl + delta * 8.0 * (Doll.stride(get_real_velocity(), RUN * CRAWL, facing) if moving else 0.0), 8.0)
		doll.play("glide", floori(_crawl))
		doll.position.y = LYING
	elif coil > 0.1: doll.play("jump", 3) # crouched and ready
	elif wheel > 0 and _wheel_sign==0:
		doll.play("cartwheel",mini(15,int((1.0-wheel)*16)))
	elif wheel > 0: doll.play("jump", 1)
	elif not is_on_floor() and (_coyote <= 0 or velocity.y > 1):
		doll.play("jump", 0 if velocity.y > 3.0 else (1 if velocity.y > -2.0 else 2))
	elif _landing > 0: doll.play("jump", 3)
	elif loading > 0 and Game.p.job == "crossbowman" and not moving:
		doll.play("span_crossbow",reload_frame(loading,reload_time()))
	elif pace != 0.0:
		doll.play("run", -1, pace)
		var half_cycle := Doll.cycle_frame(doll.t + delta * pace, Doll.PLAYER_ANIMS.run[3], 10) / 5
		if _last_step != half_cycle:
			_last_step = half_cycle
			Game.fx.burst(global_position, ["#bfe6f0" if global_position.y < WorldMap.WATER else "#d8c8a8"], 2, {"speed": 1.0, "up": 1.4, "size": 0.1, "life": 0.3})
	else: doll.play("idle")
	if doll.anim != "run": _last_step = -1
	if (zip > 0 and moving) or surge: Utility.streak(self, delta)
	if spin > 0:
		facing += delta * 24
		if not special:
			if weapon=="spear": doll.play("reap",floori((2.0-spin)*10/JobSkills.RAMPAGE_GAP)%10)
			elif weapon=="greatsword" and not act:
				doll.play("maul",floori((2.0-spin)*8/JobSkills.RAMPAGE_GAP)%8)
			elif not both: doll.play("attack", 4)
	doll.flash(0.65 if _hurt > 0 else 0.0)
	doll.show_body(not Game.first_person() and not (_blink() and int(Game.time * 18) % 2))
	doll.tick(delta, _visual_heading(), global_position.y if is_on_floor() else Game.world.floor_at(global_position))

func _draw_line(to: Vector3, frame: int) -> void:
	var m: ImmediateMesh = _line.mesh
	# Rod tips in local space for the follow-through and three waiting poses.
	var tips := [Vector3(-0.206, 1.331, 1.359), Vector3(-0.302, 1.490, 1.341), Vector3(-0.287, 1.392, 1.345), Vector3(-0.280, 1.337, 1.346)]
	var a: Vector3 = global_position + tips[frame - 4].rotated(Vector3.UP, facing)
	var b := Vector3(to.x, WorldMap.WATER + 0.05, to.z)
	m.clear_surfaces()
	m.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for i in 9:
		var k := i / 8.0
		m.surface_add_vertex(a.lerp(b, k) + Vector3.DOWN * sin(k * PI) * 0.35)
	m.surface_end()
	_line.global_transform = Transform3D.IDENTITY
	_line.visible = true
