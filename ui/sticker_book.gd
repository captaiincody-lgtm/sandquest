class_name StickerBook extends HBoxContainer
## The Stickers page: the backpack on the left to cover however you like, and everything you've found on the right.
## Pick a sticker, move it over the bag, click to stick it. Empty-handed, dragging turns the bag and clicking picks a stuck one.
var menu: Menu
static var _yaw := 0.35       ## kept between visits
static var _tilt := 0.12
static var _zoom := 4.7
var hand := ""                ## the sticker you're holding
var chosen := -1              ## which stuck one is picked
var turn := 0.0
var size_ := 0.62
var _bag: Backpack
var _cam := Camera3D.new()
var _stage := SubViewport.new()
var _view := SubViewportContainer.new()
var _ghost := MeshInstance3D.new()
var _ring := MeshInstance3D.new()
var _spot := []
var _pull := false
var _moved := 0.0
var _side: VBoxContainer
var _tools: HBoxContainer
var _hint: Label
const SIZES := Vector2(0.28, 1.2)

func _init(m: Menu) -> void:
	menu = m
	name = "StickerBook"
	add_theme_constant_override("separation", 14)

func _ready() -> void:
	_view.stretch = true
	_view.name = "Bag"
	_view.custom_minimum_size = Vector2(560, 470)
	_view.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_view.gui_input.connect(_on_bag)
	_view.mouse_exited.connect(func():
		_spot = []
		_ghost.visible = false)
	_stage.own_world_3d = true
	_stage.transparent_bg = true
	_stage.msaa_3d = Viewport.MSAA_4X
	_stage.handle_input_locally = false
	_view.add_child(_stage)
	_bag = Backpack.new()
	_stage.add_child(_bag)
	_cam.fov = 38
	_stage.add_child(_cam)
	for q in [[Vector3(-0.7, 0.5, 0), 0.8, "#fff2dc"], [Vector3(-0.3, -2.3, 0), 0.4, "#a8c4ff"]]:
		var l := DirectionalLight3D.new()
		l.rotation = q[0]
		l.light_energy = q[1]
		l.light_color = Color(q[2])
		_stage.add_child(l)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#c8c4e0")
	env.environment.ambient_light_energy = 0.55
	_stage.add_child(env)
	_bag.add_child(_ghost)
	_ring.material_override = Fx.flat(Kit.HOT)
	_bag.add_child(_ring)
	_bag.cover(Game.p.pack)
	_hint = Kit.label("", 19, Kit.DIM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tools = Kit.row([], 8)
	_tools.custom_minimum_size.y = 42
	_tools.alignment = BoxContainer.ALIGNMENT_CENTER
	var left := Kit.col([Kit.grow(Kit.panel(Kit.grow(_view, true), Kit.frame(Kit.DARK, Kit.BRASS, 5, 5)), true), _tools, _hint], 8)
	add_child(Kit.grow(left))
	_side = Kit.col([], 10)
	_side.custom_minimum_size.x = 440
	add_child(_side)
	_aim_camera()
	_fill()

func _aim_camera() -> void:
	_bag.rotation.y = _yaw
	var mid := Vector3(0, 1.18, 0)
	_cam.look_at_from_position(mid + Vector3(0, sin(_tilt), cos(_tilt)) * _zoom, mid)

# ---------- The page around the bag ----------
func _fill() -> void:
	var p := Game.p
	for c in _side.get_children(): c.queue_free()
	for c in _tools.get_children(): c.queue_free()
	# what's working now
	var slots := []
	var on := Stickers.active()
	for i in Stickers.SLOTS:
		var id: String = on[i] if i < on.size() else ""
		var inner: Control = Kit.row([picture(id, 44), Kit.grow(Kit.label(Stickers.ALL[id].name, 17, Stickers.ink(id), true))], 6) if id else Kit.label("Empty", 18, Kit.LINE)
		inner.custom_minimum_size = Vector2(0, 46)
		var card := Tile.make(inner, func(): if id: _flip(id), id != "", Kit.BG2 if id else Kit.DARK, Color.TRANSPARENT, 5)
		card.name = "Effect_%d" % i
		slots.append(Kit.grow(card))
	_side.add_child(Kit.title("Effects  %d / %d" % [on.size(), Stickers.SLOTS], 21, Kit.HOT))
	_side.add_child(Kit.row(slots, 6))
	# everything you've found
	var found := Stickers.ALL.keys().filter(func(k): return Stickers.owned(k) > 0)
	_side.add_child(Kit.row([Kit.title("Collection", 21, Kit.HOT), Kit.gap(), Kit.label("%d / %d found" % [found.size(), Stickers.ALL.size()], 19, Kit.DIM)]))
	var cells := []
	for id in Stickers.ALL:
		var have := Stickers.owned(id)
		var left := Stickers.spare(id)
		var box := Control.new()
		box.custom_minimum_size = Vector2(58, 58)
		if have:
			var pic := picture(id, 58)
			pic.modulate.a = 1.0 if left else 0.4
			box.add_child(pic)
			var n := Kit.label("×%d" % left if left else "on bag", 18 if left else 15, Kit.INK if left else Kit.JADE)
			n.add_theme_color_override("font_outline_color", Kit.DARK)
			n.add_theme_constant_override("outline_size", 6)
			n.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
			n.grow_horizontal = GROW_DIRECTION_BEGIN
			n.grow_vertical = GROW_DIRECTION_BEGIN
			box.add_child(n)
		else:
			var q := Kit.label("?", 34, Kit.LINE)
			q.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			box.add_child(q)
		var t := Tile.make(box, _take.bind(id), id == _shown(), Kit.BG2 if have else Kit.DARK, Stickers.ink(id).darkened(0.25) if have else Color.TRANSPARENT, 5)
		t.name = "Sticker_" + id
		cells.append(t)
	_side.add_child(Kit.grow(Kit.scroll(Kit.grid(cells, 5, 5), "stickers"), true))
	_side.add_child(_about())
	var trying := _shown()
	var me := DeedBook.me()
	if trying and Stickers.ALL[trying].has("tag"): me.tag = trying
	var tag := Nametag.new(me)
	tag.name = "MyTag"
	tag.zoom = 1.25
	tag.custom_minimum_size = Vector2(230, 84)
	var worn := Stickers.tag()
	_side.add_child(Kit.panel(Kit.row([Kit.grow(Kit.col([Kit.label("Trying it on" if me.tag != worn else "Your nametag", 19, Kit.HOT), Kit.label(Stickers.ALL[me.tag].name if me.tag else "Plain. Some stickers dress it up", 17, Kit.DIM, true)], 0)), tag], 8), Kit.frame(Kit.BG2, Kit.LINE, 10, 4)))
	# what to do with the one in your hand, or the one you picked
	if hand or chosen >= 0:
		_tools.add_child(Kit.button("Turn", _twist.bind(-PI / 12)))
		_tools.add_child(Kit.button("Smaller", _scale.bind(0.87)))
		_tools.add_child(Kit.button("Bigger", _scale.bind(1.15)))
	if chosen >= 0:
		var id: String = p.pack[chosen].id
		_tools.add_child(Kit.button("Move", _lift))
		_tools.add_child(Kit.button("Peel off", _peel))
		var works := Stickers.working(id)
		var fx := Kit.toggle(("Nametag" if Stickers.ALL[id].has("tag") else "Effect") + (" on" if works else " off"), works, _flip.bind(id))
		fx.name = "EffectToggle"
		_tools.add_child(fx)
	elif hand: _tools.add_child(Kit.button("Put away", _drop))
	_hint.text = "Click the bag to stick it. Wheel turns it, Shift and wheel resizes it, right click puts it away" if hand else ("Wheel turns it, Shift and wheel resizes it" if chosen >= 0 else ("Pick a sticker, then click the bag. Drag to spin the bag, wheel to zoom" if found else "Stickers come in Material Boxes, from the end of a dungeon"))
	_mark()

static func picture(id: String, px: int) -> TextureRect:
	var r := TextureRect.new()
	r.texture = Stickers.art(id)
	r.custom_minimum_size = Vector2(px, px)
	r.size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = TEXTURE_FILTER_NEAREST
	r.size_flags_vertical = SIZE_SHRINK_CENTER
	r.mouse_filter = MOUSE_FILTER_IGNORE
	return r

var _look := ""
func _shown() -> String: return hand if hand else (Game.p.pack[chosen].id if chosen >= 0 else _look)
func _about() -> Control:
	var id := _shown()
	if id == "": return Kit.panel(Kit.label("Every sticker has an effect. Three can be on at once, and only for ones on the bag.", 19, Kit.DIM, true), Kit.frame(Kit.BG2, Kit.LINE, 12, 9))
	var s: Dictionary = Stickers.ALL[id]
	if Stickers.owned(id) == 0: return Kit.panel(Kit.label("Not found yet. It turns up in %s." % {"warren": "boxes from the Grubtooth Warren", "tomb": "boxes from the Tomb of the Sunken King", "jianmu": "boxes from the Hollow Jianmu", "jianmu_chest": "the last chest of the Hollow Jianmu, rarely", "jianmu_encore": "whatever gets up after Xiangliu on Tier V", "both": "boxes from any dungeon", "warren_chest": "the last chest of the Grubtooth Warren, rarely", "tomb_chest": "the last chest of the Tomb of the Sunken King, rarely", "warren_encore": "whatever gets up after the Chieftain on Tier V", "tomb_encore": "whatever gets up after the Warlord on Tier V"}[s.from], 19, Kit.DIM, true), Kit.frame(Kit.BG2, Kit.LINE, 12, 9))
	return Kit.panel(Kit.row([picture(id, 64), Kit.grow(Kit.col([Kit.title(s.name, 21, Stickers.ink(id)), Kit.label("%s  •  %d owned, %d on the bag" % [s.rarity.capitalize(), Stickers.owned(id), Stickers.used(id)], 17, Kit.DIM), Kit.label("Effect: " + s.does, 18, Kit.JADE, true)], 0))], 10), Kit.frame(Kit.BG2, Stickers.ink(id), 12, 8))

# ---------- Doing things ----------
func _take(id: String) -> void:
	Sfx.play("click")
	chosen = -1
	_look = id
	hand = ""
	if Stickers.spare(id) > 0:
		if Game.p.pack.size() >= Stickers.ROOM: Game.toast.emit("There's no room left on the bag. Peel something off first")
		else:
			hand = id
			turn = 0.0
	elif Stickers.owned(id) > 0: # already on the bag, so show where
		for i in Game.p.pack.size(): if Game.p.pack[i].id == id: chosen = i
		_face(Game.p.pack[chosen].n)
	_fill()
func _face(n: Vector3) -> void:
	if absf(n.y) < 0.9: _yaw = -atan2(n.x, n.z)
	_aim_camera()
func _drop() -> void:
	hand = ""
	_ghost.visible = false
	_fill()
func _twist(by: float) -> void:
	if chosen >= 0:
		Game.p.pack[chosen].turn += by
		_restick()
	else:
		turn += by
		_preview()
func _scale(by: float) -> void:
	if chosen >= 0:
		Game.p.pack[chosen].size = clampf(Game.p.pack[chosen].size * by, SIZES.x, SIZES.y)
		_restick()
	else:
		size_ = clampf(size_ * by, SIZES.x, SIZES.y)
		_preview()
## Peels the picked one and holds it again.
func _lift() -> void:
	var q: Dictionary = Game.p.pack[chosen]
	Game.p.pack.remove_at(chosen)
	hand = q.id
	turn = q.turn
	size_ = q.size
	chosen = -1
	Sfx.play("pick")
	_changed()
func _peel() -> void:
	Game.p.pack.remove_at(chosen)
	chosen = -1
	Sfx.play("pick")
	_changed()
func _flip(id: String) -> void:
	if not Stickers.toggle(id):
		Sfx.play("deny")
		_hint.text = "Three effects are on already. Turn one off first"
		return
	Sfx.play("spark" if Stickers.working(id) else "click")
	_fill()
func _changed() -> void:
	Stickers.changed()
	_bag.cover(Game.p.pack)
	_preview()
	_fill()
func _restick() -> void:
	_bag.cover(Game.p.pack)
	_mark()

func stick(at: Vector3, n: Vector3) -> void:
	Game.p.pack.append({"id": hand, "at": at, "n": n, "turn": turn, "size": size_})
	if Stickers.ALL[hand].has("tag"):
		if not Stickers.tag(): Game.p.tag = hand
	var first: bool = not Stickers.ALL[hand].has("tag") and Stickers.used(hand) == 1 and Stickers.active().size() < Stickers.SLOTS and hand not in Game.p.flair
	if first: Game.p.flair.append(hand) # the first few just work
	Sfx.play("equip")
	chosen = -1
	if Stickers.spare(hand) <= 0 or Game.p.pack.size() >= Stickers.ROOM:
		chosen = Game.p.pack.size() - 1
		hand = ""
	_changed()

# ---------- The mouse on the bag ----------
func _ray(at: Vector2) -> Array:
	var from := _cam.project_ray_origin(at)
	var way := _cam.project_ray_normal(at)
	var to := _bag.global_transform.affine_inverse()
	return _bag.touch(to * from, to.basis * way)
func _preview() -> void:
	_ghost.visible = hand != "" and not _spot.is_empty()
	if not _ghost.visible: return
	_ghost.mesh = _bag.cut({"at": _spot[0], "n": _spot[1], "turn": turn, "size": size_}, Game.p.pack.size() + 1)
	_ghost.material_override = Backpack.vinyl(hand, true)
## A frame round the picked sticker.
func _mark() -> void:
	_ring.visible = chosen >= 0
	if chosen < 0: return
	var q: Dictionary = Game.p.pack[chosen]
	var f := Backpack.frame(q.n, q.turn)
	var h: float = q.size / 2 + 0.03
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		for arm in [Vector2(-c.x, 0), Vector2(0, -c.y)]:
			var a: Vector2 = c * h
			var b: Vector2 = a + arm * h * 0.45
			var w: Vector2 = (Vector2(0, -c.y) if arm.x else Vector2(-c.x, 0)) * 0.02
			for v in [a, b, a + w, b, b + w, a + w, a, a + w, b, b, a + w, b + w]: st.add_vertex(q.at + f * Vector3(v.x, v.y, 0.1))
	_ring.mesh = st.commit()

func _on_bag(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if _pull:
			_moved += e.relative.length()
			if _moved > 5:
				_yaw += e.relative.x * 0.01
				_tilt = clampf(_tilt + e.relative.y * 0.008, -0.5, 1.2)
				_aim_camera()
		_spot = _ray(e.position) if hand else []
		_preview()
	elif e is InputEventMouseButton:
		var wheel: int = {MOUSE_BUTTON_WHEEL_UP: 1, MOUSE_BUTTON_WHEEL_DOWN: -1}.get(e.button_index, 0)
		if wheel and e.pressed:
			if hand or chosen >= 0:
				if e.shift_pressed: _scale(1.1 if wheel > 0 else 0.91)
				else: _twist(wheel * PI / 18)
			else:
				_zoom = clampf(_zoom - wheel * 0.25, 3.0, 6.0)
				_aim_camera()
			_view.accept_event()
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			chosen = -1
			_drop()
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_pull = true
				_moved = 0.0
				return
			_pull = false
			if _moved > 5: return
			var hit := _ray(e.position)
			if hand:
				if hit: stick(hit[0], hit[1])
				return
			chosen = Backpack.under(Game.p.pack, hit[0], hit[1]) if hit else -1
			if chosen >= 0: Sfx.play("click")
			_fill()
