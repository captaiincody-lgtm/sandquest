class_name Outfits
## Armor in matching sets of five, and who can wear it. Every item in here is added to Items.ALL.
## Light is for magicians and thieves, medium for rangers and pirates, heavy for fighters. Monster rares come in all three: see RARES.
## What goes on the back, face, ears, neck and fingers fits anybody.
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
	# The Jadewood
	"jadesilk": {"type": "light", "name": "Jadesilk", "level": 20, "rarity": "rare", "def": 84, "hp": 480, "atk": 62, "value": 620000, "sold": "meilin", "look": "sunsteel", "hue": 19,
		"names": ["Hairband", "Robe", "Trousers", "Slippers", "Sleeves"]},
	"mistwalker": {"type": "medium", "name": "Mistwalker", "level": 20, "rarity": "rare", "def": 112, "hp": 620, "atk": 50, "value": 620000, "sold": "meilin", "look": "leather", "hue": 20,
		"names": ["Bamboo Hat", "Jacket", "Leggings", "Boots", "Wraps"]},
	"redlamellar": {"type": "heavy", "name": "Red Lamellar", "level": 20, "rarity": "rare", "def": 150, "hp": 780, "atk": 38, "value": 620000, "sold": "meilin", "look": "iron", "hue": 21,
		"names": ["Helm", "Cuirass", "Tassets", "Boots", "Gauntlets"]},
	# The Hollow Jianmu
	"ninescale": {"type": "heavy", "name": "Ninescale", "level": 24, "rarity": "legendary", "def": 215, "hp": 1250, "atk": 74, "value": 2200000, "from": "jianmu", "look": "sunsteel", "hue": 22,
		"names": ["Helm", "Scale", "Tassets", "Treads", "Claws"], "bonus": {3: {"defPct": 12}, 5: {"hpPct": 16, "atkPct": 8}},
		"says": ["Nine pairs of eyes went into this. None were consulted.", "It was shed, polished, and never once apologized for.", "They bend the way a river bends.", "Quiet on stone. Silent in water.", "They close by themselves. Mind your sleeves."]},
	"serpentstalker": {"type": "medium", "name": "Serpent Stalker", "level": 24, "rarity": "legendary", "def": 160, "hp": 1000, "atk": 96, "value": 2200000, "from": "jianmu", "look": "leather", "hue": 23,
		"names": ["Hood", "Coat", "Leggings", "Striders", "Grips"], "bonus": {3: {"crit": 9, "critDmg": 16}, 5: {"atkPct": 12, "speed": 7}},
		"says": ["Tastes the air for you.", "Scaled on the outside, smug on the inside.", "For hanging from ceilings, mostly.", "You arrive before your footsteps do.", "Everything you hold stays held."]},
	"immortal": {"type": "light", "name": "Immortal's", "level": 24, "rarity": "legendary", "def": 120, "hp": 780, "atk": 118, "value": 2200000, "from": "jianmu", "look": "sunsteel", "hue": 24,
		"names": ["Hairpin", "Robe", "Sash", "Cloud Shoes", "Sleeves"], "bonus": {3: {"resRegen": 10}, 5: {"atkPct": 13, "resPct": 24}},
		"says": ["He left it here when he went up. He said he'd be back.", "No seams. People have looked.", "It ties itself, if you're patient. He was.", "They don't touch the floor. Neither do you, quite.", "Long enough to hide a peach in. There is a peach in it."]},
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

# ---------- Monster rares ----------
## Rare armor from monsters. Each is listed in data/items.gd as its "own" type, and the other two are made from it here, with
## the same look, the same odds and these names. You only ever find yours.
const RARES := {
	"slime_king_crown": {"own": "light", "medium": "Slime King's Cap", "heavy": "Slime King's Helm"},
	"direclaw_gauntlets": {"own": "heavy", "light": "Direclaw Wraps", "medium": "Direclaw Gloves"},
	"howling_helm": {"own": "heavy", "light": "Howling Hood", "medium": "Howling Cowl"},
	"bearhide_cuirass": {"own": "heavy", "light": "Bearhide Robe", "medium": "Bearhide Jerkin"},
	"pickpocket_gloves": {"own": "light", "medium": "Pickpocket's Grips", "heavy": "Pickpocket's Gauntlets"},
	"warpaint_greaves": {"own": "heavy", "light": "Warpaint Wrappings", "medium": "Warpaint Chaps"},
	"gorehorn_helm": {"own": "heavy", "light": "Gorehorn Hood", "medium": "Gorehorn Mask"},
	"bulwark_sabatons": {"own": "heavy", "light": "Bulwark Slippers", "medium": "Bulwark Boots"},
	"unbroken_cuirass": {"own": "heavy", "light": "Unbroken Robe", "medium": "Unbroken Jerkin"},
	"crown_of_teeth": {"own": "heavy", "light": "Circlet of Teeth", "medium": "Mask of Teeth"},
	"saguaro_crown": {"own": "light", "medium": "Saguaro Hat", "heavy": "Saguaro Helm"},
	"duneswallower_plate": {"own": "heavy", "light": "Duneswallower Robe", "medium": "Duneswallower Coat"},
	"scarab_greaves": {"own": "heavy", "light": "Scarab Regent's Kilt", "medium": "Scarab Regent's Leggings"},
	"sphinx_nemes": {"own": "light", "medium": "Mask of the Sphinx", "heavy": "Helm of the Sphinx"},
	"jackal_sandals": {"own": "light", "medium": "Jackal Boots", "heavy": "Jackal Sabatons"},
	"falconer_grips": {"own": "medium", "light": "Falconer's Wraps", "heavy": "Falconer's Gauntlets"},
	"bronzebound_greaves": {"own": "heavy", "light": "Bronzebound Kilt", "medium": "Bronzebound Leggings"},
	"bastion_helm": {"own": "heavy", "light": "Bastion Hood", "medium": "Bastion Cap"},
	"suncaller_mantle": {"own": "light", "medium": "Suncaller's Coat", "heavy": "Suncaller's Plate"},
	"colossus_gauntlets": {"own": "heavy", "light": "Colossus Wraps", "medium": "Colossus Gloves"},
	"wupo_mantle": {"own": "light", "medium": "Coat of the Forest Witch", "heavy": "Plate of the Forest Witch"},
	"white_tiger_gauntlets": {"own": "heavy", "light": "Wraps of the White Tiger", "medium": "Gloves of the White Tiger"},
	"azure_scale_plate": {"own": "heavy", "light": "Azure Scale Robe", "medium": "Azure Scale Coat"},
	"phoenix_crown": {"own": "light", "medium": "Vermilion Mask", "heavy": "Vermilion Helm"},
	"xuanwu_greaves": {"own": "heavy", "light": "Skirts of the North", "medium": "Leggings of the North"},
	"rootwalker_sabatons": {"own": "heavy", "light": "Rootwalker Slippers", "medium": "Rootwalker Boots"},
	"cloudserpent_boots": {"own": "medium", "light": "Cloudserpent Slippers", "heavy": "Cloudserpent Sabatons"},
	"bruiser_greaves": {"own": "heavy", "light": "Bruiser's Skirts", "medium": "Bruiser's Leggings"},
	"stiffbone_gauntlets": {"own": "heavy", "light": "Stiffbone Wraps", "medium": "Stiffbone Gloves"},
	"hundred_pace_grips": {"own": "medium", "light": "Hundred-Pace Wraps", "heavy": "Hundred-Pace Gauntlets"},
	"ghostscript_robe": {"own": "light", "medium": "Ghostscript Coat", "heavy": "Ghostscript Plate"},
	"millipede_greaves": {"own": "medium", "light": "Thousand-League Skirts", "heavy": "Thousand-League Greaves"},
	"xiangliu_crown": {"own": "heavy", "light": "Circlet of Xiangliu", "medium": "Mask of Xiangliu"},
}
## How much of a heavy piece's defense and health the lighter types keep. What they give up comes back as attack.
const BULK := {"heavy": [1.0, 1.0], "medium": [0.74, 0.8], "light": [0.55, 0.62]}
const TRADE := [0.35, 0.045]   ## attack for each point of defense and of health
const TINT := {"light": 16, "medium": 17, "heavy": 18}
## Adds the other types to the whole item list, and returns it.
static func with_rares(all: Dictionary) -> Dictionary:
	for id: String in RARES:
		var own: String = RARES[id].own
		var base: Dictionary = all[id].duplicate()
		base.armor = own
		base.kin = id
		base.stats = base.stats.duplicate()
		var far: bool = base.value >= 250000 and id not in ["howling_helm", "bearhide_cuirass", "gorehorn_helm", "unbroken_cuirass", "crown_of_teeth"] # from the desert
		var plain: float = base.stats.get("atk", 0) # before any trade
		if own == "light" and not plain and base.stats.has("def"): # paid up front for the bulk its heavier kin have
			for i in 2: base.stats.atk = base.stats.get("atk", 0) + roundi(base.stats.get(["def", "hp"][i], 0) * (1.0 / BULK.light[i] - 1.0) * TRADE[i])
		all[id] = base
		for type: String in TYPES:
			if type == own: continue
			var d := base.duplicate()
			var s: Dictionary = base.stats.duplicate()
			var atk := 0.0
			for i in 2:
				var k: String = ["def", "hp"][i]
				var now: float = s.get(k, 0) * BULK[type][i] / BULK[own][i]
				atk += (s.get(k, 0) - now) * TRADE[i]
				if s.has(k): s[k] = roundi(now)
			var hit := roundi(maxf(plain * 0.5, s.get("atk", 0) + atk))
			if hit > 0: s.atk = hit
			_flavor(s, type, far)
			d.name = RARES[id][type]
			d.armor = type
			d.stats = s
			d.look = base.get("look", id) # the forest's rares borrow older pieces' art until they have their own
			d.hue = TINT[type]
			all[id + "_" + type] = d
		if not base.stats.has("def") or own != "heavy": _flavor(base.stats, own, far)
	return all
## A little of what a type is for.
static func _flavor(s: Dictionary, type: String, far: bool) -> void:
	match type:
		"light": s["resRegen"] = s.get("resRegen", 0) + (3 if far else 1.5)
		"medium": s["crit"] = s.get("crit", 0) + (4 if far else 2)
		"heavy": s["def"] = s.get("def", 0) + (6 if far else 3)
## This rare in the type `who` can wear. Anything else comes back as it was.
static func fit(id: String, who := {}) -> String:
	var kin: String = Items.ALL[id].get("kin", "")
	if not kin: return id
	var want := type_of(who if who else Game.p)
	return kin if RARES[kin].own == want else kin + "_" + want

## The same piece in the type you can wear, for characters from before armor had types.
const TWINS := {
	"leather": {"light": "homespun", "heavy": "militia"}, "iron": {"light": "spellwoven", "medium": "studded"}, "sunsteel": {"light": "sunsilk", "medium": "dunehide"},
}
static func twin(id: String, want: String, who: Dictionary) -> String:
	for look in TWINS: if WORN[look].has(id): return id_of(TWINS[look][want], SLOTS[WORN[look].find(id)]) if TWINS[look].has(want) else id
	return fit(id, who)
static func refit(d: Dictionary) -> void:
	var want := type_of(d)
	for slot in SLOTS: if d.equip.get(slot) and Items.ALL.has(d.equip[slot].id): d.equip[slot].id = twin(d.equip[slot].id, want, d)
	var bag := []
	for b in d.get("bag", []):
		if Items.ALL.has(b.id) and Items.ALL[b.id].has("armor"): b.id = twin(b.id, want, d)
		var same := bag.filter(func(q): return q.id == b.id and q.get("plus", 0) == b.get("plus", 0) and q.get("gems", []) == b.get("gems", [])) # not Hero.same: the item table is built from this file, so it can't wait on the hero
		if same: same[0].n += b.n
		else: bag.append(b)
	d.bag = bag
