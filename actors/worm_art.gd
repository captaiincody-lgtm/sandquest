extends "res://actors/boss_art.gd"
## Sand ridges and cracks use earth tones. Only active damage warnings use red.
const KINDS := ["ambush","ripple","breach","spout","sink"]
const SAND := Color("#e4a553")
const LIT := Color("#ffda83")
const ROCK := Color("#875036")
const DARK := Color("#512d31")
const F := Vector3.BACK
const X := Vector3.RIGHT

func paint(t: float, _points := {}) -> void:
	var tick := int(t*30)
	if tick==_frame: return
	_frame = tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	var fade := 1-smoothstep(.38,1,p)
	match kind:
		"wake":
			for side: int in [-1,1]:
				var q := X*side*(.36+.76*p)+UP*.13
				var ridge := q+UP*(.34*fade)
				var tail := q-F*.72+X*side*.34
				tri(q+F*.46,ridge,tail,Color(LIT,fade))
				tri(ridge,tail,q+X*side*.34,Color(ROCK,fade))
				tri(q+F*.46,ridge,q+X*side*.34,Color(SAND,fade))
				for j in 3:
					shard(q+X*side*j*.16+UP*sin(PI*p)*(.32+j*.17),F*.19*fade,.09*fade,LIT)
		"ambush","ripple":
			warning(p)
			var close := kind=="ambush"
			for i in 8:
				var d := Combat.dir(i*TAU/8)
				var edge := grid[ROWS*(across+1)+6*i]
				var q := edge-d*(.23+.16*sin(12*p))
				shard(q+UP*.12,-d*(.17+.48*p),.11,WHITE)
				if close:
					var a := d*(1.05+.65*(1-p))+UP*.24
					shard(a,UP*(.15+p*p*(.48+.21*sin(i+t*24))),.14,SAND)
			if not close:
				# A central split opens just before this particular vent fires.
				for side: int in [-1,1]:
					var q := X*side*p*.39+UP*.25
					line(q-F*p,q+F*p,.12*p,DARK)
					shard(q+UP*p*.42,UP*.68*p*p,.15*p,LIT)
		"breach","spout":
			var tall := kind=="spout"
			var peak := 1.0-pow(1-p,4)
			for i in 12:
				var a := i*TAU/12
				var d := Combat.dir(a)
				var travel := minf(1,p*(1+.09*(i%4)))
				var lift := 4*travel*(1-travel)
				var base := d*radius*(.17+.83*peak)+UP*.14
				var h := lift*(.66+.31*(i%4))
				shard(base+UP*h,(d*.29+UP*(.46-travel))*fade,.21*fade,ROCK if i%2 else SAND)
				arc(UP*.2,radius*peak,a,.56,.32*fade,Color(LIT,fade))
				var foot := d*(.16 if tall else .71)+UP*.12
				var tip := foot+d*peak*(.55 if tall else 1.25)+UP*lift*((2.85 if tall else .91)+.32*(i%3))
				var side := Combat.dir(a+PI/2)*.36*fade
				tri(foot-side,foot+d*.52,tip,Color(SAND,fade))
				tri(foot+side,foot+d*.52,tip,Color(LIT if i%3 else ROCK,fade))
				shard(tip+UP*.25,UP*.25*fade,.086*fade,WHITE)
		"sink":
			for i in 7:
				var a := i*TAU/7+t*5
				arc(UP*.17,1.85-1.53*p,a,1.1,.47*fade,Color(ROCK if i%2 else SAND,fade),-.32,.21)
				var q := Combat.dir(a)*(1.6-1.4*p)
				shard(q+UP*(.2+.64*sin(PI*p)), -q*.24*fade,.13*fade,LIT)
	upload()
