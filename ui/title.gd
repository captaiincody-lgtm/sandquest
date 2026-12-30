class_name TitleScreen extends Control
signal chosen(p: Dictionary)
var _pick := "fighter"
var _armed := ""
var _root: Control
var _preferences: CenterContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	render()

# Each card remembers the look chosen for that class.
var _looks := {}
static var _symbols := {}

func _variant_for(cls: String) -> String:
	return _looks.get(cls, "male")

# Rasterize the symbols at integer scale so they work with either pixel font.
static func _symbol(style: String) -> Texture2D:
	if _symbols.has(style): return _symbols[style]
	var im := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	var center := Vector2(9, 15) if style == "male" else Vector2(12, 9)
	for y in 24:
		for x in 24:
			var r := center.distance_to(Vector2(x, y) + Vector2(0.5, 0.5))
			if r <= 7 and r >= 4: im.set_pixel(x, y, Color.WHITE)
	if style == "male":
		for i in 8: im.fill_rect(Rect2i(12 + i, 9 - i, 3, 3), Color.WHITE)
		im.fill_rect(Rect2i(13, 2, 9, 3), Color.WHITE)
		im.fill_rect(Rect2i(19, 2, 3, 9), Color.WHITE)
	else:
		im.fill_rect(Rect2i(10, 14, 4, 9), Color.WHITE)
		im.fill_rect(Rect2i(6, 17, 12, 3), Color.WHITE)
	_symbols[style] = ImageTexture.create_from_image(im)
	return _symbols[style]

func _look_button(cls: String, style: String) -> Button:
	var key := "Look_" + cls + "_" + style
	var active := _variant_for(cls) == style
	var b := Kit.button("", func():
		_pick = cls
		_looks[cls] = style
		Sfx.play("click")
		render(key))
	b.name = key
	b.tooltip_text = style.capitalize() + " " + Classes.ALL[cls].name
	b.icon = _symbol(style)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(68, 40)
	b.add_theme_stylebox_override("normal", Kit.frame(Kit.BG3 if active else Kit.DARK, Kit.HOT if active else Kit.LINE, 6, 6))
	b.add_theme_color_override("icon_normal_color", Kit.HOT if active else Kit.DIM)
	return b

func _starting_stats(c: Dictionary) -> Control:
	var values := Hero.stats_for(Game.new_character(_pick, _variant_for(_pick)))
	var cells := []
	for k in ["hp", "res", "atk", "def", "crit", "critDmg"]:
		var caption: String = c.resource if k == "res" else Stats.ALL[k].name
		var value := Kit.label(Stats.value(k, values[k]), 22, Kit.JADE)
		value.name = "Start_" + k
		var cell := Kit.row([Kit.label(caption, 19, Kit.DIM), Kit.gap(), value], 4)
		cell.custom_minimum_size.x = 146
		cells.append(Kit.panel(cell, Kit.box(Kit.BG2, Color.TRANSPARENT, 0, 8, 3)))
	return Kit.col([Kit.heading("Starting stats"), Kit.grid(cells, 3, 5)], 5)

func render(focus_target := "") -> void:
	if _root: _root.queue_free()
	var name_ := Kit.title("Sandquest", 94, Kit.HOT)
	name_.add_theme_color_override("font_shadow_color", Color("#a65638"))
	name_.add_theme_color_override("font_outline_color", Kit.DARK)
	name_.add_theme_constant_override("outline_size", 14)
	name_.add_theme_constant_override("shadow_offset_x", 0)
	name_.add_theme_constant_override("shadow_offset_y", 7)
	var saves := Kit.col([], 7)
	for s in Game.saves():
		var d := PaperDoll.hero(s, 56)
		d.crop = Rect2(0.15, 0.1, 0.8, 0.8)
		d.still = true
		var go := Tile.make(Kit.row([d, Kit.col([Kit.label("Continue", 22), Kit.label("%s, level %d" % [Classes.ALL[s.cls].name, s.level], 18, Kit.DIM)], -2)], 6), func(): chosen.emit(Game.upgrade(s)), false, Color(Kit.BG, 0.93), Kit.LINE, 3)
		go.custom_minimum_size.x = 210
		var del := Kit.button("Delete for good?" if _armed == s.id else "Delete", func():
			Sfx.play("click")
			if _armed == s.id:
				Game.delete_save(s.id)
				_armed = ""
			else: _armed = s.id
			render())
		del.size_flags_vertical = SIZE_FILL
		saves.add_child(Kit.row([go, del], 0))
	var list := Kit.scroll(saves)
	list.custom_minimum_size = Vector2(380, 230)
	list.size_flags_horizontal = SIZE_SHRINK_END
	list.size_flags_vertical = SIZE_SHRINK_BEGIN
	var cards := []
	for k in Classes.ALL:
		var c: Dictionary = Classes.ALL[k]
		var on: bool = k == _pick
		var d := PaperDoll.hero(Game.new_character(k, _variant_for(k)), 144)
		d.anim = "run" if on else "idle"
		d.spin = on
		d.crop = Rect2(0.08, 0.08, 0.84, 0.84)
		d.draw.connect(_stage.bind(d, Color(c.color), on))
		var n := Kit.title(c.name, 21, Kit.HOT if on else Kit.INK)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var content := Kit.col([d, n], 0)
		var t := Tile.make(content, func():
			_pick = k
			Sfx.play("click")
			render("Class_" + k), on, Color(c.color).darkened(0.56) if on else Color(Kit.BG, 0.94), Color(c.color), 6)
		# Add interactive children after Tile has made the portrait click-through.
		var options := Kit.row([_look_button(k, "male"), _look_button(k, "female")], 8)
		options.alignment = BoxContainer.ALIGNMENT_CENTER
		options.mouse_filter = MOUSE_FILTER_IGNORE
		content.add_child(options)
		Kit.grow(t)
		t.name = "Class_" + k
		cards.append(t)
	var c: Dictionary = Classes.ALL[_pick]
	var about := Kit.col([Kit.title(c.name, 30), Kit.label(c.blurb, 20, Kit.INK, true), Kit.row([Kit.label(c.weaponText + ", powered by", 20), Kit.label(c.resource, 21, Color(Classes.RESOURCES[c.resource].color))], 6)], 2)
	about.custom_minimum_size.x = 340
	var style := Kit.frame(Color(Kit.BG, 0.98), Kit.BRASS, 20, 14)
	var info := Kit.panel(Kit.row([about, Kit.grow(_starting_stats(c)), Kit.primary("Begin as " + c.name, func(): chosen.emit(Game.new_character(_pick, _variant_for(_pick))))], 24), style)
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	for m in ["left", "right"]: pad.add_theme_constant_override("margin_" + m, 34)
	for m in ["top", "bottom"]: pad.add_theme_constant_override("margin_" + m, 22)
	var space := Control.new()
	space.size_flags_vertical = SIZE_EXPAND_FILL
	var class_row := Kit.col([Kit.heading("Choose your class"), Kit.row(cards, 8)], 4)
	var settings := Kit.button("Settings", _open_settings)
	settings.name = "OpenSettings"
	settings.size_flags_horizontal = SIZE_SHRINK_BEGIN
	pad.add_child(Kit.col([Kit.row([Kit.col([name_, Kit.heading("Create a new adventurer"), settings], 6), Kit.gap(), list]), space, class_row, info], 8))
	_root = pad
	add_child(_root)
	if focus_target:
		var target := _root.find_child(focus_target, true, false) as Control
		if target: target.call_deferred("grab_focus")

# The draw signal fires before PaperDoll draws its layers.
func _stage(d: PaperDoll, tint: Color, selected: bool) -> void:
	var mid := d.size.x * 0.5
	var floor_y := d.size.y - 9.0
	for i in range(9, 0, -1):
		var half := roundf(sqrt(81 - i * i) * 6)
		d.draw_rect(Rect2(mid - half, floor_y - i * 12, half * 2, 12), Color(tint, 0.19))
	d.draw_rect(Rect2(mid - 43, floor_y, 86, 4), Kit.DARK)
	d.draw_rect(Rect2(mid - 37, floor_y - 2, 74, 3), Kit.HOT if selected else tint)
	if selected:
		var tick := Time.get_ticks_msec() / 40
		for i in 8:
			var y := (tick + i * 13) % 88
			var x := (1 if i % 2 else -1) * (31 + (i * 7) % 21)
			d.draw_rect(Rect2(mid + x, floor_y - y, 3, 3), Color(Kit.HOT, 1.0 - y / 88.0))

func _open_settings() -> void:
	_armed = ""
	_root.hide()
	_preferences = CenterContainer.new()
	_preferences.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var options := preload("res://ui/preferences.gd").new("Back", _back)
	var window := Kit.panel(Kit.col([Kit.title("Settings", 28, Kit.HOT), options], 16), Kit.frame(Kit.BG, Kit.BRASS, 24, 20))
	window.custom_minimum_size.x = 1100
	_preferences.add_child(window)
	add_child(_preferences)

func _back() -> void:
	_preferences.queue_free()
	_preferences = null
	render("OpenSettings")

func _unhandled_input(event: InputEvent) -> void:
	if _preferences and is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()
