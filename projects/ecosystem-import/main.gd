extends Node3D

func _ready() -> void:
	await get_tree().process_frame
	var total_meshes := 0
	var total_anims := 0
	var total_skins := 0
	for path in ["res://assets/sculta/crate.glb", "res://assets/hullyeah/crate_conditioned.glb",
			"res://assets/bonedry/walk.godot.glb", "res://assets/rootcause/terrain.glb",
			"res://assets/polyhaven/treasure_chest/treasure_chest_1k.gltf",
			"res://assets/kenney/windmill.glb"]:
		var packed = load(path)
		if packed == null:
			print("IMPORT_FAIL ", path)
			continue
		var node = packed.instantiate()
		add_child(node)
		var meshes = node.find_children("*", "MeshInstance3D", true, false).size()
		var anims = node.find_children("*", "AnimationPlayer", true, false)
		var anim_count = 0
		for a in anims:
			anim_count += a.get_animation_list().size()
		total_meshes += meshes
		total_anims += anim_count
		print("IMPORT_OK ", path.get_file(), " meshes=", meshes, " animations=", anim_count)
		for m in node.find_children("*", "MeshInstance3D", true, false):
			if m.skeleton:
				total_skins += 1
		node.queue_free()
	var tex = load("res://assets/render/crate_jolteon.png")
	print("TEXTURE_IMPORT ", tex != null, " ", tex.get_size() if tex else "none")
	print("IMPORT_TOTAL meshes=", total_meshes, " anim_clips=", total_anims, " skinned_meshes=", total_skins)
	print("ECOSYSTEM_IMPORT_DONE")
	get_tree().quit()
