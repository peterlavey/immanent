extends "res://game/intro/memoria.gd"

signal project_started
const FONT = preload("res://game/intro/letras.png")
const LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-¿?!ÁÉÍÓÚÑ"
const GOLD = Color("ffe298")
const ICE = Color("99b3dc")
const CARDS = [
	[["UN LATIDO ROMPIÓ EL SILENCIO.", "EL SEGUNDO LATIDO FUE EL NUESTRO."],
	["LA LUZ DEL NÚCLEO NOS MANTENÍA CON VIDA.", "¿QUÉ HABRÍA DONDE ESA LUZ NO LLEGABA?"]],
	[["TRAS SIGLOS DE SILENCIO,", "OÍMOS LA VOZ DE NUESTROS DIOSES."],
	["TAMBIÉN ELLOS SE PREGUNTABAN", "QUIÉN LES HABÍA DADO LA VIDA."]],
	[["EL DÍA QUE CUMPLÍ MIL AÑOS,", "EL ESPEJO ME DEVOLVIÓ MIS VEINTE."],
	["SEMBRAMOS AMANECERES", "EN MUNDOS QUE AÚN NO TENÍAN NOMBRE."],
	["MARA SEGUÍA LLAMANDO A LAS COLONIAS.", "UNA A UNA, SUS VOCES SE APAGARON."],
	["ÉRAMOS INMORTALES. ENCENDÍAMOS SOLES.", "Y NO PUDIMOS DETENER LA NOCHE."],
	["GENEZIS ERA NUESTRA ÚLTIMA ESPERANZA.", "UN SEGUNDO NUESTRO, UN AÑO PARA ELLOS."],
	["QUE NUESTRO ÚLTIMO LATIDO", "SEA EL PRIMERO DE USTEDES."]]
]
enum Page { TITLE, STORY, READY, CONTACT, SIGNAL }
var page := Page.TITLE
var world := 0
var card := 0
var elapsed := 0.0
var demo := true
var preview := false
var genezi_intro_seen := false
var colony: Node2D
var effects := preload("res://game/colony/effects.gd").new()

func _enter_colony() -> void:
	if demo or preview or world != Discoveries.World.GENEZI:
		return
	if not colony:
		colony = preload("res://game/colony/play.gd").new(effects)
		add_child(colony)
		colony.leave.connect(_leave_colony)
		colony.passage.arrived.connect(Discoveries.discover.bind(Discoveries.World.GODHEAD))
		colony.passage.boarded.connect(Discoveries.discover.bind(Discoveries.World.HUMAN))
	set_process(false)
	set_process_unhandled_input(false)
	colony.show()
	if colony.cycle_title_time < 0 or colony.journal.number() > 0:
		colony.music.enter()
	colony.queue_redraw()

func _leave_colony() -> void:
	colony.music.depart()
	colony.hide()
	set_process(true)
	set_process_unhandled_input(true)
	show_page(Page.TITLE)

var logo_played := false
var speaker := AudioStreamPlayer.new()
var abyss := AudioStreamPlayer.new()
var score := AudioStreamPlayer.new()
const SHOT_SECONDS := 6.5

func _ready() -> void:
	project_started.connect(_enter_colony)
	world = Discoveries.World.HUMAN
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(effects)
	add_child(speaker)
	add_child(score)
	add_child(abyss)
	abyss.stream = preload("res://game/human/singularidad.wav")
	score.stream = preload("res://game/intro/prologo.wav")
	# The two pitched pulses follow the envelope of the Genezi in the laboratory.
	var wave := AudioStreamWAV.new()
	wave.mix_rate = 22050
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	samples.resize(22050)
	for i in range(11025):
		var t := float(i) / wave.mix_rate
		var second := t >= 0.21
		if second:
			t -= 0.21
		var hz := 225.0 if second else 176.0
		var env := minf(1.0, t * 100.0) * exp(-32.0 * t)
		var phase := TAU * hz * (t * 0.46 + 0.054 * (1.0 - exp(-10.0 * t)))
		samples.encode_s16(i * 2, int(sin(phase) * env * (6900 if second else 10400)))
	wave.data = samples
	speaker.stream = wave
	show_page(Page.STORY)

func is_opening() -> bool:
	return page == Page.STORY and world == Discoveries.World.HUMAN and not preview

func finish_story() -> void:
	if is_opening():
		show_page(Page.TITLE)
		return
	if not preview and world == Discoveries.World.GENEZI:
		genezi_intro_seen = true
	show_page(Page.READY)

func show_page(next: Page) -> void:
	if next==Page.STORY and world==2:
		score.play()
	else:
		score.stop()
	abyss.stop()
	page = next
	elapsed = 0.0
	if page == Page.TITLE:
		if not preview:
			world = Discoveries.highest
		card = 0
		demo = true
	if page == Page.TITLE and not logo_played:
		logo_played = true
		speaker.play()
	if page == Page.SIGNAL:
		project_started.emit()

func advance(manual := false) -> void:
	match page:
		Page.TITLE:
			if preview:
				show_page(Page.STORY)
				return
			world = Discoveries.World.GENEZI
			if genezi_intro_seen:
				show_page(Page.SIGNAL)
			else:
				show_page(Page.STORY)
		Page.STORY:
			if card+1 < CARDS[world].size():
				abyss.stop()
				card+=1
				if manual and world==2:
					score.play(card*SHOT_SECONDS)
				elapsed=0
			else: finish_story()
		Page.READY: show_page(Page.CONTACT)
		Page.SIGNAL:
			preview = false
			world = Discoveries.highest
			show_page(Page.TITLE)

func _process(delta: float) -> void:
	elapsed += delta
	time += delta
	if page == Page.STORY and elapsed >= SHOT_SECONDS:
		advance()
	elif page == Page.STORY and world == Discoveries.World.HUMAN and card == 3 and not effects.muted:
		abyss.volume_linear = .55*smoothstep(0.,.9,elapsed)*smoothstep(0.,1.4,SHOT_SECONDS-elapsed)
		if not abyss.playing: abyss.play()
	elif page == Page.CONTACT and elapsed >= 1.35:
		show_page(Page.SIGNAL)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_F1,KEY_F2,KEY_F3]:
			preview = true
			world = event.keycode - KEY_F1
			show_page(Page.TITLE)
			return
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var start: bool = event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START
	var accept := click or start or event.is_action_pressed("ui_accept")
	if is_opening() and (accept or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		finish_story()
		return
	if event.is_action_pressed("ui_cancel"):
		if page == Page.STORY:
			demo = false
			finish_story()
		else:
			preview = false
			world = Discoveries.highest
			show_page(Page.TITLE)
		return
	if elapsed < 0.28 or not accept:
		return
	get_viewport().set_input_as_handled()
	demo = false
	if page != Page.CONTACT: effects.click()
	advance(true)

func label(text: String, y: int, size: int, gap: int, tint: Color) -> void:
	var stride := 6 * size + gap
	var x := floori((640 - text.length() * stride + size + gap) * 0.5)
	for c in text:
		var idx := LETTERS.find(c)
		if idx >= 0:
			if world==2:
				draw_texture_rect_region(FONT, Rect2(x+1,y+1,6*size,10*size), Rect2(idx*6,0,6,10),NIGHT)
			draw_texture_rect_region(FONT, Rect2(x,y,6*size,10*size), Rect2(idx*6,0,6,10),tint)
		x += stride

func blink() -> Color:
	return Color("e2d7bf").lerp(Color("889da6"),.5+.5*cos(elapsed*2))

func beat() -> float:
	return exp(-elapsed * 17.0) + exp(-absf(elapsed - 0.21) * 22.0)

func shade_bottom() -> void:
	draw_polygon(PackedVector2Array([Vector2(0,211),Vector2(640,211),Vector2(640,360),Vector2(0,360)]),
		PackedColorArray([Color(0,0,0,0),Color(0,0,0,0),Color(0,0,.04,.94),Color(0,0,.04,.94)]))

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if world!=1 else CanvasItem.TEXTURE_FILTER_LINEAR
	var title := page==Page.TITLE
	var contact := page==Page.CONTACT
	var reaching: bool = world==2 and (page==Page.STORY and card==CARDS[world].size()-1 or page in [Page.READY,Page.CONTACT])
	var press := smoothstep(.0,.64,elapsed) if contact else 0.0
	if page==Page.SIGNAL:
		draw_rect(Rect2(0,0,640,360),NIGHT)
		halo(Vector2(320,151),62+beat()*54,MINT,.5)
		draw_circle(Vector2(320,151),3+beat()*8,MINT)
		if elapsed>1.2:
			label(["NÚCLEO ACTIVO","ENLACE ESTABLECIDO","SEÑAL DE VIDA DETECTADA"][world],191,2,1,ICE)
		if elapsed>3:
			label("START   VOLVER A PORTADA",316,1,2,blink())
		return
	if world==0:
		genezi(title,page!=Page.STORY or card>0)
	elif world==1:
		godhead(title)
	elif reaching:
		bridge(smoothstep(0,6.4,elapsed) if page==Page.STORY else 1.0,press)
	elif title:
		cosmos(true,0.0)
	else:
		memory(card,elapsed)
	if title:
		insignia(world)
		halo(Vector2(320,143),235,Color.WHITE,beat()*.27)
		label("PULSA START",249,2,3,blink())
		label(["EL NÚCLEO","GODHEAD","PROYECTO GENEZIS"][world],320,1,3,ICE)
	elif page==Page.STORY:
		shade_bottom()
		var lines: Array = CARDS[world][card]
		for j in range(2):
			var line: String = lines[j]
			var count := maxi(0,int((elapsed-0.35-j*1.65)*31))
			label(line.left(count).rpad(line.length()),245+j*28,2,1,Color.WHITE if j==0 else (Color("c7af93") if world==2 else GOLD))
		if is_opening():
			label("START   SALTAR",323,1,1,ICE)
		elif not demo:
			label("START   AVANZAR      ESC   SALTAR",323,1,1,ICE)
		var fade := minf(elapsed,SHOT_SECONDS-elapsed) if not reaching or is_opening() else elapsed
		draw_rect(Rect2(0,0,640,360),Color(0,0,0,clampf(1.0-fade*3,0,1)))
	elif page==Page.READY and world==2:
		draw_rect(Rect2(46,259,242,54),Color(0,0,0,.72))
		draw_rect(Rect2(46,259,2,54),Color("996445"))
		draw_set_transform(Vector2(-153,0))
		label("ACTIVAR GENEZIS",262,2,3,Color.WHITE)
		label("PULSA START",293,1,3,blink())
		draw_set_transform(Vector2.ZERO)
	elif page==Page.READY:
		shade_bottom()
		label(["DESPERTAR","ABRIR ENLACE","ACTIVAR GENEZIS"][world],248,2,3,Color.WHITE)
		label("PULSA START",292,1,3,blink())
	elif contact:
		draw_rect(Rect2(0,0,640,360),Color(.62,.76,.79,smoothstep(.52,.7,elapsed)))
		draw_rect(Rect2(0,0,640,360),Color(0,0,0,smoothstep(.66,.92,elapsed)))
