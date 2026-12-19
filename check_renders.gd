extends SceneTree

func _initialize(): call_deferred("run")

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.world_seed = 721
	game.field_size = 10
	game.set_process(false)
	for i in 2:
		game.land(i)
		game.surface(.01)
		for j in 2:
			var mob = game.Actor.new().setup(game.globe,"seeker" if i==0 else "skitter")
			game.place(mob,Vector3(3.4-j*.4,game.radius,2.-j*4).normalized())
			game.swarm.append(mob)
		game.hud.hide()
		var tag = CanvasLayer.new()
		root.add_child(tag)
		var band = ColorRect.new()
		tag.add_child(band)
		band.color=Color("10152a")
		band.position.y=492
		band.size=Vector2(960,48)
		var label=Label.new()
		tag.add_child(label)
		label.position=Vector2(26,503)
		label.add_theme_font_size_override("font_size",18)
		label.modulate=Color("ffe9bd")
		for j in 8:
			var key=InputEventKey.new()
			key.keycode=KEY_1+j
			key.pressed=true
			game._unhandled_key_input(key)
			assert(game.render_style==j and game.ground_style==3 and game.ore_style==1)
			label.text="%02d     /     %s       •       %s"%[j+1,game.art_pass.LOOKS[j],game.NAMES[i]]
			for tick in 4: await process_frame
			if DisplayServer.get_name()!="headless":
				root.get_texture().get_image().save_png("user://render%d-%d.png"%[i,j+1])
		tag.queue_free()
	print("PASS 8 render presets on both planets")
	quit()
