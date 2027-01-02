class_name Devotion
## The Devotion skill. Offer bones and coins at an Offering Well, and every few levels a new blessing answers.
## What a monster leaves behind follows from its tags: see Monsters.TAGS.

## Tag -> what the bestiary calls it, and the bones it leaves. A monster leaves the bones of its first tag that has any.
const KINDS := {
	"slime": {"name": "Slime", "bone": "gel_bones"},
	"beast": {"name": "Beast", "bone": "beast_bones"},
	"bird": {"name": "Winged", "bone": "hollow_bones"},
	"demihuman": {"name": "Demi-Human", "bone": "demihuman_bones"},
	"insect": {"name": "Insectoid", "bone": "carapace"},
	"plant": {"name": "Plant", "bone": "heartroot"},
	"construct": {"name": "Construct", "bone": "hollow_core"},
	"undead": {"name": "Undead", "bone": "cursed_bones"},
	"mythic": {"name": "Mythic", "bone": "ancient_bones"},
	"dragon": {"name": "Dragon", "bone": "dragon_bones"},
	"sacred": {"name": "Sacred", "bone": "sacred_bones"},
	"serpent": {"name": "Serpent"},
	"spirit": {"name": "Spirit"},
}
## Devotion XP for one, and the monster level at which there's exactly one to find. Every STEP levels past that leaves another.
const BONES := {
	"gel_bones": [5, 1], "beast_bones": [12, 3], "demihuman_bones": [18, 5], "hollow_core": [30, 5], "heartroot": [32, 8], "hollow_bones": [42, 11],
	"carapace": [48, 12], "cursed_bones": [70, 8], "ancient_bones": [90, 14], "dragon_bones": [110, 17], "sacred_bones": [80, 21],
}
const STEP := 6
const BOSS := 6          ## a boss has this many times as many
const COPPER := 100      ## this much money is worth 1 XP
const LASTS := 600.0     ## seconds a blessing stays with you
const WAIT := 300.0      ## seconds from asking until you can ask for the same one again

## "stats" go in with everything else you wear and drink. "perks" are looked up where they matter, with perk(). "bane" is more damage to those tags.
const BLESSINGS := {
	"traveler": {"name": "Traveler's Stride", "level": 1, "sort": "Body", "stats": {"speed": 6.0}},
	"lightheart": {"name": "Light Heart", "level": 3, "sort": "Body", "stats": {"jump": 15.0}},
	"timber": {"name": "Grace of Timber", "level": 5, "sort": "Work", "perks": {"speed:lumberjacking": 0.2, "double:lumberjacking": 0.08}},
	"stone": {"name": "Grace of Stone", "level": 7, "sort": "Work", "perks": {"speed:mining": 0.2, "double:mining": 0.08}},
	"tide": {"name": "Grace of Still Water", "level": 9, "sort": "Work", "perks": {"speed:fishing": 0.2, "double:fishing": 0.08}},
	"meadow": {"name": "Grace of the Meadow", "level": 11, "sort": "Work", "perks": {"speed:foraging": 0.2, "double:foraging": 0.08}},
	"hearth": {"name": "Hearthlight", "level": 13, "sort": "Battle", "stats": {"hpRegen": 5.0, "resRegen": 3.0}},
	"bulwark": {"name": "Bulwark", "level": 15, "sort": "Battle", "stats": {"defPct": 10.0}},
	"palm": {"name": "Open Palm", "level": 17, "sort": "Fortune", "stats": {"coin": 15.0}},
	"grave": {"name": "Gravedigger's Nose", "level": 19, "sort": "Work", "perks": {"speed:digging": 0.2, "double:digging": 0.1}},
	"candle": {"name": "Scholar's Candle", "level": 21, "sort": "Fortune", "stats": {"exp": 10.0}},
	"arm": {"name": "Righteous Arm", "level": 23, "sort": "Battle", "stats": {"atkPct": 6.0}},
	"deep": {"name": "Breath of the Deep", "level": 25, "sort": "Body", "perks": {"lungs": 1.0, "swim": 0.3}},
	"artisan": {"name": "Artisan's Calm", "level": 27, "sort": "Work", "perks": {"craft": 0.2}},
	"hush": {"name": "Hushed Steps", "level": 29, "sort": "Body", "stats": {"quiet": 20.0}},
	"footing": {"name": "Sure Footing", "level": 31, "sort": "Body", "stats": {"rollCd": 20.0}, "perks": {"trap": 0.35}},
	"eye": {"name": "Clear Sight", "level": 33, "sort": "Battle", "stats": {"crit": 5.0}},
	"heart": {"name": "Great Heart", "level": 36, "sort": "Battle", "stats": {"hpPct": 10.0}},
	"ossuary": {"name": "Keeper of the Ossuary", "level": 39, "sort": "Fortune", "perks": {"bones": 0.35}},
	"hands": {"name": "Quick Hands", "level": 42, "sort": "Battle", "stats": {"atkSpeed": 6.0}},
	"fortune": {"name": "Fortune's Ear", "level": 45, "sort": "Fortune", "stats": {"find": 15.0}},
	"wilds": {"name": "Oath Against the Wild", "level": 48, "sort": "Battle", "bane": ["beast", "bird", "insect", "plant", "slime"], "by": 0.1},
	"exorcist": {"name": "Exorcist's Oath", "level": 51, "sort": "Battle", "bane": ["demihuman", "undead", "construct", "mythic", "dragon", "sacred"], "by": 0.1},
	"thirst": {"name": "Red Communion", "level": 55, "sort": "Battle", "stats": {"lifesteal": 2.0}},
	"guardian": {"name": "Guardian Spirit", "level": 60, "sort": "Battle", "perks": {"spare": 0.3}},
}
const SORTS := ["Battle", "Body", "Work", "Fortune"]
## How a perk reads. The number is a percentage.
const PERKS := {"lungs": "+%d%% breath underwater", "swim": "+%d%% swimming speed", "craft": "+%d%% crafting XP, all four trades", "trap": "Traps hurt %d%% less", "bones": "%d%% chance of twice the bones", "spare": "Once, a killing blow leaves you at %d%% health instead. That ends the blessing"}

# ---------- Bones ----------
static func bone_of(mob: String) -> String:
	for t in Monsters.TAGS.get(mob, []): if KINDS[t].has("bone"): return KINDS[t].bone
	return "beast_bones"
## How many of them one this strong leaves.
static func pile(mob: String, level: int) -> int:
	return (1 + maxi(0, level - BONES[bone_of(mob)][1]) / STEP) * (BOSS if Monsters.ALL[mob].has("boss") else 1)
static func worth(id: String) -> int: return BONES[id][0] if BONES.has(id) else 0
static func held() -> Array: return BONES.keys().filter(func(id): return Hero.count(id) > 0)

## Gives up to `n` of one kind to the well. Returns the XP.
static func offer(id: String, n: int) -> int:
	n = mini(n, Hero.count(id))
	if n < 1 or not BONES.has(id) or not Hero.remove_item({"id": id}, n): return 0
	Game.p.given[id] = Game.p.given.get(id, 0) + n
	return _learn(worth(id) * n)
static func offer_all() -> int: return held().reduce(func(t, id): return t + offer(id, Hero.count(id)), 0)
## Coins are slower, but there's no end of them. Only whole XP is taken, so nothing is lost to rounding.
static func tithe(copper: int) -> int:
	var xp := mini(copper, Game.p.coins) / COPPER
	if xp < 1: return 0
	Game.p.coins -= xp * COPPER
	Game.p.given.coins = Game.p.given.get("coins", 0) + xp * COPPER
	return _learn(xp)
static func _learn(xp: int) -> int:
	var was := level()
	Hero.gain_life("devotion", xp)
	var new := BLESSINGS.keys().filter(func(id): return BLESSINGS[id].level > was and BLESSINGS[id].level <= level())
	if new: Game.banner.emit("Devotion %d" % level(), "New blessing%s: %s" % ["" if new.size() == 1 else "s", ", ".join(new.map(func(id): return BLESSINGS[id].name))], Color("#ffe9a8"))
	Hero.recalc() # the ones you have may have grown
	return xp

# ---------- Blessings ----------
static func level() -> int: return Game.p.life.devotion.lv
static func known(id: String) -> bool: return level() >= BLESSINGS[id].level
static func active(id: String) -> bool: return Game.p.get("blessings", {}).has(id)
static func left(id: String) -> float: return Game.p.blessings.get(id, 0.0)
static func wait(id: String) -> float: return Game.p.vigils.get(id, 0.0)
static func ready(id: String) -> bool: return known(id) and wait(id) <= 0
## They grow by a tenth for every 10 levels you're past them, up to half again.
static func power(id: String, lv := -1) -> float: return 1.0 + 0.1 * clampi(((level() if lv < 0 else lv) - BLESSINGS[id].level) / 10, 0, 5)

static func ask(id: String) -> bool:
	if not BLESSINGS.has(id) or not ready(id): return false
	_grant(id)
	_settle()
	return true
## Every one that's ready. Returns how many that was.
static func ask_all() -> int:
	var n := 0
	for id in BLESSINGS: if ready(id):
		_grant(id)
		n += 1
	if n: _settle()
	return n
static func _grant(id: String) -> void:
	Game.p.blessings[id] = LASTS
	Game.p.vigils[id] = WAIT
static func _settle() -> void:
	Hero.changed()
	Sfx.play("rank")
	if Game.player: Game.fx.burst(Game.player.global_position + Vector3.UP * 0.4, ["#ffe9a8", "#ffffff", "#a8e8ff"], 30, {"grav": -1.5, "speed": 1.6, "up": 3.0, "life": 1.1, "size": 0.14})

## Time passing. The wait goes by even after the blessing has.
static func tick(delta: float) -> void:
	var p := Game.p
	for id in p.vigils.keys():
		p.vigils[id] -= delta
		if p.vigils[id] <= 0: p.vigils.erase(id)
	var gone := []
	for id in p.blessings.keys():
		p.blessings[id] -= delta
		if p.blessings[id] > 0: continue
		p.blessings.erase(id)
		gone.append(BLESSINGS[id].name)
	if gone.is_empty(): return
	Game.toast.emit(gone[0] + " fades" if gone.size() == 1 else "%d blessings fade" % gone.size())
	Hero.changed()

## Everything your blessings add to your stats.
static func stats(p: Dictionary) -> Dictionary:
	var out := {}
	for id in p.get("blessings", {}):
		var k := power(id, p.life.devotion.lv)
		for s in BLESSINGS[id].get("stats", {}): out[s] = out.get(s, 0.0) + BLESSINGS[id].stats[s] * k
	return out
## Everything else they do. 0 if nothing is helping.
static func perk(key: String) -> float:
	var t := 0.0
	for id in Game.p.get("blessings", {}): t += BLESSINGS[id].get("perks", {}).get(key, 0.0) * power(id)
	return t
## How much harder you hit this one.
static func bane(mob: String) -> float:
	var t := 1.0
	for id in Game.p.get("blessings", {}):
		if BLESSINGS[id].has("bane") and BLESSINGS[id].bane.any(func(k): return k in Monsters.TAGS.get(mob, [])): t += BLESSINGS[id].by * power(id)
	return t
## Guardian Spirit, when you'd otherwise fall. Returns the share of health you're left with, or 0.
static func spare() -> float:
	var k := minf(0.5, perk("spare"))
	if k > 0:
		Game.p.blessings.erase("guardian")
		Hero.changed()
	return k

static func describe(id: String) -> String:
	var b: Dictionary = BLESSINGS[id]
	var k := power(id)
	var out := []
	if b.has("stats"):
		var d := {}
		for s in b.stats: d[s] = b.stats[s] * k
		out.append(Stats.summary(d))
	for q in b.get("perks", {}):
		var pct := roundi(b.perks[q] * k * 100)
		if q.begins_with("speed:"): out.append("%s %d%% faster" % [Life.ALL[q.get_slice(":", 1)].name, pct])
		elif q.begins_with("double:"): out.append("+%d%% chance of a double haul" % pct)
		else: out.append(PERKS[q] % pct)
	if b.has("bane"): out.append("+%d%% damage to %s" % [roundi(b.by * k * 100), ", ".join(b.bane.map(func(t): return KINDS[t].name))])
	return ". ".join(out)
static func clock(sec: float) -> String: return "%d:%02d" % [ceili(sec) / 60, ceili(sec) % 60]

## Keeps only what makes sense, for saves and older characters.
static func clean(d: Dictionary) -> void:
	for q in [["blessings", LASTS], ["vigils", WAIT]]:
		var ok := {}
		for id in d.get(q[0], {}): if BLESSINGS.has(id): ok[id] = clampf(float(d[q[0]][id]), 0.0, q[1])
		d[q[0]] = ok
	if not d.has("given"): d.given = {}
