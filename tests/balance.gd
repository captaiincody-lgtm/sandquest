extends "res://tests/playtest.gd"
## Prints how a careless player fares: holds attack, never dodges, drinks or uses skills.
##   godot --headless --fixed-fps 60 -- --balance [--careful] [--only=bear,wolf] [--level=4]
const LEATHER := ["leather_cap", "leather_vest", "leather_breeches", "leather_boots", "leather_gloves", "traveler_cape"]
const IRON := ["iron_helm", "iron_cuirass", "iron_greaves", "iron_sabatons", "iron_gauntlets", "traveler_cape"]
const SUNSTEEL := ["sunsteel_helm", "sunsteel_cuirass", "sunsteel_greaves", "sunsteel_sabatons", "sunsteel_gauntlets", "duneweave_cape"]
const LAMELLAR := ["redlamellar_head", "redlamellar_chest", "redlamellar_legs", "redlamellar_feet", "redlamellar_gloves", "duneweave_cape"]
func _ready() -> void:
	main = get_parent()
	await frames(5)
	var rows := [["slime", 1, []], ["giant_rat", 1, []], ["coyote", 1, []], ["giant_rat", 2, LEATHER], ["coyote", 3, LEATHER], ["wolf", 4, LEATHER], ["direwolf", 6, IRON], ["bear", 8, IRON], ["goblin_rogue", 6, IRON], ["goblin_warrior", 6, IRON], ["goblin_tank", 6, IRON], ["goblin_ranger", 6, IRON], ["goblin_chieftain", 8, IRON],
		["cactoid", 10, IRON], ["vulture", 11, IRON], ["sand_worm", 12, SUNSTEEL], ["golden_beetle", 13, SUNSTEEL], ["sandgoblin_rogue", 13, SUNSTEEL], ["sandgoblin_ranger", 13, SUNSTEEL], ["sandgoblin_tank", 13, SUNSTEEL], ["sandgoblin_mage", 13, SUNSTEEL], ["sphinx", 14, SUNSTEEL], ["sandgoblin_chieftain", 15, SUNSTEEL],
		["jingwei", 21, LAMELLAR], ["wupo", 23, LAMELLAR], ["white_tiger", 25, LAMELLAR], ["azure_dragon", 26, LAMELLAR], ["vermilion_bird", 25, LAMELLAR], ["black_tortoise", 26, LAMELLAR], ["shuyao", 27, LAMELLAR], ["nine_tails", 30, LAMELLAR], ["dijiang", 30, LAMELLAR]]
	for a in OS.get_cmdline_user_args(): if a.begins_with("--only="): rows = rows.filter(func(r): return r[0] in a.trim_prefix("--only=").split(","))
	for a in OS.get_cmdline_user_args(): if a.begins_with("--level="): for r in rows: # how an underleveled visitor does
		r[1] = int(a.trim_prefix("--level="))
		r[2] = LEATHER if r[1] < 4 else (IRON if r[1] < 10 else SUNSTEEL)
	var careful := "--careful" in OS.get_cmdline_user_args() # dodges, skills, 8 potions, weapon +3
	for row in rows:
		for cls in ["fighter", "ranger", "thief", "magician", "pirate"]:
			var n := 1 if Monsters.ALL[row[0]].has("boss") else 12
			var worn: Array = row[2].map(func(g): return g.replace("redlamellar", {"magician": "jadesilk", "thief": "jadesilk", "ranger": "mistwalker", "pirate": "mistwalker"}.get(cls, "redlamellar")))
			var r := await brawl(cls, row[0], n, row[1], worn, 150 if careful else 70, careful)
			var boss: Array = Game.mobs.filter(func(m): return m.id == row[0])
			if n == 1 and boss: r[2] = "%d (boss at %d%%)" % [r[2], maxi(0, boss[0].hp) * 100 / boss[0].def.hp]
			print("%-21s lv%d %-8s %-9s %2d kills in %3ds, lowest %3s%% %s" % [row[0], row[1], "none" if not row[2] else ("leather" if row[2] == LEATHER else ("iron" if row[2] == IRON else ("sunsteel" if row[2] == SUNSTEEL else "lamellar"))), cls, r[0], r[1], r[2], "FELL" if Game.player.dead > 0 else ""])
	end()
	get_tree().quit()
