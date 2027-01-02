class_name DungeonQueue extends RefCounted
## The pages around a run: the portal's window with its five tiers, the full list of drops, a course's start, and what the last chest held.
var menu
var dungeon := "warren"
var tier := 1
var drops := false        ## showing the list of drops
var haul := {}            ## what the chest held: see Delve.claim
func _init(m) -> void: menu = m

func ask(id: String) -> void:
	dungeon = id
	drops = false
	if WorldMap.kind(id) != "dungeon": return
	# start on the hardest tier meant for your level
	tier = 1
	for i in Spoils.TIERS: if Game.p.level >= Spoils.level(id, i + 1): tier = i + 1
static func numeral(t: int) -> String: return Spoils.NUMERALS[t - 1]
func _pick(t: int) -> void:
	tier = t
	Sfx.play("click")
	menu.render()
func go(t := tier) -> void:
	menu.close()
	var d := WorldMap.info(dungeon)
	Game.travel.emit("%s:%d" % [dungeon, t] if d.KIND == "dungeon" else dungeon, d.START, d.FACE)

func page() -> Control:
	if WorldMap.kind(dungeon) == "course": return _course()
	return _drops() if drops else _tiers()

static func _cell(text: String, wide: int, c := Kit.INK, px := 20) -> Label:
	var l := Kit.label(text, px, c)
	l.custom_minimum_size.x = wide
	return l
const COLUMNS := [["Tier", 92], ["Made for", 112], ["Coins", 92], ["EXP", 92], ["Rare finds", 120], ["Weapons", 118], ["Chest coins", 130], ["Best time", 90]]

func _tiers() -> Control:
	var d := WorldMap.info(dungeon)
	var mine: Dictionary = Game.p.delves.get(dungeon, {"clears": 0})
	var head := Kit.row(COLUMNS.map(func(q): return _cell(q[0], q[1], Kit.DIM, 18)), 4)
	var rows := [Kit.panel(head, Kit.box(Color.TRANSPARENT, Color.TRANSPARENT, 0, 10, 0))]
	for t in range(1, Spoils.TIERS + 1):
		var l := Spoils.level(dungeon, t)
		var gap: int = l - Game.p.level
		var mood := Kit.BAD if gap >= 3 else (Kit.HOT if gap >= 1 else Kit.GOOD)
		var plus := func(k: float) -> String: return "-" if k == 1.0 else "+%d%%" % roundi((k - 1) * 100)
		var best: Dictionary = mine.get("tiers", {}).get(t, {})
		var name_ := Kit.title(numeral(t), 25, Kit.HOT)
		name_.custom_minimum_size.x = COLUMNS[0][1]
		var line := Kit.row([name_, _cell("Level %d" % l, COLUMNS[1][1], mood), _cell(plus.call(Spoils.COINS[t - 1]), COLUMNS[2][1]), _cell(plus.call(Spoils.EXP[t - 1]), COLUMNS[3][1]), _cell(plus.call(Spoils.RARE[t - 1]), COLUMNS[4][1]),
			_cell("Arrive at +%d" % Spoils.plus(t) if t > 1 else "Plain", COLUMNS[5][1])], 4)
		var coins := Kit.coins(Spoils.coins(dungeon, t), 18)
		coins.custom_minimum_size.x = COLUMNS[6][1]
		line.add_child(coins)
		line.add_child(_cell(Delve.clock_text(best.best) if best else "-", COLUMNS[7][1], Kit.JADE if best else Kit.DIM))
		var tile := Tile.make(line, _pick.bind(t), t == tier, Kit.BG3 if t == tier else Kit.BG2, Color.TRANSPARENT, 6)
		tile.name = "Tier%d" % t
		rows.append(tile)
	var l := Spoils.level(dungeon, tier)
	var heading := Kit.row([Kit.grow(Kit.col([Kit.label(d.NAME, 38, Color(d.INK[2])), Kit.label("%s.  Recommended level %d for Tier %s, and you're level %d" % [d.SUB, l, numeral(tier), Game.p.level], 20, Kit.BAD if l > Game.p.level + 2 else Kit.DIM)], 0)),
		Kit.col([Kit.label("Cleared %d time%s" % [mine.clears, "" if mine.clears == 1 else "s"] if mine.clears else "Never cleared", 20, Kit.JADE), Kit.label("%d monsters, %d rooms" % [d.MOBS.size(), d.ROOMS.size()], 19, Kit.DIM)], 0)], 12)
	# a taste of what's in the chest
	var show := []
	for q in Spoils.table(dungeon, tier): show.append(_face(q, 38))
	var loot := Kit.panel(Kit.col([Kit.row([Kit.label("Might be in your chest at the end. Everyone rolls for their own", 19, Kit.DIM), Kit.gap(), _named(Kit.button("Drops and odds", func():
		drops = true
		Sfx.play("click")
		menu.render()), "Drops")]), Kit.grid(show, 18, 5)], 6), Kit.frame(Kit.BG2, Kit.LINE, 12, 8))
	var extra := Kit.label("Every clear also earns a %s. Another for finishing within %d minutes, and another for beating every monster." % [Items.ALL[d.BOX].name, d.PAR / 60], 19, Kit.DIM, true)
	var foot := Kit.row([Kit.label("The whole party goes together." if Net.on() else "Leaving early means starting over.", 19, Kit.DIM), Kit.gap(), Kit.button("Not now", menu.close), _named(Kit.primary("Enter Tier %s" % numeral(tier), go), "EnterDungeon")], 10)
	return Kit.col([heading, Kit.col(rows, 4), loot, extra, Kit.grow(Control.new(), true), foot], 9)
static func _named(c: Control, n: String) -> Control:
	c.name = n
	return c

## A small picture of one thing the chest can hold.
func _face(q: Dictionary, px: int) -> Control:
	if q.kind == "sticker": return _hint(StickerBook.picture(q.id, px), "%s sticker. %s" % [Stickers.ALL[q.id].name, Stickers.ALL[q.id].does])
	if q.kind == "elixir": return _hint(Kit.icon("elixir_atk", px), "An elixir: a permanent stat, any one of them")
	return menu.tipped(Kit.icon(q.id, px), {"id": q.id, "plus": Spoils.plus(tier) if q.kind == "weapon" else 0})
static func _hint(c: Control, text: String) -> Control:
	c.tooltip_text = text
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	return c

# ---------- Drops ----------
const SECTIONS := [["weapon", "Weapons you can use"], ["armor", ""], ["treasure", "Treasures, worth a fortune"], ["elixir", "Permanent stats"], ["pet", "Companion"], ["sticker", "Foil stickers, only from this chest"]]
func _line(pic: Control, name_: String, rarity: String, note: String, rate: String) -> Control:
	return Kit.row([pic, Kit.grow(Kit.col([Kit.label(name_, 20, Color(Items.RARITY[rarity])), Kit.label(note, 17, Kit.DIM)] if note else [Kit.label(name_, 20, Color(Items.RARITY[rarity]))], -4)), _cell(rarity.capitalize(), 96, Color(Items.RARITY[rarity]), 18), _cell(rate, 76, Kit.HOT, 20)], 10)

func _drops() -> Control:
	var d := WorldMap.info(dungeon)
	var type := Outfits.type_of(Game.p)
	var rows := []
	var table := Spoils.table(dungeon, tier)
	rows.append(Kit.title("The last chest", 23, Kit.HOT))
	for s in SECTIONS:
		rows.append(Kit.heading(s[1] if s[1] else "%s: the %s set" % [Outfits.TYPES[type], Outfits.SETS[Spoils.outfit(dungeon, type)].name.trim_suffix("'s")]))
		for q in table: if q.kind == s[0]:
			var rate := Spoils.percent(q.rate)
			match q.kind:
				"sticker": rows.append(_line(_face(q, 36), Stickers.ALL[q.id].name, Stickers.ALL[q.id].rarity, Stickers.ALL[q.id].does, rate))
				"elixir": rows.append(_line(_face(q, 32), "An elixir, any of %d" % Treasure.elixirs().size(), "legendary", "Drink it and the stat is yours for good", rate))
				_: rows.append(_line(_face(q, 32), Items.title({"id": q.id, "plus": Spoils.plus(tier) if q.kind == "weapon" else 0}), Items.ALL[q.id].rarity, Stats.summary(Items.ALL[q.id].stats) if Items.ALL[q.id].has("stats") else Items.describe(q.id), rate))
		if s[0] == "armor": for b in Outfits.bonus_lines(Spoils.outfit(dungeon, type)): rows.append(Kit.label(b[1], 19, Kit.JADE))
	rows.append(Kit.heading("Every time"))
	var box: String = d.BOX
	rows.append(_line(Kit.icon(box, 32), Items.ALL[box].name, Items.ALL[box].rarity, "One to three: see the portal page", "Always"))
	rows.append(_line(Kit.icon("coin_2", 32), "Coins, two kinds of material and two potions", "common", "", "Always"))
	# what the monsters carry
	rows.append(Kit.title("The monsters", 23, Kit.HOT))
	var luck: float = Spoils.RARE[tier - 1]
	var kin := []
	for q in d.MOBS: if not q[1] in kin: kin.append(q[1])
	for id in kin:
		var m := Monsters.tiered(id, dungeon, tier)
		rows.append(Kit.heading("%s, level %d" % [m.name, m.level]))
		for q in m.drops: rows.append(_line(menu.tipped(Kit.icon(q.id, 28), {"id": q.id, "plus": 0}), Items.ALL[q.id].name, Items.ALL[q.id].rarity, "", Spoils.percent(minf(1, q.rate * luck))))
		for q in [[Outfits.fit(m.rare), Monsters.RARE_RATE], [Outfits.fit(m.superRare), Monsters.SUPER_RATE]]: rows.append(_line(menu.tipped(Kit.icon(q[0], 28), {"id": q[0], "plus": 0}), Items.ALL[q[0]].name, Items.ALL[q[0]].rarity, "", "%.2f%%" % (q[1] * luck * 100)))
	rows.append(Kit.heading("Any ordinary monster"))
	for q in Treasure.TABLE: rows.append(_line(Kit.icon(q[0], 28), Items.ALL[q[0]].name, Items.ALL[q[0]].rarity, "", "%.2f%%" % (Treasure.CHANCE * q[1] / Treasure.total() * luck * 100)))
	rows.append(_line(Kit.icon("elixir_hp", 28), "An elixir, any of them", "legendary", "", "%.2f%%" % (Treasure.ELIXIR * luck * 100)))
	# what other classes find
	rows.append(Kit.title("For other classes", 23, Kit.HOT))
	rows.append(Kit.label("You won't be given these. They're here so you know what your friends are after. Rare armor from monsters comes in every type too.", 19, Kit.DIM, true))
	for t in Outfits.TYPES:
		if t == type: continue
		var k := Spoils.outfit(dungeon, t)
		var who := Outfits.WEARS.keys().filter(func(c): return Outfits.WEARS[c] == t).map(func(c): return Classes.ALL[c].name.to_lower().replace("thief", "thieve") + "s")
		rows.append(Kit.heading("%s: the %s set, for %s" % [Outfits.TYPES[t], Outfits.SETS[k].name.trim_suffix("'s"), " and ".join(who)]))
		rows.append(Kit.row(Outfits.SLOTS.map(func(slot): return menu.tipped(Kit.icon(Outfits.id_of(k, slot), 40), {"id": Outfits.id_of(k, slot), "plus": 0})) + [Kit.label(", ".join(Outfits.bonus_lines(k).map(func(q): return q[1])), 18, Kit.DIM)], 8))
	rows.append(Kit.heading("Weapons"))
	var others := []
	for id in Spoils.weapons(dungeon): if not table.any(func(q): return q.id == id): others.append(menu.tipped(Kit.icon(id, 32), {"id": id, "plus": 0}))
	rows.append(Kit.grid(others, 20, 6))
	var pick := Kit.row([Kit.label("Tier", 20, Kit.DIM)], 5)
	for t in range(1, Spoils.TIERS + 1): pick.add_child(Kit.toggle(" %s " % numeral(t), t == tier, _pick.bind(t)))
	var back := _named(Kit.button("Back", func():
		drops = false
		menu.render()), "Back")
	return Kit.col([Kit.row([Kit.label(d.NAME, 32, Color(d.INK[2])), Kit.gap(), pick, back], 14), Kit.label("Each line is a separate roll, for you alone. Your Rare find stat adds to them.", 19, Kit.DIM), Kit.grow(Kit.scroll(Kit.col(rows, 6), "drops"), true)], 8)

# ---------- Courses ----------
func _course() -> Control:
	var d := WorldMap.info(dungeon)
	var s: Dictionary = Game.p.life.agility
	var mine: Dictionary = Game.p.delves.get(dungeon, {"clears": 0, "best": 0.0})
	var left := Kit.col([Kit.title(d.NAME, 33, Kit.HOT), Kit.label(d.SUB + ". No monsters, so any level will do", 20, Kit.DIM), Kit.label(d.BLURB, 21, Kit.INK, true)] + d.TIPS.map(func(t): return Kit.label("•  " + t, 20, Kit.JADE, true)), 10)
	var side := [Kit.row([Kit.icon("agility", 56), Kit.col([Kit.title("Agility", 24, Kit.HOT), Kit.label("Level %d" % s.lv, 21)], 0)], 12), Kit.meter(float(s.exp) / Life.need(s.lv), Color("#498557"), "%d / %d XP" % [s.exp, Life.need(s.lv)])]
	for q in [["Traps miss you", "%d%%" % roundi(Life.dodge(s.lv) * 100)], ["Treasure is worth", "+%d%%" % roundi((Life.haul(s.lv) - 1) * 100)], ["Something extra in each", "%d%%" % roundi(Life.extra(s.lv) * 100)], ["XP for finishing", "+%d" % Spoils.COURSES[dungeon].exp], ["XP per treasure found", "+%d" % Spoils.COURSES[dungeon].per_cache], ["Finished", "%d times" % mine.clears if mine.clears != 1 else "Once"], ["Best time", Delve.clock_text(mine.best) if mine.clears else "-"]]:
		side.append(Kit.row([Kit.label(q[0], 20, Kit.DIM), Kit.gap(), Kit.label(q[1], 20)]))
	var right := Kit.panel(Kit.col(side, 9), Kit.frame(Kit.BG2, Kit.BRASS, 16, 14))
	right.custom_minimum_size.x = 340
	var foot := Kit.row([Kit.label("Your party runs it together, and everyone finds their own treasure." if Net.on() else "Run it as often as you like. It starts fresh every time.", 19, Kit.DIM), Kit.gap(), Kit.button("Not now", menu.close), _named(Kit.primary("Start the run", go), "EnterDungeon")], 10)
	return Kit.col([Kit.grow(Kit.row([Kit.grow(left), right], 18), true), foot], 12)

# ---------- What you got ----------
func spoils() -> Control:
	var h := haul
	var d := WorldMap.info(h.dungeon)
	var course: bool = d.KIND == "course"
	var tiles := []
	for q in h.haul:
		var special: bool = q.kind in ["weapon", "armor", "treasure", "elixir", "pet", "sticker"]
		var rarity: String = Stickers.rarity(q)
		var ink := Color(Items.RARITY[rarity])
		var pic: Control = StickerBook.picture(q.sticker, 64) if q.has("sticker") else Kit.icon(q.id, 64 if special else 44)
		var name_: String = Stickers.ALL[q.sticker].name if q.has("sticker") else Items.title({"id": q.id, "plus": q.get("plus", 0)})
		var l := Kit.label(name_ + (" x%d" % q.n if q.n > 1 else ""), 19, ink, true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size.x = 150
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var kids := [pic, l]
		if special:
			var tag := Kit.label("New!" if q.get("first", false) else rarity.capitalize(), 17, Kit.JADE if q.get("first", false) else Kit.DIM)
			tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			kids.append(tag)
		var card := Kit.panel(Kit.col(kids, 2), Kit.frame(Kit.BG3 if special else Kit.BG2, ink if special else Kit.LINE, 10, 10))
		card.custom_minimum_size = Vector2(176, 138)
		tiles.append(menu.tipped(card, {"id": q.id, "plus": q.get("plus", 0)}) if q.has("id") else card)
	var head := Kit.row([Kit.grow(Kit.col([Kit.title("The vault is yours" if course else "Tier %s cleared" % numeral(h.tier), 34, Kit.HOT), Kit.label("%s in %s.  %s" % [d.NAME, Delve.clock_text(h.time), "  •  ".join(h.why)], 20, Kit.DIM, true)], 0)),
		Kit.col([Kit.coins(h.coins, 23), Kit.label("+%d %s" % [h.exp, "Agility XP" if course else "EXP"], 21, Kit.JADE)], 2)], 14)
	var lucky: bool = h.haul.any(func(q): return q.kind in ["weapon", "armor", "pet", "sticker", "elixir"])
	var word := Kit.label("" if course or lucky else "No rare finds this time. The odds are the same on your next run.", 20, Kit.DIM)
	var inside: bool = WorldMap.in_dungeon()
	var home := func():
		menu.close()
		if not WorldMap.in_dungeon(): return
		var way := WorldMap.door(WorldMap.id)
		Game.travel.emit(way.map, WorldMap.doorstep(WorldMap.id), way.turn)
	var foot := [Kit.label("It's all in your bag already." + (" Leaving takes the whole party with you." if Net.on() else ""), 19, Kit.DIM), Kit.gap()]
	if inside: foot.append(Kit.button("Stay a while", menu.close))
	foot.append(_named(Kit.button("Back to town" if inside else "Close", home), "Home"))
	foot.append(_named(Kit.button("Run it again", func():
		dungeon = h.dungeon
		go(h.tier)), "Again"))
	if not course and h.tier < Spoils.TIERS: foot.append(_named(Kit.primary("On to Tier %s" % numeral(h.tier + 1), func():
		dungeon = h.dungeon
		go(h.tier + 1)), "Next"))
	return Kit.col([head, Kit.grow(Kit.scroll(Kit.grid(tiles, 5, 10)), true), word, Kit.row(foot, 10)], 10)
