class_name Deeds
## Achievements and the titles they earn. Each one counts something the character already keeps, so old saves get what they're owed.
## "of" says what: "kills" of one or more monsters, "clears" of a dungeon at a tier or above, "life" for a life skill's level, and so on: see `count`.
## "title" can be worn under your name. "sticker" and "coins" are handed over on the spot.
const GROUPS := {"hunt": "Hunting", "boss": "Bosses", "delve": "Dungeons", "life": "Life skills", "home": "Homestead", "self": "Yourself"}
const GOBLINS := ["goblin_rogue", "goblin_warrior", "goblin_tank", "goblin_ranger"]
const SANDGOBLINS := ["sandgoblin_rogue", "sandgoblin_ranger", "sandgoblin_tank", "sandgoblin_mage"]
const RISEN := ["ore_golem", "treant", "tidecrab", "bloomkin", "mimic"]
const FIELD := ["alpha_wolf", "cinder_drake", "sphinx", "scorchmaw", "nine_tails", "dijiang"]
const BEASTS := ["white_tiger", "azure_dragon", "vermilion_bird", "black_tortoise"]
const SERPENTS := ["tengshe", "jiangshi_bruiser", "jiangshi_archer", "jiangshi_caster", "aqua_centipede"]
const ALL := {
	"slimes": {"group": "hunt", "name": "Jelly Roll", "desc": "Defeat 100 slimes", "of": ["kills", ["slime"]], "n": 100, "title": "Slimebane", "coins": 500},
	"rats": {"group": "hunt", "name": "Pest Control", "desc": "Defeat 100 giant rats", "of": ["kills", ["giant_rat"]], "n": 100, "title": "Ratcatcher", "coins": 1000},
	"coyotes": {"group": "hunt", "name": "Outfoxed", "desc": "Defeat 100 coyotes", "of": ["kills", ["coyote"]], "n": 100, "title": "Coyote Wrangler", "coins": 1500},
	"wolves": {"group": "hunt", "name": "Cry Wolf", "desc": "Defeat 150 wolves and direwolves", "of": ["kills", ["wolf", "direwolf"]], "n": 150, "title": "Wolfsbane", "coins": 3000},
	"bears": {"group": "hunt", "name": "Bear With Me", "desc": "Defeat 50 bears", "of": ["kills", ["bear"]], "n": 50, "title": "Bearhugger", "coins": 4000},
	"goblins": {"group": "hunt", "name": "The Goblin Problem", "desc": "Defeat 250 goblins of any kind", "of": ["kills", GOBLINS], "n": 250, "title": "Goblin Problem-Solver", "coins": 6000},
	"cacti": {"group": "hunt", "name": "Thorny Issue", "desc": "Defeat 100 cactus monsters", "of": ["kills", ["cactoid"]], "n": 100, "title": "Prickly", "coins": 12000},
	"vultures": {"group": "hunt", "name": "Early Bird", "desc": "Defeat 75 vultures", "of": ["kills", ["vulture"]], "n": 75, "title": "Carrion Comfort", "coins": 12000},
	"worms": {"group": "hunt", "name": "Can of Worms", "desc": "Defeat 75 sand worms", "of": ["kills", ["sand_worm"]], "n": 75, "title": "Sandwalker", "coins": 15000},
	"beetles": {"group": "hunt", "name": "Gold Bug", "desc": "Defeat 75 golden beetles", "of": ["kills", ["golden_beetle"]], "n": 75, "title": "Gilded", "coins": 20000},
	"sandgoblins": {"group": "hunt", "name": "Dune Patrol", "desc": "Defeat 300 sand goblins of any kind", "of": ["kills", SANDGOBLINS], "n": 300, "title": "Scourge of the Tomb", "coins": 30000},
	"jingweis": {"group": "hunt", "name": "Wing and a Prayer", "desc": "Defeat 75 Jingwei", "of": ["kills", ["jingwei"]], "n": 75, "title": "Pebble Collector", "coins": 60000},
	"witches": {"group": "hunt", "name": "Out of Your Gourd", "desc": "Defeat 75 Wupo", "of": ["kills", ["wupo"]], "n": 75, "title": "Hexproof", "coins": 70000},
	"beasts": {"group": "hunt", "name": "Compass Points", "desc": "Defeat all four Sacred Beasts", "of": ["each", BEASTS], "n": 4, "title": "Fifth Guardian", "coins": 100000},
	"beasts_100": {"group": "hunt", "name": "Beast Mode", "desc": "Defeat 100 Sacred Beasts", "of": ["kills", BEASTS], "n": 100, "title": "Beast Whisperer", "coins": 200000},
	"shuyaos": {"group": "hunt", "name": "Root Cause", "desc": "Defeat 75 Shuyao", "of": ["kills", ["shuyao"]], "n": 75, "title": "Barking Mad", "coins": 120000},
	"serpents": {"group": "hunt", "name": "Hiss Story", "desc": "Defeat 300 monsters of the Jianmu", "of": ["kills", SERPENTS], "n": 300, "title": "Snake Charmer", "coins": 150000},
	"risen": {"group": "hunt", "name": "It Was Alive", "desc": "Defeat something that got up while you were gathering", "of": ["kills", RISEN], "n": 1, "coins": 2000},
	"risen_25": {"group": "hunt", "name": "Nature's Complaint Department", "desc": "Defeat 25 of them", "of": ["kills", RISEN], "n": 25, "title": "Golem Breaker", "coins": 30000, "sticker": "touch_wood"},
	"superior": {"group": "hunt", "name": "Only the Finest", "desc": "Defeat 10 Superior monsters", "of": ["superior"], "n": 10, "title": "Connoisseur", "coins": 15000},
	"all_1000": {"group": "hunt", "name": "Busy Hands", "desc": "Defeat 1,000 monsters", "of": ["all"], "n": 1000, "title": "Veteran", "coins": 20000, "sticker": "hello_my_name_is"},
	"all_5000": {"group": "hunt", "name": "Nobody Left to Ask", "desc": "Defeat 5,000 monsters", "of": ["all"], "n": 5000, "title": "One-Person Army", "coins": 100000, "sticker": "royal_decree"},
	"alpha": {"group": "boss", "name": "Top Dog", "desc": "Defeat the Alpha Wolf", "of": ["kills", ["alpha_wolf"]], "n": 1, "title": "Moonbreaker", "coins": 5000},
	"drake": {"group": "boss", "name": "Too Hot to Handle", "desc": "Defeat the Cinder Drake", "of": ["kills", ["cinder_drake"]], "n": 1, "title": "Drakeslayer", "coins": 30000},
	"sphinx": {"group": "boss", "name": "The Answer Is No", "desc": "Defeat the Sphinx", "of": ["kills", ["sphinx"]], "n": 1, "title": "Riddle Me Not", "coins": 20000},
	"scorchmaw": {"group": "boss", "name": "Horns of the Dilemma", "desc": "Defeat Scorchmaw", "of": ["kills", ["scorchmaw"]], "n": 1, "title": "Furnace Diver", "coins": 40000},
	"fox": {"group": "boss", "name": "Nine Lives? No, Tails", "desc": "Defeat Jiuwei, the Nine-Tailed", "of": ["kills", ["nine_tails"]], "n": 1, "title": "Outfoxer", "coins": 120000},
	"dijiang": {"group": "boss", "name": "Bow Down", "desc": "Defeat Dijiang", "of": ["kills", ["dijiang"]], "n": 1, "title": "Windbreaker", "coins": 130000},
	"field": {"group": "boss", "name": "Grand Tour", "desc": "Defeat every field boss", "of": ["each", FIELD], "n": 6, "title": "World Warden", "coins": 80000, "sticker": "starstruck"},
	"field_10": {"group": "boss", "name": "Season Ticket", "desc": "Defeat field bosses 50 times", "of": ["kills", FIELD], "n": 50, "title": "Giant Killer", "coins": 150000},
	"chieftain": {"group": "boss", "name": "Uncrowned", "desc": "Defeat the Goblin Chieftain", "of": ["kills", ["goblin_chieftain"]], "n": 1, "title": "Kingmaker", "coins": 5000},
	"warlord": {"group": "boss", "name": "Last Call", "desc": "Defeat the Sand Goblin Chieftain", "of": ["kills", ["sandgoblin_chieftain"]], "n": 1, "title": "Warlord's End", "coins": 25000},
	"xiangliu": {"group": "boss", "name": "Heads Will Roll", "desc": "Defeat Xiangliu, every head of it", "of": ["kills", ["xiangliu"]], "n": 1, "title": "Nine Heads Ahead", "coins": 100000},
	"heads": {"group": "boss", "name": "Quit While You're a Head", "desc": "Cut off 99 of Xiangliu's heads", "of": ["kills", ["xiangliu_head"]], "n": 99, "title": "Headhunter", "coins": 300000},
	"gonggong": {"group": "boss", "name": "Turning of the Tide", "desc": "Defeat Gonggong, the flood god", "of": ["kills", ["gonggong"]], "n": 1, "title": "Skymender", "coins": 600000},
	"deathless": {"group": "boss", "name": "Dead Again", "desc": "Defeat Grubtooth the Deathless", "of": ["kills", ["deathless_chieftain"]], "n": 1, "title": "Gravekeeper", "coins": 100000},
	"sunken": {"group": "boss", "name": "Long Live Nobody", "desc": "Defeat the Sunken King", "of": ["kills", ["sunken_king"]], "n": 1, "title": "Kingbreaker", "coins": 250000},
	"encore_10": {"group": "boss", "name": "Encore! Encore!", "desc": "Defeat the bosses behind the last boss 10 times", "of": ["kills", ["deathless_chieftain", "sunken_king", "gonggong"]], "n": 10, "title": "Unkillable", "coins": 500000, "sticker": "living_color"},
	"warren": {"group": "delve", "name": "Mind Your Head", "desc": "Clear the Grubtooth Warren", "of": ["clears", "warren", 1], "n": 1, "coins": 3000},
	"warren_5": {"group": "delve", "name": "Warren Peace", "desc": "Clear the Grubtooth Warren on Tier V", "of": ["clears", "warren", 5], "n": 1, "title": "Tunnel Master", "coins": 40000},
	"warren_25": {"group": "delve", "name": "Frequent Burrower", "desc": "Clear the Grubtooth Warren 25 times", "of": ["clears", "warren", 1], "n": 25, "title": "Honorary Goblin", "coins": 50000, "sticker": "slime_time"},
	"tomb": {"group": "delve", "name": "Grave Mistake", "desc": "Clear the Tomb of the Sunken King", "of": ["clears", "tomb", 1], "n": 1, "coins": 20000},
	"tomb_5": {"group": "delve", "name": "Dust to Dust", "desc": "Clear the Tomb of the Sunken King on Tier V", "of": ["clears", "tomb", 5], "n": 1, "title": "Tomb Raider, Allegedly", "coins": 120000},
	"tomb_25": {"group": "delve", "name": "Rent Is Due", "desc": "Clear the Tomb of the Sunken King 25 times", "of": ["clears", "tomb", 1], "n": 25, "title": "Honorary Mummy", "coins": 150000, "sticker": "unrolled"},
	"jianmu": {"group": "delve", "name": "Barking Up the Right Tree", "desc": "Clear the Hollow Jianmu", "of": ["clears", "jianmu", 1], "n": 1, "coins": 80000},
	"jianmu_5": {"group": "delve", "name": "Top of the Tree", "desc": "Clear the Hollow Jianmu on Tier V", "of": ["clears", "jianmu", 5], "n": 1, "title": "Branch Manager", "coins": 400000},
	"jianmu_25": {"group": "delve", "name": "Turned Over a New Leaf", "desc": "Clear the Hollow Jianmu 25 times", "of": ["clears", "jianmu", 1], "n": 25, "title": "Honorary Serpent", "coins": 500000, "sticker": "bamboozled"},
	"course": {"group": "delve", "name": "Watch Your Step", "desc": "Finish the pyramid course", "of": ["clears", "course", 0], "n": 1, "coins": 10000},
	"canopy": {"group": "delve", "name": "Branching Out", "desc": "Climb the Ladder Tree", "of": ["clears", "canopy", 0], "n": 1, "title": "Treetopper", "coins": 40000},
	"canopy_25": {"group": "delve", "name": "Out on a Limb", "desc": "Climb the Ladder Tree 25 times", "of": ["clears", "canopy", 0], "n": 25, "title": "Happy Camper", "coins": 250000},
	"worship_1": {"group": "self", "name": "Well Wisher", "desc": "Give 10 gold to the gods at a Worship Well", "of": ["worship"], "n": 100000, "title": "Faithful"},
	"worship_2": {"group": "self", "name": "Friend in High Places", "desc": "Give 10 platinum to the gods", "of": ["worship"], "n": 10000000, "title": "Patron of the Gods"},
	"course_25": {"group": "delve", "name": "Light on Your Feet", "desc": "Finish the pyramid course 25 times", "of": ["clears", "course", 0], "n": 25, "title": "Untouchable", "coins": 80000},
	"lumberjacking": {"group": "life", "name": "Timber", "desc": "Reach Lumberjacking 15", "of": ["life", "lumberjacking"], "n": 15, "title": "Lumberjack", "coins": 15000},
	"mining": {"group": "life", "name": "Ore Else", "desc": "Reach Mining 15", "of": ["life", "mining"], "n": 15, "title": "Prospector", "coins": 15000},
	"fishing": {"group": "life", "name": "Off the Hook", "desc": "Reach Fishing 15", "of": ["life", "fishing"], "n": 15, "title": "Angler", "coins": 15000},
	"foraging": {"group": "life", "name": "Leaf It to Me", "desc": "Reach Foraging 15", "of": ["life", "foraging"], "n": 15, "title": "Herbalist", "coins": 15000},
	"digging": {"group": "life", "name": "Can You Dig It", "desc": "Reach Digging 15", "of": ["life", "digging"], "n": 15, "title": "Treasure Hunter", "coins": 15000},
	"carpentry": {"group": "life", "name": "Plank You Very Much", "desc": "Reach Carpentry 15", "of": ["life", "carpentry"], "n": 15, "title": "Carpenter", "coins": 15000},
	"cooking": {"group": "life", "name": "Well Done", "desc": "Reach Cooking 15", "of": ["life", "cooking"], "n": 15, "title": "Chef", "coins": 15000},
	"alchemy": {"group": "life", "name": "Stirring Stuff", "desc": "Reach Alchemy 15", "of": ["life", "alchemy"], "n": 15, "title": "Alchemist", "coins": 15000},
	"gemcutting": {"group": "life", "name": "A Cut Above", "desc": "Reach Gemcutting 15", "of": ["life", "gemcutting"], "n": 15, "title": "Gem Cutter", "coins": 15000},
	"agility": {"group": "life", "name": "On Your Toes", "desc": "Reach Agility 15", "of": ["life", "agility"], "n": 15, "title": "Acrobat", "coins": 15000},
	"devotion": {"group": "life", "name": "Well Wisher", "desc": "Reach Devotion 15", "of": ["life", "devotion"], "n": 15, "title": "Devout", "coins": 15000},
	"devotion_40": {"group": "life", "name": "Holier Than Thou", "desc": "Reach Devotion 40", "of": ["life", "devotion"], "n": 40, "title": "High Priest", "coins": 250000},
	"bones_500": {"group": "life", "name": "No Bones About It", "desc": "Offer 500 bones to a well", "of": ["bones"], "n": 500, "title": "Bone Collector", "coins": 20000},
	"tithe": {"group": "life", "name": "Throwing Money at It", "desc": "Offer a platinum coin's worth to a well", "of": ["tithe"], "n": 1000000, "title": "Benefactor", "coins": 0},
	"trades": {"group": "life", "name": "Jack of All Trades", "desc": "Reach level 5 in every life skill", "of": ["trades", 5], "n": 11, "title": "Jack of All Trades", "coins": 30000, "sticker": "touch_wood"},
	"total_150": {"group": "life", "name": "Gainfully Employed", "desc": "Reach a total life level of 150", "of": ["total"], "n": 150, "title": "Master of Most", "coins": 200000, "sticker": "evergreen"},
	"footing": {"group": "home", "name": "Solid Ground", "desc": "See a foundation laid on your own plot", "of": ["house", ["foundation"]], "n": 1, "title": "Settler", "coins": 5000},
	"roofed": {"group": "home", "name": "A Roof Over Your Head", "desc": "Finish the great hall, chimney and all", "of": ["house", ["foundation", "floor", "frame", "walls", "roof", "doors", "hearth"]], "n": 7, "title": "Homeowner", "coins": 50000},
	"manor": {"group": "home", "name": "Lord of the Manor", "desc": "Build every part of the house", "of": ["house", []], "n": 13, "title": "Lord of the Manor", "coins": 300000, "sticker": "evergreen"},
	"furnished": {"group": "home", "name": "Lived In", "desc": "Fill 10 spots in your house", "of": ["spots"], "n": 10, "title": "Homemaker", "coins": 60000},
	"level_10": {"group": "self", "name": "Double Digits", "desc": "Reach level 10", "of": ["level"], "n": 10, "title": "Adventurer", "coins": 5000},
	"level_20": {"group": "self", "name": "Coming of Age", "desc": "Reach level 20", "of": ["level"], "n": 20, "title": "Hero", "coins": 50000, "sticker": "hot_stuff"},
	"places": {"group": "self", "name": "Wanderlust", "desc": "Set foot in 20 named places", "of": ["places"], "n": 20, "title": "Wanderer", "coins": 15000},
	"stickers": {"group": "self", "name": "Sticky Fingers", "desc": "Find 15 different stickers", "of": ["stickers"], "n": 15, "title": "Collector", "coins": 30000},
	"pet": {"group": "self", "name": "Not Alone", "desc": "Find a companion", "of": ["pets"], "n": 1, "title": "Pet Person", "coins": 20000},
	"rich": {"group": "self", "name": "Money Talks", "desc": "Hold a platinum coin", "of": ["coins"], "n": 1000000, "title": "Moneybags", "coins": 0},
}

static func count(id: String, p: Dictionary = Game.p) -> int:
	var of: Array = ALL[id].of
	var total := func(ids: Array) -> int: return ids.reduce(func(t, k): return t + p.best.get(k, {"kills": 0}).kills, 0)
	match of[0]:
		"kills": return total.call(of[1])
		"all": return total.call(p.best.keys())
		"superior": return p.best.values().reduce(func(t, b): return t + b.get("superior", 0), 0)
		"each": return of[1].filter(func(k): return p.best.get(k, {"kills": 0}).kills > 0).size()
		"clears":
			var d: Dictionary = p.delves.get(of[1], {"clears": 0})
			if of[2] <= 1: return d.clears
			var n := 0
			for t in d.get("tiers", {}): if t >= of[2]: n += d.tiers[t].clears
			return n
		"life": return p.life[of[1]].lv
		"trades": return p.life.values().filter(func(l): return l.lv >= of[1]).size()
		"total": return p.life.values().reduce(func(t, l): return t + l.lv, 0)
		"house": return p.house.parts.size() if of[1].is_empty() else of[1].filter(func(k): return p.house.parts.has(k)).size()
		"spots": return p.house.spots.size()
		"level": return p.level
		"places": return p.regions.size()
		"stickers": return p.stickers.size()
		"pets": return p.bag.filter(func(b): return Items.ALL[b.id].has("pet")).size()
		"coins": return p.coins
		"bones": return p.given.keys().reduce(func(t, k): return t + (p.given[k] if k != "coins" else 0), 0)
		"worship": return p.get("tithed", 0)
		"tithe": return p.given.get("coins", 0)
	return 0

static func done(id: String, p: Dictionary = Game.p) -> bool: return p.deeds.has(id)
## Hands out whatever has just been earned. Called every so often while you play.
static func look() -> void:
	var p := Game.p
	var new := []
	for id in ALL:
		if p.deeds.has(id) or count(id) < ALL[id].n: continue
		p.deeds[id] = int(Time.get_unix_time_from_system())
		p.coins += ALL[id].get("coins", 0)
		if ALL[id].has("sticker"): Stickers.gain(ALL[id].sticker)
		new.append(id)
	if new.is_empty(): return
	Sfx.play("level")
	if new.size() > 3: Game.banner.emit("%d achievements" % new.size(), "Earned already. See what they're worth under Achievements", Color("#ffe08a"))
	else: for i in new.size(): _tell(ALL[new[i]], i * 3.8)
	Game.save()
static func _tell(d: Dictionary, wait: float) -> void:
	var say := func(): Game.banner.emit(d.name, "%s.%s" % [d.desc, " New title: " + d.title if d.has("title") else ""], Color("#ffe08a"))
	if wait > 0: Game.after(wait, say)
	else: say.call()

# ---------- Titles ----------
## "class" is what you are, "job" what you became at 20, "" none at all, and the rest are earned.
static func titles(p: Dictionary = Game.p) -> Array: return ["class"] + (["job"] if p.job else []) + ALL.keys().filter(func(k): return p.deeds.has(k) and ALL[k].has("title"))
static func words(t: String, cls: String, job: String) -> String:
	match t:
		"class": return Classes.ALL[cls].name
		"job": return Jobs.ALL[job].name if job else Classes.ALL[cls].name
	return ALL[t].title if ALL.has(t) and ALL[t].has("title") else ""
static func mine() -> String: return words(Game.p.title, Game.p.cls, Game.p.job)
static func wear(t: String) -> void:
	Game.p.title = t
	Net.share_card()
