extends Node2D

var bursts = []
const INK = Color("100f22")
const PAPER = Color("fff9d8")
var impacts = []
var word = ""
var word_center = Vector2.ZERO
var word_age = 0.
var word_cooldown = 0.
var quiet_kills = 0
var lettering = FontVariation.new()
var sounds = []
var kills = 0
var flash = 0.
var comic = false
var endpoint = Vector2.ZERO
var force = 1.
var shot_time = 1.
var origin = Vector2.ZERO
var facing = Vector2.RIGHT

func _ready():
	# Age existing bursts before the player can add a fresh impact this frame.
	process_priority = -1
	lettering.base_font = ThemeDB.fallback_font
	lettering.variation_embolden = 1.15
	lettering.variation_transform = Transform2D(Vector2.RIGHT,Vector2(-.22,1.),Vector2.ZERO)
	# Short synthesized transients. Generate once per landing.
	var noise = RandomNumberGenerator.new()
	noise.seed = 71
	for hit in [false,true]:
		var player = AudioStreamPlayer.new()
		add_child(player)
		var wave = AudioStreamWAV.new()
		wave.mix_rate = 22050 if hit else 44100
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		var samples = PackedByteArray()
		var count = 6200 if hit else 7056
		samples.resize(count*2)
		var phase = 0.
		var previous = 0.
		for j in count:
			var t = float(j)/count
			var hz = 60+210*exp(-9*t) if hit else 92+520*exp(-21*t)
			phase += TAU*hz/wave.mix_rate
			var crack = noise.randf_range(-1.,1.)
			var v = sin(phase)*.53+crack*.45
			if not hit:
				# A short, bright snap over a falling thump, then the action clicks shut.
				var seconds = float(j)/wave.mix_rate
				var snap = (crack-.68*previous)*exp(-seconds*155.)
				previous = crack
				var body = sin(phase)+.28*sin(phase*2.1)
				var bolt = exp(-absf(seconds-.052)*440.)
				var metal = sin(TAU*2380.*seconds)+.6*sin(TAU*3710.*seconds)
				v = tanh(2.9*snap+.88*body+.57*crack*exp(-seconds*43.)+
					(.34*metal+.66*crack)*bolt+.43*metal*exp(-seconds*220.))
			samples.encode_s16(j*2,int(27000*v*pow(1-t,4 if hit else 2)))
		wave.data = samples
		player.stream = wave
		player.volume_db = -10
		player.max_polyphony = 4
		sounds.append(player)

func kick():
	return force*pow(maxf(0.,1.-shot_time/.135),2)

# Visual impulse only. One small rebound, with no accumulated drift on automatic fire.
func view_kick():
	if shot_time>=.12: return Vector2.ZERO
	var t = shot_time/.12
	return -facing*1.65*force*cos(t*TAU)*pow(1.-t,2)

func fire(gun,accent):
	comic = accent
	shot_time = 0.
	force = clampf(.65+gun.interval*1.8,.74,1.52)
	flash = .105 if comic else .085
	sounds[0].pitch_scale = randf_range(.96,1.04)/sqrt(force)
	sounds[0].volume_db = -8.+(force-1.)*5.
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
	shot_time += dt
	word_cooldown = maxf(0.,word_cooldown-dt)
	if flash<=0 and bursts.is_empty() and impacts.is_empty() and word.is_empty(): return
	word_age += dt
	if word_age>=.46: word = ""
	for i in range(impacts.size()-1,-1,-1):
		impacts[i][3] += dt
		if impacts[i][3]>=.19: impacts.remove_at(i)
	flash -= dt
	for i in range(bursts.size()-1,-1,-1):
		bursts[i][3] += dt
		if bursts[i][3]>.38: bursts.remove_at(i)
	queue_redraw()

func _draw():
	if flash>0 and comic:
		draw_shot()
	elif flash>0:
		var p = origin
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
	if not word.is_empty(): draw_word()

# Hold two graphic poses before the debris takes over. Localized to the hit.
func impact(where,lethal,elite=false):
	if lethal:
		quiet_kills += 1
		if word_cooldown<=0. and (elite or quiet_kills>=5):
			word = "KRAK!" if elite else ("BLAM!" if force>1.1 else "POW!")
			word_age = 0.
			word_cooldown = 3.
			quiet_kills = 0
			# Leave the contact point, player and HUD unobstructed.
			var side = 1. if where.x>=480 else -1.
			var offset = Vector2(side*54,62 if where.y<200 else -62)
			word_center = (where+offset).clamp(Vector2(100,138),Vector2(860,383))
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

func draw_shot():
	var t = clampf(shot_time/.105,0.,1.)
	var ray = endpoint-origin
	var side = ray.normalized().orthogonal()
	var hot = Color("ff7022")
	var gold = Color("ffce32")
	# Let the white core zip away while the muzzle flame collapses.
	if ray.length()>6.:
		var tail = origin+ray*t*t
		for layer in [[4.2,INK],[2.8,hot],[1.5,PAPER]]:
			var w = side*layer[0]*force*(1.-t)
			draw_colored_polygon(PackedVector2Array([tail-w,endpoint,tail+w]),layer[1])
		for sign_dir in [-1,1]:
			var start = origin+ray*(.12+.33*t)+side*sign_dir*(6.+7.*t)
			draw_line(start,start+ray*.19,INK if sign_dir<0 else PAPER,1.6)
	var size = force*(1.-t)*minf(1.,ray.length()/54.)
	if size<.03: return
	var shape = PackedVector2Array([Vector2(-4,0),Vector2(4,-6),Vector2(1,-21),
		Vector2(14,-9),Vector2(39,-17),Vector2(28,-5),Vector2(65,0),
		Vector2(23,6),Vector2(33,16),Vector2(13,9),Vector2(2,23),Vector2(5,6)])
	for layer in [[1.,INK],[.82,hot],[.65,gold],[.46,PAPER]]:
		var points = PackedVector2Array()
		for v in shape:
			points.append(origin+v.rotated(ray.angle())*size*layer[0])
		draw_colored_polygon(points,layer[1])

func draw_word():
	var pop = .7+.42*smoothstep(0.,.07,word_age)-.12*smoothstep(.07,.15,word_age)
	var alpha = 1.-smoothstep(.33,.46,word_age)
	var center = word_center+Vector2.UP*word_age*36.
	draw_set_transform(center,-.15,Vector2.ONE*pop)
	var width = lettering.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x
	var base = Vector2(-width*.5,10)
	var shadow = base+Vector2(3,4)
	draw_string_outline(lettering,shadow,word,HORIZONTAL_ALIGNMENT_LEFT,-1,30,6,Color(INK,alpha))
	draw_string(lettering,shadow,word,HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color(Color("ff4924"),alpha))
	draw_string_outline(lettering,base,word,HORIZONTAL_ALIGNMENT_LEFT,-1,30,4,Color(INK,alpha))
	draw_string(lettering,base,word,HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color(Color("ffdb38"),alpha))
	draw_set_transform(Vector2.ZERO)
