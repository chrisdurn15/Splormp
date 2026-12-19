extends SceneTree

func _initialize(): call_deferred("run")

func tap(g,k):
	var e = InputEventKey.new()
	e.keycode = k
	e.pressed = true
	g._unhandled_key_input(e)

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.world_seed = 721
	g.field_size = 11
	g.set_process(false)
	for i in 2:
		g.land(i)
		g.surface(.01)
		var count = g.ores.size()
		var normal = g.ores[0].get_meta("normal")
		for j in 3:
			var style = g.ore_style
			assert(g.ground_style==style)
			assert(count==g.ores.size() and g.ores[0].get_meta("normal")==normal)
			await snap("look%d%d"%[i,style])
			tap(g,KEY_T)
			assert(g.ore_style==style)
			tap(g,KEY_Y)
		tap(g,KEY_BRACKETLEFT)
		tap(g,KEY_BRACKETRIGHT)
		tap(g,KEY_BRACKETRIGHT)
		assert(g.fittings==[1,2])
		await snap("pods%d"%i)
		g.mined = 1
		g.launch()
		g.lift(3.)
		assert(g.mode=="orbit" and g.mounts.get_child_count()==2)
		for k in [KEY_M]: tap(g,k)
		g.fittings = [0,0]
	print("PASS surface treatments, stable resources and hardpoints")
	quit()

func snap(id):
	for j in 4: await process_frame
	if DisplayServer.get_name()!="headless":
		root.get_texture().get_image().save_png("user://"+id+".png")
