class_name BoxOpening extends VBoxContainer
## Opening a Material Box: drag along the paper seal, from either end, and it tears as you go. Let go halfway and it stays torn.
## The light that gets out has the color of the best thing inside.
var menu: Menu
var box := ""
var torn := 0.0              ## 0 to 1 along the seal
var opened := false
var prizes := []
var _way := 0                ## 1 tears left to right, -1 right to left
var _view := SubViewportContainer.new()
var _stage := SubViewport.new()
var _cam := Camera3D.new()
var _crate := Node3D.new()
var _lid := Node3D.new()
var _strip := MeshInstance3D.new()
var _curl := MeshInstance3D.new()
var _gap := MeshInstance3D.new()
var _light := OmniLight3D.new()
var _shards := CPUParticles3D.new()
var _cards: HBoxContainer
var _foot: HBoxContainer
var _hint: Label
var _shake := 0.0
var _t := 0.0
var _last_rip := 0.0
const LONG := 2.5            ## length of the seal, in meters
const SEAM := Vector3(0, 1.26, 0.83)

func _init(m: Menu, which: String) -> void:
	menu = m
	box = which
	name = "BoxOpening"
	add_theme_constant_override("separation", 7)

func _ready() -> void:
	prizes = Stickers.sealed(box)
	var tomb: bool = Items.ALL[box].box == "tomb"
	var glow := Stickers.glow(prizes)
	_view.stretch = true
	_view.name = "Crate"
	_view.custom_minimum_size = Vector2(900, 300)
	_view.gui_input.connect(_on_crate)
	_view.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_stage.own_world_3d = true
	_stage.transparent_bg = true
	_stage.msaa_3d = Viewport.MSAA_4X
	_view.add_child(_stage)
	_cam.fov = 34
	_stage.add_child(_cam)
	_cam.look_at_from_position(Vector3(0, 2.3, 4.9), Vector3(0, 0.98, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.5, 0)
	sun.light_energy = 0.9
	_stage.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#a8a4c8")
	env.environment.ambient_light_energy = 0.5
	_stage.add_child(env)
	_stage.add_child(_crate)
	# the crate
	var wood := "sandstone" if tomb else "planks"
	var trim := "gold" if tomb else "metal"
	var b := Shapes.Batch.new()
	b.add(wood, Shapes.box(2.4, 1.2, 1.6))
	for x in [-1.12, 1.12]: for z in [-0.72, 0.72]: b.add(trim, Shapes.box(0.26, 1.22, 0.26), x, 0, z)
	b.add(trim, Shapes.box(2.5, 0.16, 1.7)).add("darkwood", Shapes.box(2.2, 0.06, 1.4), 0, 1.17)
	if tomb: b.add("turquoise", Shapes.cyl(0.34, 0.34, 0.1, 16), 0, 0.62, 0.8, 0, PI / 2).add("gold", Shapes.cyl(0.2, 0.2, 0.14, 16), 0, 0.62, 0.8, 0, PI / 2)
	else:
		b.add("bone", Shapes.blob(0.24, 0.95, 0), 0, 0.62, 0.84)
		for s in [-1, 1]: b.add("deepwood", Shapes.blob(0.06, 1, 0), s * 0.09, 0.66, 1.05).add("bone", Shapes.box(0.7, 0.09, 0.07), 0, 0.6, 0.82, 0, 0, s * 0.6)
	_crate.add_child(b.node())
	var l := Shapes.Batch.new()
	l.add(wood, Shapes.box(2.46, 0.34, 1.66), 0, 0, 0.83).add(trim, Shapes.box(2.52, 0.1, 1.72), 0, 0.26, 0.83)
	for x in [-1.12, 1.12]: l.add(trim, Shapes.box(0.28, 0.38, 1.74), x, 0, 0.83)
	_lid.add_child(l.node())
	_lid.position = Vector3(0, 1.22, -0.83)
	_crate.add_child(_lid)
	# the seal over the seam, and what's behind it
	var red := Color("#46b4ac") if tomb else Color("#d9443c")
	for q in [[_strip, red, true], [_curl, red.lightened(0.2), true], [_gap, glow, false]]:
		var m: MeshInstance3D = q[0]
		m.material_override = Fx.flat(q[1])
		_crate.add_child(m)
	_light.light_color = glow
	_light.omni_range = 4.0
	_light.light_energy = 0.0
	_light.position = Vector3(0, 1.5, 1.6)
	_crate.add_child(_light)
	var bit := QuadMesh.new()
	bit.size = Vector2(0.07, 0.07)
	var ink := Fx.flat(Color.WHITE, true)
	ink.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	bit.material = ink
	_shards.mesh = bit
	_shards.emitting = false
	_shards.amount = 40
	_shards.lifetime = 0.8
	_shards.color = glow.lightened(0.3)
	_shards.direction = Vector3(0, 0.6, 1)
	_shards.spread = 40
	_shards.initial_velocity_min = 0.8
	_shards.initial_velocity_max = 2.4
	_shards.gravity = Vector3(0, -3, 0)
	_crate.add_child(_shards)
	_cards = Kit.row([], 12)
	_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards.custom_minimum_size.y = 168
	_hint = Kit.label("", 22, Kit.INK)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot = Kit.row([], 12)
	_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	_foot.custom_minimum_size.y = 46
	var name_ := Kit.title(Items.ALL[box].name, 28, Items.color(box))
	name_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for c in [name_, Kit.grow(_view, true), _hint, _cards, _foot]: add_child(c)
	_words()
	_tear(0.0)

func _words() -> void:
	for c in _foot.get_children(): c.queue_free()
	var left := Hero.count(box)
	if not opened:
		_hint.text = "Drag along the seal to tear it open" if torn <= 0 else "Keep going"
		_foot.add_child(Kit.label("%d to open" % left, 20, Kit.DIM))
		return
	_hint.text = ""
	if prizes.any(func(q): return q.has("sticker")):
		var see := Kit.button("Go to stickers", func():
			menu.mode = "menu"
			menu.go("stickers"))
		see.name = "SeeStickers"
		_foot.add_child(see)
	if left > 0:
		var again := Kit.primary("Open another  (%d left)" % left, menu.open_box.bind(box))
		again.name = "OpenAnother"
		_foot.add_child(again)
	_foot.add_child(Kit.button("Done", menu.close))

## Draws the seal as it stands: what's left of it, the loose end curling away, and the light behind the part that's gone.
func _tear(k: float) -> void:
	torn = k
	var gone := LONG * k
	var from := -LONG / 2 if _way >= 0 else LONG / 2
	var s := 1.0 if _way >= 0 else -1.0
	var edge := from + s * gone
	_bar(_strip, edge, from + s * LONG, 0.3, SEAM.y, SEAM.z + 0.09)
	_bar(_gap, from, edge, 0.1, SEAM.y - 0.03, SEAM.z + 0.05)
	_curl.visible = k > 0.0 and k < 1.0
	if _curl.visible: # a spiral of paper, longer the more you've pulled
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 6 + int(k * 26)
		var at := Vector2(edge, SEAM.z + 0.1)
		var a := 0.0
		for i in n:
			var next := at + Vector2(-s * cos(a), sin(a)) * 0.09
			for v in [[at, -1], [at, 1], [next, 1], [at, -1], [next, 1], [next, -1]]:
				st.set_color(Color.WHITE)
				st.add_vertex(Vector3(v[0].x, SEAM.y + v[1] * 0.15 + i * 0.004, v[0].y))
			at = next
			a += 0.42 + i * 0.012
		_curl.mesh = st.commit()
		_curl.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	_light.light_energy = k * 2.2
	_light.position.x = lerpf(from, edge, 0.6)
	_shards.position = Vector3(edge, SEAM.y, SEAM.z + 0.15)
func _bar(m: MeshInstance3D, a: float, b: float, tall: float, y: float, z: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(maxf(0.001, absf(b - a)), tall)
	m.mesh = q
	m.position = Vector3((a + b) / 2, y, z)

## How far along the seal a point on screen is, 0 to 1 from the left, and how far above or below it in pixels.
func along(at: Vector2) -> Vector2:
	var a := _cam.unproject_position(SEAM + Vector3(-LONG / 2, 0, 0.09))
	var b := _cam.unproject_position(SEAM + Vector3(LONG / 2, 0, 0.09))
	return Vector2((at.x - a.x) / (b.x - a.x), absf(at.y - a.y))

func _on_crate(e: InputEvent) -> void:
	if opened: return
	var held: bool = e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		var q := along(e.position)
		_grip = q.y < 60 and (absf(q.x - _edge()) < 0.16 or (torn <= 0 and (q.x < 0.16 or q.x > 0.84)))
		if _grip and torn <= 0: _way = 1 if q.x < 0.5 else -1
		if not _grip: _hint.text = "Start from an end of the seal" if torn <= 0 else "Pick up where the paper is loose"
	elif held and _grip:
		var q := along(e.position)
		if q.y > 130: # wandered off it
			_grip = false
			return
		var k := clampf(q.x if _way > 0 else 1.0 - q.x, 0, 1)
		if k <= torn: return
		var by := minf(k - torn, 0.12) # a flick can't skip the fun
		_shake = minf(1.0, _shake + by * 3)
		_shards.emitting = true
		if _t - _last_rip > 0.07:
			_last_rip = _t
			Sfx.play("pick")
		if torn <= 0: _hint.text = "Keep going"
		_tear(torn + by)
		if torn >= 0.96: _burst()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _grip = false
var _grip := false
func _edge() -> float: return torn if _way >= 0 else 1.0 - torn

func _process(delta: float) -> void:
	_t += delta
	_shake = maxf(0, _shake - delta * 2.5)
	_crate.position = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.03 * (_shake + torn * 0.35 * float(not opened))
	if not opened: _crate.rotation.y = sin(_t * 0.9) * 0.03 * (1.0 - torn)
	if _shards.emitting and _shake <= 0 and not opened: _shards.emitting = false

## The last of the seal gives way.
func _burst() -> void:
	opened = true
	_tear(1.0)
	_strip.visible = false
	prizes = Stickers.open(box)
	Sfx.play("chest")
	_shards.amount = 90
	_shards.position = Vector3(0, 1.3, 0.2)
	_shards.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_shards.emission_box_extents = Vector3(1.0, 0.1, 0.5)
	_shards.direction = Vector3.UP
	_shards.initial_velocity_max = 5.0
	_shards.lifetime = 1.3
	_shards.emitting = true
	var t := create_tween().set_parallel()
	t.tween_property(_lid, "rotation:x", -1.9, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_light, "light_energy", 6.0, 0.18)
	t.chain().tween_property(_light, "light_energy", 2.4, 0.6)
	for i in prizes.size(): _reveal(prizes[i], 0.45 + i * 0.32)
	get_tree().create_timer(0.6 + prizes.size() * 0.32).timeout.connect(func(): if is_inside_tree(): _shards.emitting = false)
	_words()

func _reveal(q: Dictionary, wait: float) -> void:
	var tier := Stickers.rarity(q)
	var c := Color(Items.RARITY[tier])
	var sticker: bool = q.has("sticker")
	var pic: TextureRect = StickerBook.picture(q.sticker, 84) if sticker else Kit.icon(q.id, 72)
	pic.size_flags_horizontal = SIZE_SHRINK_CENTER
	var words := [pic, menu._middle(Kit.label(Stickers.ALL[q.sticker].name if sticker else Items.title({"id": q.id, "plus": 0}), 18, c, true))]
	words.append(menu._middle(Kit.label("New sticker!" if q.get("first", false) else "Sticker", 17, Kit.HOT if q.get("first", false) else Kit.DIM)) if sticker else menu._middle(Kit.label("×%d" % q.n, 21)))
	var card := Kit.panel(Kit.col(words, 2), Kit.frame(Kit.BG2, c, 9, 9))
	card.custom_minimum_size = Vector2(142, 164)
	card.name = "Prize"
	card.modulate.a = 0.0
	_cards.add_child(card)
	var t := card.create_tween()
	t.tween_interval(wait)
	t.tween_callback(func():
		card.pivot_offset = card.size / 2
		card.modulate = Color(3, 3, 3, 1)
		card.scale = Vector2(0.2, 1.25)
		Sfx.play("rare" if tier in ["rare", "epic", "legendary"] else "pickup"))
	t.tween_property(card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(card, "modulate", Color.WHITE, 0.35)
