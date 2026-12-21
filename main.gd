extends Node2D

const CYAN = Color("66f5da")
const GOLD = Color("ffc477")
const CENTER = Vector2(480,265)
const MU = 40000.0
const DT = 0.04
const Drydock = preload("res://hardpoints.gd")
const NAMES = ["RIME","CINDER","ATLAS"]
const COLORS = [CYAN,Color("fa8660"),Color("bea1ff")]
var radii = [114.,169.,219.]
var phases = [0.,0.,0.]
var time = 0.
var p = Vector2.ZERO
var v = Vector2.ZERO
var burn = Vector2.ZERO
var fuel = 0.
var dry = 10.
var warp = 0
var sail = false
var mode = "map"
var ship = 0
const PRESETS = [[0,0],[2,3],[4,5]]
var site = 0
var terrain
var world_seed
var loot
var loot_bar
var stock = [0,0,0]
var region_label
var wave_index = 0
var depleted = [{},{}]
var visited = {}
var message = ""
var world = Node3D.new()
var cam = Camera3D.new()
var hybrid = true
var art_pass
var hud = CanvasLayer.new()
var globe: Node3D
const Actor = preload("res://actor.gd")
const Suit = preload("res://exosuit.gd")
var suit_style = 0
var pilot: Node3D
var home: Node3D
var mounts
var fittings = [0,0]
var ground_style = 3
var render_style = 2
var impacts_enabled = true
var shake_enabled = true
var hit_stop = 0.
var ore_style = 1
var minerals = preload("res://minerals.gd").new()
var flight = preload("res://flight_views.gd").new()
var chart = preload("res://chart.gd").new()
var ores = []
var swarm = []
var hp = 100.
var age = 0.
var spawn = 0.
var cooldown = 0.
var drill = 0.
var mined = 0
const WALK_SPEED = 3.6
const RANGE_M = 10.5
const VIEW = 16.0
var fx
var ascent = 0.
var jet
var orbit_body
var orbit_clock = 0.
var relay
var scenery = []
var scatter_points = []
var aim_hold = 0.
var approach = 0.
var radius = 72.0
var deposits = []
var last_scan = Vector3.ZERO
var zoom = VIEW
var field_size = VIEW
var memory = false
var turret = 0.
var accumulator = 0.

func _ready():
	add_child(preload("res://display_controls.gd").new())
	RenderingServer.set_default_clear_color(Color("080f20"))
	add_child(world)
	add_child(cam)
	add_child(hud)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3(0,16,14)
	cam.look_at(Vector3.ZERO)
	for angle in [35,-145]:
		var sun = DirectionalLight3D.new()
		add_child(sun)
		sun.rotation_degrees = Vector3(-52,angle,0)
		sun.shadow_enabled = angle == 35
		sun.directional_shadow_max_distance = 285
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.light_energy = 1.02 if angle == 35 else .43
	new_run()

func clear():
	if is_instance_valid(art_pass):
		art_pass.screen.hide()
		art_pass = null
		cam.position = Vector3(0,16,14)
		cam.look_at(Vector3.ZERO)
	for parent in [world,hud]:
		for child in parent.get_children():
			parent.remove_child(child)
			child.queue_free()
	queue_redraw()

func show_map():
	clear()
	mode = "map"
	# Keep the trajectory marker precise and show the actual loadout beside it.
	var preview = SubViewport.new()
	preview.name = "ShipPreview"
	preview.own_world_3d = true
	preview.transparent_bg = true
	preview.size = Vector2i(564,336)
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	world.add_child(preview)
	var lens = Camera3D.new()
	preview.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 3.35 if fittings==[0,0] else 4.85
	lens.position = Vector3(3,3,5)
	lens.look_at(Vector3.ZERO)
	var assembly = Node3D.new()
	preview.add_child(assembly)
	var equipment = Drydock.new().setup(assembly,ship,false)
	for slot in 2: equipment.fit(slot*2-1,fittings[slot])
	var portrait = Sprite2D.new()
	portrait.texture = preview.get_texture()
	portrait.scale = Vector2.ONE/3.
	portrait.position = Vector2(119,400)
	hud.add_child(portrait)
	flight.attach(self,preview,lens,assembly,portrait)

func new_run():
	show_map()
	time = 0
	warp = 0
	sail = false
	dry = 10
	fuel = 12
	burn = Vector2.ZERO
	visited.clear()
	world_seed = randi() % 2000000000
	loot = preload("res://loot.gd").new(world_seed)
	depleted = [{},{}]
	radii = [randf_range(105,120),randf_range(157,176),randf_range(207,222)]
	phases = [randf_range(-PI,PI),randf_range(-PI,PI),randf_range(-PI,PI)]
	# Start near a transfer window so a beginner can find an outward intercept.
	var transfer_time = PI*sqrt(pow((radii[0]+radii[1])/2,3)/MU)
	phases[1] = phases[0]+PI-transfer_time*sqrt(MU/pow(radii[1],3))
	p = planet(0,0).normalized()*(radii[0]-21)
	v = velocity(0,0)
	flight.amount = 0.
	flight.heading = v.angle()
	flight.chase = flight.heading
	flight.sync()
	message = "L   Descend to Rime for ice" if not memory else "Duplicate pilot record.   L   Descend"

func planet(i,t):
	var r = radii[i]
	return Vector2.from_angle(phases[i]+t*sqrt(MU/(r*r*r)))*r

func velocity(i,t):
	return planet(i,t).normalized().orthogonal()*sqrt(MU/radii[i])

func impulse():
	if flight.active: return flight.inertial
	return v.normalized()*burn.x + p.normalized()*burn.y

# One drawing unit represents 1,000 km. One clock unit represents 1,000 seconds.
func gravity(x):
	return -x.normalized()*(MU-(80 if sail else 0))/maxf(1,x.length_squared())

func step(x,y):
	var half = y + gravity(x)*DT*.5
	var end = x + half*DT
	return [end,half+gravity(end)*DT*.5]

func nearby(x,t):
	for i in 3:
		if x.distance_to(planet(i,t)) < 25:
			return i
	return -1

func _unhandled_input(e):
	if mode=="map" and flight.active:
		flight.mouse(e)
		return
	if mode=="orbit" and e is InputEventMouseButton and e.pressed:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			cam.size = clampf(cam.size+(-.5 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .5),5.,12.)
		return
	if mode!="ground" or zoom>VIEW: return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			field_size = clampf(field_size+(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1),8,VIEW)
			zoom = field_size

func _unhandled_key_input(e):
	if not e.pressed or e.echo: return
	var k = e.keycode
	if k == KEY_R:
		new_run()
		return
	if mode=="ascent":
		if k in [KEY_M,KEY_SPACE]: finish_launch()
		return
	if mode in ["ground","orbit"] and k in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:
		var slot = 0 if k==KEY_BRACKETLEFT else 1
		fittings[slot] = (fittings[slot]+1)%Drydock.OPTIONS.size()
		mounts.fit(slot*2-1,fittings[slot])
		return
	if mode=="orbit":
		if k in [KEY_O,KEY_M,KEY_ESCAPE,KEY_SPACE]:
			show_map()
		return
	if mode=="map" and k==KEY_O:
		show_orbit(nearby(p,time))
		return
	if k == KEY_V and mode == "map":
		var study = preload("res://styles.tscn").instantiate()
		hide()
		set_process(false)
		set_process_unhandled_key_input(false)
		add_child(study)
		study.camera.make_current()
		study.tree_exited.connect(func():
			cam.make_current()
			show()
			set_process(true)
			set_process_unhandled_key_input(true)
		)
		return
	if k == KEY_G and mode != "ground":
		if mode == "gallery":
			show_map()
		else: gallery()
		return
	if mode == "gallery":
		if k in [KEY_1,KEY_2,KEY_3]:
			ship = k-KEY_1
			fittings = PRESETS[ship].duplicate()
			show_map()
		return
	if mode == "ground":
		if k==KEY_P:
			suit_style = (suit_style+1)%Suit.STYLES.size()
			pilot.equip(suit_style)
			art_pass.queue_redraw()
			return
		if fx.visible:
			if k==KEY_F: loot.take()
			if k==KEY_Q: loot.switch_weapon()
		if k==KEY_K:
			shake_enabled = not shake_enabled
			update_recoil()
		if k==KEY_I:
			impacts_enabled = not impacts_enabled
			if not impacts_enabled:
				fx.impacts.clear()
				fx.word = ""
				fx.queue_redraw()
				hit_stop = 0.
		if k>=KEY_1 and k<=KEY_8:
			render_style = k-KEY_1
			hybrid = true
			art_pass.apply(true)
		if k in [KEY_T,KEY_Y]:
			if k==KEY_T: ground_style = (ground_style+1)%4
			if k==KEY_Y:
				ore_style = (ore_style+1)%3
				refresh_ore(globe.basis.inverse()*Vector3.UP)
			hybrid = true
			art_pass.apply(true)
		if k == KEY_H:
			hybrid = not hybrid
			art_pass.apply(hybrid)
		if k == KEY_Z: zoom = radius*4.2 if zoom < 20 else field_size
		if k == KEY_L: launch()
		return
	if k == KEY_N:
		flight.toggle()
		return
	if flight.active:
		if flight.key(k): return
		if k in [KEY_ENTER,KEY_L]: flight.notice_time = 2.5
	elif k == KEY_C:
		chart.style = (chart.style+1)%chart.NAMES.size()
	elif k >= KEY_0 and k <= KEY_5:
		chart.style = k-KEY_0
	match k:
		KEY_SPACE: warp = 1 if warp == 0 else 0
		KEY_T: warp = (warp+1)%4
		KEY_X: burn = Vector2.ZERO
		KEY_S:
			if not flight.active: sail = not sail
		KEY_F:
			if flight.active: sail = not sail
		KEY_ENTER:
			var cost = (dry+fuel)*(1-exp(-impulse().length()/24))
			if cost <= fuel+.000001:
				v += impulse()
				fuel = maxf(0.,fuel-cost)
				burn = Vector2.ZERO
				flight.amount = 0.
				flight.sync()
				message = "Burn complete"
			else: message = "Insufficient propellant"
		KEY_L:
			var i = nearby(p,time)
			if i in [0,1]:
				var cost = (dry+fuel)*(1-exp(-(v.distance_to(velocity(i,time))+1)/24))
				if cost <= fuel:
					fuel -= cost
					land(i)
				else: message = "Approach too fast for remaining fuel"
			else: message = "Enter a solid world's dotted capture zone"
	queue_redraw()

func _process(delta):
	if mode=="ascent":
		lift(delta)
		return
	if mode=="orbit":
		orbit_clock += delta
		home.position.y = .1+.11*sin(orbit_clock*1.7)
		home.rotation.y += delta*(Input.get_axis("ui_left","ui_right")+.09)
		orbit_body.rotate_y(delta*.022)
		return
	if mode == "ground":
		if hit_stop>0:
			var held = minf(delta,hit_stop)
			hit_stop -= held
			delta -= held
			if delta<=0:
				update_recoil()
				return
		surface(delta)
		return
	if mode != "map": return
	if not flight.active and chart.animated(): queue_redraw()
	var axis = Input.get_vector("ui_left","ui_right","ui_down","ui_up")
	if flight.active:
		flight.steer(delta)
	else:
		burn += axis*delta*(.35 if Input.is_key_pressed(KEY_SHIFT) else 4.)
	accumulator += delta*[0,1,6,30][warp]
	while accumulator >= DT:
		accumulator -= DT
		queue_redraw()
		var old = nearby(p,time)
		var state = step(p,v)
		p = state[0]
		v = state[1]
		time += DT
		if p.length() < 15 or p.length() > 540:
			new_run()
			message = "Contact lost   /   Flight reset"
			break
		if old == -1 and nearby(p,time) >= 0:
			warp = 0
			accumulator = 0
			message = "Encounter   /   L to attempt capture"
			if flight.active: flight.notice_time = 3.
			break
	if axis: queue_redraw()

func label(pos,s,size=14,color=Color.WHITE):
	draw_string(ThemeDB.fallback_font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	# The navigation star field is a screen overlay and must stay off the terrain.
	if mode in ["ground","ascent"]: return
	chart.g = self
	if mode != "map":
		chart.stars()
		return
	var plan = forecast()
	if flight.active:
		flight.draw(plan)
		return
	chart.paint(self,plan)
	var ink = chart.palette()
	var text = ink[0]
	var accent = ink[1]
	var high = ink[2]
	label(Vector2(26,36),"S P L O R M P",19,accent)
	label(Vector2(26,60),"01    /    FIRST ORBIT",12,text)
	label(Vector2(26,130),"PROPELLANT     %.1f t" % fuel,14,text)
	label(Vector2(26,154),"DELTA V     %.2f km/s" % (24*log((dry+fuel)/dry)),14,text)
	label(Vector2(26,178),"SAIL     "+("OPEN" if sail else "STOWED"),14,text)
	label(Vector2(26,238),"PLANNED BURN",13,accent)
	label(Vector2(26,265),"Prograde   %+.2f" % burn.x,14,text)
	label(Vector2(26,288),"Radial        %+.2f" % burn.y,14,text)
	label(Vector2(26,326),plan.text,15,high)
	label(Vector2(750,36),["PAUSED","×1,000","×6,000","×30,000"][warp],18,high)
	label(Vector2(750,66),"T + %.2f hours" % (time/3.6),14,text)
	label(Vector2(750,160),"↑ ↓   Prograde",14,text)
	label(Vector2(750,188),"← →   Radial",14,text)
	label(Vector2(750,216),"Shift   Fine adjust",14,text)
	label(Vector2(750,244),"Enter   Burn",14,text)
	label(Vector2(750,272),"X   Clear",14,text)
	label(Vector2(750,300),"S   Solar sail",14,text)
	label(Vector2(750,398),"N    Flight views",16,accent)
	label(Vector2(750,340),"C  /  0–5   Chart",14,accent)
	label(Vector2(750,362),"%d   %s" % [chart.style,chart.NAMES[chart.style]],14,high)
	label(Vector2(26,469),["SCRAPPER","RANGER","RESEARCH"][ship]+"    /    O   Inspect",13,accent)
	label(Vector2(26,493),message,16,high)
	label(Vector2(26,520),"SPACE   Run / pause         T   Warp         L   Land         G   Hangar      V   Studies      O   Ship      R   Reset",14,accent)

# Predict the coast after the planned burn. Points are kept every fifth step.
func forecast(coast=false):
	var a = p
	var b = v if coast else v+impulse()
	var last = nearby(a,time)
	var plan = {"points":[],"hit":-1,"target":Vector2.ZERO,"text":"No intercept"}
	for j in range(1,2201):
		var next = step(a,b)
		a = next[0]
		b = next[1]
		if a.length()<15 or a.length()>540: break
		if j%5: continue
		var t = time+j*DT
		plan.points.append(a)
		var hit = nearby(a,t)
		if hit >= 0 and last == -1:
			plan.hit = hit
			plan.target = planet(hit,t)
			plan.text = NAMES[hit]+"   +%.1f h" % (j*DT/3.6)
			break
		last = hit
	return plan

func model(parent,id,size):
	var m = MeshInstance3D.new()
	m.mesh = load("res://art/"+id+".obj")
	parent.add_child(m)
	var box = m.get_aabb()
	m.scale = Vector3.ONE*size/box.size[box.size.max_axis_index()]
	return m

func caption(x,y,s,size=16,color=Color.WHITE):
	var l = Label.new()
	hud.add_child(l)
	l.position = Vector2(x,y)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.add_theme_constant_override("outline_size",5)
	l.add_theme_color_override("font_outline_color",Color("091225"))
	l.text = s
	return l

func gallery():
	clear()
	mode = "gallery"
	cam.size = 18
	caption(44,30,"S P L O R M P     /     HANGAR    +    01",22,CYAN)
	caption(44,76,"DRYDOCK    •    MODULES                                   SELECT A HULL    1   /   2   /   3",15)
	for i in 3:
		var x = (i-1)*5.6
		var hull = Node3D.new()
		world.add_child(hull)
		var demo = Drydock.new().setup(hull,i,true)
		demo.fit(-1,PRESETS[i][0])
		demo.fit(1,PRESETS[i][1])
		hull.scale = Vector3.ONE*1.17
		hull.position = Vector3(x,0,0)
		hull.rotation_degrees = Vector3(-24,-28,0)
		caption(105+i*299,385,["BASE HULL","CANNON + MISSILES","RAILGUN + BEAM"][i],13,CYAN)
		caption(104+i*299,435,["01    /    SCRAPPER","02    /    RANGER","03    /    RESEARCH"][i],16,GOLD)
	caption(44,493,"G    RETURN TO NAVIGATION                                         DRYDOCK   /   01",14,CYAN)

func place(m,n):
	m.position = n*terrain.distance_at(n)
	var side = Vector3.FORWARD.cross(n).normalized()
	if side.is_zero_approx(): side = Vector3.RIGHT
	var scale3 = m.scale
	m.basis = Basis(side,n,side.cross(n)).rotated(n,.4)
	m.scale = scale3

func land(i):
	loot.drops.clear()
	loot.nearby = null
	loot.timer = 0.
	clear()
	mode = "ground"
	site = i
	radius = [72.,108.][i]
	cam.position = Vector3(0,16,14).normalized()*250
	turret = 0
	cooldown = 0
	hit_stop = 0.
	warp = 0
	zoom = field_size
	cam.size = zoom
	hp = 100
	age = 0
	spawn = .5
	mined = 0
	drill = 0
	swarm.clear()
	ores.clear()
	globe = Node3D.new()
	world.add_child(globe)
	globe.position.y = -radius
	var ball = MeshInstance3D.new()
	globe.add_child(ball)
	terrain = preload("res://terrain.gd").new(i,radius,world_seed+i)
	stock = [0,0,0]
	wave_index = 0
	ball.mesh = terrain.mesh
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://regolith.gdshader")
	mat.set_shader_parameter("ice",i==0)
	mat.set_shader_parameter("base",Color("122741") if i==0 else Color("1b122e"))
	mat.set_shader_parameter("ridge",Color("648eaa") if i==0 else Color("ad587a"))
	ball.material_override = mat
	make_hull(globe,true)
	aim_hold = 0
	relay = preload("res://outcrop.gd").create(site,true,0)
	globe.add_child(relay)
	place(relay,Vector3(4.9,radius,-3.3).normalized())
	scenery.clear()
	for j in 8:
		var cluster = preload("res://outcrop.gd").create(site,false,j+3)
		globe.add_child(cluster)
		cluster.visible = false
		scenery.append(cluster)
	place(home,Vector3(-2.36,radius,0).normalized())
	Actor.shadow(home,1.32)
	pilot = Suit.new().setup(world,suit_style)
	pilot.position.y = .1
	deposits = [Vector3(2.2,radius,0).normalized(),Vector3(-4,radius,-3).normalized()]
	for j in int(4*PI*radius*radius/34):
		var n = Vector3(terrain.rng.randfn(0,1),terrain.rng.randfn(0,1),terrain.rng.randfn(0,1)).normalized()
		if n.distance_to(Vector3.UP)*radius > 4 and (n*radius).distance_to(home.position)>2.85: deposits.append(n)
	scatter_points = deposits.duplicate()
	refresh_ore(Vector3.UP)
	caption(22,16,"",17,CYAN)
	caption(22,472,"",16,GOLD)
	caption(22,505,"WASD   Walk     Mouse + hold left   Fire     E   Drill     Z   Globe     L   Launch     H   Style     R   Reset",14)
	var line = Line2D.new()
	line.width = 2
	line.default_color = GOLD
	hud.add_child(line)
	fx = preload("res://combat_fx.gd").new()
	hud.add_child(fx)
	region_label = caption(22,45,"",14,Color.WHITE)
	art_pass = preload("res://hybrid.gd").new()
	hud.add_child(art_pass)
	art_pass.setup(self,ball)
	loot_bar = caption(16,435,"",13,CYAN)
	var panel = StyleBoxFlat.new()
	panel.bg_color = Color("11172c")
	panel.set_content_margin_all(6)
	loot_bar.add_theme_stylebox_override("normal",panel)
	approach = randf()*TAU

# Only instantiate rocks inside the local camera neighborhood.
func refresh_ore(top):
	last_scan = top
	# Stable scatter in planet coordinates. Reuse the same mesh variants.
	for child in globe.get_children():
		if child.has_meta("scatter"): child.queue_free()
	var index = 0
	for n in scatter_points:
		index += 1
		if n.distance_squared_to(top)*radius*radius>24*24: continue
		var offset = Vector3(sin(index*13.41),cos(index*3.9),cos(index*5.23))
		var spot = (n*radius+offset*2.7).normalized()
		if spot.distance_to(Vector3.UP)*radius<3.5 or (spot*radius).distance_to(home.position)<2.8: continue
		var prop = MultiMeshInstance3D.new()
		prop.multimesh = scenery[index%8].multimesh
		globe.add_child(prop)
		prop.set_meta("scatter",true)
		place(prop,spot)
		prop.rotate_object_local(Vector3.UP,index*.71)
	for ore in ores: ore.queue_free()
	ores.clear()
	for n in deposits:
		if n.distance_squared_to(top)*radius*radius > 18*18: continue
		if depleted[site].has(n): continue
		var ore
		if ore_style==0:
			ore = Actor.new().setup(globe,"ore",terrain.resource(n))
		else:
			ore = minerals.deposit(terrain.resource(n),ore_style,n)
			globe.add_child(ore)
		place(ore,n)
		if ore_style: ore.rotate_object_local(Vector3.UP,(hash(n)%350)*.01)
		ore.set_meta("normal",n)
		ores.append(ore)
	if is_instance_valid(art_pass) and hybrid: art_pass.style(globe)

func launch():
	if home.position.distance_to(globe.basis.inverse()*Vector3.UP*radius)>2.75 or mined == 0: return
	if zoom>20 or cam.size>VIEW+.1: return
	mode = "ascent"
	update_recoil()
	ascent = 0
	pilot.hide()
	home.get_node("Shadow").hide()
	for child in hud.get_children(): child.hide()
	caption(30,455,"LIFTOFF    /    "+NAMES[site],21,GOLD)
	caption(30,490,"Space   Skip ascent",14)
	jet = Node3D.new()
	world.add_child(jet)
	for side in [-1,1]:
		var plume = MeshInstance3D.new()
		plume.mesh = CylinderMesh.new()
		plume.mesh.top_radius = .22
		plume.mesh.bottom_radius = .025
		plume.mesh.height = 1
		plume.mesh.radial_segments = 6
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = CYAN
		plume.material_override = mat
		jet.add_child(plume)
		plume.position = Vector3(side*.51,-.5,0)
	lift(0.)

func lift(dt):
	ascent += dt
	mounts.deploy(1.-ascent*1.7)
	var t = minf(1,ascent/2.65)
	var altitude = t*t*23
	var normal = home.position.normalized()
	home.position = normal*(radius+altitude)
	globe.position.y = -radius-altitude*.86
	cam.size = field_size+altitude*.72
	jet.position = home.global_position
	jet.scale.y = .2+minf(2.,altitude)*(.95+.16*sin(83*ascent))
	if t>=1: finish_launch()

func finish_launch():
	visited[site] = true
	fuel = minf(24,fuel+mined*5)-1
	dry = 9 if stock[1]>0 else dry
	p = planet(site,time)
	v = velocity(site,time)
	flight.amount = 0.
	flight.heading = v.angle()
	flight.chase = flight.heading
	flight.sync()
	burn = Vector2.ZERO
	show_orbit(site)
	message = "Light frame fitted   /   " if dry == 9 else ""
	message += "Survey complete • Keep flying" if visited.size()==2 else "Refueled • Chart an intercept with "+NAMES[1-site]

# Shift the rendered world and combat effects together. Aim projection and HUD stay fixed.
func update_recoil():
	var offset = Vector2.ZERO
	if shake_enabled and hybrid and mode=="ground" and fx.visible:
		offset = fx.view_kick()
	if offset==fx.position: return
	fx.position = offset
	hud.get_child(3).position = offset
	art_pass.screen.material.set_shader_parameter("recoil_uv",offset/Vector2(960,540))

func surface(dt,cursor = get_viewport().get_mouse_position()):
	art_pass.queue_redraw()
	cam.size = lerpf(cam.size,zoom,minf(1,dt*9))
	var ground_radius = terrain.distance_at(globe.basis.inverse()*Vector3.UP)
	globe.position.y = -ground_radius*(1-inverse_lerp(VIEW,radius*4.2,maxf(cam.size,VIEW)))
	pilot.position.y = globe.position.y+ground_radius+.06
	fx.visible = zoom<=20 and cam.size<=VIEW+.1
	loot_bar.visible = fx.visible
	if zoom>20 or cam.size>VIEW+.1:
		update_recoil()
		hud.get_child(3).visible = false
		hud.get_child(1).text = "Globe paused    /    Z to return"
		return
	age += dt
	time += dt/1000
	var move = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if move:
		globe.rotate(Vector3(-move.y,0,move.x).normalized(),dt*WALK_SPEED/radius)
		globe.basis = globe.basis.orthonormalized()
	aim_hold -= dt
	if move and aim_hold<=0:
		pilot.rotation.y = atan2(move.x,move.y)
	var top = globe.basis.inverse()*Vector3.UP
	if top.distance_to(last_scan)*radius>3: refresh_ore(top)
	var height = terrain.distance_at(top)
	globe.position.y = -height
	pilot.position.y = .06
	loot.update(self,top,dt)
	var gun = loot.active
	var zone = terrain.region(top)
	region_label.text = "%s    /    %+.1f m      •      TITANIUM %d      •      FLUX %d" % [terrain.REGIONS[site][zone],height-radius,stock[1],stock[2]]
	var info = "Mine cyan ice for launch • gold titanium lightens the ship • violet flux boosts fire rate"
	if mined: info = "Return to ship • gold titanium unlocks a lighter frame"
	if home.position.distance_to(top*radius)<2.75 and mined: info = "L   Extract     /     Signal log   •   Your clearance expired 812 years ago."
	if relay.position.distance_to(top*radius)<2.2:
		info = "Relay 07   /   Incoming transmission from your ship, dated tomorrow." if site==0 else "Gate 03   /   Transit suspended. Please return yesterday."
	var drilling = false
	for ore in ores:
		if ore.position.distance_to(top*height)<1.55:
			var kind = terrain.resource(ore.get_meta("normal"))
			info = "Hold E   /   Extract %s   %d%%" % [terrain.METALS[kind],int(100*drill)]
			if Input.is_key_pressed(KEY_E):
				drilling = true
				drill += dt
				if drill >= 1:
					stock[kind] += 1
					mined = stock[0]
					if kind!=0 or ore.get_meta("normal").distance_to(Vector3.UP)*radius>3:
						depleted[site][ore.get_meta("normal")] = true
					memory = true
					deposits.erase(ore.get_meta("normal"))
					ores.erase(ore)
					ore.queue_free()
					drill = 0
			break
	if not drilling: drill = 0
	spawn -= dt*(3 if drilling else 1)
	if spawn <= 0 and swarm.size()<32:
		spawn = maxf(.42,2.3-age*.05)*randf_range(.65,1.35)
		var mob = Actor.new().setup(globe,"skitter" if site else "seeker")
		place(mob,spawn_normal())
		mob.set_meta("pace",randf_range(1.45,2.15))
		var variants = [[0,1,0,3,2,4],[0,2,1,3,0,4],[0,4,2,0,1,3]]
		mob.specialize(variants[zone][wave_index%6])
		wave_index += 1
		swarm.append(mob)
		if hybrid: art_pass.style(mob)
	var muzzle = pilot.position+Vector3.UP*.8
	var start = cam.unproject_position(muzzle)
	var aim = (cursor-start).normalized()
	cooldown -= dt
	var line = hud.get_child(3)
	line.visible = fx.flash>.01 and not fx.comic
	line.modulate.a = clampf((fx.flash-.01)/.075,0,1)
	turret -= dt
	if turret <= 0 and swarm.size() > 0:
		var enemy = swarm[0]
		if not enemy.buried and enemy.position.distance_to(home.position) < 4:
			destroy(enemy)
			turret = 2.5
	var target = null
	var impact = ground_hit(muzzle,aim,gun.reach)
	var projected = cam.unproject_position(impact)-start
	var best = projected.length()
	aim = projected.normalized()
	for mob in swarm:
		var n = mob.position.normalized()
		place(mob,mob.chase(self,n,top,dt))
		var up = mob.position.normalized()
		var front = top.slide(up).normalized()
		if front.length_squared()>.9:
			mob.basis = Basis(up.cross(front).normalized(),up,front)
		mob.animate(dt)
		if mob.buried: continue
		if n.distance_to(top)*radius<.63: hp -= dt*(26 if mob.role==4 else 14)
		var offset = cam.unproject_position(mob.global_position+Vector3.UP*.36)-start
		if n.angle_to(top)*radius<=gun.reach and offset.length()<best and (offset.dot(aim)>0 and absf(offset.cross(aim))<gun.width*VIEW/cam.size or offset.length()<18*VIEW/cam.size):
			target = mob
			best = offset.length()
	var firing = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not aim.is_zero_approx()
	if firing:
		# Convert the projected shot back to the local walking plane.
		pilot.rotation.y = atan2(aim.x, -aim.y/cam.basis.y.z)
		aim_hold = .17
	# Feet follow travel even when the rifle tracks a different heading.
	var travel = pilot.basis.inverse() * Vector3(move.x,0,move.y).normalized()
	pilot.animate(dt,travel)
	pilot.brace(fx.kick())
	if firing and cooldown<=0:
		cooldown = gun.interval*(1.-.025*mini(3,stock[2])/.18)
		var comic = hybrid and render_style==2 and impacts_enabled
		line.visible = not comic
		line.modulate.a = 1
		var end = target.global_position+Vector3.UP*.36 if target else impact
		var fraction = clear_fraction(muzzle,end)
		if fraction<1:
			target = null
			best *= fraction
		var contact_point = start.lerp(cam.unproject_position(end),fraction)
		fx.fire(gun,comic)
		var barrel = cam.unproject_position(pilot.brace(fx.kick()))
		if best < start.distance_to(barrel)+4: barrel = start+aim*best*.45
		line.points = PackedVector2Array([barrel,contact_point])
		fx.origin = barrel
		fx.endpoint = contact_point
		fx.facing = aim
		if target:
			if impacts_enabled and hybrid and render_style==2:
				var contact = cam.unproject_position(target.global_position+Vector3.UP*.36)
				var lethal = target.armor<=gun.damage
				fx.impact(contact,lethal,target.role==4)
				if lethal: hit_stop = .042
			destroy(target,gun)
	update_recoil()
	loot_bar.text = loot.status()
	if loot.prompt()!="": info = loot.prompt()
	hud.get_child(0).text = "%s     /     SUIT %d     •     ICE %d     •     CONTACTS %d     •     KILLS %d     •     SHIP %.1f m" % [NAMES[site],hp,mined,swarm.size(),fx.kills,top.angle_to(home.position.normalized())*radius]
	hud.get_child(1).text = info
	if hp<=0: new_run()

# Aim down to the surface at the range limit. A straight shot from the
# muzzle must reach the ground before it can cross the geometric horizon.
func ground_hit(muzzle,aim,reach=RANGE_M):
	if aim.is_zero_approx(): return muzzle
	var local_radius = -globe.position.y
	var arc = minf(reach/local_radius,acos(local_radius/(muzzle.y-globe.position.y)))
	var center = globe.position + Vector3.UP*local_radius*cos(arc)
	# The landing circle projects to an ellipse below the muzzle.
	var slope = -cam.basis.y.z
	var direction = Vector2(aim.x,aim.y/slope).normalized()
	var offset = Vector2(0,(muzzle.y-center.y)*cam.basis.y.y/slope)
	var along = direction.dot(offset)
	var length = along+sqrt(maxf(0,pow(local_radius*sin(arc),2)-offset.length_squared()+along*along))
	var point = direction*length-offset
	return center+Vector3(point.x,0,point.y)

func destroy(mob,weapon=null):
	mob.armor -= weapon.damage if weapon!=null else 1
	if mob.armor>0:
		fx.explode(cam.unproject_position(mob.global_position),Color("e867ff"),false)
		return
	var pixel = cam.unproject_position(mob.global_position+Vector3.UP*.36)
	fx.explode(pixel,Color("ff5380") if site else CYAN)
	loot.drop(self,mob.position.normalized(),mob.role==4,weapon)
	swarm.erase(mob)
	mob.queue_free()

func spawn_normal():
	# Occasional clusters, otherwise a fresh direction. Reject projected
	# points inside the camera plus a margin for the creature's silhouette.
	for attempt in 16:
		if randf()<.68: approach = randf()*TAU
		var a = approach+randf_range(-.4,.4)
		var arc = randf_range(12.,21.)/radius
		var dir = Vector3(cos(a)*sin(arc),cos(arc),sin(a)*sin(arc))
		var screen = cam.unproject_position(globe.position+dir*terrain.distance_at(globe.basis.inverse()*dir))
		if not get_viewport_rect().grow(95).has_point(screen):
			return globe.basis.inverse()*dir
	return globe.basis.inverse()*Vector3(19,radius,0).normalized()

func make_hull(parent,landed):
	home = Node3D.new()
	parent.add_child(home)
	var assembly = Node3D.new()
	home.add_child(assembly)
	mounts = Drydock.new().setup(assembly,ship,landed)
	if landed:
		assembly.position.y = .814
		assembly.rotation.y = -.96
	for slot in 2: mounts.fit(slot*2-1,fittings[slot])

func show_orbit(body):
	clear()
	mode = "orbit"
	orbit_clock = 0
	warp = 0
	cam.size = 9
	var tint = COLORS[body] if body>=0 else CYAN
	make_hull(world,false)
	home.scale *= 1.75
	home.rotation = Vector3(-.44,-.55,-.04)
	home.position.y = .1
	orbit_body = MeshInstance3D.new()
	world.add_child(orbit_body)
	orbit_body.visible = body>=0
	orbit_body.mesh = SphereMesh.new()
	orbit_body.scale = Vector3.ONE*36
	orbit_body.position = -cam.basis.y*19.1+cam.basis.x*3-cam.basis.z*24
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://limb.gdshader")
	mat.set_shader_parameter("sea",tint.darkened(.77))
	mat.set_shader_parameter("land",tint)
	orbit_body.material_override = mat
	caption(30,26,"S P L O R M P     /     SHIP VIEW",15,tint)
	caption(30,54,NAMES[body]+"   •   VICINITY" if body>=0 else "INTERPLANETARY",22)
	caption(740,32,"FUEL     %.1f t"%fuel,17,GOLD)
	caption(30,480,"←  →    Rotate hull     Wheel   Zoom     [   ]   Modules     M   Navigation map",16)

# Sample the sightline in planet coordinates only when the rifle fires.
func clear_fraction(start,end):
	var a = globe.to_local(start)
	var b = globe.to_local(end)
	var steps = ceili(a.distance_to(b)/.12)
	for j in range(1,steps):
		var f = float(j)/steps
		var point = a.lerp(b,f)
		if point.length()<terrain.distance_at(point.normalized())-.015:
			return f
	return 1.
