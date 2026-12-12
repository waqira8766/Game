extends Node

func _ready() -> void:
	var bt := BTPlayer.new()
	add_child(bt)
	var hsm := LimboHSM.new()
	add_child(hsm)
	print("LIMBO_WEB_READY bt=", bt.get_class(), " hsm=", hsm.get_class())
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__limbo = {ready:true, bt:'" + bt.get_class() + "', hsm:'" + hsm.get_class() + "'};", true)
