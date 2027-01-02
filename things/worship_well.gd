class_name WorshipWell extends Thing
## A well with daylight at the bottom of it. Coins dropped here go to the gods, for everyone's good: see data/worship.gd.
const R := 1.35
const RIM := 0.95
var _shine := MeshInstance3D.new()
var _glow := OmniLight3D.new()
var _flare := 0.0

func _init() -> void:
	reach = R + 1.9
	dot = Color("#ffd25a")
	dot_size = 2

func _ready() -> void:
	var b := Shapes.Batch.new()
	b.add("paving", Shapes.cyl(R + 1.15, R + 1.05, 0.3, 16), 0, -0.14).add("paving", Shapes.cyl(R + 0.75, R + 0.65, 0.2, 16), 0, 0.12)
	for i in 12: # the ring, one block at a time
		var a := i * TAU / 12
		b.add("plaster", Shapes.box(0.74, RIM - 0.2, 0.42), cos(a) * R, 0.2, sin(a) * R, -a + PI / 2)
		b.add("gold", Shapes.box(0.78, 0.12, 0.5), cos(a) * R, RIM - 0.06, sin(a) * R, -a + PI / 2)
	for i in 4: # four thin columns and the crown they carry
		var a := i * TAU / 4 + PI / 4
		var x := cos(a) * (R + 0.1)
		var z := sin(a) * (R + 0.1)
		b.add("plaster", Shapes.cyl(0.13, 0.1, 2.5, 8), x, RIM, z).add("gold", Shapes.cyl(0.19, 0.15, 0.16, 8), x, RIM, z).add("gold", Shapes.cyl(0.14, 0.22, 0.2, 8), x, RIM + 2.4, z)
		b.add("gold", Shapes.cyl(0.05, 0.0, 0.7, 5), x, RIM + 2.95, z)
	for i in 16:
		var a := i * TAU / 16
		b.add("gold", Shapes.box(0.6, 0.24, 0.2), cos(a) * (R + 0.1), RIM + 2.6, sin(a) * (R + 0.1), -a + PI / 2).add("plaster", Shapes.box(0.56, 0.16, 0.26), cos(a) * (R + 0.1), RIM + 2.84, sin(a) * (R + 0.1), -a + PI / 2)
	b.add("lantern", Shapes.cyl(R - 0.16, R - 0.16, 0.04, 20), 0, RIM - 0.35)
	add_child(b.node())
	var cone := CylinderMesh.new() # the shine: widest at the top, where it has faded to nothing
	cone.bottom_radius = R * 0.72
	cone.top_radius = R * 1.5
	cone.height = 7.0
	cone.cap_bottom = false
	cone.cap_top = false
	cone.radial_segments = 20
	_shine.mesh = cone
	_shine.position.y = RIM + 3.1
	_shine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = preload("res://things/shine.gdshader")
	_shine.material_override = m
	add_child(_shine)
	_glow.light_color = Color("#ffd98a")
	_glow.omni_range = 8.0
	_glow.position.y = RIM + 0.9
	add_child(_glow)
	Game.world.pillar(position.x, position.z, R + 0.3, position.y - 1, position.y + RIM)

func label() -> String: return "Give to the gods"
func label_height() -> float: return RIM + 1.2
func interact() -> void: Game.altar_opened.emit()

## Coins went in. More of them make more light.
func thank(n: int, god: String) -> void:
	_flare = 1.0
	var at := global_position + Vector3.UP * (RIM + 0.1)
	Game.fx.burst(at, [Worship.GODS[god].ink, "#ffe9a8", "#ffffff"], clampi(16 + int(sqrt(n) / 20.0), 16, 80), {"grav": -2.5, "speed": R, "up": 5.0, "life": 1.4, "size": 0.16})
static func nearest() -> WorshipWell:
	for t in Game.things: if t is WorshipWell and Combat.flat_dist(t.global_position, Game.player.global_position) < t.reach + 2: return t
	return null

func _process(delta: float) -> void:
	if not Game.player or Combat.flat_dist(Game.player.global_position, global_position) > 60: return
	_flare = maxf(0.0, _flare - delta * 0.6)
	_glow.light_energy = 1.1 + 0.15 * sin(Game.time * 1.3) + _flare * 3.0
	_shine.material_override.set_shader_parameter("power", 0.5 + 0.06 * sin(Game.time * 1.3) + _flare * 0.6)
	if randf() < delta * (4.0 + _flare * 20):
		var a := randf() * TAU
		Game.fx.burst(global_position + Vector3(cos(a) * R * 0.6, RIM, sin(a) * R * 0.6), ["#ffe08a", "#fff6d0"], 1, {"grav": -1.1, "speed": 0.15, "up": 1.2, "life": 2.2, "size": 0.1})
