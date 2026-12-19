extends SceneTree

func _initialize(): call_deferred("run")

func trigger(down):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	seed(721)
	g.world_seed = 721
	g.field_size = 10
	g.land(0)
	g.set_process(false)
	g.fx.set_process(false)
	g.spawn = 30.
	g.turret = 30.
	var targets = []
	for z in [1.55,-1.5]:
		var mob = g.Actor.new().setup(g.globe,"seeker")
		g.place(mob,Vector3(4.,g.radius,z).normalized())
		mob.set_meta("pace",.84)
		if z>0: mob.specialize(4)
		g.swarm.append(mob)
		targets.append(mob)
	g.art_pass.style(g.globe)
	var dt = 1./30.
	for frame in 72:
		g.fx._process(dt)
		var cursor = Vector2(66,365)
		var shot = frame in [4,15,23,31,50]
		if frame>=14 and frame<=31:
			cursor = g.cam.unproject_position(targets[0].global_position+Vector3.UP*.36)
		elif frame>=44 and frame<=50:
			cursor = g.cam.unproject_position(targets[1].global_position+Vector3.UP*.36)
		if shot: trigger(true)
		if g.hit_stop>0:
			var before=g.age
			g._process(dt)
			if frame in [32,51]: assert(before==g.age)
		else: g.surface(dt,cursor)
		if shot: trigger(false)
		if frame==4:
			assert(g.fx.impacts.is_empty() and g.hit_stop==0.)
			assert(g.fx.comic and g.fx.kick()>.8)
			var tip = g.pilot.rifle.to_global(Vector3(0,0,.68))
			assert(g.fx.origin.distance_to(g.cam.unproject_position(tip))<.1)
			assert(g.fx.origin.distance_to(g.fx.endpoint)>100.)
			assert(g.fx.position.dot(g.fx.facing)<-1. and g.fx.position.length()<2.)
			assert(g.art_pass.position==Vector2.ZERO)
			assert(g.art_pass.screen.material.get_shader_parameter("recoil_uv").is_equal_approx(g.fx.position/Vector2(960,540)))
			g.shake_enabled = false
			g.update_recoil()
			assert(g.fx.position==Vector2.ZERO)
			g.shake_enabled = true
			g.update_recoil()
		if frame==12: assert(g.fx.kick()==0. and g.fx.flash<=0. and g.fx.position==Vector2.ZERO)
		if frame in [15,23]: assert(not g.fx.impacts.is_empty() and g.hit_stop==0.)
		if frame<31: assert(g.fx.word.is_empty())
		if frame==31: assert(g.fx.word=="KRAK!")
		if frame==50: assert(g.fx.word.is_empty())
		if frame in [31,50]: assert(g.fx.impacts.back()[2] and g.hit_stop>0)
		await process_frame
		if DisplayServer.get_name()!="headless":
			root.get_texture().get_image().save_png("user://ink%03d.png"%frame)
	assert(g.fx.kills==2 and g.fx.impacts.is_empty())
	g.fx.impact(Vector2.ZERO,true,true)
	assert(g.fx.word.is_empty())
	g.fx._process(3.)
	g.fx.quiet_kills = 0
	for i in 4:
		g.fx.impact(Vector2.ZERO,true)
		assert(g.fx.word.is_empty())
	g.fx.impact(Vector2.ZERO,true)
	assert(g.fx.word=="POW!")
	g.fx._process(.5)
	assert(g.fx.word.is_empty())
	print("PASS miss, armor hits, kill accents, lettering cooldown and recovery")
	await create_timer(.45).timeout
	quit()
