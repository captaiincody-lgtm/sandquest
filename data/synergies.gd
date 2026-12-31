class_name Synergies
## What happens when a weapon holds gems of two or three different elements. The keys are element letters from Gems.ELEMENTS, in
## that order. A pair is [name, form, boon]. A trio is [name, first form, second form, boon].
## Forms are how it hits (actors/weave.gd), and boons are what it does besides damage.

const FORMS := {
	"wave": "A crescent flies ahead of you, through everything it meets",
	"pool": "The ground under your target turns for 5 seconds, hurting and slowing whatever wades through",
	"nova": "An explosion bursts around your target",
	"chain": "A bolt leaps between up to 5 enemies",
	"rain": "Strikes fall across the area around your target",
	"spikes": "Eruptions run along the ground ahead of you",
	"vortex": "A whirl drags enemies together and grinds them",
	"orbit": "Three orbs circle you for 5 seconds, striking what they touch",
	"brand": "Your target is marked, and a moment later the mark bursts",
	"beam": "A beam cuts through everything in line",
	"aura": "A ring around you hurts anything close for 4 seconds",
	"seekers": "Five shards hunt down enemies",
}
const BOONS := {
	"freeze": "It can freeze enemies solid.", "slow": "It slows enemies for 3 seconds.", "stun": "It stuns for a moment.", "push": "It throws enemies back.",
	"expose": "Enemies take 20% more damage for 5 seconds.", "spread": "It copies every ailment to enemies nearby.", "ripen": "Burning, poison and bleeding all land at once.",
	"execute": "It does 60% more to enemies under a third of their health.", "leech": "You heal for 6% of the damage.",
	"heal": "It restores 4% of your health.", "shield": "It gives you a shield worth 10% of your health.", "surge": "It gives back 10% of your energy.",
	"haste": "You move 15% faster for 4 seconds.", "fury": "Your attacks do 12% more for 4 seconds.", "guard": "You take 15% less damage for 4 seconds.",
}
## Boons that land on you, not on what you hit.
const MINE := ["heal", "shield", "surge", "haste", "fury", "guard"]

const PAIRS := {
	"WI": ["Black Ice", "pool", "freeze"], "WE": ["Quagmire", "pool", "slow"], "WP": ["Acid Tide", "wave", "ripen"], "WF": ["Scald", "nova", "expose"], "WA": ["Squall", "vortex", "slow"],
	"WL": ["Conductor", "chain", "stun"], "WD": ["Bloodtide", "wave", "leech"], "WK": ["Undertow", "vortex", "leech"], "WH": ["Font of Grace", "aura", "heal"],
	"IE": ["Glacier", "spikes", "freeze"], "IP": ["Frostbite Venom", "brand", "slow"], "IF": ["Thermal Shock", "nova", "stun"], "IA": ["Blizzard", "rain", "freeze"], "IL": ["Crystal Arc", "chain", "freeze"],
	"ID": ["Frostfang", "seekers", "execute"], "IK": ["Winter's Grave", "brand", "freeze"], "IH": ["Hallowed Frost", "beam", "guard"],
	"EP": ["Blightroot", "spikes", "expose"], "EF": ["Magma Vent", "spikes", "stun"], "EA": ["Sandstorm", "vortex", "expose"], "EL": ["Lodestone", "nova", "slow"], "ED": ["Earthrender", "spikes", "leech"],
	"EK": ["Gravefall", "rain", "stun"], "EH": ["Sanctum Stone", "aura", "shield"],
	"PF": ["Firedamp", "brand", "push"], "PA": ["Miasma", "vortex", "spread"], "PL": ["Nerve Storm", "chain", "spread"], "PD": ["Wyrmvenom", "seekers", "ripen"], "PK": ["Plague Mark", "brand", "spread"], "PH": ["Bitter Cure", "aura", "surge"],
	"FA": ["Cinder Gale", "wave", "push"], "FL": ["Plasma Lance", "beam", "stun"], "FD": ["Dragonfire", "wave", "fury"], "FK": ["Hellbrand", "brand", "fury"], "FH": ["Sunburst", "nova", "heal"],
	"AL": ["Stormcaller", "rain", "haste"], "AD": ["Skyrend", "wave", "execute"], "AK": ["Night Wind", "wave", "haste"], "AH": ["Seraph Wings", "seekers", "haste"],
	"LD": ["Dragon Volt", "chain", "leech"], "LK": ["Black Thunder", "rain", "expose"], "LH": ["Judgment", "rain", "execute"],
	"DK": ["Abyssal Maw", "vortex", "execute"], "DH": ["Oathblade", "orbit", "fury"], "KH": ["Eclipse", "orbit", "expose"],
}
const TRIOS := {
	# Water
	"WIE": ["Permafrost", "pool", "spikes", "freeze"], "WIP": ["Rotting Ice", "pool", "brand", "spread"], "WIF": ["Geyser", "nova", "spikes", "push"], "WIA": ["Hailstorm", "rain", "vortex", "slow"],
	"WIL": ["Frozen Circuit", "chain", "pool", "freeze"], "WID": ["Leviathan", "wave", "seekers", "slow"], "WIK": ["Drowned Winter", "vortex", "pool", "freeze"], "WIH": ["Snowmelt Blessing", "aura", "pool", "heal"],
	"WEP": ["Bog of Rot", "pool", "vortex", "spread"], "WEF": ["Mudvolcano", "spikes", "pool", "stun"], "WEA": ["Monsoon", "vortex", "rain", "slow"], "WEL": ["Storm Mire", "pool", "chain", "stun"],
	"WED": ["Tidewyrm", "wave", "spikes", "leech"], "WEK": ["Sinking Grave", "vortex", "pool", "execute"], "WEH": ["Riverstone Oath", "aura", "spikes", "shield"],
	"WPF": ["Caustic Steam", "nova", "pool", "expose"], "WPA": ["Swamp Gale", "wave", "vortex", "spread"], "WPL": ["Eelstrike", "chain", "brand", "ripen"], "WPD": ["Hydra", "seekers", "pool", "ripen"],
	"WPK": ["Black Lagoon", "pool", "brand", "expose"], "WPH": ["Holy Brine", "aura", "nova", "surge"],
	"WFA": ["Boiling Front", "wave", "nova", "slow"], "WFL": ["Thunderhead", "rain", "chain", "stun"], "WFD": ["Dragon's Kettle", "nova", "wave", "fury"], "WFK": ["Tar Fire", "pool", "nova", "execute"], "WFH": ["Dawn Tide", "wave", "aura", "heal"],
	"WAL": ["Tempest", "vortex", "chain", "haste"], "WAD": ["Waterspout", "vortex", "wave", "leech"], "WAK": ["Drowning Wind", "vortex", "seekers", "expose"], "WAH": ["Rainbow", "beam", "rain", "surge"],
	"WLD": ["Storm Leviathan", "chain", "seekers", "leech"], "WLK": ["Abyssal Current", "chain", "vortex", "expose"], "WLH": ["Baptism", "rain", "aura", "shield"],
	"WDK": ["Blood Moon Tide", "wave", "brand", "leech"], "WDH": ["Sacred Blood", "aura", "wave", "heal"], "WKH": ["Twilight Waters", "orbit", "pool", "guard"],
	# Ice
	"IEP": ["Frozen Blight", "spikes", "brand", "slow"], "IEF": ["Obsidian Rain", "rain", "spikes", "expose"], "IEA": ["Avalanche", "wave", "spikes", "freeze"], "IEL": ["Crystal Spire", "spikes", "chain", "freeze"],
	"IED": ["Fossil Fang", "spikes", "seekers", "execute"], "IEK": ["Frost Tomb", "brand", "spikes", "freeze"], "IEH": ["Glacial Bastion", "aura", "spikes", "guard"],
	"IPF": ["Fever Chill", "brand", "nova", "ripen"], "IPA": ["Numbing Wind", "wave", "brand", "slow"], "IPL": ["Nettle Frost", "chain", "seekers", "spread"], "IPD": ["Rime Viper", "seekers", "brand", "ripen"],
	"IPK": ["Withering Cold", "vortex", "brand", "expose"], "IPH": ["Clean Snow", "aura", "rain", "surge"],
	"IFA": ["Frostfire Cyclone", "vortex", "nova", "push"], "IFL": ["Shatterpoint", "beam", "nova", "stun"], "IFD": ["White Dragon", "wave", "beam", "fury"], "IFK": ["Cold Hellfire", "orbit", "nova", "execute"], "IFH": ["Aurora", "beam", "wave", "heal"],
	"IAL": ["Thundersnow", "rain", "chain", "freeze"], "IAD": ["Winter Talon", "wave", "seekers", "execute"], "IAK": ["Howling Dark", "vortex", "wave", "slow"], "IAH": ["Angel's Breath", "wave", "aura", "guard"],
	"ILD": ["Stormscale", "chain", "orbit", "fury"], "ILK": ["Dead Star", "nova", "vortex", "stun"], "ILH": ["Starlight Lattice", "beam", "chain", "shield"],
	"IDK": ["Nightfrost Wyrm", "seekers", "vortex", "leech"], "IDH": ["Silver Fang", "orbit", "seekers", "haste"], "IKH": ["Pale Moon", "beam", "orbit", "freeze"],
	# Earth
	"EPF": ["Burning Peat", "pool", "nova", "ripen"], "EPA": ["Spore Storm", "vortex", "rain", "spread"], "EPL": ["Bramble Coil", "spikes", "chain", "spread"], "EPD": ["Basilisk", "spikes", "seekers", "stun"],
	"EPK": ["Necrotic Soil", "pool", "spikes", "expose"], "EPH": ["Garden of Thorns", "aura", "spikes", "surge"],
	"EFA": ["Volcanic Ash", "rain", "vortex", "expose"], "EFL": ["Forgestorm", "nova", "chain", "fury"], "EFD": ["Drake's Hoard", "spikes", "wave", "fury"], "EFK": ["Underworld Gate", "spikes", "vortex", "execute"], "EFH": ["Temple Forge", "aura", "nova", "shield"],
	"EAL": ["Dust Devil", "vortex", "chain", "stun"], "EAD": ["Canyon Drake", "wave", "spikes", "push"], "EAK": ["Buried Sky", "rain", "brand", "stun"], "EAH": ["Pilgrim's Road", "wave", "aura", "haste"],
	"ELD": ["Thunder Lizard", "chain", "spikes", "leech"], "ELK": ["Gravity Well", "vortex", "beam", "stun"], "ELH": ["Pillar of Law", "beam", "spikes", "guard"],
	"EDK": ["Bone Orchard", "spikes", "orbit", "leech"], "EDH": ["Crusade", "orbit", "spikes", "fury"], "EKH": ["Day of Reckoning", "rain", "nova", "execute"],
	# Poison
	"PFA": ["Wildfire Spores", "wave", "rain", "spread"], "PFL": ["Toxic Fusion", "brand", "chain", "push"], "PFD": ["Salamander", "seekers", "nova", "ripen"], "PFK": ["Witchfire", "orbit", "brand", "spread"], "PFH": ["Purging Flame", "nova", "aura", "ripen"],
	"PAL": ["Hornet Swarm", "seekers", "chain", "haste"], "PAD": ["Wyvern Sting", "seekers", "wave", "ripen"], "PAK": ["Crow Plague", "seekers", "vortex", "spread"], "PAH": ["Incense", "aura", "vortex", "surge"],
	"PLD": ["Viper Lightning", "chain", "seekers", "ripen"], "PLK": ["Nerve Rot", "brand", "chain", "expose"], "PLH": ["Antidote Arc", "chain", "aura", "heal"],
	"PDK": ["Carrion Feast", "orbit", "seekers", "leech"], "PDH": ["Martyr's Vein", "orbit", "aura", "leech"], "PKH": ["Last Rites", "brand", "beam", "execute"],
	# Fire
	"FAL": ["Supercell", "rain", "beam", "fury"], "FAD": ["Firedrake", "wave", "seekers", "fury"], "FAK": ["Ashen Night", "wave", "orbit", "expose"], "FAH": ["Phoenix", "seekers", "aura", "heal"],
	"FLD": ["Ragnarok", "beam", "rain", "execute"], "FLK": ["Black Sun", "nova", "beam", "expose"], "FLH": ["Solar Flare", "nova", "beam", "stun"],
	"FDK": ["Infernal Wyrm", "orbit", "wave", "execute"], "FDH": ["Dragon Saint", "orbit", "nova", "guard"], "FKH": ["Purgatory", "pool", "orbit", "ripen"],
	# Air, Lightning and Dragon
	"ALD": ["Storm Dragon", "chain", "wave", "haste"], "ALK": ["Raven Storm", "rain", "seekers", "haste"], "ALH": ["Valkyrie", "orbit", "rain", "haste"],
	"ADK": ["Black Wing", "seekers", "orbit", "execute"], "ADH": ["Griffin", "seekers", "wave", "haste"], "AKH": ["Equinox", "vortex", "orbit", "surge"],
	"LDK": ["Doomspark", "chain", "nova", "execute"], "LDH": ["Heaven's Talon", "beam", "seekers", "execute"], "LKH": ["Final Verdict", "beam", "brand", "stun"], "DKH": ["Trinity Fang", "orbit", "beam", "fury"],
}

const REST := {2: 1.7, 3: 2.5}      ## seconds before it can go off again
## Damage of each element in one use, as a share of a normal hit's worth of that element, for every form's single strike.
const POWER := {"wave": 1.5, "pool": 0.25, "nova": 1.7, "chain": 1.3, "rain": 0.75, "spikes": 1.5, "vortex": 0.36, "orbit": 0.85, "brand": 2.4, "beam": 2.2, "aura": 0.6, "seekers": 0.75}
const FROM_ATTACK := 0.14           ## each element also carries this much of your Attack
const SPLIT := 0.8                  ## a trio's two forms each do this much

## The key for a set of elements, or "" for fewer than two.
static func key(elements: Array) -> String:
	if elements.size() < 2: return ""
	return "".join(Gems.order().filter(func(e): return elements.has(e)).slice(0, 3).map(func(e): return Gems.ELEMENTS[e].letter))
static func elements_of(k: String) -> Array: return Gems.order().filter(func(e): return Gems.ELEMENTS[e].letter in k)
## {"name", "forms", "boon", "elements"}, or {} if these don't combine.
static func of(elements: Array) -> Dictionary:
	var k := key(elements)
	var q: Array = PAIRS.get(k, TRIOS.get(k, []))
	if q.is_empty(): return {}
	return {"key": k, "name": q[0], "forms": q.slice(1, q.size() - 1), "boon": q[-1], "elements": elements_of(k)}
static func describe(s: Dictionary) -> String:
	var text: String = FORMS[s.forms[0]]
	if s.forms.size() > 1: text += ". Then " + FORMS[s.forms[1]].left(1).to_lower() + FORMS[s.forms[1]].substr(1)
	return text + ". " + BOONS[s.boon]
