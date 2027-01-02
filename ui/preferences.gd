extends VBoxContainer
## Shared by character creation and the paused game.
var _book: Control
var _options: Control
var _switch: Button

func _init(exit_label: String, exit_action: Callable, unstick := Callable()) -> void:
	name = "Preferences"
	texture_filter = TEXTURE_FILTER_NEAREST
	add_theme_constant_override("separation", 14)
	var yes := [[true, "On"], [false, "Off"]]
	var landscape := preload("res://ui/outlook.gd").new()
	var display := Kit.col([
		Kit.title("Graphics", 23, Kit.HOT),
		landscape,
		_choice("pixel", "Pixel size", [[1, "Sharp"], [2, "Pixelated"], [3, "Chunky"]]),
		_choice("view", "View distance", [[60, "Near"], [110, "Medium"], [180, "Far"]]),
		_choice("foliage", "Grass and flowers", [[0, "None"], [5000, "Some"], [14000, "Lots"]]),
		_choice("shadows", "Shadows", yes),
		_choice("fullscreen", "Fullscreen", yes),
	], 11)
	var audio := Kit.col([
		Kit.title("Sound", 23, Kit.HOT),
		_slider("music", "Music volume", 0, 100, 5, "%"),
		_slider("sfx", "Sound effects", 0, 100, 5, "%"),
	], 7)
	var camera := Kit.col([
		Kit.title("Camera", 23, Kit.HOT),
		_slider("sens", "Mouse sensitivity", .3, 2.5, .1, "x"),
		_slider("fov", "Field of view", 40, 75, 1, "°"),
		_choice("shake", "Screen shake", yes),
	], 7)
	var right := Kit.col([Kit.panel(audio, Kit.frame(Kit.BG2, Kit.LINE, 18, 9)), Kit.grow(Kit.panel(camera, Kit.frame(Kit.BG2, Kit.LINE, 18, 9)), true)], 8)
	_options = Kit.row([Kit.grow(Kit.panel(display, _style())), Kit.grow(right)], 14)
	var moving := Kit.col([Kit.title("Movement", 23, Kit.HOT), _choice("run_toggle", "Sprint (Shift)", [[false, "Hold"], [true, "Toggle"]]), _choice("crawl_toggle", "Crawl (C)", [[false, "Hold"], [true, "Toggle"]])], 10)
	right.add_child(Kit.panel(moving, Kit.frame(Kit.BG2, Kit.LINE, 18, 10)))
	_book = _controls()
	_book.hide()
	add_child(Kit.grow(_options, true))
	add_child(Kit.grow(_book, true))
	_switch = Kit.button("Controls", _toggle_book)
	_switch.name = "ControlsGuide"
	var foot := [_switch]
	if unstick.is_valid():
		var free := Kit.button("Unstuck", unstick)
		free.name = "Unstuck"
		free.tooltip_text = "Carries you back to safe ground after 3 seconds"
		foot.append(free)
	add_child(Kit.row(foot + [Kit.gap(), Kit.label("Changes save automatically", 19, Kit.DIM), Kit.primary(exit_label, exit_action)], 16))

func _style() -> StyleBox:
	return Kit.frame(Kit.BG2, Kit.LINE, 18, 14)

func _toggle_book() -> void:
	_book.visible = not _book.visible
	_options.visible = not _book.visible
	_switch.text = "Back to settings" if _book.visible else "Controls"
	Sfx.play("click")

func _slider(k: String, caption: String, low: float, high: float, step: float, unit: String) -> Control:
	var out := Kit.label(Stats.num(Settings.at(k)) + unit, 21, Kit.JADE)
	out.custom_minimum_size.x = 54
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var s := HSlider.new()
	s.name = "Setting_" + k
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = Settings.at(k)
	s.size_flags_vertical = SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v):
		Settings.put(k, v)
		out.text = Stats.num(v) + unit)
	if k == "sfx": s.drag_ended.connect(func(changed: bool):
		if changed: Sfx.play("click"))
	return Kit.col([Kit.row([Kit.label(caption), Kit.gap(), out]), s], 5)

func _choice(k: String, caption: String, opts: Array) -> Control:
	var group := ButtonGroup.new()
	var choices := []
	for opt in opts:
		var b := Kit.button(opt[1], func():
			if Settings.at(k) != opt[0]:
				Settings.put(k, opt[0])
				Sfx.play("click"))
		b.name = "Setting_%s_%s" % [k, opt[1]]
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = Settings.at(k) == opt[0]
		b.add_theme_font_size_override("font_size", 19)
		b.add_theme_stylebox_override("hover_pressed", Kit.box(Kit.HOT, Kit.INK, 2))
		b.add_theme_color_override("font_hover_pressed_color", Kit.DARK)
		choices.append(Kit.grow(b))
	var label := Kit.label(caption, 20)
	label.custom_minimum_size.x = 145
	return Kit.row([label, Kit.grow(Kit.row(choices, 5))])

func _controls() -> Control:
	var left := [["WASD", "Move"], ["Shift", "Sprint"], ["Space", "Jump, swim up, movement skill"], ["Left Ctrl", "Dodge roll"], ["C", "Crawl to sneak, dive in water"], ["F", "Interact or gather"], ["Mouse / arrows", "Look and aim"], ["Q / E", "Turn camera"], ["Wheel", "Zoom, right in for first person"]]
	var right := [["Left click", "Attack"], ["Right click", "Heavy attack, or block with a shield"], ["X", "Swap weapons"], ["1 to 6, Alt", "Skills, and the other row"], ["Z", "Change arrow tips, bullets or bombs"], ["R / T", "Healing item, tonic"], ["Tab / Esc", "Open or close menu"], ["M", "Map of where you are"], ["B", "Blessings"], ["Q / E", "Switch menu tabs"]]
	return Kit.row([_guide("Exploration", left), _guide("Combat and menus", right)], 14)

func _guide(caption: String, entries: Array) -> Control:
	var rows := [Kit.title(caption, 23, Kit.HOT)]
	for entry in entries:
		var cap := Kit.label(entry[0], 20, Kit.JADE)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var key := Kit.panel(cap, Kit.box(Kit.DARK, Kit.BG3, 2, 7, 5))
		key.custom_minimum_size.x = 166
		rows.append(Kit.row([key, Kit.label(entry[1])], 18))
	return Kit.grow(Kit.panel(Kit.col(rows, 15), _style()))
