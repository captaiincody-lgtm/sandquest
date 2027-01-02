extends "res://actors/boss_art.gd"
## The Warren chief fights with a mace. Only the windups and running fire follow him.
const KINDS := ["swing","swing_hit","slam","slam_hit","charge","charge_hit","rally","arrival","dazed"]
const POSES := {"swing":[0,1,2,3], "slam":[0,1,2,2,2,2,2,3], "charge":[0,1,2,3,3]}
const FIRE := Color("#ff5020")
const MOSS := Color("#b9eb4a")
const F := Vector3.BACK
const X := Vector3.RIGHT
var source: Mob

func _physics_process(delta: float) -> void:
	if kind in ["swing","charge","charge_hit","dazed","rally","slam"]:
		if not is_instance_valid(source) or not source.alive() or (kind=="charge_hit" and source.stun>0):
			queue_free()
			return
		if kind!="slam":
			global_position = source.global_position
			rotation.y = source.facing
	super(delta)

func paint(t: float, _points := {}) -> void:
	var tick := int(t*40)
	if tick==_frame: return
	_frame = tick
	vertices.clear()
	shades.clear()
	var p := clampf(t/_life,0,1)
	var fade := 1-smoothstep(.48,1,p)
	var ease := 1.0-pow(1-p,3)
	match kind:
		"swing":
			for i in 8:
				var d := Combat.dir(i*TAU/8+p)
				shard(UP*(1.85+p)+d*(1.8-1.45*p),-d*.48,.105,AMBER)
		"swing_hit":
			# A single overhead chop down to the ground.
			for i in 12:
				var k := maxf(0, ease-i*.055)
				var q := UP*(.21+2.7*cos(k*PI/2))+F*(.45+1.85*sin(k*PI/2))
				shard(q,UP*(.51-k*.36),(.43-i*.03)*fade,WHITE if i<3 else AMBER)
		"slam":
			warning(p)
			for i in 12:
				var d := Combat.dir(i*TAU/12)
				var rim := grid[ROWS*(across+1)+i*4]
				shard(rim-d*.27+UP*.28,-d*(.38+p*.37),.19,WHITE)
		"slam_hit":
			for i in 16:
				var d := Combat.dir(i*TAU/16)
				var r := radius*(.12+.88*ease)
				var q := d*r
				var h := sin(p*PI)*(.5+.32*(i%4))
				line(d*.62+UP*.13,q+UP*.13,.083*fade,Color(AMBER,fade))
				arc(UP*.21,r,i*TAU/16,.41,.47*fade,Color(WHITE,fade))
				shard(q+UP*h,(d*.4+UP*h)*fade,.37*fade,Color("#966445"))
				shard(q*.82+UP*h*1.3,d*.3*fade,.13*fade,AMBER)
		"charge":
			for i in 5:
				var tip := F*(i+1)*1.5+UP*.18
				for side: int in [-1,1]:
					var q := tip+X*side*.85-F*.74
					line(q,tip,.115,FIRE)
					if i==mini(4,int(5*p)): line(q+UP*.1,tip+UP*.1,.07,WHITE)
					shard(q+UP*.25,UP*(.18+p*.47),.14,AMBER)
		"charge_hit":
			for side: int in [-1,1]:
				for i in 12:
					var k := fmod(t*3+i/12.0,1)
					var q := X*side*(.67+k*.42)+F*(.95-4.5*k)+UP*(.19+.45*sin(k*PI))
					var flame := UP*(.54+.32*sin(i*13+t*32))-F*(.34+k)
					shard(q,flame*(1-k),.28*(1-k),FIRE)
					shard(q+F*.1,flame*(1-k)*.65,.17*(1-k),AMBER)
					shard(q+UP*k*1.1,UP*.12,.05,WHITE)
		"rally","arrival":
			for i in 8:
				arc(UP*(.18+p),.65+ease*2.15,i*PI/4+p,.84,.32*fade,Color(MOSS,fade))
			if kind=="rally":
				var right := Combat.dir(Game.cam_yaw-rotation.y+PI/2)
				var center := UP*(2.55+ease*.72)
				for i in 5:
					var root := center+right*(i-2)*.41
					var tip := root+UP*(.62 if i%2==0 else .31)+right*(i-2)*.13
					tri(root-right*.24,root+right*.24,tip,Color(AMBER,fade))
					shard(tip,UP*.14*fade,.088*fade,WHITE)
				line(center-right,center+right,.096*fade,Color(AMBER,fade))
		"dazed":
			for i in 5:
				var q := UP*(2.35+.1*sin(i+t*8))+Combat.dir(i*TAU/5+t*4)*.74
				shard(q,UP*.32,.085,AMBER)
				shard(q,X*.24,.085,WHITE)
				shard(q,F*.24,.085,WHITE)
	upload()
