class_name Flair extends Node3D
## The effects stickers lend a hero. Worn by you and by friends, purely for looks. What each sticker does is in Stickers.ALL.
## Soft drifting bits are CPU particles; things that circle, float or lie on the ground are small pictures moved by hand.
## Pictures are drawn here, a character per pixel: "#" is the color, "+" a lighter shade, "-" a darker one, "o" the outline.
const ART := {
	"dot": ["##", "##"],
	"spark": ["#.", ".#"],
	"bubble": [".###.", "#+..#", "#...#", "#...#", ".###."],
	"sparkle": ["...#...", "...#...", "..#+#..", "##+++##", "..#+#..", "...#...", "...#..."],
	"star": ["..#..", "#####", ".###.", ".#.#."],
	"heart": [".#.#.", "#+###", "#####", ".###.", "..#.."],
	"note": ["..###", "..#.#", "..#.#", "###..", "###.."],
	"petal": [".##.", "#+##", "###.", ".#.."],
	"snow": ["#.#.#", ".###.", "##+##", ".###.", "#.#.#"],
	"coin": [".oooo.", "o####o", "o#++#o", "o#+##o", "o####o", ".oooo."],
	"feather": ["....#", "..##+", ".#+#.", "#+#..", "-#...", "-...."],
	"ankh": [".###.", "#...#", ".###.", "#####", "..#..", "..#.."],
	"bolt": ["..##", ".##.", "####", ".##.", "##..", "#..."],
	"flame": ["..#..", ".##..", ".###.", "##+##", "#+++#", ".#+#."],
	"puff": [".##.", "####", "####", ".##."],
	"query": [".###.", "#...#", "...#.", "..#..", ".....", "..#.."],
	"pebble": [".ooo.", "o+##o", "o###o", "o##-o", ".ooo."],
	"skull": [".ooooo.", "o#####o", "o#o#o#o", "o#####o", ".o#o#o.", ".ooooo."],
	"shield": ["ooooooo", "o#+#-#o", "o#+#-#o", "o##+-#o", ".o###o.", "..ooo.."],
	"wisp": ["...#...", "..##...", ".####..", "##++##.", "#++++#.", "#++++#.", ".####.."],
	"comet": ["..#..", "#####", ".###.", ".#.#."],
	"crown": ["o...o...o", "oo.o#o.oo", "o#o###o#o", "o#######o", "o+#+#+#+o", "ooooooooo"],
	"paw": [".#.#.", "#.#.#", ".....", ".###.", ".###."],
}
var on := []                    ## sticker ids
var _bits: Array[CPUParticles3D] = []
var _around := []               ## [sprite, spec, which, how many]
var _flat := []                 ## what lies on the ground or floats overhead
var _strides := []              ## footprint specs
var _was := Vector3.ZERO
var _foot := 1.0
var _t := 0.0
static var _textures := {}

static func picture(art: String, color: Color) -> ImageTexture:
	var key := art + color.to_html()
	if _textures.has(key): return _textures[key]
	var rows: Array = ART[art]
	var img := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size(): for x in rows[y].length():
		match rows[y][x]:
			"#": img.set_pixel(x, y, color)
			"+": img.set_pixel(x, y, color.lightened(0.55))
			"-": img.set_pixel(x, y, color.darkened(0.3))
			"o": img.set_pixel(x, y, color.darkened(0.62))
	_textures[key] = ImageTexture.create_from_image(img)
	return _textures[key]

static func _paint(tex: Texture2D, billboard := true) -> StandardMaterial3D:
	var m := Fx.flat(Color.WHITE)
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if billboard: m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return m

## Puts on a new set of effects.
func wear(ids: Array) -> void:
	if ids == on: return
	on = ids.duplicate()
	for c in get_children(): c.queue_free()
	_bits.clear()
	_around.clear()
	_flat.clear()
	_strides.clear()
	for id in ids:
		if not Stickers.ALL.has(id): continue
		for part in Stickers.ALL[id].fx:
			match part.kind:
				"rise", "fall", "trail", "swirl": _drift(part)
				"orbit": for i in part.n: _around.append([_sprite(part.art, Color(part.colors[i % part.colors.size()]), 0.34 if part.art != "comet" else 0.5), part, i, part.n])
				"halo": _halo(part)
				"ring": _circle(part)
				"steps": _strides.append(part)

func _drift(q: Dictionary) -> void:
	var bands: bool = q.get("bands", false)
	for i in q.colors.size():
		var c := Color(q.colors[i])
		var p := CPUParticles3D.new()
		var art: Array = ART[q.art]
		var mesh := QuadMesh.new()
		mesh.size = Vector2(art[0].length(), art.size()) * (0.05 if q.art != "dot" else 0.055)
		mesh.material = _paint(picture(q.art, c))
		p.mesh = mesh
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.amount = maxi(1, roundi(float(q.n) / q.colors.size()))
		p.local_coords = q.kind == "swirl"
		p.direction = Vector3.UP
		p.spread = 20.0
		p.gravity = Vector3.ZERO
		p.scale_amount_min = 0.75
		p.scale_amount_max = 1.2
		var shrink := Curve.new()
		for k in [[0.0, 0.0], [0.15, 1.0], [0.7, 1.0], [1.0, 0.0]]: shrink.add_point(Vector2(k[0], k[1]))
		p.scale_amount_curve = shrink
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		p.emission_ring_axis = Vector3.UP
		p.emission_ring_height = 0.6
		p.emission_ring_radius = 0.62
		p.emission_ring_inner_radius = 0.2
		p.position.y = 0.5
		match q.kind:
			"rise":
				p.lifetime = 0.55 if q.get("quick", false) else (2.4 if q.get("slow", false) else 1.5)
				var v := 0.55 if q.get("slow", false) else 1.1
				p.initial_velocity_min = v * 0.7
				p.initial_velocity_max = v * 1.3
				if q.get("quick", false): p.emission_ring_height = 1.4
			"fall":
				p.lifetime = 2.0
				p.position.y = 2.3
				p.direction = Vector3.DOWN
				p.emission_ring_radius = 0.95
				p.emission_ring_inner_radius = 0.0
				p.initial_velocity_min = 0.7
				p.initial_velocity_max = 1.1
				p.angular_velocity_min = -60
				p.angular_velocity_max = 60
			"trail":
				p.lifetime = 0.8 if bands else 1.1
				p.emission_ring_radius = 0.04 if bands else 0.3
				p.emission_ring_inner_radius = 0.0
				p.emission_ring_height = 0.02 if bands else 0.9
				p.position.y = 0.45 + i * 0.13 if bands else 0.7
				p.initial_velocity_min = 0.0
				p.initial_velocity_max = 0.0 if bands else 0.3
				if bands:
					p.scale_amount_min = 1.3
					p.scale_amount_max = 1.3
				p.set_meta("moving", true)
			"swirl":
				p.lifetime = 1.2
				p.position.y = 0.1
				p.emission_ring_height = 0.05
				p.emission_ring_radius = 0.7
				p.emission_ring_inner_radius = 0.55
				p.initial_velocity_min = q.tall * 0.6
				p.initial_velocity_max = q.tall * 0.95
				p.spread = 2.0
				p.orbit_velocity_min = 0.0
				p.set_meta("spin", 5.0)
		add_child(p)
		_bits.append(p)

func _sprite(art: String, c: Color, size: float) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = picture(art, c)
	s.pixel_size = size / s.texture.get_width()
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = false
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(s)
	return s

func _halo(q: Dictionary) -> void:
	var n: Node3D
	if q.art == "ring":
		var m := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.24
		t.outer_radius = 0.32
		t.rings = 14
		t.ring_segments = 5
		m.mesh = t
		m.material_override = Fx.flat(Color(q.colors[0]))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		n = m
	else: n = _sprite(q.art, Color(q.colors[0]), 0.62)
	_flat.append([n, q])

## Something drawn on the ground: a target, or a circle of signs.
func _circle(q: Dictionary) -> void:
	var c := Color(q.colors[0])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bands := [[0.0, 0.16, c], [0.34, 0.5, Color.WHITE], [0.66, 0.82, c]] if q.art == "target" else [[0.6, 0.65, c], [0.86, 0.94, c]]
	for b in bands: for i in 36:
		for v in [[i, 0], [i, 1], [i + 1, 1], [i, 0], [i + 1, 1], [i + 1, 0]]:
			st.set_color(b[2])
			st.add_vertex(Combat.dir(v[0] * TAU / 36) * b[v[1]])
	if q.art == "circle": for i in 6: # signs between the two rings
		var a := i * TAU / 6
		for v in [Vector2(-0.09, 0.68), Vector2(0, 0.84), Vector2(0.09, 0.68), Vector2(-0.05, 0.56), Vector2(0, 0.42), Vector2(0.05, 0.56)]:
			st.set_color(c.lightened(0.35))
			st.add_vertex(Combat.dir(a) * v.y + Combat.dir(a + PI / 2) * v.x)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := Fx.flat(Color(1, 1, 1, 0.8), true)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	_flat.append([m, q])

func _process(delta: float) -> void:
	if not on: return
	var who := get_parent() as Node3D
	if who == null: return
	_t += delta
	var at := who.global_position
	var moved := Vector2(at.x - _was.x, at.z - _was.z).length()
	if moved > 4.0: _was = at # blinked, or woke up somewhere else
	var close: bool = who == Game.player and Game.first_person() # nothing should hang in front of your eyes
	var fast := moved / maxf(delta, 0.001) > 1.0
	for p in _bits:
		p.emitting = not (p.has_meta("moving") and not fast) and not close
		if p.has_meta("spin"): p.rotation.y += p.get_meta("spin") * delta
	for q in _around:
		var s: Sprite3D = q[0]
		var spec: Dictionary = q[1]
		var a: float = _t * (3.4 if spec.get("fast", false) else 1.5) + q[2] * TAU / q[3]
		var r: float = spec.get("wide", 0.85)
		s.position = Vector3(cos(a) * r, spec.get("high", 0.95) + sin(_t * 2.1 + q[2] * 2.0) * 0.12, sin(a) * r)
		s.visible = not close
		if spec.art == "comet": Game.fx.burst(s.global_position, ["#fff2a8", "#a8d8ff"], 1, {"speed": 0.1, "up": 0.1, "size": 0.12, "life": 0.45, "grav": 0.0, "spread": 0.02})
	for q in _flat:
		var n: Node3D = q[0]
		if q[1].kind == "ring":
			n.rotation.y = _t * 0.6
			n.global_position = Vector3(at.x, Game.world.floor_at(at) + 0.07, at.z)
			n.visible = at.y - n.global_position.y < 3.0
		else:
			n.position.y = 1.98 + sin(_t * 2.0) * 0.05
			n.visible = not close
	if _strides and moved < 4.0 and Combat.flat_dist(at, _was) > 0.0:
		_walked += Combat.flat_dist(at, _was)
		if _walked > 0.9 and at.y - Game.world.floor_at(at) < 0.2:
			_walked = 0.0
			_foot = -_foot
			for q in _strides: _print(q, at, Combat.angle_to(_was, at))
	_was = at
var _walked := 0.0

## One footprint. It fades by itself, wherever you go next.
func _print(q: Dictionary, at: Vector3, a: float) -> void:
	var m := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.34, 0.34) if q.art == "paw" else Vector2(0.4, 0.48)
	quad.orientation = PlaneMesh.FACE_Y if q.art == "paw" else PlaneMesh.FACE_Z
	m.mesh = quad
	var mat := _paint(picture(q.art, Color(q.colors[0 if _foot > 0 else -1])), false)
	if q.art != "paw": mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_to_group("temporary")
	Game.world.add_child(m)
	m.global_position = Vector3(at.x, Game.world.floor_at(at) + (0.06 if q.art == "paw" else 0.24), at.z) + Combat.dir(a + PI / 2) * 0.16 * _foot
	m.rotation.y = a + PI
	var t := m.create_tween()
	t.tween_interval(0.7)
	t.tween_property(m, "scale", Vector3.ONE * 0.01, 0.7)
	t.tween_callback(m.queue_free)
