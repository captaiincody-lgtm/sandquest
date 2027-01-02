class_name Nametag extends Control
## The name over a hero's head, and the stickers that dress it up. The HUD draws friends' tags with `paint`, and this control shows you
## your own, since you never see it in the world. A style is the "tag" of a sticker in Stickers.ALL.
var who := {}            ## {"name", "title", "tag"}
var zoom := 1.6
const PLAIN := {"back": "#1d1428", "ink": "", "rim": ""}

func _init(p := {}) -> void:
	who = p
	custom_minimum_size = Vector2(300, 96)
	mouse_filter = MOUSE_FILTER_IGNORE
func _process(_d: float) -> void: if is_visible_in_tree(): queue_redraw()
func _draw() -> void:
	var f := Kit.body()
	var wide := width(who, f)
	draw_set_transform((size / 2).round(), 0, Vector2.ONE * zoom)
	paint(self, Rect2(Vector2(-wide / 2, -17), Vector2(wide, height(who))), who, Color("#7fe0c8"), f, Time.get_ticks_msec() / 1000.0)
	draw_set_transform(Vector2.ZERO)

static func style(tag: String) -> Dictionary: return Stickers.ALL[tag].tag if Stickers.ALL.has(tag) and Stickers.ALL[tag].has("tag") else PLAIN
static func width(p: Dictionary, f: Font) -> float:
	return roundf(maxf(94, maxf(f.get_string_size(p.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 32, f.get_string_size(p.get("title", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 26)))
static func height(p: Dictionary) -> float: return 34.0 if not p.get("title", "") else 47.0

static func _text(c: CanvasItem, f: Font, s: String, at: Vector2, px: int, ink: Color, edge := Color.TRANSPARENT) -> void:
	at.x -= f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2
	if edge.a > 0: c.draw_string_outline(f, at.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, edge)
	c.draw_string(f, at.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)
static func _tri(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, ink: Color) -> void: c.draw_colored_polygon(PackedVector2Array([a, b, d]), ink)

## Draws the tag into `box`. `own` is the friend's color, for plain tags. The health bar goes in the bottom ten pixels, if there is one.
static func paint(c: CanvasItem, box: Rect2, p: Dictionary, own: Color, f: Font, t: float) -> void:
	var s := style(p.get("tag", ""))
	var back := Color(s.back)
	var rim := Color(s.rim) if s.rim else own
	var ink := Color(s.ink) if s.ink else own
	var trim: String = s.get("trim", "")
	var a := box.position
	var z := box.end
	var w := box.size.x
	# what sticks out behind
	match trim:
		"flames":
			for i in int(w / 9) + 1:
				var x := a.x + i * 9.0
				var tall := 9.0 + 6.0 * sin(t * 9 + i * 1.9) + 3.0 * sin(t * 15 + i)
				_tri(c, Vector2(x - 6, a.y + 3), Vector2(x + 6, a.y + 3), Vector2(x + 2 * sin(t * 7 + i), a.y - tall), Color("#e0452a"))
				_tri(c, Vector2(x - 3.5, a.y + 3), Vector2(x + 3.5, a.y + 3), Vector2(x + 2 * sin(t * 7 + i), a.y - tall * 0.58), Color("#ffc84a"))
		"bones":
			for q in [Vector2(a.x - 4, a.y + 5), Vector2(a.x - 4, z.y - 5), Vector2(z.x + 4, a.y + 5), Vector2(z.x + 4, z.y - 5)]:
				c.draw_circle(q, 8, Kit.DARK)
				c.draw_circle(q, 6, Color("#fff4dc"))
		"scroll":
			for x in [a.x - 8, z.x]:
				c.draw_rect(Rect2(x - 1, a.y - 5, 10, box.size.y + 10), Kit.DARK)
				c.draw_rect(Rect2(x + 1, a.y - 3, 6, box.size.y + 6), Color("#c9975a"))
				c.draw_rect(Rect2(x + 1, a.y - 3, 2, box.size.y + 6), Color("#efc98a"))
		"bamboo":
			for x in [a.x - 8, z.x - 1]:
				c.draw_rect(Rect2(x - 1, a.y - 8, 11, box.size.y + 16), Kit.DARK)
				c.draw_rect(Rect2(x + 1, a.y - 6, 7, box.size.y + 12), Color("#86ba4e"))
				c.draw_rect(Rect2(x + 2, a.y - 6, 2, box.size.y + 12), Color("#c8e88a"))
				for k in 3: c.draw_rect(Rect2(x, a.y + k * box.size.y / 2.4, 9, 2), Color("#f0f4b0"))
			for k in 3: _tri(c, Vector2(z.x + 6, a.y - 4), Vector2(z.x + 9, a.y), Vector2(z.x + 16 + k * 2, a.y - 10 + k * 8 + sin(t * 2 + k)), Color("#6cbc50"))
		"crown":
			var m := Vector2(a.x + w / 2, a.y - 1)
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-17, 2), m + Vector2(-20, -15), m + Vector2(-9, -7), m + Vector2(0, -19), m + Vector2(9, -7), m + Vector2(20, -15), m + Vector2(17, 2)]), Kit.DARK)
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-14, 1), m + Vector2(-16, -10), m + Vector2(-8, -4), m + Vector2(0, -14), m + Vector2(8, -4), m + Vector2(16, -10), m + Vector2(14, 1)]), Color("#ffd25a"))
			c.draw_rect(Rect2(m + Vector2(-2, -5), Vector2(4, 4)), Color("#e0455a"))
		"leaves":
			for i in 7:
				var q := Vector2(a.x + w * i / 6.0, a.y if i % 2 == 0 else z.y)
				for k in 3: _tri(c, q + Vector2(-5 + k * 5, 0), q + Vector2(k * 5, 0), q + Vector2(-4 + k * 4, (-9 if i % 2 == 0 else 9) + sin(t * 2 + i + k)), Color(["#3f8a4a", "#6fc05a", "#a8e07a"][k]))
	c.draw_rect(box.grow(1), Kit.DARK)
	c.draw_rect(box, Color(back, 0.96 if trim else 0.92))
	if s.has("fade"): for i in 8: c.draw_rect(Rect2(a + Vector2(0, box.size.y * i / 8.0), Vector2(w, box.size.y / 8.0 + 0.5)), Color(back.lerp(Color(s.fade), i / 7.0)))
	match trim:
		"":
			c.draw_rect(Rect2(a, Vector2(3, box.size.y)), rim)
		"hello":
			c.draw_rect(Rect2(a, Vector2(w, 9)), rim)
			_text(c, f, "HELLO my name is", a + Vector2(w / 2, 8), 9, Color.WHITE)
			c.draw_rect(Rect2(a.x, z.y - 3, w, 3), rim)
		"goo":
			for i in int(w / 12):
				var drip := 5.0 + 4.0 * sin(i * 2.3) + 2.0 * sin(t * 1.6 + i * 1.4)
				c.draw_rect(Rect2(a.x + i * 12 + 1, a.y - 2, 10, drip + 2), rim)
				c.draw_circle(Vector2(a.x + i * 12 + 6, a.y + drip), 5, rim)
				c.draw_rect(Rect2(a.x + i * 12 + 3, a.y, 2, 3), Color("#e8ffd8"))
		"wood":
			for y in [0.33, 0.68]: c.draw_rect(Rect2(a + Vector2(0, box.size.y * y), Vector2(w, 1.5)), back.darkened(0.35))
			for q in [Vector2(5, 5), Vector2(w - 5, 5), Vector2(5, box.size.y - 5), Vector2(w - 5, box.size.y - 5)]: c.draw_circle(a + q, 2, Color("#d8d4e4"))
		"charms":
			for x in [a.x + 9, z.x - 9]:
				for k in 3: c.draw_rect(Rect2(x - 4, a.y + 6 + k * (box.size.y - 12) / 2.6, 8, 1.6), rim)
				c.draw_rect(Rect2(x - 0.8, a.y + 4, 1.6, box.size.y - 8), rim)
				c.draw_rect(Rect2(x - 2 + sin(t * 2), z.y, 4, 7), rim)
		"ice":
			for i in int(w / 9) + 1:
				var long := 6.0 + 5.0 * absf(sin(i * 1.9))
				_tri(c, Vector2(a.x + i * 9 - 4, z.y - 1), Vector2(a.x + i * 9 + 4, z.y - 1), Vector2(a.x + i * 9, z.y + long), rim)
			c.draw_rect(Rect2(a, Vector2(w, 4)), Color.WHITE)
		"stars":
			for i in 12:
				var q := a + Vector2(fposmod(i * 47.3, w - 6) + 3, fposmod(i * 19.7, box.size.y - 6) + 3)
				var k := 0.5 + 0.5 * sin(t * 2.5 + i * 1.7)
				c.draw_rect(Rect2(q - Vector2.ONE * k, Vector2.ONE * (1 + k * 1.6)), Color(1, 0.95, 0.7, 0.35 + 0.65 * k))
		"rainbow":
			for i in int(w / 4): for y in [a.y, z.y - 3]: c.draw_rect(Rect2(a.x + i * 4, y, 4, 3), Color.from_hsv(fposmod(i * 0.03 - t * 0.4, 1), 0.7, 1))
			for i in int(box.size.y / 4): for x in [a.x, z.x - 3]: c.draw_rect(Rect2(x, a.y + i * 4, 3, 4), Color.from_hsv(fposmod(i * 0.03 + t * 0.4, 1), 0.7, 1))
	if trim and trim not in ["hello", "goo", "ice", "rainbow"]: c.draw_rect(box.grow(-1), rim, false, 2)
	var shift := 7.0 if trim == "hello" else (3.0 if trim == "goo" else 0.0)
	var mid := a.x + w / 2
	var edge := Color(s.edge) if s.has("edge") else Color.TRANSPARENT
	_text(c, f, p.name, Vector2(mid, a.y + 20 + shift), 19 if not shift else 17, ink, edge)
	if p.get("title", ""): _text(c, f, p.title, Vector2(mid, a.y + 33 + shift * 0.4), 14, Color(s.soft) if s.has("soft") else Kit.DIM, edge)
