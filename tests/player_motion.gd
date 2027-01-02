extends Node
## Run with godot --headless res://tests/player_motion.tscn
var errors := 0
var sheets := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func scan(folder: String) -> void:
	for sub in DirAccess.get_directories_at(folder):
		scan(folder.path_join(sub))
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() != "png": continue
		var path := folder.path_join(file)
		var sheet := file.get_basename()
		if sheet.begins_with("attack_"): sheet = "attack"
		var tex: Texture2D = load(path)
		sheets += 1
		check(tex != null and tex.get_width() * 8 == tex.get_height() * Doll.COLUMNS.get(sheet, -1), path)

func check_fighter_moves() -> void:
	for id in Items.ALL:
		if not Classes.two_handed(id): continue
		var w: String=Items.ALL[id].weapon
		for heavy in [false,true]:
			for last in [false,true]:
				var move:=Player.grip_move(w,heavy,last,false)
				check(move!="","Two hands "+id)
				var sheet: String=Doll.PLAYER_ANIMS[move][0]
				check(Doll.texture(Doll._held(id),sheet)!=null,"Two-handed sheet "+id+" "+sheet)
	var fx := Fx.new()
	add_child(fx)
	var names := []
	for row in 8:
		check(Doll.torso_row("backswing",2,row) == (row+4)%8, "Cape turns with shoulders")
		check(Doll.torso_row("backswing",6,row) == row, "Facing restored at impact")
	for job in ["knight","spearman","berserker"]:
		var weapon: String = Jobs.ALL[job].weapons[0]
		for i in 4:
			var heavy := i == 3
			var move := Player.fighter_move(job, heavy, i == 2, i == 1)
			check(move != "" and move not in names, job + " move " + str(i))
			names.append(move)
			var contact := 6 if job == "berserker" or move == "reap" else 4
			for speed in [.75,1.0,2.0]:
				var hit: float = .2/speed
				check(Player.weapon_frame(move,hit-.0001,hit,hit*2) == contact-1,move + " windup")
				check(Player.weapon_frame(move,hit,hit,hit*2) == contact,move + " impact")
			for f in (10 if contact == 6 else 8):
				var pose := Player.strike_pose(move,f,heavy)
				if job == "spearman" and i != 2:
					check(pose == [move,f] and Doll.PLAYER_ANIMS[move][0] == "thrust", move + " grip")
				elif contact == 6:
					var sheet := "sweep" if move == "reap" else "swing"
					check(pose == [move,f] and Doll.PLAYER_ANIMS[move][0] == sheet,move + " two hands")
				else:
					check(pose[0] in ["attack","heavy"] and pose[1] in range(8),move + " frame")
			var spec: Dictionary = Classes.WEAPONS[weapon].duplicate(true)
			spec.merge(spec.heavy if heavy else Classes.COMBOS[weapon][i],true)
			fx.swing(Vector3.ZERO,0,spec.range,spec.arc,move,i >= 2,i == 1)
			var mesh := fx.get_child(-1) as MeshInstance3D
			check(mesh != null and mesh.mesh.get_aabb().size.z > 0,move + " trail")
	check(Player.fighter_move("",false,false,false) == "", "Base class attack")
	await get_tree().create_timer(.5).timeout
	check(fx.get_child_count() == 1, "Fighter trails retired")
	fx.queue_free()

func check_ranger_moves() -> void:
	for job in ["bowman","longbowman","crossbowman"]:
		var kind: String = Jobs.ALL[job].weapons[0]
		for variant in ["male","female"]:
			var hero := Game.new_character("ranger",variant)
			hero.job = job
			hero.equip.main = {"id":Jobs.ALL[job].gift[0]}
			for id in Jobs.ALL[job].skills:
				if Jobs.SKILLS[id].type != "active": continue
				var pose := JobSkills.skill_pose(id,.011)
				check(pose[1]==4 and JobSkills.skill_pose(id,-.001)[1]==3,id+" release")
				for row in 8:
					check(Doll.textures(hero,pose[0],row).size()>=3,id+" layers")
			for i in 4:
				var spec := Classes.weapon(hero,kind,i == 3)
				if i < 3: spec.merge(Classes.combo(hero,kind)[i],true)
				var move := Player.ranger_move(job,spec.get("count",1))
				check((move == "triple_shot") == (job == "bowman" and i == 2),job+" arrow count")
				check(Doll.textures(hero,move,2).size() >= 3,job+" outfit and weapon")
				for speed in [.75,1.0,2.0]:
					var hit: float = spec.hit/speed
					check(Player.weapon_frame(move,hit-.0001,hit,spec.time/speed) == 3,move+" ready")
					check(Player.weapon_frame(move,hit,hit,spec.time/speed) == 4,move+" release")
					check(Player.strike_pose(move,4,i == 3) == [move,4],move+" pose")
	for f in 8:
		check(Player.reload_frame(1.7*(1-(f+.5)/8),1.7) == f,"Crossbow reload")
	check(Player.ranger_move("",1) == "","Base Ranger unchanged")

func check_thief_moves() -> void:
	var fx := Fx.new()
	add_child(fx)
	for job in ["rogue","ninja","stalker"]:
		var kind: String = Jobs.ALL[job].weapons[0]
		for variant in ["male","female"]:
			var hero := Game.new_character("thief",variant)
			hero.job = job
			hero.equip.main = {"id":Jobs.ALL[job].gift[0]}
			hero.equip.off = {"id":"twinfang"} if job == "rogue" else null
			var steps := Classes.combo(hero,kind)
			for i in steps.size()+1:
				var heavy := i == steps.size()
				var spec := Classes.weapon(hero,kind,heavy)
				if not heavy: spec.merge(steps[i],true)
				var move := Player.thief_move(job,i,heavy)
				var pose := Player.strike_pose(move,4,heavy)
				check(Doll.PLAYER_ANIMS[pose[0]][0] == "blades",move + " pose")
				for row in 8:
					check(Doll.textures(hero,pose[0],row).size() >= (3 if job == "rogue" else 2),move+" layers")
				for speed in [.75,1.0,2.0]:
					var hit: float = spec.hit/speed
					check(Player.weapon_frame(move,hit-.0001,hit,spec.time/speed) == 3,move+" windup")
					check(Player.weapon_frame(move,hit,hit,spec.time/speed) == 4,move+" hit")
				if spec.kind == "ranged":
					check(move == "star_cast" and spec.proj == "star","Ninja release")
				else:
					check((move == "whirl") == (spec.arc == 360),move+" spin arc")
					fx.swing(Vector3.ZERO,0,spec.range,spec.arc,move,heavy or i == steps.size()-1,i%2 == 1)
					var mesh := fx.get_child(-1) as MeshInstance3D
					check(mesh != null and mesh.mesh.get_aabb().size.z > 0,move+" trail")
	await get_tree().create_timer(.5).timeout
	check(fx.get_child_count() == 1,"Blade trails retired")
	fx.queue_free()

func check_mage_skills() -> void:
	for job in Shot.MAGIC:
		for id in Jobs.ALL[job].skills:
			if Jobs.SKILLS[id].type != "active": continue
			for tick in range(-18,ceili(100*JobSkills.SKILL_TIMES[id])):
				var pose := JobSkills.skill_pose(id,tick*.01)
				check(pose[1]>=0 and pose[1]<Doll.PLAYER_ANIMS[pose[0]][2],id+" frame")
			for variant in ["male","female"]:
				var hero := Game.new_character("magician",variant)
				hero.job=job
				hero.equip.main={"id":Jobs.ALL[job].gift[0]}
				for row in 8:
					check(Doll.textures(hero,JobSkills.skill_pose(id,0)[0],row).size()>=2,id+" layers")
	for kind in Fx.MageArt.LIFE.keys()+["pool","cloud","vortex","glacial_lances"]:
		var art := Fx.MageArt.new(kind,[])
		art._life=Fx.MageArt.LIFE.get(kind,1.0)
		for phase in [.0,.18,.5,.87]:
			art.paint(phase*art._life)
			check(art.vertices.size()>0 and art.vertices.size()==art.shades.size(),kind+" mesh")
			check(Array(art.vertices).all(func(v:Vector3): return v.is_finite()),kind+" coordinates")
		art.free()

func check_magic() -> void:
	for job in Shot.MAGIC:
		for kind in Jobs.ALL[job].weapons:
			for i in 4:
				var heavy := i == 3
				var move := Player.magic_move(job,heavy,i == 2)
				var spec := Classes.weapon({"job":job},kind,heavy)
				var contact := int(Doll.PLAYER_ANIMS[move][2]/2)
				check((spec.kind == "melee") == (move == "sun_smite"),move+" damage mode")
				for speed in [.75,1.0,2.0]:
					var hit: float = spec.hit/speed
					var duration: float = spec.time/speed
					check(Player.weapon_frame(move,hit-.0001,hit,duration) == contact-1,move+" charge")
					check(Player.weapon_frame(move,hit,hit,duration) == contact,move+" release")
					check(Player.weapon_frame(move,duration-.0001,hit,duration) == contact*2-1,move+" recovery")
					check(Player.strike_pose(move,contact,heavy) == [move,contact],move+" pose")
				if spec.kind == "ranged":
					var cast := Shot.model(spec.proj,job)
					var base := Shot.model(spec.proj)
					check(cast.mesh != base.mesh and cast.mesh.get_surface_count() == 2,move+" projectile")
					cast.free()
					base.free()
		for variant in ["male","female"]:
			var hero := Game.new_character("magician",variant)
			hero.job = job
			hero.equip.main = {"id":Jobs.ALL[job].gift[0]}
			for row in 8:
				for heavy in [false,true]:
					var move := Player.magic_move(job,heavy,false)
					check(Doll.textures(hero,move,row).size() >= 4,move+" layers")
	check(Player.magic_move("",false,false) == "", "Base magician unchanged")

func check_pirate_skills() -> void:
	for job in ["brawler","gunslinger","bomber"]:
		for id in Jobs.ALL[job].skills:
			if Jobs.SKILLS[id].type != "active": continue
			for tick in range(-18,ceili(100*JobSkills.SKILL_TIMES[id])):
				var pose := JobSkills.skill_pose(id,tick*.01)
				check(pose[1]>=0 and pose[1]<Doll.PLAYER_ANIMS[pose[0]][2],id+" frame")
			for variant in ["male","female"]:
				var hero := Game.new_character("pirate",variant)
				hero.job=job
				hero.equip.main={"id":Jobs.ALL[job].gift[0]}
				for row in 8:
					check(Doll.textures(hero,JobSkills.skill_pose(id,0)[0],row).size()>=2,id+" layers")
	for id in JobSkills.PIRATE_BEATS:
		var beats: Array=JobSkills.PIRATE_BEATS[id]
		for i in beats[0]:
			var pose := JobSkills.skill_pose(id,beats[2]+i*beats[1])
			check(pose[1]==(4 if pose[0]=="uppercut" else 3),id+" hit "+str(i))
	check(JobSkills.skill_pose("ground_pound",.42)==["hammer_drop",5],"slam contact")
	for kind in Fx.PirateArt.LIFE.keys()+["keg","mine","tracer"]:
		var art := Fx.PirateArt.new(kind,[])
		art.beat=30
		art._life=Fx.PirateArt.LIFE.get(kind,1.0)
		for phase in [.0,.18,.5,.87]:
			art.paint(phase*art._life)
			check(art.vertices.size()>0 and art.vertices.size()==art.shades.size(),kind+" mesh")
			check(Array(art.vertices).all(func(v:Vector3): return v.is_finite()),kind+" coordinates")
		art.free()

func check_pirates() -> void:
	for job in ["brawler","gunslinger","bomber"]:
		var kind: String = Jobs.ALL[job].weapons[0]
		var steps := Classes.combo({"job":job},kind)
		for variant in ["male","female"]:
			var hero := Game.new_character("pirate",variant)
			hero.job = job
			hero.equip.main = {"id":Jobs.ALL[job].gift[0]}
			hero.equip.off = {"id":"twin_revolver"} if job == "gunslinger" else null
			for i in steps.size()+1:
				var heavy := i == steps.size()
				var move := Player.pirate_move(job,i,heavy)
				var spec := Classes.weapon(hero,kind,heavy)
				var contact := int(Doll.PLAYER_ANIMS[move][2]/2)
				for speed in [.75,1.0,2.0]:
					var pace: float = 1.0 if heavy else steps[i].get("pace",1.0)
					var hit: float = spec.hit*pace/speed
					var duration: float = spec.time*pace/speed
					check(Player.weapon_frame(move,hit-.0001,hit,duration) == contact-1,move+" windup")
					check(Player.weapon_frame(move,hit,hit,duration) == contact,move+" contact")
					check(Player.weapon_frame(move,duration-.0001,hit,duration) == contact*2-1,move+" recovery")
					check(Player.strike_pose(move,contact,heavy) == [move,contact],move+" pose")
				for row in 8:
					check(Doll.textures(hero,move,row).size() >= (4 if job == "gunslinger" else 3),move+" layers")
	check(Player.pirate_move("",0,false) == "", "Base pirate unchanged")
	check(Doll.torso_row("backfist",2,0) == 4, "Backfist turns cape")

func check_fighter_skills() -> void:
	for job in ["knight","spearman","berserker"]:
		for variant in ["male","female"]:
			var hero := Game.new_character("fighter",variant)
			hero.equip.main = null if job == "knight" else {"id":Jobs.ALL[job].gift[0]}
			hero.equip.off = {"id":"wooden_shield"} if job == "knight" else null
			var checked := {}
			for id in Jobs.ALL[job].skills:
				if Jobs.SKILLS[id].type != "active": continue
				for tick in range(-18,ceili(100*JobSkills.SKILL_TIMES[id])):
					var pose := JobSkills.fighter_pose(id,tick*.01)
					var spec: Array = Doll.PLAYER_ANIMS[pose[0]]
					check(pose[1]>=0 and pose[1]<spec[2],id+" frame")
					if checked.has(spec[0]): continue
					checked[spec[0]] = true
					for row in 8:
						check(Doll.textures(hero,pose[0],row).size()>=2,id+" weapon")
	for i in 8:
		var pose := JobSkills.fighter_pose("thousand_thrusts",.011+i*JobSkills.THRUST_GAP)
		check(pose == ["jab_high" if i%2 else "jab",4],"Thrust "+str(i))
	check(JobSkills.fighter_pose("skyfall",.66) == ["plunge",8],"Skyfall contact")
	check(JobSkills.fighter_pose("bulwark_slam",0) == ["shield_drop",4],"Shield contact")
	check(JobSkills.fighter_pose("earthsplitter",0) == ["rupture",6],"Earthsplitter contact")

func check_fighter_art() -> void:
	var fx := Fx.new()
	add_child(fx)
	for kind in Fx.FighterArt.LIFE:
		fx.fighter(kind,Vector3.ZERO,.4)
		var art := fx.get_child(-1) as Fx.FighterArt
		for phase in [.18,.50,.87]:
			art.paint(phase*art._life)
			check(art.mesh.get_surface_count()==1 and art.vertices.size()==art.shades.size(),kind+" mesh")
			check(art.vertices.size()%3==0 and Array(art.vertices).all(func(v:Vector3): return v.is_finite()),kind+" triangles")
		art._physics_process(art._life+.01)
		check(art.is_queued_for_deletion(),kind+" cleanup")
	fx.free()

func check_ranger_art() -> void:
	for i in 10:
		var t := .011+i*JobSkills.REPEATER_GAP
		check(JobSkills.skill_pose("repeater",t)==["bolt_shot",4],"Repeater bolt "+str(i))
	var fx := Fx.new()
	add_child(fx)
	for kind in Fx.RangerArt.LIFE:
		var art := Fx.RangerArt.new(kind,[])
		art.impact(Vector3.ZERO,Fx.RangerArt.LIFE[kind],Vector3.BACK*5)
		for phase in [.18,.50,.87]:
			art.paint(phase*art._life)
			check(art.mesh.get_surface_count()==1 and art.vertices.size()==art.shades.size(),kind+" mesh")
			check(art.vertices.size()%3==0 and Array(art.vertices).all(func(v:Vector3): return v.is_finite()),kind+" triangles")
		art._physics_process(art._life+.01)
		check(art.is_queued_for_deletion(),kind+" cleanup")
	fx.free()

func check_ranger_fixes() -> void:
	for angle in [-PI/2,PI/2]:
		var sign_back := Player.flip_sign(angle,true)
		var top := Basis(Vector3.BACK,sign_back*TAU*.75)*Vector3.UP
		check(top.x*sin(angle)<0 and sign_back==-Player.flip_sign(angle,false),"Volley backflip")
	for drop in [Vector2(2,0),Vector2(14,-2),Vector2(36,3)]:
		check(Shot.sky_path(drop,0)==Vector2.ZERO,"Skypiercer release")
		check(Shot.sky_path(drop,.5).y>maxf(drop.y,0),"Skypiercer apex")
		check(Shot.sky_path(drop,1).is_equal_approx(drop),"Skypiercer descent")
	for i in 8:
		check(Weave.rain_offset(i,1.5,true).length()<=1.12,"Rain of Ruin cluster")

func check_thief_skills() -> void:
	var fx := Fx.new()
	add_child(fx)
	for job in ["rogue","ninja","stalker"]:
		for id in Jobs.ALL[job].skills:
			if Jobs.SKILLS[id].type != "active": continue
			for tick in range(-18,ceili(100*JobSkills.SKILL_TIMES[id])):
				var pose := JobSkills.skill_pose(id,tick*.01)
				check(pose[1]>=0 and pose[1]<Doll.PLAYER_ANIMS[pose[0]][2],id+" frame")
			for variant in ["male","female"]:
				var hero := Game.new_character("thief",variant)
				hero.job=job
				hero.equip.main={"id":Jobs.ALL[job].gift[0]}
				hero.equip.off={"id":"twinfang"} if job=="rogue" else null
				for row in 8:
					var move: String=JobSkills.skill_pose(id,.14)[0]
					check(Doll.textures(hero,move,row).size()>=(3 if job=="rogue" else 2),id+" layers")
	for i in 8:
		check(JobSkills.skill_pose("flurry",.131+i*JobSkills.FLURRY_GAP)==["return_cut" if i%2 else "quick_cut",4],"Flurry "+str(i))
	for kind in Fx.ThiefArt.LIFE:
		fx.thief(kind,Vector3.ZERO,0.0)
		var art := fx.get_child(-1) as Fx.ThiefArt
		for phase in [.18,.5,.87]:
			art.paint(phase*art._life)
			check(art.vertices.size()>0 and art.vertices.size()==art.shades.size(),kind+" mesh")
			check(Array(art.vertices).all(func(v:Vector3): return v.is_finite()),kind+" coordinates")
		art._physics_process(art._life+.01)
		check(art.is_queued_for_deletion(),kind+" cleanup")
	for kind in Fx.ThiefArt.STARS:
		var shot := Shot.new()
		var art := Fx.ThiefArt.new(kind,[])
		art.source=shot
		art.impact(Vector3.ZERO,2)
		check(art.vertices.size()>0,kind+" star")
		shot.free()
		art._physics_process(.01)
		check(art.is_queued_for_deletion(),kind+" cleanup")
	fx.free()

func check_cartwheel() -> void:
	for variant in ["male","female"]:
		var ranger := Game.new_character("ranger",variant)
		for row in 8:
			check(Doll.wheel_row(row) not in [0,4],"Cartwheel keeps limbs apart")
			var layers := Doll.layers(ranger,row in [3,4,5],"wheel")
			for layer in layers:
				check(not layer.begins_with("weapon/"),"Cartwheel hands free")
				if Doll.texture(layer,"base")!=null:
					check(Doll.texture(layer,"wheel")!=null,"Cartwheel "+layer)
			check(Doll.textures(ranger,"cartwheel",row).size()>=2,"Cartwheel body and hood")

func check_starters() -> void:
	for cls in Classes.ALL:
		for id in Classes.ALL[cls].skills:
			if Classes.SKILLS[id].type!="active": continue
			for tick in range(-18,ceili(JobSkills.SKILL_TIMES[id]*100)):
				var pose := JobSkills.skill_pose(id,tick*.01)
				check(pose[1]>=0 and pose[1]<Doll.PLAYER_ANIMS[pose[0]][2],id+" frame")
			for variant in ["male","female"]:
				var hero := Game.new_character(cls,variant)
				if id=="shield_bash": hero.equip.main=null
				for row in 8:
					check(Doll.textures(hero,JobSkills.STARTER_MOVES[id],row).size()>=2,id+" layers")
	for kind in Fx.StarterArt.TIMES.keys()+Fx.StarterArt.PROJECTILES.keys():
		var art := Fx.StarterArt.new(kind,[])
		art._life=Fx.StarterArt.TIMES.get(kind,0.0)
		for t in [.02,.11,.18]:
			art.paint(t)
			check(art.vertices.size()>0 and art.vertices.size()==art.shades.size(),kind+" mesh")
			check(Array(art.vertices).all(func(v:Vector3): return v.is_finite()),kind+" coordinates")
		art.free()

func _ready() -> void:
	check_starters()
	check_cartwheel()
	check_thief_skills()
	check_mage_skills()
	check_ranger_fixes()
	check_ranger_art()
	check_fighter_art()
	check_fighter_skills()
	check_pirate_skills()
	check_pirates()
	check_magic()
	await check_thief_moves()
	check_ranger_moves()
	await check_fighter_moves()
	for sheet in Doll.COLUMNS:
		var end := 0
		for a in Doll.PLAYER_ANIMS.values():
			if a[0] == sheet:
				check(a[1] == end, "Gap or overlap in " + sheet)
				end += a[2]
		check(end == Doll.COLUMNS[sheet], "Missing frames in " + sheet)
	for weapon in Classes.WEAPONS:
		var spec: Dictionary = Classes.WEAPONS[weapon]
		for swing in [spec, spec.heavy]:
			for speed in [0.75, 1.0, 1.5, 2.0]:
				var hit: float = swing.hit / speed
				var duration: float = swing.time / speed
				check(Player.strike_frame(hit - 0.0001, hit, duration) == 3, weapon + " early contact")
				check(Player.strike_frame(hit, hit, duration) == 4, weapon + " late contact")
				check(Player.strike_frame(duration - 0.0001, hit, duration) == 7, weapon + " recovery")
	check(Player.water_pose(3, 0, false) == "swim", "Surface stroke")
	check(Player.water_pose(2, .45, true) == "glide", "Submerged glide")
	for cls in Classes.ALL:
		for variant in ["male","female"]:
			var hero := Game.new_character(cls, variant)
			for dye in ["", "dye_ember", "dye_frost", "dye_midnight"]:
				hero.dyes = {"outfit": dye} if dye else {}
				if cls == "fighter":
					hero.equip.main = {"id":"vanguard_spear"}
					hero.equip.off = null
					for move in ["jab","jab_high","lance","reap"]:
						check(Doll.textures(hero,move,2).size() >= 2,variant + " " + dye + " " + move)
					for id in ["ravager","training_greatsword","warren_splitter","sun_kings_verdict"]:
						hero.equip.main = {"id":id}
						check(Doll.textures(hero,"rupture",2).size() >= 2,id + " greatsword")
				var layers := Doll.layers(hero, false, "water")
				check(layers[0].begins_with("creator/"), "Missing swimmer")
				for layer in layers:
					check(not layer.begins_with("weapon/"), "Stowed weapon")
					if layer.begins_with("creator/"):
						check(Doll.texture(layer.get_slice("#",0), "water") != null, layer)
	scan(Doll.DIR)
	check(sheets > 0, "No player sheets found")
	print("Player motion: %d sheets, %d errors" % [sheets, errors])
	Sfx._music.stop()
	await get_tree().create_timer(0.4).timeout
	get_tree().quit(1 if errors else 0)
