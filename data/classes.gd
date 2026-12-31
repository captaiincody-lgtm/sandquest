class_name Classes
## Classes, their weapons and their skills. Icons come from assets/icons/<id>.png.
## What an active skill does lives in actors/skills.gd.

const RESOURCES := {
	"MP": {"name": "MP", "color": "#4f8dff"},
	"SP": {"name": "SP", "color": "#58c65a"},
	"FP": {"name": "FP", "color": "#ff9a3d"},
}

## "sheet" borrows another weapon's attack animation, and "hands": 2 leaves no room for an off hand. time and hit are seconds, mult scales Attack. "heavy" overrides the light values.
const WEAPONS := {
	"sword": {"label": "Sword", "kind": "melee", "range": 2.5, "arc": 130, "time": 0.4, "hit": 0.16, "mult": 1, "knock": 3, "heavy": {"time": 0.8, "hit": 0.42, "mult": 2.4, "range": 2.9, "arc": 170, "knock": 8}},
	"greatsword": {"label": "Greatsword", "sheet": "sword", "hands": 2, "kind": "melee", "range": 3.0, "arc": 150, "time": 0.62, "hit": 0.27, "mult": 1.62, "knock": 4.5, "heavy": {"time": 1.1, "hit": 0.6, "mult": 3.6, "range": 3.5, "arc": 200, "knock": 11}},
	"daggers": {"label": "Daggers", "kind": "melee", "range": 2.1, "arc": 120, "time": 0.27, "hit": 0.1, "mult": 0.68, "knock": 1.5, "heavy": {"time": 0.55, "hit": 0.26, "mult": 1.9, "range": 2.4, "arc": 140, "knock": 4}},
	"gloves": {"label": "Gloves", "kind": "melee", "range": 2, "arc": 110, "time": 0.29, "hit": 0.11, "mult": 0.74, "knock": 2.5, "heavy": {"time": 0.65, "hit": 0.34, "mult": 2.2, "range": 2.3, "arc": 110, "knock": 11}},
	"bow": {"label": "Bow", "kind": "ranged", "range": 20, "time": 0.48, "hit": 0.26, "mult": 0.95, "knock": 2, "proj": "arrow", "speed": 30, "heavy": {"time": 0.95, "hit": 0.62, "mult": 2.3, "knock": 6, "pierce": 3, "speed": 40}},
	"crossbow": {"label": "Crossbow", "sheet": "bow", "kind": "ranged", "range": 16, "time": 0.72, "hit": 0.24, "mult": 1.5, "knock": 5, "proj": "arrow", "speed": 42, "pierce": 1, "heavy": {"time": 1.15, "hit": 0.5, "mult": 0.95, "knock": 6, "count": 3, "spread": 9, "speed": 38, "range": 13}},
	"knives": {"label": "Throwing knives", "sheet": "daggers", "kind": "ranged", "range": 11, "time": 0.3, "hit": 0.12, "mult": 0.58, "knock": 1, "proj": "knife", "speed": 30, "heavy": {"time": 0.62, "hit": 0.28, "mult": 0.55, "knock": 3, "count": 5, "spread": 11}},
	"staff": {"label": "Staff", "kind": "ranged", "range": 15, "time": 0.55, "hit": 0.28, "mult": 1.1, "knock": 2, "proj": "bolt", "speed": 19, "heavy": {"time": 1, "hit": 0.6, "mult": 2, "knock": 6, "splash": 2.6, "scale": 1.8}},
	"wand": {"label": "Wand", "kind": "ranged", "range": 14, "time": 0.32, "hit": 0.14, "mult": 0.66, "knock": 1, "proj": "spark", "speed": 24, "heavy": {"time": 0.7, "hit": 0.35, "mult": 0.75, "knock": 3, "count": 3, "spread": 14}},
	"pistol": {"label": "Pistol", "kind": "ranged", "range": 17, "time": 0.52, "hit": 0.16, "mult": 1.1, "knock": 3, "proj": "bullet", "speed": 48, "heavy": {"time": 0.95, "hit": 0.4, "mult": 0.62, "knock": 7, "count": 5, "spread": 7, "range": 12}},
}

const ALL := {
	"fighter": {"name": "Fighter", "resource": "SP", "color": "#d2483f", "weaponText": "Sword and shield, or a greatsword", "blurb": "Sturdy front-liner. Wide swings, strong defense.", "base": {"hp": 130, "res": 60, "atk": 9, "def": 8, "crit": 5, "critDmg": 50, "resRegen": 4, "hpRegen": 0.6}, "grow": {"hp": 16, "res": 3, "atk": 2, "def": 1.6}, "weapons": ["sword", "greatsword"], "start": {"spare": "training_greatsword", "equip": {"main": "training_sword", "off": "wooden_shield"}, "bag": []}, "skills": ["shield_bash", "whirlwind", "sword_mastery", "iron_skin", "second_wind", "leap"]},
	"ranger": {"name": "Ranger", "resource": "FP", "color": "#5b9c46", "weaponText": "Bow or crossbow", "blurb": "Long reach and steady crits. Keep your distance.", "base": {"hp": 95, "res": 80, "atk": 10, "def": 4, "crit": 12, "critDmg": 60, "resRegen": 5, "hpRegen": 0.4}, "grow": {"hp": 11, "res": 4, "atk": 2.2, "def": 1}, "weapons": ["bow", "crossbow"], "start": {"spare": "hunting_crossbow", "equip": {"main": "hunting_bow", "off": "leather_quiver"}, "bag": []}, "skills": ["piercing_shot", "arrow_rain", "eagle_eye", "long_draw", "fleet_foot", "cartwheel"]},
	"thief": {"name": "Thief", "resource": "SP", "color": "#7d55a8", "weaponText": "Two daggers, or throwing knives", "blurb": "Blinding attack speed. Best from behind.", "base": {"hp": 90, "res": 70, "atk": 9, "def": 4, "crit": 15, "critDmg": 70, "resRegen": 6, "hpRegen": 0.4, "speed": 6}, "grow": {"hp": 11, "res": 3, "atk": 2.1, "def": 1}, "weapons": ["daggers", "knives"], "start": {"spare": "throwing_knives", "equip": {"main": "rusty_dagger", "off": "rusty_dagger"}, "bag": []}, "skills": ["shadowstep", "fan_of_knives", "backstab", "nimble", "keen_edge", "flash_step"]},
	"magician": {"name": "Magician", "resource": "MP", "color": "#4468c9", "weaponText": "Staff or wand", "blurb": "Big blasts, thin robes. Starts with both.", "base": {"hp": 80, "res": 120, "atk": 11, "def": 2, "crit": 6, "critDmg": 50, "resRegen": 6, "hpRegen": 0.3}, "grow": {"hp": 9, "res": 8, "atk": 2.6, "def": 0.7}, "weapons": ["staff", "wand"], "start": {"equip": {"main": "gnarled_staff", "off": "worn_tome"}, "spare": "willow_wand", "bag": []}, "skills": ["fireball", "frost_nova", "spell_power", "arcane_mind", "mana_flow", "blink"]},
	"pirate": {"name": "Pirate", "resource": "FP", "color": "#c78a2c", "weaponText": "Fists and pistol", "blurb": "Light attacks punch, heavy attacks fire the pistol in the other hand.", "base": {"hp": 110, "res": 80, "atk": 10, "def": 5, "crit": 8, "critDmg": 60, "resRegen": 5, "hpRegen": 0.5}, "grow": {"hp": 13, "res": 4, "atk": 2.2, "def": 1.2}, "weapons": ["gloves", "pistol"], "start": {"equip": {"main": "brawler_wraps", "off": "flintlock", "neck": "lucky_compass"}, "bag": []}, "skills": ["cannonball", "anchor_slam", "swashbuckler", "sea_legs", "plunder", "recoil"]},
}

## Passive mods are per rank. Active power is [rank 1 multiplier, extra per rank].
const SKILLS := {
	"shield_bash": {"element": "earth", "name": "Shield Bash", "type": "active", "max": 5, "cost": 18, "cd": 3.3, "power": [1.6, 0.25], "desc": "Slam forward, hitting everything ahead and stunning it for 1.5s."},
	"whirlwind": {"element": "air", "name": "Whirlwind", "type": "active", "max": 5, "cost": 30, "cd": 5.3, "power": [0.7, 0.12], "desc": "Spin in place, striking all enemies around you 4 times."},
	"sword_mastery": {"name": "Sword Mastery", "type": "passive", "max": 5, "mods": {"atkPct": 5}, "desc": "Your sword work hits harder."},
	"iron_skin": {"name": "Iron Skin", "type": "passive", "max": 5, "mods": {"defPct": 8, "hp": 10}, "desc": "Shrug off more of every hit."},
	"second_wind": {"name": "Second Wind", "type": "passive", "max": 5, "mods": {"hpRegen": 0.8}, "desc": "Recover health constantly."},
	"piercing_shot": {"element": "air", "name": "Piercing Shot", "type": "active", "max": 5, "cost": 21, "cd": 2.7, "power": [2.2, 0.35], "desc": "Loose an arrow that passes through every enemy in line."},
	"arrow_rain": {"element": "lightning", "name": "Arrow Rain", "type": "active", "max": 5, "cost": 36, "cd": 6.7, "power": [0.6, 0.1], "desc": "Arrows pour down on the target area for 6 waves."},
	"eagle_eye": {"name": "Eagle Eye", "type": "passive", "max": 5, "mods": {"crit": 3}, "desc": "Find the weak points."},
	"long_draw": {"name": "Long Draw", "type": "passive", "max": 5, "mods": {"range": 5, "heavy": 6}, "desc": "More reach, and heavier heavy shots."},
	"fleet_foot": {"name": "Fleet Foot", "type": "passive", "max": 5, "mods": {"speed": 3}, "desc": "Move faster."},
	"shadowstep": {"element": "dark", "name": "Shadowstep", "type": "active", "max": 5, "cost": 21, "cd": 3.3, "power": [2, 0.3], "desc": "Vanish and reappear behind your target with a stab."},
	"fan_of_knives": {"element": "poison", "name": "Fan of Knives", "type": "active", "max": 5, "cost": 26, "cd": 4, "power": [0.9, 0.15], "desc": "Throw 12 knives in every direction."},
	"backstab": {"name": "Backstab", "type": "passive", "max": 5, "mods": {"backstab": 12}, "desc": "Hits from behind deal extra damage."},
	"nimble": {"name": "Nimble", "type": "passive", "max": 5, "mods": {"rollCd": 10, "speed": 1.5}, "desc": "Dodge again sooner."},
	"keen_edge": {"name": "Keen Edge", "type": "passive", "max": 5, "mods": {"critDmg": 10}, "desc": "Crits cut deeper."},
	"fireball": {"element": "fire", "name": "Fireball", "type": "active", "max": 5, "cost": 30, "cd": 2.3, "power": [2.4, 0.4], "desc": "Hurl a fireball that explodes on impact."},
	"frost_nova": {"element": "ice", "name": "Frost Nova", "type": "active", "max": 5, "cost": 36, "cd": 5.3, "power": [1.5, 0.25], "desc": "Freeze the ground around you, slowing enemies for 4s."},
	"spell_power": {"name": "Spell Power", "type": "passive", "max": 5, "mods": {"atkPct": 6}, "desc": "All your magic hits harder."},
	"arcane_mind": {"name": "Arcane Mind", "type": "passive", "max": 5, "mods": {"resPct": 8}, "desc": "A deeper mana pool."},
	"mana_flow": {"name": "Mana Flow", "type": "passive", "max": 5, "mods": {"resRegen": 1.2}, "desc": "Mana returns faster."},
	"cannonball": {"element": "fire", "name": "Cannonball", "type": "active", "max": 5, "cost": 30, "cd": 4, "power": [2.3, 0.4], "desc": "Lob a cannonball that blasts enemies away."},
	"anchor_slam": {"element": "water", "name": "Anchor Slam", "type": "active", "max": 5, "cost": 30, "cd": 4.7, "power": [1.8, 0.3], "desc": "Bring down an anchor, stunning everything nearby for 1.2s."},
	"swashbuckler": {"name": "Swashbuckler", "type": "passive", "max": 5, "mods": {"atkSpeed": 4}, "desc": "Attack faster with fists or pistol."},
	"sea_legs": {"name": "Sea Legs", "type": "passive", "max": 5, "mods": {"hpPct": 5}, "desc": "More health."},
	"plunder": {"name": "Plunder", "type": "passive", "max": 5, "mods": {"coin": 6}, "desc": "Find more coin in every pocket."},
	# Utility: movement, one point each. What they do is in actors/utility.gd.
	"leap": {"name": "Leap", "type": "utility", "max": 1, "cost": 0, "cd": 0, "key": "Hold Space, then release", "effect": "Jump 2.5x height, forward surge", "desc": "Hold Space to coil for a third of a second, then let go for a jump 2.5 times as high. You surge forward while you're in the air."},
	"cartwheel": {"name": "Cartwheel", "type": "utility", "max": 1, "cost": 0, "cd": 0, "key": "Space in the air", "effect": "Double jump, +20% speed for 3s", "desc": "Press Space again in the air to cartwheel into a second jump. You move 20% faster for 3 seconds afterward."},
	"flash_step": {"name": "Flash Step", "type": "utility", "max": 1, "cost": 0, "cd": 0, "key": "Space in the air", "effect": "Double jump, long forward launch", "desc": "Kick off the air itself with a flash of light. It rises like a second jump and throws you farther than a cartwheel."},
	"blink": {"name": "Blink", "type": "utility", "max": 1, "cost": 0, "cd": 3.5, "key": "Its number key, or Space in the air", "effect": "8 m forward or 5 m up", "desc": "Teleport 8 meters the way you're moving, through walls if there's room on the far side. Press Space in the air without moving to blink 5 meters straight up."},
	"recoil": {"name": "Recoil", "type": "utility", "max": 1, "cost": 0, "cd": 0, "key": "Space in the air", "effect": "Double jump, long landing roll", "desc": "Fire a cannon at your own feet for a second jump. You always land in a quick, long roll."},
}

const TYPES := {"active": "Active", "passive": "Passive", "utility": "Utility"}

## Skills that can sit on a number key.
static func bindable(id: String) -> bool: return SKILLS[id].type == "active" or id == "blink"

## True if this weapon needs both hands.
static func two_handed(item: String) -> bool: return item != "" and WEAPONS.get(Items.ALL[item].get("weapon", ""), {}).get("hands", 1) == 2

static func skill_power(id: String, rank: int) -> float:
	return SKILLS[id].power[0] + SKILLS[id].power[1] * (maxi(1, rank) - 1)
