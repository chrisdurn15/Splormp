extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for seed_value in [721,1356]:
		game.world_seed = seed_value
		for i in 2:
			game.land(i)
			var t = game.terrain
			var zones = [0,0,0]
			var materials = [0,0,0]
			for n in game.deposits:
				zones[t.region(n)] += 1
				materials[t.resource(n)] += 1
			print(seed_value," / ",i,"   regions ",zones,"   deposits ",materials)
			assert(zones.min()>0 and materials.min()>0)
			assert(t.resource(game.deposits[0])==0)
			var crest = t.crater.normalized()
			var foot = crest*t.distance_at(crest)
			var muzzle = Vector3.UP*.86
			assert(game.clear_fraction(muzzle,game.globe.to_global(foot))<1.)
			for edge in [Vector3.ONE,Vector3(-1,1,0),Vector3(1,0,-1)]:
				var a = t.distance_at((edge+Vector3.RIGHT*.00001).normalized())
				var b = t.distance_at((edge-Vector3.RIGHT*.00001).normalized())
				assert(absf(a-b)<.02)
			var up = Vector3.UP
			var pos = Vector3(5,game.radius,0).normalized()
			for role in range(1,5):
				var mob = game.Actor.new().setup(game.globe,"seeker")
				game.place(mob,pos)
				mob.specialize(role)
				mob.set_meta("pace",1.5)
				mob.chase(game,pos,up,.01)
				match role:
					1:
						assert(mob.marker.visible)
						mob.chase(game,pos,up,1.1)
						assert(game.hp==88 and game.fx.kills==0)
					2:
						var dash = mob.chase(game,pos,up,.7)
						assert(dash.distance_to(up)<.001)
					3:
						assert(mob.buried)
						mob.chase(game,pos,up,1.7)
						assert(not mob.buried)
					4:
						game.destroy(mob)
						assert(mob.armor==2 and not mob.is_queued_for_deletion())
				mob.queue_free()
			await process_frame
	print("PASS regions, seams, minerals, enemy abilities")
	await create_timer(.5).timeout
	quit()
