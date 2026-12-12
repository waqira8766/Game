extends SceneTree

# Deterministic playthrough with normal commands and virtual-stick movement.
# No writing player position, health, enemy stats, inventory, saves or mission flags.
var g
var dt=1.0/60
var failures=0
var aim=Vector3.ZERO
var route=[]
var stalled=0
var last=Vector3.ZERO
var frames=0
var retries=0
var fallback=0
var skip_to=0

func _initialize():
	call_deferred("run")

func set_course():
	route.clear()
	fallback=0
	stalled=0
	if g.index==8:
		route.append(Vector3(48,12,-42))
	elif g.index==10:
		route.append(Vector3(36,0,20))
	elif g.index==11 and g.zone==0:
		route.append(Vector3(36,0,20))
	elif g.index==14:
		route.append(Vector3(-12,0,3))
	elif g.index==23:
		route.append(Vector3(-12,0,4))

func steer(to:Vector3):
	var p:Vector3=g.hero.position
	var diff=to-p
	diff.y=0
	var dir=diff.normalized()
	if diff.length()>5 and absf(diff.z)>1.5 and absf(diff.x)>1.5:
		dir=Vector3(signf(diff.x),0,0) if absf(diff.x)>absf(diff.z) else Vector3(0,0,signf(diff.z))
	if fallback>0:
		dir=aim
		fallback-=1
	g.yaw=atan2(-dir.x,-dir.z)
	g.ui.axis=Vector2.UP if diff.length()>0.4 else Vector2.ZERO
	if not g.motion.sprint: g.command("sprint")
	if g.motion.grounded and g.motion.motion=="":
		if g.motion.wall(dir)>0.3: g.command("jump")
		if frames%15==0:
			if p.distance_to(last)<0.14 and diff.length()>1:
				aim=dir.rotated(Vector3.UP,PI/2 if stalled%2 else -PI/2)
				fallback=20+stalled%4*5
				stalled+=1
			last=p

func play():
	if g.mode=="dialogue":
		g.advance()
		return
	if g.mode=="choice":
		g.choose(1)
		return
	if g.mode=="dead":
		retries+=1
		g.ui.respawn()
		set_course()
		return
	var p:Vector3=g.hero.position
	var q:Vector3=g.waypoint()
	var s=g.step()
	g.ui.axis=Vector2.ZERO
	if g.motion.motion!="":
		if g.motion.motion=="hang": g.command("jump")
		return
	if g.data.hp<4 and g.data.salves>0: g.command("heal")
	var enemy=g.watch.nearest(2.78)
	if g.zone==g.region(s.pos) and p.distance_to(s.pos)<2.35 and g.motion.grounded:
		if s.type in ["steal","talk","inspect","hide"] or (s.type=="rescue" and g.watch.defeated()):
			if g.watch.alert<1 or s.type in ["inspect","hide"]:
				g.command("use")
				return
	if g.zone!=g.region(s.pos) and p.distance_to(q)<2.5 and g.motion.grounded:
		g.command("use")
		route.clear()
		return
	if s.type=="leap" and g.motion.can_dive():
		g.command("jump")
		return
	if not enemy.is_empty() and (enemy.objective or enemy.state=="combat"):
		if enemy.wind>0 and enemy.wind<.24:
			if enemy.red:
				if not g.motion.rolling: g.command("roll")
			elif g.watch.shield<=0: g.command("parry")
		elif enemy.state!="combat" and not enemy.boss: g.command("silent")
		elif enemy.wind<=0 or g.watch.counter>0: g.command("attack")
		if p.distance_to(enemy.node.position)>2.0: steer(enemy.node.position)
		return
	if g.watch.alert>=1 and p.distance_to(q)<3:
		for a in g.watch.guards:
			if a.hp>0 and a.state=="combat" and a.zone==g.zone and absf(p.y-a.node.position.y)<1.9:
				steer(a.node.position)
				return
	if not route.is_empty() and p.distance_to(route.front())<1.6: route.pop_front()
	steer(q if route.is_empty() else route.front())

func run():
	if "--qa" not in OS.get_cmdline_user_args(): quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.process_mode=Node.PROCESS_MODE_DISABLED
	g.start_game(false)
	g.ui.device="touch"
	var cur=-1
	var elapsed=0
	while g.mode!="ending" and g.mode!="main":
		if g.index!=cur:
			cur=g.index
			print("%02d  %s  pos=%s   hp=%d  t=%.1f"%[cur+1,g.step().title,g.hero.position,g.data.hp,g.ticks])
			elapsed=0
			set_course()
		play()
		g._physics_process(dt)
		if frames%15==0: g._process(dt*15)
		frames+=1
		elapsed+=1
		if elapsed>3600 or retries>6:
			print("FAIL mode=",g.mode," position=",g.hero.position," target=",g.waypoint()," motion=",g.motion.motion," alert=",g.watch.alert," retries=",retries)
			quit(1)
			return
		if frames%900==0: await process_frame
	print("END ",g.result.title," elapsed simulated gameplay=",g.ticks," deaths=",retries)
	quit(0 if g.mode=="ending" else 1)
