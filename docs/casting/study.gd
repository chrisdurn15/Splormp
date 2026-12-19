extends SceneTree
const I = "151b30"
const W = "ffefc9"
const A = "f75224"
const B = "485776"
const L = "5bfff4"
const Y = "ffb425"
const R = "ff3056"
const G = "8ba864"
var game
var root3
var mats = {}
var body
var names = ["CURRENT","CURRENT  /  LARGE","LUNAR SURVEY","FREIGHT DIVISION","ORBITAL DINER","BLACK ARROW","DEEP DIVER","IRON MULE"]

func _initialize(): call_deferred("run")

func group(x,y,z,yaw=0.):
	body=Node3D.new()
	root3.add_child(body)
	body.position=Vector3(x,y,z)
	body.rotation.y=yaw

func piece(shape,p,d,c,rot=Vector3.ZERO):
	var m=MeshInstance3D.new()
	body.add_child(m)
	m.mesh=shape
	m.position=p
	m.scale=d
	m.rotation_degrees=rot
	if not mats.has(c):
		var mat=ShaderMaterial.new()
		mat.shader=load("res://cel.gdshader")
		mat.set_shader_parameter("tint",Color(c))
		mat.set_shader_parameter("hull",true)
		mats[c]=mat
	m.material_override=mats[c]
	return m

func box(x,y,z,w,h,d,c,tilt=0.):
	return piece(BoxMesh.new(),Vector3(x,y,z),Vector3(w,h,d),c,Vector3(0,0,tilt))

func egg(x,y,z,w,h,d,c):
	var m=SphereMesh.new()
	m.radial_segments=18
	m.rings=9
	return piece(m,Vector3(x,y,z),Vector3(w,h,d),c)

func cone(x,y,z,w,h,d,c,r=1.,pitch=0.,sides=12):
	var m=CylinderMesh.new()
	m.radial_segments=sides
	m.top_radius=.5*r
	m.height=1
	return piece(m,Vector3(x,y,z),Vector3(w,h,d),c,Vector3(pitch,0,0))

func rod(a,b,w,c):
	var m=box(0,0,0,w,w,a.distance_to(b),c)
	m.position=(a+b)*.5
	m.look_at(body.to_global(b),Vector3.UP if absf((b-a).normalized().y)<.99 else Vector3.FORWARD)
	return m

func shadow(w,d):
	var obj=Node3D.new()
	body.add_child(obj)
	game.Actor.shadow(obj,.5)
	obj.scale=Vector3(w,1,d)

func ship(k):
	group(-2.01,0,-.48,-.76)
	shadow(3.6,2.9)
	if k==2:
		cone(0,.55,0,1.99,.59,1.87,Y,.92,0,8)
		cone(0,.89,0,2,.12,2,I,1,0,8)
		cone(0,1.34,0,1.86,.85,1.67,W,.68,0,8)
		cone(0,1.8,0,1.28,.14,1.18,B,1,0,8)
		for s in [-1,1]:
			box(.34*s,1.52,.626,.49,.34,.22,I,12*s)
			box(.34*s,1.57,.75,.31,.075,.045,L,12*s)
			cone(.94*s,1.13,-.06,.46,.85,.46,B,.86)
			for j in [-1,1]:
				rod(Vector3(.64*s,.81,.6*j),Vector3(1.33*s,.1,1.15*j),.105,W)
				rod(Vector3(.51*s,.38,.91*j),Vector3(1.33*s,.1,1.15*j),.064,B)
				cone(s*1.33,.07,j*1.15,.55,.14,.55,Y,.72)
		for i in 5: box(0,.12+i*.15,1.24-i*.07,.52,.055,.12,B)
		rod(Vector3(.2,1.8,0),Vector3(.2,2.25,0),.078,I)
		cone(.2,2.27,0,.23,.27,.23,W,3,33)
		rod(Vector3(-.55,1.8,0),Vector3(-.55,2.65,0),.04,I)
		egg(-.55,2.66,0,.12,.12,.12,R)
	elif k==3:
		box(0,.67,0,1.79,.94,3.25,I)
		box(0,1,1.02,1.72,.94,1.18,Y)
		box(0,1.18,1.63,1.43,.48,.15,I)
		box(0,1.28,1.71,1.29,.11,.03,L)
		box(0,1.22,1.72,.09,.45,.03,Y)
		for j in 7:
			box(0,1.19,.32-j*.3,1.55,.31,.21,A)
		for s in [-1,1]:
			box(.57*s,.76,1.63,.31,.18,.16,W)
			box(.67*s,1.44,-.67,.12,.1,2.13,B)
			box(1.16*s,.79,0,.71,.55,2.48,Y)
			for j in [-1,1]:
				cone(1.47*s,.71,j,1.05,.68,1.05,B)
				cone(1.47*s,1.05,j,1.02,.18,1.02,W)
				cone(1.47*s,1.15,j,.78,.07,.78,I)
				cone(1.47*s,1.19,j,.37,.09,.37,L)
				cone(1.47*s,.25,j,.71,.35,.71,I)
			for t in 4: box(1.52*s,.88,t*.17-.25,.055,.32,.08,I)
	elif k==4:
		egg(0,.71,0,3.95,.78,3.95,"4a9eac")
		cone(0,.8,0,4.03,.13,4.03,I,1,0,32)
		cone(0,1,0,3.94,.32,3.94,W,.5,0,32)
		egg(0,1.21,0,1.98,1.55,1.98,"115779")
		egg(.28,1.54,.45,1.03,.62,.81,"28d0dc")
		egg(.38,1.69,.59,.45,.29,.45,W)
		for j in 16:
			egg(sin(j*PI/8)*2,.79,cos(j*PI/8)*2,.19,.12,.19,A if j%2 else L)
		for j in 3:
			var a=TAU*j/3
			rod(Vector3(0,.64,0),Vector3(sin(a)*1.32,.09,cos(a)*1.32),.18,B)
			egg(sin(a)*1.32,.1,cos(a)*1.32,.52,.24,.51,A)
	elif k==5:
		cone(0,.62,0,1.33,4.32,.85,"293453",.04,90,5)
		egg(0,.87,.18,.81,.55,1.95,I)
		egg(0,.98,.35,.6,.4,1.32,"f0653b")
		for s in [-1,1]:
			rod(Vector3(.21*s,.62,1.45),Vector3(2.11*s,.57,-1.38),.29,B)
			rod(Vector3(.16*s,.62,.83),Vector3(1.8*s,.57,-1.34),.4,I)
			box(.97*s,.55,-1.12,1.82,.19,.65,"31405e")
			cone(.79*s,.58,-.66,.64,2,.55,B,.55,90,6)
			cone(.79*s,.58,-1.69,.56,.16,.48,L,1,90,6)
			box(.82*s,1.03,-1.37,.14,1.11,.69,I,-25*s)
			box(1.03*s,1.46,-1.37,.16,.17,.7,A,-25*s)
			box(1.86*s,.61,-1.2,.12,.14,1.22,A)
			box(.68*s,.26,-.31,.21,.52,.47,I)
	elif k==6:
		egg(0,1,0,2.53,2.15,2.99,"ec592b")
		egg(0,1.15,.89,2.3,1.8,1.57,W)
		egg(0,1.24,1.07,2.12,1.52,1.52,"173551")
		egg(.14,1.57,1.22,1.51,.91,1.13,"286089")
		egg(.44,1.81,1.53,.53,.14,.28,L)
		for s in [-1,1]:
			cone(1.18*s,1,-.38,.79,1.76,.86,W,1,90)
			cone(1.18*s,1,.54,.73,.21,.8,Y,.83,90)
			cone(1.18*s,1,.67,.45,.1,.45,I,1,90)
			cone(1.18*s,1,.74,.25,.08,.25,L,1,90)
			box(.78*s,.14,0,.32,.22,2.4,B)
			for j in [-1,1]: rod(Vector3(.62*s,1,0),Vector3(.78*s,.16,j),.15,I)
		cone(0,2,0,.84,.22,.84,W)
		cone(0,2.31,0,.08,.53,.08,I)
		egg(0,2.58,0,.2,.2,.2,Y)
	elif k==7:
		box(0,1.12,0,1.93,.81,2.62,I)
		box(0,1.65,-.53,2.17,.64,1.84,G)
		box(0,1.58,.84,1.53,1.04,1.25,W)
		box(0,1.76,1.41,1.56,.44,.24,I)
		for s in [-1,1]:
			box(.36*s,1.76,1.55,.54,.14,.04,L)
			cone(s*.89,2.11,-1.06,.25,.74,.25,B)
			for j in [-1,1]:
				var knee=Vector3(s*1.82,1.06,j*1.25)
				var foot=Vector3(s*1.67,.12,j*1.62)
				rod(Vector3(s*.74,1.26,j*.65),knee,.51,G)
				rod(knee,foot,.33,B)
				egg(knee.x,knee.y,knee.z,.63,.66,.66,Y)
				box(foot.x,.14,foot.z,.64,.27,.82,I)
		for j in 6: box(0,1.99,-1.18+j*.21,1.21,.05,.096,I)

func pilot(k):
	group(1.05,0,.81,.48)
	shadow(1.,.72)
	var c=[W,Y,"39acb2",B,A,G][k-2]
	var t=[Y,I,R,A,W,Y][k-2]
	var wide=1.26 if k==7 else 1.
	for s in [-1,1]:
		var x=.16*s*wide
		cone(x,.27,0,.23,.46,.27,c)
		egg(x,.1,.04,.31,.23,.4,I)
		cone(x,.22,0,.26,.08,.3,t)
		egg(.36*s*wide,.81,0,.27,.34,.4,c)
		rod(Vector3(.36*s*wide,.81,0),Vector3(.4*s*wide,.51,.14),.17,B)
		egg(.4*s*wide,.49,.16,.22,.21,.25,I)
	box(0,.77,-.23,.59,.73,.3,B)
	box(0,.5,0,.56*wide,.19,.38,I)
	cone(0,.76,0,.53*wide,.45,.44,c,1.25)
	box(0,.76,.24,.35,.21,.06,I)
	box(.06,.79,.281,.15,.05,.025,L)
	if k in [2,6]:
		egg(0,1.24,0,.86,.81,.81,c)
		egg(0,1.26,.14,.79,.62,.71,I)
		egg(0,1.3,.18,.74,.53,.69,"e08823" if k==2 else "216d87")
		egg(.11,1.46,.4,.27,.09,.16,W)
		for s in [-1,1]: cone(.38*s,1.22,.04,.16,.29,.27,t)
	elif k==4:
		egg(0,1.26,0,1,.81,.87,W)
		egg(0,1.25,.21,.92,.67,.69,I)
		for s in [-1,1]: egg(.14*s,1.27,.55,.09,.19,.06,L)
		cone(0,1.78,0,.05,.3,.05,B)
		egg(0,1.97,0,.17,.17,.17,R)
	elif k==5:
		egg(0,1.2,0,.61,.64,.61,I)
		box(0,1.26,.26,.52,.08,.1,R)
		cone(0,.99,0,.83,.21,.68,A,.65)
		rod(Vector3(-.31,1.03,0),Vector3(-1,.71,-.32),.17,A)
	else:
		box(0,1.18,0,.62,.52,.53,I)
		box(0,1.27,.25,.51,.11,.09,L)
		box(0,1.47,0,.75,.21,.72,c)
		box(-.32,1.58,0,.055,.59,.06,I)
		box(0,1.07,.26,.32,.16,.11,c)
		for s in [-1,1]: box(.4*s*wide,.95,0,.29,.31,.51,t)
	if k in [3,5,7]:
		box(.39,.55,.42,.18,.22,.91,I)
		box(.39,.66,.47,.19,.11,.48,t)
		cone(.39,.56,.96,.1,.31,.1,B,1,90)
	if k==7: body.scale*=1.22

func enemy(k,x,z):
	group(x,0,z,-.85)
	shadow(.96,.64)
	if k in [2,6]:
		egg(0,.47,0,.76,.51,.73,"b32351" if k==2 else "34858e")
		for s in [-1,1]:
			egg(.13*s,.54,.31,.11,.14,.12,Y)
			for j in [-1,0,1]:
				var knee=Vector3(.51*s,.49,j*.38)
				rod(Vector3(0,.34,0),knee,.12,I)
				rod(knee,Vector3(.68*s,.04,j*.55),.097,B)
			if k==6: egg(.47*s,.48,.53,.33,.35,.39,A)
	elif k in [3,5]:
		egg(0,.79,0,.8,.57,.61,I)
		egg(0,.85,.25,.32,.26,.22,R)
		for s in [-1,1]:
			if k==3:
				cone(.47*s,.84,0,.41,.25,.45,A)
				cone(.47*s,.68,0,.31,.11,.33,L)
			else:
				rod(Vector3(.22*s,.83,0),Vector3(.59*s,1.25,-.27),.15,"973667")
				rod(Vector3(.31*s,.82,0),Vector3(.58*s,.32,.21),.12,R)
	else:
		egg(0,.77,0,.81,.86,.81,"e55c90" if k==4 else B)
		cone(0,.65,0,.92,.23,.92,I)
		egg(0,.65,.46,.24,.18,.13,Y)
		for j in 6:
			rod(Vector3(.29*cos(j),.58,.29*sin(j)),Vector3(.44*cos(j),.14,.44*sin(j)),.08,R if k==4 else I)

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.world_seed=721
	game.land(0)
	game.set_process(false)
	game.hud.hide()
	game.cam.size=9.5
	game.globe.position.y=-72.21
	for o in game.ores:
		if o.global_position.length()<4.4: o.hide()
	for o in game.globe.get_children():
		if o.has_meta("scatter") and o.global_position.length()<4.4: o.hide()
	game.home.position=Vector3(-2.01,72,-.48)
	game.pilot.position=Vector3(1.05,0,.81)
	game.pilot.rotation.y=.48
	var a=game.Actor.new().setup(game.world,"seeker")
	var b=game.Actor.new().setup(game.world,"seeker")
	a.position=Vector3(3.53,0,1.34)
	b.position=Vector3(2.8,0,-1.24)
	game.art_pass.style(a)
	game.art_pass.style(b)
	var layer=CanvasLayer.new()
	root.add_child(layer)
	var band=ColorRect.new()
	layer.add_child(band)
	band.color=Color("11172c")
	band.size=Vector2(960,51)
	band.position.y=489
	var lab=Label.new()
	layer.add_child(lab)
	lab.position=Vector2(24,502)
	lab.add_theme_font_size_override("font_size",18)
	lab.modulate=Color("ffedc6")
	var tag=Label.new()
	layer.add_child(tag)
	tag.position=Vector2(698,505)
	tag.text="S P L O R M P     /     R I M E"
	tag.modulate=Color("69e5db")
	for k in 8:
		if k==1: game.home.scale*=1.75
		if k>=2:
			for o in [game.home,game.pilot,a,b]: o.hide()
			root3=Node3D.new()
			game.world.add_child(root3)
			ship(k)
			pilot(k)
			enemy(k,3.53,1.34)
			enemy(k,2.8,-1.24)
		lab.text="0%d     /     %s"%[k,names[k]]
		for j in 4: await process_frame
		root.get_texture().get_image().save_png("user://set%d.png"%k)
		game.cam.size=16
		for j in 3: await process_frame
		root.get_texture().get_image().save_png("user://wide%d.png"%k)
		game.cam.size=9.5
		if k>=2: root3.queue_free()
	quit()
