extends Node

func _ready() -> void:
	var names := ["PhantomCamera3D", "PhantomCamera2D", "StateChart", "DialogueManager", "DialogueLabel", "BTPlayer", "LimboHSM", "BehaviorTree", "Gut"]
	for n in names:
		var ok := ClassDB.class_exists(n)
		var inst_ok := false
		if ok:
			var obj = ClassDB.instantiate(n)
			inst_ok = obj != null
			if obj:
				obj.free()
		print("PLUGIN_CLASS ", n, " exists=", ok, " instantiate=", inst_ok)
	print("PLUGIN_SMOKE_DONE")
	get_tree().quit()
