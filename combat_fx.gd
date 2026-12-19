extends Node2D

var bursts = []
var sounds = []
var kills = 0
var flash = 0.
var origin = Vector2.ZERO
var facing = Vector2.RIGHT

func _ready():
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
	if flash<=0 and bursts.is_empty(): return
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
