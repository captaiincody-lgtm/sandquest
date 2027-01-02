class_name GemPouch extends HBoxContainer
## The Gems tab of the bag: a row for each kind of gem, and in it a chip for the raw ones and for every quality you hold, best first.
var menu: Menu

func _init(m: Menu) -> void:
	menu = m
	name = "GemPouch"
	add_theme_constant_override("separation", 14)
	var held := {} ## element -> [[id, plus, how many], ...]
	for e in Gems.order(): held[e] = []
	for b in Game.p.bag: if Items.ALL[b.id].tab == "gems": held[Gems.element(b.id)].append([b.id, b.plus, b.n])
	var any := held.values().reduce(func(a, b): return a + b, []) as Array
	if not any.any(func(q): return q[0] == m._inspected and q[1] == m._inspected_plus):
		m._inspected = any[0][0] if any else "sapphire"
		m._inspected_plus = any[0][1] if any else 0
	var rows := []
	for e in held: rows.append(_row(e, held[e]))
	var list := Kit.scroll(Kit.col(rows, 5), "gempouch")
	list.custom_minimum_size.x = 570
	list.size_flags_horizontal = SIZE_FILL
	add_child(list)
	add_child(Kit.grow(m._supply_details(m._inspected, m._inspected_plus)))

func _row(e: String, mine: Array) -> Control:
	var d: Dictionary = Gems.ELEMENTS[e]
	var total: int = mine.reduce(func(t, q): return t + q[2], 0)
	var who := Kit.row([Kit.icon(d.gem, 36), Kit.col([Kit.label(Items.ALL[d.gem].name, 20, Gems.ink(e) if total else Kit.DIM), Kit.label("%s, %d in all" % [d.name, total] if total else d.name, 16, Kit.DIM)], -4)], 8)
	who.custom_minimum_size.x = 176
	mine.sort_custom(func(a, b): return (100 if not Gems.is_cut(a[0]) else a[1]) > (100 if not Gems.is_cut(b[0]) else b[1]))
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 5)
	chips.add_theme_constant_override("v_separation", 4)
	chips.size_flags_vertical = SIZE_SHRINK_CENTER
	for q in mine: chips.add_child(_chip(q[0], q[1], q[2], e))
	if not mine: chips.add_child(Kit.label("None yet", 18, Kit.DIM))
	var p := Kit.panel(Kit.row([who, Kit.grow(chips)], 10), Kit.box(Kit.BG2 if total else Kit.BG, Color.TRANSPARENT, 0, 9, 5))
	p.name = "Gems_" + e
	return p

func _chip(id: String, plus: int, n: int, e: String) -> Control:
	var on := menu._inspected == id and menu._inspected_plus == plus
	var cut := Gems.is_cut(id)
	var t := Tile.make(Kit.row([Kit.icon(id, 22), Kit.label(Gems.QUALITY[plus] if cut else "Raw", 18, Gems.ink(e) if cut else Kit.INK), Kit.label("×%d" % n, 18, Kit.HOT)], 5), menu.act(menu._inspect_supply.bind(id, plus)), on, Kit.BG3 if on else Kit.BG, Color.TRANSPARENT, 4)
	t.name = "Supply_" + id + (str(plus) if plus else "")
	return menu.tipped(t, {"id": id, "plus": plus})
