"""Drydock pilot library. Each object origin is an animation pivot in exosuit.gd."""
from pathlib import Path
from math import sin,cos,tau
import bpy
from mathutils import Vector
root=Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
paint=bpy.data.materials.new('Enamel')
paint.use_nodes=True
attr=paint.node_tree.nodes.new('ShaderNodeVertexColor')
attr.layer_name='Color'
paint.node_tree.links.new(attr.outputs[0],paint.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
N,B,I,K,G,C,S,A,L,W='304f81 476d9e 18243b 101628 091327 c9793e 899eb3 ffa632 ffe19c b4c3cc'.split()
verts,faces,colors,wear=[],[],[],[]
def face(points,c,edge=False):
    i=len(verts)
    verts.extend((x,-z,y) for x,y,z in points)
    faces.append(tuple(range(i,i+len(points))))
    colors.extend([tuple(v/255 for v in bytes.fromhex(c))+(1,)]*len(points))
    wear.extend([(.022 if edge else .1,.5)]*len(points))
def save(name,x,y,z):
    mesh=bpy.data.meshes.new(style+name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    color=mesh.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='POINT')
    for entry,c in zip(color.data,colors): entry.color_srgb=c
    uv=mesh.uv_layers.new()
    for loop in mesh.loops: uv.data[loop.index].uv=wear[loop.vertex_index]
    obj=bpy.data.objects.new(mesh.name,mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(paint)
    obj.location=(x+(index-1.5)*1.2,-z,y)
    verts.clear(); faces.clear(); colors.clear(); wear.clear()

def shape(x,y,z,w,h,d,c,axis='y',n=8,cut=.14,taper=1,lean=0,lip=.012):
    # Stack beveled profiles along the local joint axis.
    def orient(u,v,q):
        if axis=='z': return (x+u,y+v,z+q)
        if axis=='x': return (x+q,y+v,z-u)
        return (x+u,y+q,z-v)
    if axis=='x': w,h,d=d,w,h
    if axis=='z': h,d=d,h
    lip=min(lip,h*.24,w*.21,d*.21)
    last=None
    for j,(height,inset) in enumerate([(-h/2,lip),(-h/2+lip,0),(h/2-lip,0),(h/2,lip)]):
        f=height/h+.5
        a=(w/2-inset)*(1+(taper-1)*f)
        b=d/2-inset
        r=min(a,b)*cut*2
        pts=[(-a+r,-b),(a-r,-b),(a,-b+r),(a,b-r),(a-r,b),(-a+r,b),(-a,b-r),(-a,-b+r)]
        if n!=8: pts=[(a*cos(tau*i/n),b*sin(tau*i/n)) for i in range(n)]
        row=[orient(u,v-lean*f,height) for u,v in pts]
        if last is None: face(row[::-1],c)
        else:
            for i in range(n):
                face([last[i-1],last[i],row[i],row[i-1]],B if c==N and j==3 else c,j!=2)
        last=row
    face(row,c)

def pivot(x,y,z,r,side):
    for offset,scale,c in [(0,1,K),(.012,.78,S),(.022,.51,I),(.028,.26,A)]:
        shape(x+offset*side,y,z,.024,r*scale,r*scale,c,'x',12)

def helmet(k):
    if k==0: # wraparound visor and projecting work light
        shape(0,0,-.01,.397,.346,.356,N,cut=.37,taper=.88,lip=.042)
        shape(0,.001,.077,.421,.218,.302,I,cut=.32,taper=1.04)
        shape(0,.006,.091,.413,.181,.303,G,cut=.35,taper=1.04)
        shape(0,.124,.087,.404,.056,.346,B,cut=.31,taper=.91)
        shape(0,.149,.166,.173,.066,.121,K)
        shape(0,.149,.23,.126,.036,.014,L)
        shape(0,-.119,.124,.23,.073,.173,N,taper=1.25)
        for i in [-1,0,1]: shape(.048*i,-.117,.212,.022,.028,.009,K)
        for s in [-1,1]: pivot(s*.192,.014,-.057,.16,s)
    if k==1: # swept crown, narrow chin, tall black face
        shape(0,-.018,.051,.23,.365,.286,N,taper=1.56,cut=.36,lean=-.123,lip=.042)
        shape(0,-.014,.156,.123,.282,.139,G,cut=.29,taper=2.12,lean=-.074)
        shape(0,.147,-.029,.064,.06,.347,A,lean=-.036)
        for s in [-1,1]:
            shape(s*.153,.02,-.042,.064,.23,.201,I,lean=-.078)
            shape(s*.171,.114,-.084,.038,.177,.087,B,taper=.52,lean=-.076)
            shape(s*.17,-.011,.053,.017,.086,.023,L,lean=-.03)
        shape(-.182,.226,-.138,.014,.242,.014,S)
        shape(-.182,.346,-.138,.024,.043,.024,A)
    if k==2: # armored brow and heavy respirator
        shape(0,-.021,0,.422,.289,.363,I,cut=.22)
        shape(0,.012,.147,.448,.105,.167,G,cut=.29)
        shape(0,.102,.035,.462,.113,.434,N,taper=.77,cut=.23,lip=.02)
        shape(0,.06,.231,.333,.027,.061,A)
        shape(0,-.092,.156,.242,.122,.197,N,taper=1.21)
        for j in [-1,0,1]: shape(0,-.09+j*.028,.256,.136,.015,.012,K)
        for s in [-1,1]:
            shape(s*.17,-.092,.136,.104,.134,.177,C,'z',12)
            shape(s*.17,-.092,.229,.089,.099,.027,K,'z',12)
            shape(s*.136,.148,.024,.046,.029,.253,B)
    if k==3: # deep glass pressure dome in a copper gasket
        shape(0,.007,-.05,.417,.426,.313,N,'z',20,lip=.065)
        for z,w,d,c in [(.075,.445,.103,I),(.126,.409,.039,C),(.144,.365,.034,A),(.16,.342,.035,K),(.185,.323,.074,G),(.223,.273,.042,G)]:
            shape(0,.011,z,w,w,d,c,'z',24,lip=.015)
        for s in [-1,1]:
            pivot(s*.211,.02,.004,.12,s)
            shape(s*.144,.158,.127,.049,.049,.047,L,'z',12)
    # Highlights are opaque facets on the sealed glass.
    z=[.244,.2,.232,.245][k]
    for x,w in [(-.068,.023),(-.034,.009)]:
        def pt(u,v):
            return (u,v,z-(v-.003)*.26 if k==1 else z)
        face([pt(x,.003),pt(x+w,.003),pt(x+w+.031,.036 if k==2 else .084),pt(x+.031,.036 if k==2 else .084)],'536988')
    save('Helmet',0,1.032,0)

def body(k):
    shape(0,.002,0,.334,.114,.221,I)
    shape(0,.138,0,.245,.208,.19,K)
    for j in range(3): shape(0,.062+j*.045,0,.269,.024,.218,S if j==0 else I)
    shape(0,.337,0,.318,.07,.273,C,n=16)
    width=[.375,.295,.421,.35][k]
    shape(0,.221,0,width,.224,.267,N,taper=1.23,cut=.27)
    shape(0,.223,.132,width*.78,.142,.081,B,taper=1.25)
    shape(0,.23,.179,.133,.073,.019,I)
    shape(0,.23,.194,.087,.022,.017,L)
    shape(0,.189,-.165,.245,.33,.121,K)
    if k==0:
        shape(0,.201,-.246,.278,.316,.11,N)
        for j in range(3): shape(0,.148+j*.052,-.305,.156,.025,.02,A)
    if k==1:
        shape(0,.22,-.199,.094,.392,.132,S)
        for s in [-1,1]:
            shape(s*.118,.218,-.207,.087,.44,.147,N,taper=.51,lean=-.101)
            shape(s*.118,.44,-.307,.052,.049,.097,A)
            shape(s*.198,.009,0,.078,.2,.154,N)
    if k==2:
        shape(0,.173,-.21,.435,.375,.229,N)
        for s in [-1,1]:
            shape(s*.164,.313,.102,.121,.142,.215,B)
            shape(s*.178,.019,.092,.118,.139,.139,I)
            for j in range(4): shape(s*.105,.102+j*.053,-.329,.134,.026,.021,K)
    if k==3:
        for s in [-1,1]:
            shape(s*.093,.218,-.238,.153,.451,.153,S,n=16,lip=.039)
            for j in [.091,.325]: shape(s*.093,j,-.238,.173,.059,.173,N,n=16)
            shape(s*.093,.213,-.238,.16,.032,.16,A,n=16)
    save('Chest',0,.49,0)

def limbs(k,s):
    tag='L' if s<0 else 'R'
    f=[1,.76,1.25,.93][k]
    shape(0,-.099,0,.123*f,.203,.141,I)
    shape(.049*s,-.083,0,.084*f,.158,.157,N,taper=1.24)
    shape(.092*s,-.096,0,.02,.154,.041,S)
    save(tag+'Thigh',.116*s,.49,0)
    shape(0,-.097,0,.107*f,.202,.12,I)
    shape(0,-.095,.04,.152*f,.154,.135,N,taper=1.16,cut=.24)
    shape(0,-.014,.097,.127*f,.102,.08,B,taper=1.23)
    pivot(s*.075*f,0,0,.079,s)
    shape(s*.072*f,-.123,-.048,.027,.151,.033,S)
    if k==2: shape(0,-.114,.114,.132,.038,.023,A)
    save(tag+'Shin',.116*s,.296,0)
    w=[.187,.15,.215,.205][k]
    shape(0,-.036,.036,w,.058,.294,K)
    shape(0,.016,.051,w,.103,.25,N,taper=.84,cut=.22)
    shape(0,.061,0,w*.9,.036,.168,A if k==3 else C)
    shape(0,-.005,.164,w*.88,.052,.046,S if k in (2,3) else I)
    save(tag+'Boot',.116*s,.065,0)
    shape(0,-.078,0,.112*f,.201,.124,I)
    shape(s*.057*f,-.097,0,.031,.163,.064,S)
    if k==0:
        shape(s*.041,.009,0,.206,.178,.237,N,taper=.85)
        shape(s*.046,.103,0,.077,.017,.175,A)
        pivot(s*.136,.008,0,.125,s)
    if k==1:
        shape(s*.023,.008,-.003,.138,.114,.185,N,taper=.7,lean=-.054)
        pivot(s*.083,0,0,.107,s)
    if k==2:
        shape(s*.092,.023,0,.261,.261,.318,N,taper=.93,cut=.24)
        shape(s*.106,.131,0,.228,.083,.29,B)
        for j in [-1,1]: shape(s*.126+j*.04,.177,0,.033,.014,.209,A)
        pivot(s*.218,.006,0,.157,s)
    if k==3:
        shape(s*.044,.006,0,.159,.208,.217,N,'x',16)
        pivot(s*.113,0,0,.163,s)
    save(tag+'UpperArm',s*.255,.761,0)
    shape(0,0,.112,.116*f,.115*f,.213,N,'z',12 if k==3 else 8)
    shape(0,0,.183,.128*f,.134*f,.044,A if k==0 else C,'z',12)
    shape(0,0,.22,.086,.079,.045,K)
    save(tag+'Forearm',s*.255,.606,0)
    shape(0,0,0,.105,.11,.119,I)
    shape(s*.039,0,0,.067,.094,.126,B)
    for j in [-1,0,1]: shape(0,-.032,.036*j,.114,.054,.028,K)
    save(tag+'Glove',s*.255,.606,.245)

for index,style in enumerate(['Prospector','Strider','Bulwark','Diver']):
    helmet(index)
    body(index)
    for side in [-1,1]: limbs(index,side)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='VERTEX'
        area.spaces.active.region_3d.view_location=(0,0,.6)
        area.spaces.active.region_3d.view_distance=4
bpy.ops.wm.save_as_mainfile(filepath=str(root/'docs/blender/Pilots.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(root/'art/drydock/pilots.glb'),export_format='GLB',export_yup=True)
