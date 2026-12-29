class_name Kit
## Colors, fonts and small UI building blocks. Restyle the whole game from here.
const BG := Color("#2b1f33")
const BG2 := Color("#3a2b44")
const BG3 := Color("#4b3a55")
const LINE := Color("#8b6f94")
const INK := Color("#fff4e6")
const DIM := Color("#c9b6c6")
const HOT := Color("#ff9a6b")
const GOOD := Color("#8fe09a")
const BAD := Color("#ff8f7a")
const DARK := Color("#1c1322")
const PURPLE := Color("#a987ff")
const TIERS := ["#d98a4e", "#cfd8de", "#f2c84b", "#a8e6df", "#7fa8ff", "#6fcf7a", "#ff5a4a"]

static func body() -> Font: return load("res://assets/fonts/jersey-15-latin-400-normal.woff2")
static func head() -> Font: return load("res://assets/fonts/pixelify-sans-latin-700-normal.woff2")

static func box(bg: Color, border := Color.TRANSPARENT, w := 0, px := 12.0, py := 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = py
	s.content_margin_bottom = py
	s.anti_aliasing = false
	return s

static func theme() -> Theme:
	var t := Theme.new()
	t.default_font = body()
	t.default_font_size = 21
	for q in ["Button", "OptionButton"]:
		t.set_stylebox("normal", q, box(BG3, LINE, 2))
		t.set_stylebox("hover", q, box(Color("#5d4969"), Color("#b797bf"), 2))
		t.set_stylebox("pressed", q, box(HOT, Color("#ffd0b3"), 2))
		t.set_stylebox("disabled", q, box(Color(BG3, 0.45), Color(LINE, 0.4), 2))
		var f := box(Color.TRANSPARENT, HOT, 3)
		f.draw_center = false
		f.set_expand_margin_all(3)
		t.set_stylebox("focus", q, f)
		t.set_color("font_color", q, INK)
		t.set_color("font_hover_color", q, INK)
		t.set_color("font_pressed_color", q, DARK)
		t.set_color("font_disabled_color", q, Color(INK, 0.4))
	t.set_color("font_color", "Label", INK)
	t.set_stylebox("panel", "PopupMenu", box(BG3, LINE, 2))
	t.set_stylebox("panel", "PanelContainer", box(BG2))
	var track := box(DARK, LINE, 2, 0, 5)
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", box(HOT, LINE, 2, 0, 5))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(HOT, LINE, 2, 0, 5))
	var knob := Image.create(14, 22, false, Image.FORMAT_RGBA8)
	knob.fill(INK)
	var kt := ImageTexture.create_from_image(knob)
	for n in ["grabber", "grabber_highlight"]: t.set_icon(n, "HSlider", kt)
	t.set_stylebox("scroll", "VScrollBar", box(DARK, Color.TRANSPARENT, 0, 5, 0))
	for n in ["grabber", "grabber_highlight", "grabber_pressed"]: t.set_stylebox(n, "VScrollBar", box(LINE, Color.TRANSPARENT, 0, 5, 0))
	return t

static func label(s: String, size := 21, color := INK, wrap := false) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("line_spacing", -1)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l
static func title(s: String, size := 22, color := INK) -> Label:
	var l := label(s, size, color)
	l.add_theme_font_override("font", head())
	return l
static func icon(id: String, size := 32) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://assets/icons/%s.png" % id)
	r.custom_minimum_size = Vector2(size, size)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
static func button(s: String, fn: Callable, off := false) -> Button:
	var b := Button.new()
	b.text = s
	b.disabled = off
	b.pressed.connect(fn)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b
static func primary(s: String, fn: Callable, off := false) -> Button:
	var b := button(s, fn, off)
	b.add_theme_stylebox_override("normal", box(HOT, Color("#ffd0b3"), 2, 22, 9))
	b.add_theme_stylebox_override("hover", box(Color("#ffb48f"), Color.WHITE, 2, 22, 9))
	b.add_theme_stylebox_override("disabled", box(Color(HOT, 0.35), Color.TRANSPARENT, 2, 22, 9))
	for c in ["font_color", "font_hover_color"]: b.add_theme_color_override(c, DARK)
	b.add_theme_font_size_override("font_size", 24)
	return b
static func toggle(s: String, on: bool, fn: Callable) -> Button:
	var b := button(s, fn)
	if on:
		for n in ["normal", "hover"]: b.add_theme_stylebox_override(n, box(HOT, Color("#ffd0b3"), 2))
		for c in ["font_color", "font_hover_color"]: b.add_theme_color_override(c, DARK)
	return b
static func row(kids: Array, gap := 10) -> HBoxContainer: return _fill(HBoxContainer.new(), kids, gap)
static func col(kids: Array, gap := 6) -> VBoxContainer: return _fill(VBoxContainer.new(), kids, gap)
static func _fill(c: BoxContainer, kids: Array, gap: int) -> BoxContainer:
	c.add_theme_constant_override("separation", gap)
	for k in kids: if k: c.add_child(k)
	return c
static func grid(kids: Array, columns: int, gap := 8) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override("h_separation", gap)
	g.add_theme_constant_override("v_separation", gap)
	for k in kids: g.add_child(k)
	return g
static func grow(c: Control, v := false) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if v: c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c
static func gap() -> Control: return grow(Control.new())
static func panel(kid: Control, style: StyleBox = null) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style if style else box(BG2, Color.TRANSPARENT, 0, 12, 9))
	p.add_child(kid)
	return p
static func scroll(kid: Control, key := "") -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.set_meta("key", key)
	grow(s, true)
	grow(kid)
	s.add_child(kid)
	return s
static func coins(n: int, size := 21) -> HBoxContainer:
	var kids := []
	for q in Coins.split(n):
		var sw := Panel.new()
		sw.custom_minimum_size = Vector2(13, 13)
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sw.add_theme_stylebox_override("panel", box(Color(TIERS[q[0]]), DARK, 2, 0, 0))
		sw.tooltip_text = Coins.TIERS[q[0]]
		kids.append(row([sw, label(str(q[1]), size)], 4))
	var h := row(kids, 9)
	h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h
static func meter(k: float, color: Color, text: String) -> Control:
	var b := ProgressBar.new()
	b.max_value = 1.0
	b.value = k
	b.show_percentage = false
	b.custom_minimum_size.y = 24
	b.add_theme_stylebox_override("background", box(DARK, DARK, 3, 0, 0))
	b.add_theme_stylebox_override("fill", box(color, DARK, 3, 0, 0))
	var l := label(text, 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.add_theme_color_override("font_outline_color", DARK)
	l.add_theme_constant_override("outline_size", 5)
	b.add_child(l)
	return b
## Lets clicks pass through everything inside `c`.
static func ghost(c: Control) -> Control:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in c.get_children(): if k is Control: ghost(k)
	return c
