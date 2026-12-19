extends SceneTree

func _initialize(): call_deferred("run")

func key(g,k):
	var e = InputEventKey.new()
	e.keycode = k
	e.pressed = true
	g._unhandled_key_input(e)

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.world_seed = 721
	g.land(0)
	g.spawn = 30.
	g.field_size = 11
	var loot = g.loot
	loot.rng.seed = 73
	loot.misses = 9
	var mob = g.Actor.new().setup(g.globe,"seeker")
	g.place(mob,Vector3(1.4,g.radius,.5).normalized())
	mob.specialize(4)
	g.swarm.append(mob)
	g.destroy(mob)
	assert(loot.drops.is_empty())
	g.destroy(mob,loot.Arsenal.build(4,3))
	assert(loot.drops.size()==2 and loot.xp==0)
	loot.add_marker(g,Vector3(-3,g.radius,2).normalized(),1,null)
	g.surface(.01)
	assert(loot.xp==3 and loot.nearby!=null)
	if DisplayServer.get_name()!="headless":
		for i in 6: await process_frame
		root.get_texture().get_image().save_png("user://loot.png")
	key(g,KEY_F)
	assert(loot.active==loot.spare and loot.active!=loot.starter)
	key(g,KEY_Q)
	assert(loot.active==loot.starter)
	key(g,KEY_Q)
	assert(loot.active==loot.spare)
	g.hp = 60
	loot.drop(g,Vector3.UP,true,loot.Arsenal.build(1,4))
	loot.drop(g,Vector3.UP,false,loot.Arsenal.build(3,5))
	assert(g.hp==62)
	loot.active = loot.Arsenal.build(1,6)
	g.surface(.01)
	assert(loot.level==2 and loot.xp==1 and g.hp==82)
	loot.active = loot.spare
	g.land(1)
	assert(g.loot==loot and loot.drops.is_empty() and loot.level==2 and loot.active!=loot.starter)
	g.new_run()
	assert(g.loot.level==1 and g.loot.spare==null)
	await create_timer(.55).timeout
	print("PASS armor, XP, weapons, swapping, mods, level, travel and reset")
	quit()
