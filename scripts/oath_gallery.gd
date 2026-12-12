extends SceneTree

var g

func _initialize():
	call_deferred("run")

func frame(id,dt=2):
	for i in dt: await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_jpg(ProjectSettings.globalize_path("res://../../validation/oath/"+id+".jpg"),0.94)
	print("FRAME ",id," ",g.mode,"  draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"  primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func stage(i,p,yaw,pitch):
	g.index=i
	g.relocate(p)
	g.setup_step()
	g.yaw=yaw
	g.pitch=pitch
	g.screen("play")
	g.ui.gallery=true
	g.region_time=0
	g.hero.rotation.y=yaw
	g.motion.facing=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	g.hero.act("idle")
	g.watch.tick(0.01)
	g.orbit(1.0)

func run():
	if not "--qa" in OS.get_cmdline_user_args(): quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start_game(false)
	g.set_physics_process(false)
	g.config.quality=2
	g.display()
	stage(0,g.START,0,0.2)
	await frame("city",4)
	stage(0,Vector3(0,8,26),0,0.16)
	g.interact()
	await frame("markos")
	stage(8,Vector3(48,12,-42),PI,0.23)
	g.command("jump")
	g.motion.parkour(0.65)
	await frame("leap")
	stage(10,Vector3(2,7,40),0.38,0.2)
	await frame("nightfall")
	stage(15,Vector3(1,-10,14),0.4,0.15)
	g.interact()
	g.advance(true)
	await frame("oath-choice")
	stage(16,Vector3(-48,9,3),-0.65,0.15)
	await frame("midnight")
	stage(21,Vector3(-12,0,50),0,0.1)
	var enemy=g.watch.mission[0]
	enemy.node.rotation.y=PI
	enemy.node.act("parry")
	g.hero.act("attack")
	g.hero.player.seek(.24,true)
	g.hero.player.pause()
	g.set_process(false)
	await frame("duel")
	g.set_process(true)
	stage(23,Vector3(0,-10,-20),0,0.12)
	g.interact()
	g.advance(true)
	g.choose(1)
	await frame("last-crossing")
	g.advance(true)
	await frame("epilogue")
	quit()
