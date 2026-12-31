class_name Portal extends Thing
## A stone arch that leads to another map. Walk through it. Listed in each map's PORTALS.
var data: Dictionary
var _armed := false ## you have to step away once after arriving, so you don't bounce straight back
var _face := MeshInstance3D.new()

func _init(d: Dictionary) -> void:
	data = d
	ready_to_use = false
	dot = Color("#c79bff")
	dot_size = 2
	rotation.y = d.turn

func _ready() -> void:
	var b := Shapes.Batch.new()
	b.add("paving", Shapes.box(7.4, 0.3, 4.4), 0, -0.12, 0).add("sandstone", Shapes.box(6.4, 0.24, 3.2), 0, 0.14, 0)
	for s in [-1, 1]:
		b.add("sandstone", Shapes.box(1.25, 4.6, 1.35), s * 2.35, 0.3, 0).add("paving", Shapes.box(1.55, 0.6, 1.65), s * 2.35, 0.3, 0).add("paving", Shapes.box(1.5, 0.35, 1.6), s * 2.35, 4.7, 0)
		b.add("gold", Shapes.box(1.32, 0.14, 1.42), s * 2.35, 1.35, 0).add("gold", Shapes.box(1.32, 0.14, 1.42), s * 2.35, 4.1, 0)
		for i in 3: b.add("stonegem", Shapes.box(0.42, 0.42, 1.42), s * 2.35, 1.9 + i * 0.7, 0, 0, 0, PI / 4)
	b.add("sandstone", Shapes.box(6.6, 0.95, 1.5), 0, 5.05, 0).add("gold", Shapes.box(6.7, 0.16, 1.6), 0, 5.35, 0).add("sandstone", Shapes.box(4.4, 0.7, 1.3), 0, 6.0, 0)
	b.add("gold", Shapes.cyl(0.62, 0.62, 1.62, 14), 0, 5.55, -0.81, 0, PI / 2).add("stonegem", Shapes.cyl(0.4, 0.4, 1.72, 10), 0, 5.55, -0.86, 0, PI / 2)
	add_child(b.node())
	var q := QuadMesh.new()
	q.size = Vector2(3.6, 4.6)
	_face.mesh = q
	_face.position = Vector3(0, 2.6, 0)
	var m := ShaderMaterial.new()
	m.shader = load("res://things/portal.gdshader")
	_face.material_override = m
	_face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_face)
	var side := Vector2(cos(data.turn), -sin(data.turn)) * 2.35
	if not data.has("when"): for s in [-1, 1]: Game.world.pillar(position.x + side.x * s, position.z + side.y * s, 0.85, position.y - 1, position.y + 6)

func reset() -> void: _armed = false
func shut() -> bool: return data.has("when") and not Game.world.delve.did(data.when)

## Where you appear when you come out, and which way you face.
static func exit(map: String, id: String) -> Array:
	for q in WorldMap.info(map).PORTALS:
		if q.id == id: return [Vector2(q.x, q.z) + Vector2(sin(q.turn), cos(q.turn)) * 4.0, q.turn]
	return [WorldMap.info(map).START, 0.0]

func _process(delta: float) -> void:
	var p := Game.player
	if p == null: return
	if data.has("when"):
		visible = not shut()
		if not visible: return
	var d := Combat.flat_dist(p.global_position, global_position)
	if d > 3.0: _armed = true
	elif _armed and d < 1.5 and p.dead <= 0 and absf(p.global_position.y - global_position.y) < 3.0:
		_armed = false
		if data.has("leave"):
			var way := WorldMap.door(WorldMap.id)
			Game.travel.emit(way.map, WorldMap.doorstep(WorldMap.id), way.turn)
			return
		var out := exit(data.to[0], data.to[1])
		Game.travel.emit(data.to[0], out[0], out[1])
	if d < 40 and randf() < delta * 9: Game.fx.burst(global_position + Vector3.UP * randf_range(0.6, 4.4) + Vector3(cos(data.turn), 0, -sin(data.turn)) * randf_range(-1.6, 1.6), ["#c79bff", "#ffe6a8"], 1, {"grav": -0.6, "speed": 0.7, "up": 0.6, "life": 1.1, "size": 0.09})
