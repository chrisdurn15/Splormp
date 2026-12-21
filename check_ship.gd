extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.gallery()
	await snap("hangar")
	g.show_orbit(0)
	assert(g.mounts.core.get_child_count()==4)
	await snap("orbit")
	for n in 6:
		g.mounts.fit(-1,n)
		g.mounts.fit(1,n)
		assert(g.mounts.gear.size()==(4 if n==0 else 6 if n<4 else 8))
		for foot in g.mounts.gear: assert(not foot.visible)
		if n in [2,4,5]: await snap("fitting%d"%n)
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
