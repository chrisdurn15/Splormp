extends RefCounted
# Five cameras over one planar state. Angles are clockwise from map +X.
const VIEWS = ["Chase","System","Compass","Track","Table"]
const MINT = Color("65efd1")
const GOLD = Color("ffc16a")
const TEXT = Color("d8e8f7")
const DIM = Color("8ca6bd")
const GRID = Color("2e5064")
const DARK = Color("07101f")
const UP = Vector2.UP
const RIGHT = Vector2.RIGHT
var active = false
var view = 0
var heading = 0.
var amount = 0.
var target = 1
var table_angle = -.46
var zoom = 1.
var g
var lens
var hull
var sprite
var preview
var origin = Vector2.ZERO
var anchor = Vector2.ZERO
var scale_px = 1.
var tilt = 1.
var north = 0.
var dragging = false
var turning = false
var chase = 0.
var last_yaw = INF
var notice_time = 0.
var current_plan
var inertial = Vector2.ZERO

func attach(game,viewport,camera,assembly,portrait):
	g = game
	preview = viewport
	lens = camera
	hull = assembly
	sprite = portrait
	dragging = false
	turning = false

func toggle():
	if active:
		# Convert an inertial impulse back to the original two map axes.
		var a = g.v.normalized()
		var b = g.p.normalized()
		var d = a.cross(b)
		if absf(d)<.00001 and amount>0.:
			g.message = "Clear burn before switching axes"
			notice_time = 3.
			g.queue_redraw()
			return
		g.burn = Vector2(inertial.cross(b),a.cross(inertial))/d if amount>0. else Vector2.ZERO
		active = false
		g.show_map()
	else:
		var impulse = g.impulse()
		amount = impulse.length()
		heading = impulse.angle() if amount>.00001 else g.v.angle()
		chase = heading
		active = true
		sync()
	g.queue_redraw()

func sync():
	inertial = Vector2.from_angle(heading)*amount

func steer(delta):
	if notice_time>0.:
		notice_time -= delta
		if notice_time<=0.: g.queue_redraw()
	var previous = [heading,amount,table_angle,chase]
	var turn = Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
	var thrust = Input.get_axis("ui_down","ui_up")+int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S))
	var fine = .12 if Input.is_key_pressed(KEY_SHIFT) else 1.
	heading += turn*delta*1.65*fine
	amount = clampf(amount+thrust*delta*3.5*fine,0.,24.*log((g.dry+g.fuel)/g.dry))
	if view==4: table_angle += (int(Input.is_key_pressed(KEY_E))-int(Input.is_key_pressed(KEY_Q)))*delta
	chase = lerp_angle(chase,heading,1.-exp(-5.*delta))
	if absf(angle_difference(chase,heading))<.0001: chase = heading
	if previous != [heading,amount,table_angle,chase]: g.queue_redraw()
	sync()

func key(k):
	if k>=KEY_1 and k<=KEY_5: view = k-KEY_1
	elif k==KEY_C: view = (view+1)%5
	elif k==KEY_TAB: target = (target+1)%3
	elif k==KEY_P: heading = g.v.angle()
	elif k==KEY_X: amount = 0.
	else: return false
	dragging = false
	turning = false
	sync()
	g.queue_redraw()
	return true

func mouse(event):
	if event is InputEventMouseButton:
		g.queue_redraw()
		if event.button_index==MOUSE_BUTTON_LEFT:
			dragging = event.pressed
			if dragging and event.position.y<48 and event.position.x<565:
				view = clampi(int((event.position.x-15)/110),0,4)
				dragging = false
		if event.button_index==MOUSE_BUTTON_RIGHT: turning = event.pressed
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom = clampf(zoom*(1.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.15),.5,5.)
	elif event is InputEventMouseMotion:
		if turning and view==4:
			table_angle -= event.relative.x*.008
			g.queue_redraw()
	else: return
	if not dragging or event.position.y>=445: return
	g.queue_redraw()
	var pos = event.position
	if view==0:
		if event is InputEventMouseButton: heading = chase+(pos.x-480.)/191.
		else: heading += event.relative.x*.006
	elif view==3 and pos.x<443:
		heading = target_angle()+(pos.x-220.)/115.
	else:
		var offset = pos-project(g.p)
		if offset.length()<6: return
		heading = Vector2(offset.x,offset.y/tilt).angle()+north
	sync()

func target_angle():
	return (g.planet(target,g.time)-g.p).angle()

func project(point):
	var d = (point-anchor).rotated(-north)*scale_px
	return origin+Vector2(d.x,d.y*tilt)

func layout(center,focus,bearing,scale_factor,squash=1.):
	origin = center
	anchor = focus
	north = bearing
	scale_px = scale_factor
	tilt = squash

func zoom_on_ship():
	origin = project(g.p)
	anchor = g.p
	scale_px *= zoom

func ship(pos,size,bearing,elevation):
	# +Z is the nose. Match the model's projected heading to the plot.
	var yaw = PI*.5-heading+bearing
	var height = size/336.
	var angle = deg_to_rad(elevation)
	var moved = last_yaw!=yaw or not is_equal_approx(sprite.scale.x,height)
	last_yaw = yaw
	sprite.position = pos
	sprite.scale = Vector2.ONE*height
	lens.size = 3.35 if g.fittings==[0,0] else 4.48
	lens.position = Vector3(0,sin(angle),cos(angle))*7
	lens.look_at(Vector3.ZERO)
	hull.rotation.y = yaw
	if moved or preview.get_meta("view",-1)!=view:
		preview.set_meta("view",view)
		preview.render_target_update_mode = SubViewport.UPDATE_ONCE

func txt(pos,s,size=12,col=TEXT,center=false):
	if center: pos.x -= ThemeDB.fallback_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
	g.label(pos.round(),s,size,col)

func line(a,b,col,w=1.):
	g.draw_line(a,b,col,w,true)

func circle(pos,r,col,w=1.):
	g.draw_arc(pos,r,0,TAU,96,col,w,true)

func arrow(pos,dir,color,r=6.):
	var d = dir.normalized()*r
	g.draw_colored_polygon(PackedVector2Array([pos+d,pos-d+.65*d.orthogonal(),pos-d*.5,pos-d-.65*d.orthogonal()]),color)

func bracket(pos,r,col):
	for x in [-1,1]:
		for y in [-1,1]:
			var q = pos+Vector2(x,y)*r
			line(q,q-Vector2(x,0)*minf(r*.55,15.),col,1.6)
			line(q,q-Vector2(0,y)*minf(r*.55,15.),col,1.6)

func sphere(pos,r,col,star=false):
	for j in range(12,0,-1):
		g.draw_circle(pos,r+j*(r*.13+1),Color(col,.027 if star else .013))
	if star:
		g.draw_circle(pos,r,Color("fff3d1"),true,-1,true)
		return
	g.draw_circle(pos,r,col.darkened(.79),true,-1,true)
	for j in 32:
		var f = j/32.
		var c = col.darkened(.67).lerp(col,smoothstep(0.,.75,f)).lerp(Color("fff2dc"),.61*pow(f,4))
		g.draw_circle(pos-Vector2(.33,.36)*r*f,r*(1.-f),c,true,-1,true)
	g.draw_arc(pos,r,PI*.87,PI*1.68,32,col,1.2,true)

func bearing(degrees):
	return "%03d"%posmod(roundi(rad_to_deg(degrees)+90),360)

func tape(x,y,w,angle):
	g.draw_rect(Rect2(x-w*.5,y,w,31),Color("081f25e5"))
	var deg = rad_to_deg(angle)+90
	for i in range(floori(deg/3.)-20,floori(deg/3.)+21):
		var px = x+(i*3.-deg)*w/120.
		line(Vector2(px,y),Vector2(px,y+(10 if i%5==0 else 4)),MINT)
		if i%5==0: txt(Vector2(px,y+25),"%03d"%posmod(i*3,360),10,MINT,true)
	arrow(Vector2(x,y+39),UP,MINT,5)

func marker(pos):
	circle(pos,8,MINT,1.6)
	for v in [RIGHT,UP,-RIGHT,-UP]: line(pos+v*8,pos+v*14,MINT,1.4)

func map_path(points,color,dashed=false):
	var last = project(g.p)
	var distance = 0.
	for a in points:
		var pt = project(a)
		distance += pt.distance_to(last)
		if not dashed or fmod(distance,11.)<6.:
			line(last,pt,color,1.9 if dashed else 1.25)
		last = pt

func tracks():
	for i in 3:
		g.draw_polyline(g.chart.ellipse_points(project(Vector2.ZERO),g.radii[i]*scale_px,g.radii[i]*scale_px*tilt,160),Color(g.COLORS[i],.26),1.1,true)
	var sun = project(Vector2.ZERO)
	sphere(sun,11,GOLD,true)
	if amount>.001: map_path(g.forecast(true).points,Color(MINT,.45))
	map_path(current_plan.points,GOLD,true)
	if current_plan.hit>=0:
		var encounter = project(current_plan.target)
		g.draw_polyline(g.chart.ellipse_points(encounter,25*scale_px,25*scale_px*tilt),Color(GOLD,.67),1.2,true)
		bracket(project(current_plan.points.back()),7,GOLD)

func planets(lift=0.):
	for i in 3:
		var base = project(g.planet(i,g.time))
		var pt = base+UP*lift
		if not Rect2(6,54,948,370).has_point(pt): continue
		if lift>0:
			line(base,pt,Color(g.COLORS[i],.6))
			circle(base,3,g.COLORS[i])
		var center = project(g.p)
		if view==4: center += UP*35
		var gap = [0.,39.,81.,19.,61.][view]
		if pt.distance_to(center)<gap:
			var shifted = center+Vector2(1,1 if center.y<305 else -1).normalized()*gap
			line(pt,shifted,g.COLORS[i])
			pt = shifted
		var r = [8.,10.,14.][i]+lift*.15
		sphere(pt,r,g.COLORS[i])
		if i==target: bracket(pt,r+6,MINT)
		var label = pt+Vector2(0,-r-10 if pt.y>95 else r+21)
		if label.distance_to(center)<gap: label = pt+Vector2(0,r+20)
		txt(label,g.NAMES[i],11,g.COLORS[i],true)

func vectors(pos,r):
	var facing = Vector2.from_angle(heading-north)
	var coast = g.v.rotated(-north)
	facing = Vector2(facing.x,facing.y*tilt).normalized()
	coast = Vector2(coast.x,coast.y*tilt).normalized()
	line(pos+coast*r,pos+coast*(r+29),MINT,1.5)
	marker(pos+coast*(r+34))
	line(pos+facing*r,pos+facing*(r+15),GOLD,2)
	arrow(pos+facing*(r+20),facing,GOLD,6)

func radar(c,r):
	g.draw_circle(c,r+4,DARK)
	circle(c,r+3,GRID,1.4)
	var scale_map = r/maxf(235.,g.p.length()+10)
	for i in 3:
		circle(c,g.radii[i]*scale_map,Color(MINT,.25))
		g.draw_circle(c+g.planet(i,g.time)*scale_map,2.7,g.COLORS[i])
	g.draw_circle(c,3,GOLD)
	for j in range(0,current_plan.points.size(),4):
		var p = current_plan.points[j]*scale_map
		if p.length()<r: g.draw_circle(c+p,.95,GOLD)
	arrow(c+g.p*scale_map,Vector2.from_angle(heading),Color.WHITE,4.)

func sky(c,angle,span):
	# Azimuth is linear. Range compresses toward the skyline.
	for i in [-1,0,1,2]:
		var rel = (Vector2.ZERO if i<0 else g.planet(i,g.time))-g.p
		var offset = wrapf(rel.angle()-angle,-PI,PI)
		var x = c.x+offset*span
		if absf(offset)>1.86:
			if i==target:
				var dir = signf(offset)
				var edge = c+Vector2(dir*span*1.74,-53)
				arrow(edge,RIGHT*dir,MINT)
				txt(edge-Vector2(dir*43,-4),g.NAMES[i],11,MINT,true)
			continue
		var pt = Vector2(x,c.y-119+112./(1.+rel.length()*.017))
		var r = 15. if i<0 else clampf(460./(rel.length()+6)+13.,13.,69.)
		var col = GOLD if i<0 else g.COLORS[i]
		sphere(pt,r,col,i==-1)
		if i<0:
			line(pt-RIGHT*85,pt+RIGHT*85,Color(GOLD,.3))
			continue
		txt(pt+UP*(r+17),g.NAMES[i],13,MINT if i==target else col,true)
		if i==target:
			bracket(pt,r+10,MINT)
			txt(pt+Vector2(0,r+28),"%d km"%roundi(rel.length()*1000),11,MINT,true)

func pursuit():
	tape(480,60,408,heading)
	var axis = chase+PI/2
	sky(Vector2(480,247),chase,191.)
	var last = Vector2(480,347)
	for j in current_plan.points.size():
		var d = current_plan.points[j]-g.p
		var pt = Vector2(480+191*wrapf(d.angle()-chase,-PI,PI),128+219/(1+d.length()*.025))
		if absf(pt.x-last.x)<360 and j%4<2: line(last,pt,GOLD,1.8)
		last = pt
	if current_plan.hit>=0 and absf(last.x-480)<424:
		bracket(last,8,GOLD)
		txt(last+Vector2(0,-15),current_plan.text,11,GOLD,true)
	var facing = wrapf(heading-chase,-PI,PI)
	arrow(Vector2(480,358)+Vector2(sin(facing),-cos(facing))*57,UP.rotated(facing),GOLD)
	var pro = Vector2(480+clampf(191*wrapf(g.v.angle()-chase,-PI,PI),-421,421),268)
	marker(pro)
	txt(pro+Vector2(0,27),"PROGRADE",10,MINT,true)
	ship(Vector2(480,358),162,axis,32)
	radar(Vector2(867,352),68)
	txt(Vector2(36,405),"DRAG   Pan heading",11,DIM)

func system():
	layout(Vector2(480,245),Vector2.ZERO,0.,minf(.83,132./maxf(150.,g.p.length())))
	zoom_on_ship()
	tracks()
	planets()
	var pt = project(g.p)
	vectors(pt,20)
	ship(pt,51,0.,86)
	txt(Vector2(32,95),"NORTH UP",13,MINT)
	txt(Vector2(32,116),"Click a bearing from the hull",11,DIM)
	txt(Vector2(32,134),"Wheel   Range",11,DIM)
	tape(480,54,308,heading)

func compass():
	var c = Vector2(480,250)
	layout(c,g.p,g.v.angle()+PI/2,1.0*zoom)
	for r in [55,101,149,181]:
		circle(c,r,Color(MINT,.16))
	for j in 72:
		var dir = UP.rotated(j*TAU/72.)
		line(c+dir*171,c+dir*(181 if j%3==0 else 175),Color(MINT,.54))
	tracks()
	planets()
	for i in 4:
		var d = UP.rotated(i*PI*.5)
		txt(c+d*161+Vector2(0,4),["PRO","90°","RETRO","270°"][i],10,MINT,true)
	var rot = heading-g.v.angle()
	g.draw_arc(c,127,-PI*.5,-PI*.5+wrapf(rot,-PI,PI),64,GOLD,2,true)
	vectors(c,100)
	ship(c,145,north,76)
	txt(Vector2(30,95),"VELOCITY UP",13,MINT)
	txt(Vector2(30,123),"%+.1f°"%rad_to_deg(wrapf(rot,-PI,PI)),22,GOLD)
	txt(Vector2(30,143),"from prograde",12,DIM)
	txt(Vector2(30,411),"Drag the dial   /   P   Align",11,DIM)

func tracking():
	var aim = target_angle()
	sky(Vector2(220,264),aim,111.)
	tape(220,67,320,heading)
	var drift = wrapf(heading-aim,-PI,PI)
	txt(Vector2(220,414),"NOSE   %+.1f°   FROM   %s"%[rad_to_deg(drift),g.NAMES[target]],12,GOLD,true)
	ship(Vector2(220,331),167,aim+PI/2,28)
	# Plot north-up, with the steering ray rooted at the actual ship position.
	g.draw_rect(Rect2(443,50,517,391),Color("091926"))
	line(Vector2(443,50),Vector2(443,441),GRID,1.4)
	layout(Vector2(704,246),Vector2.ZERO,0.,minf(.78,169./maxf(215.,g.p.length())))
	tracks()
	planets()
	var pt = project(g.p)
	line(pt,pt+Vector2.from_angle(heading)*64,GOLD,1.8)
	arrow(pt,Vector2.from_angle(heading),TEXT)
	line(pt,project(g.planet(target,g.time)),Color(MINT,.55))
	txt(Vector2(458,74),"PLOT   /   Click to steer",11,MINT)
	txt(Vector2(458,428),"TAB    Change target",11,DIM)

func table():
	layout(Vector2(480,242),Vector2.ZERO,table_angle,minf(1.48,226./maxf(1.,g.p.length())),.46)
	zoom_on_ship()
	var c = project(Vector2.ZERO)
	for j in range(0,360,15):
		line(c,project(Vector2.from_angle(deg_to_rad(j))*248),Color(GRID,.32))
	for r in range(30,251,30):
		g.draw_polyline(g.chart.ellipse_points(c,r*scale_px,r*scale_px*tilt,128),Color(GRID,.36),1,true)
	tracks()
	planets(29)
	var base = project(g.p)
	var pt = base+Vector2(0,-35)
	line(base,pt,MINT,1.3)
	circle(base,4,MINT)
	vectors(pt,38)
	ship(pt,85,north,rad_to_deg(asin(tilt)))
	txt(Vector2(26,76),"Q / E    Orbit camera     ·     Wheel    Zoom",11,DIM)
	txt(Vector2(26,421),"Click the plane to steer from the ship’s footpoint",11,DIM)

func draw(plan):
	current_plan = plan
	g.chart.gradient(Color("040712"),Color("101c32"))
	g.chart.stars()
	match view:
		0: pursuit()
		1: system()
		2: compass()
		3: tracking()
		4: table()
	instruments()
	if notice_time>0.:
		g.draw_rect(Rect2(282,409,396,30),DARK)
		txt(Vector2(480,429),g.message,13,GOLD,true)

func instruments():
	g.draw_rect(Rect2(0,0,960,48),DARK)
	line(Vector2(0,48),Vector2(960,48),GRID)
	for i in 5:
		var x = 15+i*110
		if i==view:
			g.draw_rect(Rect2(x,8,104,34),Color("12323a"))
			line(Vector2(x,46),Vector2(x+104,46),MINT,2)
		txt(Vector2(x+52,30),"%d   %s"%[i+1,VIEWS[i].to_upper()],12,MINT if i==view else DIM,true)
	txt(Vector2(592,30),"HDG  %s°"%bearing(heading),13,GOLD)
	txt(Vector2(697,30),["PAUSED","×1,000","×6,000","×30,000"][g.warp],12,MINT)
	txt(Vector2(808,30),"N   /   CHARTS",12,TEXT)
	g.draw_rect(Rect2(0,443,960,97),DARK)
	line(Vector2(0,443),Vector2(960,443),GRID)
	for x in [225,477,690]: line(Vector2(x,454),Vector2(x,501),GRID)
	txt(Vector2(22,465),"PROPELLANT    /    %.2f km/s Δv"%(24*log((g.dry+g.fuel)/g.dry)),11,MINT)
	txt(Vector2(22,491),"%.1f t"%g.fuel,18,TEXT)
	g.draw_rect(Rect2(90,481,113,6),GRID)
	g.draw_rect(Rect2(90,481,113*g.fuel/24.,6),MINT)
	txt(Vector2(241,465),"BURN   /   %.2f km/s"%amount,11,GOLD)
	txt(Vector2(241,490),"PRO %+.2f    RAD %+.2f"%[inertial.dot(g.v.normalized()),inertial.dot(g.p.normalized())],13,GOLD)
	txt(Vector2(494,465),"NEXT ENCOUNTER",11,MINT)
	txt(Vector2(494,490),current_plan.text,15,TEXT)
	txt(Vector2(707,465),"TRACK   /   TAB",11,MINT)
	txt(Vector2(707,490),"%s    %d km"%[g.NAMES[target],roundi(g.p.distance_to(g.planet(target,g.time))*1000)],14,TEXT)
	txt(Vector2(22,524),"A D   Turn      W S   Δv      Shift   Fine      Enter   Burn      X   Clear      Space   Pause      T   Warp      L   Land      G   Hangar",12,DIM)
	txt(Vector2(828,524),"F   Sail "+("ON" if g.sail else "OFF"),12,MINT if g.sail else DIM)
