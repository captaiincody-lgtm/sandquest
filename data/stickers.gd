class_name Stickers
## Stickers: what they're called, how rare they are, which dungeon's boxes hold them, and the effect each one can lend you.
## They live in the character's sticker book, not the bag. Every copy can go on the backpack once. Art: assets/stickers/<id>.png.
## "fx" is a list of parts for actors/flair.gd: "rise" and "fall" drift past you, "trail" stays behind as you move, "swirl" climbs
## round you, "orbit" circles you, "ring" lies on the ground, "halo" floats overhead and "steps" are left where you walk.
const ALL := {
	"slime_pal": {"name": "Slime Pal", "rarity": "common", "from": "warren", "does": "Green bubbles", "fx": [{"kind": "rise", "art": "bubble", "colors": ["#8dff9a", "#c8ffd0"], "n": 7}]},
	"rat_race": {"name": "Rat Race", "rarity": "common", "from": "warren", "does": "Paw prints where you walk", "fx": [{"kind": "steps", "art": "paw", "colors": ["#e8a8b8"]}]},
	"this_side_up": {"name": "This Side Up", "rarity": "common", "from": "warren", "does": "Sparks, like a lit fuse", "fx": [{"kind": "rise", "art": "spark", "colors": ["#ffd25a", "#ff7a2e"], "n": 14, "quick": true}]},
	"spore_loser": {"name": "Spore Loser", "rarity": "common", "from": "warren", "does": "Drifting spores", "fx": [{"kind": "rise", "art": "dot", "colors": ["#d8ff7a", "#ff9a8a"], "n": 12, "slow": true}]},
	"camp_life": {"name": "Camp Life", "rarity": "common", "from": "warren", "does": "Embers off a warm fire", "fx": [{"kind": "rise", "art": "dot", "colors": ["#ff8a2e", "#ffc84a"], "n": 14}]},
	"on_a_roll": {"name": "On a Roll", "rarity": "common", "from": "both", "does": "Pebbles that won't leave you alone", "fx": [{"kind": "orbit", "art": "pebble", "colors": ["#b8b0c4"], "n": 4}]},
	"free_hugs": {"name": "Free Hugs", "rarity": "common", "from": "tomb", "does": "Falling pink petals", "fx": [{"kind": "fall", "art": "petal", "colors": ["#ff9ac8", "#ffd0e4"], "n": 9}]},
	"nice_shot": {"name": "Nice Shot", "rarity": "common", "from": "warren", "does": "A target at your feet", "fx": [{"kind": "ring", "art": "target", "colors": ["#ff5a4a"]}]},
	"bad_to_the_bone": {"name": "Bad to the Bone", "rarity": "common", "from": "both", "does": "Little circling skulls", "fx": [{"kind": "orbit", "art": "skull", "colors": ["#fff4e6"], "n": 3}]},
	"small_change": {"name": "Small Change", "rarity": "common", "from": "both", "does": "Coins falling out of nowhere", "fx": [{"kind": "fall", "art": "coin", "colors": ["#ffd25a"], "n": 6}]},
	"goblin_grin": {"name": "Goblin Grin", "rarity": "uncommon", "from": "warren", "does": "A trail of green smoke", "fx": [{"kind": "trail", "art": "puff", "colors": ["#8fd05a", "#5f9a3f"], "n": 26}]},
	"door_duty": {"name": "Door Duty", "rarity": "uncommon", "from": "warren", "does": "Shields that circle you", "fx": [{"kind": "orbit", "art": "shield", "colors": ["#9fd0ff"], "n": 3}]},
	"loud": {"name": "LOUD", "rarity": "uncommon", "from": "warren", "does": "Music notes", "fx": [{"kind": "rise", "art": "note", "colors": ["#ffcb73", "#7fe0ff", "#ff8ab4"], "n": 6, "slow": true}]},
	"bald_and_proud": {"name": "Bald and Proud", "rarity": "uncommon", "from": "tomb", "does": "Drifting feathers", "fx": [{"kind": "fall", "art": "feather", "colors": ["#8a6a5a", "#e8dccc"], "n": 7}]},
	"early_bird": {"name": "Early Bird Special", "rarity": "uncommon", "from": "tomb", "does": "Sand whirling round your boots", "fx": [{"kind": "swirl", "art": "dot", "colors": ["#e8c88a", "#c98f50"], "n": 22, "tall": 0.7}]},
	"eye_see_you": {"name": "Eye See You", "rarity": "uncommon", "from": "tomb", "does": "A turquoise halo", "fx": [{"kind": "halo", "art": "ring", "colors": ["#5fe8d8"]}]},
	"ankh_ore": {"name": "Ankh Ore", "rarity": "uncommon", "from": "tomb", "does": "Rising golden ankhs", "fx": [{"kind": "rise", "art": "ankh", "colors": ["#ffd25a"], "n": 5, "slow": true}]},
	"boo": {"name": "Boo", "rarity": "uncommon", "from": "both", "does": "Wisps that follow you home", "fx": [{"kind": "orbit", "art": "wisp", "colors": ["#a8e8ff", "#e0d0ff"], "n": 3, "wide": 1.25}]},
	"tiny_vizier": {"name": "Tiny Vizier", "rarity": "rare", "from": "tomb", "does": "A turning circle of signs", "fx": [{"kind": "ring", "art": "circle", "colors": ["#c79bff"]}, {"kind": "rise", "art": "spark", "colors": ["#c79bff"], "n": 5}]},
	"golden_scarab": {"name": "Golden Scarab", "rarity": "rare", "from": "tomb", "does": "Golden sparkles all round you", "fx": [{"kind": "rise", "art": "sparkle", "colors": ["#ffe08a", "#fff6cf", "#ffb84a"], "n": 14, "slow": true}]},
	"shock_value": {"name": "Shock Value", "rarity": "rare", "from": "both", "does": "Crackling lightning", "fx": [{"kind": "rise", "art": "bolt", "colors": ["#fff27a", "#9fe0ff"], "n": 7, "quick": true}]},
	"night_owl": {"name": "Night Owl", "rarity": "rare", "from": "both", "does": "Stars wheeling overhead", "fx": [{"kind": "orbit", "art": "star", "colors": ["#fff2a8", "#bcd0ff"], "n": 6, "high": 2.0, "wide": 0.6}]},
	"team_healer": {"name": "Team Healer", "rarity": "rare", "from": "both", "does": "Hearts", "fx": [{"kind": "rise", "art": "heart", "colors": ["#ff6a8a", "#ffb0c4"], "n": 7}]},
	"wrong_climate": {"name": "Wrong Climate", "rarity": "rare", "from": "tomb", "does": "Your own small snowfall", "fx": [{"kind": "fall", "art": "snow", "colors": ["#e8f8ff", "#a8dcff"], "n": 16}]},
	"over_the": {"name": "Over The", "rarity": "rare", "from": "warren", "does": "A rainbow behind you", "fx": [{"kind": "trail", "art": "dot", "colors": ["#ff5a5a", "#ffa04a", "#ffe25a", "#6adf6a", "#5ab4ff", "#b07aff"], "n": 168, "bands": true}]},
	"dim_sum_of_its_parts": {"name": "Dim Sum of Its Parts", "rarity": "common", "from": "jianmu", "does": "Little puffs of steam", "fx": [{"kind": "rise", "art": "puff", "colors": ["#ffffff", "#f4ead8"], "n": 8, "slow": true}]},
	"hiss_and_make_up": {"name": "Hiss and Make Up", "rarity": "common", "from": "jianmu", "does": "Hearts, in a slightly alarming green", "fx": [{"kind": "rise", "art": "heart", "colors": ["#8fe05a", "#d8ffb0"], "n": 6}]},
	"slow_and_steady": {"name": "Slow and Steady", "rarity": "common", "from": "jianmu", "does": "Shields that circle you, in no hurry", "fx": [{"kind": "orbit", "art": "shield", "colors": ["#5fe0d0"], "n": 2, "high": 0.7}]},
	"wing_it": {"name": "Wing It", "rarity": "uncommon", "from": "jianmu", "does": "Pale feathers, drifting up instead of down", "fx": [{"kind": "rise", "art": "feather", "colors": ["#9fe2f6", "#ffffff"], "n": 7, "slow": true}]},
	"leg_day": {"name": "Leg Day", "rarity": "uncommon", "from": "jianmu", "does": "Water whirling round your boots", "fx": [{"kind": "swirl", "art": "bubble", "colors": ["#8fe0ff", "#3fa8d8"], "n": 18, "tall": 0.8}]},
	"easy_tiger": {"name": "Easy Tiger", "rarity": "uncommon", "from": "jianmu", "does": "White paw prints, and a little light with them", "fx": [{"kind": "steps", "art": "paw", "colors": ["#ffffff"]}, {"kind": "rise", "art": "sparkle", "colors": ["#fff0a8"], "n": 5, "slow": true}]},
	"light_reading": {"name": "Light Reading", "rarity": "rare", "from": "jianmu", "does": "Paper lanterns that follow you about", "fx": [{"kind": "orbit", "art": "lantern", "colors": ["#ff6a3a"], "n": 4, "wide": 1.2, "high": 1.5}, {"kind": "rise", "art": "dot", "colors": ["#ffc84a"], "n": 8, "slow": true}]},
	"which_witch": {"name": "Which Witch", "rarity": "rare", "from": "jianmu", "does": "A ring of paper charms", "fx": [{"kind": "orbit", "art": "charm", "colors": ["#f6d66a"], "n": 6, "wide": 1.05}, {"kind": "ring", "art": "circle", "colors": ["#8affc0"]}]},
	"foxy": {"name": "Foxy", "rarity": "epic", "from": "jianmu", "does": "Nine cold blue flames in a ring", "fx": [{"kind": "orbit", "art": "flame", "colors": ["#6fc8ff", "#dff8ff"], "n": 9, "wide": 1.2, "fast": true}, {"kind": "steps", "art": "flame", "colors": ["#8fd8ff", "#ffffff"]}]},
	"bark_worse_than_bite": {"name": "Bark Worse Than Bite", "rarity": "epic", "from": "jianmu", "does": "Dark spirit smoke, climbing", "fx": [{"kind": "swirl", "art": "wisp", "colors": ["#b06aff", "#5a2a9a"], "n": 16, "tall": 1.9}, {"kind": "ring", "art": "circle", "colors": ["#8a4ae0"]}]},
	"employee_of_the_month": {"name": "Employee of the Month", "rarity": "epic", "from": "warren", "does": "Burning footprints, and embers to go with them", "fx": [{"kind": "steps", "art": "flame", "colors": ["#ff8a2e", "#ffd25a"]}, {"kind": "rise", "art": "dot", "colors": ["#ff6a2e", "#ffc84a"], "n": 10}]},
	"gym_membership": {"name": "Gym Membership", "rarity": "epic", "from": "tomb", "does": "A column of hot sand and sparks", "fx": [{"kind": "swirl", "art": "dot", "colors": ["#ffb14a", "#ff6a3a", "#ffe0a0"], "n": 40, "tall": 2.0}]},
	"riddle_me_this": {"name": "Riddle Me This", "rarity": "epic", "from": "tomb", "does": "A gold halo and questions", "fx": [{"kind": "halo", "art": "ring", "colors": ["#ffd25a"]}, {"kind": "rise", "art": "query", "colors": ["#ffe08a", "#7fe0ff"], "n": 5, "slow": true}]},
	"dragon_drop": {"name": "Dragon Drop", "rarity": "epic", "from": "both", "does": "Violet dragonfire", "fx": [{"kind": "swirl", "art": "flame", "colors": ["#e26aff", "#8a5aff", "#ff8ae0"], "n": 22, "tall": 1.8}, {"kind": "ring", "art": "circle", "colors": ["#d06aff"]}]},
	"crowning_glory": {"name": "Crowning Glory", "rarity": "legendary", "from": "both", "does": "A crown that floats above you, in a shower of gold", "fx": [{"kind": "halo", "art": "crown", "colors": ["#ffd25a"]}, {"kind": "fall", "art": "sparkle", "colors": ["#ffe08a", "#fff6cf"], "n": 14}]},
	"make_a_wish": {"name": "Make a Wish", "rarity": "legendary", "from": "both", "does": "A comet round your shoulders, and stardust behind you", "fx": [{"kind": "orbit", "art": "comet", "colors": ["#ffffff"], "n": 1, "wide": 1.1, "fast": true}, {"kind": "trail", "art": "sparkle", "colors": ["#fff2a8", "#a8d8ff", "#ffc0f0"], "n": 26}]},
	# Only from a dungeon's last chest: see data/spoils.gd. "wings", "disc" and "beam" are theirs alone
	"boom_town": {"name": "Boom Town", "rarity": "epic", "from": "warren_chest", "does": "Powder kegs circle you, fuses lit, in a storm of sparks", "fx": [{"kind": "orbit", "art": "keg", "colors": ["#c8743a"], "n": 3, "wide": 1.05, "fast": true}, {"kind": "rise", "art": "spark", "colors": ["#ffe25a", "#ff7a2e", "#ffffff"], "n": 30, "quick": true}, {"kind": "steps", "art": "flame", "colors": ["#ff8a2e", "#ffe25a"]}]},
	"chief_of_everything": {"name": "Chief of Everything", "rarity": "legendary", "from": "warren_chest", "does": "A crown of teeth in a pillar of green goblin fire", "fx": [{"kind": "halo", "art": "teeth", "colors": ["#fff4d8"]}, {"kind": "swirl", "art": "flame", "colors": ["#7dff5a", "#c8ff6a", "#2fd08a"], "n": 46, "tall": 2.3}, {"kind": "ring", "art": "circle", "colors": ["#7dff5a"]}]},
	"warren_royalty": {"name": "Warren Royalty", "rarity": "legendary", "from": "warren_chest", "does": "Great ragged wings of emerald light", "fx": [{"kind": "wings", "art": "ragged", "colors": ["#58f08a", "#d8ffb0"]}, {"kind": "trail", "art": "sparkle", "colors": ["#8dffb0", "#e8ffc8"], "n": 26}, {"kind": "beam", "colors": ["#58f08a"]}]},
	"plague_of_shinies": {"name": "Plague of Shinies", "rarity": "epic", "from": "tomb_chest", "does": "A swarm of golden scarabs that answers to you", "fx": [{"kind": "orbit", "art": "scarab", "colors": ["#ffd25a", "#4fe0d0"], "n": 7, "wide": 1.15, "fast": true, "wild": true}, {"kind": "swirl", "art": "dot", "colors": ["#ffd25a", "#4fe0d0"], "n": 30, "tall": 1.5}]},
	"weighed_and_found_awesome": {"name": "Weighed and Found Awesome", "rarity": "legendary", "from": "tomb_chest", "does": "The signs of judgment turn under you, and violet fire climbs out", "fx": [{"kind": "ring", "art": "circle", "colors": ["#b48aff"]}, {"kind": "beam", "colors": ["#a06aff"]}, {"kind": "orbit", "art": "ankh", "colors": ["#ffd25a", "#e0c8ff"], "n": 6, "wide": 1.1, "high": 1.3}, {"kind": "swirl", "art": "flame", "colors": ["#a06aff", "#e0a0ff"], "n": 26, "tall": 1.6}]},
	"eternal_sunrise": {"name": "Eternal Sunrise", "rarity": "legendary", "from": "tomb_chest", "does": "The sun rises behind your shoulders, on wings of gold", "fx": [{"kind": "disc", "art": "sun", "colors": ["#ffd24a", "#fff3b8"]}, {"kind": "wings", "art": "feathered", "colors": ["#ffc23d", "#fff0b0"]}, {"kind": "fall", "art": "sparkle", "colors": ["#ffe08a", "#ffffff"], "n": 16}]},
	"many_happy_returns": {"name": "Many Happy Returns", "rarity": "epic", "from": "jianmu_chest", "does": "Nine little serpents that can't agree which way to go", "fx": [{"kind": "orbit", "art": "serpent", "colors": ["#4fd0a0", "#8fe05a"], "n": 9, "wide": 1.2, "fast": true, "wild": true}, {"kind": "swirl", "art": "bubble", "colors": ["#7de8c0", "#b0ff8a"], "n": 26, "tall": 1.6}]},
	"koi_to_the_city": {"name": "Koi to the City", "rarity": "legendary", "from": "jianmu_chest", "does": "Two koi swim round you forever, and the water goes with them", "fx": [{"kind": "orbit", "art": "koi", "colors": ["#ff6a3a", "#fff4e0"], "n": 2, "wide": 1.15}, {"kind": "ring", "art": "circle", "colors": ["#5fb8ff"]}, {"kind": "swirl", "art": "bubble", "colors": ["#8fd8ff", "#ffffff"], "n": 28, "tall": 1.2}, {"kind": "fall", "art": "petal", "colors": ["#ff9ac8", "#ffe0ec"], "n": 10}]},
	"mandate_of_heaven": {"name": "Mandate of Heaven", "rarity": "legendary", "from": "jianmu_chest", "does": "A jade sun, phoenix wings, and a pillar of approval", "fx": [{"kind": "disc", "art": "sun", "colors": ["#3fd090", "#f0ffd8"]}, {"kind": "wings", "art": "feathered", "colors": ["#ff5a3a", "#ffd86a"]}, {"kind": "beam", "colors": ["#ffd86a"]}, {"kind": "fall", "art": "sparkle", "colors": ["#a8ffd0", "#ffe08a"], "n": 16}]},
	# From what gets up after the last boss of Tier V: see Spoils.ENCORE
	"over_my_dead_body": {"name": "Over My Dead Body", "rarity": "epic", "from": "warren_encore", "does": "Skulls in green fire, going round and round", "fx": [{"kind": "orbit", "art": "skull", "colors": ["#c8ffe0"], "n": 5, "wide": 1.15, "fast": true}, {"kind": "swirl", "art": "flame", "colors": ["#3fe08a", "#c8ffd8", "#1f8f6a"], "n": 30, "tall": 1.9}]},
	"ghostlight": {"name": "Ghostlight", "rarity": "legendary", "from": "warren_encore", "does": "Wings of cold fire, wisps, and a pillar of grave light", "fx": [{"kind": "wings", "art": "ragged", "colors": ["#6affc8", "#f0fff8"]}, {"kind": "orbit", "art": "wisp", "colors": ["#a8ffe8", "#d8fff0"], "n": 4, "wide": 1.3}, {"kind": "beam", "colors": ["#6affc8"]}, {"kind": "steps", "art": "flame", "colors": ["#3fe0a0", "#c8ffe8"]}]},
	"royally_late": {"name": "Royally Late", "rarity": "epic", "from": "tomb_encore", "does": "A dark crown, and violet footprints for a king's ransom", "fx": [{"kind": "halo", "art": "crown", "colors": ["#b06aff"]}, {"kind": "steps", "art": "flame", "colors": ["#a04aff", "#ffd25a"]}, {"kind": "rise", "art": "sparkle", "colors": ["#e0b0ff", "#ffe08a"], "n": 14, "slow": true}]},
	"total_eclipse": {"name": "Total Eclipse", "rarity": "legendary", "from": "tomb_encore", "does": "A black sun at your back, and the night sky falling round you", "fx": [{"kind": "disc", "art": "sun", "colors": ["#3a1a5a", "#d8a0ff"]}, {"kind": "wings", "art": "feathered", "colors": ["#6a3ab0", "#f0d8ff"]}, {"kind": "fall", "art": "star", "colors": ["#ffe08a", "#d8b0ff"], "n": 14}, {"kind": "ring", "art": "circle", "colors": ["#9a5aff"]}]},
	"high_tide": {"name": "High Tide", "rarity": "epic", "from": "jianmu_encore", "does": "The sea stands up around you", "fx": [{"kind": "swirl", "art": "bubble", "colors": ["#3f9aff", "#bfe8ff", "#ffffff"], "n": 52, "tall": 2.2}, {"kind": "ring", "art": "circle", "colors": ["#3f9aff"]}, {"kind": "steps", "art": "flame", "colors": ["#5fb8ff", "#dff8ff"]}]},
	"sky_is_falling": {"name": "The Sky Is Falling", "rarity": "legendary", "from": "jianmu_encore", "does": "Cracks of pink light, falling stars, and wings to get out from under it", "fx": [{"kind": "wings", "art": "ragged", "colors": ["#ff8ad8", "#ffffff"]}, {"kind": "fall", "art": "star", "colors": ["#ffe08a", "#ff9ad8", "#9fd8ff"], "n": 18}, {"kind": "rise", "art": "bolt", "colors": ["#ff9ad8", "#ffffff"], "n": 9, "quick": true}, {"kind": "beam", "colors": ["#c88aff"]}]},
	# These dress up your nametag instead. One at a time, and it doesn't use up an effect. "trim" is drawn by ui/nametag.gd
	"hello_my_name_is": {"name": "Hello My Name Is", "rarity": "common", "from": "both", "does": "Nametag: an actual name tag", "fx": [], "tag": {"back": "#fffaf0", "ink": "#2c2048", "rim": "#d8413f", "soft": "#7a6a88", "trim": "hello"}},
	"touch_wood": {"name": "Touch Wood", "rarity": "common", "from": "both", "does": "Nametag: a carved sign, nails and all", "fx": [], "tag": {"back": "#9a6238", "fade": "#7a4a2a", "ink": "#fff0cc", "rim": "#5a3420", "soft": "#e8c48a", "edge": "#4a2a1a", "trim": "wood"}},
	"slime_time": {"name": "Slime Time", "rarity": "uncommon", "from": "warren", "does": "Nametag: dripping", "fx": [], "tag": {"back": "#244a30", "ink": "#f0ffd8", "rim": "#7ee06a", "soft": "#b8e8a0", "trim": "goo"}},
	"bone_idle": {"name": "Bone Idle", "rarity": "uncommon", "from": "warren", "does": "Nametag: held up by bones", "fx": [], "tag": {"back": "#3a2c3c", "ink": "#fff4dc", "rim": "#d8c8a8", "soft": "#c8b8a8", "trim": "bones"}},
	"unrolled": {"name": "Unrolled", "rarity": "uncommon", "from": "tomb", "does": "Nametag: a papyrus scroll", "fx": [], "tag": {"back": "#f0d8a0", "fade": "#dcb878", "ink": "#4a2c1c", "rim": "#b0804a", "soft": "#8a6038", "trim": "scroll"}},
	"cold_shoulder": {"name": "Cold Shoulder", "rarity": "uncommon", "from": "tomb", "does": "Nametag: icicles", "fx": [], "tag": {"back": "#2c5a8a", "fade": "#1c3a6a", "ink": "#f0fbff", "rim": "#bfe8ff", "soft": "#a8d8ff", "trim": "ice"}},
	"hand_painted": {"name": "Hand-Painted", "rarity": "uncommon", "from": "jianmu", "does": "Nametag: a paper charm with your name on it", "fx": [], "tag": {"back": "#f6d66a", "fade": "#e8b848", "ink": "#8a1820", "rim": "#c02a2a", "soft": "#a8483a", "trim": "charms"}},
	"bamboozled": {"name": "Bamboozled", "rarity": "rare", "from": "jianmu", "does": "Nametag: hung between two canes of bamboo", "fx": [], "tag": {"back": "#24462f", "ink": "#ecffc8", "rim": "#86ba4e", "soft": "#b0d890", "trim": "bamboo"}},
	"evergreen": {"name": "Evergreen", "rarity": "rare", "from": "both", "does": "Nametag: growing nicely", "fx": [], "tag": {"back": "#24402c", "ink": "#e8ffd0", "rim": "#6fc05a", "soft": "#a8d890", "trim": "leaves"}},
	"hot_stuff": {"name": "Hot Stuff", "rarity": "rare", "from": "both", "does": "Nametag: on fire, apparently", "fx": [], "tag": {"back": "#4a1820", "fade": "#8a2a1c", "ink": "#ffe9a0", "rim": "#ff8a2e", "soft": "#ffb070", "trim": "flames"}},
	"starstruck": {"name": "Starstruck", "rarity": "rare", "from": "both", "does": "Nametag: a window on the night sky", "fx": [], "tag": {"back": "#141a44", "fade": "#3a2060", "ink": "#ffffff", "rim": "#8a9aff", "soft": "#c8c8ff", "trim": "stars"}},
	"royal_decree": {"name": "Royal Decree", "rarity": "epic", "from": "both", "does": "Nametag: gold, with a crown on it", "fx": [], "tag": {"back": "#6a1c3c", "fade": "#3c1030", "ink": "#ffe08a", "rim": "#ffd25a", "soft": "#ffc0a0", "trim": "crown"}},
	"living_color": {"name": "Living Color", "rarity": "legendary", "from": "both", "does": "Nametag: every color there is, going round", "fx": [], "tag": {"back": "#16101e", "ink": "#ffffff", "rim": "#ffffff", "soft": "#d8d0e8", "trim": "rainbow"}},
}
const WEIGHT := {"common": 52.0, "uncommon": 28.0, "rare": 14.0, "epic": 5.0, "legendary": 1.0}
const SLOTS := 3       ## effects at once
const ROOM := 80       ## stickers on one backpack

static func from(dungeon: String) -> Array: return ALL.keys().filter(func(k): return ALL[k].from in [dungeon, "both"])
## One sticker from a dungeon's boxes. The rarity is drawn first, then an even pick within it.
static func pick(dungeon: String) -> String:
	var r := randf() * 100.0
	for tier in WEIGHT:
		r -= WEIGHT[tier]
		if r <= 0: return from(dungeon).filter(func(k): return ALL[k].rarity == tier).pick_random()
	return from(dungeon)[0]
static func ink(id: String) -> Color: return Color(Items.RARITY[ALL[id].rarity])
static func art(id: String) -> Texture2D: return load("res://assets/stickers/%s.png" % id)

static func owned(id: String) -> int: return Game.p.stickers.get(id, 0)
static func used(id: String) -> int: return Game.p.pack.filter(func(q): return q.id == id).size()
static func spare(id: String) -> int: return owned(id) - used(id)
static func gain(id: String) -> void: Game.p.stickers[id] = owned(id) + 1

## The effects you've turned on. Only stickers that are on the backpack count.
static func active() -> Array: return Game.p.flair.filter(func(id): return used(id) > 0)
## Turns a sticker's effect on or off. Returns false if three are on already.
static func toggle(id: String) -> bool:
	if ALL[id].has("tag"):
		if used(id) == 0: return false
		Game.p.tag = "" if Game.p.tag == id else id
		changed()
		return true
	if id in Game.p.flair: Game.p.flair.erase(id)
	elif active().size() >= SLOTS or used(id) == 0: return false
	else:
		Game.p.flair = active()
		Game.p.flair.append(id)
	changed()
	return true
## The sticker dressing your nametag, or "".
static func tag() -> String: return Game.p.tag if Game.p.tag and used(Game.p.tag) > 0 else ""
static func working(id: String) -> bool: return tag() == id if ALL[id].has("tag") else id in active()
static func changed() -> void:
	Game.p.flair = active()
	if Game.player: Game.player.flair.wear(Game.p.flair)
	Net.share_card()

# ---------- Material Boxes ----------
## What a box can hold: "plenty" fills three places, "fine" fills one or two, and there's always a sticker. [item, weight, fewest, most]
const BOXES := {
	"warren_box": {"dungeon": "warren", "plenty": [["iron_ore", 10, 8, 16], ["silver_ore", 9, 6, 12], ["tin_ore", 6, 10, 20], ["maple_log", 8, 8, 14], ["pine_log", 9, 6, 12], ["moonpetal", 8, 6, 12], ["starroot", 8, 5, 10], ["dire_fang", 5, 2, 5], ["bear_claw", 5, 2, 4], ["goblin_trinket", 7, 6, 12], ["fiber", 4, 20, 40]],
		"fine": [["health_potion", 14, 4, 8], ["warriors_draught", 7, 1, 2], ["keen_eye", 7, 1, 2], ["purse_small", 12, 1, 3], ["purse_moderate", 12, 1, 1], ["purse_big", 4, 1, 1], ["jeweled_brooch", 8, 1, 2], ["gem", 3, 1, 1], ["dye_ember", 2.5, 1, 1], ["dye_frost", 2.5, 1, 1], ["dye_midnight", 2.5, 1, 1], ["prismatic_core", 0.4, 1, 1], ["elixir", 0.3, 1, 1]]},
	"tomb_box": {"dungeon": "tomb", "plenty": [["sunsteel_ore", 11, 10, 20], ["turquoise", 8, 8, 14], ["obsidian_shard", 8, 7, 12], ["sunstone", 8, 6, 10], ["ironpalm_log", 8, 10, 18], ["bloodwood_log", 7, 7, 12], ["petrified_log", 7, 6, 10], ["ember_aloe", 7, 8, 14], ["ghost_orchid", 7, 6, 10], ["sun_lotus", 7, 5, 9], ["worm_tooth", 5, 3, 6], ["gilded_shell", 5, 2, 4], ["sunbleached_charm", 6, 5, 10]],
		"fine": [["greater_potion", 13, 3, 6], ["greater_tonic", 8, 3, 6], ["sunfire_tonic", 6, 1, 2], ["stoneblood", 6, 1, 2], ["purse_moderate", 11, 1, 3], ["purse_big", 11, 1, 1], ["purse_huge", 1.5, 1, 1], ["riddle_stone", 7, 2, 4], ["cracked_canopic", 7, 1, 3], ["lapis_scarab", 4, 1, 1], ["gem", 3, 1, 1], ["elixir", 0.5, 1, 1]]},
	"jianmu_box": {"dungeon": "jianmu", "plenty": [["raw_jade", 11, 10, 20], ["cinnabar", 9, 8, 14], ["moonsilver_ore", 8, 6, 10], ["bamboo_log", 9, 10, 20], ["camphor_log", 8, 8, 14], ["spiritwood_log", 7, 6, 10], ["heavenwood_log", 5, 4, 8], ["dragonvein_ore", 5, 4, 8], ["immortal_peach", 5, 4, 8], ["lingzhi", 8, 8, 14], ["spirit_ginseng", 7, 6, 11], ["snow_lotus", 7, 5, 9], ["serpent_scale", 6, 4, 8], ["centipede_plate", 5, 2, 5], ["spirit_plume", 5, 3, 6]],
		"fine": [["spirit_potion", 13, 3, 6], ["spirit_tonic", 8, 3, 6], ["tiger_balm", 6, 1, 2], ["black_turtle_soup", 6, 1, 2], ["nine_suns_elixir", 4, 1, 1], ["purse_big", 12, 1, 3], ["purse_huge", 9, 1, 1], ["celadon_bowl", 8, 2, 4], ["bronze_mirror", 5, 1, 1], ["foxfire_tail", 3, 1, 2], ["gem", 3, 1, 2], ["elixir", 0.7, 1, 1]]},
}
const SECOND := 0.25     ## chance of another "fine" place
const TWIN := 0.12       ## chance of another sticker

static func _draw(table: Array, but := []) -> Dictionary:
	var left := table.filter(func(q): return q[0] not in but)
	var r: float = randf() * left.reduce(func(t, q): return t + q[1], 0.0)
	for q in left:
		r -= q[1]
		if r > 0: continue
		var id: String = {"gem": Gems.pick(), "elixir": Treasure.elixirs().pick_random()}.get(q[0], q[0])
		return {"id": id, "n": randi_range(q[2], q[3]), "of": q[0]}
	return {"id": left[0][0], "n": left[0][2], "of": left[0][0]}

## What's inside a box: [{"id", "n"}, ...], and {"sticker": id} for stickers, which come last.
static func fill(box: String) -> Array:
	var B: Dictionary = BOXES[box]
	var out := []
	for i in 3: out.append(_draw(B.plenty, out.map(func(q): return q.of)))
	for i in 2 if randf() < SECOND else 1: out.append(_draw(B.fine, out.map(func(q): return q.of)))
	for i in 2 if randf() < TWIN else 1: out.append({"sticker": pick(B.dungeon)})
	return out
## The contents of the next box of this kind. They're settled once and kept, so peeking at the glow and backing out changes nothing.
static func sealed(box: String) -> Array:
	if not Game.p.sealed.has(box): Game.p.sealed[box] = fill(box)
	return Game.p.sealed[box]
static func rarity(q: Dictionary) -> String: return ALL[q.sticker].rarity if q.has("sticker") else Items.ALL[q.id].rarity
## The best thing in there, as a color. It leaks out while you tear.
static func glow(prizes: Array) -> Color:
	var order: Array = Items.RARITY.keys()
	return Color(Items.RARITY[prizes.reduce(func(best, q): return rarity(q) if order.find(rarity(q)) > order.find(best) else best, "common")])
## Opens one. Everything goes to your bag and sticker book, or on the ground if the bag is full. Returns what was in it.
static func open(box: String) -> Array:
	if not Hero.remove_item({"id": box, "plus": 0}): return []
	var prizes := sealed(box)
	Game.p.sealed.erase(box)
	for q in prizes:
		if q.has("sticker"):
			q.first = owned(q.sticker) == 0
			gain(q.sticker)
		elif not Hero.add_item(q.id, q.n): Loot.drop(q.id, q.n, Game.player.global_position)
	Game.p.opened = Game.p.get("opened", 0) + 1
	Game.save()
	return prizes
