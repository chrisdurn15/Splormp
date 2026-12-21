extends Node3D

const LIBRARY = preload("res://art/drydock/modules.glb")
const OPTIONS = ["", "Cargo", "Autocannon", "Missiles", "Railgun", "Beam"]
var meshes = {}
var paint = ShaderMaterial.new()
var gear = []
var extension = 0.
var core = Node3D.new()

func setup(parent, design, landed):
	parent.add_child(self)
	name = "Fittings"
	parent.add_child(core)
	core.name = "Hull"
	paint.shader = preload("res://drydock.gdshader")
	var library = LIBRARY.instantiate()
	# Importers can add grouping nodes or rename instances. Use mesh names as a fallback.
	for part in library.find_children("*","MeshInstance3D",true,false):
		if part.mesh:
			meshes[str(part.name)] = part.mesh
			if part.mesh.resource_name:
				meshes[part.mesh.resource_name] = part.mesh
	library.free()
	extension = 1. if landed else 0.
	# +Z is the nose. Different starting layouts share the same sockets.
	var left = 1 if design==1 else -1
	module(core,"Cockpit",left*.5,.5)
	module(core,"Cargo",-left*.5,.5)
	module(core,"Engine",-.5*left,-.5, -left*PI/2 if design!=2 else PI)
	module(core,"Reactor",.5*left,-.5,left*PI/2)
	return self

func piece(parent,id):
	var node = MeshInstance3D.new()
	node.name = id
	node.mesh = meshes[id]
	node.material_override = paint
	parent.add_child(node,true)
	return node

func module(parent,id,x,z,yaw=0.):
	var node = piece(parent,id)
	node.position = Vector3(x,0,z)
	node.rotation.y = yaw
	var cells = 2 if id in ["Beam","Railgun"] else 1
	for i in cells:
		var foot = piece(node,"Leg")
		foot.position = Vector3(0,-.5,i-(cells-1)*.5)
		gear.append(foot)
		set_leg(foot)

func set_leg(foot):
	foot.visible = extension>0.
	foot.scale.y = maxf(.001,extension)

func deploy(amount):
	extension = clampf(amount,0.,1.)
	for foot in gear: set_leg(foot)

func fit(side,kind):
	var name_key = "Port" if side<0 else "Starboard"
	var old = get_node_or_null(name_key)
	if old:
		gear = gear.filter(func(foot): return not old.is_ancestor_of(foot))
		remove_child(old)
		old.queue_free()
	var mount = Node3D.new()
	mount.name = name_key
	add_child(mount)
	if kind:
		module(mount,OPTIONS[kind],1.5*side,0. if kind>=4 else .5)
