class_name World extends Node3D
## Builds the land, buildings, props and light, then fills it with things to find.
## To add your own scenes, just add them as children in the editor or in a function here.
## Collision layers: 1 land, 2 props, 3 player, 4 monsters, 5 small props.
## Everyone bumps into small props, but shots, sight and the camera pass them.
const Landmarks = preload("res://world/landmarks.gd")
const LAND := 1
const PROPS := 2
const DETAIL := 16
const SOLID := LAND | PROPS | DETAIL

var sun := DirectionalLight3D.new()
var env := Environment.new()
var forge: OmniLight3D
var solid := StaticBody3D.new()
var small := StaticBody3D.new()
var brush: Brush
var home: Home           ## the house, on the homestead
var grove := Grove.new()
var _foliage: Array[Node] = []
var _rng := RandomNumberGenerator.new()
var _water: MeshInstance3D
var _smoke_at := Vector3.ZERO
var cave: Cave            ## the rooms, in a dungeon
var delve: Delve          ## its gates, traps and progress
var mood := Mood.new()
var weather: Weather
var things: Array = []
var sky := ShaderMaterial.new()
var _grown := -1 ## foliage setting the plants were grown for

## Builds whichever map WorldMap is holding.
func build() -> void:
	Game.world = self
	_rng.seed = 7
	solid.collision_layer = PROPS
	add_child(solid)
	add_child(grove)
	small.collision_layer = DETAIL
	add_child(small)
	_light()
	_land()
	if WorldMap.in_dungeon():
		cave = {"warren": Warren, "tomb": Tomb, "mine": Mine, "course": Climb, "jianmu": Jianmu, "canopy": Canopy}[WorldMap.CAVE.look].new()
		delve = Delve.new()
	elif WorldMap.id == "sunscar": Desert.new(self).build()
	elif WorldMap.id == "homestead": Homestead.new(self).build()
	elif WorldMap.id == "jadewood": Jade.new(self).build()
	else:
		_road_edges()
		_town()
		_ruins()
		_flats()
		_standing_stones()
		_scatter()
		_gate_road()
		_scorch()
		_garden()
	grove.grow()
	add_child(mood)
	add_child(preload("res://world/atmosphere.gd").new())
	if cave: add_child(cave)
	if delve: add_child(delve)
	if WorldMap.STORMS:
		weather = Weather.new()
		add_child(weather)
	Settings.changed.connect(_on_setting)

## Called each time this map becomes the current one, new or revisited.
func enter() -> void:
	Game.world = self
	Game.things = things
	mood.reset()
	if cave: mood.inside = 1.0
	if weather: weather.reset()
	if brush: brush.reset()
	if home: home.refresh()
	_on_setting("")

func _on_setting(_k: String) -> void:
	if not is_inside_tree(): return
	mood.refresh()
	sun.shadow_enabled = Settings.at("shadows")
	if _grown != int(Settings.at("foliage")) and not cave: _plant()

func r(a := 0.0, b := 1.0) -> float: return _rng.randf_range(a, b)
func h(x: float, z: float) -> float: return WorldMap.height(x, z)

# ---------- Collision helpers ----------
func block(x: float, z: float, hx: float, hz: float, bottom: float, top: float, turn := 0.0, body := solid) -> CollisionShape3D:
	var s := BoxShape3D.new()
	s.size = Vector3(hx * 2, top - bottom, hz * 2)
	var c := _shape(s, Vector3(x, (top + bottom) / 2, z), body)
	c.rotation.y = turn
	return c
func pillar(x: float, z: float, radius: float, bottom: float, top: float) -> CollisionShape3D:
	var s := CylinderShape3D.new()
	s.radius = radius
	s.height = top - bottom
	return _shape(s, Vector3(x, (top + bottom) / 2, z))
func _shape(s: Shape3D, at: Vector3, body := solid) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	c.shape = s
	c.position = at
	body.add_child(c)
	return c

## Tiles you can walk through.
const SOFT := ["ember", "lantern", "redlantern", "paper", "amber", "water", "leaf", "moss", "sand", "stonegem"]
## Makes everything in a batch solid, apart from trim, soft things and pieces too small to matter.
## Big pieces also stop shots and the camera.
func harden(b: Shapes.Batch) -> void:
	for q in b.parts:
		if q[0] in SOFT: continue
		var seen := {}
		var box := AABB(q[1][0], Vector3.ZERO)
		for p in q[1]:
			seen[p.snappedf(0.001)] = true
			box = box.expand(p)
		var s := box.size
		var thin := minf(s.x, s.z)
		if not (s.y >= 0.4 and thin >= 0.1 and maxf(s.x, s.z) >= 0.15) and not (thin >= 0.5 and s.y >= 0.05): continue
		if box.end.y < h(box.get_center().x, box.get_center().z) + 0.15: continue # flush with the ground
		var hull := ConvexPolygonShape3D.new()
		hull.points = PackedVector3Array(seen.keys())
		_shape(hull, Vector3.ZERO, solid if s[s.min_axis_index()] >= 1.2 or (maxf(s.x, s.z) >= 3 and s.y >= 0.5) else small)

## True if a ball of radius `rad` here would touch a prop.
func blocked(pos: Vector3, rad: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = rad
	q.shape = s
	q.transform.origin = pos
	q.collision_mask = PROPS | DETAIL
	return get_world_3d().direct_space_state.intersect_shape(q, 1).size() > 0
func ray(from: Vector3, to: Vector3, mask := PROPS) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, mask))
## Height of whatever you would land on below this point.
func floor_at(pos: Vector3) -> float:
	var hit := ray(pos + Vector3.UP * 0.4, pos + Vector3.DOWN * 12, SOLID)
	return hit.position.y if hit else h(pos.x, pos.z)
## A random dry, walkable, unobstructed spot, or null.
func free_spot(cx: float, cz: float, radius: float, max_slope := 0.6, room := 0.8, clear_road := 0.0) -> Variant:
	for n in 40:
		var a := randf() * TAU
		var d := sqrt(randf()) * radius
		var x := cx + cos(a) * d
		var z := cz + sin(a) * d
		var y := h(x, z)
		if WorldMap.path_dist(x, z) < clear_road: continue
		if y > WorldMap.WATER + 0.3 and WorldMap.slope(x, z) < max_slope and not blocked(Vector3(x, y + room + 0.05, z), room): return Vector3(x, y, z)
	return null

# ---------- Building ----------
func _light() -> void:
	sun.rotation = Vector3(-0.88, 0.69, 0)
	sun.light_color = Color(WorldMap.SKY.sun)
	sun.light_energy = 0.62
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 48
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 0.0
	add_child(sun)
	sky.shader = load("res://world/sky.gdshader")
	for k in ["haze", "zenith", "far", "near", "clouds", "ramp", "depth"]: sky.set_shader_parameter(k, Mood.raw(Color(WorldMap.SKY[k])) if WorldMap.SKY[k] is String else WorldMap.SKY[k])
	sky.set_shader_parameter("leaves", WorldMap.SKY.get("leaves", 0.0))
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_curve = 1.35
	env.fog_sky_affect = 0.0
	var w := WorldEnvironment.new()
	w.environment = env
	add_child(w)

func _land() -> void:
	var S := WorldMap.SIZE
	var H := WorldMap.HALF
	var tint := PackedColorArray()
	var nrm := PackedVector3Array()
	for j in S + 1:
		for i in S + 1:
			var t := 0.86 + WorldMap.noise((i - H) * 0.09 + 3, (j - H) * 0.09) * 0.28
			tint.append(Color(t, t, t))
			nrm.append(Vector3(WorldMap.vert(i - 1, j) - WorldMap.vert(i + 1, j), 2, WorldMap.vert(i, j - 1) - WorldMap.vert(i, j + 1)).normalized())
	var chunks := {} # 40 m squares, so off-screen land is skipped. Cave floors use small ones to stay under the light limit.
	var inner: Array = WorldMap.CAVE.get("tiles", [])
	var buried: bool = WorldMap.CAVE.get("buried", false) # nobody will ever see the top of the rock
	for j in S:
		for i in S:
			if buried and not (WorldMap.roofed(i - H, j - H) or WorldMap.roofed(i + 1 - H, j - H) or WorldMap.roofed(i - H, j + 1 - H) or WorldMap.roofed(i + 1 - H, j + 1 - H)): continue
			var id := WorldMap.tile_at(i - H + 0.5, j - H + 0.5)
			var at := Vector3i(floori(i / 12.0), floori(j / 12.0), 1) if id in inner else Vector3i(floori(i / 40.0), floori(j / 40.0), 0)
			if not chunks.has(at): chunks[at] = {}
			if not chunks[at].has(id): chunks[at][id] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
			var q: Array = chunks[at][id]
			var cliff := id in ["rock", "redrock", "caverock", "sandstone", "tombwall", "heartbark"]
			var steep_x := absf(WorldMap.vert(i + 1, j) - WorldMap.vert(i, j)) > absf(WorldMap.vert(i, j + 1) - WorldMap.vert(i, j))
			for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var x: int = i + c[0]
				var z: int = j + c[1]
				var y := WorldMap.vert(x, z)
				q[0].append(Vector3(x - H, y, z - H))
				q[1].append(nrm[z * (S + 1) + x])
				q[2].append((Vector2(z, -y) if steep_x else Vector2(x, -y)) / 2.0 if cliff else Vector2(x, z) / 2.0)
				q[3].append(tint[z * (S + 1) + x])
	for at in chunks: add_child(surface_mesh(chunks[at]))
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = S + 1
	hm.map_depth = S + 1
	hm.map_data = WorldMap.heights()
	shape.shape = hm
	body.add_child(shape)
	for q in [Vector4(1, 0, -H + 3, 0), Vector4(-1, 0, -H + 3, 0), Vector4(0, 1, -H + 3, 0), Vector4(0, -1, -H + 3, 0)]: # edge of the world
		var wall := CollisionShape3D.new()
		var plane := WorldBoundaryShape3D.new()
		plane.plane = Plane(Vector3(q.x, 0, q.y), q.z)
		wall.shape = plane
		body.add_child(wall)
	add_child(body)
	if WorldMap.in_dungeon(): return
	_water = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(64, 60)
	_water.mesh = pm
	var wm := ShaderMaterial.new()
	wm.shader = load("res://world/water.gdshader")
	wm.set_shader_parameter("tex", load("res://assets/tiles/water.png"))
	# Sample the baked lake bed once. A texel covers a quarter meter.
	var bed := Image.create(257, 241, false, Image.FORMAT_R8)
	for j in bed.get_height():
		for i in bed.get_width():
			var depth := WorldMap.WATER - h(i * 0.25 - 32 + WorldMap.LAKE.x, j * 0.25 - 30 + WorldMap.LAKE.y)
			bed.set_pixel(i, j, Color(clampf(depth / 2.4, 0, 1), 0, 0))
	wm.set_shader_parameter("bed", ImageTexture.create_from_image(bed))
	_water.material_override = wm
	_water.position = Vector3(WorldMap.LAKE.x, WorldMap.WATER, WorldMap.LAKE.y)
	add_child(_water)
	if WorldMap.id != "hearthlands": return
	var shore := Shapes.Batch.new()
	Landmarks.shore(shore)
	harden(shore)
	add_child(shore.node())

## Turns {tile: [vertices, normals, uvs, colors]} into one mesh.
static func surface_mesh(V: Dictionary) -> MeshInstance3D:
	var m := ArrayMesh.new()
	for id in V:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = V[id][0]
		a[Mesh.ARRAY_NORMAL] = V[id][1]
		a[Mesh.ARRAY_TEX_UV] = V[id][2]
		a[Mesh.ARRAY_COLOR] = V[id][3]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		m.surface_set_material(m.get_surface_count() - 1, Shapes.surface(id, true))
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

# Scatter worn stones at the road margins without changing pathfinding or spawn RNG.
func _road_edges() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 319
	var stones := Shapes.Batch.new()
	for z in range(-WorldMap.HALF, WorldMap.HALF):
		for x in range(-WorldMap.HALF, WorldMap.HALF):
			var tile := WorldMap.tile_at(x, z)
			if tile != "path" and tile != "dirt": continue
			for step in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				if WorldMap.tile_at(x + step.x, z + step.y) not in ["grass", "forest", "meadow"]: continue
				for i in rng.randi_range(1, 3):
					var p: Vector2 = Vector2(x + 0.5, z + 0.5) + step * rng.randf_range(0.48, 0.79) + step.orthogonal() * rng.randf_range(-0.48, 0.48)
					var size := rng.randf_range(0.05, 0.19)
					stones.add(tile, Shapes.cyl(size, size * 0.82, 0.09, 5), p.x, h(p.x, p.y) - 0.067, p.y, rng.randf() * TAU)
	add_child(stones.node())

func _house(b: Shapes.Batch, x: float, z: float, w: float, d: float, ht: float, ry: float, roof: String) -> void:
	var y := 0.45
	var f := Vector2(sin(ry), cos(ry))
	var s := Vector2(cos(ry), -sin(ry))
	b.add("brick", Shapes.box(w + 0.3, 0.6, d + 0.3), x, y - 0.2, z, ry).add("plaster", Shapes.box(w, ht, d), x, y + 0.4, z, ry).add(roof, Shapes.roof(w + 1.2, 2.6, d + 1), x, y + 0.4 + ht, z, ry)
	b.trim = true
	var face := func(o: float, up: float, g: PackedVector3Array, id: String, t := 0.06): b.add(id, g, x + f.x * (d / 2 + t) + s.x * o, y + up, z + f.y * (d / 2 + t) + s.y * o, ry)
	face.call(0, 0.1, Shapes.box(1.3, 2.1, 0.12), "darkwood")
	face.call(0, 0, Shapes.box(1.8, 0.35, 0.9), "brick", 0.3)
	# Timber frame, recessed door, shuttered lights and a capped ridge.
	var eaves := y + ht + 0.4
	for end in [-1, 1]:
		var peak: Vector2 = f * (d * 0.5 + 0.5) * end
		b.add("plaster", Shapes.roof(w + 1.15, 2.57, 0.04), x + peak.x, eaves, z + peak.y, ry)
		b.add("darkwood", Shapes.box(w + 1.24, 0.19, 0.19), x + peak.x, eaves - 0.1, z + peak.y, ry)
		b.add("darkwood", Shapes.box(0.19, 2.6, 0.15), x + peak.x, eaves, z + peak.y, ry)
	for side_x in [-1, 1]:
		var off: float = side_x * w * 0.5
		# Frame both gables, with the same local axes as the roof prism.
		var half_span := w * 0.5 + 0.6
		var rake := Vector2(half_span, 2.6)
		for end in [-1, 1]:
			var gable: Vector2 = f * (d * 0.5 + 0.5) * end
			var beam: Vector2 = gable + s * half_span * side_x
			b.add("darkwood", Shapes.box(0.17, rake.length(), 0.17), x + beam.x, eaves, z + beam.y, ry, 0, side_x * atan2(half_span, 2.6))
			b.add("darkwood", Shapes.box(0.18, 1.65, 0.18), x + s.x * off + f.x * end * (d * 0.5 - 0.2), eaves - 1.38, z + s.y * off + f.y * end * (d * 0.5 - 0.2), ry, -end * 0.74)
		b.add("darkwood", Shapes.box(0.18, ht, 0.22), x + s.x * off, y + 0.4, z + s.y * off, ry)
		for end in [-1, 1]:
			var corner: Vector2 = s * off + f * d * 0.5 * end
			b.add("darkwood", Shapes.box(0.24, ht, 0.24), x + corner.x, y + 0.4, z + corner.y, ry)
		b.add("darkwood", Shapes.box(0.24, 0.22, d + 1.08), x + s.x * off, eaves - 0.21, z + s.y * off, ry)
		b.add("darkwood", Shapes.box(w + 1.26, 0.21, 0.22), x + f.x * d * 0.5 * side_x, eaves - 0.2, z + f.y * d * 0.5 * side_x, ry)
		b.add("darkwood", Shapes.box(0.16, 0.16, d + 1.06), x + s.x * off * (w + 1.1) / w, eaves - 0.1, z + s.y * off * (w + 1.1) / w, ry)
		face.call(side_x * 0.71, 0.31, Shapes.box(0.16, 2.04, 0.23), "darkwood")
		face.call(side_x * 0.55, 0.22, Shapes.box(0.12, 1.99, 0.08), "planks", 0.14)
	face.call(0, 2.23, Shapes.box(1.86, 0.23, 0.32), "darkwood", 0.13)
	face.call(0.34, 1.13, Shapes.box(0.13, 0.14, 0.15), "copper", 0.17)
	for up in [0.61, 1.82]:
		face.call(-0.35, up, Shapes.box(0.51, 0.1, 0.07), "metal", 0.18)
	b.add("darkwood", Shapes.box(0.32, 0.18, d + 1.14), x, eaves + 2.48, z, ry)
	for o in [-w * 0.32, w * 0.32]:
		face.call(o, 1.24, Shapes.box(1.23, 1.28, 0.16), "darkwood")
		face.call(o, 1.37, Shapes.box(0.98, 1.02, 0.07), "lantern", 0.15)
		face.call(o, 1.34, Shapes.box(0.09, 1.1, 0.08), "darkwood", 0.21)
		face.call(o, 1.89, Shapes.box(1.05, 0.09, 0.08), "darkwood", 0.21)
		for dx in [-0.82, 0.82]:
			face.call(o + dx, 1.31, Shapes.box(0.36, 1.12, 0.14), "planks", 0.11)
		face.call(o, 1.16, Shapes.box(1.45, 0.14, 0.44), "darkwood", 0.17)
		face.call(o, 2.54, Shapes.box(1.52, 0.12, 0.46), roof, 0.17)
	b.trim = false
	b.add("brick", Shapes.box(1.04, 0.21, 1.04), x + s.x * w * 0.28, y + ht + 3.49, z + s.y * w * 0.28, ry)
	b.add("brick", Shapes.box(0.8, 2.6, 0.8), x + s.x * w * 0.28, y + ht + 1, z + s.y * w * 0.28, ry)

func _town() -> void:
	var b := Shapes.Batch.new()
	_house(b, 11, -9, 7, 5.5, 3, 0, "roof")
	_house(b, 17.5, 8.2, 6, 5, 2.8, -PI / 2, "slate")
	_house(b, -13, 13, 7, 5.5, 3.2, PI / 2, "slate")
	_house(b, -6, 19.5, 6.5, 5, 2.8, PI, "roof")
	# Smithy: open front, forge at the back
	var x := WorldMap.SMITH.x
	var z := WorldMap.SMITH.y
	var y := 0.5
	var X := x - 2.2
	var Z := z - 4.2
	b.add("brick", Shapes.box(9, 0.2, 7), X, y - 0.1, Z).add("brick", Shapes.box(9, 3.2, 0.5), X, y, Z - 3.2).add("brick", Shapes.box(0.5, 3.2, 4), X - 4.2, y, Z - 1.4)
	block(X, Z, 4.5, 3.5, 0, y + 0.1)
	for p in [[-4.2, 3], [4.2, 3], [4.2, -3]]:
		b.add("darkwood", Shapes.box(0.4, 3.2, 0.4), X + p[0], y, Z + p[1])
		block(X + p[0], Z + p[1], 0.25, 0.25, 0, 4)
	b.add("slate", Shapes.roof(8.4, 2.2, 10.2), X, y + 3.2, Z, PI / 2).add("brick", Shapes.box(2.8, 1.2, 1.6), X - 1.6, y, Z - 2.1).add("ember", Shapes.box(2, 0.25, 1), X - 1.6, y + 1.1, Z - 2).add("brick", Shapes.box(1.6, 5.4, 1), X - 1.6, y + 1.1, Z - 2.6)
	b.add("metal", Shapes.box(1.2, 0.35, 0.55), x + 1.5, y + 0.75, z - 1.1).add("metal", Shapes.box(0.5, 0.4, 0.4), x + 1.5, y + 0.4, z - 1.1).add("darkwood", Shapes.cyl(0.45, 0.4, 0.45, 8), x + 1.5, y - 0.02, z - 1.1)
	b.add("darkwood", Shapes.box(0.25, 3, 0.25), x + 4.4, y, z + 0.6).add("darkwood", Shapes.box(1.6, 0.18, 0.18), x + 3.7, y + 2.8, z + 0.6).add("planks", Shapes.box(1.2, 0.9, 0.12), x + 3.6, y + 1.75, z + 0.6).add("metal", Shapes.box(0.7, 0.25, 0.2), x + 3.6, y + 2.2, z + 0.6).add("metal", Shapes.box(0.3, 0.35, 0.2), x + 3.6, y + 1.95, z + 0.6)
	b.add("planks", Shapes.box(1.1, 1, 1.1), X + 3, y, Z - 1.8).add("planks", Shapes.cyl(0.5, 0.5, 1.1, 9), X + 1.6, y, Z - 2.3)
	block(X, Z - 3.2, 4.5, 0.3, 0, 4)
	block(X - 4.2, Z - 1.4, 0.3, 2, 0, 4)
	block(X - 1.6, Z - 2.1, 1.4, 0.9, 0, 4)
	block(x + 1.5, z - 1.1, 0.5, 0.3, 0, y + 1.1)
	block(X + 2.4, Z - 2, 1.2, 0.7, 0, y + 1.1)
	pillar(x + 4.4, z + 0.6, 0.2, 0, 4)
	forge = OmniLight3D.new()
	forge.position = Vector3(X - 1.6, y + 2, Z - 1)
	forge.light_color = Color("#ff8a3c")
	forge.omni_range = 9
	add_child(forge)
	_smoke_at = Vector3(X - 1.6, y + 6.8, Z - 2.6)
	# The Offering Well, off to one side so the dungeon portal has the middle
	var WX := 11.5
	var WZ := 3.9
	b.add("brick", Shapes.cyl(1.2, 1.2, 0.9, 10), WX, y - 0.1, WZ).add("water", Shapes.cyl(0.9, 0.9, 0.06, 10), WX, y + 0.8, WZ).add("darkwood", Shapes.box(0.2, 2.2, 0.2), WX - 1, y, WZ).add("darkwood", Shapes.box(0.2, 2.2, 0.2), WX + 1, y, WZ).add("roof", Shapes.roof(1.8, 0.9, 2.8), WX, y + 2.1, WZ, PI / 2)
	pillar(WX, WZ, 1.2, 0, y + 0.8)
	# Well curb, winding drum, rope and iron-bound bucket.
	for i in 12:
		var a := i * TAU / 12
		b.add("brick", Shapes.box(0.54, 0.17, 0.38), WX + sin(a) * 1.07, y + 0.8, WZ + cos(a) * 1.07, a)
	b.add("planks", Shapes.cyl(0.11, 0.11, 2.58, 8), WX - 1.2, y + 1.72, WZ, 0, 0, -PI / 2)
	b.add("darkwood", Shapes.cyl(0.043, 0.043, 0.73, 6), WX, y + 0.99, WZ)
	b.add("planks", Shapes.cyl(0.19, 0.24, 0.32, 8), WX, y + 0.9, WZ)
	b.add("metal", Shapes.cyl(0.25, 0.25, 0.055, 8), WX, y + 1.18, WZ)
	b.add("darkwood", Shapes.box(0.12, 0.5, 0.12), WX + 1.31, y + 1.28, WZ)
	# Smithy fascia and iron hoops.
	b.add("darkwood", Shapes.box(9.86, 0.26, 0.27), X, y + 2.98, Z + 3)
	for dx in [-4.2, 4.2]:
		b.add("brick", Shapes.box(0.62, 0.44, 0.62), X + dx, y, Z + 3)
		b.add("darkwood", Shapes.box(0.23, 1.42, 0.23), X + dx, y + 2, Z + 3, 0, 0, signf(dx) * 0.78)
	for up in [0.12, 0.86]:
		b.add("metal", Shapes.cyl(0.52, 0.52, 0.09, 9), X + 1.6, y + up, Z - 2.3)
	# Fence, crates
	for a in 44:
		var t := a / 44.0 * TAU
		var fx := cos(t) * 25
		var fz := sin(t) * 25
		if WorldMap.path_dist(fx, fz) < 3.6: continue
		var fy := h(fx, fz)
		b.add("planks", Shapes.box(0.28, 1.2, 0.28), fx, fy - 0.1, fz).add("planks", Shapes.box(3.5, 0.2, 0.12), fx, fy + 0.65, fz, -t + PI / 2)
		block(fx, fz, 1.81, 0.15, fy - 0.5, fy + 0.95, -t + PI / 2, small)
	for c in [[7, -5.4, 1], [7.4, -6.5, 1], [13.6, 10.4, 0.9], [-9, 13.8, 1], [-2.4, 15.6, 0.9]]:
		b.add("planks", Shapes.box(c[2], c[2], c[2]), c[0], y - 0.05, c[1], r())
	harden(b)
	add_child(b.node())

func _slab(b: Shapes.Batch, id: String, x: float, z: float, w: float, d: float, ht: float) -> void:
	var y := h(x, z) - 0.3
	b.add(id, Shapes.box(w, ht, d), x, y, z)
	block(x, z, w / 2, d / 2, y - 1, y + ht)

func _ruins() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("ruins")
	for w in [[-3.5, -10, 8, 3, 1], [-13.5, -6, 1, 2.2, 8], [8, 9, 1, 2.8, 9], [3, 13.5, 9, 1.6, 1], [13, -4, 1, 3.6, 6], [-4, 6, 4, 1.2, 1], [-15, 9, 1, 2, 6]]: _slab(b, "ruin", q.x + w[0], q.z + w[1], w[2], w[4], w[3])
	for i in 9:
		var a := i * 0.7 + 0.3
		var x: float = q.x + cos(a) * 17
		var z: float = q.z + sin(a) * 17
		var ht := 1.2 + r() * 3.6
		var y := h(x, z) - 0.2
		if WorldMap.path_dist(x, z) < 3.5: continue
		b.add("ruin", Shapes.cyl(0.7, 0.62, ht, 8), x, y, z).add("ruin", Shapes.box(1.7, 0.35, 1.7), x, y, z)
		b.add("moss", Shapes.cyl(0.82, 0.71, 0.24, 8), x, y + 0.35, z)
		b.add("brick", Shapes.cyl(0.69, 0.69, 0.14, 8), x, y + ht - 0.16, z)
		if ht > 3: b.add("ruin", Shapes.box(1.6, 0.4, 1.6), x, y + ht, z)
		pillar(x, z, 0.75, y - 1, y + ht + (0.4 if ht > 3 else 0.0))
	# Broken tower: climb the blocks to the chest
	_slab(b, "ruin", 74, -24, 4, 4, 2.9)
	_slab(b, "ruin", 71, -23, 1.8, 1.8, 1.5)
	_slab(b, "ruin", 70.9, -20.8, 1.6, 1.6, 0.8)
	_slab(b, "ruin", 75.7, -24, 0.6, 4, 5.4)
	_slab(b, "ruin", 74, -25.7, 4, 0.6, 4.4)
	Landmarks.tower(b)
	harden(b)
	add_child(b.node())

func _flats() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("flats")
	var mx := -84.0
	var mz := -62.0
	var base := h(mx, mz)
	var ledge := func(x: float, z: float, w: float, top: float):
		var y := h(x, z) - 1
		b.add("redrock", Shapes.box(w, base + top - y, w), x, y, z)
		b.add("redsand", Shapes.box(w + 0.03, 0.18, w + 0.03), x, base + top - 0.18, z)
		block(x, z, w / 2, w / 2, y, base + top)
	ledge.call(mx, mz, 7, 6)
	Landmarks.mesa(b, mx, base, mz)
	# a spiral of ledges, each one jump higher than the last
	ledge.call(mx + 5.6, mz + 5, 2.6, 1.1)
	ledge.call(mx + 5.4, mz + 1.6, 2.6, 2.2)
	ledge.call(mx + 5.4, mz - 1.8, 2.6, 3.3)
	ledge.call(mx + 4.6, mz - 5.2, 2.6, 4.4)
	ledge.call(mx + 1, mz - 5, 2.6, 5.3)
	for i in 16:
		var a := r() * TAU
		var d := 12 + r() * 20
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		var s := 0.8 + r() * 1.7
		if WorldMap.path_dist(x, z) < 4 or Vector2(x - mx, z - mz).length() < 11: continue
		var y := h(x, z) - 0.4
		b.add("redrock", Shapes.blob(s, 1.3, 0), x, y + s * 0.6, z, r() * 6)
		pillar(x, z, s * 0.8, y - 1, y + s * 1.7)
		if i % 3 == 0: Landmarks.crown(b, x, y, z, s)
	for i in 9:
		var a := r() * TAU
		var d := 8 + r() * 24
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 3 or Vector2(x - mx, z - mz).length() < 9: continue
		var y := h(x, z) - 0.1
		b.add("leaf", Shapes.cyl(0.32, 0.3, 2.4, 7), x, y, z).add("leaf", Shapes.box(1.2, 0.35, 0.35), x + 0.5, y + 1.1, z).add("leaf", Shapes.box(0.35, 0.9, 0.35), x + 1, y + 1.1, z)
		b.add("leaf", Shapes.cyl(0.17, 0.15, 0.75, 7), x - 0.5, y + 0.94, z)
		b.add("leaf", Shapes.box(0.54, 0.29, 0.29), x - 0.27, y + 0.83, z)
		b.add("roof", Shapes.blob(0.18, 0.83, 0), x - 0.5, y + 1.68, z)
		pillar(x, z, 0.35, y - 1, y + 2.4)
	harden(b)
	add_child(b.node())

func _standing_stones() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("stones")
	for i in 9:
		var a := i / 9.0 * TAU
		var x: float = q.x + cos(a) * 8
		var z: float = q.z + sin(a) * 8
		var y := h(x, z) - 0.5
		var ht := 3 + r() * 2
		b.add("ruin", Shapes.box(1.64, 0.85, 1.13), x, y, z, PI / 2 - a)
		Landmarks.monolith(b, Vector3(x, y, z), ht, PI / 2 - a, r(-0.17, 0.17), r(-0.17, 0.17), i)
		pillar(x, z, 0.75, y, y + ht)
	harden(b)
	add_child(b.node())

## The Wild Garden: a low fence, an arch over the way in, and hives round the edge. What grows there is in GATHER.
func _garden() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("garden")
	var spots := []
	for i in 30:
		var a := i / 30.0 * TAU
		var at: Vector2 = Vector2(q.x, q.z) + Vector2.from_angle(a) * (q.r + 1.0)
		spots.append(at if WorldMap.path_dist(at.x, at.y) > 2.6 else null)
	for i in 30:
		if spots[i] == null: continue
		var at: Vector2 = spots[i]
		b.add("darkwood", Shapes.cyl(0.13, 0.11, 1.05, 6), at.x, h(at.x, at.y) - 0.15, at.y)
		var next: Variant = spots[(i + 1) % 30]
		if next == null or i % 7 == 3: continue # a few rails are missing
		var mid: Vector2 = (at + next) / 2
		for y in [0.38, 0.7]: b.add("planks", Shapes.box(at.distance_to(next), 0.1, 0.07), mid.x, h(mid.x, mid.y) - 0.1 + y, mid.y, -(next - at).angle())
	var gate := Vector2(-47.4, q.z - q.r - 1.0)
	for s in [-1, 1]:
		b.add("darkwood", Shapes.box(0.26, 3.0, 0.26), gate.x + s * 1.9, h(gate.x + s * 1.9, gate.y) - 0.2, gate.y)
		for k in 5: b.add("leaf", Shapes.blob(0.34, 0.9, 1), gate.x + s * (1.9 - k * 0.08), h(gate.x, gate.y) + 0.5 + k * 0.5, gate.y + 0.1, k)
	var top := h(gate.x, gate.y) + 2.7
	b.add("darkwood", Shapes.box(4.6, 0.22, 0.3), gate.x, top, gate.y)
	for k in 9: b.add("leaf" if k % 3 else "redlantern", Shapes.blob(0.38 if k % 3 else 0.17, 0.8, 1), gate.x - 2.0 + k * 0.5, top + 0.2, gate.y + 0.1, k)
	for i in 5: # hives
		var a := 0.5 + i * 0.42
		var at: Vector2 = Vector2(q.x, q.z) + Vector2.from_angle(a) * (q.r - 0.8)
		var y := h(at.x, at.y)
		b.add("darkwood", Shapes.box(0.9, 0.3, 0.7), at.x, y - 0.05, at.y, -a)
		for k in 3: b.add("gold" if k % 2 else "planks", Shapes.cyl(0.36 - k * 0.06, 0.33 - k * 0.07, 0.26, 9), at.x, y + 0.25 + k * 0.26, at.y)
	harden(b)
	add_child(b.node())

## Where the drake practices: black stumps, old bones and ground that hasn't cooled.
func _scorch() -> void:
	var b := Shapes.Batch.new()
	var q := WorldMap.region("cinder")
	for i in 15: # burnt trunks round the edge
		var a := i / 15.0 * TAU + 0.2
		var d: float = q.r * (0.86 + 0.12 * (i % 3))
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 3.0: continue
		var y := h(x, z)
		var ht := 1.1 + fmod(i * 1.7, 2.6)
		b.add("darkwood", Shapes.cyl(0.42, 0.2, ht, 6), x, y - 0.2, z, a, 0.08 * (i % 3 - 1), 0.1 * (i % 2))
		if i % 2: b.add("darkwood", Shapes.cyl(0.12, 0.03, 1.1, 5), x, y + ht * 0.55, z, a, 0, 1.0)
		if i % 3 == 0: b.add("ember", Shapes.cyl(0.23, 0.16, 0.05, 6), x, y + ht - 0.22, z)
		pillar(x, z, 0.42, y - 0.5, y + ht)
	for i in 9: # glassy rock thrown up in the middle distance
		var a := i * 2.4 + 0.7
		var d := 8.5 + fmod(i * 1.3, 4.0)
		var x: float = q.x + cos(a) * d
		var z: float = q.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 3.0: continue
		var y := h(x, z)
		var s := 0.5 + fmod(i * 0.43, 0.7)
		b.add("slate", Shapes.blob(s, 0.8, 0), x, y + s * 0.2, z, i).add("ember", Shapes.blob(s * 0.35, 0.3, 0), x + s * 0.7, y + 0.02, z + 0.2, i)
		if s > 0.75: pillar(x, z, s * 0.7, y - 0.5, y + s * 0.8)
	for s in [-1, 1]: # something large came here first, and lost
		for i in 5: b.add("bone", Shapes.cyl(0.13, 0.04, 1.9 - absf(i - 2) * 0.25, 6), q.x - 7 + i * 0.8, h(q.x - 7, q.z + 6) - 0.1, q.z + 6 + s * 0.75, 0, -s * 0.45)
	b.add("bone", Shapes.blob(0.62, 0.8, 0), q.x - 2.4, h(q.x - 2.4, q.z + 6) + 0.2, q.z + 6)
	harden(b)
	add_child(b.node())
	var glow := OmniLight3D.new()
	glow.light_color = Color("#ff7a3a")
	glow.omni_range = 16
	glow.light_energy = 0.9
	glow.position = Vector3(q.x, h(q.x, q.z) + 2.5, q.z)
	add_child(glow)

## The way east: a signpost, a wagon that didn't make it, and the desert leaking through the gate.
func _gate_road() -> void:
	var b := Shapes.Batch.new()
	var y := h(31.5, 5.2)
	b.add("darkwood", Shapes.box(0.2, 2.5, 0.2), 31.5, y - 0.1, 5.2).add("planks", Shapes.box(1.5, 0.42, 0.12), 31.9, y + 1.85, 5.34, 0.5).add("planks", Shapes.box(1.2, 0.36, 0.12), 31.2, y + 1.3, 5.34, -0.3)
	pillar(31.5, 5.2, 0.25, y, y + 2.4)
	var q := Vector2(84, 25.5)
	y = h(q.x, q.y)
	b.add("planks", Shapes.box(3.4, 0.18, 1.9), q.x, y + 0.75, q.y, 0.4, 0, 0.16).add("planks", Shapes.box(3.4, 0.6, 0.12), q.x + 0.35, y + 0.9, q.y + 0.85, 0.4, 0, 0.16).add("planks", Shapes.box(3.4, 0.6, 0.12), q.x - 0.35, y + 0.9, q.y - 0.85, 0.4, 0, 0.16)
	for w in [[-1.1, 1.0, 0.0], [1.1, 1.0, 0.0], [-1.1, -1.0, 0.0], [2.6, -1.9, PI / 2]]:
		b.add("darkwood", Shapes.cyl(0.62, 0.62, 0.14, 12), q.x + w[0], y + (0.05 if w[2] else 0.62), q.y + w[1], 0.4, 0.0 if w[2] else PI / 2)
		b.add("metal", Shapes.cyl(0.2, 0.2, 0.2, 8), q.x + w[0], y + (0.05 if w[2] else 0.62), q.y + w[1], 0.4, 0.0 if w[2] else PI / 2)
	for c in [[-2.6, 0.6, 0.8], [-2.9, -0.5, 0.65], [3.3, 0.8, 0.7]]: b.add("planks", Shapes.box(c[2], c[2], c[2]), q.x + c[0], h(q.x + c[0], q.y + c[1]) - 0.05, q.y + c[1], c[2] * 4)
	block(q.x, q.y, 1.7, 1.2, y, y + 1.6)
	for i in 16: # wind-blown sand and worn pillars around the gate
		var a := i * 2.4
		var d := 6.0 + fmod(i * 1.7, 6.0)
		var x := 132 + cos(a) * d
		var z := 12 + sin(a) * d
		if WorldMap.path_dist(x, z) < 2.6: continue
		b.add("sand", Shapes.blob(0.9 + fmod(i * 0.37, 0.8), 0.22, 1), x, h(x, z), z, a)
		if i % 4 == 0:
			b.add("sandstone", Shapes.box(0.8, 1.2 + fmod(i * 0.8, 2.0), 0.8), x, h(x, z) - 0.2, z, a)
			pillar(x, z, 0.55, h(x, z), h(x, z) + 1.4)
	harden(b)
	add_child(b.node())

static func tree_mesh(kind: String, tint := "") -> ArrayMesh:
	var b := Shapes.Batch.new()
	# Shared by the scenery and fellable oaks. Keep the base at the chopping pivot.
	b.add("bark", Shapes.cyl(0.47, 0.28, 0.68, 7), 0, -0.23, 0)
	b.add("bark", Shapes.cyl(0.3, 0.16, 2.24, 7), 0, 0.38, 0)
	for i in 5:
		var a := i * TAU / 5
		b.add("bark", Shapes.cyl(0.13, 0.22, 0.65, 5), cos(a) * 0.64, -0.09, -sin(a) * 0.64, a, 0, 0.97)
	if kind == "pine":
		for i in 5:
			var radius := 1.36 - i * 0.21
			var y := 0.86 + i * 0.63
			b.add("pine", Shapes.cyl(radius, 0.04, 1.36, 9), 0, y, 0, i)
			for j in 6:
				var a := j * TAU / 6 + i
				b.add("pine", Shapes.cyl(radius * 0.37, 0, 0.86, 5), cos(a) * radius * 0.72, y - 0.13, -sin(a) * radius * 0.72, a, 0, 0.53)
	else:
		for i in 7:
			var a := i * TAU / 7
			var y := 2.28 + sin(4.0 * i) * 0.24
			b.add("bark", Shapes.cyl(0.16, 0.09, 1.22, 5), 0, y - 0.98, 0, a, 0, -0.83)
			b.add(kind, Shapes.blob(0.87, 0.81, 0), cos(a), y, -sin(a), a)
			b.add(kind, Shapes.blob(0.51, 0.74, 0), cos(a + 0.31) * 1.49, y - 0.12, -sin(a + 0.31) * 1.49, a)
		b.add(kind, Shapes.blob(1.41, 0.81), 0, 2.97, 0)
		b.add(kind, Shapes.blob(0.86, 0.8), -0.28, 3.63, 0.13)
	return b.mesh({kind: Shapes.tinted(kind, Color(tint))}) if tint else b.mesh()

func _many(m: Mesh, at: Array, shadows := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = at.size()
	for i in at.size(): mm.set_instance_transform(i, at[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	if not shadows: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func _scatter() -> void:
	var put := {"rock": []}
	var kinds := {"pine": "duskpine", "leaf": "elm", "deadleaf": "redmaple"}
	for i in 900:
		var x := r(-111, 111)
		var z := r(-111, 111)
		var id := WorldMap.tile_at(x, z)
		if not id in ["grass", "forest", "rock", "meadow"] or WorldMap.path_dist(x, z) < 4.2 or WorldMap.slope(x, z) > 1.3: continue
		var near: bool = WorldMap.REGIONS.any(func(q): return Vector2(x - q.x, z - q.z).length() < q.r * {"glade": 0.95, "grove": 0.92, "lake": 0.9}.get(q.id, 1.02))
		if near or WorldMap.near_cave(x, z) or r() > (0.95 if id == "forest" else (0.7 if WorldMap.noise(x * 0.04 + 70, z * 0.04) > 0.5 else 0.2)): continue
		var y := h(x, z)
		var k := r()
		var s := r(0.85, 1.35)
		var b := Basis(Vector3.UP, r() * TAU).scaled(Vector3.ONE * s)
		if k < 0.12:
			put.rock.append(Transform3D(b, Vector3(x, y + 0.2, z)))
			pillar(x, z, s * 0.75, y - 1, y + 0.2 + s * 0.7)
			continue
		grove.plant(kinds["pine" if id == "forest" or y > 4 else ("leaf" if k < 0.75 else "deadleaf")], Transform3D(b, Vector3(x, y, z)), pillar(x, z, 0.34 * s, y - 1, y + 3 * s))
	# Second pass: the outer wilds, and Duskwood's crowded pines
	var arenas := [WorldMap.region("moonhowl"), WorldMap.region("cinder"), WorldMap.region("greenway")]
	var trunks := {} # occupied 3.4 m cells, so trees keep their distance
	for i in 2600:
		var x := r(-150, 150)
		var z := r(-150, 150)
		var id := WorldMap.tile_at(x, z)
		var deep := id == "deepwood" or (z < -88 and id in ["grass", "forest"])
		if not deep and (maxf(absf(x), absf(z)) < 111 or not id in ["grass", "forest", "rock", "meadow"]): continue
		if arenas.any(func(q): return q and Vector2(x - q.x, z - q.z).length() < q.r + 1.5): continue # room to fight
		if WorldMap.path_dist(x, z) < 3.6 or WorldMap.slope(x, z) > 1.2 or WorldMap.near_cave(x, z): continue
		if r() > (0.8 if deep else 0.4) or WorldMap.STONES.any(func(q): return Vector2(x - q.x, z - q.z).length() < 4): continue
		var cell := Vector2i(floori(x / 3.4), floori(z / 3.4))
		if [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(o): return trunks.has(cell + o) and trunks[cell + o].distance_squared_to(Vector2(x, z)) < 11.0): continue
		trunks[cell] = Vector2(x, z)
		var y := h(x, z)
		var s := r(1.05, 1.6) if deep else r(0.85, 1.35)
		var kind := "pine" if r() < (0.86 if deep else 0.45) else ("deadleaf" if r() < 0.5 else "leaf")
		grove.plant(kinds[kind], Transform3D(Basis(Vector3.UP, r() * TAU).scaled(Vector3.ONE * s), Vector3(x, y, z)), pillar(x, z, 0.34 * s, y - 1, y + 3 * s))
	_many(Shapes.Batch.new().add("rock", Shapes.blob(0.9, 0.8, 0)).mesh(), put.rock)
	var b2 := Shapes.Batch.new()
	var q2 := WorldMap.region("quarry")
	for i in 26:
		var a := i / 26.0 * TAU
		var d: float = q2.r * r(1, 1.12)
		var x: float = q2.x + cos(a) * d
		var z: float = q2.z + sin(a) * d
		if WorldMap.path_dist(x, z) < 4: continue
		var s := r(1.5, 3.1)
		var y := h(x, z)
		b2.add("rock", Shapes.blob(s, 1.1, 0), x, y + s * 0.4, z, r() * 6)
		pillar(x, z, s * 0.85, y - 1, y + s * 1.3)
		if i == 0: Landmarks.hoist(b2, x, y + s * 0.27, z)
	harden(b2)
	add_child(b2.node())

# Card widths in meters. Sage is a separate interactive node and stays on at all settings.
const PLANTS := {"tuft": 0.55, "flower": 0.68, "poppy": 0.74, "dry": 0.76,
	"agave": 0.87, "fern": 0.94, "caps": 0.48, "reed": 1.26,
	"spiderlily": 0.95, "jadefern": 1.0, "cloudorchid": 0.8, "glowcap": 0.6}

func _plant() -> void:
	_grown = int(Settings.at("foliage"))
	for n in _foliage: n.queue_free()
	_foliage.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var at := {}
	for k in PLANTS: at[k] = []
	for i in int(Settings.at("foliage") * 1.7):
		var x := rng.randf_range(-146, 146)
		var z := rng.randf_range(-146, 146)
		var y := h(x, z)
		var id := WorldMap.tile_at(x, z)
		if id not in ["sand", "meadow", "forest", "grass", "redsand", "moss", "deepwood", "dune", "jadegrass", "jademoss"]: continue
		if y < WorldMap.WATER - 0.12 or WorldMap.slope(x, z) > 0.68: continue
		if Vector2(x - WorldMap.SMITH.x + 2, z - WorldMap.SMITH.y + 4).length() < 6: continue
		if WorldMap.id == "homestead" and absf(x) < 21 and z > -15 and z < 22: continue # the house goes here
		# Shared noise groups flowers into drifts and leaves clearings in the woods.
		var patch := WorldMap.noise(x * 0.16, z * 0.16)
		var roll := rng.randf()
		var kind := "tuft"
		match id:
			"sand":
				if y > WorldMap.WATER + 1.4 or patch < 0.49 or absf(x - 1.5) < 3.0 or roll > 0.52: continue
				kind = "reed"
			"meadow":
				if patch > 0.60 and roll < 0.72: kind = "poppy"
				elif patch < 0.44 and roll < 0.67: kind = "flower"
			"grass":
				if patch < 0.41: continue
				if roll < 0.09: kind = "flower"
			"forest", "moss", "deepwood":
				if patch < 0.29: continue
				if patch > 0.58 and roll < 0.22: kind = "caps"
				elif roll < 0.56: kind = "fern"
			"jadegrass":
				if patch < 0.2: continue
				if patch > 0.6 and roll < 0.5: kind = "cloudorchid" if fmod(x + z, 31.0) < 15.0 else "spiderlily"
				elif roll < 0.4: kind = "jadefern"
			"jademoss":
				if patch < 0.24: continue
				if patch > 0.57 and roll < 0.34: kind = "glowcap"
				elif patch < 0.4 and roll < 0.3: kind = "spiderlily"
				elif roll < 0.72: kind = "jadefern"
			"dune":
				if roll > 0.09 or WorldMap.path_dist(x, z) < 2.0: continue
				kind = "agave" if patch > 0.7 else "dry"
			"redsand":
				if roll > 0.38 or WorldMap.path_dist(x, z) < 2.0: continue
				kind = "agave" if patch > 0.62 else "dry"
		var basis := Basis(Vector3.UP, rng.randf() * PI).scaled(Vector3.ONE * rng.randf_range(0.73, 1.16))
		at[kind].append(Transform3D(basis, Vector3(x, y - 0.035, z)))
	for k in at:
		if not at[k].is_empty():
			_foliage.append(_many(plant_mesh(k, PLANTS[k]), at[k], false))

static func plant_mesh(kind: String, size: float, tint := "") -> ArrayMesh:
	var m := card_mesh(size)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://world/plant.gdshader")
	sm.set_shader_parameter("tex", load("res://assets/tiles/%s.png" % kind))
	if tint: sm.set_shader_parameter("tint", Color(tint))
	sm.set_shader_parameter("sway", {"caps": 0.0, "agave": 0.01, "sage": 0.04, "reed": 0.1}.get(kind, 0.075))
	m.surface_set_material(0, sm)
	return m

static func card_mesh(size: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var u := PackedVector2Array()
	for c in [[-0.5, 0], [-0.5, 1], [0.5, 1], [-0.5, 0], [0.5, 1], [0.5, 0]]:
		v.append((Vector3.RIGHT * c[0] + Vector3.UP * c[1]) * size)
		u.append(Vector2(c[0] + 0.5, 1 - c[1]))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TEX_UV] = u
	# Include the rotated card and wind in visibility tests.
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.custom_aabb = AABB(Vector3(-0.62, 0, -0.62) * size, Vector3(1.24, 1, 1.24) * size)
	return m

# ---------- Things to find ----------
## Call once physics has seen the props, so nothing spawns inside a wall.
func populate() -> void:
	var put: Array[Vector3] = [] # shared, so different kinds don't grow into each other
	var seeded := RandomNumberGenerator.new() # the same on every computer in the party
	seeded.seed = hash(WorldMap.id) + (Net.soil if cave else 0)
	for g in WorldMap.GATHER:
		var skill: String = Life.NODES[g.kind].skill
		var planted := 0
		for n in 900:
			if planted >= g.count: break
			var a := seeded.randf() * TAU
			var d: float = sqrt(seeded.randf()) * g.r
			var pos := Vector3(g.x + cos(a) * d, 0, g.z + sin(a) * d)
			pos.y = h(pos.x, pos.z)
			if cave and WorldMap.pocket(pos.x, pos.z) > -1.3: continue
			var ok := pos.y < WorldMap.WATER - 0.8 and pos.y > WorldMap.WATER - 1.5 if skill == "fishing" else WorldMap.slope(pos.x, pos.z) < 0.6 and pos.y > WorldMap.WATER + 0.3 and not blocked(pos + Vector3.UP * 1.2, 1.1)
			var gap: float = {"lumberjacking": 5.0, "foraging": 2.9}.get(skill, 4.0)
			var crowded: bool = WorldMap.path_dist(pos.x, pos.z) < 2.8 or (WorldMap.CHESTS + WorldMap.STONES).any(func(q): return Vector2(q.x - pos.x, q.z - pos.z).length() < 4)
			if not ok or crowded or WorldMap.near_cave(pos.x, pos.z) or put.any(func(q): return Vector2(q.x - pos.x, q.z - pos.z).length() < gap): continue
			put.append(pos)
			planted += 1
			var node := GatherNode.new(g.kind)
			node._seed = seeded.randf() * 6
			_list(node, "n%d" % put.size())
			_place(node, pos)
	for c in WorldMap.CHESTS: _place(Chest.new(c), Vector3(c.x, h(c.x, c.z) + c.get("y", 0.0), c.z))
	for s in WorldMap.STONES: _place(Waystone.new(s), Vector3(s.x, h(s.x, s.z), s.z))
	for q in WorldMap.PORTALS: _place(Portal.new(q), Vector3(q.x, h(q.x, q.z), q.z))
	for q in WorldMap.HOARDS: _place(Hoard.new(q), Vector3(q.x, h(q.x, q.z), q.z))
	for q in WorldMap.DOORS: _place(DungeonDoor.new(q), Vector3(q.x, h(q.x + sin(q.turn) * 2, q.z + cos(q.turn) * 2), q.z))
	if delve:
		brush = Rubble.new()
		add_child(brush)
		return delve.furnish()
	if WorldMap.SMITH_ID: _place(Smith.new(WorldMap.SMITH_ID), Vector3(WorldMap.SMITH.x, h(WorldMap.SMITH.x, WorldMap.SMITH.y), WorldMap.SMITH.y))
	for q in WorldMap.KEEPERS: _place(Keeper.new(q), Vector3(q.x, h(q.x, q.z), q.z))
	for q in WorldMap.info(WorldMap.id).WELLS: _place(OfferingWell.new(q), Vector3(q.x, h(q.x, q.z), q.z))
	if Worship.SITES.has(WorldMap.id):
		var site: Dictionary = Worship.SITES[WorldMap.id]
		_place(WorshipWell.new(), Vector3(site.well[0], h(site.well[0], site.well[1]), site.well[1]))
		for i in site.banners.size():
			var q: Array = site.banners[i]
			var flag := GodBanner.new(Worship.GODS.keys()[i % Worship.GODS.size()], q[2])
			flag.position = Vector3(q[0], h(q[0], q[1]), q[1])
			add_child(flag)
	brush = Brush.new()
	add_child(brush)
	for kind in WorldMap.DIG: for i in WorldMap.DIG[kind]:
		var spot := DigSpot.new(kind)
		_list(spot, "d%s%d" % [kind, i])
		_place(spot, Vector3.ZERO)
	if WorldMap.id == "homestead": Homestead.new(self).furnish()

var _patches := {}            ## what can be gathered, by the name the whole party knows it by
func _list(n: Thing, key: String) -> void:
	n.key = key
	_patches[key] = n
## The node, tree or dig spot with this name, or null.
func patch(key: String) -> Thing:
	if not _patches.has(key) and key.begins_with("t"): grove.rouse(int(key.trim_prefix("t")))
	return _patches.get(key)

func _place(n: Node3D, pos: Vector3) -> void:
	n.position = pos
	add_child(n)
	things.append(n)

func _process(delta: float) -> void:
	if cave or not forge: return
	forge.light_energy = 2.4 + sin(Game.time * 13) * 0.25 + sin(Game.time * 7.3) * 0.3
	if Game.fx and randf() < delta * 6: Game.fx.burst(_smoke_at, ["#8a8590", "#a9a4ad"], 1, {"grav": -2.0, "speed": 0.4, "up": 1.0, "size": 0.35, "life": 2.2})
