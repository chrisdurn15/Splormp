extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	await snap("map")
	check_preview(g)
	g.gallery()
	await snap("hangar")
	tap(g,KEY_3)
	await snap("selected")
	check_preview(g)
	assert(g.fittings==[4,5])
	g.gallery()
	tap(g,KEY_1)
	tap(g,KEY_O)
	assert(g.mounts.core.get_child_count()==4)
	await snap("orbit")
	for n in 6:
		g.mounts.fit(-1,n)
		g.mounts.fit(1,n)
		assert(g.mounts.gear.size()==(4 if n==0 else 6 if n<4 else 8))
		for foot in g.mounts.gear: assert(not foot.visible)
		if n in [2,4,5]: await snap("fitting%d"%n)
	tap(g,KEY_M)
	await snap("returned")
	check_preview(g)
	g.world_seed = 721
	g.land(0)
	g.surface(.01)
	await snap("surface")
	assert(g.mounts.gear.size()==4)
	for foot in g.mounts.gear: assert(foot.visible)
	g.mined = 1
	g.launch()
	g.lift(.7)
	for foot in g.mounts.gear: assert(not foot.visible)
	assert(g.mounts.core.is_visible_in_tree())
	await snap("ascent")
	print("PASS Drydock hull, modules and landing gear")
	quit()

func snap(label):
	if DisplayServer.get_name()=="headless": return
	for i in 3: await process_frame
	root.get_texture().get_image().save_png("user://"+label+".png")

func tap(game,code):
	var key = InputEventKey.new()
	key.keycode = code
	key.pressed = true
	game._unhandled_key_input(key)

func check_preview(game):
	assert(game.mode=="map")
	var viewport = game.world.get_node("ShipPreview")
	if DisplayServer.get_name()=="headless": return
	var image = viewport.get_texture().get_image()
	assert(image.get_used_rect().size.x>180)
	assert(image.get_pixel(282,168).a>.5)
