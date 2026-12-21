extends Node3D
# Local +Z is the firing direction. Each rigid piece is one draw call.
const NAVY = Color("34568d")
const BLUE = Color("5076af")
const FRAME = Color("141c31")
const RUBBER = Color("101425")
const METAL = Color("8796ab")
const COPPER = Color("d78342")
const LAMP = Color("ffb22b")
const GLASS = Color("080f21")

const STYLES = ["Drydock","Prospector","Strider","Bulwark","Diver"]
const PILOTS = preload("res://art/drydock/pilots.glb")
static var imported = {}
var sockets = {}
var originals = {}
var imported_paint = ShaderMaterial.new()
var torso = Node3D.new()
var rifle: MeshInstance3D
var legs = []
var knees = []
var boots = []
var arms = []
var gloves = []
var phase = 0.
var material = ShaderMaterial.new()
var surface = SurfaceTool.new()

func joint(parent, label, x, y, z):
	var node = Node3D.new()
	node.name = label
	parent.add_child(node)
	node.position = Vector3(x,y,z)
	return node

func begin():
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish(parent, label):
	var piece = MeshInstance3D.new()
	piece.name = label
	piece.mesh = surface.commit()
	piece.material_override = material
	parent.add_child(piece)
	surface.clear()
	return piece

func quad(a,b,c,d,color,wear=.1):
	var normal = (b-a).cross(c-a).normalized()
	for point in [a,b,c,a,c,d]:
		surface.set_uv(Vector2(wear,0))
		surface.set_color(color)
		surface.set_normal(normal)
		surface.add_vertex(point)

# Stack octagonal rings to cut the corners and bevel the armor edges.
func plate(x,y,z,w,h,d,color,cut=.018):
	var r = minf(cut,minf(w,d)*.32)
	var lip = minf(h*.24,r*.46)
	var prev = []
	for layer in 4:
		var inset = lip if layer in [0,3] else 0.
		var a = w*.5-inset
		var b = d*.5-inset
		var level = y+[-h*.5,-h*.5+lip,h*.5-lip,h*.5][layer]
		var ring = []
		for p in [Vector2(-a+r,b),Vector2(a-r,b),Vector2(a,b-r),Vector2(a,-b+r),Vector2(a-r,-b),Vector2(-a+r,-b),Vector2(-a,-b+r),Vector2(-a,b-r)]:
			ring.append(Vector3(x+p.x,level,z+p.y))
		for i in 8:
			var j = (i+1)%8
			if layer>0:
				var tint = color
				if layer==3 and color==NAVY: tint = BLUE
				quad(prev[i],prev[j],ring[j],ring[i],tint,.019 if layer!=2 else .1)
		if layer==0 or layer==3:
			if layer==0: ring.reverse()
			for i in [1,3,5]: quad(ring[0],ring[i],ring[i+1],ring[i+2],color)
			if layer==0: ring.reverse()
		prev = ring

func setup(parent,style=0):
	name = "DrydockPilot"
	parent.add_child(self)
	preload("res://actor.gd").shadow(self,.37)
	material.shader = preload("res://suit.gdshader")
	add_child(torso)
	torso.name = "Spine"
	torso.position.y = .49
	begin()
	plate(0,0,0,.33,.14,.24,FRAME)
	plate(0,.12,0,.27,.22,.21,RUBBER)
	plate(0,.22,0,.405,.235,.282,NAVY,.06)
	plate(0,.24,.144,.31,.13,.056,BLUE)
	plate(0,.24,.18,.14,.076,.03,FRAME)
	plate(0,.24,.2,.088,.029,.016,LAMP)
	plate(0,.08,.12,.11,.06,.04,COPPER)
	plate(0,.21,-.18,.29,.31,.14,FRAME)
	plate(0,.22,-.24,.22,.27,.075,NAVY)
	for i in 3: plate(0,.16+i*.05,-.28,.145,.021,.016,LAMP)
	plate(0,.346,0,.27,.072,.24,METAL)
	finish(torso,"Chest")
	begin()
	plate(0,0,0,.415,.356,.36,NAVY,.075)
	plate(0,.006,.102,.426,.245,.23,FRAME,.065)
	plate(0,.012,.14,.391,.193,.184,GLASS,.055)
	for offset in [-.105,-.064]:
		var corner = Vector3(offset,-.067,.233)
		var slant = Vector3(.07,.155,0)
		var width = Vector3(.027 if offset<-.1 else .009,0,0)
		quad(corner,corner+width,corner+width+slant,corner+slant,Color("435373"))
	plate(0,.132,.138,.433,.05,.186,BLUE,.047)
	plate(0,-.115,.181,.235,.047,.075,NAVY)
	plate(.073,.18,.015,.077,.022,.261,LAMP)
	for s in [-1,1]:
		plate(s*.207,0,-.024,.06,.186,.164,FRAME)
		plate(s*.237,0,-.024,.027,.113,.109,COPPER)
		plate(s*.249,.01,-.023,.014,.064,.05,LAMP)
	finish(torso,"Helmet").position.y = .542
	for s in [-1,1]:
		build_leg(s)
		build_arm(s)
	build_rifle()
	sockets = {"Chest":torso.get_node("Chest"),"Helmet":torso.get_node("Helmet")}
	for i in 2:
		var side = "L" if i==0 else "R"
		sockets[side+"Thigh"] = legs[i].get_node("Thigh")
		sockets[side+"Shin"] = knees[i].get_node("Shin")
		sockets[side+"Boot"] = boots[i]
		sockets[side+"UpperArm"] = arms[i].get_parent().get_node("UpperArm")
		sockets[side+"Forearm"] = arms[i]
		sockets[side+"Glove"] = gloves[i]
	for key in sockets: originals[key] = sockets[key].mesh
	imported_paint.shader = material.shader
	imported_paint.set_shader_parameter("from_blender",true)
	equip(style)
	brace(0.)
	return self

# Swap only the meshes. Animation pivots, inventory and recoil stay on the same rig.
func equip(style):
	if style and imported.is_empty():
		var library = PILOTS.instantiate()
		for part in library.find_children("*","MeshInstance3D",true,false):
			imported[str(part.name)] = part.mesh
		library.free()
	for key in sockets:
		var node = sockets[key]
		node.mesh = originals[key] if style==0 else imported[STYLES[style]+key]
		node.material_override = material if style==0 else imported_paint

func build_leg(s):
	var hip = joint(self,"LeftHip" if s<0 else "RightHip",s*.116,.49,0)
	legs.append(hip)
	begin()
	plate(0,-.094,0,.145,.202,.16,FRAME)
	plate(s*.063,-.084,0,.067,.158,.18,NAVY)
	plate(s*.099,-.09,0,.023,.155,.044,METAL)
	finish(hip,"Thigh")
	var knee = joint(hip,"Knee",0,-.194,0)
	knees.append(knee)
	begin()
	plate(0,-.08,0,.132,.211,.137,RUBBER)
	plate(0,-.075,.031,.164,.151,.15,NAVY)
	plate(0,-.008,.092,.132,.109,.072,BLUE)
	plate(s*.08,0,0,.035,.076,.086,COPPER)
	plate(s*.075,-.111,-.04,.026,.138,.04,METAL)
	finish(knee,"Shin")
	begin()
	plate(0,.019,.034,.186,.11,.265,FRAME)
	plate(0,.02,.108,.19,.089,.143,NAVY)
	plate(0,-.039,.034,.2,.052,.295,RUBBER)
	plate(0,.069,0,.165,.034,.166,COPPER)
	boots.append(finish(knee,"Boot"))
	boots.back().position.y = -.231

func build_arm(s):
	var shoulder = joint(torso,"LeftShoulder" if s<0 else "RightShoulder",s*.255,.271,0)
	begin()
	plate(0,-.074,0,.128,.196,.141,FRAME)
	plate(s*.026,.006,0,.191,.167,.218,NAVY,.043)
	plate(s*.026,.086,0,.074,.022,.174,LAMP)
	plate(s*.118,.006,0,.024,.082,.102,RUBBER)
	plate(s*.13,.006,0,.013,.046,.055,LAMP)
	plate(s*.064,-.108,0,.028,.118,.054,METAL)
	finish(shoulder,"UpperArm")
	begin()
	plate(0,0,.1,.123,.13,.206,NAVY)
	plate(0,0,.17,.136,.142,.041,COPPER)
	plate(0,0,.215,.09,.094,.065,FRAME)
	var forearm = finish(shoulder,"Forearm")
	forearm.position.y = -.155
	arms.append(forearm)

func build_rifle():
	begin()
	plate(0,0,.16,.145,.13,.5,FRAME)
	plate(0,.027,.24,.158,.106,.306,NAVY)
	plate(0,.094,.18,.067,.046,.107,METAL)
	plate(0,0,.495,.097,.096,.193,METAL)
	plate(0,0,.607,.129,.131,.143,RUBBER)
	plate(0,0,.627,.135,.137,.033,LAMP)
	rifle = finish(torso,"Rifle")
	for s in [-1,1]:
		begin()
		plate(0,0,0,.104,.117,.126,RUBBER)
		plate(s*.039,0,0,.057,.095,.118,BLUE)
		for i in 3: plate(0,-.024,(i-1)*.038,.111,.057,.03,FRAME)
		var glove = finish(rifle,"SupportGlove" if s<0 else "TriggerGlove")
		glove.position = Vector3(s*.082,-.06,.133 if s<0 else -.015)
		gloves.append(glove)

func animate(dt,travel: Vector3):
	var moving = not travel.is_zero_approx()
	phase += dt*(15 if moving else 3)
	var swing = sin(phase) if moving else 0.
	torso.position.y = .49 + (absf(swing)*.029 if moving else sin(phase)*.006)
	for i in 2:
		var stride = swing*(1 if i else -1)
		var bend = maxf(0.,cos(phase)*(1 if i else -1))*.83 if moving else 0.
		legs[i].rotation.x = -.56*stride*travel.z-.45*bend
		legs[i].rotation.z = .36*stride*travel.x
		boots[i].rotation.z = -legs[i].rotation.z
		knees[i].rotation.x = bend
		boots[i].rotation.x = -legs[i].rotation.x-bend*.68

func brace(kick):
	torso.rotation.x = -.09*kick
	rifle.position = Vector3(.091,.209,.28-.105*kick)
	rifle.rotation.x = -.18*kick
	align_grips()
	return rifle.to_global(Vector3(0,0,.68))

func align_grips():
	for i in 2:
		var arm = arms[i]
		var reach = gloves[i].global_position-arm.global_position
		arm.look_at(gloves[i].global_position,Vector3.UP,true)
		arm.scale.z = reach.length()/.245
