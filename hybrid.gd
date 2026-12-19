extends Node2D
# Render treatments share one world. Keep text and combat cues at native resolution.
const LOOKS = ["HYBRID","MINIATURE","COMIC","GOUACHE","FACETS","NIGHTFALL","HANDHELD","FIELD SKETCH"]
var game
var surface_mesh
var original
var paint = ShaderMaterial.new()
var landscape = ShaderMaterial.new()
var hull = MeshInstance3D.new()
var screen = ColorRect.new()
var active = false
const BLACK = Color("11172c")
const CREAM = Color("fff0c8")
const ORANGE = Color("ff873d")
const MINT = Color("74faca")

func setup(g,ball):
	game = g
	surface_mesh = ball
	original = ball.material_override
	paint.shader = preload("res://cel.gdshader")
	landscape.shader = preload("res://palette.gdshader")
	landscape.set_shader_parameter("ice",g.site==0)
	screen.size = Vector2(960,540)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.material = ShaderMaterial.new()
	screen.material.shader = preload("res://print.gdshader")
	g.add_child(screen)
	g.home.add_child(hull)
	hull.mesh = load("res://art/"+g.SHIPS[g.ship]+".obj")
	hull.scale = Vector3.ONE*.28
	hull.rotation.y = -.96
	hull.position.y = .21
	for j in hull.mesh.get_surface_count():
		var c = hull.mesh.surface_get_material(j).albedo_color
		var mat = ShaderMaterial.new()
		mat.shader = paint.shader
		mat.set_shader_parameter("hull",true)
		mat.set_shader_parameter("tint",CREAM if c.g>.8 else (Color("fc5121") if c.r>.6 else Color("163451")))
		hull.set_surface_override_material(j,mat)
	apply(g.hybrid)

func style(node):
	if node is MultiMeshInstance3D and node!=game.home:
		node.material_override = paint if active else null
	for child in node.get_children(): style(child)

func apply(enabled):
	landscape.set_shader_parameter("treatment",game.ground_style)
	for mat in [paint,landscape,screen.material]:
		mat.set_shader_parameter("look_id",game.render_style)
	for j in hull.mesh.get_surface_count():
		hull.get_surface_override_material(j).set_shader_parameter("look_id",game.render_style)
	active = enabled
	visible = enabled
	screen.visible = enabled
	hull.visible = enabled
	game.home.layers = 0 if enabled else 1
	surface_mesh.material_override = landscape if enabled else original
	style(game.world)
	for i in [0,1,2]: game.hud.get_child(i).visible = not enabled
	game.region_label.visible = not enabled
	game.cam.position = Vector3(0,11 if enabled else 16,14).normalized()*250
	game.cam.look_at(Vector3.ZERO)
	queue_redraw()

func _exit_tree():
	screen.queue_free()

func txt(x,y,s,size=13,c=CREAM):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func panel(x,y,w,h):
	var r = Rect2(x,y,w,h)
	draw_rect(r,BLACK)
	draw_rect(r.grow(-3),Color("485062"),false,1)

func _draw():
	if game.mode!="ground": return
	panel(16,14,264,67)
	draw_rect(Rect2(25,24,4,22),ORANGE)
	txt(37,40,game.NAMES[game.site]+"    /    "+game.terrain.REGIONS[game.site][game.terrain.region(game.globe.basis.inverse()*Vector3.UP)].to_upper(),15)
	txt(26,65,"SUIT",12,MINT)
	for i in 10:
		draw_rect(Rect2(66+i*16,55,13,10),MINT if game.hp>i*10 else Color("373c54"))
	txt(232,65,str(ceili(game.hp)),13)
	panel(298,14,344,67)
	txt(311,34,"T   "+["FRACTURES","DRIFTS","STRATA","BLEND"][game.ground_style]+"     /     Y   "+["PILLARS","OUTCROPS","VEINS"][game.ore_style],13,MINT)
	var mode = "1–8    /    %02d    %s"%[game.render_style+1,LOOKS[game.render_style]]
	if game.render_style==2: mode += "     I   IMPACTS "+("ON" if game.impacts_enabled else "OFF")
	txt(311,51,mode,13,ORANGE)
	txt(311,69,"[   ]   CHANGE PODS       K   SHAKE "+("ON" if game.shake_enabled else "OFF"),11)
	panel(660,14,284,67)
	for i in 3:
		var x = 673+i*90
		var col = [MINT,ORANGE,Color("e6a0ff")][i]
		txt(x,38,["ICE","TI","FLUX"][i],12,col)
		txt(x+51,38,"%02d"%game.stock[i],14)
	txt(673,65,"HOSTILES    %02d      /      KILLS    %03d"%[game.swarm.size(),game.fx.kills],13)
	panel(16,468,928,57)
	txt(28,491,game.hud.get_child(1).text,14)
	txt(28,514,"E  DRILL    Z  GLOBE    L  LAUNCH    H  STYLE    WHEEL  ZOOM",12,MINT)
	txt(601,514,"ALT  %+.1f m     /     SHIP  %.1f m"%[snappedf(-game.globe.position.y-game.radius,.1),game.home.position.normalized().angle_to(game.globe.basis.inverse()*Vector3.UP)*game.radius],12,ORANGE)
