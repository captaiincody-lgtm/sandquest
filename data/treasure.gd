class_name Treasure
## The rare drop table every ordinary monster shares, on top of its own drops. Bosses don't roll on it.
const CHANCE := 1.0 / 45.0        ## per kill, for one pick from TABLE. Gems roll on their own: see Gems.MOB
const TABLE := [ # [item, weight out of 100]
	["purse_tiny", 54.0], ["purse_small", 31.0], ["purse_moderate", 11.4], ["purse_big", 3.1], ["purse_huge", 0.5],
]
const ELIXIR := 1.0 / 5000.0      ## per kill, for a permanent stat. Which one is an even roll

static func elixirs() -> Array: return Items.ALL.keys().filter(func(k): return Items.ALL[k].has("elixir"))

## What this kill turns up: item ids, usually none. `luck` multiplies every chance.
static func roll(luck := 1.0) -> Array:
	var out := []
	if randf() < CHANCE * luck: out.append(pick())
	if randf() < ELIXIR * luck: out.append(elixirs().pick_random())
	return out

static func pick() -> String:
	var r := randf() * total()
	for q: Array in TABLE:
		r -= q[1]
		if r <= 0: return q[0]
	return TABLE[0][0]
static func total() -> float: return TABLE.reduce(func(t, q): return t + q[1], 0.0)
## "1 in N" kills.
static func odds(id: String) -> int:
	for q: Array in TABLE: if q[0] == id: return roundi(total() / q[1] / CHANCE)
	return roundi(elixirs().size() / ELIXIR)
