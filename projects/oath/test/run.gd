extends SceneTree

# Use GUT's API: its CLI treats the game's --qa argument as an unknown flag.
func _initialize():
	start.call_deferred()

func start():
	if "--qa" not in OS.get_cmdline_user_args():
		quit(1)
		return
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	if scene.ui == null:
		quit(1)
		return
	for i in 60: await process_frame
	scene.queue_free()
	for i in 12: await process_frame
	print("OATH_SMOKE_DONE")
	var loader = load("res://addons/gut/gut_loader.gd")
	var gut = load("res://addons/gut/gut.gd").new()
	root.add_child(gut)
	gut.log_level = 1
	gut.add_script("res://test/test_logic.gd")
	gut.run_tests.call_deferred()
	await gut.end_run
	var passed = gut.get_test_count() > 0 and gut.get_fail_count() == 0 and gut.get_pending_count() == 0
	gut.queue_free()
	for i in 12: await process_frame
	quit(0 if passed else 1)
