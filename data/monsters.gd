class_name Monsters
## A new monster also needs its tags in TAGS below, which decide what bones it leaves.
## Add a monster here, a sheet at assets/sprites/creatures/<id>.png, and a line in a map's SPAWNS (world/maps/).
## Optional extras: "lunge" leaps when striking, "pack" calls idle friends within that many meters, "weight" (0 to 1) resists
## knockback, "guard" is the share of frontal damage blocked until a heavy hit or skill breaks through, "shoots" makes it an
## archer, "boss" gives it a health bar and special attacks, "frame" is the size of one sprite frame in meters (3 unless set).
## Desert tricks: "still" waits in disguise until you're near, "burst" fires needles all around, "fly" is hover height, "burrow" travels
## underground and erupts in a ring, "evade" is the chance to flip clear of a hit, "combo" is strikes per attack, and "shoots" can
## have a "kind", a "count" with "spread" in degrees, and a "hex" (radius of a ground blast it alternates with its shots).
## "layers" is how many times it has to be broken down and worked like a node before it falls.
## "pursuit" marks a beast: when you run, it sprints after you at "speed" for "time" seconds, then needs "rest" seconds.
## "team" monsters fight together: they surround you, take turns, and come when a friend is hit. "arts" are extra moves, each with
## "rest" seconds in between: "leap" jumps onto where you stand, "volley" fans out shots, "gust" shoves you back, "ripple" sends eruptions
## along a line, "barrel" rolls straight at you, "vanish" reappears behind you, "rain" marks spots around you, "rally" speeds up nearby
## friends and "ward" halves the damage they take.
## "ceiling" ones hang that high up until you pass underneath, and a "mist" one leaves a poison cloud that wide when it falls. "gourd"
## lobs something nasty, "lash" sweeps everything in front and "jet" fires a straight line.
## A boss with "heads" can only be hurt by hurting those: each is a monster of its own ("part"), run from Mob._conduct. "spit" is what
## "embers" throws, and "reach" how far off it will start something.
## Boss "near" and "far" list its moves in order, "calls" are the health shares at which "helpers" arrive. Red shapes on the ground mark "cleave" (a cone),
## "rush" (a lane), "howl" (a ring that is safe up close), "moonfall" (circles that chase you), "slam" and "pounce" (circles). "drink" is the health share at which it drinks and grows.

const ALL := {
	"slime": {"name": "Slime", "level": 1, "hp": 30, "atk": 12, "def": 0, "exp": 4, "coins": [1, 3], "speed": 2.4, "aggro": 6, "reach": 1.5, "windup": 0.55, "cooldown": 1.7, "size": 1, "move": "hop", "color": "#7ee06a", "drops": [{"id": "slime_gel", "rate": 0.6, "n": [1, 2]}, {"id": "health_potion", "rate": 0.04}], "rare": "prismatic_core", "superRare": "slime_king_crown"},
	"giant_rat": {"name": "Giant Rat", "level": 2, "hp": 52, "atk": 22, "def": 2, "exp": 8, "coins": [3, 4], "speed": 4.3, "aggro": 9, "reach": 1.6, "windup": 0.4, "cooldown": 1.3, "size": 1, "move": "run", "color": "#a08c86", "drops": [{"id": "rat_tail", "rate": 0.55}, {"id": "health_potion", "rate": 0.05}], "rare": "ratcatcher_signet", "superRare": "plaguefang_pendant"},
	"coyote": {"name": "Coyote", "level": 3, "hp": 85, "atk": 43, "def": 4, "exp": 13, "coins": [4, 6], "speed": 5.4, "aggro": 12, "reach": 2.6, "windup": 0.5, "cooldown": 1.8, "size": 1.1, "move": "run", "pursuit": {"speed": 13.0, "time": 2.0, "rest": 7}, "lunge": 9, "color": "#c08a52", "drops": [{"id": "coyote_pelt", "rate": 0.5}, {"id": "coyote_fang", "rate": 0.2}, {"id": "vigor_tonic", "rate": 0.05}], "rare": "moonpelt_cloak", "superRare": "nightstalker_eyes"},
	"wolf": {"name": "Wolf", "level": 4, "hp": 110, "atk": 54, "def": 5, "exp": 20, "coins": [5, 7], "speed": 5.9, "aggro": 12, "reach": 2.8, "windup": 0.45, "cooldown": 1.5, "size": 1.1, "move": "run", "pursuit": {"speed": 14.0, "time": 2.2, "rest": 6}, "lunge": 11, "pack": 11, "color": "#8d95a3", "drops": [{"id": "wolf_pelt", "rate": 0.5}, {"id": "health_potion", "rate": 0.05}], "rare": "winterfang", "superRare": "packleader_mantle"},
	"direwolf": {"name": "Direwolf", "level": 6, "hp": 200, "atk": 78, "def": 9, "exp": 38, "coins": [7, 10], "speed": 6.0, "aggro": 13, "reach": 3.6, "windup": 0.55, "cooldown": 1.6, "size": 1.5, "frame": 4.5, "move": "run", "pursuit": {"speed": 14.5, "time": 2.2, "rest": 6}, "lunge": 13, "pack": 12, "weight": 0.35, "color": "#5d5c74", "drops": [{"id": "dire_fang", "rate": 0.4}, {"id": "wolf_pelt", "rate": 0.5}, {"id": "health_potion", "rate": 0.06}], "rare": "direclaw_gauntlets", "superRare": "howling_helm"},
	"bear": {"name": "Bear", "level": 8, "hp": 340, "atk": 104, "def": 14, "exp": 64, "coins": [10, 14], "speed": 4.9, "aggro": 9, "reach": 2.9, "windup": 0.7, "cooldown": 1.7, "size": 1.75, "frame": 4.5, "move": "run", "pursuit": {"speed": 13.0, "time": 2.0, "rest": 8}, "lunge": 8, "weight": 0.7, "color": "#7a5233", "drops": [{"id": "bear_claw", "rate": 0.5}, {"id": "lake_trout", "rate": 0.3, "n": [1, 3]}], "rare": "clawmarked_ring", "superRare": "bearhide_cuirass"},
	"goblin_rogue": {"name": "Goblin Rogue", "level": 5, "hp": 105, "atk": 60, "def": 4, "exp": 26, "coins": [6, 9], "speed": 6.3, "aggro": 10, "reach": 3.0, "windup": 0.36, "cooldown": 1.1, "size": 0.95, "move": "run", "lunge": 12, "pack": 9, "color": "#79b04a", "drops": [{"id": "goblin_trinket", "rate": 0.5}, {"id": "vigor_tonic", "rate": 0.06}], "rare": "pickpocket_gloves", "superRare": "shadowstitch_cape"},
	"goblin_warrior": {"name": "Goblin Warrior", "level": 5, "hp": 170, "atk": 72, "def": 8, "exp": 29, "coins": [6, 9], "speed": 4.6, "aggro": 10, "reach": 2.0, "windup": 0.5, "cooldown": 1.3, "size": 1, "move": "run", "pack": 9, "weight": 0.2, "color": "#79b04a", "drops": [{"id": "goblin_trinket", "rate": 0.5}, {"id": "health_potion", "rate": 0.06}], "rare": "warpaint_greaves", "superRare": "gorehorn_helm"},
	"goblin_tank": {"name": "Goblin Tank", "level": 6, "hp": 260, "atk": 88, "def": 12, "exp": 38, "coins": [7, 10], "speed": 3.4, "aggro": 9, "reach": 2.1, "windup": 0.75, "cooldown": 1.6, "size": 1.15, "move": "run", "pack": 9, "weight": 0.7, "guard": 0.7, "color": "#689a45", "drops": [{"id": "goblin_trinket", "rate": 0.6}, {"id": "copper_ore", "rate": 0.4, "n": [1, 3]}], "rare": "bulwark_sabatons", "superRare": "unbroken_cuirass"},
	"goblin_ranger": {"name": "Goblin Ranger", "level": 5, "hp": 100, "atk": 52, "def": 4, "exp": 27, "coins": [6, 9], "speed": 4.6, "aggro": 14, "reach": 13, "windup": 0.65, "cooldown": 1.5, "size": 0.95, "move": "run", "pack": 9, "shoots": {"speed": 17, "keep": 7}, "color": "#7a7a3a", "drops": [{"id": "goblin_trinket", "rate": 0.5}, {"id": "oak_log", "rate": 0.4, "n": [1, 3]}], "rare": "fletcher_goggles", "superRare": "hawkfeather_charm"},
	"goblin_chieftain": {"name": "Goblin Chieftain", "level": 8, "hp": 2000, "atk": 112, "def": 14, "exp": 320, "coins": [54, 84], "speed": 4.3, "aggro": 11, "reach": 3.1, "windup": 0.6, "cooldown": 1.2, "size": 1.8, "frame": 4.5, "move": "run", "weight": 0.95, "boss": {"slam": 4.8, "near": ["swing", "swing", "slam"], "far": ["charge"], "calls": [0.66, 0.33]}, "color": "#5f8f3c", "drops": [{"id": "goblin_trinket", "rate": 1.0, "n": [2, 4]}], "rare": "chieftain_signet", "superRare": "crown_of_teeth"},
	"alpha_wolf": {"name": "Alpha Wolf", "level": 9, "hp": 3400, "atk": 118, "def": 16, "exp": 520, "coins": [94, 140], "speed": 5.6, "aggro": 16, "reach": 4.2, "windup": 0.6, "cooldown": 1.0, "size": 2.7, "frame": 7.4, "move": "run", "weight": 0.97, "boss": {"slam": 5.4, "near": ["swing", "cleave", "swing", "howl", "moonfall"], "far": ["pounce", "rush", "moonfall"], "calls": [0.7, 0.35], "helpers": ["wolf", "wolf"], "shout": "Awoooo!"}, "color": "#8f9cc0", "drops": [{"id": "alpha_pelt", "rate": 1.0, "n": [1, 2]}, {"id": "dire_fang", "rate": 1.0, "n": [2, 4]}, {"id": "wolf_pelt", "rate": 1.0, "n": [3, 6]}, {"id": "health_potion", "rate": 0.8, "n": [1, 3]}], "rare": "alphafang_ring", "superRare": "first_howl_collar"},
	"cinder_drake": {"name": "Cinder Drake", "level": 17, "hp": 14000, "atk": 228, "def": 29, "exp": 1800, "coins": [1400, 2100], "speed": 5.2, "aggro": 17, "reach": 4.4, "windup": 0.6, "cooldown": 1.0, "size": 2.3, "frame": 7.34, "move": "run", "weight": 0.97, "boss": {"slam": 5.6, "near": ["swing", "breath", "swing", "buffet", "slam"], "far": ["embers", "pounce"], "calls": [],
		"note": "When it rears back and breathes in, get behind it: the fire covers everything in front for about a second. Its wings throw you back, so keep clear of ledges. From far away it spits embers in a fan, or jumps on you."}, "color": "#c8502f", "drops": [{"id": "drake_scale", "rate": 1.0, "n": [2, 4]}, {"id": "greater_potion", "rate": 1.0, "n": [1, 3]}, {"id": "greater_tonic", "rate": 0.6, "n": [1, 2]}], "rare": "emberheart_ring", "superRare": "drakewing_mantle"},
	# The Sunscar
	"scorchmaw": {"name": "Scorchmaw", "level": 18, "hp": 17500, "atk": 236, "def": 30, "exp": 2080, "coins": [1700, 2500], "speed": 6.4, "aggro": 18, "reach": 3.6, "windup": 0.95, "cooldown": 0.5, "size": 2.6, "frame": 9.6, "move": "burrow", "weight": 1.0, "burrow": {"radius": 5.0, "up": 2.3}, "boss": {"slam": 5.0, "near": ["swing", "breath", "swing", "meteors", "embers"], "far": ["embers", "furrow", "meteors", "furrow"], "calls": [],
		"note": "It travels under the sand, where nothing can touch it. When it stops and the ring closes, get out of the circle, then hit it while it sways in the open. Above ground it spits fire in a fan, breathes it over everything in front, and coughs it up to rain down where you're standing."}, "color": "#e0402a", "drops": [{"id": "scorched_horn", "rate": 1.0, "n": [1, 2]}, {"id": "worm_tooth", "rate": 1.0, "n": [4, 8]}, {"id": "greater_potion", "rate": 1.0, "n": [1, 3]}], "rare": "maw_band", "superRare": "furnace_heart"},
	"cactoid": {"name": "Cactoid", "level": 10, "hp": 720, "atk": 145, "def": 18, "exp": 92, "coins": [18, 27], "speed": 2.6, "aggro": 6.5, "reach": 4.6, "windup": 0.7, "cooldown": 1.7, "size": 1.25, "frame": 4.5, "move": "run", "weight": 0.6, "still": true, "burst": {"count": 12, "range": 8.0, "speed": 12.0}, "team": true, "arts": [{"move": "leap", "radius": 2.6, "rest": 7}, {"move": "volley", "count": 5, "spread": 9, "kind": "needle", "speed": 17.0, "range": 13.0, "rest": 5}], "color": "#5fae4e", "drops": [{"id": "cactus_flesh", "rate": 0.55, "n": [1, 2]}, {"id": "greater_potion", "rate": 0.05}], "rare": "needleguard_ring", "superRare": "saguaro_crown"},
	"vulture": {"name": "Vulture", "level": 11, "hp": 580, "atk": 150, "def": 12, "exp": 102, "coins": [19, 29], "speed": 6.6, "aggro": 14, "reach": 5.0, "windup": 0.6, "cooldown": 1.9, "size": 1.2, "frame": 4.5, "move": "fly", "lunge": 15, "fly": 1.7, "pack": 10, "team": true, "arts": [{"move": "leap", "radius": 2.4, "rest": 7}, {"move": "gust", "range": 7.0, "rest": 9}], "color": "#6a5148", "drops": [{"id": "vulture_plume", "rate": 0.55}, {"id": "greater_tonic", "rate": 0.05}], "rare": "carrion_plume", "superRare": "buzzard_cloak"},
	"sand_worm": {"name": "Sand Worm", "level": 12, "hp": 1000, "atk": 180, "def": 16, "exp": 132, "coins": [23, 35], "speed": 5.6, "aggro": 15, "reach": 1.6, "windup": 0.85, "cooldown": 0.6, "size": 1.7, "frame": 6.6, "move": "burrow", "weight": 1.0, "burrow": {"radius": 2.7, "up": 2.6}, "team": true, "arts": [{"move": "ripple", "count": 5, "radius": 1.9, "rest": 6}], "color": "#c98a5a", "drops": [{"id": "worm_tooth", "rate": 0.5, "n": [1, 2]}, {"id": "greater_potion", "rate": 0.06}], "rare": "wormtooth_band", "superRare": "duneswallower_plate"},
	"golden_beetle": {"name": "Golden Beetle", "level": 13, "hp": 860, "atk": 160, "def": 24, "exp": 128, "coins": [94, 150], "speed": 4.6, "aggro": 9, "reach": 4.0, "windup": 0.6, "cooldown": 1.6, "size": 1.15, "frame": 4.5, "move": "run", "lunge": 14, "weight": 0.6, "guard": 0.6, "team": true, "arts": [{"move": "leap", "radius": 2.8, "rest": 8}, {"move": "barrel", "rest": 6}], "color": "#ffcf4a", "drops": [{"id": "gilded_shell", "rate": 0.5}, {"id": "sunsteel_ore", "rate": 0.3, "n": [1, 3]}], "rare": "gilded_scarab", "superRare": "scarab_greaves"},
	"sphinx": {"name": "Sphinx", "level": 14, "hp": 7600, "atk": 190, "def": 26, "exp": 1100, "coins": [900, 1400], "speed": 4.6, "aggro": 15, "reach": 3.8, "windup": 0.65, "cooldown": 1.1, "size": 2.6, "frame": 7.0, "move": "run", "weight": 0.97, "boss": {"slam": 5.6, "near": ["swing", "swing", "slam"], "far": ["pounce", "gaze"], "calls": [], "storm": 0.5}, "color": "#d9b066", "drops": [{"id": "riddle_stone", "rate": 1.0, "n": [1, 2]}, {"id": "greater_potion", "rate": 0.8, "n": [1, 3]}], "rare": "riddler_eyes", "superRare": "sphinx_nemes"},
	"sandgoblin_rogue": {"name": "Sand Goblin Rogue", "level": 12, "hp": 600, "atk": 146, "def": 12, "exp": 118, "coins": [22, 34], "speed": 7.0, "aggro": 12, "reach": 3.6, "windup": 0.32, "cooldown": 1.1, "size": 1, "move": "run", "lunge": 14, "pack": 10, "evade": 0.38, "combo": 2, "team": true, "arts": [{"move": "vanish", "rest": 8}, {"move": "leap", "radius": 2.0, "rest": 9}], "color": "#d9a566", "drops": [{"id": "sunbleached_charm", "rate": 0.5}, {"id": "greater_tonic", "rate": 0.06}], "rare": "jackal_sandals", "superRare": "mirage_veil"},
	"sandgoblin_ranger": {"name": "Sand Goblin Ranger", "level": 12, "hp": 540, "atk": 118, "def": 10, "exp": 118, "coins": [22, 34], "speed": 5.4, "aggro": 15, "reach": 14, "windup": 0.6, "cooldown": 1.5, "size": 1, "move": "run", "pack": 10, "evade": 0.3, "shoots": {"kind": "arrow", "speed": 20, "keep": 7, "count": 3, "spread": 13}, "team": true, "arts": [{"move": "rain", "count": 4, "radius": 1.8, "rest": 8}], "color": "#c99a5c", "drops": [{"id": "sunbleached_charm", "rate": 0.5}, {"id": "ironpalm_log", "rate": 0.4, "n": [1, 3]}], "rare": "sunpierce_lens", "superRare": "falconer_grips"},
	"sandgoblin_tank": {"name": "Sand Goblin Tank", "level": 13, "hp": 1250, "atk": 182, "def": 24, "exp": 146, "coins": [27, 41], "speed": 4.0, "aggro": 10, "reach": 4.2, "windup": 0.7, "cooldown": 1.6, "size": 1.2, "move": "run", "pack": 10, "lunge": 11, "weight": 0.75, "guard": 0.75, "team": true, "arts": [{"move": "leap", "radius": 3.2, "rest": 9}, {"move": "rally", "range": 13.0, "rest": 14}], "color": "#b98a50", "drops": [{"id": "sunbleached_charm", "rate": 0.6}, {"id": "sunsteel_ore", "rate": 0.4, "n": [1, 3]}], "rare": "bronzebound_greaves", "superRare": "bastion_helm"},
	"sandgoblin_mage": {"name": "Sand Goblin Mage", "level": 13, "hp": 520, "atk": 160, "def": 8, "exp": 138, "coins": [27, 41], "speed": 4.6, "aggro": 15, "reach": 13, "windup": 0.75, "cooldown": 1.7, "size": 1, "move": "run", "pack": 10, "shoots": {"kind": "fire", "speed": 13, "keep": 6.5, "hex": 2.5}, "team": true, "arts": [{"move": "ward", "range": 14.0, "rest": 11}], "color": "#e0a94e", "drops": [{"id": "sunbleached_charm", "rate": 0.5}, {"id": "sunbloom", "rate": 0.4, "n": [1, 3]}], "rare": "hexglass_studs", "superRare": "suncaller_mantle"},
	"sandgoblin_chieftain": {"name": "Sand Goblin Chieftain", "level": 15, "hp": 8600, "atk": 162, "def": 28, "exp": 1500, "coins": [1400, 2000], "speed": 5.0, "aggro": 13, "reach": 3.3, "windup": 0.5, "cooldown": 1.0, "size": 1.75, "frame": 5.7, "move": "run", "weight": 0.96, "boss": {"slam": 5.0, "near": ["swing", "swing", "whirl"], "far": ["charge"], "calls": [], "drink": 0.5, "grow": 2.0, "power": 2.0, "haste": 1.5}, "color": "#c98f4a", "drops": [{"id": "sunbleached_charm", "rate": 1.0, "n": [2, 5]}], "rare": "warlord_seal", "superRare": "colossus_gauntlets"},
	# The Jadewood. "pet" is a companion it can drop, "elem" on a move colors its warning, and "ceiling" monsters hang up there until you pass under
	"jingwei": {"name": "Jingwei", "level": 21, "hp": 1350, "atk": 345, "def": 16, "exp": 384, "coins": [84, 125], "speed": 6.2, "aggro": 14, "reach": 13, "windup": 0.6, "cooldown": 1.3, "size": 1.05, "frame": 5.87, "move": "fly", "fly": 1.5, "pack": 9, "evade": 0.2, "shoots": {"kind": "wave", "speed": 16, "keep": 6.5, "count": 2, "spread": 12, "hex": 2.5}, "team": true, "arts": [{"move": "volley", "count": 5, "spread": 11, "kind": "wave", "speed": 15.0, "range": 15.0, "rest": 7}], "pet": ["pebble", 0.0012], "color": "#7fd8f0", "drops": [{"id": "spirit_plume", "rate": 0.5}, {"id": "spirit_tonic", "rate": 0.05}], "rare": "jingwei_pebble", "superRare": "seafiller_wings"},
	"wupo": {"name": "Wupo", "level": 24, "hp": 3100, "atk": 310, "def": 28, "exp": 512, "coins": [110, 170], "speed": 4.8, "aggro": 15, "reach": 14, "windup": 0.7, "cooldown": 1.5, "size": 1.15, "frame": 4.6, "move": "fly", "fly": 1.0, "pack": 9, "shoots": {"kind": "gale", "speed": 19, "keep": 7, "count": 3, "spread": 14}, "team": true, "arts": [{"move": "gourd", "radius": 3.4, "range": 15, "rest": 7}, {"move": "gust", "range": 7.5, "rest": 10}], "color": "#8a6ac0", "drops": [{"id": "witch_talisman", "rate": 0.5}, {"id": "spirit_ginseng", "rate": 0.25, "n": [1, 2]}, {"id": "spirit_potion", "rate": 0.05}], "rare": "ghostlight_hairpin", "superRare": "wupo_mantle"},
	"white_tiger": {"name": "White Tiger", "level": 27, "hp": 6600, "atk": 330, "def": 42, "exp": 840, "coins": [200, 300], "speed": 6.8, "aggro": 13, "reach": 4.6, "windup": 0.5, "cooldown": 1.2, "size": 1.8, "frame": 5.6, "move": "run", "pursuit": {"speed": 15.0, "time": 2.2, "rest": 7}, "lunge": 15, "combo": 2, "weight": 0.75, "arts": [{"move": "leap", "radius": 3.2, "rest": 7}, {"move": "ripple", "count": 6, "radius": 1.9, "rest": 8}, {"move": "volley", "count": 5, "spread": 10, "kind": "holy", "speed": 17.0, "range": 16.0, "rest": 9}], "color": "#f4f6ff", "drops": [{"id": "white_tiger_claw", "rate": 0.55}, {"id": "spirit_potion", "rate": 0.07}], "rare": "tigerseye_mala", "superRare": "white_tiger_gauntlets"},
	"azure_dragon": {"name": "Azure Dragon", "level": 28, "hp": 7400, "atk": 360, "def": 46, "exp": 920, "coins": [220, 330], "speed": 5.6, "aggro": 14, "reach": 4.4, "windup": 0.6, "cooldown": 1.3, "size": 2.0, "frame": 7.0, "move": "fly", "fly": 0.5, "lunge": 13, "weight": 0.8, "arts": [{"move": "ripple", "count": 6, "radius": 2.1, "rest": 6}, {"move": "rain", "count": 6, "radius": 2.1, "rest": 8}, {"move": "volley", "count": 3, "spread": 14, "kind": "stone", "speed": 15.0, "range": 16.0, "rest": 7}], "color": "#3fc08a", "drops": [{"id": "azure_whisker", "rate": 0.55}, {"id": "spirit_potion", "rate": 0.07}], "rare": "azure_pearl_ring", "superRare": "azure_scale_plate"},
	"vermilion_bird": {"name": "Vermilion Bird", "level": 26, "hp": 5600, "atk": 345, "def": 34, "exp": 784, "coins": [190, 280], "speed": 7.0, "aggro": 15, "reach": 5.2, "windup": 0.55, "cooldown": 1.4, "size": 1.8, "frame": 6.4, "move": "fly", "fly": 1.3, "lunge": 16, "weight": 0.6, "arts": [{"move": "leap", "radius": 3.0, "rest": 7}, {"move": "volley", "count": 5, "spread": 12, "kind": "fire", "speed": 16.0, "range": 16.0, "rest": 6}, {"move": "rain", "count": 6, "radius": 2.0, "rest": 9}], "color": "#ff6a3a", "drops": [{"id": "vermilion_plume", "rate": 0.55}, {"id": "spirit_potion", "rate": 0.07}], "rare": "phoenix_ash_ring", "superRare": "phoenix_crown"},
	"black_tortoise": {"name": "Black Tortoise", "level": 27, "hp": 8400, "atk": 335, "def": 62, "exp": 864, "coins": [200, 300], "speed": 3.2, "aggro": 12, "reach": 4.0, "windup": 0.7, "cooldown": 1.5, "size": 1.9, "frame": 6.0, "move": "run", "weight": 0.95, "guard": 0.5, "arts": [{"move": "volley", "count": 7, "spread": 12, "kind": "void", "speed": 11.0, "range": 16.0, "rest": 6}, {"move": "rain", "count": 6, "radius": 2.3, "rest": 8}, {"move": "gust", "range": 7.0, "rest": 9}], "color": "#5a5a8a", "drops": [{"id": "tortoise_plate", "rate": 0.55}, {"id": "spirit_potion", "rate": 0.07}], "rare": "tortoise_seal", "superRare": "xuanwu_greaves"},
	"shuyao": {"name": "Shuyao", "level": 29, "hp": 9800, "atk": 375, "def": 52, "exp": 1080, "coins": [250, 380], "speed": 3.5, "aggro": 11, "reach": 4.6, "windup": 0.75, "cooldown": 1.5, "size": 2.2, "frame": 7.2, "move": "run", "weight": 0.95, "arts": [{"move": "ripple", "count": 7, "radius": 2.0, "rest": 6}, {"move": "lash", "range": 7.0, "rest": 7}, {"move": "rain", "count": 7, "radius": 2.0, "rest": 9}], "color": "#8a5ad0", "drops": [{"id": "spirit_bark", "rate": 0.55, "n": [1, 2]}, {"id": "spiritwood_log", "rate": 0.4, "n": [1, 3]}, {"id": "spirit_potion", "rate": 0.07}], "rare": "heartwood_mala", "superRare": "rootwalker_sabatons"},
	"nine_tails": {"name": "Jiuwei", "level": 30, "hp": 78000, "atk": 395, "def": 46, "exp": 5920, "coins": [7200, 9800], "speed": 6.4, "aggro": 18, "reach": 4.8, "windup": 0.55, "cooldown": 0.8, "size": 2.9, "frame": 9.0, "move": "run", "weight": 0.97, "boss": {"slam": 6.0, "near": ["swing", "howl", "foxfire", "swing", "blizzard", "embers"], "far": ["foxfire", "furrow", "pounce", "embers", "blizzard"], "calls": [], "spit": {"kind": "lance", "count": 7, "spread": 11, "speed": 20.0},
		"note": "Nine blue flames gather over her tails, then come for you one at a time: keep moving sideways. When she lifts her head, the ring of ice only closes farther out, so run in close. Ice splits the ground in a line toward you, and icicles fall wherever you stop."}, "pet": ["kohaku", 0.02], "color": "#a8dcff", "drops": [{"id": "foxfire_tail", "rate": 1.0, "n": [1, 2]}, {"id": "snow_lotus", "rate": 1.0, "n": [2, 5]}, {"id": "spirit_potion", "rate": 1.0, "n": [1, 3]}], "rare": "foxfire_studs", "superRare": "ninetails_mantle"},
	"dijiang": {"name": "Dijiang", "level": 31, "hp": 82000, "atk": 405, "def": 48, "exp": 6320, "coins": [7800, 10500], "speed": 5.8, "aggro": 20, "reach": 4.2, "windup": 0.55, "cooldown": 0.9, "size": 2.5, "frame": 8.4, "move": "run", "weight": 0.97, "boss": {"slam": 5.4, "near": ["buffet", "swing", "embers", "buffet", "swing", "stormfall"], "far": ["greatshot", "embers", "stormfall", "embers", "pounce"], "calls": [], "reach": 21.0, "spit": {"kind": "gust", "count": 5, "spread": 9, "speed": 26.0},
		"note": "The long red lane is the greatbow: step out of it as it narrows. Get close and he beats his wings, which throws you a long way, so fight with your back to something solid. Arrows that go up come down where you were standing."}, "pet": ["gust", 0.02], "color": "#e8b04a", "drops": [{"id": "gale_pinion", "rate": 1.0, "n": [1, 2]}, {"id": "moonsilver_ore", "rate": 1.0, "n": [2, 5]}, {"id": "spirit_tonic", "rate": 1.0, "n": [1, 3]}], "rare": "galeborn_ring", "superRare": "eye_of_the_storm"},
	# Inside the Jianmu
	"tengshe": {"name": "Tengshe", "level": 26, "hp": 2900, "atk": 355, "def": 26, "exp": 496, "coins": [110, 180], "speed": 8.2, "aggro": 8.5, "reach": 3.4, "windup": 0.34, "cooldown": 0.9, "size": 1.0, "frame": 4.2, "move": "run", "still": true, "ceiling": 5.2, "lunge": 15, "combo": 2, "evade": 0.15, "team": true, "arts": [{"move": "leap", "radius": 2.0, "rest": 6}], "color": "#7ac04a", "drops": [{"id": "serpent_scale", "rate": 0.45}, {"id": "spirit_potion", "rate": 0.05}], "rare": "tengshe_fang", "superRare": "cloudserpent_boots"},
	"jiangshi_bruiser": {"name": "Jiangshi Bruiser", "level": 27, "hp": 7400, "atk": 392, "def": 44, "exp": 656, "coins": [140, 220], "speed": 4.4, "aggro": 10, "reach": 3.8, "windup": 0.6, "cooldown": 1.3, "size": 1.5, "frame": 5.4, "move": "run", "pack": 10, "lunge": 10, "combo": 2, "weight": 0.85, "mist": 4.2, "team": true, "arts": [{"move": "leap", "radius": 3.2, "rest": 8}, {"move": "rally", "range": 13.0, "rest": 14}], "color": "#5fae5a", "drops": [{"id": "serpent_scale", "rate": 0.55, "n": [1, 2]}, {"id": "cinnabar", "rate": 0.3, "n": [1, 3]}], "rare": "bruiser_greaves", "superRare": "stiffbone_gauntlets"},
	"jiangshi_archer": {"name": "Jiangshi Archer", "level": 26, "hp": 3000, "atk": 318, "def": 24, "exp": 544, "coins": [120, 190], "speed": 6.4, "aggro": 16, "reach": 15, "windup": 0.55, "cooldown": 1.3, "size": 1.05, "frame": 4.2, "move": "run", "pack": 10, "evade": 0.32, "shoots": {"kind": "tide", "speed": 22, "keep": 7, "count": 3, "spread": 11}, "team": true, "arts": [{"move": "rain", "count": 5, "radius": 1.9, "rest": 7}], "color": "#4fa8b0", "drops": [{"id": "serpent_scale", "rate": 0.5}, {"id": "bamboo_log", "rate": 0.4, "n": [1, 3]}], "rare": "willow_lens", "superRare": "hundred_pace_grips"},
	"jiangshi_caster": {"name": "Jiangshi Caster", "level": 27, "hp": 2900, "atk": 375, "def": 20, "exp": 592, "coins": [140, 220], "speed": 4.8, "aggro": 16, "reach": 14, "windup": 0.7, "cooldown": 1.5, "size": 1.1, "frame": 4.4, "move": "run", "pack": 10, "shoots": {"kind": "venom", "speed": 14, "keep": 6.5, "count": 2, "spread": 16, "hex": 2.7}, "team": true, "arts": [{"move": "ward", "range": 14.0, "rest": 11}, {"move": "gourd", "radius": 3.2, "range": 14, "rest": 9}], "color": "#a05ad0", "drops": [{"id": "serpent_scale", "rate": 0.5}, {"id": "lingzhi", "rate": 0.4, "n": [1, 3]}], "rare": "inkjade_studs", "superRare": "ghostscript_robe"},
	"aqua_centipede": {"name": "Aqua Centipede", "level": 28, "hp": 8300, "atk": 398, "def": 48, "exp": 784, "coins": [170, 260], "speed": 5.2, "aggro": 13, "reach": 4.4, "windup": 0.6, "cooldown": 1.3, "size": 1.9, "frame": 6.6, "move": "run", "lunge": 12, "weight": 0.85, "team": true, "arts": [{"move": "jet", "range": 13.0, "rest": 5}, {"move": "leap", "radius": 2.8, "rest": 9}], "color": "#3fa8d8", "drops": [{"id": "centipede_plate", "rate": 0.55}, {"id": "spirit_tonic", "rate": 0.07}], "rare": "hundredfold_ring", "superRare": "millipede_greaves"},
	"xiangliu": {"name": "Xiangliu", "level": 30, "hp": 9000, "atk": 425, "def": 46, "exp": 4480, "coins": [6000, 8200], "speed": 0.1, "aggro": 34, "reach": 6.0, "windup": 1.0, "cooldown": 1.0, "size": 4.0, "frame": 15.0, "move": "run", "weight": 1.0, "heads": 9, "boss": {"slam": 5.0, "near": [], "far": [], "calls": [],
		"note": "Hit the heads, not the body. Each has its own health, and comes off for good when it runs out. A head that strikes stays down on the bamboo for a moment: that's your opening. Blue heads spit water and green ones poison, and being hit by one after the other sets off an Acid Tide. When the whole body heaves, jump the wave. Fall in and you'll have to run for the edge, where the bark slopes up, and jump back from there."}, "color": "#3fb88a", "drops": [{"id": "serpent_scale", "rate": 1.0, "n": [6, 12]}, {"id": "spirit_potion", "rate": 1.0, "n": [2, 4]}], "rare": "ninefold_seal", "superRare": "xiangliu_crown"},
	"xiangliu_head": {"name": "Xiangliu Head", "level": 29, "hp": 4700, "atk": 405, "def": 44, "exp": 336, "coins": [180, 280], "speed": 0.1, "aggro": 34, "reach": 6.0, "windup": 0.9, "cooldown": 1.0, "size": 2.6, "frame": 7.6, "move": "fly", "weight": 1.0, "part": true, "color": "#4fd0a0", "drops": [{"id": "serpent_scale", "rate": 0.6, "n": [1, 2]}], "rare": "ninefold_seal", "superRare": "xiangliu_crown"},
	# Behind the last boss of a dungeon's highest tier: see Spoils.ENCORE. "as" is whose moves it fights with
	"deathless_chieftain": {"name": "Deathless Chieftain", "as": "goblin_chieftain", "level": 8, "hp": 4200, "atk": 142, "def": 18, "exp": 960, "coins": [260, 380], "speed": 5.0, "aggro": 40, "reach": 3.8, "windup": 0.55, "cooldown": 0.9, "size": 2.6, "frame": 6.7, "move": "run", "weight": 0.98, "boss": {"slam": 6.4, "near": ["swing", "slam", "howl", "swing", "moonfall", "slam"], "far": ["charge", "moonfall", "rush"], "calls": [0.6, 0.3], "shout": "UP! ALL OF YOU, UP!",
		"note": "When he throws his head back, run in close: the ring only burns farther out. The cold lights fall where you're standing, so keep moving, and lure his charge into a pillar."}, "color": "#4fe0a0", "drops": [{"id": "goblin_trinket", "rate": 1.0, "n": [6, 12]}, {"id": "health_potion", "rate": 1.0, "n": [2, 4]}], "rare": "gravelight_studs", "superRare": "deathless_mantle"},
	"sunken_king": {"name": "Sunken King", "as": "sandgoblin_chieftain", "level": 15, "hp": 17500, "atk": 198, "def": 34, "exp": 2880, "coins": [7000, 9500], "speed": 5.6, "aggro": 40, "reach": 4.2, "windup": 0.5, "cooldown": 0.8, "size": 2.7, "frame": 8.8, "move": "run", "weight": 0.98, "boss": {"slam": 6.6, "near": ["swing", "whirl", "howl", "swing", "cleave", "moonfall"], "far": ["charge", "moonfall", "rush"], "calls": [],
		"note": "Stand close for the ring, beside him for the cone, and never in line with the long lane. The falling lights come in sixes and aim at your feet."}, "color": "#b06aff", "drops": [{"id": "sunbleached_charm", "rate": 1.0, "n": [8, 14]}, {"id": "greater_potion", "rate": 1.0, "n": [2, 4]}], "rare": "kings_signet", "superRare": "eclipse_mantle"},
	"gonggong": {"name": "Gonggong", "level": 30, "hp": 76000, "atk": 445, "def": 54, "exp": 12400, "coins": [30000, 42000], "speed": 5.4, "aggro": 40, "reach": 5.0, "windup": 0.55, "cooldown": 0.8, "size": 3.2, "frame": 11.0, "move": "run", "weight": 0.98, "boss": {"slam": 7.0, "near": ["swing", "slam", "breath", "swing", "howl", "geysers"], "far": ["furrow", "geysers", "embers", "rush", "pounce"], "calls": [], "spit": {"kind": "tide", "count": 7, "spread": 12, "speed": 19.0},
		"note": "He breathes poison over everything in front: get behind. Water bursts up under your feet and in a line toward you. When he draws himself up, run in close, because the ring only closes farther out. Poison after water sets off an Acid Tide, so dodge at least one of them."}, "color": "#3f8ae0", "drops": [{"id": "serpent_scale", "rate": 1.0, "n": [8, 16]}, {"id": "tear_of_nuwa", "rate": 0.02}, {"id": "spirit_potion", "rate": 1.0, "n": [3, 5]}], "rare": "pillarbreaker_ring", "superRare": "floodgods_mantle"},
	# What gets up while you're gathering. These are only the outlines: `risen` fits one to whatever you were working on
	"ore_golem": {"name": "Ore Golem", "level": 2, "hp": 90, "atk": 22, "def": 3, "exp": 32, "coins": [6, 8], "speed": 3.6, "aggro": 16, "reach": 2.7, "windup": 0.7, "cooldown": 1.2, "size": 1.5, "frame": 5.0, "move": "run", "weight": 0.85, "layers": 3, "arts": [{"move": "leap", "radius": 3.0, "rest": 7}, {"move": "ripple", "count": 4, "radius": 1.7, "rest": 8}], "color": "#e08a4c", "drops": [], "rare": "stoneheart_ring", "superRare": "worldroot_charm"},
	"treant": {"name": "Treant", "level": 2, "hp": 90, "atk": 22, "def": 3, "exp": 32, "coins": [6, 8], "speed": 3.9, "aggro": 16, "reach": 2.8, "windup": 0.65, "cooldown": 1.1, "size": 1.5, "frame": 5.0, "move": "run", "weight": 0.8, "layers": 3, "arts": [{"move": "ripple", "count": 5, "radius": 1.6, "rest": 6}], "color": "#86c261", "drops": [], "rare": "stoneheart_ring", "superRare": "worldroot_charm"},
	"tidecrab": {"name": "Tidecrab", "level": 2, "hp": 80, "atk": 21, "def": 4, "exp": 32, "coins": [6, 8], "speed": 5.0, "aggro": 16, "reach": 2.6, "windup": 0.5, "cooldown": 1.0, "size": 1.4, "frame": 4.8, "move": "run", "weight": 0.7, "layers": 3, "lunge": 9, "arts": [{"move": "volley", "count": 5, "spread": 11, "kind": "bolt", "speed": 13.0, "range": 13.0, "rest": 5}], "color": "#7fb2c9", "drops": [], "rare": "stoneheart_ring", "superRare": "worldroot_charm"},
	"bloomkin": {"name": "Bloomkin", "level": 2, "hp": 75, "atk": 21, "def": 2, "exp": 32, "coins": [6, 8], "speed": 4.2, "aggro": 16, "reach": 3.0, "windup": 0.55, "cooldown": 1.0, "size": 1.4, "frame": 5.0, "move": "run", "weight": 0.5, "layers": 3, "arts": [{"move": "volley", "count": 6, "spread": 9, "kind": "needle", "speed": 15.0, "range": 13.0, "rest": 5}, {"move": "rain", "count": 4, "radius": 1.8, "range": 16, "rest": 9}], "color": "#7fd08a", "drops": [], "rare": "stoneheart_ring", "superRare": "worldroot_charm"},
	"mimic": {"name": "Buried Mimic", "level": 2, "hp": 85, "atk": 24, "def": 3, "exp": 32, "coins": [8, 12], "speed": 4.6, "aggro": 16, "reach": 2.6, "windup": 0.5, "cooldown": 1.1, "size": 1.4, "frame": 4.8, "move": "run", "weight": 0.6, "layers": 3, "lunge": 11, "arts": [{"move": "leap", "radius": 2.8, "rest": 5}], "color": "#a9713f", "drops": [], "rare": "stoneheart_ring", "superRare": "worldroot_charm"},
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

# ---------- Colors ----------
## The colors a kind of monster comes in, dealt out in turn. {} is the way it's drawn. "coat" is [how far round the color wheel, saturation,
## brightness], "key" keeps that to one hue (and so far either side of it), and "wash" lays a color over the top: see actors/doll.gdshader.
## One with a "name" is a little different to fight, too: "hits", "weak" and "strong" take the place of what's in NATURE.
const SHADES := {
	"slime": [
		{"name": "Green Slime", "color": "#7ee06a", "hits": "poison", "weak": ["fire", "air"], "strong": ["poison"]},
		{"name": "Blue Slime", "color": "#5fa8ff", "hits": "water", "weak": ["lightning", "ice"], "strong": ["water"], "coat": [0.2, 1.0, 1.05]},
		{"name": "Red Slime", "color": "#ff6a4a", "hits": "fire", "weak": ["water", "ice"], "strong": ["fire"], "coat": [0.6, 1.0, 1.05]},
		{"name": "Yellow Slime", "color": "#ffe04a", "hits": "lightning", "weak": ["earth", "water"], "strong": ["lightning"], "coat": [0.76, 1.05, 1.15]},
		{"name": "White Slime", "color": "#dff4ff", "hits": "ice", "weak": ["fire", "earth"], "strong": ["ice"], "coat": [0.16, 0.22, 1.25]},
		{"name": "Purple Slime", "color": "#b070ff", "hits": "dark", "weak": ["holy", "lightning"], "strong": ["dark"], "coat": [0.38, 0.9, 0.98]},
	],
	"giant_rat": [{}, {"wash": ["#8a5a34", 0.7]}, {"coat": [0.0, 0.5, 0.55]}, {"wash": ["#f4ece4", 0.6]}],
	"coyote": [{}, {"coat": [0.02, 0.42, 1.0]}, {"coat": [-0.02, 1.05, 0.66]}],
	"wolf": [{}, {"coat": [0.0, 1.0, 0.64]}, {"wash": ["#9a6a44", 0.7]}, {"coat": [0.0, 0.5, 1.3]}],
	"direwolf": [{}, {"coat": [0.0, 0.6, 1.9]}, {"wash": ["#b05038", 0.6]}],
	"bear": [{}, {"coat": [0.0, 0.5, 0.65]}, {"coat": [0.02, 1.0, 1.4]}],
	"goblin_rogue": [{}, {"coat": [0.25, 1.1, 1.1], "key": [0.72, 0.16]}, {"coat": [-0.22, 1.1, 1.1], "key": [0.72, 0.16]}],
	"goblin_warrior": [{}, {"coat": [-0.1, 0.9, 1.0], "key": [0.3, 0.12]}, {"coat": [0.14, 0.85, 0.9], "key": [0.3, 0.12]}],
	"goblin_ranger": [{}, {"coat": [-0.1, 1.1, 1.05]}, {"coat": [0.2, 0.8, 1.0]}],
	"goblin_tank": [{}, {"wash": ["#b0603c", 0.5]}, {"wash": ["#5f86b8", 0.5]}],
	"cactoid": [{}, {"coat": [0.13, 0.9, 0.95], "key": [0.33, 0.14]}, {"coat": [-0.15, 1.0, 1.15], "key": [0.33, 0.14]}],
	"vulture": [{}, {"coat": [0.0, 0.4, 0.72]}, {"coat": [0.02, 0.9, 1.45]}],
	"sand_worm": [{}, {"coat": [-0.05, 1.2, 0.85]}, {"coat": [0.0, 0.3, 0.9]}],
	"sandgoblin_rogue": [{}, {"coat": [0.58, 0.9, 1.0], "key": [0.99, 0.035]}, {"coat": [0.36, 0.8, 0.9], "key": [0.99, 0.035]}],
	"sandgoblin_ranger": [{}, {"coat": [0.5, 1.2, 1.0], "key": [0.5, 0.16]}, {"coat": [0.26, 1.2, 1.0], "key": [0.5, 0.16]}],
	"sandgoblin_tank": [{}, {"wash": ["#b04a38", 0.45]}, {"wash": ["#4a9a8a", 0.45]}],
	"sandgoblin_mage": [{}, {"coat": [0.24, 1.0, 1.1], "key": [0.74, 0.12]}, {"coat": [-0.26, 1.0, 1.1], "key": [0.74, 0.12]}],
	"jingwei": [{}, {"coat": [0.3, 1.1, 1.0]}, {"coat": [-0.2, 1.1, 1.0]}],
	"wupo": [{}, {"coat": [0.22, 1.0, 1.1]}, {"coat": [-0.25, 1.0, 1.05]}],
	"tengshe": [{}, {"coat": [0.66, 1.0, 1.05]}, {"coat": [0.28, 1.0, 1.05]}, {"coat": [-0.16, 1.0, 1.15]}],
	"jiangshi_bruiser": [{}, {"coat": [0.2, 0.7, 1.0], "key": [0.36, 0.14]}, {"coat": [-0.18, 0.7, 1.0], "key": [0.36, 0.14]}],
	"jiangshi_archer": [{}, {"coat": [0.45, 1.0, 1.0], "key": [0.5, 0.14]}, {"coat": [0.25, 1.0, 1.0], "key": [0.5, 0.14]}],
	"jiangshi_caster": [{}, {"coat": [0.22, 1.0, 1.0], "key": [0.74, 0.14]}, {"coat": [-0.24, 1.0, 1.0], "key": [0.74, 0.14]}],
}
const GILT := {"wash": ["#ffc62e", 0.72]} ## what Superior ones wear
static func shade(id: String, nid: int) -> Dictionary: return SHADES[id][nid % SHADES[id].size()] if SHADES.has(id) else {}

# ---------- Dungeon tiers ----------
## What an ordinary monster of each level is worth, in between numbers filled in: [level, hp, attack, defense, exp, coins].
## A dungeon tier moves its monsters up or down this table, and they keep whatever makes them better or worse than ordinary.
const CURVE := [[1, 30, 12, 0, 4, 2.2], [2, 52, 22, 2, 8, 3.6], [3, 85, 43, 4, 13, 5.2], [4, 110, 54, 5, 20, 6.2], [5, 150, 64, 7, 27, 7.4], [6, 210, 80, 9, 38, 8.8], [8, 320, 104, 13, 60, 12.2],
	[10, 680, 145, 17, 95, 22.9], [12, 860, 160, 18, 122, 28.9], [13, 1000, 172, 19, 138, 34.4], [15, 1400, 195, 22, 180, 46], [20, 2600, 265, 30, 330, 94], [26, 4600, 360, 40, 560, 164], [30, 6400, 430, 47, 768, 244], [36, 10200, 545, 60, 1160, 424]]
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
		d.hp = maxi(8, roundi(d.hp * k.call(1) * (BOSS_HP if d.has("boss") or d.has("part") else 1.0)))
		d.atk = maxi(4, roundi(d.atk * k.call(2)))
		d.def = roundi(d.def * k.call(3))
		d.exp = maxi(2, roundi(d.exp * k.call(4) * Spoils.EXP[tier - 1]))
		d.coins = d.coins.map(func(c): return maxi(1, roundi(c * k.call(5) * Spoils.COINS[tier - 1])))
		_tiered[key] = d
	return _tiered[key]

## Skill -> what gets up, and its surname.
const RISEN := {"mining": ["ore_golem", "Golem"], "lumberjacking": ["treant", "Treant"], "fishing": ["tidecrab", "Tidecrab"], "foraging": ["bloomkin", "Bloomkin"], "digging": ["mimic", "Mimic"]}
static var _risen := {}
## One of them, made to fit the node it came from. Harder nodes make stronger ones, with more layers.
static func risen(node: String) -> Dictionary:
	if not _risen.has(node):
		var n: Dictionary = Life.NODES[node]
		var kin: Array = RISEN[n.skill]
		var d: Dictionary = ALL[kin[0]].duplicate()
		var l := maxi(2, n.need)
		d.name = "%s %s" % [Life.short(node), kin[1]]
		d.level = l
		for q in [["hp", 1, 1.5], ["atk", 2, 0.95], ["def", 3, 1.2], ["exp", 4, 4.0]]: d[q[0]] = roundi(usual(l, q[1]) * q[2] * ALL[kin[0]][q[0]] / {"hp": 90.0, "atk": 22.0, "def": 3.0, "exp": 32.0}[q[0]])
		d.coins = [roundi(usual(l, 5) * 3), roundi(usual(l, 5) * 6)]
		d.layers = 3 + int(n.need >= 7) + int(n.need >= 13)
		d.color = "#" + Life.ink(node).to_html(false)
		_risen[node] = d
	return _risen[node]
const RISEN_LUCK := 8.0 ## how much likelier their rare finds are. You don't meet many
static func luck_of(id: String) -> float: return RISEN_LUCK if ALL[id].has("layers") else (Spoils.ENCORE_LUCK if id in Spoils.ENCORES else 1.0)

const RARE_RATE := 1.0 / 500.0
const SUPER_RATE := 1.0 / 2500.0

## Each kill gives 1 rank exp. "at" is the total needed to hold that rank.
const RANKS := [{"name": "F", "at": 0}, {"name": "E", "at": 10}, {"name": "D", "at": 30}, {"name": "C", "at": 75}, {"name": "B", "at": 150}, {"name": "A", "at": 300}, {"name": "S", "at": 600}, {"name": "SS", "at": 1200}, {"name": "SSS", "at": 2500}, {"name": "SSS+", "at": 5000}, {"name": "Mastered", "at": 10000}]
const COIN_PER_RANK := 10 # percent

# ---------- Tags ----------
## What kind of thing each monster is, the most telling first. That decides the bones it leaves and which oaths work on it: see Devotion.
const TAGS := {
	"slime": ["slime"], "giant_rat": ["beast"], "coyote": ["beast"], "wolf": ["beast"], "direwolf": ["beast"], "bear": ["beast"], "alpha_wolf": ["beast"],
	"goblin_rogue": ["demihuman"], "goblin_warrior": ["demihuman"], "goblin_tank": ["demihuman"], "goblin_ranger": ["demihuman"], "goblin_chieftain": ["demihuman"], "deathless_chieftain": ["undead", "demihuman"],
	"cinder_drake": ["dragon"], "scorchmaw": ["insect"], "cactoid": ["plant"], "vulture": ["bird"], "sand_worm": ["insect"], "golden_beetle": ["insect"], "sphinx": ["mythic", "beast"],
	"sandgoblin_rogue": ["demihuman"], "sandgoblin_ranger": ["demihuman"], "sandgoblin_tank": ["demihuman"], "sandgoblin_mage": ["demihuman"], "sandgoblin_chieftain": ["demihuman"], "sunken_king": ["undead", "demihuman"],
	"jingwei": ["sacred", "spirit", "bird"], "wupo": ["sacred", "spirit"], "white_tiger": ["sacred", "beast"], "azure_dragon": ["sacred", "dragon"], "vermilion_bird": ["sacred", "bird"], "black_tortoise": ["sacred", "beast"],
	"shuyao": ["sacred", "plant"], "nine_tails": ["sacred", "beast"], "dijiang": ["sacred", "beast"], "tengshe": ["sacred", "serpent"], "jiangshi_bruiser": ["sacred", "serpent"], "jiangshi_archer": ["sacred", "serpent"], "jiangshi_caster": ["sacred", "serpent"],
	"aqua_centipede": ["insect"], "xiangliu": ["sacred", "serpent"], "xiangliu_head": ["sacred", "serpent"], "gonggong": ["sacred", "mythic"],
	"ore_golem": ["construct"], "treant": ["plant"], "tidecrab": ["insect"], "bloomkin": ["plant"], "mimic": ["construct"],
}

# ---------- Elements ----------
## What a monster's attacks carry ("hits", or "moves" for particular ones), and which elements hurt it more or less.
const NATURE := {
	"slime": {"hits": "poison", "weak": ["fire", "air"], "strong": ["poison"]}, # the green one. The others are in SHADES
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
	"scorchmaw": {"hits": "fire", "moves": {"swing": "earth", "furrow": "earth"}, "weak": ["water", "ice"], "strong": ["fire", "earth"]},
	"deathless_chieftain": {"hits": "dark", "moves": {"howl": "ice", "moonfall": "ice", "slam": "earth"}, "weak": ["holy", "fire"], "strong": ["dark", "ice", "poison"]},
	"sunken_king": {"hits": "dark", "moves": {"howl": "fire", "charge": "dragon", "cleave": "dragon"}, "weak": ["holy", "water"], "strong": ["dark", "fire", "earth"]},
	# The Jadewood leans on the elements harder than anywhere else. The bird girl and the witch resist plenty and have no weak side
	"jingwei": {"hits": "water", "moves": {"hex": "poison", "volley": "poison"}, "strong": ["water", "poison"]},
	"wupo": {"hits": "air", "moves": {"gourd": "poison"}, "strong": ["air", "poison", "dark"]},
	"white_tiger": {"hits": "holy", "weak": ["dark", "fire"], "strong": ["holy", "air", "ice"]},
	"azure_dragon": {"hits": "earth", "weak": ["ice", "air"], "strong": ["earth", "water", "lightning"]},
	"vermilion_bird": {"hits": "fire", "weak": ["water", "ice"], "strong": ["fire", "holy", "air"]},
	"black_tortoise": {"hits": "dark", "weak": ["holy", "lightning"], "strong": ["dark", "water", "earth"]},
	"shuyao": {"hits": "dark", "weak": ["fire", "holy"], "strong": ["dark", "water", "earth", "poison"]},
	"nine_tails": {"hits": "ice", "weak": ["fire", "earth"], "strong": ["ice", "water", "dark"]},
	"dijiang": {"hits": "air", "weak": ["lightning", "ice"], "strong": ["air", "earth", "holy"]},
	"tengshe": {"hits": "poison", "weak": ["ice", "fire"], "strong": ["poison", "water"]},
	"jiangshi_bruiser": {"hits": "poison", "weak": ["holy", "fire"], "strong": ["poison", "earth", "dark"]},
	"jiangshi_archer": {"hits": "water", "weak": ["lightning", "ice"], "strong": ["water", "poison"]},
	"jiangshi_caster": {"hits": "poison", "weak": ["holy", "ice"], "strong": ["poison", "dark"]},
	"aqua_centipede": {"hits": "poison", "moves": {"jet": "water"}, "weak": ["lightning", "fire"], "strong": ["water", "poison"]},
	"xiangliu": {"hits": "poison", "moves": {"jet": "water", "spit": "poison", "tide": "poison"}, "weak": ["ice", "lightning"], "strong": ["water", "poison"]},
	"xiangliu_head": {"hits": "poison", "moves": {"jet": "water", "spit": "poison"}, "weak": ["ice", "lightning"], "strong": ["water", "poison"]},
	"gonggong": {"hits": "water", "moves": {"breath": "poison", "howl": "poison", "rush": "dragon"}, "weak": ["lightning", "earth"], "strong": ["water", "poison", "ice"]},
	"ore_golem": {"hits": "earth", "weak": ["water", "ice"], "strong": ["earth", "lightning"]},
	"treant": {"hits": "earth", "weak": ["fire"], "strong": ["water", "earth"]},
	"tidecrab": {"hits": "water", "weak": ["lightning"], "strong": ["water", "ice"]},
	"bloomkin": {"hits": "poison", "weak": ["fire", "ice"], "strong": ["poison", "water"]},
	"mimic": {"weak": ["holy", "fire"], "strong": ["dark"]},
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
	return suits(NATURE[id], element)
static func suits(nature: Dictionary, element: String) -> float:
	if element == "dragon": return 1.0
	return WEAK if element in nature.get("weak", []) else (STRONG if element in nature.get("strong", []) else 1.0)
## The element behind one of its moves, or "".
static func element(id: String, move := "") -> String: return NATURE[id].get("moves", {}).get(move, NATURE[id].get("hits", ""))
const ELEMENTAL := 0.4 ## share of an elemental attack that is the element's
