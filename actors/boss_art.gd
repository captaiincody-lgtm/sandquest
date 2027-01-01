extends "res://actors/weave_art.gd"
## One mesh per warning or strike. Sample the terrain once, then light successive rows.
const AMBER := Color("#ffb044")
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
