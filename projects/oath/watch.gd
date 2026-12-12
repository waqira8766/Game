extends RefCounted

var g
var guards:Array=[]
var crowd:Array=[]
var pose := ""
var lock := 0.0
var shield := 0.0
var counter := 0.0
var invincible := 0.0
var cooldown := 0.0
var alert := 0.0
var noise := 0.0
var lure := Vector3.ZERO
var blend := false
var shared_turn := 0.0
var chatter := 0.0
var attack_index := 0
var slash := 0.0
var slash_target:Dictionary={}
var impact_point := Vector3.ZERO
var sparks := 0.0
var mission:Array=[]
var sayings=[
	"“Bread was two coins yesterday.”   “Yesterday there was flour.”",
	"“The bells stopped.”   “No. Listen. One is still going.”",
	"“My son sleeps in his shoes now.”   “So do I.”",
	"“The north quay is closed. Take the potters’ road.”",
	"“I can carry the child. You carry the loom.”"
]

func _init(game):
	g=game

func clear_all():
	for a in guards+crowd: a.node.queue_free()

func seed_city():
	for i in range(12):
		var x=[-48,-24,0,24,48,0][i%6]
		var z=[-36,12,-12,36,-12,60][i%6]
		var p=Vector3(x,0,z)
		if i>=6: p=Vector3(z,0,-x)
		var d=Vector3.RIGHT if i<6 else Vector3.FORWARD
		spawn(p,d*7,false,false)
		for k in range(2):
			var q=p+d*6.0+d.cross(Vector3.UP)*(1.55 if k==0 else 0.34)
			var a=g.actor("civilian",q,i*2+k)
			crowd.append({"node":a,"home":q,"path":d*6,"wait":float(i%4),"reverse":false,"fear":0.0,"chat":i%5})

func spawn(p:Vector3,path:Vector3,boss:bool,objective:bool) -> Dictionary:
	var node=g.actor("boss" if boss else "guard",p,g.index if boss else guards.size())
	var hp=8 if boss else 3
	var a={"node":node,"home":p,"path":path,"reverse":false,"hp":hp,"max":hp,
		"boss":boss,"objective":objective,"zone":g.region(p),"state":"patrol",
		"meter":0.0,"seen":p,"time":0.0,"wait":0.0,"think":0.0,"visible":false,
		"stun":0.0,"wind":0.0,"swing":0.0,"rest":0.4,"red":false,"round":0,
		"variant":g.index%2,"dead":0.0}
	guards.append(a)
	if objective: mission.append(a)
	return a

func objective():
	for a in mission:
		guards.erase(a)
		a.node.queue_free()
	mission.clear()
	slash_target={}
	var s=g.step()
	var p:Vector3=s.pos
	var side=Vector3.RIGHT
	if absf(p.x/24-round(p.x/24))>0.4: side=Vector3.BACK
	match s.type:
		"boss":
			var boss=spawn(p,Vector3.ZERO,true,true)
			boss.variant=1 if g.index>g.story.steps.size()*0.65 else 0
		"fight","rescue":
			spawn(p+side,Vector3.ZERO,false,true)
			spawn(p-side*1.6,Vector3.ZERO,false,true)
		"sneak","steal":
			spawn(p+side*2,side*3,false,true)
			spawn(p-side*3,side*-2,false,true)

func defeated() -> bool:
	for a in mission:
		if a.hp>0: return false
	return not mission.is_empty()

func clear_path(a:Vector3,b:Vector3) -> bool:
	if g.zone!=0: return true
	var n=ceili(a.distance_to(b)/0.7)
	for i in range(1,n):
		var p=a.lerp(b,float(i)/n)
		if g.motion.height(p)>p.y+1.15: return false
	return true

func nearest(radius:float,quiet=false) -> Dictionary:
	var best={}
	var p:Vector3=g.hero.position
	for a in guards:
		if a.hp<=0 or a.zone!=g.zone: continue
		var q:Vector3=a.node.position
		var d=p.distance_to(q)
		if d>radius or absf(q.y-p.y)>1.8 or not clear_path(p,q): continue
		if quiet and (a.boss or a.meter>=0.95 or a.state=="combat"): continue
		best=a
		radius=d
	return best

func distract():
	if noise>0: return
	noise=2.2
	var p:Vector3=g.hero.position
	lure=p
	for i in range(12):
		var t:Vector3=g.motion.bounds(lure+Vector3.FORWARD.rotated(Vector3.UP,g.yaw))
		if absf(g.motion.height(t)-p.y)>0.5: break
		lure=t
	for a in guards:
		if a.zone==g.zone and a.state!="combat" and a.node.position.distance_to(lure)<14 and clear_path(a.node.position,lure):
			a.state="investigate"
			a.time=5.0
			a.seen=lure
	g.sound.cue("coin")
	g.toast("Pebble cast  ·  Watch the patrols",1.4)

func parry():
	if shield>0 or pose=="parry" and lock>0 or g.motion.rolling>0: return
	g.motion.hidden=false
	shield=0.46
	lock=0.63
	pose="parry"
	slash_target={}

func attack(quiet=false):
	if cooldown>0 or g.motion.motion!="" or g.motion.rolling>0: return
	var a=nearest(2.85,quiet)
	if quiet and a.is_empty(): return
	g.motion.hidden=false
	g.motion.crouch=false
	attack_index+=1
	pose="attack"
	if absf(g.stick.x)>0.28: pose="left" if g.stick.x<0 else "right"
	elif attack_index%3!=0: pose="left" if attack_index%3==1 else "right"
	cooldown=0.48
	lock=0.42
	shield=0
	g.sound.cue("swing")
	if a.is_empty(): return
	var dir:Vector3=a.node.position-g.hero.position
	dir.y=0
	g.motion.facing=dir.normalized()
	if quiet or a.hp<=1 or counter>0:
		pose="finisher"
		lock=0.66
		cooldown=0.66
		invincible=0.6
	slash=0.115
	slash_target=a
	a.silent=quiet

func resolve():
	var a=slash_target
	slash_target={}
	if a.hp<=0 or a.node.position.distance_to(g.hero.position)>3.36: return
	impact_point=a.node.position+Vector3.UP*1.3
	sparks=0.25
	var damage=1+int(g.data.edge)
	if counter>0: damage+=2
	elif a.boss and a.stun<=0 and (a.wind>0 or (a.variant==0 and a.hp<=5)):
		g.sound.cue("parry")
		g.toast("Guarded  ·  Parry gold, roll past red",1.3)
		return
	counter=0
	a.hp=maxi(0,a.hp-(a.hp if a.silent else damage))
	a.stun=0.27 if not a.boss else 0.08
	a.wind=0
	g.sound.cue("hit")
	g.shake=0.105
	if a.hp<=0:
		a.node.act("dead")
		g.data.coins+=2
		if a.silent: g.toast("Silent strike     +2",1.4)
	if not a.silent: signal_watch(a)

func signal_watch(source:Dictionary):
	if alert<0.98: g.sound.cue("alert")
	for a in guards:
		if a.zone!=g.zone or a.hp<=0: continue
		if a.node.position.distance_to(source.node.position)<11 and absf(a.node.position.y-source.node.position.y)<2:
			a.state="combat"
			a.meter=1.0
			a.seen=g.hero.position
			a.time=4.2

func hit(a):
	if g.motion.rolling>0 or invincible>0 or g.motion.hidden: return
	if shield>0 and not a.red:
		g.sound.cue("parry")
		counter=1.22
		lock=0
		cooldown=0
		a.stun=1.32
		sparks=0.26
		impact_point=g.hero.position+Vector3.UP*1.3
		g.toast("Guard broken  ·  Strike now",1.2)
		return
	g.data.hp=maxi(0,g.data.hp-(3 if a.red else (2 if a.boss else 1)))
	invincible=0.85
	pose="hit"
	lock=0.26
	g.shake=0.22
	g.sound.cue("hit")
	if g.data.hp==0:
		g.sound.cue("death")
		g.screen("dead")

func turn(node,dir:Vector3,dt:float):
	if dir.length_squared()>0.01:
		node.rotation.y=lerp_angle(node.rotation.y,atan2(-dir.x,-dir.z),1-exp(-10*dt))

func walk(a,goal:Vector3,speed:float,dt:float) -> bool:
	var p:Vector3=a.node.position
	var dir=goal-p
	dir.y=0
	if dir.length()<0.45: return false
	turn(a.node,dir,dt)
	var q:Vector3=g.motion.bounds(p+dir.normalized()*dt*speed)
	if absf(g.motion.height(q)-p.y)>0.2: return false
	a.node.position=q
	return true

func citizens(dt:float):
	blend=false
	chatter-=dt
	for a in crowd:
		var n=a.node
		var dist=n.position.distance_to(g.hero.position)
		n.visible=g.zone==0 and dist<36
		n.process_mode=Node.PROCESS_MODE_INHERIT if n.visible else Node.PROCESS_MODE_DISABLED
		if not n.visible: continue
		var action="idle"
		a.wait-=dt
		a.fear-=dt
		if dist<10 and (alert>=1 or cooldown>0): a.fear=3.0
		if a.fear>0:
			var dir:Vector3=n.position-g.hero.position
			if dir.dot(a.path)<0: dir=-a.path
			else: dir=a.path
			if walk(a,n.position+dir,3.8,dt): action="run"
			a.wait=0
		else:
			if dist<2.8 and not g.motion.sprint:
				blend=true
				if chatter<=0:
					g.toast(sayings[a.chat],3.7)
					chatter=16
			if a.wait<=0:
				if walk(a,a.home+a.path*(-1 if a.reverse else 1),1.12,dt): action="walk"
				else:
					a.reverse=not a.reverse
					a.wait=3.5
			else: action="talk"
		n.act(action)

func think(a,dt:float,d:float):
	var p:Vector3=a.node.position
	var q:Vector3=g.hero.position
	var dir=(q-p).normalized()
	var same=absf(q.y-p.y)<2.35
	var sight=not g.motion.hidden and same and clear_path(p,q)
	var seen=sight and (d<1.6 or a.boss and d<6 or a.state=="combat" or dir.dot(-a.node.basis.z)>0.47)
	seen=seen and d<(7.4 if g.motion.crouch else 12.5) and (not blend or a.boss or a.state=="combat")
	if seen:
		a.seen=q
		a.meter=minf(1,a.meter+dt*(0.62 if g.motion.crouch else 1.15)*(1.9 if d<4 else 1.0))
		if a.state=="combat": a.time=4
		elif a.meter>=1: signal_watch(a)
		elif a.meter>0.24:
			a.state="investigate"
			a.time=3
	elif a.state!="combat":
		a.meter=maxf(0,a.meter-dt*0.52)
		if sight and d<6 and g.motion.sprint and g.motion.move.length()>0.2:
			a.seen=q
			a.state="investigate"
			a.time=2.5
	a.visible=seen

func tick(dt:float):
	lock-=dt
	shield-=dt
	counter-=dt
	cooldown-=dt
	invincible-=dt
	shared_turn-=dt
	sparks-=dt
	noise-=dt
	slash-=dt
	if not slash_target.is_empty() and slash<=0: resolve()
	citizens(dt)
	alert=0
	for a in guards:
		var n=a.node
		var d=n.position.distance_to(g.hero.position)
		n.visible=a.zone==g.zone and d<42 and a.dead<7
		n.process_mode=Node.PROCESS_MODE_INHERIT if n.visible else Node.PROCESS_MODE_DISABLED
		if not n.visible:
			if a.state!="patrol":
				a.time-=dt
				a.wind=0
				a.visible=false
				if a.time<=0:
					a.state="patrol"
					a.meter=0
					a.think=0
			continue
		if a.hp<=0:
			a.dead+=dt
			n.act("dead")
			continue
		a.time-=dt
		a.rest-=dt
		a.stun-=dt
		a.swing-=dt
		a.think-=dt
		if a.think<=0:
			think(a,dt-a.think if dt>0.12 else 0.12,d)
			a.think=0.12 if d<15 else 0.45
		alert=maxf(alert,a.meter)
		var action="idle"
		if a.stun>0:
			action="hit"
		elif a.wind>0:
			a.wind-=dt
			action="parry"
			if a.wind<=0:
				a.swing=0.42
				a.rest=0.95 if a.boss else 1.55
				if d<2.72 and a.visible: hit(a)
				else:
					g.sound.cue("swing")
					if a.red: a.stun=1.35
		elif a.swing>0: action="attack"
		elif a.state=="combat":
			if a.time<=0:
				a.state="search"
				a.time=4.0
				a.meter=0.72
			elif d<2.12 and a.visible:
				turn(n,g.hero.position-n.position,dt)
				if a.rest<=0 and shared_turn<=0:
					a.round+=1
					a.red=a.boss and a.round%(2 if a.variant==1 else 3)==0
					a.wind=0.98 if a.red else (0.63 if a.boss else 0.83)
					shared_turn=a.wind+0.55
			elif walk(a,a.seen,3.6,dt): action="run"
		elif a.state in ["search","investigate"]:
			if walk(a,a.seen,1.9,dt): action="walk"
			else: n.rotation.y+=dt*1.35
			if a.time<=0: a.state="patrol"
		elif a.path!=Vector3.ZERO:
			if walk(a,a.home+a.path*(-1 if a.reverse else 1),1.35,dt): action="walk"
			else: a.reverse=not a.reverse
		elif walk(a,a.home,1.3,dt): action="walk"
		n.act(action)
