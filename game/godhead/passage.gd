extends Node2D

signal arrived
signal boarded

enum World { GENEZI, OUTWARD, LAB, INWARD, TO_SHIP, SHIP, TO_LAB }
const Lab = preload("res://game/godhead/lab.gd")
const Bridge = preload("res://game/human/bridge.gd")
const SIZE := Vector2(640,360)
const SECONDS := 4.8
const ABYSS_SECONDS := 6.
const SHELL_DB := -10.
const FONT = preload("res://game/intro/letras.png")
const LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-¿?!ÁÉÍÓÚÑ"
var world := World.GENEZI
var progress := 0.0
var scene := SubViewport.new()
var lab := Lab.new()
var ship: Bridge
var display := TextureRect.new()
var lens := ShaderMaterial.new()
var previous_mouse := Input.MOUSE_MODE_VISIBLE
var crossing := AudioStreamPlayer.new()
var room_tone := AudioStreamPlayer.new()
var next_call := 0.
var companion_db := -12.
var shell := AudioStreamPlayer.new()
var companion := AudioStreamPlayer.new()
var abyss := AudioStreamPlayer.new()
var effects_muted := false

func _ready() -> void:
	hide()
	scene.size = Vector2i(SIZE)
	scene.own_world_3d = true
	scene.render_target_update_mode = SubViewport.UPDATE_DISABLED
	scene.gui_disable_input = true
	add_child(scene)
	scene.add_child(lab)
	lens.shader = preload("res://game/godhead/refraction.gdshader")
	display.texture = scene.get_texture()
	lens.set_shader_parameter("room",display.texture)
	display.material = lens
	display.size = SIZE
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(display)
	room_tone.stream = preload("res://game/godhead/coraza.wav")
	shell.stream = preload("res://game/godhead/marfil_lapislazuli.wav")
	companion.stream = preload("res://game/godhead/porcelana.wav")
	abyss.stream = preload("res://game/human/singularidad.wav")
	for voice in [room_tone,shell,companion,abyss]:
		add_child(voice)
	add_child(crossing)
	crossing.volume_db = -7
	# El aviso de acción se dibuja por encima del viewport, sin pasar por la lente.
	display.show_behind_parent = true

func depart(origin: Vector2, muted: bool) -> void:
	effects_muted = muted
	world = World.OUTWARD
	progress = 0.0
	previous_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	lens.set_shader_parameter("origin",origin/SIZE)
	if DisplayServer.get_name() != "headless":
		# Tomar un único fotograma después de dibujar la lente, con el CRT elegido.
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		frame.generate_mipmaps()
		var frozen := ImageTexture.create_from_image(frame)
		lab.monitor.albedo_texture = frozen
		lens.set_shader_parameter("colony",frozen)
	scene.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show()
	_start_crossing(false,muted)

func interact(muted: bool) -> void:
	if world==World.LAB:
		if lab.near_nadir():
			_cross_void(false,muted)
		elif lab.near_console():
			world = World.INWARD
			_start_crossing(true,muted)
	elif world==World.SHIP and ship.near_console():
		_cross_void(true,muted)

func _cross_void(back: bool, muted: bool) -> void:
	if not ship:
		ship = Bridge.new()
		ship.show_behind_parent = true
		add_child(ship)
		ship.setup(scene.get_texture())
	world = World.TO_LAB if back else World.TO_SHIP
	progress = 0.
	# El framebuffer de los Godhead permanece inmóvil y alimenta la consola humana.
	scene.render_target_update_mode = SubViewport.UPDATE_DISABLED
	display.hide()
	ship.open(lab.nadir_uv(),back,muted)
	ship.frame(1. if back else 0.,back)
	crossing.stream = preload("res://game/human/retorno.wav") if back else preload("res://game/human/nadir.wav")
	if not muted: crossing.play()
	queue_redraw()

func _start_crossing(back: bool, muted: bool) -> void:
	progress = 0.0
	lens.set_shader_parameter("inward",back)
	crossing.stream = preload("res://game/godhead/regreso.wav") if back else preload("res://game/godhead/umbral.wav")
	if not muted: crossing.play()
	_pose()

func suspend(value: bool) -> void:
	if ship and world==World.SHIP: ship.elian.air.stream_paused = value
	for voice in [crossing,room_tone,shell,companion,abyss]:
		if voice.playing or voice.stream_paused: voice.stream_paused = value

func _loop(voice: AudioStreamPlayer, gain: float) -> void:
	if effects_muted or gain <= .0001:
		if voice.playing: voice.stop()
		return
	voice.volume_linear = gain
	if not voice.playing: voice.play()

func _ambience() -> void:
	# Dejar libre el centro del cruce para el coro de Nadir.
	var human := human_mix()
	var room := lab_mix()*(1.-smoothstep(0.,.43,human))
	_loop(room_tone,room*.12)
	# La resonancia que aún queda en la base se pierde al cruzar el cristal.
	if shell.playing: shell.volume_linear = db_to_linear(SHELL_DB)*room
	if companion.playing: companion.volume_linear = db_to_linear(companion_db)*room
	if room<=0.:
		if shell.playing: shell.stop()
		if companion.playing: companion.stop()
	# Dirección de la singularidad en horizon.gdshaderinc.
	var gaze := 0.
	if human>0.:
		gaze = smoothstep(.25,.98,-ship.camera.basis.z.dot(Vector3(0,.208,-.978)))
	_loop(abyss,smoothstep(.57,1.,human)*lerpf(.14,.46,gaze))

func _move_lab(direction: Vector2, delta: float) -> void:
	var still := lab.player.drift == 0.
	var alert := lab.deck.alert
	lab.walk(direction,delta)
	if effects_muted: return
	# Las dos placas de cada individuo ya están sincronizadas en su muestra.
	if still and lab.player.drift>0. and lab.clock>=next_call:
		shell.pitch_scale = 1. + .045*sin(lab.clock*1.71)
		shell.volume_db = SHELL_DB
		shell.play()
		next_call = lab.clock+shell.stream.get_length()/shell.pitch_scale+1.
	if not alert and lab.deck.alert:
		var distance := lab.player.position.distance_to(lab.watcher.position)
		companion_db = lerpf(-12.,-20.,smoothstep(1.,7.,distance))
		companion.volume_db = companion_db
		companion.pitch_scale = 1. + .05*sin(lab.clock*1.13)
		companion.play()

func lab_mix() -> float:
	match world:
		World.GENEZI: return 0.0
		World.OUTWARD: return smoothstep(.14,.84,progress)
		World.INWARD: return smoothstep(.14,.84,1.-progress)
		_: return 1.

func human_mix() -> float:
	match world:
		World.SHIP: return 1.
		World.TO_SHIP: return smoothstep(.24,.76,progress)
		World.TO_LAB: return smoothstep(.24,.76,1.-progress)
		_: return 0.

func void_depth() -> float:
	if world not in [World.TO_SHIP,World.TO_LAB]: return 0.
	return smoothstep(.26,.51,progress)*(1.-smoothstep(.59,.87,progress))

func advance(delta: float) -> void:
	if not visible: return
	if world in [World.LAB,World.SHIP]:
		var direction := Vector2(
			int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
			int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
		if world==World.SHIP: ship.control(direction,delta)
		else: _move_lab(direction,delta)
		_ambience()
		queue_redraw()
		return
	if world in [World.TO_SHIP,World.TO_LAB]:
		var back := world==World.TO_LAB
		progress = minf(1.,progress+delta/ABYSS_SECONDS)
		ship.frame(1.-progress if back else progress,back)
		_ambience()
		if progress<1.: return
		if back:
			world = World.LAB
			ship.close()
			display.show()
			scene.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		else:
			world = World.SHIP
			ship.elian.arrive(ship.muted)
			boarded.emit()
		queue_redraw()
		return
	progress = minf(1.0,progress+delta/SECONDS)
	_pose()
	_ambience()
	if progress < 1.0: return
	if world == World.OUTWARD:
		world = World.LAB
		arrived.emit()
	else:
		world = World.GENEZI
		Input.mouse_mode = previous_mouse
		scene.render_target_update_mode = SubViewport.UPDATE_DISABLED
		hide()

func _pose() -> void:
	var distance := 1.0-progress if world==World.INWARD else progress
	lab.frame(smoothstep(.2,.94,distance))
	lens.set_shader_parameter("distance_out",distance)
	lens.set_shader_parameter("center",lab.camera.unproject_position(Lab.SCREEN)/SIZE)
	queue_redraw()

func _draw() -> void:
	if world != World.LAB: return
	draw_rect(Rect2(12,12,126,20),Color("100c21db"))
	draw_rect(Rect2(12,12,2,20),Color("ffab53"))
	_text("BASE REBELDE",22,17,Color("ffe5b3"))
	for i in 3:
		draw_rect(Rect2(114+5*i,19-i*2,3,6+i*2),Color("ff7356") if lab.deck.alert else Color("66ead1"))
	if lab.deck.alert:
		draw_rect(Rect2(12,33,126,17),Color("350f20e0"))
		_text("BARRIDO DE NÁCAR",19,36,Color("ff9373"))
	var close := lab.near_console() or lab.near_nadir()
	var action := "VOLVER A GENEZI" if close else "MONITOR      NADIR"
	if lab.near_nadir(): action = "ACTIVAR NADIR"
	var ink := Color("fff0ca") if close else Color("bed9dc")
	draw_rect(Rect2(162,322,316,26),Color("050a18e8"))
	draw_rect(Rect2(162,322,316,1),Color("467084"))
	_key("WASD",174,38,Color("8ee7e5"))
	_text("MOVERSE",220,330,Color("daedf1"))
	var x := lab.player.position.x
	var toward_monitor := "A" if x>2.08 else ("D" if x< -2.08 else "W")
	_key("E" if close else toward_monitor,306,18,Color("ffb66d") if close else Color("8ee7e5"))
	if not close: _key("W" if x>=2.75 else "D",399,18,Color("ff926a"))
	_text(action,332,330,ink)

func _key(label: String, x: int, width: int, color: Color) -> void:
	draw_rect(Rect2(x,327,width,16),color)
	_text(label,x+(width-label.length()*7)/2+1,330,Color("0a1527"))

func _text(label: String, x: int, y: int, color: Color) -> void:
	for c in label:
		var index := LETTERS.find(c)
		if index>=0: draw_texture_rect_region(FONT,Rect2(x,y,6,10),Rect2(index*6,0,6,10),color)
		x+=7
