"""Run in Blender 4.3. Local coordinates below use Godot's Y up and +Z forward."""
import bpy, math
from mathutils import Vector
from pathlib import Path
root = Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
navy, blue, edge, ink, black, steel, gold, lamp, glass, red, copper = (
    '304c76','45618a','7187a3','172038','090f20','93a2b5','eca330',
    'ffcf57','151e34','bb2446','ce7949')
verts, faces, colors = [], [], []
def face(points, color):
    n=len(verts)
    verts.extend((x,-z,y) for x,y,z in points)
    faces.append(tuple(range(n,n+len(points))))
    colors.extend([tuple(v/255 for v in bytes.fromhex(color))+(1,)]*len(points))

def ring(x,y,z,w,h,r=.02,plane='front',n=0):
    a,b=w/2,h/2
    r=min(r,a*.9,b*.9)
    points=[(-a+r,-b),(a-r,-b),(a,-b+r),(a,b-r),(a-r,b),(-a+r,b),(-a,b-r),(-a,-b+r)]
    if n: points=[(a*math.cos(i*math.tau/n),b*math.sin(i*math.tau/n)) for i in range(n)]
    def orient(u,v,d):
        if plane=='top': return (u,d,-v)
        if plane=='right': return (d,v,-u)
        if plane=='left': return (-d,v,u)
        if plane=='back': return (-u,v,-d)
        return (u,v,d)
    return [orient(x+u,y+v,z) for u,v in points]

def join(a,b,c):
    for i in range(len(a)):
        face([a[i-1],a[i],b[i],b[i-1]],c)

def slab(x,y,z,w,h,d,c,cut=.02,plane='front',n=0,bevel=.005):
    lip=min(bevel,d*.35,w*.12,h*.12)
    a=ring(x,y,z-d/2,w,h,cut,plane,n)
    b=ring(x,y,z+d/2-lip,w,h,cut,plane,n)
    e=ring(x,y,z+d/2,w-2*lip,h-2*lip,cut,plane,n)
    face(a[::-1],c)
    join(a,b,c)
    join(b,e,blue if c==navy else c)
    face(e,c)

def socket(x,y,plane):
    slab(x,y,.491,.204,.204,.01,ink,.014,plane)
    slab(x,y,.497,.175,.175,.003,black,.01,plane)
    for s in (-1,1):
        for t in (-1,1):
            slab(x+s*.055,y+t*.069,.499,.04,.011,.002,lamp,.002,plane)
            slab(x+s*.069,y+t*.055,.499,.011,.04,.002,lamp,.002,plane)

def shell(length=1,top=False):
    # A lip and a deep dark back wall leave room for recessed hardware.
    for plane in ['front','back','right','left','top','bottom']:
        w=1 if plane in ('front','back') else length
        h=1
        if plane in ('top','bottom'): w,h=h,w
        z=length*.5 if plane in ('front','back') else .5
        def rim(W,H,Z,r):
            if plane=='bottom': return [(x,-y,-v) for x,y,v in ring(0,0,Z,W,H,r,'top')]
            return ring(0,0,Z,W,H,r,plane)
        a=rim(w,h,z-.034,.04)
        b=rim(w-.068,h-.068,z-.01,.024)
        join(a,b,navy)
        if plane=='front' or (plane=='top' and top):
            hole=rim(w-.17,h-.17,z-.01,.055)
            join(b,hole,navy)
            bottom=rim(w-.2,h-.2,z-.132,.05)
            join(hole,bottom,ink)
            face(bottom,black)
        else:
            face(b,navy)
            if plane=='bottom': continue
            if plane=='back' and length>1: continue
            for i in range(length if plane!='back' else 1):
                k=i-(length-1)/2
                socket(k if plane in ('left','right') else 0,k if plane=='top' else 0,plane)
    # Seal corners behind the chamfers.
    slab(0,-.058 if top else 0,-.056,.963,.846 if top else .963,length-.15,ink,.025)

def save(name,index):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    attr=mesh.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='POINT')
    for entry,c in zip(attr.data,colors): entry.color_srgb=c
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(paint)
    obj.location=((index%4-1.5)*1.45,(index//4)*2.3,0)
    verts.clear(); faces.clear(); colors.clear()

paint=bpy.data.materials.new('Drydock enamel')
paint.use_nodes=True
nodes=paint.node_tree.nodes
attr=nodes.new('ShaderNodeVertexColor')
attr.layer_name='Color'
paint.node_tree.links.new(attr.outputs[0],nodes.get('Principled BSDF').inputs['Base Color'])
shell()
slab(0,.087,.413,.806,.603,.063,glass,.05)
slab(0,-.307,.436,.807,.213,.102,navy)
for s in (-1,1):
    slab(.316*s,-.303,.487,.147,.103,.014,ink)
    slab(.316*s,-.303,.496,.107,.062,.007,lamp)
for i in range(4):
    x=-.235+i*.121
    face([(x,-.41,.489),(x+.064,-.41,.489),(x+.19,-.202,.489),(x+.126,-.202,.489)],gold)
for x,w in [(-.375,.025),(-.326,.079),(.132,.022)]:
    face([(x,-.18,.446),(x+w,-.18,.446),(x+w+.22,.378,.446),(x+.22,.378,.446)],blue)
save('Cockpit',0)
shell()
slab(0,0,.405,.792,.792,.068,ink,.076)
slab(0,0,.45,.746,.746,.081,navy,.07,bevel=.035)
for s in (-1,1):
    slab(.238*s,-.238,.49,.144,.097,.012,black)
    slab(.238*s,-.254,.497,.1,.028,.005,lamp)
save('Cargo',1)
shell(top=True)
slab(0,0,.424,.764,.764,.11,navy,.07,bevel=.036)
for i in range(9): slab((i-4)*.083,.066,.436,.044,.566,.112,blue,.01,'top')
slab(0,-.308,.466,.681,.064,.038,lamp,.01,'top')
for i in range(3):
    a=i*math.tau/3
    face([(math.cos(a+t)*r,math.sin(a+t)*r,.482) for t,r in [(0,.072),(0,.19),(.5,.19),(1,.19),(1,.072)]],gold)
slab(0,0,.482,.088,.088,.006,gold,n=16)
save('Reactor',2)
shell()
for y in (-.26,0,.26):
    slab(0,y,.42,.722,.148,.041,gold)
    slab(0,y,.45,.666,.088,.021,lamp)
    slab(0,y+.092,.449,.781,.067,.091,blue,.015,bevel=.022)
save('Engine',3)
shell()
for x in (-.19,.19):
    for z,r,c in [(.414,.36,ink),(.458,.302,steel),(.477,.258,black),(.483,.17,ink),(.489,.14,black)]:
        slab(x,.038,z,r,r,.018,c,n=20)
for i in (-1,1): slab(.067*i,-.259,.45,.082,.062,.028,gold)
save('Autocannon',4)
shell()
for x in (-.2,.2):
    for y in (-.2,.2):
        for z,r,c in [(.398,.395,blue),(.436,.355,ink),(.452,.307,black),(.468,.119,copper),(.48,.07,gold)]:
            slab(x,y,z,r,r,.022,c,n=20)
save('Missiles',5)
shell(2,True)
for s in (-1,1):
    slab(s*.213,0,.928,.347,.769,.121,ink,.044,bevel=.042)
    slab(s*.123,0,.426,.12,1.74,.122,steel,.015,'top')
slab(0,0,.911,.065,.749,.043,lamp)
save('Railgun',6)
shell(2,True)
for i in range(12): slab(0,(i-5.5)*.14,.425,.692,.062,.112,blue,.01,'top')
for z,r,c in [(.89,.826,steel),(.917,.764,ink),(.934,.646,copper),(.951,.577,black),(.963,.481,red)]:
    slab(0,0,z,r,r,.02,c,n=8)
lens=ring(0,0,.974,.47,.47,n=8)
for i in range(8): face([lens[i-1],lens[i],(.035,-.046,.997)],['871633','e65063','ff9189','c93455','731731','951933','f8586a','b92349'][i])
save('Beam',7)
for y,w,h,c in [(-.034,.224,.074,ink),(-.138,.11,.152,steel),(-.205,.164,.05,gold),(-.253,.315,.07,navy),(-.296,.344,.036,black)]:
    slab(0,y,0,w,h,w,c,.013)
save('Leg',8)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='VERTEX'
        area.spaces.active.region_3d.view_location=(0,1.4,0)
        area.spaces.active.region_3d.view_distance=10
bpy.ops.wm.save_as_mainfile(filepath=str(root/'docs/blender/Drydock.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'art/drydock/modules.glb'),export_format='GLB',export_yup=True,export_cameras=False)
