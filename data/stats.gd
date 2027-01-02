class_name Stats
## Every stat an item, passive or class can grant.

const ALL := {
	"hp": {"name": "Max HP"},
	"res": {"name": "Max resource"},
	"atk": {"name": "Attack"},
	"def": {"name": "Defense"},
	"crit": {"name": "Crit chance", "pct": true},
	"critDmg": {"name": "Crit damage", "pct": true},
	"atkSpeed": {"name": "Attack speed", "pct": true},
	"speed": {"name": "Move speed", "pct": true},
	"hpRegen": {"name": "HP / sec"},
	"resRegen": {"name": "Resource / sec"},
	"coin": {"name": "Coin gain", "pct": true},
	"lifesteal": {"name": "Lifesteal", "pct": true},
	"range": {"name": "Attack range", "pct": true},
	"heavy": {"name": "Heavy attack damage", "pct": true},
	"backstab": {"name": "Damage from behind", "pct": true},
	"rollCd": {"name": "Faster dodge recovery", "pct": true},
	"exp": {"name": "EXP gain", "pct": true},
	"find": {"name": "Drop chance", "pct": true},
	"jump": {"name": "Jump height", "pct": true},
	# From advanced classes
	"block": {"name": "Damage blocked by a shield", "pct": true, "job": true},
	"bleed": {"name": "Damage left as wounds", "pct": true, "job": true},
	"giant": {"name": "Damage to tougher enemies", "pct": true, "job": true},
	"dot": {"name": "Damage over time", "pct": true, "job": true},
	"far": {"name": "Damage from far away", "pct": true, "job": true},
	"blast": {"name": "Explosion size", "pct": true, "job": true},
	"hawk": {"name": "Hawk damage", "pct": true, "job": true},
	"reload": {"name": "Reload speed", "pct": true, "job": true},
	"mend": {"name": "Healing done", "pct": true, "job": true},
	"quiet": {"name": "Harder to notice", "pct": true, "job": true},
	"ambush": {"name": "Damage from the unseen", "pct": true, "job": true},
	"atkPct": {"name": "Attack", "pct": true, "hidden": true},
	"defPct": {"name": "Defense", "pct": true, "hidden": true},
	"hpPct": {"name": "Max HP", "pct": true, "hidden": true},
	"resPct": {"name": "Max resource", "pct": true, "hidden": true},
}

## A stat's name, with your class's own resource in place of "resource".
static func label(k: String) -> String:
	var res: String = Classes.ALL[Game.p.cls].resource if Game.p.has("cls") else "resource"
	return ALL[k].name.replace("resource", res).replace("Resource", res if res != "resource" else "Resource")

static func num(v: float) -> String:
	return "%.1f" % v if absf(v - roundf(v)) > 0.001 else str(roundi(v))

static func value(k: String, v: float) -> String:
	return num(v) + ("%" if ALL[k].get("pct", false) else "")

static func line(k: String, v: float) -> String:
	return ("+" if v >= 0 else "") + value(k, v) + " " + label(k)

static func summary(d: Dictionary) -> String:
	return ", ".join(d.keys().map(func(k): return line(k, d[k])))
