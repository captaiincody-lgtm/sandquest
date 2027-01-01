class_name Outfits
## Armor in matching sets of five, and who can wear it. Every item in here is added to Items.ALL.
## Light is for magicians and thieves, medium for rangers and pirates, heavy for fighters. Armor with no type (most monster rares,
## and everything worn on the back, face, ears, neck and fingers) fits anybody.
const TYPES := {"light": "Light armor", "medium": "Medium armor", "heavy": "Heavy armor"}
const WEARS := {"fighter": "heavy", "ranger": "medium", "thief": "light", "magician": "light", "pirate": "medium"}
const SLOTS := ["head", "chest", "legs", "feet", "gloves"]
static func type_of(who: Dictionary) -> String: return WEARS[who.cls]

## "def", "hp" and "atk" are what all five pieces add up to. "look" is whose worn art it borrows, recolored with "hue": see
## actors/dye.gdshaderinc. Give a piece its own folder in assets/sprites/player/worn/ and it uses that instead.
## "from" is the dungeon whose chest holds it, and "sold" the smith who stocks it. "bonus" is {pieces worn: stats}.
const SETS := {
	"homespun": {"type": "light", "name": "Homespun", "level": 1, "rarity": "common", "def": 7, "hp": 16, "atk": 0, "value": 410, "sold": true, "look": "leather", "hue": 4,
		"names": ["Hood", "Robe", "Trousers", "Slippers", "Wraps"]},
	"militia": {"type": "heavy", "name": "Militia", "level": 1, "rarity": "common", "def": 15, "hp": 36, "atk": 0, "value": 410, "sold": true, "look": "iron", "hue": 5,
		"names": ["Kettle Hat", "Hauberk", "Leggings", "Boots", "Mitts"]},
	"spellwoven": {"type": "light", "name": "Spellwoven", "level": 4, "rarity": "uncommon", "def": 15, "hp": 42, "atk": 5, "value": 3850, "sold": true, "look": "leather", "hue": 6,
		"names": ["Hood", "Robe", "Skirts", "Slippers", "Gloves"]},
	"studded": {"type": "medium", "name": "Studded", "level": 4, "rarity": "uncommon", "def": 21, "hp": 56, "atk": 4, "value": 3850, "sold": true, "look": "leather", "hue": 7,
		"names": ["Cap", "Jerkin", "Chaps", "Boots", "Gloves"]},
	"sunsilk": {"type": "light", "name": "Sunsilk", "level": 10, "rarity": "rare", "def": 34, "hp": 140, "atk": 14, "value": 103000, "sold": "zahra", "look": "sunsteel", "hue": 8,
		"names": ["Veil", "Robe", "Trousers", "Sandals", "Gloves"]},
	"dunehide": {"type": "medium", "name": "Dunehide", "level": 10, "rarity": "rare", "def": 47, "hp": 180, "atk": 11, "value": 103000, "sold": "zahra", "look": "leather", "hue": 9,
		"names": ["Hat", "Jerkin", "Chaps", "Boots", "Gloves"]},
	# Grubtooth Warren
	"ironjaw": {"type": "heavy", "name": "Ironjaw", "level": 5, "rarity": "epic", "def": 72, "hp": 260, "atk": 14, "value": 60000, "from": "warren", "look": "iron", "hue": 10,
		"names": ["Helm", "Plate", "Greaves", "Stompers", "Gauntlets"], "bonus": {3: {"defPct": 8}, 5: {"hpPct": 10, "lifesteal": 2}},
		"says": ["The teeth are decorative. Most of them.", "Forged from doors, pots and one bell.", "They clank. That is the point.", "Made for kicking things that are already down.", "For shaking hands firmly."]},
	"sneakthief": {"type": "medium", "name": "Cutpurse's", "level": 5, "rarity": "epic", "def": 54, "hp": 210, "atk": 18, "value": 60000, "from": "warren", "look": "leather", "hue": 11,
		"names": ["Cowl", "Jacket", "Breeches", "Boots", "Gloves"], "bonus": {3: {"crit": 5}, 5: {"atkPct": 8, "speed": 5}},
		"says": ["It smells of somebody else's supper.", "Eleven pockets. Nine are full.", "Patched with the trousers of other people.", "Left and right are more of a suggestion.", "Light fingers included."]},
	"hexweaver": {"type": "light", "name": "Hexweaver", "level": 5, "rarity": "epic", "def": 40, "hp": 160, "atk": 22, "value": 60000, "from": "warren", "look": "leather", "hue": 12,
		"names": ["Hood", "Robe", "Skirts", "Slippers", "Gloves"], "bonus": {3: {"resRegen": 3}, 5: {"atkPct": 9, "resPct": 15}},
		"says": ["The whispering stops if you hum.", "Stitched with hair. Do not ask.", "The mushrooms in the hem are alive, and friendly.", "They always know the quiet way home.", "Every finger is cursed, but only slightly."]},
	# Pyramid of the Sunken King
	"sunguard": {"type": "heavy", "name": "Sun Guard", "level": 12, "rarity": "legendary", "def": 130, "hp": 640, "atk": 40, "value": 450000, "from": "tomb", "look": "sunsteel", "hue": 13,
		"names": ["Helm", "Breastplate", "Greaves", "Sabatons", "Gauntlets"], "bonus": {3: {"defPct": 10}, 5: {"hpPct": 14, "atkPct": 6}},
		"says": ["He stood guard for three thousand years and sat down once.", "Polished by the sand it was buried in.", "Kneeling is not one of their strengths.", "Still warm from noon, whenever that was.", "They have never once let go of anything."]},
	"dunestalker": {"type": "medium", "name": "Dune Stalker", "level": 12, "rarity": "legendary", "def": 96, "hp": 500, "atk": 52, "value": 450000, "from": "tomb", "look": "sunsteel", "hue": 14,
		"names": ["Mask", "Coat", "Leggings", "Striders", "Grips"], "bonus": {3: {"crit": 7, "critDmg": 12}, 5: {"atkPct": 10, "speed": 6}},
		"says": ["The jackal saw you first.", "The color of shade.", "The sand closes up behind you.", "No footprints. Not one.", "Wrapped so nothing glints."]},
	"highpriest": {"type": "light", "name": "High Priest's", "level": 12, "rarity": "legendary", "def": 72, "hp": 390, "atk": 64, "value": 450000, "from": "tomb", "look": "sunsteel", "hue": 15,
		"names": ["Headdress", "Vestments", "Kilt", "Sandals", "Bracers"], "bonus": {3: {"resRegen": 6}, 5: {"atkPct": 11, "resPct": 20}},
		"says": ["It has outlived four religions.", "Linen, gold thread, and a great deal of confidence.", "Ceremonial. The ceremony was mostly fire.", "He floated, so they never wore out.", "The inscription says to keep your hands raised."]},
}
const SHARE := {"head": 0.22, "chest": 0.36, "legs": 0.26, "feet": 0.07, "gloves": 0.09}
## What each look calls its five pieces.
const WORN := {"leather": ["leather_cap", "leather_vest", "leather_breeches", "leather_boots", "leather_gloves"], "iron": ["iron_helm", "iron_cuirass", "iron_greaves", "iron_sabatons", "iron_gauntlets"],
	"sunsteel": ["sunsteel_helm", "sunsteel_cuirass", "sunsteel_greaves", "sunsteel_sabatons", "sunsteel_gauntlets"]}
## Which slots carry the attack in each type of armor.
const EDGE := {"light": {"head": 0.35, "chest": 0.45, "gloves": 0.2}, "medium": {"chest": 0.3, "legs": 0.2, "gloves": 0.5}, "heavy": {"chest": 0.3, "gloves": 0.7}}

static func id_of(set_id: String, slot: String) -> String: return set_id + "_" + slot
static func items() -> Dictionary:
	var out := {}
	for k: String in SETS:
		var q: Dictionary = SETS[k]
		for i in SLOTS.size():
			var slot: String = SLOTS[i]
			var s := {"def": maxi(1, roundi(q.def * SHARE[slot]))}
			var hp := roundi(q.hp * SHARE[slot])
			if hp: s.hp = hp
			var atk := roundi(q.atk * EDGE[q.type].get(slot, 0.0))
			if atk: s.atk = atk
			var tier: float = 1.0 + q.level / 4.0
			match [q.type, slot]:
				["light", "chest"]: s.res = roundi(10 * tier)
				["light", "head"]: s.resRegen = snappedf(0.5 * tier, 0.5)
				["light", "feet"]: s.speed = roundi(1.5 + tier)
				["medium", "feet"]: s.speed = roundi(1.5 + tier)
				["medium", "gloves"]: s.atkSpeed = roundi(1.5 + tier)
				["medium", "head"]: s.crit = roundi(1.0 + tier)
				["heavy", "feet"]: s.speed = roundi(1.0 + tier * 0.5)
			var d := {"name": q.name + " " + q.names[i], "tab": "equipment", "slot": slot, "stats": s, "value": roundi(q.value * [0.19, 0.29, 0.22, 0.15, 0.15][i] / 10.0) * 10, "rarity": q.rarity, "armor": q.type, "set": k,
				"look": WORN[q.look][i], "hue": q.hue}
			if q.level > 1: d.level = q.level
			if q.has("sold"): d.shop = q.sold
			if q.has("says"): d.desc = q.says[i]
			out[id_of(k, slot)] = d
	return out

## How many pieces of each set someone is wearing.
static func worn(p: Dictionary) -> Dictionary:
	var n := {}
	for slot in SLOTS:
		var it: Variant = p.equip.get(slot)
		if it and Items.ALL[it.id].has("set"): n[Items.ALL[it.id].set] = n.get(Items.ALL[it.id].set, 0) + 1
	return n
## The stats from sets worn together.
static func bonus(p: Dictionary) -> Dictionary:
	var s := {}
	var n := worn(p)
	for k in n:
		for at in SETS[k].get("bonus", {}): if n[k] >= at:
			for stat in SETS[k].bonus[at]: s[stat] = s.get(stat, 0.0) + SETS[k].bonus[at][stat]
	return s
## "3 pieces: +8% Defense", one line for each step.
static func bonus_lines(set_id: String) -> Array:
	var b: Dictionary = SETS[set_id].get("bonus", {})
	return b.keys().map(func(at): return [at, "%d pieces: %s" % [at, Stats.summary(b[at])]])

## The same piece in the type you can wear, for characters from before armor had types.
const TWINS := {
	"leather": {"light": "homespun", "heavy": "militia"}, "iron": {"light": "spellwoven", "medium": "studded"}, "sunsteel": {"light": "sunsilk", "medium": "dunehide"},
}
static func refit(d: Dictionary) -> void:
	var want: String = WEARS[d.cls]
	for look in TWINS:
		if not TWINS[look].has(want): continue
		for i in SLOTS.size():
			var it: Variant = d.equip.get(SLOTS[i])
			if it and it.id == WORN[look][i]: it.id = id_of(TWINS[look][want], SLOTS[i])
