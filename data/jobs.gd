class_name Jobs
## Tier 2 classes. At level 20 a character keeps their first class ("cls") and takes one of its three jobs ("job") on top.
## "mods" are stats it always has, "weapons" is all it can hold, "arms" changes how one of those handles, and "combos" its light attacks.
## "gift" is the weapon it starts with. What the skills do is in actors/job_skills.gd.
const AT := 20

const ALL := {
	"knight": {"from": "fighter", "name": "Knight", "color": "#8fb0d8", "weapons": ["sword"], "gift": ["oathkeeper"], "weaponText": "Sword and shield",
		"blurb": "A tank who pulls enemies in and protects the party.", "play": ["Much more health and defense, and a shield to block with", "Pulls enemies onto itself and shrugs them off", "Stuns in a line and around you"],
		"mods": {"defPct": 35, "hpPct": 25, "atkPct": 5, "hpRegen": 2}, "skills": ["shield_wall", "shield_charge", "bulwark_slam", "heavy_plate", "unyielding", "sword_shield"]},
	"spearman": {"from": "fighter", "name": "Spearman", "color": "#5fb8a0", "weapons": ["spear"], "gift": ["vanguard_spear"], "weaponText": "Spear, held in both hands",
		"blurb": "Long thrusts that hit a whole line from a distance.", "play": ["Hits from farther out than any other blade", "Long thrusts that go through a whole line", "Leaps in and lands hard"],
		"mods": {"atkPct": 12, "critDmg": 15, "speed": 4}, "skills": ["piercing_lunge", "thousand_thrusts", "skyfall", "long_reach", "momentum", "aerial_dive"]},
	"berserker": {"from": "fighter", "name": "Berserker", "color": "#e85a40", "weapons": ["greatsword"], "gift": ["ravager"], "weaponText": "Greatswords only",
		"blurb": "The hardest melee hits, with very little defense.", "play": ["The hardest melee hits, and far less defense", "Heals a little from every blow", "Frenzies, and splits the ground"],
		"mods": {"atkPct": 35, "defPct": -40, "atkSpeed": 6, "lifesteal": 2}, "skills": ["blood_frenzy", "earthsplitter", "rampage", "bloodlust", "reckless", "sacrifice"]},
	"crossbowman": {"from": "ranger", "name": "Crossbowman", "color": "#b98a4a", "weapons": ["crossbow"], "gift": ["siegebreaker"], "weaponText": "Heavy crossbow",
		"blurb": "Heavy bolts with a reload after every four.", "play": ["Four heavy bolts, then a reload", "Every bolt knocks its target back", "Exploding and piercing shots for crowds"],
		"mods": {"atkPct": 15, "heavy": 15}, "clip": 4, "reload": 1.7, "arms": {"crossbow": {"time": 0.8, "hit": 0.26, "mult": 2.3, "knock": 9, "range": 19, "speed": 50, "heavy": {"time": 1.25, "hit": 0.55, "mult": 4.6, "knock": 17, "count": 1, "spread": 0, "pierce": 2, "range": 22, "speed": 58, "scale": 1.7}}},
		"combos": {"crossbow": [{}, {}, {"x": 1.4, "pierce": 3, "knock": 13, "scale": 1.5}]}, "skills": ["ballista_shot", "explosive_bolt", "repeater", "quick_hands", "heavy_draw", "double_trouble"]},
	"bowman": {"from": "ranger", "name": "Bowman", "color": "#5b9c46", "weapons": ["bow"], "gift": ["falconers_bow"], "weaponText": "Bow, and a hawk",
		"blurb": "Shoots on the move, with a hawk at your side.", "play": ["Keeps moving while shooting", "A hawk that hunts beside you", "Fans of arrows for groups"],
		"mods": {"atkPct": 10, "speed": 10, "atkSpeed": 8, "hawk": 60}, "nimble": true, "skills": ["arrow_fan", "hawk_strike", "evasive_volley", "falconry", "light_feet", "aerial_archer"]},
	"longbowman": {"from": "ranger", "name": "Longbowman", "color": "#7a8ad8", "weapons": ["longbow"], "gift": ["stormreach"], "weaponText": "Longbow",
		"blurb": "Does more damage the farther away the target is.", "play": ["Finds targets twice as far away", "Up to 40% more damage the farther they are", "Slower, heavier shots"],
		"mods": {"atkPct": 12, "far": 40}, "skills": ["skypiercer", "rain_of_ruin", "pinning_shot", "far_sight", "steady_aim", "tipped_arrows"]},
	"rogue": {"from": "thief", "name": "Rogue", "color": "#c8425a", "weapons": ["daggers"], "gift": ["twinfang", "twinfang"], "weaponText": "Two daggers",
		"blurb": "Fast stabs that stack wounds on one target.", "play": ["Five-hit flurries at close range", "Every cut leaves a wound, up to 10 at once", "Extra damage to bosses and anything tougher than you"],
		"mods": {"atkPct": 8, "atkSpeed": 10, "speed": 5, "bleed": 15, "giant": 20}, "skills": ["flurry", "open_wounds", "blade_dance", "lacerate", "giant_slayer", "relentless"]},
	"ninja": {"from": "thief", "name": "Ninja", "color": "#7f95d8", "weapons": ["tanto"], "gift": ["moonlit_tanto"], "weaponText": "One tanto, and shurikens",
		"blurb": "Fights close with a blade or from range with shurikens.", "play": ["A harder-hitting blade with a shorter combo", "Heavy attack throws shurikens, faster than the blade", "Sprays and smoke for crowds"],
		"mods": {"atkPct": 15, "crit": 5, "speed": 6}, "skills": ["shuriken_spray", "windmill", "smoke_bomb", "swift_hands", "razor_stars", "agile"]},
	"stalker": {"from": "thief", "name": "Stalker", "color": "#9a7ad0", "weapons": ["shortsword"], "gift": ["hushblade"], "weaponText": "Short sword",
		"blurb": "Stealth and big critical hits.", "play": ["Enemies notice you at a quarter of the usual distance", "Strikes from the unseen do 100% more damage", "Big critical hits, and a mist to hide in"],
		"mods": {"atkPct": 8, "crit": 20, "critDmg": 50, "quiet": 75, "ambush": 100}, "skills": ["black_mist", "assassinate", "night_bloom", "killer_instinct", "vanishing", "silencer"]},
	"blaze_mage": {"from": "magician", "name": "Blaze Mage", "color": "#ff7a3a", "weapons": ["staff", "wand"], "gift": ["cinderstaff"], "weaponText": "Staff or wand",
		"blurb": "Large areas of fire and poison that deal damage over time.", "play": ["Fire, poison and air", "Wide areas that burn for 6 to 10 seconds", "Damage over time hurts 30% more"],
		"mods": {"atkPct": 15, "dot": 30}, "skills": ["wildfire", "toxic_cloud", "cinder_cyclone", "smolder", "kindling", "hot_headed"]},
	"blitz_mage": {"from": "magician", "name": "Blitz Mage", "color": "#6fc8ff", "weapons": ["staff", "wand"], "gift": ["stormwand"], "weaponText": "Staff or wand",
		"blurb": "Instant bursts that chain between enemies.", "play": ["Lightning, ice and water", "Bursts that land at once", "Bolts that leap from enemy to enemy"],
		"mods": {"atkPct": 18, "crit": 8, "critDmg": 20}, "skills": ["chain_lightning", "glacial_lances", "tidal_burst", "overload", "quickcast", "charged"]},
	"cleric": {"from": "magician", "name": "Cleric", "color": "#ffe89a", "weapons": ["scepter"], "gift": ["dawn_scepter"], "weaponText": "Scepter",
		"blurb": "Heals and strengthens the party.", "play": ["Heals and strengthens the whole party", "Light attacks cast holy bolts, heavy attacks are a heavy swing", "Weakens crowds, then burns them with light"],
		"mods": {"atkPct": 8, "defPct": 20, "hpPct": 15, "resPct": 15, "mend": 20}, "skills": ["mending_light", "blessing", "condemn", "radiant_burst", "devotion", "holy_wrath"]},
	"brawler": {"from": "pirate", "name": "Brawler", "color": "#c86a3a", "weapons": ["gloves"], "gift": ["titan_wraps"], "weaponText": "Fists, nothing else",
		"blurb": "Tough, with fast close-range combos.", "play": ["A five-hit combo", "Durable enough to stay in the middle of it", "Rushes, kicks and ground slams"],
		"mods": {"hpPct": 25, "defPct": 25, "atkPct": 20, "atkSpeed": 12, "speed": 4}, "arms": {"gloves": {"mult": 0.95, "heavy": {"mult": 3.0, "knock": 13, "range": 2.6}}},
		"combos": {"gloves": [{"x": 0.9}, {"x": 0.9}, {"x": 1.0, "arc": 160}, {"x": 1.15, "arc": 360, "range": 2.5, "pace": 1.15}, {"x": 2.0, "knock": 11, "stun": 0.5, "dash": 9, "pace": 1.35, "range": 2.6}]},
		"skills": ["rushing_barrage", "ground_pound", "cyclone_kick", "iron_body", "fists_of_fury", "street_fighter"]},
	"gunslinger": {"from": "pirate", "name": "Gunslinger", "color": "#e8b83c", "weapons": ["pistol"], "gift": ["twin_revolver", "twin_revolver"], "weaponText": "Two pistols",
		"blurb": "Very fast attacks with lighter hits.", "play": ["Fires with both hands, very fast", "Medium-high range, lighter hits", "Skills that hit everything around you"],
		"mods": {"atkPct": 10, "atkSpeed": 15, "crit": 6}, "arms": {"pistol": {"time": 0.27, "hit": 0.08, "mult": 0.76, "knock": 2.5, "range": 20, "heavy": {"time": 0.6, "hit": 0.2, "mult": 0.62, "knock": 5, "count": 4, "spread": 6, "range": 15}}},
		"combos": {"pistol": [{}, {}, {"x": 0.8, "count": 2, "spread": 4, "pace": 1.25}]}, "skills": ["fan_the_hammer", "bullet_storm", "dead_eye", "trigger_finger", "hollow_points", "tipped_bullets"]},
	"bomber": {"from": "pirate", "name": "Bomber", "color": "#e0562a", "weapons": ["barrel"], "gift": ["powder_barrel"], "weaponText": "Bomb Barrel",
		"blurb": "Cluster bombs, kegs and mines.", "play": ["Light attack: cluster bombs that burst on contact", "Heavy attack: a big bomb on a short fuse", "Carpets, kegs and mines"],
		"mods": {"atkPct": 18, "blast": 10}, "skills": ["carpet_bomb", "powder_keg", "minefield", "bigger_blasts", "short_fuse", "demolitionist"]},
}

## Each job's last passive changes what you do as well as your stats. "at" is a percentage at rank 1 and what each rank adds, and "gives" says it in
## words. "more" steps go on the end of a weapon's combo, "air" ones replace it off the ground, and "tips" are what Z goes through.
## "master" is what a skill turns into for one more point once it's at its best. Anything it doesn't mention stays as it was.
## Same shape as Classes.SKILLS. "show" picks the diagram on the Skills page: line, target, around or self.
const SKILLS := {
	# Knight
	"shield_wall": {"element": "holy", "name": "Shield Wall", "type": "active", "max": 5, "cost": 30, "cd": 12, "power": [0.5, 0.1], "show": "self", "desc": "Brace for 6 seconds, taking 45% less damage. Everything within 9 meters turns on you."},
	"shield_charge": {"element": "earth", "name": "Shield Charge", "type": "active", "max": 5, "cost": 26, "cd": 5, "power": [2.0, 0.3], "show": "line", "desc": "Drive forward 9 meters behind your shield, knocking aside and stunning whatever is in the way."},
	"bulwark_slam": {"element": "earth", "name": "Bulwark Slam", "type": "active", "max": 5, "cost": 36, "cd": 7, "power": [2.4, 0.35], "show": "around", "desc": "Slam the ground. A shockwave 5 meters around you staggers and slows.", "master": {"name": "Bulwark Quake", "power": 5.2, "desc": "Slam the ground. The shockwave reaches 7 meters, and staggers and slows everything in it."}},
	"heavy_plate": {"name": "Heavy Plate", "type": "passive", "max": 5, "mods": {"defPct": 8}, "desc": "More defense from everything you wear."},
	"unyielding": {"name": "Unyielding", "type": "passive", "max": 5, "mods": {"hpPct": 4, "hpRegen": 1.5}, "desc": "More health, and it keeps coming back."},
	"sword_shield": {"name": "Sword & Shield Mastery", "type": "passive", "max": 5, "mods": {"atkPct": 3, "block": 4}, "desc": "Your sword hits harder, and your shield takes more off every hit you block."},
	# Spearman
	"piercing_lunge": {"element": "air", "name": "Piercing Lunge", "type": "active", "max": 5, "cost": 22, "cd": 3.5, "power": [2.6, 0.4], "show": "line", "desc": "A 9 meter thrust through everything in line. You end up at the far end of it."},
	"thousand_thrusts": {"element": "lightning", "name": "Thousand Thrusts", "type": "active", "max": 5, "cost": 32, "cd": 6, "power": [0.55, 0.08], "times": 8, "show": "line", "desc": "Eight thrusts in a second, filling the space in front of you.", "master": {"name": "Ten Thousand Thrusts", "power": 0.87, "times": 12, "desc": "Twelve thrusts in a second, each reaching 6 meters."}},
	"skyfall": {"element": "dragon", "name": "Skyfall", "type": "active", "max": 5, "cost": 36, "cd": 7.5, "power": [3.0, 0.45], "show": "target", "desc": "Leap onto your target and drive the spear into the ground, hitting everything within 4 meters."},
	"long_reach": {"name": "Long Reach", "type": "passive", "max": 5, "mods": {"range": 4, "critDmg": 5}, "desc": "Even more reach, and deeper crits."},
	"momentum": {"name": "Momentum", "type": "passive", "max": 5, "mods": {"atkSpeed": 3, "speed": 2}, "desc": "Move faster and strike faster."},
	"aerial_dive": {"name": "Aerial Dive", "type": "passive", "max": 5, "mods": {}, "at": [[60, 10]], "gives": "Air combo at %d%% damage", "air": {"spear": [{"pace": 0.85}, {"range": 4.1, "arc": 46, "pace": 0.85}, {"x": 1.3, "arc": 200, "range": 4.0, "pace": 0.95}, {"x": 2.6, "dive": true}]}, "desc": "Light attacks in the air become a combo of their own. It ends in a dive that lands on your target, or ahead of you if there isn't one, and hits everything within 3 meters."},
	# Berserker
	"blood_frenzy": {"element": "dark", "name": "Blood Frenzy", "type": "active", "max": 5, "cost": 20, "cd": 14, "power": [0, 0], "show": "self", "effect": "8s, +1s per rank", "desc": "Give up a tenth of your health. Attack 35% faster and hit 20% harder while it lasts."},
	"earthsplitter": {"element": "fire", "name": "Earthsplitter", "type": "active", "max": 5, "cost": 36, "cd": 6, "power": [2.6, 0.4], "show": "line", "desc": "Split the ground for 13 meters ahead of you."},
	"rampage": {"element": "dragon", "name": "Rampage", "type": "active", "max": 5, "cost": 40, "cd": 8, "power": [0.95, 0.14], "times": 7, "show": "around", "desc": "Whirl for 2 seconds. You can walk while you do it.", "master": {"name": "Carnage", "power": 2.06, "times": 14, "desc": "Hold the key to keep whirling for up to 4 seconds. Longer reach, and you move 50% faster while you whirl."}},
	"bloodlust": {"name": "Bloodlust", "type": "passive", "max": 5, "mods": {"lifesteal": 0.8, "atkPct": 3}, "desc": "Take more back from every hit."},
	"reckless": {"name": "Reckless", "type": "passive", "max": 5, "mods": {"heavy": 7, "critDmg": 6}, "desc": "Stronger heavy attacks and crits."},
	"sacrifice": {"name": "Sacrifice", "type": "passive", "max": 5, "mods": {"hpPct": -2, "atkPct": 5, "critDmg": 8}, "desc": "Give up some health for more damage and stronger crits."},
	# Crossbowman
	"ballista_shot": {"element": "earth", "name": "Ballista Shot", "type": "active", "max": 5, "cost": 30, "cd": 5, "power": [5.0, 0.8], "show": "line", "desc": "One enormous bolt. It goes through everything and throws it all back. Uses no ammunition.", "master": {"name": "Ballista Mayhem", "power": 10.2, "times": 3, "desc": "Three enormous bolts in a wide arc. Each goes through everything and throws it back. Uses no ammunition."}},
	"explosive_bolt": {"element": "fire", "name": "Explosive Bolt", "type": "active", "max": 5, "cost": 32, "cd": 5.5, "power": [3.4, 0.5], "show": "target", "desc": "A bolt that bursts 4 meters wide where it lands."},
	"repeater": {"element": "lightning", "name": "Repeater", "type": "active", "max": 5, "cost": 34, "cd": 9, "power": [1.0, 0.15], "times": 10, "show": "line", "desc": "Reload in an instant and loose ten bolts in a second and a half."},
	"quick_hands": {"name": "Quick Hands", "type": "passive", "max": 5, "mods": {"reload": 9, "atkSpeed": 2}, "desc": "Reload faster."},
	"heavy_draw": {"name": "Heavy Draw", "type": "passive", "max": 5, "mods": {"atkPct": 4, "heavy": 6}, "desc": "More force behind every bolt."},
	"double_trouble": {"name": "Double Trouble", "type": "passive", "max": 5, "mods": {}, "at": [[60, 10]], "gives": "Second bolt at %d%% damage", "desc": "Light attacks fire two bolts side by side. The second one costs no ammunition."},
	# Bowman
	"arrow_fan": {"element": "air", "name": "Arrow Fan", "type": "active", "max": 5, "cost": 24, "cd": 3.5, "power": [1.3, 0.2], "times": 9, "show": "line", "desc": "Nine arrows at once in a wide fan."},
	"hawk_strike": {"element": "lightning", "name": "Hawk Strike", "type": "active", "max": 5, "cost": 30, "cd": 7, "power": [3.2, 0.5], "show": "target", "desc": "Your hawk dives on your target, hitting and stunning everything within 3.5 meters.", "master": {"name": "Hawk Havoc", "power": 6.1, "times": 3, "desc": "Your hawk dives on your target and strikes everything within 4.5 meters three times. The first strike stuns."}},
	"evasive_volley": {"element": "air", "name": "Evasive Volley", "type": "active", "max": 5, "cost": 22, "cd": 5, "power": [1.0, 0.15], "times": 5, "show": "line", "desc": "Spring backward and loose five arrows on the way. You run faster for 3 seconds."},
	"falconry": {"name": "Falconry", "type": "passive", "max": 5, "mods": {"hawk": 14}, "desc": "Your hawk hits harder."},
	"light_feet": {"name": "Light Feet", "type": "passive", "max": 5, "mods": {"speed": 3, "atkSpeed": 3}, "desc": "Faster on your feet and on the string."},
	"aerial_archer": {"name": "Aerial Archer", "type": "passive", "max": 5, "mods": {}, "at": [[60, 10]], "gives": "Air combo at %d%% damage", "air": {"bow": [{"pace": 0.85}, {"pace": 0.85}, {"x": 0.7, "count": 3, "spread": 5, "pace": 0.95}, {"x": 0.75, "count": 5, "spread": 6, "flip": true}]}, "desc": "Light attacks in the air become a combo of their own. It ends in a flip with five arrows. You flip the way you're moving, or backward if you aren't."},
	# Longbowman
	"skypiercer": {"element": "air", "name": "Skypiercer", "type": "active", "max": 5, "cost": 30, "cd": 5, "power": [4.4, 0.7], "show": "line", "desc": "An arrow arcs onto the aim point, then pierces forward for up to 48 meters in total."},
	"rain_of_ruin": {"element": "lightning", "name": "Rain of Ruin", "type": "active", "max": 5, "cost": 40, "cd": 8, "power": [1.1, 0.16], "times": 7, "show": "target", "desc": "Heavy arrows pour down on a spot up to 36 meters away.", "master": {"name": "Rain of Death", "power": 2.25, "times": 14, "desc": "Twice as many heavy arrows over a 50% wider area, up to 36 meters away."}},
	"pinning_shot": {"element": "ice", "name": "Pinning Shot", "type": "active", "max": 5, "cost": 26, "cd": 6, "power": [2.4, 0.4], "show": "target", "desc": "Pins your target and anything within 3 meters of it for 2 seconds, then slows them."},
	"far_sight": {"name": "Far Sight", "type": "passive", "max": 5, "mods": {"range": 4, "far": 5}, "desc": "Shoot farther, and get more from the distance."},
	"steady_aim": {"name": "Steady Aim", "type": "passive", "max": 5, "mods": {"crit": 2, "critDmg": 7}, "desc": "Higher critical damage and chance."},
	"tipped_arrows": {"name": "Tipped Arrows", "type": "passive", "max": 5, "mods": {}, "at": [[2, 2]], "gives": "+%d%% damage in the tip's element", "tips": ["poison", "lightning", "ice", "air", "fire"], "desc": "Press Z to change your arrow tips: poison, lightning, ice, air or fire. Your attacks and skills take on that element."},
	# Rogue
	"flurry": {"element": "dragon", "name": "Flurry", "type": "active", "max": 5, "cost": 26, "cd": 4.5, "power": [0.5, 0.075], "times": 8, "show": "target", "desc": "Close in and stab eight times. Each one leaves a wound.", "master": {"name": "Blitz", "power": 1.0, "times": 12, "aim": 18, "desc": "Close in from up to 18 meters away and stab twelve times. Each one leaves a wound."}},
	"open_wounds": {"element": "poison", "name": "Open Wounds", "type": "active", "max": 5, "cost": 30, "cd": 8, "power": [1.6, 0.25], "show": "target", "desc": "One cut that does more for every wound already there: 15% each. The wounds stay."},
	"blade_dance": {"element": "poison", "name": "Blade Dance", "type": "active", "max": 5, "cost": 34, "cd": 6.5, "power": [0.8, 0.12], "times": 4, "show": "around", "desc": "Spin through everything within 3.5 meters, four times, with poison on the blades."},
	"lacerate": {"name": "Lacerate", "type": "passive", "max": 5, "mods": {"bleed": 5}, "desc": "Deeper wounds from every hit."},
	"giant_slayer": {"name": "Giant Slayer", "type": "passive", "max": 5, "mods": {"giant": 6, "crit": 1}, "desc": "More damage to bosses and anything with more health than you."},
	"relentless": {"name": "Relentless", "type": "passive", "max": 5, "mods": {}, "at": [[60, 10]], "gives": "Hits 6 and 7 at %d%% damage", "more": {"daggers": [{"x": 1.5, "arc": 170, "range": 2.5}, {"x": 3.2, "range": 2.9, "arc": 150, "dash": 9, "knock": 7, "pace": 1.45, "bleed": 4, "boom": "#ff2a4a"}]}, "desc": "Two more hits at the end of your combo. The seventh is a burst that leaves four times the wound."},
	# Ninja
	"shuriken_spray": {"element": "air", "name": "Shuriken Spray", "type": "active", "max": 5, "cost": 24, "cd": 3.5, "power": [1.0, 0.15], "times": 11, "show": "line", "desc": "Eleven shurikens in a wide spray."},
	"windmill": {"element": "ice", "name": "Windmill Shuriken", "type": "active", "max": 5, "cost": 32, "cd": 6, "power": [2.0, 0.3], "times": 2, "show": "line", "desc": "A shuriken as wide as you are. It cuts through everything on the way out, and again on the way back.", "master": {"name": "Hurricane Shuriken", "power": 3.6, "times": 6, "desc": "Three great shurikens in a wide arc, twice as fast. Each one cuts through everything on the way out and on the way back."}},
	"smoke_bomb": {"element": "dark", "name": "Smoke Bomb", "type": "active", "max": 5, "cost": 34, "cd": 10, "power": [1.4, 0.2], "show": "around", "desc": "Stuns everything within 4.5 meters. Until it clears, enemies lose track of you."},
	"swift_hands": {"name": "Swift Hands", "type": "passive", "max": 5, "mods": {"atkSpeed": 4}, "desc": "Cut and throw faster."},
	"razor_stars": {"name": "Razor Stars", "type": "passive", "max": 5, "mods": {"heavy": 8, "crit": 1.5}, "desc": "Shurikens hit harder."},
	"agile": {"name": "Agile", "type": "passive", "max": 5, "mods": {"speed": 10}, "desc": "Run much faster. Throwing shurikens barely slows you down."},
	# Stalker
	"black_mist": {"element": "dark", "name": "Black Mist", "type": "active", "max": 5, "cost": 28, "cd": 16, "power": [0, 0], "show": "self", "effect": "8s, +1s per rank", "desc": "Wrap yourself in mist. Enemies see you as if you were crawling, but you move 15% faster."},
	"assassinate": {"element": "dark", "name": "Assassinate", "type": "active", "max": 5, "cost": 32, "cd": 6, "power": [3.6, 0.55], "show": "target", "desc": "Appear behind your target with one deep cut. If it never saw you, this is ready again at once.", "master": {"name": "Deliverance", "power": 6.4, "aim": 20, "desc": "Appear behind a target up to 20 meters away with one deep cut. If it never saw you, this is ready again at once."}},
	"night_bloom": {"element": "dark", "name": "Night Bloom", "type": "active", "max": 5, "cost": 34, "cd": 7, "power": [2.4, 0.36], "show": "around", "desc": "Blades of shadow open around you, cutting everything within 4.5 meters."},
	"killer_instinct": {"name": "Killer Instinct", "type": "passive", "max": 5, "mods": {"crit": 2, "critDmg": 8}, "desc": "More crits, and stronger ones."},
	"vanishing": {"name": "Vanishing", "type": "passive", "max": 5, "mods": {"ambush": 10, "speed": 2}, "desc": "Do more to enemies who haven't noticed you."},
	"silencer": {"name": "Silencer", "type": "passive", "max": 5, "mods": {}, "at": [[120, 20], [150, 25]], "gives": "Backstab at %d%% of a sneak attack, %d%% against bosses", "desc": "While you're hidden, get close to an enemy that hasn't noticed you and right click to backstab it."},
	# Blaze Mage
	"wildfire": {"element": "fire", "name": "Wildfire", "type": "active", "max": 5, "cost": 38, "cd": 7, "power": [0.5, 0.075], "times": 16, "show": "target", "desc": "Sets 8 meters of ground alight for 8 seconds."},
	"toxic_cloud": {"element": "poison", "name": "Toxic Cloud", "type": "active", "max": 5, "cost": 36, "cd": 9, "power": [0.36, 0.055], "times": 20, "show": "target", "desc": "A cloud 9 meters wide that hangs for 10 seconds, poisoning and slowing."},
	"cinder_cyclone": {"element": "air", "name": "Cinder Cyclone", "type": "active", "max": 5, "cost": 44, "cd": 10, "power": [0.5, 0.075], "times": 15, "show": "line", "desc": "A burning whirlwind that rolls forward for 6 seconds, dragging enemies along.", "master": {"name": "Hell Tornado", "power": 1.0, "times": 20, "desc": "A whirlwind 50% larger that rolls forward for 8 seconds, dragging enemies along."}},
	"smolder": {"name": "Smolder", "type": "passive", "max": 5, "mods": {"dot": 9}, "desc": "Burning, poison and bleeding do more."},
	"kindling": {"name": "Kindling", "type": "passive", "max": 5, "mods": {"atkPct": 4, "resRegen": 0.9}, "desc": "Stronger spells, and more mana for them."},
	"hot_headed": {"name": "Hot-Headed", "type": "passive", "max": 5, "mods": {"speed": 1}, "at": [[60, 10]], "gives": "Extra fireball at %d%% damage", "more": {"staff": [{"x": 2.2, "proj": "fire", "splash": 3.2, "scale": 1.6, "knock": 6, "pace": 1.35, "element": "fire"}], "wand": [{"x": 3.0, "proj": "fire", "splash": 3.2, "scale": 1.6, "knock": 6, "pace": 1.5, "element": "fire"}]}, "desc": "Adds a large fireball to the end of your combo. It explodes 3 meters wide. You also move faster."},
	# Blitz Mage
	"chain_lightning": {"element": "lightning", "name": "Chain Lightning", "type": "active", "max": 5, "cost": 32, "cd": 4, "power": [2.4, 0.36], "show": "target", "desc": "Lightning leaps through as many as 8 enemies."},
	"glacial_lances": {"element": "ice", "name": "Glacial Lances", "type": "active", "max": 5, "cost": 34, "cd": 5, "power": [1.5, 0.22], "times": 6, "show": "line", "desc": "Six lances of ice, each finding its own enemy. They slow, and can freeze."},
	"tidal_burst": {"element": "water", "name": "Tidal Burst", "type": "active", "max": 5, "cost": 38, "cd": 7, "power": [3.2, 0.48], "show": "around", "desc": "A wall of water bursts out from you, 6 meters every way. What it soaks takes more from lightning and ice.", "master": {"name": "Tsunami", "power": 6.04, "desc": "A wall of water twice as tall bursts out from you, 8 meters every way. What it soaks takes more from lightning and ice."}},
	"overload": {"name": "Overload", "type": "passive", "max": 5, "mods": {"crit": 2.5, "critDmg": 7}, "desc": "More crits, and stronger ones."},
	"quickcast": {"name": "Quickcast", "type": "passive", "max": 5, "mods": {"atkSpeed": 4, "resRegen": 0.7}, "desc": "Cast faster, and recover mana faster."},
	"charged": {"name": "Charged", "type": "passive", "max": 5, "mods": {"speed": 2, "jump": 2}, "at": [[60, 10]], "gives": "Extra bolt at %d%% damage", "more": {"staff": [{"x": 1.5, "chain": 4, "pace": 1.3, "element": "lightning"}], "wand": [{"x": 2.1, "chain": 4, "pace": 1.45, "element": "lightning"}]}, "desc": "Adds a lightning bolt to the end of your combo. It jumps to as many as 3 more enemies. You also move faster and jump higher."},
	# Cleric
	"mending_light": {"element": "holy", "name": "Mending Light", "type": "active", "max": 5, "cost": 40, "cd": 8, "power": [0, 0], "show": "self", "effect": "Heals 24% of health, +5% per rank", "desc": "Heals you and every friend within 14 meters."},
	"blessing": {"element": "holy", "name": "Blessing", "type": "active", "max": 5, "cost": 44, "cd": 20, "power": [0, 0], "show": "self", "effect": "20s, +4s per rank", "desc": "You and nearby friends do 15% more damage and take 15% less."},
	"condemn": {"element": "dark", "name": "Condemn", "type": "active", "max": 5, "cost": 34, "cd": 9, "power": [1.2, 0.18], "show": "target", "desc": "Weakens everything within 5 meters of your target: slower, softer hits, and 20% more damage taken for 5 seconds."},
	"radiant_burst": {"element": "holy", "name": "Radiant Burst", "type": "active", "max": 5, "cost": 40, "cd": 6, "power": [3.0, 0.45], "show": "target", "desc": "Light breaks over your target and everything within 4.5 meters.", "master": {"name": "Radiance", "power": 5.07, "desc": "Light breaks over your target and everything within 7 meters. You and any friends in it recover 7% of your health."}},
	"devotion": {"name": "Piety", "type": "passive", "max": 5, "mods": {"mend": 8, "resPct": 4, "atkPct": 3}, "desc": "Stronger healing, deeper mana, brighter light."},
	"holy_wrath": {"name": "Holy Wrath", "type": "passive", "max": 5, "mods": {}, "at": [[8, 8]], "gives": "%d%% holy damage within 7 meters", "desc": "Casting a healing skill also hurts every enemy within 7 meters of you."},
	# Brawler
	"rushing_barrage": {"element": "fire", "name": "Rushing Barrage", "type": "active", "max": 5, "cost": 28, "cd": 4.5, "power": [0.65, 0.1], "times": 8, "show": "line", "desc": "Seven punches on the move and an uppercut to finish.", "master": {"name": "Beatdown", "power": 1.24, "times": 11, "desc": "Seven punches on the move, an uppercut that lifts you both, and three more in the air. The last one drives the enemy into the ground."}},
	"ground_pound": {"element": "earth", "name": "Ground Pound", "type": "active", "max": 5, "cost": 34, "cd": 6.5, "power": [2.8, 0.42], "show": "around", "desc": "Both fists into the ground. Stuns everything within 5 meters."},
	"cyclone_kick": {"element": "air", "name": "Cyclone Kick", "type": "active", "max": 5, "cost": 30, "cd": 6, "power": [0.85, 0.13], "times": 5, "show": "around", "desc": "A spinning kick that carries you forward through a crowd."},
	"iron_body": {"name": "Iron Body", "type": "passive", "max": 5, "mods": {"hpPct": 4, "defPct": 5}, "desc": "More defense and more health."},
	"fists_of_fury": {"name": "Fists of Fury", "type": "passive", "max": 5, "mods": {"atkSpeed": 4, "atkPct": 2}, "desc": "Faster hands."},
	"street_fighter": {"name": "Street Fighter", "type": "passive", "max": 5, "mods": {"speed": 2, "crit": 1}, "at": [[60, 10]], "gives": "Hits 6 and 7 at %d%% damage", "more": {"gloves": [{"x": 2.0, "arc": 140, "range": 2.5, "knock": 5, "stun": 0.3, "dash": 7, "pace": 1.2, "boom": "#ffbc42"}, {"x": 3.4, "arc": 160, "range": 2.8, "knock": 14, "stun": 0.8, "dash": 9, "pace": 1.5, "boom": "#ff5431"}]}, "desc": "Two more heavy hits at the end of your combo. You also move faster and crit more often."},
	# Gunslinger
	"fan_the_hammer": {"element": "fire", "name": "Fan the Hammer", "type": "active", "max": 5, "cost": 26, "cd": 4.5, "power": [0.62, 0.09], "times": 12, "show": "line", "desc": "Twelve shots down the middle in under a second."},
	"bullet_storm": {"element": "lightning", "name": "Bullet Storm", "type": "active", "max": 5, "cost": 38, "cd": 7.5, "power": [0.65, 0.1], "times": 32, "show": "around", "desc": "Spin with both guns out: 32 bullets in every direction.", "master": {"name": "Bullet Hurricane", "power": 1.22, "times": 48, "desc": "Spin with both guns out: 48 bullets in every direction, and they fly 50% farther."}},
	"dead_eye": {"element": "dark", "name": "Dead Eye", "type": "active", "max": 5, "cost": 34, "cd": 8, "power": [1.6, 0.24], "times": 6, "show": "target", "desc": "Six shots that never miss, shared among whoever is in sight."},
	"trigger_finger": {"name": "Trigger Finger", "type": "passive", "max": 5, "mods": {"atkSpeed": 5}, "desc": "Shoot faster."},
	"hollow_points": {"name": "Hollow Points", "type": "passive", "max": 5, "mods": {"crit": 2, "critDmg": 7}, "desc": "More crits, and stronger ones."},
	"tipped_bullets": {"name": "Tipped Bullets", "type": "passive", "max": 5, "mods": {}, "at": [[2, 2]], "gives": "+%d%% damage in the bullets' element", "tips": ["dark", "dragon", "poison", "lightning", "holy"], "desc": "Press Z to change your bullets: dark, dragon, poison, lightning or holy. Your attacks and skills take on that element."},
	# Bomber
	"carpet_bomb": {"element": "fire", "name": "Carpet Bombing", "type": "active", "max": 5, "cost": 36, "cd": 6, "power": [1.8, 0.27], "times": 6, "show": "line", "desc": "Six bombs in a row, marching away from you."},
	"powder_keg": {"element": "fire", "name": "Powder Keg", "type": "active", "max": 5, "cost": 38, "cd": 9, "power": [4.6, 0.7], "show": "target", "desc": "Rolls out a keg that draws enemies in, then blows 6 meters wide after 2 seconds.", "master": {"name": "Kegapalypse", "power": 9.8, "desc": "Rolls out a keg twice the size. It draws enemies in, then blows 12 meters wide after 1.5 seconds."}},
	"minefield": {"element": "earth", "name": "Minefield", "type": "active", "max": 5, "cost": 34, "cd": 10, "power": [1.9, 0.28], "times": 6, "show": "around", "desc": "Scatters six mines around you. They last 12 seconds and go off when an enemy steps on one."},
	"bigger_blasts": {"name": "Bigger Blasts", "type": "passive", "max": 5, "mods": {"blast": 4, "atkPct": 2}, "desc": "Wider explosions."},
	"short_fuse": {"name": "Short Fuse", "type": "passive", "max": 5, "mods": {"heavy": 6, "atkSpeed": 3}, "desc": "Throw faster. Heavy bombs hit harder."},
	"demolitionist": {"name": "Demolitionist", "type": "passive", "max": 5, "mods": {}, "at": [[60, 10]], "gives": "Napalm and Bug Bombs at %d%% damage", "tips": ["cluster", "napalm", "bugs"], "desc": "Press Z to change what light attacks throw. Cluster bombs are the usual ones. Napalm does fire damage and burns on the ground for 5 seconds. Bug Bombs crawl to the nearest enemy and explode."},
}

## Temporary boosts from skills. "hurts" scales the damage you do and "guards" the damage you take.
const BOONS := {
	"carnage": {"name": "Carnage", "speed": 1.5},
	"haste": {"name": "Swift", "speed": 1.15}, "fury": {"name": "Fury", "hurts": 1.12}, "guard": {"name": "Guarded", "guards": 0.85},
	"frenzy": {"name": "Frenzy", "hurts": 1.2, "quick": 1.35}, "wall": {"name": "Shield Wall", "guards": 0.55}, "blessing": {"name": "Blessed", "hurts": 1.15, "guards": 0.85},
	"mist": {"name": "Black Mist", "speed": 1.15}, "smoke": {"name": "Unseen"},
}

static func of(cls: String) -> Array: return ALL.keys().filter(func(k): return ALL[k].from == cls)
static func ready(p: Dictionary) -> bool: return p.level >= AT and p.get("job", "") == ""
## Every job is complete at this level: five ranks in all six skills and the mastery. Tier 3 starts from here.
const DONE := 50
## What a passive's "at" comes to at this rank, as shares. [1] for one that only has stats, and empty if it isn't learned.
static func at(id: String, rank := -1) -> Array:
	if rank < 0: rank = Game.p.skills.get(id, 0) if Game.p.get("job", "") and id in ALL[Game.p.job].skills else 0
	if rank > 0 and not SKILLS[id].has("at"): return [1.0]
	return SKILLS[id].at.map(func(q): return (q[0] + q[1] * (rank - 1)) / 100.0) if rank > 0 else []
static func gives(id: String, rank: int) -> String: return SKILLS[id].gives % at(id, rank).map(func(v): return roundi(v * 100)) if SKILLS[id].has("gives") else ""
## The skill of this character's job that has `key` ("more", "air" or "tips"), if they've learned it.
static func knack(p: Dictionary, key: String) -> String:
	if p.get("job", ""): for id in ALL[p.job].skills: if SKILLS[id].has(key) and p.skills.get(id, 0): return id
	return ""
## Combo steps from a knack, scaled to its rank.
static func steps(p: Dictionary, key: String, weapon: String) -> Array:
	var id := knack(p, key)
	if id == "" or not SKILLS[id][key].has(weapon): return []
	var k: float = at(id, p.skills[id])[0]
	return SKILLS[id][key][weapon].map(func(s): return s.merged({"x": s.get("x", 1.0) * k}, true))

## Skill points a character has been given in all by this level, on top of their free first skill. At 20 it's exactly enough for every skill of the first class, and at DONE for the second.
static func points(level: int) -> int: return level + int(minf(level, AT) / 4.0) + int(minf(level, AT) / 2.0)
static func points_at(level: int) -> int: return points(level) - points(level - 1)
