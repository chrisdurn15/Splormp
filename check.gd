extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.world_seed = 721
	hold(KEY_V,true)
	hold(KEY_V,false)
	await process_frame
	assert(not game.is_processing())
	for key in [KEY_2,KEY_3,KEY_1,KEY_Z,KEY_V]:
		hold(key,true)
		hold(key,false)
		await process_frame
	assert(game.is_processing() and game.cam.current)
	for i in 3:
		if i==1: game.gallery()
		if i==2: game.land(0)
		for j in 6: await process_frame
		if DisplayServer.get_name() != "headless":
			root.get_texture().get_image().save_png("user://view%d.png"%i)
	hold(KEY_D,true)
	game.surface(.60)
	hold(KEY_D,false)
	hold(KEY_E,true)
	for j in 65: game.surface(.017)
	hold(KEY_E,false)
	assert(game.mined==1)
	hold(KEY_A,true)
	game.surface(.60)
	hold(KEY_A,false)
	game.launch()
	assert(game.mode=="ascent")
	game.lift(1.3)
	game.set_process(false)
	await capture("ascent")
	assert(game.home.position.length()>game.radius+4)
	game.lift(1.5)
	assert(game.mode=="orbit")
	await capture("orbit")
	game.set_process(true)
	hold(KEY_M,true)
	hold(KEY_M,false)
	game.burn = Vector2(.3,.9)
	var previous = game.p
	for key in [KEY_O,KEY_M]:
		hold(key,true)
		hold(key,false)
	assert(game.mode=="map" and game.p==previous and game.burn==Vector2(.3,.9))
	game.burn = Vector2.ZERO
	assert(game.mode=="map" and game.fuel>12)
	var r = game.radii
	game.burn.x = game.v.length()*(sqrt(2*r[1]/(r[0]+r[1]))-1)
	hold(KEY_ENTER,true)
	hold(KEY_ENTER,false)
	game.warp = 3
	for j in 200: game._process(.02)
	assert(game.nearby(game.p,game.time)==1)
	for i in 2:
		game.land(i)
		var muzzle = game.pilot.position+Vector3.UP*.8
		for j in 32:
			var hit = game.ground_hit(muzzle,Vector2.from_angle(TAU*j/32))
			var normal = hit-game.globe.position
			assert(absf(normal.length()-game.radius)<.001)
			assert(normal.dot(muzzle-hit)>0)
			var ray = game.cam.unproject_position(hit)-game.cam.unproject_position(muzzle)
			assert(ray.normalized().dot(Vector2.from_angle(TAU*j/32))>.9999)
			assert(normal.angle_to(Vector3.UP)*game.radius<=10.501)
		hold(KEY_Z,true)
		hold(KEY_Z,false)
		for j in 80: game.surface(.016)
		assert(absf(game.globe.position.y)<.1)
		assert(game.cam.size*540/960>2*game.radius)
	print("PASS globe and shot bounds")
	print("PASS mining, launch and transfer")
	for i in 2:
		game.land(i)
		for key in [KEY_W,KEY_A,KEY_S,KEY_D]:
			var dir = {KEY_W:Vector3.FORWARD,KEY_S:Vector3.BACK,KEY_A:Vector3.LEFT,KEY_D:Vector3.RIGHT}[key]
			var before = game.home.global_position
			hold(key,true)
			game.surface(.08)
			hold(key,false)
			assert(game.pilot.basis.z.dot(dir)>.999)
			assert((game.home.global_position-before).dot(dir)<0)
			assert(absf(game.pilot.legs[0].rotation.x)>.01)
		game.surface(.02)
		assert(game.pilot.legs[0].rotation.x==0)
		for j in 4:
			game.age = j*1.57+.6
			game.spawn = 0
			game.surface(.016)
		assert(game.swarm.size()==4)
		for j in 4:
			var mob = game.swarm[j]
			assert(not game.get_viewport_rect().grow(40).has_point(game.cam.unproject_position(mob.global_position)))
			var a = j*1.57+.55
			game.place(mob,Vector3(cos(a)*3.7,game.radius,sin(a)*3.7).normalized())
		hold(KEY_S,true)
		game.surface(.045)
		hold(KEY_S,false)
		game.set_process(false)
		for j in 4: await process_frame
		if DisplayServer.get_name() != "headless":
			root.get_texture().get_image().save_png("user://combat%d.png"%i)
		hold(KEY_H,true)
		hold(KEY_H,false)
		assert(not game.art_pass.active)
		await capture("classic%d"%i)
		hold(KEY_H,true)
		hold(KEY_H,false)
		assert(game.art_pass.active and game.swarm.size()==4)
		var wheel = InputEventMouseButton.new()
		wheel.pressed = true
		wheel.button_index = MOUSE_BUTTON_WHEEL_UP
		for j in 7: game._unhandled_input(wheel)
		game.surface(.12)
		assert(game.cam.size==9.)
		await capture("detail%d"%i)
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		for j in 7: game._unhandled_input(wheel)
		game.surface(.12)
		var victim = game.swarm[0]
		var target = game.cam.unproject_position(victim.global_position+Vector3.UP*.36)
		var click = InputEventMouseButton.new()
		click.position = target
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		Input.parse_input_event(click)
		Input.flush_buffered_events()
		game.surface(.016,target)
		click = click.duplicate()
		click.pressed = false
		Input.parse_input_event(click)
		Input.flush_buffered_events()
		var forward = game.pilot.basis.z
		assert(Vector2(forward.x,-forward.z*game.cam.basis.y.z).normalized().dot(game.fx.facing)>.999)
		assert(game.fx.flash>0 and game.fx.kills==1 and game.swarm.size()==3)
		game.fx._process(.045)
		game.fx.set_process(false)
		for j in 3: await process_frame
		if DisplayServer.get_name() != "headless":
			root.get_texture().get_image().save_png("user://shot%d.png"%i)
		game.set_process(true)
	print("PASS facing, stride, idle and swarm")
	await create_timer(.45).timeout
	quit()

func hold(k,down):
	var event = InputEventKey.new()
	event.keycode = k
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func capture(id):
	if DisplayServer.get_name()=="headless": return
	for j in 4: await process_frame
	root.get_texture().get_image().save_png("user://"+id+".png")
