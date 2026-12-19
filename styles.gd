extends Node3D
# One shared cube mesh and a transform + tint per block.
const LOOKS = ["FROSTLINE", "RED BASIN", "NIGHT SHIFT"]
const PALETTES = [
	["0b1629","365477","648aa2","abcbd9","f3eee3","f64b21","132638","44ffed"],
	["211629","82403e","bf6250","f4945c","fff0be","23657a","172238","a3ffcd"],
	["100d24","322550","534478","9065aa","e1dcff","ff4272","201936","21fff5"]]
var style = 0
var colors = []
@onready var stage = Node3D.new()
@onready var camera = Camera3D.new()
@onready var light = DirectionalLight3D.new()
@onready var layer = CanvasLayer.new()
var blocks = []
var rng = RandomNumberGenerator.new()
var angle = .29

func _ready():
	add_child(stage)
	add_child(camera)
	add_child(light)
	add_child(layer)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	light.shadow_enabled = true
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance = 49
	light.rotation_degrees = Vector3(-36,-48,0)
	build(0)
	if "--styles" in OS.get_cmdline_user_args():
		for i in 3:
			build(i)
			for j in 8: await get_tree().process_frame
			print("STYLE ", i, " blocks ",blocks.size()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			get_viewport().get_texture().get_image().save_png("res://docs/style%d.png"%i)
		get_tree().quit()

func _process(dt):
	angle += dt*Input.get_axis("ui_left","ui_right")
	camera.position = Vector3(sin(angle)*22,17,cos(angle)*22)
	camera.look_at(Vector3(0,.4,0))

func _unhandled_key_input(e):
	if not e.pressed or e.echo: return
	if e.keycode in [KEY_ESCAPE,KEY_V]: queue_free()
	if e.keycode in [KEY_1,KEY_2,KEY_3]: build(e.keycode-KEY_1)
	if e.keycode == KEY_Z: camera.size = 10 if camera.size>12 else 14

func text_at(x,y,t,s,c):
	var l = Label.new()
	layer.add_child(l)
	l.position = Vector2(x,y)
	l.text = t
	l.add_theme_font_size_override("font_size",s)
	l.add_theme_color_override("font_color",c)
	return l

func box(p,d,c):
	blocks.append([Transform3D(Basis.from_scale(d),p),c])

func build(i):
	style = i
	for parent in [stage,layer]:
		for item in parent.get_children():
			parent.remove_child(item)
			item.queue_free()
	blocks.clear()
	colors.clear()
	for hex in PALETTES[i]: colors.append(Color(hex))
	rng.seed = 412
	camera.environment.background_color = colors[0]
	camera.environment.ambient_light_color = [Color("a2b8e3"),Color("d1a6ba"),Color("a986eb")][i]
	camera.environment.ambient_light_energy = .58
	light.light_color = [Color("fff2da"),Color("ffe8bd"),Color("ada9ff")][i]
	light.light_energy = 1.03 if i!=2 else .68
	terrain()
	var hull = Vector3(-1.55,.51,-.55)
	if i==1:
		solid("spaceCraft1",hull,5.5,-.46)
		solid("astronaut",Vector3(2.05,0,1.93),1.32,.22)
	else:
		voxel_ship(hull)
		suit(Vector3(2.05,0,1.93))
	for pos in [Vector3(3,0,-1.6),Vector3(-2.7,0,2.55),Vector3(3.8,0,.65)]:
		for j in 6:
			var h = rng.randf_range(.36,1.36)
			var pt = pos+Vector3(rng.randf_range(-.45,.45),0,rng.randf_range(-.4,.4))
			box(pt+Vector3.UP*h*.45,Vector3(.21,h,.21),colors[6].lerp(colors[7],.53))
			box(pt+Vector3.UP*h,Vector3(.22,.17,.22),colors[7])
		if i==2:
			var lamp = OmniLight3D.new()
			stage.add_child(lamp)
			lamp.position = pos+Vector3.UP*1.25
			lamp.light_color = colors[7]
			lamp.omni_range = 3.6
			lamp.light_energy = 4
	for x in [-1,1]:
		for z in [-1,1]:
			box(hull+Vector3(x*1.42,-.26,z*.94),Vector3(.24,.64,.24),colors[6])
			box(hull+Vector3(x*1.42,-.46,z*.94),Vector3(.55,.12,.48),colors[5])
	stage.add_child(batch_of(blocks))
	text_at(32,22,"S P L O R M P     /     SURFACE STUDIES",12,colors[7])
	text_at(30,43,"0%d    %s"%[i+1,LOOKS[i]],25,Color.WHITE)
	text_at(32,81,["Voxel  /  blue ice","Faceted hull  /  ochre","Voxel  /  mineral light"][i],14,Color("c2cde2"))
	for j in 7:
		var swatch = ColorRect.new()
		layer.add_child(swatch)
		swatch.position = Vector2(762+j*24,31)
		swatch.size = Vector2(21,10)
		swatch.color = colors[j+1]
	text_at(32,496,"1   2   3     Switch style          ←   →     Orbit          Z     Zoom          V     Return to flight",14,Color("d2deef"))

func terrain():
	var noise = FastNoiseLite.new()
	noise.seed = 57
	noise.frequency = .11
	for x in range(-16,17):
		for z in range(-12,13):
			var f = noise.get_noise_2d(x,z)
			var r = Vector2(x*.064,z*.086).length()
			if r>1+f*.16: continue
			var h = maxf(0, floorf((r-.66+f*.26)*11))*.21
			var c = colors[2].lerp(colors[3],clampf(f+.35+h*.5,0,1))
			var pos = Vector3(x*.38,h,z*.38)
			box(pos-Vector3.UP*.15,Vector3(.38,.3,.38),c)
			box(pos-Vector3.UP*(.75+h*.5),Vector3(.38,.9+h,.38),colors[1].lightened(f*.12))
			box(pos-Vector3.UP*(1.28+h),Vector3(.38,.42+f*.24,.38),colors[6])
			if r>.62 and f>.18:
				var height = rng.randf_range(.18,1.35)*r
				box(pos+Vector3.UP*height*.5,Vector3(.34,height,.34),colors[1])
			elif rng.randf()<.12:
				box(pos+Vector3.UP*.04,Vector3(.14,.09,.12),colors[1])

func solid(id,p,size,yaw):
	var m = MeshInstance3D.new()
	stage.add_child(m)
	m.mesh = load("res://art/"+id+".obj")
	var bounds = m.get_aabb()
	m.scale = Vector3.ONE*size/bounds.size[bounds.size.max_axis_index()]
	m.rotation.y = yaw
	m.position = p
	if id=="spaceCraft1":
		for j in m.mesh.get_surface_count():
			var material = m.mesh.surface_get_material(j).duplicate()
			material.albedo_color = paint(material.albedo_color)
			m.set_surface_override_material(j,material)

func paint(c):
	if c.g>.8: return colors[4]
	return colors[5] if c.r>.65 else colors[6]

# Rasterize the CC0 hull's triangles to a sparse grid once per selection.
func voxel_ship(origin,id="spaceCraft1"):
	var mesh = load("res://art/"+id+".obj")
	var cells = {}
	for j in mesh.get_surface_count():
		var arrays = mesh.surface_get_arrays(j)
		var verts = arrays[Mesh.ARRAY_VERTEX]
		var indices = arrays[Mesh.ARRAY_INDEX]
		var tint = paint(mesh.surface_get_material(j).albedo_color)
		for k in range(0,indices.size(),3):
			var a = verts[indices[k]]*2
			var b = verts[indices[k+1]]*2
			var c = verts[indices[k+2]]*2
			var count = ceili(maxf(a.distance_to(b),a.distance_to(c))*1.6)+1
			for u in count+1:
				for v in count+1-u:
					cells[Vector3i((a+((b-a)*u+(c-a)*v)/count).round())] = tint
	var grid = Basis(Vector3.UP,-.46)
	for cell in cells:
		var tint = cells[cell]
		if cell.y<=0: tint = colors[6]
		elif abs(cell.x)==14: tint = colors[5]
		elif tint==colors[6] and cell.y==6: tint = colors[7]
		cells[cell] = tint
	# Merge neighboring blocks along X. Rotation and color stay identical.
	for cell in cells:
		if cells.get(cell-Vector3i.RIGHT) == cells[cell]: continue
		var width = 1
		while cells.get(cell+Vector3i.RIGHT*width) == cells[cell]:
			width += 1
		var center = Vector3(cell)+Vector3.RIGHT*(width-1)*.5
		var axes = grid*Basis.from_scale(Vector3(width,1,1)*.14)
		blocks.append([Transform3D(axes,origin+grid*(center*.14)),cells[cell]])

func suit(p):
	var white = colors[4]
	var dark = colors[6]
	for side in [-1,1]:
		box(p+Vector3(.15*side,.18,0),Vector3(.22,.36,.28),dark)
		box(p+Vector3(.34*side,.61,0),Vector3(.17,.38,.33),white)
		box(p+Vector3(.34*side,.46,0),Vector3(.18,.13,.34),dark)
	box(p+Vector3(0,.61,0),Vector3(.53,.54,.41),colors[5])
	box(p+Vector3(0,.72,-.28),Vector3(.5,.68,.25),dark)
	box(p+Vector3(0,1.12,0),Vector3(.63,.55,.54),white)
	box(p+Vector3(0,1.13,.23),Vector3(.58,.31,.19),dark)
	box(p+Vector3(.12,1.19,.33),Vector3(.21,.065,.02),colors[7])

static func batch_of(blocks):
	var batch = MultiMeshInstance3D.new()
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = BoxMesh.new()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mm.mesh.material = mat
	mm.instance_count = blocks.size()
	for n in blocks.size():
		mm.set_instance_transform(n,blocks[n][0])
		mm.set_instance_color(n,blocks[n][1])
	batch.multimesh = mm
	return batch
