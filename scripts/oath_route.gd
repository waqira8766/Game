extends SceneTree

# Drive the finished game through the real input path at a fixed time step.
var game
var failures=0

func _initialize():
	call_deferred("test_route")

func verify(ok,label):
	if not ok: failures+=1
	print("PASS " if ok else "FAIL ",label," ",game.mode," ",game.hero.position if game.hero else "")

func press(k,down=true):
	var event=InputEventKey.new()
	event.physical_keycode=k
	event.keycode=k
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func pad_button(k):
	var event=InputEventJoypadButton.new()
	event.button_index=k
	event.pressed=true
	game.ui._input(event)

func frames(n):
	for i in n: await physics_frame

func test_route():
	if "--qa" not in OS.get_cmdline_user_args(): quit(1);return
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.saved=false
	game.start_game(false)
	pad_button(JOY_BUTTON_A)
	verify(game.ui.device=="pad" and game.cursor==1,"Controller advance")
	pad_button(JOY_BUTTON_B)
	verify(game.mode=="play","Skip prologue")
	press(KEY_SHIFT)
	press(KEY_W)
	await frames(16)
	press(KEY_SPACE)
	await frames(60)
	verify(game.motion.motion in ["hang","climb"] or game.hero.position.y>=8,"Jump and catch the north ledge")
	await frames(94)
	verify(game.hero.position.y>=8 and game.motion.grounded,"Pull up over the first lane")
	press(KEY_W,false)
	press(KEY_SHIFT,false)
	await frames(5)
	press(KEY_E)
	verify(game.mode=="dialogue" and game.ui.device=="keys","Meet Markos with keyboard")
	press(KEY_ESCAPE)
	verify(game.index==1,"Advance mission and save")
	press(KEY_A)
	press(KEY_SHIFT)
	await frames(60)
	press(KEY_SPACE)
	await frames(72)
	verify(absf(game.hero.position.y-5)<0.2,"Cross the western gap")
	await frames(51)
	press(KEY_A,false)
	press(KEY_SHIFT,false)
	await frames(10)
	press(KEY_E)
	verify(game.mode=="dialogue","Examine first house")
	press(KEY_ESCAPE)
	verify(game.index==2,"Red Wool unlocked")
	pad_button(JOY_BUTTON_START)
	verify(game.mode=="pause","Switch back to controller")
	game.start_game(true)
	verify(game.index==2 and game.data.coins==15,"Persist both objective rewards")
	print("ROUTE failures=",failures)
	quit(1 if failures>0 else 0)
