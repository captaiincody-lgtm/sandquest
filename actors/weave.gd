class_name Weave extends Node3D
## A synergy at work. One of these per form: see Synergies.FORMS. A friend's copy (`ghost`) only looks the part.
const Art := preload("res://actors/weave_art.gd")
var _art: Art

const KINDS := ["wave", "pool", "nova", "chain", "rain", "spikes", "vortex", "orbit", "brand", "beam", "aura", "seekers", "cloud", "keg", "mine", "bug"]

var opt := {}           ## for a skill: what each strike is, as Combat.strike takes it. Synergies use `parts`
var big := 1.0          ## how large, against its usual size
var life := 0.0         ## how long it lasts, if not as long as usual
var roll := 0.0         ## how fast it travels ahead
var hops := 5           ## enemies a chain can reach
var beat := 0.0         ## seconds between hops
var count := 8          ## drops in a rain
var skull := false      ## a keg with a skull on it
var form := ""
var focused := false
var facing := 0.0
var parts := {}         ## element -> damage of one strike
var boon := ""
var inks: Array = []
var owner_: Node3D      ## whoever it follows: you, or a friend
var target: Mob
var ghost := false
var t := 0.0
var _beat := 0.0
var _n := 0
var _hit := {}          ## monster -> when it was last struck
var _bits: Array[Node3D] = []
var _aims: Array = []

## Sets off the synergy in the weapon in this hand, if it holds one and it's rested.
static func trigger(p: Player, hand: String) -> void:
	if p.woven > Game.time: return
	var held := Hero.elements(hand)
	var s := Synergies.of(held.keys())
	if s.is_empty(): return
	p.woven = Game.time + Synergies.REST[mini(3, s.elements.size())]
	var m: Mob = p._aimed if is_instance_valid(p._aimed) and p._aimed.hittable() else Combat.aim(p.global_position, p.facing, 16)
	var share := 1.0 if s.forms.size() == 1 else Synergies.SPLIT
	var strength := {}
	for e in s.elements: strength[e] = (held[e] + Game.stats.atk * Synergies.FROM_ATTACK) * share
	if m or Game.mobs.any(func(q): return q.fighting() and Combat.flat_dist(q.global_position, p.global_position) < 20): bless(p, s.boon)
	Game.wove.emit(s)
	_begin(s.forms[0], p, m, strength, s.boon)
	if s.forms.size() > 1: Game.after(0.4, func(): if p.dead <= 0: _begin(s.forms[1], p, m if is_instance_valid(m) and m.hittable() else Combat.aim(p.global_position, p.facing, 16), strength, s.boon))

## The boons that land on you.
static func bless(p: Player, boon: String) -> void:
	match boon:
		"heal": p.mend(Game.stats.hp * 0.04)
		"shield": p.shield = maxf(p.shield, Game.stats.hp * 0.1)
		"surge": Game.p.res = minf(Game.stats.res, Game.p.res + Game.stats.res * 0.1)
		"haste", "fury", "guard": p.grant(boon, 4.0)

static func _begin(kind: String, p: Player, m: Mob, strength: Dictionary, gift: String) -> void:
	var at := p.global_position
	if kind in ["pool", "nova", "rain", "vortex", "brand"]: at = m.global_position if m else p.global_position + Combat.dir(p.facing) * 5.0
	at.y = Game.world.floor_at(at + Vector3.UP) if kind != "wave" else at.y
	var ink := strength.keys().map(Gems.ink_name)
	Net.speak("hero", at, func(): Net.tell("weave", [kind, at, p.facing, ink, {}], true))
	var w := _make(kind, at, p.facing, ink, p)
	w.target = m
	w.boon = gift
	for e in strength: w.parts[e] = strength[e] * Synergies.POWER[kind]
	Game.world.add_child(w)

## A skill in one of these shapes. more: big, life, roll, hops, beat, target
static func cast(kind: String, at: Vector3, angle: float, ink: Array, strike: Dictionary, more := {}) -> Weave:
	at.y = maxf(at.y, Game.world.floor_at(at + Vector3.UP)) if kind != "wave" else at.y
	var seen := more.duplicate()
	seen.erase("target")
	Net.speak("hero", at, func(): Net.tell("weave", [kind, at, angle, ink, seen], true))
	var w := _make(kind, at, angle, ink, Game.player)
	w.opt = strike
	w.target = more.get("target")
	w._shape(more)
	Game.world.add_child(w)
	return w
var _powder := false
var _mage := false
func _shape(more: Dictionary) -> void:
	_powder = more.get("powder",0)==1 and form in ["mine","keg"]
	_mage = more.get("mage",0)==1 and form in ["pool","cloud","vortex"]
	big = clampf(more.get("big", 1.0), 0.2, 3.0)
	life = clampf(more.get("life", 0.0), 0.0, 15.0)
	roll = clampf(more.get("roll", 0.0), 0.0, 12.0)
	focused = more.get("focused",0) == 1
	hops = more.get("hops", 5)
	beat = more.get("beat", 0.0)
	count = clampi(int(more.get("count", 8)), 1, 20)
	skull = more.get("skull", 0) == 1

static func show_friend(kind: String, at: Vector3, angle: float, ink: Array, who: Node3D, more := {}) -> void:
	var good := ink.filter(func(c): return c is String and Color.html_is_valid(c)).slice(0, 3)
	if good.is_empty(): return
	var w := _make(kind, at, angle, good, who)
	w.ghost = true
	for k in more: if not (more[k] is float or more[k] is int): return w.free()
	w._shape(more)
	Game.world.add_child(w)

static func _make(kind: String, at: Vector3, angle: float, ink: Array, who: Node3D) -> Weave:
	var w := Weave.new()
	w.form = kind
	w.position = at
	w.facing = angle
	w.inks = ink
	w.owner_ = who
	w.add_to_group("temporary")
	return w

func _physics_process(delta: float) -> void:
	Net.speak("", global_position, _step.bind(delta))
	if not is_instance_valid(_art) or is_queued_for_deletion(): return
	var points := {}
	for i in _bits.size():
		if _bits[i].visible: points[i] = to_local(_bits[i].global_position)
	_art.paint(t, points)

func _ready() -> void: Net.speak("", global_position, _open)

# ---------- Pictures ----------
func ink(i: int) -> Color: return Color(inks[i % inks.size()])
func _puff(at: Vector3, n := 14, o := {}) -> void: Game.fx.burst(at, inks, n, {"speed": 4.0, "up": 5.0, "size": 0.17, "life": 0.6}.merged(o, true))
## A strike coming up out of the ground.
func _spike(at: Vector3, r: float) -> void:
	_n += 1
	Game.fx.ring(at, r, ink(_n), 0.3)
	_puff(at + Vector3.UP * 0.2, 12, {"speed": r * 1.8, "up": 8.0})
	_burst(form, at, .48 if form == "spikes" else .38, big)

## A short piece of effect art, sized to the blow.
func _burst(kind: String, at: Vector3, sec: float, size: float) -> void:
	var a := Art.new(kind, inks)
	a.impact(at, sec)
	a.scale = Vector3.ONE * size

func _mesh(m: Mesh, c: Color, at := Vector3.ZERO, alpha := 1.0) -> MeshInstance3D:
	var k := MeshInstance3D.new()
	k.mesh = m
	k.material_override = Fx.flat(Color(c, alpha))
	k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.position = at
	add_child(k)
	_bits.append(k)
	return k
static func _ball(r: float) -> Mesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2
	m.radial_segments = 6
	m.rings = 3
	return m
static func _plate(r: float, inner := 0.0) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28:
		var a := Combat.dir(i * TAU / 28)
		var b := Combat.dir((i + 1) * TAU / 28)
		for v in [a * inner, a * r, b * r, a * inner, b * r, b * inner]: st.add_vertex(v)
	return st.commit()

func _tracker() -> Node3D:
	var point := Node3D.new()
	add_child(point)
	_bits.append(point)
	return point

func _open() -> void:
	if _powder:
		_art = Fx.PirateArt.new(form,inks)
		if form == "keg":
			_art.last = life
			_art.skull = skull
			_art.scale = Vector3.ONE * big
		add_child(_art)
	elif _mage:
		_art = Fx.MageArt.new(form,inks)
		add_child(_art)
		_art.scale = Vector3.ONE * big
	elif form in ["wave", "pool", "vortex", "orbit", "aura", "seekers", "brand", "beam"]:
		_art = Art.new(form, inks)
		add_child(_art)
		_art.scale = Vector3.ONE * big
		if form == "pool":
			var plate := CylinderMesh.new()
			plate.top_radius = 3.2
			plate.bottom_radius = 3.2
			plate.height = .02
			plate.radial_segments = 32
			var wash := MeshInstance3D.new()
			wash.mesh = plate
			wash.position.y = .055
			wash.material_override = Fx.flat(Color(ink(0),.26))
			wash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_art.add_child(wash)
	match form:
		"wave":
			rotation.y = facing
			Sfx.play("swing")
		"pool":
			_puff(global_position + Vector3.UP * 0.3, 26, {"speed": 6.0})
			Sfx.play("splash")
		"vortex": Sfx.play("swing")
		"orbit":
			for i in 3: _tracker()
		"aura", "brand", "chain": Sfx.play("spark")
		"seekers":
			for i in 5:
				var k := _tracker()
				k.top_level = true
				k.global_position = global_position + Vector3.UP * 1.1 + Combat.dir(facing + (i - 2) * 0.7) * 0.8
				_aims.append(null)
			Sfx.play("bolt")
		"cloud":
			if _mage: return
			for i in 11: _mesh(_ball(randf_range(0.8, 1.5) * big), ink(i), Combat.dir(i * 2.4) * (0.4 + i * 0.32) * big + Vector3.UP * randf_range(0.4, 1.5), 0.26)
			_mesh(_plate(4.5 * big, 4.25 * big), ink(0), Vector3.UP * 0.1, 0.6)
		"keg":
			var k := CylinderMesh.new()
			k.top_radius = 0.42
			k.bottom_radius = 0.42
			k.height = 1.0
			k.radial_segments = 9
			_mesh(k, ink(1), Vector3.UP * 0.55)
			for y in [0.25, 0.85]:
				var hoop := CylinderMesh.new()
				hoop.top_radius = 0.46
				hoop.bottom_radius = 0.46
				hoop.height = 0.09
				hoop.radial_segments = 9
				_mesh(hoop, Color("#3b3f4a"), Vector3.UP * y)
		"bug":
			_mesh(_ball(0.2), ink(1), Vector3(0, 0.2, -0.08))
			_mesh(_ball(0.13), ink(0), Vector3(0, 0.2, 0.18))
			for s in [-1, 1]: for i in 3:
				var leg := BoxMesh.new()
				leg.size = Vector3(0.3, 0.035, 0.035)
				_mesh(leg, ink(1), Vector3(s * 0.22, 0.12, 0.12 - i * 0.14))
			rotation.y = facing
		"mine":
			_mesh(_ball(0.3), ink(1), Vector3.UP * 0.1)
			_mesh(_ball(0.1), ink(0), Vector3.UP * 0.4)
		"beam": _beam()

func _beam() -> void:
	rotation.y = facing
	Game.add_shake(0.3)
	Sfx.play("boom")
	for k in 8: _puff(global_position + Combat.dir(facing) * (1 + k * 2) + Vector3.UP, 4)

# ---------- What it does ----------
func _sear(m: Mob, o := {}) -> void:
	if ghost or (opt.is_empty() and parts.is_empty()): return
	if opt:
		var hit := opt.duplicate()
		var a: float = o.get("a", facing)
		if o.has("pull"): hit.knock = o.knock
		return Combat.strike(m, hit, m.global_position - Combat.dir(a) * 2.0 - Vector3.UP * 0.1)
	o.boon = boon
	Combat.sear(m, parts, o)
## Everything within `r` of a spot. `rest` is how long before the same one can be struck again.
func _strike(at: Vector3, r: float, o := {}, rest := 99.0) -> void:
	if ghost: return
	for m: Mob in Game.mobs.duplicate():
		if not is_instance_valid(m) or not m.hittable() or Combat.flat_dist(at, m.global_position) > r + 0.4 * m.girth() or absf(m.global_position.y - at.y) > 3.0: continue
		if t - _hit.get(m, -99.0) < rest: continue
		if opt.has("once"): # several of these on the same ground burn no hotter than one
			if Game.time - m.get_meta(opt.once, -9.0) < 0.45: continue
			m.set_meta(opt.once, Game.time)
		_hit[m] = t
		var q := o.duplicate()
		if q.has("pull"): q.a = Combat.angle_to(m.global_position, at)
		elif not q.has("a"): q.a = Combat.angle_to(at, m.global_position)
		_sear(m, q)
func _every(sec: float, delta: float) -> bool:
	_beat -= delta
	if _beat > 0: return false
	_beat += sec
	return true

# A tight, repeatable pattern for Rain of Ruin. Ordinary gem rain still scatters.
static func rain_offset(index: int, size: float, clustered: bool) -> Vector3:
	if index == 0: return Vector3.ZERO
	var distance := (.55+.28*(index%3))*size/1.5 if clustered else randf_range(.8,3.4)*size
	return Combat.dir(index*2.4)*distance

func _step(delta: float) -> void:
	t += delta
	match form:
		"wave":
			var next := global_position + Combat.dir(facing) * 17 * delta
			var g := WorldMap.height(next.x, next.z)
			if t > 0.85 or g > next.y + 1.3 or not Game.world.ray(global_position + Vector3.UP * 0.9, next + Vector3.UP * 0.9).is_empty():
				_puff(global_position + Vector3.UP * 0.8, 16)
				return _end()
			next.y = maxf(next.y - delta * 6, g) if g > next.y - 3 else next.y
			global_position = next
			_strike(next, 2.0, {"a": facing, "knock": 3.0})
			if _every(0.04, delta): _puff(next + Vector3.UP * 0.7, 3, {"speed": 1.5, "up": 1.5, "spread": 1.2, "size": 0.14, "grav": 0.0})
		"pool":
			if _every(0.5, delta):
				_strike(global_position, 3.2 * big, {"slow": 0.8, "knock": 0.0}, 0.0)
				for i in 3: _puff(global_position + Combat.dir(randf() * TAU) * randf_range(0.4, 2.8) * big + Vector3.UP * 0.15, 3, {"speed": 0.8, "up": 3.0})
			if t > (life if life else 5.0): _fade()
		"nova":
			_burst("nova", global_position, .46, big)
			Game.fx.ring(global_position, 3.6 * big, ink(0), 0.4)
			Game.fx.ring(global_position + Vector3.UP * 0.4, 2.6 * big, ink(1), 0.35)
			_puff(global_position + Vector3.UP * 0.7, 36, {"speed": 9.0, "up": 7.0, "size": 0.2})
			Sfx.play("boom")
			Game.add_shake(0.3)
			_strike(global_position, 3.6 * big, {"knock": 4.0})
			queue_free()
		"chain":
			if not _every(beat if beat else 0.09, delta): return
			if ghost or _n >= hops: return _end()
			var from: Vector3 = owner_.global_position + Vector3.UP if _n == 0 else _aims[-1]
			var m: Mob = target if _n == 0 and is_instance_valid(target) and target.hittable() else Combat.near(from, 15.0 if _n == 0 else 7.0, _hit.keys().filter(func(q): return is_instance_valid(q)))
			if m == null: return _end()
			var to := m.global_position + Vector3.UP * (0.9 + m.air)
			Net.speak("hero", from, func(): Game.fx.bolt(from, to, ink(_n)))
			if opt.get("skill") == "chain_lightning":
				Net.speak("hero",to,Game.fx.mage.bind("chain_lightning",to,facing))
			_hit[m] = t
			_aims.append(to)
			_n += 1
			_sear(m)
		"rain":
			if _n >= count:
				if t > count * 0.19 + 0.38: queue_free()
				return
			if not _every(0.19, delta): return
			var at := global_position + rain_offset(_n,big,focused)
			at.y = Game.world.floor_at(at + Vector3.UP)
			if opt.get("skill") == "rain_of_ruin":
				Net.speak("hero",at,Game.fx.ranger.bind("rain_of_ruin",at,facing))
			_spike(at, 1.7 * big)
			Sfx.play("hit")
			_strike(at, 1.7 * big, {}, 0.0)
		"spikes":
			if _n >= 7:
				if t > 1.1: queue_free()
				return
			if not _every(0.07, delta): return
			var at := global_position + Combat.dir(facing) * (1.6 + _n * 1.9)
			at.y = Game.world.floor_at(at + Vector3.UP * 1.5)
			if opt.get("skill") == "earthsplitter":
				Net.speak("hero",at,Game.fx.fighter.bind("earthsplitter",at,facing))
			_spike(at, 1.6 * big)
			if _n % 2: Sfx.play("thud")
			_strike(at, 1.6 * big, {"knock": 2.0})
		"vortex":
			if roll:
				var next := global_position + Combat.dir(facing) * roll * delta
				var g := WorldMap.height(next.x, next.z)
				if absf(g - next.y) < 1.2 and Game.world.ray(global_position + Vector3.UP * 0.9, next + Combat.dir(facing) * 0.6 + Vector3.UP * 0.9).is_empty(): global_position = Vector3(next.x, lerpf(next.y, g, 0.3), next.z)
			if _every(0.4, delta): _strike(global_position, 4.4 * big, {"pull": true, "knock": 3.2}, 0.0)
			for i in 2:
				var a := t * 9 + i * PI
				_puff(global_position + Combat.dir(a) * (1.2 + fmod(t * 3 + i, 3.0)) + Vector3.UP * (0.3 + fmod(t * 2, 1.6)), 1, {"speed": 0.4, "up": 2.0, "grav": -1.0, "spread": 0.1})
			if t > (life if life else 2.5): _fade()
		"cloud":
			for i in _bits.size():
				_bits[i].position.y += sin(t * 1.3 + i * 2) * delta * 0.2
				_bits[i].rotation.y += delta * 0.3
			if _every(0.5, delta):
				_strike(global_position, 4.5 * big, {"knock": 0.0}, 0.0)
				for i in 2: _puff(global_position + Combat.dir(randf() * TAU) * randf_range(0.5, 4.0) * big + Vector3.UP * randf_range(0.3, 1.6), 3, {"speed": 0.5, "up": 1.0, "grav": -0.6, "life": 1.2})
			if t > (life if life else 8.0): _fade()
		"keg":
			_bits[0].scale = Vector3.ONE * (1.0 + 0.12 * absf(sin(t * t * 6.0)))
			if _every(0.3, delta):
				Game.fx.ring(global_position, 6.0 * big, ink(0), 0.28)
				if not ghost: for m: Mob in Game.mobs: if m.hittable() and not m.mirrored and not m.def.has("boss") and Combat.flat_dist(m.global_position, global_position) < 6 * big and Combat.flat_dist(m.global_position, global_position) > 1.4: m._push += Combat.dir(Combat.angle_to(m.global_position, global_position)) * 5
			if t > life: _go_off(6.0)
		"bug": # crawls to the nearest enemy, over whatever's in between
			var to := Combat.near(global_position, 16.0)
			if to:
				facing = rotate_toward(facing, Combat.angle_to(global_position, to.global_position), delta * 9)
				if not ghost and Combat.flat_dist(to.global_position, global_position) < 0.8 + 0.45 * to.girth(): return _go_off(2.1)
			rotation.y = facing
			var next := global_position + Combat.dir(facing) * (7.5 if to else 1.2) * delta
			if Game.world.ray(global_position + Vector3.UP * 0.4, next + Combat.dir(facing) * 0.3 + Vector3.UP * 0.4).is_empty(): global_position = next
			global_position.y = move_toward(global_position.y, Game.world.floor_at(global_position + Vector3.UP * 0.6), delta * 12)
			for i in 6: _bits[2 + i].rotation.y = sin(t * 30 + i * 2.1) * 0.5
			if t > life or (ghost and to and Combat.flat_dist(to.global_position, global_position) < 0.8 + 0.45 * to.girth()):
				if ghost: _end()
				else: _go_off(2.1)
		"mine":
			_bits[1].visible = fmod(t, 0.8) < 0.2
			if t > 0.5 and not ghost and Combat.near(global_position, 1.5) != null: return _go_off(2.8)
			if t > life or (ghost and t > 1.0 and Combat.near(global_position, 1.3) != null): _end()
		"orbit":
			if not _follow(): return
			for i in 3:
				_bits[i].position = Combat.dir(t * 4.2 + i * TAU / 3) * 2.2 + Vector3.UP * (0.9 + 0.15 * sin(t * 5 + i))
				_strike(_bits[i].global_position - Vector3.UP * 0.9, 0.8, {"knock": 1.5}, 0.55)
			if _every(0.07, delta): _puff(_bits[_n % 3].global_position, 1, {"speed": 0.4, "up": 0.4, "grav": 0.0, "spread": 0.1})
			_n += 1
			if t > 5: _fade()
		"brand":
			if is_instance_valid(target) and target.alive(): global_position = target.global_position
			if t > 0.9:
				var burst := Art.new("nova", inks)
				burst.scale = Vector3.ONE * (2.8 / 3.6)
				burst.impact(global_position, .38)
				Game.fx.ring(global_position, 2.8, ink(1), 0.4)
				_puff(global_position + Vector3.UP * 0.8, 34, {"speed": 8.0, "up": 8.0, "size": 0.21})
				Sfx.play("boom")
				Game.add_shake(0.35)
				_strike(global_position, 2.8, {"knock": 3.0})
				queue_free()
		"beam":
			if _n == 0:
				_n = 1
				if not ghost:
					for m: Mob in Game.mobs.duplicate():
						var off := m.global_position - global_position
						var ahead := off.dot(Combat.dir(facing))
						if m.hittable() and ahead > -0.5 and ahead < 16.5 and absf(off.dot(Combat.dir(facing + PI / 2))) < 1.1 + 0.4 * m.girth() and absf(off.y) < 3: _sear(m, {"a": facing, "knock": 4.0})
			if t > 0.3: queue_free()
		"aura":
			if not _follow(): return
			if _every(0.5, delta):
				_strike(global_position, 3.0, {"knock": 1.0}, 0.0)
				Game.fx.ring(global_position, 3.0, ink(int(t * 2)), 0.35)
			if t > 4: _fade()
		"seekers":
			for i in _bits.size():
				var b := _bits[i]
				if not b.visible: continue
				if t < 0.18:
					b.global_position += Vector3.UP * delta * 5
					continue
				if not is_instance_valid(_aims[i]) or not _aims[i].hittable():
					var taken := _aims.filter(func(q): return is_instance_valid(q))
					_aims[i] = Combat.near(b.global_position, 14, taken if i < 3 else []) # spread out first
					if _aims[i] == null: _aims[i] = Combat.near(b.global_position, 14)
				if _aims[i] == null:
					if t > 1.0: b.hide()
					continue
				var to: Vector3 = _aims[i].global_position + Vector3.UP * (0.8 + _aims[i].air)
				b.global_position = b.global_position.move_toward(to, delta * (9 + t * 14))
				if Engine.get_physics_frames() % 2 == 0: _puff(b.global_position, 1, {"speed": 0.3, "up": 0.3, "grav": 0.0, "spread": 0.05, "life": 0.3})
				if b.global_position.distance_to(to) < 0.5:
					_puff(to, 6)
					b.hide()
					_sear(_aims[i], {"knock": 1.0, "a": Combat.angle_to(global_position, to)})
			if t > 2.6 or not _bits.any(func(b): return b.visible): queue_free()

func _end() -> void: queue_free()
func _go_off(r: float) -> void:
	Net.speak("" if ghost else "hero", global_position, func(): Combat.blast(global_position, r * big, opt, inks[0], ghost))
	_end()
func _follow() -> bool:
	if not is_instance_valid(owner_) or owner_.dead > 0:
		queue_free()
		return false
	global_position = owner_.global_position
	return true
func _fade() -> void:
	set_physics_process(false)
	var tw := create_tween().set_parallel()
	if is_instance_valid(_art): tw.tween_property(_art, "scale", Vector3.ONE * 0.01, 0.25)
	else: for b in _bits: tw.tween_property(b, "scale", Vector3.ONE * 0.01, 0.25)
	tw.chain().tween_callback(queue_free)
