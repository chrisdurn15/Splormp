extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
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
		var muzzle = game.pilot.position+Vector3.UP*.43
		for j in 32:
			var hit = game.ground_hit(muzzle,Vector2.from_angle(TAU*j/32))
			var normal = hit-game.globe.position
			assert(absf(normal.length()-game.radius)<.001)
			assert(normal.dot(muzzle-hit)>0)
			var ray = game.cam.unproject_position(hit)-game.cam.unproject_position(muzzle)
			assert(ray.normalized().dot(Vector2.from_angle(TAU*j/32))>.9999)
			assert(normal.angle_to(Vector3.UP)*game.radius<=7.001)
		hold(KEY_Z,true)
		hold(KEY_Z,false)
		for j in 80: game.surface(.016)
		assert(absf(game.globe.position.y)<.1)
		assert(game.cam.size*540/960>2*game.radius)
	print("PASS globe and shot bounds")
	print("PASS mining, launch and transfer")
	quit()

func hold(k,down):
	var event = InputEventKey.new()
	event.keycode = k
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
