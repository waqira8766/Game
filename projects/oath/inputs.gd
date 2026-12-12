extends Control

const KEYMAP={KEY_SPACE:"jump",KEY_E:"use",KEY_SHIFT:"sprint",KEY_C:"sneak",KEY_F:"silent",KEY_J:"attack",KEY_K:"parry",KEY_Q:"roll",KEY_R:"lure",KEY_H:"heal",KEY_ESCAPE:"pause",KEY_P:"pause",KEY_I:"inventory",KEY_M:"map"}
const PAD={JOY_BUTTON_A:"jump",JOY_BUTTON_B:"roll",JOY_BUTTON_X:"attack",JOY_BUTTON_Y:"use",JOY_BUTTON_LEFT_SHOULDER:"parry",JOY_BUTTON_RIGHT_SHOULDER:"silent",JOY_BUTTON_LEFT_STICK:"sprint",JOY_BUTTON_RIGHT_STICK:"sneak",JOY_BUTTON_START:"pause",JOY_BUTTON_BACK:"map",JOY_BUTTON_DPAD_UP:"heal",JOY_BUTTON_DPAD_DOWN:"lure",JOY_BUTTON_DPAD_LEFT:"inventory"}
const TOUCH={"attack":Vector2(146,154),"jump":Vector2(79,280),"roll":Vector2(272,100),"parry":Vector2(275,219),"use":Vector2(191,318),"sneak":Vector2(401,86),"sprint":Vector2(392,199),"lure":Vector2(79,405),"heal":Vector2(352,324)}
var g
var device="keys"
var focus=0
var hits=[]
var captures={}
var origin=Vector2.ZERO
var axis=Vector2.ZERO
var moving=-1
var looking=-1
var look_start=Vector2.ZERO
var dragged=""
var buttons={}
var mouse_look=false
var pad=0
var help_page=0
var return_screen="main"
var w=1280.0
var h=720.0
var gallery=false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=MOUSE_FILTER_IGNORE
	if DisplayServer.is_touchscreen_available() or (OS.has_feature("web") and JavaScriptBridge.eval("navigator.maxTouchPoints>0",true)):
		device="touch"
	get_window().focus_exited.connect(blur)

func blur():
	clear_pointers()
	if g.mode=="play": g.screen("pause")

func clear_pointers():
	captures.clear()
	moving=-1
	looking=-1
	axis=Vector2.ZERO
	mouse_look=false
	dragged=""

func reset():
	clear_pointers()
	focus=0
	hits=[]
	help_page=0
	gallery=false

func movement(dt:float) -> Vector2:
	if device=="touch": return deadzone(axis)
	if device=="pad":
		var cam=deadzone(Vector2(Input.get_joy_axis(pad,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad,JOY_AXIS_RIGHT_Y)))
		rotate_camera(cam*dt*630.0)
		return deadzone(Vector2(Input.get_joy_axis(pad,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y)))
	var direction=Vector2(int(key(KEY_D))-int(key(KEY_A)),int(key(KEY_S))-int(key(KEY_W)))
	var arrows=Vector2(int(key(KEY_RIGHT))-int(key(KEY_LEFT)),int(key(KEY_DOWN))-int(key(KEY_UP)))
	rotate_camera(arrows*dt*520.0)
	g.motion.sprint=key(KEY_SHIFT) and not g.motion.crouch
	return direction.limit_length(1)

func key(k): return Input.is_physical_key_pressed(k)

func deadzone(v:Vector2):
	var r=g.config.deadzone
	return v.normalized()*clampf((v.length()-r)/(1-r),0,1)

func rotate_camera(d:Vector2):
	g.yaw=wrapf(g.yaw-d.x*0.0045*g.config.sensitivity,-PI,PI)
	g.pitch=clampf(g.pitch+d.y*0.0035*g.config.sensitivity,-0.09,1.04)

func layout():
	buttons.clear()
	for id in TOUCH:
		var b:Vector2=TOUCH[id]
		if g.config.preset==1: b=Vector2(b.x*0.86,b.y*0.88)
		if g.config.preset==2: b=Vector2(b.x*1.14,b.y*1.15)
		var p=Vector2(w,h)-b
		if g.config.buttons.has(id): p=g.config.buttons[id]*Vector2(w,h)
		buttons[id]=p.clamp(Vector2(68,70),Vector2(w-68,h-68))

func at(p:Vector2):
	for i in hits.size():
		if hits[i][0].has_point(p): return i
	return -1

func pointer(id:int,p:Vector2,down:bool):
	if not down:
		if id==moving:
			axis=Vector2.ZERO
			moving=-1
		if id==looking: looking=-1
		if captures.has(id) and captures[id]==dragged: dragged=""
		captures.erase(id)
		return
	var i=at(p)
	if i>=0:
		focus=i
		select(hits[i][1])
		return
	if g.mode=="dialogue":
		g.advance()
		return
	if g.mode!="layout" and (g.mode!="play" or id<0): return
	var near=""
	var d=INF
	for name_id in buttons:
		var distance=buttons[name_id].distance_to(p)
		if distance<d and distance<radius(name_id)+11:
			near=name_id
			d=distance
	if near!="":
		captures[id]=near
		if g.mode=="layout": dragged=near
		else: g.command(context_action(near))
		return
	if g.mode!="play": return
	if p.x<w*0.46 and moving==-1:
		origin=p
		moving=id
	elif looking==-1:
		looking=id
		look_start=p

func drag(id:int,p:Vector2,_delta:Vector2):
	if g.mode=="layout" and dragged!="" and captures.get(id)==dragged:
		g.config.buttons[dragged]=p.clamp(Vector2(64,130),Vector2(w-64,h-64))/Vector2(w,h)
	elif id>=0 and id==moving: axis=((p-origin)/80.0).limit_length(1)
	elif id>=0 and id==looking:
		rotate_camera(p-look_start)
		look_start=p

func context_action(id:String):
	if id=="attack" and not g.watch.nearest(2.85,true).is_empty(): return "silent"
	return id

func radius(id): return (53 if id=="attack" else 42)*g.config.size

func enable_device(id):
	if device!=id:
		device=id
		clear_pointers()
		if g.motion: g.motion.sprint=false

func _input(e):
	if e is InputEventScreenTouch:
		enable_device("touch")
		pointer(e.index,e.position,e.pressed)
	elif e is InputEventScreenDrag:
		drag(e.index,e.position,e.relative)
	elif e is InputEventMouseButton:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		enable_device("keys")
		if e.button_index==MOUSE_BUTTON_RIGHT:
			mouse_look=e.pressed
		if g.mode=="play" and e.pressed and at(e.position)<0:
			if e.button_index==MOUSE_BUTTON_LEFT: g.command("attack")
			if e.button_index==MOUSE_BUTTON_MIDDLE: g.command("parry")
		elif e.button_index==MOUSE_BUTTON_LEFT: pointer(-2,e.position,e.pressed)
	elif e is InputEventMouseMotion:
		if g.mode=="play" and mouse_look: rotate_camera(e.relative)
		elif g.mode=="layout": drag(-2,e.position,e.relative)
		elif g.mode!="play":
			var hover=at(e.position)
			if hover>=0: focus=hover
	elif e is InputEventJoypadMotion and absf(e.axis_value)>0.26:
		pad=e.device
		enable_device("pad")
	elif e is InputEventJoypadButton and e.pressed:
		pad=e.device
		enable_device("pad")
		if g.mode=="play": g.command(PAD.get(e.button_index,""))
		else: navigate({JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ENTER,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_LEFT:KEY_LEFT}.get(e.button_index,0))
	elif e is InputEventKey and e.pressed and not e.echo:
		enable_device("keys")
		var k=e.physical_keycode if e.physical_keycode else e.keycode
		if k==KEY_F11: fullscreen()
		elif g.mode=="play":
			if k==KEY_TAB: gallery=not gallery
			else: g.command(KEYMAP.get(k,""))
		else: navigate(k)

func navigate(k):
	if k==KEY_ESCAPE:
		if g.mode=="dialogue": g.advance(true)
		else: back()
	elif g.mode=="dialogue" and k in [KEY_ENTER,KEY_E,KEY_SPACE]: g.advance()
	elif not hits.is_empty():
		if k in [KEY_DOWN,KEY_RIGHT,KEY_S]: focus=(focus+1)%hits.size()
		elif k in [KEY_UP,KEY_LEFT,KEY_W]: focus=posmod(focus-1,hits.size())
		elif k in [KEY_ENTER,KEY_E,KEY_SPACE]: select(hits[focus][1])

func fullscreen():
	if OS.has_feature("web"): JavaScriptBridge.eval("window.oathFullscreen?.()",true)
	elif DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func back():
	match g.mode:
		"settings","help","credits": g.screen(return_screen)
		"layout":
			g.write_file(g.prefs_path,g.config)
			g.screen("settings")
		"pause","shop","map","inventory","secret": g.screen("play")
		"confirm","ending": g.screen("main")
		"dead": respawn()

func respawn():
	g.start_game(true)
	g.data.hp=g.max_hp()
	g.watch.invincible=2.2

func select(id:String):
	g.sound.cue("click")
	var c=g.config
	match id:
		"new":
			if g.saved: g.screen("confirm")
			else: g.start_game()
		"begin": g.start_game()
		"continue": g.start_game(true)
		"resume": g.screen("play")
		"retry": respawn()
		"settings","help","credits":
			return_screen=g.mode
			g.screen(id)
		"inventory","layout","map","main": g.screen(id)
		"heal":
			g.screen("play")
			g.command("heal")
		"quit":
			g.checkpoint()
			g.screen("main")
		"back": back()
		"full": fullscreen()
		"mute": c.audio=0.0 if c.audio>0 else 0.7
		"quality": c.quality=(c.quality+1)%3
		"volume": c.audio=fmod(snappedf(c.audio+0.1,0.1),1.1)
		"size": c.size=0.8 if c.size>=1.29 else c.size+0.1
		"alpha": c.alpha=0.36 if c.alpha>=0.95 else minf(1,c.alpha+0.1)
		"sensitivity": c.sensitivity=0.5 if c.sensitivity>=1.99 else c.sensitivity+0.25
		"deadzone": c.deadzone=0.03 if c.deadzone>=0.3 else c.deadzone+0.05
		"preset":
			c.preset=(c.preset+1)%3
			c.buttons.clear()
		"reset": c.buttons.clear()
		"next": g.advance()
		"skip": g.advance(true)
		"page": help_page=(help_page+1)%3
		"choice0","choice1": g.choose(int(id.right(1)))
		_:
			if id.begins_with("buy"): g.buy(int(id.right(1)))
			elif g.mode=="play": g.command(id)
	if id in ["mute","quality","volume","size","alpha","sensitivity","deadzone","preset","reset"]:
		g.display()
		g.write_file(g.prefs_path,c)
