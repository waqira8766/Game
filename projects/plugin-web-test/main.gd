extends Node

func _ready() -> void:
	var results := {}
	var pc := PhantomCamera3D.new()
	add_child(pc)
	results["phantom"] = pc.get_class()
	var sc := StateChart.new()
	var st := AtomicState.new()
	st.name = "Idle"
	sc.add_child(st)
	add_child(sc)
	results["statechart"] = sc.get_class() + "/" + st.get_class()
	var dl := DialogueLabel.new()
	add_child(dl)
	results["dialogue"] = dl.get_class()
	var dr := DialogueResource.new()
	results["dialogue_resource"] = dr.get_class()
	print("PLUGIN_WEB_READY ", results)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__plugins = " + JSON.stringify(results) + ";", true)
