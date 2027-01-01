extends "res://actors/weave_art.gd"
## Local +Z points toward the target. The throwing stars follow their real
## projectiles, including the change of direction when Windmill returns.
const LIFE := {"flurry":.15,"open_wounds":.52,"blade_dance":.34,"smoke_bomb":1.12,
	"black_mist":1.4,"vanish":.38,"assassinate":.48,"night_bloom":1.05}
const STARS := ["shuriken_spray","windmill"]
const ROSE := Color("#ff4268")
const GOLD := Color("#ffce67")
const LILAC := Color("#b37cff")
const ICE := Color("#69edff")
const X := Vector3.RIGHT
const F := Vector3.BACK
var beat := 0
var source: Node3D
var trail := PackedVector3Array()

func _physics_process(delta: float) -> void:
	if kind in STARS:
		if not is_instance_valid(source) or source.is_queued_for_deletion():
			queue_free()
			return
		trail.push_back(to_local(source.global_position))
		if trail.size()>7: trail.remove_at(0)
		_age+=delta
		_frame=-1
		paint(_age)
		return
	if is_instance_valid(source): global_position=source.global_position
	super(delta)

func paint(t: float, _points := {}) -> void:
	if int(t*30)==_frame: return
	_frame=int(t*30)
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	if kind not in STARS: material_override.albedo_color.a=minf(.98,(1-p)*3.4)
	match kind:
		"flurry","open_wounds","assassinate": _cut(p)
		"blade_dance":
			for i in 3:
				var a := beat*.67+i*TAU/3+p*3.6
				var root := UP*(.32+.36*i)
				arc(root,3.58,a,2.86,.57,ROSE,-1.74,.35)
				arc(root+UP*.04,3.6,a,2.86,.11,GOLD,-1.74,.35)
				shard(root+Combat.dir(a)*3.48,Combat.dir(a-PI/2)*.51,.14,WHITE)
			_motes(p,3.5,1.6,18,ROSE)
		"shuriken_spray","windmill": _star(t)
		"smoke_bomb","black_mist","vanish": _smoke(p)
		"night_bloom": _flower(p)
	upload()

func _motes(p:float,r:float,h:float,n:int,tint:Color) -> void:
	for i in n:
		var d := Combat.dir(i*2.4)
		var at := d*r*(.54+.46*sin(i*5.4))*sqrt(p)+UP*(.2+h*sin(p*PI)*(.46+.18*(i%4)))
		shard(at,(d+UP*.84)*.21,.082*(1-p),tint if i%4 else WHITE)

func _cut(p:float) -> void:
	var sneak := kind=="assassinate"
	var fast := kind=="flurry"
	var ink := LILAC if sneak else ROSE
	var center := F*(1.46 if fast else 1.56)+UP*(.97+.14*sin(beat*2.4))
	for i in (1 if fast else 2):
		var sign_x := -1.0 if (beat+i)%2 else 1.0
		var axis := Vector3(sign_x,.66,-.3*sign_x).normalized()
		if sneak: axis=Vector3(sign_x,.24,.55*sign_x).normalized()
		var edge := Vector3(-axis.y,axis.x,0)
		var width := (1.28 if fast else 1.87)*minf(1,.58+p*3)
		for layer in 3:
			var c: Color = [Color(ink,.31),ink,WHITE][layer]
			var w: float = [.29,.125,.046][layer]*(1-p)
			for side in [-1,1]:
				tri(center+edge*w,center-edge*w,center+axis*width*side,c)
	for i in (7 if fast else 22):
		var d := Vector3(sin(i*4.1),cos(i*4.1),sin(i*1.7))
		shard(center+d*p*1.43,d*(1-p)*.39,.065*(1-p),ink if i%3 else GOLD)

func _star(t:float) -> void:
	var big := kind=="windmill"
	var r := 1.12 if big else .29
	var c := trail[-1] if trail.size() else Vector3.ZERO
	var tint := ICE if not big or source.back else GOLD
	for j in range(1,trail.size()):
		var k := float(j)/trail.size()
		line(trail[j-1],trail[j],r*k*.17,Color(tint,k*.87))
	for i in 4:
		var a := t*19+i*PI/2
		var d := Combat.dir(a)
		var side := Combat.dir(a+PI/2)
		var tip := c+d*r+UP*(d.x*r*.49)
		tri(c-side*r*.26,c+side*r*.31,tip,tint)
		tri(c-side*r*.22,c,tip,WHITE)
		if big: arc(c,r*1.12,a-1.24,1.28,.14,tint,-.07,.14)
	shard(c,UP*r*.31,.24*r,WHITE)

func _smoke(p:float) -> void:
	var bomb := kind=="smoke_bomb"
	var mist := kind=="black_mist"
	var r := (4.5 if bomb else 1.65)*sqrt(p)
	if bomb: arc(UP*.15,4.5*minf(1,p*4),p*4,TAU,.17,ICE)
	for i in 9:
		var angle := i*TAU/9+p*(3 if mist else 1)
		var height := .85+.63*(i%3)
		if mist:
			arc(UP*.14,1.16,angle,2.33,.51,Color("#35134ac4"),-.7,height)
			arc(UP*.15,1.2,angle,2.33,.057,LILAC,-.7,height)
		else:
			var c := Combat.dir(angle)*r*.82+UP*(.17+height*p)
			var size: float = (.26+.6*sin(PI*p))*(1 if bomb else .6)
			for j in 8:
				var a := j*PI/4
				var x := X.rotated(UP,Game.cam_yaw-rotation.y)
				var v := (x*cos(a)+UP*sin(a))*size
				var w := (x*cos(a+PI/4)+UP*sin(a+PI/4))*size
				tri(c,c+v,c+w,Color("#69638fb0") if i%2 else Color("#393352bd"))
				if j<4: line(c+v,c+w,.026,Color("#a6c3efaa"))
	_motes(p,2 if mist else r,2.5,32,LILAC if mist else ICE)

func _flower(p:float) -> void:
	# Two offset whorls unfold and shed their tips.
	for tier in 2:
		for i in 8:
			var a := (i+tier*.5)*PI/4
			var d := Combat.dir(a)
			var side := d.cross(UP)
			var k := clampf(p*2.6-.22*tier,0,1)
			var r := (4.45-1.72*tier)*sqrt(k)
			var tip := d*r+UP*(.3+(1-k)*2+tier*.99+p*p)
			var root := UP*.21+d*.38
			var mid := root.lerp(tip,.58)+UP*.35
			for s in [-1,1]:
				var edge: Vector3 = mid+side*.18*r*s
				tri(root,edge,mid,Color("#551579ae"))
				tri(edge,mid,tip,Color("#ac44e9bd"))
				line(edge,tip,.048,LILAC if tier==0 else ROSE)
			shard(tip+UP*p*.67,UP*.24,.089,GOLD)
	_motes(p,4.5,3.2,44,LILAC)
