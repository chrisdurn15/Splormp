extends Node2D

var bursts = []
const INK = Color("100f22")
const PAPER = Color("fff9d8")
var impacts = []
var sounds = []
var kills = 0
var flash = 0.
var origin = Vector2.ZERO
var facing = Vector2.RIGHT

func _ready():
	# Age existing bursts before the player can add a fresh impact this frame.
	process_priority = -1
	# Short synthesized transients. Generate once per landing.
	var noise = RandomNumberGenerator.new()
	noise.seed = 71
	for hit in [false,true]:
		var player = AudioStreamPlayer.new()
		add_child(player)
		var wave = AudioStreamWAV.new()
		wave.mix_rate = 22050
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		var samples = PackedByteArray()
		var count = 6200 if hit else 2800
		samples.resize(count*2)
		var phase = 0.
		for j in count:
			var t = float(j)/count
			phase += TAU*(60+210*exp(-9*t) if hit else 180+970*exp(-8*t))/22050.
			var v = sin(phase)*.53+noise.randf_range(-.45,.45)*(1 if hit else exp(-18*t))
			samples.encode_s16(j*2,int(23000*v*pow(1-t,4)))
		wave.data = samples
		player.stream = wave
		player.volume_db = -10
		player.max_polyphony = 4
		sounds.append(player)

func fire(start,aim):
	origin = start
	facing = aim
	flash = .085
	sounds[0].pitch_scale = randf_range(.94,1.06)
	sounds[0].play()
	queue_redraw()

func explode(pos,tint,kill=true):
	if kill: kills += 1
	var chips = []
	for j in 17:
		chips.append(Vector2.from_angle(randf()*TAU)*randf_range(45,215))
	bursts.append([pos,tint,chips,0.])
	sounds[1].pitch_scale = randf_range(.8,1.18)
	sounds[1].play()
	queue_redraw()

func _process(dt):
	if flash<=0 and bursts.is_empty() and impacts.is_empty(): return
	for i in range(impacts.size()-1,-1,-1):
		impacts[i][3] += dt
		if impacts[i][3]>=.19: impacts.remove_at(i)
	flash -= dt
	for i in range(bursts.size()-1,-1,-1):
		bursts[i][3] += dt
		if bursts[i][3]>.38: bursts.remove_at(i)
	queue_redraw()

func _draw():
	if flash>0:
		var p = origin+facing*18
		var power = flash/.085
		for angle in [-.75,0.,.75]:
			draw_line(p,p+facing.rotated(angle)*power*(34 if angle==0 else 17),Color("ffab36"),6)
		draw_circle(p,9*power,Color("fff9d9"))
	for b in bursts:
		var t = b[3]
		if t<.16:
			draw_arc(b[0],6+t*215,0,TAU,18,Color(b[1],1-t/.16),3)
			draw_circle(b[0],maxf(0,14-t*115),Color.WHITE)
		for j in b[2].size():
			var pt = b[0]+b[2][j]*t+Vector2.DOWN*235*t*t
			var size = (1-t/.38)*(5+j%7)
			draw_rect(Rect2(pt,Vector2.ONE*size),[b[1],Color("ffbd49"),Color.WHITE,Color("181b37")][j%4])

	for hit in impacts: draw_hit(hit)

# Hold two graphic poses before the debris takes over. Localized to the hit.
func impact(where,lethal):
	impacts.append([where,facing.angle(),lethal,0.])
	queue_redraw()

func star(center,angle,radius,fill):
	var points = PackedVector2Array()
	for i in 24:
		var length = [.99,.29,.55,.34,.68,.24][i%6]
		var delta = Vector2.from_angle(i*TAU/24.)*length*radius
		delta.y *= .79
		points.append(center+delta.rotated(angle))
	draw_colored_polygon(points,fill)

func draw_hit(hit):
	var p = hit[0]
	var angle = hit[1]
	var t = hit[3]
	var size = 1. if hit[2] else .52
	if t<.044:
		star(p,angle,86*size,INK)
		star(p,angle+.04,66*size,PAPER)
		star(p,angle+.28,38*size,INK)
		draw_circle(p,7*size,PAPER)
	elif t<.104:
		star(p,angle+.22,92*size,INK)
		star(p,angle+.22,80*size,Color("ff5726"))
		star(p,angle+.16,53*size,Color("ffca39"))
		star(p,angle+.21,36*size,PAPER)
	for j in 9:
		var v = Vector2.from_angle(angle+j*TAU/9.)
		var start = p+v*size*(25+310*t)
		var length = (1.-t/.19)*(30+12*(j%3))*size
		var w = v.orthogonal()*size*(2.7 if j%2 else 1.5)
		draw_colored_polygon(PackedVector2Array([start-w,start+w,start+v*length]),INK if j%2 else PAPER)
