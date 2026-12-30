class_name Hud extends Control
## Everything drawn over the game: health, skill bar, minimap, messages, floating numbers and nameplates.
const MOB_DOT := Color("#ff4a3c")
var camera: Camera3D
var shrink := 1.0        ## 3D view pixels per UI pixel
var _texts: Array[Dictionary] = []
var _feed: Array[Dictionary] = []
var _banner := {}
var _toast := {}
var _veil := 0.0
var _ouch := 0.0
var _region := ""
var _maps := {}          ## map id -> [outside, inside its dungeon]
var _map: ImageTexture
var _cave_map: ImageTexture ## shown once you're inside, so the cave's layout stays a surprise
var _face := PaperDoll.new()
var _f := Kit.body()
var _icons := {}
var _trim := Kit.frame(Kit.BG2)
var _tray := Kit.frame(Color(Kit.DARK, 0.94), Kit.LINE)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	_face.crop = Rect2(0.29, 0.19, 0.42, 0.42)
	_face.still = true
	_face.position = Vector2(22, 20)
	_face.size = Vector2(66, 66)
	add_child(_face)
	Game.toast.connect(func(s): _toast = {"s": s, "t": 0.0})
	Game.banner.connect(func(a, b, c): _banner = {"a": a, "b": b, "c": c, "t": 0.0})
	Game.looted.connect(func(id, n): _say(id, n))
	Game.coins_gained.connect(func(n): _say("", n))
	Game.player_hurt.connect(func(): _ouch = 1.0)
	Game.player_died.connect(func(): Game.banner.emit("You fell", "Returning to your last waystone", Kit.BAD))
	Game.text_popped.connect(func(at, s, c, k): if _texts.size() < 80: _texts.append({"at": at + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.2, 0.2)), "s": s, "c": c, "k": k, "t": 0.0}))

func _say(id: String, n: int) -> void:
	for f in _feed: if f.id == id: f.n += n; f.t = 0.0; return
	_feed.append({"id": id, "n": n, "t": 0.0})
	if _feed.size() > 6: _feed.pop_front()

func start() -> void:
	_texts.clear()
	_feed.clear()
	_banner = {}
	_toast = {}
	_region = "?"
	_veil = 0.0
	_face.who = Game.p
	_load_map()

## Called when you step out of a portal.
func arrive() -> void:
	_texts.clear()
	_toast = {}
	_region = "?"
	_load_map()
	Game.banner.emit(WorldMap.NAME, WorldMap.SUB, Color("#e2c4ff"))

func _load_map() -> void:
	if not _maps.has(WorldMap.id):
		_build_map()
		_maps[WorldMap.id] = [_map, _cave_map]
	_map = _maps[WorldMap.id][0]
	_cave_map = _maps[WorldMap.id][1]

func _build_map() -> void:
	var c := {"grass": "#6da84f", "meadow": "#8cc45a", "forest": "#4f8344", "dirt": "#b98d5e", "path": "#c2b6a3", "sand": "#ead29a", "redsand": "#d58f5c", "gravel": "#a39c98", "rock": "#7d7571", "redrock": "#a3532f", "moss": "#9da08c", "deepwood": "#3f6b45", "cave": "#7d7571", "caverock": "#7d7571", "dune": "#ecc98a", "paving": "#d8bd8e", "sandstone": "#b98d58", "tombfloor": "#a98a5e", "tombwall": "#8a6c48"}
	var cave := Image.create(WorldMap.SIZE, WorldMap.SIZE, false, Image.FORMAT_RGB8)
	var i := Image.create(WorldMap.SIZE, WorldMap.SIZE, false, Image.FORMAT_RGB8)
	for y in WorldMap.SIZE:
		for x in WorldMap.SIZE:
			var X := x - WorldMap.HALF + 0.5
			var Z := y - WorldMap.HALF + 0.5
			var h := WorldMap.height(X, Z)
			var slope := h - WorldMap.height(X - 1, Z - 1)
			var tile := WorldMap.tile_at(X, Z)
			var shade := Color(c[tile])
			if h < WorldMap.WATER:
				shade = Color("#438399") if h < WorldMap.WATER - 0.5 else Color("#72bec4")
			elif tile == "path":
				shade = Color("#f4d79a")
			elif slope > 0.24: shade = shade.lightened(0.19)
			elif slope < -0.24: shade = shade.darkened(0.28)
			i.set_pixel(x, y, shade)
			cave.set_pixel(x, y, Color("#b39891") if WorldMap.roofed(X, Z) else (Color("#292035") if WorldMap.depth(X) > 0 and WorldMap._by_cave(X, Z) else shade))
	var b: Rect2 = WorldMap.CAVE.box
	for z in range(int(b.position.y) + 1, int(b.end.y)): # from outside, the dungeon is just rock
		for x in range(int(b.position.x) + 1, int(b.end.x)):
			if WorldMap.CAVE.get("square", false):
				if WorldMap.roofed(x + 0.5, z + 0.5): i.set_pixel(x + WorldMap.HALF, z + WorldMap.HALF, Color(c.sandstone))
			elif WorldMap.depth(x) > 0 and WorldMap.pocket(x, z) < 6: i.set_pixel(x + WorldMap.HALF, z + WorldMap.HALF, Color(c.rock))
	_map = ImageTexture.create_from_image(i)
	_cave_map = ImageTexture.create_from_image(cave)

func _process(delta: float) -> void:
	visible = Game.playing
	if not visible: return
	if not get_tree().paused:
		for t in _texts: t.t += delta
		_texts = _texts.filter(func(t): return t.t < 0.9)
		for f in _feed: f.t += delta
		_feed = _feed.filter(func(f): return f.t < 3.5)
		if _banner: _banner.t += delta
		_ouch = maxf(0, _ouch - delta * 2.2)
		_veil = move_toward(_veil, 0.85 if Game.player.dead > 0.8 else 0.0, delta * 0.7)
	if _toast: _toast.t += delta
	var r := WorldMap.region_at(Game.player.global_position.x, Game.player.global_position.z)
	var id: String = r.get("id", "")
	if id != _region:
		_region = id
		if id and id != WorldMap.CAVE.id and not Game.p.regions.has(id): # the cave announces itself
			Game.p.regions.append(id)
			Sfx.play("discover")
			Game.banner.emit(r.name, r.sub, Kit.INK)
	queue_redraw()

# ---------- Drawing ----------
func _txt(s: String, at: Vector2, px := 20, c := Kit.INK, align := HORIZONTAL_ALIGNMENT_LEFT, font: Font = null, outline := 6) -> void:
	if font == null: font = _f
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if align == HORIZONTAL_ALIGNMENT_CENTER: at.x -= w / 2
	elif align == HORIZONTAL_ALIGNMENT_RIGHT: at.x -= w
	at = at.round()
	if outline: draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, outline, Color(Kit.DARK, c.a))
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
func _icon(id: String, r: Rect2, c := Color.WHITE) -> void:
	if not _icons.has(id): _icons[id] = load("res://assets/icons/%s.png" % id)
	draw_texture_rect(_icons[id], r, false, c)
func _frame(r: Rect2) -> void:
	draw_style_box(_trim, r)

func _bar(r: Rect2, k: float, c: Color, s: String) -> void:
	draw_rect(r, Kit.DARK)
	draw_rect(r.grow(-1), Kit.BRASS)
	draw_rect(r.grow(-3), Kit.BG)
	var i := Rect2(r.position + Vector2(3, 3), Vector2((r.size.x - 6) * clampf(k, 0, 1), r.size.y - 6))
	draw_rect(i, c)
	draw_rect(Rect2(i.position, Vector2(i.size.x, 4)), Color(1, 1, 1, 0.22))
	draw_rect(Rect2(i.position + Vector2(0, i.size.y - 4), Vector2(i.size.x, 4)), Color(0, 0, 0, 0.16))
	_txt(s, r.position + Vector2(10, r.size.y / 2 + 6), 18)
func _coins(n: int, at: Vector2, px := 21) -> float:
	for q in Coins.split(n):
		_icon("coin_%d" % q[0], Rect2(at + Vector2(-3, -17), Vector2(20, 20)))
		_txt(str(q[1]), at + Vector2(17, 0), px)
		at.x += 26 + _f.get_string_size(str(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	return at.x
## Where a world point lands on screen, or null if it's behind the camera.
func screen(at: Vector3) -> Variant: return null if camera.is_position_behind(at) else camera.unproject_position(at) * shrink

func _draw() -> void:
	if not Game.playing: return
	_world_labels()
	_vitals()
	_skill_bar()
	_minimap()
	_messages()

func _world_labels() -> void:
	var pp := Game.player.global_position
	for m in Game.mobs:
		if not m.alive(): continue
		var fight: bool = not m.state in ["idle", "walk"] or m.hp < m.def.hp
		if m.def.has("boss"):
			if m.fighting() and Combat.flat_dist(m.global_position, pp) < 45: _boss_bar(m)
			continue
		if m.dormant(): continue
		if WorldMap.roofed(m.global_position.x, m.global_position.z) != WorldMap.roofed(pp.x, pp.z): continue
		if Combat.flat_dist(m.global_position, pp) > (24.0 if fight else 11.0): continue
		var s: Variant = screen(m.get_global_transform_interpolated().origin + Vector3.UP * (1.75 * m.def.size * m.grow + m.air))
		if s == null: continue
		var d: int = m.def.level - Game.p.level
		_txt("Lv%d %s" % [m.def.level, m.def.name], s, 19, Kit.BAD if d > 1 else (Kit.DIM if d < -2 else Color.WHITE), HORIZONTAL_ALIGNMENT_CENTER)
		if fight:
			var r := Rect2((s + Vector2(-29, 5)).round(), Vector2(58, 5))
			draw_rect(r.grow(2), Kit.DARK)
			draw_rect(r, Color("#5a3440"))
			draw_rect(Rect2(r.position, Vector2(roundf(58 * clampf(m.hp / m.def.hp, 0, 1)), 5)), Color("#e5533f"))
	for n in Game.things:
		if n is Portal and Combat.flat_dist(n.global_position, pp) < 24:
			var s: Variant = screen(n.global_position + Vector3.UP * 6.9)
			if s != null: _txt(n.data.text, Vector2(s.x, maxf(s.y, 90)), 23, Color("#e2c4ff"), HORIZONTAL_ALIGNMENT_CENTER)
		if n is Smith and Combat.flat_dist(n.global_position, pp) < 18:
			var s: Variant = screen(n.global_position + Vector3.UP * 2.45)
			if s != null:
				_txt(n.who.name, s, 21, Color("#ffd9a0"), HORIZONTAL_ALIGNMENT_CENTER)
				_txt("Blacksmith", s + Vector2(0, 16), 16, Kit.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	for t in _texts:
		var s: Variant = screen(t.at + Vector3.UP * t.t * 1.3)
		if s == null: continue
		var k: float = 0.7 + t.t * 8 if t.t < 0.08 else maxf(1.0, 1.34 - (t.t - 0.08) * 4.2)
		_txt(t.s, s, int(27 * t.k * k), Color(t.c, clampf((0.9 - t.t) * 4, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER)
	var a := Game.player.act
	if a and a.type == "gather":
		var s: Variant = screen(Game.player.get_global_transform_interpolated().origin + Vector3.UP * 2.35)
		if s != null:
			var r := Rect2((s + Vector2(-42, 0)).round(), Vector2(84, 8))
			draw_rect(r.grow(3), Kit.DARK)
			draw_rect(r, Kit.BG3)
			draw_rect(Rect2(r.position, Vector2(84 * clampf(a.t / a.dur, 0, 1), 8)), Color("#7fd6a0"))
			_txt(a.spec.node, s + Vector2(0, -7), 19, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	elif Game.player.target and Game.player.dead <= 0:
		var n: Thing = Game.player.target
		var s: Variant = screen(n.global_position + Vector3.UP * n.label_height())
		if s != null:
			var w := _f.get_string_size(n.label(), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 56
			s = Vector2(clampf(s.x, w / 2 + 8, size.x - w / 2 - 8), clampf(s.y, 40, size.y - 150))
			var r := Rect2((s - Vector2(w / 2, 17)).round(), Vector2(w, 32))
			draw_rect(r, Kit.LINE)
			draw_rect(r.grow(-2), Kit.BG)
			draw_rect(Rect2(r.position + Vector2(7, 6), Vector2(20, 20)), Kit.HOT)
			_txt("F", r.position + Vector2(17, 22), 20, Kit.DARK, HORIZONTAL_ALIGNMENT_CENTER, null, 0)
			_txt(n.label(), r.position + Vector2(38, 23), 21, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, null, 0)

func _boss_bar(m: Mob) -> void:
	var r := Rect2((size.x - 520) / 2, 44, 520, 22)
	_txt("%s, %s" % [m.def.name, m.def.boss.title], Vector2(size.x / 2, 36), 26, Color("#ffcf9a"), HORIZONTAL_ALIGNMENT_CENTER)
	_bar(r, float(m.hp) / m.def.hp, Color("#c23b32"), "")

func _vitals() -> void:
	var p := Game.p
	var s := Game.stats
	draw_style_box(_tray, Rect2(12, 10, 352, 94))
	_frame(Rect2(18, 16, 74, 74))
	draw_rect(Rect2(76, 74, 27, 26), Kit.DARK)
	draw_rect(Rect2(79, 77, 21, 20), Kit.HOT)
	_txt(str(p.level), Vector2(89.5, 94), 21, Kit.DARK, HORIZONTAL_ALIGNMENT_CENTER, null, 0)
	var res: String = Classes.ALL[p.cls].resource
	_bar(Rect2(102, 16, 250, 25), p.hp / s.hp, Color("#e5533f"), "HP %d/%d" % [ceili(p.hp), s.hp])
	_bar(Rect2(102, 44, 250, 23), p.res / s.res, Color(Classes.RESOURCES[res].color), "%s %d/%d" % [res, int(p.res), s.res])
	_coins(p.coins, Vector2(112, 90))
	var n := Hero.exp_need(p.level)
	draw_rect(Rect2(0, size.y - 18, size.x, 18), Kit.DARK)
	draw_rect(Rect2(0, size.y - 15, size.x, 15), Kit.BG)
	draw_rect(Rect2(0, size.y - 15, size.x * p.exp / n, 15), Kit.PURPLE)
	_txt("EXP %d / %d" % [p.exp, n], Vector2(size.x / 2, size.y - 2), 17, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER)

func _skill_bar() -> void:
	var p := Game.p
	var x := size.x / 2 - 246
	var y := size.y - 88
	draw_style_box(_tray, Rect2(x - 9, y - 8, 510, 70))
	draw_rect(Rect2(x + 364, y + 7, 3, 40), Kit.BRASS)
	for i in 6:
		var r := Rect2(x + i * 60, y, 54, 54)
		_frame(r)
		var id: String = p.binds[i]
		if not id:
			draw_rect(Rect2(r.position + Vector2(24, 24), Vector2(6, 6)), Kit.LINE)
		if id:
			var s: Dictionary = Classes.SKILLS[id]
			_icon(id, Rect2(r.position + Vector2(11, 11), Vector2(32, 32)), Color.WHITE if p.res >= s.cost else Color(0.45, 0.4, 0.5))
			var left: float = Game.player.cooldowns.get(id, 0.0) - Game.time
			if left > 0:
				var k: float = 44 * clampf(left / s.cd, 0, 1)
				draw_rect(Rect2(r.position + Vector2(5, 49 - k), Vector2(44, k)), Color(Kit.DARK, 0.8))
				draw_rect(Rect2(r.position + Vector2(5, 48 - k), Vector2(44, 2)), Kit.JADE)
				_txt("%.1f" % left if left < 1 else str(ceili(left)), r.position + Vector2(27, 36), 27, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		_txt(str(i + 1), r.position + Vector2(5, 15), 18, Kit.INK if id else Kit.DIM)
	var j := 0
	for q in [["health_potion", "R", Player.HEALS.reduce(func(t, id): return t + Hero.count(id), 0)], ["vigor_tonic", "T", Player.TONICS.reduce(func(t, id): return t + Hero.count(id), 0)]]:
		var r := Rect2(x + 378 + j * 60, y, 54, 54)
		_frame(r)
		_icon(q[0], Rect2(r.position + Vector2(11, 11), Vector2(32, 32)), Color.WHITE if q[2] else Color(0.45, 0.4, 0.5))
		_txt(q[1], r.position + Vector2(5, 15), 18)
		_txt(str(q[2]), r.position + Vector2(49, 50), 19, Kit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
		j += 1

func _minimap() -> void:
	var o := Vector2(size.x - 174, 16)
	var pos := Game.player.global_position
	var corner := Vector2(roundf(pos.x) + WorldMap.HALF - 37, roundf(pos.z) + WorldMap.HALF - 37)
	draw_style_box(_trim, Rect2(o - Vector2(7, 7), Vector2(164, 188)))
	var under := WorldMap.roofed(pos.x, pos.z)
	draw_texture_rect_region(_cave_map if under else _map, Rect2(o, Vector2(150, 150)), Rect2(corner, Vector2(75, 75)))
	var mark := func(at: Vector3, c: Color, r: int):
		if WorldMap.roofed(at.x, at.z) != under: return
		var q := (Vector2(roundf(at.x) + WorldMap.HALF, roundf(at.z) + WorldMap.HALF) - corner) * 2
		if q.x < 4 or q.y < 4 or q.x > 146 or q.y > 146: return
		draw_rect(Rect2(o + q - Vector2.ONE * (r + 2), Vector2.ONE * (r + 2) * 2), Kit.DARK)
		draw_rect(Rect2(o + q - Vector2.ONE * r, Vector2.ONE * r * 2), c)
	for t: Thing in Game.things: if (t.ready_to_use or t is Waystone) and Combat.flat_dist(t.global_position, pos) < t.dot_range: mark.call(t.global_position, t.dot, t.dot_size + 1)
	for m in Game.mobs: if m.alive() and not m.dormant(): mark.call(m.global_position, MOB_DOT, 1)
	for i in range(10, 150, 10):
		draw_rect(Rect2(o + Vector2(i, 0), Vector2(2, 5 if i % 50 == 0 else 3)), Kit.DARK)
	_txt("N", o + Vector2(75, 16), 18, Kit.HOT, HORIZONTAL_ALIGNMENT_CENTER)
	var me := o + Vector2(74, 74)
	var a := Game.player.facing
	draw_colored_polygon([me + Vector2(sin(a), cos(a)) * 9, me + Vector2(sin(a + 2.4), cos(a + 2.4)) * 7, me + Vector2(sin(a - 2.4), cos(a - 2.4)) * 7], Kit.DARK)
	draw_colored_polygon([me + Vector2(sin(a), cos(a)) * 6, me + Vector2(sin(a + 2.4), cos(a + 2.4)) * 4, me + Vector2(sin(a - 2.4), cos(a - 2.4)) * 4], Color.WHITE)
	var r := WorldMap.region_at(pos.x, pos.z)
	var here: String = r.get("name", "The Wilds")
	_txt(here, o + Vector2(75, 170), 18 if here.length() < 21 else 14, Kit.HOT, HORIZONTAL_ALIGNMENT_CENTER)

func _messages() -> void:
	var y := 226.0
	for f in _feed:
		var alpha := clampf((3.5 - f.t) * 3, 0, 1)
		if f.id == "":
			var w := 0.0
			for q in Coins.split(f.n): w += 26 + _f.get_string_size(str(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
			draw_rect(Rect2(size.x - 34 - w, y - 21, w + 14, 29), Color(Kit.BG, 0.85 * alpha))
			_coins(f.n, Vector2(size.x - 27 - w, y))
		else:
			var s: String = Items.ALL[f.id].name + (" x%d" % f.n if f.n > 1 else "")
			var w := _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
			draw_rect(Rect2(size.x - 66 - w, y - 21, w + 46, 29), Color(Kit.BG, 0.85 * alpha))
			_icon(f.id, Rect2(size.x - 61 - w, y - 18, 24, 24), Color(1, 1, 1, alpha))
			_txt(s, Vector2(size.x - 28 - w, y), 21, Color(Items.color(f.id), alpha))
		y += 33
	if _veil > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(Kit.DARK, _veil))
	if _ouch > 0: for i in 8: draw_rect(Rect2(Vector2.ONE * i * 7, size - Vector2.ONE * i * 14), Color(0.9, 0.3, 0.25, _ouch * 0.3 * (1 - i / 8.0)), false, 7)
	if _banner and _banner.t < 3.6:
		var a := clampf(_banner.t * 3, 0, 1) * clampf((3.6 - _banner.t) * 2, 0, 1)
		_txt(_banner.a, Vector2(size.x / 2, size.y * 0.235), 46, Color(_banner.c, a), HORIZONTAL_ALIGNMENT_CENTER, Kit.head(), 12)
		_txt(_banner.b, Vector2(size.x / 2, size.y * 0.235 + 30), 24, Color(Kit.INK, a), HORIZONTAL_ALIGNMENT_CENTER)
	if _toast and _toast.t < 2.2:
		var w := _f.get_string_size(_toast.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 28
		var r := Rect2(size.x / 2 - w / 2, size.y - 140, w, 34)
		draw_style_box(_trim, r)
		_txt(_toast.s, Vector2(size.x / 2, size.y - 116), 22, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER, null, 0)
	if Game.player.air < Player.LUNGS:
		var k: float = Game.player.air / Player.LUNGS
		_bar(Rect2(size.x / 2 - 90, size.y - 172, 180, 22), k, Color("#6fd0e6") if k > 0.3 else Color("#e5533f"), "Air")
	if Game.player.swimming:
		_txt("Space up, C dive", Vector2(size.x / 2, size.y - 184), 20, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	if Game.p.played < 16:
		var lines := ["WASD move, mouse or Q and E to look", "Z attack, X heavy, C roll, Space jump", "1 to 6 skills, F interact, Tab menu"]
		draw_style_box(_tray, Rect2(18, size.y - 118, 318, 84))
		for i in 3: _txt(lines[i], Vector2(30, size.y - 93 + i * 23), 20, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, null, 0)
