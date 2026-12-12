extends Node3D

# Astra CPU-only HTML5 smoke scene.
# Imports: Sculta crate, BoneDry animated hero, Quaternius modular wall, Kenney town props.

var player: Node3D
var camera: Camera3D
var crate: Node3D
var anim_player: AnimationPlayer
var hud: Label
var sfx: AudioStreamPlayer
var ambience: AudioStreamPlayer
var interaction_count := 0
var spin_time := 0.0
var elapsed := 0.0
var bridge_timer := 0.0
var current_anim := "none"
var npc_anim := "none"
var move_dir := Vector3.ZERO
var speed := 2.4

func _ready() -> void:
	_setup_input()
	_setup_environment()
	_setup_terrain()
	_spawn_assets()
	_setup_ui()
	_setup_audio()
	_send_bridge(true)
	print("ASTRA_SMOKE_READY godot=", Engine.get_version_info().string, " renderer=", RenderingServer.get_video_adapter_name())

func _setup_input() -> void:
	# Arrow keys are built-in ui_* actions; add WASD as aliases at runtime.
	var bindings := {
		"ui_left": [KEY_A],
		"ui_right": [KEY_D],
		"ui_up": [KEY_W],
		"ui_down": [KEY_S],
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in bindings[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)

func _setup_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.36, 0.62)
	sky_mat.sky_horizon_color = Color(0.78, 0.74, 0.62)
	sky_mat.ground_bottom_color = Color(0.12, 0.14, 0.12)
	sky_mat.ground_horizon_color = Color(0.55, 0.52, 0.42)
	sky_mat.sun_angle_max = 18.0
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.15
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.ssao_enabled = false
	env.glow_enabled = false

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52.0, -34.0, 0.0)
	sun.light_color = Color(1.0, 0.93, 0.80)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(-18.0, 145.0, 0.0)
	fill.light_color = Color(0.55, 0.70, 1.0)
	fill.light_energy = 0.35
	add_child(fill)

	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 55.0
	camera.position = Vector3(0.0, 3.2, 7.0)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0, 1.0, 0))

func _setup_terrain() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var plane := PlaneMesh.new()
	plane.size = Vector2(48, 48)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.20, 0.32, 0.16)
	mat.roughness = 1.0
	ground.material_override = mat
	add_child(ground)

	# A stone path down the middle, built procedurally (no external dependency).
	var path := MeshInstance3D.new()
	var path_plane := PlaneMesh.new()
	path_plane.size = Vector2(4.2, 30)
	path.mesh = path_plane
	var path_mat := StandardMaterial3D.new()
	path_mat.albedo_color = Color(0.34, 0.31, 0.27)
	path_mat.roughness = 1.0
	path.material_override = path_mat
	path.position = Vector3(0, 0.012, -4)
	add_child(path)

func _load_model(path: String) -> Node3D:
	var packed: Resource = load(path)
	if packed == null:
		push_error("MODEL_LOAD_FAIL " + path)
		return null
	var node: Node = (packed as PackedScene).instantiate()
	if node is Node3D:
		return node as Node3D
	node.queue_free()
	push_error("MODEL_NOT_NODE3D " + path)
	return null

func _place(path: String, pos: Vector3, rot_y: float, scale_f: float = 1.0) -> Node3D:
	var node := _load_model(path)
	if node == null:
		return null
	node.position = pos
	node.rotation.y = deg_to_rad(rot_y)
	node.scale = Vector3.ONE * scale_f
	add_child(node)
	return node

func _spawn_assets() -> void:
	# Quaternius modular medieval wall (glTF with external PBR textures).
	var wall := _place("res://assets/quaternius/wall/Wall_Plaster_Door_Flat.gltf", Vector3(-4.4, 0.0, -5.4), 8.0, 1.55)
	if wall:
		wall.name = "QuaterniusWall"
	# A second copy forming an L.
	_place("res://assets/quaternius/wall/Wall_Plaster_Door_Flat.gltf", Vector3(-6.9, 0.0, -2.9), 98.0, 1.55)

	# Kenney CC0 town props.
	_place("res://assets/kenney/town/windmill.glb", Vector3(8.0, 0.0, -8.0), -25.0, 2.1)
	_place("res://assets/kenney/town/stall.glb", Vector3(-7.0, 0.0, 3.2), 35.0, 1.0)
	_place("res://assets/kenney/town/fountain-round.glb", Vector3(6.6, 0.0, 2.6), 0.0, 0.35)
	_place("res://assets/kenney/town/tree.glb", Vector3(-9.2, 0.0, -8.2), 10.0, 2.0)
	_place("res://assets/kenney/town/lantern.glb", Vector3(2.3, 0.0, 0.9), 0.0, 0.65)
	_place("res://assets/kenney/town/cart.glb", Vector3(7.2, 0.0, 0.2), 200.0, 0.9)

	# Quaternius Universal Animation Library character (skinned, 43 clips).
	var npc := _place("res://assets/characters/ual1_standard.glb", Vector3(2.7, 0.0, -1.8), 195.0, 1.0)
	if npc:
		npc.name = "QuaterniusNPC"
		for child in npc.find_children("*", "AnimationPlayer", true, false):
			var npc_player := child as AnimationPlayer
			var npc_clips := npc_player.get_animation_list()
			print("NPC_ANIMATIONS ", npc_clips)
			if npc_clips.has("Idle"):
				npc_player.play("Idle")
				npc_anim = "Idle"
			elif npc_clips.size() > 0:
				npc_player.play(npc_clips[0])
				npc_anim = str(npc_clips[0])
			break

	# Sculta-modeled crate (3 material parts).
	crate = _place("res://assets/sculta/crate.glb", Vector3(0.0, 0.0, -2.3), 0.0, 1.0)
	if crate:
		crate.name = "ScultaCrate"

	# BoneDry skinned hero with walk clip.
	player = _load_model("res://assets/characters/hero_walk.glb")
	if player:
		player.name = "Hero"
		player.position = Vector3.ZERO
		add_child(player)
		for child in player.find_children("*", "AnimationPlayer", true, false):
			anim_player = child
			break
		if anim_player:
			var clips := anim_player.get_animation_list()
			print("HERO_ANIMATIONS ", clips)
			if clips.size() > 0:
				current_anim = str(clips[0])
				anim_player.play(current_anim)
				anim_player.speed_scale = 1.0
		else:
			push_error("HERO_ANIMATION_PLAYER_MISSING")
	else:
		push_error("HERO_LOAD_FAIL")

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(18, 14)
	hud.add_theme_font_size_override("font_size", 18)
	hud.add_theme_color_override("font_color", Color(0.96, 0.94, 0.86))
	hud.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	hud.text = "ASTRA SMOKE TEST\nArrows / WASD: move    Space / Click: interact    Q/E: orbit\nInteractions: 0"
	layer.add_child(hud)

func _setup_audio() -> void:
	ambience = AudioStreamPlayer.new()
	var amb := load("res://assets/audio/forest_ambience.ogg")
	if amb:
		if amb is AudioStreamOggVorbis:
			amb.loop = true
		ambience.stream = amb
		ambience.volume_db = -16.0
		add_child(ambience)
		ambience.play()
	sfx = AudioStreamPlayer.new()
	var snd := load("res://assets/audio/sword_attack.ogg")
	if snd:
		sfx.stream = snd
		sfx.volume_db = -4.0
		add_child(sfx)

func _process(delta: float) -> void:
	elapsed += delta
	move_dir = Vector3.ZERO
	var input_vec := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_vec.length() > 0.05:
		move_dir = Vector3(input_vec.x, 0.0, input_vec.y).normalized()
	if player:
		if move_dir != Vector3.ZERO:
			player.position += move_dir * speed * delta
			player.position.x = clampf(player.position.x, -14.0, 14.0)
			player.position.z = clampf(player.position.z, -14.0, 14.0)
			var target_yaw := atan2(move_dir.x, move_dir.z)
			player.rotation.y = lerp_angle(player.rotation.y, target_yaw, minf(1.0, 10.0 * delta))
		var cam_target := player.position + Vector3(0.0, 3.4, 7.0)
		camera.position = camera.position.lerp(cam_target, minf(1.0, 4.0 * delta))
		camera.look_at(player.position + Vector3(0.0, 1.15, 0.0), Vector3.UP)
	if crate and spin_time > 0.0:
		spin_time -= delta
		crate.rotation.y += delta * 3.4
	if hud:
		hud.text = "ASTRA SMOKE TEST\nArrows / WASD: move    Space / Click: interact    Q/E: orbit\nInteractions: %d   Pos: %.1f, %.1f   FPS: %d\nAnimation: %s" % [
			interaction_count, player.position.x if player else 0.0, player.position.z if player else 0.0,
			Engine.get_frames_per_second(), current_anim]
	bridge_timer -= delta
	if bridge_timer <= 0.0:
		bridge_timer = 0.25
		_send_bridge(false)

func _interact() -> void:
	interaction_count += 1
	spin_time = 1.6
	if sfx and sfx.stream:
		sfx.play()
	if crate:
		crate.rotation.y += PI * 0.35
	print("ASTRA_INTERACT ", interaction_count)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_interact()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_interact()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_Q:
		camera.position += Vector3(-0.5, 0, 0)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_E:
		camera.position += Vector3(0.5, 0, 0)

func _send_bridge(initial: bool) -> void:
	if not OS.has_feature("web"):
		return
	var state := {
		"ready": true,
		"initial": initial,
		"frames": Engine.get_frames_drawn(),
		"player": [player.position.x if player else 0.0, player.position.y if player else 0.0, player.position.z if player else 0.0],
		"interactions": interaction_count,
		"anim": current_anim,
		"npcAnim": npc_anim,
		"fps": Engine.get_frames_per_second(),
		"t": elapsed,
		"hasCrate": crate != null,
		"hasHero": player != null,
		"hasAnimPlayer": anim_player != null,
		"hasNpc": npc_anim != "none",
	}
	var json := JSON.stringify(state)
	JavaScriptBridge.eval("window.__astra = %s;" % json, true)
