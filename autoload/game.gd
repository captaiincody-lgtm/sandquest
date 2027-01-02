extends Node
## Shared live state and the save file. Everything that gets saved is inside `p`.
signal toast(text: String)
signal banner(title: String, sub: String, color: Color)
signal looted(id: String, n: int)
signal coins_gained(n: int)
signal player_hurt
signal player_died(exp: int, coins: int)
signal player_respawned
signal shop_opened
signal door_opened(dungeon: String)
signal haul_opened(haul: Dictionary)  ## what was in the last chest: see Delve.claim
signal house_opened(spot: String) ## the plans, or an empty place in the house
signal craft_opened(skill: String) ## you sat down at a worktable
signal faith_changed     ## a god rose a tier, or you joined a world with other ones
signal well_opened       ## you leaned over a Worship Well
signal met(peer: int)     ## you walked up to a friend and pressed F
var keeper := ""         ## whose counter that is: "" for the blacksmith, or an id from Keeper.WHO
signal boss_slain(id: String)
signal wove(synergy: Dictionary)  ## a synergy went off: see Synergies.of
signal boss_returned(id: String)
## Asks main to move you to another map: its id, where on it, and which way to face.
signal travel(map: String, at: Vector2, facing: float)
signal text_popped(pos: Vector3, text: String, color: Color, size: float)

const PATH := "user://saves.dat"
var p := {}              ## the current character
var stats := {}          ## totals from Hero.recalc()
var wards := {}          ## element -> resistance, from the gems in your armor
var playing := false
var player: Player
var mobs: Array[Mob] = []
var things: Array = []   ## anything with interact(): nodes, chests, waystones, the smith
var world: World
var delve: Delve:         ## the dungeon you're in, or null
	get: return world.delve if world else null
var fx: Fx
var time := 0.0          ## seconds of unpaused play
var cam_yaw := 0.0
var cam_pitch := 0.42
var cam_dist := 9.0
var shake := 0.0
var menu_open := false   ## the game only pauses for the menu when you play alone
## Zoomed all the way in.
func first_person() -> bool: return cam_dist < 1.0
var _stop_until := 0

func _process(delta: float) -> void:
	if not get_tree().paused: time += delta
	if Engine.time_scale < 1.0 and Time.get_ticks_msec() >= _stop_until: Engine.time_scale = 1.0

## A few frames of slow motion so hits land with weight.
func hitstop(sec: float) -> void:
	if Net.on(): return # it would slow the monsters down for everyone
	_stop_until = maxi(_stop_until, Time.get_ticks_msec() + int(sec * 1000))
	Engine.time_scale = 0.08

func add_shake(v: float) -> void:
	Net.tell("shake", [v])
	if Settings.at("shake"): shake = maxf(shake, v)

func pop(pos: Vector3, text: String, color := Color.WHITE, size := 1.0) -> void:
	Net.tell("pop", [pos, text, color, size])
	text_popped.emit(pos, text, color, size)

## Runs `fn` after `sec` of game time. Cancelled if the game ends or you leave the map first.
func after(sec: float, fn: Callable) -> void:
	var who: Player = player
	var where := world
	var voice: String = Net.voice
	var mouth: Vector3 = Net.mouth
	await get_tree().create_timer(sec, false).timeout
	if playing and who == player and where == world and fn.is_valid(): Net.speak(voice, mouth, fn)

# ---------- Saves ----------
func _read() -> Dictionary:
	if not FileAccess.file_exists(PATH): return {}
	var f := FileAccess.open(PATH, FileAccess.READ)
	var v: Variant = f.get_var() if f else null
	return v if v is Dictionary else {}

func _write(all: Dictionary) -> void:
	var f := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if f == null:
		toast.emit("Could not write the save file")
		return
	f.store_var(all)
	f.close()
	DirAccess.rename_absolute(PATH + ".tmp", PATH)

func saves() -> Array:
	var a := _read().values()
	a.sort_custom(func(x, y): return x.saved > y.saved)
	return a

func save() -> void:
	if p.is_empty(): return
	if WorldMap.in_dungeon(): # dungeons don't wait for you. Coming back, you stand outside
		var at := WorldMap.doorstep(WorldMap.id)
		p.map = WorldMap.door(WorldMap.id).map
		p.pos = Vector3(at.x, 0, at.y) # `play` puts it on the ground
	elif player and player.dead <= 0.0:
		p.pos = player.act.get("stand", player.global_position)
		p.map = WorldMap.id
	p.saved = Time.get_unix_time_from_system()
	var all := _read()
	all[p.id] = p.duplicate(true)
	_write(all)

func delete_save(id: String) -> void:
	var all := _read()
	all.erase(id)
	_write(all)

func new_character(cls: String, variant := "male") -> Dictionary:
	var c: Dictionary = Classes.ALL[cls]
	var equip := {}
	for slot in ["head","chest","legs"]:
		equip[slot]={"id":"first_"+cls+"_"+slot,"plus":0}
	for s in c.start.equip: equip[s] = {"id": c.start.equip[s], "plus": 0}
	var bag := []
	for id in c.start.bag: bag.append({"id": id, "n": 1, "plus": 0})
	bag.append({"id": "health_potion", "n": 3, "plus": 0})
	bag.append({"id": "vigor_tonic", "n": 2, "plus": 0})
	return upgrade({
		"id": "%x%04x" % [int(Time.get_unix_time_from_system()), randi() % 65536], "cls": cls, "variant": variant, "features": Doll.features({}), "level": 1, "exp": 0, "sp": 1, "coins": 0, "minted": true, "hp": 1e9, "res": 1e9, "played": 0.0,
		"equip": equip, "bag": bag, "skills": {c.skills[0]: 1}, "binds": [c.skills[0]], "job": "", "asked": false,
		"pos": null, "map": "hearthlands", "way": "hearthmere", "regions": [], "chests": [], "stones": ["hearthmere"], "saved": 0.0,
		"spare": {"main": {"id": c.start.spare, "plus": 0}, "off": null} if c.start.has("spare") else {},
	})

## Moves an old compass out of the off hand: round your neck, or into the bag.
func _set_aside(d: Dictionary) -> void:
	var old: Variant = d.equip.get("off")
	d.equip.erase("off")
	if not old: return
	if Items.ALL[old.id].slot == "neck" and not d.equip.get("neck"): d.equip.neck = old
	else: d.bag.append({"id": old.id, "n": 1, "plus": old.plus})

## Turns an old purse, and whatever was already paid toward things, into today's smaller money.
func _remint(d: Dictionary) -> void:
	d.coins = ceili(d.get("coins", 0) / 10.0)
	if d.has("tithed"): d.tithed = ceili(d.tithed / 10.0)
	if d.get("given", {}).has("coins"): d.given.coins = ceili(d.given.coins / 10.0)
	for key in d.house.fund: if d.house.fund[key] is Dictionary and d.house.fund[key].has("coins"): d.house.fund[key].coins = ceili(d.house.fund[key].coins / 10.0)
	var faith: Variant = d.get("faith")
	if not faith is Dictionary: return
	for g in faith.get("gods", {}): faith.gods[g].fund = floori(faith.gods[g].get("fund", 0) / 10.0)
	for who in faith.get("donors", {}): faith.donors[who] = ceili(faith.donors[who] / 10.0)

## Fills in anything a newer version added, so old saves keep loading.
func upgrade(d: Dictionary) -> Dictionary:
	d.features = Doll.features(d.get("features"))
	if d.get("variant", "") not in ["male", "female"]: d.variant = "male"
	# The pirate used to carry one weapon and a compass. Now it's fists in one hand and a pistol in the other.
	if d.get("cls", "") == "pirate" and d.has("equip"):
		var gun: Variant = d.equip.get("main")
		if gun and Items.ALL[gun.id].weapon == "pistol":
			var fists: Array = d.bag.filter(func(b): return Items.ALL[b.id].get("weapon", "") == "gloves")
			d.equip.main = {"id": fists[0].id, "plus": fists[0].plus} if fists else {"id": "brawler_wraps", "plus": 0}
			if fists:
				fists[0].n -= 1
				if fists[0].n <= 0: d.bag.erase(fists[0])
			_set_aside(d)
			d.equip.off = gun
		elif not d.equip.get("off") or not Items.ALL[d.equip.off.id].has("weapon"):
			var guns: Array = d.bag.filter(func(b): return Items.ALL[b.id].get("weapon", "") == "pistol")
			_set_aside(d)
			if guns:
				d.equip.off = {"id": guns[0].id, "plus": guns[0].plus}
				guns[0].n -= 1
				if guns[0].n <= 0: d.bag.erase(guns[0])
	if not d.has("spare") and d.has("equip"): # everyone carries a second weapon now. Use one they own, or hand them the starter
		d.spare = {}
		var first: String = Classes.ALL[d.cls].start.get("spare", "")
		if first:
			var held: String = Items.ALL[d.equip.main.id].weapon if d.equip.get("main") else ""
			var other: Array = d.bag.filter(func(b): return Items.ALL[b.id].has("weapon") and Items.ALL[b.id].slot == "main" and Items.ALL[b.id].weapon != held and Items.ALL[b.id].classes.has(d.cls))
			if other:
				d.spare = {"main": {"id": other[0].id, "plus": other[0].plus}, "off": null}
				other[0].n -= 1
				if other[0].n <= 0: d.bag.erase(other[0])
			elif held == Items.ALL[first].weapon: d.spare = {"main": {"id": Classes.ALL[d.cls].start.equip.main, "plus": 0}, "off": null}
			else: d.spare = {"main": {"id": first, "plus": 0}, "off": null}
	if not d.has("dyes"): # one dye used to color all your own clothes
		d.dyes = {}
		if d.get("dye", ""): for part in ["outfit", "head", "legs"]: d.dyes[part] = d.dye
		d.erase("dye")
	if not d.has("pet"): d.pet = ""
	if not d.has("hidden"): d.hidden = []
	if not d.has("fitted"): # armor got types. Whatever you own becomes the same piece in yours, once
		d.fitted = true
		if d.has("equip"): Outfits.refit(d)
	for k in ["pack", "flair"]: if not d.has(k): d[k] = []
	if not d.has("title"): d.title = "class"
	if not d.has("tag"): d.tag = ""
	if not d.has("house"): d.house = {"parts": {}, "finish": {}, "owned": {}, "spots": {}, "fund": {}}
	for k in ["buffs", "elixirs", "fish", "delves", "stickers", "sealed", "deeds"]: if not d.has(k): d[k] = {}
	if d.has("binds"): while d.binds.size() < Hero.KEYS * Hero.BARS: d.binds.append("") # the second row of keys came later
	for k in ["bar", "tip"]: if not d.has(k): d[k] = 0
	Devotion.clean(d)
	if not d.has("minted"): # every price and every coin got ten times smaller, once
		d.minted = true
		_remint(d)
	d.faith = Worship.clean(d.get("faith"))
	if not d.has("job"): # tier 2 classes came with a few more skill points, enough to finish the first class at 20
		d.job = ""
		d.asked = false
		d.sp = d.get("sp", 0) + int(minf(d.get("level", 1), Jobs.AT) / 4.0)
	if not d.has("aura"): # every class learned something for the party, with the points to master it by 20
		d.aura = true
		d.sp = d.get("sp", 0) + int(minf(d.get("level", 1), Jobs.AT) / 2.0)
	if not WorldMap.MAPS.has(d.get("map", "")): d.map = "hearthlands"
	if not d.has("name"): d.name = ""
	if not d.has("life"): d.life = {}
	# Old saves unlocked Vigor Tonic through Foraging. Keep that unlock once.
	if not d.life.has("alchemy") and d.life.get("foraging", {}).get("lv", 1) >= 2:
		d.life.alchemy = {"lv": 2, "exp": 0}
	for k in Life.ALL: if not d.life.has(k): d.life[k] = {"lv": 1, "exp": 0}
	if not d.has("best"): d.best = {}
	for k in Monsters.ALL: if not d.best.has(k): d.best[k] = {"exp": 0, "kills": 0, "found": {}}
	return d
