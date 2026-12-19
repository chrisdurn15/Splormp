extends Node3D
# Each rigid part is a small batch of colored blocks. Visors point along +Z.
const Ink = Color("11162e")
const Steel = Color("414e73")
const Snow = Color("f7f1df")
const Fire = Color("ff572b")
const Mint = Color("43fff6")
var torso = Node3D.new()
var rifle
var legs = []
var arms = []
var phase = 0.
var kind = ""
var pieces = []

func block(x,y,z,w,h,d,tint):
	pieces.append([Transform3D(Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,z)),tint])

func part(parent,x=0.,y=0.,z=0.):
	var b = preload("res://styles.gd").batch_of(pieces)
	parent.add_child(b)
	b.position = Vector3(x,y,z)
	pieces.clear()
	return b

func setup(parent,id,material_id=0):
	parent.add_child(self)
	add_child(torso)
	kind = id
	if id!="ore": shadow(self,.45)
	match id:
		"pilot":
			block(0,.5,0,.43,.4,.31,Fire)
			block(0,.42,0,.45,.08,.33,Ink)
			block(0,.57,-.21,.36,.38,.17,Steel)
			block(0,.6,-.31,.24,.08,.05,Mint)
			block(0,.89,0,.56,.45,.48,Snow)
			block(0,.89,.20,.51,.28,.18,Ink)
			block(0,.94,.298,.37,.09,.03,Mint)
			block(.12,.88,.3,.13,.04,.03,Snow)
			block(0,1.125,.09,.12,.03,.3,Fire)
			part(torso)
			for s in [-1,1]:
				block(0,-.12,0,.16,.25,.17,Steel)
				block(0,-.25,.03,.19,.14,.25,Ink)
				block(0,-.17,0,.18,.07,.2,Snow)
				legs.append(part(torso,s*.12,.32))
				block(0,-.09,0,.15,.21,.23,Snow)
				block(0,-.23,.03,.14,.14,.18,Ink)
				arms.append(part(torso,s*.29,.68))
			block(0,0,.12,.21,.21,.57,Ink)
			block(0,.06,.15,.22,.11,.36,Fire)
			block(0,.13,.06,.12,.05,.19,Snow)
			block(0,0,.49,.12,.13,.23,Steel)
			block(0,0,.61,.17,.17,.14,Ink)
			block(0,0,.65,.18,.18,.045,Mint)
			rifle = part(torso,.18,.63,.28)
		"seeker":
			block(0,.5,0,.49,.36,.49,Ink)
			block(0,.7,0,.37,.1,.38,Steel)
			block(0,.55,.26,.38,.09,.04,Fire)
			block(0,.57,.29,.13,.09,.03,Color("fff195"))
			block(0,.76,0,.18,.04,.21,Fire)
			part(torso)
			for s in [-1,1]:
				block(0,0,0,.2,.33,.47,Steel)
				block(0,.14,0,.22,.08,.31,Fire)
				block(0,-.2,0,.12,.13,.21,Mint)
				arms.append(part(torso,s*.36,.5))
		"skitter":
			block(0,.23,0,.41,.26,.69,Ink)
			block(0,.4,-.1,.45,.17,.42,Color("ae286d"))
			block(0,.52,-.12,.25,.11,.29,Color("ff5380"))
			for s in [-1,1]:
				block(s*.11,.32,.33,.12,.09,.08,Color("ffec60"))
				block(s*.13,.18,.41,.07,.13,.15,Snow)
			part(torso)
			for s in [-1,1]:
				for j in [-1,0,1]:
					block(.1*s,0,0,.28,.11,.1,Ink)
					block(.22*s,-.12,0,.09,.24,.09,Color("722558"))
					legs.append(part(torso,s*.18,.23,j*.22))
		"ore":
			for j in 5:
				var h = [.53,.37,.81,.29,.45][j]
				var x = (j-2)*.16
				var z = sin(j*3.7)*.21
				block(x,.08,z,.28,.19,.34,Steel)
				block(x,h*.5,z,.14,h,.15,[Color("139dbc"),Color("9b572d"),Color("8146c9")][material_id])
				block(x,h,z,.14,.13,.15,[Mint,Color("ffb851"),Color("ff9aff")][material_id])
			part(torso)
	return self

func animate(dt,moving=true):
	phase += dt*(15 if kind=="pilot" else 11)
	var swing = sin(phase) if moving else 0.
	if kind=="pilot":
		torso.position.y = absf(swing)*.052
		for j in 2:
			legs[j].rotation.x = swing*(.72 if j else -.72)
			arms[j].rotation.x = -legs[j].rotation.x*.8
	elif kind=="seeker":
		torso.position.y = sin(phase*.45)*.09
		for j in 2: arms[j].rotation.x = swing*.28
	else:
		torso.position.y = absf(swing)*.035
		for j in legs.size(): legs[j].rotation.x = swing*(.54 if j%2 else -.54)

static func shadow(parent,r):
	var disc = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = .008
	mesh.radial_segments = 12
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("0b0e2d88")
	mesh.material = mat
	disc.mesh = mesh
	parent.add_child(disc)
	disc.position = Vector3(.06,.025,.06)

var role = 0
var armor = 1
var timer = 0.
var locked = Vector3.ZERO
var buried = false
var marker

func specialize(type):
	role = type
	if role==0: return
	var tint = [Snow,Color("ff4333"),Color("ffdc49"),Mint,Color("e867ff")][role]
	if role==4:
		armor = 3
		scale *= 1.45
	for s in [-1,1]:
		block(s*.23,.59,.18,.1,.24,.34,tint)
	part(torso)
	if role==1:
		marker = MeshInstance3D.new()
		marker.mesh = TorusMesh.new()
		marker.mesh.inner_radius = .88
		marker.mesh.outer_radius = 1.
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = tint
		marker.material_override = mat
		add_child(marker)
		marker.top_level = true
		marker.hide()

func chase(game,n,top,dt):
	var dist = n.angle_to(top)*game.radius
	var speed = get_meta("pace")
	var goal = top
	timer -= dt
	match role:
		1: # Artillery locks the ground under the pilot, leaving time to dodge.
			if timer<=0 and dist<7:
				locked = top
				timer = 3.
			if locked!=Vector3.ZERO:
				marker.show()
				marker.global_position = game.globe.to_global(locked*(game.terrain.distance_at(locked)+.14))
				if timer<2.:
					if locked.distance_to(top)*game.radius<1.: game.hp -= 12
					game.fx.explode(game.cam.unproject_position(marker.global_position),Fire,false)
					marker.hide()
					locked = Vector3.ZERO
			if dist<6: speed = 0.
		2:
			if timer<=0 and dist<6:
				timer = 3.
				locked = top
			if timer>2.4: speed = 0.
			elif timer>1.65:
				goal = locked
				speed = 8.
		3:
			if timer<=0 and dist>4: timer = 3.
			buried = timer>1.45 and dist>2.2
			torso.visible = not buried
			if buried: speed = 3.4
		4: speed *= .75
	return n.slerp(goal,minf(1,dt*speed/maxf(.001,n.angle_to(goal)*game.radius)))

func brace(kick):
	# Positive local Z is forward. Pull the receiver back and raise the muzzle.
	torso.rotation.x = -.13*kick
	rifle.position.z = .28-.12*kick
	rifle.rotation.x = -.18*kick
	arms[0].rotation.x = -1.12
	arms[1].rotation.x = -1.42
	return rifle.to_global(Vector3(0,0,.68))
