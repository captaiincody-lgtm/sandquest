class_name Fx extends Node3D
## Pixel-cube particles, slash arcs and ground rings.
const MAX := 500
var _p: Array[Dictionary] = []
var _mm := MultiMesh.new()

func _ready() -> void:
	Game.fx = self
	# Smoothing blends each cube toward whichever particle takes its slot next, which throws them across the map.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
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
	RenderingServer.multimesh_set_physics_interpolated(_mm.get_rid(), false)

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

# Layered crescents taper toward both ends. A boss warning keeps the exact
# damage radius throughout the windup, with a persistent bright outer rim.
static func _ribbon(st: SurfaceTool, angle: float, radius: float, inside: float, outside: float, color: Color, taper: bool) -> void:
	var count := 40 if angle >= TAU else 22
	for i in count:
		for corner in [0, 1, 3, 0, 3, 2]:
			var u := float(i + (corner >> 1)) / count
			var a := (u - 0.5) * angle
			var f := (0.04 + 0.96 * sin(PI * u)) if taper else 1.0
			var d := radius * (outside if corner & 1 else lerpf(outside, inside, f))
			st.set_color(color)
			st.add_vertex(Vector3(sin(a) * d, 0, cos(a) * d))

func arc(at: Vector3, facing: float, radius: float, degrees: float, color: Color, life := 0.18, inner := 0.45) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sweep := deg_to_rad(degrees)
	var warning := degrees == 360 and inner < 0.1
	var start := 0.96 if warning else lerpf(inner, 1.0, 0.72)
	_ribbon(st, sweep, radius, inner, start, Color(color, 0.23 if warning else 0.36), degrees < 360)
	_ribbon(st, sweep, radius, start, 1.0, color if warning else color.lightened(0.36), degrees < 360)
	if not warning:
		_ribbon(st, sweep, radius, inner * 0.83, inner * 0.9, Color(color, 0.7), degrees < 360)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := flat(Color(1, 1, 1, 0.94), true)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at
	m.rotation.y = facing
	add_child(m)
	var tw := m.create_tween().set_parallel()
	if warning:
		tw.tween_property(mat, "albedo_color:a", 0.6, life * 0.55)
		tw.tween_property(mat, "albedo_color:a", 1.0, life * 0.45).set_delay(life * 0.55)
	else:
		tw.tween_property(mat, "albedo_color:a", 0.0, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(m, "scale", Vector3.ONE, life).from(Vector3.ONE * (0.38 if degrees == 360 else 0.78)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(m.queue_free)

# A single mesh per flash, using narrow alternating rays for critical hits.
func impact(at: Vector3, crit: bool, guarded: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 10 if crit else 6
	var tint := Color("#8fddff" if guarded else ("#ffad37" if crit else "#ffdfab"))
	for i in count:
		var a := i * TAU / count + 0.24
		var ray := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-ray.y, ray.x, 0) * 0.065
		for v in [ray * 0.09 - side, ray * (0.46 if i % 2 else 0.86), ray * 0.09 + side]:
			st.set_color(tint if v.length() > 0.3 else Color.WHITE)
			st.add_vertex(v)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = flat(Color(1, 1, 1, 0.98), true)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at + Combat.dir(Game.cam_yaw) * 0.25
	m.rotation.y = Game.cam_yaw
	add_child(m)
	var t := m.create_tween()
	t.tween_property(m, "scale", Vector3.ONE * (1.22 if crit else 0.71), 0.05).from(Vector3.ONE * 0.25)
	t.tween_property(m, "scale", Vector3.ONE * 0.01, 0.12)
	t.tween_callback(m.queue_free)
