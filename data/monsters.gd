class_name Monsters
## Add a monster here, a sheet at assets/sprites/creatures/<id>.png, and a line in a map's SPAWNS (world/maps/).
## Optional extras: "lunge" leaps when striking, "pack" calls idle friends within that many meters, "weight" (0 to 1) resists
## knockback, "guard" is the share of frontal damage blocked until a heavy hit or skill breaks through, "shoots" makes it an
## archer, "boss" gives it a health bar and special attacks, "frame" is the size of one sprite frame in meters (3 unless set).
## Desert tricks: "still" waits in disguise until you're near, "burst" fires needles all around, "fly" is hover height, "burrow" travels
## underground and erupts in a ring, "evade" is the chance to flip clear of a hit, "combo" is strikes per attack, and "shoots" can
## have a "kind", a "count" with "spread" in degrees, and a "hex" (radius of a ground blast it alternates with its shots).
## "pursuit" marks a beast: when you run, it sprints after you at "speed" for "time" seconds, then needs "rest" seconds.
## "team" monsters fight together: they surround you, take turns, and come when a friend is hit. "arts" are extra moves, each with
## "rest" seconds in between: "leap" jumps onto where you stand, "volley" fans out shots, "gust" shoves you back, "ripple" sends eruptions
## along a line, "barrel" rolls straight at you, "vanish" reappears behind you, "rain" marks spots around you, "rally" speeds up nearby
## friends and "ward" halves the damage they take.
## Boss "near" and "far" list its moves in order, "calls" are the health shares at which "helpers" arrive. Red shapes on the ground mark "cleave" (a cone),
## "rush" (a lane), "howl" (a ring that is safe up close), "moonfall" (circles that chase you), "slam" and "pounce" (circles). "drink" is the health share at which it drinks and grows.

const ALL := {
	"slime": {"name": "Slime", "level": 1, "hp": 30, "atk": 12, "def": 0, "exp": 6, "coins": [2, 5], "speed": 2.4, "aggro": 6, "reach": 1.5, "windup": 0.55, "cooldown": 1.7, "size": 1, "move": "hop", "color": "#7ee06a", "desc": "A blob of meadow dew that learned to hold a grudge.", "drops": [{"id": "slime_gel", "rate": 0.6, "n": [1, 2]}, {"id": "health_potion", "rate": 0.04}], "rare": "prismatic_core", "superRare": "slime_king_crown"},
	"giant_rat": {"name": "Giant Rat", "level": 2, "hp": 52, "atk": 22, "def": 2, "exp": 12, "coins": [5, 11], "speed": 4.3, "aggro": 9, "reach": 1.6, "windup": 0.4, "cooldown": 1.3, "size": 1, "move": "run", "color": "#a08c86", "desc": "Nests in the old ruins. Quick, and never as alone as it looks.", "drops": [{"id": "rat_tail", "rate": 0.55}, {"id": "health_potion", "rate": 0.05}], "rare": "ratcatcher_signet", "superRare": "plaguefang_pendant"},
	"coyote": {"name": "Coyote", "level": 3, "hp": 85, "atk": 43, "def": 4, "exp": 20, "coins": [12, 22], "speed": 5.4, "aggro": 12, "reach": 2.6, "windup": 0.5, "cooldown": 1.8, "size": 1.1, "move": "run", "pursuit": {"speed": 13.0, "time": 2.0, "rest": 7}, "lunge": 9, "color": "#c08a52", "desc": "Hunts the red flats in pairs. Watch for the crouch before the leap.", "drops": [{"id": "coyote_pelt", "rate": 0.5}, {"id": "coyote_fang", "rate": 0.2}, {"id": "vigor_tonic", "rate": 0.05}], "rare": "moonpelt_cloak", "superRare": "nightstalker_eyes"},
	"wolf": {"name": "Wolf", "level": 4, "hp": 110, "atk": 54, "def": 5, "exp": 30, "coins": [18, 32], "speed": 5.9, "aggro": 12, "reach": 2.8, "windup": 0.45, "cooldown": 1.5, "size": 1.1, "move": "run", "pursuit": {"speed": 14.0, "time": 2.2, "rest": 6}, "lunge": 11, "pack": 11, "color": "#8d95a3", "desc": "Never hunts alone. If you see one, count again.", "drops": [{"id": "wolf_pelt", "rate": 0.5}, {"id": "health_potion", "rate": 0.05}], "rare": "winterfang", "superRare": "packleader_mantle"},
	"direwolf": {"name": "Direwolf", "level": 6, "hp": 200, "atk": 78, "def": 9, "exp": 57, "coins": [35, 60], "speed": 6.0, "aggro": 13, "reach": 3.6, "windup": 0.55, "cooldown": 1.6, "size": 1.5, "frame": 4.5, "move": "run", "pursuit": {"speed": 14.5, "time": 2.2, "rest": 6}, "lunge": 13, "pack": 12, "weight": 0.35, "color": "#5d5c74", "desc": "Shoulder-high on a tall man. Its howl empties the woods.", "drops": [{"id": "dire_fang", "rate": 0.4}, {"id": "wolf_pelt", "rate": 0.5}, {"id": "health_potion", "rate": 0.06}], "rare": "direclaw_gauntlets", "superRare": "howling_helm"},
	"bear": {"name": "Bear", "level": 8, "hp": 340, "atk": 104, "def": 14, "exp": 96, "coins": [60, 100], "speed": 4.9, "aggro": 9, "reach": 2.9, "windup": 0.7, "cooldown": 1.7, "size": 1.75, "frame": 4.5, "move": "run", "pursuit": {"speed": 13.0, "time": 2.0, "rest": 8}, "lunge": 8, "weight": 0.7, "color": "#7a5233", "desc": "Mostly wants to be left alone. Mostly.", "drops": [{"id": "bear_claw", "rate": 0.5}, {"id": "lake_trout", "rate": 0.3, "n": [1, 3]}], "rare": "clawmarked_ring", "superRare": "bearhide_cuirass"},
	"goblin_rogue": {"name": "Goblin Rogue", "level": 5, "hp": 105, "atk": 60, "def": 4, "exp": 39, "coins": [25, 45], "speed": 6.3, "aggro": 10, "reach": 3.0, "windup": 0.36, "cooldown": 1.1, "size": 0.95, "move": "run", "lunge": 12, "pack": 9, "color": "#79b04a", "desc": "Small knives, quick feet, no manners.", "drops": [{"id": "goblin_trinket", "rate": 0.5}, {"id": "vigor_tonic", "rate": 0.06}], "rare": "pickpocket_gloves", "superRare": "shadowstitch_cape"},
	"goblin_warrior": {"name": "Goblin Warrior", "level": 5, "hp": 170, "atk": 72, "def": 8, "exp": 44, "coins": [25, 45], "speed": 4.6, "aggro": 10, "reach": 2.0, "windup": 0.5, "cooldown": 1.3, "size": 1, "move": "run", "pack": 9, "weight": 0.2, "color": "#79b04a", "desc": "Yells first, swings second, thinks never.", "drops": [{"id": "goblin_trinket", "rate": 0.5}, {"id": "health_potion", "rate": 0.06}], "rare": "warpaint_greaves", "superRare": "gorehorn_helm"},
	"goblin_tank": {"name": "Goblin Tank", "level": 6, "hp": 260, "atk": 88, "def": 12, "exp": 57, "coins": [35, 60], "speed": 3.4, "aggro": 9, "reach": 2.1, "windup": 0.75, "cooldown": 1.6, "size": 1.15, "move": "run", "pack": 9, "weight": 0.7, "guard": 0.7, "color": "#689a45", "desc": "Its shield eats light blows. Break it with something heavier, or get behind.", "drops": [{"id": "goblin_trinket", "rate": 0.6}, {"id": "copper_ore", "rate": 0.4, "n": [1, 3]}], "rare": "bulwark_sabatons", "superRare": "unbroken_cuirass"},
	"goblin_ranger": {"name": "Goblin Ranger", "level": 5, "hp": 100, "atk": 52, "def": 4, "exp": 41, "coins": [25, 45], "speed": 4.6, "aggro": 14, "reach": 13, "windup": 0.65, "cooldown": 1.5, "size": 0.95, "move": "run", "pack": 9, "shoots": {"speed": 17, "keep": 7}, "color": "#7a7a3a", "desc": "Backs away while it draws. Close the gap or find a pillar.", "drops": [{"id": "goblin_trinket", "rate": 0.5}, {"id": "oak_log", "rate": 0.4, "n": [1, 3]}], "rare": "fletcher_goggles", "superRare": "hawkfeather_charm"},
	"goblin_chieftain": {"name": "Goblin Chieftain", "level": 8, "hp": 2000, "atk": 112, "def": 14, "exp": 480, "coins": [500, 800], "speed": 4.3, "aggro": 11, "reach": 3.1, "windup": 0.6, "cooldown": 1.2, "size": 1.8, "frame": 4.5, "move": "run", "weight": 0.95, "boss": {"title": "Lord of the Warren", "slam": 4.8, "near": ["swing", "swing", "slam"], "far": ["charge"], "calls": [0.66, 0.33]}, "color": "#5f8f3c", "desc": "Won the crown by being the last one standing on it.", "drops": [{"id": "goblin_trinket", "rate": 1.0, "n": [2, 4]}], "rare": "chieftain_signet", "superRare": "crown_of_teeth"},
	"alpha_wolf": {"name": "Alpha Wolf", "level": 9, "hp": 3400, "atk": 118, "def": 16, "exp": 780, "coins": [900, 1400], "speed": 5.6, "aggro": 16, "reach": 4.2, "windup": 0.6, "cooldown": 1.0, "size": 2.7, "frame": 7.4, "move": "run", "weight": 0.97, "boss": {"title": "First of the Moonhowl", "slam": 5.4, "near": ["swing", "cleave", "swing", "howl", "moonfall"], "far": ["pounce", "rush", "moonfall"], "calls": [0.7, 0.35], "helpers": ["wolf", "wolf"], "shout": "Awoooo!"}, "color": "#8f9cc0", "desc": "Twice the size of a bear and half as patient. The other wolves check with him before they howl.", "drops": [{"id": "alpha_pelt", "rate": 1.0, "n": [1, 2]}, {"id": "dire_fang", "rate": 1.0, "n": [2, 4]}, {"id": "wolf_pelt", "rate": 1.0, "n": [3, 6]}, {"id": "health_potion", "rate": 0.8, "n": [1, 3]}], "rare": "alphafang_ring", "superRare": "first_howl_collar"},
	"cinder_drake": {"name": "Cinder Drake", "level": 17, "hp": 14000, "atk": 228, "def": 29, "exp": 2700, "coins": [14000, 21000], "speed": 5.2, "aggro": 17, "reach": 4.4, "windup": 0.6, "cooldown": 1.0, "size": 2.3, "frame": 7.34, "move": "run", "weight": 0.97, "boss": {"title": "Too Young to Know Better", "slam": 5.6, "near": ["swing", "breath", "swing", "buffet", "slam"], "far": ["embers", "pounce"], "calls": [],
		"note": "When it rears back and breathes in, get behind it: the fire covers everything in front for about a second. Its wings throw you back, so keep clear of ledges. From far away it spits embers in a fan, or jumps on you."}, "color": "#c8502f", "desc": "Not a dragon yet. Big as a buffalo, mostly neck and elbows, and very keen to prove something.", "drops": [{"id": "drake_scale", "rate": 1.0, "n": [2, 4]}, {"id": "greater_potion", "rate": 1.0, "n": [1, 3]}, {"id": "greater_tonic", "rate": 0.6, "n": [1, 2]}], "rare": "emberheart_ring", "superRare": "drakewing_mantle"},
	# The Sunscar
	"cactoid": {"name": "Cactoid", "level": 10, "hp": 720, "atk": 145, "def": 18, "exp": 138, "coins": [140, 230], "speed": 2.6, "aggro": 6.5, "reach": 4.6, "windup": 0.7, "cooldown": 1.7, "size": 1.25, "frame": 4.5, "move": "run", "weight": 0.6, "still": true, "burst": {"count": 12, "range": 8.0, "speed": 12.0}, "team": true, "arts": [{"move": "leap", "radius": 2.6, "rest": 7}, {"move": "volley", "count": 5, "spread": 9, "kind": "needle", "speed": 17.0, "range": 13.0, "rest": 5}], "color": "#5fae4e", "desc": "Looks like every other cactus until you're close enough to regret it. Fires needles in all directions.", "drops": [{"id": "cactus_flesh", "rate": 0.55, "n": [1, 2]}, {"id": "greater_potion", "rate": 0.05}], "rare": "needleguard_ring", "superRare": "saguaro_crown"},
	"vulture": {"name": "Vulture", "level": 11, "hp": 580, "atk": 150, "def": 12, "exp": 153, "coins": [150, 250], "speed": 6.6, "aggro": 14, "reach": 5.0, "windup": 0.6, "cooldown": 1.9, "size": 1.2, "frame": 4.5, "move": "fly", "lunge": 15, "fly": 1.7, "pack": 10, "team": true, "arts": [{"move": "leap", "radius": 2.4, "rest": 7}, {"move": "gust", "range": 7.0, "rest": 9}], "color": "#6a5148", "desc": "Circles for hours, then doesn't. Hit it as it comes down.", "drops": [{"id": "vulture_plume", "rate": 0.55}, {"id": "greater_tonic", "rate": 0.05}], "rare": "carrion_plume", "superRare": "buzzard_cloak"},
	"sand_worm": {"name": "Sand Worm", "level": 12, "hp": 1000, "atk": 180, "def": 16, "exp": 198, "coins": [190, 310], "speed": 5.6, "aggro": 15, "reach": 1.6, "windup": 0.85, "cooldown": 0.6, "size": 1.7, "frame": 6.6, "move": "burrow", "weight": 1.0, "burrow": {"radius": 2.7, "up": 2.6}, "team": true, "arts": [{"move": "ripple", "count": 5, "radius": 1.9, "rest": 6}], "color": "#c98a5a", "desc": "Follows footsteps from below, and can't be touched down there. Leave the ring before it surfaces, then hit it while it's up.", "drops": [{"id": "worm_tooth", "rate": 0.5, "n": [1, 2]}, {"id": "greater_potion", "rate": 0.06}], "rare": "wormtooth_band", "superRare": "duneswallower_plate"},
	"golden_beetle": {"name": "Golden Beetle", "level": 13, "hp": 860, "atk": 160, "def": 24, "exp": 192, "coins": [900, 1500], "speed": 4.6, "aggro": 9, "reach": 4.0, "windup": 0.6, "cooldown": 1.6, "size": 1.15, "frame": 4.5, "move": "run", "lunge": 14, "weight": 0.6, "guard": 0.6, "team": true, "arts": [{"move": "leap", "radius": 2.8, "rest": 8}, {"move": "barrel", "rest": 6}], "color": "#ffcf4a", "desc": "Worth its weight, and it weighs plenty. The shell turns light blows from the front.", "drops": [{"id": "gilded_shell", "rate": 0.5}, {"id": "sunsteel_ore", "rate": 0.3, "n": [1, 3]}], "rare": "gilded_scarab", "superRare": "scarab_greaves"},
	"sphinx": {"name": "The Sphinx", "level": 14, "hp": 7600, "atk": 190, "def": 26, "exp": 1650, "coins": [9000, 14000], "speed": 4.6, "aggro": 15, "reach": 3.8, "windup": 0.65, "cooldown": 1.1, "size": 2.6, "frame": 7.0, "move": "run", "weight": 0.97, "boss": {"title": "Keeper of the Question", "slam": 5.6, "near": ["swing", "swing", "slam"], "far": ["pounce", "gaze"], "calls": [], "storm": 0.5}, "color": "#d9b066", "desc": "Asks one riddle. Nobody has ever heard it over the screaming.", "drops": [{"id": "riddle_stone", "rate": 1.0, "n": [1, 2]}, {"id": "greater_potion", "rate": 0.8, "n": [1, 3]}], "rare": "riddler_eyes", "superRare": "sphinx_nemes"},
	"sandgoblin_rogue": {"name": "Sand Goblin Rogue", "level": 12, "hp": 600, "atk": 146, "def": 12, "exp": 177, "coins": [180, 300], "speed": 7.0, "aggro": 12, "reach": 3.6, "windup": 0.32, "cooldown": 1.1, "size": 1, "move": "run", "lunge": 14, "pack": 10, "evade": 0.38, "combo": 2, "team": true, "arts": [{"move": "vanish", "rest": 8}, {"move": "leap", "radius": 2.0, "rest": 9}], "color": "#d9a566", "desc": "Flips out of the way, then stabs twice. Commit to your swing after it lands.", "drops": [{"id": "sunbleached_charm", "rate": 0.5}, {"id": "greater_tonic", "rate": 0.06}], "rare": "jackal_sandals", "superRare": "mirage_veil"},
	"sandgoblin_ranger": {"name": "Sand Goblin Ranger", "level": 12, "hp": 540, "atk": 118, "def": 10, "exp": 177, "coins": [180, 300], "speed": 5.4, "aggro": 15, "reach": 14, "windup": 0.6, "cooldown": 1.5, "size": 1, "move": "run", "pack": 10, "evade": 0.3, "shoots": {"kind": "arrow", "speed": 20, "keep": 7, "count": 3, "spread": 13}, "team": true, "arts": [{"move": "rain", "count": 4, "radius": 1.8, "rest": 8}], "color": "#c99a5c", "desc": "Three arrows at a time, and a backflip for anyone who gets close.", "drops": [{"id": "sunbleached_charm", "rate": 0.5}, {"id": "ironpalm_log", "rate": 0.4, "n": [1, 3]}], "rare": "sunpierce_lens", "superRare": "falconer_grips"},
	"sandgoblin_tank": {"name": "Sand Goblin Tank", "level": 13, "hp": 1250, "atk": 182, "def": 24, "exp": 219, "coins": [230, 370], "speed": 4.0, "aggro": 10, "reach": 4.2, "windup": 0.7, "cooldown": 1.6, "size": 1.2, "move": "run", "pack": 10, "lunge": 11, "weight": 0.75, "guard": 0.75, "team": true, "arts": [{"move": "leap", "radius": 3.2, "rest": 9}, {"move": "rally", "range": 13.0, "rest": 14}], "color": "#b98a50", "desc": "Charges behind a bronze shield. Heavy hits and skills go through it. So does a stab in the back.", "drops": [{"id": "sunbleached_charm", "rate": 0.6}, {"id": "sunsteel_ore", "rate": 0.4, "n": [1, 3]}], "rare": "bronzebound_greaves", "superRare": "bastion_helm"},
	"sandgoblin_mage": {"name": "Sand Goblin Mage", "level": 13, "hp": 520, "atk": 160, "def": 8, "exp": 207, "coins": [230, 370], "speed": 4.6, "aggro": 15, "reach": 13, "windup": 0.75, "cooldown": 1.7, "size": 1, "move": "run", "pack": 10, "shoots": {"kind": "fire", "speed": 13, "keep": 6.5, "hex": 2.5}, "team": true, "arts": [{"move": "ward", "range": 14.0, "rest": 11}], "color": "#e0a94e", "desc": "Throws fire, then calls the sand up under your feet. When a ring appears, move.", "drops": [{"id": "sunbleached_charm", "rate": 0.5}, {"id": "sunbloom", "rate": 0.4, "n": [1, 3]}], "rare": "hexglass_studs", "superRare": "suncaller_mantle"},
	"sandgoblin_chieftain": {"name": "Sand Goblin Chieftain", "level": 15, "hp": 8600, "atk": 162, "def": 28, "exp": 2250, "coins": [14000, 20000], "speed": 5.0, "aggro": 13, "reach": 3.3, "windup": 0.5, "cooldown": 1.0, "size": 1.75, "frame": 5.7, "move": "run", "weight": 0.96, "boss": {"title": "Warlord of the Sunken King", "slam": 5.0, "near": ["swing", "swing", "whirl"], "far": ["charge"], "calls": [], "drink": 0.5, "grow": 2.0, "power": 2.0, "haste": 1.5}, "color": "#c98f4a", "desc": "Two swords, each the size of his last rival. Keeps something stronger in a bottle for when he's losing.", "drops": [{"id": "sunbleached_charm", "rate": 1.0, "n": [2, 5]}], "rare": "warlord_seal", "superRare": "colossus_gauntlets"},
}

## Each level a monster has over you makes it hit harder and shrug off more. Nothing changes for equal or lower levels.
const GAP_HURT := 0.18
const GAP_TOUGH := 0.09
static func hurts(level: int) -> float: return 1.0 + GAP_HURT * maxi(0, level - Game.p.level)
static func shrugs(level: int) -> float: return maxf(0.15, 1.0 - GAP_TOUGH * maxi(0, level - Game.p.level))

## Any monster can turn up Superior: another color, a level higher, tougher, and worth three times as much.
const SUPERIOR_RATE := 1.0 / 50.0
const SUPERIOR := {"hp": 1.6, "atk": 1.12, "def": 1.1, "rewards": 3, "size": 1.1}
static var _superior := {}
static func superior(id: String) -> Dictionary:
	if not _superior.has(id):
		var d: Dictionary = ALL[id].duplicate()
		d.name = "Superior " + d.name.trim_prefix("The ")
		d.level += 1
		for k in ["hp", "atk", "def"]: d[k] = roundi(d[k] * SUPERIOR[k])
		d.exp *= SUPERIOR.rewards
		d.coins = d.coins.map(func(c): return c * SUPERIOR.rewards)
		d.color = "#ffd23d"
		_superior[id] = d
	return _superior[id]

# ---------- Dungeon tiers ----------
## What an ordinary monster of each level is worth, in between numbers filled in: [level, hp, attack, defense, exp, coins].
## A dungeon tier moves its monsters up or down this table, and they keep whatever makes them better or worse than ordinary.
const CURVE := [[1, 30, 12, 0, 6, 3.5], [2, 52, 22, 2, 12, 8], [3, 85, 43, 4, 19.5, 17], [4, 110, 54, 5, 30, 25], [5, 150, 64, 7, 40.5, 35], [6, 210, 80, 9, 57, 47], [8, 320, 104, 13, 90, 80],
	[10, 680, 145, 17, 142.5, 185], [12, 860, 160, 18, 183, 245], [13, 1000, 172, 19, 207, 300], [15, 1400, 195, 22, 270, 420], [20, 2600, 265, 30, 495, 900], [26, 4600, 360, 40, 840, 1600]]
static func usual(level: float, stat: int) -> float:
	for i in CURVE.size() - 1:
		if level <= CURVE[i + 1][0]: return lerpf(CURVE[i][stat], CURVE[i + 1][stat], clampf(inverse_lerp(CURVE[i][0], CURVE[i + 1][0], level), 0, 1))
	return CURVE[-1][stat]
## The level a monster fights at in a dungeon's tier. Its captains and boss stay a step or two above the rest, a little less so in tier 1.
static func level_in(id: String, dungeon: String, tier: int) -> float:
	var d := WorldMap.info(dungeon)
	return d.LEVELS[tier - 1] + minf(clampi(ALL[id].level - d.BASE, 0, 3), 1.5 if tier == 1 else 3.0)
const BOSS_HP := 1.8 ## a dungeon's boss has a whole party to deal with
static var _tiered := {}
## A monster as it is right here: as listed, or made over for the dungeon tier you're in.
static func of(id: String, up := false) -> Dictionary:
	var base: Dictionary = superior(id) if up else ALL[id]
	return base if WorldMap.tier == 0 else tiered(id, WorldMap.id, WorldMap.tier, up)
static func tiered(id: String, dungeon: String, tier: int, up := false) -> Dictionary:
	var base: Dictionary = superior(id) if up else ALL[id]
	var key := "%s %s %d %s" % [id, dungeon, tier, up]
	if not _tiered.has(key):
		var d := base.duplicate()
		var was: int = ALL[id].level
		var now := level_in(id, dungeon, tier)
		var k := func(stat: int) -> float: return usual(now, stat) / usual(was, stat)
		d.level = roundi(now) + int(up)
		d.hp = maxi(8, roundi(d.hp * k.call(1) * (BOSS_HP if d.has("boss") else 1.0)))
		d.atk = maxi(4, roundi(d.atk * k.call(2)))
		d.def = roundi(d.def * k.call(3))
		d.exp = maxi(2, roundi(d.exp * k.call(4) * Spoils.EXP[tier - 1]))
		d.coins = d.coins.map(func(c): return maxi(1, roundi(c * k.call(5) * Spoils.COINS[tier - 1])))
		_tiered[key] = d
	return _tiered[key]

const RARE_RATE := 1.0 / 500.0
const SUPER_RATE := 1.0 / 2500.0

## Each kill gives 1 rank exp. "at" is the total needed to hold that rank.
const RANKS := [{"name": "F", "at": 0}, {"name": "E", "at": 10}, {"name": "D", "at": 30}, {"name": "C", "at": 75}, {"name": "B", "at": 150}, {"name": "A", "at": 300}, {"name": "S", "at": 600}, {"name": "SS", "at": 1200}, {"name": "SSS", "at": 2500}, {"name": "SSS+", "at": 5000}, {"name": "Mastered", "at": 10000}]
const COIN_PER_RANK := 10 # percent

# ---------- Elements ----------
## What a monster's attacks carry ("hits", or "moves" for particular ones), and which elements hurt it more or less.
const NATURE := {
	"slime": {"hits": "water", "weak": ["lightning", "ice"], "strong": ["water"]},
	"giant_rat": {"hits": "poison", "weak": ["fire"], "strong": ["poison"]},
	"coyote": {"weak": ["ice"], "strong": ["earth"]},
	"wolf": {"weak": ["fire"], "strong": ["ice"]},
	"direwolf": {"hits": "ice", "weak": ["fire", "holy"], "strong": ["ice", "dark"]},
	"bear": {"hits": "earth", "weak": ["poison", "fire"], "strong": ["earth"]},
	"goblin_rogue": {"hits": "poison", "weak": ["holy"], "strong": ["poison"]},
	"goblin_warrior": {"weak": ["ice", "holy"], "strong": ["earth"]},
	"goblin_tank": {"hits": "earth", "weak": ["lightning"], "strong": ["earth", "fire"]},
	"goblin_ranger": {"hits": "fire", "weak": ["water", "holy"], "strong": ["fire"]},
	"goblin_chieftain": {"moves": {"slam": "earth", "charge": "fire"}, "weak": ["holy", "water"], "strong": ["earth", "dark"]},
	"alpha_wolf": {"moves": {"howl": "ice", "moonfall": "dark", "cleave": "dragon"}, "weak": ["fire", "holy"], "strong": ["ice", "dark"]},
	"cinder_drake": {"hits": "dragon", "moves": {"breath": "fire", "embers": "fire", "slam": "earth", "buffet": "air"}, "weak": ["ice", "water"], "strong": ["fire", "earth"]},
	"cactoid": {"hits": "poison", "weak": ["fire"], "strong": ["water", "poison"]},
	"vulture": {"hits": "air", "weak": ["lightning", "ice"], "strong": ["earth", "air"]},
	"sand_worm": {"hits": "earth", "weak": ["water", "ice"], "strong": ["earth", "fire"]},
	"golden_beetle": {"hits": "holy", "weak": ["dark", "earth"], "strong": ["holy", "lightning"]},
	"sphinx": {"moves": {"gaze": "fire", "slam": "earth", "pounce": "holy"}, "weak": ["dark", "water"], "strong": ["holy", "fire"]},
	"sandgoblin_rogue": {"hits": "dark", "weak": ["holy", "water"], "strong": ["dark"]},
	"sandgoblin_ranger": {"hits": "lightning", "weak": ["earth", "water"], "strong": ["lightning"]},
	"sandgoblin_tank": {"hits": "earth", "weak": ["water", "lightning"], "strong": ["earth"]},
	"sandgoblin_mage": {"hits": "fire", "weak": ["water", "ice"], "strong": ["fire"]},
	"sandgoblin_chieftain": {"hits": "dragon", "weak": ["ice", "holy"], "strong": ["fire", "earth"]},
}
const WEAK := 1.5
const STRONG := 0.5
## How much of an element's damage this monster takes. Dragon damage ignores all of it.
static func takes(id: String, element: String) -> float:
	if element == "dragon": return 1.0
	return WEAK if element in NATURE[id].get("weak", []) else (STRONG if element in NATURE[id].get("strong", []) else 1.0)
## The element behind one of its moves, or "".
static func element(id: String, move := "") -> String: return NATURE[id].get("moves", {}).get(move, NATURE[id].get("hits", ""))
const ELEMENTAL := 0.4 ## share of an elemental attack that is the element's
