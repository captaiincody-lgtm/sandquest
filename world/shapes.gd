class_name Shapes
## Simple building blocks as triangle lists, plus Batch, which merges many of them into one mesh per texture.

static func box(w: float, h: float, d: float) -> PackedVector3Array:
	var m := BoxMesh.new()
	m.size = Vector3(w, h, d)
	return _up(m.get_faces(), h / 2)
static func cyl(bottom: float, top: float, h: float, n := 7) -> PackedVector3Array:
	var m := CylinderMesh.new()
	m.bottom_radius = bottom
	m.top_radius = top
	m.height = h
	m.radial_segments = n
	m.rings = 0
	return _up(m.get_faces(), h / 2)
static func roof(w: float, h: float, d: float) -> PackedVector3Array:
	var m := PrismMesh.new()
	m.size = Vector3(w, h, d)
	return _up(m.get_faces(), h / 2)
## A faceted ball. detail 0 is a boulder, 1 is a leafy clump.
static func blob(r: float, sy := 1.0, detail := 1) -> PackedVector3Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var out := PackedVector3Array()
	for f in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
		out.append_array([v[f[0]].normalized(), v[f[2]].normalized(), v[f[1]].normalized()]) # Godot wants clockwise fronts
	for k in detail:
		var next := PackedVector3Array()
		for i in range(0, out.size(), 3):
			var a := out[i]
			var b := out[i + 1]
			var c := out[i + 2]
			var ab := (a + b).normalized()
			var bc := (b + c).normalized()
			var ca := (c + a).normalized()
			next.append_array([a, ab, ca, ab, b, bc, ca, bc, c, ab, bc, ca])
		out = next
	return Transform3D(Basis.from_scale(Vector3(r, r * sy, r))) * out
static func _up(f: PackedVector3Array, y: float) -> PackedVector3Array: return Transform3D(Basis(), Vector3(0, y, 0)) * f

static var _mats := {}
## A tile in another color.
static func tinted(id: String, c: Color) -> StandardMaterial3D:
	var k := id + c.to_html()
	if not _mats.has(k):
		_mats[k] = surface(id).duplicate()
		_mats[k].albedo_color = c
	return _mats[k]

static func surface(id: String, vertex_color := false) -> StandardMaterial3D:
	var k := id + str(vertex_color)
	if _mats.has(k): return _mats[k]
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/tiles/%s.png" % id)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 1.0
	m.vertex_color_use_as_albedo = vertex_color
	if id in ["ember", "lantern", "redlantern", "amber", "glowcapskin"]:
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = 1.2 if id == "ember" else 0.9 if id == "redlantern" else 0.55
	if id in ["pine", "leaf", "deadleaf", "oak", "palmleaf", "bambooleaf", "awning", "awning2"]: # branches right in front of the camera dissolve, so forests don't hide the fight
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance = 6.0
		m.distance_fade_max_distance = 9.8
	if id in ["awning", "awning2"]: # cloth only clears when the camera is right up against it
		m.distance_fade_min_distance = 2.5
		m.distance_fade_max_distance = 5.0
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[k] = m
	return m

class Batch:
	var parts := []    ## [tile, points] for everything added, so World.harden can make it solid
	var trim := false  ## set while adding decoration nobody should bump into
	var _v := {}
	var _n := {}
	var _uv := {}
	## Adds a shape painted with tile `id`. Textures are projected so every prop keeps the same pixel size.
	func add(id: String, tris: PackedVector3Array, x := 0.0, y := 0.0, z := 0.0, ry := 0.0, rx := 0.0, rz := 0.0) -> Batch:
		if not _v.has(id):
			_v[id] = PackedVector3Array()
			_n[id] = PackedVector3Array()
			_uv[id] = PackedVector2Array()
		var b := Basis(Vector3.UP, ry) * Basis(Vector3.BACK, rz) * Basis(Vector3.RIGHT, rx)
		var ns := PackedVector3Array()
		var us := PackedVector2Array()
		for i in range(0, tris.size(), 3):
			var n := (tris[i + 2] - tris[i]).cross(tris[i + 1] - tris[i]).normalized()
			var a := n.abs()
			for k in 3:
				var p := tris[i + k]
				# Run shingle courses parallel to the ridge on both pitches.
				if id == "jadetile": # the ridges always run down the slope
					us.append((Vector2(p.z, p.x) if a.x > a.z else Vector2(p.x, p.z)) / 2.0)
					continue
				if id in ["roof", "slate", "shingle"] and a.x > 0.01 and a.y > 0.01:
					us.append(Vector2(p.z, absf(p.x) / a.y) / 2.0)
					continue
				us.append((Vector2(p.x, p.z) if a.y > a.x and a.y > a.z else (Vector2(p.z, -p.y) if a.x > a.z else Vector2(p.x, -p.y))) / 2.0)
			var w := b * n
			ns.append_array([w, w, w])
		var placed := Transform3D(b, Vector3(x, y, z)) * tris
		if not trim: parts.append([id, placed])
		_v[id].append_array(placed)
		_n[id].append_array(ns)
		_uv[id].append_array(us)
		return self
	func mesh(materials := {}) -> ArrayMesh:
		var m := ArrayMesh.new()
		for id in _v:
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = _v[id]
			a[Mesh.ARRAY_NORMAL] = _n[id]
			a[Mesh.ARRAY_TEX_UV] = _uv[id]
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			m.surface_set_material(m.get_surface_count() - 1, materials[id] if materials.has(id) else Shapes.surface(id))
		return m
	func node() -> MeshInstance3D:
		var m := MeshInstance3D.new()
		m.mesh = mesh()
		return m
