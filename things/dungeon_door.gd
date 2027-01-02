class_name DungeonDoor extends Thing
## The way into a place that's made afresh for every party. Listed in each map's DOORS. A dungeon's is the great ringed portal in the
## middle of town: press F there and the dungeon page opens. The mine has a timbered mouth, and the pyramid its front door.
var data: Dictionary
var info := {}
var kind := ""
var _mouth: MeshInstance3D
var _ring: Node3D
var _light := OmniLight3D.new()

func _init(d: Dictionary) -> void:
	data = d
	info = WorldMap.info(d.to)
	kind = WorldMap.kind(d.to)
	reach = 5.0 if kind == "dungeon" else 4.2
	dot = Color(info.INK[1]) if kind == "dungeon" else Color("#ff9a6b")
	dot_size = 2
	rotation.y = d.turn
func label() -> String: return ("Dungeon: %s" if kind == "dungeon" else "Enter %s") % info.NAME
func label_height() -> float: return 3.0
func interact() -> void:
	if kind == "mine": Game.travel.emit(data.to, info.START, info.FACE)
	else: Game.door_opened.emit(data.to)

func _ready() -> void:
	match kind:
		"dungeon": _portal()
		"mine": _timber()
		_:
			if data.to == "canopy": _rungs()
			else: _stone()

func _portal() -> void:
	_mouth = MeshInstance3D.new()
	_ring = Node3D.new()
	var b := Shapes.Batch.new()
	var goblins: bool = data.to == "warren"
	var jade: bool = data.to == "jianmu"
	var stone := "ruin" if goblins else "jade" if jade else "sandstone"
	# three round steps
	for i in 3: b.add("flagstone" if jade else "paving" if not goblins else "brick", Shapes.cyl(4.3 - i * 0.55, 4.2 - i * 0.55, 0.2, 20), 0, -0.1 + i * 0.2)
	for i in 12: b.add("gold" if not goblins else "bone", Shapes.box(0.26, 0.05, 0.7), sin(i * TAU / 12) * 3.55, 0.3, cos(i * TAU / 12) * 3.55, i * TAU / 12)
	# the ring, block by block
	for i in 18:
		var a := i * TAU / 18
		if absf(angle_difference(a, -PI / 2)) < 0.3: continue
		var big := 1.0 if i % 3 else 1.24
		b.add(stone, Shapes.box(0.95 * big, 0.98, 0.9 * big), cos(a) * 2.75, 3.1 + sin(a) * 2.75 - 0.49 * cos(a - PI / 2), 0.0, 0, 0, a - PI / 2)
	for s in [-1, 1]:
		b.add(stone, Shapes.box(1.3, 2.2, 1.5), s * 2.6, 0.4).add("gold", Shapes.box(1.38, 0.16, 1.58), s * 2.6, 2.1)
		if goblins: # horns, torches and teeth
			b.add("bone", Shapes.cyl(0.42, 0.26, 1.3, 7), s * 2.0, 5.5, 0, 0, 0, -s * 0.9).add("bone", Shapes.cyl(0.26, 0.02, 1.5, 7), s * 3.0, 6.15, 0, 0, 0, -s * 0.15)
			for k in 3: b.add("bone", Shapes.cyl(0.0, 0.13, 0.5, 5), s * (0.45 + k * 0.5), 5.05 - k * k * 0.14, 0.1)
		elif jade: # a dragon either side, and lanterns
			for k in 6: b.add("giantbark" if k % 2 else "lacquer", Shapes.blob(0.34 - k * 0.03, 0.9, 1), s * (1.0 + k * 0.42), 6.25 - k * k * 0.05 + 0.12 * (k % 2), 0.1)
			Jade.lantern(b, s * 3.9, 2.5, 1.5, 1.2)
		else: # wings either side of a sun
			for k in 4: b.add("gold" if k % 2 == 0 else "turquoise", Shapes.box(1.9 - k * 0.32, 0.2, 0.2), s * (1.5 - k * 0.12), 6.5 - k * 0.24, 0.1, 0, 0, s * 0.16)
		b.add("darkwood" if goblins else "lacquer" if jade else "sandstone", Shapes.cyl(0.14, 0.1, 2.3, 7), s * 3.9, 0, 1.5).add("gold", Shapes.cyl(0.16, 0.32, 0.3, 8), s * 3.9, 2.2, 1.5)
	if goblins: b.add("bone", Shapes.blob(0.62, 0.95, 1), 0, 6.1, 0.15).add("deepwood", Shapes.blob(0.16, 1, 0), -0.22, 6.05, 0.68).add("deepwood", Shapes.blob(0.16, 1, 0), 0.22, 6.05, 0.68)
	elif jade: Jade.roof(b, 0, 6.5, 0, 4.4, 2.6, 1.5, 0, 0.6)
	else: b.add("gold", Shapes.cyl(0.75, 0.75, 0.3, 18), 0, 6.55, -0.05, 0, PI / 2).add("turquoise", Shapes.cyl(0.42, 0.42, 0.4, 14), 0, 6.55, -0.1, 0, PI / 2)
	add_child(b.node())
	Game.world.harden(_moved(b))
	var ink: Array = info.INK
	var fire := Shapes.Batch.new()
	for s in [-1, 1]: fire.add("ember", Shapes.cyl(0.26, 0.03, 0.75, 6), s * 3.9, 2.45, 1.5)
	var flames := fire.node()
	flames.material_override = Fx.flat(Color(ink[2]))
	add_child(flames)
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 4.9
	_mouth.mesh = q
	_mouth.position.y = 3.1
	var m := ShaderMaterial.new()
	m.shader = load("res://things/dungeon_portal.gdshader")
	for i in 3: m.set_shader_parameter(["deep", "mid", "bright"][i], Color(ink[i]))
	_mouth.material_override = m
	_mouth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mouth)
	# signs that circle it
	_ring.position.y = 3.1
	for i in 8:
		var a := i * TAU / 8
		var rune := Shapes.Batch.new().add("gold", Shapes.box(0.16, 0.34, 0.06)).add("gold", Shapes.box(0.34, 0.1, 0.06), 0, 0.12 if i % 2 else 0.22).node()
		rune.material_override = Fx.flat(Color(ink[2]))
		rune.position = Vector3(cos(a) * 3.55, sin(a) * 3.55, 0.3)
		rune.rotation.z = a - PI / 2
		_ring.add_child(rune)
	add_child(_ring)
	var beam := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.bottom_radius = 1.5
	tube.top_radius = 2.4
	tube.height = 42
	tube.cap_top = false
	tube.cap_bottom = false
	tube.radial_segments = 14
	beam.mesh = tube
	beam.position.y = 27
	beam.material_override = Fx.flat(Color(Color(ink[1]), 0.13))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)
	_sign("DUNGEON", 8.45, 110, Color(ink[2]))
	_sign(info.NAME, 7.7, 84, Color.WHITE)
	_light.light_color = Color(ink[1]).lightened(0.2)
	_light.omni_range = 13
	_light.position = Vector3(0, 3, 2)
	add_child(_light)

func _sign(text: String, up: float, px: int, c: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = Kit.body() # the heading font's G reads as a Q
	l.font_size = px
	l.outline_size = 26
	l.pixel_size = 0.0085
	l.modulate = c
	l.outline_modulate = Kit.DARK
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = up
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(l)

## The same shapes where they really stand, for collision.
func _moved(b: Shapes.Batch) -> Shapes.Batch:
	var out := Shapes.Batch.new()
	for q in b.parts:
		var pts := PackedVector3Array()
		for p in q[1]: pts.append(transform * p)
		out.parts.append([q[0], pts] + q.slice(2))
	return out

func _hole(dark: Shapes.Batch, glow: Color) -> void:
	var hole := dark.node()
	hole.material_override = Fx.flat(Color("#07060c"))
	add_child(hole)
	_light.light_color = glow
	_light.omni_range = 9
	_light.position = Vector3(0, 2.6, 2.2)
	add_child(_light)
	Game.world.block(position.x, position.z, 3.0, 0.3, position.y - 1, position.y + 5, data.turn)

## A mine mouth: props, a cart on its rails and a lantern.
func _timber() -> void:
	var b := Shapes.Batch.new()
	for s in [-1, 1]:
		b.add("darkwood", Shapes.box(0.5, 4.6, 0.5), s * 2.75, -0.2, 0).add("darkwood", Shapes.box(0.3, 1.7, 0.3), s * 2.1, 3.1, 0, 0, 0, s * 0.8)
		b.add("rock", Shapes.blob(1.2, 1.1, 0), s * 3.6, 0.6, -0.9).add("rock", Shapes.blob(0.9, 1.0, 0), s * 3.3, 2.4, -1.1).add("rock", Shapes.blob(1.3, 0.9, 0), s * 2.0, 4.9, -1.2)
		b.add("metal", Shapes.box(0.09, 0.1, 6.0), s * 0.55, 0.06, 2.4)
	for i in 7: b.add("planks", Shapes.box(1.7, 0.08, 0.28), 0, 0.0, -0.3 + i * 0.85)
	b.add("darkwood", Shapes.box(7, 0.55, 0.6), 0, 4.2).add("planks", Shapes.box(2.6, 0.9, 0.16), 0, 4.95, 0.3).add("copper", Shapes.box(1.2, 0.12, 0.1), 0, 5.35, 0.42, 0, 0, 0.7).add("copper", Shapes.box(1.2, 0.12, 0.1), 0, 5.35, 0.42, 0, 0, -0.7)
	b.add("planks", Shapes.box(1.5, 0.8, 1.1), 3.9, 0.35, 2.3, 0.3).add("metal", Shapes.box(1.6, 0.12, 1.2), 3.9, 1.1, 2.3, 0.3)
	for q in [[3.6, 2.1], [4.2, 2.5], [3.9, 2.2]]: b.add("copper", Shapes.blob(0.34, 0.9, 0), q[0], 1.25, q[1])
	for s in [-1, 1]: b.add("metal", Shapes.cyl(0.24, 0.24, 0.12, 9), 3.9 + s * 0.5, 0.25, 2.85, 0.3, PI / 2)
	b.add("metal", Shapes.box(0.05, 0.6, 0.05), -1.6, 3.6, 0.35).add("lantern", Shapes.box(0.34, 0.44, 0.34), -1.6, 3.2, 0.35)
	add_child(b.node())
	_hole(Shapes.Batch.new().add("darkwood", Shapes.box(5.2, 4.3, 0.1), 0, 0, -0.5), Color("#ffc46a"))

func _stone() -> void: # the porch around it is part of the desert
	var b := Shapes.Batch.new()
	b.add("gold", Shapes.box(6.2, 0.2, 0.5), 0, 4.7, 0).add("paving", Shapes.box(6.2, 0.16, 2.6), 0, -0.08, 0.6)
	for s in [-1, 1]: b.add("turquoise", Shapes.box(0.2, 4.7, 0.5), s * 2.9)
	add_child(b.node())
	_hole(Shapes.Batch.new().add("darkwood", Shapes.box(6.0, 4.8, 0.1), 0, 0, -0.4), Color("#ff9a4a"))

## The foot of the Ladder Tree: a trunk as wide as a house with a doorway of roots, and the first few rungs somebody hammered in.
func _rungs() -> void:
	var b := Shapes.Batch.new()
	var was := Vector3(0, -1.5, -4.6)
	for i in 8:
		var at := Vector3(sin(i * 0.8) * 0.3, 2.0 + i * 5.0, -4.6 + cos(i * 0.9) * 0.3)
		Jade.strut(b, "giantbark", was, at, 4.3 - i * 0.14, 4.16 - i * 0.14, 14)
		was = at
	for i in 9:
		var a := PI / 2 + 0.62 + i * (TAU - 1.24) / 8
		var d := Vector3(cos(a), 0, sin(a))
		Jade.root(b, d * 3.4 + Vector3(0, 3.0, -4.6), d * (7.6 + i % 3) + Vector3(0, -0.6, -4.6), 1.1, 0.6)
	for s in [-1, 1]:
		Jade.strut(b, "giantbark", Vector3(s * 2.5, -0.4, 0.5), Vector3(s * 1.9, 3.2, -0.3), 0.6, 0.45, 7)
		Jade.strut(b, "giantbark", Vector3(s * 1.9, 3.2, -0.3), Vector3(0, 4.3, -0.4), 0.45, 0.4, 7)
		Jade.lantern(b, s * 1.5, 3.4, 0.5, 1.0)
	for i in 12: b.add("planks", Shapes.box(1.3, 0.14, 0.3), 2.5 + 0.12 * (i % 2), 4.4 + i * 1.3, -1.1 - 0.02 * i, 0.55, 0, 0.1 * sin(i * 2.0))
	b.add("planks", Shapes.box(2.4, 0.7, 0.14), 0, 4.75, 0.35, 0, 0, 0.05).add("gold", Shapes.cyl(0.0, 0.3, 0.45, 3), 0, 4.9, 0.44, 0, 0, 0)
	add_child(b.node())
	Game.world.harden(_moved(b))
	_hole(Shapes.Batch.new().add("darkwood", Shapes.box(3.6, 3.6, 0.1), 0, 0, -0.25), Color("#b8ff8a"))

func _process(delta: float) -> void:
	_light.light_energy = 1.8 + sin(Game.time * 2.6) * 0.3
	var p := Game.player
	if not p: return
	var d := Combat.flat_dist(p.global_position, global_position)
	if kind != "dungeon":
		if d < 36 and randf() < delta * 7: # cold air rolls out of it
			Game.fx.burst(global_transform * Vector3(randf_range(-2.2, 2.2), 0.2, 0.2), ["#8f86a8", "#b8b0cc"], 1, {"grav": -0.2, "speed": 0.7, "up": 0.4, "life": 1.5, "size": 0.2})
		return
	_ring.rotation.z = Game.time * 0.35
	if d < 46 and randf() < delta * 14: # drawn in from all round
		var a := randf() * TAU
		Game.fx.burst(global_transform * Vector3(cos(a) * 2.3, 3.1 + sin(a) * 2.3, 0.3), [info.INK[1], info.INK[2]], 1, {"grav": -0.5, "speed": 0.5, "up": 0.5, "life": 1.3, "size": 0.12})
