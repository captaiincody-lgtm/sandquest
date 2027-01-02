class_name BoxOpening extends VBoxContainer
## Opening a Material Box: take hold of the lid and lift. The latch pops, the hinges creak, and it follows your hand. Let go too
## soon and it drops shut again. Past halfway it swings open by itself. The light inside has the color of the best thing in there.
## Clicking works too: each click gives it a heave.
var menu: Menu
var box := ""
var lift := 0.0              ## 0 shut, 1 as far as it goes
var opened := false
var prizes := []
var _held := false           ## the lid is in your hand
var _from := Vector2.ZERO    ## where you took hold, and how far it was open then
var _was := 0.0
var _heave := 0.0            ## where a click is pushing it
var _view := SubViewportContainer.new()
var _stage := SubViewport.new()
var _cam := Camera3D.new()
var _crate := Node3D.new()
var _lid := Node3D.new()
var _latch := Node3D.new()
var _glow := MeshInstance3D.new()
var _light := OmniLight3D.new()
var _shards := CPUParticles3D.new()
var _cards: HBoxContainer
var _foot: HBoxContainer
var _hint: Label
var _shake := 0.0
var _t := 0.0
var _creak := 0.0
const WIDE := 1.95           ## how far the lid swings, in radians
const ENOUGH := 0.52         ## it goes the rest of the way from here
const PULL := 190.0          ## pixels of lifting for the whole swing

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
	_cam.look_at_from_position(Vector3(0, 3.0, 5.0), Vector3(0, 1.18, 0))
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
	# the latch on the front, and the light waiting inside
	var hasp := Shapes.Batch.new()
	hasp.add(trim, Shapes.box(0.42, 0.5, 0.09), 0, -0.3, 0).add("darkwood", Shapes.box(0.12, 0.2, 0.06), 0, -0.2, 0.05).add(trim, Shapes.cyl(0.07, 0.07, 0.5, 8), -0.25, 0.1, 0, 0, 0, -PI / 2)
	_latch.add_child(hasp.node())
	_latch.position = Vector3(0, 1.44, 0.87)
	_crate.add_child(_latch)
	var pool := QuadMesh.new()
	pool.size = Vector2(2.16, 1.36)
	pool.orientation = PlaneMesh.FACE_Y
	_glow.mesh = pool
	_glow.position.y = 1.235
	_glow.material_override = Fx.flat(glow.lightened(0.25))
	_crate.add_child(_glow)
	for i in 3: # brighter toward the middle
		var core := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = pool.size * [0.78, 0.54, 0.3][i]
		q.orientation = PlaneMesh.FACE_Y
		core.mesh = q
		core.position.y = 0.004 * (i + 1)
		core.material_override = Fx.flat(glow.lightened([0.45, 0.68, 0.9][i]))
		_glow.add_child(core)
	_light.light_color = glow
	_light.omni_range = 4.0
	_light.light_energy = 0.0
	_light.position = Vector3(0, 1.55, 0.3)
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
	_shards.position = Vector3(0, 1.3, 0.3)
	_shards.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_shards.emission_box_extents = Vector3(1.0, 0.05, 0.4)
	_words()
	_swing(0.0)

func _words() -> void:
	for c in _foot.get_children(): c.queue_free()
	var left := Hero.count(box)
	if not opened:
		_hint.text = "Take hold of the lid and lift" if lift <= 0 else "Keep lifting"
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

## Puts the lid where it should be: how far up, how much light gets out, and whether the latch still holds.
func _swing(k: float) -> void:
	lift = clampf(k, 0, 1)
	_lid.rotation.x = -WIDE * lift
	_latch.rotation.x = minf(1.0, lift * 14.0) * 2.3
	_light.light_energy = lift * 3.2
	_glow.visible = lift > 0.01

## Where the front edge of the lid is on screen, for taking hold of it.
func grip() -> Vector2: return _cam.unproject_position(_lid.global_transform * Vector3(0, 0.15, 1.7))
func _on_crate(e: InputEvent) -> void:
	if opened: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_held = true
			_from = e.position
			_was = lift
			_heave = 0.0
			if lift <= 0.01: _pop()
		elif _held:
			_held = false
			if e.position.distance_to(_from) < 6: # a click, not a pull
				_heave = minf(1.0, lift + 0.22)
				Sfx.play("creak")
			elif lift < ENOUGH: _hint.text = "Almost. Lift it a little higher"
	elif e is InputEventMouseMotion and _held:
		if not e.button_mask & MOUSE_BUTTON_MASK_LEFT: # let go outside the window
			_held = false
			return
		_raise(_was + (_from.y - e.position.y) / PULL)

## The latch springs loose.
func _pop() -> void:
	Sfx.play("pick")
	_shake = 0.5
	_hint.text = "Keep lifting"
	_swing(0.03)

func _raise(k: float) -> void:
	k = maxf(k, 0.03)
	var by := k - lift
	if by > 0: _creak += by
	if _creak > 0.16:
		_creak = 0.0
		Sfx.play("creak")
	_swing(minf(k, lift + 0.14)) # it has some weight to it
	_shards.emitting = lift > 0.12
	if lift >= ENOUGH: _burst()

func _process(delta: float) -> void:
	_t += delta
	_shake = maxf(0, _shake - delta * 2.5)
	_crate.position = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.03 * _shake
	if opened: return
	_crate.rotation.y = sin(_t * 0.9) * 0.03 * (1.0 - lift)
	if _held: return
	if _heave > lift: return _raise(minf(_heave, lift + delta * 1.6))
	_heave = 0.0
	if lift <= 0: return
	_fall += delta * 5.0 # back down it comes
	_swing(lift - _fall * delta)
	if lift > 0: return
	_fall = 0.0
	_shake = 0.6
	_shards.emitting = false
	Sfx.play("thud")
var _fall := 0.0

## The hinges take over, and everything comes out.
func _burst() -> void:
	opened = true
	_held = false
	prizes = Stickers.open(box)
	Sfx.play("chest")
	_shards.amount = 90
	_shards.direction = Vector3.UP
	_shards.initial_velocity_max = 5.0
	_shards.lifetime = 1.3
	_shards.emitting = true
	var t := create_tween().set_parallel()
	t.tween_property(_lid, "rotation:x", -WIDE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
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
