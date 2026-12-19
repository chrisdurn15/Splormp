extends Node3D

# Each attachment is independent of the original hull and the opposite socket.
func fit(side,kind):
	var name_key = "Port" if side<0 else "Starboard"
	var old = get_node_or_null(name_key)
	if old:
		remove_child(old)
		old.queue_free()
	var mount = Node3D.new()
	mount.name = name_key
	add_child(mount)
	mount.position = Vector3(1.41*side,.35,0)
	if kind==0: return
	var parts = preload("res://actor.gd").new()
	var dark = Color("24293b")
	var shell = Color("efdfbd")
	parts.block(0,-.13,0,.36,.23,.78,dark)
	if kind==1:
		parts.block(0,.12,0,.57,.44,1.15,Color("ff8226"))
		for z in [-.39,.39]:
			parts.block(0,.12,z,.59,.49,.09,dark)
		parts.block(0,.12,.59,.4,.24,.03,shell)
	else:
		parts.block(0,.13,0,.51,.49,.96,shell)
		parts.block(0,.18,-.52,.39,.26,.15,dark)
		parts.block(0,.2,-.61,.3,.13,.04,Color("58fff0"))
		for x in [-.13,.13]:
			parts.block(x,.19,.73,.107,.12,1.06,dark)
			parts.block(x,.19,1.21,.15,.16,.21,Color("ff5a26"))
	parts.part(mount)
	parts.torso.free()
	parts.free()
