extends Node3D

const START = Vector3(0,7,41)
const DOORS = [Vector3(-12,0,0),Vector3(36,0,24),Vector3(0,-10,23),Vector3(92,0,6)]
const SHOPS = [Vector3(12,0,31),Vector3(-36,0,-18),Vector3(36,0,-38)]
const CRATES = [Vector3(0,0,36),Vector3(-12,0,26),Vector3(12,0,-22),Vector3(-29,0,-36),Vector3(36,0,6)]
const GOODS = [["Salve","Restore health in the field",4,"salves"],["Tempered edge","Increase strike damage",22,"edge"],["Quilted coat","Two extra health segments",18,"coat"],["Soft boots","Move faster while crouched",14,"boots"]]
var save_path="user://oath.v1"
var prefs_path="user://prefs.v1"
var config={"preset":0,"size":1.0,"alpha":0.76,"sensitivity":1.0,"deadzone":0.13,"quality":1,"audio":0.7,"buttons":{}}
var data:Dictionary={}
var story
var city
var siege
var props
var hero
var camera=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var sound=preload("res://sound.gd").new()
var ui
var motion
var watch
var crates=CRATES
var hay=[Vector3(48,0,-36),Vector3(-36,0,34),Vector3(10,0,-12),Vector3(36,0,42)]
var secrets={}
var target
var index=0
var zone=0
var mode="main"
var previous="main"
var saved=false
var yaw=0.0
var pitch=0.23
var shake=0.0
var time=0.0
var stick=Vector2.ZERO
var messages:Array=[]
var cursor=0
var scene_kind=""
var section_time=0.0
var result={}
var tip=""
var tip_time=0.0
var interaction=""
var context=""
var region_time=0.0
var cinematic_pos=START
var cinematic_focus=START
var cinematic_partner
var camera_side=1.0
var read_secret=-1
var ticks=0.0
var qa=false
var debug_web=false

func _ready():
	qa="--qa" in OS.get_cmdline_user_args()
	if qa:
		save_path="user://qa.save"
		prefs_path="user://qa.prefs"
	if OS.has_feature("web"):
		debug_web=JavaScriptBridge.eval("location.search.includes('benchmark')",true)
		config.quality=0
	config.merge(read_file(prefs_path),true)
	saved=not read_file(save_path).is_empty()
	story=load("res://story.gd").new()
	add_child(sound)
	lighting()
	ui=load("res://interface.gd").new()
	var layer=CanvasLayer.new()
	add_child(layer)
	ui.g=self
	layer.add_child(ui)
	display()
	screen("main")
	print("OATH_READY")
	if OS.has_feature("web"): JavaScriptBridge.eval("window.oathReady?.()",true)

func lighting():
	add_child(camera)
	camera.far=240
	camera.near=0.07
	camera.current=true
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var mat=ShaderMaterial.new()
	mat.shader=load("res://evening.gdshader")
	sky.sky_material=mat
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c7d4ee")
	env.ambient_light_energy=0.66
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=5
	env.fog_depth_end=155
	env.fog_depth_curve=1.36
	env.fog_density=0.94
	env.fog_light_color=Color("f7c198")
	env.fog_sky_affect=0
	add_child(sun)
	sun.rotation_degrees=Vector3(-32,145,0)
	sun.light_color=Color("ffdbab")
	sun.light_energy=1.07
	sun.directional_shadow_max_distance=36
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias=0.07

func display():
	sound.volume(config.audio)
	sun.shadow_enabled=config.quality>0
	get_viewport().scaling_3d_scale=[0.6,0.82,1.0][config.quality]
	get_viewport().msaa_3d=Viewport.MSAA_2X if config.quality==2 else Viewport.MSAA_DISABLED
	if config.quality==0: Engine.max_fps=30
	else: Engine.max_fps=60

func actor(kind:String,p:Vector3,variant=0):
	var a=load("res://actor.gd").new()
	add_child(a)
	a.position=p
	a.setup(kind,variant)
	a.act("idle")
	return a

func build():
	city=load("res://city.gd").new()
	add_child(city)
	city.build()
	siege=preload("res://siege.gd").new()
	city.add_child(siege)
	props=load("res://props.gd").new()
	add_child(props)
	props.build()
	for s in story.steps:
		if s.type=="hide" and not s.pos in hay: hay.append(s.pos)
	for p in DOORS:
		props.make("door",p+(Vector3.BACK*1.41 if region(p)!=0 else Vector3.RIGHT*2.53))
	for pair in [["shop",SHOPS],["hay",hay],["vault",CRATES]]:
		for p in pair[1]: props.make(pair[0],p)
	hero=actor("hero",START)
	for i in story.secrets.size(): secrets[i]=props.make("secret",story.secrets[i].pos)

func read_file(path:String) -> Dictionary:
	if OS.has_feature("web"):
		var saved_text=JavaScriptBridge.get_interface("window").oathRead(path)
		if saved_text is String and not saved_text.is_empty():
			var obj=Marshalls.base64_to_variant(saved_text,false)
			if obj is Dictionary and obj.get("version")==1: return obj
	if not FileAccess.file_exists(path): return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if not f: return {}
	var value=f.get_var(false)
	if value is Dictionary and value.get("version")==1: return value
	return {}

func write_file(path:String,value:Dictionary):
	value.version=1
	var backed_up=false
	if OS.has_feature("web"):
		backed_up=JavaScriptBridge.get_interface("window").oathWrite(path,Marshalls.variant_to_base64(value,false))
	var f=FileAccess.open(path+".new",FileAccess.WRITE)
	if f:
		f.store_var(value,false)
		f.close()
		if DirAccess.rename_absolute(path+".new",path)==OK: return true
	if not backed_up: toast("Could not save this checkpoint")
	return backed_up

func checkpoint(update_pos=true):
	if update_pos and motion.grounded:
		data.pos=hero.position
		data.face=yaw
	data.index=index
	saved=write_file(save_path,data)

func start_game(resume=false):
	if city==null: build()
	data={"index":0,"flags":{},"found":[],"hp":6,"coins":5,"edge":0,"salves":2,"coat":0,"boots":0,"pos":START,"face":0.0,"epilogue":false}
	if resume: data.merge(read_file(save_path),true)
	index=clampi(data.index,0,story.steps.size()-1)
	if watch: watch.clear_all()
	watch=preload("res://watch.gd").new(self)
	watch.seed_city()
	relocate(data.pos)
	yaw=data.face
	data.hp=clampi(data.hp,1,max_hp())
	for i in secrets: secrets[i].visible=not i in data.found
	setup_step()
	if data.epilogue:
		result=story.ending(data.flags,data.found.size())
		screen("ending")
	elif not resume:
		checkpoint()
		dialogue(story.intro,"intro")
	else:
		screen("play")
		toast("Checkpoint restored")

func relocate(p:Vector3):
	zone=region(p)
	hero.position=p
	hero.visible=true
	motion=preload("res://traverse.gd").new(self)
	yaw=0
	pitch=0.23
	region_time=0.42
	city.visible=zone==0
	sun.visible=zone==0
	env.ambient_light_energy=0.54 if zone==0 else 0.39
	env.fog_light_color=Color("f7c198") if zone==0 else Color("235056")
	env.fog_depth_end=155 if zone==0 else 52
	env.background_mode=Environment.BG_SKY if zone==0 else Environment.BG_COLOR
	env.background_color=Color("152532")
	hour()
	refresh_context()

func hour():
	var part=0 if index<5 else (1 if index<10 else (2 if index<14 else (3 if index<19 else 4)))
	var grade=[Color("ffffff"),Color("ffb689"),Color("b27d95"),Color("525374"),Color("fc9678")][part]
	sun.light_color=[Color("ffdbab"),Color("ffb478"),Color("e08162"),Color("9fb5ff"),Color("ffb88a")][part]
	sun.light_energy=[1.07,0.96,0.83,0.59,1.08][part]
	sun.rotation_degrees=Vector3([-32,-22,-14,-44,-19][part], [145,146,153,155,32][part],0)
	if zone==0:
		env.fog_light_color=Color("f7c198")*grade
		env.ambient_light_color=[Color("bfcee8"),Color("a7bddf"),Color("a3a9d2"),Color("8993c4"),Color("a7b3d1")][part]
	else: env.ambient_light_color=Color("c7d4ee")
	env.sky.sky_material.set_shader_parameter("tint",grade)
	env.sky.sky_material.set_shader_parameter("dawn",part==4)

func region(p:Vector3) -> int:
	return 1 if p.y< -4 else (2 if p.x>75 else 0)

func step() -> Dictionary:
	return story.steps[index]

func max_hp() -> int: return 6+2*data.coat

func setup_step():
	hour()
	if is_instance_valid(target): target.queue_free()
	target=null
	var s=step()
	match s.type:
		"talk","rescue":
			target=actor(s.get("npc","civilian"),s.pos,1 if s.type=="rescue" or s.get("npc")=="civilian" else 0)
		"inspect","steal":
			target=props.make("inspect",s.pos)
	watch.objective()
	motion.landed_leap=false
	refresh_context()

func waypoint() -> Vector3:
	var s=step()
	var dest=region(s.pos)
	if zone!=dest:
		if zone!=0: return DOORS[zone+1]
		return DOORS[dest-1]
	if s.type=="leap" and not motion.landed_leap:
		return Vector3(48,12,-42)
	if s.type in ["fight","boss","rescue"] and not watch.defeated():
		for a in watch.mission:
			if a.hp>0: return a.node.position
	return s.pos

func toast(text:String,secs=2.6):
	tip=text
	tip_time=secs

func screen(id:String):
	mode=id
	section_time=0
	ui.reset()
	if motion: motion.sprint=false
	if city:
		city.visible=zone==0 and id!="main"
		props.visible=id!="main"
	if id!="play": sound.tension(false)

func dialogue(lines:Array,kind:String):
	messages=lines
	cursor=0
	scene_kind=kind
	cinematic_pos=hero.position
	cinematic_focus=hero.position
	cinematic_partner=null
	if kind=="step" and hero.position.distance_to(step().pos)<5:
		cinematic_focus=step().pos
		if step().type in ["talk","rescue"]:
			cinematic_partner=target
		elif step().type=="boss" and not watch.mission.is_empty():
			cinematic_partner=watch.mission[0].node
			cinematic_focus=cinematic_partner.position
		if cinematic_partner:
			var delta:Vector3=cinematic_focus-cinematic_pos
			if delta.length()<1.55:
				var offset=motion.facing if delta.length()<0.1 else delta.normalized()
				var q=motion.bounds(cinematic_focus-offset*1.86)
				if not motion.solid(q) and absf(motion.height(q)-q.y)<0.2:
					cinematic_pos=q
					hero.position=q
					delta=cinematic_focus-q
			var dir=Vector3(delta.x,0,delta.z).normalized()
			motion.facing=dir
			hero.rotation.y=atan2(-dir.x,-dir.z)
			cinematic_partner.rotation.y=atan2(dir.x,dir.z)
			var check=cinematic_pos.lerp(cinematic_focus,0.5)+dir.rotated(Vector3.UP,PI/2)*3
			camera_side=-1.0 if motion.solid(check) else 1.0
	motion.vel=Vector3.ZERO
	watch.lock=0
	motion.hidden=false
	screen("dialogue")
	if messages.is_empty(): advance()

func line():
	return messages[cursor] if cursor<messages.size() else ["",""]

func advance(skip=false):
	if mode!="dialogue": return
	cursor=messages.size() if skip else cursor+1
	section_time=0
	if cursor<messages.size(): return
	if scene_kind=="intro": screen("play")
	elif scene_kind=="ending": screen("ending")
	elif step().has("options"): screen("choice")
	else: finish()

func choose(option:int):
	if mode!="choice": return
	data.flags[step().flag]=option
	finish()

func finish():
	data.coins+=5
	data.hp=mini(max_hp(),data.hp+2)
	if index==story.steps.size()-1:
		result=story.ending(data.flags,data.found.size())
		data.epilogue=true
		checkpoint()
		sound.cue("end")
		dialogue(result.lines,"ending")
		return
	index+=1
	setup_step()
	checkpoint()
	screen("play")
	sound.cue("quest")
	toast("Oath fulfilled     +5 coins   ·   Checkpoint saved",2.0)

func accomplish():
	if mode!="play": return
	sound.cue("quest")
	dialogue(story.dialogue(index,data.flags),"step")

func refresh_context():
	interaction=""
	context=""
	read_secret=-1
	var p:Vector3=hero.position
	var s=step()
	var near=p.distance_to(s.pos)<2.85
	if near and s.type in ["talk","inspect","steal","rescue","hide"]:
		if s.type=="rescue" and not watch.defeated(): return
		interaction="mission"
		context={"talk":"Speak","inspect":"Examine","steal":"Steal","rescue":"Free captive","hide":"Hide"}[s.type]
		return
	for i in secrets:
		if i not in data.found and p.distance_to(story.secrets[i].pos)<2.6:
			interaction="secret"
			read_secret=i
			context="Read fragment"
			return
	for i in DOORS.size():
		if p.distance_to(DOORS[i])<2.8:
			interaction="door"+str(i)
			context=["Enter cistern","Enter archive","Return to city","Return to city"][i]
			return
	for q in SHOPS:
		if p.distance_to(q)<3.1:
			interaction="shop"
			context="Trade"
			return
	for q in hay:
		if p.distance_to(q)<2.2:
			interaction="hide"
			context="Leave cover" if motion.hidden else "Hide"
			return

func interact():
	if not motion.grounded: return
	refresh_context()
	if interaction.begins_with("door"):
		var i=int(interaction.right(1))
		relocate(DOORS[(i+2)%4]+(Vector3.FORWARD*1.65 if i<2 else Vector3.RIGHT*1.65))
		sound.cue("door")
		toast(["The drowned cistern","The scribes’ archive","The potters’ road","The eastern bazaar"][i])
		return
	match interaction:
		"mission":
			if step().type=="hide": motion.hidden=true
			if watch.alert>=1 and step().type in ["steal","talk","rescue"]:
				toast("Lose the watch first")
			else: accomplish()
		"hide": motion.hidden=not motion.hidden
		"shop":
			if watch.alert<1: screen("shop")
			else: toast("Lose the watch first")
		"secret":
			data.found.append(read_secret)
			secrets[read_secret].visible=false
			data.coins+=8
			checkpoint(false)
			screen("secret")
			sound.cue("secret")
		_: toast("Follow the gold diamond  ·  Open the map for routes")

func buy(i:int):
	var item=GOODS[i]
	if data.coins<item[2] or (i!=0 and data[item[3]]>0): return false
	data.coins-=item[2]
	data[item[3]]+=1
	if i==2: data.hp+=2
	checkpoint(false)
	sound.cue("coin")
	return true

func command(id:String):
	if mode!="play": return
	match id:
		"jump": motion.jump()
		"roll": motion.dodge()
		"attack": watch.attack()
		"silent": watch.attack(true)
		"parry": watch.parry()
		"sneak":
			motion.crouch=not motion.crouch
			motion.sprint=false
		"sprint":
			motion.sprint=not motion.sprint
			motion.crouch=false
		"lure": watch.distract()
		"use": interact()
		"heal":
			if data.salves>0 and data.hp<max_hp():
				data.salves-=1
				data.hp=max_hp()
				sound.cue("secret")
				toast("Salve applied")
			else: toast("No salve needed" if data.hp==max_hp() else "Out of salves")
		"pause","inventory","map":
			previous="pause"
			screen(id)

func _physics_process(dt):
	if mode!="play": return
	ticks+=dt
	tip_time-=dt
	region_time-=dt
	shake=maxf(0,shake-dt)
	stick=ui.movement(dt)
	motion.tick(dt,stick)
	watch.tick(dt)
	if mode!="play": return
	sound.tension(watch.alert>=1)
	refresh_context()
	var s=step()
	if target and s.type in ["talk","rescue"] and target.position.distance_to(hero.position)<6:
		watch.turn(target,hero.position-target.position,dt)
	var near=hero.position.distance_to(s.pos)<2.45
	match s.type:
		"fight","boss":
			if watch.defeated(): accomplish()
		"reach":
			if near and motion.grounded: accomplish()
		"sneak":
			if near and watch.alert<1 and motion.grounded: accomplish()
		"leap":
			if motion.landed_leap: accomplish()

func _process(dt):
	time+=dt
	section_time+=dt
	if hero and mode in ["play","dialogue","choice","dead"]:
		if zone==0: siege.drift(dt,hero.position)
		motion.animate(dt)
		orbit(dt)
	ui.queue_redraw()
	if debug_web:
		var state={"mode":mode,"scene":scene_kind,"index":index,"fps":Engine.get_frames_per_second(),"yaw":yaw,"device":ui.device,"scale":config.size,"layout":config.buttons.size(),"focus":ui.focus,"line":cursor}
		if hero: state.merge({"x":hero.position.x,"y":hero.position.y,"z":hero.position.z,"action":watch.pose,"motion":motion.motion,"hp":data.hp,"stick":ui.axis.length(),"looking":ui.looking,"deviceClock":ticks,"anim":hero.state,"animPos":hero.player.current_animation_position})
		JavaScriptBridge.eval("window.oath="+JSON.stringify(state),true)

# Shoulder orbit adapted from Hasan Eyildirim's MIT controller; geometry is
# sampled against the same column function used by player movement.
func orbit(dt:float):
	var p:Vector3=hero.position
	var focus=p+Vector3.UP*1.35
	var angle=yaw
	var tilt=pitch
	var dist=4.75 if zone==0 else 3.65
	var fov=63.0
	if mode in ["dialogue","choice"]:
		var t=minf(1,section_time/6.0)
		if scene_kind=="intro" and cursor==0:
			angle=-0.42+t*0.52
			tilt=0.32-t*0.16
			dist=10-t*4.4
		else:
			focus=cinematic_pos.lerp(cinematic_focus,0.35 if cursor%2==0 else 0.68)+Vector3.UP*1.32
			var delta:Vector3=cinematic_focus-cinematic_pos
			var speaker=line()[0]=="Leon"
			if is_instance_valid(cinematic_partner):
				var mid=cinematic_pos.lerp(cinematic_focus,0.5)
				var speaker_pos=cinematic_pos if speaker else cinematic_focus
				var close=cursor>0 and cursor%3!=0
				focus=mid.lerp(speaker_pos,0.79 if close else 0.08)+Vector3.UP*(1.55 if close else 1.27)
				angle=atan2(delta.x,delta.z)+camera_side*((0.83 if speaker else 2.32) if close else 1.53)+t*0.09
				dist=(2.18 if close else 3.8)-0.25*t
				cinematic_partner.act("dead" if step().type=="boss" else ("idle" if speaker else "talk"))
			else:
				angle=(atan2(delta.x,delta.z) if delta.length()>0.5 else yaw)+1.2+0.8*(cursor%2)+t*0.28
				dist=3.45-0.8*t
			tilt=0.08+0.06*t
			fov=49
			if step().type=="boss" and is_instance_valid(cinematic_partner):
				focus.y-=0.74
				tilt=0.45
	elif motion.motion=="dive":
		angle+=motion.elapsed*0.85
		tilt=0.78
		dist=6.7
	elif motion.sprint and motion.move.length()>0.1: fov=70
	var v=Vector3(sin(angle)*cos(tilt),sin(tilt),cos(angle)*cos(tilt))
	var arm=v*dist+Vector3(cos(angle),0,-sin(angle))*0.46
	var end=focus
	for i in range(1,23):
		var q=focus+arm*(float(i)/22)
		if zone!=0 and q.distance_to(motion.bounds(q,0.98))>0.02: break
		if motion.obstructed(q,true): break
		if q.y<motion.height(q)+0.28: break
		end=q
	if end.distance_to(focus)<0.26: end=focus+v*0.28
	camera.position=end+Vector3(randf_range(-1,1),randf_range(-1,1),0)*shake*0.35
	camera.fov=lerpf(camera.fov,fov,1-exp(-6*dt))
	camera.look_at(focus)
