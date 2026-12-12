extends "res://inputs.gd"

const GOLD=Color("f1ca83")
const PAPER=Color("fff3dc")
const INK=Color("07141e")
const TEAL=Color("8ce3d6")
const RED=Color("ff6857")
const SOFT=Color("bdc8c8")
const DIM=Color("07141eeb")
const SERIF=preload("res://ui/Cinzel.ttf")
const SANS=preload("res://ui/Lato.ttf")
const COVER=preload("res://ui/dusk.jpg")
const LOGO=preload("res://ui/seal.svg")
const HELP=[
	["Free running",[
		["Move","W A S D   /   Left stick","Drag anywhere on the left"],
		["Look","Right drag or arrows   /   Right stick","Swipe on the right"],
		["Sprint","Hold Shift   /   L3","Tap the running figure"],
		["Jump or climb","Space   /   A","Tap the raised arms"],
		["Roll or drop","Q   /   B","Tap the circular arrow"],
		["Use, speak, hide","E   /   Y","Tap the open hand"]],
		"Sprint and jump at a roof edge. Push into a wall and jump to climb. Keep moving to pull up from a ledge. Sprint through low crates to vault."],
	["The watch",[
		["Directional strike","Click or J + direction   /   X","Move and tap the blade"],
		["Parry","K or middle click   /   LB","Tap the shield"],
		["Silent strike","F   /   RB","Tap the slashed eye"],
		["Sneak","C   /   R3","Tap the crouching figure"],
		["Throw a pebble","R   /   D-pad down","Tap the sound waves"],
		["Use salve","H   /   D-pad up","Tap the flask"]],
		"Parry just before a gold ring closes, then strike to counter. Roll away from red attacks. Break sight, hide in hay or walk with civilians to avoid the watch."],
	["Finding your way",[
		["City map","M   /   Back","Tap the minimap"],
		["Satchel","I   /   D-pad left","Tap the satchel"],
		["Pause","P or Escape   /   Start","Tap pause"],
		["Choose","Arrows, Enter   /   D-pad, A","Tap a choice"],
		["Skip scene","Escape   /   B","Tap Skip"],
		["Hide HUD","Tab","Open Settings for touch layout"]],
		"Follow gold diamonds to your objective. Collect five blue fragments to uncover another way out. Each objective saves automatically in this browser."]
]
var icons={}
var shade:GradientTexture2D
var c:Vector2

func _ready():
	super()
	shade=GradientTexture2D.new()
	shade.gradient=Gradient.new()
	shade.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	shade.fill_to=Vector2(1,0)
	shade.width=256

func pic(id,p:Vector2,r:float,col=PAPER):
	if id=="": return
	if not icons.has(id): icons[id]=load("res://ui/"+id+".svg")
	draw_texture_rect(icons[id],Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),false,col)

func text(t:String,x:float,y:float,s:int=22,col:Color=PAPER,font:Font=SANS,align=0,shadow=false):
	var p=Vector2(x-font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,s).x*align*0.5,y+s*0.34).round()
	if shadow: draw_string_outline(font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,s,5,Color("071219b0"))
	draw_string(font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,s,col)

func middle(t,x,y,s=22,col=PAPER,font=SANS,shadow=false): text(t,x,y,s,col,font,1,shadow)

func paragraph(t,x,y,max_w,sz=24,col=PAPER):
	var rows=[""]
	for word in t.split(" "):
		var line=(rows[-1]+" "+word).strip_edges()
		if SANS.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>max_w: rows.append(word)
		else: rows[-1]=line
	for i in rows.size(): middle(rows[i],x,y+(i-(rows.size()-1)*0.5)*sz*1.3,sz,col)

func diamond(p,r,color,fill=false):
	var a=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r*0.8,p+Vector2.DOWN*r,p+Vector2.LEFT*r*0.8,p+Vector2.UP*r])
	if fill: draw_colored_polygon(a,color)
	else: draw_polyline(a,color,1.7,true)

func rule(x,y,r):
	for d in [-1,1]:
		draw_line(Vector2(x+d*12,y),Vector2(x+d*r,y),Color(GOLD,0.64),1)
	diamond(Vector2(x,y),6,GOLD,true)

func hit(rect,id):
	hits.append([rect,id])
	return focus==hits.size()-1

func button(id,label,x,y,length=340,icon="",height=56):
	var rect=Rect2(x-length/2.0,y-height/2.0,length,height)
	var hot=hit(rect,id)
	if hot:
		draw_rect(rect,Color("d9b67723"))
		for i in [-1,1]:
			var edge=y+i*(height/2-2)
			draw_line(Vector2(rect.position.x,edge),Vector2(rect.end.x,edge),Color(GOLD,0.79),1)
			diamond(Vector2(x+i*(length*0.5-2),y),6,GOLD,true)
	var col=GOLD if hot else PAPER
	if icon!="": pic(icon,Vector2(x-length*0.5+37,y),14,col)
	middle(label,x+(10 if icon!="" else 0),y,22,col)

func tool(id,icon,p,r=26):
	var hot=hit(Rect2(p-Vector2.ONE*(r+5),Vector2.ONE*(2*r+10)),id)
	draw_circle(p,r,Color(INK,0.72))
	draw_circle(p,r,Color(GOLD,1.0 if hot else 0.55),false,1.4,true)
	pic(icon,p,r*0.58,GOLD if hot else PAPER)

func _draw():
	w=size.x
	h=size.y
	c=size/2
	hits.clear()
	layout()
	match g.mode:
		"main": title()
		"layout":
			draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.89))
			touch_controls(true)
			text("Drag the controls",56,64,28,GOLD,SERIF)
			button("back","Save layout",w-188,62,256,"start")
			button("reset","Reset",w-445,62,180)
		"play":
			if not gallery: hud()
		"dialogue","choice": cinema()
		_:
			draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.91))
			draw_rect(Rect2(24,22,w-48,h-44),Color(GOLD,0.32),false,1)
			menus()
	if focus>=hits.size(): focus=0

func title():
	var scale_factor=maxf(w/1920.0,h/1080.0)
	var art=Vector2(1920,1080)*scale_factor
	draw_texture_rect(COVER,Rect2(Vector2((w-art.x)*0.74,(h-art.y)*0.48),art),false)
	draw_texture_rect(shade,Rect2(0,0,w*0.59,h),false,Color(INK,0.6))
	for i in 45:
		var a=i*13.24
		var seedx=fposmod(i*113.7,w)
		var p=Vector2(seedx+sin(g.time*0.45+a)*19,fposmod(a*89-g.time*(7+i%17),h))
		draw_circle(p,0.7+i%3*0.44,Color(GOLD,0.24+0.22*sin(g.time+a)),true,-1,true)
	var x=w*0.264
	var top=c.y-321.0
	draw_texture_rect(LOGO,Rect2(x-43,top+9,86,86),false)
	middle("T   H   E",x,top+119,20,GOLD,SERIF)
	for d in [-1,1]:
		draw_line(Vector2(x+57*d,top+119),Vector2(x+174*d,top+119),Color(GOLD,0.6))
		diamond(Vector2(x+d*181,top+119),4,GOLD,true)
	middle("FORGOTTEN",x,top+181,78,PAPER,SERIF)
	middle("O A T H",x,top+258,82,PAPER,SERIF)
	middle("C O N S T A N T I N O P L E     /     1 4 5 3",x,top+332,16,GOLD)
	var rows=[["new","New game","start"],["settings","Settings","settings"],["help","Controls","book"],["credits","Credits","secret"]]
	if g.saved: rows.push_front(["continue","Continue","start"])
	for i in rows.size():
		var row=rows[i]
		button(row[0],row[1],x,top+407+i*55,320,row[2],52)
	tool("mute","sound" if g.config.audio>0 else "muted",Vector2(w-124,h-56),25)
	tool("full","full",Vector2(w-56,h-56),25)

func heading(name_text:String,kicker:String="THE FORGOTTEN OATH"):
	middle(kicker,c.x,c.y-284,16,GOLD)
	middle(name_text,c.x,c.y-226,44,PAPER,SERIF)
	rule(c.x,c.y-180,240)

func menus():
	var x=c.x
	var y=c.y
	match g.mode:
		"pause":
			heading("Paused",g.step().chapter.to_upper())
			var rows=[["resume","Resume","start"],["map","City map","map"],["inventory","Satchel","inventory"],["help","Controls","book"],["settings","Settings","settings"],["quit","Save and leave","back"]]
			for i in rows.size(): button(rows[i][0],rows[i][1],x,y-110+i*65,376,rows[i][2])
		"settings":
			heading("Settings","SELECT A SETTING TO CYCLE")
			var v=g.config
			var rows=[["quality","Graphics",["Battery  ·  60%","Balanced  ·  82%","Fine  ·  100%"][v.quality]],["volume","Sound","%d%%"%roundi(v.audio*100)],["sensitivity","Camera sensitivity","%.2f×"%v.sensitivity],["deadzone","Stick deadzone","%d%%"%roundi(v.deadzone*100)],["preset","Touch preset",["Classic","Compact","Spread"][v.preset]],["size","Button size","%d%%"%roundi(v.size*100)],["alpha","Button opacity","%d%%"%roundi(v.alpha*100)],["layout","Move touch buttons","Edit layout"]]
			for i in rows.size():
				var r=rows[i]
				var py=y-137+i*49
				var selected=hit(Rect2(x-355,py-24,710,48),r[0])
				if selected: draw_rect(Rect2(x-355,py-24,710,48),Color(GOLD,0.12))
				text(r[1],x-330,py,22,GOLD if selected else PAPER)
				text(r[2],x+329,py,21,GOLD,SANS,2)
			button("back","Back",x,y+272,240,"back")
			tool("full","full",Vector2(w-84,h-80))
		"help":
			var page=HELP[help_page]
			heading(page[0],"CONTROLS    /    %d OF 3"%(help_page+1))
			for i in page[1].size():
				var row=page[1][i]
				var py=y-130+45*i
				text(row[0],x-508,py,21,GOLD)
				text(row[1],x-247,py,21)
				text(row[2],x+152,py,21,TEAL)
			paragraph(page[2],x,y+171,940,23)
			button("page","Next page",x+170,y+275,285,"start")
			button("back","Back",x-170,y+275,285,"back")
		"credits":
			heading("Credits","CONSTANTINOPLE   /   1453")
			var rows=["An original historical fiction built in Godot 4.8","Characters & movement   ·   Quaternius","Materials   ·   Poly Haven artists","Audio   ·   StarNinjas, TinyWorlds, Kenney and OpenGameArt artists","Camera reference   ·   Hasan Eyildirim","Type   ·   Cinzel and Lato","Made with Sculta, BoneDry, Hullyeah, Jolteon and RootCause"]
			for i in rows.size(): middle(rows[i],x,y-116+47*i,22,GOLD if i==0 else PAPER)
			button("back","Back",x,y+264,260,"back")
		"map": city_map()
		"inventory","shop":
			var shop=g.mode=="shop"
			heading("The cloth market" if shop else "Satchel","%d COINS     /     %d OF 8 FRAGMENTS"%[g.data.coins,g.data.found.size()])
			for i in g.GOODS.size():
				var item=g.GOODS[i]
				var count=g.data[item[3]]
				var py=y-122+i*84
				pic(["heal","attack","parry","sprint"][i],Vector2(x-393,py),25,GOLD)
				text(item[0],x-335,py-12,24,PAPER,SERIF)
				text(item[1],x-335,py+18,19,SOFT)
				if shop and (i==0 or not count): button("buy"+str(i),"Buy  ·  %d"%item[2],x+289,py,242,"coin")
				elif i==0: button("heal","Use   /   %d"%count,x+289,py,242,"heal")
				else: middle("Equipped" if count else "At the market",x+289,py,21,TEAL if count else SOFT)
			middle("Blue shards mark lost memories. Find five to uncover a different passage.",x,y+211,20,TEAL)
			button("back","Return",x,y+276,248,"back")
		"secret":
			heading(g.story.secrets[g.read_secret].title,"FRAGMENT    /    %d OF 8"%g.data.found.size())
			pic("secret",Vector2(x,y-90),38,TEAL)
			paragraph(g.story.secrets[g.read_secret].text,x,y+18,786,28)
			middle("+8 coins",x,y+132,23,GOLD)
			button("back","Return",x,y+245,268,"back")
		"dead":
			heading("The bells fall silent","LEON HAS FALLEN")
			middle(g.step().title,x,y-70,33,PAPER,SERIF)
			middle("Parry a gold ring before it closes. Roll away from red.",x,y,23,SOFT)
			button("retry","Retry checkpoint",x,y+145,370,"start")
			button("main","Main menu",x,y+216,370,"back")
		"confirm":
			heading("Begin again?")
			middle("A new game will replace your last checkpoint.",x,y-52,24)
			button("back","Keep checkpoint",x,y+68,376,"back")
			button("begin","Start new game",x,y+141,376,"start")
		"ending":
			heading(g.result.title,"EPILOGUE    /    29 MAY 1453")
			draw_texture_rect(LOGO,Rect2(x-67,y-133,134,134),false)
			middle("The Forgotten Oath",x,y+60,36,PAPER,SERIF)
			middle("24 objectives    /    %d of 8 memories    /    One of four fates"%g.data.found.size(),x,y+130,22,GOLD)
			button("main","Main menu",x,y+244,338,"back")

func cinema():
	draw_rect(Rect2(0,0,w,78),INK)
	draw_rect(Rect2(0,h-160,w,160),INK)
	var label="28 MAY   /   1453" if g.scene_kind=="intro" else g.step().chapter.to_upper()
	text(label,62,40,18,GOLD)
	if g.mode=="choice":
		middle("Choose your oath",c.x,h-124,23,GOLD,SERIF)
		for i in 2: button("choice"+str(i),g.step().options[i],c.x-252+504*i,h-61,462)
		return
	var line=g.line()
	middle(line[0].to_upper(),c.x,h-125,18,GOLD)
	paragraph(line[1],c.x,h-69,w-380,25)
	button("next","Next",w-94,h-66,132)
	button("skip","Skip",w-94,39,132,"start")
	text("%02d   /   %02d"%[g.cursor+1,g.messages.size()],58,h-62,17,SOFT)
	var t=g.section_time
	if t<0.24: draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.46*(1-t/0.24)))

func chart(p:Vector2,zoom:float,mini:bool):
	var player_pos:Vector3=g.hero.position
	var center=Vector2(player_pos.x,player_pos.z) if mini else [Vector2.ZERO,Vector2.ZERO,Vector2(92,0)][g.zone]
	if g.zone==0:
		for i in range(-2,3):
			for j in range(-2,3):
				var offset=(Vector2(i,j)*24-center)*zoom
				if mini and offset.length()>53: continue
				var box=Rect2(p+offset-Vector2.ONE*9*zoom,Vector2.ONE*18*zoom)
				draw_rect(box,Color("47545a"))
				draw_rect(box,Color("87918a"),false,1)
				if not mini:
					draw_rect(box.grow(-6),Color("647277"),false,1)
					middle("%dm"%g.city.height_at(i*24,j*24),box.get_center().x,box.get_center().y,16,SOFT)
	var markers=[]
	for q in g.SHOPS: markers.append([q,"shop",GOLD])
	for q in g.DOORS: markers.append([q,"door",PAPER])
	for i in g.secrets:
		if i not in g.data.found: markers.append([g.story.secrets[i].pos,"secret",TEAL])
	for a in g.watch.guards:
		if a.hp>0: markers.append([a.node.position,"enemy",RED])
	markers.append([g.waypoint(),"goal",GOLD])
	for marker in markers:
		var q=marker[0]
		if g.region(q)!=g.zone: continue
		var offset=(Vector2(q.x,q.z)-center)*zoom
		if mini and offset.length()>66 and marker[1]!="goal": continue
		var v=p+(offset.limit_length(65) if mini else offset)
		match marker[1]:
			"goal":
				diamond(v,10,INK,true)
				diamond(v,9,GOLD)
				diamond(v,4,GOLD,true)
			"enemy": draw_circle(v,3 if mini else 5,RED)
			_: pic(marker[1],v,9 if mini else 15,marker[2])
	var me=p+(Vector2(player_pos.x,player_pos.z)-center)*zoom
	var arrow=Vector2.UP.rotated(-g.yaw)
	draw_colored_polygon(PackedVector2Array([me+arrow*12,me+arrow.rotated(2.42)*10,me,me+arrow.rotated(-2.42)*10]),PAPER)

func city_map():
	var x=c.x-454
	var y=c.y
	text("THE CITY    /    1453",x,y-236,18,GOLD)
	text(["Constantinople","The cistern","East archive"][g.zone],x,y-178,38,PAPER,SERIF)
	text(g.step().title,x,y-100,29,GOLD,SERIF)
	paragraph(g.step().goal,x+190,y-43,386,21)
	for i in 4:
		var p=Vector2(x+12,y+27+i*45)
		pic(["shop","door","secret","map"][i],p,15,TEAL if i==2 else GOLD)
		text(["Market","Passage","Memory","North is up  ·  Roof heights in metres"][i],x+50,p.y,19)
	button("back","Return",x+146,y+247,286,"back")
	var at_map=Vector2(c.x+233,y)
	draw_rect(Rect2(at_map-Vector2.ONE*265,Vector2.ONE*530),Color("132934"))
	draw_rect(Rect2(at_map-Vector2.ONE*265,Vector2.ONE*530),GOLD,false,1)
	chart(at_map,[4.0,9.0,27.0][g.zone],false)

func touch_controls(edit=false):
	var o=origin if moving!=-1 else Vector2(181,h-164)
	var opacity=g.config.alpha
	draw_circle(o,83,Color(INK,opacity*0.42))
	draw_circle(o,81,Color(PAPER,opacity*0.61),false,2,true)
	draw_circle(o+axis*61,34,Color(GOLD,opacity*0.62))
	for id in buttons:
		var p=buttons[id]
		var r=radius(id)
		var symbol=id
		var active=id in captures.values()
		if not edit:
			symbol=context_action(id)
			if id=="jump":
				if g.motion.can_dive(): symbol="dive"
				elif g.motion.wall(g.motion.facing)>0: symbol="climb"
			active=active or (id=="use" and g.context!="") or (id=="sprint" and g.motion.sprint) or (id=="sneak" and g.motion.crouch) or symbol=="silent"
		var col=GOLD if active else PAPER
		draw_circle(p,r,Color(INK,opacity*0.81))
		draw_circle(p,r,Color(col,opacity),false,3 if active else 1.6,true)
		if active: draw_circle(p,r-6,Color(GOLD,opacity*0.32),false,1)
		pic(symbol,p,r*0.59,Color(col,opacity))

func markers():
	var cam=g.camera
	var point:Vector3=g.waypoint()
	var dist=point.distance_to(g.hero.position)
	point.y+=2.6+sin(g.time*2.7)*0.08
	var p:Vector2=cam.unproject_position(point)
	if cam.is_position_behind(point): p=Vector2(48 if p.x>c.x else w-48,c.y)
	p=p.clamp(Vector2(50,149),Vector2(w-50,h-126))
	if dist>4 or g.step().type not in ["boss","fight","rescue"]:
		diamond(p,20,DIM,true)
		diamond(p,17,GOLD)
		diamond(p,9,GOLD,true)
		if dist>3: middle("%d m"%ceili(dist),p.x,p.y+35,19,PAPER,SANS,true)
	for a in g.watch.guards:
		if not a.node.visible or a.hp<=0: continue
		point=a.node.position+Vector3.UP*2.25
		if cam.is_position_behind(point) or point.distance_to(g.hero.position)>16: continue
		p=cam.unproject_position(point)
		if a.boss and dist<14:
			middle("MASTER MARKOS" if a.variant else "CAPTAIN OF THE SCALES",c.x,100,17,PAPER,SANS,true)
			draw_rect(Rect2(c.x-139,118,278,10),INK)
			draw_rect(Rect2(c.x-137,120,274.0*a.hp/a.max,6),RED)
		elif a.meter>0 or a.objective:
			draw_rect(Rect2(p.x-31,p.y-4,62,8),INK)
			draw_rect(Rect2(p.x-30,p.y-3,60.0*a.hp/a.max,6),RED)
			if a.meter>0 and a.meter<1: draw_arc(p,20,-PI/2,-PI/2+TAU*a.meter,24,GOLD,4,true)
		if a.wind>0:
			var col=RED if a.red else GOLD
			draw_circle(p,16+32*a.wind,col,false,4,true)
			middle("DODGE" if a.red else "PARRY",p.x,p.y-61,20,col,SANS,true)
	if g.watch.sparks>0 and not cam.is_position_behind(g.watch.impact_point):
		p=cam.unproject_position(g.watch.impact_point)
		for i in 12:
			var v=Vector2.RIGHT.rotated(i*2.39)*(1-g.watch.sparks*4)
			draw_line(p+v*23,p+v*(49+i*3),Color(GOLD,g.watch.sparks*4),2,true)

func hud():
	var touch=device=="touch"
	if g.watch.invincible>0 and g.watch.pose=="hit":
		draw_rect(Rect2(Vector2.ZERO,size),Color(RED,0.16*g.watch.invincible))
	markers()
	draw_texture_rect(shade,Rect2(0,0,660,141),false,Color(INK,0.86))
	draw_texture_rect(LOGO,Rect2(25,26,74,74),false)
	for i in g.max_hp():
		draw_rect(Rect2(111+i*31,24,28,6),GOLD if i<g.data.hp else Color("624650"))
	text(g.step().title,109,61,28,PAPER,SERIF,0,true)
	text(g.step().goal,110,101,20,PAPER,SANS,0,true)
	var map_pos=Vector2(w-121,110)
	draw_circle(map_pos,82,DIM)
	draw_circle(map_pos,81,Color(GOLD,0.78),false,1.8,true)
	chart(map_pos,1.66,true)
	middle("N",map_pos.x,24,16,GOLD,SANS,true)
	hit(Rect2(map_pos-Vector2.ONE*80,Vector2.ONE*160),"map")
	tool("pause","pause",Vector2(w-259,55),27)
	tool("inventory","inventory",Vector2(w-332,55),27)
	var state=""
	if g.watch.alert>=1: state="PURSUIT"
	elif g.motion.hidden: state="HIDDEN"
	elif g.watch.blend: state="BLENDING"
	elif g.watch.alert>0: state="SUSPICION"
	if state!="":
		middle(state,c.x,52,19,RED if g.watch.alert>=1 else GOLD,SANS,true)
		if g.watch.alert>0: draw_line(Vector2(c.x-67,74),Vector2(c.x-67+134*g.watch.alert,74),RED,4)
	var msg=g.context
	if g.motion.can_dive(): msg="Dive" if touch else ("A   Dive" if device=="pad" else "SPACE   Dive")
	elif msg!="" and not touch: msg=("Y    " if device=="pad" else "E    ")+msg
	elif not g.watch.nearest(2.85,true).is_empty(): msg="Silent strike" if touch else ("RB   Silent strike" if device=="pad" else "F   Silent strike")
	elif g.motion.wall(g.motion.facing)>0.3 and g.motion.grounded: msg="Climb" if touch else ("A   Climb" if device=="pad" else "SPACE   Climb")
	if msg!="":
		var y=h-123
		draw_rect(Rect2(c.x-123,y-22,246,44),DIM)
		middle(msg,c.x,y,21,GOLD)
	if g.tip_time>0: middle(g.tip,c.x,h-188,21,PAPER,SANS,true)
	if touch: touch_controls()
	else:
		var hint="WASD  Move     /     Shift  Sprint     /     Space  Parkour     /     Right drag  Look     /     M  Map     /     P  Pause"
		if device=="pad": hint="L3  Sprint     /     A  Parkour     /     Y  Use     /     X  Strike     /     B  Roll     /     LB  Parry"
		elif g.watch.alert>0 or g.index>0: hint="E  Use     /     F  Silent strike     /     J  Strike     /     K  Parry     /     Q  Roll     /     C  Sneak     /     R  Lure     /     H  Heal"
		draw_rect(Rect2(0,h-54,w,54),Color(INK,0.74))
		middle(hint,c.x,h-28,18)
	if g.region_time>0: draw_rect(Rect2(Vector2.ZERO,size),Color(INK,g.region_time*2.3))
