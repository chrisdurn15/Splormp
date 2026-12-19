extends RefCounted

# Build a single batch per landmark, sharing the hull renderer's cube format.
static func create(site,relay,seed_value):
	var a = preload("res://actor.gd").new()
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_value
	var rock = Color("223351") if site==0 else Color("322039")
	var cap = Color("bbecff") if site==0 else Color("bc4e63")
	var lamp = Color("ff772e") if site==0 else Color("ffc547")
	if relay:
		for j in 3:
			a.block(0,.1+j*.17,0,2.1-j*.42,.19,1.42-j*.23,rock.lightened(.08*j))
		if site==0:
			# Striped mast and a broken parabolic receiver.
			for j in 7:
				a.block(0,.56+j*.21,0,.19,.22,.2,lamp if j%2 else cap)
			for j in range(-4,5):
				for k in range(-4,5):
					var r = j*j+k*k
					if r<=17 and not (j>1 and k>0):
						a.block(j*.19,2+r*.027+j*.085,k*.19,.2,.14,.2,cap if r<14 else rock)
			a.block(0,2.44,0,.08,.86,.08,rock)
			a.block(0,2.9,0,.17,.17,.17,lamp)
		else:
			for side in [-1,1]:
				for j in 8:
					a.block(side*(.81-.03*j),.65+j*.3,0,.4,.28,.49,rock)
					a.block(side*(.81-.03*j),.65+j*.3,.25,.11,.18,.06,lamp)
			a.block(0,3,0,1.72,.38,.62,cap)
			a.block(0,2.04,0,.26,.75,.26,lamp)
	else:
		for j in rng.randi_range(4,10):
			var x = rng.randf_range(-.75,.75)
			var z = rng.randf_range(-.39,.39)
			var h = rng.randf_range(.18,1.15)*(1-absf(x)*.8)
			var w = rng.randf_range(.16,.43)
			a.block(x,h*.5-.05,z,w,h,w,rock.lightened(rng.randf_range(0,.16)))
			a.block(x,h-.02,z,w,.09,w,cap)
			if site and j%3==0: a.block(x,h*.44,z+w*.51,.05,h*.56,.04,lamp)
	var result = preload("res://styles.gd").batch_of(a.pieces)
	a.torso.free()
	a.free()
	return result
