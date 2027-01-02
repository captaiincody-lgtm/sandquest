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
var _map: Texture2D
var _combat := preload("res://ui/combat_hud.gd").new()
var _party := preload("res://ui/party_hud.gd").new()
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
	Game.wove.connect(func(s):
		_wove = s
		_wove_at = Game.time)
	Game.player_hurt.connect(func(): _ouch = 1.0)
	Game.player_died.connect(func(xp, coins): Game.banner.emit("You fell", "Lost %d EXP%s" % [xp, " and " + Coins.text(coins) if coins else ""], Kit.BAD))
	Game.text_popped.connect(func(at, s, c, k): if _texts.size() < 80: _texts.append({"at": at + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.2, 0.2)), "s": s, "c": c, "k": k, "t": 0.0}))

func _say(id: String, n: int) -> void:
	for f in _feed: if f.id == id: f.n += n; f.t = 0.0; return
	_feed.append({"id": id, "n": n, "t": 0.0})
	if _feed.size() > 6: _feed.pop_front()

func start() -> void:
	_wove = {}
	_wove_at = -9.0
	_texts.clear()
	_feed.clear()
	_banner = {}
	_toast = {}
	_region = "?"
	_veil = 0.0
	_party.rows.clear()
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
	_map = MapArt.of(WorldMap.id)

func _process(delta: float) -> void:
	visible = Game.playing
	if not visible: return
	if Net.crew or _party.rows: _party.update(delta, Net.crew, Net.allies)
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
	var r := WorldMap.region_at(Game.player.global_position.x, Game.player.global_position.z, Game.player.global_position.y)
	var id: String = r.get("id", "")
	if id != _region:
		_region = id
		if id and id != WorldMap.CAVE.get("id", "") and not Game.p.regions.has(id): # the cave announces itself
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
	_friends()
	_aiming()
	_vitals()
	_skill_bar()
	_weapons()
	_combat.supplies(self, Game.p.buffs, Game.time)
	_combat.grace(self, Game.p.blessings, Game.p.buffs.size())
	_combat.statuses(self, Game.player, Game.time, _party.rows.size())
	var busy: bool = (not _toast.is_empty() and _toast.t < 2.2) or Game.player.air < Player.LUNGS or Game.player.swimming or Game.player.target != null or Game.player.sneaking or Jobs.ready(Game.p)
	_combat.synergy(self, _wove, Game.time - _wove_at, busy)
	_minimap()
	_messages()

func _world_labels() -> void:
	var pp := Game.player.global_position
	for m in Game.mobs:
		if not m.alive(): continue
		var fight: bool = not m.state in ["idle", "walk"] or m.hp < m.def.hp
		if m.def.has("boss"):
			if m.fighting() and Combat.flat_dist(m.global_position, pp) < 45: _boss_bar(m)
			elif Combat.flat_dist(m.global_position, pp) < 62 and WorldMap.inside(m.global_position) == WorldMap.inside(pp): _herald(m)
			continue
		if m.dormant(): continue
		if WorldMap.inside(m.global_position) != WorldMap.inside(pp): continue
		if Combat.flat_dist(m.global_position, pp) > (30.0 if fight else 24.0): continue
		var s: Variant = screen(m.get_global_transform_interpolated().origin + Vector3.UP * (1.75 * m.def.size * m.grow * (0.62 if m.def.has("part") else 1.0) + m.air))
		if s == null: continue
		var d: int = m.def.level - Game.p.level
		if not m.def.has("part"): _txt("Lv%d %s" % [m.def.level, m.def.name], s, 19, Color("#ffd23d") if m.superior else (Kit.BAD if d > 1 else (Kit.DIM if d < -2 else Color.WHITE)), HORIZONTAL_ALIGNMENT_CENTER)
		if Game.player.sneaking and m.noticing > 0.02: # how close it is to spotting you
			var q := Rect2((s + Vector2(-20, -30)).round(), Vector2(40, 7))
			draw_rect(q.grow(2), Kit.DARK)
			draw_rect(Rect2(q.position, Vector2(roundf(40 * m.noticing), 7)), Color("#ffe08a").lerp(Color("#ff4a3c"), m.noticing))
			_txt("?", s + Vector2(0, -34), 22, Color("#ffe08a").lerp(Color("#ff4a3c"), m.noticing), HORIZONTAL_ALIGNMENT_CENTER)
		if fight:
			var wide := 104 if m.def.has("part") else 58 # a head of Xiangliu is worth a bigger bar
			var r := Rect2((s + Vector2(-wide / 2, 5)).round(), Vector2(wide, 7 if wide > 58 else 5))
			draw_rect(r.grow(2), Kit.DARK)
			draw_rect(r, Color("#5a3440"))
			draw_rect(Rect2(r.position, Vector2(roundf(wide * clampf(m.hp / m.def.hp, 0, 1)), r.size.y)), Color("#e5533f"))
			_combat.enemy(self, m, r.position + Vector2(29, 10))
			if m.def.has("layers"): # a pip for each layer that still has to come off
				for i in m.def.layers:
					var pip := Rect2(r.position + Vector2(29 - m.def.layers * 5 + i * 10, -32), Vector2(8, 8))
					draw_rect(pip.grow(1), Kit.DARK)
					draw_rect(pip, Color(m.def.color).lightened(0.2) if i < m.layers() else Kit.BG3)
	_asking = Rect2()
	for n in Game.things:
		if n is Portal and n.visible and Combat.flat_dist(n.global_position, pp) < 24:
			var s: Variant = screen(n.global_position + Vector3.UP * 6.9)
			if s != null: _txt(n.data.text, Vector2(s.x, maxf(s.y, 90)), 23, Color("#e2c4ff"), HORIZONTAL_ALIGNMENT_CENTER)
		if n is Keeper and Combat.flat_dist(n.global_position, pp) < 18:
			var s: Variant = screen(n.global_position + Vector3.UP * 3.15)
			if s != null:
				_txt(n.who.name, s, 21, Color("#ffd9a0"), HORIZONTAL_ALIGNMENT_CENTER)
				_txt(n.who.trade, s + Vector2(0, 16), 16, Kit.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		if n is Smith and Combat.flat_dist(n.global_position, pp) < 18:
			var s: Variant = screen(n.global_position + Vector3.UP * 2.45)
			if s != null:
				_txt(n.who.name, s, 21, Color("#ffd9a0"), HORIZONTAL_ALIGNMENT_CENTER)
				_txt("Blacksmith", s + Vector2(0, 16), 16, Kit.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	for t in _texts:
		var s: Variant = screen(t.at + Vector3.UP * t.t * 1.3)
		if s == null: continue
		var k: float = 0.7 + t.t * 8 if t.t < 0.08 else maxf(1.0, 1.34 - (t.t - 0.08) * 4.2)
		var fade := clampf((0.9 - t.t) * 4, 0, 1)
		var y := 0.0
		for line: String in t.s.split("\n"): # a line can start with its own color. Those come out a little smaller
			var own := line.begins_with("#") and line.length() > 7
			var px := int(27 * t.k * k * (0.8 if own else 1.0))
			_txt(line.substr(7) if own else line, s + Vector2(0, y), px, Color(Color(line.left(7)) if own else t.c, fade), HORIZONTAL_ALIGNMENT_CENTER)
			y += px * 0.82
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
		var n: Node3D = Game.player.target
		var s: Variant = screen(n.global_position + Vector3.UP * n.label_height())
		if s != null:
			var w := _f.get_string_size(n.label(), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 56
			s = Vector2(clampf(s.x, w / 2 + 8, size.x - w / 2 - 8), clampf(s.y, 40, size.y - 150))
			var r := Rect2((s - Vector2(w / 2, 17)).round(), Vector2(w, 32))
			_asking = r
			draw_rect(r, Kit.LINE)
			draw_rect(r.grow(-2), Kit.BG)
			draw_rect(Rect2(r.position + Vector2(7, 6), Vector2(20, 20)), Kit.HOT)
			_txt("F", r.position + Vector2(17, 22), 20, Kit.DARK, HORIZONTAL_ALIGNMENT_CENTER, null, 0)
			_txt(n.label(), r.position + Vector2(38, 23), 21, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, null, 0)

var _wove := {}
var _wove_at := -9.0

## Brackets round whatever you'd hit right now. In first person, also a crosshair and your hands.
func _aiming() -> void:
	var pl := Game.player
	if pl.dead > 0 or pl.swimming: return
	var m := pl.mark()
	if m:
		var at := m.get_global_transform_interpolated().origin
		var low: Variant = screen(at + Vector3.UP * m.air)
		var high: Variant = screen(at + Vector3.UP * (1.5 * m.girth() + m.air))
		if low != null and high != null:
			var tall: float = clampf(absf(low.y - high.y), 24, 420)
			var mid: Vector2 = ((low + high) / 2).round()
			var half := Vector2(tall * 0.42, tall * 0.55).round()
			for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				var c: Vector2 = mid + half * q
				for w in [[5.0, Kit.DARK], [3.0, Kit.HOT]]:
					draw_line(c, c - Vector2(11 * q.x, 0), w[1], w[0])
					draw_line(c, c - Vector2(0, 11 * q.y), w[1], w[0])
	var prey := pl.quarry()
	if prey:
		var s: Variant = screen(prey.get_global_transform_interpolated().origin + Vector3.UP * (2.15 * prey.girth() + prey.air))
		if s != null: _txt("Right click: Backstab", Vector2(s.x, clampf(s.y, 195, size.y - 160)), 22, Color("#d8b0ff"), HORIZONTAL_ALIGNMENT_CENTER)
	_tip()
	if not Game.first_person(): return
	_hands(pl)
	var o := (size / 2).round()
	for q in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(o + q * 5, o + q * 13, Kit.DARK, 5)
		draw_line(o + q * 6, o + q * 12, Kit.HOT if m else Kit.INK, 3)

## What you're holding, drawn big at the bottom of the view and swung when you attack.
func _hands(pl: Player) -> void:
	var a := pl.act
	if a.get("type") in ["roll", "gather"]: return
	var e: Dictionary = Game.p.equip
	var step := sin(Game.time * 9) * clampf(Vector2(pl.velocity.x, pl.velocity.z).length() / 6.0, 0, 1.3)
	var gun: bool = e.get("off") and Items.ALL[e.off.id].get("weapon", "") == "pistol"
	for slot in ["off", "main"]:
		if not e.get(slot): continue
		var right: bool = slot == "main"
		var k := 0.0
		if a and (a.type == "skill" or right != (a.type == "heavy" and gun)): k = sin(PI * clampf(a.t / a.dur, 0, 1))
		if pl.blocking and not right: k = 0.55
		var shoots: bool = Classes.WEAPONS.get(Items.ALL[e[slot].id].get("weapon", ""), {}).get("kind", "") == "ranged"
		var px := 250.0
		var side := 1.0 if right else -1.0
		var at := Vector2(size.x / 2 + side * (300 - k * (40 if shoots else 210)), size.y - 95 + step * 9 * side - k * (24 if shoots else 95))
		draw_set_transform(at, side * (-0.15 - k * (0.25 if shoots else 1.0)), Vector2(-1 if right else 1, 1)) # icons point up and to the right
		_icon(e[slot].id, Rect2(-px / 2, -px / 2, px, px))
	draw_set_transform(Vector2.ZERO)

## Each friend keeps one color for their name, dot and arrow.
static func friend_color(id: int) -> Color:
	var ids := Net.crew.keys()
	ids.sort()
	return [Color("#7fe0ff"), Color("#ffb3e1"), Color("#b9f27c"), Color("#ffc27a"), Color("#c9a6ff"), Color("#ff9a8a"), Color("#8affd6")][maxi(0, ids.find(id)) % 7]

## Names over friends' heads, and their health down the left.
func _friends() -> void:
	var used: Array[Rect2] = [] # names keep clear of each other, and of what F would do
	if _asking.has_area(): used.append(_asking)
	var y := 162.0
	for id in _party.rows:
		var a: Ally = Net.allies.get(id)
		var row: Dictionary = _party.rows[id]
		var c := friend_color(id)
		if _party.rows.size() > 3: _party.slim(self, row, Vector2(12,y), c)
		else: _party.panel(self, row, Vector2(12,y), c)
		y += _party.step(_party.rows.size())
		if not a or not a.here or WorldMap.inside(a.global_position) != WorldMap.inside(Game.player.global_position): continue
		var s: Variant = screen(a.get_global_transform_interpolated().origin + Vector3.UP * 2.05)
		if s != null: _party.plate(self, row, s, c, used)

var _asking := Rect2() ## where the F prompt is right now
## A boss that hasn't noticed you: its name and level, large, so you know what you're walking up to.
func _herald(m: Mob) -> void:
	var s: Variant = screen(m.get_global_transform_interpolated().origin + Vector3.UP * (1.45 * m.def.size * m.grow + 0.8 + m.air))
	if s == null: return
	var d: int = m.def.level - Game.p.level
	_txt(m.def.name, s, 26, Color("#ffcf9a"), HORIZONTAL_ALIGNMENT_CENTER)
	_txt("Level %d" % m.def.level, s + Vector2(0, 20), 21, Kit.BAD if d > 1 else (Kit.DIM if d < -2 else Color.WHITE), HORIZONTAL_ALIGNMENT_CENTER)

func _boss_bar(m: Mob) -> void:
	var r := Rect2((size.x - 520) / 2, 44, 520, 22)
	_txt("Lv. %d  %s" % [m.def.level, m.def.name], Vector2(size.x / 2, 36), 26, Color("#ffcf9a"), HORIZONTAL_ALIGNMENT_CENTER)
	_bar(r, float(m.hp) / m.def.hp, Color("#c23b32"), "")
	_combat.enemy(self, m, r.position + Vector2(260, 6 + r.size.y), true)
	if m.def.has("heads"): # one pip a head, in the order they sit round the ring
		for i in m.def.heads:
			var h: Array = Game.mobs.filter(func(q): return q.alive() and q.zone.get("head", -1) == i)
			var pip := Rect2(r.position + Vector2(260 - m.def.heads * 15 + i * 30, r.size.y + 6), Vector2(26, 9))
			draw_rect(pip.grow(2), Kit.DARK)
			draw_rect(pip, Kit.BG3)
			if h: draw_rect(Rect2(pip.position, Vector2(roundf(26 * clampf(h[0].hp / h[0].def.hp, 0, 1)), 9)), Color("#4fd0a0"))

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
	var shared := Hero.auras().keys() if Net.crew else []
	for i in shared.size(): # party skills at work on you
		draw_rect(Rect2(366, 12 + i * 20, 20, 19), Kit.DARK)
		_icon(shared[i], Rect2(367, 12 + i * 20, 18, 18))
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
	_hotbars(x-76,y-9)
	for i in Hero.KEYS:
		var r := Rect2(x+i*60,y,54,54)
		var id := Hero.bound(i+Hero.KEYS*p.bar)
		if id:
			_frame(r)
			var rank: int = p.get("skills",{}).get(id,1)
			var s := Classes.face(id,rank)
			var enough: bool = p.res >= s.cost
			var left: float = Game.player.cooldowns.get(id,-1.0)-Game.time
			_icon(Classes.picture(id,rank),r.grow(-7),Color.WHITE if enough else Kit.LINE)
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
		var wait := Game.player.sipped + Player.SIP - Game.time
		if wait > 0:
			var h := ceilf(44 * clampf(wait / Player.SIP, 0, 1))
			draw_rect(Rect2(r.position + Vector2(5, 49 - h), Vector2(44, h)), Color(Kit.DARK, .82))
			draw_rect(Rect2(r.position + Vector2(5, 49 - h), Vector2(44, 2)), Kit.JADE)
		_keycap(r.position,"R" if j == 0 else "T")
		_txt(str(count),r.position+Vector2(50,50),20,Kit.INK if count else Kit.DIM,HORIZONTAL_ALIGNMENT_RIGHT)

## Which row of skills the number keys use, and the key that changes it.
var _bar_was := 0
var _barred := -9.0
func _hotbars(x: float, y: float) -> void:
	if Game.p.bar != _bar_was:
		_bar_was = Game.p.bar
		_barred = Game.time
	draw_style_box(_tray,Rect2(x,y,62,76))
	draw_rect(Rect2(x+11,y+7,40,22),Kit.DARK)
	draw_rect(Rect2(x+13,y+9,36,16),Kit.HOT)
	draw_rect(Rect2(x+13,y+23,36,2),Kit.BRASS)
	_txt("Alt",Vector2(x+31,y+23),18,Kit.DARK,HORIZONTAL_ALIGNMENT_CENTER,null,0)
	for i in Hero.BARS:
		var on: bool = i == Game.p.bar
		var r := Rect2(x+9,y+35+i*17,44,13)
		draw_rect(r,Kit.DARK)
		for k in Hero.KEYS: draw_rect(Rect2(r.position+Vector2(2+k*7,2),Vector2(5,9)),(Kit.HOT if on else Kit.DIM) if Hero.bound(k+i*Hero.KEYS) else Kit.BG3)
		if on: draw_rect(r.grow(1),Kit.JADE,false,2)
	var glow := clampf(1.0-(Game.time-_barred)*2.5,0,1)
	if glow > 0: draw_rect(Rect2(x+73,y+6,362,60),Color(Kit.JADE,glow),false,3)

## The arrow tip, bullet or bomb Z has ready, beside the middle of the view.
func _tip() -> void:
	var pl := Game.player
	var kind := pl.tip()
	if kind == "": return
	var glow := clampf(1.0-(Game.time-pl.tipped)*1.4,0,1)
	var ink := Gems.ink(kind) if Gems.ELEMENTS.has(kind) else Color({"cluster": "#ff9a3d", "napalm": "#ff5a1a", "bugs": "#b9f27c"}[kind])
	var r := Rect2((size/2).round()+Vector2(44,-20),Vector2(40,40))
	draw_rect(r,Color(Kit.DARK,.8))
	draw_rect(r.grow(-1),ink,false,2+int(glow*2))
	_icon(("bullet_" if Game.p.job == "gunslinger" else "bomb_" if Game.p.job == "bomber" else "tip_")+kind,r.grow(-4))
	_keycap(r.position-Vector2(5,5),"Z")
	if glow > 0: _txt(Gems.ELEMENTS[kind].name if Gems.ELEMENTS.has(kind) else {"cluster": "Cluster Bombs", "napalm": "Napalm", "bugs": "Bug Bombs"}[kind],r.position+Vector2(48,27),21,Color(ink,glow))

## Both weapons, next to the skill bar: the one in your hands, and the one X brings out.
var _swapped := 0.0
var _held := ""
func _weapons() -> void:
	var p := Game.p
	var e: Dictionary = p.equip
	var other: Variant = p.spare.get("main") if p.spare else null
	var now: String = e.main.id if e.get("main") else ""
	if now != _held:
		_held = now
		_swapped = Game.time
	var at := Vector2(roundf(size.x / 2) + 272, size.y - 87)
	_combo_pips(at)
	if e.get("off") and Items.ALL[e.off.id].has("weapon") and Items.ALL[e.off.id].weapon == "pistol": # both at once, one for each button
		draw_style_box(_tray, Rect2(at, Vector2(134, 76)))
		for i in 2:
			var it: Variant = e.get("main" if i == 0 else "off")
			var r := Rect2(at + Vector2(10 + i * 60, 9), Vector2(54, 54))
			_frame(r)
			if it: _icon(it.id, r.grow(-7))
			_txt("Left" if i == 0 else "Right", r.position + Vector2(27, 62), 15, Kit.HOT, HORIZONTAL_ALIGNMENT_CENTER)
		return
	draw_style_box(_tray, Rect2(at, Vector2(134, 76)))
	var r := Rect2(at + Vector2(10, 9), Vector2(58, 58))
	_frame(r)
	if now: _icon(now, r.grow(-6))
	var glow := clampf(1.0 - (Game.time - _swapped) * 2.0, 0, 1)
	if glow > 0: draw_rect(r.grow(-1), Color(Kit.HOT, glow), false, 3)
	var q := Rect2(at + Vector2(78, 21), Vector2(46, 46))
	draw_rect(q, Kit.BG)
	draw_rect(q, Kit.BG3, false, 2)
	if other: _icon(other.id, q.grow(-6), Color(1, 1, 1, 0.75))
	else: _txt("+", q.get_center() + Vector2(0, 8), 26, Kit.LINE, HORIZONTAL_ALIGNMENT_CENTER, null, 0)
	_keycap(q.position, "X")

## The combo so far, and a crossbow's bolts.
func _combo_pips(at: Vector2) -> void:
	var pl := Game.player
	var now := pl.combo_now()
	for i in now[1]:
		var r := Rect2(at + Vector2(10 + i * 17, -16), Vector2(14, 8))
		draw_rect(r, Kit.DARK)
		draw_rect(r.grow(-2), (Kit.HOT if i == now[1] - 1 else Kit.JADE) if i < now[0] else Kit.BG3)
	var bolts := pl.clip_size()
	if not bolts: return
	for i in bolts:
		var r := Rect2(at + Vector2(144 + i * 11, 26), Vector2(8, 34))
		draw_rect(r, Kit.DARK)
		draw_rect(r.grow(-2), Color("#ffe0a0") if i < pl.clip and pl.loading <= 0 else Kit.BG3)
	if pl.loading > 0:
		var k := 1.0 - pl.loading / pl.reload_time()
		draw_rect(Rect2(at + Vector2(144, 62), Vector2(bolts * 11 - 3, 6)), Kit.DARK)
		draw_rect(Rect2(at + Vector2(145, 63), Vector2((bolts * 11 - 5) * k, 4)), Kit.HOT)
		_txt("Reloading", at + Vector2(144, 20), 17, Kit.HOT)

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
	"shop": ["0111110","1010101","1111111","0100010","0111110"],
	"flask": ["0011100","0001000","0011100","0112110","0111110"],
	"well": ["0011100","0111110","1000001","1122211","1222221","0111110"],
	"stone": ["0001000","0011100","0112110","0011100","0001000","0111110"],
	"chest": ["0111110","1111111","2221222","1122211","1111111"],
	"dig": ["10001","01010","00100","01010","10001"],
	"lumberjacking": ["00100","01110","11111","00100","00100"],
	"mining": ["00100","01110","11211","01110"],
	"fishing": ["01101","12111","01101"],
	"foraging": ["01010","01110","00100","10101","01110"],
	"mob": ["010","111","010"],
	"portal": ["0111110","1100011","1011101","1010101","1011101","1100011"],
	"gate": ["1111111","1010101","1010101","1010101","1010101"],
	"lever": ["11000","01100","00110","11111","11111"],
	"camp": ["00100","01100","01110","11210","01110","11111"],
	"idol": ["01110","11111","12121","11111","01110"],
	"door": ["0011100","0111110","1122211","1122211","1122211"],
	"dungeon": ["0111110","1100011","1011101","1010101","1011001","1100011","0111110"],
	"boss": ["1001001","1111111","0111110","0111110"],
}
static var _pins := {}

static func pin(kind: String, color: Color) -> Texture2D:
	var key := kind + color.to_html()
	if _pins.has(key): return _pins[key]
	var rows: Array = PINS[kind]
	var img := Image.create(rows[0].length()+2,rows.size()+2,false,Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != "0": img.fill_rect(Rect2i(x,y,3,3),Kit.DARK)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != "0": img.set_pixel(x+1,y+1,color if rows[y][x]=="1" else Kit.DARK)
	_pins[key] = ImageTexture.create_from_image(img)
	return _pins[key]

func _kind(t: Thing) -> String:
	if t is GatherNode: return t.skill
	if t is Smith: return "smith"
	if t is Keeper: return "shop" if t.who.trade == "General Merchant" else "flask"
	if t is Waystone: return "stone"
	if t is WorshipWell: return "well"
	if t is DigSpot: return "dig"
	if t is Portal: return "portal" if t.visible else ""
	if t is DungeonDoor: return "dungeon" if t.kind == "dungeon" else "door"
	if t is Gadget: return t.pin
	if t is Worktable: return "smith" if t.skill else ""
	if t is SiteBoard: return "door"
	if t is Husk: return t.spec.skill if t.spec.skill != "digging" else "dig"
	return "chest"

const MAP_HALF := 42
const MAP_PIXELS := (2*MAP_HALF+1)*2
func _on_map(offset: Vector2, at: Vector3, under: bool) -> bool:
	return absf(offset.x) <= 80 and absf(offset.y) <= 80 and WorldMap.inside(at) == under

func _mark(center: Vector2, pos: Vector3, at: Vector3, under: bool, kind: String, color: Color) -> void:
	var offset := (Vector2(at.x,at.z).round()-Vector2(pos.x,pos.z).round())*2
	if not _on_map(offset, at, under): return
	var pin := pin(kind,color)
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
	var under := WorldMap.inside(pos)
	var source := Rect2(corner,bounds.size/2).intersection(Rect2(0,0,WorldMap.SIZE,WorldMap.SIZE))
	draw_texture_rect_region(_map,Rect2(o+(source.position-corner)*2,source.size*2),source)
	var me := bounds.get_center()
	for t: Thing in Game.things:
		if (t.ready_to_use or t is Waystone or t is Portal or (t is Gadget and t.brittle)) and _kind(t) and Combat.flat_dist(t.global_position,pos)<t.dot_range:
			_mark(me,pos,t.global_position,under,_kind(t),t.dot)
	for m in Game.mobs:
		if m.alive() and not m.dormant():
			var boss: bool = m.def.has("boss")
			_mark(me,pos,m.global_position,under,"boss" if boss else "mob",Kit.BAD if boss else MOB_DOT)
	for id in Net.allies:
		var f: Ally = Net.allies[id]
		if not f.here: continue
		var off := ((Vector2(f.global_position.x, f.global_position.z) - Vector2(pos.x, pos.z)) * 2).clamp(Vector2.ONE * -78, Vector2.ONE * 78).round() # held at the edge when they're far off
		draw_circle(me + off, 6, Kit.DARK)
		draw_circle(me + off, 4, friend_color(id))
	for i in range(5,170,10):
		var tick := 5 if i%40==5 else 2
		draw_rect(Rect2(o+Vector2(i,0),Vector2(2,tick)),Kit.DARK)
		draw_rect(Rect2(o+Vector2(i,170-tick),Vector2(2,tick)),Kit.DARK)
	draw_texture(MapArt.compass(),o-Vector2(14,13))
	_txt("N",o+Vector2(6,36),14,Kit.HOT,HORIZONTAL_ALIGNMENT_CENTER,null,3)
	var a := Game.player.facing
	for radius in [11,7]:
		var points := PackedVector2Array()
		for angle in [a,a+2.45,a-2.45]:
			points.append((me+Vector2(sin(angle),cos(angle))*radius).round())
		draw_colored_polygon(points,Kit.DARK if radius==11 else Color.WHITE)
	var region := WorldMap.region_at(pos.x,pos.z,pos.y)
	var here: String = region.get("name","The Wilds") if not Game.delve else _room(pos)
	_txt(here,o+Vector2(85,194),19 if here.length() < 21 else 15,Kit.HOT,HORIZONTAL_ALIGNMENT_CENTER)

func _room(at: Vector3) -> String:
	for q in Game.delve.info.ROOMS: if Vector2(at.x - q[1], at.z - q[2]).length() < q[3]: return q[0]
	return WorldMap.NAME

## What to do next, under the minimap: the goal, how long you've been in here and how many monsters are left.
func _errand() -> void:
	var d := Game.delve
	if d.info.KIND == "mine":
		_errand_end = 219.0
		return
	var course: bool = d.info.KIND == "course"
	var words := d.goal().split(" ")
	var lines := [""]
	for w in words:
		if _f.get_string_size(lines[-1] + w, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > 172: lines.append("")
		lines[-1] += w + " "
	var r := Rect2(size.x - 197, 228, 184, 34 + lines.size() * 18)
	draw_style_box(_tray, r)
	for i in lines.size(): _txt(lines[i].strip_edges(), r.position + Vector2(9, 21 + i * 18), 18, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, null, 0)
	var foot := r.position + Vector2(9, r.size.y - 8)
	_txt(Delve.clock_text(d.flags.done.time if d.did("done") else d.clock), foot, 17, Kit.HOT if d.clock <= d.info.PAR or d.did("done") else Kit.DIM, HORIZONTAL_ALIGNMENT_LEFT, null, 0)
	if course: _txt("%d of %d treasures" % [d.found.size(), d.info.CACHES], Vector2(r.end.x - 9, foot.y), 17, Kit.DIM, HORIZONTAL_ALIGNMENT_RIGHT, null, 0)
	elif not Net.guest(): _txt("%d monsters left" % d.left(), Vector2(r.end.x - 9, foot.y), 17, Kit.DIM, HORIZONTAL_ALIGNMENT_RIGHT, null, 0)
	_errand_end = r.end.y
var _errand_end := 0.0

func _messages() -> void:
	if Game.delve: _errand()
	var y := 249.0 if not Game.delve else _errand_end + 30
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
	if Game.p.played > 4 and Game.p.played < 26 and Game.p.level == 1: # say it once, plainly
		var at := Vector2(size.x / 2, size.y - 206) # clear of the controls box
		var line := "You carry two weapons. Left click punches, right click fires the pistol" if Game.p.cls == "pirate" and not Game.p.job else ("You carry two weapons. Press X to switch to your %s" % Items.ALL[Game.p.spare.main.id].name.to_lower() if Game.p.spare.get("main") else "")
		if line: _txt(line, at, 23, Color(Kit.HOT, clampf(26 - Game.p.played, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER)
	if Jobs.ready(Game.p) and not Game.menu_open:
		_txt("Class Advancement Quest: press J", Vector2(size.x / 2, size.y - 154), 21, Kit.HOT, HORIZONTAL_ALIGNMENT_CENTER)
	if Game.player.sneaking:
		_txt("Crawling", Vector2(size.x / 2, size.y - 100), 19, Kit.JADE, HORIZONTAL_ALIGNMENT_CENTER)
	if Game.player.swimming:
		_txt("Space up, C dive", Vector2(size.x / 2, size.y - 184), 20, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	if Game.p.played < 16:
		var lines := ["WASD move, Shift sprint, mouse look", "Left click attack, right click heavy or block", "M map", "Ctrl roll, C crawl, Space jump, F interact, Tab menu"]
		draw_style_box(_tray, Rect2(18, size.y - 178, 396, 84))
		for i in 3: _txt(lines[i], Vector2(30, size.y - 153 + i * 23), 20, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, null, 0)
