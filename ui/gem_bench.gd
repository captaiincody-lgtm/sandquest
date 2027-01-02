class_name GemBench extends RefCounted
## The gem pages: cutting (Life), sockets (blacksmith and Equipment) and the synergy planner. The menu owns one of these.
const Art := preload("res://ui/gem_art.gd")
var menu: Menu
var raw := ""               ## the raw gem on the wheel
var last := {}              ## what was just cut, and how many
var plan := []              ## elements picked in the planner
var planning := false
var piece: Variant = null   ## the gear being worked on, as Hero.settings lists it
var hole := 0               ## which of its sockets is picked

func _init(m: Menu) -> void: menu = m

static func chip(e: String, px := 18, on := true) -> Control:
	var d: Dictionary = Gems.ELEMENTS[e]
	return Kit.row([Kit.icon("cut_" + d.gem, px + 6), Kit.label(d.name, px, Color(d.color) if on else Kit.DIM)], 4)
static func _wrap(kids: Array, gap := 8) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", gap)
	flow.add_theme_constant_override("v_separation", 4)
	for k in kids: flow.add_child(k)
	return flow

# ---------- Cutting ----------
func cutting() -> Control:
	var tabs := Kit.row([Kit.toggle("Cut gems", not planning, menu.act(func(): planning = false)), Kit.toggle("Synergies", planning, menu.act(func(): planning = true))], 6)
	return Kit.col([tabs, Kit.grow(_planner() if planning else _wheel(), true)], 9)

func _wheel() -> Control:
	var lv: int = Game.p.life.gemcutting.lv
	var q := Gems.best(lv)
	if raw == "" or not Hero.count(raw):
		var held := Gems.raw().filter(func(k): return Hero.count(k) > 0)
		if raw == "" or held: raw = held[0] if held else Gems.raw()[0]
	var cards := []
	for id in Gems.raw():
		var n := Hero.count(id)
		var e := Gems.element(id)
		var card := Tile.make(Kit.row([Kit.icon(id, 30), Kit.grow(Kit.col([Kit.label(Items.ALL[id].name, 19), Kit.label(Gems.ELEMENTS[e].name, 16, Gems.ink(e))], -3)), Kit.label("×%d" % n, 21, Kit.HOT if n else Kit.DIM)], 7), menu.act(func():
			raw = id
			last = {}
			Sfx.play("click")), id == raw, Kit.BG3 if id == raw else Kit.BG2, Color.TRANSPARENT, 4)
		card.name = "Raw_" + id
		if not n: card.modulate.a = 0.6
		cards.append(card)
	var shelf := Kit.scroll(Kit.col(cards, 4), "raws")
	shelf.custom_minimum_size.x = 226
	shelf.size_flags_horizontal = Control.SIZE_FILL
	var e := Gems.element(raw)
	var cut := {"id": "cut_" + raw, "plus": q}
	var n := Hero.count(raw)
	var stage := Art.new("Wheel", [raw, "cut_" + raw], last.get("id") == cut.id)
	var next := "Next quality: %s at Gemcutting %d" % [Gems.QUALITY[q + 1], Gems.level_for(q + 1)] if q < Gems.QUALITY.size() - 1 else "The best quality"
	var line := func(a: String, b: String, c: Color) -> Control: return Kit.row([Kit.label(a, 20, Kit.DIM), Kit.gap(), Kit.label(b, 20, c)])
	var do := func(times: int) -> Callable: return menu.act(func():
		var made := 0
		for i in times: if Hero.cut_gem(raw): made += 1
		if made: last = {"id": "cut_" + raw, "plus": Gems.best(lv), "n": made}
		Sfx.play("rare" if made else "deny"))
	var one := Kit.primary("Cut", do.call(1), n < 1)
	one.name = "CutGem"
	var body := [
		Kit.row([Kit.title(Items.title(cut), 24, Gems.ink(e)), Kit.gap(), Kit.label("+%d XP" % Gems.exp_for(raw, lv), 19, Kit.JADE)]), stage,
		line.call("In a weapon", Gems.line(cut, true), Gems.ink(e)), line.call("In armor", Gems.line(cut, false), Gems.ink(e)),
		Kit.label("%s. %s" % [Gems.ELEMENTS[e].ail, Gems.ELEMENTS[e].does], 19, Kit.INK, true), Kit.label(next, 19, Kit.HOT),
		Kit.row([Kit.label("Cut %d %s" % [last.n, Items.title(last)], 20, Kit.JADE) if last else Kit.label("%d raw" % n if n else "None yet. Monsters, bosses, ore veins and dig spots have them", 19, Kit.DIM, true), Kit.gap(), Kit.button("Cut all", do.call(n), n < 2), one], 9)]
	return Kit.row([shelf, Kit.grow(Kit.panel(Kit.scroll(Kit.col(body, 10))))], 12)

# ---------- Synergies ----------
func _planner() -> Control:
	var picks := []
	for e in Gems.order():
		var on := plan.has(e)
		var b := Tile.make(chip(e, 18, on or plan.size() < 3), menu.act(func():
			if on: plan.erase(e)
			elif plan.size() < 3: plan.append(e)
			Sfx.play("click")), on, Kit.BG3 if on else Kit.BG2, Color.TRANSPARENT, 5)
		b.name = "Plan_" + e
		picks.append(b)
	var body := [Kit.label("Put gems of two or three elements in one weapon and they combine. It goes off on heavy attacks, skills and the last hit of a combo.", 19, Kit.DIM, true), Kit.grid(picks, 5, 5)]
	var s := Synergies.of(plan)
	if s:
		var art := Art.new("Weave", s.elements.map(func(e): return "cut_" + Gems.ELEMENTS[e].gem), false, s.forms)
		var details := Kit.col([Kit.title(s.name, 24, Kit.HOT), Kit.label(Synergies.describe(s), 18, Kit.INK, true),
			Kit.label("Each strike deals %s damage and applies their ailments." % _join(s.elements.map(func(e): return Gems.ELEMENTS[e].name.to_lower())), 17, Kit.JADE, true)], 4)
		body.append(Kit.panel(Kit.row([art, Kit.grow(details)], 12), Kit.frame(Kit.BG3, Kit.HOT, 10, 8)))
	if plan.size() < 3:
		var rows := []
		for table in [Synergies.PAIRS, Synergies.TRIOS] if plan else [Synergies.PAIRS]:
			for k in table:
				var all := Synergies.elements_of(k)
				if not plan.all(func(e): return all.has(e)) or all.size() <= plan.size() or (plan.size() == 1 and all.size() == 3): continue
				var q := Synergies.of(all)
				var tile := Tile.make(Kit.row([Kit.row(all.map(func(e): return Kit.icon("cut_" + Gems.ELEMENTS[e].gem, 20)), 1), Kit.grow(Kit.label(q.name, 19)), Kit.label(" + ".join(q.forms), 17, Kit.DIM)], 7), menu.act(func():
					plan = all.duplicate()
					Sfx.play("click")), false, Kit.BG2, Color.TRANSPARENT, 4)
				rows.append(tile)
		body.append(Kit.label("%d combinations%s" % [rows.size(), " with these" if plan else ". Pick an element to narrow it down"], 19, Kit.HOT))
		body.append(Kit.grid(rows.map(func(r): return Kit.grow(r)), 2, 4))
	else: body.append(Kit.label("Click an element again to take it out.", 18, Kit.DIM))
	return Kit.panel(Kit.scroll(Kit.col(body, 9), "plans" + Synergies.key(plan)))
static func _join(words: Array) -> String: return words[0] if words.size() == 1 else ", ".join(words.slice(0, -1)) + " and " + words[-1]

# ---------- Sockets ----------
## A gem for each socket, small, to sit beside an item's name.
static func pips(it: Dictionary, px := 18) -> Control:
	return Kit.row(it.get("gems", []).map(func(g): return Kit.icon(g.id, px) if g else _hollow(px)), 2)
static func _hollow(px: int) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(px, px)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", Kit.box(Kit.DARK, Kit.LINE, 2, 0, 0))
	return p

func _where(q: Dictionary) -> String: return {"equip": Items.SLOTS.get(q.slot, ""), "spare": "On your back", "bag": "In bag"}[q.where]
func pick(q: Dictionary) -> void:
	piece = q
	hole = 0
## Runs one of Hero's gem calls and keeps hold of the piece, which may have moved to another stack.
func _change(fn: Callable) -> void:
	var now: Variant = fn.call()
	if now != null: piece.it = now

## The blacksmith's page: every weapon and piece of armor, with a socket to buy and gems to set.
func sockets() -> Control:
	var all := Hero.settings()
	if piece == null or not all.any(func(q): return is_same(q.it, piece.it)): piece = all[0] if all else null
	var list := []
	for q in all:
		var on: bool = piece != null and is_same(q.it, piece.it)
		list.append(menu.tipped(Tile.make(Kit.row([Kit.icon(q.it.id, 32), Kit.grow(Kit.col([menu._item_label(q.it, 19), Kit.row([Kit.label(_where(q), 16, Kit.DIM), pips(q.it, 16)], 6)], -2))], 8), menu.act(func():
			pick(q)
			Sfx.play("click")), on, Kit.BG3 if on else Kit.BG2, Color.TRANSPARENT, 4), q.it))
	var side := Kit.scroll(Kit.col(list, 4), "settings")
	side.custom_minimum_size.x = 290
	side.size_flags_horizontal = Control.SIZE_FILL
	if piece == null: return Kit.row([side, Kit.grow(Kit.panel(Kit.label("You have no weapon or armor to add sockets to.", 21, Kit.DIM)))], 12)
	var it: Dictionary = piece.it
	var n: int = it.get("gems", []).size()
	var buy := []
	if n < Gems.SOCKETS:
		var c := Gems.socket_cost(it.id, n)
		var why := Hero.socket_block(it)
		var b := Kit.primary("Add socket", menu.act(func():
			_change(func(): return Hero.add_socket(it))
			hole = n), why != "")
		b.name = "AddSocket"
		buy = [Kit.row([Kit.title("Socket %d of %d" % [n + 1, Gems.SOCKETS], 20), Kit.gap(), Kit.coins(c.coins, 20)]), Kit.row([menu._mats_wrapped(c.mats), Kit.gap(), Kit.label(why, 18, Kit.BAD), b], 9)]
		buy[1].get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else: buy = [Kit.label("All three sockets are open.", 20, Kit.JADE)]
	var top := Kit.row([Kit.icon(it.id, 52), Kit.grow(Kit.col([menu._item_label(it, 24), Kit.label(_where(piece), 18, Kit.DIM)], 0))], 12)
	return Kit.row([side, Kit.grow(Kit.col([Kit.panel(Kit.col([top] + buy, 9)), Kit.grow(Kit.panel(fitting(it)), true)], 10))], 12)

## The sockets of one piece, and the cut gems that could go in them.
func fitting(it: Dictionary) -> Control:
	var held: Array = it.get("gems", [])
	var weapon: bool = Items.ALL[it.id].has("weapon")
	if held.is_empty(): return Kit.label("No sockets yet. A blacksmith can add up to three.", 19, Kit.DIM, true)
	hole = clampi(hole, 0, held.size() - 1)
	var cells := []
	for i in held.size():
		var g: Dictionary = held[i]
		var inside := Kit.row([Art.new("Bezel", [g.id] if g else [], i == hole), Kit.grow(Kit.col([Kit.label(Items.title(g), 17, Gems.ink(Gems.element(g.id))), Kit.label(Gems.line(g, weapon), 15, Kit.DIM, true)] if g else [Kit.label("Empty", 18, Kit.DIM)], -3))], 6)
		var t := Tile.make(inside, menu.act(func():
			hole = i
			Sfx.play("click")), i == hole, Kit.BG3 if i == hole else Kit.BG2, Kit.LINE, 5)
		t.name = "Hole_%d" % i
		cells.append(Kit.grow(t))
	var body := [Kit.row(cells, 6)]
	if weapon:
		var s := Synergies.of(Gems.sum([it]).keys())
		body.append(Kit.label("Synergy: %s. %s" % [s.name, Synergies.describe(s)] if s else "Gems of two or three different elements in here would combine.", 18, Kit.HOT if s else Kit.DIM, true))
	if held[hole]: body.append(Kit.row([Kit.label("Taking a gem out never harms it.", 18, Kit.DIM), Kit.gap(), Kit.button("Take out", menu.act(func(): _change(func(): return Hero.pry(it, hole))))]))
	var tray := []
	var stones: Array = Game.p.bag.filter(func(b): return Gems.is_cut(b.id))
	stones.sort_custom(func(a, b): return a.plus > b.plus if a.plus != b.plus else Gems.order().find(Gems.element(a.id)) < Gems.order().find(Gems.element(b.id)))
	for b in stones:
		var gem := {"id": b.id, "plus": b.plus}
		var tile := Tile.make(Kit.row([Kit.icon(b.id, 26), Kit.grow(Kit.col([Kit.label(Items.title(b), 18, Gems.ink(Gems.element(b.id))), Kit.label(Gems.line(b, weapon), 15, Kit.DIM)], -3)), Kit.label("×%d" % b.n, 18, Kit.HOT)], 6), menu.act(func():
			_change(func(): return Hero.set_gem(it, hole, gem))
			for k in it.get("gems", []).size(): if not piece.it.gems[k]: hole = k; break), false, Kit.BG2, Color.TRANSPARENT, 4)
		tile.name = "Set_%s_%d" % [b.id, b.plus]
		tray.append(Kit.grow(tile))
	body.append(Kit.label("Click a gem to set it" if tray else "No cut gems. Cut raw ones under Life, Gemcutting.", 18, Kit.JADE if tray else Kit.DIM))
	if tray:
		var shelf := Kit.scroll(Kit.grid(tray, 2, 4), "gems")
		shelf.custom_minimum_size.y = 150 if menu.mode == "menu" else 100 # the Equipment page scrolls as a whole, so it needs a height of its own
		body.append(shelf)
	return Kit.col(body, 8)
