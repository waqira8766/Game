extends RefCounted

# City solids are analytic columns, shared by traversal, camera and the watch.
const TOWER = Vector3(48,12,-48)
const LANDING = Vector3(48,0,-36)
var g
var vel := Vector3.ZERO
var facing := Vector3.FORWARD
var move := Vector3.ZERO
var sprint := false
var crouch := false
var hidden := false
var grounded := true
var grace := 0.0
var buffer := 0.0
var step_clock := 0.0
var motion := ""
var start := Vector3.ZERO
var dest := Vector3.ZERO
var duration := 0.0
var elapsed := 0.0
var rolling := 0.0
var recovery := 0.0
var landed_leap := false

func _init(game):
	g = game

func height(p:Vector3) -> float:
	if g.zone==1: return -10.0
	if g.zone==2: return 0.0
	return g.city.height_at(p.x,p.z)

func bounds(p:Vector3, pad:float=0.45) -> Vector3:
	var limits = [Rect2(-62,-62,124,124), Rect2(-16,-25,32,50), Rect2(84,-8,16,16)][g.zone].grow(-pad)
	return Vector3(clampf(p.x,limits.position.x,limits.end.x),p.y,clampf(p.z,limits.position.y,limits.end.y))

func solid(p:Vector3) -> bool:
	if height(p)>p.y+0.12: return true
	if obstructed(p): return true
	if g.zone==0 and p.y<1.05:
		for v in g.crates:
			if absf(p.x-v.x)<1.07 and absf(p.z-v.z)<1.07: return true
	return false

func obstructed(p:Vector3,cam=false) -> bool:
	if g.zone==1:
		var dx=absf(fposmod(p.x,8)-4)
		var dz=absf(fposmod(p.z,6)-3)
		if dx*dx+dz*dz<0.82: return true
		if absf(p.x)<1.68 and p.z>23.75: return true
	elif g.zone==2:
		if absf(p.x-92)>7.1 or p.z>6.76 and absf(p.x-92)<1.68: return true
	elif p.y<3.8:
		for i in 2:
			var door:Vector3=g.DOORS[i]+Vector3.RIGHT*2.53
			if absf(door.x-p.x)<0.7 and absf(door.z-p.z)<1.65: return true
		if cam:
			for s in g.SHOPS:
				if absf(s.x-p.x)<1.9 and absf(s.z-p.z)<1.25: return true
	return false

func can_dive() -> bool:
	return grounded and g.hero.position.distance_to(TOWER+Vector3.BACK*6)<5.0

func jump():
	if hidden: hidden=false
	crouch=false
	if motion=="hang":
		begin("climb",dest,0.6)
	elif motion=="":
		if can_dive():
			begin("dive",LANDING,1.52)
			g.sound.cue("leap")
		else:
			buffer=0.24

func dodge():
	if motion=="hang":
		motion=""
		vel=-facing*2
		return
	if motion!="" or recovery>0 or not grounded: return
	hidden=false
	rolling=0.43
	recovery=0.77
	if move.length()>0.1: facing=move.normalized()
	vel=facing*8.4
	g.sound.cue("roll")

func begin(kind:String,to:Vector3,secs:float):
	motion=kind
	start=g.hero.position
	dest=to
	elapsed=0.0
	duration=secs
	grounded=false
	vel=Vector3.ZERO
	buffer=0.0
	grace=0.0
	facing=Vector3(to.x-start.x,0,to.z-start.z).normalized()

func parkour(dt:float):
	elapsed+=dt
	var t=clampf(elapsed/duration,0,1)
	var p=start.lerp(dest,t)
	if motion=="hang":
		if elapsed>0.38 and (move.dot(facing)>0.25 or elapsed>1.3):
			begin("climb",dest,0.54)
		return
	if motion=="climb":
		p=start.lerp(dest,pow(t,4))
		p.y=lerpf(start.y,dest.y,1-pow(1-t,1.7))
	elif motion=="vault":
		p.y+=sin(t*PI)*1.46
	elif motion=="dive":
		p.y=lerpf(start.y,dest.y,t*t*t)+sin(PI*t)*1.92
	g.hero.position=p
	if t>=1:
		if motion=="dive":
			landed_leap=true
			hidden=true
			g.sound.cue("land")
		motion=""
		grounded=true

func wall(dir:Vector3) -> float:
	var p=g.hero.position+dir*1.12
	return height(p)-g.hero.position.y

func tick(dt:float,stick:Vector2):
	move=Vector3(stick.x,0,stick.y).rotated(Vector3.UP,g.yaw)
	recovery=maxf(0,recovery-dt)
	rolling=maxf(0,rolling-dt)
	if motion!="":
		parkour(dt)
		return
	if hidden and move.length()>0.2: hidden=false
	var p:Vector3=g.hero.position
	var dir=move.normalized() if move.length()>0.1 else facing
	var ahead=p+dir*1.12
	if buffer>0 and rolling<=0:
		var rise=height(ahead)-p.y
		if rise>0.3 and (grounded or rise<2.8):
			begin("climb",Vector3(ahead.x,height(ahead),ahead.z),0.42+rise*0.16)
			return
		if grounded and solid(ahead) and not obstructed(ahead):
			var end=bounds(p+dir*3.25)
			if not solid(end):
				begin("vault",end,0.49)
				return
		if grounded or grace>0:
			vel.y=9.6
			grounded=false
			grace=0
			buffer=0
			g.sound.cue("roll")
	grace=maxf(0,grace-dt)
	buffer=maxf(0,buffer-dt)
	var speed=2.2+g.data.boots if crouch else (8.65 if sprint else 4.65)
	if g.watch.lock>0: speed*=0.29
	if rolling<=0:
		var accel=(36.0 if grounded else 16.0)*dt
		vel.x=move_toward(vel.x,move.x*speed,accel)
		vel.z=move_toward(vel.z,move.z*speed,accel)
		if move.length()>0.1 and g.watch.lock<=0: facing=dir
	vel.y-=21.5*dt
	var next=bounds(p+Vector3(vel.x,0,vel.z)*dt)
	if solid(next):
		var top=height(ahead)
		if not grounded and top>p.y and top-p.y<=2.25 and move.length()>0.1:
			begin("hang",Vector3(ahead.x,top,ahead.z),1.0)
			return
		if sprint and grounded and top<=p.y and move.length()>0.1 and not obstructed(next) and not solid(bounds(p+dir*3.25)):
			begin("vault",bounds(p+dir*3.25),0.5)
			return
		next.x=p.x
		if solid(next):
			next.x=bounds(p+Vector3(vel.x,0,0)*dt).x
			next.z=p.z
			if solid(next): next=p
	next.y+=vel.y*dt
	var floor_y=height(next)
	if next.y<=floor_y:
		if not grounded and vel.y < -6:
			g.sound.cue("land")
			if vel.y < -13:
				rolling=0.4
				vel=facing*3
		grounded=true
		grace=0.14
		next.y=floor_y
		vel.y=0
		step_clock-=dt
		if step_clock<=0 and move.length()>0.2:
			g.sound.cue("step")
			step_clock=0.25 if sprint else (0.53 if crouch else 0.36)
	else: grounded=false
	g.hero.position=next

func animate(dt:float):
	var action="idle"
	if motion!="": action=motion
	elif rolling>0: action="roll"
	elif not grounded: action="jump" if vel.y>0 else "fall"
	elif g.watch.lock>0: action=g.watch.pose
	elif crouch: action="sneak" if move.length()>0.1 else "crouch"
	elif move.length()>0.1: action="run" if sprint else "walk"
	if g.mode=="dead": action="dead"
	if g.mode=="dialogue": action="talk" if g.line()[0]=="Leon" else "idle"
	if facing.length_squared()>0.01:
		g.hero.rotation.y=lerp_angle(g.hero.rotation.y,atan2(-facing.x,-facing.z),1-exp(-20*dt))
	g.hero.visible=not hidden
	g.hero.act(action)
