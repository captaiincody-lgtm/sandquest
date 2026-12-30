class_name Coins
## Money is one whole number of copper. Each tier is worth 100 of the one before it.
const TIERS := ["Copper", "Silver", "Gold", "Platinum", "Mithral", "Adam", "Dragon"]

## "2 gold, 14 silver"
static func text(n: int) -> String: return ", ".join(split(n).slice(0, 2).map(func(q): return "%d %s" % [q[1], TIERS[q[0]].to_lower()]))

## Largest tier first: [[tier, amount], ...]
static func split(n: int) -> Array:
	var out := []
	for i in range(TIERS.size() - 1, -1, -1):
		var w := 1
		for k in i: w *= 100
		@warning_ignore("integer_division")
		var q := n / w
		if i < TIERS.size() - 1: q %= 100
		if q: out.append([i, q])
	return out if out else [[0, 0]]
