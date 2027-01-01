extends "res://actors/boss_art.gd"
## A solar eye for fire, sandstone for earth and winged gold for holy attacks.
const GOLD := Color("#ffc448")
const BLUE := Color("#26ddeb")
const FIRE := Color("#ff5324")
const F := Vector3.BACK
const MOVES := ["swing","swing_hit","slam","slam_hit","pounce","pounce_hit","gaze","echo","gaze_hit","storm"]
const POSES := {
	"swing":[0,1,2,3], "slam":[0,1,2,3,3,3,3,2],
	"pounce":[0,1,2,2,1,0,0], "gaze":[0,1,2,3,3,2,3,3]
}

func _ready() -> void:
	set_physics_process(_life>0 or kind=="sunbolt")

func _physics_process(delta: float) -> void:
	if kind!="sunbolt": return super(delta)
	_age += delta
	paint(_age)

func eye(open: float, size: float) -> void:
	# Keep the iris legible from every camera heading.
	var x := Combat.dir(Game.cam_yaw-rotation.y+PI/2)
	var center := UP*4.35
	for side: int in [-1,1]:
		var prev := center-x*size
		for i in range(1,17):
			var u := i/8.0-1
			var q := center+size*(x*u+UP*side*(1-u*u)*.48*open)
			line(prev,q,.075,GOLD)
			prev=q
		for i in 3:
			var root := center+x*side*size*(.68+i*.13)
			line(root,root+(x*side*(.95-i*.14)+UP*(.62-i*.26))*open,.065,WHITE if i==0 else GOLD)
	shard(center,UP*.47*size*open,.27*open,BLUE)
	shard(center+Combat.dir(Game.cam_yaw-rotation.y)*.29,UP*.29*size*open,.09*open,WHITE)

func paint(t: float, _points := {}) -> void:
	var tick := int(t*30)
	if tick==_frame: return
	_frame=tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/maxf(.001,_life),0,1)
	var fade := 1-p*p
	var ease := 1.0-pow(1-p,3)
	match kind:
		"swing":
			for i in 3:
				var a := UP*(1.1+i*.46)
				arc(a,3.45-p*.8,-1.65+p*.7,.25+p*.55,.24,GOLD,0,.44)
		"swing_hit":
			for i in 3:
				var a := UP*(1.15+i*.45)
				var sweep := .64+ease*1.5
				arc(a,3.7,-1.1,sweep,.58*fade,Color(GOLD,fade),-.6,-.75)
				arc(a,3.74,-1.1,sweep,.22*fade,Color(WHITE,fade),-.6,-.75)
		"slam","pounce":
			warning(p)
			var leap := kind=="pounce"
			for i in 12:
				var d := Combat.dir(i*TAU/12)
				var rim := grid[ROWS*(across+1)+i*4]
				if leap:
					shard(rim-d*(.42+p*1.3)+UP*.32,-d*.56,.14,WHITE if i%3 else BLUE)
				else:
					var h := .25+p*p*(1.12 if i%3==0 else .52)
					shard(rim+UP*h,UP*h,.23,GOLD)
		"slam_hit","pounce_hit":
			var leap := kind=="pounce_hit"
			var r := radius*(.18+.82*ease)
			for i in 6:
				arc(UP*(.2+p),r,i*TAU/6+p,1.15,.57*fade,Color(WHITE,fade),0,.35)
			for i in 24:
				var d := Combat.dir(i*TAU/24)
				var h := sin(PI*p)*(.7+(i%4)*.55)
				var a := d*r+UP*h
				if leap:
					shard(a,(d+UP)*fade,.19*fade,BLUE if i%3==0 else GOLD)
				else:
					line(d*.65+UP*.18,d*r+UP*.18,.065*fade,Color(GOLD,fade))
					shard(a,(UP*1.2+d*.32)*fade,.43*fade,Color("#c16e39") if i%2 else GOLD)
		"gaze","echo":
			eye(smoothstep(.35 if kind=="echo" else 0.0,.9,p),1.45)
			var count := 6 if kind=="echo" else 7
			for i in count:
				var d := Combat.dir(deg_to_rad((i-(count-1)*.5)*13))
				shard(UP*1.44+d*(3.5-1.8*p),d*.44,.12+p*.12,FIRE)
		"gaze_hit":
			eye(fade,1.45+ease*.5)
			for i in 9:
				var d := Combat.dir((i-4)*.18)
				shard(UP*1.44+d*(1+ease*2),d*fade,.23*fade,WHITE)
		"sunbolt":
			shard(Vector3.ZERO,F*.49,.31,WHITE)
			for i in 4:
				var a := t*12+i*PI/2
				var q := Vector3(cos(a),sin(a),0)*.23-F*.22
				shard(q,-F*(.87+.37*sin(a*3))+q*.32,.16,FIRE if i%2 else GOLD)
		"storm":
			eye(sin(PI*p),1.85)
			for i in 12:
				var a := i*TAU/12-p*7
				var r := 1.6+ease*(3+i%4)
				arc(UP*(.2+i%4*.64*p),r,a,1.35,.38*fade,Color(GOLD if i%3 else WHITE,.74*fade),-1,1.6*p)
				for j in 4:
					var d := Combat.dir(a+j*.29)
					shard(d*(r-j*.22)+UP*(.3+(i%4+j)*p*.69),d*.29*fade,.17*fade,GOLD)
	upload()
