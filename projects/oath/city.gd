extends Node3D

const U := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const IVORY := Color("ffebc1")
const WOOD := Color("73412a")
const DARK := Color("281f22")
const GOLD := Color("ffc162")
const SEA := Color("347277")
const HOUSES := [Color("ffdda4"), Color("d99064"), Color("f6e5ca"),
	Color("ebb478"), Color("fbe7b4"), Color("f7c09a"), Color("fff4df")]
const FABRIC := [Color("b92832"), Color("1e6669"), Color("cf562d"),
	Color("40547d"), Color("922036"), Color("d59027")]
enum { LIME, WALL, ROAD, PAVING, TILES, MOSAIC, OLIVE, CYPRESS, METAL }

var rng := RandomNumberGenerator.new()
var materials: Array[Material] = []
var masonry := {}
var carving := {}
var grove := {}
var frame := Transform3D.IDENTITY

func height_at(x: float, z: float) -> float:
	var ix := roundi(x/24.0)
	var iz := roundi(z/24.0)
	if absi(ix)>2 or absi(iz)>2 or absf(x-24*ix)>9 or absf(z-24*iz)>9:
		return 0.0
	match Vector2i(ix,iz):
		Vector2i(0,2): return 7.0
		Vector2i(0,0): return 10.0
		Vector2i(2,-2): return 12.0
		Vector2i(-2,0): return 9.0
	return 5.0 + posmod(ix*3 + iz*7,4)

func build() -> void:
	if not materials.is_empty(): return
	rng.seed = 37521
	_palette()
	_harbour()
	for z in range(-48,49,24):
		for x in range(-48,49,24):
			_house(Vector3(x,0,z),height_at(x,z))
		_flush(grove,"Garden",99)
	_horizon()

func _texture(path: String,normal:=false) -> Texture2D:
	var texture: Texture2D = load("res://city/"+path)
	# Script-only materials can miss Godot's editor 3D texture detection.
	if texture is CompressedTexture2D and not texture.has_mipmaps():
		var image := texture.get_image()
		if image.is_compressed(): image.decompress()
		image.generate_mipmaps(normal)
		return ImageTexture.create_from_image(image)
	return texture

func _palette() -> void:
	for key in ["lime","ashlar","street","terrace","coppi","mosaic","olive","cypress","lime"]:
		var m := StandardMaterial3D.new()
		var k := materials.size()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.87
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		var tree := k == OLIVE or k == CYPRESS
		m.albedo_texture = materials[LIME].albedo_texture if k==METAL else _texture(key+(".png" if tree else ".jpg"))
		if k in [WALL,ROAD,PAVING]:
			m.normal_enabled = true
			m.normal_texture = _texture(key+"_n.jpg",true)
			m.normal_scale = 0.62 if k != PAVING else 0.8
		if tree:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.38
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.backlight_enabled = true
			m.backlight = Color("818b78")
		if k == METAL:
			m.metallic = 0.36
			m.roughness = 0.39
		materials.append(m)

# Quad streams share one indexed surface per finish per zone. The local +Z axis
# always points out of a facade; UVs follow the edges even on inclined awnings.
class Stream:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var tangent := PackedFloat32Array()

	func surface() -> Array:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_INDEX] = indices
		if not tangent.is_empty(): arrays[Mesh.ARRAY_TANGENT] = tangent
		return arrays

func _q(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color,k:=LIME,
		u:=1.0,v:=1.0,base:=1.0,offset:=0.0,detail:=false) -> void:
	var group := grove if k in [OLIVE,CYPRESS] else (carving if detail else masonry)
	if not group.has(k): group[k] = Stream.new()
	var s: Stream = group[k]
	var i := s.points.size()
	s.points.append(frame*a)
	s.points.append(frame*b)
	s.points.append(frame*c)
	s.points.append(frame*d)
	var n := frame.basis*((b-a).cross(d-a)).normalized()
	if n.is_zero_approx(): n = frame.basis*((c-b).cross(d-b)).normalized()
	var shade := Color(tint.r*base,tint.g*base,tint.b*base)
	for j in 4:
		s.normals.append(n)
		s.colors.append(shade if j<2 else tint)
	if k in [WALL,ROAD,PAVING]:
		var t := frame.basis*(b-a).normalized()
		for j in 4:
			s.tangent.append(t.x)
			s.tangent.append(t.y)
			s.tangent.append(t.z)
			s.tangent.append(-1.0)
	s.uv.append(Vector2(offset,v))
	s.uv.append(Vector2(offset+u,v))
	s.uv.append(Vector2(offset+u,0))
	s.uv.append(Vector2(offset,0))
	s.indices.append(i)
	s.indices.append(i+2)
	s.indices.append(i+1)
	s.indices.append(i)
	s.indices.append(i+3)
	s.indices.append(i+2)

func _flush(group: Dictionary,label: String,cutoff:=0.0) -> void:
	if group.is_empty(): return
	var mesh := ArrayMesh.new()
	for k in group:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,group[k].surface())
		mesh.surface_set_material(mesh.get_surface_count()-1,materials[k])
	group.clear()
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.name = label
	obj.visibility_range_end = cutoff
	if cutoff>0: obj.visibility_range_end_margin = 3
	if label=="Carved":
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(obj)

func _panel(x: float,y: float,z: float,w: float,h: float,col: Color,k:=LIME,near:=false,repeat:=1.0) -> void:
	var a := Vector3(x-w/2,y,z)
	_q(a,a+X*w,a+X*w+U*h,a+U*h,col,k,repeat,1,0.87,0,near)

# Open back, to be set into a wall.
func _ledge(x: float,y: float,w: float,h: float,depth: float,col: Color,near:=false) -> void:
	var a := Vector3(x-w/2,y,depth)
	var b := a+X*w
	var up := U*h
	var back := Z*depth
	_q(a,b,b+up,a+up,col,LIME,w*.42,h*.42,.86,0,near)
	_q(a+up,b+up,b+up-back,a+up-back,col,LIME,w*.42,depth*.42,1,0,near)
	_q(a-back,b-back,b,a,col.darkened(.19),LIME,1,1,1,0,near)
	_q(a-back,a,a+up,a+up-back,col,LIME,1,1,1,0,near)
	_q(b,b-back,b+up-back,b+up,col,LIME,1,1,1,0,near)

func _tree(p: Vector3,h: float,type: int) -> void:
	var w := h*(0.61 if type==OLIVE else 0.235)
	var phase := rng.randf()*PI
	var t := Color.WHITE.darkened(rng.randf()*.18)
	for j in 3:
		var v := X.rotated(U,phase+PI*j/3)*w*.5
		_q(p-v,p+v,p+v+U*h,p-v+U*h,t,type,.5,1,.6,(j%2)*.5)

func _house(center: Vector3,h: float) -> void:
	var royal := h>=9
	var paint: Color = HOUSES[rng.randi()%HOUSES.size()] if not royal else IVORY
	var cloth: Color = FABRIC[rng.randi()%FABRIC.size()] if not royal else FABRIC[4]
	var trim := IVORY.lerp(paint,.35)
	var roof := IVORY.lerp(paint,.58).darkened(rng.randf_range(.04,.19))
	frame = Transform3D(Basis.IDENTITY,center)
	var a := Vector3(-8.42,h,8.42)
	_q(a,a+X*16.84,a+(X-Z)*16.84,a-Z*16.84,roof,PAVING,3,3)
	_terrace(center,h,cloth,royal)
	for side in 4:
		var basis := Basis(U,PI*.5*side)
		frame = Transform3D(basis,center+basis.z*9)
		# Mitred edge of the roof is flush with the playable rectangle.
		_q(Vector3(-8.42,h,0),Vector3(8.42,h,0),Vector3(8.42,h,-.58),Vector3(-8.42,h,-.58),
			Color.WHITE if not royal else GOLD,TILES if not royal else MOSAIC,9,0.52 if not royal else 1)
		_q(Vector3(8.42,h,0),Vector3(9,h,0),Vector3(9,h,-.58),Vector3(8.42,h,-.58),trim,PAVING,.12,.12)
		_q(Vector3(-9,0,0),Vector3(9,0,0),Vector3(9,h,0),Vector3(-9,h,0),paint,WALL,3.8,h/4.7,.64,rng.randf())
		_ledge(0,.01,18,.38,.15,paint.darkened(.27))
		_ledge(0,.39,18,.09,.19,trim)
		_ledge(0,h-.23,18,.18,.18,trim)
		_panel(0,h-.43,.025,18,.2,Color.WHITE,MOSAIC,false,17)
		_ledge(0,h-.51,18,.08,.105,trim)
		for s in [-1,1]:
			_ledge(s*8.74,.47,.48,h-.98,.092,trim)
			for j in int((h-1)*1.8):
				_ledge(s*8.72,.49+j*.55,.55 if j%2 else .74,.48,.12,trim.darkened(rng.randf()*.16),true)
		var floors := 3 if h>=9 else 2
		var dy := (h-.55)/floors
		for f in floors:
			if f:
				_ledge(0,dy*f-.03,18,.13,.119,trim)
			var count := (7 if f else 5) if not royal else 7
			for i in count:
				var x := (i-(count-1)*.5)*(16.25/count)
				var door := f==0 and (i==count/2 or (i==1 and not royal and side%2==1))
				var sill := .0 if door else (.53 if not f else .42)
				if f==1 and i in [1,count-2] and (royal or side%2==0):
					_banner(x,dy*f+.21,dy-.37,cloth)
				else:
					_arch(x,dy*f+sill,1.58 if door else (.98 if not royal else 1.21),
						dy-sill-.24,door,trim,cloth,f>0 and not royal)
		if not royal:
			var stall := side%2==0 or rng.randf()<.35
			if stall: _market(-3.3,dy+.09,cloth)
			if rng.randf()<.55: _market(3.3,dy+.09,FABRIC[rng.randi()%6])
		if side==0 or rng.randf()<.29:
			var sign_x := -7.86 if side%2==0 else 7.86
			_tree(Vector3(sign_x,.12,.58),rng.randf_range(7.7,12.4),CYPRESS)
			_pot(Vector3(sign_x,0,.58))
		if side==1 or (side==2 and center.z==24):
			_tree(Vector3(-5.1,.12,.63),rng.randf_range(4.5,6.1),OLIVE)
			_pot(Vector3(-5.1,0,.63))
	_flush(masonry,"Insula")
	_flush(carving,"Carved",37)
	if OS.has_feature("web"): return
	var occ := OccluderInstance3D.new()
	var bounds := BoxOccluder3D.new()
	bounds.size = Vector3(17.94,h-.05,17.94)
	occ.occluder = bounds
	occ.position = center+U*h*.5
	add_child(occ)

# Open axial routes between the roof gardens. Each quarter has its own skyline.
func _terrace(center:Vector3,h:float,cloth:Color,royal:bool):
	var ix=roundi(center.x/24)
	var iz=roundi(center.z/24)
	var district=posmod(ix*5+iz*3,7)
	var base=U*h
	if royal or district==3:
		for i in 16:
			var a=_radial(i*TAU/16)
			var b=_radial((i+1)*TAU/16)
			var p=base+U*.018
			_q(p+a*3.1,p+b*3.1,p+b*2.7,p+a*2.7,Color.WHITE,MOSAIC)
			_q(p+a*2.6,p+b*2.6,p+(a+b)*.64,p+a*2.6,cloth)
	for s in [-1,1]:
		var corner=base+X*6.7*s+Z*6*signf(float(s if district%2 else -s))
		if district in [0,4] or royal:
			_turn(corner,0,.24,1.54,1.54,IVORY,12)
			_turn(corner,.24,.25,1.54,0,GOLD,12)
			_cupola(corner+U*.25,1.4,SEA)
		else:
			_pot(corner)
			_tree(corner+U*.33,3.8 if district%2 else 4.85,OLIVE if district%2 else CYPRESS)
			for j in 3:
				var pot=corner-X*(1.3+.9*j)*s
				_turn(pot,0,.75,.28,.45,Color("be6450"),8)
				_turn(pot,.75,1.1,.45,.16,Color("bc724a"),8)
				_turn(pot,1.1,1.18,.21,.21,GOLD,8)
				_turn(pot,1.17,1.18,.20,0,DARK,8)
		var post=base+X*7.9*s-Z*7.9
		if district in [1,2,6] or royal:
			_turn(post,0,4.35,.094,.055,WOOD,8)
			_turn(post,4.3,4.62,.12,0,GOLD,8)
			for k in 6:
				var d=post+U*4.18+Vector3(.32*k,-k*.063,.16*sin(k*1.6))
				var e=post+U*4.18+Vector3(.32*(k+1),-(k+1)*.063,.16*sin((k+1)*1.6))
				var edge=U*(.56 if k>3 else .85)
				_q(d-edge,e-edge,e,d,cloth)
				_q(e-edge,d-edge,d,e,cloth)
		if s==1 and ix<2:
			var a=Vector3(8.7,h,-6)
			var b=Vector3(15.3,height_at(center.x+24,center.z),-6)
			for k in 14:
				var t=k/14.
				var v=(k+1)/14.
				var p=a.lerp(b,t)-U*sin(PI*t)*1.1
				var q=a.lerp(b,v)-U*sin(PI*v)*1.1
				_q(p-U*.04,q-U*.04,q,p,WOOD)
				var tip=p.lerp(q,.5)-U*.55
				var tint=cloth if k%2 else IVORY
				_q(tip,q,p,tip,tint)
				_q(tip,p,q,tip,tint)
	if not royal:
		for i in 3:
			var p=base+U*.017+Vector3(-6.7+1.62*i,0,2.4)
			_q(p,p+X*1.52,p+X*1.52-Z*3,p-Z*3,cloth if i!=1 else IVORY,MOSAIC,1,2)
	# Crenellated side parapets mark the runways rather than boxing them in.
	for j in 4:
		var rot=Basis(U,j*PI*.5)
		frame=Transform3D(rot,center+rot.z*8.15)
		for s in [-1,1]:
			var x=s*6.32
			_ledge(x,h,4.9,.27,.54,IVORY)
			for i in 4:
				_ledge(x-2.08+1.39*i,h+.25,.38,.54,.52,IVORY)
			_ledge(x,h+.78,4.96,.14,.57,IVORY)
			_panel(x,h+.73,.58,4.9,.073,GOLD)
			_q(Vector3(x+2.45,h,0),Vector3(x-2.45,h,0),Vector3(x-2.45,h+.28,0),Vector3(x+2.45,h+.28,0),IVORY)
			_q(Vector3(x+2.46,h+.78,0),Vector3(x-2.46,h+.78,0),Vector3(x-2.46,h+.92,0),Vector3(x+2.46,h+.92,0),IVORY)

func _arch(x: float,y: float,w: float,h: float,door: bool,trim: Color,cloth: Color,shutters: bool) -> void:
	var r := w*.5
	var rise := minf(w*.65,h*.45)
	var shaft := h-rise
	var pivot := Vector3(x,y+shaft,.065)
	var reveal := WOOD.darkened(.38) if door else DARK
	var ring := .152 if door else .10
	_panel(x,y,.065,w,shaft,reveal)
	for j in 8:
		var a := PI*j/8
		var b := PI*(j+1)/8
		var v := Vector3(cos(a),sin(a),0)
		var u := Vector3(cos(b),sin(b),0)
		var p := pivot+v*Vector3(r,rise,0)
		var q := pivot+u*Vector3(r,rise,0)
		_q(pivot,p,q,pivot,reveal)
		_q(p,p+ring*v,q+ring*u,q,trim.darkened(.23 if j%2 else 0.0))
	for s in [-1,1]:
		_panel(x+s*(r+ring/2),y,.065,ring,shaft,trim)
		_ledge(x+s*(r+ring/2),y+shaft-.084,ring*2,.087,.148,trim,true)
		if shutters:
			var xx: float = x+s*(r+.345)
			_panel(xx,y,.062,.408,shaft,cloth.darkened(.16))
			for j in 5: _panel(xx,y+shaft*(.08+j*.19),.08,.365,.037,cloth.lightened(.28),LIME,true)
	if door:
		for j in 8:
			_panel(x-r+(j+.5)*w/8,.015,.16,w*.115,shaft-.015,WOOD.darkened(.09*(j%3)),LIME,true)
		for j in [0.2,0.8]:
			_panel(x,y+shaft*j,.17,w,.087,DARK,LIME,true)
		for s in [-1,1]:
			_panel(x+s*.15,y+shaft*.5,.18,.091,.143,GOLD,LIME,true)
	else:
		_ledge(x,y-.093,w+.43,.114,.205,trim,true)
		_panel(x,y,.08,.048,shaft+rise,WOOD)
		_panel(x,y+shaft,.082,w,.055,WOOD)
		for s in [-1,1]: _panel(x+s*r*.5,y,.082,.032,shaft,WOOD,LIME,true)

func _banner(x: float,y: float,h: float,cloth: Color) -> void:
	_ledge(x,y+h,1.65,.083,.22,GOLD)
	for j in 8:
		var a := Vector3(x-.62+.155*j,y+.12*absf(j-4),.178+.05*sin(j*1.6))
		var b := Vector3(a.x+.155,y+.12*absf(j-3),.178+.05*sin((j+1)*1.6))
		_q(a,b,Vector3(b.x,y+h,.21),Vector3(a.x,y+h,.21),GOLD if j in [0,7] else cloth)
	var p := Vector3(x,y+h*.57,.245)
	_q(p-U*.4,p+X*.3,p+U*.4,p-X*.3,GOLD)
	_q(p-U*.22+Z*.01,p+X*.15+Z*.01,p+U*.22+Z*.01,p-X*.15+Z*.01,cloth)

func _market(x: float,h: float,cloth: Color) -> void:
	var drop := minf(.53,h-2.04)
	for i in 9:
		var tint := IVORY if i%2 else cloth
		var p := Vector3(x-1.575+i*.35,h-drop,.97)
		var tip := p+X*.35
		var lift := U*drop-Z*.96
		_q(p,tip,tip+lift,p+lift,tint)
		_q(tip,p,p+lift,tip+lift,tint.darkened(.26))
		_q(p-U*.113,tip-U*.113,tip,p,tint)
		_q(p-U*.113,p+X*.175-U*.2,tip-U*.113,p-U*.113,tint)
	_ledge(x,.07,2.7,.68,.77,WOOD)
	_ledge(x,.75,2.88,.11,.86,IVORY)
	for s in [-1,1]:
		_panel(x+1.4*s,0,.8,.084,h-drop,WOOD)
		_panel(x+1.4*s,0,.81,.11,.27,GOLD,LIME,true)
	for i in 3:
		var xx := x+(i-1)*.87
		_ledge(xx,.87,.82,.16,.71,WOOD.lightened(.17),true)
		for j in 5:
			var p := Vector3(xx-.29+.145*j,1.03,.51)
			var tint: Color = [GOLD,Color("d54423"),Color("94a447")][i]
			_q(p-X*.076,p+X*.076,p+U*.16,p-X*.076,tint,LIME,1,1,.65,0,true)
			_q(p+X*.08,p-X*.08,p-Z*.31,p+X*.08,tint,LIME,1,1,.8,0,true)

func _pot(p: Vector3) -> void:
	_turn(p,0,.5,.28,.39,Color("b76646"),10)
	_turn(p,.5,.59,.42,.42,IVORY,10)
	_turn(p,.55,.57,.4,0,DARK,10)

func _harbour() -> void:
	_q(Vector3(-63,0,63),Vector3(63,0,63),Vector3(63,0,-63),Vector3(-63,0,-63),Color("f7dfbd"),ROAD,28,28)
	for i in 4:
		var rot := Basis(U,PI*i*.5)
		frame = Transform3D(rot,rot.z*63)
		_panel(0,-5,0,126,5,IVORY,WALL,false,23)
		_ledge(0,-.8,126,.32,.23,WOOD)
	_flush(masonry,"Quay")
	frame = Transform3D.IDENTITY
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://city/tide.gdshader")
	mat.set_shader_parameter("ripples",materials[PAVING].albedo_texture)
	var water := MeshInstance3D.new()
	water.mesh = PlaneMesh.new()
	water.mesh.size = Vector2(560,560)
	water.position.y = -2.35
	water.material_override = mat
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

func _radial(a: float) -> Vector3:
	return Vector3(sin(a),0,cos(a))

func _turn(p: Vector3,y: float,top: float,r: float,end_r: float,color: Color,steps: int,k:=LIME) -> void:
	for i in steps:
		var a := _radial(i*TAU/steps)
		var b := _radial((i+1)*TAU/steps)
		_q(p+a*r+U*y,p+b*r+U*y,p+b*end_r+U*top,p+a*end_r+U*top,color,k,1,1,.82)

# Lantern drum, repoussé ribs and gilt pine-cone finial.
func _cupola(p: Vector3,r: float,tint: Color) -> void:
	var n := 40 if r>10 else 16
	var h := r*.39
	_turn(p,0,h,r,r,IVORY,n,WALL)
	_turn(p,h*.91,h,r*1.04,r*1.04,GOLD,n,METAL)
	for j in n:
		var a := (j+.5)*TAU/n
		var u := _radial(a)
		var v := _radial(a+PI/2)*r*1.55/n
		var s := p+u*r+U*h*.09
		_q(s-v,s+v,s+v+U*h*.57,s-v+U*h*.57,DARK)
		_q(s-v+U*h*.57,s+v+U*h*.57,s+U*h*.78,s-v+U*h*.57,DARK)
	var center := p+U*h
	for i in 9:
		var a := PI*i/18
		var b := PI*(i+1)/18
		_turn(center,r*.82*sin(a),r*.82*sin(b),r*cos(a),r*cos(b),tint,n,METAL)
		if r>5:
			for j in n/2:
				var v := _radial(j*TAU*2/n)
				var w := _radial(j*TAU*2/n+PI/2)*.007*r
				var p1 := center+(v*cos(a)+U*.82*sin(a))*r*1.006
				var p2 := center+(v*cos(b)+U*.82*sin(b))*r*1.006
				_q(p1-w,p1+w,p2+w,p2-w,GOLD,METAL)
	_turn(center,r*.79,r*.89,r*.15,r*.066,GOLD,12,METAL)
	_turn(center,r*.89,r*1.01,r*.05,r*.09,GOLD,10,METAL)
	_turn(center,r*1.01,r*1.24,r*.09,0,GOLD,10,METAL)

func _spire(p: Vector3,h: float,r: float) -> void:
	_turn(p,-3,h,r*1.31,r,IVORY,12,WALL)
	for t in [.59,.87]:
		_turn(p,h*t-r*.64,h*t,r*1.02,r*1.63,IVORY,12)
		_turn(p,h*t,h*t+r*.43,r*1.63,r*1.63,GOLD,12)
	_turn(p,h,h+r*.35,r*1.26,r*1.26,GOLD,12)
	_turn(p,h+r*.35,h+r*4.3,r*1.26,r*.07,SEA,12,METAL)
	_turn(p,h+r*4.3,h+r*5.35,r*.18,0,GOLD,8,METAL)

func _basilica() -> void:
	frame = Transform3D(Basis.IDENTITY,Vector3(-5,0,-91))
	_turn(Vector3.ZERO,-4,18,27,25,IVORY,12,WALL)
	_turn(Vector3.ZERO,18,19,25.8,25.8,GOLD,12)
	_turn(Vector3.ZERO,19,19.01,25.8,0,SEA,12)
	_turn(Vector3.ZERO,18,27,17,14,IVORY,8,WALL)
	_cupola(U*26.9,14,Color("328088"))
	for i in 8:
		var p := _radial(TAU*i/8)*19.7
		_cupola(p+U*18.97,6.6 if i%2==0 else 4.65,Color("549398"))
		var wing := p*1.31
		wing.z *= .81
		_turn(wing,-3,13,6.35,6.35,IVORY,12,WALL)
		_cupola(wing+U*13,6.36,SEA)
	for s in [-1,1]:
		var tower=Vector3(s*24,0,8)
		_turn(tower,-2,19,4,3.6,IVORY,8,WALL)
		_cupola(tower+U*19,3.75,SEA)
	_flush(masonry,"Sanctuary",154)

func _aqueduct() -> void:
	frame = Transform3D(Basis(U,-PI/2),Vector3(74,0,0))
	for row in 2:
		var y := 10.0 if row else -3.0
		var pitch := 6.0 if row else 12.0
		var height := 7.0 if row else 13.0
		var r := pitch*.407
		for i in range(-int(72/pitch),int(72/pitch)):
			var x := i*pitch
			_ledge(x,y,pitch-2*r,height,2.1,IVORY)
			var p := Vector3(x+pitch*.5,y+height-r-.64,2.1)
			for j in 10:
				var a := p+Vector3(cos(PI*j/10),sin(PI*j/10),0)*r
				var b := p+Vector3(cos(PI*(j+1)/10),sin(PI*(j+1)/10),0)*r
				_q(b,a,Vector3(a.x,y+height,2.1),Vector3(b.x,y+height,2.1),IVORY.darkened(.07*(j%2)))
				_q(b-Z*2.1,a-Z*2.1,a,b,IVORY.darkened(.24))
			_ledge(x,y+height-r-.86,pitch-2*r+.42,.29,2.36,GOLD)
		_ledge(0,y+height-.43,144,.43,2.31,IVORY)
	_flush(masonry,"HighWater",145)

func _outskirts() -> void:
	for side in [0,2,3]:
		var basis := Basis(U,PI*side/2)
		for row in 2:
			for i in range(-8,9):
				if side==2 and absi(i)<4: continue
				if side==0 and i>1: continue
				if side==3 and i>-1: continue
				var p := basis*Vector3(i*9+row*3,0,73+row*13+rng.randf()*4)
				frame = Transform3D(Basis(U,PI+side*PI/2+rng.randf_range(-.17,.17)),p)
				var h := rng.randf_range(6,14)+row*4
				var w := rng.randf_range(8.15,10.15)
				_ledge(0,-4,w,h+4,6,HOUSES[rng.randi()%7])
				_ledge(0,h-.3,w+.28,.34,6.15,IVORY)
				for a in 4:
					_panel((a-1.5)*1.87,h-2.6,6.02,.86,1.72,DARK)
				if rng.randf()<.19:
					_cupola(Vector3(0,h,3),3.12,SEA)
				else:
					var ridge := Vector3(0,h+2.3,3)
					for s in [-1,1]:
						var r: Vector3 = X*w*.53*s
						var foot := Vector3(0,h+.04,3+s*3.4)
						_q(foot-r,foot+r,ridge+r*.67,ridge-r*.67,Color.WHITE,TILES,2,1)
						_q(Vector3(r.x,h,3+r.z)+Z*(3.4*s),Vector3(r.x,h,3)-Z*(3.4*s),ridge+r*.67,ridge+r*.67,Color.WHITE,TILES)
				if i%4==0 and row: _spire(Vector3(4,0,5),h+9,1.46)
				if i%2: _tree(Vector3(-4,0,6.7),h+3,CYPRESS)
		_flush(masonry,"Rione",149)
		_flush(grove,"Garden",120)

func _harbour_sails(p: Vector3,h: float) -> void:
	frame = Transform3D(Basis(U,-.73),p-U*2.35)
	_turn(Vector3.ZERO,-.2,1.0,2.3,3.55,WOOD,8)
	_turn(Vector3.ZERO,1.0,1.18,3.55,0,WOOD,8)
	_turn(Vector3.ZERO,1,h,.14,.08,WOOD,7)
	for s in [-1,1]:
		var top: Vector3 = U*(h-1)+X*.2*s
		var foot: Vector3 = U*1.72+X*.2*s
		var tip: Vector3 = foot+X*s*h*.42+U*1.4
		var mid := foot.lerp(tip,.5)+Z*.81
		var col := IVORY if s==1 else Color("be6042")
		for pair in [[foot,mid],[mid,tip]]:
			_q(pair[0],pair[1],top,top,col)
			_q(pair[1],pair[0],top,top,col)

func _horizon() -> void:
	_basilica()
	_aqueduct()
	_outskirts()
	_harbour_sails(Vector3(-79,0,24),14)
	_harbour_sails(Vector3(-94,0,39),18)
	_harbour_sails(Vector3(23,0,86),16)
	_harbour_sails(Vector3(38,0,81),11)
	_flush(masonry,"Flotilla",145)
	frame = Transform3D.IDENTITY
