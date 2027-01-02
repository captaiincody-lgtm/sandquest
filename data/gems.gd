class_name Gems
## Gems, the elements they carry, how well they can be cut, and where they turn up.
## A raw gem is an item with the gem's own id. A cut one is "cut_" + id, and its "plus" is the quality, 0 for Poor.

## Every element, in the order synergy keys use. "letter" is its place in those keys and "ail" the mark it leaves on whatever it hits.
const ELEMENTS := {
	"water": {"name": "Water", "letter": "W", "gem": "sapphire", "color": "#4f9dff", "ail": "Soaked", "does": "Lightning and ice hurt it 30% more for 5 seconds.", "bites": "Your energy returns half as fast."},
	"ice": {"name": "Ice", "letter": "I", "gem": "aquamarine", "color": "#8fe9ff", "ail": "Chilled", "does": "Slows it for 2.5 seconds. The fourth hit in a row freezes it solid.", "bites": "You move a quarter slower."},
	"earth": {"name": "Earth", "letter": "E", "gem": "tigers_eye", "color": "#d39a4a", "ail": "Cracked", "does": "Ordinary damage hurts it 15% more for 5 seconds.", "bites": "Your defense drops by a fifth."},
	"poison": {"name": "Poison", "letter": "P", "gem": "emerald", "color": "#7ddc4a", "ail": "Poisoned", "does": "Eats at it for 6 seconds, and builds up to 5 times.", "bites": "Your health drains for a while."},
	"fire": {"name": "Fire", "letter": "F", "gem": "ruby", "color": "#ff7a3a", "ail": "Burning", "does": "Burns for another 80% of the fire damage over 4 seconds.", "bites": "You burn for a few seconds."},
	"air": {"name": "Air", "letter": "A", "gem": "diamond", "color": "#e4fff4", "ail": "Buffeted", "does": "Throws it back, and it attacks a third less often for 4 seconds.", "bites": "You're thrown back."},
	"lightning": {"name": "Lightning", "letter": "L", "gem": "topaz", "color": "#ffe14a", "ail": "Shocked", "does": "Jumps to one more enemy nearby for half damage, and sometimes stuns.", "bites": "Some of your energy is knocked out of you."},
	"dragon": {"name": "Dragon", "letter": "D", "gem": "dragonstone", "color": "#ff4a6e", "ail": "Bleeding", "does": "Bleeds for the full dragon damage again over 4 seconds, twice as fast while it moves. Nothing resists it.", "bites": "You bleed, faster while you run."},
	"dark": {"name": "Dark", "letter": "K", "gem": "onyx", "color": "#a56bff", "ail": "Cursed", "does": "Everything hurts it 12% more for 5 seconds.", "bites": "Healing does half as much for you."},
	"holy": {"name": "Holy", "letter": "H", "gem": "opal", "color": "#fff0a8", "ail": "Judged", "does": "It hits 15% softer for 5 seconds, and you heal for a tenth of the holy damage.", "bites": "Your attacks are 15% weaker."},
}
static func order() -> Array: return ELEMENTS.keys()
static func ink(element: String) -> Color: return Color(ELEMENTS[element].color)
static func ink_name(element: String) -> String: return ELEMENTS[element].color

## One quality every 5 levels of Gemcutting, from level 1 to 100.
const QUALITY := ["Poor", "Chipped", "Rough", "Cloudy", "Fair", "Clear", "Polished", "Fine", "Choice", "Brilliant", "Pristine", "Flawless", "Exquisite", "Radiant", "Perfect", "Royal", "Imperial", "Mythic", "Celestial", "Stellar", "Planetary"]
const DAMAGE := 3.0   ## what a Poor gem adds to each hit of a weapon
const WARD := 3.0     ## and to resistance in a piece of armor
static func best(lv: int) -> int: return clampi(floori(lv / 5.0), 0, QUALITY.size() - 1)
static func level_for(q: int) -> int: return maxi(1, q * 5)
## How many times a Poor gem this one is worth. Planetary stands well clear of everything below it, at 50.
static func might(q: int) -> float: return 50.0 if q >= QUALITY.size() - 1 else 1.0 + 29.0 * pow(q / 19.0, 1.5)
## Holy and dark stones turn up half as often as the rest, and are worth nearly two of them.
const STRONGER := {"holy": 1.75, "dark": 1.75}
static func damage(q: int, e := "") -> int: return roundi(DAMAGE * might(q) * STRONGER.get(e, 1.0))
static func ward(q: int, e := "") -> int: return roundi(WARD * might(q) * STRONGER.get(e, 1.0))
## Share of an element's damage that gets through this much resistance.
static func through(resist: float) -> float: return 100.0 / (100.0 + maxf(0.0, resist))

## Element of a raw or cut gem, or "".
static func element(id: String) -> String: return Items.ALL[id].get("element", "") if Items.ALL.has(id) else ""
static func is_cut(id: String) -> bool: return id.begins_with("cut_")
static func raw() -> Array: return order().map(func(e): return ELEMENTS[e].gem)

# ---------- Cutting ----------
## EXP for cutting one. Early levels take a gem or two and later ones about ten. Rarer stones teach more.
static func exp_for(id: String, lv: int) -> int: return ceili(2.0 * Life.need(lv) / (1.0 + lv * 0.09) * LESSON.get(id, 1.0))
const LESSON := {"diamond": 1.2, "opal": 1.3, "onyx": 1.3, "dragonstone": 1.8}

# ---------- Finding ----------
const MOB := 1.0 / 80.0       ## per kill
const BOSS := [0.31, 0.11]    ## a boss gets two tries
const MINE := 1.0 / 240.0     ## per vein
const DIG := 1.0 / 26.0       ## per spot
const GEODE := 0.12           ## per crystal geode
const WEIGHTS := {"sapphire": 12.0, "aquamarine": 12.0, "tigers_eye": 12.0, "emerald": 12.0, "ruby": 12.0, "topaz": 11.0, "diamond": 9.0, "opal": 4.0, "onyx": 4.0, "dragonstone": 4.0}
static func pick() -> String:
	var r := randf() * total()
	for k in WEIGHTS:
		r -= WEIGHTS[k]
		if r <= 0: return k
	return "sapphire"
static func total() -> float: return WEIGHTS.values().reduce(func(a, b): return a + b, 0.0)
static func share(id: String) -> float: return WEIGHTS[id] / total()
## Rolls for a gem and drops it at `at`.
static func find(chance: float, at: Vector3) -> String:
	if randf() >= chance * (1.0 + Game.stats.find / 100.0): return ""
	var id := pick()
	Loot.drop(id, 1, at)
	Sfx.play("rare")
	Game.banner.emit("Raw " + Items.ALL[id].name, "Cut it under Life, Gemcutting", ink(Items.ALL[id].element))
	return id

# ---------- Sockets ----------
const SOCKETS := 3
const ARMOR := ["head", "cape", "chest", "gloves", "off", "legs", "feet"]
static func fits(id: String) -> bool: return Items.ALL[id].tab == "equipment" and (Items.ALL[id].has("weapon") or Items.ALL[id].slot in ARMOR)
## What the blacksmith charges for one more. `n` is how many it has.
static func socket_cost(id: String, n: int) -> Dictionary:
	var late: bool = Items.ALL[id].get("tier", 1) > 1 or Items.ALL[id].get("level", 1) >= 10
	var mats: Dictionary = ([{"sunsteel_ore": 4}, {"sunsteel_ore": 6, "turquoise": 4}, {"obsidian_shard": 6, "sunstone": 3}] if late else [{"copper_ore": 4}, {"copper_ore": 6, "tin_ore": 4}, {"iron_ore": 6, "silver_ore": 3}])[n]
	if Items.ALL[id].get("tier", 1 if Items.ALL[id].has("weapon") or Items.ALL[id].get("level", 1) < 20 else 3) > 2: mats = [{"raw_jade": 4}, {"raw_jade": 6, "cinnabar": 4}, {"cinnabar": 6, "moonsilver_ore": 3}][n]
	return {"coins": PRICE[n], "mats": mats}
const PRICE := [1000, 50000, 1000000] ## 10 silver, 5 gold and 1 platinum
## Element -> total from the gems in these pieces. `armor` counts resistance instead of damage.
static func sum(pieces: Array, armor := false) -> Dictionary:
	var out := {}
	for it in pieces:
		if not it: continue
		for g in it.get("gems", []):
			if not g: continue
			var e := element(g.id)
			out[e] = out.get(e, 0.0) + (ward(g.plus, e) if armor else damage(g.plus, e))
	return out
## How many gems of an element are in a piece.
static func tally(it: Variant, e: String) -> int: return it.get("gems", []).filter(func(g): return g and element(g.id) == e).size() if it else 0
## "+12 Fire damage" for a gem in this piece.
static func line(g: Dictionary, weapon: bool) -> String:
	var e := element(g.id)
	return "+%d %s damage" % [damage(g.plus, e), ELEMENTS[e].name] if weapon else "+%d %s resistance" % [ward(g.plus, e), ELEMENTS[e].name]

## A skill hits harder when the weapon holds its own element: 25% for one gem and 10% for each one after.
static func resonance(n: int) -> float: return 1.0 if n <= 0 else 1.15 + 0.1 * n
