extends RefCounted

# Six repeatable silhouettes per mineral, shared by all streamed instances.
const COLORS = [Color("36ecee"), Color("ffa436"), Color("de80ff")]
var library = {}
var rng = RandomNumberGenerator.new()
var st = SurfaceTool.new()

func deposit(kind,style,n):
	var variant = abs(hash(n))%6
	var key = Vector3i(kind,style,variant)
	if not library.has(key):
		rng.seed = 473+variant*7+kind
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var color = COLORS[kind]
		var rock = Color("354360") if kind!=1 else Color("654048")
		if style==1:
			for j in 6:
				var p = Vector3(rng.randf_range(-.53,.53),-.06,rng.randf_range(-.26,.26))
				stone(p,rng.randf_range(.22,.39),rng.randf_range(.21,.39),rock,0)
			for j in (3 if kind==2 else 5):
				var x = (j-1)*.28 if kind==2 else (j-2)*.21
				var h = [.63,.42,.98][kind]*rng.randf_range(.78,1.2)-absf(x)*.34
				stone(Vector3(x,.09,rng.randf_range(-.14,.14)),.21,h,color,kind+1)
		else:
			for j in 9:
				var x = (j-4)*.185
				var z = .16*sin(x*5)+rng.randf_range(-.08,.08)
				stone(Vector3(x,-.055,z),.29,rng.randf_range(.18,.36),rock,0)
				stone(Vector3(x,.08,z+.09),.125,rng.randf_range(.16,.34),color,2)
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		st.set_material(mat)
		library[key] = st.commit()
		st.clear()
	var m = MeshInstance3D.new()
	m.mesh = library[key]
	return m

func tri(a,b,c,color):
	st.set_color(color)
	for v in [a,b,c]: st.add_vertex(v)

func stone(p,r,h,c,shape):
	var count = 5 if shape==3 else 7
	var shift = Vector3(p.x*.51,0,rng.randf_range(-.11,.11))
	var foot = []
	var rim = []
	for j in count:
		var angle = TAU*j/count
		var v = Vector3(cos(angle),0,sin(angle)*.79)*r*rng.randf_range(.78,1.2)
		foot.append(p+v)
		rim.append(p+shift+v*(.86 if shape else .62)+Vector3.UP*h*(.64 if shape==3 else .79))
	for j in count:
		var k = (j+1)%count
		var shade = c.darkened(rng.randf_range(.12,.51))
		tri(foot[j],foot[k],rim[k],shade)
		tri(foot[j],rim[k],rim[j],shade)
		tri(rim[j],rim[k],p+shift*1.35+Vector3.UP*h,c.lightened(rng.randf_range(.04,.46)))
