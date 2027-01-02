class_name Worship
## The gods of the Worship Wells. Coins given to one raise it a tier at a time, and every tier is a small bonus for everybody in the world.
## Like the house, it all belongs to whoever hosts: friends feel the host's bonuses and their coins count toward the host's gods.
## A tier adds "each", a god has TIERS of them and no more, so what a god can ever do is each x TIERS. Nothing else raises it.
const TIERS := 25
const STEP := 5              ## tiers between one look of a god's banners and the next
const GODS := {
	"aurelle": {"name": "Aurelle", "of": "Goddess of Fortune", "ink": "#ffcf4a", "cloth": "#8a5a14", "each": {"coin": 1.0}, "desc": "She has never once lost a coin toss. She has never once explained how."},
	"mnema": {"name": "Mnema", "of": "Goddess of Memory", "ink": "#a8c8ff", "cloth": "#2c3a7a", "each": {"exp": 0.4}, "desc": "Remembers everything you've ever done, including that. Helps you learn from it."},
	"sorrel": {"name": "Sorrel", "of": "God of the Open Road", "ink": "#a8f0b0", "cloth": "#1f6a4a", "each": {"speed": 0.2}, "desc": "Nobody has met him. Plenty of people have just missed him."},
	"korrag": {"name": "Korrag", "of": "God of War", "ink": "#ff8a70", "cloth": "#8a1f2a", "each": {"atkPct": 0.2}, "desc": "Loud, sincere, and very proud of you."},
	"hesta": {"name": "Hesta", "of": "Goddess of the Hearth", "ink": "#ffb878", "cloth": "#7a3a1c", "each": {"hpPct": 0.2, "defPct": 0.2}, "desc": "Keeps the fire in and the weather out. Has soup."},
	"verdane": {"name": "Verdane", "of": "Goddess of the Harvest", "ink": "#d8ec6a", "cloth": "#4a6a1c", "perks": {"gather": 0.6}, "desc": "Every tree knows her by name. Trees are terrible with names."},
	"bram": {"name": "Bram", "of": "God of Honest Work", "ink": "#d8c0a0", "cloth": "#4a3a3a", "perks": {"lesson": 0.6}, "desc": "Measures twice. Cuts once. Sighs when you don't."},
	"vey": {"name": "Vey", "of": "God of the Hunt", "ink": "#d8a8ff", "cloth": "#4a2470", "each": {"find": 0.4}, "desc": "Always finds what he's looking for. It's usually you, and he's usually pleased."},
}
const PERKS := {"gather": "gathering speed", "lesson": "life skill XP"}

## Where the well and the banners stand in each town. Banners are [x, z, turn], three rounds of one for each god in the order above, so a
## god's three are far apart and no two gods share a spot. tests/worship.gd checks that they're all clear.
const SITES := {
	"hearthlands": {"well": [-5, 7.5], "banners": [[-19.5, -1.5, 1.49], [-13.5, -4, 1.28], [-4, -7.5, 0.49], [-7, -16.5, 0.4], [-1, -13.5, 0.07], [3, -19, -0.16], [6.5, -13.5, -0.45], [4, -7.5, -0.49], [13, -13.5, -0.77], [16, -7, -1.16], [12, -2, -1.41], [16.5, 3, -1.75], [12.5, 8, -2.14], [6.5, 5.5, -2.27], [11, 14.5, -2.49], [6.5, 19.5, -2.82], [4, 13.5, -2.85], [-1, 17.5, 3.08], [-2, 11, 2.96], [-7.5, 14.5, 2.66], [-10, 7.5, 2.21], [-19.5, 6.5, 1.89], [-14.5, 2.5, 1.74], [-8.5, 0, 1.57]]},
	"sunscar": {"well": [-94.5, 9], "banners": [[-105.5, 10.5, 1.49], [-99, 10.5, 1.46], [-103, 4.5, 1.16], [-96.5, 4.5, 0.95], [-90, 4.5, 0.49], [-87.5, -2, 0.11], [-83, 3, -0.32], [-80.5, -3, -0.35], [-74, -3, -0.67], [-78.5, 8, -1.08], [-72.5, 5.5, -1.12], [-73.5, 12, -1.57], [-68.5, 16, -1.8], [-78.5, 16, -2.06], [-73.5, 25.5, -2.39], [-79.5, 22.5, -2.59], [-79, 29, -2.75], [-86.5, 21, 3.09], [-90, 29, 2.91], [-96.5, 28.5, 2.57], [-93, 23, 2.57], [-101.5, 23.5, 2.21], [-93.5, 16, 2.06], [-100, 17, 1.91]]},
	"jadewood": {"well": [-79, -1.5], "banners": [[-98, 3, 1.36], [-91.5, 2, 1.08], [-100.5, -3, 1.07], [-90.5, -4.5, 0.55], [-84, -2.5, 0], [-84, -9, 0], [-78, -6, -0.46], [-72, -9, -0.67], [-72.5, -2.5, -0.93], [-76, 3, -1.21], [-66, -0.5, -1.22], [-69.5, 5, -1.5], [-70, 11.5, -1.95], [-76.5, 10, -2.06], [-71.5, 19, -2.38], [-78, 17, -2.64], [-76.5, 23.5, -2.74], [-84, 21, 3.14], [-84, 14.5, 3.14], [-90.5, 18, 2.65], [-96.5, 20.5, 2.43], [-90.5, 11.5, 2.27], [-96.5, 14, 2.14], [-102, 9.5, 1.76]]},
}

## Coins from tier n - 1 to tier n.
static func cost(n: int) -> int: return roundi(2500.0 * pow(n, 2.05) / 100.0) * 100

# ---------- How it stands ----------
## {"gods": {id: {"tier", "fund"}}, "donors": {name: coins}} for the world you're in.
static func now() -> Dictionary: return Net.faith if Net.guest() else Game.p.get("faith", {"gods": {}, "donors": {}})
static func tier(god: String) -> int: return now().gods.get(god, {}).get("tier", 0)
static func fund(god: String) -> int: return now().gods.get(god, {}).get("fund", 0)
## What a god still wants before it's had enough forever.
static func room(god: String) -> int:
	var t := -fund(god)
	for n in range(tier(god) + 1, TIERS + 1): t += cost(n)
	return maxi(0, t)
## 0 for no banners yet, then 1 to 5.
static func grade(god: String) -> int: return tier(god) / STEP

static func stats() -> Dictionary:
	var out := {}
	for g in GODS: for k in GODS[g].get("each", {}): if tier(g): out[k] = out.get(k, 0.0) + GODS[g].each[k] * mini(tier(g), TIERS)
	return out
## As a share: 0.15 for 15%.
static func perk(key: String) -> float:
	var t := 0.0
	for g in GODS: if GODS[g].has("perks"): t += GODS[g].perks.get(key, 0.0) * mini(tier(g), TIERS) / 100.0
	return t
static func at(god: String, n: int) -> String:
	var d := {}
	for k in GODS[god].get("each", {}): d[k] = GODS[god].each[k] * n
	return ", ".join(([Stats.summary(d)] if d else []) + GODS[god].get("perks", {}).keys().map(func(k): return "+%s%% %s" % [Stats.num(GODS[god].perks[k] * n), PERKS[k]]))

# ---------- Giving ----------
## Gives coins from your purse, never more than the god has room for. Returns how many it took.
static func give(god: String, n: int) -> int:
	n = mini(mini(n, Game.p.coins), room(god))
	if n <= 0: return 0
	Game.p.coins -= n
	Game.p.tithed = Game.p.get("tithed", 0) + n
	Net.worship(god, n)
	return n
## The world's owner takes them in. Returns {"back": coins nobody needed, "tier": the new one if it rose, or 0}.
static func receive(god: String, n: int, who: String) -> Dictionary:
	var f: Dictionary = Game.p.faith
	var mine: Dictionary = f.gods.get(god, {"tier": 0, "fund": 0})
	var was: int = mine.tier
	var took := n
	mine.fund += n
	while mine.tier < TIERS and mine.fund >= cost(mine.tier + 1):
		mine.fund -= cost(mine.tier + 1)
		mine.tier += 1
	if mine.tier >= TIERS:
		took -= mine.fund
		mine.fund = 0
	f.gods[god] = mine
	if took > 0 and who: f.donors[who] = f.donors.get(who, 0) + took
	return {"back": n - took, "tier": mine.tier if mine.tier > was else 0}

## Keeps only what makes sense, for saves and for what another computer sends.
static func clean(d: Variant) -> Dictionary:
	var out := {"gods": {}, "donors": {}}
	if not d is Dictionary or not d.get("gods") is Dictionary or not d.get("donors") is Dictionary: return out
	for g in d.gods:
		if not GODS.has(g) or not d.gods[g] is Dictionary: continue
		var t := clampi(int(d.gods[g].get("tier", 0)), 0, TIERS)
		out.gods[g] = {"tier": t, "fund": clampi(int(d.gods[g].get("fund", 0)), 0, cost(t + 1)) if t < TIERS else 0}
	for k in d.donors: if k is String and out.donors.size() < 40 and (d.donors[k] is int or d.donors[k] is float): out.donors[k.left(16)] = maxi(0, int(d.donors[k]))
	return out
