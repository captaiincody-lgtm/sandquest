class_name TitleScreen extends Control
## Continue, New Game, Load Game, Settings and Quit. Each is a screen drawn over the sunset valley.
signal chosen(p: Dictionary)
var screen := "home"      ## home, new, load or settings
var _pick := "fighter"
var _armed := ""
var _root: Control
const Art = preload("res://ui/title_art.gd")
var _sky := Art.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	add_child(_sky)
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
		cell.custom_minimum_size.x = 118
		cells.append(Kit.panel(cell, Kit.box(Kit.BG2, Color.TRANSPARENT, 0, 8, 3)))
	return Kit.col([Kit.heading("Starting stats"), Kit.grid(cells, 3, 5)], 5)

## Opens the first screen again, after quitting a game.
func home() -> void:
	screen = "home"
	render()

func go(to: String) -> void:
	screen = to
	_armed = ""
	Sfx.play("click")
	render()

func _unhandled_key_input(e: InputEvent) -> void:
	if visible and screen != "home" and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		go("new" if screen=="style" else "home")

func render(focus_target := "") -> void:
	_sky.dim = screen != "home"
	_sky.queue_redraw()
	if _root:
		_root.queue_free()
		remove_child(_root)
	_root = MarginContainer.new()
	_root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for m in ["left", "right"]: _root.add_theme_constant_override("margin_" + m, 34)
	for m in ["top", "bottom"]: _root.add_theme_constant_override("margin_" + m, 22)
	_root.add_child({"home": _home, "new": _new_game, "style": _style, "load": _load_game, "settings": _settings}[screen].call())
	add_child(_root)
	if focus_target == "" and screen == "home": focus_target = "First"
	if focus_target:
		var target := _root.find_child(focus_target, true, false) as Control
		if target: (func(): if is_instance_valid(target) and target.is_inside_tree(): target.grab_focus()).call_deferred()

func _logo(px: int) -> TextureRect:
	var mark := TextureRect.new()
	mark.name = "Sandquest"
	mark.texture = Art.logo()
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.custom_minimum_size = mark.texture.get_size() * (3 if px > 54 else 1)
	mark.size_flags_horizontal = SIZE_SHRINK_BEGIN
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	return mark

static func who(s: Dictionary) -> String:
	var kind := "%s, level %d" % [Classes.title(s), s.level]
	return "%s, %s" % [s.name, kind.to_lower()] if s.get("name", "") else kind

static func ago(when: float) -> String:
	var m := int((Time.get_unix_time_from_system() - when) / 60)
	if m < 2: return "Just now"
	if m < 60: return "%d minutes ago" % m
	if m < 2880: return "%d hour%s ago" % [m / 60, "" if m < 120 else "s"]
	return "%d days ago" % (m / 1440)

func _home() -> Control:
	var saves := Game.saves()
	var picks := []
	var add := func(text: String, sub: String, fn: Callable, main := false) -> void:
		var b := Kit.primary(text, fn) if main else Kit.button(text, fn)
		if not main:
			b.add_theme_font_size_override("font_size", 24)
			b.add_theme_stylebox_override("normal", Kit.frame(Color(Kit.BG, 0.95), Kit.BRASS, 22, 9))
		b.custom_minimum_size = Vector2(330, 52)
		b.name = "First" if picks.is_empty() else text.replace(" ", "")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		picks.append(b)
		if sub: picks.append(Kit.label(sub, 19, Kit.INK))
	if saves:
		add.call("Continue", "", func(): chosen.emit(Game.upgrade(saves[0])), true)
	add.call("New Game", "", go.bind("new"), saves.is_empty())
	if saves: add.call("Load Game", "", go.bind("load"))
	add.call("Settings", "", go.bind("settings"))
	add.call("Quit", "", func(): get_tree().quit())
	var list := Kit.col(picks, 9)
	list.size_flags_horizontal = SIZE_SHRINK_BEGIN
	var left := Kit.col([_logo(110), Kit.gap(), list], 26)
	left.get_child(1).size_flags_vertical = SIZE_EXPAND_FILL
	left.get_child(1).custom_minimum_size.y = 40
	var right: VBoxContainer
	if saves: # who Continue will wake up
		var s: Dictionary = Game.upgrade(saves[0].duplicate(true))
		var d := PaperDoll.hero(s, 300)
		d.size_flags_horizontal = SIZE_SHRINK_CENTER
		d.anim = "run"
		var land: String = WorldMap.info(s.map).NAME
		right = Kit.col([d, Kit.panel(Kit.col([Kit.title(who(s), 24, Kit.HOT), Kit.label("%s  •  %s" % [land, ago(s.saved)], 20, Kit.DIM)], 2), Kit.frame(Color(Kit.BG, 0.95), Kit.BRASS, 20, 12))], 0)
		right.size_flags_vertical = SIZE_SHRINK_END
	else: right = Kit.col([], 0)
	return Kit.row([left, Kit.gap(), right], 20)

func _header(title: String) -> Control:
	return Kit.row([Kit.button("< Back", go.bind("home")), _logo(54), Kit.gap(), Kit.heading(title)], 20)

func _settings() -> Control:
	return Kit.col([_header("Settings"), Kit.grow(Kit.panel(preload("res://ui/preferences.gd").new("Back", go.bind("home")), Kit.frame(Color(Kit.BG, 0.97), Kit.BRASS, 20, 16)), true)], 12)

## One column per class, newest save first.
func _load_game() -> Control:
	var all := Game.saves()
	var cols := []
	for k in Classes.ALL:
		var c: Dictionary = Classes.ALL[k]
		var mine := all.filter(func(s): return s.cls == k)
		var rows := []
		for s in mine:
			var d := PaperDoll.hero(Game.upgrade(s), 84)
			d.crop = Rect2(0.15, 0.1, 0.8, 0.8)
			d.still = true
			var land: String = WorldMap.info(s.map).NAME
			var go_ := Tile.make(Kit.row([d, Kit.col([Kit.label(s.name if s.name else "Level %d" % s.level, 22, Kit.INK), Kit.label("Level %d" % s.level if s.name else ago(s.saved), 18, Kit.HOT if s.name else Kit.DIM), Kit.label(land.trim_prefix("The "), 17, Kit.DIM)], -3)], 4), func(): chosen.emit(Game.upgrade(s)), false, Color(Kit.BG2, 0.95), Kit.LINE, 3)
			go_.name = "Save_" + s.id
			go_.tooltip_text = ago(s.saved)
			var del := Kit.button("Really delete?" if _armed == s.id else "Delete", func():
				Sfx.play("click")
				if _armed == s.id:
					Game.delete_save(s.id)
					_armed = ""
				else: _armed = s.id
				render())
			del.add_theme_font_size_override("font_size", 17)
			for state in ["normal", "hover"]: del.add_theme_stylebox_override(state, Kit.box(Color("#6e2f35") if _armed == s.id else Color(Kit.DARK, 0.9 if state == "normal" else 0.6), Color.TRANSPARENT, 0, 8, 2))
			del.size_flags_horizontal = SIZE_FILL
			rows.append(Kit.col([go_, del], 0))
		if not mine: rows.append(Kit.label("No saves", 19, Kit.LINE))
		var head := Kit.row([Kit.title(c.name, 21, Color(c.color).lightened(0.35)), Kit.gap(), Kit.label(str(mine.size()) if mine else "", 20, Kit.DIM)])
		cols.append(Kit.grow(Kit.panel(Kit.col([head, Kit.scroll(Kit.col(rows, 9))], 8), Kit.frame(Color(Kit.BG, 0.97), Color(c.color) if mine else Kit.BG3, 9, 12)), true))
	return Kit.col([_header("Load Game"), Kit.grow(Kit.row(cols, 9), true)], 12)

var _features := {}
var _turn := 0
var _outfit := false
const LABELS := {"hair":"Hair style","color":"Hair color","skin":"Skin tone","eyes":"Eye color","ears":"Ears","mouth":"Mouth"}

func _draft(cls: String) -> Dictionary:
	var p := Game.new_character(cls,_variant_for(cls))
	p.features=Doll.features(_features.get(cls))
	return p

func _adjust(key: String, step: int) -> void:
	var f := Doll.features(_features.get(_pick))
	f[key]=posmod(f[key]+step,Doll.OPTIONS[key].size())
	_features[_pick]=f
	Sfx.play("click")
	render("Next_"+key if step>0 else "Prev_"+key)

func _rotate(step: int) -> void:
	_turn=posmod(_turn+step,8)
	render("TurnRight" if step>0 else "TurnLeft")

func _style() -> Control:
	var p := _draft(_pick)
	if not _outfit: p.equip={}
	var portrait := PaperDoll.hero(p,368)
	portrait.name="Preview"
	portrait.row=_turn
	portrait.crop=Rect2(.17,.21,.66,.66)
	var left := Kit.button("<",_rotate.bind(-1))
	left.name="TurnLeft"
	var right := Kit.button(">",_rotate.bind(1))
	right.name="TurnRight"
	var toggle := Kit.button("Base look" if _outfit else "Try starter gear",func():
		_outfit=not _outfit
		render("Outfit"))
	toggle.name="Outfit"
	var preview := Kit.col([Kit.grow(portrait,true),Kit.row([left,Kit.grow(toggle),right])],10)
	var rows := []
	for key in LABELS:
		var caption := Kit.label(LABELS[key],21,Kit.DIM)
		caption.custom_minimum_size.x=145
		var choice := Kit.label(Doll.OPTIONS[key][p.features[key]],23,Kit.INK)
		choice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		choice.custom_minimum_size.x=160
		var previous := Kit.button("<",_adjust.bind(key,-1))
		previous.name="Prev_"+key
		var next := Kit.button(">",_adjust.bind(key,1))
		next.name="Next_"+key
		rows.append(Kit.row([caption,previous,Kit.grow(choice),next]))
	var done := Kit.primary("Return to class selection",go.bind("new"))
	done.name="Done"
	rows.append(done)
	var controls := Kit.col(rows,14)
	controls.alignment=BoxContainer.ALIGNMENT_CENTER
	var content := Kit.row([Kit.grow(preview,true),Kit.grow(controls,true)],38)
	var title := Kit.row([_logo(54),Kit.gap(),Kit.heading("Customize your "+Classes.ALL[_pick].name)])
	return Kit.col([title,Kit.grow(Kit.panel(content,Kit.frame(Color(Kit.BG,.96),Kit.BRASS,26,14)),true)],16)

func _new_game() -> Control:
	var cards := []
	for k in Classes.ALL:
		var c: Dictionary = Classes.ALL[k]
		var on: bool = k == _pick
		var d := PaperDoll.hero(_draft(k), 144)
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
	var about := Kit.col([Kit.title(c.name, 28, Kit.HOT), Kit.label(c.blurb, 20, Kit.INK, true), Kit.row([Kit.label(c.weaponText + ", powered by", 19), Kit.label(c.resource, 20, Color(Classes.RESOURCES[c.resource].color))], 6), _starting_stats(c)], 7)
	var begin := func() -> void:
		var called := _name.strip_edges()
		if called == "": return
		var p := _draft(_pick)
		p.name = called
		_name = ""
		chosen.emit(p)
	var go_ := Kit.primary("Begin as " + c.name, begin, _name.strip_edges() == "")
	go_.name = "Begin"
	go_.tooltip_text = "Give your character a name first"
	var box := LineEdit.new()
	box.name = "NameBox"
	box.text = _name
	box.placeholder_text = "Name your " + c.name.to_lower()
	box.max_length = 16
	box.custom_minimum_size = Vector2(220, 44)
	box.text_changed.connect(func(t: String):
		_name = t
		go_.disabled = t.strip_edges() == "")
	box.text_submitted.connect(func(_t): begin.call())
	var tailor := Kit.button("Customize", go.bind("style"))
	tailor.name="Customize"
	var start := Kit.col([tailor, box, go_], 8)
	start.alignment = BoxContainer.ALIGNMENT_CENTER
	start.custom_minimum_size.x = 220
	var info := Kit.panel(Kit.row([_clip(_pick), Kit.grow(about), start], 20), Kit.frame(Color(Kit.BG, 0.98), Kit.BRASS, 16, 13))
	var space := Control.new()
	space.size_flags_vertical = SIZE_EXPAND_FILL
	var class_row := Kit.col([Kit.heading("Choose your class"), Kit.row(cards, 8)], 4)
	return Kit.col([_header("New Game"), space, class_row, info], 8)

var _name := ""
## A few seconds of the class in a real fight, on a loop. tools/clips.sh records these again after the art changes.
func _clip(cls: String) -> Control:
	var screen_ := Control.new()
	screen_.custom_minimum_size = Vector2(384, 216)
	screen_.size_flags_vertical = SIZE_SHRINK_CENTER
	var file := "res://assets/clips/%s.ogv" % cls
	if ResourceLoader.exists(file):
		var v := VideoStreamPlayer.new()
		v.name = "Clip"
		v.stream = load(file)
		v.expand = true
		v.loop = true
		v.volume_db = -80
		v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		screen_.add_child(v)
		v.autoplay = true
	return Kit.panel(screen_, Kit.frame(Kit.DARK, Color(Classes.ALL[cls].color), 5, 5))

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
