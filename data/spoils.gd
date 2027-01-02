class_name Spoils
## What a dungeon's last chest holds, and what each of its five tiers is worth. Everyone in the party opens a chest of their own and
## rolls for themselves. Each item below rolls separately, so one clear can turn up several of them, or none.
const TIERS := 5
const NUMERALS := ["I", "II", "III", "IV", "V"]
## By tier. Higher tiers mostly pay in coins, EXP and better weapons. The odds only creep up, so an easy run is never a waste.
const RARE := [1.0, 1.06, 1.12, 1.18, 1.25]
const EXP := [1.0, 1.15, 1.3, 1.5, 1.75]
const COINS := [1.0, 1.25, 1.5, 1.8, 2.2]

const PIECE := 0.06     ## for each of the five armor pieces in your type
const WEAPON := 0.12    ## shared between the kinds you can hold
const ELIXIR := 0.02    ## one permanent stat, any of them
const TABLE := {
	"warren": {"treasure": [["gold_tooth", 0.10], ["stolen_regalia", 0.035], ["grubtooth_idol", 0.01]], "pet": ["nibs", 0.012], "stickers": [["boom_town", 0.02], ["chief_of_everything", 0.012], ["warren_royalty", 0.006]]},
	"tomb": {"treasure": [["funeral_mask", 0.10], ["star_lapis", 0.035], ["heart_of_the_king", 0.01]], "pet": ["riddlet", 0.012], "stickers": [["plague_of_shinies", 0.02], ["weighed_and_found_awesome", 0.012], ["eternal_sunrise", 0.006]]},
	"jianmu": {"treasure": [["imperial_seal", 0.10], ["dragon_pearl", 0.035], ["tear_of_nuwa", 0.01]], "pet": ["noodle", 0.012], "stickers": [["many_happy_returns", 0.02], ["koi_to_the_city", 0.012], ["mandate_of_heaven", 0.006]]},
}

## What gets up after the last boss of the highest tier, and what it alone can give you. It also rolls the dungeon's own chest again,
## with much better odds. Everything goes straight in your bag.
const ENCORE := {
	"warren": {"boss": "deathless_chieftain", "pet": ["mortimer", 0.05], "stickers": [["over_my_dead_body", 0.10], ["ghostlight", 0.05]]},
	"tomb": {"boss": "sunken_king", "pet": ["kinglet", 0.05], "stickers": [["royally_late", 0.10], ["total_eclipse", 0.05]]},
	"jianmu": {"boss": "gonggong", "pet": ["puddle", 0.05], "stickers": [["high_tide", 0.10], ["sky_is_falling", 0.05]]},
}
const ENCORES := ["deathless_chieftain", "sunken_king", "gonggong"]
const ENCORE_LUCK := 25.0  ## for its own rare drops: 1 in 20, and 1 in 100
const ENCORE_CHEST := 2.5  ## and for everything the chest can hold
static func encore(boss: String) -> void:
	var dungeon := WorldMap.id
	if not ENCORE.has(dungeon) or ENCORE[dungeon].boss != boss: return
	var t: Dictionary = ENCORE[dungeon]
	var luck: float = 1.0 + Game.stats.find / 100.0
	var haul := []
	for q in table(dungeon, TIERS): if randf() < q.rate * ENCORE_CHEST * luck:
		var id: String = q.id if q.kind != "elixir" else Treasure.elixirs().pick_random()
		haul.append({"kind": q.kind, "sticker": id, "n": 1, "first": Stickers.owned(id) == 0} if q.kind == "sticker" else {"kind": q.kind, "id": id, "n": 1, "plus": plus(TIERS) if q.kind == "weapon" else 0, "first": not Hero.owns(id)})
	if randf() < t.pet[1] * luck: haul.push_front({"kind": "pet", "id": t.pet[0], "n": 1, "first": not Hero.owns(t.pet[0])})
	for q in t.stickers: if randf() < q[1] * luck: haul.push_front({"kind": "sticker", "sticker": q[0], "n": 1, "first": Stickers.owned(q[0]) == 0})
	haul.append({"kind": "box", "id": WorldMap.info(dungeon).BOX, "n": 2})
	var c := roundi(coins(dungeon, TIERS) * 2.0 * randf_range(0.9, 1.1) * (1.0 + Game.stats.coin / 100.0))
	for h in haul: Delve.take(h)
	Game.p.coins += c
	Game.save()
	Game.after(2.6, func(): Game.haul_opened.emit({"dungeon": dungeon, "tier": TIERS, "haul": haul, "coins": c, "exp": Monsters.of(boss).exp, "why": ["%s is down for good" % Monsters.ALL[boss].name], "time": Game.delve.clock if Game.delve else 0.0}))

## The better odds of the tier you're in, for everything monsters drop there.
static func luck() -> float: return RARE[WorldMap.tier - 1] if WorldMap.tier else 1.0
static func level(dungeon: String, tier: int) -> int: return WorldMap.info(dungeon).LEVELS[tier - 1]
static func coins(dungeon: String, tier: int) -> int:
	var l := level(dungeon, tier)
	return roundi((100 + 60 * l * l) * COINS[tier - 1])
static func xp(dungeon: String, tier: int) -> int: return roundi(Monsters.usual(level(dungeon, tier), 4) * 14 * EXP[tier - 1])
## Weapons come already upgraded in the higher tiers.
static func plus(tier: int) -> int: return tier - 1

static func outfit(dungeon: String, type: String) -> String:
	for k in Outfits.SETS: if Outfits.SETS[k].get("from", "") == dungeon and Outfits.SETS[k].type == type: return k
	return ""
## Every weapon from this dungeon that someone can hold.
static func weapons(dungeon: String, who := {}) -> Array:
	var boss: String = WorldMap.info(dungeon).HOARDS[0].boss
	return Items.ALL.keys().filter(func(k): return Items.ALL[k].get("hoard", "") == boss and (who.is_empty() or (who.cls in Items.ALL[k].classes and Items.ALL[k].weapon in Classes.of(who).weapons)))

## Everything the chest can roll for this character: [{"kind", "id", "rate"}]. "elixir" has no id, because any of them can turn up.
static func table(dungeon: String, tier: int, who := {}) -> Array:
	var p: Dictionary = who if who else Game.p
	var t: Dictionary = TABLE[dungeon]
	var k: float = RARE[tier - 1]
	var out := []
	var arms := weapons(dungeon, p)
	for id in arms: out.append({"kind": "weapon", "id": id, "rate": WEAPON / arms.size() * k})
	for slot in Outfits.SLOTS: out.append({"kind": "armor", "id": Outfits.id_of(outfit(dungeon, Outfits.type_of(p)), slot), "rate": PIECE * k})
	for q in t.treasure: out.append({"kind": "treasure", "id": q[0], "rate": q[1] * k})
	out.append({"kind": "elixir", "id": "", "rate": ELIXIR * k})
	out.append({"kind": "pet", "id": t.pet[0], "rate": t.pet[1] * k})
	for q in t.stickers: out.append({"kind": "sticker", "id": q[0], "rate": q[1] * k})
	return out
## Rolls it. `find` is the character's bonus to rare finds, in percent.
static func roll(dungeon: String, tier: int, find := 0.0) -> Array:
	var got := table(dungeon, tier).filter(func(q): return randf() < q.rate * (1.0 + find / 100.0))
	for q in got: if q.kind == "elixir": q.id = Treasure.elixirs().pick_random()
	return got

static func percent(rate: float) -> String:
	var n := rate * 100.0
	return ("%.1f%%" % n if n >= 1 else "%.2f%%" % n) if n < 99.5 else "Always"

# ---------- Agility courses ----------
## What a treasure along the way holds, before Agility: coins, and one pick from "loot" ([item, weight, fewest, most]).
## The vault has more coins, three picks, and its own chances at something rare. Agility adds coins, picks and luck: see Life.
const COURSES := {
	"course": {"exp": 160, "per_cache": 20, "cache": [700, 1400], "vault": [5000, 7500],
		"loot": [["sunsteel_ore", 12, 2, 5], ["turquoise", 10, 2, 4], ["ironpalm_log", 9, 2, 5], ["ember_aloe", 9, 2, 4], ["greater_potion", 13, 1, 2], ["greater_tonic", 9, 1, 2], ["purse_small", 12, 1, 2], ["purse_moderate", 9, 1, 1], ["cracked_canopic", 9, 1, 2], ["gem", 3, 1, 1], ["purse_big", 2, 1, 1], ["lapis_scarab", 1.2, 1, 1]],
	"rare": [["tomb_box", 0.25], ["funeral_mask", 0.05], ["elixir", 0.012], ["star_lapis", 0.012]]},
	"canopy": {"exp": 620, "per_cache": 70, "cache": [6000, 12000], "vault": [60000, 95000],
		"loot": [["raw_jade", 12, 2, 5], ["cinnabar", 10, 2, 4], ["bamboo_log", 9, 2, 5], ["camphor_log", 8, 2, 4], ["spirit_ginseng", 8, 2, 4], ["spirit_potion", 13, 1, 3], ["spirit_tonic", 10, 1, 3], ["purse_moderate", 10, 1, 3], ["purse_big", 8, 1, 1], ["celadon_bowl", 7, 1, 2], ["gem", 4, 1, 1], ["purse_huge", 1, 1, 1]],
		"rare": [["jianmu_box", 0.25], ["imperial_seal", 0.05], ["elixir", 0.015], ["dragon_pearl", 0.01]]},
}
static func prizes() -> Dictionary: return COURSES.get(WorldMap.id, COURSES.course)
static func _picks(n: int) -> Array:
	var out := []
	for i in n:
		var q := Stickers._draw(prizes().loot)
		out.append([q.id, q.n])
	return out
static func cache(lv: int) -> Dictionary:
	return {"coins": roundi(randf_range(prizes().cache[0], prizes().cache[1]) * Life.haul(lv)), "loot": _picks(1 + int(randf() < Life.extra(lv)))}
## Opens the vault: EXP for the climb, and everything in it.
static func vault(d: Delve) -> Dictionary:
	var lv: int = Game.p.life.agility.lv
	var haul := []
	for q in prizes().rare: if randf() < q[1] * Life.haul(lv): haul.append({"kind": "treasure", "id": q[0] if q[0] != "elixir" else Treasure.elixirs().pick_random(), "n": 1})
	for q in _picks(3 + int(randf() < Life.extra(lv)) + int(randf() < Life.extra(lv) * 0.5)):
		var same := haul.filter(func(h): return h.id == q[0])
		if same: same[0].n += q[1]
		else: haul.append({"kind": "always", "id": q[0], "n": q[1]})
	var coins := roundi(randf_range(prizes().vault[0], prizes().vault[1]) * Life.haul(lv))
	var xp: int = prizes().exp + prizes().per_cache * d.found.size()
	for h in haul: Delve.take(h)
	Game.p.coins += coins
	var mine: Dictionary = Game.p.delves.get(WorldMap.id, {"clears": 0, "best": 0.0})
	mine.clears += 1
	mine.best = d.clock if mine.best <= 0 else minf(mine.best, d.clock)
	Game.p.delves[WorldMap.id] = mine
	Hero.gain_life("agility", xp)
	Game.save()
	return {"dungeon": WorldMap.id, "tier": 0, "haul": haul, "coins": coins, "exp": xp, "why": ["%d of %d treasures found" % [d.found.size(), d.info.CACHES]], "time": d.clock}
