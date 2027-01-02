class_name House
## The house on the homestead: what it's made of, what each part costs, and what can stand in it. It belongs to whoever hosts.
## Progress is kept in Game.p.house: "parts" built, "finish" (surface -> wood), "owned" (woods paid for, per surface), "spots" (place -> what
## stands there) and "fund" (project -> what has been handed in so far). Guests see the host's through Net.home and can add to any project.
## A project is "part:walls", "finish:floor:maple_log" or "spot:hall1:bed". things/home.gd builds what you see.
const PARTS := {
	"foundation": {"name": "Foundation", "desc": "The base for the whole house.", "level": 1, "coins": 500, "mats": {"fieldstone": 60}},
	"floor": {"name": "Great hall floor", "desc": "Floorboards for the great hall.", "level": 1, "coins": 1000, "mats": {"oak_log_plank": 40, "copper_nails": 40}, "after": ["foundation"]},
	"frame": {"name": "Timber frame", "desc": "Posts, beams and rafters.", "level": 2, "coins": 2000, "mats": {"oak_log_plank": 60, "copper_nails": 60, "fieldstone": 20}, "after": ["floor"]},
	"walls": {"name": "Great hall walls", "desc": "Walls for the great hall.", "level": 3, "coins": 4000, "mats": {"oak_log_plank": 90, "elm_log_plank": 20, "copper_nails": 90}, "after": ["frame"]},
	"roof": {"name": "Great hall roof", "desc": "A shingled roof.", "level": 4, "coins": 6000, "mats": {"elm_log_plank": 80, "copper_nails": 100}, "after": ["frame"]},
	"doors": {"name": "Doors and windows", "desc": "Doors and windows for the great hall.", "level": 5, "coins": 5000, "mats": {"elm_log_plank": 30, "maple_log_plank": 20, "iron_fittings": 12}, "after": ["walls"]},
	"hearth": {"name": "Chimney and hearth", "desc": "A chimney and a lit fireplace.", "level": 6, "coins": 8000, "mats": {"fieldstone": 120, "iron_fittings": 10}, "after": ["walls", "roof"]},
	"garden": {"name": "Garden and fence", "desc": "Flower beds, a picket fence and seats.", "level": 5, "coins": 15000, "mats": {"oak_log_plank": 80, "fieldstone": 60, "copper_nails": 40, "sageleaf": 30}, "after": ["foundation"]},
	"porch": {"name": "Porch", "desc": "A covered porch at the front.", "level": 7, "coins": 10000, "mats": {"maple_log_plank": 50, "oak_log_plank": 40, "copper_nails": 60}, "after": ["doors"]},
	"kitchen": {"name": "Kitchen wing", "desc": "The west wing. Room for two worktables and a stove.", "level": 8, "coins": 20000, "mats": {"fieldstone": 80, "oak_log_plank": 80, "maple_log_plank": 60, "copper_nails": 120, "iron_fittings": 10}, "after": ["roof", "walls"]},
	"workshop": {"name": "Workshop wing", "desc": "The east wing. Room for four worktables.", "level": 9, "coins": 25000, "mats": {"fieldstone": 80, "oak_log_plank": 80, "pine_log_plank": 60, "copper_nails": 120, "iron_fittings": 25}, "after": ["roof", "walls"]},
	"chambers": {"name": "Back chambers", "desc": "A quiet suite behind the great hall.", "level": 10, "coins": 30000, "mats": {"pine_log_plank": 90, "maple_log_plank": 60, "copper_nails": 140, "silver_ore": 10}, "after": ["roof", "walls"]},
	"tower": {"name": "Tower", "desc": "A tower with a view.", "level": 12, "coins": 50000, "mats": {"fieldstone": 200, "pine_log_plank": 120, "iron_fittings": 40, "sunsteel_ore": 20}, "after": ["chambers"]},
	"cellar": {"name": "Root cellar", "desc": "A vaulted pantry under the hall. Use the brass hatch beside the west wall.", "level": 10, "coins": 65000, "mats": {"fieldstone": 160, "iron_fittings": 24, "pine_log_plank": 75}, "after": ["kitchen"]},
	"court": {"name": "Orchard court", "desc": "Rebuild around a garden open to the sky. Your furniture moves with the rooms.", "level": 13, "coins": 250000, "mats": {"fieldstone": 240, "ironpalm_log_plank": 140, "sageleaf": 60, "iron_fittings": 50}, "after": ["tower", "workshop", "garden", "porch", "hearth", "cellar"]},
	"library": {"name": "Long library", "desc": "Second floor. Climb the west stairs to the reading gallery and green court balconies.", "level": 16, "coins": 1000000, "mats": {"acacia_log_plank": 240, "silver_ore": 40, "iron_fittings": 80}, "after": ["court"]},
	"banquet": {"name": "Festival hall", "desc": "Sit for a 30 min feast. +10% speed, +25% defense, +15% attack, +5% coins and EXP.", "level": 19, "coins": 12000000, "mats": {"bloodwood_log_plank": 300, "sunsteel_ore": 60, "copper_nails": 240}, "after": ["library"]},
	"stars": {"name": "Starwatch manor", "desc": "Fourth floor. A private observatory, chart room and twin gilded spires.", "level": 22, "coins": 100000000, "mats": {"petrified_log_plank": 380, "silver_ore": 120, "sunsteel_ore": 90, "iron_fittings": 150}, "after": ["banquet"]},
}
## Woods a surface can be refaced in, plainest first: what the boards look like, and what changing one surface costs.
const WOODS := {
	"oak_log": {"name": "Oak", "ink": "#c08a58", "level": 1, "coins": 0}, "elm_log": {"name": "Elm", "ink": "#b59a72", "level": 4, "coins": 2000}, "maple_log": {"name": "Redmaple", "ink": "#c96f48", "level": 7, "coins": 5000}, "pine_log": {"name": "Duskpine", "ink": "#7f6a78", "level": 9, "coins": 10000},
	"ironpalm_log": {"name": "Ironpalm", "ink": "#e0b070", "level": 11, "coins": 20000}, "acacia_log": {"name": "Sun Acacia", "ink": "#f0c460", "level": 14, "coins": 35000}, "bloodwood_log": {"name": "Bloodwood", "ink": "#a83a48", "level": 17, "coins": 60000}, "petrified_log": {"name": "Petrified", "ink": "#c4c0dc", "level": 20, "coins": 100000},
	"bamboo_log": {"name": "Spirit Bamboo", "ink": "#b8d06a", "level": 23, "coins": 150000}, "camphor_log": {"name": "Camphor", "ink": "#f0b0a8", "level": 26, "coins": 220000}, "spiritwood_log": {"name": "Spiritwood", "ink": "#dfe8ff", "level": 29, "coins": 320000}, "heavenwood_log": {"name": "Heavenwood", "ink": "#ffe08a", "level": 31, "coins": 420000},
}
const SURFACES := {"floor": ["Floors", "floor"], "walls": ["Walls", "walls"], "trim": ["Beams and doors", "frame"], "roof": ["Roofs", "roof"]} ## name, and the part it needs
const REFACE := 120        ## boards to change one surface
## Everything that can stand in a spot. "skill" makes it a worktable: crafting there earns more. "soon" ones wait for a craft of their own.
const FURNISH := {
	"bench": {"name": "Carpentry bench", "kind": "work", "skill": "carpentry", "level": 3, "coins": 2000, "mats": {"oak_log_plank": 20, "iron_fittings": 4}},
	"cauldron": {"name": "Alchemy table", "kind": "work", "skill": "alchemy", "level": 5, "coins": 4000, "mats": {"maple_log_plank": 15, "iron_fittings": 10, "moonpetal": 10}},
	"stove": {"name": "Stone stove", "kind": "work", "skill": "cooking", "level": 5, "coins": 4000, "mats": {"fieldstone": 50, "iron_fittings": 10}},
	"wheel": {"name": "Gem wheel", "kind": "work", "skill": "gemcutting", "level": 7, "coins": 6000, "mats": {"pine_log_plank": 15, "iron_fittings": 12, "silver_ore": 6}},
	"anvil": {"name": "Anvil", "kind": "work", "soon": "Smithing", "level": 8, "coins": 6000, "mats": {"iron_fittings": 30, "oak_log_plank": 10}},
	"loom": {"name": "Loom", "kind": "work", "soon": "Tailoring", "level": 8, "coins": 6000, "mats": {"maple_log_plank": 30, "fiber": 40}},
	"table": {"name": "Long table", "kind": "home", "level": 3, "coins": 1500, "mats": {"oak_log_plank": 24, "copper_nails": 20}},
	"armchair": {"name": "Armchair", "kind": "home", "level": 4, "coins": 1500, "mats": {"elm_log_plank": 14, "wolf_pelt": 6}},
	"bed": {"name": "Four-poster bed", "kind": "home", "level": 6, "coins": 5000, "mats": {"maple_log_plank": 30, "fiber": 40, "copper_nails": 30}},
	"shelf": {"name": "Bookshelf", "kind": "home", "level": 5, "coins": 3000, "mats": {"elm_log_plank": 30, "copper_nails": 20}},
	"rug": {"name": "Bearskin rug", "kind": "home", "level": 4, "coins": 2500, "mats": {"wolf_pelt": 12, "bear_claw": 4}},
	"lamp": {"name": "Standing lamp", "kind": "home", "level": 4, "coins": 2000, "mats": {"oak_log_plank": 6, "iron_fittings": 4}},
	"plant": {"name": "Potted fern", "kind": "home", "level": 2, "coins": 800, "mats": {"fieldstone": 10, "sageleaf": 12}},
	"rack": {"name": "Weapon rack", "kind": "home", "level": 7, "coins": 4000, "mats": {"pine_log_plank": 16, "iron_fittings": 8}},
	"tank": {"name": "Fish tank", "kind": "home", "level": 8, "coins": 7000, "mats": {"maple_log_plank": 12, "iron_fittings": 12, "banded_perch": 5}},
	"trophy": {"name": "Drake trophy", "kind": "home", "level": 10, "coins": 20000, "mats": {"pine_log_plank": 20, "drake_scale": 6, "silver_ore": 8}},
	"throne": {"name": "Somebody's throne", "kind": "home", "level": 12, "coins": 40000, "mats": {"bloodwood_log_plank": 30, "iron_fittings": 20, "goblin_trinket": 60}},
}
## Where things can stand: [x, z, turn, part it's in, kind]. Meters from the middle of the great hall, +z toward the front door.
const SPOTS := {
	"hall1": [-5.6, 3.2, 0.0, "floor", "home"], "hall2": [5.6, 3.2, 0.0, "floor", "home"], "hall3": [-5.6, -3.4, 0.0, "floor", "home"], "hall4": [5.6, -3.4, 0.0, "floor", "home"], "hall5": [0.0, 0.2, 0.0, "floor", "home"],
	"kitchen1": [-16.6, -4.2, 0.0, "kitchen", "work"], "kitchen2": [-12.4, -4.2, 0.0, "kitchen", "work"], "kitchen3": [-14.4, 2.2, 0.0, "kitchen", "home"],
	"shop1": [12.4, -4.2, 0.0, "workshop", "work"], "shop2": [16.6, -4.2, 0.0, "workshop", "work"], "shop3": [12.6, 3.2, PI, "workshop", "work"], "shop4": [16.6, 3.2, PI, "workshop", "work"],
	"back1": [-4.4, -14.6, 0.0, "chambers", "home"], "back2": [0.0, -15.2, 0.0, "chambers", "home"], "back3": [4.4, -14.6, 0.0, "chambers", "home"], "back4": [-4.6, -9.6, 0.0, "chambers", "home"], "back5": [4.6, -9.6, 0.0, "chambers", "home"],
	"porch1": [-4.4, 9.4, 0.0, "porch", "home"], "porch2": [4.4, 9.4, 0.0, "porch", "home"],
	"stars1": [12.0, 3.0, 0.0, "stars", "home", 14.0], "stars2": [-12.0, 3.0, 0.0, "stars", "home", 14.0],
	"banquet1": [12.0, 3.0, 0.0, "banquet", "home", 9.5], "banquet2": [-12.0, 3.0, 0.0, "banquet", "home", 9.5],
	"library1": [12.0, 3.0, 0.0, "library", "home", 5.0], "library2": [-12.0, 3.0, 0.0, "library", "home", 5.0],
	"cellar1": [5.0, 0.0, 0.0, "cellar", "home", -6.0], "cellar2": [-5.0, 0.0, 0.0, "cellar", "home", -6.0],
}
const ROOMS := {"stars": "Observatory", "banquet": "Festival hall", "library": "Library", "cellar": "Cellar", "hall": "Great hall", "kitchen": "Kitchen", "shop": "Workshop", "back": "Back chambers", "porch": "Porch"}
# Preserve paid slot IDs when the original rear rooms become an open quadrangle.
const RELOCATED := {"hall3": Vector2(-9, -6), "hall4": Vector2(9.8, -6), "back1": Vector2(-5, -25), "back2": Vector2(0, -25), "back3": Vector2(5, -25), "back4": Vector2(-10, -12), "back5": Vector2(-11, -24.5), "kitchen1": Vector2(-16.6, -2.5)}
static func spot_position(k: String) -> Vector3:
	var q: Array = SPOTS[k]
	var v := Vector2(q[0], q[1])
	if built("court"): v = RELOCATED.get(k, v)
	return Vector3(v.x, q[5] if q.size() > 5 else 0.5, v.y)

static func spot_name(s: String) -> String: return "%s, place %s" % [ROOMS[s.left(-1)], s.right(1)]
const BONUS := 0.25        ## more life skill EXP for crafting at a worktable in the house

static func uses(id: String) -> bool: return id.ends_with("_plank") or (PARTS.values() + FURNISH.values()).any(func(q): return q.mats.has(id))
static func plank(wood: String) -> String: return wood + "_plank"
## The house you're looking at: the host's in a party, and otherwise your own.
static func now() -> Dictionary: return Net.home if Net.guest() else Game.p.house
static func in_cellar(at: Vector3) -> bool:
	return WorldMap.id == "homestead" and at.y < -0.65 and at.y >= -5.2 and absf(at.x) < 8.5 and absf(at.z-2.0) < 5.5 and built("cellar")

static func built(part: String) -> bool: return now().parts.has(part)
static func wood(surface: String) -> String: return now().finish.get(surface, "oak_log")

# ---------- Projects ----------
## {"name", "desc", "level", "coins", "mats"} for one, or empty if there's no such project.
static func plan(key: String) -> Dictionary:
	var q := key.split(":")
	match q[0]:
		"part": return PARTS.get(q[1], {}) if q.size() == 2 else {}
		"finish":
			if q.size() != 3 or not SURFACES.has(q[1]) or not WOODS.has(q[2]): return {}
			var w: Dictionary = WOODS[q[2]]
			return {"name": "%s in %s" % [SURFACES[q[1]][0], w.name], "desc": "New boards throughout the house. Once it's paid for, you can switch back to it for nothing.", "level": w.level, "coins": w.coins, "mats": {plank(q[2]): REFACE, "copper_nails": 60}}
		"spot":
			if q.size() != 3 or not SPOTS.has(q[1]) or not FURNISH.has(q[2]) or FURNISH[q[2]].kind != SPOTS[q[1]][4]: return {}
			var f: Dictionary = FURNISH[q[2]]
			return f.merged({"desc": "For %s." % spot_name(q[1]).to_lower()})
	return {}
static func finished(key: String) -> bool:
	var q := key.split(":")
	match q[0]:
		"part": return now().parts.has(q[1])
		"finish": return q[2] == "oak_log" or q[2] in now().owned.get(q[1], [])
		"spot": return now().spots.get(q[1], "") == q[2]
	return false
## What has to happen first, or "".
static func waiting(key: String) -> String:
	var q := key.split(":")
	var first: Array = []
	match q[0]:
		"part": first = PARTS[q[1]].get("after", [])
		"finish": first = [SURFACES[q[1]][1]]
		"spot": first = [SPOTS[q[1]][3]]
	var missing := first.filter(func(k): return not now().parts.has(k))
	return "Build the %s first" % " and the ".join(missing.map(func(k): return PARTS[k].name.to_lower())) if missing else ""
static func given(key: String) -> Dictionary: return now().fund.get(key, {})
## What's still missing: {"coins": n, item: n}
static func missing(key: String) -> Dictionary:
	var p := plan(key)
	var got := given(key)
	var out := {}
	if p.coins > got.get("coins", 0): out["coins"] = p.coins - got.get("coins", 0)
	for id in p.mats: if p.mats[id] > got.get(id, 0): out[id] = p.mats[id] - got.get(id, 0)
	return out

## Hands over what you can spare for a project: everything it still needs, or one thing. Returns true if anything changed hands.
static func contribute(key: String, only := "") -> bool:
	if plan(key).is_empty() or finished(key) or waiting(key) or Game.p.life.carpentry.lv < plan(key).level: return false
	var gift := {}
	var need := missing(key)
	for id in need:
		if only and id != only: continue
		var n := mini(need[id], Game.p.coins if id == "coins" else Hero.count(id))
		if n > 0: gift[id] = n
	if gift.is_empty(): return false
	for id in gift:
		if id == "coins": Game.p.coins -= gift[id]
		else: Hero.remove_item({"id": id, "plus": 0}, gift[id])
	Net.build(key, gift)
	return true
## Every board and stone you put in teaches a little.
static func lesson(gift: Dictionary) -> int:
	var xp := 0.0
	for id in gift:
		if id == "coins": continue
		var r: Array = Life.RECIPES.filter(func(q): return q.out == id)
		xp += gift[id] * (r[0].exp * 0.5 / r[0].get("n", 1) if r else 2.0)
	return roundi(xp)
## Takes a gift into the fund of the house you own, finishes the project if that was the last of it, and returns what it had no use for.
static func receive(key: String, gift: Dictionary) -> Dictionary:
	var h: Dictionary = Game.p.house
	if plan(key).is_empty() or finished(key) or waiting(key): return gift
	var need := missing(key)
	var back := {}
	var fund: Dictionary = h.fund.get(key, {})
	for id in gift:
		var n: int = clampi(gift[id], 0, need.get(id, 0))
		if n: fund[id] = fund.get(id, 0) + n
		if gift[id] > n: back[id] = gift[id] - n
	h.fund[key] = fund
	if missing(key).is_empty(): _finish(key)
	return back
static func _finish(key: String) -> void:
	var h: Dictionary = Game.p.house
	var q := key.split(":")
	h.fund.erase(key)
	match q[0]:
		"part": h.parts[q[1]] = true
		"finish":
			if not h.owned.has(q[1]): h.owned[q[1]] = []
			h.owned[q[1]].append(q[2])
			h.finish[q[1]] = q[2]
		"spot": h.spots[q[1]] = q[2]
## The owner picks which of the finishes they have to show, or clears a spot.
static func choose(surface: String, w: String) -> void:
	if Net.guest() or not finished("finish:%s:%s" % [surface, w]): return
	Game.p.house.finish[surface] = w
	Net.show_home()
static func clear(spot: String) -> void:
	if Net.guest(): return
	Game.p.house.spots.erase(spot)
	Net.show_home()

## A house from someone else's computer, with anything odd thrown out.
static func clean(h: Variant) -> Dictionary:
	var out := {"parts": {}, "finish": {}, "owned": {}, "spots": {}, "fund": {}}
	if not h is Dictionary: return out
	for k in out: if not h.get(k) is Dictionary: return out
	for k in h.parts: if PARTS.has(k): out.parts[k] = true
	for k in h.finish: if SURFACES.has(k) and WOODS.has(h.finish[k]): out.finish[k] = h.finish[k]
	for k in h.owned: if SURFACES.has(k) and h.owned[k] is Array: out.owned[k] = h.owned[k].filter(func(w): return WOODS.has(w))
	for k in h.spots: if SPOTS.has(k) and FURNISH.has(h.spots[k]): out.spots[k] = h.spots[k]
	for k in h.fund:
		if not k is String or plan(k).is_empty() or not h.fund[k] is Dictionary: continue
		out.fund[k] = {}
		for id in h.fund[k]: if h.fund[k][id] is int and (id == "coins" or plan(k).mats.has(id)): out.fund[k][id] = maxi(0, h.fund[k][id])
	return out

## The worktable you're standing at, or "". Boards can only be cut at one.
static func at_bench(skill: String) -> bool: return Game.things.any(func(t): return t is Worktable and t.skill == skill and absf(t.global_position.y - Game.player.global_position.y) < 2.4 and Combat.flat_dist(t.global_position, Game.player.global_position) < 5.0) if Game.player else false
static func bonus(skill: String) -> float: return BONUS if Game.things.any(func(t): return t is Worktable and t.skill == skill and t.spot and absf(t.global_position.y - Game.player.global_position.y) < 2.4 and Combat.flat_dist(t.global_position, Game.player.global_position) < 5.0) else 0.0
