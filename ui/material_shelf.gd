class_name MaterialShelf extends HBoxContainer
## The Materials tab of the bag: everything that life skills gather, make or use, shelf by shelf (see Items.SHELVES). Nothing here takes a slot.
static var shelf := "" ## the one being looked at, or "" for all of them

func _init(m: Menu) -> void:
	name = "MaterialShelf"
	add_theme_constant_override("separation", 14)
	var held := {}
	for s in Items.SHELVES: held[s] = []
	for b in Game.p.bag: if Items.ALL[b.id].tab == "materials": held[Items.shelf(b.id)].append(b)
	if shelf and not held[shelf]: shelf = ""
	var picks := HFlowContainer.new()
	picks.add_theme_constant_override("h_separation", 6)
	picks.add_theme_constant_override("v_separation", 6)
	var shown := []
	for s in [""] + Items.SHELVES:
		var n: int = held[s].size() if s else held.values().reduce(func(t, q): return t + q.size(), 0)
		var b := Kit.toggle("%s  %d" % [s if s else "All", n], s == shelf, m.act(func():
			shelf = s
			Sfx.play("click")))
		b.disabled = s != "" and n == 0
		picks.add_child(b)
		if s and (shelf == "" or s == shelf): shown.append_array(held[s])
	if not shown.any(func(b): return b.id == m._inspected and b.plus == m._inspected_plus):
		m._inspected = shown[0].id if shown else "oak_log"
		m._inspected_plus = shown[0].plus if shown else 0
	var rows := []
	for s in Items.SHELVES:
		if not held[s] or (shelf and s != shelf): continue
		if not shelf: rows.append(Kit.title(s, 19, Kit.HOT))
		var mine: Array = held[s]
		mine.sort_custom(func(a, b): return [Items.ALL[a.id].value, a.id, a.plus] < [Items.ALL[b.id].value, b.id, b.plus])
		rows.append(Kit.grid(mine.map(_tile.bind(m)), 2, 6))
	if not rows: rows.append(Kit.label("Nothing gathered yet. Trees, ore, plants, fish and bones all go here.", 20, Kit.DIM, true))
	var list := Kit.scroll(Kit.col(rows, 7), "shelf" + shelf)
	list.custom_minimum_size.x = 560
	var left := Kit.col([picks, Kit.grow(list, true)], 10)
	left.size_flags_horizontal = SIZE_FILL
	add_child(left)
	add_child(Kit.grow(m._supply_details(m._inspected, m._inspected_plus)))

func _tile(b: Dictionary, m: Menu) -> Control:
	var words := Kit.label(Items.title(b), 18, Items.color(b.id) if not b.plus else Color("#ffe08a" if b.plus == 1 else "#ffb0f4"), true)
	var t := Tile.make(Kit.row([Kit.icon(b.id, 34), Kit.grow(words), Kit.label("×%d" % b.n, 20, Kit.HOT)], 8), m.act(m._inspect_supply.bind(b.id, b.plus)), b.id == m._inspected and b.plus == m._inspected_plus)
	t.name = "Supply_" + b.id + (str(b.plus) if b.plus else "")
	t.custom_minimum_size.x = 264
	return m.tipped(t, b)
