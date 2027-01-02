extends "res://actors/boss_art.gd"
## Cactoid spines, petals, and Vulture wing currents. +Z points along the attack.
const GREEN := Color("#a3f54d")
const PETAL := Color("#ff6091")
const WIND := Color("#89e6f3")
const FEATHER := Color("#ac7357")
const F := Vector3.BACK
const X := Vector3.RIGHT
const FORMS := ["burst","volley","spring","dive","gust","swoop","bloom","talons","wind","claws","quills","launch"]
const GUST_HALF := .8
var source: Mob

func _ready() -> void:
	# Sample the pose after Mob has moved and selected this tick's frame.
	process_physics_priority = 1
	super()

func _physics_process(delta: float) -> void:
	if kind in ["burst","volley","swoop","gust","launch","claws"]:
		if not is_instance_valid(source) or not source.alive():
			queue_free()
			return
		global_position = source.global_position
		if kind!="burst" and rotation.y!=source.facing:
			rotation.y = source.facing
			if kind=="gust": grid.clear()
	super(delta)

func ground(u: float, v: float) -> Vector3:
	if kind!="gust": return super(u,v)
	var q := Combat.dir((2*u-1)*GUST_HALF)*radius*v
	var pos := to_global(q)
	var h := WorldMap.height(pos.x,pos.z)
	q.y = .16 + (h-pos.y if absf(h-pos.y)<3 else 0.0)
	return q

func plume(at: Vector3, axis: Vector3, w: float, c: Color) -> void:
	shard(at,axis,w,c)
	line(at-axis*.65,at+axis*.72,w*.13,Color(WHITE,c.a))

# Attack sheet anchors in 120px cells, front through back. Mirror for the left rows.
# Each pair records the two primary feather tips, followed by the feet.
const WINGS := [
	[Vector4(10,68,110,68),Vector4(16,54,104,54),Vector4(22,46,98,46),Vector4(25,44,95,44),Vector4(26,45,94,45),Vector4(26,50,94,50),Vector4(15,90,105,90)],
	[Vector4(12,81,92,58),Vector4(14,68,86,45),Vector4(14,61,78,40),Vector4(14,59,75,39),Vector4(10,58,58,42),Vector4(11,64,58,46),Vector4(14,103,90,85)],
	[Vector4(41,56,42,91),Vector4(35,44,36,86),Vector4(31,40,38,88),Vector4(30,37,39,91),Vector4(25,47,26,69),Vector4(23,53,24,75),Vector4(35,78,40,109)],
	[Vector4(11,68,92,80),Vector4(13,56,85,67),Vector4(13,53,76,57),Vector4(13,49,75,54),Vector4(10,58,78,71),Vector4(10,63,79,70),Vector4(13,89,88,110)],
	[Vector4(10,80,110,80),Vector4(16,68,104,68),Vector4(22,56,98,56),Vector4(25,54,95,54),Vector4(26,70,94,70),Vector4(26,78,94,78),Vector4(15,101,105,101)]
]
const FEET := [
	[92,92,92,87,97,97,93],
	[94,94,91,84,96,96,94],
	[91,90,90,80,95,93,90],
	[91,90,89,78,92,91,90],
	[91,91,91,85,91,90,90]
]
const TOE_X := [60,65,65,65,60]

func socket(index: int) -> Vector3:
	var row := posmod(roundi((source.facing-Game.cam_yaw)/(PI/4)),8)
	var r := mini(row,8-row)
	var f := clampi(source.doll.fixed,0,6)
	var pair: Vector4 = WINGS[r][f]
	var x := float(pair[index*2]) if index<2 else float(TOE_X[r])
	var y := float(pair[index*2+1]) if index<2 else float(FEET[r][f])
	if index==2 and f==3: x += [0,12,13,10,0][r]
	var scale_px := source.doll.size*4.5/120
	var height := (102.5-y)*minf(1.25,1.0/cos(Game.cam_pitch*.9))
	var offset := Vector3((x-60)*(-1 if row>4 else 1),height,1)*scale_px
	return to_local(source.global_position+UP*source.air+offset.rotated(UP,Game.cam_yaw))

# Keep past samples in world space so a moving foot draws its own rake.
func trace(key: int, point: Vector3, width: float, tint: Color) -> void:
	var samples: Array = _history.get(key,[])
	samples.push_front(to_global(point))
	if samples.size()>8: samples.pop_back()
	_history[key]=samples
	for j in range(1,samples.size()):
		var strength := 1.0-j/8.0
		if samples[j].distance_to(samples[j-1])<.012: continue
		line(to_local(samples[j-1]),to_local(samples[j]),width*strength,Color(tint,tint.a*strength))

static func thorn_height(i: int, radial: bool) -> float:
	return .76+(i%3)*.39 if radial else 1.48-(i-2)*.32

func thorn(root: Vector3, d: Vector3, growth: float) -> void:
	var length := .14+.64*growth
	var collar := root+d*length*.23
	shard(collar,d*length*.77,.065,Color("#d8a85b"))
	shard(collar+d*length*.44,d*length*.33,.033,WHITE)
	shard(root,d*.12,.083,Color("#84452d"))

func paint(t: float, _points := {}) -> void:
	var tick := int(t*40)
	if tick==_frame and kind not in ["claws","launch","gust","swoop"]: return
	_frame=tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(_life,.001),0,1)
	var fade := 1-smoothstep(.34,1,p)
	var ease := 1.0-pow(1-p,3)
	match kind:
		"spine":
			thorn(Vector3.ZERO,F,1)
		"burst","volley":
			var radial := kind=="burst"
			var count := 12 if radial else 5
			for i in count:
				var d := Combat.dir(i*TAU/count if radial else deg_to_rad(9*(i-2)))
				var root := (d*.37+UP*thorn_height(i,radial))*source.doll.size
				thorn(root,d,smoothstep(.07+i%3*.09,.94,p))
		"quills":
			# Flecks of dry skin at the sockets, no casting circle.
			for i in 12:
				var d := Combat.dir(i*TAU/12)
				var q := d*(.39+.36*p)+UP*(thorn_height(i,true)+.24*sin(p*PI)-.66*p*p)
				shard(q,(d+UP*cos(i+t*21))*.07*fade,.045*fade,Color("#769634",fade))
		"bloom","talons":
			var bird := kind=="talons"
			for i in 14:
				var a := i*TAU/14
				var d := Combat.dir(a)
				var q := d*radius*(.16+.84*ease)
				var h := (.65+.24*(i%4))*sin(p*PI)
				arc(UP*.23,radius*ease,a,.47,.32*fade,Color(WIND if bird else GREEN,fade))
				var axis := (d*.43+UP*(.45-p))*fade
				plume(q+UP*h,axis,.13*fade,Color(FEATHER if bird else PETAL,fade))
			if bird:
				for i in 3:
					var a := X*(i-1)*.46+UP*.22
					line(a-F*.8,a+F*1.68,.084*fade,Color(WHITE,fade))
		"spring","dive":
			warning(p)
			for i in 8:
				var d := Combat.dir(i*TAU/8)
				var at := grid[ROWS*(across+1)+i*6]+UP*.19
				if kind=="spring":
					shard(at-d*.32,-d*(.35+.25*p),.17,GREEN)
				else:
					plume(at-d*(.28+.75*p)+UP*(1-p),-d*.54,.14,WIND)
		"gust":
			warning(p)
			for side: int in [-1,1]:
				for j in ROWS:
					var k := j*(across+1)+(0 if side<0 else across)
					line(grid[k],grid[k+across+1],.055,WHITE)
				trace(side,socket(0 if side<0 else 1),.065,Color(WIND,.74))
		"wind":
			# The downstroke sheds two sheets of air from the primary feathers.
			for side in 2:
				if not _history.has(side):
					if not is_instance_valid(source): return
					_history[side] = socket(side)
				var origin: Vector3 = _history[side]
				for i in 4:
					var d := Combat.dir((1 if side else -1)*(.07+i*.22))
					var last := origin
					for j in 11:
						var k := lerpf(maxf(0,ease-.48),ease,j*.1)
						var q := origin.lerp(d*radius+UP*(.26+.21*i),k)
						q.y -= sin(k*PI)*(.52+.12*i)
						line(last,q,(.014+.048*sin(j*PI*.1))*fade,Color(WHITE if i%2 else WIND,fade*.86))
						last=q
					plume(last,(d*.28+UP*cos(i+t*12)*.16)*fade,.074*fade,Color(FEATHER,fade))
		"swoop","launch","claws":
			var dive := kind=="launch"
			var extension := smoothstep(.42,.94,p) if kind=="swoop" else (smoothstep(.32,.78,p) if dive else 1.0-smoothstep(.71,1,p))
			if dive:
				for side in 2: trace(side+4,socket(side),.054,Color(WIND,.65))
			var foot := socket(2)
			for i in 3:
				var toe := foot+X*(i-1)*.115
				var bend := toe+(F*(.43-.07*absf(i-1))-UP*.09)*extension
				var tip := bend+(F*.07-UP*.2)*extension
				line(foot,bend,.052,Color("#efa83d"))
				line(bend,tip,.037,WHITE)
				if kind!="swoop" and extension>.35: trace(i,tip,.047,Color(WHITE,.86))
	upload()
