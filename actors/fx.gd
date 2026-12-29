class_name Fx extends Node3D
## Pixel-cube particles, slash arcs and ground rings.
const MAX := 500
var _p: Array[Dictionary] = []
var _mm := MultiMesh.new()

func _ready() -> void:
	Game.fx = self
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	var b := BoxMesh.new()
	b.size = Vector3.ONE
	_mm.mesh = b
	_mm.instance_count = MAX
	_mm.visible_instance_count = 0
	var n := MultiMeshInstance3D.new()
	n.multimesh = _mm
	n.material_override = flat(Color.WHITE, true)
	n.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 150, 400))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

static func flat(c: Color, vertex := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.vertex_color_use_as_albedo = vertex
	m.vertex_color_is_srgb = vertex
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func burst(at: Vector3, colors: Array, n := 10, o := {}) -> void:
	var spread: float = o.get("spread", 0.2)
	for i in n:
		if _p.size() >= MAX: return
		var a := randf() * TAU
		var s: float = randf_range(0.2, 1) * o.get("speed", 4.0)
		_p.append({"at": at + Vector3(randf_range(-spread, spread), randf_range(-spread, spread), randf_range(-spread, spread)), "v": Vector3(cos(a) * s, randf_range(0.2, 1) * o.get("up", 3.0), sin(a) * s), "c": Color(colors[i % colors.size()]), "s": o.get("size", 0.12) * randf_range(0.6, 1.3), "t": 0.0, "life": o.get("life", 0.5) * randf_range(0.6, 1.2), "g": o.get("grav", 12.0)})

func arc(at: Vector3, facing: float, radius: float, degrees: float, color: Color, life := 0.18, inner := 0.45) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28 if degrees > 300 else 12
	var half := deg_to_rad(degrees) / 2
	for i in n:
		var a := -half + i * half * 2 / n
		var b := a + half * 2 / n
		var p := func(q: float, d: float): return Vector3(sin(q) * d, 0, cos(q) * d)
		for v in [p.call(a, radius * inner), p.call(a, radius), p.call(b, radius), p.call(a, radius * inner), p.call(b, radius), p.call(b, radius * inner)]: st.add_vertex(v)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := flat(Color(color, 0.8))
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at
	m.rotation.y = facing
	add_child(m)
	var tw := m.create_tween().set_parallel()
	tw.tween_property(mat, "albedo_color:a", 0.0, life)
	tw.tween_property(m, "scale", Vector3.ONE * 1.06, life).from(Vector3.ONE * 0.85)
	tw.chain().tween_callback(m.queue_free)

func ring(at: Vector3, radius: float, color: Color, life := 0.4) -> void: arc(at + Vector3.UP * 0.25, 0, radius, 360, color, life, 0.82)

func clear() -> void: _p.clear()

func _process(delta: float) -> void:
	for i in range(_p.size() - 1, -1, -1):
		var p := _p[i]
		p.t += delta
		if p.t > p.life:
			_p.remove_at(i)
			continue
		p.v.y -= p.g * delta
		p.at += p.v * delta
		if p.g > 0:
			var h := WorldMap.height(p.at.x, p.at.z) + 0.05
			if p.at.y < h and h < p.at.y + 1.5:
				p.at.y = h
				p.v = Vector3(p.v.x * 0.6, p.v.y * -0.3, p.v.z * 0.6)
	_mm.visible_instance_count = _p.size()
	for i in _p.size():
		var p := _p[i]
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(0.001, p.s * (1 - pow(p.t / p.life, 3)))), p.at))
		_mm.set_instance_color(i, p.c)
