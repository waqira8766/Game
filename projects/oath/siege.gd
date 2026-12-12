extends Node3D

var ash:MultiMeshInstance3D
var flock:MultiMeshInstance3D
var smoke:MultiMeshInstance3D
var clock=0.0
var stream=RandomNumberGenerator.new()

func batch(mesh:Mesh,n:int,material:Material) -> MultiMeshInstance3D:
	var node=MultiMeshInstance3D.new()
	add_child(node)
	node.multimesh=MultiMesh.new()
	node.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	node.multimesh.mesh=mesh
	node.multimesh.instance_count=n
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func _ready():
	stream.seed=1453
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://smoke.gdshader")
	var card=QuadMesh.new()
	card.size=Vector2(23,39)
	smoke=batch(card,9,mat)
	var i=0
	for pt in [Vector3(-36,23,-68),Vector3(-26,22,-70),Vector3(45,28,-79),Vector3(71,29,25),Vector3(70,23,36),Vector3(-32,21,68),Vector3(-70,24,-14),Vector3(-70,25,-20),Vector3(52,21,71)]:
		smoke.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,pt))
		i+=1
	var ember_mat=StandardMaterial3D.new()
	ember_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ember_mat.albedo_color=Color("ffb452")
	ember_mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	var ember=QuadMesh.new()
	ember.size=Vector2(.022,.035)
	ash=batch(ember,105,ember_mat)
	for k in 105:
		var pt=Vector3(stream.randf_range(-10,10),stream.randf_range(-7,7),stream.randf_range(-10,10))
		ash.multimesh.set_instance_transform(k,Transform3D(Basis.IDENTITY,pt))
	var bird=ImmediateMesh.new()
	bird.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for dir in [-1,1]:
		for v in [Vector3(0,0,.24),Vector3(.34*dir,.17,0),Vector3(0,0,-.17),Vector3(.34*dir,.17,0),Vector3(.71*dir,.12,.08),Vector3(0,0,-.17)]:
			bird.surface_add_vertex(v)
	bird.surface_end()
	var feather=StandardMaterial3D.new()
	feather.cull_mode=BaseMaterial3D.CULL_DISABLED
	feather.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	feather.albedo_color=Color("30222a")
	flock=batch(bird,19,feather)

func drift(dt:float,p:Vector3):
	clock+=dt
	ash.position=p+Vector3(sin(clock*.37)*4,sin(clock*.56)*3,cos(clock*.36)*4)
	for k in 19:
		var phase=clock*.14+float(k)*.06
		var v=Vector3(cos(phase)*24+sin(k*11.)*4,17+sin(k*5.)*2+sin(phase*3.),-22+sin(phase)*18+cos(k*3.)*4)
		var b=Basis(Vector3.UP,-phase).scaled(Vector3(1,sin(clock*7+k)*.76+.49,1))
		flock.multimesh.set_instance_transform(k,Transform3D(b,v))
