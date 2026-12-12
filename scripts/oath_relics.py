"""Rebuild from astra-env with python scripts/oath_relics.py."""
from pathlib import Path
from math import *
import subprocess as sp
import random as R
import numpy as np
from PIL import Image, ImageDraw, ImageOps
from tempfile import TemporaryDirectory

root=Path(__file__).resolve().parents[1]
dest=root/'projects/oath/relics'
tmp=TemporaryDirectory()
work=Path(tmp.name)
R.seed(1453)
def run(*args,code=''):
    sp.run(args,cwd=work,input=code.encode(),check=True)

run('sculta','eval','--out','urn.glb','-',code='urn = revolve([(0,0),(.21,0),(.22,.04),(.19,.07),(.36,.44),(.38,.57),(.36,.68),(.29,.77),(.17,.84),(.16,.91),(.2,.94),(.2,.98),(.13,.98),(.13,.85),(.31,.67),(.31,.48),(.15,.13),(0,.13)],segs=20)')
run('hullyeah','eval','-e','m = load("urn.glb") | weld() | fix_normals() | decompose(max_hulls=4) | physics()','--obj','urn.obj','--glb','fired.glb','--tscn',root/'scripts/oath_relics_hull.tscn')
run('jolteon','render','fired.glb','--backend','cpu','--mode','fast','--out','preview.png')
urn_v,urn_f=[],[]
for line in (work/'urn.obj').read_text().splitlines():
    k,*a=line.split()
    if k=='v':
        x,z,y=map(float,a)
        urn_v.append([x,y,-z])
    if k=='f': urn_f.append([int(i)-1 for i in a])

for name,key in [('wall','old_stone_wall_02'),('wood','wood_floor_worn'),('road','cobblestone_floor_04'),('reed','thatch_roof_angled')]:
    path=root/'assets/polyhaven/textures'/key
    t=Image.open(next(path.glob('*diff*'))).resize((512,512)).convert('L')
    t=ImageOps.autocontrast(t,cutoff=1).point(lambda x:85+x*.66)
    t.convert('RGB').save(dest/(name+'.jpg'),quality=90)

# Knot border and stepped lozenges in three inks on madder wool.
t=Image.new('RGB',(256,512),'#a12c27')
d=ImageDraw.Draw(t)
for i,col in enumerate(('e4ba63','242036','32636b','17192e','d09355')):
    j=i*5
    d.rectangle((j,j,255-j,511-j),outline='#'+col,width=3)
def knot(x,y,n):
    for r,c in zip((1,.78,.62,.48,.29,.15),('f5c379','202338','206167','dd8549','faf1bb','5e2338')):
        a=int(r*n)
        d.polygon([(x-a,y),(x,y+a),(x+a,y),(x,y-a)],fill='#'+c)
for y in range(64,490,128):
    knot(128,y,36)
    for x in (48,208): knot(x,y,22)
for y in range(128,500,128):
    knot(128,y,76)
    for x in (12,244): knot(x,y,11)
t=Image.blend(t,Image.effect_noise(t.size,50).convert('RGB'),.15)
t.save(dest/'silk.jpg',quality=93)

V=np.array
P=pi
gold='dfaa4a'; oak='69402c'; dark='311f21'; brass='a57032'; cream='f4d398'
red='a33731'; teal='1b666b'; fire='ffb549'; stone='807468'; white='ffffff'
groups={}
def emit(verts,faces,col,mat='',uv=None):
    v=V(verts)[faces]
    n=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])
    n/=np.linalg.norm(n,axis=1)[:,None]
    a=np.empty((len(v),3,11),np.float32)
    a[:,:,:3]=v
    a[:,:,3:6]=n[:,None,:]
    a[:,:,6:9]=V(list(bytes.fromhex(col)))/255
    a[:,:,9:]=0 if uv is None else uv
    groups.setdefault(mat or 'paint',[]).append(a[:,::-1])

def save(name):
    for mat,data in groups.items():
        np.concatenate(data).tofile(work/f'{name}.{mat}.bin')
    groups.clear()

def rot(axis,angle):
    m=np.eye(3)
    i,j=(axis+1)%3,(axis+2)%3
    m[i,i]=m[j,j]=cos(angle)
    m[i,j]=-sin(angle)
    m[j,i]=sin(angle)
    return m

def box(x,y,z,w,h,b,c,mat='',a=0,axis=2,rep=1):
    s=V([w,h,b])
    corners=V([[i,j,k] for i in (-1,1) for j in (-1,1) for k in (-1,1)])*.5
    f=[]
    uv=[]
    for q in ([0,1,3,2],[5,4,6,7],[1,0,4,5],[2,3,7,6],[4,0,2,6],[1,5,7,3]):
        l,m,r,o=q
        f.extend([[l,m,r],[l,r,o]])
        u,v=(1,1) if mat in ('silk','reed') else (abs((corners[l]-corners[i])@s)/rep for i in (m,o))
        uv.extend([[(0,v),(u,v),(u,0)],[(0,v),(u,0),(0,0)]])
    emit(corners*s@rot(axis,a).T+[x,y,z],f,c,mat,uv)

def cyl(x,y,z,r,h,c,mat='',n=12,axis=1,top=None):
    p,f=[],[]
    for i in range(n):
        a=2*P*i/n
        for rad,dy in [(r,-h/2),(r if top is None else top,h/2)]:
            p.append([cos(a)*rad,dy,sin(a)*rad])
        j=i*2;k=(j+2)%(2*n)
        f.extend([[j,j+1,k],[k,j+1,k+1]])
        if 0<i<n-1:f.extend([[0,j,k],[1,k+1,j+1]])
    emit(V(p)@rot(0 if axis==2 else 2,[ -P/2,0,P/2][axis]).T+[x,y,z],f,c,mat)

def arc(x,y,z,r,w,b,c,angle=P,count=19,mat='',axis=2):
    for i in range(count):
        a=(i+.5)*angle/count
        dx=r*cos(a)
        breadth=(r+w*.45)*2*tan(angle/(2*count))
        box(x+(dx if axis==2 else 0),y+r*sin(a),z+(dx if axis==0 else 0),
            w if axis==2 else b,breadth,b if axis==2 else w,c if isinstance(c,str) else c[i%len(c)],mat,a if axis==2 else -a,axis)

def urn(x,z,s,c):
    emit(V(urn_v)*s+[x,0,z],urn_f,c)
    for y,r,h,col in [(.59,.384,.055,cream),(.66,.375,.024,dark),(.52,.38,.02,dark),(.903,.176,.032,gold)]:
        cyl(x,s*y,z,s*r,s*h,col,n=20)
    for sign in (-1,1):
        arc(x+sign*s*.253,.78*s,z,.101*s,.048*s,.055*s,c,2*P,10)
urn(.44,.45,1,'bd5732')
urn(.48,-.44,.78,'e3894e')
for z in (-.48,.46):
    box(-.48,.43,z,.91,.85,.89,'b68755','wood')
    for side in (-1,1):
        for y in (.09,.77):
            box(-.48,y,z+.45*side,.94,.12,.07,oak)
            box(-.48+.46*side,y,z,.06,.12,.94,oak)
        box(-.48,.44,z+.46*side,.12,1.04,.055,oak,a=.87)
        box(-.48+.32*side,.865,z,.08,.04,.89,brass)
save('vault')

for i in (-1,1):
    for j in range(5):
        box(i*1.17,.23+j*.455,0,.4,.45,.59,('99816b','b99873')[j%2])
    for y,h,w,c in [(.13,.26,.62,dark),(.31,.07,.53,gold),(2.21,.2,.58,oak),(2.34,.08,.59,gold)]:
        box(i*1.17,y,0,w,h,w+.14,c)
    for j in range(5):
        x=i*(.1+j*.2)
        h=2.3+sqrt(1-x*x)
        box(x,h/2,0,.194,h,.24,'643627','wood')
    for y in (.47,1.7,2.38):
        box(0,y,i*.147,2,.105,.06,dark)
        for x in range(-4,5):cyl(x*.205,y,i*.184,.027,.035,gold,axis=2,n=6)
    for x in (-.28,.28):
        box(x,1.21,.19*i,.23,.23,.09,brass,a=P/4)
        arc(x,1.1,.25*i,.103,.034,.04,gold,2*P,12)
    box(0,2.51,.167*i,.5,.5,.075,gold,a=P/4)
    box(0,2.51,.22*i,.38,.38,.06,teal,a=P/4)
    for a in range(4):box(0,2.51,.26*i,.042,.457,.03,fire,'lit',a*P/4)
arc(0,2.3,0,1.18,.39,.61,['bda47d','926b55'])
arc(0,2.3,0,1,.057,.69,gold)
arc(0,2.3,0,1.39,.06,.68,oak)
box(0,3.54,0,.34,.45,.79,brass)
save('door')

for i in (-1,1):
    z=i*.96
    arc(0,.56,z,.48,.13,.14,oak,2*P,20)
    arc(0,.56,z,.544,.037,.155,dark,2*P,20)
    for k in range(5):box(0,.56,z,.93,.062,.07,'af7341',a=k*P/5)
    cyl(0,.56,z,.123,.36,brass,axis=2)
    for k in range(3):
        box(0,.51+k*.176,i*(.73+.05*k),2.84,.154,.075,'b88754','wood')
        box(1.37*i,.51+k*.176,0,.08,.154,1.54,'b88754','wood')
    for x in (-1.33,-.55,.55,1.33):box(x,.69,i*.885,.08,.76,.072,oak)
box(0,.45,0,2.77,.18,1.58,oak)
for i in range(77):
    x,z=R.uniform(-1.26,1.26),R.uniform(-.68,.68)
    box(x,.98-.16*x*x-.48*z*z,z,.56,.52,.45,R.choice(['ffbf45','ffdb68','ffe687']),'reed',R.uniform(-.64,.64))
for i in range(230):
    x,z=R.uniform(-1.4,1.4),R.uniform(-.82,.82)
    box(x,1.28-.16*x*x-.48*z*z,z,.028,.38,.028,R.choice([cream,'f9c356','da8b2f']),a=R.uniform(-1.56,1.56))
save('hay')

def lamp(x,y,z):
    cyl(x,y,z,.161,.465,fire,'lit',8)
    for s in (-1,1):cyl(x,y+.28*s,z,.244 if s>0 else .094,.14,brass,n=8,top=.094 if s>0 else .244)
    for k in range(4):box(x+.164*cos(k*P/2),y,z+.164*sin(k*P/2),.034,.46,.034,dark)

for i in (-1,1):
    for j in (-1,1):
        cyl(i*1.79,1.35-.1*j,j*.97,.081,2.7-.2*j,oak)
        cyl(i*1.79,2.73-.2*j,j*.97,.106,.235,gold,top=.025)
    box(0,2.53-i*.197,i*.97,3.85,.13,.11,oak)
    lamp(i*1.51,1.96,1.01)
for k in range(11):
    x=(k-5)*.381
    c=[red,cream,red,teal][k%4]
    box(x,2.54,0,.38,.07,2.86,c,a=.197,axis=0)
    for i in (-1,1):
        box(x,2.16 if i==1 else 2.71,1.395*i,.38,.21,.057,c)
        box(x,2.08 if i==1 else 2.63,1.395*i,.255,.255,.054,c,a=P/4)
        cyl(x,1.88 if i==1 else 2.43,1.395*i,.032,.13,gold)
for i in range(3):
    box((i-1)*1.12,1.61,-.94,1.08,2.11,.037,[white,'7edaff','f8bd68'][i],'silk')
box(0,.437,.46,3.49,.87,.94,'99633e','wood')
for i in range(4):
    x=(i-1.5)*.814
    c=[white,'7edaff','f8bd68',white][i]
    box(x,.553,.95,.785,.785,.05,c,'silk')
    box(x,.899,.47,.785,.062,.95,c,'silk')
    for j in range(1+i%3):
        cyl(x,1.045+j*.236,.28,.13,.765,[teal,red,brass][(i+j)%3],axis=0)
        for s in (-1,1):cyl(x+s*.29,1.045+j*.236,.28,.135,.045,gold,axis=0)
save('shop')

box(0,.397,0,1.32,.72,.81,'7f4632','wood')
for y in (.095,.62,.757):box(0,y,0,1.38,.074,.87,dark)
for x in (-.53,.53):
    box(x,.42,0,.105,.8,.886,brass)
    for z in (-.45,.45):
        for y in (.14,.43,.69):cyl(x,y,z,.034,.028,gold,axis=2)
for i in (-1,1):
    box(0,.53,i*.45,.195,.28,.067,gold)
    box(0,.55,i*.49,.048,.12,.03,dark)
box(0,.832,.01,.88,.036,.55,cream)
for z in (-.278,.278):
    cyl(0,.916,z,.089,1,cream,axis=0)
    for i in (-1,1):cyl(.52*i,.916,z,.059,.067,gold,axis=0)
for i in range(6):box(-.07,.853,(i-2.5)*.053,R.uniform(.37,.58),.005,.014,oak)
cyl(.287,.865,.06,.08,.034,red)
save('inspect')

for axis in (0,2):
    arc(0,1,0,.325,.043,.05,gold,2*P,24,axis=axis)
    for k in range(4):
        box(0,1,0,.074,.82,.074,fire,'lit',k*P/4,axis)
for y in (.66,1.34):cyl(0,y,0,.087,.09,gold)
cyl(0,.87,0,.014,.26,'28d5cd','lit',8,top=.19)
cyl(0,1.13,0,.19,.26,'28d5cd','lit',8,top=.014)
save('secret')

# Theodosius cistern: submerged side aisles, clear processional walk.
def room(w,l,h,c):
    for i in (-1,1):
        box(i*(w+.2),h/2,0,.4,h,2*l,c,'wall',rep=4)
        box(0,h/2,i*(l+.2),2*w+.8,h,.4,c,'wall',rep=4)
    box(0,h+.1,0,2*w,.2,2*l,c,'wall',rep=5)

room(16,25,9,'466267')
box(0,-.157,0,32,.2,50,'587479','road',rep=4)
box(0,-.087,0,5.6,.174,50,'879289','road',rep=3.8)
for i in (-1,1):
    box(i*9.4,-.023,0,13.2,.015,50,'22595d','water')
    for z in range(-24,25,2):
        box(i*2.7,.018,z,.285,.095,1.976,'6d7773')
        box(i*2.46,.008,z,.056,.014,1.679,'ad894e')
for z in range(-21,22,6):
    for x in (-12,-4,4,12):
        cyl(x,3,z,.485,6,'657275',top=.371)
        for y,r,h,c in [(.21,.84,.42,'394748'),(.54,.668,.25,'626962'),(.742,.54,.161,brass),(5.16,.452,.143,brass),(5.47,.56,.45,'657275'),(5.78,.74,.18,'938b77')]:
            cyl(x,y,z,r,h,c,n=8)
        box(x,5.96,z,1.57,.23,1.57,'4e595b')
        if x<12:
            for k in range(17):
                a=(k+.5)*P/17
                box(x+4*cos(a),6+2.42*sin(a),z,.61,.855,.94,['555f61','59676a','465455'][k%3],a=atan2(4*sin(a),2.42*cos(a)))
        if z<21:arc(x,6,z+3,2.88,.57,.95,['525e60','465557'],count=13,axis=0)
        if abs(x)==4:
            sx=x*.835
            lamp(sx,2.17,z)
            box(x*.91,1.82,z,.83,.09,.13,brass)
            for k in range(8):
                box(x,5.41,z,.089,.49,1.17,brass,a=k*P/8,axis=1)
    for k in range(8):
        a=P*k/4
        box(.66*cos(a),.012,z-.66*sin(a),.5,.018,.112,'b99c52',a=a,axis=1)
        box(1.11*cos(a),.013,z-1.11*sin(a),.151,.019,.151,'d8b15d','faded',a=a+P/4,axis=1)
save('cistern')

room(8,8,6.6,'e0b782')
box(0,-.1,0,16,.2,16,'ad754e','wood',rep=3.45)
box(0,.01,0,4,.02,8,white,'silk')
for i in (-1,1):
    for z in (-6,-3,0,3,6):
        x=i*7.93
        box(x,2.14,z,.10,4.28,2.94,dark)
        for s in (-1,1):box(i*7.66,2.14,z+1.414*s,.63,4.28,.135,oak)
        for j in range(7):
            y=.17+j*.657
            box(i*7.66,y,z,.72,.115,2.92,oak)
            box(i*7.295,y,z,.041,.045,2.79,brass)
            if j==6:continue
            for k in range(12):
                h=R.uniform(.265,.523)
                zz=z+(k-5.5)*.216
                if R.random()<.14:
                    for yy in (.18,.39):cyl(i*7.531,y+yy,zz,.101,.48,cream,axis=0,n=7)
                else:
                    box(i*7.53,y+.057+h/2,zz,.37,h,.185,R.choice([oak,teal,red,brass,'3a3232','633939']))
                    box(i*7.337,y+.154,zz,.021,.027,.169,gold)
        box(0,6.15,z,16,.62,.34,oak)
    for x in (-5.35,-2.62,0,2.62,5.35):
        box(x,3,7.89*i,.31,6,.31,oak)
        if not x:continue
        box(x,3.8,7.66*i,1.68,2.96,.14,'ffda97','lit')
        for j in range(-3,4):box(x+j*.254,3.8,7.55*i,.052,3,.093,oak)
        for y in (2.31,3.3,4.3,5.29):box(x,y,7.54*i,1.8,.079,.13,oak)
        box(x,5.6,7.42*i,2,.61,.21,red)
        box(x,5.34,7.42*i,2,.084,.24,gold)
    for z in (-3,3):
        x=3.79*i
        cyl(x,5.3,z,.026,1.81,brass)
        lamp(x,4.29,z)
        cyl(x,4.58,z,.42,.19,brass,top=.125)
save('archive')

# Bake once with Godot's own ArrayMesh serializer. Each surface is a material batch.
(work/'project.godot').write_text('config_version=5\n')
(work/'bake.gd').write_text('''extends SceneTree
func _init():
    var meshes = {}
    for f in DirAccess.get_files_at("res://"):
        if not f.ends_with(".bin"): continue
        var id = f.get_slice(".",0)
        if not meshes.has(id): meshes[id] = ArrayMesh.new()
        var m = meshes[id]
        var v = FileAccess.get_file_as_bytes("res://"+f).to_float32_array()
        var st = SurfaceTool.new()
        st.begin(Mesh.PRIMITIVE_TRIANGLES)
        for j in range(0,v.size(),11):
            st.set_normal(Vector3(v[j+3],v[j+4],v[j+5]))
            st.set_color(Color(v[j+6],v[j+7],v[j+8]))
            st.set_uv(Vector2(v[j+9],v[j+10]))
            st.add_vertex(Vector3(v[j],v[j+1],v[j+2]))
        st.index()
        st.commit(m)
        m.surface_set_name(m.get_surface_count()-1,f.get_slice(".",1))
    for id in meshes:
        print(id," ",meshes[id].get_aabb()," surfaces: ",meshes[id].get_surface_count())
        assert(ResourceSaver.save(meshes[id],"res://"+id+".res",ResourceSaver.FLAG_COMPRESS)==OK)
    quit()
''')
run('godot','--headless','--script','bake.gd')
for f in work.glob('*.res'):
    (dest/f.name).write_bytes(f.read_bytes())
