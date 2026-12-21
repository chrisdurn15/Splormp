extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.world_seed = 721
	game.land(0)
	game.surface(.01)
	var pilot = game.pilot
	assert(pilot.torso.has_node("Helmet") and pilot.torso.has_node("Chest"))
	for parts in [pilot.legs,pilot.boots,pilot.arms,pilot.gloves]:
		assert(parts.size()==2 and parts[0]!=parts[1])
	pilot.animate(.04,Vector3.BACK)
	assert(pilot.legs[0].rotation.x*pilot.legs[1].rotation.x<0.)
	for kick in [0.,1.,0.]:
		pilot.brace(kick)
		for i in 2:
			var wrist = pilot.arms[i].to_global(Vector3(0,0,.245))
			assert(wrist.distance_to(pilot.gloves[i].global_position)<.001)
	pilot.animate(.04,Vector3.RIGHT)
	assert(pilot.legs[0].rotation.z*pilot.legs[1].rotation.z<0.)
	pilot.animate(0.,Vector3.ZERO)
	pilot.rotation.y = -.55
	await snap("surface")
	game.hud.hide()
	game.art_pass.hide()
	game.art_pass.screen.hide()
	game.fx.hide()
	game.globe.hide()
	game.cam.environment = Environment.new()
	game.cam.environment.background_mode = Environment.BG_COLOR
	game.cam.environment.background_color = Color("c3d2e6")
	game.cam.size = 2.55
	game.cam.position = Vector3(0,1.55,4)
	game.cam.look_at(Vector3(0,.66,0))
	var other = preload("res://exosuit.gd").new().setup(game.world)
	other.position = Vector3(.6,.06,0)
	other.rotation.y = PI+.6
	pilot.position.x = -.6
	await snap("suit")
	print("PASS suit, stride and rifle grips")
	quit()

func snap(label):
	if DisplayServer.get_name()=="headless": return
	for i in 5: await process_frame
	root.get_texture().get_image().save_png("user://"+label+".png")
