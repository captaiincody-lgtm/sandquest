class_name DeedBook extends HBoxContainer
## The Achievements page: your title and nametag on the left, everything there is to do on the right.
static var group := "all"
var menu: Menu
func _init(m: Menu) -> void:
	menu = m
	name = "DeedBook"
	add_theme_constant_override("separation", 14)
	var p := Game.p
	var left := Kit.col([Kit.title("Your nametag", 21, Kit.HOT), Kit.panel(Nametag.new(me()), Kit.frame(Kit.DARK, Kit.BRASS, 6, 6)), Kit.label("This is what friends see over your head. Stickers can dress it up.", 18, Kit.DIM, true), Kit.title("Title", 21, Kit.HOT)], 7)
	var picks := []
	for t in [""] + Deeds.titles():
		var words := Deeds.words(t, p.cls, p.job) if t else "No title"
		var b := Kit.toggle(words, p.title == t, menu.act(func():
			Deeds.wear(t)
			Sfx.play("equip")))
		b.name = "Title_" + (t if t else "none")
		picks.append(b)
	left.add_child(Kit.grow(Kit.scroll(Kit.col(picks, 4), "titles"), true))
	left.custom_minimum_size.x = 330
	add_child(left)
	var got: int = Deeds.ALL.keys().filter(func(k): return Deeds.done(k)).size()
	var tabs := [Kit.toggle("All", group == "all", _show.bind("all"))]
	for g in Deeds.GROUPS: tabs.append(Kit.toggle(Deeds.GROUPS[g], group == g, _show.bind(g)))
	var rows := []
	var ids := Deeds.ALL.keys().filter(func(k): return group == "all" or Deeds.ALL[k].group == group)
	for done in [false, true]: for id in ids: if Deeds.done(id) == done: rows.append(_row(id, done))
	add_child(Kit.grow(Kit.col([Kit.row([Kit.title("Achievements", 24, Kit.HOT), Kit.gap(), Kit.label("%d / %d" % [got, Deeds.ALL.size()], 22, Kit.JADE)]), Kit.row(tabs, 4), Kit.grow(Kit.scroll(Kit.col(rows, 5), "deeds" + group), true)], 8)))

static func me() -> Dictionary: return {"name": Game.p.name if Game.p.name else Classes.ALL[Game.p.cls].name, "title": Deeds.mine(), "tag": Stickers.tag()}
func _show(g: String) -> void:
	group = g
	Sfx.play("click")
	menu.render()
func _row(id: String, done: bool) -> Control:
	var d: Dictionary = Deeds.ALL[id]
	var n := mini(Deeds.count(id), d.n)
	var prize := []
	if d.has("title"): prize.append(Kit.label("Title: " + d.title, 17, Kit.HOT))
	if d.has("sticker"): prize.append(Kit.row([StickerBook.picture(d.sticker, 22), Kit.label(Stickers.ALL[d.sticker].name, 17, Stickers.ink(d.sticker))], 4))
	if d.get("coins", 0): prize.append(Kit.coins(d.coins, 17))
	var words := Kit.col([Kit.row([Kit.label(d.name, 21, Kit.JADE if done else Kit.INK), Kit.label(d.desc, 18, Kit.DIM)], 10), Kit.row(prize, 14)], 0)
	var bar: Control = Kit.label("Done", 20, Kit.JADE)
	if not done:
		bar = Kit.meter(float(n) / d.n, Color("#498557"), "%s / %s" % [Stats.num(n), Stats.num(d.n)]) if d.of[0] != "coins" else Kit.meter(float(n) / d.n, Color("#498557"), "%d%%" % int(100.0 * n / d.n))
		bar.custom_minimum_size.x = 150
		bar.size_flags_horizontal = SIZE_SHRINK_END
		bar.size_flags_vertical = SIZE_SHRINK_CENTER
	return Kit.panel(Kit.row([Kit.grow(words), bar], 12), Kit.box(Kit.BG3 if done else Kit.BG2, Color.TRANSPARENT, 0, 11, 5))
