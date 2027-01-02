class_name Worktable extends Thing
## Somewhere to craft: the plain carpentry table in the meadow, or a worktable in the house. `spot` is which place in the house it's in.
var skill := ""
var spot := ""
var what := ""
func _init(k: String, s := "", kind := "") -> void:
	skill = k
	spot = s
	what = kind
	reach = 2.9
	dot = Color("#ffcf8a")
	dot_size = 2
func label() -> String:
	if not spot: return "Use the carpentry table"
	if what in ["armchair","throne"]: return "Sit down · change furniture at the plans board"
	if not what: return "Empty spot. Put something here"
	var f: Dictionary = House.FURNISH[what]
	return "Use the %s" % f.name.to_lower() if skill else ("%s. Waiting for %s" % [f.name, f.soon] if f.has("soon") else f.name)
func label_height() -> float: return 2.0
func interact() -> void:
	if what in ["armchair","throne"]: Home.take_seat(self,false)
	elif skill: Game.craft_opened.emit(skill)
	else: Game.house_opened.emit(spot)
