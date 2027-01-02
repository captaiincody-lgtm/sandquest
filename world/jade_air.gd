class_name JadeAir extends Node3D
## What moves in the Jadewood when nobody's touching it: shafts of light, steam, snow in the fox's glade, charms on the witches' wind,
## and the hot springs, which mend whoever stands in them.
const MEND := 0.05           ## share of your health a second
var _shafts: Array[MeshInstance3D] = []
var _rings := []             ## [node, speed]
var _steam := 0.0
var _soak := 0.0
var _told := false

func _ready() -> void:
	add_child(preload("res://world/jade_sound.gd").new())
	add_child(preload("res://world/jade_garden.gd").new())
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var spots := [[-84, 6, 3.4], [66, 36, 4.0], [10, 4, 4.4], [114, 112, 3.6], [-44, -66, 3.2], [-132, 6, 2.6], [-112, 92, 3.0], [33, 120, 2.6], [112, -108, 3.6]]
	for i in 26:
		var x := rng.randf_range(-140, 140)
		var z := rng.randf_range(-140, 140)
		if not WorldMap.near_cave(x, z): spots.append([x, z, rng.randf_range(1.3, 2.8)])
	for q in spots:
		var m := MeshInstance3D.new()
		var tube := CylinderMesh.new()
		tube.top_radius = q[2] * 0.55
		tube.bottom_radius = q[2]
		tube.height = 40
		tube.cap_top = false
		tube.cap_bottom = false
		tube.radial_segments = 9
		tube.rings = 0
		m.mesh = tube
		m.material_override = Fx.flat(Color("#f0ffb8", 0.085))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(q[0] + 4.0, WorldMap.height(q[0], q[1]) + 18.5, q[1] + 3.0)
		m.rotation = Vector3(-0.14, 0, 0.2)
		add_child(m)
		_shafts.append(m)
	# The Jadebrook basin is decorative and never grants spring healing.
	var pools := [[-96.5, 8.5, 2.05, 1.47]]
	pools.append_array(WorldMap.land.SPRINGS)
	for s in pools:
		var disc := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = s[2]
		c.bottom_radius = s[2]
		c.height = 0.02
		c.radial_segments = 18
		disc.mesh = c
		var mat := ShaderMaterial.new()
		mat.shader = load("res://world/pool.gdshader")
		mat.set_shader_parameter("tex", load("res://assets/tiles/water.png"))
		mat.set_shader_parameter("tint", Color("#6ff0dc"))
		disc.material_override = mat
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		disc.position = Vector3(s[0], s[3] if s.size() == 4 else WorldMap.height(s[0], s[1]) + 0.42, s[1])
		add_child(disc)
	var H := WorldMap.region("hollow")
	for q in [[H.x - 6, H.z + 3, 3.0, 9], [H.x + 10, H.z - 9, 2.4, 7], [H.x + 3, H.z + 15, 2.7, 8]]: # charms going round and round, by themselves
		var hub := Node3D.new()
		hub.position = Vector3(q[0], WorldMap.height(q[0], q[1]) + 2.6, q[1])
		var b := Shapes.Batch.new()
		for i in q[3]:
			var a: float = i * TAU / q[3]
			b.add("paper", Shapes.box(0.32, 0.95, 0.03), cos(a) * q[2], sin(i * 2.1) * 0.6, sin(a) * q[2], PI / 2 - a)
		var n := b.node()
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hub.add_child(n)
		add_child(hub)
		_rings.append([hub, 0.35 if _rings.size() % 2 else -0.5])

func _process(delta: float) -> void:
	if not Game.playing or not Game.player: return
	var p := Game.player
	var at := p.global_position
	for i in _shafts.size():
		_shafts[i].visible = Combat.flat_dist(_shafts[i].position, at) < 90
		if _shafts[i].visible: _shafts[i].material_override.albedo_color.a = 0.07 + 0.03 * sin(Game.time * 0.7 + i * 1.9)
	for q in _rings:
		q[0].rotation.y += q[1] * delta
		q[0].position.y += sin(Game.time * 1.3 + q[1] * 9) * delta * 0.14
	_steam -= delta
	if _steam <= 0:
		_steam = 0.07
		for s in WorldMap.land.SPRINGS:
			if Combat.flat_dist(Vector3(s[0], 0, s[1]), at) > 38 or randf() > 0.5: continue
			Game.fx.burst(Vector3(s[0] + randf_range(-0.7, 0.7) * s[2], WorldMap.height(s[0], s[1]) + 0.6, s[1] + randf_range(-0.7, 0.7) * s[2]), ["#dff8f0", "#ffffff"], 1, {"grav": -1.0, "speed": 0.3, "up": 0.9, "life": 2.2, "size": 0.3})
		var F := WorldMap.region("foxfire")
		if Combat.flat_dist(Vector3(F.x, 0, F.z), at) < 34: for i in 2: Game.fx.burst(Vector3(at.x + randf_range(-13, 13), at.y + 8, at.z + randf_range(-13, 13)), ["#ffffff", "#cfeaff"], 1, {"grav": 1.1, "speed": 0.5, "up": 0.0, "life": 3.6, "size": 0.12})
	_soothe(delta, p, at)

func _soothe(delta: float, p: Player, at: Vector3) -> void:
	var spring: bool = p.dead <= 0 and WorldMap.land.SPRINGS.any(func(s): return Vector2(at.x - s[0], at.z - s[1]).length() < s[2] - 0.2) and at.y < WorldMap.height(at.x, at.z) + 0.6
	if not spring or Game.mobs.any(func(m): return m.fighting() and m.foe == p):
		_soak = 0.0
		return
	_soak += delta
	if _soak < 0.5: return
	_soak -= 0.5
	if not _told and (Game.p.hp < Game.stats.hp or Game.p.res < Game.stats.res):
		_told = true
		Game.toast.emit("The hot spring mends you")
	Game.p.hp = minf(Game.stats.hp, Game.p.hp + Game.stats.hp * MEND * 0.5)
	Game.p.res = minf(Game.stats.res, Game.p.res + Game.stats.res * MEND * 0.5)
	Game.fx.burst(at + Vector3.UP * 0.5, ["#a8ffe8", "#ffffff"], 2, {"grav": -1.5, "speed": 0.7, "up": 1.4, "life": 0.9, "size": 0.1})
