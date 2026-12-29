class_name TitleScreen extends Control
signal chosen(p: Dictionary)
var _pick := "fighter"
var _variant := "male"
var _armed := ""
var _root: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	render()

# These portraits always face forward so the hairstyles and expressions stay visible.
func _portrait(variant: String) -> Tile:
	var selected := variant == _variant
	var portrait := PaperDoll.hero(Game.new_character(_pick, variant), 128)
	portrait.crop = Rect2(0.245, 0.155, 0.51, 0.51)
	var label := Kit.title(variant.capitalize(), 21, Kit.HOT if selected else Kit.INK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tile := Tile.make(Kit.col([portrait, label], -4), func():
		_variant = variant
		Sfx.play("click")
		render("Look_" + variant), selected, Kit.BG3 if selected else Color(Kit.BG, 0.94), Kit.DARK, 6)
	tile.name = "Look_" + variant
	tile.custom_minimum_size.x = 156
	tile.tooltip_text = variant.capitalize() + " " + Classes.ALL[_pick].name
	return tile

func render(focus_target := "") -> void:
	if _root: _root.queue_free()
	var name_ := Kit.title("Sandquest", 100, Color("#fff6dc"))
	name_.add_theme_color_override("font_shadow_color", Color("#d2683f"))
	name_.add_theme_color_override("font_outline_color", Color("#5a2c3a"))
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
		var d := PaperDoll.hero(Game.new_character(k, _variant), 128)
		d.anim = "run" if on else "idle"
		d.spin = on
		var n := Kit.title(c.name, 21)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var t := Tile.make(Kit.col([d, n], -4), func():
			_pick = k
			Sfx.play("click")
			render("Class_" + k), false, Color(c.color) if on else Color(Kit.BG, 0.92), Color("#fff6dc") if on else Kit.DARK, 6)
		t.custom_minimum_size.x = 156
		t.name = "Class_" + k
		cards.append(t)
	var c: Dictionary = Classes.ALL[_pick]
	var skills := []
	for id in c.skills:
		if Classes.SKILLS[id].type == "active": skills.append(Kit.row([Kit.icon(id, 40), Kit.col([Kit.label(Classes.SKILLS[id].name), Kit.label(Classes.SKILLS[id].desc, 18, Kit.DIM)], -2)], 10))
	var about := Kit.col([Kit.title(c.name, 30), Kit.label(c.blurb, 20, Kit.INK, true), Kit.row([Kit.label(c.weaponText + ", powered by", 20), Kit.label(c.resource, 21, Color(Classes.RESOURCES[c.resource].color))], 6)], 2)
	about.custom_minimum_size.x = 340
	var style := Kit.box(Color(Kit.BG, 0.95), Color(c.color), 0, 20, 14)
	style.border_width_top = 4
	var info := Kit.panel(Kit.row([about, Kit.grow(Kit.col(skills, 8)), Kit.primary("Begin as " + c.name, func(): chosen.emit(Game.new_character(_pick, _variant)))], 24), style)
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for m in ["left", "right"]: pad.add_theme_constant_override("margin_" + m, 34)
	for m in ["top", "bottom"]: pad.add_theme_constant_override("margin_" + m, 22)
	var space := Control.new()
	space.size_flags_vertical = SIZE_EXPAND_FILL
	var class_row := Kit.col([Kit.title("Class", 20), Kit.row(cards, 8)], 4)
	var looks := Kit.col([Kit.title("Appearance", 20), Kit.row([_portrait("male"), _portrait("female")], 8)], 4)
	pad.add_child(Kit.col([Kit.row([name_, Kit.gap(), list]), space, Kit.row([class_row, Kit.gap(), looks]), info], 8))
	_root = pad
	add_child(_root)
	if focus_target:
		var target := _root.find_child(focus_target, true, false) as Control
		if target: target.call_deferred("grab_focus")
