extends Node
## Writes every table in the living game document from the game's own data, one file per tab, to docs/guide/:
##   godot --headless -- --guide
## tools/guide/to_docx.py turns those into Word files the document can take in. See docs/guide/README.md.
var _out := PackedStringArray()

func line(s := "") -> void: _out.append(s)
func h(s: String) -> void:
	line()
	line("## " + s)
	line()
func sub(s: String) -> void:
	line()
	line("### " + s)
	line()
func para(s: String) -> void:
	line(s)
	line()
func list(rows: Array) -> void:
	for r in rows: line("- " + r)
	line()
func table(head: Array, rows: Array) -> void:
	if rows.is_empty(): return
	line("| " + " | ".join(head) + " |")
	line("|" + " --- |".repeat(head.size()))
	for r in rows: line("| " + " | ".join(r.map(func(c): return str(c).replace("|", "/").replace("\n", " "))) + " |")
	line()
func save(file: String) -> void:
	var f := FileAccess.open("res://docs/guide/%s.md" % file, FileAccess.WRITE)
	f.store_string("\n".join(_out).strip_edges() + "\n")
	_out = PackedStringArray()

func item(id: String) -> String: return Items.ALL[id].name if Items.ALL.has(id) else id
func mob(id: String) -> String: return Monsters.ALL[id].name
func money(n: int) -> String: return Coins.text(n)
func elem(e: String) -> String: return Gems.ELEMENTS[e].name if e else ""
func elems(a: Array) -> String: return ", ".join(a.map(elem))
func mats(m: Dictionary) -> String: return ", ".join(m.keys().map(func(k): return "%d %s" % [m[k], item(k)]))
func _commas(n: int) -> String:
	var s := str(n)
	for i in range(s.length() - 3, 0, -3): s = s.insert(i, ",")
	return s
func pct(v: float) -> String: return "%s%%" % Stats.num(snappedf(v * 100, 0.1))
func cap(s: String) -> String: return s.substr(0, 1).to_upper() + s.substr(1)
func stats(d: Dictionary) -> String: return Stats.summary(d)
func odds(r: float) -> String: return pct(r) if r >= 0.01 else "1 in %d" % roundi(1 / r)
func from(id: String) -> String:
	var all := Sources.short(id)
	return ", ".join(all.slice(0, 6)) + (" and more" if all.size() > 6 else "")

func _ready() -> void:
	Game.p = {"level": 1, "life": {"devotion": {"lv": 1}}, "blessings": {}}
	_classes()
	_jobs()
	_combat()
	_synergies()
	_weapons()
	_armor()
	_supplies()
	_monsters()
	_world()
	_life()
	_devotion()
	_worship()
	_house()
	_deeds()
	_collect()
	_progress()
	print("GUIDE: written to docs/guide")
	get_tree().quit()

# ---------- Classes ----------
func _power(s: Dictionary) -> String:
	if s.power[0] == 0: return s.get("effect", "")
	var hits: String = " x %d" % s.times if s.has("times") else ""
	return "%s%s to %s%s" % [pct(s.power[0]), hits, pct(s.power[0] + 4 * s.power[1]), hits]
func _skills(ids: Array) -> void:
	var active := []
	var rest := []
	var peak := []
	for id in ids:
		var s: Dictionary = Classes.SKILLS[id]
		match s.type:
			"active": active.append([s.name, elem(s.get("element", "")), s.cost, "%s s" % Stats.num(s.cd), _power(s), s.desc])
			"utility": rest.append([s.name, "Movement", 1, s.effect, s.desc])
			_:
				var full := {}
				for m in s.mods: full[m] = s.mods[m] * s.max
				var gives := []
				if s.mods: gives.append("%s per rank. Full: %s" % [stats(s.mods), stats(full)])
				if s.has("gives"): gives.append("%s at rank 1. %s at rank %d" % [Jobs.gives(id, 1), Jobs.gives(id, s.max), s.max])
				rest.append([s.name, Classes.TYPES[s.type], s.max, ". ".join(gives), s.desc])
		if s.has("master"):
			var q: Dictionary = s.merged(s.master, true)
			peak.append([q.name, s.name, pct(q.power) + (" x %d" % q.times if q.has("times") else ""), q.desc])
	table(["Active skill", "Element", "Cost", "Cooldown", "Damage per hit, rank 1 to 5", "What it does"], active)
	if peak: table(["Mastery", "Grows from", "Damage per hit", "What it does"], peak)
	table(["Other skill", "Type", "Ranks", "Gives", "What it does"], rest)
func _classes() -> void:
	line("# First classes")
	line()
	para("Every character starts as one of these five and keeps its skills for good. Damage is a share of Attack, before the enemy's defense.")
	table(["Class", "Resource", "Weapons", "HP", "Attack", "Defense", "Crit", "HP per level", "Attack per level", "Defense per level"], Classes.ALL.values().map(func(c): return [c.name, "%s, %d" % [c.resource, c.base.res], c.weaponText, c.base.hp, c.base.atk, c.base.def, "%d%%" % c.base.crit, c.grow.hp, c.grow.atk, c.grow.def]))
	for c in Classes.ALL.values():
		h(c.name)
		para("%s Uses: %s." % [c.blurb, c.weaponText.to_lower()])
		_skills(c.skills)
	save("01-first-classes")
func _jobs() -> void:
	line("# Tier 2 classes")
	line()
	para("At level %d a character takes one of three for good, and keeps the first class's skills. Each has six skills with five ranks each: three active and three passive, except the Cleric with four and two. Damage is a share of Attack." % Jobs.AT)
	para("One skill in each class has a mastery. At rank 5 it takes one more point, and turns into the stronger skill in the Mastery table. Tier 2 is complete at level %d, with every rank and the mastery learned. Tier 3 opens there, and isn't designed yet." % Jobs.DONE)
	para("The last passive of each class works from rank 1 and reaches its full numbers at rank 5. Combos in the tables leave out the steps those passives add.")
	table(["Tier 2 class", "From", "Weapon", "Always has", "In short"], Jobs.ALL.values().map(func(j): return [j.name, Classes.ALL[j.from].name, j.weaponText, stats(j.mods), j.blurb]))
	for c in Classes.ALL:
		h("From %s" % Classes.ALL[c].name)
		for k in Jobs.of(c):
			var j: Dictionary = Jobs.ALL[k]
			sub(j.name)
			para("%s. Starts with %s." % [". ".join(j.play), item(j.gift[0])])
			for w in j.get("arms", {}):
				var q: Dictionary = Classes.WEAPONS[w].merged(j.arms[w], true)
				var v: Dictionary = q.merged(Classes.WEAPONS[w].heavy.merged(j.arms[w].get("heavy", {}), true), true)
				var many := func(x: Dictionary) -> String: return pct(x.mult) + (" x %d" % x.count if x.get("count", 1) > 1 else "")
				para("In this class, a %s does this: light attacks %s in %s s, heavy ones %s in %s s. Combo: %s." % ["pair of gloves" if w == "gloves" else Classes.WEAPONS[w].label.to_lower(), many.call(q), q.time, many.call(v), v.time, " / ".join(j.combos[w].map(func(s): return pct(s.get("x", 1.0) * q.mult) + (" x %d" % s.count if s.has("count") else "")))])
			_skills(j.skills)
	save("02-tier-2-classes")

# ---------- Combat ----------
func _combat() -> void:
	line("# Combat, elements and gems")
	line()
	para("How a hit is worked out, what each weapon does, and what elements and gems add.")
	h("The rules")
	list([
		"A hit does Attack x the move's share, give or take 8%, less 0.6 x the enemy's defense.",
		"Damage you take is cut by your defense: at 30 defense half of it gets through, at 60 a third.",
		"Each level a monster has on you makes it hit %s harder and take %s less, down to 15%% of your damage." % [pct(Monsters.GAP_HURT), pct(Monsters.GAP_TOUGH)],
		"An elemental attack from a monster is %s element and the rest ordinary. Resistance R lets 100 / (100 + R) of the element through." % pct(Monsters.ELEMENTAL),
		"A weakness is x%s and a resistance x%s." % [Monsters.WEAK, Monsters.STRONG],
		"Blocking with a shield takes %s off a hit (70%% for a Knight with Sword & Shield Mastery), and %s of hits are blocked outright." % [pct(Player.BLOCKS), pct(Player.PERFECT)],
		"Striking out of a crawl at something that hasn't noticed you does %s more." % pct(Combat.AMBUSH - 1.0),
		"Acid Tide: poison while you're soaked, or water while you're poisoned, from a monster of level %d or more does %s of the blow again." % [Player.ACID_FROM, pct(Player.ACID)],
		"A skill is 25% stronger when the weapon holds a gem of its element, and 10% more for each gem after that.",
	])
	h("How weapons handle")
	para("Light attacks come in combos: three steps for most, five for daggers and throwing knives. Shares are of Attack.")
	var rows := []
	for k in Classes.WEAPONS:
		var w: Dictionary = Classes.WEAPONS[k]
		var v: Dictionary = w.merged(w.heavy, true)
		var many := func(q: Dictionary) -> String: return pct(q.mult) + (" x %d" % q.count if q.get("count", 1) > 1 else "")
		rows.append([w.label, "%s m" % Stats.num(w.range), "%s s" % w.time, many.call(w), "%s s" % v.time, many.call(v), " / ".join(Classes.COMBOS[k].map(func(s): return pct(s.get("x", 1.0) * w.mult) + (" x %d" % s.count if s.has("count") else "")))])
	table(["Weapon", "Reach", "Light time", "Light", "Heavy time", "Heavy", "Combo steps"], rows)
	h("Elements")
	table(["Element", "Gem", "Mark", "On a monster", "On you"], Gems.ELEMENTS.values().map(func(e): return [e.name, item(e.gem), e.ail, e.does, e.bites]))
	h("Gems and sockets")
	para("A raw gem comes from about 1 in %d kills, 1 in %d ore veins and 1 in %d dig spots. A boss rolls twice, at %s and %s. Your Gemcutting level sets the quality." % [roundi(1 / Gems.MOB), roundi(1 / Gems.MINE), roundi(1 / Gems.DIG), pct(Gems.BOSS[0]), pct(Gems.BOSS[1])])
	table(["Gem", "Element", "Share of finds"], Gems.raw().map(func(g): return [item(g), elem(Gems.element(g)), pct(Gems.share(g))]))
	table(["Quality", "Gemcutting", "Damage in a weapon", "Resistance in armor", "Holy or dark"], range(Gems.QUALITY.size()).map(func(q): return [Gems.QUALITY[q], Gems.level_for(q), "+%d" % Gems.damage(q), "+%d" % Gems.ward(q), "+%d" % Gems.damage(q, "holy")]))
	para("A weapon or piece of armor takes up to %d sockets, added by a blacksmith." % Gems.SOCKETS)
	rows = []
	for q in [["Early gear", "iron_helm"], ["Level 10 gear", "sunsteel_helm"], ["Level 20 gear", "redlamellar_head"]]: rows.append([q[0]] + range(3).map(func(n):
		var c := Gems.socket_cost(q[1], n)
		return "%s, %s" % [money(c.coins), mats(c.mats)]))
	table(["Gear", "First socket", "Second", "Third"], rows)
	h("Weapon upgrades")
	para("Each + adds 15%% of the weapon's own Attack, plus 1. The most is +%d." % Items.MAX_PLUS)
	table(["To", "Early weapons", "Tomb weapons", "Jianmu weapons"], range(Items.MAX_PLUS).map(func(n): return ["+%d" % (n + 1)] + ["", "dynasty_khopesh", "jade_jian"].map(func(id):
		var c := Items.upgrade_cost(n, id)
		return "%s, %s" % [money(c.coins), mats(c.mats)])))
	h("Every stat")
	for job in [false, true]: para(("**Anyone:** %s." if not job else "**Mostly from Tier 2 classes:** %s.") % ", ".join(Stats.ALL.values().filter(func(s): return not s.get("hidden", false) and s.get("job", false) == job).map(func(s): return s.name)))
	save("03-combat")
func _synergies() -> void:
	line("# Synergies")
	line()
	para("Two or three different elements in one weapon combine. A synergy goes off on heavy attacks, skills and the last hit of a combo. There are %d pairs and %d trios." % [Synergies.PAIRS.size(), Synergies.TRIOS.size()])
	h("Shapes")
	table(["Shape", "What it does"], Synergies.FORMS.keys().map(func(k): return [cap(k), Synergies.FORMS[k]]))
	h("Side effects")
	table(["Side effect", "What it does"], Synergies.BOONS.keys().map(func(k): return [cap(k), Synergies.BOONS[k]]))
	var name_of := {}
	for e in Gems.ELEMENTS: name_of[Gems.ELEMENTS[e].letter] = Gems.ELEMENTS[e].name
	var made := func(k: String) -> String: return " + ".join(Array(k.split("")).map(func(c): return name_of[c]))
	h("Pairs")
	table(["Elements", "Synergy", "Shape", "Side effect"], Synergies.PAIRS.keys().map(func(k): return [made.call(k), Synergies.PAIRS[k][0], cap(Synergies.PAIRS[k][1]), cap(Synergies.PAIRS[k][2])]))
	h("Trios")
	table(["Elements", "Synergy", "Shapes", "Side effect"], Synergies.TRIOS.keys().map(func(k): return [made.call(k), Synergies.TRIOS[k][0], cap(Synergies.TRIOS[k][1]) + ", " + Synergies.TRIOS[k][2], cap(Synergies.TRIOS[k][3])]))
	save("04-synergies")

# ---------- Items ----------
func _extras(d: Dictionary, but := ["atk"]) -> String:
	var left := {}
	for s in d.get("stats", {}): if s not in but: left[s] = d.stats[s]
	return stats(left)
func _weapons() -> void:
	line("# Weapons")
	line()
	var all := Items.ALL.keys().filter(func(id): return Items.ALL[id].has("weapon"))
	para("%d weapons, by kind. Attack is before upgrades." % all.size())
	for k in Classes.WEAPONS:
		var ids := all.filter(func(id): return Items.ALL[id].weapon == k)
		if ids.is_empty(): continue
		ids.sort_custom(func(a, b): return Items.ALL[a].stats.get("atk", 0) < Items.ALL[b].stats.get("atk", 0))
		h(Classes.WEAPONS[k].label)
		table(["Weapon", "Level", "Attack", "Also", "Rarity", "Value", "From"], ids.map(func(id):
			var d: Dictionary = Items.ALL[id]
			return [d.name, d.get("level", 1), d.stats.get("atk", 0), _extras(d), cap(d.rarity), money(d.value), from(id)]))
	save("05-weapons")
func _armor() -> void:
	line("# Armor and accessories")
	line()
	para("Magicians and thieves wear light armor, rangers and pirates medium, fighters heavy. Chests and monsters only give you your own type.")
	h("Sets")
	para("Totals for all five pieces.")
	table(["Set", "Type", "Level", "Defense", "HP", "Attack", "Price or value", "From", "3 pieces", "5 pieces"], Outfits.SETS.values().map(func(s):
		var b: Dictionary = s.get("bonus", {})
		var where := "sold by Brannoc"
		if s.has("from"): where = WorldMap.info(s.from).NAME
		elif s.get("sold") is String: where = "sold by " + Smith.WHO[s.sold].name
		return [s.name, cap(s.type), s.level, s.def, s.hp, s.atk, money(s.value), where, stats(b.get(3, {})), stats(b.get(5, {}))]))
	for q in [["Other armor", ["head", "chest", "gloves", "legs", "feet"]], ["Capes", ["cape"]], ["Shields, quivers, tomes and pistols", ["off"]], ["Eyes", ["eyes"]], ["Earrings", ["ears"]], ["Necklaces", ["neck"]], ["Rings", ["ring"]]]:
		var ids := Items.ALL.keys().filter(func(id): var d: Dictionary = Items.ALL[id]; return d.tab == "equipment" and d.slot in q[1] and not d.has("set") and not d.has("weapon") and (Outfits.RARES.has(id) or not d.has("rare_of") and not d.has("kin")))
		if ids.is_empty(): continue
		ids.sort_custom(func(a, b): return Items.ALL[a].get("level", 1) < Items.ALL[b].get("level", 1))
		h(q[0])
		if q[0] == "Other armor": para("Rare finds from monsters also come in the other two types, under names of their own. The list below shows the original of each.")
		table(["Item", "Slot", "Level", "Gives", "Rarity", "Value", "From"], ids.map(func(id):
			var d: Dictionary = Items.ALL[id]
			return [d.name, Items.SLOTS.get(d.slot, cap(d.slot)), d.get("level", 1), stats(d.get("stats", {})), cap(d.rarity), money(d.value), from(id)]))
	save("06-armor")
func _supplies() -> void:
	line("# Potions, meals and materials")
	line()
	para("Everything that isn't worn. Values are what a merchant pays for one.")
	var ids := Items.ALL.keys()
	h("Healing and energy")
	table(["Item", "Does", "From"], ids.filter(func(id): return Items.ALL[id].has("use") and not Items.ALL[id].has("brew")).map(func(id): return [item(id), Items.describe(id), from(id)]))
	h("Potions that last")
	para("A perfect brew is Potent: 40% stronger and half again as long. One of each can be on at once.")
	table(["Potion", "Does", "From"], ids.filter(func(id): return Items.ALL[id].has("brew") and not Items.ALL[id].get("food", false)).map(func(id): return [item(id), Items.describe(id), from(id)]))
	h("Meals")
	para("One meal at a time. Perfect is 35% stronger, Superior (from a rare fish) 60%, and Extravagant (both) 120%. All three last longer too.")
	table(["Meal", "Does", "From"], ids.filter(func(id): return Items.ALL[id].get("food", false)).map(func(id): return [item(id), Items.describe(id), from(id)]))
	h("Elixirs")
	para("Permanent. Any monster that isn't a boss drops a random one in 1 of %s kills, and dungeon chests have a %s chance at Tier I." % [roundi(1 / Treasure.ELIXIR), pct(Spoils.ELIXIR)])
	table(["Elixir", "Gives for good"], Treasure.elixirs().map(func(id): return [item(id), stats(Items.ALL[id].elixir)]))
	h("Materials")
	var used := {}
	for r in Life.RECIPES: for m in r.mats:
		if not used.has(m): used[m] = {}
		used[m][Life.ALL[r.skill].name] = true
	for t in ["", "dynasty_khopesh", "jade_jian"]: for n in Items.MAX_PLUS: for m in Items.upgrade_cost(n, t).mats:
		if not used.has(m): used[m] = {}
		used[m]["weapon upgrades"] = true
	for t in ["iron_helm", "sunsteel_helm", "redlamellar_head"]: for n in 3: for m in Gems.socket_cost(t, n).mats:
		if not used.has(m): used[m] = {}
		used[m]["sockets"] = true
	for g in [House.PARTS, House.FURNISH]: for k in g: for m in g[k].mats:
		if not used.has(m): used[m] = {}
		used[m]["the house"] = true
	for b in Devotion.BONES: used[b] = {"offerings": true}
	for f in Life.RARE_FISH.values(): used[f] = {"Superior meals": true}
	for w in House.WOODS:
		var b: String = w + "_plank"
		if not used.has(b): used[b] = {}
		used[b]["the house"] = true
	var vals := ids.filter(func(id): return Items.ALL[id].tab in ["valuables", "materials"] and not Items.ALL[id].has("purse") and not Items.ALL[id].has("elixir") and not Items.ALL[id].has("box"))
	var row := func(id): return [item(id), cap(Items.ALL[id].rarity), money(Items.ALL[id].value), cap(", ".join(used.get(id, {}).keys())), from(id)]
	table(["Material", "Rarity", "Value", "Used for", "From"], vals.filter(func(id): return used.has(id)).map(row))
	h("Treasures to sell")
	table(["Item", "Rarity", "Value", "From"], vals.filter(func(id): return not used.has(id)).map(func(id): return [item(id), cap(Items.ALL[id].rarity), money(Items.ALL[id].value), from(id)]))
	h("Material Boxes")
	para("One for clearing a dungeon, one more for beating the clock and one for leaving no monster standing. Each holds two or three of the left column's kinds, something from the right, and always a sticker.")
	table(["Box", "Plenty of", "Something finer"], Stickers.BOXES.keys().map(func(b): return [item(b), ", ".join(Stickers.BOXES[b].plenty.map(func(q): return item(q[0]))), ", ".join(Stickers.BOXES[b].fine.map(func(q): return {"gem": "a raw gem", "elixir": "an elixir"}.get(q[0], item(q[0]))))]))
	save("07-supplies")

# ---------- Monsters ----------
func _monsters() -> void:
	line("# Monsters")
	line()
	para("%d in all. Numbers are for the monster as listed. Inside a dungeon they scale to the tier. Any ordinary one has a 1 in %d chance to be Superior: %s more health, and %d times the rewards." % [Monsters.ALL.size(), roundi(1 / Monsters.SUPERIOR_RATE), pct(Monsters.SUPERIOR.hp - 1), Monsters.SUPERIOR.rewards])
	var where := {}
	for m in WorldMap.MAPS: for s in WorldMap.info(m).SPAWNS: where[s.mob] = WorldMap.info(m).NAME
	for d in WorldMap.DUNGEONS: for s in WorldMap.info(d).get("MOBS", []): if not where.has(s[1]): where[s[1]] = WorldMap.info(d).NAME
	for d in Spoils.ENCORE: where[Spoils.ENCORE[d].boss] = WorldMap.info(d).NAME + ", Tier V"
	for s in Monsters.RISEN: where[Monsters.RISEN[s][0]] = "Gets up while %s" % Life.ALL[s].name.to_lower()
	var order := Monsters.ALL.keys()
	order.sort_custom(func(a, b): return Monsters.ALL[a].level < Monsters.ALL[b].level)
	for q in [["Ordinary monsters", false], ["Bosses", true]]:
		var ids := order.filter(func(k): return Monsters.ALL[k].has("boss") == q[1])
		h(q[0])
		para("The five at level 2 that get up while you gather are as strong as the node was hard." if not q[1] else "Xiangliu's own health only fills its bar. What you fight is nine heads, each with its own. A dungeon's last boss has %s times the health shown." % Monsters.BOSS_HP)
		table(["Monster", "Level", "HP", "Attack", "Defense", "EXP", "Kind", "Where"], ids.map(func(k):
			var m: Dictionary = Monsters.ALL[k]
			return [m.name, m.level, m.hp, m.atk, m.def, m.exp, ", ".join(Monsters.TAGS[k].map(func(t): return Devotion.KINDS[t].name)), where.get(k, "")]))
	h("Elements")
	table(["Monster", "Attacks with", "Weak to", "Resists"], order.map(func(k):
		var n: Dictionary = Monsters.NATURE[k]
		var bites := []
		for e in [n.get("hits", "")] + n.get("moves", {}).values(): if e and e not in bites: bites.append(e)
		return [mob(k), elems(bites), elems(n.get("weak", [])), elems(n.get("strong", []))]))
	h("Slimes by color")
	para("Slimes come in six colors, each with an element of its own. Other monsters come in several colors too, but fight the same.")
	table(["Slime", "Attacks with", "Weak to", "Resists"], Monsters.SHADES.slime.map(func(q): return [q.name, elem(q.hits), ", ".join(q.weak.map(elem)), ", ".join(q.strong.map(elem))]))
	h("Drops")
	para("Rare finds are 1 in %d and super rare ones 1 in %d. What gets up while you gather has %d times those odds, and the Tier V bosses %d times." % [roundi(1 / Monsters.RARE_RATE), roundi(1 / Monsters.SUPER_RATE), Monsters.RISEN_LUCK, Spoils.ENCORE_LUCK])
	table(["Monster", "Bones", "Drops", "Rare", "Super rare"], order.map(func(k):
		var m: Dictionary = Monsters.ALL[k]
		return [m.name, "%d %s" % [Devotion.pile(k, m.level), item(Devotion.bone_of(k))], ", ".join(m.drops.map(func(d): return "%s %s" % [item(d.id), pct(d.rate)])), item(m.rare), item(m.superRare)]))
	h("How to fight the bosses")
	for k in order: if Monsters.ALL[k].has("boss") and Monsters.ALL[k].boss.has("note"): para("**%s.** %s" % [mob(k), Monsters.ALL[k].boss.note])
	h("Mastery")
	para("Every kill counts once. Every rank is +%d%% coins from that monster." % Monsters.COIN_PER_RANK)
	table(["Rank", "Kills needed", "Coins"], range(Monsters.RANKS.size()).map(func(i): return [Monsters.RANKS[i].name, Monsters.RANKS[i].at, "+%d%%" % (i * Monsters.COIN_PER_RANK)]))
	save("08-monsters")

func _world() -> void:
	line("# World and dungeons")
	line()
	para("Maps are hubs joined by portals. Dungeons open from the portal in the middle of each town.")
	for m in WorldMap.MAPS:
		var i := WorldMap.info(m)
		h(i.NAME)
		para(i.SUB + ".")
		table(["Place", "What's there"], i.REGIONS.map(func(r): return [r.name, r.sub]))
		if i.CHESTS: table(["Hidden chest near", "Holds", "Coins"], i.CHESTS.map(func(c):
			var near: Dictionary = i.REGIONS.reduce(func(a, b): return a if Vector2(a.x - c.x, a.z - c.z).length() < Vector2(b.x - c.x, b.z - c.z).length() else b)
			return [near.name, ", ".join(c.loot.map(item)), money(c.coins)]))
	h("Dungeons")
	table(["Dungeon", "Tiers are made for level", "Rooms", "Monsters", "Beat the clock in", "Last boss", "Tier V second boss"], Spoils.TABLE.keys().map(func(d):
		var i := WorldMap.info(d)
		return [i.NAME, ", ".join(i.LEVELS.map(str)), i.ROOMS.size(), i.MOBS.size(), "%d minutes" % (i.PAR / 60), mob(i.HOARDS[0].boss), mob(Spoils.ENCORE[d].boss)]))
	for d in Spoils.TABLE:
		var i := WorldMap.info(d)
		sub(i.NAME)
		para(i.BLURB)
		para("Rooms: %s." % ", ".join(i.ROOMS.map(func(r): return r[0])))
		list(i.TIPS)
	h("What a tier changes")
	table(["Tier", "Coins", "EXP", "Rare finds", "Weapons arrive at"], range(5).map(func(t): return [Spoils.NUMERALS[t], "x%s" % Spoils.COINS[t], "x%s" % Spoils.EXP[t], "x%s" % Spoils.RARE[t], "+%d" % t]))
	h("The last chest")
	para("Everyone rolls for themselves. Each line rolls separately. Odds are for Tier I.")
	table(["Dungeon", "Each armor piece", "Weapons, shared", "Treasures", "Elixir", "Companion", "Stickers"], Spoils.TABLE.keys().map(func(d):
		var t: Dictionary = Spoils.TABLE[d]
		return [WorldMap.info(d).NAME, pct(Spoils.PIECE), pct(Spoils.WEAPON), ", ".join(t.treasure.map(func(q): return "%s %s" % [item(q[0]), pct(q[1])])), pct(Spoils.ELIXIR), "%s %s" % [item(t.pet[0]), pct(t.pet[1])], ", ".join(t.stickers.map(func(q): return "%s %s" % [Stickers.ALL[q[0]].name, pct(q[1])]))]))
	h("Agility courses")
	for k in Spoils.COURSES:
		var c := WorldMap.info(k)
		sub(c.NAME)
		para("%s It has %d treasures along the way." % [c.BLURB, c.CACHES])
		list(c.TIPS)
	h("Glimmerdeep Mine")
	para("A mining cave under the Hearthlands: %s." % ", ".join(WorldMap.info("mine").ROOMS.map(func(r): return r[0])))
	save("09-world")

# ---------- Life ----------
func _life() -> void:
	line("# Life skills")
	line()
	para("Level L needs 40 x L^1.5 XP for the next. %d skills in all." % Life.ALL.size())
	table(["Skill", "XP for level 2", "To reach 10", "To reach 20", "To reach 30", "To reach 50"], [["Any"] + [2, 10, 20, 30, 50].map(func(n): return range(1, n).reduce(func(t, l): return t + Life.need(l), 0))])
	h("What a gathering level does")
	para("At a node you've just unlocked and at one you've outgrown. Nodes in a golden ring give triple.")
	table(["Skill level", "Speed", "Double yield", "Superior find", "Perfect find"], [1, 10, 20, 30, 40].map(func(l): return [l, "x%s" % Life.speed(l), pct(Life.double(l)), pct(Life.superior(l)), pct(Life.perfect(l))]))
	for s in Life.GROUPS.Gathering:
		h(Life.ALL[s].name)
		table(["Level", "Node", "Gives", "XP", "Seconds", "Where"], Life.tiers(s).map(func(k):
			var n: Dictionary = Life.NODES[k]
			return [n.need, n.node, item(n.item) + (", rarely %s" % item(n.rare) if n.has("rare") else "") if n.has("item") else "Coins and loot", n.exp, n.time, n.where]))
	for s in ["carpentry", "cooking", "alchemy"]:
		h(Life.ALL[s].name)
		table(["Level", "Makes", "From", "XP"], Life.RECIPES.filter(func(r): return r.skill == s).map(func(r): return [r.level, ("%d " % r.n if r.get("n", 1) > 1 else "") + item(r.out), mats(r.mats), r.exp]))
	h("Gemcutting")
	para("Cutting a raw gem gives XP and a cut one at the best quality your level allows. The qualities are in the Combat tab.")
	h("Agility")
	for c in Spoils.COURSES: para("**%s:** %d XP for the vault and %d for each of its %d treasures." % [WorldMap.info(c).NAME, Spoils.COURSES[c].exp, Spoils.COURSES[c].per_cache, WorldMap.info(c).CACHES])
	table(["Agility", "Traps miss you", "Course treasure is worth", "Something extra in each"], [1, 10, 20, 30].map(func(l): return [l, pct(Life.dodge(l)), "x%s" % Life.haul(l), pct(Life.extra(l))]))
	save("10-life-skills")
func _devotion() -> void:
	line("# Devotion")
	line()
	para("Offer bones or coins at the Worship Well in any town. 10 copper is 1 XP. Up to %d blessings can be active at the same time. Each lasts %d minutes and has its own wait of %d minutes from when you activate it. They grow 10%% for every 10 levels past their own, up to 50%%. Wards stay at 50%%." % [Devotion.MOST, Devotion.LASTS / 60, Devotion.WAIT / 60])
	h("Blessings")
	table(["Level", "Blessing", "Group", "Does, when new"], Devotion.BLESSINGS.keys().map(func(k): return [Devotion.BLESSINGS[k].level, Devotion.BLESSINGS[k].name, Devotion.BLESSINGS[k].sort, Devotion.describe(k)]))
	h("Bones")
	para("A monster leaves one more for every %d levels it is above the level shown. Bosses leave %d times as many." % [Devotion.STEP, Devotion.BOSS])
	table(["Bones", "XP each", "One from level", "Left by"], Devotion.BONES.keys().map(func(b): return [item(b), Devotion.BONES[b][0], Devotion.BONES[b][1], ", ".join(Monsters.ALL.keys().filter(func(m): return Devotion.bone_of(m) == b).map(mob))]))
	save("11-devotion")

# ---------- Worship ----------
func _worship() -> void:
	line("# Worship Wells")
	line()
	para("There's one in each town, for both offerings and the gods. Bones and coins offered there teach Devotion, which has its own tab. Coins given to the gods raise one of them, and every tier is a small bonus for everyone in the world. It all belongs to whoever hosts. A god stops at tier %d for good." % Worship.TIERS)
	h("The gods")
	table(["God", "Of", "Each tier", "The most"], Worship.GODS.keys().map(func(g): return [Worship.GODS[g].name, Worship.GODS[g].of.get_slice(" of ", 1), Worship.at(g, 1), Worship.at(g, Worship.TIERS)]))
	h("What it costs")
	var sum := 0
	var rows := []
	for n in range(1, Worship.TIERS + 1):
		sum += Worship.cost(n)
		if n in [1, 2, 3, 5, 8, 10, 15, 20, 25]: rows.append([n, money(Worship.cost(n)), money(sum)])
	table(["Tier", "From the one before", "From nothing"], rows)
	para("At tiers 5, 10, 15, 20 and 25 the god's three banners in every town go up, then get finer.")
	save("16-worship")
func _house() -> void:
	line("# The house")
	line()
	para("Built in Greenhollow with Carpentry. It belongs to whoever hosts, and friends can hand things in.")
	h("Parts")
	table(["Part", "Carpentry", "Coins", "Materials", "After"], House.PARTS.values().map(func(q): return [q.name, q.level, money(q.coins), mats(q.mats), ", ".join(q.get("after", []).map(func(a): return House.PARTS[a].name))]))
	h("Woods")
	para("Refacing one surface takes %d boards. Surfaces: %s." % [House.REFACE, ", ".join(House.SURFACES.values().map(func(s): return s[0].to_lower()))])
	table(["Wood", "Carpentry", "Coins"], House.WOODS.values().map(func(w): return [w.name, w.level, money(w.coins) if w.coins else "Free"]))
	h("Furniture")
	para("There are %d spots. A worktable at home teaches %s more XP." % [House.SPOTS.size(), pct(House.BONUS)])
	table(["Piece", "Use", "Carpentry", "Coins", "Materials"], House.FURNISH.values().map(func(f): return [f.name, Life.ALL[f.skill].name + " table" if f.has("skill") else "Waiting for %s" % f.soon if f.has("soon") else "Decoration", f.level, money(f.coins), mats(f.mats)]))
	save("12-house")

# ---------- The rest ----------
func _deeds() -> void:
	line("# Achievements and titles")
	line()
	para("%d achievements. Most come with a title for under your name." % Deeds.ALL.size())
	for g in Deeds.GROUPS:
		h(Deeds.GROUPS[g])
		table(["Achievement", "How", "Title", "Coins", "Sticker"], Deeds.ALL.values().filter(func(d): return d.group == g).map(func(d): return [d.name, d.desc, d.get("title", ""), money(d.coins) if d.get("coins", 0) else "", Stickers.ALL[d.sticker].name if d.has("sticker") else ""]))
	save("13-achievements")
func _collect() -> void:
	line("# Stickers, companions and dyes")
	line()
	para("All for looks. %d stickers, with up to %d effects on at once." % [Stickers.ALL.size(), Stickers.SLOTS])
	h("Companions")
	table(["Companion", "From"], Items.ALL.keys().filter(func(id): return Items.ALL[id].has("pet")).map(func(id): return [item(id), from(id)]))
	h("Stickers")
	var spot := func(f: String) -> String:
		if f == "both": return "Any Material Box"
		if f.ends_with("_encore"): return mob(Spoils.ENCORE[f.trim_suffix("_encore")].boss)
		if f.ends_with("_chest"): return WorldMap.info(f.trim_suffix("_chest")).NAME + " chest"
		if WorldMap.DUNGEONS.has(f): return item(f + "_box")
		return "Achievements" if f in ["deed", "deeds"] else cap(f.replace("_", " "))
	table(["Sticker", "Rarity", "Effect", "From"], Stickers.ALL.values().map(func(s): return [s.name, cap(s.rarity), s.does, spot.call(s.from)]))
	h("Dyes")
	table(["Dye", "From"], Items.DYES.keys().map(func(d): return [item(d), from(d)]))
	save("14-collectibles")
func _progress() -> void:
	line("# Leveling and parties")
	line()
	para("Level L needs 100 x L^1.55 EXP for the next. Past level %d that is multiplied by (L / %d)^0.85, so later levels take longer." % [Hero.STEEP, Hero.STEEP])
	h("Skill points")
	para("You have exactly enough to finish the first class at level %d. A Tier 2 class then takes %d more, one a level, so it's finished at level %d, mastery included." % [Jobs.AT, Jobs.DONE - Jobs.AT, Jobs.DONE])
	table(["Level", "Points in all", "EXP for the next level"], [1, 5, 10, 15, 20, 25, 30, 40, 50].map(func(l): return [l, Jobs.points(l), Hero.exp_need(l)]))
	h("Currencies")
	para("There is one kind of money, in %d coins. 100 of each coin are worth 1 of the next, and your purse trades them up by itself." % Coins.TIERS.size())
	var worth := 1
	var coins := []
	for i in Coins.TIERS.size():
		coins.append([Coins.TIERS[i], "1" if i == 0 else "100 %s" % Coins.TIERS[i - 1].to_lower(), "%s copper" % _commas(worth)])
		worth *= 100
	table(["Coin", "Worth", "In copper"], coins)
	para("These aren't money, but you save them up and spend them too:")
	table(["What", "From", "Spent on"], [
		["Skill points", "Leveling up", "Skills. They're gone for good once spent"],
		["Bones", "Every monster", "Devotion XP at a Worship Well"],
		["Coin purses", "Monsters and chests", "Opened for coins. What's inside grows with your level"],
		["Materials", "Gathering and monsters", "Crafting, sockets, the house and its furniture"],
	])
	h("Parties")
	list([
		"Up to %d people. The host's computer runs the monsters." % Net.PARTY,
		"Everyone within %d m of a kill gets the EXP, and everyone within %d m gets loot of their own. Mastery is only for those who hit it." % [Net.NEAR, Net.LOOT],
		"Monsters gain 60% more health for each extra person on the map.",
		"Party skills reach friends within %d m. Two of the same don't add up." % Hero.AURA,
		"Nodes are shared: when one person takes it, it's gone for all until it grows back.",
		"Loot stays %d seconds on the ground, or %d if it's rare." % [Loot.LASTS, Loot.RARE_LASTS],
	])
	h("Falling in battle")
	para("You lose 5 to 10% of the level's EXP and 2 to 4% of your coins, and wake at the nearest waystone you know.")
	h("Your bag")
	para("%d slots each for equipment, consumables, valuables and cosmetics. Materials and gems never fill up. Twelve skill keys in two rows of six with Alt to switch, and two weapons with X to swap." % Hero.BAG_SLOTS)
	save("15-progress")
