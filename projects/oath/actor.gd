extends Node3D

const TROUPE := preload("res://cast/troupe.glb")
const CLOTH := ["bb5751", "53959a", "efd39b", "a59f6b", "8581bb", "ba8455", "78a173"]
const SKIN := ["ffffff", "d0ab90", "ffefdd", "b98372", "ffe0c4"]
const MOTION := {
	"idle":"Idle", "walk":"Walk", "run":"Sprint", "crouch":"Crouch_Idle",
	"sneak":"Crouch_Fwd", "jump":"NinjaJump_Idle", "fall":"Jump", "roll":"Roll",
	"vault":"ClimbUp_1m", "climb":"ClimbUp_1m", "hang":"Reach", "dive":"Plunge",
	"attack":"Sword_Attack", "left":"Sword_Regular_A", "right":"Sword_Regular_B",
	"parry":"Sword_Block", "hit":"Hit_Chest", "dead":"Death01", "talk":"Idle_Talking",
	"finisher":"Sword_Regular_C"
}
const RATE := {"walk":1.22,"sneak":1.35,"roll":3.44,"attack":3.65,"parry":2.1,"right":1.23,"vault":1.32,"dead":1.55,"finisher":2.9}
static var fabrics := {}
static var shade: PlaneMesh
var player: AnimationPlayer
var sword: MeshInstance3D
var contact: MeshInstance3D
var role: String
var state := ""
var style: int

func setup(kind: String, variant: int = 0) -> void:
	role = kind
	style = absi(variant)
	var model := TROUPE.instantiate() as Node3D
	add_child(model)
	model.rotation.y = PI
	var height := 1.035
	if kind == "boss": height = 1.145
	elif kind == "civilian": height = 0.94 + 0.017 * (style % 6)
	elif kind == "brother": height = 0.98
	model.scale = Vector3.ONE * height
	var rig := model.get_node("Armature/Skeleton3D") as Skeleton3D
	var female := kind == "civilian" and style % 2 == 1
	var sex := "Female" if female else "Male"
	var skin: String = SKIN[style % SKIN.size()] if kind in ["civilian", "guard"] else "ffffff"
	var parts := {"Face"+sex:_fabric(sex.to_lower(),skin), "Eyes"+sex:_fabric()}
	if kind == "civilian" or kind == "brother":
		var dye: String = CLOTH[style % CLOTH.size()] if kind == "civilian" else "71d7d0"
		parts["Town"+sex] = _fabric("broadcloth", dye)
		parts["Hand"+sex] = parts["Face"+sex]
		parts[["SimpleParted","Buns","Buzzed","Long"][style%4] if kind == "civilian" else "SimpleParted"] = _fabric("", ["442720", "682e19", "2b1711", "382120", "a36a38"][style%5])
		if kind == "civilian" and style%6 == 2: parts.Beard = _fabric("", "54382c")
	else:
		var master := kind=="mentor" or (kind=="boss" and variant==21)
		var enemy := kind in ["guard","boss"] and not master
		parts.Ranger = _fabric("watch" if enemy else "night")
		if master:
			parts.Ranger = _fabric("watch","97aba9")
			parts.Beard = _fabric("", "ece6ce")
			parts.SimpleParted = _fabric("", "d5c9b4")
			parts.Regent = _fabric("", "fdd695", 0.38)
			parts.Crimson = _fabric("", "663b87")
		elif enemy:
			parts.Sentinel = _fabric("", "ffffff", 0.36)
			if kind == "boss": parts.Regent = _fabric("", "ffffff", 0.42)
		else:
			parts.Hood = parts.Ranger
			parts.Crimson = _fabric() if kind == "hero" else _fabric("", "efbb90")
			parts.Streams = parts.Crimson
		if kind != "guard": parts.Coattails = _fabric()
	if kind not in ["civilian", "brother"]: parts.Steel = _fabric("", "ffffff", 0.33)
	for piece in rig.get_children():
		if not parts.has(String(piece.name)):
			piece.free()
			continue
		piece.material_override = parts[String(piece.name)]
		piece.extra_cull_margin = 1.2
	sword = rig.get_node_or_null("Steel")
	_shadow()
	player = model.get_node("AnimationPlayer")
	act("idle")
	player.advance(fmod(style * 0.372,player.current_animation_length))

func _fabric(tex := "", tint := "ffffff", metal := 0.0) -> StandardMaterial3D:
	var key := tex + tint + str(metal)
	if not fabrics.has(key):
		var mat := StandardMaterial3D.new()
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color(tint)
		mat.vertex_color_use_as_albedo = true
		mat.metallic = metal
		mat.roughness = 0.79 - metal
		if tex != "": mat.albedo_texture = load("res://cast/" + tex + ".jpg")
		if tex in ["night", "watch"]:
			mat.normal_enabled = true
			mat.normal_texture = preload("res://cast/weave.jpg")
		fabrics[key] = mat
	return fabrics[key]

func _shadow() -> void:
	if not shade:
		shade = PlaneMesh.new()
		shade.size = Vector2(1.02,0.84)
		var tex := GradientTexture2D.new()
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5,0.5)
		tex.fill_to = Vector2(1,0.5)
		tex.gradient = Gradient.new()
		tex.gradient.colors = PackedColorArray([Color(0.04,0.015,0.04,0.55),Color(0,0,0,0)])
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_texture = tex
		shade.material = mat
	contact = MeshInstance3D.new()
	contact.mesh = shade
	contact.position.y = 0.018
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)

func act(action: String) -> void:
	if action == state: return
	var blend := 0.11 if state != "" else 0.0
	state = action
	if sword: sword.visible = role in ["guard","boss"] or action in ["attack","left","right","finisher","hit","parry"]
	contact.visible = action not in ["jump","fall","climb","hang","vault","dive"]
	var clip: String = MOTION.get(action, "Idle")
	if action == "idle" and (role == "mentor" or (role == "civilian" and style%3 == 2)): clip = "Idle_FoldArms"
	if action == "run" and role != "hero": clip = "Jog_Fwd"
	if action in ["roll","hit","attack","left","right","parry"]: blend = 0.06
	var speed: float = RATE.get(action, 1.0)
	if action == "parry" and role in ["guard", "boss"]: speed = 1.46
	if action == "walk" and role == "hero": speed = 1.61
	player.play(clip, blend, speed)
