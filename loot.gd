extends RefCounted

const Arsenal = preload("res://arsenal.gd")
var rng = RandomNumberGenerator.new()
var starter = Arsenal.build(0,0)
var active = starter
var spare = null
var level = 1
var xp = 0
var needed = 8
var misses = 0
var drops = []
var nearby = null
var message = ""
var timer = 0.

func _init(run_seed):
	rng.seed = run_seed

func switch_weapon():
	if spare != null:
		active = spare if active == starter else starter

func take():
	if nearby == null: return
	spare = nearby.gun
	active = spare
	nearby.node.queue_free()
	drops.erase(nearby)
	nearby = null

func drop(g, normal, elite, weapon):
	var amount = 3 if elite else 1
	if weapon != null:
		amount += weapon.bonus
		g.hp = minf(100,g.hp+weapon.heal)
	add_marker(g,normal,amount,null)
	misses += 1
	if misses>=10 or rng.randf() < (.25 if elite else .09):
		misses = 0
		var gun = Arsenal.build(rng.randi_range(1,Arsenal.GUNS.size()-1),rng.randi_range(1,Arsenal.MODS.size()-1))
		add_marker(g,normal,0,gun)

func add_marker(g,n,amount,gun):
	var node = MeshInstance3D.new()
	g.globe.add_child(node)
	g.place(node,n)
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if gun != null:
		node.mesh = BoxMesh.new()
		node.mesh.size = Vector3(.57,.29,.34)
		mat.albedo_color = Color("ffb319")
		var label = Label3D.new()
		label.text = "▼"
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffdb38")
		label.position.y = .49
		label.pixel_size = .012
		node.add_child(label)
	else:
		node.mesh = SphereMesh.new()
		node.mesh.radial_segments = 5
		node.mesh.rings = 1
		node.mesh.radius = .14
		node.mesh.height = .44
		mat.albedo_color = Color("9aff24")
	node.material_override = mat
	drops.append({"node":node,"normal":n,"height":node.position.length(),"amount":amount,"gun":gun})
	# Keep the surface cost bounded during endless waves.
	if drops.size()>96:
		var old = drops.pop_front()
		if old == nearby: nearby = null
		old.node.queue_free()

func update(g,top,dt):
	nearby = null
	timer -= dt
	var closest = 1.9
	for i in range(drops.size()-1,-1,-1):
		var item = drops[i]
		var distance = top.distance_to(item.normal)*g.radius
		var crate = item.gun != null
		item.node.position = item.normal*(item.height+(.59 if crate else .3)+.07*sin(4*g.age))
		if crate:
			if distance<closest:
				closest = distance
				nearby = item
		elif distance<=active.pickup:
			xp += item.amount
			item.node.queue_free()
			drops.remove_at(i)
			if xp>=needed:
				xp -= needed
				level += 1
				needed += 4
				g.hp = minf(100,g.hp+20)
				timer = 2.
				message = "LEVEL UP   /   SUIT REPAIR"

func status():
	var s = "LV %d    XP %d/%d     •     %s"%[level,xp,needed,active.name.to_upper()]
	if active != starter: s += "   /   "+active.mod_name
	if spare != null: s += "      Q  SWITCH"
	return s

func prompt():
	if nearby != null:
		var w = nearby.gun
		return "F  %s  %s    •    %d DMG    %.1f m    •    %s    /    %s"%["REPLACE" if spare!=null else "TAKE",w.name,w.damage,w.reach,w.mod_name,w.effect]
	return message if timer>0 else ""
