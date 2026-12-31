class_name Backpack extends Node3D
## The bag on the Stickers page. It isn't an item, only something to cover in stickers. Its cloth is made of soft boxes, and a
## sticker is cut out of that cloth's own surface, so it bends over edges and across pockets.
const DEPTH := 0.34          ## how far a sticker reaches into a fold
var _parts := []             ## [points, normals, bounds] of everything a sticker sticks to
var _stuck: Array[MeshInstance3D] = []

func _ready() -> void:
	var olive := Color("#6f8a4e")
	var dark := Color("#4f6a3e")
	var strap := Color("#8a5a3a")
	_soft(Vector3(1.5, 1.95, 0.86), 0.3, Vector3(0, 0.98, 0), olive)
	_soft(Vector3(1.6, 0.74, 1.0), 0.24, Vector3(0, 1.74, 0.03), dark)         # the flap
	_soft(Vector3(1.12, 0.86, 0.36), 0.16, Vector3(0, 0.6, 0.5), dark)         # front pocket
	for s in [-1, 1]: _soft(Vector3(0.36, 0.82, 0.62), 0.15, Vector3(s * 0.82, 0.56, 0.02), dark)
	_roll(Vector3(0, 2.3, 0), 0.24, 1.7, Color("#b8503f"))
	var b := Shapes.Batch.new() # straps and buckles, which nothing sticks to
	for s in [-1, 1]:
		b.add("strap", Shapes.box(0.13, 0.78, 0.05), s * 0.42, 1.0, 0.46).add("strap", Shapes.box(0.12, 0.52, 0.54), s * 0.52, 2.05, 0)
		b.add("buckle", Shapes.box(0.22, 0.18, 0.06), s * 0.42, 1.2, 0.5).add("strap", Shapes.box(0.1, 0.07, 0.08), s * 0.42, 1.255, 0.51)
		for i in 7: # shoulder straps, round the back
			var a := i / 6.0 * PI
			b.add("strap", Shapes.box(0.2, 0.34, 0.07), s * 0.44, 0.5 + i * 0.22, -0.46 - sin(a) * 0.26, 0, cos(a) * 0.55)
	b.add("strap", Shapes.box(0.5, 0.08, 0.08), 0, 2.06, -0.36)
	b.add("buckle", Shapes.box(0.16, 0.12, 0.05), 0, 0.92, 0.69)
	var m := MeshInstance3D.new()
	m.mesh = b.mesh({"strap": _cloth(strap), "buckle": _cloth(Color("#ffd27a"))})
	add_child(m)

static func _cloth(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m

## A box with rounded edges.
func _soft(size: Vector3, r: float, at: Vector3, c: Color) -> void:
	var half := size / 2
	var core := half - Vector3.ONE * r
	var cut := [-1.0, -0.86, -0.7, -0.35, 0.0, 0.35, 0.7, 0.86, 1.0]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	for axis in 3: for side in [-1.0, 1.0]:
		for i in cut.size() - 1: for j in cut.size() - 1:
			var quad := []
			for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var p := Vector3.ZERO
				p[axis] = side
				p[(axis + 1) % 3] = cut[q[0]]
				p[(axis + 2) % 3] = cut[q[1]]
				p *= half
				var inner := p.clamp(-core, core)
				var out := (p - inner).normalized()
				quad.append([at + inner + out * r, out])
			for k in ([0, 2, 1, 0, 3, 2] if side > 0 else [0, 1, 2, 0, 2, 3]): # clockwise from outside
				v.append(quad[k][0])
				n.append(quad[k][1])
	_sew(v, n, c)

## A blanket, rolled up and strapped to the top.
func _roll(at: Vector3, r: float, long: float, c: Color) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	for i in 16: for j in 6:
		var quad := []
		for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
			var a: float = q[0] * TAU / 16
			var out := Vector3(0, cos(a), sin(a))
			quad.append([at + out * r + Vector3.RIGHT * (q[1] / 6.0 - 0.5) * long, out])
		for k in [0, 2, 1, 0, 3, 2]:
			v.append(quad[k][0])
			n.append(quad[k][1])
	for s in [-1.0, 1.0]: for i in 16:
		var a := i * TAU / 16
		var b := (i + 1) * TAU / 16
		var mid: Vector3 = at + Vector3.RIGHT * s * long / 2
		var edge := [mid + Vector3(0, cos(a), sin(a)) * r, mid + Vector3(0, cos(b), sin(b)) * r]
		for p in ([mid, edge[1], edge[0]] if s < 0 else [mid, edge[0], edge[1]]):
			v.append(p)
			n.append(Vector3.RIGHT * s)
	_sew(v, n, c)

func _sew(v: PackedVector3Array, n: PackedVector3Array, c: Color) -> void:
	# whichever way a triangle was wound, face it outward
	for i in range(0, v.size(), 3):
		if (v[i + 2] - v[i]).cross(v[i + 1] - v[i]).dot(n[i] + n[i + 1] + n[i + 2]) < 0:
			var p := v[i + 1]
			v[i + 1] = v[i + 2]
			v[i + 2] = p
			var q := n[i + 1]
			n[i + 1] = n[i + 2]
			n[i + 2] = q
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = _cloth(c)
	add_child(m)
	_parts.append([v, n, mesh.get_aabb().grow(0.02)])

## Where a ray first meets the cloth, as [point, normal], or empty.
func touch(from: Vector3, way: Vector3) -> Array:
	var best := []
	var far := 1e9
	for q in _parts:
		if q[2].intersects_ray(from, way) == null: continue
		var v: PackedVector3Array = q[0]
		for i in range(0, v.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(from, way, v[i], v[i + 1], v[i + 2])
			if hit == null: continue
			var d := from.distance_to(hit)
			if d >= far: continue
			var w := Geometry3D.get_triangle_barycentric_coords(hit, v[i], v[i + 1], v[i + 2])
			var n: Vector3 = (q[1][i] * w.x + q[1][i + 1] * w.y + q[1][i + 2] * w.z).normalized()
			if n.dot(way) > 0: continue
			far = d
			best = [hit, n]
	return best

## The way a sticker lies: x across it, y up it, z out of the cloth.
static func frame(n: Vector3, turn: float) -> Basis:
	var up := Vector3.UP if absf(n.y) < 0.95 else Vector3.FORWARD * signf(n.y)
	var x := up.cross(n).normalized()
	return Basis(x, n.cross(x), n) * Basis(Vector3.BACK, turn)

## Cuts a sticker's shape out of the cloth. q: at, n (which way the cloth faces there), turn, size. `layer` keeps later ones on top.
func cut(q: Dictionary, layer: int) -> ArrayMesh:
	var f := frame(q.n, q.turn)
	var inv := f.transposed()
	var half: float = q.size / 2
	var reach := AABB(q.at, Vector3.ZERO).grow(half * 1.5)
	var v := PackedVector3Array()
	var ns := PackedVector3Array()
	var uv := PackedVector2Array()
	var lift := 0.004 + layer * 0.0012
	for part in _parts:
		if not part[2].intersects(reach): continue
		var P: PackedVector3Array = part[0]
		var N: PackedVector3Array = part[1]
		for i in range(0, P.size(), 3):
			if N[i].dot(q.n) < 0.12 or not reach.intersects(AABB(P[i], Vector3.ZERO).expand(P[i + 1]).expand(P[i + 2]).grow(0.001)): continue
			var poly := []
			for k in 3: poly.append([inv * (P[i + k] - q.at), N[i + k]])
			for edge in [[0, 1.0, half], [0, -1.0, half], [1, 1.0, half], [1, -1.0, half], [2, 1.0, DEPTH], [2, -1.0, DEPTH]]: # clip to the sticker's box
				var next := []
				for k in poly.size():
					var a: Array = poly[k]
					var b: Array = poly[(k + 1) % poly.size()]
					var da: float = edge[2] - a[0][edge[0]] * edge[1]
					var db: float = edge[2] - b[0][edge[0]] * edge[1]
					if da >= 0: next.append(a)
					if (da >= 0) != (db >= 0): next.append([a[0].lerp(b[0], da / (da - db)), a[1].lerp(b[1], da / (da - db))])
				poly = next
				if poly.size() < 3: break
			for k in range(1, poly.size() - 1):
				for c in [poly[0], poly[k], poly[k + 1]]:
					var n: Vector3 = c[1].normalized()
					v.append(q.at + f * c[0] + n * lift)
					ns.append(n)
					uv.append(Vector2(c[0].x / q.size + 0.5, 0.5 - c[0].y / q.size))
	var m := ArrayMesh.new()
	if v.is_empty(): return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = ns
	a[Mesh.ARRAY_TEX_UV] = uv
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

static func vinyl(id: String, ghost := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Stickers.art(id)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.35
	m.metallic_specular = 0.4
	m.emission_enabled = true # keeps the colors bright on the shaded side
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = 0.1
	if ghost:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = 0.75
		m.no_depth_test = false
	else:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
	return m

## Sticks on everything in the list, oldest first.
func cover(pack: Array) -> void:
	for m in _stuck: m.queue_free()
	_stuck.clear()
	for i in pack.size():
		var m := MeshInstance3D.new()
		m.mesh = cut(pack[i], i)
		m.material_override = vinyl(pack[i].id)
		add_child(m)
		_stuck.append(m)

## Which sticker is on top at a point on the cloth, or -1.
static func under(pack: Array, at: Vector3, n: Vector3) -> int:
	for i in range(pack.size() - 1, -1, -1):
		var q: Dictionary = pack[i]
		if n.dot(q.n) < 0.1: continue
		var p: Vector3 = frame(q.n, q.turn).transposed() * (at - q.at)
		if absf(p.x) > q.size / 2 or absf(p.y) > q.size / 2 or absf(p.z) > DEPTH: continue
		var img := _pixels(q.id)
		if img.get_pixel(clampi(int((p.x / q.size + 0.5) * 64), 0, 63), clampi(int((0.5 - p.y / q.size) * 64), 0, 63)).a > 0.5: return i
	return -1
static var _images := {}
static func _pixels(id: String) -> Image:
	if not _images.has(id):
		var img := Stickers.art(id).get_image()
		if img.is_compressed(): img.decompress()
		_images[id] = img
	return _images[id]
