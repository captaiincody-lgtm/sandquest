extends Node
## Rules for the current character: stats, bag, gear, skills, mastery and life skills.
signal improved ## your level or what you wear changed
const BAG_SLOTS := 100 ## in each tab: equipment, consumables, valuables and cosmetics

func exp_need(lv: int) -> int: return roundi(50.0 * pow(lv, 1.55))

func stats_for(p: Dictionary) -> Dictionary:
	var c: Dictionary = Classes.ALL[p.cls]
	var s := {}
	for k in Stats.ALL: s[k] = 0.0
	var add := func(d: Dictionary, k: float): for n in d: s[n] += d[n] * k
	add.call(c.base, 1.0)
	add.call(c.grow, p.level - 1)
	for slot in p.equip: if p.equip[slot]: add.call(Items.stats_of(p.equip[slot]), 1.0)
	for id in p.skills: if Classes.SKILLS[id].type == "passive": add.call(Classes.SKILLS[id].mods, p.skills[id])
	add.call(p.get("elixirs", {}), 1.0)
	for b in p.get("buffs", {}).values(): add.call(b.stats, 1.0)
	for k in ["atk", "def", "hp", "res"]: s[k] = roundf(s[k] * (1.0 + s[k + "Pct"] / 100.0))
	return s

## The price of falling: 5 to 10% of this level's EXP and a few coins. You never lose a level. Returns [exp, coins].
func fall() -> Array:
	var p := Game.p
	var xp := mini(p.exp, roundi(exp_need(p.level) * randf_range(0.05, 0.1)))
	var coins := ceili(p.coins * randf_range(0.02, 0.04))
	p.exp -= xp
	p.coins -= coins
	return [xp, coins]

func recalc() -> void:
	var p := Game.p
	var s := stats_for(p)
	Game.stats = s
	p.hp = minf(p.hp, s.hp)
	p.res = minf(p.res, s.res)

func changed() -> void:
	recalc()
	if Game.player: Game.player.doll.refresh()
	improved.emit()

## What a light or heavy attack uses. A pirate punches with the main hand and fires the off hand's pistol for heavies.
func weapon_type(heavy := false, who := {}) -> String:
	var p: Dictionary = who if who else Game.p
	var w: Variant = p.equip.get("main")
	var o: Variant = p.equip.get("off")
	if heavy and o and Items.ALL[o.id].get("weapon", "") == "pistol": w = o
	return Items.ALL[w.id].weapon if w else Classes.ALL[p.cls].weapons[0]

func gain_exp(n: int) -> void:
	var p := Game.p
	p.exp += n
	var up := false
	while p.exp >= exp_need(p.level):
		p.exp -= exp_need(p.level)
		p.level += 1
		p.sp += 1
		up = true
	if up:
		recalc()
		p.hp = Game.stats.hp
		p.res = Game.stats.res
		improved.emit()
		Sfx.play("level")
		Game.banner.emit("Level %d" % p.level, "+1 skill point. Health and energy restored", Color("#ffe08a"))

# ---------- Bag ----------
func same(a: Dictionary, b: Dictionary) -> bool: return a.id == b.id and a.get("plus", 0) == b.get("plus", 0)

## Slots used in one tab of the bag.
func used(tab: String) -> int: return Game.p.bag.reduce(func(t, b): return t + int(Items.ALL[b.id].tab == tab), 0)
## True if a new stack of this item has nowhere to go.
func full(id: String) -> bool: return used(Items.ALL[id].tab) >= BAG_SLOTS

func find(inst: Dictionary) -> Variant:
	for b in Game.p.bag: if same(b, inst): return b
	return null

func add_item(id: String, n := 1, plus := 0) -> bool:
	var b: Variant = find({"id": id, "plus": plus})
	if b:
		b.n += n
		return true
	if full(id): return false
	Game.p.bag.append({"id": id, "n": n, "plus": plus})
	return true

func remove_item(inst: Dictionary, n := 1) -> bool:
	var b: Variant = find(inst)
	if b == null or b.n < n: return false
	b.n -= n
	if b.n <= 0: Game.p.bag.erase(b)
	return true

func owns(id: String) -> bool: return count(id) > 0 or (Game.p.equip.values() + Game.p.get("spare", {}).values()).any(func(e): return e and e.id == id)

func count(id: String) -> int:
	var t := 0
	for b in Game.p.bag: if b.id == id: t += b.n
	return t

func has_mats(m: Dictionary) -> bool: return m.keys().all(func(id): return count(id) >= m[id])
func take_mats(m: Dictionary) -> void: for id in m: remove_item({"id": id, "plus": 0}, m[id])

# ---------- Gear ----------
func slots_for(id: String) -> Array:
	var d: Dictionary = Items.ALL[id]
	if d.slot == "ring": return ["ring1", "ring2", "ring3", "ring4"]
	return ["main", "off"] if d.get("offhand", false) else [d.slot]

func why_not(id: String) -> String:
	var d: Dictionary = Items.ALL[id]
	if d.has("classes") and not d.classes.has(Game.p.cls): return Classes.ALL[d.classes[0]].name + " only"
	return "Needs level %d" % d.level if d.get("level", 1) > Game.p.level else ""

func can_wear(id: String) -> bool: return Items.ALL[id].tab == "equipment" and why_not(id) == ""

func equip(inst: Dictionary, slot := "") -> void:
	if not can_wear(inst.id):
		Sfx.play("deny")
		Game.toast.emit(why_not(inst.id))
		return
	var e: Dictionary = Game.p.equip
	var opts := slots_for(inst.id)
	if not opts.has(slot):
		slot = opts[0]
		for o in opts: if not e.get(o): slot = o; break
	var it := {"id": inst.id, "plus": inst.get("plus", 0)}
	if slot == "off" and e.get("main") and Classes.two_handed(e.main.id):
		Sfx.play("deny")
		Game.toast.emit("%s takes both hands. Press X to swap weapons first" % Items.ALL[e.main.id].name)
		return
	var old: Variant = e.get(slot)
	if slot == "main" and Classes.two_handed(it.id) and e.get("off"): # free the other hand
		if not add_item(e.off.id, 1, e.off.plus):
			Sfx.play("deny")
			Game.toast.emit("Your equipment tab is full")
			return
		e.erase("off")
	if not remove_item(it): return
	if old and not add_item(old.id, 1, old.plus):
		# Taking one from a stack can leave every bag slot occupied.
		add_item(it.id, 1, it.plus)
		Sfx.play("deny")
		Game.toast.emit("Your equipment tab is full")
		return
	e[slot] = it
	Sfx.play("equip")
	changed()

func unequip(slot: String) -> void:
	var it: Variant = Game.p.equip.get(slot)
	if not it: return
	if not add_item(it.id, 1, it.plus):
		Sfx.play("deny")
		Game.toast.emit("Your equipment tab is full")
		return
	Game.p.equip.erase(slot)
	Sfx.play("equip")
	changed()

## Uses up one of something. Returns false, and keeps it, if it would do nothing.
func use_item(inst: Dictionary) -> bool:
	var d: Dictionary = Items.ALL[inst.id]
	var p := Game.p
	var held: Variant = find(inst)
	if held == null: return false
	if d.has("purse"):
		var n := roundi(randi_range(d.purse[0], d.purse[1]) * purse_scale(p.level))
		remove_item(inst)
		p.coins += n
		Sfx.play("coin")
		Game.coins_gained.emit(n)
		Game.toast.emit("%s: %s" % [d.name, Coins.text(n)])
		return true
	if d.has("elixir"):
		remove_item(inst)
		for k in d.elixir: p.elixirs[k] = p.elixirs.get(k, 0.0) + d.elixir[k]
		changed()
		Sfx.play("level")
		Game.banner.emit(d.name, Stats.summary(d.elixir) + ", for good", Items.color(inst.id))
		return true
	if not d.has("use") and not d.has("brew"): return false
	var e := Items.effect(inst)
	var restored := false
	for k in ["hp", "res"]: if e.has(k) and p[k] < Game.stats[k]: restored = true
	if not restored and not e.has("stats"):
		Sfx.play("deny")
		Game.toast.emit("Already at full health" if e.has("hp") else "Already full")
		return false
	remove_item(inst)
	if e.has("stats"): # one meal at a time, and one of each potion
		p.buffs["meal" if d.get("food", false) else inst.id] = {"id": inst.id, "plus": inst.get("plus", 0), "stats": e.stats, "left": e.minutes * 60.0, "full": e.minutes * 60.0}
		changed()
	for k in ["hp", "res"]: if e.has(k): p[k] = minf(Game.stats[k], p[k] + e[k])
	Sfx.play("drink")
	return true

## Purses keep up with you, so a small one still matters in the desert.
func purse_scale(lv: int) -> float: return 1.0 + lv * lv / 20.0

## Counts potions and meals down.
func wear_off(delta: float) -> void:
	var gone := []
	for k in Game.p.buffs:
		Game.p.buffs[k].left -= delta
		if Game.p.buffs[k].left <= 0: gone.append(k)
	for k in gone:
		Game.toast.emit(Items.title(Game.p.buffs[k]) + " has worn off")
		Game.p.buffs.erase(k)
	if gone: changed()

## Dyes one piece, or gives it back its own color with "". You need the dye, but it never runs out.
func paint(part: String, dye: String) -> bool:
	if dye and not count(dye): return false
	if dye: Game.p.dyes[part] = dye
	else: Game.p.dyes.erase(part)
	Sfx.play("equip")
	changed()
	return true

# ---------- Second weapon ----------
## Swaps the weapon in your hands with the spare on your back. A shield or tome goes with whichever weapon it was used with.
func swap() -> bool:
	var p := Game.p
	if not p.spare.get("main"):
		Sfx.play("deny")
		Game.toast.emit("No second weapon. Pick one under Equipment, Main hand" if p.cls != "pirate" else "Your fists and pistol are both ready. Right click fires")
		return false
	var e: Dictionary = p.equip
	var next: Dictionary = p.spare.main
	var old := {"main": e.get("main"), "off": null}
	if Classes.two_handed(next.id):
		old.off = e.get("off")
		e.erase("off")
	elif p.spare.get("off"):
		old.off = e.get("off")
		e.off = p.spare.off
	e.main = next
	p.spare = old
	Sfx.play("equip")
	changed()
	return true

## Puts a weapon from the bag on your back.
func set_spare(inst: Dictionary) -> void:
	var p := Game.p
	var it := {"id": inst.id, "plus": inst.get("plus", 0)}
	if not can_wear(it.id) or not Items.ALL[it.id].has("weapon") or Items.ALL[it.id].slot != "main" or not remove_item(it): return
	for k in ["main", "off"]:
		var old: Variant = p.spare.get(k)
		if old: add_item(old.id, 1, old.plus)
	p.spare = {"main": it, "off": null}
	Sfx.play("equip")
	changed()

# ---------- Skills ----------
func learn(id: String) -> void:
	var p := Game.p
	var r: int = p.skills.get(id, 0)
	if p.sp <= 0 or r >= Classes.SKILLS[id].max:
		Sfx.play("deny")
		return
	p.sp -= 1
	p.skills[id] = r + 1
	if Classes.bindable(id) and r == 0 and not p.binds.has(id) and p.binds.has(""): p.binds[p.binds.find("")] = id
	Sfx.play("rank")
	changed()

func bind(id: String, i: int) -> void:
	var b: Array = Game.p.binds
	var was := b.find(id)
	if was == i: b[i] = ""
	else:
		if was >= 0: b[was] = b[i]
		b[i] = id
	Sfx.play("click")

# ---------- Bestiary mastery ----------
func rank_of(id: String) -> int:
	var r := 0
	while r < Monsters.RANKS.size() - 1 and Game.p.best[id].exp >= Monsters.RANKS[r + 1].at: r += 1
	return r

func coin_bonus(id: String) -> int: return rank_of(id) * Monsters.COIN_PER_RANK

func record_kill(id: String, was_superior := false) -> void:
	var b: Dictionary = Game.p.best[id]
	if was_superior: b.superior = b.get("superior", 0) + 1
	var was := rank_of(id)
	b.kills += 1
	b.exp += 1
	var now := rank_of(id)
	if now > was:
		Sfx.play("rank")
		Game.banner.emit("%s mastery: %s" % [Monsters.ALL[id].name, Monsters.RANKS[now].name], "+%d%% coins from %ss" % [coin_bonus(id), Monsters.ALL[id].name], Color("#bfa6ff"))

func gain_life(skill: String, n: int) -> void:
	var l: Dictionary = Game.p.life[skill]
	l.exp += n
	while l.exp >= Life.need(l.lv):
		l.exp -= Life.need(l.lv)
		l.lv += 1
		Sfx.play("rank")
		Game.banner.emit("%s %d" % [Life.ALL[skill].name, l.lv], "Life skill level up", Color.WHITE)
