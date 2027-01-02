class_name WorshipPage extends VBoxContainer
## Leaning over a Worship Well: the eight gods on the left, and on the right the one you picked, what it does and a slot for your coins.
static var god := "aurelle"
static var said := ""
var menu: Menu
const GIFTS := [[1000, "10 silver"], [10000, "1 gold"], [100000, "10 gold"], [1000000, "1 platinum"]]

func _init(m: Menu) -> void:
	menu = m
	name = "WorshipPage"
	add_theme_constant_override("separation", 10)
	var whose := "Everything here is for the whole world, so it's for everyone in it." if not Net.guest() else "You're giving to %s's world, and everyone in it feels it." % Net.crew.get(1, {}).get("name", "the host")
	add_child(Kit.row([Kit.icon("worship", 48), Kit.grow(Kit.col([Kit.title("The Worship Well", 25, Kit.HOT), Kit.label(whose, 18, Kit.DIM, true)], -2)), Kit.coins(Game.p.coins)], 12))
	var cards := []
	for g in Worship.GODS: cards.append(_card(g))
	var list := Kit.scroll(Kit.col(cards, 5), "gods")
	list.custom_minimum_size.x = 400
	list.size_flags_horizontal = SIZE_FILL
	add_child(Kit.grow(Kit.row([list, Kit.grow(_detail())], 12), true))

func _card(g: String) -> Control:
	var d: Dictionary = Worship.GODS[g]
	var t := Worship.tier(g)
	var on := g == god
	var words := Kit.col([Kit.row([Kit.label(d.name, 21, Color(d.ink)), Kit.label(d.of, 16, Kit.DIM)], 7), Kit.label(Worship.at(g, t) if t else "Nothing yet", 17, Kit.JADE if t else Kit.DIM)], -3)
	var c := Tile.make(Kit.row([Kit.icon("god_" + g, 40), Kit.grow(words), Kit.label("Tier %d" % t, 19, Kit.HOT if t else Kit.DIM)], 9), menu.act(func():
		god = g
		said = ""
		Sfx.play("click")), on, Kit.BG3 if on else Kit.BG2, Color.TRANSPARENT, 5)
	c.name = "God_" + g
	return c

func _detail() -> Control:
	var d: Dictionary = Worship.GODS[god]
	var t := Worship.tier(god)
	var top := t >= Worship.TIERS
	var ink := Color(d.ink)
	var flag := TextureRect.new()
	flag.texture = load("res://assets/worship/%s_%d.png" % [god, maxi(1, Worship.grade(god))])
	flag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flag.custom_minimum_size = Vector2(100, 200)
	flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if t < Worship.STEP: flag.modulate = Color(0.35, 0.33, 0.4)
	var line := func(a: String, b: String, c: Color) -> Control: return Kit.row([Kit.label(a, 20, Kit.DIM), Kit.gap(), Kit.label(b, 20, c)])
	var marks := []
	for n in range(1, Worship.TIERS / Worship.STEP + 1): marks.append(Kit.label(str(n * Worship.STEP), 19, ink if t >= n * Worship.STEP else Kit.DIM))
	var facts := [Kit.title("%s, %s" % [d.name, d.of], 25, ink), Kit.label(d.desc, 19, Kit.INK, true),
		line.call("Now, tier %d" % t, Worship.at(god, t) if t else "Nothing yet", Kit.JADE if t else Kit.DIM)]
	if not top: facts.append(line.call("At tier %d" % (t + 1), Worship.at(god, t + 1), Kit.INK))
	facts.append(line.call("The most, at tier %d" % Worship.TIERS, Worship.at(god, Worship.TIERS), Kit.DIM))
	facts.append(Kit.row([Kit.label("Banners in every town", 20, Kit.DIM), Kit.gap()] + marks, 12))
	var kids := [Kit.row([flag, Kit.grow(Kit.col(facts, 7))], 16)]
	if top: kids.append(Kit.label("%s has all the coins a god could want, and is a little embarrassed about it." % d.name, 20, Kit.HOT, true))
	else:
		var need := Worship.cost(t + 1)
		var have := Worship.fund(god)
		kids.append(Kit.meter(float(have) / need, ink.darkened(0.35), "%s to tier %d" % [Coins.text(need - have), t + 1]))
		var gifts := []
		for q in GIFTS: gifts.append(_gift(q[1], q[0], "Give_%d" % q[0]))
		gifts.append(_gift("Finish the tier", need - have, "GiveTier", true))
		kids.append(Kit.row([Kit.title("Give", 20, Kit.HOT)] + gifts, 7))
	if said: kids.append(Kit.label(said, 19, Kit.JADE, true))
	var names: Dictionary = Worship.now().get("donors", {})
	var order := names.keys()
	order.sort_custom(func(a, b): return names[a] > names[b])
	if order:
		kids.append(Kit.title("Most generous", 20, Kit.HOT))
		for k in order.slice(0, 5): kids.append(Kit.row([Kit.label(k, 19), Kit.gap(), Kit.coins(names[k], 18)]))
	return Kit.panel(Kit.scroll(Kit.col(kids, 11), "god" + god), Kit.frame(Kit.BG2, ink.darkened(0.3), 16, 14))

func _gift(text: String, n: int, called: String, best := false) -> Button:
	var fn := menu.act(_give.bind(n))
	var off: bool = Game.p.coins < n or n <= 0
	var b := Kit.primary(text, fn, off) if best else Kit.button(text, fn, off)
	b.name = called
	return b
func _give(n: int) -> void:
	var took := Worship.give(god, n)
	if not took: return Sfx.play("deny")
	said = "%s for %s" % [Coins.text(took), Worship.GODS[god].name]
	Sfx.play("coin")
	Sfx.play("splash", -6)
	var w := WorshipWell.nearest()
	if w: w.thank(took, god)
