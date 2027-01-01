class_name Company extends RefCounted
## The pages for another player: what you can do with them, a look at their gear, and the trade window.
var menu
var peer := 0
var _tab := "equipment"
var _by := 1             ## how many a click puts on the table
func _init(m) -> void: menu = m

func _gone() -> Control: return Kit.title("They've gone", 26, Kit.DIM)

func greet() -> Control:
	if not Net.crew.has(peer): return _gone()
	var who: Dictionary = Net.crew[peer]
	var doll := PaperDoll.hero(who, 230)
	doll.crop = Rect2(0.19, 0.24, 0.62, 0.62)
	var buttons := []
	var add := func(n: String, text: String, fn: Callable, hot := false):
		var b := Kit.primary(text, fn) if hot else Kit.button(text, fn)
		b.name = n
		b.custom_minimum_size = Vector2(250, 44)
		buttons.append(b)
	add.call("Follow", "Stop following" if Friends.following == peer else "Follow", func():
		Friends.follow(peer)
		menu.close())
	for what in ["trade", "five", "hug"]:
		var name_: String = "Trade" if what == "trade" else Friends.EMOTES[what].name
		var yes: bool = Friends.wants(peer) == what
		add.call(what, name_ + (": they're waiting" if yes else ("  (asked)" if Friends.waiting(peer) == what else "")), func():
			menu.close()
			Friends.ask(peer, what), yes)
	add.call("Profile", "View profile", func():
		Friends.look(peer)
		menu.mode = "profile"
		Sfx.play("click")
		menu.render())
	return Kit.row([Kit.col([doll, menu._middle(Kit.title(who.name, 26, Hud.friend_color(peer))), menu._middle(Kit.label("Level %d %s" % [who.level, Classes.title(who)], 20, Kit.DIM))], 2), Kit.grow(Kit.col(buttons, 8))], 22)

# ---------- Profile ----------
func profile() -> Control:
	if not Net.crew.has(peer): return _gone()
	var who: Dictionary = Net.crew[peer]
	var doll := PaperDoll.hero(who, 300)
	doll.crop = Rect2(0.17, 0.2, 0.66, 0.66)
	var side := Kit.col([doll, menu._middle(Kit.title(who.name, 28, Hud.friend_color(peer))), menu._middle(Kit.label("Level %d %s" % [who.level, Classes.title(who)], 21, Kit.DIM))], 2)
	var back := Kit.button("Back", func():
		menu.mode = "friend"
		menu.render())
	if not Friends.seen.has(peer): return Kit.col([Kit.grow(Kit.row([side, Kit.grow(Kit.title("Having a look...", 24, Kit.DIM))], 20), true), Kit.row([Kit.gap(), back])], 10)
	var q: Dictionary = Friends.seen[peer]
	var gear := []
	for s in Items.SLOTS:
		var it: Variant = q.gear.get(s)
		gear.append(menu.tipped(Kit.row([Kit.icon(it.id, 28), Kit.grow(Kit.col([Kit.label(Items.title(it), 18, Items.color(it.id)), Kit.label(Items.SLOTS[s], 15, Kit.DIM)], -5))], 7), it) if it else Kit.row([Kit.label("-", 20, Kit.DIM), Kit.label(Items.SLOTS[s], 17, Kit.DIM)], 20))
	var stats := []
	for k in Stats.ALL: if absf(q.stats.get(k, 0.0)) > 0.04: stats.append(Kit.row([Kit.label(Stats.ALL[k].name, 18, Kit.DIM), Kit.gap(), Kit.label(Stats.value(k, q.stats[k]), 19)]))
	for k in Life.ALL: if q.skills.get(k, 1) > 1: stats.append(Kit.row([Kit.label(Life.ALL[k].name, 18, Kit.DIM), Kit.gap(), Kit.label("Lv. %d" % q.skills[k], 19, Kit.JADE)]))
	stats.append(Kit.row([Kit.label("Dungeons cleared", 18, Kit.DIM), Kit.gap(), Kit.label(str(q.clears[0] + q.clears[1]), 19, Kit.HOT)]))
	var gear_side := Kit.scroll(Kit.col(gear, 5))
	gear_side.custom_minimum_size.x = 300
	return Kit.col([Kit.grow(Kit.row([side, Kit.panel(gear_side), Kit.grow(Kit.panel(Kit.grow(Kit.scroll(Kit.grow(Kit.col(stats, 4))), true)))], 14), true), Kit.row([Kit.gap(), back])], 10)

# ---------- Trade ----------
func _pile(title: String, side: Dictionary, mine: bool) -> Control:
	var tiles := []
	for q in side.items:
		var t := Tile.make(Kit.col([Kit.icon(q.id, 40), menu._middle(Kit.label(str(q.n) if q.n > 1 else " ", 17, Kit.HOT))], -6), func(): if mine: Friends.put(q, -_by if _by else -q.n), false, Kit.BG3, Items.color(q.id), 4)
		tiles.append(menu.tipped(t, q))
	var empty: bool = side.items.is_empty() and not side.coins
	var body: Control = menu._middle(Kit.label("Nothing yet", 20, Kit.DIM)) if empty else Kit.grid(tiles, 7, 5)
	var purse := Kit.row([Kit.coins(side.coins, 21)] if side.coins else [Kit.label("No coins", 19, Kit.DIM)])
	return Kit.grow(Kit.panel(Kit.col([Kit.row([Kit.title(title, 21, Kit.HOT), Kit.gap(), purse]), Kit.grow(Kit.scroll(body), true)], 6), Kit.frame(Kit.BG2, Kit.BRASS, 12, 9)), false)

func table() -> Control:
	var t: Dictionary = Friends.trade
	if not t: return _gone()
	var final: bool = t.stage == 2
	var you := _pile("You give", t.mine, true)
	var they := _pile("%s gives" % t.name, t.theirs, false)
	var piles := Kit.row([you, they], 12)
	piles.custom_minimum_size.y = 300 if final else 190
	var mark := func(on: bool, who: String) -> String: return "%s %s" % [who, "agreed" if on else "deciding"]
	var status := Kit.label("   ".join([mark.call(t.ok >= t.stage, "You:"), mark.call(t.their_ok >= t.stage, t.name + ":")]), 20, Kit.JADE if t.their_ok >= t.stage else Kit.DIM)
	var yes := Kit.primary("Confirm the trade" if final else "Accept", Friends.accept, t.ok >= t.stage)
	yes.name = "TradeYes"
	var no := Kit.button("Call it off", menu.close, Friends.locked())
	no.name = "TradeNo"
	var foot := Kit.row([status, Kit.gap(), no, yes], 10)
	var note := Kit.label(t.note if t.note else ("Last look. Once you both confirm, it's done" if final else "Click something to add it, and click it above to take it back"), 20, Kit.BAD if t.note else Kit.DIM)
	if final: return Kit.col([piles, note, Kit.grow(Control.new(), true), foot], 10)
	var tabs := Kit.row([], 5)
	for k in Items.TABS: tabs.add_child(Kit.toggle(Items.TABS[k], k == _tab, func():
		_tab = k
		menu.render()))
	tabs.add_child(Kit.gap())
	for n in [[1, "1"], [10, "10"], [0, "All"]]: tabs.add_child(Kit.toggle(" %s " % n[1], n[0] == _by, func():
		_by = n[0]
		menu.render()))
	var bag := []
	for b in Game.p.bag:
		if Items.ALL[b.id].tab != _tab: continue
		var out := t.mine.items.filter(func(q): return Hero.same(q, b)) as Array
		var left: int = b.n - (out[0].n if out else 0)
		if left <= 0: continue
		var tile := Tile.make(Kit.col([Kit.icon(b.id, 34), menu._middle(Kit.label(str(left) if left > 1 else " ", 16, Kit.DIM))], -6), func(): Friends.put(b, _by if _by else left), false, Kit.BG2, Items.color(b.id) if Items.ALL[b.id].rarity != "common" else Color.TRANSPARENT, 3)
		tile.name = "Put_" + b.id
		bag.append(menu.tipped(tile, b))
	var money := Kit.row([Kit.label("Coins", 19, Kit.DIM)], 5)
	for q in [[100, "+1 silver"], [10000, "+1 gold"], [1000000, "+1 platinum"]]: if Game.p.coins >= q[0]: money.add_child(Kit.button(q[1], func(): Friends.put_coins(t.mine.coins + q[0])))
	money.add_child(Kit.button("All", func(): Friends.put_coins(Game.p.coins)))
	money.add_child(Kit.button("None", func(): Friends.put_coins(0)))
	money.add_child(Kit.gap())
	money.add_child(Kit.label("You have", 19, Kit.DIM))
	money.add_child(Kit.coins(Game.p.coins - t.mine.coins, 19))
	return Kit.col([piles, tabs, Kit.grow(Kit.scroll(Kit.grid(bag, 16, 5), "tradebag"), true), money, note, foot], 8)
