extends Node3D

const DIR := "res://relics/"
var _materials := {}
var _cistern: Node3D
var _archive: Node3D

func _material(key: String) -> Material:
	if _materials.has(key):
		return _materials[key]
	if key == "water":
		var water := ShaderMaterial.new()
		water.shader = preload("res://relics/water.gdshader")
		_materials[key] = water
		return water
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.83
	if key in ["lit", "faded"]:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif key != "paint":
		mat.albedo_texture = load(DIR + key + ".jpg")
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_materials[key] = mat
	return mat

func _light(parent: Node3D, at: Vector3, radius: float, power: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color("ffac56")
	light.light_energy = power
	light.omni_range = radius
	light.omni_attenuation = 0.82
	parent.add_child(light)

func make(id: String, pos: Vector3) -> Node3D:
	var node := MeshInstance3D.new()
	node.name = id
	node.position = pos
	var mesh: ArrayMesh = load(DIR + id + ".res")
	node.mesh = mesh
	for i in mesh.get_surface_count():
		node.set_surface_override_material(i, _material(mesh.surface_get_name(i)))
	add_child(node)
	match id:
		"door":
			if pos.y > -5 and pos.x < 80:
				node.rotation.y = PI / 2
		"secret":
			_light(node, Vector3.UP, 2.4, 1.65)
			var spin := node.create_tween().set_loops()
			spin.tween_property(node, "rotation:y", TAU, 5.0).from(0.0)
	return node

func build() -> void:
	_cistern = make("cistern", Vector3(0, -10, 0))
	_archive = make("archive", Vector3(92, 0, 0))
	# Stagger the light pools down the aisle within Compatibility's eight-light budget.
	for j in 8:
		_light(_cistern, Vector3(2.94 if j % 2 else -2.94, 2.22, j * 6 - 21), 6.8, 2.1)
	for x in [-3.79, 3.79]:
		for z in [-3, 3]:
			_light(_archive, Vector3(x, 4, z), 8, 2.3)
	_cistern.hide()
	_archive.hide()
	_process(0.0)

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera and _cistern:
		var p := camera.global_position
		_cistern.visible = p.y < -0.5
		_archive.visible = p.x > 74
