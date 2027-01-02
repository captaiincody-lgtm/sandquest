extends Node
## Rules for the current character: stats, bag, gear, skills, mastery and life skills.
signal improved ## your level or what you wear changed
const AURA := 40.0 ## how near a friend has to be for your party skills to reach each other
const KEYS := 6  ## skill keys
const BARS := 2  ## and how many rows of them. Alt goes from one to the next
const BAG_SLOTS := 150 ## in each tab: equipment, consumables, valuables and cosmetics. Gems have a pouch with no end to it

## EXP for the next level. It climbs gently to level STEEP and faster from there, because dungeon tiers pay more and more.
const STEEP := 8.0
func exp_need(lv: int) -> int: return roundi(100.0 * pow(lv, 1.55) * pow(maxf(lv / STEEP, 1.0), 0.85))

func stats_for(p: Dictionary) -> Dictionary:
	var c: Dictionary = Classes.ALL[p.cls]
	var s := {}
	for k in Stats.ALL: s[k] = 0.0
	var add := func(d: Dictionary, k: float): for n in d: s[n] += d[n] * k
	add.call(c.base, 1.0)
	add.call(c.grow, p.level - 1)
	if p.get("job", ""): add.call(Jobs.ALL[p.job].mods, 1.0)
	for slot in p.equip: if p.equip[slot]: add.call(Items.stats_of(p.equip[slot]), 1.0)
	add.call(Outfits.bonus(p), 1.0)
	for id in p.skills: if Classes.SKILLS[id].type == "passive": add.call(Classes.SKILLS[id].mods, p.skills[id])
	var shared := auras(p)
	for id in shared: add.call(Classes.SKILLS[id].mods, shared[id])
	add.call(p.get("elixirs", {}), 1.0)
	for b in p.get("buffs", {}).values(): add.call(b.stats, 1.0)
	if p.get("blessings", {}): add.call(Devotion.stats(p), 1.0)
	add.call(Worship.stats(), 1.0)
	for k in ["atk", "def", "hp", "res"]: s[k] = roundf(s[k] * (1.0 + s[k + "Pct"] / 100.0))
	return s

## Every party skill reaching you, yours included: id -> rank. The best of each counts once.
func auras(p: Dictionary = Game.p) -> Dictionary:
	var out := {}
	for id in p.skills: if Classes.SKILLS[id].type == "party" and p.skills[id]: out[id] = p.skills[id]
	if not Game.player or p.get("id", "") != Game.p.get("id", ""): return out
	for peer in Net.allies:
		var a: Ally = Net.allies[peer]
		var c: Dictionary = Net.crew.get(peer, {})
		if c.get("aura", 0) > 0 and a.here and a.dead <= 0 and Combat.flat_dist(a.global_position, Game.player.global_position) < AURA: out[party_skill(c.cls)] = maxi(out.get(party_skill(c.cls), 0), c.aura)
	return out
static func party_skill(cls: String) -> String: return Classes.ALL[cls].skills.filter(func(id): return Classes.SKILLS[id].type == "party")[0]
var _felt := {}
## Friends come and go, so look again now and then.
func feel_auras() -> void:
	var now := auras()
	if now == _felt: return
	_felt = now
	recalc()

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
	Game.wards = Gems.sum(p.equip.keys().filter(func(k): return not (p.equip[k] and Items.ALL[p.equip[k].id].has("weapon"))).map(func(k): return p.equip[k]), true)
	p.hp = minf(p.hp, s.hp)
	p.res = minf(p.res, s.res)

## Shows or hides what you wear. It only changes how you look.
func conceal(slots: Array, on: bool) -> void:
	for s in slots:
		Game.p.hidden.erase(s)
		if on: Game.p.hidden.append(s)
	changed()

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
	return Items.ALL[w.id].weapon if w else Classes.of(p).weapons[0]

func gain_exp(n: int) -> void:
	var p := Game.p
	p.exp += n
	var up := false
	var gained := 0
	while p.exp >= exp_need(p.level):
		p.exp -= exp_need(p.level)
		p.level += 1
		p.sp += Jobs.points_at(p.level)
		gained += Jobs.points_at(p.level)
		up = true
	if up:
		recalc()
		p.hp = Game.stats.hp
		p.res = Game.stats.res
		improved.emit()
		Sfx.play("level")
		Game.banner.emit("Level %d" % p.level, "+%d skill point%s. Health and energy restored" % [gained, "" if gained == 1 else "s"], Color("#ffe08a"))

# ---------- Bag ----------
func same(a: Dictionary, b: Dictionary) -> bool: return a.id == b.id and a.get("plus", 0) == b.get("plus", 0) and a.get("gems", []) == b.get("gems", [])

## Slots used in one tab of the bag.
func used(tab: String) -> int: return Game.p.bag.reduce(func(t, b): return t + int(Items.ALL[b.id].tab == tab), 0)
## True if a new stack of this item has nowhere to go.
func full(id: String) -> bool: return not Items.ALL[id].tab in Items.LOOSE and used(Items.ALL[id].tab) >= BAG_SLOTS

func find(inst: Dictionary) -> Variant:
	for b in Game.p.bag: if same(b, inst): return b
	return null

func add_item(id: String, n := 1, plus := 0, gems := []) -> bool:
	var b: Variant = find({"id": id, "plus": plus, "gems": gems})
	if b:
		b.n += n
		return true
	if full(id): return false
	var stack := {"id": id, "n": n, "plus": plus}
	if gems: stack.gems = gems.duplicate(true)
	Game.p.bag.append(stack)
	return true
## Puts one piece of gear in the bag, sockets and all.
func stow(it: Dictionary) -> bool: return add_item(it.id, 1, it.get("plus", 0), it.get("gems", []))

func remove_item(inst: Dictionary, n := 1) -> bool:
	var b: Variant = find(inst)
	if b == null or b.n < n: return false
	b.n -= n
	if b.n <= 0: Game.p.bag.erase(b)
	if Items.ALL[inst.id].has("pet") and Game.p.pet == inst.id and not count(inst.id): # sold it, or gave it to a friend
		Game.p.pet = ""
		if Game.player: Game.player.walk_pet()
		Net.share_card()
	return true

func owns(id: String) -> bool: return count(id) > 0 or (Game.p.equip.values() + Game.p.get("spare", {}).values()).any(func(e): return e and e.id == id)

func count(id: String) -> int:
	var t := 0
	for b in Game.p.bag: if b.id == id and (not b.get("plus", 0) or id not in Items.RAW): t += b.n # better materials are kept apart
	return t

func has_mats(m: Dictionary) -> bool: return m.keys().all(func(id): return count(id) >= m[id])
func take_mats(m: Dictionary) -> void: for id in m: remove_item({"id": id, "plus": 0}, m[id])

# ---------- Gear ----------
func slots_for(id: String) -> Array:
	var d: Dictionary = Items.ALL[id]
	if d.slot == "ring": return ["ring1", "ring2", "ring3", "ring4"]
	if Game.p.get("job", "") == "gunslinger" and d.get("weapon", "") == "pistol": return ["main", "off"]
	return ["main", "off"] if d.get("offhand", false) else [d.slot]

func why_not(id: String) -> String:
	var d: Dictionary = Items.ALL[id]
	if d.has("classes") and not d.classes.has(Game.p.cls): return Classes.ALL[d.classes[0]].name + " only"
	if d.has("weapon") and not d.weapon in Classes.of(Game.p).weapons: return "%ss don't use a %s" % [Classes.title(Game.p), Classes.WEAPONS[d.weapon].label.to_lower()]
	if d.has("armor") and d.armor != Outfits.type_of(Game.p): return "%ss wear %s" % [Classes.ALL[Game.p.cls].name, Outfits.TYPES[Outfits.type_of(Game.p)].to_lower()]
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
	var it := Items.one(inst)
	if slot == "off" and e.get("main") and Classes.two_handed(e.main.id):
		Sfx.play("deny")
		Game.toast.emit("%s takes both hands. Press X to swap weapons first" % Items.ALL[e.main.id].name)
		return
	var old: Variant = e.get(slot)
	if slot == "main" and Classes.two_handed(it.id) and e.get("off"): # free the other hand
		if not stow(e.off):
			Sfx.play("deny")
			Game.toast.emit("Your equipment tab is full")
			return
		e.erase("off")
	if not remove_item(it): return
	if old and not stow(old):
		# Taking one from a stack can leave every bag slot occupied.
		stow(it)
		Sfx.play("deny")
		Game.toast.emit("Your equipment tab is full")
		return
	e[slot] = it
	Sfx.play("equip")
	changed()

func unequip(slot: String) -> void:
	var it: Variant = Game.p.equip.get(slot)
	if not it: return
	if not stow(it):
		Sfx.play("deny")
		Game.toast.emit("Your equipment tab is full")
		return
	Game.p.equip.erase(slot)
	Sfx.play("equip")
	changed()

## Uses up one of something. Returns false, and keeps it, if it would do nothing.
## Turns better materials into ordinary ones.
func work_down(inst: Dictionary, n := 1) -> bool:
	if inst.id not in Items.RAW or not inst.get("plus", 0) or (full(inst.id) and find({"id": inst.id}) == null): return false
	if not remove_item(inst, n): return false
	return add_item(inst.id, n * Items.WORTH[inst.plus])
func use_item(inst: Dictionary) -> bool:
	var d: Dictionary = Items.ALL[inst.id]
	var p := Game.p
	var held: Variant = find(inst)
	if held == null: return false
	if d.has("purse"):
		var got := open_purses([[inst.id, 1]])
		Sfx.play("coin")
		Game.toast.emit("%s: %s" % [d.name, Coins.text(got.total)])
		return true
	if d.has("elixir"):
		remove_item(inst)
		for k in d.elixir: p.elixirs[k] = p.elixirs.get(k, 0.0) + d.elixir[k]
		changed()
		Sfx.play("level")
		Game.banner.emit(d.name, Stats.summary(d.elixir) + ", for good", Items.color(inst.id))
		return true
	if d.has("pet"):
		p.pet = "" if p.pet == inst.id else inst.id
		if Game.player: Game.player.walk_pet()
		Net.share_card()
		Sfx.play("discover" if p.pet else "click")
		Game.toast.emit("%s comes along" % d.name if p.pet else "%s waits in your bag" % d.name)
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
	for k in ["hp", "res"]: if e.has(k): p[k] = minf(Game.stats[k], p[k] + e[k] * (0.5 if k == "hp" and Game.player and Game.player.ails.has("dark") else 1.0))
	Sfx.play("drink")
	return true

## Empties purses, given as [[id, how many], ...]. Returns {"total": coins, "each": [[id, how many, coins], ...]}.
func open_purses(list: Array) -> Dictionary:
	var out := {"total": 0, "each": []}
	for q in list:
		var d: Dictionary = Items.ALL[q[0]]
		if not d.has("purse") or not remove_item({"id": q[0], "plus": 0}, q[1]): continue
		var n := 0
		for i in q[1]: n += roundi(randi_range(d.purse[0], d.purse[1]) * purse_scale(Game.p.level) * (1.0 + Game.stats.coin / 100.0))
		out.total += n
		out.each.append([q[0], q[1], n])
	Game.p.coins += out.total
	if out.total: Game.coins_gained.emit(out.total)
	return out
## Every purse you're carrying, smallest first.
func purses() -> Array: return Items.ALL.keys().filter(func(id): return Items.ALL[id].has("purse") and count(id) > 0).map(func(id): return [id, count(id)])

## Purses keep up with you, so a small one still matters in the desert.
func purse_scale(lv: int) -> float: return 1.0 + lv * lv / 20.0

## Counts potions and meals down.
func wear_off(delta: float) -> void:
	var gone := []
	for k in Game.p.buffs:
		Game.p.buffs[k].left -= delta
		if Game.p.buffs[k].left <= 0: gone.append(k)
	for k in gone:
		Game.toast.emit((Game.p.buffs[k].name if Game.p.buffs[k].has("name") else Items.title(Game.p.buffs[k])) + " has worn off")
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
		Game.toast.emit("No second weapon. Pick one under Equipment, Main hand" if p.cls != "pirate" or p.job else "Your fists and pistol are both ready. Right click fires")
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
	if Game.player: Game.player._last_attack = -9.0 # a new weapon starts its own combo
	Sfx.play("equip")
	changed()
	return true

## Puts a weapon from the bag on your back.
func set_spare(inst: Dictionary) -> void:
	var p := Game.p
	var it := Items.one(inst)
	if not can_wear(it.id) or not Items.ALL[it.id].has("weapon") or Items.ALL[it.id].slot != "main" or not remove_item(it): return
	for k in ["main", "off"]:
		var old: Variant = p.spare.get(k)
		if old: stow(old)
	p.spare = {"main": it, "off": null}
	Sfx.play("equip")
	changed()

# ---------- Gems ----------
## The weapon behind an attack: "main", or "off" for a pirate's pistol and a thief's other dagger.
func arm(hand: String) -> Variant:
	var it: Variant = Game.p.equip.get(hand)
	return it if it and Items.ALL[it.id].has("weapon") else Game.p.equip.get("main")
## Which hand a light or heavy attack uses. Anyone with two weapons in hand uses the second for heavies.
func hand(heavy: bool) -> String:
	var o: Variant = Game.p.equip.get("off")
	return "off" if heavy and o and Items.ALL[o.id].has("weapon") else "main"
func elements(which := "main") -> Dictionary: return Gems.sum([arm(which)])

## Every piece that can hold gems: [{"it": the piece itself, "where": "equip", "spare" or "bag", "slot": ...}]
func settings() -> Array:
	var out := []
	for k in Items.SLOTS: if Game.p.equip.get(k) and Gems.fits(Game.p.equip[k].id): out.append({"it": Game.p.equip[k], "where": "equip", "slot": k})
	for k in ["main", "off"]: if Game.p.spare.get(k) and Gems.fits(Game.p.spare[k].id): out.append({"it": Game.p.spare[k], "where": "spare", "slot": k})
	for b in Game.p.bag: if Gems.fits(b.id): out.append({"it": b, "where": "bag", "slot": ""})
	return out

## Takes one piece out of its stack so it can be changed on its own. Returns null if there's no room.
func _single(it: Dictionary) -> Variant:
	if it.get("n", 1) <= 1: return it
	if full(it.id): return null
	it.n -= 1
	var alone := Items.one(it)
	alone.n = 1
	Game.p.bag.append(alone)
	return alone
## Puts a bag piece back with any others exactly like it. Returns the stack it ends up in.
func _restack(it: Dictionary) -> Dictionary:
	if not it.has("n"): return it
	for b in Game.p.bag:
		if is_same(b, it) or not same(b, it): continue
		b.n += it.n
		for i in Game.p.bag.size(): if is_same(Game.p.bag[i], it): Game.p.bag.remove_at(i); break
		return b
	return it

func socket_block(it: Dictionary) -> String:
	var n: int = it.get("gems", []).size()
	if n >= Gems.SOCKETS: return "It has all the sockets it can hold"
	var c := Gems.socket_cost(it.id, n)
	if Game.p.coins < c.coins: return "Not enough coins"
	if not has_mats(c.mats): return "Missing materials"
	return "Free an equipment slot first" if it.get("n", 1) > 1 and full(it.id) else ""
## The blacksmith's part. Returns the piece as it is now, or null.
func add_socket(it: Dictionary) -> Variant:
	if socket_block(it): return null
	var c := Gems.socket_cost(it.id, it.get("gems", []).size())
	var one: Variant = _single(it)
	if one == null: return null
	Game.p.coins -= c.coins
	take_mats(c.mats)
	if not one.has("gems"): one.gems = []
	one.gems.append({})
	Sfx.play("socket")
	changed()
	return _restack(one)

## Sets a cut gem in socket `i`, and gives back the one that was there. Returns the piece as it is now, or null.
func set_gem(it: Dictionary, i: int, gem: Dictionary) -> Variant:
	if i < 0 or i >= it.get("gems", []).size() or not Gems.is_cut(gem.id) or find(gem) == null: return null
	var one: Variant = _single(it)
	if one == null: return _no_room()
	var old: Dictionary = one.gems[i]
	remove_item({"id": gem.id, "plus": gem.plus})
	if old and not add_item(old.id, 1, old.plus):
		add_item(gem.id, 1, gem.plus)
		_restack(one)
		return _no_room()
	one.gems[i] = {"id": gem.id, "plus": gem.plus}
	Sfx.play("inlay")
	changed()
	return _restack(one)
## Takes the gem out of socket `i`, unharmed.
func pry(it: Dictionary, i: int) -> Variant:
	if i < 0 or i >= it.get("gems", []).size() or not it.gems[i]: return null
	var one: Variant = _single(it)
	if one == null: return _no_room()
	if not add_item(one.gems[i].id, 1, one.gems[i].plus):
		_restack(one)
		return _no_room()
	one.gems[i] = {}
	Sfx.play("unseat")
	changed()
	return _restack(one)
func _no_room() -> Variant:
	Sfx.play("deny")
	Game.toast.emit("Your bag is full")
	return null

## Cuts a raw gem to the best quality your level allows.
func cut_gem(id: String) -> bool:
	var q := Gems.best(Game.p.life.gemcutting.lv)
	if not count(id) or not Items.ALL.has("cut_" + id): return false
	var last := count(id) == 1
	if not last and full("cut_" + id) and find({"id": "cut_" + id, "plus": q}) == null:
		_no_room()
		return false
	remove_item({"id": id})
	add_item("cut_" + id, 1, q)
	gain_life("gemcutting", Gems.exp_for(id, Game.p.life.gemcutting.lv))
	return true

# ---------- Skills ----------
func learn(id: String) -> void:
	var p := Game.p
	var r: int = p.skills.get(id, 0)
	if p.sp <= 0 or r >= Classes.cap(id):
		Sfx.play("deny")
		return
	p.sp -= 1
	p.skills[id] = r + 1
	if Classes.bindable(id) and r == 0 and not p.binds.has(id) and p.binds.has(""): p.binds[p.binds.find("")] = id
	Sfx.play("rank")
	if Classes.mastered(id, r + 1): Game.banner.emit("%s mastered" % Classes.SKILLS[id].name, "It is now %s" % Classes.SKILLS[id].master.name, Color("#ffd23d"))
	changed()

## What's on a key, counting on into the second row.
func bound(i: int) -> String: return Game.p.binds[i] if i < Game.p.binds.size() else ""
func bind(id: String, i: int) -> void:
	var b: Array = Game.p.binds
	var was := b.find(id)
	if was == i: b[i] = ""
	else:
		if was >= 0: b[was] = b[i]
		b[i] = id
	Sfx.play("click")

# ---------- Advancement ----------
## Takes a tier 2 class, for good. Hands over its weapon and first skill, and puts away anything it can't hold.
func advance(job: String) -> bool:
	var p := Game.p
	if not Jobs.ready(p) or not Jobs.ALL.has(job) or Jobs.ALL[job].from != p.cls: return false
	var q: Dictionary = Jobs.ALL[job]
	p.job = job
	var old := []
	for rack in [p.equip, p.spare]:
		for s in ["main", "off"]:
			var it: Variant = rack.get(s)
			if not it or (rack == p.equip and s == "off" and not Items.ALL[it.id].has("weapon") and not Classes.two_handed(q.gift[0])): continue
			old.append(it)
			rack.erase(s)
	p.equip.main = {"id": q.gift[0], "plus": 0}
	if q.gift.size() > 1: p.equip.off = {"id": q.gift[1], "plus": 0}
	p.spare = {}
	for it in old: # the first one that still suits goes on your back
		if job != "gunslinger" and not p.spare and Items.ALL[it.id].get("weapon", "") in q.weapons: p.spare = {"main": it, "off": null}
		else: # nothing is ever lost, even with a full bag
			var stack: Variant = find(it)
			if stack: stack.n += 1
			else: p.bag.append(Items.one(it).merged({"n": 1}))
	if not p.spare and job != "gunslinger": p.spare = {"main": {"id": q.gift[0], "plus": 0}, "off": null} # everybody carries a second one, for other gems
	var first: String = q.skills[0]
	p.skills[first] = 1
	if p.binds.has(""): p.binds[p.binds.find("")] = first
	changed()
	p.hp = Game.stats.hp
	p.res = Game.stats.res
	if Game.player: Game.player.reload(true)
	Net.share_card()
	Sfx.play("level")
	Game.banner.emit("You are a %s" % q.name, "%s, and a new skill: %s" % [Items.ALL[q.gift[0]].name, Classes.SKILLS[first].name], Color(q.color))
	Game.save()
	return true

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
	if skill in Life.GROUPS.Crafting: n = roundi(n * (1.0 + Devotion.perk("craft")))
	n = roundi(n * (1.0 + Worship.perk("lesson")))
	l.exp += n
	while l.exp >= Life.need(l.lv):
		l.exp -= Life.need(l.lv)
		l.lv += 1
		Sfx.play("rank")
		Game.banner.emit("%s %d" % [Life.ALL[skill].name, l.lv], "Life skill level up", Color.WHITE)
