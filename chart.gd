extends RefCounted
# Looks for the navigation chart. main.gd owns the orbital model. This file only paints it.
# 0 keeps the original chart. On the map, C cycles the looks and 0–5 pick one.
const NAMES = ["CLASSIC","BLUEPRINT","ORRERY","SCOPE","HOLO DECK","STORYBOOK"]
const SIZES = [8.,10.,16.]
const INK = Color("11172c")
const TILT = .44
var style = 0
var g
var font

# Text, accent and highlight colors for the panels main.gd draws.
func palette():
	return [
		[Color.WHITE, Color("66f5da"), Color("ffc477")],
		[Color("eef6ff"), Color("9fd3ff"), Color("ffd27a")],
		[Color("f1dfbd"), Color("e0b26a"), Color("ff9a52")],
		[Color("9dffc1"), Color("4dff88"), Color("e6ff6a")],
		[Color("c8f6ff"), Color("5ae4ff"), Color("ff7ad9")],
		[Color("fff0c8"), Color("74faca"), Color("ffc94d")],
	][style]

func animated():
	return style in [3,4,5]

func clock():
	return Time.get_ticks_msec()*.001

func paint(game, plan):
	g = game
	font = ThemeDB.fallback_font
	match style:
		0: classic(plan)
		1: blueprint(plan)
		2: orrery(plan)
		3: scope(plan)
		4: holo(plan)
		5: storybook(plan)

# Shared helpers -----------------------------------------------------------

func text(pos, s, size, col, centered = false):
	if centered: pos.x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
	g.draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func width_of(s, size):
	return font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func body(i):
	return g.CENTER+g.planet(i,g.time)

func fill(col):
	g.draw_rect(Rect2(0,0,960,540),col)

func gradient(top, bottom):
	g.draw_polygon(PackedVector2Array([Vector2(0,0),Vector2(960,0),Vector2(960,540),Vector2(0,540)]),
		PackedColorArray([top,top,bottom,bottom]))

func dashed_circle(c, r, col, w, dashes):
	for k in dashes:
		var a = k*TAU/dashes
		g.draw_arc(c,r,a,a+TAU/dashes*.55,6,col,w,true)

func ellipse_points(c, rx, ry, n = 72):
	var pts = PackedVector2Array()
	for k in n+1:
		var a = k*TAU/n
		pts.append(c+Vector2(cos(a)*rx,sin(a)*ry))
	return pts

func hatch(c, r, col, spacing):
	var n = Vector2(1,1).normalized()
	var t = Vector2(1,-1).normalized()
	var d = -r+spacing*.5
	while d < r:
		var h = sqrt(r*r-d*d)
		g.draw_line(c+n*d-t*h,c+n*d+t*h,col,1)
		d += spacing

func triangle(tip_at, dir, length, half_width, col):
	var side = dir.orthogonal()
	g.draw_colored_polygon(PackedVector2Array([tip_at+dir*length,tip_at-dir*length*.6+side*half_width,tip_at-dir*length*.6-side*half_width]),col)

func stars():
	var rng = RandomNumberGenerator.new()
	rng.seed = 53
	for j in 420:
		g.draw_circle(Vector2(rng.randf()*960,rng.randf()*540),rng.randf_range(.3,1.1),Color(.62,.76,1,rng.randf_range(.15,.65)))

# 0  CLASSIC: the original chart ------------------------------------------

func classic(plan):
	var C = g.CENTER
	stars()
	for i in 3:
		g.draw_arc(C,g.radii[i],0,TAU,160,Color("293854"),1,true)
		var q = body(i)
		g.draw_arc(q,25,0,TAU,48,Color(g.COLORS[i],.4))
		g.draw_circle(q,SIZES[i],g.COLORS[i])
		g.draw_circle(q+Vector2(3,2),[6,8,13][i],g.COLORS[i].darkened(.45))
		text(q+Vector2(13,-13),g.NAMES[i],12,g.COLORS[i])
	for j in 10: g.draw_circle(C,15+j*2,Color(1,.55,.15,.035))
	g.draw_circle(C,15,g.GOLD)
	for a in plan.points: g.draw_circle(C+a,1,g.CYAN)
	if plan.hit >= 0: g.draw_arc(C+plan.target,25,0,TAU,48,g.GOLD,2)
	g.draw_arc(C+g.p,7,0,TAU,24,g.CYAN,1.5)
	g.draw_circle(C+g.p,3,Color.WHITE)
	g.draw_line(C+g.p,C+g.p+g.v.normalized()*16,Color.WHITE,2)

# 1  BLUEPRINT: drafting paper, dimensioned orbits, hatched bodies ----------

func blueprint(plan):
	var C = g.CENTER
	var bg = Color("143c6e")
	var line = Color("eef6ff")
	var high = palette()[2]
	fill(bg)
	for x in range(-480,481,20):
		g.draw_line(Vector2(C.x+x,0),Vector2(C.x+x,540),Color(1,1,1,.1 if x%100==0 else .04),1)
	for y in range(-280,281,20):
		g.draw_line(Vector2(0,C.y+y),Vector2(960,C.y+y),Color(1,1,1,.1 if y%100==0 else .04),1)
	# Bearing ring
	var R = 250.
	g.draw_arc(C,R,0,TAU,180,Color(line,.55),1,true)
	for d in range(0,360,5):
		var dir = Vector2.from_angle(deg_to_rad(d))
		g.draw_line(C+dir*R,C+dir*(R+(8. if d%30==0 else 3.)),Color(line,.55),1)
	for d in [90,180,270]:
		var dir = Vector2.from_angle(deg_to_rad(d-90))
		text(C+dir*(R-14)+Vector2(0,4),"%03d"%d,9,Color(line,.7),true)
	# Orbits with their radius called out at the top
	for i in 3:
		var r = g.radii[i]
		g.draw_arc(C,r,0,TAU,160,Color(line,.5),1,true)
		g.draw_line(C+Vector2(0,-r-4),C+Vector2(0,-r+4),Color(line,.7),1)
		text(C+Vector2(5,-r-4),"%d Mm"%roundi(r),9,Color(line,.65))
	# Star
	g.draw_circle(C,15,bg)
	hatch(C,15,Color(line,.5),3.5)
	g.draw_arc(C,15,0,TAU,40,line,1.5,true)
	g.draw_line(C-Vector2(24,0),C+Vector2(24,0),Color(line,.7),1)
	g.draw_line(C-Vector2(0,24),C+Vector2(0,24),Color(line,.7),1)
	# Planned trajectory as a dashed line
	var pts = plan.points
	for j in pts.size()-1:
		if j%4 < 2: g.draw_line(C+pts[j],C+pts[j+1],Color(line,.9),1.5)
	# Bodies with leader lines
	for i in 3:
		var q = body(i)
		var r = SIZES[i]
		dashed_circle(q,25,Color(line,.45),1,24)
		g.draw_circle(q,r,bg)
		hatch(q,r,Color(line,.45),3.)
		g.draw_arc(q,r,0,TAU,40,line,1.5,true)
		var elbow = q+Vector2(r*.7+12,-r*.7-12)
		g.draw_line(q+Vector2(r*.7,-r*.7),elbow,line,1)
		g.draw_line(elbow,elbow+Vector2(48,0),line,1)
		text(elbow+Vector2(3,-4),g.NAMES[i],10,line)
	if plan.hit >= 0:
		var t = C+plan.target
		dashed_circle(t,25,high,2,20)
		g.draw_line(t-Vector2(7,7),t+Vector2(7,7),high,2)
		g.draw_line(t-Vector2(7,-7),t+Vector2(7,-7),high,2)
	var s = C+g.p
	var dir = g.v.normalized()
	g.draw_arc(s,12,0,TAU,24,Color(line,.5),1,true)
	var side = dir.orthogonal()
	var hull = PackedVector2Array([s+dir*9,s-dir*5+side*5,s-dir*5-side*5,s+dir*9])
	g.draw_colored_polygon(hull,bg)
	g.draw_polyline(hull,line,1.5,true)

# 2  ORRERY: a brass clockwork model with arms from the star ---------------

func orrery(plan):
	var C = g.CENTER
	var brass = Color("c9974a")
	var dark = Color("4f321a")
	var cream = Color("f1dfbd")
	fill(Color("1a120d"))
	for j in 14: g.draw_circle(C,320-j*22,Color(.55,.33,.15,.03))
	# Engraved rings with rivets
	for i in 3:
		var r = g.radii[i]
		g.draw_arc(C,r,0,TAU,160,dark,5,true)
		g.draw_arc(C,r,0,TAU,160,Color(brass,.8),1.5,true)
		for k in 16:
			g.draw_circle(C+Vector2.from_angle(k*TAU/16+i*.2)*r,1.6,brass)
	# Arms with counterweights
	for i in 3:
		var q = body(i)
		var dir = (q-C).normalized()
		var weight = C-dir*(16+i*6)
		g.draw_line(weight,q,dark,6)
		g.draw_line(weight,q,brass,2.5)
		g.draw_circle(weight,3.5+i,dark)
		g.draw_circle(weight,2.5+i,brass)
	# Planned course in copper ink
	for j in plan.points.size():
		if j%2 == 0: g.draw_circle(C+plan.points[j],1.4,Color("e59a55"))
	# Geared star
	for j in 8: g.draw_circle(C,22+j*3,Color(1,.7,.3,.03))
	var gear = PackedVector2Array()
	var spin = g.time*.05
	for k in 64:
		gear.append(C+Vector2.from_angle(spin+k*TAU/64)*(23. if k%4 in [1,2] else 18.5))
	g.draw_colored_polygon(gear,brass)
	gear.append(gear[0])
	g.draw_polyline(gear,dark,1,true)
	g.draw_circle(C,14,Color("ffcf6b"))
	g.draw_circle(C+Vector2(-4,-4),7,Color(1,.95,.7,.7))
	g.draw_circle(C,3,dark)
	# Enamel planets in bezels with name plates
	for i in 3:
		var q = body(i)
		var r = SIZES[i]
		g.draw_arc(q,25,0,TAU,48,Color(brass,.35),1,true)
		g.draw_circle(q,r+3,dark)
		g.draw_circle(q,r+1.8,brass)
		g.draw_circle(q,r,g.COLORS[i].darkened(.4))
		g.draw_circle(q+Vector2(-r,-r)*.18,r*.78,g.COLORS[i])
		g.draw_circle(q+Vector2(-r,-r)*.42,r*.22,Color(1,1,1,.6))
		var w = width_of(g.NAMES[i],10)+12
		var plate = Rect2(q+Vector2(r+8,-r-14),Vector2(w,15))
		g.draw_rect(plate,dark)
		g.draw_rect(plate,brass,false,1)
		text(plate.position+Vector2(6,11),g.NAMES[i],10,cream)
	if plan.hit >= 0:
		var t = C+plan.target
		var high = palette()[2]
		g.draw_arc(t,27,0,TAU,48,high,2,true)
		for k in 4:
			var d = Vector2.from_angle(k*PI/2+PI/4)
			g.draw_line(t+d*22,t+d*32,high,2)
	var s = C+g.p
	var dir = g.v.normalized()
	var side = dir.orthogonal()
	g.draw_line(s,s+dir*18,cream,1.5)
	g.draw_colored_polygon(PackedVector2Array([s+dir*7,s+side*5,s-dir*7,s-side*5]),brass)
	g.draw_circle(s,2,cream)

# 3  SCOPE: phosphor radar with a sweep that lights up the planets ---------

func scope(plan):
	var C = g.CENTER
	var green = Color("4dff88")
	var high = palette()[2]
	fill(Color("03120a"))
	for j in 10: g.draw_circle(C,260-j*22,Color(.1,.6,.3,.02))
	for r in [50,100,150,200,250]:
		g.draw_arc(C,r,0,TAU,120,Color(green,.16),1,true)
	g.draw_line(C-Vector2(255,0),C+Vector2(255,0),Color(green,.14),1)
	g.draw_line(C-Vector2(0,255),C+Vector2(0,255),Color(green,.14),1)
	for d in range(0,360,10):
		var dir = Vector2.from_angle(deg_to_rad(d))
		g.draw_line(C+dir*250,C+dir*(256 if d%30==0 else 253),Color(green,.4),1)
	var sweep = fposmod(clock()*1.1,TAU)
	for k in 36:
		var a0 = sweep-k*.025
		g.draw_colored_polygon(PackedVector2Array([C,C+Vector2.from_angle(a0)*250,C+Vector2.from_angle(a0-.026)*250]),Color(green,.2*(1-k/36.)))
	g.draw_line(C,C+Vector2.from_angle(sweep)*250,Color(green,.8),1.5)
	for i in 3:
		g.draw_arc(C,g.radii[i],0,TAU,160,Color(green,.3),1,true)
	g.draw_circle(C,5,high)
	g.draw_arc(C,10,0,TAU,24,Color(high,.6),1,true)
	for a in plan.points: g.draw_circle(C+a,1.1,Color("b8ff6a",.8))
	for i in 3:
		var q = body(i)
		var lag = fposmod(sweep-(q-C).angle(),TAU)
		var glow = .25+.75*exp(-lag*1.2)
		dashed_circle(q,25,Color(green,.3),1,16)
		g.draw_circle(q,SIZES[i]*.55+2,Color(green,glow))
		g.draw_arc(q,SIZES[i]*.55+6,0,TAU,24,Color(green,glow*.5),1,true)
		text(q+Vector2(14,-8),g.NAMES[i],10,Color(green,.45+.55*glow))
		text(q+Vector2(14,4),"R %d"%roundi(g.radii[i]),8,Color(green,.4))
	if plan.hit >= 0:
		var t = C+plan.target
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var c = t+corner*30
			g.draw_line(c,c-Vector2(corner.x*9,0),high,2)
			g.draw_line(c,c-Vector2(0,corner.y*9),high,2)
		text(t+Vector2(0,-36),"TGT LOCK",9,high,true)
	var s = C+g.p
	triangle(s,g.v.normalized(),8,5,Color("dfffe8"))
	text(s+Vector2(10,14),"OWN",8,Color("dfffe8"))
	for y in range(0,540,3):
		g.draw_line(Vector2(0,y),Vector2(960,y),Color(0,0,0,.18),1)

# 4  HOLO DECK: the system tilted into a plane, bodies raised on stems -----

func hp(v):
	return g.CENTER+Vector2(0,30)+Vector2(v.x,v.y*TILT)

func holo(plan):
	var cyan = Color("5ae4ff")
	var pink = palette()[2]
	gradient(Color("030a18"),Color("0a1d36"))
	var t = clock()
	# Polar grid on the plane
	for r in range(40,281,40):
		g.draw_polyline(ellipse_points(hp(Vector2.ZERO),r,r*TILT),Color(cyan,.09),1,true)
	for d in range(0,360,30):
		var dir = Vector2.from_angle(deg_to_rad(d))
		g.draw_line(hp(dir*40),hp(dir*280),Color(cyan,.07),1)
	# Orbits: brighter on the near half
	for i in 3:
		var r = g.radii[i]
		var n = 120
		for k in n:
			var a = k*TAU/n
			var b = (k+1)*TAU/n
			g.draw_line(hp(Vector2.from_angle(a)*r),hp(Vector2.from_angle(b)*r),Color(cyan,.22+.5*clampf(sin(a)+.2,0,1)),1.5,true)
	for a in plan.points: g.draw_circle(hp(a),1.2,Color(cyan,.85))
	if plan.hit >= 0:
		var base = hp(plan.target)
		g.draw_polyline(ellipse_points(base,27,27*TILT,48),pink,2,true)
		g.draw_line(base,base-Vector2(0,60),Color(pink,.35),3)
	# Draw back to front
	var order = [[0.,-1]]
	for i in 3: order.append([g.planet(i,g.time).y,i])
	order.append([g.p.y,3])
	order.sort_custom(func(a,b): return a[0]<b[0])
	for entry in order:
		var i = entry[1]
		if i == -1:
			var base = hp(Vector2.ZERO)
			var top = base-Vector2(0,34)
			g.draw_polyline(ellipse_points(base,20,20*TILT,40),Color(Color("ffc477"),.5),1,true)
			g.draw_line(base,top,Color("ffc477",.5),2)
			for j in 10: g.draw_circle(top,15+j*2.5,Color(1,.6,.2,.035))
			g.draw_circle(top,15,Color("ffc477"))
			g.draw_circle(top+Vector2(-4,-4),8,Color(1,.95,.75,.6))
		elif i == 3:
			var base = hp(g.p)
			var top = base-Vector2(0,12)
			g.draw_line(base,hp(g.p+g.v.normalized()*18),Color.WHITE,2)
			g.draw_line(base,top,Color(1,1,1,.5),1)
			var d = PackedVector2Array([top+Vector2(0,-6),top+Vector2(5,0),top+Vector2(0,6),top+Vector2(-5,0)])
			g.draw_colored_polygon(d,Color.WHITE)
		else:
			var q = g.planet(i,g.time)
			var base = hp(q)
			var r = SIZES[i]
			var top = base-Vector2(0,16+r*1.4)
			var col = g.COLORS[i]
			g.draw_colored_polygon(ellipse_points(base,r*1.2,r*1.2*TILT,24),Color(0,0,0,.4))
			g.draw_polyline(ellipse_points(base,25,25*TILT,40),Color(col,.45),1,true)
			for k in 6:
				g.draw_line(base.lerp(top,k/6.),base.lerp(top,(k+.5)/6.),Color(col,.6),1)
			for j in 5: g.draw_circle(top,r+2+j*2,Color(col,.05))
			g.draw_circle(top,r,col.darkened(.45))
			g.draw_circle(top+Vector2(-r,-r)*.15,r*.82,col)
			g.draw_arc(top,r,PI*1.1,PI*1.6,12,Color(1,1,1,.7),1.5,true)
			text(top+Vector2(r+6,-2),g.NAMES[i],11,col)
	# Projector shimmer
	var band = fposmod(t*45,620)-40
	g.draw_rect(Rect2(0,band,960,22),Color(cyan,.04))
	for y in range(0,540,4):
		g.draw_line(Vector2(0,y),Vector2(960,y),Color(cyan,.025),1)

# 5  STORYBOOK: inked cel-shaded bodies, like the surface art -------------

func storybook(plan):
	var C = g.CENTER
	var cream = Color("fff0c8")
	var gold = palette()[2]
	gradient(Color("1b1540"),Color("3b1f57"))
	var rng = RandomNumberGenerator.new()
	rng.seed = 7
	for k in 6:
		var at = Vector2(rng.randf()*960,rng.randf()*540)
		var col = [Color("ff6fb5"),Color("4be0d0"),Color("8a6cff")][k%3]
		var size = rng.randf_range(90,170)
		for j in 8: g.draw_circle(at,size*(1-j/8.),Color(col,.022))
	for k in 90:
		var at = Vector2(rng.randf()*960,rng.randf()*540)
		if k%9 == 0 and absf(at.x-480) < 200:
			var l = rng.randf_range(3,6)
			g.draw_line(at-Vector2(l,0),at+Vector2(l,0),Color(cream,.8),1.2)
			g.draw_line(at-Vector2(0,l),at+Vector2(0,l),Color(cream,.8),1.2)
		else:
			g.draw_circle(at,rng.randf_range(.6,1.4),Color(cream,rng.randf_range(.3,.7)))
	var t = clock()
	# Dotted orbits
	for i in 3:
		var r = g.radii[i]
		var n = int(TAU*r/9)
		for k in n: g.draw_circle(C+Vector2.from_angle(k*TAU/n)*r,1.6,Color(cream,.28))
	# Arrival burst sits behind the planet
	if plan.hit >= 0:
		var at = C+plan.target
		for layer in 2:
			var burst = PackedVector2Array()
			for k in 16:
				burst.append(at+Vector2.from_angle(k*TAU/16+t*.4)*((36. if k%2==0 else 23.)+(3. if layer==0 else 0.)))
			g.draw_colored_polygon(burst,INK if layer==0 else gold)
	# Inked course with chevrons
	var pts = PackedVector2Array()
	for a in plan.points: pts.append(C+a)
	if pts.size() >= 2:
		g.draw_polyline(pts,INK,6,true)
		g.draw_polyline(pts,cream,2.5,true)
		for j in range(10,pts.size()-1,12):
			var dir = (pts[j+1]-pts[j-1]).normalized()
			triangle(pts[j],dir,8,6,INK)
			triangle(pts[j],dir,5,3.5,gold)
	# Sun with turning rays
	for k in 12:
		var a = t*.15+k*TAU/12
		g.draw_colored_polygon(PackedVector2Array([C+Vector2.from_angle(a-.16)*18,C+Vector2.from_angle(a)*37,C+Vector2.from_angle(a+.16)*18]),INK)
		g.draw_colored_polygon(PackedVector2Array([C+Vector2.from_angle(a-.1)*19,C+Vector2.from_angle(a)*33,C+Vector2.from_angle(a+.1)*19]),Color("ffd54a"))
	g.draw_circle(C,20,INK)
	g.draw_circle(C,17,Color("ff9f3a"))
	g.draw_circle(C+Vector2(-2.5,-2.5),14,Color("ffd54a"))
	g.draw_circle(C+Vector2(-7,-7),3,Color(1,1,1,.8))
	# Planets lit from the star
	for i in 3:
		var q = body(i)
		var r = SIZES[i]
		var col = g.COLORS[i]
		var sun = (C-q).normalized()
		dashed_circle(q,25,Color(col,.6),2,14)
		if i == 2: ring(q,r,false)
		g.draw_circle(q,r+3,INK)
		g.draw_circle(q,r,col.darkened(.45))
		g.draw_circle(q+sun*r*.18,r*.82,col)
		g.draw_circle(q+sun*r*.45,r*.2,Color(1,1,1,.75))
		if i == 2: ring(q,r,true)
		var w = width_of(g.NAMES[i],11)+14
		var pill = Rect2(q+Vector2(-w*.5,-r-29),Vector2(w,17))
		g.draw_rect(pill.grow_individual(-8.5,0,-8.5,0),INK)
		g.draw_circle(pill.position+Vector2(8.5,8.5),8.5,INK)
		g.draw_circle(pill.end-Vector2(8.5,8.5),8.5,INK)
		text(pill.position+Vector2(7,13),g.NAMES[i],11,col)
	# Little rocket with a flickering flame
	var s = C+g.p
	var dir = g.v.normalized()
	triangle(s-dir*8,-dir,6+2*sin(t*24),4,Color("ff7a3a"))
	triangle(s,dir,12,8,INK)
	triangle(s,dir,9,5.5,cream)

func ring(q, r, front):
	# Atlas gets a ring: back half behind the planet, front half over it.
	var pts = PackedVector2Array()
	for k in 33:
		var a = (PI if not front else 0.)+k*PI/32
		pts.append(q+Vector2(cos(a)*r*1.9,sin(a)*r*.55).rotated(-.35))
	g.draw_polyline(pts,INK,5,true)
	g.draw_polyline(pts,Color("e6d2ff"),2,true)
