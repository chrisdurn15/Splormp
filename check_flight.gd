extends SceneTree

func _initialize():
	call_deferred("run")

func tap(g,k):
	var e = InputEventKey.new()
	e.keycode = k
	e.pressed = true
	g._unhandled_key_input(e)

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	tap(g,KEY_G)
	tap(g,KEY_2)
	g.radii = [108.,165.,220.]
	g.phases = [1.65,-2.14,-.45]
	g.p = Vector2.from_angle(.28)*120
	g.v = g.p.normalized().orthogonal()*sqrt(g.MU/120.)
	g.burn = Vector2(3.7,-1.)
	var dv = g.impulse()
	tap(g,KEY_N)
	var f = g.flight
	assert(f.active and g.forecast().hit==1)
	for i in 5:
		tap(g,KEY_1+i)
		assert(f.view==i and g.impulse().is_equal_approx(dv))
		for j in 5: await process_frame
		if DisplayServer.get_name()!="headless":
			root.get_texture().get_image().save_png("user://nav%d.png"%(i+1))
		var initial = f.heading
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = Vector2(620,290) if i==0 else f.project(g.p)+Vector2(60,0)
		click.pressed = true
		g._unhandled_input(click)
		assert(not is_equal_approx(f.heading,initial))
		if i>0: assert(is_equal_approx(f.heading,f.north))
		click.pressed = false
		g._unhandled_input(click)
		f.heading = initial
		f.sync()
	tap(g,KEY_N)
	assert(g.impulse().is_equal_approx(dv))
	tap(g,KEY_N)
	var before = g.v
	var original = f.amount
	hold(KEY_S,true)
	hold(KEY_D,true)
	f.steer(.2)
	hold(KEY_S,false)
	hold(KEY_D,false)
	assert(not g.sail and f.amount<original and g.v==before)
	tap(g,KEY_P)
	assert(g.v==before)
	var expected = g.v+g.impulse()
	tap(g,KEY_ENTER)
	assert(g.v.is_equal_approx(expected) and g.fuel<12 and g.impulse().is_zero_approx())
	print("PASS third person navigation")
	quit()

func hold(k,down):
	var event = InputEventKey.new()
	event.keycode = k
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
