extends Node
## What you can do with the people in your party besides fight beside them: follow, trade, look at each other's gear, hi-five and hug.
## Nothing here goes through the host's world. Two players talk to each other, and each computer only ever touches its own bag.
signal changed
const PATIENCE := 15.0           ## seconds an offer stands
const EMOTES := {"five": {"name": "Hi-five", "ask": "wants a hi-five", "gap": 0.95}, "hug": {"name": "Hug", "ask": "wants a hug", "gap": 0.5}}
const MOST := 24                 ## stacks on one side of a trade

var following := 0               ## who you're trailing after, or 0
var asked := {}                  ## peer -> {"what", "until"}: what you've offered someone
var asking := {}                 ## the same, for what they've offered you
var trade := {}                  ## the trade you're in: see `_begin`
var seen := {}                   ## peer -> their gear and stats, once they've answered a look
var _now := 0.0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	Net.changed.connect(_who_left)
func _process(delta: float) -> void: _now += delta

func name_of(peer: int) -> String: return Net.crew[peer].name if Net.crew.has(peer) else "Somebody"
func wants(peer: int) -> String: return asking[peer].what if asking.has(peer) and asking[peer].until > _now else ""
func waiting(peer: int) -> String: return asked[peer].what if asked.has(peer) and asked[peer].until > _now else ""
func _who_left() -> void:
	if following and not Net.allies.has(following): following = 0
	if trade and not Net.crew.has(trade.peer): _over("%s left" % trade.name)
	for d in [asking, asked, seen]: for id in d.keys(): if not Net.crew.has(id): d.erase(id)

# ---------- Following ----------
func follow(peer: int) -> void:
	following = 0 if following == peer else peer
	Game.toast.emit("Following %s. Move to stop" % name_of(peer) if following else "You stop following")
	changed.emit()
## Which way to walk to keep up with them, or null if you're close enough. Player.wish asks.
func heading(p: Player) -> Variant:
	var a: Ally = Net.allies.get(following)
	if a == null or not a.here:
		following = 0
		return null
	var far := Combat.flat_dist(p.global_position, a.global_position)
	if far > 60:
		following = 0
		Game.toast.emit("You lost sight of them")
		return null
	return Combat.angle_to(p.global_position, a.global_position) if far > (1.9 if p.velocity.length() > 1 else 2.8) else null

# ---------- Asking ----------
## Offers a hi-five, a hug or a trade. If they've already offered the same, it's on.
func ask(peer: int, what: String) -> void:
	if not Net.allies.has(peer) or trade: return
	var a: Ally = Net.allies[peer]
	if not a.here or Combat.flat_dist(a.global_position, Game.player.global_position) > 9.0:
		Game.toast.emit("%s is too far away" % name_of(peer))
		return
	if wants(peer) == what:
		asking.erase(peer)
		asked.erase(peer)
		_agree.rpc_id(peer, what)
		_start(peer, what)
		return
	asked[peer] = {"what": what, "until": _now + PATIENCE}
	_ask.rpc_id(peer, what)
	Game.toast.emit("You offer %s %s" % [name_of(peer), {"five": "a hi-five", "hug": "a hug", "trade": "a trade"}[what]])
	changed.emit()

func _known() -> int:
	var id := multiplayer.get_remote_sender_id()
	return id if Net.on() and Net.crew.has(id) and Game.playing else 0

@rpc("any_peer", "call_remote", "reliable")
func _ask(what: String) -> void:
	var id := _known()
	if not id or not (what == "trade" or EMOTES.has(what)): return
	asking[id] = {"what": what, "until": _now + PATIENCE}
	Sfx.play("discover")
	Game.toast.emit("%s %s. Walk up and press F" % [name_of(id), "wants to trade" if what == "trade" else EMOTES[what].ask])
	changed.emit()
@rpc("any_peer", "call_remote", "reliable")
func _agree(what: String) -> void:
	var id := _known()
	if not id or not asked.has(id) or asked[id].what != what: return # only if we really did ask
	asked.erase(id)
	_start(id, what)
func _start(peer: int, what: String) -> void:
	if what == "trade": _begin(peer)
	elif Net.allies.has(peer): Game.player.embrace(what, Net.allies[peer])
	changed.emit()

# ---------- A look at someone ----------
func look(peer: int) -> void: if Net.crew.has(peer): _look.rpc_id(peer)
@rpc("any_peer", "call_remote", "reliable")
func _look() -> void:
	var id := _known()
	if id: _shown.rpc_id(id, mirror())
## Your gear and stats, for somebody else to read.
func mirror() -> Dictionary:
	var p := Game.p
	var gear := {}
	for s in p.equip: if p.equip[s]: gear[s] = _stack(p.equip[s], 1)
	var stats := {}
	for k in Game.stats: stats[k] = float(Game.stats[k])
	return {"gear": gear, "stats": stats, "skills": p.life.keys().reduce(func(d, k): d[k] = p.life[k].lv; return d, {}), "clears": [p.delves.get("warren", {}).get("clears", 0), p.delves.get("tomb", {}).get("clears", 0)]}
@rpc("any_peer", "call_remote", "reliable")
func _shown(d: Dictionary) -> void:
	var id := _known()
	if not id: return
	var out := {"gear": {}, "stats": {}, "skills": {}, "clears": [0, 0]}
	if d.get("gear") is Dictionary: for s in d.gear: if Items.SLOTS.has(s):
		var it := _clean(d.gear[s])
		if it and Items.ALL[it.id].tab == "equipment": out.gear[s] = it
	if d.get("stats") is Dictionary: for k in Stats.ALL: if d.stats.get(k) is float and is_finite(d.stats[k]): out.stats[k] = d.stats[k]
	if d.get("skills") is Dictionary: for k in Life.ALL: if d.skills.get(k) is int: out.skills[k] = clampi(d.skills[k], 1, 999)
	if d.get("clears") is Array and d.clears.size() == 2: for i in 2: if d.clears[i] is int: out.clears[i] = maxi(0, d.clears[i])
	seen[id] = out
	changed.emit()

# ---------- Trading ----------
## Both sides lay out what they'd give. Each presses Accept, then both see it all once more and press Confirm. Any change along the
## way takes back everyone's word. The player with the lower number settles it, so it can't go through on one side only:
## once you've confirmed, only their answer or their leaving ends it.
func _begin(peer: int) -> void:
	trade = {"peer": peer, "name": name_of(peer), "mine": {"items": [], "coins": 0}, "theirs": {"items": [], "coins": 0}, "rev": 0, "their_rev": 0, "ok": 0, "their_ok": 0, "stage": 1, "note": ""}
	following = 0
	Game.met.emit(-peer) # a minus means straight to the trade
func settles() -> bool: return multiplayer.get_unique_id() < trade.peer
## You've confirmed, and it's theirs to finish.
func locked() -> bool: return trade and trade.stage == 2 and trade.ok == 2 and not settles()

static func _stack(b: Dictionary, n: int) -> Dictionary:
	var out := {"id": b.id, "n": n, "plus": b.get("plus", 0)}
	if b.get("gems", []): out.gems = b.gems.duplicate(true)
	return out
## Never trust what comes down the wire: a made-up item would break the bag it lands in.
static func _clean(q: Variant) -> Dictionary:
	if not q is Dictionary or not q.get("id") is String or not Items.ALL.has(q.id) or not q.get("n") is int or not q.get("plus") is int: return {}
	var out := {"id": q.id, "n": clampi(q.n, 1, 99999), "plus": clampi(q.plus, 0, Items.MAX_PLUS)}
	if q.get("gems") is Array and q.gems and Items.ALL[q.id].tab == "equipment":
		var gems := []
		for g in q.gems.slice(0, Gems.SOCKETS):
			if g is Dictionary and g.is_empty(): gems.append({})
			elif g is Dictionary and g.get("id") is String and Items.ALL.has(g.id) and Gems.is_cut(g.id) and g.get("plus") is int: gems.append({"id": g.id, "plus": clampi(g.plus, 0, 9)})
		if gems: out.gems = gems
	return out

## Puts `n` of a bag stack on the table. Negative takes them back.
func put(b: Dictionary, n: int) -> void:
	if not trade or locked(): return
	var held: Variant = Hero.find(b)
	var had: Array = trade.mine.items.filter(func(q): return Hero.same(q, b))
	var now: int = clampi((had[0].n if had else 0) + n, 0, held.n if held else 0)
	if had: trade.mine.items.erase(had[0])
	if now > 0 and trade.mine.items.size() < MOST: trade.mine.items.append(_stack(b, now))
	_changed_mind()
func put_coins(n: int) -> void:
	if not trade or locked(): return
	trade.mine.coins = clampi(n, 0, Game.p.coins)
	_changed_mind()
func _changed_mind() -> void:
	trade.rev += 1
	trade.ok = 0
	trade.their_ok = 0
	trade.stage = 1
	trade.note = ""
	_offer.rpc_id(trade.peer, trade.mine.items, trade.mine.coins, trade.rev)
	changed.emit()
@rpc("any_peer", "call_remote", "reliable")
func _offer(items: Array, coins: int, rev: int) -> void:
	if not trade or _known() != trade.peer: return
	if locked(): return # they can't have: see `put`. An honest copy never sends this
	trade.theirs = {"items": items.slice(0, MOST).map(_clean).filter(func(q): return not q.is_empty()), "coins": maxi(0, coins)}
	trade.their_rev = rev
	trade.ok = 0
	trade.their_ok = 0
	trade.stage = 1
	trade.note = "%s changed their offer" % trade.name
	changed.emit()

## Why it can't go ahead on your side, or "".
func block() -> String:
	if trade.mine.coins > Game.p.coins: return "You don't have that many coins"
	for q in trade.mine.items:
		var b: Variant = Hero.find(q)
		if b == null or b.n < q.n: return "You don't have the %s any more" % Items.ALL[q.id].name
	var need := {}
	for q in trade.theirs.items: if Hero.find(q) == null: need[Items.ALL[q.id].tab] = need.get(Items.ALL[q.id].tab, 0) + 1
	for q in trade.mine.items: if Hero.find(q).n == q.n: need[Items.ALL[q.id].tab] = need.get(Items.ALL[q.id].tab, 0) - 1
	for tab in need: if not tab in Items.LOOSE and Hero.used(tab) + need[tab] > Hero.BAG_SLOTS: return "Your %s tab is too full for that" % Items.TABS[tab].to_lower()
	return ""
func accept() -> void:
	if not trade or trade.ok >= trade.stage: return
	trade.note = block()
	if trade.note:
		Sfx.play("deny")
		changed.emit()
		return
	trade.ok = trade.stage
	_okay.rpc_id(trade.peer, trade.stage, trade.rev, trade.their_rev)
	Sfx.play("click")
	_step()
@rpc("any_peer", "call_remote", "reliable")
func _okay(stage: int, theirs: int, mine: int) -> void:
	if not trade or _known() != trade.peer or theirs != trade.their_rev or mine != trade.rev: return # said yes to something else
	trade.their_ok = clampi(stage, 1, 2)
	_step()
func _step() -> void:
	if trade.stage == 1 and trade.ok >= 1 and trade.their_ok >= 1: trade.stage = 2
	if trade.stage == 2 and trade.ok == 2 and trade.their_ok == 2 and settles():
		if block(): return cancel()
		_done.rpc_id(trade.peer, trade.their_rev, trade.rev)
		_swap()
		return
	changed.emit()
@rpc("any_peer", "call_remote", "reliable")
func _done(mine: int, theirs: int) -> void:
	if trade and _known() == trade.peer and locked() and mine == trade.rev and theirs == trade.their_rev: _swap()
func _swap() -> void:
	var t := trade
	trade = {}
	for q in t.mine.items: Hero.remove_item(q, q.n)
	Game.p.coins += t.theirs.coins - t.mine.coins
	for q in t.theirs.items:
		if Hero.add_item(q.id, q.n, q.plus, q.get("gems", [])): Game.looted.emit(q.id, q.n)
		else: Game.p.bag.append(q) # a full tab is no reason to lose anything
	Sfx.play("coin")
	Game.toast.emit("You traded with %s" % t.name)
	Game.save()
	changed.emit()
## Walks away from the table. Not once you've confirmed and it's in their hands.
func cancel() -> void:
	if not trade or locked(): return
	_cancelled.rpc_id(trade.peer)
	_over("")
@rpc("any_peer", "call_remote", "reliable")
func _cancelled() -> void: if trade and _known() == trade.peer: _over("%s called off the trade" % trade.name)
func _over(why: String) -> void:
	trade = {}
	if why: Game.toast.emit(why)
	changed.emit()
func forget_all() -> void:
	trade = {}
	following = 0
	asked.clear()
	asking.clear()
	seen.clear()
	changed.emit()
