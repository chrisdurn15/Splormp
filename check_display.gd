extends SceneTree

func _initialize(): call_deferred("run")

func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	root.push_input(e)

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.world_seed = 721
	game.set_process(false)
	game.land(0)
	game.surface(.01)
	for j in 5: await process_frame
	var original = root.size
	root.get_texture().get_image().save_png("user://surface-720.png")
	key(KEY_F10)
	for j in 6: await process_frame
	var img = root.get_texture().get_image()
	assert(img.get_size()==Vector2i(2560,1440))
	assert(root.get_visible_rect().size.is_equal_approx(Vector2(960,540)))
	assert(game.cam.unproject_position(Vector3.ZERO).distance_to(Vector2(480,270))<.01)
	img.save_png("user://surface-1440.png")
	# Send a physical mouse click at an off-centre enemy in the QHD window.
	var mob = game.Actor.new().setup(game.globe,"seeker")
	game.place(mob,Vector3(3,game.radius,1.6).normalized())
	mob.set_meta("pace",1.)
	game.swarm.append(mob)
	var target = game.cam.unproject_position(mob.global_position+Vector3.UP*.36)
	var physical = root.get_final_transform()*target
	DisplayServer.warp_mouse(physical.round())
	for j in 4: await process_frame
	print("QHD aim ",physical," -> ",root.get_mouse_position()," expected ",target)
	assert(root.get_mouse_position().distance_to(target)<1.)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = physical
	click.pressed = true
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	game.surface(.016)
	assert(game.fx.kills==1)
	key(KEY_F10)
	for j in 6: await process_frame
	assert(root.size==original)
	print("PASS QHD render, HUD, aim, shot and restore")
	await create_timer(.4).timeout
	quit()
