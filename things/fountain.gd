extends Node3D
## Ten streams. The highlights accelerate on the way down and break into spray.
var drops := MultiMesh.new()
var clock := 0.0
func _ready() -> void:
	var bead:=SphereMesh.new()
	bead.radial_segments=5
	bead.rings=2
	bead.material=Fx.flat(Color("#b8f8ff"))
	drops.transform_format=MultiMesh.TRANSFORM_3D
	drops.mesh=bead
	drops.instance_count=100
	var spray:=MultiMeshInstance3D.new()
	spray.multimesh=drops
	add_child(spray)
	var water:=AudioStreamPlayer3D.new()
	var loop:AudioStreamWAV=preload("res://assets/audio/spring.wav").duplicate()
	loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
	loop.loop_end=loop.get_length()*loop.mix_rate
	water.stream=loop
	water.bus="Sfx"
	water.unit_size=3
	water.volume_db=-6
	water.max_distance=21
	add_child(water)
	water.play()

func _process(delta:float) -> void:
	clock+=delta
	for i in 10:
		var a:=TAU*i/10
		var along:=Vector3(sin(a),0,cos(a))
		for j in 10:
			var t:=fposmod(clock*1.7+i*0.357+j*0.167,1.0)
			var pos:=along*(0.90+t*0.51)+Vector3.UP*(1.63-1.63*t*t)
			var size:=Vector3(0.067,0.06+0.13*t,0.067)
			if j>=6:
				pos=along*(1.41+0.36*t)+Vector3.UP*(0.06+t*(1-t)*(0.65+0.22*(j-6)))
				size=Vector3.ONE*(0.084-0.05*t)
			drops.set_instance_transform(i*10+j,Transform3D(Basis.from_scale(size),pos))
