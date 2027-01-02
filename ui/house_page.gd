class_name HousePage extends VBoxContainer
## The house plans: what to build next, which wood to do it in, and what to put where. Everyone in the party can hand things in, and only
## the owner picks between what's already paid for.
static var tab := "part"
static var chosen := {"part": "part:foundation", "finish": "finish:floor:elm_log", "spot": ""}
static var place := "hall1"
var menu: Menu
const TABS := {"part": "Build", "finish": "Finishes", "spot": "Furnish"}

static func at(spot: String) -> void:
	if spot:
		tab = "spot"
		place = spot
		chosen.spot = ""
	elif tab == "part" and House.finished(chosen.part): for k in House.PARTS: if not House.built(k) and not House.waiting("part:" + k):
		chosen.part = "part:" + k
		break

func _init(m: Menu) -> void:
	menu = m
	name = "HousePage"
	add_theme_constant_override("separation", 10)
	var bar := []
	for t in TABS:
		var b := Kit.toggle(TABS[t], t == tab, _go.bind(t))
		b.name = "HouseTab_" + t
		bar.append(b)
	var whose := "Your house" if not Net.guest() else "%s's house" % Net.crew.get(1, {"name": "The host"}).name
	add_child(Kit.row([Kit.title(whose, 26, Kit.HOT)] + bar + [Kit.gap(), Kit.label("%d of %d parts built" % [House.now().parts.size(), House.PARTS.size()], 20, Kit.JADE), Kit.label("Carpentry %d" % Game.p.life.carpentry.lv, 20, Kit.DIM)], 10))
	add_child(Kit.grow(Kit.row([_list(), Kit.grow(_detail())], 14), true))

func _go(t: String) -> void:
	tab = t
	Sfx.play("click")
	menu.render()
func _pick(key: String) -> void:
	chosen[tab] = key
	Sfx.play("click")
	menu.render()

func _card(key: String, title: String, icon: Control, note := "", ink := Kit.DIM) -> Control:
	var on: bool = chosen[tab] == key
	var got: Dictionary = House.given(key)
	if note == "":
		var wait := House.waiting(key)
		if House.finished(key):
			note = "Built" if tab == "part" else "Yours"
			ink = Kit.JADE
		elif wait: note = wait
		elif got:
			note = "%d%% handed in" % roundi(_share(key) * 100)
			ink = Kit.HOT
		else: note = "Carpentry %d" % House.plan(key).level
	var c := Tile.make(Kit.row([icon, Kit.grow(Kit.col([Kit.label(title, 20), Kit.label(note, 16, ink, true)], -3))], 8), _pick.bind(key), on, Kit.BG3 if on else Kit.BG2, Color.TRANSPARENT, 6)
	c.name = "Project_" + key.replace(":", "_")
	return c
## How much of it has been handed in, coins counting as much as all the materials together.
func _share(key: String) -> float:
	var p := House.plan(key)
	var got: Dictionary = House.given(key)
	var sum := 0.0
	for id in p.mats: sum += float(got.get(id, 0)) / p.mats[id] / p.mats.size()
	return (sum + float(got.get("coins", 0)) / p.coins) / 2.0 if p.coins else sum

func _list() -> Control:
	var rows := []
	match tab:
		"part": for k in House.PARTS: rows.append(_card("part:" + k, House.PARTS[k].name, Kit.icon("house_part" if not House.built(k) else "house_done", 30)))
		"finish": for s in House.SURFACES:
			rows.append(Kit.label(House.SURFACES[s][0], 20, Kit.HOT))
			for w in House.WOODS: rows.append(_card("finish:%s:%s" % [s, w], House.WOODS[w].name, _swatch(Color(House.WOODS[w].ink)), "On show now" if House.wood(s) == w else "", Kit.JADE))
		"spot": for s in House.SPOTS:
			var what: String = House.now().spots.get(s, "")
			var open := House.built(House.SPOTS[s][3])
			var t := Tile.make(Kit.col([Kit.label(House.spot_name(s), 19, Kit.INK if open else Kit.DIM), Kit.label(House.FURNISH[what].name if what else ("Empty" if open else "Not built yet"), 16, Kit.JADE if what else Kit.DIM)], -3), func():
				place = s
				chosen.spot = ""
				Sfx.play("click")
				menu.render(), s == place, Kit.BG3 if s == place else Kit.BG2, Color.TRANSPARENT, 6)
			t.name = "Place_" + s
			rows.append(t)
	var list := Kit.scroll(Kit.col(rows, 4), "house" + tab)
	list.custom_minimum_size.x = 300
	list.size_flags_horizontal = SIZE_FILL
	return list
func _swatch(c: Color) -> Control:
	var r := ColorRect.new()
	r.color = c
	r.custom_minimum_size = Vector2(30, 30)
	r.size_flags_vertical = SIZE_SHRINK_CENTER
	return r

func _detail() -> Control:
	var key: String = chosen[tab]
	if tab != "spot": return Kit.panel(Kit.scroll(Kit.col([Plan.new(key)] + _project(key), 10), "project"))
	# furnishing: what could go in this place
	var kind: String = House.SPOTS[place][4]
	var what: String = House.now().spots.get(place, "")
	var tiles := []
	for f in House.FURNISH: if House.FURNISH[f].kind == kind:
		var k := "spot:%s:%s" % [place, f]
		tiles.append(_card(k, House.FURNISH[f].name, Kit.icon("house_done" if what == f else "house_part", 26), "Here now" if what == f else ("Worktable" if House.FURNISH[f].has("skill") and not House.given(k) else ""), Kit.JADE if what == f else Kit.DIM))
	for t in tiles: t.custom_minimum_size.x = 232
	var out := [Plan.new("spot:" + place), Kit.row([Kit.title(House.spot_name(place), 23, Kit.HOT), Kit.gap(), Kit.button("Take it away", menu.act(func():
		House.clear(place)
		Sfx.play("pick")), what == "" or Net.guest())])]
	out.append(Kit.grid(tiles, 3, 5))
	if key and key.begins_with("spot:%s:" % place): out.append_array(_project(key))
	else: out.append(Kit.label("Pick something to build here." + (" Worktables teach you %d%% more." % roundi(House.BONUS * 100) if kind == "work" else ""), 19, Kit.DIM, true))
	return Kit.panel(Kit.scroll(Kit.col(out, 9), "furnish"))

func _project(key: String) -> Array:
	var p := House.plan(key)
	if p.is_empty(): return []
	var q := key.split(":")
	var out := [Kit.row([Kit.title(p.name, 24, Kit.HOT), Kit.gap(), Kit.label("Carpentry %d" % p.level, 19, Kit.JADE if Game.p.life.carpentry.lv >= p.level else Kit.BAD)]), Kit.label(p.desc, 19, Kit.INK, true)]
	if q[0] == "spot":
		var f: Dictionary = House.FURNISH[q[2]]
		if f.has("skill"): out.append(Kit.label("A worktable for %s. Crafting here earns %d%% more XP." % [Life.ALL[f.skill].name, roundi(House.BONUS * 100)], 19, Kit.JADE, true))
		if f.has("soon"): out.append(Kit.label("For %s, a craft that's still to come. It will work the day that arrives." % f.soon, 19, Kit.JADE, true))
	if House.finished(key):
		if q[0] == "finish" and House.wood(q[1]) != q[2]:
			out.append(Kit.row([Kit.label("Paid for. Switch to it whenever you like.", 19, Kit.JADE), Kit.gap(), _named(Kit.primary("Use this wood", menu.act(func():
				House.choose(q[1], q[2])
				Sfx.play("chop")), Net.guest()), "UseWood")]))
		else: out.append(Kit.label("Done.", 20, Kit.JADE))
		return out
	var wait := House.waiting(key)
	var low: bool = Game.p.life.carpentry.lv < p.level
	var got: Dictionary = House.given(key)
	var any := false
	for id in ["coins"] + p.mats.keys():
		var need: int = p.coins if id == "coins" else p.mats[id]
		if need == 0: continue
		var have: int = Game.p.coins if id == "coins" else Hero.count(id)
		var g: int = got.get(id, 0)
		if g < need and have > 0: any = true
		var bar := Kit.meter(float(g) / need, Color("#b98a3a") if id == "coins" else Color("#498557"), "%d / %d" % [g, need] if id != "coins" else "%d%%" % int(100.0 * g / need))
		bar.custom_minimum_size.x = 190
		bar.size_flags_horizontal = SIZE_SHRINK_END
		bar.size_flags_vertical = SIZE_SHRINK_CENTER
		var name_: Control = Kit.row([Kit.label("Coins", 20), Kit.coins(need, 18)], 8) if id == "coins" else Kit.label(Items.ALL[id].name, 20)
		var mine: Control = Kit.label("Done" if g >= need else ("You have %d" % have if id != "coins" else ""), 18, Kit.JADE if g >= need or have >= need - g else Kit.DIM)
		mine.custom_minimum_size.x = 120
		out.append(Kit.row([Kit.icon("coin_2" if id == "coins" else id, 28), Kit.grow(name_), mine, bar, Kit.button("Give", menu.act(_give.bind(key, id)), g >= need or have <= 0 or wait != "" or low)], 9))
	out.append(Kit.row([Kit.label(wait if wait else ("You need Carpentry %d to work on this" % p.level if low else "Anyone in your party can chip in."), 19, Kit.BAD if wait or low else Kit.DIM), Kit.gap(), _named(Kit.primary("Give everything you can", menu.act(_give.bind(key, "")), not any or wait != "" or low), "GiveAll")]))
	return out
func _give(key: String, only: String) -> void:
	if House.contribute(key, only): Sfx.play("upgrade" if House.finished(key) else "chop")
	else: Sfx.play("deny")
static func _named(c: Control, n: String) -> Control:
	c.name = n
	return c

## The house from above. Built parts are filled in, and the one you're looking at is outlined.
class Plan extends Control:
	var key: String
	func _init(k: String) -> void:
		key = k
		custom_minimum_size = Vector2(0, 186)
		mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var z := 4.4
		var mid := Vector2(size.x / 2, 94)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#22406a"))
		for i in int(size.x / 15): draw_line(Vector2(i * 15, 0), Vector2(i * 15, size.y), Color(1, 1, 1, 0.06))
		for i in int(size.y / 15): draw_line(Vector2(0, i * 15), Vector2(size.x, i * 15), Color(1, 1, 1, 0.06))
		var rooms := {"garden": Rect2(-25, -20, 50, 38), "foundation": Home.HALL, "kitchen": Home.WEST, "workshop": Home.EAST, "chambers": Home.BACK, "porch": Rect2(-6.5, 7, 13, 5)}
		var part := key.get_slice(":", 1) if key.begins_with("part:") else ""
		if part in ["floor", "frame", "walls", "roof", "doors", "hearth"]: part = "foundation"
		var selected := House.SPOTS[key.get_slice(":", 1)][3] as String if key.begins_with("spot:") else part
		var floor_name: String = {"cellar":"Basement", "library":"Floor 2", "banquet":"Floor 3", "stars":"Floor 4"}.get(selected, "Ground floor")
		var estate := House.built("court") or selected in ["court","library","banquet","stars"]
		if estate:
			z=3.6
			mid.y=113
			rooms = {"garden":Rect2(-25,-30,50,48), "foundation":Rect2(-19,-2,38,9), "kitchen":Rect2(-19,-27,12,25), "workshop":Rect2(7,-7.6,12,5.6), "chambers":Rect2(-7,-27,15,5), "court":Rect2(-7,-22,14,20)}
			draw_rect(Rect2(Vector2(-7,-22)*z+mid,Vector2(14,20)*z),Color("#477961"))
		if selected == "cellar": rooms = {"cellar":Rect2(-8.5,-5.5,17,11)}
		for k in rooms:
			var r: Rect2 = Rect2(rooms[k].position * z + mid, rooms[k].size * z)
			var up: bool = House.built(k)
			if k != "garden": draw_rect(r, Color(1, 1, 1, 0.3 if up else 0.05))
			elif up: draw_rect(r, Color(0.5, 1, 0.5, 0.14))
			draw_rect(r, Kit.HOT if k == part else Color(1, 1, 1, 0.9 if up else 0.35), false, 3 if k == part else 2)
		if selected != "cellar": draw_circle(Home.PEAK * z + mid, 21, Color(1, 1, 1, 0.3 if House.built("tower") else 0.05))
		if selected != "cellar": draw_arc(Home.PEAK * z + mid, 21, 0, TAU, 24, Kit.HOT if part == "tower" else Color(1, 1, 1, 0.9 if House.built("tower") else 0.35), 3 if part == "tower" else 2)
		for s in House.SPOTS:
			if not House.built(House.SPOTS[s][3]) and not key.begins_with("spot:"): continue
			var pos := House.spot_position(s)
			if (pos.y != 0.5 or floor_name != "Ground floor") and House.SPOTS[s][3] != selected: continue
			var at := Vector2(pos.x,pos.z)*z+mid
			var here: bool = key == "spot:" + s
			draw_rect(Rect2(at - Vector2(5, 4), Vector2(10, 8)), Kit.HOT if here else (Kit.JADE if House.now().spots.has(s) else Color(1, 1, 1, 0.35)), here or House.now().spots.has(s))
		draw_string(Kit.body(), Vector2(12, 20), floor_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.6))
