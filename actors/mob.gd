class_name Mob extends CharacterBody3D
## A monster. All numbers come from Monsters.ALL.
var id: String
var form: String          ## whose moves it uses: its own, unless it says "as"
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
var _burst := 0.0        ## seconds of pursuit sprint left
var _winded := 0.0       ## seconds until it can sprint again
var air := 0.0           ## how far off the ground it is drawn
var grow := 1.0          ## size, after a boss drinks
var power := 1.0
var haste := 1.0
var _grow_to := 1.0
var _turned := false     ## the half-health trick has been used
var _fars := 0
var _casts := 0
var _again := 0          ## strikes left in a combo
var _spry := 0.0         ## seconds until it can dodge again
var _flip := 0.0
var _pulse := 0.0
var _wake_at := Vector3.INF
var ails := {}           ## element -> {"left": seconds, "per": damage a second, "n": how many times over}. "expose" is one too
var _mask := 0           ## the same for a mirrored one, a bit each
var _ache := 0.0
var _aegis: Fx.Sandband
var _flank := 0.0
var warded := 0.0:
	set(value):
		warded=value
		if value>0 and not is_instance_valid(_aegis) and is_inside_tree():
			# Both the authoritative timer and the mirror flag pass through here.
			_aegis=Fx.Sandband.new("aegis",[])
			_aegis.source=self
			_aegis.impact(global_position,1.0)
		elif value<=0 and is_instance_valid(_aegis):
			_aegis.queue_free()
			_aegis=null
var spurred := 0.0       ## seconds of a tank's rally left. Moves and attacks faster
var _art := {}           ## the special move under way
var _rest := []          ## seconds until each of "arts" is ready again
var _next_art := 0.0
var _needle_turn := 0.0
var _mark := Vector3.ZERO ## where a leap or spell will land

var foe: Node3D          ## who it's after: you, or a friend
var nid := 0             ## its number, which is the same on every computer in the party
var _blamed: Node3D      ## whoever hit it last
var helpers := {}        ## the number of everyone who has hit it, for their bestiaries
var _think := 0.0
var mirrored := false    ## the host runs this one, and here it's only shown
var _flags := 0
var _heard := 0.0        ## seconds since the host last mentioned it
var _to := Vector3.ZERO
var _drift := Vector3.ZERO
static var _count := 0
var shade := {}           ## which color of its kind it is: see Monsters.SHADES
var superior := false    ## the rare kind: see Monsters.SUPERIOR
static var superior_rate := Monsters.SUPERIOR_RATE
var _singed := -9.0      ## when a trap last caught it
var noticing := 0.0      ## how sure it is that somebody is crawling nearby. At 1 it attacks
var _gone := 0.0         ## seconds since it lost track of you
var _senses: MeshInstance3D
var _drawn := 0.0

## Creates a monster and puts it in the world.
static func spawn(kind: String, where: Dictionary) -> Mob:
	var m := Mob.new(kind, where)
	_count = _count % 65000 + 1
	m.nid = _count
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	Game.world.add_child(m)
	m.place()
	m.reset_physics_interpolation()
	Game.mobs.append(m)
	return m

func _init(kind: String, where: Dictionary) -> void:
	id = kind
	zone = where
	def = Monsters.of(id) if not zone.has("node") else Monsters.risen(zone.node)
	form = def.get("as", id)
	left = def.get("layers", 1)
	collision_layer = 8
	collision_mask = World.SOLID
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
	if def.has("layers"): doll.stain(Color(def.color))

## Hasn't seen anybody yet.
func unaware() -> bool: return alive() and state in ["idle", "walk"]
## Hasn't had time to do anything about you. Rising out of a crawl to strike gives you away, but too late.
func off_guard() -> bool: return unaware() or Game.time - _alerted < 0.7
var _alerted := -9.0

# ---------- Sneaking ----------
const AHEAD := 0.66   ## share of its usual range at which it can spot someone crawling, in front of it
const BEHIND := 0.26  ## and to the sides and back
const GAZE := 1.05    ## half the width of "in front", in radians

## How far off it can spot a crawler standing at angle `a` from it.
func hearing(a: float) -> float:
	var r: float = minf(def.aggro, 14.0)
	return maxf(1.7, r * lerpf(AHEAD, BEHIND, smoothstep(GAZE - 0.12, GAZE + 0.12, absf(angle_difference(facing, a)))))

## Whoever it has just noticed, or null. Anyone upright is seen at once. A crawler has to stay inside the marked area for a moment.
func _look_about(delta: float) -> Node3D:
	var at := global_position
	var unsure := false
	for h in Net.heroes():
		if h.dead > 0 or absf(h.global_position.y - at.y) >= 3.5: continue
		var d := Combat.flat_dist(at, h.global_position)
		if h.unseen() or d >= def.aggro * h.hush(): continue
		if not h.hidden():
			if _sees(h): return h
			continue
		var r: float = hearing(Combat.angle_to(at, h.global_position)) * h.hush()
		if d < r and _sees(h):
			unsure = true
			noticing += delta * lerpf(2.4, 0.65, d / r)
			if noticing >= 1.0: return h
	if not unsure: noticing = maxf(0.0, noticing - delta * 0.45)
	return null

## Draws the area it's aware of on the ground, while you are crawling nearby.
func _show_senses(delta: float) -> void:
	var p := Game.player
	var on := p != null and p.hidden() and unaware() and visible and Combat.flat_dist(p.global_position, global_position) < 32 and absf(p.global_position.y - global_position.y) < 7
	if not on:
		if _senses: _senses.visible = false
		return
	if not _senses:
		_senses = MeshInstance3D.new()
		_senses.mesh = ArrayMesh.new()
		_senses.top_level = true
		_senses.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_senses.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_senses.material_override = Fx.flat(Color(1, 1, 1, 0.98), true)
		add_child(_senses)
	_senses.visible = true
	_drawn -= delta
	if _drawn > 0: return
	_drawn = 0.09
	var c := Color("#2fd8ff").lerp(Color("#ff3a2c"), clampf(noticing * 1.4, 0, 1))
	var at := global_position
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim: Array = []
	for i in 41:
		var a := i * TAU / 40
		var r := hearing(a) * p.hush()
		var row := []
		for k in [0.0, 0.5, 0.9, 0.98, 1.0]:
			var q = at + Combat.dir(a) * r * k
			var g := WorldMap.height(q.x, q.z)
			row.append(Vector3(q.x, (g if absf(g - at.y) < 4 else at.y) + 0.14, q.z))
		rim.append(row)
	for i in 40:
		for k in 4:
			var ink: Color = [Color(c.darkened(0.45), 0.3 + noticing * 0.2), Color(c.darkened(0.3), 0.42 + noticing * 0.2), c, Color(Kit.DARK, 0.9)][k]
			for v in [rim[i][k], rim[i][k + 1], rim[i + 1][k + 1], rim[i][k], rim[i + 1][k + 1], rim[i + 1][k]]:
				st.set_color(ink)
				st.add_vertex(v)
	_senses.mesh = st.commit()
	_senses.global_transform = Transform3D.IDENTITY

func alive() -> bool: return _dead <= 0 and hp > 0
## In a fight, as opposed to wandering about.
func fighting() -> bool: return alive() and not state in ["idle", "walk", "home"]
## These draw their attacks with Fx.jade, in the color of the element behind them.
const FOREST := ["jingwei", "wupo", "white_tiger", "azure_dragon", "vermilion_bird", "black_tortoise", "shuyao", "nine_tails", "dijiang", "tengshe", "jiangshi_bruiser", "jiangshi_archer", "jiangshi_caster", "aqua_centipede", "xiangliu", "xiangliu_head", "gonggong"]
## Boss moves that stand still and let something else do the traveling.
const CASTS := ["foxfire", "blizzard", "stormfall", "geysers", "greatshot"]
const WORMS := ["sand_worm", "scorchmaw"]
const SPITS := ["ripple", "furrow", "embers", "breath", "meteors"] ## what a worm puts its head out for
## Underground, where nothing can reach it.
func buried() -> bool:
	if mirrored: return _flags & 1 != 0
	return def.has("burrow") and stun <= 0 and not (_move in SPITS and state == "windup") and state in ["walk", "chase", "home", "windup"]
func hittable() -> bool: return alive() and not buried() and state != "spent" and not def.has("heads") and not (def.has("ceiling") and air > 2.6)
## Pretending to be scenery.
func dormant() -> bool:
	if mirrored: return _flags & 2 != 0
	return def.has("still") and alive() and state == "idle" and hp >= def.hp
## Damage before armor and the level gap, which depends on who gets hit.
func might() -> float: return def.atk * power * (0.85 if ailing("holy") else 1.0)
## The element behind what it's doing, or "".
func element() -> String: return shade.get("hits", Monsters.element(id, _move))
## How much of an element's damage it takes.
func takes(e: String) -> float: return Monsters.suits(shade if shade.has("weak") else Monsters.NATURE[id], e)
## Knocked off its feet for a moment. Only its picture leaves the ground.
var _toss := 0.0
var _tossed := 1.0
func toss(sec: float) -> void:
	if def.has("burrow"): return
	_toss = sec
	_tossed = sec
## How big it is right now, for reach and hit checks.
func girth() -> float: return def.size * grow
## Some foes flip clear of a hit. `a` is the direction the hit came along.
func evades(a: float) -> bool:
	if mirrored or not def.has("evade") or _spry > 0 or stun > 0 or not state in ["idle", "walk", "chase"] or randf() > def.evade: return false
	_spry = 2.4
	_flip = 0.42
	_push = Combat.dir(a + (0.9 if randf() < 0.5 else -0.9)) * 11
	if state != "chase": state = "chase"
	_seen = Game.time
	Sfx.play("roll")
	Game.pop(global_position + Vector3.UP * 2.1, "Dodged", Color("#ffe0a8"), 0.85)
	Game.fx.burst(global_position, ["#e8c88a"], 8, {"speed": 2.5, "up": 2.0})
	return true
## A raised shield blocks light hits from the front.
func guards(from_angle: float, knock: float) -> bool:
	return def.has("guard") and stun <= 0 and knock < 5 and state in ["idle", "walk", "chase"] and cos(facing - from_angle) < -0.2
func _sees(p: Node3D) -> bool:
	return Game.world.ray(global_position + Vector3.UP * 0.9, p.global_position + Vector3.UP * 0.9, World.LAND | World.PROPS).is_empty()

## Turns into, or back from, the Superior kind.
func dress(up: bool) -> void:
	superior = up
	def = Monsters.of(id, up) if not zone.has("node") else Monsters.risen(zone.node)
	if up and zone.has("elite"): # a named captain, tougher than any other of its kind
		def = def.duplicate()
		def.name = zone.elite
		def.hp = roundi(def.hp * ELITE)
	shade = Monsters.shade(id, nid) if not zone.has("node") else {}
	if shade.has("name"):
		def = def.duplicate()
		if not zone.has("elite"): def.name = ("Superior " if up else "") + shade.name
		if not up: def.color = shade.color
	doll.wear(Monsters.GILT if up else shade)
const ELITE := 1.5
## Kept from harm by idols that are still standing.
func shielded() -> bool:
	if not zone.has("idols") or not Game.delve: return false
	var delve := Game.delve
	return (not zone.has("once_it") or delve.did(zone.once_it)) and not zone.idols.all(delve.did)
func _scale() -> float: return (1.0 if def.has("frame") else float(def.size)) * (Monsters.SUPERIOR.size if superior else 1.0)

func place() -> void:
	dress(zone.has("elite") or (not zone.has("called") and not zone.has("node") and not zone.has("encore") and randf() < superior_rate))
	noticing = 0.0
	_gone = 0.0
	_alerted = -9.0
	var spot := Vector3(zone.x, WorldMap.height(zone.x, zone.z), zone.z)
	var fixed: bool = def.has("heads") or def.has("part")
	if fixed:
		collision_mask = 0
		if def.has("part"): spot.y = _rim() + 0.3
	for n in 0 if fixed else 12:
		var q: Variant = Game.world.free_spot(zone.x, zone.z, zone.r, 0.7)
		if q == null: continue
		spot = q
		if not Net.anyone_near(q, 10): break
	global_position = spot + Vector3.UP * 0.1
	_home = spot
	foe = null
	_blamed = null
	helpers = {}
	hp = def.hp
	left = def.get("layers", 1)
	facing = zone.get("face", randf() * TAU)
	state = "idle"
	stun = 0.0
	slow = 0.0
	_dead = 0.0
	_t = randf_range(0.5, 3)
	_push = Vector3.ZERO
	_called = 0
	_lost = 0.0
	_burst = 0.0
	_winded = 0.0
	_seen = -99.0
	_turned = false
	grow = 1.0
	_grow_to = 1.0
	power = 1.0
	haste = 1.0
	_again = 0
	warded = 0.0
	spurred = 0.0
	ails = {}
	_art = {}
	_rest = def.get("arts", []).map(func(q): return q.rest * randf_range(0.3, 0.8))
	_next_art = 2.0
	_flip = 0.0
	_move = ""
	air = def.get("fly", def.get("ceiling", 0.0))
	_ready_at = 0.0
	doll.flip = 0.0
	doll.size = _scale()
	velocity = Vector3.ZERO
	doll.scale = Vector3.ONE
	doll.dissolve(0.0)
	doll.flash(0)
	visible = true

## A friend got hit nearby.
func join() -> void:
	state = "chase"
	_seen = Game.time

func calm() -> void:
	if alive(): state = "home"

## Remembers who hit it, so it goes for them.
func blame(who: Node3D) -> void:
	_blamed = who
	helpers[who.peer if who is Ally else (multiplayer.get_unique_id() if Net.on() else 1)] = true

## Who to go for: whoever hit it last, for a while, and otherwise whoever is closest.
func _choose() -> Node3D:
	if Net.allies.is_empty(): return Game.player
	if is_instance_valid(_blamed) and Game.time - _seen < 5.0 and _blamed in Net.heroes() and _blamed.dead <= 0: return _blamed
	var near := Net.nearest(global_position)
	if near == null: return Net.nearest(global_position, false)
	# don't dither between two people standing side by side
	if is_instance_valid(foe) and foe in Net.heroes() and foe.dead <= 0 and Combat.flat_dist(global_position, foe.global_position) < Combat.flat_dist(global_position, near.global_position) + 3.0: return foe
	return near

func damage(n: int, a: float, knock: float, add_stun: float, add_slow: float, marks := {}) -> void:
	if state == "spent": return
	if mirrored:
		hp = maxf(1.0, hp - n / Net.toughness()) # a guess, until the host says
		_hurt = 0.16
		_alerted = -9.0
		Net.strike(self, n, a, knock, add_stun, add_slow, marks)
		return
	hp -= n / Net.toughness()
	afflict(marks)
	_alerted = -9.0
	_hurt = 0.16
	_seen = Game.time
	# mid-attack they brace, so light hits no longer shove them off target
	_push += Combat.dir(a) * knock * 1.8 * (1 - def.get("weight", 0.0)) * (0.25 if state in ["windup", "strike"] else 1.0)
	if def.has("boss"): add_stun *= 0.25
	if def.has("part"): # the other eight would notice
		for m in Game.mobs: if m.def.has("part") and m.unaware(): m.join()
		stun = maxf(stun, add_stun * 0.2)
		if hp <= 0: _die()
		return
	slow = maxf(slow, add_slow)
	if state == "drink": add_stun = 0.0
	if add_stun > 0:
		stun = maxf(stun, add_stun)
		state = "chase"
		air = def.get("fly", 0.0)
		_art = {}
		_move = ""
	if state == "windup" and knock >= 5 and not def.has("boss"): # heavy hits interrupt
		state = "chase"
		_art = {}
		_move = ""
		_cd = 0.6
	if state in ["idle", "walk", "home"]: state = "chase"
	for m in Game.mobs: # packs and teams help each other
		if m == self or not m.alive() or def.level <= 1 or not m.state in ["idle", "walk"]: continue
		var kin: bool = m.id == id or (def.has("team") and m.def.has("team"))
		if m.zone.get("room", "") != zone.get("room", ""): continue # walls muffle a fight
		if kin and Combat.flat_dist(m.global_position, global_position) < maxf(def.get("pack", 6), 14.0 if def.has("team") else 0.0): m.join()
	if hp <= 0: _die()

# ---------- Ailments ----------
static var AILS := Gems.order() + ["expose", "wound"]
const ACHING := {"poison": "", "fire": "", "dragon": "", "wound": "#ff2a4a"} ## the ones that keep hurting
## Cuts still open, up to 10. Only the computer that runs this monster knows the exact number.
func wounds() -> int: return (4 if ailing("wound") else 0) if mirrored else ails.get("wound", {}).get("n", 0)
func ailing(e: String) -> bool: return (_mask >> AILS.find(e)) & 1 != 0 if mirrored else ails.has(e)
func ail_mask() -> int:
	var out := 0
	for i in AILS.size(): if ails.has(AILS[i]): out |= 1 << i
	return out

func _mark_with(e: String, left: float, per := 0.0) -> Dictionary:
	var was: Dictionary = ails.get(e, {"left": 0.0, "per": 0.0, "n": 0})
	ails[e] = {"left": maxf(left, was.left), "per": maxf(per, was.per), "n": was.n + 1}
	return ails[e]
## What each element leaves behind. `marks` is element -> the damage it just did.
func afflict(marks: Dictionary) -> void:
	if marks.has("ripen"): # what was already there goes off, and this hit's own marks stay
		var all := 0.0
		for k in ["fire", "poison", "dragon"]:
			if not ails.has(k): continue
			all += _per(k) * ails[k].left
			ails.erase(k)
		if all >= 1:
			hp -= all / Net.toughness()
			Game.pop(global_position + Vector3.UP * (2.1 * girth() + air), "%d" % all, Gems.ink("poison"), 1.2)
	for e in marks:
		var d: float = marks[e]
		match e:
			"fire": _mark_with(e, 4.0, d * 0.2)
			"dragon": _mark_with(e, 4.0, d * 0.25)
			"poison":
				var q := _mark_with(e, 6.0, d * 0.12)
				q.n = mini(q.n, 5)
			"ice":
				slow = maxf(slow, 2.5)
				var q := _mark_with(e, 2.5)
				if q.n >= 4:
					q.n = 0
					stun = maxf(stun, 1.2 * (0.25 if def.has("boss") else 1.0))
					Game.fx.eruption(global_position, "frost", 1.3 * girth())
			"wound":
				var q := _mark_with(e, 6.0, d * 0.2)
				q.n = mini(q.n, 10)
			"air": _mark_with(e, 4.0)
			"lightning": _mark_with(e, 0.8)
			"water", "earth", "dark", "holy", "expose": _mark_with(e, 5.0)
			"spread":
				for m in Game.mobs:
					if m == self or not m.alive() or Combat.flat_dist(m.global_position, global_position) > 6: continue
					for k in ails:
						if m.ails.has(k) and m.ails[k].left >= ails[k].left: continue
						m.ails[k] = ails[k].duplicate()
					if m.unaware(): m.join()
func _per(e: String) -> float: return ails[e].per * (ails[e].n if e in ["poison", "wound"] else 1)

## Counts them down, and takes what burning, poison and bleeding cost once a second.
func _suffer(delta: float) -> void:
	if ails.is_empty(): return
	var moving := Vector2(velocity.x, velocity.z).length() > 1.0
	for e in ails: ails[e].left -= delta * (2.0 if e == "dragon" and moving else 1.0)
	_ache += delta
	if _ache >= 1.0:
		_ache = 0.0
		var lines := []
		var sum := 0
		for e in ACHING:
			if not ails.has(e): continue
			var n := maxi(1, roundi(_per(e) * (2.0 if e == "dragon" and moving else 1.0)))
			sum += n
			lines.append("%s%d" % [ACHING[e] if ACHING[e] else Gems.ink_name(e), n])
		if sum:
			hp -= sum / Net.toughness()
			Game.pop(global_position + Vector3.UP * (1.3 * girth() + air), "\n".join(lines), Color.WHITE, 0.72)
	for e in ails.keys(): if ails[e].left <= 0: ails.erase(e)
	if hp <= 0: _die()

## Mirrored monsters already carry the host's ailment bits.
func _show_ails(delta: float) -> void:
	if not visible or (_mask == 0 if mirrored else ails.is_empty()):
		doll.clear_marks()
		return
	doll.show_marks(Gems.order().filter(ailing), delta)

# ---------- Layers ----------
## Ore golems and the like. Empty the bar and they slump over for a while. Work them like a node and a layer comes off; leave them be and
## they get back up with half of it mended. `left` counts the layers, this one included.
var left := 1
var _husk: Husk
const DOWN := 14.0 ## seconds they stay down
func _crumble() -> bool:
	if left <= 1 or not def.has("layers"): return false
	hp = 1.0
	ails = {}
	stun = 0.0
	slow = 0.0
	_art = {}
	_move = ""
	_push = Vector3.ZERO
	air = 0.0
	state = "spent"
	_t = DOWN
	Sfx.play("thud")
	Game.add_shake(0.25)
	Game.fx.burst(global_position + Vector3.UP, [def.color, "#d8c8a8"], 26, {"speed": 4.0, "up": 5.0, "size": 0.2})
	Game.pop(global_position + Vector3.UP * 2.6 * grow, "%s it!" % Life.ALL[Life.NODES[zone.node].skill].verb, Color("#ffe08a"), 1.2)
	return true
## Somebody broke the loose layer off.
func carved() -> void:
	if state != "spent" or not alive(): return
	left -= 1
	hp = def.hp
	_grow_to = lerpf(SMALLEST, 1.0, (left - 1.0) / (def.layers - 1.0))
	Game.fx.burst(global_position + Vector3.UP, [def.color, "#ffffff"], 34, {"speed": 6.0, "up": 6.0, "size": 0.2})
	_wake()
const SMALLEST := 0.6
func _wake() -> void:
	state = "chase"
	_cd = 0.9
	_seen = Game.time
	_next_art = 1.5
	Sfx.play("growl")
	Game.add_shake(0.2)
## Layers left, worked out from its size, for the ones we only see.
func layers() -> int: return left if not mirrored else clampi(roundi((grow - SMALLEST) / (1.0 - SMALLEST) * (def.get("layers", 2) - 1.0)) + 1, 1, def.get("layers", 1))
## There's something to work on while it's down.
func _tend() -> void:
	if alive() and state == "spent":
		if not _husk:
			_husk = Husk.new(self)
			Game.world.add_child(_husk)
			Game.things.append(_husk)
	elif _husk:
		_husk.over()
		_husk = null
func _exit_tree() -> void: if _husk: _husk.over()

## The node somebody was working on gets up. At most three are about at once.
static func rise(node: String, at: Vector3) -> void:
	var out := Game.mobs.filter(func(m): return m.alive() and m.zone.has("node"))
	if out.size() >= 3:
		var idle := out.filter(func(m): return not m.fighting())
		if idle.is_empty(): return
		Game.mobs.erase(idle[0])
		idle[0].queue_free()
	var m := Mob.spawn(Monsters.RISEN[Life.NODES[node].skill][0], {"x": at.x, "z": at.z, "r": 3.0, "once": true, "node": node, "leash": 60.0})
	m.state = "chase"
	m._cd = 1.2
	m._seen = Game.time
	Net.speak("mob", m.global_position, func():
		Game.fx.burst(m.global_position + Vector3.UP * 0.5, [m.def.color, "#7d5638", "#ffffff"], 40, {"speed": 5.0, "up": 8.0, "size": 0.22})
		Game.fx.ring(m.global_position, 3.5, Color(m.def.color), 0.5)
		Game.add_shake(0.5)
		Sfx.play("roar")
		var news := [m.def.name, "Level %d" % m.def.level, Color(m.def.color).lightened(0.3)]
		Game.banner.emit(news[0], news[1], news[2])
		Net.tell("banner", news, true))

func _die() -> void:
	if _crumble(): return
	doll.clear_marks()
	_dead = 0.001
	var at := global_position
	if def.has("mist"): _leave_mist(at)
	if def.has("part"): _severed(at)
	doll.play("hurt", 0)
	Game.fx.motes(at + Vector3.UP * air, Color(def.color), girth())
	Game.fx.burst(at + Vector3.UP * 0.6, [def.color, "#ffffff"], 22, {"speed": 5.0, "up": 5.0})
	if _senses: _senses.visible = false
	Net.slain(self)
	if Game.delve: Game.delve.lost(self)
	var node: String = zone.get("node", "")
	if Net.on(): Net.share(id, at, superior, helpers.has(1), node)
	else: spoils(id, at, superior, true, true, node)
	if def.has("boss"):
		for m: Mob in Game.mobs.duplicate(): if m.zone.has("called") and m.alive(): m.damage(9999, 0, 0, 0, 0)
		Game.boss_slain.emit(id)
	if zone.has("called") or zone.has("once"): # reinforcements don't come back
		Game.mobs.erase(self)
		get_tree().create_timer(0.6, false).timeout.connect(queue_free)
	else: Game.after(zone.respawn * randf_range(0.9, 1.1) if zone.has("respawn") else randf_range(9, 14), _return)

## Your share of a kill. Friends each get their own: mastery if they `helped`, and loot if they're `close`. EXP comes either way.
static func spoils(kind: String, at: Vector3, was_superior := false, helped := true, close := true, node := "") -> void: Net.speak("", at, _spoils.bind(kind, at, was_superior, helped, close, node))
static func _spoils(id: String, at: Vector3, was_superior: bool, helped: bool, close: bool, node := "") -> void:
	if helped: Hero.record_kill(id, was_superior)
	if Monsters.ALL[id].has("heads") and Game.player: at = Game.player.global_position # the rest of it is at the bottom of a pool
	var def := Monsters.of(id, was_superior) if not node else Monsters.risen(node)
	var xp := roundi(def.exp * (1.0 + Game.stats.exp / 100.0))
	Game.pop(at + Vector3.UP * 2, "+%d EXP" % xp, Color("#bfa6ff"), 0.85)
	if close:
		_drops(id, at, was_superior, node)
		if node: _pile(node, at)
	Hero.gain_exp(xp)
	if id in Spoils.ENCORES and WorldMap.in_dungeon(): Spoils.encore(id)
## Everything a fallen node was made of, and what it taught you.
static func _pile(node: String, at: Vector3) -> void:
	var n: Dictionary = Life.NODES[node]
	var lv: int = Game.p.life[n.skill].lv
	var xp: int = n.exp * 10
	Hero.gain_life(n.skill, xp)
	Game.pop(at + Vector3.UP * 2.6, "+%d %s" % [xp, Life.ALL[n.skill].name], Color("#a9ecc0"), 1.0)
	match n.skill:
		"digging":
			Loot.drop_coins(roundi(randi_range(n.coins[0], n.coins[1]) * 4 * (1 + Game.stats.coin / 100.0)), at)
			for i in 6:
				var g := DigSpot.pick(node)
				Loot.drop(g[0], g[1], at)
			Gems.find(Gems.DIG * 3, at)
		"fishing":
			Loot.drop(n.item, randi_range(8, 12), at)
			Loot.drop(n.rare, randi_range(1, 2), at)
		_:
			Loot.drop(n.item, randi_range(12, 18), at)
			Loot.drop(n.item, randi_range(3, 5), at, false, 1)
			if randf() < 0.3 + Life.perfect(lv, n.need) * 4: Loot.drop(n.item, 1, at, false, 2)
			if n.has("gems"): Gems.find(0.5, at)
static func _drops(id: String, at: Vector3, was_superior: bool, node := "") -> void:
	var def := Monsters.of(id, was_superior) if not node else Monsters.risen(node)
	var times: int = Monsters.SUPERIOR.rewards if was_superior else 1
	var luck: float = (1.0 + Game.stats.find / 100.0) * Spoils.luck()
	Loot.drop_coins(maxi(1, roundi(randi_range(def.coins[0], def.coins[1]) * (1 + Hero.coin_bonus(id) / 100.0) * (1 + Game.stats.coin / 100.0))), at)
	var got := func(item: String, n: int):
		Loot.drop(item, n, at)
		var f: Dictionary = Game.p.best[id].found
		var kind: String = Items.ALL[item].get("kin", item) # the bestiary counts every type as one
		f[kind] = f.get(kind, 0) + n
	got.call(Devotion.bone_of(id), Devotion.pile(id, def.level) * times * (2 if randf() < Devotion.perk("bones") else 1))
	for r in def.drops: if randf() < r.rate * luck: got.call(r.id, (randi_range(r.n[0], r.n[1]) if r.has("n") else 1) * times)
	for r in [[Outfits.fit(def.rare), Monsters.RARE_RATE], [Outfits.fit(def.superRare), Monsters.SUPER_RATE]]:
		if randf() < r[1] * luck * times * Monsters.luck_of(id):
			got.call(r[0], 1)
			Sfx.play("rare")
			Game.banner.emit(Items.ALL[r[0]].name, "Rare drop", Items.color(r[0]))
	if def.has("pet") and randf() < def.pet[1] * luck * times:
		got.call(def.pet[0], 1)
		Sfx.play("rare")
		Game.banner.emit(Items.ALL[def.pet[0]].name, "New companion", Items.color(def.pet[0]))
	for chance in Gems.BOSS if def.has("boss") else [Gems.MOB * times]: Gems.find(chance, at)
	if not def.has("boss"):
		for item in Treasure.roll(luck * times):
			Loot.drop(item, 1, at)
			if Items.ALL[item].rarity in ["epic", "legendary"]:
				Sfx.play("rare")
				Game.banner.emit(Items.ALL[item].name, "", Items.color(item))

## Cave dwellers wait until you've moved on.
func _return() -> void:
	if zone.has("respawn") and Net.anyone_near(Vector3(zone.x, 0, zone.z), zone.get("clear", 32)): Game.after(8, _return)
	else:
		place()
		if def.has("boss"):
			Game.boss_returned.emit(id)
			Net.returned(id)

# ---------- Boss tricks ----------
# Shared with the bestiary. Boss rage shortens the windup only.
const RECOVERY := 0.35

static func windup_seconds(spec: Dictionary, move: String) -> float:
	return {"charge": 0.75, "slam": 1.05, "pounce": 0.95, "gaze": 0.8, "whirl": 0.7, "leap": 0.75, "volley": 0.6, "gust": 0.7, "ripple": 0.8, "barrel": 0.7, "vanish": 0.4, "rain": 0.9, "rally": 0.6, "ward": 0.6, "cleave": 0.95, "rush": 1.0, "howl": 1.35, "moonfall": 0.7, "breath": 1.1, "embers": 0.85, "buffet": 0.75, "meteors": 0.9, "furrow": 0.7, "gourd": 0.8, "lash": 0.95, "jet": 0.9, "foxfire": 1.0, "blizzard": 0.9, "stormfall": 0.9, "geysers": 0.9, "greatshot": 1.3}.get(move, spec.windup)

static func strike_seconds(spec: Dictionary, move: String) -> float:
	if move in ["charge", "pounce", "whirl", "gaze", "leap", "barrel"]: return {"leap": 0.55, "barrel": 0.75, "charge": 0.5, "pounce": 0.55, "whirl": 1.4, "gaze": 0.3}[move]
	if move == "rush": return 0.5
	if move == "breath": return BREATH * 3
	if move == "embers": return 0.3
	if move in ["cleave", "howl", "moonfall", "volley", "gust", "ripple", "vanish", "rain", "rally", "ward", "buffet", "meteors", "furrow", "gourd", "lash", "jet"] + CASTS: return 0.25
	if spec.has("burrow"): return 0.3
	return 0.26 if spec.has("lunge") else 0.16

## How long it stays open after striking.
static func recovery_seconds(spec: Dictionary) -> float: return spec.burrow.up if spec.has("burrow") else RECOVERY

func _pick_move(far: float) -> bool:
	var p := foe
	if far > 5.5 * maxf(1, grow * 0.75) and far < def.boss.get("reach", 13.0) and _sees(p):
		_move = def.boss.far[_fars % def.boss.far.size()]
		_fars += 1
	elif far < def.reach * grow + 1.2:
		_move = def.boss.near[_moves % def.boss.near.size()]
		_moves += 1
	else: return false
	_t = windup_seconds(def, _move) * (0.75 if hp < def.hp * 0.33 else 1.0)
	if _move == "slam" and id in FOREST: Game.fx.jade("mark", global_position, 0.0, def.boss.slam, _t, element())
	elif _move == "slam" and form not in ["sphinx","goblin_chieftain"]: Game.fx.arc(global_position + Vector3.UP * 0.2, 0, def.boss.slam, 360, Color("#ff4a3c"), _t, 0.05)
	if _move == "pounce":
		_mark = p.global_position
		var duration := _t + strike_seconds(def, _move)
		if form == "alpha_wolf": Game.fx.alpha("pounce", _mark, 0.0, def.boss.slam * .75, duration)
		elif form == "sphinx": Game.fx.sphinx("pounce", _mark, 0.0, def.boss.slam * .75, duration)
		elif id in FOREST: Game.fx.jade("mark", _mark, 0.0, def.boss.slam * .75, duration, element())
		else: Game.fx.arc(_mark + Vector3.UP * .2, 0, def.boss.slam * .75, 360, Color("#ff4a3c"), duration, .05)
	facing = Combat.angle_to(global_position, p.global_position)
	if def.has("burrow") and _move == "swing": Game.fx.worm("ambush", global_position, def.burrow.radius, _t)
	if id in FOREST and _move in ["breath", "buffet", "greatshot"]: Game.fx.jade("lane" if _move == "greatshot" else "cone", global_position, facing, AREA[_move], _t, element())
	elif _move in ["breath", "buffet"]: Game.fx.arc(global_position + Vector3.UP * 0.2, facing, AREA[_move], 115 if _move == "breath" else 92, Color("#ff4a3c") if _move == "breath" else Color("#ffe0a0"), _t, 0.05)
	if form == "goblin_chieftain": Game.fx.warren(self, _move, _t)
	if form == "sandgoblin_chieftain": Game.fx.warlord(self, _move, _t)
	if form == "sphinx" and _move != "pounce":
		Game.fx.sphinx(_move, global_position, facing, def.boss.slam, _t)
	if id not in FOREST and ((form == "alpha_wolf" and _move == "swing") or _move in ["cleave", "rush", "howl"]):
		Game.fx.alpha(_move, global_position, facing, AREA.get(_move, 0.0), _t)
	match _move:
		"moonfall": for n in 6: Game.after(n * 0.42, func(): # light falls wherever you are standing
			if not alive() or not is_instance_valid(foe): return
			var at: Vector3 = foe.global_position + (Vector3.ZERO if n % 2 == 0 else Combat.dir(randf() * TAU) * randf_range(1.5, 3.5))
			at.y = Game.world.floor_at(at + Vector3.UP)
			_later(0.95, at, 2.5, 0.8, true))
		"blizzard", "stormfall", "geysers": # icicles, arrows or water, wherever you stop
			var many: int = {"blizzard": 10, "stormfall": 9, "geysers": 8}[_move]
			for n in many: Game.after(0.25 + n * 0.24, func():
				if not alive() or not is_instance_valid(foe): return
				var at: Vector3 = foe.global_position + (Vector3.ZERO if n % 2 == 0 else Combat.dir(randf() * TAU) * randf_range(2.0, 5.0))
				at.y = Game.world.floor_at(at + Vector3.UP)
				_later(0.95, at, 2.5, 0.7))
		"foxfire": # nine flames, one at a time
			for n in 9:
				Game.after(n * 0.09, func(): if alive(): Game.fx.burst(_tail(n), ["#7fd0ff", "#ffffff"], 8, {"grav": -1.0, "speed": 0.8, "up": 1.6, "size": 0.2, "life": 0.9}))
				Game.after(_t + n * 0.2, func():
					if not alive() or stun > 0 or not is_instance_valid(foe): return
					var from := _tail(n)
					var to := foe.global_position
					from.y = minf(from.y, to.y + 1.1)
					Shot.fire("foxfire", from, Combat.angle_to(from, to) + randf_range(-0.05, 0.05), {"speed": 17.0, "range": 24.0, "foe": might() * 0.6, "level": def.level, "elem": element()})
					Sfx.play("bolt"))
		"meteors": # fire coughed straight up, and what goes up comes down on you
			for n in 7: Game.after(0.3 + n * 0.3, func():
				if not alive() or not is_instance_valid(foe): return
				var at: Vector3 = foe.global_position + (Vector3.ZERO if n % 2 == 0 else Combat.dir(randf() * TAU) * randf_range(2.0, 4.5))
				at.y = Game.world.floor_at(at + Vector3.UP)
				_later(1.0, at, 2.6, 0.7))
		"furrow": # the sand splits open toward you
			var way := Combat.dir(facing)
			for n in 6:
				var at: Vector3 = global_position + way * (3.0 + n * 2.7)
				at.y = Game.world.floor_at(at + Vector3.UP * 2)
				_later(_t + 0.14 * n, at, 2.1, 0.8)
	if id in FOREST and _move in ["howl", "rush"]: Game.fx.jade("ring" if _move == "howl" else "lane", global_position, 0.0 if _move == "howl" else facing, AREA[_move], _t, element())
	_again = def.get("combo", 1) - 1 if _move == "swing" else 0
	if _move != "swing": Sfx.play("roar")
	return true
const ALPHA_POSES := {
	"swing": [0,1,2,3], "cleave": [0,1,2,2,2,3], "rush": [0,1,1,2,1,2,3],
	"howl": [0,1,2,3,4,4,4,4], "moonfall": [0,1,3,4,4], "pounce": [0,1,2,3,3,3,3]
}
const AREA := {"cleave": 7.5, "rush": 16.0, "howl": 11.0, "breath": 10.0, "buffet": 9.0, "greatshot": 24.0} ## meters
const BREATH := 0.3 ## seconds between gouts of fire. There are three
## Attacks that commit to a direction as they start, so the red shape tells the truth.
const LOCKED := ["furrow", "cleave", "rush", "howl", "moonfall", "breath", "buffet", "greatshot", "jet", "lash"]
func _slam(radius: float) -> void:
	var at := _mark if id=="sandgoblin_tank" else global_position
	if id in ["sandgoblin_rogue","sandgoblin_tank"]:
		Game.fx.band(self,"cross" if id=="sandgoblin_rogue" else "quake",at,.49,radius)
	if id in ["cactoid","vulture"]:
		Game.fx.desert(self, "bloom" if id=="cactoid" else "talons", at, facing, radius, .49)
	if form == "goblin_chieftain": Game.fx.warren(self, "slam_hit", .53)
	if form == "sphinx": Game.fx.sphinx(_move + "_hit", at, facing, radius, .53)
	if id in FOREST: Game.fx.jade("spikes", at, 0.0, radius, 0.6, element())
	else: Game.fx.ring(at, radius, Color("#ffb14a"), 0.35)
	Game.fx.burst(at + Vector3.UP * 0.3, ["#857a90", "#ffb14a", "#4a4252"], 34, {"speed": 9.0, "up": 6.0, "size": 0.2})
	Sfx.play("boom")
	Game.add_shake(0.6)
	Net.zone("slam", at, radius, might() * 1.25, def.level, 0.0, element())
	if Game.delve: Game.delve.jolt(at, radius)
## Sand bursting out of the ground in a circle.
func _erupt(at: Vector3, radius: float, dmg: float, elem := element(), ripple := false) -> void:
	var sandy := id == "sand_worm" or (id == "scorchmaw" and elem == "earth") # its fire is another matter
	if sandy:
		Game.fx.worm("spout" if ripple else "breach", at, radius, .51)
	elif id in FOREST: Game.fx.jade("splash" if elem in ["water", "poison"] else "spikes", at, 0.0, radius, 0.55, elem)
	else: Game.fx.ring(at, radius, Color("#ffdf9a"), 0.3)
	if id in FOREST: Game.fx.burst(at + Vector3.UP * 0.2, Fx.JadeArt.INKS[elem if Fx.JadeArt.INKS.has(elem) else ""], 16, {"speed": radius * 1.6, "up": 6.0, "size": 0.17, "life": 0.6, "spread": radius * 0.3})
	else: Game.fx.burst(at + Vector3.UP * 0.2, ["#e8c88a", "#c98f50", "#fff0c8"], 40, {"speed": radius * 2.2, "up": 9.0, "size": 0.2, "life": 0.7, "spread": radius * 0.4})
	Sfx.play("boom")
	Game.add_shake((.21 if ripple else .53) if sandy else .16 if id in FOREST else .35)
	if elem: Game.fx.burst(at + Vector3.UP * 0.3, [Gems.ink_name(elem)], 14, {"speed": radius * 2.0, "up": 6.0, "size": 0.16})
	Net.zone("erupt", at, radius, dmg, def.level, 0.0, elem)
## Whether a blast caught you. Every computer checks only its own player.
static func zone_hits(kind: String, at: Vector3, size: float, dmg: float, level: int, facing: float, elem := "") -> void:
	var p := Game.player
	if not p or Combat.flat_dist(at, p.global_position) >= size: return
	match kind:
		"slam": if p.global_position.y - at.y < 0.7 and p.global_position.y - at.y > -6.0: p.hurt(dmg, at, level, elem) # jump it or get clear
		"erupt": if absf(p.global_position.y - at.y) < 1.6: p.hurt(dmg, at, level, elem)
		"cone": if absf(p.global_position.y - at.y) < 2.6 and absf(angle_difference(facing, Combat.angle_to(at, p.global_position))) < Fx.CONE: p.hurt(dmg, at, level, elem)
		"donut": if absf(p.global_position.y - at.y) < 3.0 and Combat.flat_dist(at, p.global_position) > size * Fx.HOLLOW: p.hurt(dmg, at, level, elem)
		"lane":
			var off := p.global_position - at
			var ahead := off.dot(Combat.dir(facing))
			if ahead > -0.5 and absf(off.dot(Combat.dir(facing + PI / 2))) < Fx.LANE and absf(off.y) < 2.6: p.hurt(dmg, at, level, elem)
		"wave": if Combat.flat_dist(at, p.global_position) > size - 1.7 and p.global_position.y - at.y < 0.65: p.hurt(dmg, at, level, elem) # jump it
		"gust":
			var a := Combat.angle_to(at, p.global_position)
			if absf(angle_difference(facing, a)) < Fx.DesertArt.GUST_HALF and absf(p.global_position.y - at.y) < 6.0 and p.hurt(dmg, at, level, elem): p.shove(a, 32)
# Offset the visible spine from the collision path only while it leaves the skin.
func _thorn_offset(i: int, radial: bool, angle: float, start: Vector3) -> Vector3:
	var root := Vector3(0,Fx.DesertArt.thorn_height(i,radial),.37)*doll.size
	return root-start.rotated(Vector3.UP,-angle)

func _volley(at: Vector3, count: int, spread: float, kind: String, speed: float, reach: float, dmg: float) -> void:
	var solar := form == "sphinx" and _move == "gaze"
	if solar: Game.fx.sphinx("gaze_hit", at, facing, 0.0, .12 if count == 7 and hp < def.hp * .5 else .28)
	for i in count:
		var from: Vector3 = at + Combat.dir(facing) * .6 + Vector3.UP * (.8 + .4 * (grow * def.size - 1.0))
		var angle := facing + deg_to_rad((i - (count - 1) / 2.0) * spread)
		var options := {"style": "sunbolt" if solar else "", "speed": speed, "range": reach, "foe": dmg * randf_range(.9,1.1), "level": def.level, "elem": element()}
		if id=="cactoid":
			options.style = "spine"
			options.root = _thorn_offset(i,false,angle,from-at)
		else: angle += randf_range(-.05,.05)
		if id in ["sandgoblin_ranger","sandgoblin_mage"]:
			options.style = "reed" if kind=="arrow" else "ember"
			options.archer = nid
		Shot.fire(kind,from,angle,options)
	Sfx.play("arrow" if kind in ["arrow", "needle"] else "bolt")
## What happens at half health.
func _turn() -> void:
	var b: Dictionary = def.boss
	if _turned or not state in ["chase", "recover"]: return
	if b.has("storm") and hp < def.hp * b.storm:
		_turned = true
		Game.pop(global_position + Vector3.UP * 5, "Wrong answer.", Color("#ffd23d"), 1.5)
		Sfx.play("roar")
		if form == "sphinx": Game.fx.sphinx("storm", global_position, facing, 0.0, 1.4)
		if Game.world.weather: Game.world.weather.start()
	elif b.has("drink") and hp < def.hp * b.drink:
		_turned = true
		if Game.delve: Game.delve.put("rage", true)
		state = "drink"
		_t = DRINK
		_again = 0
		Game.fx.warlord(self, "drink", DRINK)
		Sfx.play("drink")
		Game.pop(global_position + Vector3.UP * 3.6, "Glug glug glug", Color("#b6ff6a"), 1.3)
const DRINK := 2.4
func _warlord_impact(at: Vector3, weight: float) -> void:
	Game.fx.warlord_slam(at, weight)
	# The normal hurt jolt and this one share a maximum. Whirl gets a softer pulse.
	Game.add_shake(.26 + weight*.18)
	Sfx.play("boom", -10.0 if weight < 1 else -5.0)

func _swell() -> void:
	if form == "sandgoblin_chieftain": _warlord_impact(global_position, 1.55)
	Game.fx.warlord(self, "grow", .73)
	_grow_to = def.boss.grow
	power = def.boss.power
	haste = def.boss.haste
	state = "chase"
	_cd = 0.7
	Sfx.play("roar")
	Game.add_shake(0.7)
	Game.fx.ring(global_position, 6, Color("#b6ff6a"), 0.6)
	Game.fx.burst(global_position + Vector3.UP * 1.5, ["#b6ff6a", "#e8ff9a", "#6fbf3a"], 50, {"speed": 6.0, "up": 7.0, "size": 0.2, "life": 0.9})
	var news := ["He doubles in size", "He hits twice as hard and moves faster", Color("#c8ff8a")]
	Game.banner.emit(news[0], news[1], news[2])
	Net.tell("banner", news, true)
func _call_help() -> void:
	if _called >= def.boss.calls.size() or hp > def.hp * def.boss.calls[_called]: return
	_called += 1
	if form == "goblin_chieftain": Game.fx.warren(self, "rally", 1.05)
	Sfx.play("roar")
	Game.pop(global_position + Vector3.UP * 3.4, def.boss.get("shout", "To me!"), Color("#ffd23d"), 1.3)
	for k in def.boss.get("helpers", ["goblin_rogue", "goblin_warrior" if _called == 1 else "goblin_ranger"]):
		var m := Mob.spawn(k, {"x": zone.x + 3, "z": zone.z, "r": 7, "called": true})
		m.state = "chase"
		if form == "goblin_chieftain": Game.fx.warren(self, "arrival", .68, m.global_position)
		Game.fx.burst(m.global_position + Vector3.UP * 0.6, ["#5a4a52", "#8a8590"], 16)

## Starts an ordinary attack.
func _draw_bead() -> void:
	_struck()
	state = "windup"
	_t = def.windup
	_move = ""
	_again = def.get("combo", 1) - 1
	if id=="cactoid":
		_needle_turn = randf()*TAU
		Game.fx.desert(self, "burst", global_position, _needle_turn, 0.0, _t)
	elif id=="vulture":
		Game.fx.desert(self, "swoop", global_position, facing, 0.0, _t)
	if def.has("burrow"):
		if id=="sand_worm": Game.fx.worm("ambush", global_position, def.burrow.radius, _t)
		else: Game.fx.arc(global_position + Vector3.UP * 0.2, 0, def.burrow.radius, 360, Color("#ff4a3c"), _t, 0.05)
		Sfx.play("dig")
	if def.has("shoots") and def.shoots.has("hex"):
		_casts += 1
		if _casts % 2 == 0:
			_move = "hex"
			_mark = foe.global_position
			if id=="sandgoblin_mage": Game.fx.band(self,"hex",_mark,_t,def.shoots.hex)
			else: Game.fx.arc(_mark + Vector3.UP * 0.2, 0, def.shoots.hex, 360, Color("#ffb14a"), _t, 0.05)
	if id in Fx.Sandband.ROLES:
		Game.fx.band(self,["knife","draw","hammer","kindle"][Fx.Sandband.ROLES.find(id)],global_position,_t)

## Picks a special move that's rested and suits the distance. Returns true if one starts.
func _pick_art(far: float) -> bool:
	if _next_art > 0 or not _may_strike(): return false
	var list: Array = def.arts
	for i in list.size():
		var q: Dictionary = list[(i + _moves) % list.size()]
		var k: int = (i + _moves) % list.size()
		if _rest[k] > 0: continue
		var ok := false
		match q.move:
			"leap", "barrel": ok = far > 3.5 and far < 11 and _sees(foe)
			"volley": ok = far > 3 and far < q.range - 1 and _sees(foe)
			"gust": ok = far < q.range * 0.75
			"ripple": ok = far > 4 and far < 13
			"vanish": ok = far > 2.5 and far < 12
			"rain": ok = far < 16
			"gourd": ok = far > 3.5 and far < q.range and _sees(foe)
			"jet": ok = far > 3 and far < q.range - 1 and _sees(foe)
			"lash": ok = far < q.range * 0.8
			"rally": ok = _friends(q.range).any(func(m): return m.spurred <= 0)
			"ward": ok = _friends(q.range).any(func(m): return m.warded <= 0 and m.hp < m.def.hp)
		if not ok: continue
		_moves += 1
		_art = q
		_move = q.move
		_rest[k] = q.rest * randf_range(0.85, 1.25)
		_next_art = 2.2
		_again = 0
		_struck()
		state = "windup"
		_t = windup_seconds(def, _move)
		var p := foe
		_mark = p.global_position
		if id in Fx.Sandband.ROLES and _move in ["rally","ward","vanish"]:
			Game.fx.band(self,_move,global_position,_t)
		match _move:
			"leap":
				var duration := _t + strike_seconds(def, _move)
				if id in ["sandgoblin_tank","sandgoblin_rogue"]:
					if id=="sandgoblin_tank": _mark.y = Game.world.floor_at(_mark+Vector3.UP)
					Game.fx.band(self,"vault",_mark,duration,q.radius)
				elif id in ["cactoid","vulture"]:
					Game.fx.desert(self, "spring" if id=="cactoid" else "dive", _mark, facing, q.radius, duration)
				elif id in FOREST: Game.fx.jade("mark", _mark, 0.0, q.radius, duration, element())
				else: Game.fx.arc(_mark + Vector3.UP * 0.2, 0, q.radius, 360, Color("#ff4a3c"), duration, 0.05)
			"gourd":
				_mark.y = Game.world.floor_at(_mark + Vector3.UP)
				var spot := _mark
				var by := element()
				var land := _t + GOURD
				Game.fx.jade("mark", spot, 0.0, q.radius, land, by)
				Game.after(_t, func(): if alive() and stun <= 0: Game.fx.jade("gourd", global_position, 0.0, 1.0, GOURD, by, spot))
				Game.after(land, func(): if alive():
					_erupt(spot, q.radius, might() * 1.1, by)
					_fog(spot, q.radius, might() * 0.3, def.level))
			"jet", "lash":
				facing = Combat.angle_to(global_position, _mark)
				Game.fx.jade("lane" if _move == "jet" else "cone", global_position, facing, q.range, _t, element())
			"volley":
				if id=="cactoid": Game.fx.desert(self, "volley", global_position, facing, 0.0, _t)
			"gust":
				if id=="vulture": Game.fx.desert(self, "gust", global_position, Combat.angle_to(global_position,_mark), q.range, _t)
				elif id in FOREST: Game.fx.jade("cone", global_position, Combat.angle_to(global_position, _mark), q.range, _t, element())
				else: Game.fx.arc(global_position + Vector3.UP * 0.2, Combat.angle_to(global_position, _mark), q.range, 80, Color("#ffe0a0"), _t, 0.05)
			"rain":
				for n in q.count:
					var at: Vector3 = _mark + (Vector3.ZERO if n == 0 else Combat.dir(n * TAU / (q.count - 1) + randf()) * randf_range(2.4, 4.0))
					at.y = Game.world.floor_at(at + Vector3.UP)
					_later(_t + 0.12 * n, at, q.radius, 0.6)
			"ripple":
				var way := Combat.dir(Combat.angle_to(global_position, _mark))
				for n in q.count:
					var at: Vector3 = global_position + way * (2.4 + n * 2.6)
					at.y = Game.world.floor_at(at + Vector3.UP * 2)
					_later(_t + 0.17 * n, at, q.radius, 0.7)
			"rally", "ward": Sfx.play("growl" if _move == "rally" else "spark")
		return true
	return false

## An eruption that shows its ring first.
func _later(sec: float, at: Vector3, radius: float, share: float, moon := false) -> void:
	if id in FOREST: Game.fx.jade("mark", at, 0.0, radius, sec, element())
	elif id=="sand_worm" or _move == "furrow": Game.fx.worm("ripple", at, radius, sec)
	elif id=="sandgoblin_ranger": Game.fx.band(self,"rain",at,sec,radius)
	elif moon: Game.fx.alpha("moonfall", at, 0.0, radius, sec)
	else: Game.fx.arc(at + Vector3.UP * 0.2, 0, radius, 360, Color("#ff8a3c"), sec, 0.05)
	var elem := element() # by the time it lands, it may be doing something else
	Game.after(sec, func():
		if not alive(): return
		if id=="sandgoblin_ranger": Game.fx.band(self,"shaft",at,.58)
		if moon: Game.fx.alpha("moonfall_hit", at, 0.0, radius, .44)
		_erupt(at, radius, might() * share, elem, id=="sand_worm" or elem == "earth"))

## The moment a special move lands.
func _art_lands(at: Vector3) -> void:
	var p := foe
	match _move:
		"volley": _volley(at, _art.count, _art.spread, _art.kind, _art.speed, _art.range, might() * 0.7)
		"leap":
			if id=="sandgoblin_rogue": Game.fx.band(self,"leap",at,_strike_time)
			if id=="sandgoblin_tank":
				Game.fx.band(self,"fault",_mark,_strike_time)
				Game.fx.band(self,"crush",at,.24)
				Sfx.play("heavy")
				Game.add_shake(.19)
			if id=="vulture": Game.fx.desert(self, "launch", at, facing, 0.0, _strike_time)
		"jet":
			Game.fx.jade("beam", at, facing, _art.range, 0.45, element())
			Sfx.play("splash")
			Net.zone("lane", at, _art.range, might() * 1.0, def.level, facing, element())
		"lash":
			Game.fx.jade("lash", at, facing, _art.range, 0.5, element())
			Sfx.play("heavy")
			Game.add_shake(0.3)
			Net.zone("cone", at, _art.range, might() * 1.1, def.level, facing, element())
		"gust":
			if id in FOREST: Game.fx.jade("gale", at, facing, _art.range, 0.5, element())
			if id=="vulture": Game.fx.desert(self, "wind", at, facing, _art.range, .46)
			Sfx.play("swing")
			if id!="vulture" and id not in FOREST: Game.fx.burst(at + Vector3.UP, ["#fff0c8", "#e8c88a"], 40, {"speed": 12.0, "up": 1.5, "size": 0.16, "life": 0.5})
			Net.zone("gust", at, _art.range, might() * 0.45, def.level, facing, element())
		"vanish":
			if id=="sandgoblin_rogue": Game.fx.band(self,"exit",at,.38)
			Game.fx.burst(at + Vector3.UP * 0.8, ["#d9a566", "#6b4a34"], 24, {"grav": -2.0, "speed": 2.5})
			var back := p.global_position - Combat.dir(p.facing) * 1.7 + Vector3.UP * 0.2
			if Utility.fits(back):
				if id=="sandgoblin_rogue": Game.fx.band(self,"enter",back,.37)
				global_position = back
				reset_physics_interpolation()
				facing = Combat.angle_to(back, p.global_position)
				Game.fx.burst(back + Vector3.UP * 0.8, ["#d9a566", "#6b4a34"], 24, {"grav": -2.0, "speed": 2.5})
			Sfx.play("step")
		"rally":
			Game.pop(at + Vector3.UP * 2.6, "Forward!", Color("#ffd23d"), 1.2)
			Game.fx.ring(at, 5, Color("#ffb14a"), 0.4)
			for m in _friends(_art.range) + [self]:
				m.spurred = 6.0
				if id=="sandgoblin_tank": Game.fx.band(m,"banner",m.global_position,.75)
		"ward":
			Game.pop(at + Vector3.UP * 2.4, "Warded", Color("#8fe0ff"), 1.1)
			for m in _friends(_art.range):
				m.warded = 5.5
				Game.fx.ring(m.global_position, 1.3 * m.girth(), Color("#8fe0ff"), 0.5)

# ---------- Fighting as a team ----------
static var _last_strike := -9.0  ## when any of them last began an attack
const TURN := 0.38               ## seconds they leave between attacks
const AT_ONCE := 3               ## most that will swing at you together

func _friends(within: float) -> Array:
	return Game.mobs.filter(func(m): return m != self and m.def.has("team") and m.fighting() and (m.foe == foe or m.foe == null) and Combat.flat_dist(m.global_position, global_position) < within)

## Teams take turns, so a roll past one attack lands you in reach of the next, but they never all swing at once.
func _may_strike() -> bool:
	if not def.has("team"): return true
	if Game.time - _last_strike < TURN: return false
	return _friends(20).filter(func(m): return m.state in ["windup", "strike"]).size() < AT_ONCE

func _struck() -> void: if def.has("team"): _last_strike = Game.time

## Which side of you this one takes. Fighters spread around you, archers and mages hang back behind them.
func _post(far: float) -> Variant:
	var p := foe
	var crew := _friends(22).filter(func(m): return not m.def.has("shoots"))
	if crew.is_empty() or def.has("burrow"): return null
	crew.append(self)
	crew.sort_custom(func(a, b): return a.get_instance_id() < b.get_instance_id())
	var lead: Mob = crew[0]
	if lead == self: return null
	var a := Combat.angle_to(p.global_position, lead.global_position)
	var i := crew.find(self)
	a += (1.0 if i % 2 else -1.0) * ceilf(i / 2.0) * minf(2.1, TAU / crew.size())
	var wait := 0.0 if _cd <= 0.3 and _may_strike() else 2.2 # circle just out of reach until it's your turn
	var spot: Vector3 = p.global_position + Combat.dir(a) * (def.reach * 0.6 + wait)
	return spot if Combat.flat_dist(spot, global_position) > 1.0 and far < 14 else null

## The moment an attack lets go.
func _strike_from(at: Vector3) -> void:
	var hit := might()
	if not _art and id in ["sandgoblin_tank","sandgoblin_rogue"]:
		Game.fx.band(self,"crush" if id=="sandgoblin_tank" else "cut",at,_strike_time)
	if id=="sandgoblin_mage" and _move=="hex": Game.fx.band(self,"spire",_mark,.56,def.shoots.hex)
	if id=="cactoid" and _move!="leap": Game.fx.desert(self, "quills", at, facing, 1.43, .32)
	if id=="vulture" and not _art: Game.fx.desert(self, "claws", at, facing, 0.0, .32)
	if _art:
		_art_lands(at)
		return
	if id in FOREST:
		if _move == "howl": Game.fx.jade("spikes", at, 0.0, AREA.howl, 0.7, element())
		if _move in ["rush", "greatshot"]: Game.fx.jade("beam", at, facing, AREA[_move], 0.45, element())
		if _move == "buffet": Game.fx.jade("gale", at, facing, AREA.buffet, 0.55, element())
	elif (form == "alpha_wolf" and _move == "swing") or _move in ["cleave", "rush", "howl"]:
		Game.fx.alpha(_move + "_hit", at, facing, AREA.get(_move, 0.0), .5 if _move in ["rush", "howl"] else .3)
	if form == "goblin_chieftain" and _move in ["charge","swing"]:
		Game.fx.warren(self, _move + "_hit", .31 if _move=="swing" else _strike_time)
	if form == "sandgoblin_chieftain": Game.fx.warlord(self, _move + "_hit", .32 if _move == "swing" else _strike_time)
	if form == "sphinx" and _move == "swing": Game.fx.sphinx("swing_hit", at, facing, 0.0, .32)
	if _move == "slam": _slam(def.boss.slam)
	elif _move == "cleave":
		Game.fx.arc(at + Vector3.UP * 0.7, facing, AREA.cleave, 115, Color("#eef4ff"), 0.3, 0.3)
		Sfx.play("heavy")
		Game.add_shake(0.35)
		Net.zone("cone", at, AREA.cleave, hit * 1.2, def.level, facing, element())
	elif _move == "rush":
		Sfx.play("growl")
		Net.zone("lane", at, AREA.rush, hit * 1.3, def.level, facing, element())
	elif _move == "howl":
		Game.fx.ring(at, AREA.howl, Color("#c9d6ff"), 0.5)
		Game.fx.burst(at + Vector3.UP, ["#c9d6ff", "#ffffff"], 60, {"speed": 14.0, "up": 2.0, "size": 0.2, "life": 0.7})
		Game.add_shake(0.6)
		Net.zone("donut", at, AREA.howl, hit * 1.1, def.level, 0.0, element())
	elif _move in ["moonfall", "meteors", "furrow", "foxfire", "blizzard", "stormfall", "geysers"]: pass
	elif _move == "greatshot":
		Sfx.play("arrow")
		Sfx.play("boom")
		Game.add_shake(0.4)
		Net.zone("lane", at, AREA.greatshot, hit * 1.45, def.level, facing, element())
	elif _move == "breath": for n in 3: Game.after(n * BREATH, _exhale.bind(hit * 0.6))
	elif _move == "embers":
		var q: Dictionary = def.boss.get("spit", {"kind": "fire", "count": 5, "spread": 14.0, "speed": 15.0})
		_volley(at, q.count, q.spread, q.kind, q.speed, q.speed + 4.0, hit * 0.75)
		if hp < def.hp * 0.5: Game.after(0.35, func(): if alive() and stun <= 0: _volley(global_position, q.count - 1, q.spread, q.kind, q.speed, q.speed + 4.0, hit * 0.75))
	elif _move == "buffet":
		Sfx.play("swing")
		Game.add_shake(0.3)
		Game.fx.burst(at + Vector3.UP, ["#fff0c8", "#d8c8a8"], 40, {"speed": 12.0, "up": 1.5, "size": 0.16, "life": 0.5})
		Net.zone("gust", at, AREA.buffet, hit * 0.5, def.level, facing, element())
	elif _move == "gaze":
		_volley(at, 7, 13.0, "fire", 13.0, 17.0, hit * 0.8)
		if hp < def.hp * 0.5:
			if form == "sphinx": Game.fx.sphinx("echo", at, facing, 0.0, .35)
			Game.after(0.35, func(): if alive(): _volley(global_position, 6, 13.0, "fire", 13.0, 17.0, hit * 0.8))
	elif _move == "hex": _erupt(_mark, def.shoots.hex, hit * 1.15)
	elif def.has("burrow"): _erupt(at, def.burrow.radius, hit)
	elif def.has("burst"):
		var turn := _needle_turn if id=="cactoid" else randf() * TAU
		for i in def.burst.count:
			var angle: float = turn + i * TAU / def.burst.count
			var start := Vector3.UP*.8
			var options := {"speed": def.burst.speed, "range": def.burst.range, "foe": hit * randf_range(.8,1.0), "level": def.level, "elem": element()}
			if id=="cactoid":
				options.style = "spine"
				options.root = _thorn_offset(i,true,angle,start)
			Shot.fire("needle",at+start,angle,options)
		Sfx.play("arrow")
	elif def.has("shoots"): _volley(at, def.shoots.get("count", 1), def.shoots.get("spread", 0), def.shoots.get("kind", "arrow"), def.shoots.speed, 20.0, hit)

## One gout of fire, over everything in front.
func _exhale(dmg: float) -> void:
	if not alive() or stun > 0: return
	var at := global_position
	Sfx.play("bolt")
	Game.add_shake(0.18)
	for i in 9:
		var d := 2.2 + i * 0.9
		Game.fx.burst(at + Combat.dir(facing + randf_range(-0.7, 0.7) * minf(1.0, d / 5.0)) * d + Vector3.UP * 0.7, Fx.JadeArt.INKS.poison if id in FOREST else ["#ffc84a", "#ff8a2e", "#fff2b0", "#e0452a"], 7, {"speed": 2.4, "up": 2.6, "size": 0.26, "life": 0.55, "grav": -2.5, "spread": 0.7})
	Net.zone("cone", at, AREA.breath, dmg, def.level, facing, Monsters.element(id, "breath") if id in FOREST else "fire")

## How much farther than its old limits a monster will follow you.
const CHASE := 2.5
## Seconds after a hit during which it won't give up at all.
const GRUDGE := 12.0

## Beasts sprint after someone who runs.
func _pursue(far: float, delta: float) -> float:
	_winded -= delta
	if _burst > 0:
		_burst -= delta
		if _pulse <= 0:
			_pulse = 0.07
			Game.fx.burst(global_position, ["#d8c8a8", "#b8a080"], 2, {"speed": 1.6, "up": 1.8, "size": 0.13, "life": 0.35})
		if _burst <= 0: _winded = def.pursuit.rest * randf_range(0.8, 1.2)
	elif _winded <= 0 and slow <= 0 and far > def.reach + 1.4 and far < 24:
		var v: Vector3 = foe.velocity
		var away := Vector2(v.x, v.z).length() > 4.0 and cos(atan2(v.x, v.z) - Combat.angle_to(global_position, foe.global_position)) > 0.2
		if away or far > 9:
			_burst = def.pursuit.time
			Sfx.play("growl")
			Game.pop(global_position + Vector3.UP * 1.9 * def.size, "!!", Color("#ff6a4a"), 1.5)
	# always a little faster than you can sprint
	return maxf(def.pursuit.speed, Player.RUN * Player.SPRINT * (1 + Game.stats.speed / 100) * 1.35) if _burst > 0 else float(def.speed)

## Back and forth between the places in "walk", with a look round at each.
var _leg := 0
func _patrol(delta: float) -> Vector3:
	var to := Vector3(zone.walk[_leg][0], 0, zone.walk[_leg][1])
	if Combat.flat_dist(global_position, to) > 0.7:
		_t = 1.6
		return _walk(Combat.angle_to(global_position, to), def.speed * 0.4, delta)
	facing += sin(Game.time * 2.5) * delta * 1.4
	if _t <= 0: _leg = (_leg + 1) % zone.walk.size()
	return Vector3.ZERO

## Over the edge, and down.
func _plunge() -> void:
	Game.pop(Game.player.global_position.move_toward(global_position, 6.0) + Vector3.UP * 2, "Down it goes", Color("#ffe08a"), 1.2)
	Sfx.play("thud")
	hp = 0
	global_position = _home + Vector3.UP * 0.2 if not Game.delve.pit(_home.x, _home.z) else Game.player.global_position # so what it carried isn't lost
	_die()

## Ran headlong into a pillar.
func _stagger() -> void:
	_move = ""
	_art = {}
	state = "chase"
	_cd = 1.0
	stun = 3.2
	if form == "goblin_chieftain":
		Game.fx.warren(self, "dazed", stun)
		Game.fx.warlord_slam(global_position, 1.12)
	Game.fx.warlord(self, "dazed", stun)
	if form == "sandgoblin_chieftain": Game.fx.warlord_slam(global_position, 1.65)
	_mark_with("expose", 5.0)
	_push = Combat.dir(facing + PI) * 6
	Sfx.play("boom")
	Game.add_shake(0.5)
	Game.fx.burst(global_position + Vector3.UP * 2, ["#857a90", "#ffe08a"], 40, {"speed": 5.0, "up": 5.0, "size": 0.2})
	Game.pop(global_position + Vector3.UP * 3.2, "Dazed!", Color("#ffe08a"), 1.5)

func _walk(a: float, speed: float, delta: float) -> Vector3:
	facing = lerp_angle(facing, a, minf(1, delta * 10))
	speed *= haste * (1.35 if spurred > 0 else 1.0)
	if slow > 0: speed *= 0.4
	if def.move == "hop":
		_hop = fmod(_hop + delta * 1.6, 1.0)
		if _hop < 0.15 or _hop > 0.85: return Vector3.ZERO
		speed *= 1.4
	return Combat.dir(facing) * speed

func _physics_process(delta: float) -> void:
	if mirrored: _show(delta)
	else: Net.speak("mob", global_position, _live.bind(delta))
	# Local trail from actual travel on both host and mirrors. No packet per ridge.
	if id in WORMS and alive() and visible:
		if not buried() or state=="windup":
			_wake_at = Vector3.INF
		elif global_position.distance_squared_to(_wake_at) > .38:
			Game.fx.worm("wake", global_position, 0.0, .48, false, facing)
			_wake_at = global_position

func _live(delta: float) -> void:
	if _dead > 0:
		_dead += delta
		if _dead > 0.45: visible = false
		else:
			doll.flash(maxf(0.0, .82-_dead*5.5))
			doll.dissolve(smoothstep(.06, .45, _dead))
			doll.tick(delta, facing, global_position.y)
		return
	_tend()
	if def.has("part"): return _head(delta)
	if def.has("heads"): return _conduct(delta)
	_think -= delta
	if _think <= 0 or not is_instance_valid(foe) or foe.is_queued_for_deletion():
		_think = 0.4
		foe = _choose()
	var p := foe
	if not p: return
	var at := global_position
	var far := Combat.flat_dist(at, p.global_position)
	visible = Game.player != null and Combat.flat_dist(at, Game.player.global_position) < 70
	if far >= 70 and not visible: return
	_cd -= delta
	_t -= delta
	_hurt -= delta
	slow -= delta
	_spry -= delta
	_pulse -= delta
	warded -= delta
	spurred -= delta
	_next_art -= delta
	for i in _rest.size(): _rest[i] -= delta
	_suffer(delta)
	if _dead > 0: return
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
				if zone.has("walk"): go = _patrol(delta)
				elif zone.has("face"): facing = lerp_angle(facing, zone.face, minf(1, delta * 3)) # on guard
				elif _t <= 0 and not def.has("still"):
					state = "walk" if state == "idle" else "idle"
					_t = randf_range(1, 3.2)
					_dir = Combat.angle_to(at, _home) if from_home > 6 else randf() * TAU
				if state == "walk" and not zone.has("walk") and not zone.has("face"): go = _walk(_dir, def.speed * 0.4, delta)
				var found := _look_about(delta)
				if found:
					foe = found
					state = "chase"
					_alerted = Game.time
					noticing = 0.0
					_gone = 0.0
					if def.has("still"): Game.fx.burst(at + Vector3.UP * 0.8, ["#6fae52", "#e8c88a"], 16, {"up": 4.0})
					_cd = 0.4
					Game.pop(at + Vector3.UP * 1.9, "!", Color("#ffd23d"), 1.4)
			"chase":
				if air > 0.5 and def.has("ceiling"): # letting go
					if _ready_at == 0.0:
						Game.fx.jade("mark", Vector3(at.x, at.y, at.z), 0.0, 1.5, maxf(0.2, air / DROP), element())
						Sfx.play("growl")
					_ready_at = Game.time
					_cd = 0.3
					facing = to_player
				elif zone.has("horn") and not zone.has("blown"):
					zone.blown = true
					Game.delve.horn(self)
				# Hitting it keeps it coming, wherever you lead it. Otherwise it gives up in time.
				var angry := Game.time - _seen < GRUDGE
				if p.hidden() and Game.time - _seen > 3.0 and far > 3.0 and not _sees(p): _gone += delta # crawl out of sight and it loses you
				else: _gone = 0.0
				if _gone > 3.0:
					state = "home"
					_seen = -99.0
					_gone = 0.0
					Game.pop(at + Vector3.UP * 1.9 * girth(), "?", Color("#cfe6ff"), 1.4)
				elif p.dead > 0 or far > 66 or (not angry and (from_home > CHASE * zone.get("leash", zone.r + 16) or far > minf(60, CHASE * def.aggro * 2))):
					state = "home"
					_burst = 0.0
				elif def.has("arts") and far < 16 and _pick_art(far):
					facing = to_player
				elif def.has("boss") and _cd <= 0 and _pick_move(far):
					state = "windup"
					facing = to_player
				elif def.has("shoots") and far < def.shoots.keep: # back off while drawing
					go = Combat.dir(to_player + PI) * def.speed * (0.4 if slow > 0 else 0.8)
					facing = to_player
					if _cd <= 0 and _may_strike(): _draw_bead()
				elif def.has("team") and not def.has("shoots") and far < def.reach + 1.2 and (_cd > 0.3 or not _may_strike()) and _post(far) != null:
					go = _walk(Combat.angle_to(at, _post(far)), def.speed * 0.8, delta) # slide round to a flank while someone else has a go
					facing = to_player
				elif far < def.reach and _cd <= 0 and not def.has("boss") and (not def.has("shoots") or _sees(p)) and _may_strike():
					facing = to_player
					_draw_bead()
				elif far > def.reach * grow * 0.75 or (def.has("shoots") and not _sees(p)):
					var way := to_player
					var post: Variant = _post(far) if def.has("team") and not def.has("shoots") else null
					if post != null: way = Combat.angle_to(at, post)
					go = _walk(way + (_side * 1.25 if _detour > 0 else 0.0), _pursue(far, delta) if def.has("pursuit") else float(def.speed), delta)
				else: facing = lerp_angle(facing, to_player, minf(1, delta * 8))
				if state == "windup":
					if _burst > 0: _t *= 0.6
					_windup_time = _t
			"windup":
				anim = "attack"
				frame = clampi(int(4.0 * (1.0 - _t / _windup_time)), 0, 3)
				if form in ["alpha_wolf", "sphinx", "sandgoblin_chieftain", "goblin_chieftain"]:
					var keys: Array
					match form:
						"alpha_wolf": keys = ALPHA_POSES.get(_move, [0, 1, 2, 3])
						"sphinx": keys = Fx.SphinxArt.POSES.get(_move, [0, 1, 2, 3])
						"goblin_chieftain": keys = Fx.WarrenArt.POSES.get(_move, [0, 1, 2, 3])
						"sandgoblin_chieftain": keys = Fx.WarlordArt.POSES.get(_move, [0, 1, 2, 3])
					frame = keys[clampi(int(keys.size() * (1.0 - _t / _windup_time)), 0, keys.size()-1)]
				if def.has("burrow") and _move in SPITS: frame = 6 + int(Game.time * 7) % 2
				if id in ["cactoid","vulture"]:
					var prep := 1.0-_t/_windup_time
					if _move=="gust": frame = [0,1,2,3,3,3,3,4,5,6][clampi(int(prep*10),0,9)]
					elif _move=="leap": frame = mini(3,int(prep*6))
					elif _move=="volley": frame = mini(2,int(prep*4))
				if id=="sandgoblin_ranger" and _move=="rain":
					frame = clampi(int((_windup_time-_t)*10),0,5)
				if id=="sand_worm" and _move=="ripple":
					# It is already vulnerable throughout this cast.
					frame = 6 if _t > .48 else (7 if _t > .2 else 4)
				if buried() and _pulse <= 0:
					_pulse = 0.08
					Game.fx.burst(at + Vector3(randf_range(-1.6, 1.6), 0.2, randf_range(-1.6, 1.6)), ["#e8c88a", "#c98f50"], 2, {"speed": 0.8, "up": 3.0, "size": 0.16})
				if id=="sandgoblin_rogue" and not _art and _again==0:
					# Circle the first contact, using normal collision and pit checks.
					var u := clampf(1.0-_t/_windup_time,0,1)
					var pivot := _mark
					pivot += (p.global_position-_mark).limit_length(.9)
					var dest := pivot+Combat.dir(_flank+PI*smoothstep(0,.94,u))*1.12
					go = ((dest-at)/delta).limit_length(16.0)
					facing = to_player
					frame = mini(3,int(4*u))
				elif _t > 0.16 and not def.has("burrow") and not _move in LOCKED: facing = lerp_angle(facing, to_player, minf(1, delta * 7)) # tracks you until the last moment
				if _t <= 0:
					state = "strike"
					_winded = maxf(_winded, 1.5)
					_t = strike_seconds(def, _move)
					_strike_time = _t
					frame = 6 if _move=="gust" else 4
					_landed = _move in CASTS or _move in ["gourd", "lash", "jet", "meteors", "furrow", "breath", "embers", "buffet", "cleave", "rush", "howl", "moonfall", "slam", "gaze", "pounce", "leap", "volley", "gust", "ripple", "vanish", "rain", "rally", "ward"] or def.has("burrow") or def.has("shoots")
					_strike_from(at)
				elif _burst > 0: # snaps at your heels without breaking stride
					go = Combat.dir(facing) * minf(Vector2(p.velocity.x, p.velocity.z).length() + 1.5, 14.0)
			"strike":
				anim = "attack"
				frame = 4 if _t > _strike_time * 0.5 else 5
				if id=="vulture" and _move=="gust": frame = 6
				if (form == "alpha_wolf" and _move == "rush") or (form in ["sandgoblin_chieftain","goblin_chieftain"] and _move == "charge"):
					anim = "move"
					frame = int((_strike_time - _t) * 32) % 10
				if id=="sandgoblin_tank" and _move=="leap":
					frame=5
				elif _move in ["pounce", "leap"]:
					var k := 1.0 - maxf(_t, 0) / _strike_time
					if id=="vulture":
						# Launch from the hovering windup and accelerate down into the mark.
						air = (def.fly+.5)*(1-k*k) + sin(k*PI)*1.4
					else: air = sin(k * PI) * 2.6
					go = Combat.dir(Combat.angle_to(at, _mark)) * minf(24, Combat.flat_dist(at, _mark) / maxf(_t, delta))
				elif _move == "whirl":
					frame = (6 if form == "sandgoblin_chieftain" else 4) + int(_t * 14) % 2
					go = Combat.dir(to_player) * minf(5.0 * haste, far * 3.0)
					facing += delta * 19
					if _pulse <= 0:
						_pulse = 0.35
						_landed = false
						if form != "sandgoblin_chieftain": Game.fx.arc(at + Vector3.UP * 0.8 * grow, 0, 1.9 * girth(), 360, Color("#ffe0a8"), 0.25, 0.6)
						Sfx.play("heavy")
				elif id=="sandgoblin_rogue" and not _art:
					go = Combat.dir(facing)*minf(14.0,maxf(0,far-.91)/delta) if not _landed else Vector3.ZERO
				elif _art and _move != "barrel": pass
				else: go = Combat.dir(facing) * (0.0 if _move in ["meteors", "furrow"] or _move in CASTS else 28.0 if _move == "rush" else 0.0 if _landed and (_move in ["breath", "embers", "buffet", "cleave", "howl", "moonfall", "slam", "gaze"] or def.has("shoots") or def.has("burrow")) or def.has("burst") else (15.0 if _move in ["charge", "barrel"] else maxf(def.get("lunge", 5), 17.0 if _burst > 0 else 0.0)) * (1.0 if grow == 1.0 else 1.3))
				if not _landed:
					for h in Net.heroes():
						if Combat.flat_dist(at, h.global_position) < (1.75 if _move == "whirl" else 1.25) * girth() and absf(h.global_position.y - at.y) < 1.2 * grow and h.hurt(might() * randf_range(0.9, 1.1), at, def.level, element()):
							if id=="sandgoblin_rogue":
								Game.fx.band(self,"pierce",h.global_position,.21)
								Sfx.play("hit")
							if not _landed and id=="sandgoblin_tank": Game.add_shake(.24)
							if not _landed and form == "goblin_chieftain":
								_warlord_impact(h.global_position, 1.0 if _move=="charge" else .8)
							if not _landed and form == "sandgoblin_chieftain":
								var weight := (.8 if _move == "whirl" else 1.0) * (1.0 + .52*(grow-1))
								_warlord_impact(h.global_position, weight)
							_landed = true
				if _t <= 0:
					if _move == "pounce":
						if form == "alpha_wolf": Game.fx.alpha("pounce_hit", at, facing, def.boss.slam * .75, .4)
						_slam(def.boss.slam * .75)
					if _move == "leap": _slam(_art.radius)
					air = 0.0 if _move in ["pounce", "leap"] else air
					if _again > 0: # straight into the next cut
						_again -= 1
						state = "windup"
						_t = def.windup * 0.6
						if id=="sandgoblin_rogue":
							_t = .44
							_mark = p.global_position
							_flank = Combat.angle_to(_mark,at)
							Game.fx.band(self,"knife",at,_t)
						_windup_time = _t
						facing = to_player
					else:
						state = "recover"
						_t = recovery_seconds(def) if not _art or _move in ["leap", "barrel"] else 0.12
						if id=="sand_worm" and _move=="ripple": Game.fx.worm("sink", at, 0.0, .36)
						if _move == "vanish": _cd = 0.0
						if _burst > 0:
							_burst = 0.0
							_winded = def.pursuit.rest
			"recover":
				anim = "attack"
				frame = 6 + clampi(int(3.0 * (1.0 - _t / RECOVERY)), 0, 2)
				if def.has("burrow"):
					frame = 8 if _t < .25 else 6 + int(Game.time * 5) % 2
					if id in WORMS and _move!="ripple" and _t<=.25 and _t+delta>.25:
						Game.fx.worm("sink", at, 0.0, .54)
				if _t <= 0:
					state = "chase"
					_cd = 0.0 if _move == "vanish" else def.cooldown / haste * (1.5 if ailing("air") else 1.0) * (0.65 if spurred > 0 else 1.0) * randf_range(0.8, 1.2) * (0.6 if def.has("boss") and hp < def.hp * 0.33 else 1.0)
					_move = ""
					_art = {}
			"spent":
				anim = "spent"
				frame = int(Game.time * 2.0) % 2
				if _t <= 0:
					hp = def.hp * 0.5
					Game.pop(at + Vector3.UP * 2.4 * grow, "Its layer grows back", Color("#ffb08a"), 1.1)
					_wake()
			"drink":
				anim = "drink"
				frame = clampi(int(8.0 * (1.0 - _t / DRINK)), 0, 7)
				facing = lerp_angle(facing, to_player, minf(1, delta * 4))
				if frame in [3, 4, 5] and _pulse <= 0:
					_pulse = 0.12
					Game.fx.burst(at + Vector3.UP * 2.6, ["#b6ff6a"], 3, {"grav": 4.0, "speed": 0.8, "up": 1.0})
				if _t <= 0: _swell()
			"home":
				go = _walk(Combat.angle_to(at, _home), def.speed * 1.2, delta)
				if get_real_velocity().length() < 1.0: _lost += delta # wedged behind something
				if _lost > 4 or (far > 45 and from_home > 12):
					global_position = _home + Vector3.UP * 0.2
					reset_physics_interpolation()
				if from_home < 1.5:
					_lost = 0.0
					state = "idle"
					_t = 1
	if state in ["walk", "chase", "home"] and (go or (def.move == "hop" and far > def.reach * 0.75)) and anim == "idle":
		anim = "move"
		if def.move == "hop": frame = mini(9, int(_hop * 10))
	for m in Game.mobs if state != "spent" else []: # don't stack up
		if m != self and m.alive():
			var gap := at - m.global_position
			gap.y = 0
			if gap.length_squared() < 1 and gap.length_squared() > 0.0001: go += gap.normalized() * 1.6
	go += _push
	_push = _push.move_toward(Vector3.ZERO, delta * maxf(6, _push.length() * 7))
	var next := at + go * delta * 3
	if at.y < WorldMap.WATER + 2.0 and WorldMap.height(next.x, next.z) < WorldMap.WATER - 0.1: go = Vector3.ZERO # stays out of the water, but crosses above it
	if Game.delve and _push.length() < 4 and is_on_floor() and Game.delve.pit(at.x + go.x * delta * 4, at.z + go.z * delta * 4) and not Game.delve.pit(at.x, at.z): go = Vector3.ZERO # minds the edge, unless it's thrown over
	velocity = Vector3(go.x, velocity.y - 24 * delta if not is_on_floor() else -1.0, go.z)
	move_and_slide()
	var safe := WorldMap.keep_out(at, global_position)
	if safe != global_position:
		global_position = safe
		velocity.y = 0.0
	if Game.delve:
		if Game.delve.fallen(global_position, _home.y): return _plunge()
		if _move == "charge" and state == "strike" and is_on_wall() and Game.delve.pillar(global_position, facing): _stagger()
	if def.has("boss") and state != "home":
		_call_help()
		_turn()
	if def.has("fly") and not (state=="strike" and (_move=="pounce" or _move=="leap")):
		air = move_toward(air, 0.25 if state == "strike" and _move!="gust" else def.fly + (0.5 if state == "windup" else 0.18 * sin(Game.time * 2.2 + _home.x)), delta * (9.0 if state == "strike" else 3.0))
	if def.has("ceiling"):
		var up := air
		air = move_toward(air, def.ceiling if unaware() else 0.0, delta * (3.0 if unaware() else DROP)) if not (state == "strike" and _move == "leap") else air
		if up > 0.0 and air == 0.0 and not unaware():
			_ready_at = 0.0
			Sfx.play("thud")
			Game.fx.burst(at, ["#7ac04a", "#c8f0e0"], 12, {"speed": 3.0, "up": 2.5})
	if grow != _grow_to:
		grow = move_toward(grow, _grow_to, delta * 1.6)
		doll.size = grow * _scale()
	if _flip > 0:
		_flip = maxf(0, _flip - delta)
		doll.flip = _flip / 0.42 * TAU
	_toss = maxf(0.0, _toss - delta)
	doll.position.y = air + sin(_flip / 0.42 * PI) * 0.9 + (sin(_toss / _tossed * PI) * 1.5 if _toss > 0 else 0.0)
	if buried() and state != "windup" and go.length() > 1 and _pulse <= 0:
		_pulse = 0.1
		Game.fx.burst(at + Vector3.UP * 0.15, ["#e8c88a", "#c98f50"], 2, {"speed": 1.2, "up": 2.2, "size": 0.15})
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
	elif state == "windup" and not def.has("burrow"): doll.flash(0.25 + 0.25 * sin(Game.time * 30), Color("#ff4a3c"))
	elif shielded(): doll.flash(0.34 + 0.12 * sin(Game.time * 6), Color("#ffe08a"))
	elif warded > 0: doll.flash(0.3 + 0.1 * sin(Game.time * 8), Color("#8fe0ff"))
	elif spurred > 0: doll.flash(0.18 + 0.1 * sin(Game.time * 12), Color("#ffb14a"))
	elif slow > 0: doll.flash(0.35, Color("#7cc4ff"))
	else: doll.flash(0)
	if dormant(): frame = 0
	_show_senses(delta)
	_show_ails(delta)
	if superior and visible and _pulse <= 0:
		_pulse = 0.35
		Game.fx.burst(at + Vector3.UP * girth() * 0.8, ["#ffe08a", "#fff6cf"], 1, {"grav": -2.0, "speed": 0.5, "up": 1.2, "life": 0.8, "size": 0.1, "spread": 0.5})
	if id in WORMS and buried() and state!="windup":
		anim = "move"
		frame = -1
	if _flip > 0:
		anim = "move"
		frame = 2
	var pace := 0.4 if slow > 0 else (1.7 if _burst > 0 else haste)
	if anim == "move" and frame < 0 and def.move == "run":
		pace = Doll.stride(get_real_velocity(), def.speed, facing)
		if pace == 0: anim = "idle"
	doll.play(anim, frame, pace if pace != 0 else 1.0)
	doll.tick(delta, facing, global_position.y)

# ---------- What forest things leave behind ----------
const DROP := 15.0   ## how fast they come off a ceiling
const GOURD := 0.75  ## seconds it's in the air
var _ready_at := 0.0
## The tip of one of nine tails.
func _tail(n: int) -> Vector3:
	var k := (n - 4) / 4.0
	return global_position - Combat.dir(facing) * 2.0 + Combat.dir(facing + PI / 2) * k * 2.2 + Vector3.UP * (4.4 - absf(k) * 1.3)
## A Bruiser goes off a second after it drops.
const FUSE := 1.0
func _leave_mist(at: Vector3) -> void:
	var dmg := might() * 0.9
	var wide: float = def.mist
	var lv: int = def.level
	Game.fx.jade("mark", at, 0.0, wide, FUSE, "poison")
	Game.fx.burst(at + Vector3.UP, ["#8fe04a", "#d8ff9a"], 20, {"grav": -2.0, "speed": 1.5, "up": 2.0, "size": 0.2, "life": 1.0})
	Game.after(FUSE, func():
		Game.fx.jade("splash", at, 0.0, wide, 0.6, "poison")
		Sfx.play("boom")
		Game.add_shake(0.3)
		Net.zone("erupt", at, wide, dmg, lv, 0.0, "poison")
		_fog(at, wide, dmg * 0.3, lv))
## Poison that hangs about for a while.
static func _fog(at: Vector3, wide: float, dmg: float, lv: int) -> void:
	Game.fx.jade("cloud", at, 0.0, wide, 2.6, "poison")
	for i in 3: Game.after(0.8 * (i + 1), func(): Net.zone("erupt", at, wide * 0.92, dmg, lv, 0.0, "poison"))

# ---------- Xiangliu ----------
# Nine monsters and a body. The body (`_conduct`) decides who strikes and with what. Each head (`_head`) carries it out on the end of a neck,
# which world/jianmu.gd draws. Heads don't walk: they have a place in the ring, and go from there to wherever they're striking and back.
const NECK := 23.0           ## how far from the middle one can reach
const OPEN := 2.3            ## seconds a head stays down after a bite
var _aim: Node3D             ## who this head is going for
var _from := Vector3.ZERO
var _wait := 2.0
var _plan := 0
var _alone := 0.0         ## seconds with nobody near the pool
static func _rim() -> float: return WorldMap.land.POOL.y
func _perch() -> Vector3: # where it waits, weaving about
	var i: int = zone.get("head", 0)
	var a := deg_to_rad(i * 40 + 1) + sin(Game.time * 0.5 + i) * 0.09
	var P: Vector3 = WorldMap.land.POOL
	return P + Vector3(cos(a), 0, sin(a)) * (8.6 + 0.9 * sin(Game.time * 0.9 + i * 2.0)) + Vector3.UP * (0.25 + 0.8 * (i % 3) * 0.6 + 0.3 * sin(Game.time * 1.3 + i * 1.7))
func _heads() -> Array: return Game.mobs.filter(func(m): return m.def.has("part") and m.alive())
func _seen_by() -> bool:
	visible = Game.player != null and Combat.flat_dist(global_position, Game.player.global_position) < 70
	return visible

func _conduct(delta: float) -> void:
	_seen_by()
	var heads := _heads()
	var P: Vector3 = WorldMap.land.POOL
	var total := 0.0
	for m in heads: total += m.hp
	if heads.is_empty():
		if state != "idle": _die()
		return
	hp = maxf(1.0, def.hp * total / (heads[0].def.hp * def.heads))
	var here := Net.heroes().filter(func(h): return h.dead <= 0 and Combat.flat_dist(h.global_position, P) < 33 and h.global_position.y > P.y - 6)
	if here.is_empty():
		_wait = 1.5
		if Net.heroes().any(func(h): return Combat.flat_dist(h.global_position, P) < 45): _alone = 0.0
		else:
			for m in heads + [self]: if m.state != "idle": m.state = "idle"
			_alone += delta
			if _alone > 8.0 and (heads.size() < def.heads or hp < def.hp): # left in peace, it gets its heads back
				_alone = 0.0
				Game.delve._regrow.call_deferred(self)
	elif state == "idle":
		for m in heads + [self]: m.state = "chase"
		_wait = 2.2
		Sfx.play("roar")
		Game.add_shake(0.5)
	else:
		_wait -= delta
		if _wait <= 0: _order(heads, here)
	facing = lerp_angle(facing, Combat.angle_to(global_position, Game.player.global_position), delta)
	_hurt = 0.1 if heads.any(func(m): return m._hurt > 0) else 0.0
	doll.play("attack" if heads.any(func(m): return m._move == "tide" and m.state == "windup") else "idle", -1)
	if doll.anim == "attack": doll.play("attack", 3)
	doll.tick(delta, facing, global_position.y)

## The next thing it does, and how many heads do it together. Fewer heads means angrier ones.
const PLAN := ["bite", "jet", "bite", "spit", "bite", "jet", "tide", "bite", "spit", "bite", "brew"]
func _order(heads: Array, here: Array) -> void:
	var free := heads.filter(func(m): return m.state == "chase" and m.stun <= 0)
	var what: String = PLAN[_plan % PLAN.size()]
	if free.is_empty() or (what in ["tide", "brew"] and free.size() < mini(heads.size(), 2)):
		_wait = 0.4
		return
	_plan += 1
	var few := heads.size() <= 3
	var crew := 1 if heads.size() > 6 else 2 if not few else 3
	_wait = (2.5 if heads.size() > 6 else 2.1) if not few else 1.7
	match what:
		"tide": # all of them rear up, and the whole pool goes with them
			for m in free: m._begin("tide", here.pick_random())
			_tide()
			_wait = 4.2
		"brew": # one soaks you and the other poisons you
			var who: Node3D = here.pick_random()
			free.sort_custom(func(a, b): return Combat.flat_dist(a.global_position, who.global_position) < Combat.flat_dist(b.global_position, who.global_position))
			free[0]._begin("jet", who)
			if free.size() > 1: Game.after(0.75, func(): if is_instance_valid(free[1]) and free[1].alive() and free[1].state == "chase": free[1]._begin("spit", who))
			_wait += 1.0
		_:
			for i in mini(crew, free.size()):
				var who: Node3D = here[(_plan + i) % here.size()]
				var near: Mob = free.reduce(func(a, b): return a if b == null or (a != null and Combat.flat_dist(a.global_position, who.global_position) < Combat.flat_dist(b.global_position, who.global_position)) else b)
				free.erase(near)
				if i == 0: near._begin(what, who)
				else: Game.after(i * 0.45, func(): if is_instance_valid(near) and near.alive() and near.state == "chase" and is_instance_valid(who): near._begin(what, who))

## Two rings out from the middle: water, then poison. Jump them both, or jump one and only be wet.
const SURGE := 15.0
func _tide() -> void:
	var P: Vector3 = WorldMap.land.POOL
	Game.pop(P + Vector3.UP * 8, "The whole pool heaves! Jump", Color("#8fe8ff"), 1.6)
	Sfx.play("roar")
	var dmg := might() * 0.8
	for k in 2:
		var e: String = ["water", "poison"][k]
		Game.after(1.5 + k * 1.0, func():
			Sfx.play("splash")
			Game.add_shake(0.5)
			for i in 20: Game.after(i * 0.08, func():
				if not alive(): return
				var size := 7.0 + i * 0.08 * SURGE
				Game.fx.jade("wave", P, 0.0, size, 0.1, e)
				Net.zone("wave", P, size + 0.8, dmg, def.level, 0.0, e)))

func _begin(move: String, who: Node3D) -> void:
	_move = move
	_aim = who
	_from = global_position
	state = "windup"
	_t = {"bite": 1.0, "jet": 1.1, "spit": 0.9, "tide": 1.5}[move] * (0.8 if _heads().size() <= 3 else 1.0)
	_windup_time = _t
	_mark = _reachable(who.global_position)
	match move:
		"bite":
			_mark.y = Game.world.floor_at(_mark + Vector3.UP * 0.6)
			Game.fx.jade("mark", _mark, 0.0, 2.7, _t + 0.22, "poison")
			Sfx.play("growl")
		"jet":
			facing = Combat.angle_to(_level(), who.global_position)
			Game.fx.jade("lane", _level(), facing, 22.0, _t, "water")
		"spit":
			for n in 3:
				var at := _reachable(who.global_position + (Vector3.ZERO if n == 0 else Combat.dir(randf() * TAU) * randf_range(2.6, 4.5)))
				at.y = Game.world.floor_at(at + Vector3.UP * 0.6)
				_later(_t + 0.5 + n * 0.16, at, 2.5, 0.75)
				Game.after(_t, func(): if alive(): Game.fx.jade("gourd", global_position, 0.0, 1.0, 0.5 + n * 0.16, "poison", at))
## The same spot, but on a level with the rafts.
func _level() -> Vector3: return Vector3(global_position.x, _rim() + 0.1, global_position.z)
func _reachable(at: Vector3) -> Vector3:
	var P: Vector3 = WorldMap.land.POOL
	return P + (at - P).limit_length(NECK) if Vector2(at.x - P.x, at.z - P.z).length() > NECK else at

func _head(delta: float) -> void:
	if not _seen_by(): return
	_t -= delta
	_hurt -= delta
	slow -= delta
	_suffer(delta)
	if _dead > 0: return
	var p: Node3D = _aim if is_instance_valid(_aim) else Net.nearest(global_position, false)
	var to := _perch()
	var anim := "idle"
	var frame := -1
	var quick := 5.0
	if stun > 0:
		stun -= delta
		_t += delta
		to = global_position
		anim = "hurt"
		frame = 0
	else:
		match state:
			"idle", "chase", "walk", "home":
				if state != "idle": state = "chase"
				foe = Net.nearest(global_position)
				if p and state == "chase": facing = lerp_angle(facing, Combat.angle_to(global_position, p.global_position), minf(1, delta * 4))
				elif state == "idle":
					var P: Vector3 = WorldMap.land.POOL
					facing = lerp_angle(facing, Combat.angle_to(P, global_position), delta * 2)
			"windup":
				anim = "attack"
				var k := clampf(1.0 - _t / _windup_time, 0, 1)
				frame = clampi(int(k * 4), 0, 3)
				if _move == "bite":
					var back := Combat.dir(Combat.angle_to(_mark, _from))
					to = _from + back * 1.5 + Vector3.UP * (3.2 * minf(1, k * 1.6))
					facing = lerp_angle(facing, Combat.angle_to(global_position, _mark), minf(1, delta * 9))
				elif _move == "tide": to = _from.lerp(WorldMap.land.POOL, 0.25) + Vector3.UP * 3.6 * k
				elif _move == "jet": to = _level() + Vector3.UP * 0.2
				else:
					to = _from + Vector3.UP * 1.6
					if p: facing = lerp_angle(facing, Combat.angle_to(global_position, p.global_position), minf(1, delta * 6))
				if _t <= 0:
					state = "strike"
					_t = 0.22 if _move == "bite" else 0.45
					_strike_time = _t
					_from = global_position
					if _move == "jet":
						Game.fx.jade("beam", _level(), facing, 22.0, 0.5, "water")
						Sfx.play("splash")
						Game.add_shake(0.25)
						Net.zone("lane", _level(), 22.0, might() * 1.1, def.level, facing, "water")
					elif _move == "spit": Sfx.play("bolt")
			"strike":
				anim = "attack"
				frame = 4 if _t > _strike_time * 0.5 else 5
				if _move == "bite":
					global_position = _from.lerp(_mark + Vector3.UP * 0.1, clampf(1.0 - _t / _strike_time, 0, 1))
					to = global_position
				else: to = _from
				if _t <= 0:
					if _move == "bite": # down on the bamboo, with its teeth in it
						Game.fx.jade("splash", _mark, 0.0, 2.7, 0.55, "poison")
						Sfx.play("boom")
						Game.add_shake(0.35)
						Net.zone("erupt", _mark, 2.7, might() * 1.2, def.level, 0.0, "poison")
					state = "recover"
					_t = OPEN if _move == "bite" else 0.5
					_strike_time = _t
			"recover":
				anim = "attack"
				frame = 6 + clampi(int(3.0 * (1.0 - _t / _strike_time)), 0, 2)
				if _move == "bite":
					to = _mark + Vector3.UP * (0.1 + 0.06 * sin(Game.time * 9))
					if _t > 0.5: frame = 6
				if _t <= 0:
					state = "chase"
					_move = ""
	if not (state == "strike" and _move == "bite"): global_position = global_position.lerp(to, 1.0 - exp(-quick * delta * (0.5 if slow > 0 else 1.0)))
	air = 0.0
	doll.position.y = 0.0
	if _hurt > 0: doll.flash(0.75)
	elif state == "windup": doll.flash(0.25 + 0.25 * sin(Game.time * 30), Color("#ff4a3c") if _move == "bite" else Color("#5fb8ff") if _move == "jet" else Color("#a8ff6a"))
	else: doll.flash(0)
	_show_ails(delta)
	if superior and _pulse <= 0: _pulse = 0.35
	doll.play(anim, frame)
	doll.tick(delta, facing, WorldMap.height(global_position.x, global_position.z))

func _severed(at: Vector3) -> void:
	for m: Mob in Game.mobs: if m.def.has("heads"): m.helpers.merge(helpers) # whoever worked on a head worked on the whole of it
	var left_ := _heads().filter(func(m): return m != self).size()
	Game.fx.jade("sever", at, 0.0, 4.0, 0.9, "poison")
	Game.fx.burst(at + Vector3.UP, ["#e8455a", "#4fd0a0", "#a8ff6a"], 46, {"speed": 6.0, "up": 8.0, "size": 0.26, "life": 1.0})
	Sfx.play("roar")
	Game.add_shake(0.6)
	Game.pop(at + Vector3.UP * 3, "Severed!", Color("#ffd23d"), 1.6)
	if left_ in [6, 3, 1]:
		var news := ["%d heads left" % left_ if left_ > 1 else "One head left", {6: "Two heads attack at once", 3: "Three heads attack at once", 1: "The last head"}[left_], Color("#a8ffb0")]
		Game.banner.emit(news[0], news[1], news[2])
		Net.tell("banner", news, true)

# ---------- In someone else's party ----------
## A picture of one of the host's monsters. `follow` keeps it up to date.
static func mirror(kind: String, number: int, at: Vector3, spot := 0) -> Mob:
	var nodes := Life.NODES.keys()
	var m := Mob.new(kind, {"node": nodes[clampi(spot - 1, 0, nodes.size() - 1)]} if Monsters.ALL[kind].has("layers") else Delve.berth(spot - 1) if spot and WorldMap.in_dungeon() and spot <= WorldMap.info(WorldMap.id).MOBS.size() else {})
	m.mirrored = true
	m.nid = number
	m.dress(false)
	m.collision_mask = 0
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	Game.world.add_child(m)
	m.global_position = at
	m._to = at
	m.reset_physics_interpolation()
	Game.mobs.append(m)
	return m

func follow(at: Vector3, q: Dictionary) -> void:
	if _dead > 0: return
	if global_position.distance_to(at) > 7: # vanished and came back, or went home
		global_position = at
		_drift = Vector3.ZERO
		reset_physics_interpolation()
	elif _heard > 0.001: _drift = _drift.lerp((at - _to) / maxf(_heard, 0.05), 0.6).limit_length(26)
	_to = at
	_heard = 0.0
	hp = q.hp * def.hp
	facing = q.facing
	if unaware() and not q.state in ["idle", "walk"]: _alerted = Game.time
	state = q.state
	air = q.air
	grow = q.grow
	_flags = q.flags
	if superior != (_flags & 128 != 0):
		dress(not superior)
		doll.size = _scale()
		hp = q.hp * def.hp
	noticing = q.noticing
	_mask = q.ails
	stun = 1.0 if _flags & 4 else 0.0
	warded = 1.0 if _flags & 8 else 0.0
	spurred = 1.0 if _flags & 16 else 0.0
	slow = 1.0 if _flags & 32 else 0.0
	if _flags & 64: _hurt = 0.1
	doll.flip = q.flip
	doll.position.y = air
	if absf(grow - 1.0) > 0.02: doll.size = grow * _scale()
	doll.play(q.pose if doll.anims.has(q.pose) else "idle", clampi(q.frame, -1, doll.anims.get(q.pose, [0, 0, 1])[2] - 1), q.rate)

func _show(delta: float) -> void:
	if _dead > 0:
		_dead += delta
		doll.flash(maxf(0.0, 0.82 - _dead * 5.5))
		doll.dissolve(smoothstep(0.06, 0.45, _dead))
		if _dead > 0.45: queue_free()
	else:
		_heard += delta
		if _heard > 1.5: # too far away for the host to mention, or gone
			Game.mobs.erase(self)
			queue_free()
			return
		_hurt -= delta
		_tend()
		_show_senses(delta)
		_show_ails(delta)
		global_position = global_position.lerp(_to + _drift * minf(_heard, 0.15), 1.0 - exp(-16.0 * delta))
		if _hurt > 0: doll.flash(0.75)
		elif state == "windup" and not def.has("burrow"): doll.flash(0.25 + 0.25 * sin(Game.time * 30), Color("#ff4a3c"))
		elif shielded(): doll.flash(0.34 + 0.12 * sin(Game.time * 6), Color("#ffe08a"))
		elif warded > 0: doll.flash(0.3 + 0.1 * sin(Game.time * 8), Color("#8fe0ff"))
		elif spurred > 0: doll.flash(0.18 + 0.1 * sin(Game.time * 12), Color("#ffb14a"))
		elif slow > 0: doll.flash(0.35, Color("#7cc4ff"))
		else: doll.flash(0)
	doll.tick(delta, facing, global_position.y)

func drop_dead() -> void:
	if _husk: _husk.over()
	_husk = null
	doll.clear_marks()
	_dead = 0.001
	hp = 0.0
	if _senses: _senses.visible = false
	Game.mobs.erase(self)
	doll.play("hurt", 0)
