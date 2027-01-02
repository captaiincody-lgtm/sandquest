class_name Sources
## Where every item comes from, worked out once from the shops, drops, chests and recipes themselves. Tooltips show the long form
## ("Wolf, the Hearthlands") and the game document the short one ("Wolf").
static var _all := {} ## item -> [[short, long], ...]
static func _note(id: String, short: String, long := "") -> void:
	if id == "" or not Items.ALL.has(id): return
	if not _all.has(id): _all[id] = []
	if not _all[id].any(func(q): return q[0] == short): _all[id].append([short, long if long else short.substr(0, 1).to_upper() + short.substr(1)])

static func of(id: String) -> Array:
	if _all.is_empty(): _gather()
	if _all.has(id): return _all[id]
	var like: String = Items.ALL[id].get("kin", "") # lighter and heavier versions of a find come from the same place
	return _all.get(like, [])
static func short(id: String) -> Array: return of(id).map(func(q): return q[0])
## Lines for a tooltip, the likeliest places first. Past `most` they're only counted.
static func lines(id: String, most := 4) -> Array:
	var all := of(id).map(func(q): return q[1])
	if all.size() <= most: return all
	return all.slice(0, most - 1) + ["%d more places" % (all.size() - most + 1)]

## Which maps and dungeons a monster lives in.
static func haunts(mob: String) -> String:
	var out := []
	for m in WorldMap.MAPS: if WorldMap.info(m).SPAWNS.any(func(s): return s.mob == mob): out.append(WorldMap.info(m).NAME)
	for m in WorldMap.DUNGEONS:
		var i := WorldMap.info(m)
		if i.MOBS.any(func(q): return q[1] == mob): out.append(i.NAME)
		if Spoils.ENCORE.has(m) and Spoils.ENCORE[m].boss == mob: out.append("%s on Tier V" % i.NAME)
	if out: return ", ".join(out)
	for s in Monsters.RISEN: if Monsters.RISEN[s][0] == mob: return "gets up while you're %s" % Life.ALL[s].name.to_lower()
	return ""

static func _gather() -> void:
	var it := Items.ALL
	for k in Keeper.WHO:
		var w: Dictionary = Keeper.WHO[k]
		for q in w.stock: _note(q[0], "sold by %s" % w.name, "Sold by %s%s" % [w.name, _in(k)])
	for id in it:
		var s: Variant = it[id].get("shop", false)
		if s: _note(id, "sold by %s" % (Smith.WHO[s].name if s is String else "Brannoc"), "Sold by %s%s" % [Smith.WHO[s].name if s is String else "Brannoc", _in(s if s is String else "brannoc")])
	for r in Life.RECIPES: _note(r.out, "made with %s" % Life.ALL[r.skill].name, "Made with %s, level %d" % [Life.ALL[r.skill].name, r.level])
	for k in Life.NODES:
		var n: Dictionary = Life.NODES[k]
		if n.has("item"): _note(n.item, n.node, "%s, %s %d\n%s" % [n.node, Life.ALL[n.skill].name, n.need, n.where])
		if n.has("rare"): _note(n.rare, "%s (rare catch)" % n.node, "A rare catch from %s\n%s" % [n.node, n.where])
	_note("fiber", "tall grass", "Cut tall grass anywhere")
	for m in Monsters.ALL:
		var d: Dictionary = Monsters.ALL[m]
		var at := haunts(m)
		var who: String = d.name + (", " + at if at else "")
		_note(Devotion.bone_of(m), d.name, who)
		for q in d.drops: _note(q.id, d.name, who)
		_note(d.rare, "%s (rare)" % d.name, "Rare from %s" % who)
		_note(d.superRare, "%s (super rare)" % d.name, "Super rare from %s" % who)
		if d.has("pet"): _note(d.pet[0], d.name, "Very rare from %s" % who)
	for g in Gems.raw():
		_note(g, "monsters, bosses, ore veins and dig spots", "Any monster, now and then. Bosses often")
		_note(g, "crystal geodes", "Crystal Geode, Glimmerdeep Mine")
		_note("cut_" + g, "cut from %s" % it[g].name, "Cut from a raw %s under Life, Gemcutting" % it[g].name)
	for c in Classes.ALL:
		for s in Classes.ALL[c].start.equip: _note(Classes.ALL[c].start.equip[s], "starting gear")
		_note(Classes.ALL[c].start.get("spare", ""), "starting gear")
		for s in ["head", "chest", "legs"]: _note("first_%s_%s" % [c, s], "starting clothes")
	for j in Jobs.ALL: for g in Jobs.ALL[j].gift: _note(g, "becoming a %s" % Jobs.ALL[j].name)
	for m in WorldMap.MAPS: for c in WorldMap.info(m).CHESTS: for id in c.loot: _note(id, "chest in %s" % WorldMap.info(m).NAME, "A hidden chest in %s" % WorldMap.info(m).NAME)
	for m in Spoils.TABLE:
		var name_: String = WorldMap.info(m).NAME
		for q in Spoils.TABLE[m].treasure: _note(q[0], name_, "Last chest of %s" % name_)
		_note(Spoils.TABLE[m].pet[0], name_ + " chest", "Last chest of %s" % name_)
		_note(Spoils.ENCORE[m].pet[0], Monsters.ALL[Spoils.ENCORE[m].boss].name, "%s, %s on Tier V" % [Monsters.ALL[Spoils.ENCORE[m].boss].name, name_])
		for id in Spoils.weapons(m): _note(id, name_, "Last chest of %s" % name_)
		for c in WorldMap.info(m).CHESTS: for id in c.loot: _note(id, "chest in %s" % name_, "A chest in %s" % name_)
		for id in it: if it[id].has("set") and Outfits.SETS[it[id].set].get("from", "") == m: _note(id, name_, "Last chest of %s" % name_)
	for k in Life.NODES: for q in Life.NODES[k].get("loot", []): _note(q[0], Life.NODES[k].node, "%s, Digging %d" % [Life.NODES[k].node, Life.NODES[k].need])
	for q in Life.DIG_LOOT: _note(q[0], "Disturbed Earth", "Disturbed Earth, Digging 1")
	for b in Stickers.BOXES: for g in ["plenty", "fine"]: for q in Stickers.BOXES[b][g]: _note(q[0], it[b].name)
	for c in Spoils.COURSES: for q in Spoils.COURSES[c].loot + Spoils.COURSES[c].rare: _note(q[0], WorldMap.info(c).NAME)
	for m in Spoils.TABLE: if WorldMap.info(m).get("BOX", ""): _note(WorldMap.info(m).BOX, name_of(m), "Clear %s" % name_of(m))
	for q in Treasure.TABLE: _note(q[0], "rare drop table", "Any monster, as an extra find")
	for id in it: if it[id].has("elixir"): _note(id, "any monster, very rarely", "Any monster, very rarely, and last chests")
static func name_of(m: String) -> String: return WorldMap.info(m).NAME
## "" or ", Jadebrook" for a shopkeeper.
static func _in(who: String) -> String:
	for m in WorldMap.MAPS:
		var i := WorldMap.info(m)
		if i.KEEPERS.any(func(k): return k.id == who) or (i.SMITH_ID == who and i.SMITH != Vector2.ZERO): return ", " + i.NAME
	return ""
