extends "res://actors/weave_art.gd"
## One mesh per warning or strike. Sample the terrain once, then light successive rows.
const AMBER := Color("#ffb044")
const ICE := Color("#68dcff")
const MOON := Color("#bc91ff")
const MOVES := ["swing","cleave","rush","howl","pounce","moonfall"]
var radius: float
var grid := PackedVector3Array()
var across := 48
const ROWS := 16

func ground(u: float, v: float) -> Vector3:
	var q: Vector3
	if kind == "rush":
		var x := (2*u-1)*Fx.LANE
		q = Vector3(x,0,lerpf(-.5,sqrt(radius*radius-x*x),v))
	elif kind == "cleave":
		q = Combat.dir((2*u-1)*Fx.CONE)*radius*v
	else:
		q = Combat.dir(TAU*u)*radius*lerpf(Fx.HOLLOW if kind=="howl" else 0.0,1,v)
	var world := to_global(q)
	var h := WorldMap.height(world.x,world.z)
	q.y = .16 + (h-world.y if absf(h-world.y)<3 else 0.0)
	return q

func warning(p: float) -> void:
	if grid.is_empty():
		if kind=="rush": across = 8
		if kind=="cleave": across = 24
		for j in ROWS+1:
			for i in across+1:
				grid.append(ground(float(i)/across,float(j)/ROWS))
	var directed := kind in ["rush","cleave"]
	var front := mini(ROWS-1,int(p*ROWS))
	for j in ROWS:
		for i in across:
			var k := j*(across+1)+i
			var edge := j==ROWS-1 or (kind=="howl" and j==0) or (directed and (i==0 or i==across-1))
			var c := Color("#ff352b",.24+.15*p)
			if edge: c = Color("#ff5434",.89)
			if j==front: c = Color(AMBER.lerp(WHITE,p*p),.85)
			tri(grid[k],grid[k+1],grid[k+across+1],c)
			tri(grid[k+1],grid[k+across+2],grid[k+across+1],c)
	if kind=="rush":
		for j in [3,7,11,15]:
			var k: int = j*(across+1)+4
			for side in [-3,3]:
				line(grid[k],grid[k-9+side],.095,WHITE)
	elif kind=="howl":
		for i in 16:
			var d := Combat.dir(i*TAU/16)
			var a := grid[3*i]+d*.55
			shard(a+UP*(.35+.15*sin(p*12+i)),UP*(.28+.25*p),.13,ICE)
	elif kind=="moonfall":
		var focus := UP*(.5+6.2*(1-p*p))
		shard(focus,Vector3.DOWN*1.25,.42,MOON)
		for i in 3:
			arc(focus,.76,i*TAU/3+p*6,1.65,.14,WHITE,-.18,.35)
	elif kind=="pounce":
		for i in 4:
			var d := Combat.dir(i*PI/2)
			shard(d*(2.8-2*p)+UP*.38,-d*.65,.19,WHITE)

func paint(t: float, _points := {}) -> void:
	var f := int(t*30)
	if f==_frame: return
	_frame = f
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	var fade := 1-p*p
	var ease := 1.0-pow(1-p,3)
	match kind:
		"swing":
			for i in 9:
				var d := Combat.dir(i*TAU/9+p*2)
				shard(UP*(1+p)+d*(3-2*p),-d*.6,.12,AMBER)
		"swing_hit":
			for side in [-1,1]:
				var y: float = 1.4+side*.95*(1-ease)
				arc(UP*y,2.8+ease,-.8,1.6,.42*fade,Color(WHITE,fade))
				for i in 5:
					shard(UP*y+Combat.dir((i-2)*.3)*(2.6+ease),UP*(-side*.55*fade),.18*fade,AMBER)
		"cleave_hit":
			for i in 3:
				var a := UP*(.5+i*.53)
				var r := radius-i*.57
				var sweep := 2*Fx.CONE*(.4+.6*ease)
				arc(a,r,-Fx.CONE,sweep,.87*fade,Color("#ff4634",fade),0,-.35)
				arc(a,r+.04,-Fx.CONE,sweep,.35*fade,Color(WHITE,fade),0,-.35)
				shard(a+Combat.dir(sweep-Fx.CONE)*r,UP*.7*fade,.23*fade,AMBER)
		"rush_hit":
			for i in 18:
				var side := 1 if i%2 else -1
				var q := Vector3(side*(1.3+p),.3+(i%3)*.45,radius*fmod(p*1.5+i*.173,1))
				line(q,q+Vector3.BACK*minf(q.z,3.5)*-1,.064*fade,Color(WHITE if i%3 else ICE,fade))
		"howl_hit","pounce_hit","moonfall_hit":
			var tint := ICE if kind=="howl_hit" else MOON if kind=="moonfall_hit" else AMBER
			var inner := Fx.HOLLOW if kind=="howl_hit" else .12
			var r := radius*lerpf(inner,1,ease)
			if kind=="moonfall_hit":
				shard(UP*2,UP*6*fade,.62*fade,MOON)
				line(Vector3.ZERO,UP*8,.21*fade,Color(WHITE,fade))
			for i in 5:
				arc(UP*(.24+p),r,i*TAU/5+p,1.4,.68*fade,Color(tint,fade),0,.46)
				arc(UP*.28,r,i*TAU/5-p,1.4,.3*fade,Color(WHITE,fade))
			var count := 36 if kind=="howl_hit" else 16
			for i in count:
				var d := Combat.dir(i*TAU/count)
				var h := (.65+.31*(i%4))*sin(PI*p)
				shard(d*r+UP*h, (UP*h+d*.76)*fade,.23*fade,tint)
		_: warning(p)
	upload()
