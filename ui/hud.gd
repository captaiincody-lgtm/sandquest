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
var _trail := 0.0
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
	Game.player_died.connect(func(xp, coins): Game.banner.emit("You fell", "Lost %d EXP%s" % [xp, " and " + Coins.text(coins) if coins else ""], Kit.BAD))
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
	_trail = 0.0
	_ouch = 0.0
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
			# Small clusters of canopy and wave highlights keep roads legible.
			var fleck := (x*29 + y*47 + x*y*3) % 89
			if h < WorldMap.WATER and fleck < 4:
				shade = shade.lightened(.18)
			elif tile in ["forest","deepwood"] and fleck < 18:
				shade = shade.darkened(.19)
			elif tile in ["grass","meadow","sand"] and fleck < 8:
				shade = shade.lightened(.12)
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
		var hp := clampf(Game.p.hp / Game.stats.hp,0,1)
		_trail = maxf(hp,move_toward(_trail,hp,delta*.55 if _ouch < .55 else 0.0))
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
	var hp: float = clampf(p.hp / s.hp, 0, 1)
	var res: String = Classes.ALL[p.cls].resource
	draw_style_box(_tray, Rect2(12, 10, 352, 110))
	_frame(Rect2(18, 16, 74, 74))
	draw_rect(Rect2(23, 21, 64, 64), Kit.BG3)
	_txt("Lv. %d" % p.level, Vector2(55,109),19,Kit.HOT,HORIZONTAL_ALIGNMENT_CENTER)
	_gauge(Rect2(100,19,252,28), hp, Color("#da4054"), "HP", ceili(p.hp), s.hp, _trail)
	_gauge(Rect2(100,50,252,24), p.res/s.res, Color(Classes.RESOURCES[res].color), res, int(p.res), s.res)
	var n := Hero.exp_need(p.level)
	var xp := Rect2(101,80,250,7)
	draw_rect(xp.grow(2),Kit.DARK)
	draw_rect(xp,Kit.BG3)
	draw_rect(Rect2(xp.position,Vector2(roundf(250*clampf(float(p.exp)/n,0,1)),7)),Kit.PURPLE)
	for i in range(1,10): draw_rect(Rect2(100+i*25,80,2,7),Kit.DARK)
	_txt("XP %d / %d" % [p.exp,n],Vector2(101,109),17,Kit.DIM)
	# Keep the wallet on a separate line for late-game, multi-tier balances.
	var width := 0.0
	for q in Coins.split(p.coins): width += 26 + _f.get_string_size(str(q[1]),HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	if width + _f.get_string_size("XP %d / %d" % [p.exp,n],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x <= 242:
		_coins(p.coins, Vector2(355-width,110),18)
	else:
		draw_style_box(_tray,Rect2(12,122,width+18,32))
		_coins(p.coins,Vector2(23,145),18)

func _gauge(r: Rect2, ratio: float, color: Color, tag: String, value: int, cap: int, trail := 0.0) -> void:
	draw_rect(r,Kit.DARK)
	var track := r.grow(-2)
	draw_rect(track,Kit.BG3)
	if trail > ratio:
		draw_rect(Rect2(track.position,Vector2(roundf(track.size.x*trail),track.size.y)),Kit.HOT)
	var w := roundf(track.size.x*clampf(ratio,0,1))
	if w > 0:
		draw_rect(Rect2(track.position,Vector2(w,track.size.y)),color)
		draw_rect(Rect2(track.position,Vector2(w,3)),color.lightened(.45))
		draw_rect(Rect2(track.position+Vector2(0,track.size.y-4),Vector2(w,4)),color.darkened(.32))
	for i in range(1,4):
		draw_rect(Rect2(track.position+Vector2(62*i,0),Vector2(2,5)),Kit.DARK)
	if tag == "HP" and ratio <= .25 and ratio > 0:
		draw_rect(r,Kit.BAD.lerp(Kit.HOT,.5+.5*sin(Game.time*6)),false,2)
	var baseline := r.position.y + r.size.y/2 + 6
	_txt(tag,Vector2(r.position.x+8,baseline),19)
	_txt("%d / %d" % [value,cap],Vector2(r.end.x-8,baseline),19,Kit.INK,HORIZONTAL_ALIGNMENT_RIGHT)

func _skill_bar() -> void:
	var p := Game.p
	var x := roundf(size.x/2)-246
	var y := size.y-78
	draw_style_box(_tray,Rect2(x-10,y-9,512,76))
	draw_rect(Rect2(x+364,y+9,2,38),Kit.BRASS)
	for i in 6:
		var r := Rect2(x+i*60,y,54,54)
		var id: String = p.binds[i]
		if id:
			_frame(r)
			var s: Dictionary = Classes.SKILLS[id]
			var enough: bool = p.res >= s.cost
			var left: float = Game.player.cooldowns.get(id,-1.0)-Game.time
			_icon(id,r.grow(-7),Color.WHITE if enough else Kit.LINE)
			if left > 0:
				var h := ceilf(44*clampf(left/s.cd,0,1))
				draw_rect(Rect2(r.position+Vector2(5,49-h),Vector2(44,h)),Color(Kit.DARK,.82))
				draw_rect(Rect2(r.position+Vector2(5,49-h),Vector2(44,2)),Kit.JADE)
				_txt("%.1f" % (ceilf(left*10)/10) if left<1 else str(ceili(left)),r.position+Vector2(27,36),27,Kit.INK,HORIZONTAL_ALIGNMENT_CENTER)
			elif not enough:
				_txt(str(s.cost),r.position+Vector2(49,48),19,Kit.BAD,HORIZONTAL_ALIGNMENT_RIGHT)
			elif left > -.48:
				draw_rect(r.grow(-2),Kit.JADE.lerp(Kit.BRASS,-left/.48),false,3)
			_keycap(r.position,str(i+1))
		else:
			draw_rect(r.grow(-4),Kit.BG)
			draw_rect(r.grow(-4),Kit.BG3,false,2)
			_txt(str(i+1),r.position+Vector2(27,34),20,Kit.LINE,HORIZONTAL_ALIGNMENT_CENTER,null,0)
	var heal := _heal_icon(p.bag)
	for j in 2:
		var kinds: Array = Player.HEALS if j == 0 else Player.TONICS
		var id := heal if j == 0 else _first(p.bag, kinds)
		var count: int = kinds.reduce(func(t, k): return t + Hero.count(k), 0)
		var r := Rect2(x+378+j*60,y,54,54)
		_frame(r)
		_icon(id,r.grow(-8),Color.WHITE if count else Kit.LINE)
		_keycap(r.position,"R" if j == 0 else "T")
		_txt(str(count),r.position+Vector2(50,50),20,Kit.INK if count else Kit.DIM,HORIZONTAL_ALIGNMENT_RIGHT)

func _heal_icon(bag: Array) -> String: return _first(bag, Player.HEALS)

## The first of these in bag order, which is the one the key uses.
func _first(bag: Array, kinds: Array) -> String:
	for b in bag:
		if b.id in kinds: return b.id
	return "health_potion" if kinds == Player.HEALS else "vigor_tonic"

func _keycap(at: Vector2, key: String) -> void:
	draw_rect(Rect2(at-Vector2(1,1),Vector2(19,19)),Kit.DARK)
	draw_rect(Rect2(at+Vector2(1,1),Vector2(15,15)),Kit.HOT)
	_txt(key,at+Vector2(9,14),17,Kit.DARK,HORIZONTAL_ALIGNMENT_CENTER,null,0)

# One pixel per cell with a dark contour, cached once for each kind of marker.
const PINS := {
	"smith": ["1111111","0111110","0001000","0011100","0111110"],
	"stone": ["0001000","0011100","0112110","0011100","0001000","0111110"],
	"chest": ["0111110","1111111","2221222","1122211","1111111"],
	"dig": ["10001","01010","00100","01010","10001"],
	"lumberjacking": ["00100","01110","11111","00100","00100"],
	"mining": ["00100","01110","11211","01110"],
	"fishing": ["01101","12111","01101"],
	"foraging": ["01010","01110","00100","10101","01110"],
	"mob": ["010","111","010"],
	"portal": ["0111110","1100011","1011101","1010101","1011101","1100011"],
	"boss": ["1001001","1111111","0111110","0111110"],
}
var _pins := {}

func _pin(kind: String, color: Color) -> Texture2D:
	if _pins.has(kind): return _pins[kind]
	var rows: Array = PINS[kind]
	var img := Image.create(rows[0].length()+2,rows.size()+2,false,Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != "0": img.fill_rect(Rect2i(x,y,3,3),Kit.DARK)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != "0": img.set_pixel(x+1,y+1,color if rows[y][x]=="1" else Kit.DARK)
	_pins[kind] = ImageTexture.create_from_image(img)
	return _pins[kind]

func _kind(t: Thing) -> String:
	if t is GatherNode: return t.skill
	if t is Smith: return "smith"
	if t is Waystone: return "stone"
	if t is DigSpot: return "dig"
	if t is Portal: return "portal"
	return "chest"

const MAP_HALF := 42
const MAP_PIXELS := (2*MAP_HALF+1)*2
func _on_map(offset: Vector2, at: Vector3, under: bool) -> bool:
	return absf(offset.x) <= 80 and absf(offset.y) <= 80 and WorldMap.roofed(at.x,at.z) == under

func _mark(center: Vector2, pos: Vector3, at: Vector3, under: bool, kind: String, color: Color) -> void:
	var offset := (Vector2(at.x,at.z).round()-Vector2(pos.x,pos.z).round())*2
	if not _on_map(offset, at, under): return
	var pin := _pin(kind,color)
	var half := pin.get_size()
	if absf(offset.x)+half.x>85 or absf(offset.y)+half.y>85: return
	draw_texture_rect(pin,Rect2(center+offset-half,half*2),false)

func _minimap() -> void:
	var o := Vector2(size.x-190,18)
	var pos := Game.player.global_position
	var corner := Vector2(pos.x,pos.z).round()+Vector2.ONE*(WorldMap.HALF-MAP_HALF)
	var bounds := Rect2(o,Vector2.ONE*MAP_PIXELS)
	draw_style_box(_trim,Rect2(o-Vector2(7,7),bounds.size+Vector2(14,40)))
	draw_rect(bounds.grow(2),Kit.DARK)
	var under := WorldMap.roofed(pos.x,pos.z)
	var source := Rect2(corner,bounds.size/2).intersection(Rect2(0,0,WorldMap.SIZE,WorldMap.SIZE))
	draw_texture_rect_region(_cave_map if under else _map,Rect2(o+(source.position-corner)*2,source.size*2),source)
	var me := bounds.get_center()
	for t: Thing in Game.things:
		if (t.ready_to_use or t is Waystone or t is Portal) and Combat.flat_dist(t.global_position,pos)<t.dot_range:
			_mark(me,pos,t.global_position,under,_kind(t),t.dot)
	for m in Game.mobs:
		if m.alive() and not m.dormant():
			var boss: bool = m.def.has("boss")
			_mark(me,pos,m.global_position,under,"boss" if boss else "mob",Kit.BAD if boss else MOB_DOT)
	for i in range(5,170,10):
		draw_rect(Rect2(o+Vector2(i,0),Vector2(2,5 if i%40==5 else 2)),Kit.DARK)
	draw_rect(Rect2(o+Vector2(76,0),Vector2(18,17)),Kit.DARK)
	_txt("N",o+Vector2(85,14),18,Kit.HOT,HORIZONTAL_ALIGNMENT_CENTER,null,0)
	var a := Game.player.facing
	for radius in [11,7]:
		var points := PackedVector2Array()
		for angle in [a,a+2.45,a-2.45]:
			points.append((me+Vector2(sin(angle),cos(angle))*radius).round())
		draw_colored_polygon(points,Kit.DARK if radius==11 else Color.WHITE)
	var region := WorldMap.region_at(pos.x,pos.z)
	var here: String = region.get("name","The Wilds")
	_txt(here,o+Vector2(85,194),19 if here.length() < 21 else 15,Kit.HOT,HORIZONTAL_ALIGNMENT_CENTER)

func _messages() -> void:
	var y := 249.0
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
		var lines := ["WASD move, Shift sprint, mouse look", "Z attack, X heavy, C roll, Space jump", "1 to 6 skills, F interact, Tab menu"]
		draw_style_box(_tray, Rect2(18, size.y - 118, 318, 84))
		for i in 3: _txt(lines[i], Vector2(30, size.y - 93 + i * 23), 20, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, null, 0)
