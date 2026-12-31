extends Node
const Air = preload("res://world/atmosphere.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _ready() -> void:
	Sfx._music.stop()
	WorldMap.use("hearthlands")
	var air := Air.new()
	add_child(air)
	air.set_process(false)
	var grove := Vector3(-58,0,34)
	var quality: int = Settings.values.foliage
	Settings.values.foliage = 14000
	check(Air.rain_at(10) == 0 and Air.rain_at(160) == 1 and Air.rain_at(195) == 0, "Shower cycle")
	air.sample(grove,12,0,0,0)
	var leaves := air._count
	check(leaves > 0 and leaves <= Air.DRIFT, "Woodland drift")
	air.sample(grove,160,1,0,0)
	var shower := air._count
	check(shower > leaves and shower <= air.multimesh.instance_count,"Rain budget")
	Settings.values.foliage = 0
	air.sample(grove,160,1,0,0)
	check(air._count < shower,"Reduced density")
	Settings.values.foliage = quality
	WorldMap.use("warren")
	air.sample(Vector3(0,1,82),160,1,0,0)
	check(air.multimesh.visible_instance_count == 0,"Dry cave")
	WorldMap.use("sunscar")
	var dunes := Vector3(32,0,-94)
	air.sample(dunes,10,1,0,0)
	check(air._count > 0 and air._count <= Air.DRIFT,"Dry gusts")
	air.sample(dunes,10,1,1,0)
	check(air._count == 0,"Gusts yield to sandstorms")
	air.sample(Vector3(10,-4,10),10,0,1,1)
	check(air._count > 0 and air._count <= Air.DRIFT,"Bubbles while submerged")
	print("Atmosphere: %d failures" % failures)
	get_tree().quit(1 if failures else 0)
