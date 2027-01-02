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
	Net.tell("burst", [at, colors, n, o])
	var spread: float = o.get("spread", 0.2)
	for i in n:
		if _p.size() >= MAX: return
		var a := randf() * TAU
		var s: float = randf_range(0.2, 1) * o.get("speed", 4.0)
		_p.append({"at": at + Vector3(randf_range(-spread, spread), randf_range(-spread, spread), randf_range(-spread, spread)), "v": Vector3(cos(a) * s, randf_range(0.2, 1) * o.get("up", 3.0), sin(a) * s), "c": Color(colors[i % colors.size()]), "s": o.get("size", 0.12) * randf_range(0.6, 1.3), "t": 0.0, "life": o.get("life", 0.5) * randf_range(0.6, 1.2), "g": o.get("grav", 12.0)})

func ring(at: Vector3, radius: float, color: Color, life := 0.4) -> void: arc(at + Vector3.UP * 0.25, 0, radius, 360, color, life, 0.82)

func clear() -> void:
	_p.clear()
	_mm.visible_instance_count = 0
	for child in get_children():
		if child is MeshInstance3D: child.queue_free()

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
	Net.tell("arc", [at, facing, radius, degrees, color, life, inner], Net.voice == "mob")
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
	Net.tell("impact", [at, crit, guarded])
	if crit and not guarded: _critical(at + Combat.dir(Game.cam_yaw)*.28)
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

# Local +Z is the direction of attack. All the layers of a swing share
# one mesh and a single fade, independent of combat timing and loot rolls.
func _effect(st: SurfaceTool, at: Vector3, facing: float, life: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = flat(Color(1,1,1,.98), true)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at
	m.rotation.y = facing
	add_child(m)
	var fade := m.create_tween()
	fade.tween_property(m.material_override, "albedo_color:a", 0.0, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fade.tween_callback(m.queue_free)
	return m

func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ink: Color) -> void:
	st.set_color(ink)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

# The point leads each thrust. The two shorter streaks stay inside the hit cone.
func _thrust(st: SurfaceTool, reach: float, move: String) -> void:
	var height := .11 if move == "jab_high" else (-.09 if move == "lance" else -.02)
	var width := .19 if move == "lance" else .11
	for i in range(-1,2):
		var tip := Vector3(-.43+i*.16, height+i*.08, reach*(1.0-.19*absi(i)))
		var root := Vector3(tip.x,tip.y,1.25+absf(i)*.45)
		var wing := Vector3(width,-width*.7,0)*(1.0-.52*absi(i))
		for k in 3:
			var c: Color = [Color("#20897488"),Color("#58eabe"),Color("#e4fff6")][k]
			var w: Vector3 = wing*[2.3,1.0,.4][k]
			var mid := root.lerp(tip,.78)
			_triangle(st,root,mid-w,mid+w,c)
			_triangle(st,mid-w,tip,mid+w,c)

func _blade_dash(st: SurfaceTool, reach: float, move: String) -> void:
	var ink := Color("#af9bff")
	if move == "moon_dash": ink = Color("#71cdff")
	elif move == "fang_dash": ink = Color("#ff607b")
	var width := .24 if move == "ambush" else .15
	for lane in range(-1,2):
		var tip := Vector3(lane*.28,.12*lane,reach*(1.0-.18*absi(lane)))
		var start := Vector3(lane*.45,-.08,.52)
		var mid := start.lerp(tip,.56)
		for layer in 3:
			var wing: Vector3 = Vector3(width,width*.55,0)*[1.4,.75,.24][layer]
			var c: Color = [Color(ink,.34),ink,Color.WHITE][layer]
			_triangle(st,start,mid-wing,mid+wing,c)
			_triangle(st,mid-wing,tip,mid+wing,c)

func swing(at: Vector3, facing: float, reach: float, degrees: float, weapon: String, heavy: bool, reverse: bool) -> void:
	Net.tell("swing", [at, facing, reach, degrees, weapon, heavy, reverse])
	var life := .28 if heavy else .18
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sign_x := -1.0 if reverse and weapon != "backswing" else 1.0
	var dash := weapon in ["fang_dash","moon_dash","shade_dash","ambush"]
	var thrust := dash or weapon in ["jab","jab_high","lance"]
	var twins := weapon in ["twin_cross","whirl"]
	if weapon == "whirl": life = .24
	var fury := weapon in ["hew","backswing","cleave","rupture"]
	var chop := weapon in ["cleave","sundering","rupture","judgment","sun_smite"]
	if dash:
		_blade_dash(st,reach,weapon)
	elif thrust:
		_thrust(st,reach,weapon)
	elif weapon in ["gloves","lead","cross","rush_fist","uppercut"]:
		for i in range(-2,3):
			var a := Vector3(i*.14,i*.07,.35+absf(i)*.12)
			var b := Vector3(i*.21,i*.11,reach*(1-.12*absf(i)))
			if weapon == "uppercut":
				a.y -= .54
				b.y += .85
				b.z *= .70
			elif weapon in ["lead","cross"]:
				b.x *= .56
				b.y *= .56
			var w := Vector3(.07,-.08,0)
			_triangle(st,a,b-w,b+w,Color("#ff943d"))
			_triangle(st,a.lerp(b,.32),b-w*.48,b+w*.48,Color("#fff2ac"))
	else:
		var sweep := deg_to_rad(degrees)
		var edge := Color("#ffb144") if heavy else Color("#89dbff")
		if weapon == "daggers": edge = Color("#e49aff") if heavy else Color("#b695ff")
		if twins or weapon in ["right_fang","left_fang"]: edge = Color("#ff5573")
		if weapon in ["moon_cut","moon_rise"]: edge = Color("#75c9ff")
		if weapon in ["shade_cut","shade_rise"]: edge = Color("#b78cff")
		if fury: edge = Color("#ff902d") if heavy else Color("#fa4a35")
		if weapon in ["backfist","hook"]: edge = Color("#ff9538")
		if weapon == "sun_smite": edge = Color("#ffe175")
		if weapon == "reap": edge = Color("#58eabe")
		if weapon in ["guard_cut","riposte"]: edge = Color("#a7bfff")
		if weapon in ["judgment","sundering"]: edge = Color("#ffda78")
		for blade in (2 if weapon == "daggers" or fury or twins else 1):
			var slope := sign_x * (.65 if blade == 0 else -.65)
			if weapon == "whirl": slope = .08
			elif weapon == "twin_cross": slope *= 1.65
			if fury: slope = 1.12 if weapon == "backswing" else -1.12
			if weapon == "reap": slope = .14
			var radius := reach*(1.0-blade*.12)
			for layer in 3:
				var last := Vector3.ZERO
				var last_inner := Vector3.ZERO
				var tint: Color = [Color(edge,.42),edge,Color.WHITE][layer]
				for i in 25:
					var u := float(i)/24
					var a := sweep*(u-.5)
					var dir := Combat.dir(a)
					var h := Vector3.UP*(slope*(u-.5)+.13*blade)
					if chop: h.y = .95-1.57*sin(PI*u)+blade*.18
					var width := sin(PI*u)*(.32 if heavy else .21)
					if weapon in ["moon_cut","moon_rise","whirl"]: width *= .58
					if fury: width *= 1.25 if blade == 0 else .18
					var outer := h+dir*radius
					var inner: Vector3 = h+dir*radius*(1-width*[1.0,.48,.16][layer])
					if i:
						_triangle(st,last,last_inner,outer,tint)
						_triangle(st,last_inner,inner,outer,tint)
					last = outer
					last_inner = inner
	if fury and chop:
		# A low fan of embers marks the blade landing. Shared mesh and lifetime.
		for i in range(-5,6):
			var base := Vector3(i*.055,-.59,reach*.84)
			var tip := base + Vector3(i*.21,.22+.13*((i+6)*3%5),-.16*absi(i))
			var w := Vector3(.045,.015,.08)
			_triangle(st,base-w,tip,base+w,Color("#ff702b"))
			_triangle(st,base-w*.55,base.lerp(tip,.68),base+w*.55,Color("#fff4a4"))
	var m := _effect(st,at,facing,life)
	var tw := m.create_tween().set_parallel()
	tw.tween_property(m,"scale",Vector3.ONE,life*.55).from(Vector3(1,1,.5) if thrust else Vector3(.66,.7,.66)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if thrust:
		tw.tween_property(m,"scale:z",.72,life*.38).set_delay(life*.62)
	elif chop:
		tw.tween_property(m,"position:y",at.y-.14,life*.7).from(at.y+.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	elif weapon != "gloves":
		tw.tween_property(m,"rotation:y",facing+sign_x*.18,life).from(facing-sign_x*.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

# Faceted shards: blue ice heaves up in a circle, fire blooms outward,
# bolts and sparks produce smaller star-shaped splinters.
func eruption(at: Vector3, kind: String, radius: float) -> void:
	Net.tell("eruption", [at, kind, radius])
	var ice := kind == "frost"
	var fire := kind == "fire"
	var count := 20 if ice else (14 if fire else 7)
	var tint := Color("#66dfff" if ice else ("#ff7028" if fire else ("#d580ff" if kind == "spark" else "#57b2ff")))
	if Shot.MAGIC.has(kind): tint = Color(Shot.MAGIC[kind])
	var life := .58 if ice else (.41 if fire else .24)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in count:
		var a := TAU*i/count
		var dir := Combat.dir(a)
		var length := .62+.38*absf(sin(i*7.7+1.0))
		if fire:
			var side := dir.cross(Vector3.UP)
			var root := dir*radius*.12
			var knee := dir*radius*.35+Vector3.UP*.38
			var top := dir*radius*(.37+.26*length)+Vector3.UP*length*1.48+side*.24
			for core in [false,true]:
				var wing := side*(.13 if core else .33)
				var base_color := Color("#fff7ae" if core else "#ff6b27")
				var apex := knee.lerp(top,.58) if core else top
				_triangle(st,root,knee-wing,knee+wing,base_color)
				_triangle(st,knee-wing,apex,knee+wing,Color("#ffcc44" if core else "#ff8832"))
			continue
		var base := dir*radius*(.52+.21*length if ice else .15)
		var tip := dir*radius*(.96 if ice else .52)*length
		tip.y = minf(radius*.72,1.85)*length*(.7 if ice else 1.35)
		var w := dir.cross(Vector3.UP)*minf(.23,radius*.1)
		var ridge := base+dir*w.length()
		_triangle(st,base-w,ridge,tip,tint)
		_triangle(st,ridge,base+w,tip,tint.lightened(.5))
		_triangle(st,base+w,base-w,tip,Color(tint,.55))
		_triangle(st,ridge-w*.22,ridge+w*.22,tip,Color.WHITE)
	var m := _effect(st,at,0,life)
	var tw := m.create_tween()
	tw.tween_property(m,"scale",Vector3.ONE,life*.42).from(Vector3(.28,.05,.28)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(m,"scale",Vector3(1.13,.05,1.13),life*.58).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _critical(at: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var axis := Vector3.RIGHT.rotated(Vector3.BACK,PI*i/4+.15)
		var side := Vector3(-axis.y,axis.x,0)
		var tip := axis*(1.32 if i%2 else .82)
		var root := axis*.48
		for sign_y in [-1,1]:
			var corner: Vector3 = axis*.74+side*sign_y*.115
			_triangle(st,root,corner,tip,Color("#f97522"))
			_triangle(st,root,corner.lerp(axis*.74,.48),tip,Color("#fff7ab"))
	var m := _effect(st,at,Game.cam_yaw,.29)
	m.create_tween().tween_property(m,"scale",Vector3.ONE*1.28,.29).from(Vector3.ONE*.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## A ship's anchor on a length of chain. It drops out of the sky, bites into the ground, stands there, and is hauled back up.
static var _anchor: ArrayMesh
func anchor(at: Vector3, facing: float, fall: float) -> void:
	Net.tell("anchor", [at, facing, fall], true)
	if not _anchor:
		var b := Shapes.Batch.new()
		b.add("iron", Shapes.box(0.26, 2.3, 0.26), 0, 0.35).add("trim", Shapes.box(0.3, 0.16, 0.3), 0, 1.0)
		b.add("trim", Shapes.box(1.5, 0.2, 0.2), 0, 2.2)
		for s in [-1, 1]:
			b.add("trim", Shapes.blob(0.17, 1, 0), s * 0.78, 2.3)
			for i in 5: # the curved arms
				var a := i * 0.27
				b.add("iron", Shapes.box(0.36, 0.27, 0.26), s * sin(a) * 1.05, 1.12 - cos(a) * 1.05, 0, 0, 0, s * a)
			b.add("trim", Shapes.cyl(0.26, 0, 0.56, 4), s * 0.98, 0.7, 0, PI / 4, 0, s * -0.35)
		for i in 10: b.add("iron", Shapes.cyl(0.24, 0.24, 0.09, 8), cos(i * TAU / 10) * 0.24, 2.86 + sin(i * TAU / 10) * 0.24, 0, 0, PI / 2)
		for i in 14: b.add("chain", Shapes.box(0.2 if i % 2 else 0.09, 0.34, 0.09 if i % 2 else 0.2), 0, 3.1 + i * 0.32)
		_anchor = b.mesh({"iron": flat(Color("#4d5c78")), "trim": flat(Color("#e0a94e")), "chain": flat(Color("#8494ad"))})
	var m := MeshInstance3D.new()
	m.mesh = _anchor
	m.scale = Vector3.ONE * 1.25
	m.rotation.y = facing
	m.position = at + Vector3.UP * 12
	add_child(m)
	arc(at + Vector3.UP * 0.2, 0, 4.4, 360, Color("#8fd0e0"), fall, 0.6)
	var t := m.create_tween()
	t.tween_property(m, "position", at + Vector3.DOWN * 0.45, fall).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func():
		burst(at + Vector3.UP * 0.2, ["#8a8078", "#d8c8a8", "#5a4a52"], 34, {"speed": 7.0, "up": 7.0, "size": 0.22, "life": 0.8}))
	t.tween_property(m, "rotation:z", 0.09, 0.05)
	t.tween_property(m, "rotation:z", 0.0, 0.18)
	t.tween_interval(0.75)
	t.tween_property(m, "position", at + Vector3.UP * 14, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(m.queue_free)

## Red ground that is about to hurt: "cone", "lane" or "donut" (safe in the middle). Follows the lie of the land.
const CONE := 1.0     ## half its width, in radians
const LANE := 1.7     ## half its width, in meters
const HOLLOW := 0.42  ## share of a donut that is safe
func warn(shape: String, at: Vector3, facing: float, reach: float, sec: float) -> void:
	Net.tell("warn", [shape, at, facing, reach, sec], true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var spot := func(u: float, v: float) -> Vector3: # u across, v outward, both 0 to 1
		var q: Vector3
		match shape:
			"cone": q = Combat.dir(facing + (u - 0.5) * 2 * CONE) * reach * v
			"lane": q = Combat.dir(facing) * reach * v + Combat.dir(facing + PI / 2) * (u - 0.5) * 2 * LANE
			_: q = Combat.dir(u * TAU) * reach * lerpf(HOLLOW, 1.0, v)
		var g := WorldMap.height(at.x + q.x, at.z + q.z)
		return Vector3(q.x, (g if absf(g - at.y) < 3.0 else at.y) - at.y + 0.16, q.z)
	var across := 40 if shape == "donut" else 12
	var out := 7
	for i in across: for j in out:
		var edge: bool = j == out - 1 or (shape == "donut" and j == 0) or (shape != "donut" and i in [0, across - 1])
		for c in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]:
			st.set_color(Color("#ff4a3c", 0.85 if edge else 0.34))
			st.add_vertex(spot.call(float(i + c[0]) / across, float(j + c[1]) / out))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := flat(Color(1, 1, 1, 0.98), true)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at
	add_child(m)
	var tw := m.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.98, sec).from(0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(m.queue_free)

## A jagged bolt between two points.
func bolt(from: Vector3, to: Vector3, color: Color) -> void:
	Net.tell("bolt", [from, to, color])
	preload("res://actors/weave_art.gd").new("chain", [color]).impact(from, .24, to-from)

func motes(at: Vector3, tint: Color, size: float) -> void:
	Net.tell("motes", [at, tint, size])
	for i in 24:
		if _p.size() >= MAX: return
		var dir := Combat.dir(i*2.4)
		var height := float(i%7)/7
		var start := at + (dir*.26 + Vector3.UP*(.16+height))*size
		var velocity := dir*(.5+height)+Vector3.UP*(1.4+height)
		_p.append({"at":start,"v":velocity,"c":tint.lightened(.22*(i%4)),"s":.11*size,"t":0.0,"life":.45+.38*height,"g":1.5})

const FighterArt := preload("res://actors/fighter_art.gd")

func fighter(kind: String, at: Vector3, facing: float, beat := 0, source: Node3D = null) -> void:
	if not FighterArt.LIFE.has(kind): return
	Net.tell("fighter", [kind,at,facing,beat])
	var art := FighterArt.new(kind,[])
	art.rotation.y = facing
	art.beat = beat
	if kind in ["shield_wall","blood_frenzy"]: art.follow = source
	art.impact(at,FighterArt.LIFE[kind])

const RangerArt := preload("res://actors/ranger_art.gd")

func ranger(kind: String, at: Vector3, facing: float) -> void:
	if kind not in ["hawk_strike","rain_mark","rain_of_ruin"]: return
	Net.tell("ranger",[kind,at,facing])
	var art := RangerArt.new(kind,[])
	art.rotation.y = facing
	art.impact(at,RangerArt.LIFE[kind])

const ThiefArt := preload("res://actors/thief_art.gd")

func thief(kind: String, at: Vector3, facing: float, beat := 0, source: Node3D = null) -> void:
	if not ThiefArt.LIFE.has(kind): return
	Net.tell("thief",[kind,at,facing,beat])
	var art := ThiefArt.new(kind,[])
	art.rotation.y = facing
	art.beat = beat
	if kind=="black_mist": art.source=source
	art.impact(at,ThiefArt.LIFE[kind])

const MageArt := preload("res://actors/mage_art.gd")

func mage(kind: String, at: Vector3, facing: float, size := Vector3.ONE) -> void:
	if not MageArt.LIFE.has(kind): return
	Net.tell("mage",[kind,at,facing,size])
	var art := MageArt.new(kind,[])
	art.scale = size
	art.rotation.y = facing
	art.impact(at,MageArt.LIFE[kind])

const PirateArt := preload("res://actors/pirate_art.gd")

func pirate(kind: String, at: Vector3, facing: float, beat := 0, relay := true) -> void:
	if not PirateArt.LIFE.has(kind): return
	if relay: Net.tell("pirate",[kind,at,facing,beat])
	var art := PirateArt.new(kind,[])
	art.rotation.y = facing
	art.beat = beat
	art.impact(at,PirateArt.LIFE[kind])

const MovementArt := preload("res://actors/movement_art.gd")

func movement(kind: String, at: Vector3, facing: float, who: Node3D) -> void:
	if not MovementArt.LIFE.has(kind): return
	Net.tell("movement",[kind,at,facing])
	var art := MovementArt.new(kind,[])
	art.rotation.y = facing
	if kind in ["leap","cartwheel","flash_step","recoil","tumble"]:
		art.source = who
		art.path.append(Vector3.ZERO)
	art.impact(at,MovementArt.LIFE[kind])

const StarterArt := preload("res://actors/starter_art.gd")

func starter(kind: String, at: Vector3, facing: float, relay := true) -> void:
	if not StarterArt.TIMES.has(kind): return
	if relay: Net.tell("starter",[kind,at,facing])
	var art := StarterArt.new(kind,[])
	art.rotation.y=facing
	art.impact(at,StarterArt.TIMES[kind])

const AlphaArt := preload("res://actors/alpha_art.gd")
func alpha(kind: String, at: Vector3, facing: float, radius: float, seconds: float, relay := true) -> void:
	if relay: Net.tell("alpha", [kind, at, facing, radius, seconds], true)
	var art := AlphaArt.new(kind, [])
	art.rotation.y = facing
	art.radius = radius
	art.impact(at, seconds)

const SphinxArt := preload("res://actors/sphinx_art.gd")
func sphinx(kind: String, at: Vector3, facing: float, radius: float, seconds: float, relay := true) -> void:
	if relay: Net.tell("sphinx", [kind, at, facing, radius, seconds], true)
	var art := SphinxArt.new(kind, [])
	art.rotation.y = facing
	art.radius = radius
	art.impact(at, seconds)

const WarlordArt := preload("res://actors/warlord_art.gd")
func warlord(boss: Mob, kind: String, seconds: float, relay := true) -> void:
	if boss.form != "sandgoblin_chieftain" or kind not in WarlordArt.KINDS: return
	if relay: Net.tell("warlord", [boss.nid, kind, seconds], true)
	var art := WarlordArt.new(kind, [])
	art.boss = boss
	art.rotation.y = boss.facing
	art.scale = Vector3.ONE*boss.grow
	art.impact(boss.global_position, seconds)

func warlord_slam(at: Vector3, weight: float, relay := true) -> void:
	if relay: Net.tell("warlord_slam", [at, weight], true)
	var art := WarlordArt.new("slam", [])
	art.scale = Vector3.ONE*weight
	art.impact(at, .43+.06*weight)

const WarrenArt := preload("res://actors/warren_art.gd")
func warren(chief: Mob, kind: String, seconds: float, at := Vector3.INF, relay := true) -> void:
	if chief.form != "goblin_chieftain" or kind not in WarrenArt.KINDS: return
	if at == Vector3.INF: at = chief.global_position
	if relay: Net.tell("warren", [chief.nid, kind, seconds, at], true)
	var art := WarrenArt.new(kind, [])
	art.source = chief
	art.rotation.y = chief.facing
	art.radius = chief.def.boss.slam
	art.impact(at, seconds)

const JadeArt := preload("res://actors/jade_art.gd")
## The Jadewood's warnings and strikes. `end` is where a thrown gourd comes down.
func jade(kind: String, at: Vector3, facing: float, radius: float, seconds: float, elem := "", end := Vector3.ZERO, relay := true) -> void:
	if relay: Net.tell("jade", [kind, at, facing, radius, seconds, elem, end], true)
	var art := JadeArt.new(kind, elem)
	art.radius = radius
	art.rotation.y = facing
	art.impact(at, seconds, end - at if kind == "gourd" else Vector3.ZERO)

const WormArt := preload("res://actors/worm_art.gd")
func worm(kind: String, at: Vector3, radius: float, seconds: float, relay := true, facing := 0.0) -> void:
	if relay: Net.tell("worm", [kind, at, radius, seconds], true)
	var art := WormArt.new(kind, [])
	art.radius = radius
	art.rotation.y = facing
	art.impact(at, seconds)

const DesertArt := preload("res://actors/desert_art.gd")
func desert(m: Mob, kind: String, at: Vector3, facing: float, radius: float, seconds: float, relay := true) -> void:
	if relay: Net.tell("desert", [m.nid,kind,at,facing,radius,seconds], true)
	var art := DesertArt.new(kind, [])
	art.source = m
	art.rotation.y = facing
	art.radius = radius
	art.impact(at, seconds)

const Sandband := preload("res://actors/sandband.gd")
func band(m: Mob, kind: String, at: Vector3, seconds: float, radius := 0.0, relay := true) -> void:
	if relay: Net.tell("band", [m.nid,kind,at,seconds,radius], true)
	var art := Sandband.new(kind, [])
	art.source=m
	art.radius=radius
	art.impact(at,seconds)
