class_name GatherNode extends Thing
## A tree, ore vein, fishing spot or bush from Life.NODES. Used up when gathered, then grows back.
const DOTS := {"lumberjacking": "#ffb84a", "mining": "#e08a4c", "fishing": "#d9f6ff", "foraging": "#d9b3ff"}
var kind: String
var spec: Dictionary
var skill: String
var _live: Node3D
var _spent: Node3D
var _shape: CollisionShape3D
var _rings: Array[MeshInstance3D] = []
var _fish: MeshInstance3D
var _seed := randf() * 6
var standing := Basis()        ## a tree's size and turn
var trunk: CollisionShape3D    ## set when the tree already has one

func _init(k: String) -> void:
	kind = k
	spec = Life.NODES[k]
	skill = spec.skill
	reach = 4.2 if skill == "fishing" else 2.1
	dot = Color(spec.get("dot", DOTS[skill]))

func label() -> String: return Life.prompt(kind, rich)
func label_height() -> float: return 1.2 if skill in ["fishing", "foraging"] else 2.6

func _ready() -> void:
	var y := position.y
	var spent := Shapes.Batch.new()
	match skill:
		"lumberjacking":
			if not trunk:
				standing = Basis(Vector3.UP, _seed)
				trunk = Game.world.pillar(position.x, position.z, 0.42, y - 1, y + 3)
			_shape = trunk
			_live = MeshInstance3D.new()
			_live.mesh = Grove.mesh_of(kind)
			_live.basis = standing
			spent.add("bark", Shapes.cyl(0.36, 0.33, 0.5, 9), 0, -0.1, 0)
			spent.add("planks", Shapes.cyl(0.29, 0.29, 0.025, 9), 0, 0.4, 0)
			for i in 5:
				var a := TAU * i / 5
				spent.add("bark", Shapes.cyl(0.13, 0.16, 0.44, 5), cos(a) * 0.55, -0.06, -sin(a) * 0.55, a, 0, 0.87)
		"mining":
			var ore := "metal" if spec.has("tint") else ("sunsteel" if kind == "sunsteel" else "copper")
			var vein := Shapes.Batch.new()
			vein.add("rock", Shapes.blob(0.94, 0.84, 0), 0, 0.4, 0, _seed)
			vein.add("rock", Shapes.blob(0.51, 0.9, 0), 0.7, 0.21, 0.3, _seed * 2)
			for i in 6:
				var a := TAU * i / 6 + _seed
				var radius := 0.18 + 0.05 * (i % 2)
				vein.add(ore, Shapes.cyl(radius, radius * 0.72, 0.56, 5), cos(a) * 0.5, 0.63, -sin(a) * 0.5, a, 0, -0.52)
			vein.add(ore, Shapes.cyl(0.29, 0.2, 0.48, 5), 0, 0.92, 0, _seed)
			_live = MeshInstance3D.new()
			_live.mesh = vein.mesh({"metal": Shapes.tinted("metal", Color(spec.tint)), "rock": Shapes.tinted("rock", Color("#8f86a8"))} if spec.has("tint") else {})
			spent.add("rock", Shapes.blob(0.7, 0.4, 0), 0, 0.05, 0, _seed).add("rock", Shapes.blob(0.35, 0.5, 0), 0.7, 0.05, 0.3)
			_shape = Game.world.pillar(position.x, position.z, 0.8, y - 1, y + 1.3)
		"foraging":
			_live = MeshInstance3D.new()
			_live.mesh = World.plant_mesh(spec.get("plant", "sage"), 1.8, spec.get("tint", ""))
			_live.rotation.y = _seed
			_glimmer()
			for i in 5:
				var a := TAU * i / 5
				spent.add("pine", Shapes.cyl(0.047, 0.025, 0.26, 5), cos(a) * 0.08, -0.04, -sin(a) * 0.08, a, 0, -0.55)
		"fishing":
			position.y = WorldMap.WATER
			_live = Node3D.new()
			for i in 3:
				var r := MeshInstance3D.new()
				var t := TorusMesh.new()
				t.inner_radius = 0.85
				t.outer_radius = 1.0
				t.rings = 14
				t.ring_segments = 3
				r.mesh = t
				r.scale.y = 0.05
				r.material_override = Fx.flat(Color(0.93, 0.98, 1, 0.8))
				_live.add_child(r)
				_rings.append(r)
			_fish = MeshInstance3D.new()
			var fish := Shapes.Batch.new()
			fish.add("water", Shapes.blob(0.15, 0.82, 0), 0, 0, 0.08)
			fish.add("water", Shapes.blob(0.13, 0.77, 0), 0, 0, -0.07)
			fish.add("water", Shapes.cyl(0.12, 0.036, 0.18, 4), 0, 0, -0.33, 0, PI / 2)
			_fish.mesh = fish.mesh()
			_fish.material_override = Fx.flat(Color(spec.get("tint", "#7fb2c9")))
			_live.add_child(_fish)
	_spent = spent.node()
	_spent.visible = false
	_spent.scale = Vector3.ONE * standing.get_scale().x
	add_child(_live)
	add_child(_spent)

## A pool of light under a plant worth picking, a faint shaft over it, and a spark on top, so it stands out from the grass.
func _glimmer() -> void:
	var c := Color(dot)
	for q in [[Shapes.cyl(0.95, 0.95, 0.03, 14), 0.05, 0.42], [Shapes.cyl(0.62, 0.5, 2.5, 10), 0.05, 0.13], [Shapes.blob(0.11, 1.5, 0), 2.0, 1.0]]:
		var m := MeshInstance3D.new()
		m.mesh = Shapes.Batch.new().add("amber", q[0]).mesh({"amber": Fx.flat(Color(c.lightened(0.25), q[2]))})
		m.position.y = q[1]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 55.0
		_live.add_child(m)

func interact() -> void: if Life.allowed(kind): Game.player.gather(self, kind)

func nudge() -> void:
	if skill == "fishing": return
	if skill == "lumberjacking":
		_topple(create_tween(), [[0.025, 0.05], [-0.018, 0.06], [0.0, 0.06]])
		return
	var t := create_tween()
	for a in [0.05, -0.04, 0.02, 0.0]: t.tween_property(_live, "rotation:z", a, 0.05)

## Leans the tree away from whoever is chopping it. Steps are [radians, seconds].
func _topple(t: Tween, steps: Array, ease_in := false, by := Game.player.global_position) -> void:
	var away := Combat.dir(Combat.angle_to(by, global_position))
	var axis := Vector3.UP.cross(away).normalized()
	var from := 0.0
	for s in steps:
		var tw := t.tween_method(func(a: float): _live.basis = Basis(axis, a) * standing, from, s[0], s[1])
		if ease_in: tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		from = s[0]
		ease_in = false

## Down it goes: a creak, a crash, a bounce, and then it's gone.
func _timber(by: Vector3) -> void:
	var away := Combat.dir(Combat.angle_to(by, global_position))
	var tall := standing.get_scale().y * 3.6
	var near := Combat.flat_dist(Game.player.global_position, global_position) < 40
	if near: Sfx.play("creak")
	_shape.set_deferred("disabled", true)
	var t := create_tween()
	_topple(t, [[PI / 2 - 0.06, 1.05]], true, by)
	t.tween_callback(func():
		if not near: return
		Sfx.play("timber")
		Game.add_shake(0.3)
		for k in 4:
			var p := global_position + away * tall * (0.35 + k * 0.2)
			p.y = WorldMap.height(p.x, p.z) + 0.3
			Game.fx.burst(p, spec.chips + ["#d8c8a8"], 12, {"speed": 3.5, "up": 3.0, "size": 0.16, "spread": 0.7})
			if spec.has("leaves"): Game.fx.burst(p + Vector3.UP * 0.5, spec.leaves, 12, {"speed": 4.0, "up": 5.0, "size": 0.18, "life": 0.9, "grav": 5.0, "spread": 0.8}))
	t.tween_method(func(k: float): _live.position.y = sin(k * PI) * 0.16, 0.0, 1.0, 0.16)
	t.tween_interval(0.55)
	t.tween_property(_live, "scale", Vector3.ONE * 0.01, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func(): _live.visible = ready_to_use)

func finish() -> void:
	reward()
	var sec: float = spec.respawn * randf_range(0.9, 1.2)
	var better := randf() < Life.rich(Game.p.life[skill].lv)
	Net.took(key, sec, Game.player.global_position, better)
	use_up(sec, Game.player.global_position, better)
	if randf() < Life.wakes: Net.rouse(kind, Game.player.global_position.lerp(global_position, 0.5))
func reward() -> void:
	var l := spec
	var p := Game.player
	var lv: int = Game.p.life[skill].lv
	var times := Life.RICH if rich else 1
	var n := Life.harvest(lv, l.need, Devotion.perk("double:" + skill)) * times
	var at := p.global_position if skill == "fishing" else global_position + Combat.dir(Combat.angle_to(global_position, p.global_position)) * 0.7
	Loot.drop(_catch(n, at) if skill == "fishing" else (Gems.pick() if l.has("gems") and randf() < Gems.GEODE else l.item), _haul if skill == "fishing" else n, at, true)
	if skill == "mining": Gems.find(Gems.MINE, at)
	if l.get("item", "") in Items.RAW:
		var g := maxi(int(rich), Life.grade(lv, l.need, 4.0 if rich else 1.0))
		if g:
			Loot.drop(l.item, 1, at, true, g)
			Game.pop(p.global_position + Vector3.UP * 2.7, Items.title({"id": l.item, "plus": g}), Color("#ffe08a") if g == 1 else Color("#ffb0f4"), 1.0)
	Hero.gain_life(skill, l.exp * times)
	Game.pop(p.global_position + Vector3.UP * 2.1, "+%d %s" % [l.exp * times, Life.ALL[skill].name], Color("#a9ecc0"), 0.8)
	Sfx.play("gather")
	Game.fx.burst(global_position + Vector3.UP * 0.8, l.chips, 18)
func use_up(sec: float, from: Vector3, better := false) -> void:
	_next = int(better)
	ready_to_use = false
	back_at = Game.time + sec
	_spent.visible = true
	if _shine: _shine.visible = false
	if skill == "lumberjacking" and from.is_finite(): _timber(from)
	else: _live.visible = false
	if skill in ["mining", "lumberjacking"]: _shape.set_deferred("disabled", true)
	_wait(back_at)
func _wait(until: float) -> void: Game.after(until - Game.time, func(): if back_at == until and not ready_to_use: _regrow())

var _haul := 1
## Lands a fish: which kind, how long it is, and how many meals it makes. Returns its item.
func _catch(n: int, at: Vector3) -> String:
	var rare: bool = rich or randf() < Life.RARE_CATCH * (1.0 + Game.stats.find / 100.0)
	var item: String = spec.rare if rare else spec.item
	var k := (randf() + randf()) / 2.0 # most are middling
	if randf() < 0.05: k = randf_range(1.0, 1.25) # a monster
	var cm := roundi(lerpf(spec.cm[0], spec.cm[1], k))
	_haul = n + int(k > 0.7) + int(k > 1.0)
	var log_: Dictionary = Game.p.fish
	if not log_.has(item): log_[item] = {"n": 0, "best": 0}
	var record: bool = cm > log_[item].best and log_[item].n > 0
	log_[item].n += 1
	log_[item].best = maxi(log_[item].best, cm)
	var fish := Items.ALL[item].name.trim_prefix("Raw ") as String
	Game.pop(at + Vector3.UP * 2.6, "%d cm %s%s" % [cm, fish, ", your biggest" if record else ""], Items.color(item) if rare else (Color("#ffe08a") if record or k > 1.0 else Color.WHITE), 0.95)
	if rare or k > 1.0:
		Sfx.play("rare")
		Game.banner.emit(("A giant %s" if k > 1.0 else "%s") % fish, "%d cm. Cook it for something special" % cm if rare else "%d cm, enough for %d meals" % [cm, _haul], Items.color(item) if rare else Color("#ffe08a"))
	return item

func _regrow() -> void:
	if skill in ["mining", "lumberjacking"] and Combat.flat_dist(Game.player.global_position, global_position) < 1.4:
		back_at = Game.time + 1.0 # don't grow back on top of someone
		_wait(back_at)
		return
	reset()
	create_tween().tween_property(_live, "scale", standing.get_scale() if skill == "lumberjacking" else Vector3.ONE, 0.3).from(Vector3.ONE * 0.01)

var _next := -1          ## what grows back: 1 for Superior, 0 for ordinary
var _shine: Node3D
## The Superior kind is bigger, glitters, and has a ring of light around it.
func enrich(on: bool) -> void:
	rich = on
	scale = Vector3.ONE * (1.22 if on else 1.0)
	if on and not _shine:
		_shine = shine(0.9 if skill == "fishing" else 1.25, 0.6 if skill in ["fishing", "foraging"] else 2.2)
		add_child(_shine)
	if _shine: _shine.visible = on
	if on and _shine: for c in _shine.get_children(): if c is CPUParticles3D: c.emitting = true
static func shine(wide: float, tall: float) -> Node3D:
	var out := Node3D.new()
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = wide
	t.outer_radius = wide + 0.13
	t.rings = 20
	t.ring_segments = 3
	ring.mesh = t
	ring.scale.y = 0.2
	ring.position.y = 0.12
	ring.material_override = Fx.flat(Color("#ffe08a"))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out.add_child(ring)
	var p := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.3
	quad.material = Flair._paint(Flair.picture("sparkle", Color("#ffe08a")))
	p.mesh = quad
	p.amount = 9
	p.lifetime = 1.5
	p.direction = Vector3.UP
	p.spread = 10.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(wide, tall * 0.5, wide)
	p.position.y = tall * 0.55
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out.add_child(p)
	return out

func reset() -> void:
	# The first of the day comes out the same on every computer in the party. After that, whoever harvests it settles the next.
	enrich(_next == 1 if _next >= 0 else absi(hash("%s %d" % [key, Net.soil])) % 1000 < 40)
	_next = -1
	ready_to_use = true
	_live.visible = true
	_live.position.y = 0.0
	if skill == "lumberjacking": _live.basis = standing
	_spent.visible = false
	if _shape: _shape.disabled = false

func _process(_d: float) -> void:
	if skill != "fishing" or not ready_to_use: return
	for i in 3:
		var k := fmod(Game.time * 0.5 + i / 3.0 + _seed, 1.0)
		_rings[i].scale = Vector3(0.3 + k * 1.3, 0.05, 0.3 + k * 1.3)
		_rings[i].material_override.albedo_color.a = (1 - k) * 0.9
	var k := fmod(Game.time * 0.45 + _seed, 2.4)
	_fish.visible = k < 0.6
	_fish.position = Vector3(cos(_seed) * (k - 0.3) * 2, sin(k / 0.6 * PI) * 0.8 - 0.1, sin(_seed) * (k - 0.3) * 2)
	_fish.rotation = Vector3((k - 0.3) * 4, PI / 2 - _seed, 0)
