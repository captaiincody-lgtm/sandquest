extends "res://tests/playtest.gd"
## Prints how a careless player fares: holds attack, never dodges, drinks or uses skills.
##   godot --headless --fixed-fps 60 -- --balance [--careful] [--only=bear,wolf]
const LEATHER := ["leather_cap", "leather_vest", "leather_breeches", "leather_boots", "leather_gloves", "traveler_cape"]
const IRON := ["iron_helm", "iron_cuirass", "iron_greaves", "iron_sabatons", "iron_gauntlets", "traveler_cape"]
func _ready() -> void:
	main = get_parent()
	await frames(5)
	var rows := [["slime", 1, []], ["giant_rat", 1, []], ["coyote", 1, []], ["giant_rat", 2, LEATHER], ["coyote", 3, LEATHER], ["wolf", 4, LEATHER], ["direwolf", 6, IRON], ["bear", 8, IRON], ["goblin_rogue", 6, IRON], ["goblin_warrior", 6, IRON], ["goblin_tank", 6, IRON], ["goblin_ranger", 6, IRON], ["goblin_chieftain", 8, IRON]]
	for a in OS.get_cmdline_user_args(): if a.begins_with("--only="): rows = rows.filter(func(r): return r[0] in a.trim_prefix("--only=").split(","))
	var careful := "--careful" in OS.get_cmdline_user_args() # dodges, skills, 8 potions, weapon +3
	for row in rows:
		for cls in ["fighter", "ranger", "thief", "magician", "pirate"]:
			var n := 1 if row[0] == "goblin_chieftain" else 12
			var r := await brawl(cls, row[0], n, row[1], row[2], 150 if careful else 70, careful)
			var boss: Array = Game.mobs.filter(func(m): return m.def.has("boss"))
			if n == 1 and boss: r[2] = "%d (boss at %d%%)" % [r[2], maxi(0, boss[0].hp) * 100 / boss[0].def.hp]
			print("%-17s lv%d %-7s %-9s %2d kills in %3ds, lowest %3s%% %s" % [row[0], row[1], "none" if not row[2] else ("leather" if row[2] == LEATHER else "iron"), cls, r[0], r[1], r[2], "FELL" if Game.player.dead > 0 else ""])
	end()
	get_tree().quit()
