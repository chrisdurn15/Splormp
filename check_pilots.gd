extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.land(0)
	g.surface(.01)
	var player = g.pilot
	var pos = player.position
	var health = g.hp
	var inventory = g.loot
	for i in 5:
		var e = InputEventKey.new()
		e.keycode = KEY_P
		e.pressed = true
		g._unhandled_key_input(e)
		assert(g.suit_style==(i+1)%5)
		assert(player==g.pilot and player.position==pos and health==g.hp and inventory==g.loot)
		for key in player.sockets:
			var mesh = player.sockets[key].mesh
			assert(mesh and (mesh==player.originals[key])==(i==4))
		player.animate(.07,Vector3.RIGHT)
		for kick in [0.,1.,0.]:
			player.brace(kick)
			for side in 2:
				var wrist = player.arms[side].to_global(Vector3(0,0,.245))
				assert(wrist.distance_to(player.gloves[side].global_position)<.001)
	if DisplayServer.get_name()!="headless":
		await lineup(g)
	print("PASS all four Blender suits, original suit, state and grip tracking")
	quit()

func lineup(game):
	game.hud.hide()
	game.art_pass.hide()
	game.art_pass.screen.hide()
	game.fx.hide()
	game.globe.hide()
	game.pilot.hide()
	game.cam.environment = Environment.new()
	game.cam.environment.background_mode = Environment.BG_COLOR
	game.cam.environment.background_color = Color("c8d7e7")
	game.cam.size = 2.52
	game.cam.position = Vector3(0,1.3,5)
	game.cam.look_at(Vector3(0,.63,0))
	var pilots = []
	for i in 4:
		var pilot = game.Suit.new().setup(game.world,i+1)
		puppet_pose(pilot)
		pilot.position.x = (i-1.5)*1.11
		pilots.append(pilot)
		var title = Label.new()
		title.position = Vector2(i*238+4,449)
		title.size = Vector2(240,32)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size",16)
		title.add_theme_color_override("font_color",Color("203452"))
		title.text = "0%d   /   %s"%[i+1,game.Suit.STYLES[i+1].to_upper()]
		game.add_child(title)
	await snap("pilots")
	for pilot in pilots: pilot.rotation.y = PI+.45
	await snap("backs")

func puppet_pose(pilot):
	pilot.rotation.y = -.43
	pilot.rifle.rotation.x = .54
	pilot.rifle.rotation.y = -.33
	pilot.rifle.position = Vector3(.082,.195,.254)
	pilot.align_grips()

func snap(label):
	for i in 4: await process_frame
	root.get_texture().get_image().save_png("user://"+label+".png")
