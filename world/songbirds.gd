extends Node3D
## Wildlife is scenery with its own movement. No hurtbox or entry in the combat roster.
var flock:Array[Finch]=[]
var chorus:=0.0
var breeze:=AudioStreamPlayer.new()
var call_player:=AudioStreamPlayer3D.new()

class Finch extends Node3D:
	var wings:Array[MeshInstance3D]=[]
	var perch:Vector3
	var phase:=0.0
	var lift:=0.0
	func _init(at:Vector3,seed_phase:float) -> void:
		perch=at
		phase=seed_phase
		position=at
		var b:=Shapes.Batch.new()
		b.add("darkwood",Shapes.blob(0.19,0.94),0,0.21,0)
		b.add("copper",Shapes.blob(0.154,1.06),0,0.215,0.086)
		b.add("slate",Shapes.blob(0.146,1.06),0,0.37,0.128)
		b.add("gold",Shapes.cyl(0.052,0.002,0.12,5),0,0.35,0.24,0,PI/2)
		b.add("darkwood",Shapes.box(0.15,0.045,0.32),0,0.19,-0.21,0,0.36)
		for s in [-1,1]:
			b.add("gold",Shapes.box(0.021,0.12,0.026),s*0.065,0,0.04)
			b.add("bone",Shapes.blob(0.044,0.91,0),s*0.107,0.39,0.22)
			b.add("slate",Shapes.blob(0.03,1,0),s*0.116,0.39,0.239)
			var wing:=Shapes.Batch.new()
			wing.add("slate",Shapes.box(0.275,0.058,0.18),s*0.127,0,-0.04)
			wing.add("bone",Shapes.box(0.055,0.064,0.184),s*0.17,0,-0.04)
			wing.add("darkwood",Shapes.box(0.14,0.04,0.12),s*0.28,0,-0.095)
			var m:=wing.node()
			m.position=Vector3(0.12*s,0.27,0)
			add_child(m)
			wings.append(m)
		add_child(b.node())
	func tick(delta:float,nearby:bool) -> void:
		phase+=delta
		lift=move_toward(lift,1.0 if nearby or sin(phase*0.46)>0.63 else 0.0,delta*0.92)
		var a:=phase*1.45
		position=perch+Vector3(1.65*cos(a),2.7+0.22*sin(3*a),1.65*sin(a))*lift
		position.y+=maxf(0.0,sin(phase*5.0)-0.82)*0.68
		rotation.y=lerp_angle(rotation.y,-a if lift>0.08 else sin(phase*1.7)*1.4, minf(delta*7,1))
		for i in 2:
			wings[i].rotation.z=(1 if i==1 else -1)*lerpf(-1.37,sin(phase*32)*0.98,lift)

func _ready() -> void:
	var loop:AudioStreamWAV=preload("res://assets/audio/breeze.wav").duplicate()
	loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
	loop.loop_end=loop.get_length()*loop.mix_rate
	breeze.stream=loop
	breeze.bus="Sfx"
	breeze.volume_db=-16
	add_child(breeze)
	breeze.play()
	call_player.bus="Sfx"
	call_player.stream=preload("res://assets/audio/finch.wav")
	call_player.unit_size=7
	call_player.max_distance=48
	call_player.volume_db=-8
	add_child(call_player)
	for q in [Vector2(-6,-20),Vector2(8,-22),Vector2(-4,-36),Vector2(11,-30),Vector2(-23,-15),Vector2(21,-17),Vector2(3,-125),Vector2(-4,-91),Vector2(10,-47),Vector2(-75,-34),Vector2(39,-80),Vector2(65,47),Vector2(140,-108),Vector2(-139,120)]:
		var bird:=Finch.new(Vector3(q.x,WorldMap.height(q.x,q.y)+0.03,q.y),flock.size()*2.3)
		flock.append(bird)
		add_child(bird)

func _process(delta:float) -> void:
	if not is_instance_valid(Game.player): return
	var p:=Game.player.global_position
	var indoors:=absf(p.x)<19 and p.z > -5 and p.z<29 and not (absf(p.x)<7 and p.z>4 and p.z<24)
	breeze.volume_db=move_toward(breeze.volume_db,-31 if indoors and House.built("roof") else -16,delta*9)
	chorus-=delta
	var nearest:=42.0
	var singer:Finch
	for bird in flock:
		var dist:=p.distance_to(bird.perch)
		if dist<65: bird.tick(delta,dist<3.4)
		if dist<nearest:
			singer=bird
			nearest=dist
	if chorus<=0 and singer and not House.in_cellar(p):
		chorus=randf_range(8.0,16.0)
		call_player.global_position=singer.global_position
		call_player.pitch_scale=randf_range(0.86,1.16)
		call_player.play()
