extends "res://actors/weave_art.gd"
## Launch marks stay in world space. Trails sample actual movement, including turns.
const LIFE := {"charge":.34,"leap":.85,"landing":.41,"cartwheel":.58,
	"flash_step":.56,"blink_out":.43,"blink_in":.56,"recoil":.52,"tumble":.63}
const GOLD := Color("#ffb949")
const JADE := Color("#43da91")
const MINT := Color("#d7ff92")
const VIOLET := Color("#ae70ff")
const ICE := Color("#64deff")
const HOT := Color("#ff5829")
var source: Node3D
var path: Array[Vector3] = []

func _physics_process(delta: float) -> void:
	if is_instance_valid(source):
		var pos := to_local(source.global_position)
		# Never draw a streak across a teleport or a respawn.
		if path.size() and path[0].distance_to(pos)>2.5:
			queue_free()
			return
		path.push_front(pos)
		if path.size()>11: path.pop_back()
	super(delta)

func paint(t: float, _points := {}) -> void:
	var frame := int(t*45)
	if frame == _frame: return
	_frame = frame
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	var f := 1-p
	var here := path[0] if path.size() else Vector3.ZERO
	match kind:
		"charge","leap","landing":
			var charging := kind=="charge"
			var r := 1.52*f+.16 if charging else 2.33*sqrt(p)
			for i in 8:
				var a := i*PI/4
				var d := Combat.dir(a)
				arc(UP*.09,r,a,.72,.22*f,GOLD)
				var tip := d*r+UP*.12
				for s in [-1,1]:
					line(tip,tip-Combat.dir(a+s*.55)*.4*f,.041*f,WHITE)
				if not charging:
					var h := 2.5 if kind=="leap" else .63
					shard(tip*.74+UP*h*sin(PI*p), (UP+d*.31)*f*.43,.15*f,GOLD if i%2 else WHITE)
			if kind=="leap": _wake(.49,GOLD,WHITE,f)
		"cartwheel":
			# Project the wheel into the same plane as the turning sprite.
			var centre := here+UP*.84
			var row := posmod(roundi((rotation.y-Game.cam_yaw)/(PI/4)),8)
			var side := Vector3.BACK.rotated(UP,(Doll.wheel_row(row)-row)*PI/4)
			for s in [-1,1]:
				for i in 13:
					var a: float = -t*TAU/.5+i*.17+s*PI/2
					var b := a+.17
					var d := side*cos(a)+UP*sin(a)
					var e := side*cos(b)+UP*sin(b)
					var k := (1-i/13.0)*minf(1,f*5)
					line(centre+d*1.25,centre+e*1.25,.088*k,JADE if s==1 else MINT)
					if i%4==0: shard(centre+d*(1.42+p*.34),e*.19*k,.092*k,MINT)
			_wake(.26,JADE,MINT,f)
		"flash_step":
			# Two crossing crescents open at takeoff. Violet blades peel off behind the dash.
			for sign_ in [-1,1]:
				var slant := Vector3.BACK*float(sign_)
				var centre := UP*.9+slant*.44*p
				for i in 9:
					var u := (i-4)*.25
					var a := centre+UP*u+slant*(u*.62-u*u*.41)
					var b := a+UP*.25+slant*(.13-u*.205)
					line(a,b,.125*f*(1.2-absf(u)),VIOLET)
					line(a+Vector3.RIGHT*.03,b+Vector3.RIGHT*.03,.039*f,WHITE)
			for i in 4:
				var k := fposmod(i*.25+p*1.5,1)
				var at := here+UP*(.38+i*.31)-Vector3.BACK*(.67+k*1.9)
				shard(at,Vector3.BACK*.62*f,.125*f,VIOLET)
				shard(at+Vector3.BACK*.42*f,Vector3.BACK*.41*f,.056*f,WHITE)
			for i in 11:
				var d := Combat.dir(i*2.4)
				var at := UP*(.23+.14*i)+d*.51
				line(at,at+Vector3.BACK*(1.27+.46*sin(i))*sqrt(p),.045*f,VIOLET)
				shard(at+d*p,UP*.33*f,.11*f,WHITE)
		"blink_out","blink_in":
			var k := f if kind=="blink_out" else sqrt(p)
			var centre := UP*1.02
			var side := Vector3.RIGHT.rotated(UP,Game.cam_yaw-rotation.y)
			for i in 24:
				var a := i*PI/12+t*2.6
				var d := side*cos(a)+UP*sin(a)
				var e := side*cos(a+PI/12)+UP*sin(a+PI/12)
				var r := .22+1.14*k
				line(centre+d*r,centre+e*r,.044*f,ICE)
				if i%3==0:
					shard(centre+d*r*1.12,d*.26*f,.104*f,WHITE)
					line(centre+d*r,centre+e*r*.69,.031*f,VIOLET)
			arc(UP*.12,1.5*k,t*6,TAU,.19*f,ICE)
		"recoil":
			for i in 12:
				var d := Combat.dir(i*TAU/12)
				var at := d*1.77*p-UP*(.35+p*(.76+.41*sin(i)))
				shard(at,(d-UP)*.63*f,.24*f,HOT if i%2 else GOLD)
				line(-UP*.28,at,.056*f,WHITE)
			_wake(.29,HOT,GOLD,f)
		"tumble":
			_wake(.14,GOLD,HOT,f)
			for i in 9:
				var k := fposmod(p+i*.38,1)
				shard(here-Vector3.BACK*2.3*k+UP*(.14+.53*sin(k*PI))+Vector3.RIGHT*sin(i*5)*.47,
					-UP*.12+Vector3.BACK*.26,.106*f,GOLD if i%2 else WHITE)
	upload()

func _wake(height: float, edge: Color, core: Color, fade: float) -> void:
	for i in range(1,path.size()):
		var k := (1-i/12.0)*minf(1,fade*4)
		for j in 3:
			var offset := UP*(height+j*.19)+Vector3.RIGHT*(j-1)*.21
			line(path[i-1]+offset,path[i]+offset,.055*k,core if j==1 else edge)
