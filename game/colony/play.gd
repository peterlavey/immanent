extends "res://game/colony/board.gd"

signal leave
const Colony = preload("res://game/colony/colony.gd")
const A = Colony.Action
const FONT = preload("res://game/intro/letras.png")
const LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-¿?!ÁÉÍÓÚÑ"
const KEYS = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]
var state := Colony.new()
var fraction := 0.0
var focused := true
var selected := -1
var music := preload("res://game/colony/music.gd").new()

func _ready() -> void:
	add_child(music)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focused = true

func _process(delta: float) -> void:
	if not focused or not is_visible_in_tree():
		return
	time += delta
	fraction += delta
	while fraction >= 1:
		fraction -= 1
		var heard := state.received_at > 0
		state.tick()
		if not heard and state.received_at:
			get_parent().speaker.play()
			music.awaken()
	queue_redraw()

func area(i: int) -> Rect2:
	return Rect2(15+i*123,276,118,47)

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	var index := -1
	var confirm: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ENTER
	if event is InputEventJoypadButton:
		confirm = event.pressed and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]
	if event.is_action_pressed("ui_cancel"):
		selected = -1
		leave.emit()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		music.toggle()
	elif event is InputEventMouseMotion or event is InputEventMouseButton:
		for i in range(KEYS.size()):
			if area(i).has_point(get_local_mouse_position()):
				selected = i
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					index = i
				break
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in KEYS:
		index = KEYS.find(event.keycode)
	elif confirm:
		index = selected if selected >= 0 else suggested()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		selected = posmod(maxi(0,selected) + (1 if event.is_action_pressed("ui_right") else -1),KEYS.size())
	else:
		return
	if index >= 0 and state.can(index):
		state.act(index)
		selected = -1
	get_viewport().set_input_as_handled()
	queue_redraw()

func caption(s: String, x: int, y: int, tint: Color, size := 1) -> void:
	var stride := 6*size+1
	x -= floori(s.length()*stride*.5)
	for c in s:
		var idx := LETTERS.find(c)
		if idx>=0:
			draw_texture_rect_region(FONT,Rect2(x,y,6*size,10*size),Rect2(idx*6,0,6,10),tint)
		x += stride

func suggested() -> int:
	if state.can(A.REPAIR): return A.REPAIR
	if state.received_at: return -1
	var need := 0 if state.available[2] else 4
	if not state.remaining and (state.offline or state.cycle < Colony.BREAK_AT):
		need += 1
	if state.available[1] < need:
		return A.G1 if state.can(A.G1) else A.BIRTH
	return A.G2 if not state.available[2] else -1

func guidance() -> String:
	if state.received_at:
		return "ALGUIEN NOS LLAMABA DESDE EL OTRO LADO."
	match suggested():
		A.REPAIR: return "4   ENVÍA UN G1 A REPARAR LA CANTERA. VOLVERÁ EN 6 CICLOS."
		A.BIRTH:
			if not state.can(A.BIRTH): return "EL NÚCLEO GENERA DATOS. CON 10 D PODRÁS CREAR UN G0."
			if state.remaining and state.available[1]==3 and not state.available[0]:
				return "ESPERA AL G1 O CREA OTRO CON DOS G0 PARA ADELANTAR LA FUSIÓN."
			return "1   CREA %s PARA FORMAR UN G1." % ("OTRO G0" if state.available[0] else "DOS G0")
		A.G1: return "2   UNE DOS G0 PARA OBTENER UN G1."
		A.G2: return "3   UNE CUATRO G1 LIBRES. EL G2 PODRÁ LEER LA SEÑAL."
	return "YA TIENES UN G2. LA LECTURA SERÁ AUTOMÁTICA CON AMBAS RAMAS ACTIVAS."

func progress() -> String:
	if state.received_at: return "PRIMER RECUERDO RECUPERADO EN C%d" % state.received_at
	var left := Colony.SIGNAL_PERIOD - state.cycle%Colony.SIGNAL_PERIOD
	var link := "CANTERA ACTIVA"
	if state.cycle < Colony.BREAK_AT:
		link = "CORTE EN %d S" % (Colony.BREAK_AT-state.cycle)
	elif state.remaining:
		link = "REPARANDO   %d S   -8 D POR CICLO" % state.remaining
	elif state.offline:
		link = "CANTERA CORTADA   -5 D POR CICLO"
	return "%s     %s     SEÑAL EN %d S" % [link,"G2 LISTO" if state.available[2] else "FALTA G2",left]

func _draw() -> void:
	var alert := state.offline or state.cycle < Colony.BREAK_AT
	terrain()
	branch(-1,false,false)
	branch(1,state.offline,alert)
	reactor(state.available,state.remaining>0,state.received_at>0)
	box(0,0,640,43,NIGHT)
	box(16,42,608,1,EDGE)
	caption("C%03d" % state.cycle,54,11,IVORY,2)
	caption("%d D" % state.data,185,11,MINT,2)
	caption("%d D POR CICLO" % state.rate(),323,16,MINT)
	for i in range(3):
		caption("G%d   %d" % [i,state.available[i]],430+i*78,16,IVORY)
	for x in [90,550]:
		for y in [67,192]:
			box(x-52,y-3,104,16,Color(NIGHT,.94))
	caption("ARCHIVO",90,67,IVORY)
	caption("1 D POR CICLO",90,192,MINT)
	caption("CANTERA",550,67,FIRE if alert else IVORY)
	caption("SIN CONEXIÓN" if state.offline else "5 D POR CICLO",550,192,FIRE if alert else MINT)
	box(0,217,640,143,NIGHT)
	box(15,218,610,52,Color("38271f") if alert else DEEP)
	box(15,218,3,52,COPPER if alert else MINT)
	caption("LEER LA SEÑAL    CONECTA LAS DOS RAMAS Y FORMA UN G2" if not state.received_at else "ARCHIVO    RECUERDO 01",320,222,IVORY)
	caption(progress(),320,238,MINT)
	caption(guidance(),320,254,FIRE)
	var titles := ["1  CREAR G0","2  FORMAR G1","3  FORMAR G2","4  REPARAR","5  REPARACIÓN"]
	var info := ["10 D","2 G0","4 G1","1 G1   6 S","MANUAL" if state.reserve<0 else "AUTO GUARDA %d G1" % state.reserve]
	for i in range(titles.size()):
		var rect := area(i)
		var active := state.can(i)
		var accent := i==suggested() and active
		draw_rect(rect,Color("492e20") if accent else DEEP if active else Color("101b23"))
		if i==selected or accent:
			draw_rect(rect,FIRE if accent else MINT,false,1)
		var cx := int(rect.get_center().x)
		caption(titles[i],cx,284,FIRE if accent else IVORY if active else STEEL)
		caption(info[i],cx,304,MINT if active else STEEL)
	caption("D   DATOS     1 CICLO POR SEGUNDO",145,336,MINT)
	caption("M   ACTIVAR MÚSICA" if music.muted else "M   SILENCIAR MÚSICA",383,336,MINT)
	caption("ESC  PORTADA",563,336,MINT)
