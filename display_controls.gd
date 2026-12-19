extends CanvasLayer

const QHD = Vector2i(2560,1440)
var readout = Label.new()
var pinned = false
var until_ms = 0
var note = ""
var previous_size = Vector2i(1280,720)
var previous_position = Vector2i.ZERO
var testing = false

func _ready():
	layer = 32
	add_child(readout)
	readout.position = Vector2(20,87)
	readout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	readout.add_theme_font_size_override("font_size",13)
	readout.add_theme_color_override("font_color",Color("83ffce"))
	var bg = StyleBoxFlat.new()
	bg.bg_color = Color("11172cea")
	bg.set_content_margin_all(5)
	readout.add_theme_stylebox_override("normal",bg)
	readout.hide()

func _process(_delta):
	readout.visible = pinned or Time.get_ticks_msec()<until_ms
	if not readout.visible: return
	var pixels = get_viewport().get_texture().get_size()
	readout.text = "%d × %d   /   %d FPS"%[pixels.x,pixels.y,Engine.get_frames_per_second()]
	if Time.get_ticks_msec()<until_ms: readout.text += note

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode not in [KEY_F3,KEY_F10,KEY_F11]: return
	get_viewport().set_input_as_handled()
	if event.keycode==KEY_F3:
		pinned = not pinned
		until_ms = 0
		return
	var window = get_window()
	var native = DisplayServer.screen_get_size(window.current_screen)
	until_ms = Time.get_ticks_msec()+4000
	note = ""
	if testing:
		window.mode = Window.MODE_WINDOWED
		window.size = previous_size
		window.position = previous_position
		testing = false
		if event.keycode==KEY_F10 or native==QHD: return
	if window.mode==Window.MODE_FULLSCREEN:
		window.mode = Window.MODE_WINDOWED
		if event.keycode==KEY_F11: return
	if event.keycode==KEY_F11:
		window.mode = Window.MODE_FULLSCREEN
		return
	var area = DisplayServer.screen_get_usable_rect(window.current_screen)
	previous_size = window.size
	previous_position = window.position
	if native==QHD:
		window.mode = Window.MODE_FULLSCREEN
	elif area.size.x>=QHD.x+24 and area.size.y>=QHD.y+60:
		window.size = QHD
		window.position = area.position+(area.size-QHD)/2
	else:
		note = "   /   1440p needs more display space"
		return
	testing = true
