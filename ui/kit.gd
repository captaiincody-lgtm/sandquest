class_name Kit
## Colors, fonts and small UI building blocks. Restyle the whole game from here.
const BG := Color("#16192f")
const BG2 := Color("#242942")
const BG3 := Color("#34405c")
const LINE := Color("#687796")
const INK := Color("#fff4e6")
const DIM := Color("#bcc9df")
const HOT := Color("#ffcb73")
const GOOD := Color("#8fe09a")
const BAD := Color("#ff8f7a")
const DARK := Color("#0c0e20")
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
		t.set_stylebox("normal", q, frame(BG3, LINE, 12, 6))
		t.set_stylebox("hover", q, frame(Color("#425676"), JADE, 12, 6))
		t.set_stylebox("pressed", q, box(HOT, Color("#fff1b6"), 2))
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
	t.set_stylebox("normal", "LineEdit", frame(DARK, LINE, 10, 6))
	t.set_stylebox("focus", "LineEdit", frame(DARK, HOT, 10, 6))
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("font_placeholder_color", "LineEdit", Color(DIM, 0.6))
	t.set_stylebox("panel", "PopupMenu", frame(BG3, LINE, 12, 6))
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
	b.texture_filter = Control.TEXTURE_FILTER_NEAREST
	if not off: b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.disabled = off
	b.pressed.connect(fn)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b
static func primary(s: String, fn: Callable, off := false) -> Button:
	var b := button(s, fn, off)
	b.add_theme_stylebox_override("normal", frame(HOT, BRASS, 22, 9))
	b.add_theme_stylebox_override("hover", frame(Color("#ffdf96"), INK, 22, 9))
	b.add_theme_stylebox_override("disabled", box(Color(HOT, 0.35), Color.TRANSPARENT, 2, 22, 9))
	for c in ["font_color", "font_hover_color", "font_focus_color"]: b.add_theme_color_override(c, DARK)
	b.add_theme_font_size_override("font_size", 24)
	return b
static func toggle(s: String, on: bool, fn: Callable) -> Button:
	var b := button(s, fn)
	if on:
		for n in ["normal", "hover"]: b.add_theme_stylebox_override(n, box(HOT, Color("#fff1b6"), 2))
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
	p.add_theme_stylebox_override("panel", style if style else frame(BG2, BG3, 12, 9))
	p.add_child(kid)
	return p
static func scroll(kid: Control, key := "") -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.set_meta("key", key)
	grow(s, true)
	grow(kid)
	var pad := MarginContainer.new() # keeps words out from under the bar
	pad.add_theme_constant_override("margin_right", 8)
	pad.add_child(kid)
	s.add_child(grow(pad))
	return s
static func coins(n: int, size := 21) -> HBoxContainer:
	var kids := []
	for q in Coins.split(n):
		var sw := icon("coin_%d" % q[0], 18)
		sw.mouse_filter = Control.MOUSE_FILTER_PASS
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

const JADE := Color("#72edce")
const BRASS := Color("#bb8554")
static var _frames := {}

# Nine-slice copper corners. Only the flat center stretches as text changes.
static func frame(bg := BG, edge := BRASS, px := 12.0, py := 10.0) -> StyleBoxTexture:
	var key := bg.to_html() + edge.to_html()
	if not _frames.has(key):
		var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var u := mini(x, 31 - x)
				var v := mini(y, 31 - y)
				var d := mini(u, v)
				if u + v < 4: continue
				var c := bg
				if d == 0 or u + v < 6: c = DARK
				elif d <= 2: c = edge if y < 28 else edge.darkened(0.3)
				elif d == 3: c = DARK
				elif d == 4: c = bg.lightened(0.14) if y < 27 else bg.darkened(0.25)
				if u + v >= 6 and u + v <= 10 and d >= 2: c = edge
				if u == 4 and v == 4: c = edge.lightened(0.65)
				if d == 1 and maxi(u,v) in [7,8,9]: c = edge.lightened(0.48)
				im.set_pixel(x,y,c)
		_frames[key] = ImageTexture.create_from_image(im)
	var style := StyleBoxTexture.new()
	style.texture = _frames[key]
	style.set_texture_margin_all(12)
	style.content_margin_left = px
	style.content_margin_right = px
	style.content_margin_top = py
	style.content_margin_bottom = py
	return style

static func heading(text: String) -> Control:
	var l := title(text, 20, HOT)
	l.add_theme_color_override("font_outline_color", DARK)
	l.add_theme_constant_override("outline_size", 5)
	return l
