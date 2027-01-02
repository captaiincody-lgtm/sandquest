class_name DevotionPage extends VBoxContainer
## Devotion, in two places: leaning over a Worship Well, where you can give things, and under Life, where you can only activate blessings.
static var sort := ""
static var said := ""
var menu: Menu
var _clocks := {} ## blessing -> [label, its button]
const DROPS := [1, 10, 100]
const PURSES := [[10, "10 copper"], [100, "1 silver"], [1000, "10 silver"], [10000, "1 gold"], [100000, "10 gold"]]

func _init(m: Menu, at_well: bool) -> void:
	menu = m
	name = "DevotionPage"
	add_theme_constant_override("separation", 10)
	var s: Dictionary = Game.p.life.devotion
	var head := [Kit.icon("offering", 48), Kit.col([Kit.title("Devotion   Lv. %d" % s.lv, 25, Kit.HOT), Kit.label("%d XP to level %d" % [Life.need(s.lv) - s.exp, s.lv + 1], 19, Kit.JADE)], -2), Kit.gap()]
	if at_well: head.append(Kit.coins(Game.p.coins))
	add_child(Kit.row(head, 12))
	add_child(Kit.meter(float(s.exp) / Life.need(s.lv), Color("#498557"), "%d / %d XP" % [s.exp, Life.need(s.lv)]))
	if at_well:
		var give := Kit.panel(Kit.scroll(_offerings(), "offerings"), Kit.frame(Kit.BG, Kit.LINE, 12, 10))
		give.custom_minimum_size.x = 420
		add_child(Kit.grow(Kit.row([give, Kit.grow(_blessings())], 12), true))
	else: add_child(Kit.grow(_blessings(), true))

func _gave(xp: int, what: String) -> void:
	if xp < 1: return Sfx.play("deny")
	said = "%s. +%d XP" % [what, xp]
	Sfx.play("splash")
	var w := WorshipWell.nearest()
	if w: w.thank(xp)

# ---------- Giving ----------
func _offerings() -> Control:
	var rows := [Kit.title("Bones", 20, Kit.HOT)]
	var held := Devotion.held()
	var total: int = held.reduce(func(t, id): return t + Devotion.worth(id) * Hero.count(id), 0)
	var all := Kit.primary("Offer every bone   +%d XP" % total if total else "No bones to offer", menu.act(func(): _gave(Devotion.offer_all(), "Every bone you had")), total == 0)
	all.name = "OfferAll"
	rows.append(all)
	for id in Devotion.BONES:
		var n := Hero.count(id)
		var info := Kit.col([Kit.label(Items.ALL[id].name, 19, Items.color(id) if n else Kit.DIM), Kit.label("%d held, %d XP each" % [n, Devotion.worth(id)], 16, Kit.DIM)], -4)
		var line := [Kit.icon(id, 30), Kit.grow(info)]
		if n:
			for k in [1, 10]: if n > k or k == 1: line.append(_small(str(k), func(): _gave(Devotion.offer(id, k), "%d %s" % [k, Items.ALL[id].name]), "Offer_%s_%d" % [id, k]))
			if n > 1: line.append(_small("All", func(): _gave(Devotion.offer(id, n), "%d %s" % [n, Items.ALL[id].name]), "Offer_%s_all" % id))
		var c := menu.tipped(Kit.panel(Kit.row(line, 6), Kit.box(Kit.BG2 if n else Kit.BG, Color.TRANSPARENT, 0, 8, 2)), {"id": id})
		if not n: c.modulate.a = 0.55
		rows.append(c)
	rows.append(Kit.title("Coins", 20, Kit.HOT))
	rows.append(Kit.label("Every 10 copper is 1 XP.", 17, Kit.DIM, true))
	var purses := []
	for q in PURSES: purses.append(_small("%s\n+%d XP" % [q[1], q[0] / Devotion.COPPER], func(): _gave(Devotion.tithe(q[0]), q[1].capitalize()), "Tithe_%d" % q[0], Game.p.coins < q[0]))
	rows.append(Kit.grid(purses, 3, 6))
	if said: rows.insert(0, Kit.label(said, 18, Kit.JADE, true))
	return Kit.col(rows, 5)
func _small(text: String, fn: Callable, called: String, off := false) -> Button:
	var b := Kit.button(text, menu.act(fn), off)
	b.name = called
	b.add_theme_font_size_override("font_size", 17)
	return b

# ---------- Asking ----------
func _blessings() -> Control:
	var tabs := [_tab("", "All")]
	for s in Devotion.SORTS: tabs.append(_tab(s, s))
	var every := Kit.primary("Activate your last %d" % Devotion.MOST, menu.act(func(): if not Devotion.ask_again(): Sfx.play("deny")), Devotion.again().is_empty())
	every.name = "AskAgain"
	var on: int = Game.p.blessings.size()
	var cards := []
	for id in Devotion.BLESSINGS: if sort in ["", Devotion.BLESSINGS[id].sort]: cards.append(_card(id))
	var list := Kit.scroll(Kit.col(cards, 5), "blessings" + sort)
	return Kit.col([Kit.row(tabs + [Kit.gap(), every], 6), Kit.row([Kit.label("%d of %d active" % [on, Devotion.MOST], 20, Kit.HOT if on else Kit.DIM), Kit.grow(Kit.label("Each lasts 10 minutes, and can be activated again after 5. Most grow 10% stronger for every 10 levels past their own, up to 50%.", 17, Kit.DIM, true))], 12), Kit.grow(list, true)], 7)
func _tab(s: String, text: String) -> Button:
	var b := Kit.toggle(text, sort == s, menu.act(func():
		sort = s
		Sfx.play("click")))
	b.name = "Sort_" + text
	return b

func _card(id: String) -> Control:
	var b: Dictionary = Devotion.BLESSINGS[id]
	var can := Devotion.known(id)
	var icon := Kit.icon("bless_" + id, 40)
	var words := Kit.col([Kit.label(b.name, 20, Kit.HOT if Devotion.active(id) else Kit.INK), Kit.label(Devotion.describe(id), 17, Kit.DIM, true)], -3)
	var line := [icon, Kit.grow(words)]
	if can:
		var state := Kit.label("", 18)
		state.custom_minimum_size.x = 86
		state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var ask := Kit.button("Activate", menu.act(Devotion.ask.bind(id)), not Devotion.ready(id))
		ask.name = "Ask_" + id
		ask.custom_minimum_size.x = 104
		_clocks[id] = [state, ask]
		line.append(state)
		if Devotion.active(id):
			var end := Kit.button("End", menu.act(Devotion.drop.bind(id)))
			end.name = "End_" + id
			line.append(end)
		line.append(ask)
	else: line.append(Kit.label("Level %d" % b.level, 20, Kit.DIM))
	var c := Kit.panel(Kit.row(line, 10), Kit.box(Color("#33405a") if Devotion.active(id) else Kit.BG2 if can else Kit.BG, Kit.HOT if Devotion.active(id) else Color.TRANSPARENT, 2 if Devotion.active(id) else 0, 9, 4))
	c.name = "Blessing_" + id
	if not can: c.modulate.a = 0.6
	return c

## In a party the game goes on behind this page, so the clocks do too.
func _process(_delta: float) -> void:
	for id in _clocks:
		var on := Devotion.active(id)
		_clocks[id][0].text = Devotion.clock(Devotion.left(id)) if on else ""
		var wait := Devotion.wait(id)
		_clocks[id][1].text = "Activate" if wait <= 0 else Devotion.clock(wait)
		_clocks[id][1].disabled = wait > 0 or not Devotion.room(id)
func _ready() -> void: _process(0.0)
