extends Node
## Playing together. One player hosts and up to seven join with a code or an address, straight from one computer to another.
## The host runs the monsters and the weather. Everyone runs their own hero, decides for themselves whether a blow landed,
## and gets their own loot, EXP and chests. Trees, ore, fish and dig spots are the same for the whole party, which always shares one map.
signal changed                   ## anything on the party page is different
const PORT := 24680              ## UDP
const PARTY := 8
const VERSION := 14               ## raise this when a change would confuse an older copy of the game
const NEAR := 80.0               ## how close you must be to share the EXP for a kill
const LOOT := 40.0               ## and to have it drop something for you

enum {OFF, OPENING, HOSTING, JOINING, JOINED}
var state := OFF
var note := ""                   ## what the party page says is happening
var crew := {}                   ## peer id -> how that friend looks, their name and level
var allies := {}                 ## peer id -> their Ally in the world
var code := ""
var door := ""                   ## "open", "shut", "shared" or "" while still finding out
var voice := ""                  ## "hero" or "mob" while one of them is acting, so its effects reach everyone
var mouth := Vector3.ZERO        ## where that is happening
var main: Node
var _port := PORT
var _lan := ""
var _wan := ""
var _knock: Thread               ## asks the router to open the port
var _router: UPNP                ## what answered, kept so the door can be shut again
var _tries := []
var _try_left := 0.0
var _beat := 0
var _strangers := {}             ## peer id -> seconds left to introduce themselves

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_knocked)
	multiplayer.peer_disconnected.connect(_gone)
	multiplayer.connected_to_server.connect(func(): _hello.rpc_id(1, VERSION, card()))
	multiplayer.connection_failed.connect(_next_try)
	multiplayer.server_disconnected.connect(func(): stop("The host left. You're on your own now."))
	Hero.improved.connect(share_card)

func _knocked(id: int) -> void:
	if state == HOSTING: _strangers[id] = 6.0
	# building a map can hold a slow computer up for a while, so don't hang up on it
	if state != HOSTING and id != 1: return
	var line: ENetPacketPeer = multiplayer.multiplayer_peer.get_peer(id)
	line.set_timeout(32, 20000, 45000)
	# ENet drops position updates once replies slow down, then takes minutes to trust the line again. One map load sets it off.
	line.throttle_configure(5000, ENetPacketPeer.PACKET_THROTTLE_SCALE, 0)

func on() -> bool: return state == HOSTING or state == JOINED
func hosting() -> bool: return state == HOSTING
## Monsters here are only pictures of the host's.
func guest() -> bool: return state == JOINED

## Everyone in this map, you first.
func heroes() -> Array:
	var out := []
	if Game.player: out.append(Game.player)
	for a in allies.values(): if a.here: out.append(a)
	return out
func nearest(at: Vector3, living := true) -> Node3D:
	var best: Node3D = null
	var bd := 1e9
	for h in heroes():
		if living and h.dead > 0: continue
		var d := Combat.flat_dist(h.global_position, at)
		if d < bd:
			bd = d
			best = h
	return best
func anyone_near(at: Vector3, r: float) -> bool: return heroes().any(func(h): return Combat.flat_dist(h.global_position, at) < r)
## Monsters take more beating for each friend in the map.
func toughness() -> float: return 1.0 + 0.6 * (heroes().size() - 1) if on() else 1.0

# ---------- Codes ----------
const LETTERS := "0123456789ABCDEFGHJKMNPQRSTVWXYZ" ## no I, L, O or U, so nobody misreads one
const MASK := [0x5A, 0xC3, 0x17, 0x8E, 0x64, 0xB9, 0x2D, 0xF0, 0x3B, 0x71]

static func _quad(ip: String) -> PackedByteArray:
	var out := PackedByteArray([0, 0, 0, 0])
	var parts := ip.split(".")
	if parts.size() == 4 and ip.is_valid_ip_address(): for i in 4: out[i] = int(parts[i])
	return out

## Packs a home address, an internet address and a port into 16 letters.
static func make_code(lan: String, wan: String, port: int) -> String:
	var b := _quad(lan) + _quad(wan)
	b.append(clampi(port - PORT, 0, 255))
	var sum := 7
	for v in b: sum = (sum * 31 + v) % 251
	b.append(sum)
	var bits := ""
	for i in 10: bits += String.num_int64(b[i] ^ MASK[i], 2).pad_zeros(8)
	var out := ""
	for i in 16: out += ("-" if i and i % 4 == 0 else "") + LETTERS[bits.substr(i * 5, 5).bin_to_int()]
	return out

## [[address, port], ...] to try in order. Takes a code, or a plain address with or without a port. Empty if it's neither.
static func read_code(text: String, mine := PackedStringArray()) -> Array:
	text = text.strip_edges()
	if "." in text or text.to_lower() == "localhost":
		var bits := text.trim_prefix("http://").split(":")
		var port := int(bits[1]) if bits.size() == 2 and bits[1].is_valid_int() else PORT
		return [[bits[0], port]] if bits.size() < 3 and bits[0] and port > 0 and port < 65536 else []
	var letters := ""
	for c in text.to_upper().replace("O", "0").replace("I", "1").replace("L", "1"): if c in LETTERS: letters += c
	if letters.length() != 16: return []
	var bin := ""
	for c in letters: bin += String.num_int64(LETTERS.find(c), 2).pad_zeros(5)
	var b := PackedByteArray()
	for i in 10: b.append(bin.substr(i * 8, 8).bin_to_int() ^ MASK[i])
	var sum := 7
	for i in 9: sum = (sum * 31 + b[i]) % 251
	if sum != b[9]: return []
	var lan := "%d.%d.%d.%d" % [b[0], b[1], b[2], b[3]]
	var wan := "%d.%d.%d.%d" % [b[4], b[5], b[6], b[7]]
	var out := []
	var home := mine.has(lan) or Array(mine).any(func(m): return m.get_slice(".", 0) + "." + m.get_slice(".", 1) + "." + m.get_slice(".", 2) == lan.get_slice(".", 0) + "." + lan.get_slice(".", 1) + "." + lan.get_slice(".", 2))
	if home and lan != "0.0.0.0": out.append([lan, PORT + b[8]]) # under the same roof
	if wan != "0.0.0.0": out.append([wan, PORT + b[8]])
	if not home and lan != "0.0.0.0": out.append([lan, PORT + b[8]])
	return out

## This computer's addresses, the likeliest home one first.
static func my_addresses() -> PackedStringArray:
	var found := []
	for ip in IP.get_local_addresses():
		if ":" in ip or ip.begins_with("127.") or ip.begins_with("169.254."): continue
		var rank := 3
		if ip.begins_with("192.168.56."): rank = 5 # a virtual machine's
		elif ip.begins_with("192.168."): rank = 0
		elif ip.begins_with("10."): rank = 1
		elif ip.begins_with("172."): rank = 4
		found.append([rank, ip])
	found.sort()
	return PackedStringArray(found.map(func(q): return q[1]))

static func _private(ip: String) -> bool:
	var q := _quad(ip)
	return q[0] in [0, 10, 127] or (q[0] == 192 and q[1] == 168) or (q[0] == 172 and q[1] >= 16 and q[1] < 32) or (q[0] == 100 and q[1] >= 64 and q[1] < 128)

# ---------- Hosting ----------
func host() -> void:
	if state != OFF: return
	var peer := ENetMultiplayerPeer.new()
	var err := ERR_CANT_CREATE
	for i in 8: # another copy of the game may have the first port
		err = peer.create_server(PORT + i, 8)
		if err == OK:
			_port = PORT + i
			break
	if err != OK:
		note = "Couldn't open a party. Another program is using the port."
		changed.emit()
		return
	multiplayer.multiplayer_peer = peer
	state = HOSTING
	var mine := my_addresses()
	_lan = mine[0] if mine else ""
	_wan = ""
	door = ""
	code = make_code(_lan, _wan, _port)
	note = "Asking your router to let friends in..."
	get_tree().paused = false
	changed.emit()
	if "--no-upnp" in OS.get_cmdline_user_args():
		_answered("", "", false)
		return
	if _knock and _knock.is_started(): _knock.wait_to_finish()
	_knock = Thread.new()
	_knock.start(_ask_router.bind(_port))

## Runs on its own thread, because routers can take seconds to answer.
func _ask_router(port: int) -> void:
	var u := UPNP.new()
	var ours := ""
	var out := ""
	var ok := false
	if u.discover(2500, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway():
		ours = u.get_gateway().igd_our_addr
		out = u.query_external_address()
		ok = u.add_port_mapping(port, port, "Sandquest", "UDP", 0) == UPNP.UPNP_RESULT_SUCCESS
	if ok: _router = u
	_answered.call_deferred(ours, out, ok)

func _answered(ours: String, out: String, ok: bool) -> void:
	if state != HOSTING: return
	if ours: _lan = ours
	if ok and out and not _private(out):
		_wan = out
		door = "open"
		note = "Ready. Send this code to your friends."
	else:
		door = "shared" if ok and out else "shut"
		note = "Friends in your home can use this code."
	code = make_code(_lan, _wan, _port)
	changed.emit()

## Asks a public service what your internet address is, for people who opened the port by hand.
func look_up_address() -> void:
	var web := HTTPRequest.new()
	web.timeout = 8.0
	add_child(web)
	web.request_completed.connect(func(result, status, _h, body):
		web.queue_free()
		var ip: String = body.get_string_from_utf8().strip_edges()
		if result == HTTPRequest.RESULT_SUCCESS and status == 200 and ip.is_valid_ip_address() and not ":" in ip and state == HOSTING:
			_wan = ip
			code = make_code(_lan, _wan, _port)
			note = "The code now has your internet address. It works once UDP port %d is open." % _port
		else: note = "Couldn't look that up. Try again in a minute."
		changed.emit())
	web.request("https://api.ipify.org")

# ---------- Joining ----------
func join(text: String) -> void:
	if state != OFF: return
	_tries = read_code(text, my_addresses())
	if not _tries:
		note = "That isn't a party code. Check it and try again."
		changed.emit()
		return
	state = JOINING
	_next_try()

func _next_try() -> void:
	if state != JOINING: return
	multiplayer.multiplayer_peer = null
	if not _tries:
		state = OFF
		note = "Couldn't reach them. Is their party still open, and does their page say it's ready?"
		changed.emit()
		return
	var t: Array = _tries.pop_front()
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(t[0], t[1]) != OK:
		_next_try()
		return
	multiplayer.multiplayer_peer = peer
	_try_left = 6.0
	note = "Knocking..."
	changed.emit()

## Leaves or closes the party. Safe to call when there isn't one.
func stop(why := "") -> void:
	Friends.forget_all()
	if state == OFF: return
	var was_guest := guest()
	var was_host := hosting()
	state = OFF
	note = why
	code = ""
	crew.clear()
	_strangers.clear()
	_fallen.clear()
	for a in allies.values(): a.queue_free()
	allies.clear()
	if multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	if was_host: _close_door()
	if was_guest and Game.playing and main:
		main.refill() # the monsters were the host's
		home = {}
		_see_home.call_deferred()
		faith = Worship.clean(null)
		_feel_faith.call_deferred()
		for t in Game.things: if t is DigSpot and not t.ready_to_use: t.reset()
	if why and Game.playing: Game.banner.emit("Party over", why, Color("#ffcf8a"))
	if Game.menu_open: get_tree().paused = true
	changed.emit()

## Never leave the port open once the party is over.
func _close_door() -> void:
	if _knock and _knock.is_started(): _knock.wait_to_finish()
	if _router: _router.delete_port_mapping(_port, "UDP")
	_router = null

func _exit_tree() -> void:
	if multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	_close_door()

func _gone(id: int) -> void:
	_strangers.erase(id)
	if not crew.has(id): return
	Game.toast.emit(crew[id].name + " left the party")
	crew.erase(id)
	if allies.has(id): allies[id].queue_free()
	allies.erase(id)
	changed.emit()

# ---------- Meeting ----------
## What friends need to know to draw you.
func card() -> Dictionary:
	var p := Game.p
	var worn := {}
	for s in p.equip: if p.equip[s]: worn[s] = p.equip[s].id
	return {"name": p.name if p.name else Classes.ALL[p.cls].name, "cls": p.cls, "variant": p.variant, "features": Doll.features(p.get("features")), "level": p.level, "worn": worn, "dyes": p.dyes, "hidden": p.hidden, "job": p.job, "flair": Stickers.active(), "title": p.title, "tag": Stickers.tag(), "pet": p.pet if Hero.count(p.pet) else "", "aura": p.skills.get(Hero.party_skill(p.cls), 0)}

## Never trust a card: a wrong item id would try to load a picture that isn't there.
static func _clean(c: Dictionary) -> Dictionary:
	var cls: String = c.cls if c.get("cls") is String and Classes.ALL.has(c.cls) else "fighter"
	var equip := {}
	var worn: Variant = c.get("worn")
	if worn is Dictionary: for s in worn: if Items.SLOTS.has(s) and worn[s] is String and Items.ALL.has(worn[s]) and Items.ALL[worn[s]].tab == "equipment": equip[s] = {"id": worn[s], "plus": 0}
	var dyes := {}
	var given: Variant = c.get("dyes")
	if given is Dictionary: for k in given: if Items.DYE_PARTS.has(k) and given[k] is String and Items.DYES.has(given[k]): dyes[k] = given[k]
	var name_ := str(c.get("name", "")).strip_edges().replace("\n", " ").left(16)
	return {"name": name_ if name_ else Classes.ALL[cls].name, "cls": cls, "variant": "female" if c.get("variant") is String and c.variant == "female" else "male", "features": Doll.features(c.get("features")), "level": clampi(int(c.get("level", 1)) if c.get("level") is int else 1, 1, 999), "equip": equip, "dyes": dyes, "hidden": Items.HIDES.filter(func(s): return s in c.hidden) if c.get("hidden") is Array else [], "flair": _stuck(c.get("flair")), "job": c.job if c.get("job") is String and Jobs.ALL.has(c.job) and Jobs.ALL[c.job].from == cls else "", "pet": c.pet if c.get("pet") is String and Items.ALL.has(c.pet) and Items.ALL[c.pet].has("pet") else "", "aura": clampi(c.aura, 0, 10) if c.get("aura") is int else 0, "title": Deeds.words(c.title, cls, c.job if c.get("job") is String and Jobs.ALL.has(c.job) else "") if c.get("title") is String else "", "titled": c.title if c.get("title") is String else "", "tag": c.tag if c.get("tag") is String and Stickers.ALL.has(c.tag) and Stickers.ALL[c.tag].has("tag") else ""}

static func _stuck(v: Variant) -> Array: return v.filter(func(k): return k is String and Stickers.ALL.has(k)).slice(0, Stickers.SLOTS) if v is Array else []

func share_card() -> void: if on() and Game.p: _card.rpc(card())

@rpc("any_peer", "call_remote", "reliable")
func _hello(version: int, c: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not hosting() or not _strangers.has(id): return
	_strangers.erase(id)
	var no := ""
	if version != VERSION: no = "Your copies of Sandquest don't match. Both of you need the same version."
	elif crew.size() >= PARTY - 1: no = "That party is full."
	elif not Game.playing or not Game.player: no = "The host isn't in the world right now."
	if no:
		_refuse.rpc_id(id, no)
		get_tree().create_timer(1.0).timeout.connect(func(): if hosting() and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id))
		return
	for other in crew: _meet.rpc_id(id, other, _wire(crew[other]))
	_meet.rpc_id(id, 1, card())
	for other in crew: _meet.rpc_id(other, id, c)
	_welcome(id, c)
	var at := Game.player.global_position
	_come_in.rpc_id(id, WorldMap.here(), Vector2(at.x, at.z), Game.player.facing, soil)
	_home.rpc_id(id, Game.p.house, "", "")
	_faith.rpc_id(id, Game.p.faith, "", "")
	tell_storm(id)

static func _wire(c: Dictionary) -> Dictionary:
	var worn := {}
	for s in c.equip: worn[s] = c.equip[s].id
	return {"name": c.name, "cls": c.cls, "variant": c.variant, "features": Doll.features(c.get("features")), "level": c.level, "worn": worn, "dyes": c.dyes, "hidden": c.hidden, "job": c.job, "flair": c.flair, "pet": c.pet, "aura": c.aura, "title": c.titled, "tag": c.tag}

func _welcome(id: int, c: Dictionary) -> void:
	crew[id] = _clean(c)
	var a := Ally.new(id, crew[id])
	allies[id] = a
	main.stage().add_child(a)
	Game.toast.emit(crew[id].name + " joined the party")
	Sfx.play("discover")
	changed.emit()

@rpc("authority", "call_remote", "reliable")
func _meet(id: int, c: Dictionary) -> void: if state in [JOINING, JOINED] and id != multiplayer.get_unique_id() and not crew.has(id): _welcome(id, c)

@rpc("authority", "call_remote", "reliable")
func _refuse(why: String) -> void:
	_tries = []
	state = OFF
	multiplayer.multiplayer_peer = null
	note = why.left(120)
	changed.emit()

@rpc("authority", "call_remote", "reliable")
func _come_in(map: String, at: Vector2, facing: float, earth: int) -> void:
	if state != JOINING or not WorldMap.exists(map): return
	soil = earth
	state = JOINED
	storm = []
	note = "You're in %s's party." % crew[1].name
	get_tree().paused = false
	changed.emit()
	main.travel(map, at + Vector2.from_angle(randf() * TAU) * 1.5, facing)

@rpc("any_peer", "call_remote", "reliable")
func _card(c: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not crew.has(id): return
	crew[id] = _clean(c)
	if allies.has(id): allies[id].dress(crew[id])
	changed.emit()

# ---------- Moving between maps ----------
var _leaving := false
## Someone stepped into a portal. The host counts down, then everyone goes.
func ask_travel(map: String, at: Vector2, facing: float) -> void:
	if guest(): _ask_travel.rpc_id(1, map, at, facing)
	else: _depart(map, at, facing, card().name)

@rpc("any_peer", "call_remote", "reliable")
func _ask_travel(map: String, at: Vector2, facing: float) -> void:
	var id := multiplayer.get_remote_sender_id()
	if hosting() and crew.has(id) and WorldMap.exists(map): _depart(map, at, facing, crew[id].name)

func _depart(map: String, at: Vector2, facing: float, who: String) -> void:
	if _leaving or main.crossing: return
	_leaving = true
	_all_aboard.rpc(who, map)
	_all_aboard(who, map)
	await get_tree().create_timer(3.0).timeout
	_leaving = false
	if not hosting(): return
	soil = randi()
	_travel.rpc(map, at, facing, soil)
	main.travel(map, at, facing)

@rpc("authority", "call_remote", "reliable")
func _all_aboard(who: String, map: String) -> void:
	if WorldMap.exists(map): Game.banner.emit(WorldMap.info(map).NAME + (", Tier %s" % Spoils.NUMERALS[int(map.get_slice(":", 1)) - 1] if ":" in map else ""), "%s is moving the party in 3 seconds" % who.left(16), Color("#e2c4ff"))
	Sfx.play("portal")

@rpc("authority", "call_remote", "reliable")
func _travel(map: String, at: Vector2, facing: float, earth: int) -> void:
	if guest() and WorldMap.exists(map): soil = earth
	if guest() and WorldMap.exists(map): main.travel(map, at + Vector2.from_angle(randf() * TAU) * 1.3, facing)

# ---------- Every tick ----------
func _process(delta: float) -> void:
	if state == JOINING:
		_try_left -= delta
		if _try_left <= 0: _next_try()
	for id in _strangers.keys():
		_strangers[id] -= delta
		if _strangers[id] <= 0:
			_strangers.erase(id)
			if hosting() and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id)

func _physics_process(_delta: float) -> void:
	if not on() or crew.is_empty() or not Game.playing or not Game.player or main.crossing: return
	_beat += 1
	var big := int(crew.size() > 3) # a big party gets word a little less often, to spare the host's connection
	if _beat % (3 + big) == 0: _me.rpc(Game.player.portrait())
	if hosting() and _beat % (4 + big) == 0: for id in allies: if allies[id].here: _send_mobs(id, big and _beat % 10 == 0)

@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _me(q: Array) -> void:
	var id := multiplayer.get_remote_sender_id()
	if allies.has(id) and q.size() == Ally.FIELDS: allies[id].hear(q)

# ---------- Monsters ----------
const MOB_BYTES := 30
const STATES := ["idle", "walk", "chase", "windup", "strike", "recover", "home", "drink", "spent"]
const POSES := ["idle", "move", "attack", "hurt", "drink", "spent"]

## `close` leaves out the distant ones, which a big party hears about half as often.
func _send_mobs(id: int, close := false) -> void:
	var at: Vector3 = allies[id].global_position
	var b := StreamPeerBuffer.new()
	var kinds := Monsters.ALL.keys()
	b.put_u8(WorldMap.names().find(WorldMap.id))
	for m in Game.mobs:
		if not m.alive() or Combat.flat_dist(m.global_position, at) > (30 if close else 72): continue
		b.put_u16(m.nid)
		b.put_u8(kinds.find(m.id))
		for v in [m.global_position.x, m.global_position.y, m.global_position.z]: b.put_float(v)
		b.put_u16(clampi(ceili(65535.0 * m.hp / m.def.hp), 1, 65535))
		b.put_u8(int(wrapf(m.facing, 0, TAU) / TAU * 255))
		b.put_u8(STATES.find(m.state))
		b.put_u8(maxi(0, POSES.find(m.doll.anim)))
		b.put_8(m.doll.fixed)
		b.put_u8(clampi(int(m.doll.rate * 40), 0, 255))
		b.put_u8(clampi(int(m.doll.position.y * 40), 0, 255))
		b.put_u8(clampi(int(m.grow * 80), 0, 255))
		b.put_u8(int(clampf(m.doll.flip / TAU, 0, 1) * 255))
		b.put_u8(int(m.buried()) | int(m.dormant()) << 1 | int(m.stun > 0) << 2 | int(m.warded > 0) << 3 | int(m.spurred > 0) << 4 | int(m.slow > 0) << 5 | int(m._hurt > 0) << 6 | int(m.superior) << 7)
		b.put_u8(int(clampf(m.noticing, 0, 1) * 255))
		b.put_u8(m.zone.get("spot", -1) + 1 if not m.zone.has("node") else Life.NODES.keys().find(m.zone.node) + 1) # which of a dungeon's own it is, for its name and its idols
		b.put_u16(m.ail_mask())
		if b.get_size() > 1150: # one packet's worth
			_mobs.rpc_id(id, b.data_array)
			b.clear()
			b.put_u8(WorldMap.names().find(WorldMap.id))
	if b.get_size() > 1: _mobs.rpc_id(id, b.data_array)

@rpc("authority", "call_remote", "unreliable", 2)
func _mobs(data: PackedByteArray) -> void:
	if not guest() or not Game.playing or main.crossing or not Game.player: return
	var b := StreamPeerBuffer.new()
	b.data_array = data
	var maps := WorldMap.names()
	if data.is_empty() or maps[mini(b.get_u8(), maps.size() - 1)] != WorldMap.id: return
	var kinds := Monsters.ALL.keys()
	while b.get_available_bytes() >= MOB_BYTES:
		var nid := b.get_u16()
		var kind := b.get_u8()
		var at := Vector3(b.get_float(), b.get_float(), b.get_float())
		var q := {"hp": b.get_u16() / 65535.0, "facing": b.get_u8() / 255.0 * TAU, "state": STATES[mini(b.get_u8(), STATES.size() - 1)], "pose": POSES[mini(b.get_u8(), POSES.size() - 1)], "frame": b.get_8(), "rate": b.get_u8() / 40.0, "air": b.get_u8() / 40.0, "grow": b.get_u8() / 80.0, "flip": b.get_u8() / 255.0 * TAU, "flags": b.get_u8(), "noticing": b.get_u8() / 255.0}
		var spot := b.get_u8()
		q.ails = b.get_u16()
		if kind >= kinds.size() or not at.is_finite(): continue
		if Time.get_ticks_msec() - _fallen.get(nid, -9999) < 1500: continue
		var m := mob(nid)
		if m and m.id != kinds[kind]:
			Game.mobs.erase(m)
			m.queue_free()
			m = null
		if m == null: m = Mob.mirror(kinds[kind], nid, at, spot)
		m.follow(at, q)

func mob(nid: int) -> Mob:
	for m in Game.mobs: if m.nid == nid: return m
	return null

## You hit one of the host's monsters.
func strike(m: Mob, n: int, a: float, knock: float, stun: float, slow: float, marks := {}) -> void: _hit.rpc_id(1, m.nid, n, a, knock, stun, slow, marks)

@rpc("any_peer", "call_remote", "reliable")
func _hit(nid: int, n: int, a: float, knock: float, stun: float, slow: float, marks: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	var m := mob(nid)
	if not hosting() or not allies.has(id) or m == null or not m.hittable() or n < 1 or not is_finite(a + knock + stun + slow): return
	var left := {}
	for e in marks: if (Gems.ELEMENTS.has(e) or e in ["expose", "spread", "ripen", "wound"]) and marks[e] is float and is_finite(marks[e]): left[e] = clampf(marks[e], 0, n * 2)
	speak("mob", m.global_position, func():
		if m.evades(a): return
		m.blame(allies[id])
		m.damage(n, a, clampf(knock, 0, 30), clampf(stun, 0, 10), clampf(slow, 0, 20), left))

## Runs `fn` as a hero or monster at `at`.
func speak(who: String, at: Vector3, fn: Callable) -> void:
	var was := voice
	var there := mouth
	voice = who
	mouth = at
	fn.call()
	voice = was
	mouth = there

## The same, for something with an answer.
func speak_for(at: Vector3, fn: Callable) -> bool:
	var out := [false]
	speak("hero", at, func(): out[0] = fn.call())
	return out[0]

# ---------- Dungeons ----------
func _delve() -> Delve: return Game.delve if Game.world and not main.crossing else null
@rpc("authority", "call_remote", "reliable")
func _flag(flag: String, v: Variant) -> void: if guest() and _delve(): _delve().note(flag, v)
## A friend pulled, hit, lit or fell into something. The host works out what comes of it.
@rpc("any_peer", "call_remote", "reliable")
func _touch(id: String, how: String) -> void:
	var who := multiplayer.get_remote_sender_id()
	if hosting() and allies.has(who) and allies[who].here and _delve(): speak("mob", allies[who].global_position, func(): _delve().touch(id, how.left(8)))
## Asks the host how things stand in here, until it answers.
func ask_delve() -> void:
	var where := Game.world
	_told = false
	while guest() and Game.world == where and not _told:
		_ask_delve.rpc_id(1, WorldMap.id)
		await get_tree().create_timer(1.0).timeout
var _told := false
@rpc("any_peer", "call_remote", "reliable")
func _ask_delve(which: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if hosting() and crew.has(id) and WorldMap.id == which and _delve(): _story.rpc_id(id, which, _delve().flags, _delve().clock)
@rpc("authority", "call_remote", "reliable")
func _story(which: String, flags: Dictionary, clock: float) -> void:
	if not guest() or WorldMap.id != which or not _delve(): return
	_told = true
	_delve().catch_up(flags, clock)

var _fallen := {}                ## monster number -> when it fell, so a late packet can't raise it
func slain(m: Mob) -> void: if hosting(): _slain.rpc(m.nid, m.id, m.global_position, m.superior, m.helpers.keys(), m.zone.get("node", ""))
@rpc("authority", "call_remote", "reliable")
func _slain(nid: int, id: String, at: Vector3, superior: bool, helpers: Array, node: String) -> void:
	if not guest() or not Monsters.ALL.has(id) or not Game.player or (node and not Life.NODES.has(node)): return
	_fallen[nid] = Time.get_ticks_msec()
	var m := mob(nid)
	if m: m.drop_dead()
	if not main.crossing: share(id, at, superior, multiplayer.get_unique_id() in helpers, node)
	if Monsters.ALL[id].has("boss"): Game.boss_slain.emit(id)

## Your part in a kill: EXP if you're anywhere near, loot if you're close, and mastery only if you laid a hand on it.
func share(id: String, at: Vector3, superior: bool, helped: bool, node := "") -> void:
	var far := Combat.flat_dist(Game.player.global_position, at)
	if far < NEAR or helped: Mob.spoils(id, at, superior, helped, far < LOOT, node)

## Something you were working on gets up. The host runs it, like every monster.
func rouse(kind: String, at: Vector3) -> void:
	if guest(): _rouse.rpc_id(1, WorldMap.id, kind, at)
	else: Mob.rise(kind, at)
@rpc("any_peer", "call_remote", "reliable")
func _rouse(where: String, kind: String, at: Vector3) -> void:
	if hosting() and crew.has(multiplayer.get_remote_sender_id()) and where == WorldMap.id and Life.NODES.has(kind) and at.is_finite() and not main.crossing and Game.player: Mob.rise(kind, at)
## You broke a piece off one while it was down.
func carve(m: Mob) -> void:
	if guest(): _carve.rpc_id(1, m.nid)
	else: m.carved()
@rpc("any_peer", "call_remote", "reliable")
func _carve(nid: int) -> void:
	var m := mob(nid)
	if hosting() and m and crew.has(multiplayer.get_remote_sender_id()): speak("mob", m.global_position, m.carved)

# ---------- What grows and what's buried ----------
# Everyone works out the same places from the same numbers. After that, the party only has to hear which ones are used up.
# The host alone decides where new dig spots turn up.
var soil := 0                    ## changes with every trip, so a mine is never laid out the same way twice
var _sown := false
func took(key: String, sec: float, from: Vector3, better := false) -> void: if on() and key: _took.rpc(WorldMap.id, key, sec, from, better)
@rpc("any_peer", "call_remote", "reliable")
func _took(where: String, key: String, sec: float, from: Vector3, better: bool) -> void:
	if not crew.has(multiplayer.get_remote_sender_id()) or where != WorldMap.id or not Game.world or main.crossing or not is_finite(sec) or not from.is_finite(): return
	var n := Game.world.patch(key)
	if n == null or not n.ready_to_use: return
	if Game.player and Game.player.act.get("node") == n: # you were both at it, so you both get something
		Game.player.act = {}
		n.reward()
	n.use_up(clampf(sec, 1, 600), from, better)
func moved(key: String, to: Vector3, better: bool) -> void: if hosting(): _moved.rpc(WorldMap.id, key, to, better)
@rpc("authority", "call_remote", "reliable")
func _moved(where: String, key: String, to: Vector3, better: bool) -> void:
	if guest() and where == WorldMap.id and Game.world and not main.crossing and to.is_finite() and Game.world.patch(key) is DigSpot: Game.world.patch(key).settle(to, better)
## Asks the host what's been used up here already, until it answers.
func ask_soil() -> void:
	var where := Game.world
	_sown = false
	while guest() and Game.world == where and not _sown:
		_ask_soil.rpc_id(1, WorldMap.id)
		await get_tree().create_timer(1.0).timeout
@rpc("any_peer", "call_remote", "reliable")
func _ask_soil(which: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not hosting() or not crew.has(id) or WorldMap.id != which or main.crossing or not Game.playing: return
	var spent := {}
	var dug := {}
	var fine := []
	for t in Game.things:
		if not (t is GatherNode or t is DigSpot) or not t.key: continue
		if t is DigSpot: dug[t.key] = t.position
		if t.rich if t.ready_to_use or t is DigSpot else t._next == 1: fine.append(t.key)
		if not t.ready_to_use: spent[t.key] = maxf(1.0, t.back_at - Game.time)
	_sow.rpc_id(id, which, spent, dug, fine)
@rpc("authority", "call_remote", "reliable")
func _sow(which: String, spent: Dictionary, dug: Dictionary, fine: Array) -> void:
	if not guest() or WorldMap.id != which or not Game.world or main.crossing: return
	_sown = true
	for k in dug: if k is String and dug[k] is Vector3 and dug[k].is_finite() and Game.world.patch(k) is DigSpot: Game.world.patch(k).settle(dug[k], k in fine)
	for t in Game.things: if t is GatherNode and not t.ready_to_use and not spent.has(t.key): t.reset()
	for t in Game.things: if t is GatherNode and t.key and t.ready_to_use and t.rich != (t.key in fine): t.enrich(not t.rich)
	for k in spent:
		if not k is String or not spent[k] is float: continue
		var n := Game.world.patch(k)
		if n and n.ready_to_use: n.use_up(clampf(spent[k], 1, 600), Vector3.INF, k in fine)

# ---------- The house ----------
var home := {}                   ## the host's house, while you're in their party
## Hands something in for a project. It's the host's house, so their computer does the sums and sends back whatever was too much.
func build(key: String, gift: Dictionary) -> void:
	var xp := House.lesson(gift)
	if xp: Hero.gain_life("carpentry", xp)
	if guest(): _build.rpc_id(1, key, gift)
	else: _keep(House.receive(key, gift), key, card().name)
	Game.save()
func _keep(back: Dictionary, key: String, who: String) -> void:
	_refund(back)
	show_home(key if House.finished(key) else "", who)
@rpc("any_peer", "call_remote", "reliable")
func _build(key: String, gift: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not hosting() or not crew.has(id) or House.plan(key).is_empty(): return
	var fine := {}
	for k in gift: if gift[k] is int and gift[k] > 0 and (str(k) == "coins" or Items.ALL.has(str(k))): fine[str(k)] = gift[k]
	var back := House.receive(key, fine)
	if back: _change.rpc_id(id, back)
	show_home(key if House.finished(key) else "", crew[id].name)
	Game.save()
@rpc("authority", "call_remote", "reliable")
func _change(back: Dictionary) -> void: if guest(): _refund(back)
func _refund(back: Dictionary) -> void:
	for id in back:
		if not back[id] is int or back[id] <= 0: continue
		if id == "coins": Game.p.coins += back[id]
		elif Items.ALL.has(id) and not Hero.add_item(id, back[id]) and Game.player: Loot.drop(id, back[id], Game.player.global_position)
## Everyone sees the house as it now is. `done` is a project that was just finished, if one was.
func show_home(done := "", who := "") -> void:
	_see_home()
	if done: _cheer(done, who)
	if hosting(): _home.rpc(Game.p.house, done, who)
@rpc("authority", "call_remote", "reliable")
func _home(h: Dictionary, done: String, who: String) -> void:
	if state not in [JOINING, JOINED]: return
	home = House.clean(h)
	_see_home()
	if done and not House.plan(done).is_empty(): _cheer(done, who.left(16))
func _see_home() -> void:
	if Game.world and Game.world.home and Game.world.is_inside_tree(): Game.world.home.refresh()
	changed.emit()
func _cheer(done: String, who: String) -> void:
	Sfx.play("level")
	Game.banner.emit(House.plan(done).name, "Finished%s" % (", and %s brought the last of it" % who if on() and who else ""), Color("#ffd98a"))

# ---------- The gods ----------
var faith := {"gods": {}, "donors": {}} ## the host's, while you're in their party
## Coins for a god. They're already out of your purse. The host's computer adds them up and sends back any that weren't needed.
func worship(god: String, n: int) -> void:
	if guest(): _worship.rpc_id(1, god, n)
	else: _accept(god, n, card().name)
	Game.save()
func _accept(god: String, n: int, who: String) -> int:
	var r := Worship.receive(god, n, who)
	if hosting(): _faith.rpc(Game.p.faith, god if r.tier else "", who)
	_feel_faith(god if r.tier else "", who)
	return r.back
@rpc("any_peer", "call_remote", "reliable")
func _worship(god: String, n: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not hosting() or not crew.has(id) or not Worship.GODS.has(god) or n <= 0: return
	var back := _accept(god, mini(n, 1000000000), crew[id].name)
	if back: _change.rpc_id(id, {"coins": back})
	Game.save()
@rpc("authority", "call_remote", "reliable")
func _faith(f: Dictionary, god: String, who: String) -> void:
	if state not in [JOINING, JOINED]: return
	faith = Worship.clean(f)
	_feel_faith(god if Worship.GODS.has(god) else "", who.left(16))
## Everyone's stats follow the gods. `god` is one that just rose.
func _feel_faith(god := "", who := "") -> void:
	if Game.p.has("cls"): Hero.changed()
	Game.faith_changed.emit()
	changed.emit()
	if not god: return
	var t := Worship.tier(god)
	var new := t % Worship.STEP == 0
	Sfx.play("discover" if new else "rank")
	Game.banner.emit("%s, tier %d" % [Worship.GODS[god].name, t], "%s for everyone%s%s" % [Worship.at(god, t), ", thanks to " + who if on() and who else "", ". New banners are up" if new else ""], Color(Worship.GODS[god].ink))

func returned(id: String) -> void: if hosting(): _returned.rpc(id)
@rpc("authority", "call_remote", "reliable")
func _returned(id: String) -> void: if Monsters.ALL.has(id): Game.boss_returned.emit(id)

## A Cleric's help, for you and every friend close enough. heal: `n` is a share of the caster's health `of`. blessing: `n` is seconds.
func aid(what: String, at: Vector3, reach: float, n: float, of: float) -> void:
	_receive(what, at, reach, n, of)
	if on(): _aid.rpc(what, at, reach, n, of)
@rpc("any_peer", "call_remote", "reliable")
func _aid(what: String, at: Vector3, reach: float, n: float, of: float) -> void:
	if crew.has(multiplayer.get_remote_sender_id()) and at.is_finite() and is_finite(reach + n + of) and not main.crossing: _receive(what, at, minf(reach, 20), n, of)
func _receive(what: String, at: Vector3, reach: float, n: float, of: float) -> void:
	var p := Game.player
	if not Game.playing or not p or p.dead > 0 or Combat.flat_dist(p.global_position, at) > reach: return
	match what:
		"heal":
			var was: float = Game.p.hp
			p.mend(clampf(n, 0, 1.5) * maxf(minf(of, Game.stats.hp), Game.stats.hp * 0.6))
			Game.pop(p.global_position + Vector3.UP * 2.1, "+%d" % roundi(Game.p.hp - was), Color("#7ee08a"), 1.1)
		"blessing": p.grant("blessing", clampf(n, 0, 60))
	speak("hero", p.global_position, func(): Game.fx.burst(p.global_position + Vector3.UP * 0.8, ["#fff0a8", "#9aff9a"], 14, {"grav": -3.0, "speed": 1.4, "up": 2.5}))

## Monsters nearby lose track of this hero.
func forget(who: Node3D) -> void:
	if guest(): return _forget.rpc_id(1)
	for m in Game.mobs:
		if m.foe != who or not m.fighting() or m.def.has("boss"): continue
		m._blamed = null
		m._seen = -99.0
		m.calm()
@rpc("any_peer", "call_remote", "reliable")
func _forget() -> void:
	var id := multiplayer.get_remote_sender_id()
	if hosting() and allies.has(id): forget(allies[id])

## A blast on the ground. Everyone checks their own feet, so what you see is what hits you.
func zone(kind: String, at: Vector3, size: float, dmg: float, level: int, facing := 0.0, elem := "") -> void:
	Mob.zone_hits(kind, at, size, dmg, level, facing, elem)
	if hosting(): _zone.rpc(kind, at, size, dmg, level, facing, elem)
@rpc("authority", "call_remote", "reliable")
func _zone(kind: String, at: Vector3, size: float, dmg: float, level: int, facing: float, elem: String) -> void:
	if guest() and not main.crossing: Mob.zone_hits(kind, at, size, dmg, level, facing, elem)

@rpc("authority", "call_remote", "reliable")
func _blow(dmg: float, from: Vector3, level: int, elem: String) -> void: if guest() and Game.player and not main.crossing: Game.player.hurt(dmg, from, level, elem)

# ---------- Sights and sounds ----------
const PRIVATE := ["inlay","unseat","socket","deny", "click", "coin", "pickup", "rank", "level", "equip", "upgrade", "rare"]
## Passes an effect on to everyone else, if a hero or monster made it.
func tell(what: String, args: Array, sure := false) -> void:
	if voice == "" or not on() or crew.is_empty(): return
	if voice == "mob" and guest(): return
	if voice == "hero" and what in ["shake", "pop", "banner"]: return # numbers over your own head are yours
	if what == "burst" and args[2] < 4: return # dust from footsteps
	if sure: _show_sure.rpc(what, args, mouth)
	else: _show.rpc(what, args, mouth)

@rpc("any_peer", "call_remote", "unreliable", 3)
func _show(what: String, args: Array, at: Vector3) -> void: _perform(what, args, at)
@rpc("any_peer", "call_remote", "reliable", 4)
func _show_sure(what: String, args: Array, at: Vector3) -> void: _perform(what, args, at)

func _perform(what: String, args: Array, at: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not crew.has(id) or not Game.playing or not Game.player or main.crossing or not allies.has(id) or not allies[id].here: return
	var far := Combat.flat_dist(Game.player.global_position, at)
	if far > 70: return
	match what:
		"sound": if args.size() == 1 and args[0] is String and args[0].is_valid_identifier(): Sfx.play(args[0], -far * 0.6 - 3.0)
		"shake": if far < 25 and args.size() == 1: Game.add_shake(clampf(args[0], 0, 0.7) * (1 - far / 25))
		"pop": if args.size() == 4: Game.pop(args[0], args[1], args[2], args[3])
		"banner": if args.size() == 3 and id == 1: Game.banner.emit(args[0], args[1], args[2])
		"shot":
			if args.size() == 4 and args[0] is String and Shot.LOOKS.has(args[0]) and args[3] is Dictionary:
				if id != 1: args[3].erase("foe")
				if not args[3].has("foe"): args[3].ghost = true
				Shot.fire(args[0], args[1], args[2], args[3])
		"weave": if args.size() == 5 and args[0] is String and Weave.KINDS.has(args[0]) and args[1] is Vector3 and args[1].is_finite() and args[2] is float and args[3] is Array and args[4] is Dictionary: Weave.show_friend(args[0], args[1], args[2], args[3], allies[id], args[4])
		"ranger":
			if args.size()==3 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]):
				Game.fx.ranger(args[0],args[1],args[2])
		"pirate":
			if args.size()==4 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is int:
				Game.fx.pirate(args[0],args[1],args[2],clampi(args[3],0,120),false)
		"alpha":
			if id == 1 and args.size() == 5 and args[0] is String and args[0].trim_suffix("_hit") in Fx.AlphaArt.MOVES and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is float and args[3] >= 0 and args[3] <= 16 and args[4] is float and args[4] > 0 and args[4] <= 2:
				Game.fx.alpha(args[0], args[1], args[2], args[3], args[4], false)
		"band":
			if id==1 and args.size()==5 and args[0] is int and args[1] is String and (args[1] in Fx.Sandband.ATTACHED or args[1] in Fx.Sandband.FIXED) and args[2] is Vector3 and args[2].is_finite() and args[3] is float and args[3]>0 and args[3]<=2 and args[4] is float and args[4]>=0 and args[4]<=4:
				var member := mob(args[0])
				if member: Game.fx.band(member,args[1],args[2],args[3],args[4],false)
		"desert":
			if id==1 and args.size()==6 and args[0] is int and args[1] is String and args[1] in Fx.DesertArt.FORMS and args[2] is Vector3 and args[2].is_finite() and args[3] is float and is_finite(args[3]) and args[4] is float and args[4]>=0 and args[4]<=10 and args[5] is float and args[5]>0 and args[5]<=2:
				var beast := mob(args[0])
				if beast and beast.id in ["vulture","cactoid"]: Game.fx.desert(beast,args[1],args[2],args[3],args[4],args[5],false)
		"jade":
			if id == 1 and args.size() == 7 and args[0] is String and args[0] in Fx.JadeArt.KINDS and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is float and args[3] >= 0 and args[3] <= 40 and args[4] is float and args[4] > 0 and args[4] <= 6 and args[5] is String and args[6] is Vector3 and args[6].is_finite():
				Game.fx.jade(args[0], args[1], args[2], args[3], args[4], args[5], args[6], false)
		"worm":
			if id == 1 and args.size()==4 and args[0] is String and args[0] in Fx.WormArt.KINDS and args[1] is Vector3 and args[1].is_finite() and args[2] is float and args[2]>=0 and args[2]<=6 and args[3] is float and args[3]>0 and args[3]<=2:
				Game.fx.worm(args[0], args[1], args[2], args[3], false)
		"warren":
			if id == 1 and args.size()==4 and args[0] is int and args[1] is String and args[1] in Fx.WarrenArt.KINDS and args[2] is float and args[2]>0 and args[2]<=3.2 and args[3] is Vector3 and args[3].is_finite():
				var chief := mob(args[0])
				if chief: Game.fx.warren(chief, args[1], args[2], args[3], false)
		"warlord_slam":
			if id == 1 and args.size() == 2 and args[0] is Vector3 and args[0].is_finite() and args[1] is float and args[1] > 0 and args[1] <= 2:
				Game.fx.warlord_slam(args[0], args[1], false)
		"warlord":
			if id == 1 and args.size() == 3 and args[0] is int and args[1] is String and args[1] in Fx.WarlordArt.KINDS and args[2] is float and args[2] > 0 and args[2] <= 3.2:
				var boss := mob(args[0])
				if boss: Game.fx.warlord(boss, args[1], args[2], false)
		"sphinx":
			if id == 1 and args.size() == 5 and args[0] is String and args[0] in Fx.SphinxArt.MOVES and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is float and args[3] >= 0 and args[3] <= 16 and args[4] is float and args[4] > 0 and args[4] <= 2:
				Game.fx.sphinx(args[0], args[1], args[2], args[3], args[4], false)
		"starter":
			if args.size()==3 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]):
				Game.fx.starter(args[0],args[1],args[2],false)
		"movement":
			if args.size()==3 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]):
				Game.fx.movement(args[0],args[1],args[2],allies[id])
		"mage":
			if args.size()==4 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is Vector3 and args[3].is_finite():
				Game.fx.mage(args[0],args[1],args[2],args[3].clamp(Vector3.ONE*.5,Vector3.ONE*3))
		"thief":
			if args.size()==4 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is int:
				Game.fx.thief(args[0],args[1],args[2],clampi(args[3],0,7),allies[id])
		"fighter":
			if args.size() == 4 and args[0] is String and args[1] is Vector3 and args[1].is_finite() and args[2] is float and is_finite(args[2]) and args[3] is int:
				Game.fx.fighter(args[0],args[1],args[2],clampi(args[3],0,7),allies[id])
		"anchor", "warn", "bolt", "burst", "arc", "swing", "eruption", "impact", "motes": Game.fx.callv(what, args)

# ---------- Weather ----------
func tell_storm(id := 0) -> void:
	if not hosting() or not Game.world or not Game.world.weather: return
	var w := Game.world.weather
	if id: _storm.rpc_id(id, w.blowing, w.wind)
	else: _storm.rpc(w.blowing, w.wind)
var storm := []  ## [blowing, wind] from the host, picked up once the map is ready
@rpc("authority", "call_remote", "reliable")
func _storm(blowing: bool, wind: Vector3) -> void:
	storm = [blowing, wind]
	if Game.world and Game.world.weather and not main.crossing: Game.world.weather.obey(blowing, wind)
