class_name Life
## Life skills. "anim" is the tool animation in the player's tools.png sheets.

const ALL := {
	"lumberjacking": {"name": "Lumberjacking", "verb": "Chop", "node": "Oak Tree", "item": "oak_log", "time": 1.8, "exp": 20, "respawn": 9, "anim": "chop", "sfx": "chop", "where": "Oakwhisper Grove, southwest", "chips": ["#a9713f", "#e0a94e"], "leaves": ["#a9b84a", "#d8c84f"]},
	"mining": {"name": "Mining", "verb": "Mine", "node": "Copper Vein", "item": "copper_ore", "time": 2.0, "exp": 24, "respawn": 10, "anim": "mine", "sfx": "mine", "where": "Old Quarry, and Glimmerdeep Mine", "chips": ["#9a938f", "#e08a4c"]},
	"fishing": {"name": "Fishing", "verb": "Fish", "node": "Fishing Spot", "item": "lake_trout", "time": 2.8, "exp": 28, "respawn": 8, "anim": "fish", "sfx": "catchfish", "where": "Mirror Lake, south", "chips": ["#bfe6f0", "#ffffff"]},
	"foraging": {"name": "Foraging", "verb": "Pick", "node": "Sageleaf Bush", "item": "sageleaf", "time": 1.4, "exp": 18, "respawn": 5, "anim": "forage", "sfx": "pick", "where": "The Wild Garden, southwest, and Sageleaf Glade, northeast", "chips": ["#7fd08a", "#d9b3ff"]},
	"digging": {"name": "Digging", "verb": "Dig", "node": "Disturbed Earth", "time": 2.4, "exp": 40, "anim": "dig", "sfx": "dig", "where": "Anywhere. Look for cracked mounds of earth", "chips": ["#7d5638", "#93694a"]},
	"agility": {"name": "Agility", "verb": "Run"},
	"gemcutting": {"name": "Gemcutting", "icon": "cut_ruby", "verb": "Cut"},
	"alchemy": {"name": "Alchemy", "icon": "health_potion", "verb": "Brew"},
	"cooking": {"name": "Cooking", "verb": "Cook"},
	"carpentry": {"name": "Carpentry", "verb": "Make"},
	"devotion": {"name": "Devotion", "icon": "offering", "verb": "Offer"},
}
## How the Life page sorts them.
const GROUPS := {"Gathering": ["lumberjacking", "mining", "fishing", "foraging", "digging"], "Crafting": ["carpentry", "cooking", "alchemy", "gemcutting"], "Body and soul": ["agility", "devotion"]}

## Everything you can work on. The first tier is made from the table above. The rest need a skill level ("need").
static var NODES := _nodes()
## Harder nodes, easiest first within each skill. "look" is the tree mesh and "plant" the plant picture, both colored by "tint". Fish have a "rare" cousin and a size range in "cm".
const TIER_2 := {
	"elm": {"skill": "lumberjacking", "node": "Elm", "item": "elm_log", "need": 3, "time": 2.0, "exp": 30, "respawn": 40, "where": "Meadows and hills, the Hearthlands", "chips": ["#8a6a44", "#c9a870"], "look": "leaf", "leaves": ["#5f9a47", "#86c261"]},
	"redmaple": {"skill": "lumberjacking", "node": "Redmaple", "item": "maple_log", "need": 6, "time": 2.2, "exp": 46, "respawn": 45, "where": "Wherever the leaves are red, the Hearthlands", "chips": ["#8a4a34", "#d08a5c"], "look": "deadleaf", "leaves": ["#c8562f", "#e88a3c"]},
	"duskpine": {"skill": "lumberjacking", "node": "Duskpine", "item": "pine_log", "need": 9, "time": 2.4, "exp": 64, "respawn": 50, "where": "Duskwood and the high forest, north", "chips": ["#6a4a38", "#b0805a"], "look": "pine", "leaves": ["#2f6a4a", "#4f8a5c"]},
	"ironpalm": {"skill": "lumberjacking", "node": "Ironpalm", "item": "ironpalm_log", "need": 10, "time": 2.4, "exp": 76, "respawn": 12, "where": "Mirage Oasis, the Sunscar", "chips": ["#9a6a44", "#e8b06a"], "leaves": ["#4f9448", "#95cf6a"]},
	"acacia": {"skill": "lumberjacking", "node": "Sun Acacia", "item": "acacia_log", "need": 13, "time": 2.6, "exp": 100, "respawn": 18, "where": "Around Carrion Shelf, the Sunscar", "chips": ["#b98a4a", "#ffe0a0"], "look": "leaf", "tint": "#ffe08a", "leaves": ["#d8b84a", "#ffe08a"], "dot": "#ffe08a"},
	"bloodwood": {"skill": "lumberjacking", "node": "Bloodwood", "item": "bloodwood_log", "need": 16, "time": 2.8, "exp": 132, "respawn": 22, "where": "Thirsting Gardens, the Sunscar", "chips": ["#7a2c34", "#e2706a"], "look": "deadleaf", "tint": "#e05a78", "leaves": ["#a82c44", "#e2706a"], "dot": "#ff7a8a"},
	"petrified": {"skill": "lumberjacking", "node": "Petrified Tree", "item": "petrified_log", "need": 19, "time": 3.0, "exp": 172, "respawn": 26, "where": "The Riddler's Court, the Sunscar", "chips": ["#7d7a8a", "#d8c8a8"], "look": "oak", "tint": "#b8b4cc", "leaves": ["#a9a4b8", "#d8d4e4"], "dot": "#d8d4e4"},
	"bamboo": {"skill": "lumberjacking", "node": "Spirit Bamboo", "item": "bamboo_log", "need": 22, "time": 3.0, "exp": 216, "respawn": 24, "where": "All over the Jadewood", "chips": ["#86ba4e", "#e6e8a0"], "look": "bamboo", "leaves": ["#4fa044", "#8fd45c"], "dot": "#a8e06a"},
	"camphor": {"skill": "lumberjacking", "node": "Blossoming Camphor", "item": "camphor_log", "need": 25, "time": 3.3, "exp": 270, "respawn": 32, "where": "Clearings in the Jadewood. Look for pink", "chips": ["#8a5a44", "#f0c0a0"], "look": "oak", "tint": "#ffa8c8", "leaves": ["#ff9ac8", "#ffd0e4"], "dot": "#ffa8c8"},
	"spiritwood": {"skill": "lumberjacking", "node": "Spiritwood", "item": "spiritwood_log", "need": 28, "time": 3.5, "exp": 336, "respawn": 40, "where": "The Gnarled Weald and Foxfire Glade, the Jadewood", "chips": ["#dcd8ec", "#a8c8ff"], "look": "leaf", "tint": "#b8d4ff", "leaves": ["#b8d4ff", "#e8f4ff"], "dot": "#c8dcff"},
	"heavenwood": {"skill": "lumberjacking", "node": "Heavenwood", "item": "heavenwood_log", "need": 30, "time": 3.7, "exp": 372, "respawn": 44, "where": "Around the Ladder Tree and Galecrest Terrace, the Jadewood", "chips": ["#e8c88a", "#ffe27a"], "look": "oak", "tint": "#ffd23a", "leaves": ["#ffd84a", "#fff0a0"], "dot": "#ffe27a"},
	"fieldstone": {"skill": "mining", "node": "Fieldstone", "item": "fieldstone", "need": 1, "time": 1.8, "exp": 22, "respawn": 11, "where": "Ploughbreaker Field, Greenhollow", "chips": ["#9a92a8", "#c8c0d0"], "tint": "#b8b0c4", "dot": "#c8c0d0"},
	"tin": {"skill": "mining", "node": "Tin Vein", "item": "tin_ore", "need": 3, "time": 2.1, "exp": 34, "respawn": 14, "where": "Old Quarry, and Glimmerdeep Mine", "chips": ["#9a938f", "#dfe7ec"], "tint": "#e6eef4", "dot": "#dfe7ec"},
	"iron": {"skill": "mining", "node": "Iron Vein", "item": "iron_ore", "need": 6, "time": 2.3, "exp": 52, "respawn": 18, "where": "Gnawed Ruins, and Glimmerdeep Mine", "chips": ["#6a6468", "#b4573f"], "tint": "#8a5a54", "dot": "#d07a5c"},
	"geode": {"skill": "mining", "node": "Crystal Geode", "item": "iron_ore", "gems": true, "need": 7, "time": 2.6, "exp": 60, "respawn": 45, "where": "Crystal Grotto, Glimmerdeep Mine", "chips": ["#6a5a8a", "#e0a0ff"], "tint": "#d59cff", "dot": "#e0a0ff"},
	"silver": {"skill": "mining", "node": "Silver Vein", "item": "silver_ore", "need": 9, "time": 2.5, "exp": 72, "respawn": 22, "where": "Bearclaw Rise, and Glimmerdeep Mine", "chips": ["#77788a", "#f4f8ff"], "tint": "#c9d6ff", "dot": "#eef4ff"},
	"sunsteel": {"skill": "mining", "node": "Sunsteel Vein", "item": "sunsteel_ore", "need": 10, "time": 2.7, "exp": 84, "respawn": 13, "where": "Sunsteel Cut, the Sunscar", "chips": ["#9a7a5c", "#ffe08a"], "dot": "#ffe08a"},
	"turquoise": {"skill": "mining", "node": "Turquoise Vein", "item": "turquoise", "need": 13, "time": 2.8, "exp": 110, "respawn": 18, "where": "Sunsteel Cut, the Sunscar", "chips": ["#8a6a4c", "#46d0c0"], "tint": "#4fe0d0", "dot": "#4fe0d0"},
	"obsidian": {"skill": "mining", "node": "Obsidian Spire", "item": "obsidian_shard", "need": 16, "time": 3.0, "exp": 144, "respawn": 22, "where": "The Needles, the Sunscar", "chips": ["#2c2636", "#8f7ce0"], "tint": "#5a4a8a", "dot": "#a996ff"},
	"sunstone": {"skill": "mining", "node": "Sunstone Vein", "item": "sunstone", "need": 19, "time": 3.2, "exp": 188, "respawn": 26, "where": "Gilded Hollow, the Sunscar", "chips": ["#8a5a34", "#ffb02f"], "tint": "#ffb02f", "dot": "#ffb02f"},
	"jade": {"skill": "mining", "node": "Jade Seam", "item": "raw_jade", "need": 22, "time": 3.3, "exp": 236, "respawn": 20, "where": "Jadecut Terraces, the Jadewood", "chips": ["#5a7a70", "#7dffc0"], "tint": "#5fe0a0", "dot": "#7dffc0"},
	"cinnabar": {"skill": "mining", "node": "Cinnabar Vein", "item": "cinnabar", "need": 25, "time": 3.5, "exp": 296, "respawn": 24, "where": "Jadecut Terraces, and around the shrine", "chips": ["#6a4a4c", "#ff5a4a"], "tint": "#ff5040", "dot": "#ff6a5a"},
	"moonsilver": {"skill": "mining", "node": "Moonsilver Vein", "item": "moonsilver_ore", "need": 28, "time": 3.7, "exp": 368, "respawn": 28, "where": "The Gnarled Weald and Galecrest Terrace, the Jadewood", "chips": ["#5a5f80", "#e0ecff"], "tint": "#cfe0ff", "dot": "#e0ecff"},
	"dragonvein": {"skill": "mining", "node": "Dragonvein", "item": "dragonvein_ore", "need": 30, "time": 3.9, "exp": 408, "respawn": 32, "where": "Galecrest Terrace and Foxfire Glade, the Jadewood", "chips": ["#4a3a48", "#ff6a4a"], "tint": "#ff5a3a", "dot": "#ff7a4a"},
	"perch": {"skill": "fishing", "node": "Banded Perch", "item": "banded_perch", "need": 3, "time": 3.0, "exp": 40, "respawn": 14, "where": "Mirror Lake, south", "chips": ["#bfe6f0", "#ffffff"], "rare": "ruby_perch", "cm": [18, 40], "tint": "#e8c05a", "dot": "#e8c05a"},
	"pike": {"skill": "fishing", "node": "Needle Pike", "item": "needle_pike", "need": 6, "time": 3.2, "exp": 60, "respawn": 18, "where": "Mirror Lake, south", "chips": ["#bfe6f0", "#ffffff"], "rare": "king_pike", "cm": [45, 120], "tint": "#9ad06a", "dot": "#9ad06a"},
	"sturgeon": {"skill": "fishing", "node": "Old Sturgeon", "item": "old_sturgeon", "need": 9, "time": 3.5, "exp": 84, "respawn": 22, "where": "Mirror Lake, south", "chips": ["#bfe6f0", "#ffffff"], "rare": "ancient_sturgeon", "cm": [90, 260], "tint": "#8fa8c8", "dot": "#8fa8c8"},
	"gilded_carp": {"skill": "fishing", "node": "Gilded Carp", "item": "gilded_carp", "need": 10, "time": 3.6, "exp": 98, "respawn": 11, "where": "Mirage Oasis, the Sunscar", "chips": ["#bfe6f0", "#ffffff"], "rare": "sun_carp", "cm": [30, 75], "tint": "#ffd23d", "dot": "#ffd23d"},
	"sandfin": {"skill": "fishing", "node": "Sandfin", "item": "sandfin", "need": 13, "time": 3.7, "exp": 128, "respawn": 16, "where": "Mirage Oasis, the Sunscar", "chips": ["#bfe6f0", "#ffffff"], "rare": "glass_sandfin", "cm": [25, 60], "tint": "#e8c890", "dot": "#e8c890"},
	"eel": {"skill": "fishing", "node": "Mirage Eel", "item": "mirage_eel", "need": 16, "time": 3.9, "exp": 168, "respawn": 20, "where": "Mirage Oasis, the Sunscar", "chips": ["#bfe6f0", "#ffffff"], "rare": "storm_eel", "cm": [60, 190], "tint": "#b98aff", "dot": "#b98aff"},
	"koi": {"skill": "fishing", "node": "Pharaoh Koi", "item": "pharaoh_koi", "need": 19, "time": 4.1, "exp": 220, "respawn": 26, "where": "Mirage Oasis, the Sunscar", "chips": ["#bfe6f0", "#ffffff"], "rare": "celestial_koi", "cm": [35, 95], "tint": "#ff8a5a", "dot": "#ff8a5a"},
	"jadefin": {"skill": "fishing", "node": "Jadefin", "item": "jadefin", "need": 22, "time": 4.2, "exp": 276, "respawn": 16, "where": "Moonmirror Pond, the Jadewood", "chips": ["#bfe6f0", "#ffffff"], "rare": "imperial_jadefin", "cm": [30, 80], "tint": "#5fe0a0", "dot": "#7dffc0"},
	"lanternfish": {"skill": "fishing", "node": "Lanternfish", "item": "lanternfish", "need": 25, "time": 4.4, "exp": 346, "respawn": 20, "where": "Moonmirror Pond, the Jadewood", "chips": ["#bfe6f0", "#ffffff"], "rare": "festival_lanternfish", "cm": [20, 70], "tint": "#ffb04a", "dot": "#ffb04a"},
	"dragonfish": {"skill": "fishing", "node": "Little Dragonfish", "item": "little_dragonfish", "need": 28, "time": 4.6, "exp": 432, "respawn": 26, "where": "Moonmirror Pond, the Jadewood", "chips": ["#bfe6f0", "#ffffff"], "rare": "true_dragonfish", "cm": [60, 210], "tint": "#ff6a5a", "dot": "#ff6a5a"},
	"moon_koi": {"skill": "fishing", "node": "Moon Koi", "item": "moon_koi", "need": 30, "time": 4.8, "exp": 478, "respawn": 30, "where": "Moonmirror Pond, the Jadewood", "chips": ["#bfe6f0", "#ffffff"], "rare": "eclipse_koi", "cm": [45, 140], "tint": "#dfe4ff", "dot": "#dfe4ff"},
	"redcap": {"skill": "foraging", "node": "Redcap", "item": "redcap", "need": 3, "time": 1.5, "exp": 26, "respawn": 8, "where": "The Wild Garden and Oakwhisper Grove, southwest", "chips": ["#e2453f", "#fff2d8"], "plant": "caps", "dot": "#ff8a7a"},
	"moonpetal": {"skill": "foraging", "node": "Moonpetal", "item": "moonpetal", "need": 6, "time": 1.7, "exp": 40, "respawn": 10, "where": "The Wild Garden, southwest, and Duskwood, north", "chips": ["#a9b8ff", "#e6ecff"], "plant": "sage", "tint": "#9ab0ff", "dot": "#a9b8ff"},
	"starroot": {"skill": "foraging", "node": "Starroot", "item": "starroot", "need": 9, "time": 1.9, "exp": 56, "respawn": 13, "where": "The Wild Garden, southwest, and Bearclaw Rise, northeast", "chips": ["#ffe08a", "#fff6cf"], "plant": "fern", "tint": "#ffe890", "dot": "#ffe08a"},
	"sunbloom": {"skill": "foraging", "node": "Sunbloom", "item": "sunbloom", "need": 10, "time": 1.9, "exp": 64, "respawn": 7, "where": "Thirsting Gardens, the Sunscar", "chips": ["#ffb64a", "#ff7a4a"], "plant": "sunbloom", "dot": "#ffb64a"},
	"ember_aloe": {"skill": "foraging", "node": "Ember Aloe", "item": "ember_aloe", "need": 13, "time": 2.0, "exp": 84, "respawn": 10, "where": "The Needles, the Sunscar", "chips": ["#ff8a4a", "#ffd08a"], "plant": "agave", "tint": "#ff9a5a", "dot": "#ff9a5a"},
	"ghost_orchid": {"skill": "foraging", "node": "Ghost Orchid", "item": "ghost_orchid", "need": 16, "time": 2.1, "exp": 110, "respawn": 13, "where": "Around the Broken Lookout, the Sunscar", "chips": ["#e6f0ff", "#ffffff"], "plant": "sunbloom", "tint": "#c9dcff", "dot": "#e6f0ff"},
	"sun_lotus": {"skill": "foraging", "node": "Sun Lotus", "item": "sun_lotus", "need": 19, "time": 2.2, "exp": 144, "respawn": 17, "where": "The banks of Mirage Oasis, the Sunscar", "chips": ["#ffd23d", "#e2572c"], "plant": "flower", "tint": "#ffcf4a", "dot": "#ffd23d"},
	"lingzhi": {"skill": "foraging", "node": "Lingzhi", "item": "lingzhi", "need": 22, "time": 2.3, "exp": 180, "respawn": 10, "where": "Mistgarden, the Jadewood", "chips": ["#e0583c", "#f6e2b0"], "plant": "lingzhi", "dot": "#ff8a5a"},
	"ginseng": {"skill": "foraging", "node": "Spirit Ginseng", "item": "spirit_ginseng", "need": 25, "time": 2.4, "exp": 226, "respawn": 13, "where": "Mistgarden and Talisman Hollow, the Jadewood", "chips": ["#e8c88a", "#fff0c0"], "plant": "fern", "tint": "#ffe0a0", "dot": "#ffe0a0"},
	"snow_lotus": {"skill": "foraging", "node": "Snow Lotus", "item": "snow_lotus", "need": 28, "time": 2.6, "exp": 284, "respawn": 17, "where": "Around the hot springs and Foxfire Glade, the Jadewood", "chips": ["#ffffff", "#b8e0ff"], "plant": "snowlotus", "dot": "#dff4ff"},
	"immortal_peach": {"skill": "foraging", "node": "Immortal Peach", "item": "immortal_peach", "need": 30, "time": 2.8, "exp": 314, "respawn": 20, "where": "The Empty Hermitage and around the Ladder Tree, the Jadewood", "chips": ["#ffb0b8", "#7ad05a"], "plant": "peach", "dot": "#ffb0b8"},
	"ancestor_urn": {"skill": "digging", "node": "Ancestor's Urn", "need": 22, "time": 3.8, "exp": 366, "where": "Anywhere in the Jadewood. Look for a jade pennant", "chips": ["#5a4638", "#3f8a5a"], "coins": [1500, 3200], "loot": [["raw_jade", 20, 2, 4], ["bamboo_log", 20, 2, 4], ["lingzhi", 16, 2, 4], ["spirit_potion", 12, 1, 3], ["spirit_tonic", 10, 1, 3], ["celadon_bowl", 14, 1, 2], ["purse_big", 9, 1, 1], ["bronze_mirror", 2.5, 1, 1]], "tint": "#4fe0a0", "dot": "#7dffc0"},
	"talisman_chest": {"skill": "digging", "node": "Warded Chest", "need": 25, "time": 4.0, "exp": 458, "where": "Anywhere in the Jadewood. Look for a yellow pennant", "chips": ["#5a4638", "#f2cf5a"], "coins": [2400, 5000], "loot": [["cinnabar", 20, 2, 4], ["camphor_log", 20, 2, 4], ["spirit_ginseng", 16, 2, 4], ["spirit_potion", 12, 2, 3], ["spirit_tonic", 12, 2, 3], ["witch_talisman", 12, 2, 4], ["celadon_bowl", 12, 2, 3], ["purse_big", 10, 1, 2], ["bronze_mirror", 4, 1, 1]], "tint": "#f2cf5a", "dot": "#ffe27a"},
	"emperors_cache": {"skill": "digging", "node": "Emperor's Cache", "need": 28, "time": 4.2, "exp": 572, "where": "Anywhere in the Jadewood. Look for a red pennant", "chips": ["#5a4638", "#e0402a"], "coins": [4000, 8000], "loot": [["moonsilver_ore", 20, 2, 4], ["spiritwood_log", 20, 2, 4], ["snow_lotus", 16, 2, 4], ["spirit_potion", 10, 2, 4], ["spirit_tonic", 10, 2, 4], ["purse_huge", 7, 1, 1], ["bronze_mirror", 6, 1, 1], ["imperial_seal", 0.8, 1, 1]], "tint": "#e0402a", "dot": "#ff6a5a"},
	"dragon_hoard": {"skill": "digging", "node": "Dragon's Hoard", "need": 30, "time": 4.4, "exp": 634, "where": "Anywhere in the Jadewood. Look for a violet pennant", "chips": ["#5a4638", "#a86aff"], "coins": [5500, 11000], "loot": [["dragonvein_ore", 20, 2, 4], ["heavenwood_log", 20, 2, 4], ["immortal_peach", 16, 2, 4], ["spirit_potion", 10, 3, 5], ["spirit_tonic", 10, 3, 5], ["purse_huge", 10, 1, 1], ["bronze_mirror", 8, 1, 1], ["imperial_seal", 1.2, 1, 1], ["dragon_pearl", 0.3, 1, 1]], "tint": "#a86aff", "dot": "#c89aff"},
	"mossy_mound": {"skill": "digging", "node": "Mossy Mound", "need": 3, "time": 2.6, "exp": 56, "where": "Anywhere, the Hearthlands. Look for a green pennant", "chips": ["#7d5638", "#93694a"], "coins": [10, 18], "loot": [["tin_ore", 20, 2, 4], ["elm_log", 20, 2, 4], ["redcap", 16, 2, 4], ["health_potion", 14, 1, 3], ["vigor_tonic", 12, 1, 3], ["worn_idol", 14, 1, 2], ["sapphire", 4, 1, 1], ["jeweled_brooch", 4, 1, 1], ["pearl_drops", 1.8, 1, 1], ["buried_signet", 1.8, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#6fd07a", "dot": "#6fd07a"},
	"old_grave": {"skill": "digging", "node": "Unmarked Grave", "need": 6, "time": 2.8, "exp": 84, "where": "Anywhere, the Hearthlands. Look for a white pennant", "chips": ["#7d5638", "#93694a"], "coins": [19, 36], "loot": [["iron_ore", 20, 2, 4], ["maple_log", 20, 2, 4], ["moonpetal", 16, 2, 4], ["health_potion", 14, 2, 3], ["vigor_tonic", 12, 2, 3], ["worn_idol", 14, 1, 3], ["sapphire", 6, 1, 1], ["emerald", 3, 1, 1], ["jeweled_brooch", 6, 1, 1], ["pearl_drops", 2.4, 1, 1], ["buried_signet", 2.4, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#f4f0ff", "dot": "#f4f0ff"},
	"lost_strongbox": {"skill": "digging", "node": "Lost Strongbox", "need": 9, "time": 3.0, "exp": 116, "where": "Anywhere, the Hearthlands. Look for a gold pennant", "chips": ["#7d5638", "#93694a"], "coins": [39, 84], "loot": [["silver_ore", 20, 2, 4], ["pine_log", 20, 2, 4], ["starroot", 16, 2, 4], ["health_potion", 12, 2, 4], ["vigor_tonic", 12, 2, 4], ["purse_small", 10, 1, 1], ["emerald", 6, 1, 1], ["ruby", 2, 1, 1], ["jeweled_brooch", 9, 1, 1], ["pearl_drops", 3, 1, 1], ["buried_signet", 3, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#ffd23d", "dot": "#ffd23d"},
	"buried_cache": {"skill": "digging", "node": "Buried Cache", "need": 10, "time": 3.0, "exp": 132, "where": "Anywhere in the Sunscar. Look for half-buried urns", "chips": ["#d58f5c", "#e8c88a"], "coins": [180, 420], "loot": [["sunsteel_ore", 20, 2, 4], ["ironpalm_log", 20, 2, 4], ["sunbloom", 16, 2, 4], ["greater_potion", 14, 1, 2], ["greater_tonic", 10, 1, 2], ["cracked_canopic", 12, 1, 1], ["lapis_scarab", 3, 1, 1], ["sunken_signet", 1.2, 1, 1], ["wormglass_studs", 1.2, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#ffe9b0", "dot": "#ffe9b0"},
	"caravan_wreck": {"skill": "digging", "node": "Caravan Wreck", "need": 13, "time": 3.2, "exp": 172, "where": "Anywhere in the Sunscar. Look for a teal pennant", "chips": ["#d58f5c", "#e8c88a"], "coins": [300, 650], "loot": [["turquoise", 20, 2, 4], ["acacia_log", 20, 2, 4], ["ember_aloe", 16, 2, 4], ["greater_potion", 14, 1, 3], ["greater_tonic", 12, 1, 3], ["cracked_canopic", 12, 1, 2], ["purse_moderate", 10, 1, 1], ["ruby", 4, 1, 1], ["lapis_scarab", 4, 1, 1], ["sunken_signet", 1.6, 1, 1], ["wormglass_studs", 1.6, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#4fe0d0", "dot": "#4fe0d0"},
	"priests_cache": {"skill": "digging", "node": "Priest's Cache", "need": 16, "time": 3.4, "exp": 224, "where": "Anywhere in the Sunscar. Look for a violet pennant", "chips": ["#d58f5c", "#e8c88a"], "coins": [500, 1100], "loot": [["obsidian_shard", 20, 2, 4], ["bloodwood_log", 20, 2, 4], ["ghost_orchid", 16, 2, 4], ["greater_potion", 12, 2, 3], ["greater_tonic", 12, 2, 3], ["cracked_canopic", 14, 1, 2], ["purse_big", 5, 1, 1], ["ruby", 6, 1, 1], ["diamond", 2, 1, 1], ["lapis_scarab", 6, 1, 1], ["sunken_signet", 2, 1, 1], ["wormglass_studs", 2, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#b98aff", "dot": "#b98aff"},
	"royal_cache": {"skill": "digging", "node": "Royal Cache", "need": 19, "time": 3.6, "exp": 292, "where": "Anywhere in the Sunscar. Look for a crimson pennant", "chips": ["#d58f5c", "#e8c88a"], "coins": [900, 2000], "loot": [["sunstone", 20, 2, 4], ["petrified_log", 20, 2, 4], ["sun_lotus", 16, 2, 4], ["greater_potion", 10, 2, 4], ["greater_tonic", 10, 2, 4], ["purse_big", 9, 1, 1], ["purse_huge", 0.8, 1, 1], ["diamond", 4, 1, 1], ["dragonstone", 0.8, 1, 1], ["lapis_scarab", 9, 1, 1], ["sunken_signet", 2.5, 1, 1], ["wormglass_studs", 2.5, 1, 1], ["dye_ember", 0.8, 1, 1], ["dye_frost", 0.8, 1, 1], ["dye_midnight", 0.8, 1, 1]], "tint": "#ff5a6a", "dot": "#ff5a6a"},
}

static func _nodes() -> Dictionary:
	var out := {}
	for k in ALL:
		if not ALL[k].has("node"): continue # brewing and cooking happen in the menu
		out[k] = ALL[k].duplicate()
		out[k].skill = k
		out[k].need = 1
	out.digging.coins = DIG_COINS
	out.digging.loot = DIG_LOOT
	out.fishing.merge({"rare": "moon_trout", "cm": [20, 55]})
	out.merge(TIER_2)
	return out

static func allowed(kind: String) -> bool:
	var n: Dictionary = NODES[kind]
	if Game.p.life[n.skill].lv >= n.need: return true
	Sfx.play("deny")
	Game.toast.emit("Needs %s %d" % [ALL[n.skill].name, n.need])
	return false

static func prompt(kind: String, better := false) -> String:
	var n: Dictionary = NODES[kind]
	return "%s: %s%s, level %d" % [ALL[n.skill].verb, "Superior " if better else "", n.node, n.need] if Game.p.life[n.skill].lv >= n.need else "%s (needs %s %d)" % [n.node, ALL[n.skill].name, n.need]

## The next harder node you haven't reached the level for, or the hardest if you've reached them all.
static func next_tier(skill: String, lv := 1) -> Dictionary:
	var best := {}
	for k in TIER_2:
		if TIER_2[k].skill != skill: continue
		best = TIER_2[k]
		if best.need > lv: break
	return best

## How long before a dug spot turns up somewhere else. How many exist is set per map.
const DIG_RESPAWN := [45.0, 90.0]
## Every buried chest has coins plus 2 picks from this list. [item, weight, min, max]
const DIG_COINS := [6, 10]
const DIG_LOOT := [
	["copper_ore", 20, 2, 4], ["oak_log", 20, 2, 4], ["sageleaf", 16, 2, 4], ["health_potion", 14, 1, 2], ["vigor_tonic", 10, 1, 2],
	["worn_idol", 12, 1, 1], ["jeweled_brooch", 3, 1, 1], ["pearl_drops", 1.6, 1, 1], ["buried_signet", 1.4, 1, 1],
	["dye_ember", 0.7, 1, 1], ["dye_frost", 0.7, 1, 1], ["dye_midnight", 0.6, 1, 1],
]

const RECIPES := [
	{"skill": "carpentry", "level": 1, "out": "oak_log_plank", "exp": 10, "mats": {"oak_log": 2}},
	{"skill": "carpentry", "level": 2, "out": "copper_nails", "n": 8, "exp": 12, "mats": {"copper_ore": 1}},
	{"skill": "carpentry", "level": 3, "out": "elm_log_plank", "exp": 16, "mats": {"elm_log": 2}},
	{"skill": "carpentry", "level": 5, "out": "iron_fittings", "exp": 30, "mats": {"iron_ore": 2, "tin_ore": 1}},
	{"skill": "carpentry", "level": 6, "out": "maple_log_plank", "exp": 24, "mats": {"maple_log": 2}},
	{"skill": "carpentry", "level": 9, "out": "pine_log_plank", "exp": 34, "mats": {"pine_log": 2}},
	{"skill": "carpentry", "level": 10, "out": "ironpalm_log_plank", "exp": 40, "mats": {"ironpalm_log": 2}},
	{"skill": "carpentry", "level": 13, "out": "acacia_log_plank", "exp": 54, "mats": {"acacia_log": 2}},
	{"skill": "carpentry", "level": 16, "out": "bloodwood_log_plank", "exp": 72, "mats": {"bloodwood_log": 2}},
	{"skill": "carpentry", "level": 19, "out": "petrified_log_plank", "exp": 94, "mats": {"petrified_log": 2}},
	{"skill": "carpentry", "level": 22, "out": "bamboo_log_plank", "exp": 118, "mats": {"bamboo_log": 2}},
	{"skill": "carpentry", "level": 25, "out": "camphor_log_plank", "exp": 148, "mats": {"camphor_log": 2}},
	{"skill": "carpentry", "level": 28, "out": "spiritwood_log_plank", "exp": 184, "mats": {"spiritwood_log": 2}},
	{"skill": "carpentry", "level": 30, "out": "heavenwood_log_plank", "exp": 204, "mats": {"heavenwood_log": 2}},
	{"skill": "alchemy", "level": 1, "out": "health_potion", "exp": 12, "mats": {"sageleaf": 3}},
	{"skill": "alchemy", "level": 1, "out": "herb_wrap", "exp": 8, "mats": {"fiber": 4, "sageleaf": 1}},
	{"skill": "alchemy", "level": 2, "out": "vigor_tonic", "exp": 18, "mats": {"sageleaf": 3, "slime_gel": 2}},
	{"skill": "alchemy", "level": 3, "out": "swiftfoot", "exp": 28, "mats": {"redcap": 2, "tin_ore": 1}},
	{"skill": "alchemy", "level": 4, "out": "ironhide", "exp": 36, "mats": {"redcap": 2, "copper_ore": 2, "rat_tail": 1}},
	{"skill": "alchemy", "level": 5, "out": "featherstep", "exp": 44, "mats": {"redcap": 3, "fiber": 4}},
	{"skill": "alchemy", "level": 6, "out": "warriors_draught", "exp": 56, "mats": {"moonpetal": 2, "iron_ore": 1, "coyote_fang": 1}},
	{"skill": "alchemy", "level": 7, "out": "keen_eye", "exp": 66, "mats": {"moonpetal": 3, "wolf_pelt": 1}},
	{"skill": "alchemy", "level": 8, "out": "scholars_infusion", "exp": 78, "mats": {"moonpetal": 3, "sageleaf": 3, "goblin_trinket": 1}},
	{"skill": "alchemy", "level": 9, "out": "midas_draught", "exp": 92, "mats": {"starroot": 2, "silver_ore": 2}},
	{"skill": "alchemy", "level": 10, "out": "greater_potion", "exp": 60, "mats": {"sunbloom": 3}},
	{"skill": "alchemy", "level": 11, "out": "greater_tonic", "exp": 76, "mats": {"sunbloom": 3, "cactus_flesh": 2}},
	{"skill": "alchemy", "level": 13, "out": "sunfire_tonic", "exp": 128, "mats": {"ember_aloe": 2, "turquoise": 1, "sunbloom": 1}},
	{"skill": "alchemy", "level": 14, "out": "stoneblood", "exp": 144, "mats": {"ember_aloe": 3, "turquoise": 2}},
	{"skill": "alchemy", "level": 16, "out": "mirage_philter", "exp": 180, "mats": {"ghost_orchid": 2, "obsidian_shard": 1, "vulture_plume": 1}},
	{"skill": "alchemy", "level": 17, "out": "sages_insight", "exp": 204, "mats": {"ghost_orchid": 3, "riddle_stone": 1}},
	{"skill": "alchemy", "level": 19, "out": "pharaohs_fortune", "exp": 256, "mats": {"sun_lotus": 2, "sunstone": 2}},
	{"skill": "alchemy", "level": 22, "out": "spirit_potion", "exp": 190, "mats": {"lingzhi": 3}},
	{"skill": "alchemy", "level": 23, "out": "spirit_tonic", "exp": 214, "mats": {"lingzhi": 3, "raw_jade": 1}},
	{"skill": "alchemy", "level": 25, "out": "tiger_balm", "exp": 320, "mats": {"spirit_ginseng": 2, "cinnabar": 1, "lingzhi": 1}},
	{"skill": "alchemy", "level": 26, "out": "black_turtle_soup", "exp": 350, "mats": {"spirit_ginseng": 2, "raw_jade": 2, "serpent_scale": 1}},
	{"skill": "alchemy", "level": 27, "out": "crane_tea", "exp": 380, "mats": {"spirit_ginseng": 1, "snow_lotus": 1, "spirit_plume": 1}},
	{"skill": "alchemy", "level": 28, "out": "nine_suns_elixir", "exp": 440, "mats": {"snow_lotus": 2, "moonsilver_ore": 2}},
	{"skill": "alchemy", "level": 30, "out": "peach_wine", "exp": 500, "mats": {"immortal_peach": 2, "dragonvein_ore": 1}},
	{"skill": "cooking", "level": 1, "out": "grilled_trout", "exp": 16, "mats": {"lake_trout": 1, "oak_log": 1}},
	{"skill": "cooking", "level": 3, "out": "trout_skewers", "exp": 26, "mats": {"lake_trout": 2, "elm_log": 1}},
	{"skill": "cooking", "level": 4, "out": "buttered_perch", "exp": 34, "mats": {"banded_perch": 1, "elm_log": 1}},
	{"skill": "cooking", "level": 6, "out": "maple_trout", "exp": 46, "mats": {"lake_trout": 2, "maple_log": 1}},
	{"skill": "cooking", "level": 7, "out": "stuffed_pike", "exp": 60, "mats": {"needle_pike": 1, "redcap": 1, "maple_log": 1}},
	{"skill": "cooking", "level": 8, "out": "anglers_stew", "exp": 70, "mats": {"lake_trout": 2, "banded_perch": 1, "sageleaf": 2, "maple_log": 1}},
	{"skill": "cooking", "level": 9, "out": "sturgeon_steaks", "exp": 84, "mats": {"old_sturgeon": 1, "pine_log": 1}},
	{"skill": "cooking", "level": 10, "out": "roast_carp", "exp": 92, "mats": {"gilded_carp": 1, "ironpalm_log": 1}},
	{"skill": "cooking", "level": 12, "out": "kings_feast", "exp": 124, "mats": {"gilded_carp": 2, "cactus_flesh": 2, "ironpalm_log": 1}},
	{"skill": "cooking", "level": 13, "out": "sandfin_tagine", "exp": 144, "mats": {"sandfin": 1, "ember_aloe": 1, "acacia_log": 1}},
	{"skill": "cooking", "level": 16, "out": "smoked_eel", "exp": 196, "mats": {"mirage_eel": 1, "bloodwood_log": 1}},
	{"skill": "cooking", "level": 19, "out": "pharaohs_banquet", "exp": 272, "mats": {"pharaoh_koi": 1, "sun_lotus": 1, "petrified_log": 1}},
	{"skill": "cooking", "level": 22, "out": "jadefin_congee", "exp": 340, "mats": {"jadefin": 1, "lingzhi": 1, "bamboo_log": 1}},
	{"skill": "cooking", "level": 25, "out": "lantern_hotpot", "exp": 430, "mats": {"lanternfish": 1, "spirit_ginseng": 1, "camphor_log": 1}},
	{"skill": "cooking", "level": 28, "out": "longevity_noodles", "exp": 540, "mats": {"little_dragonfish": 1, "snow_lotus": 1, "spiritwood_log": 1}},
	{"skill": "cooking", "level": 30, "out": "immortal_banquet", "exp": 610, "mats": {"moon_koi": 1, "immortal_peach": 1, "heavenwood_log": 1}},
]

## The fish in a recipe, or "" if there isn't one.
static func fish_in(r: Dictionary) -> String:
	for id in r.mats: if RARE_FISH.has(id): return id
	return ""
static var _rares := {}
static var RARE_FISH: Dictionary: ## ordinary fish -> its rare cousin. Worked out when first asked for, because the item list needs this file too
	get:
		if not _rares: _rares = _rare_fish()
		return _rares
static func _rare_fish() -> Dictionary:
	var out := {}
	for id in Items.BASE: if Items.BASE[id].has("rare_of"): out[Items.BASE[id].rare_of] = id
	return out
const RARE_CATCH := 0.06

## Everything with this skill, easiest first.
static func tiers(skill: String) -> Array:
	var out := NODES.keys().filter(func(k): return NODES[k].skill == skill)
	out.sort_custom(func(a, b): return NODES[a].need < NODES[b].need)
	return out

## Chance that a trap in a dungeon or on a course misses you.
static func dodge(lv: int) -> float: return minf(0.5, lv * 0.02)
## What a course's treasures are worth to you, and the chance of something extra in each.
static func haul(lv: int) -> float: return 1.0 + (lv - 1) * 0.06
static func extra(lv: int) -> float: return minf(0.8, 0.1 + (lv - 1) * 0.03)

static func need(lv: int) -> int: return roundi(40.0 * pow(lv, 1.5))
# What a level does for you at a node that needs level `n`. Everything gets a little better, and what you've outgrown gets better still.
# The caps keep a master busy rather than rich.
static func speed(lv: int, n := 1) -> float: return minf(3.0, 1.0 + (lv - 1) * 0.03 + maxi(0, lv - n) * 0.03)
## Chance of a second one, or of an extra item in a dug-up chest.
static func double(lv: int, n := 1) -> float: return minf(0.5, (lv - 1) * 0.015 + maxi(0, lv - n) * 0.01)
## And, once it's doubled, of a third.
static func triple(lv: int, n := 1) -> float: return minf(0.3, maxi(0, lv - n) * 0.015)
## Chance that one of them is Superior, or Perfect.
static func superior(lv: int, n := 1) -> float: return minf(0.15, 0.02 + (lv - 1) * 0.002 + maxi(0, lv - n) * 0.003)
static func perfect(lv: int, n := 1) -> float: return minf(0.03, 0.002 + (lv - 1) * 0.0004 + maxi(0, lv - n) * 0.0006)
## Chance that what grows back is a Superior node, worth three of the ordinary kind.
static func rich(lv: int) -> float: return minf(0.08, 0.04 + lv * 0.0015)
const RICH := 3
static func harvest(lv: int, n := 1, more := 0.0) -> int: return 1 if randf() >= double(lv, n) + more else (3 if randf() < triple(lv, n) else 2)
## How good one find is: 0 ordinary, 1 Superior, 2 Perfect.
static func grade(lv: int, n := 1, lucky := 1.0) -> int: return 2 if randf() < perfect(lv, n) * lucky else (1 if randf() < superior(lv, n) * lucky else 0)

# ---------- What wakes up ----------
## Now and then the thing you were working on gets up. See Monsters.RISEN for what it turns into.
const WAKES := 1.0 / 70.0
static var wakes := WAKES
const SHORT := {"fieldstone": "Fieldstone", "lumberjacking": "Oak", "mining": "Copper", "fishing": "Trout", "foraging": "Sageleaf", "digging": "Buried", "mossy_mound": "Mossy", "old_grave": "Graveyard", "lost_strongbox": "Strongbox", "buried_cache": "Sunken", "caravan_wreck": "Caravan", "priests_cache": "Priest's", "royal_cache": "Royal", "bamboo": "Bamboo", "camphor": "Camphor", "ancestor_urn": "Ancestral", "talisman_chest": "Warded", "emperors_cache": "Imperial", "dragon_hoard": "Hoarded", "immortal_peach": "Peach", "moon_koi": "Koi", "ginseng": "Ginseng", "dragonfish": "Dragonfish", "petrified": "Petrified", "sturgeon": "Sturgeon", "pike": "Pike", "perch": "Perch", "acacia": "Acacia"}
static func short(kind: String) -> String: return SHORT.get(kind, NODES[kind].node.trim_suffix(" Vein").trim_suffix(" Geode").trim_suffix(" Spire"))
## The color of its stuff.
static func ink(kind: String) -> Color:
	var n: Dictionary = NODES[kind]
	return Color(n.get("tint", n.leaves[0] if n.has("leaves") else {"mining": "#e08a4c", "fishing": "#7fb2c9", "foraging": "#7fd08a", "digging": "#d2483f", "redcap": "#e2453f", "sunbloom": "#ffb64a", "sunsteel": "#ffcf6a"}.get(kind, n.get("dot", n.chips[-1]))))
