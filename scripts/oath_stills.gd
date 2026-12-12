extends SceneTree

var game

func _initialize():
	call_deferred("run")

func capture(id:String,frames=4):
	for i in frames: await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	frame.save_jpg(ProjectSettings.globalize_path("res://../../validation/oath/"+id+".jpg"),0.92)
	print("CAPTURE ",id," draw=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," fps=",Engine.get_frames_per_second())

func run():
	if "--qa" not in OS.get_cmdline_user_args(): quit(1);return
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.saved=false
	await capture("title")
	game.start_game(false)
	await capture("prologue")
	game.advance(true)
	game.region_time=0
	await capture("rooftop",8)
	game.ui.gallery=true
	await capture("skyline")
	game.screen("map")
	await capture("map")
	game.screen("play")
	game.relocate(Vector3(-12,0,9))
	game.region_time=0
	await capture("lane")
	game.relocate(Vector3(0,-10,16))
	game.region_time=0
	game.ui.gallery=true
	await capture("cistern")
	game.relocate(Vector3(92,0,3))
	game.region_time=0
	await capture("archive")
	game.relocate(Vector3(12,0,-5))
	game.index=9
	game.setup_step()
	game.region_time=0
	game.ui.gallery=false
	game.watch.signal_watch(game.watch.mission[0])
	await capture("captain",7)
	for id in ["inventory","shop","pause","help","credits","settings","layout","secret","dead","ending","confirm"]:
		game.read_secret=0
		game.result=game.story.ending({},0)
		game.screen(id)
		await capture(id,2)
	quit()
