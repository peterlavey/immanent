extends "res://game/colony/board.gd"

signal leave
const A = Colony.Action
const FONT = preload("res://game/intro/letras.png")
const LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-¿?!ÁÉÍÓÚÑ"
const KEYS = [KEY_1, KEY_2, KEY_3, KEY_4]
const Journal = preload("res://game/colony/journal.gd")
var journal := Journal.new()
const Bito = preload("res://game/colony/bito.gd")
var bito := Bito.new()
var state := Colony.new()
var fraction := 0.0
var focused := true
var selected := -1
var reward_until := 0.0
var last_delivery := -1.0
var last_amount := 0
var music := preload("res://game/colony/music.gd").new()

const SCREEN_SIZE := Vector2(640,360)
const CURVATURE := Vector2(.014,.024)
var crt := ColorRect.new()
var paused := false
var pause_choice := 0
var log_open := false
var log_offset := 0
var planning := false
var blueprint := Kind.WORKSHOP
var lot := 8
var starts := {}
var removing := false

func _ready() -> void:
	add_child(music)
	add_child(bito)
	bito.begin(journal.dialogue(state))
	var filter := ShaderMaterial.new()
	filter.shader = preload("res://game/colony/crt.gdshader")
	filter.set_shader_parameter("resolution",SCREEN_SIZE)
	filter.set_shader_parameter("curvature",CURVATURE)
	crt.material = filter
	crt.size = SCREEN_SIZE
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crt)
	swarm.sync(state.available[0],true)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
		bito.stop()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focused = true

func _process(delta: float) -> void:
	if paused or not focused or not is_visible_in_tree():
		return
	if journal.phase!=Journal.Phase.ACTIVE:
		bito.advance(delta)
		queue_redraw()
		return
	swarm.sync(state.available[0])
	while delta>0:
		var step := minf(delta,1.0-fraction)
		delta -= step
		time += step
		swarm.expanded = state.powered
		var orbs := swarm.advance(step,state.available[0])
		state.fragment = swarm.recovered
		if orbs>0:
			state.collect(orbs)
			last_delivery = time
			last_amount = orbs*Colony.ORB_DATA
		fraction += step
		if fraction<1:
			check_goal()
			break
		fraction = 0
		var heard := state.received_at > 0
		state.tick()
		check_goal()
		swarm.expanded = state.powered
		if not state.can(selected): selected = -1
		for site in starts.keys():
			if not state.jobs.has(site):
				starts.erase(site)
				if lot==site: removing = false
		if not heard and state.received_at:
			get_parent().speaker.play()
			music.awaken()
		if state.cycle%Journal.STEPS==0:
			journal.close_day(state)
			bito.begin(journal.dialogue(state))
			if not journal.entries.back().note: bito.confirm()
			selected = -1
			removing = false
			break
	prune_fusions(state.available)
	queue_redraw()

func check_goal() -> void:
	if journal.check_goal(state):
		reward_until = time+3.0

func actions() -> Array[int]:
	var shown: Array[int] = []
	for i in range(KEYS.size()):
		if state.can(i): shown.append(i)
	return shown

const PANEL := Rect2(0,43,122,206)
const CLOSE := Rect2(96,46,24,22)

func slot(i: int) -> Rect2:
	if i==A.BUILD: return Rect2(7,72,108,44)
	return Rect2(87+158*i,278,150,48)

func area(i: int) -> Rect2:
	if not state.can(i) or (planning and i>=A.BUILD): return Rect2()
	return slot(i)

func board_pointer() -> Vector2:
	var point := get_local_mouse_position()
	if not crt.visible: return point
	var p := point * 2.0 / SCREEN_SIZE - Vector2.ONE
	var cross_axis := Vector2(p.y,p.x)
	var source := p * (Vector2.ONE * 1.006 + CURVATURE * cross_axis * cross_axis)
	return (source + Vector2.ONE) * .5 * SCREEN_SIZE

func population_input(event: InputEvent) -> bool:
	if event is InputEventKey: return event.keycode in [KEY_1,KEY_2,KEY_3]
	if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT: return false
	if event is InputEventMouseButton or event is InputEventMouseMotion:
		return board_pointer().y>=275
	return false

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	var index := -1
	var confirm: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ENTER
	if event is InputEventJoypadButton:
		confirm = event.pressed and event.button_index==JOY_BUTTON_A
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var pointer := board_pointer()
	var start: bool = event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	var back := event.is_action_pressed("ui_cancel")
	var in_plan := planning and journal.phase==Journal.Phase.ACTIVE
	if paused or start or (back and not in_plan) or (click and PAUSE_ICON.has_point(pointer)):
		if log_open:
			log_input(event,back or start or confirm,click,pointer)
		elif not paused or start or back:
			paused = not paused
			if paused: bito.stop()
			pause_choice = 0
		else:
			pause_input(event,confirm,click,pointer)
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if journal.phase!=Journal.Phase.ACTIVE:
		if (click and VOICE.has_point(pointer)) or (event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_V):
			bito.audible = not bito.audible
			bito.stop()
		elif (confirm or (click and NEXT_DAY.has_point(pointer))) and bito.confirm():
			journal.confirm(state)
			if journal.phase==Journal.Phase.MORNING: bito.begin(journal.dialogue(state))
			reward_until = 0.0
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if planning and not population_input(event):
		selected = -1
		plan_input(event,confirm)
		prune_fusions(state.available)
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var point := pointer
		selected = -1
		if point.y>43 and point.y<249 and not tool_bounds().has_point(point):
			swarm.point_at(point)
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				swarm.tap(point)
		for i in actions():
			if area(i).has_point(point):
				selected = i
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					index = i
				break
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in KEYS:
		index = KEYS.find(event.keycode)
	elif confirm:
		index = selected if selected >= 0 else suggested()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var shown := actions()
		if not shown.is_empty():
			var step := 1 if event.is_action_pressed("ui_right") else -1
			if selected in shown:
				selected = shown[posmod(shown.find(selected)+step,shown.size())]
			else:
				selected = shown.front() if step>0 else shown.back()
	else:
		return
	if index >= 0 and state.can(index):
		if index == A.BUILD:
			planning = true
			blueprint = Kind.WORKSHOP
			for kind in [Kind.WORKSHOP,Kind.BEACON,Kind.ARCHIVE]:
				if not state.built(kind) and not state.pending(kind):
					blueprint = kind
					break
			removing = false
			swarm.point_at(Vector2.ZERO)
			select_free()
		else:
			removing = false
			if index in [A.G1,A.G2]: begin_fusion(index,state.available)
			state.act(index)
			check_goal()
			swarm.expanded = state.powered
		swarm.sync(state.available[0])
		selected = -1
	prune_fusions(state.available)
	get_viewport().set_input_as_handled()
	queue_redraw()

func caption(s: String, x: int, y: int, tint: Color, size := 1) -> void:
	var stride := 6*size+1
	x -= floori(s.length()*stride*.5)
	for c in s:
		var idx := LETTERS.find(c)
		if c==":":
			for dy in [3,6]: box(x+2*size,y+dy*size,size,size,tint)
		if c=="+":
			box(x,y+4*size,5*size,size,tint)
			box(x+2*size,y+2*size,size,5*size,tint)
		if idx>=0:
			draw_texture_rect_region(FONT,Rect2(x,y,6*size,10*size),Rect2(idx*6,0,6,10),tint)
		x += stride

func growing_colony() -> bool:
	return state.available[0] in [1,2] and not state.can(A.BUILD) and not state.available[2]

func suggested() -> int:
	if growing_colony(): return A.BIRTH if state.can(A.BIRTH) else -1
	if needs_collector(): return A.BIRTH if state.can(A.BIRTH) else -1
	if state.available[1]:
		for kind in [Kind.WORKSHOP,Kind.BEACON,Kind.ARCHIVE]:
			if not state.built(kind) and not state.pending(kind): return A.BUILD
	if state.can(A.G2) and state.built(Kind.ARCHIVE) and state.fragment: return A.G2
	var collecting := (state.powered and not state.fragment) or (state.built(Kind.ARCHIVE) and state.samples<Colony.SAMPLES)
	if state.can(A.G1) and not swarm.carrier() and (not collecting or state.available[0]>2): return A.G1
	if state.can(A.BIRTH): return A.BIRTH
	return -1

func needs_collector() -> bool:
	return not state.available[0] and (state.powered and not state.fragment or state.built(Kind.ARCHIVE) and state.samples<Colony.SAMPLES)

func guidance() -> String:
	if state.total_orbs<Colony.FIRST_DELIVERIES:
		var progress := "ENTREGAS  %d DE %d     " % [state.total_orbs,Colony.FIRST_DELIVERIES]
		var walker := swarm.bodies[0]
		if state.total_orbs>0 and time-last_delivery<1.3: return progress+"ANOTÉ 4 B CUANDO EL G0 DESCARGÓ EL ORBE."
		if walker.task==Walkers.Task.UNLOAD: return progress+"AL DESCARGAR EN SU PUERTO, EL G0 APORTA 4 B."
		if walker.task==Walkers.Task.CARRY: return progress+"EL G0 VUELVE CON EL ORBE ÁMBAR."
		if walker.target: return progress+"ES UN ORBE. EL G0 VA A BUSCARLO."
		return progress+"EL G0 ESPERA A QUE LA LUZ ÁMBAR CRUCE LA CÚPULA."
	if growing_colony():
		if state.available[0]==1: return "HASTA AHORA HA IDO SOLO. POR 10 B PUEDE CREAR OTRO G0."
		return "SI LOS FUSIONA, ¿QUIÉN TRAERÁ LOS ORBES? PUEDE CREAR UN TERCERO."
	if state.received_at: return "RECUERDO RECUPERADO. ALGUIEN NOS LLAMABA DESDE EL OTRO LADO."
	if not state.built(Kind.WORKSHOP):
		if state.pending(Kind.WORKSHOP):
			return "COMPILADOR EN PROCESO. CONSERVA UN G0 PARA RECOGER EL FRAGMENTO." if state.available[0] else "COMPILADOR EN PROCESO. CREA UN G0 PARA TRAER EL FRAGMENTO VIOLETA."
		if not state.available[1]: return "DOS G0 PUEDEN FUSIONARSE EN UN G1. ÉL SABE PROGRAMAR NODOS."
		return "CON UN COMPILADOR, EL G1 PODRÁ CREAR LA BALIZA Y EL ARCHIVO."
	if needs_collector(): return "CREA UN G0 PARA RECOGER EL FRAGMENTO." if not state.fragment and state.powered else "CREA UN G0 PARA ENTREGAR MUESTRAS AL ARCHIVO."
	if not state.fragment:
		if swarm.carrier(): return "EL G0 TRAE EL FRAGMENTO. ESPERA A QUE DESCARGUE ANTES DE FUSIONARLO."
		if state.powered: return "EL G1 AMPLÍA LA CÚPULA. UN G0 RECOGERÁ EL FRAGMENTO VIOLETA."
		if not state.pending(Kind.BEACON):
			return "INSTALA LA BALIZA PARA ALCANZAR EL FRAGMENTO." if state.available[1] else "FORMA UN G1 PARA INSTALAR LA BALIZA."
	if not state.jobs.is_empty():
		var job: Dictionary = state.jobs.values().front()
		return "%s EN PROCESO   %d S. CADA ORBE AHORRA UN SEGUNDO." % [Colony.NAMES[job.kind],job.left]
	if not state.built(Kind.ARCHIVE):
		if state.available[1]: return "INSTALA EL ARCHIVO PARA ANALIZAR EL FRAGMENTO."
		return "UN G1 MANTIENE LA BALIZA. FORMA OTRO PARA INSTALAR EL ARCHIVO." if state.powered else "FORMA UN G1 PARA INSTALAR EL ARCHIVO."
	if state.samples<Colony.SAMPLES: return "CALIBRA EL ARCHIVO CON ENTREGAS DE G0. MUESTRAS   %d DE 3" % state.samples
	if not state.available[2]: return "FORMA UN G2 PARA INTERPRETAR EL FRAGMENTO. G1 LIBRES   %d DE 4" % mini(4,state.available[1])
	return "ARCHIVO LISTO. SEÑAL EN %d S" % (Colony.SIGNAL_PERIOD-state.cycle%Colony.SIGNAL_PERIOD)

func _draw() -> void:
	terrain()
	support()
	network(state)
	for w in swarm.bodies: draw_port(w)
	if planning and journal.phase==Journal.Phase.ACTIVE: draw_lots()
	elif journal.phase==Journal.Phase.ACTIVE:
		var label := "SOPORTE AMPLIADO" if state.powered else "LÍMITE DE SOPORTE VITAL"
		var crowded := state.buildings.has(5) or state.buildings.has(6) or state.jobs.has(5) or state.jobs.has(6)
		var x := 92 if crowded else 320
		bevel(Vector2(x,235),88,8,4,NIGHT)
		caption(label,x,230,FIRE if swarm.edge_flash>0 else GLOW)
	layer_at(CORE.y,reactor.bind(state.received_at>0))
	for site in state.buildings:
		var p := site_position(site)
		layer_at(p.y,station.bind(p,state.buildings[site]))
	construction(state,fraction,starts)
	residents(state.available)
	if state.powered:
		var beacon := site_position(state.buildings.find_key(Kind.BEACON))
		var operator_pos := beacon+Vector2(-24*signf(beacon.x-CORE.x),-15+sin(time*5)*2)
		layer_at(beacon.y,organism.bind(operator_pos,1,time*7,true))
	queue_swarm()
	paint_layers()
	draw_fusions()
	if journal.phase!=Journal.Phase.ACTIVE:
		draw_journal()
		draw_pause()
		return
	box(0,0,640,43,Color(NIGHT,.88))
	box(0,42,640,1,EDGE)
	caption(Colony.format_bytes(state.data),76,10,IVORY,2)
	caption(Colony.format_bytes(state.rate()) + " POR S",198,16,MINT)
	if time-last_delivery<.78:
		caption("+" + Colony.format_bytes(last_amount),298,16-roundi(6*(time-last_delivery)),GLOW)
	var x := 566
	for i in [2,1,0]:
		if not state.available[i]: continue
		organism(Vector2(x,22),i,time*1.6)
		caption("G%d" % i,x+24,16,MINT)
		caption(str(state.available[i]),x+49,10,IVORY,2 if state.available[i]<100 else 1)
		x -= 85
	box(0,249,640,111,Color("080f19"))
	box(0,249,640,1,EDGE)
	if planning:
		draw_plan()
	else:
		caption(guidance(),320,258,IVORY)
		draw_tools()
	draw_population()
	var left := Journal.STEPS-state.cycle%Journal.STEPS
	box(495,43,145,21,NIGHT)
	caption("DÍA %d    %d:%02d" % [journal.number(),floori(left/60.0),left%60],567,48,FIRE if left<=5 else IVORY)
	box(495,62,145*(left-fraction)/Journal.STEPS,2,FIRE if left<=5 else GLOW)
	if time<reward_until:
		bevel(Vector2(320,61),156,18,5,GLOW)
		bevel(Vector2(320,61),154,16,4,NIGHT)
		var message: String = ["HA VUELTO CINCO VECES","COMPILADOR ACTIVO","NUEVO MÓDULO","FRAGMENTO A SALVO","ARCHIVO LISTO","OÍMOS UNA VOZ","TRES ENTREGAS"][journal.goal]
		caption(message,272,56,GLOW)
		caption("+"+Colony.format_bytes(journal.reward),414,51,IVORY,2)
	draw_pause()

const PAUSE_ICON := Rect2(604,326,36,34)

enum Pause { RESUME, MUSIC, LOG, CRT, TITLE }

func pause_rect(i: int) -> Rect2:
	return Rect2(220,89+42*i,200,32)

func pause_input(event: InputEvent, confirm: bool, click: bool, pointer: Vector2) -> void:
	if event.is_action_pressed("ui_up"):
		pause_choice = posmod(pause_choice-1,Pause.size())
	elif event.is_action_pressed("ui_down"):
		pause_choice = (pause_choice+1)%Pause.size()
	elif click or event is InputEventMouseMotion:
		for i in range(Pause.size()):
			if pause_rect(i).has_point(pointer):
				pause_choice = i
				confirm = click
	if not confirm: return
	match pause_choice:
		Pause.RESUME: paused = false
		Pause.MUSIC: music.toggle()
		Pause.LOG:
			log_open = true
			log_offset = 0
		Pause.CRT: crt.visible = not crt.visible
		Pause.TITLE:
			paused = false
			selected = -1
			leave.emit()

func draw_pause() -> void:
	if not paused:
		var tint := IVORY if PAUSE_ICON.has_point(board_pointer()) else MINT
		for x in [617,624]: box(x,337,3,11,tint)
		return
	box(0,0,640,360,Color(NIGHT,.8))
	if log_open:
		draw_log()
		return
	bevel(Vector2(320,175),124,140,10,STEEL)
	bevel(Vector2(320,175),123,139,10,NIGHT)
	caption("PAUSA",320,54,IVORY,2)
	var labels := ["CONTINUAR","ACTIVAR MÚSICA" if music.muted else "SILENCIAR MÚSICA","REGISTRO DE DÍAS",
		"DESACTIVAR CRT" if crt.visible else "ACTIVAR CRT","VOLVER A PORTADA"]
	for i in range(labels.size()):
		page_button(pause_rect(i),labels[i],i==pause_choice)

const VOICE := Rect2(455,310,134,34)
const NEXT_DAY := Rect2(220,311,200,32)
const LOG_ROWS := 3
const LOG_UP := Rect2(50,294,135,32)
const LOG_DOWN := Rect2(455,294,135,32)
const LOG_BACK := Rect2(225,294,190,32)

func log_input(event: InputEvent, close: bool, click: bool, pointer: Vector2) -> void:
	if close or (click and LOG_BACK.has_point(pointer)):
		log_open = false
		return
	var wheel := 0
	if event is InputEventMouseButton and event.pressed:
		wheel = event.button_index
	if event.is_action_pressed("ui_up") or wheel==MOUSE_BUTTON_WHEEL_UP or (click and LOG_UP.has_point(pointer)):
		log_offset = maxi(0,log_offset-1)
	elif event.is_action_pressed("ui_down") or wheel==MOUSE_BUTTON_WHEEL_DOWN or (click and LOG_DOWN.has_point(pointer)):
		if log_offset+LOG_ROWS<journal.entries.size(): log_offset += 1

func log_line(label: String, x: int, y: int, tint: Color) -> void:
	caption(label,x+floori(label.length()*3.5),y,tint)

func draw_log() -> void:
	var count := journal.entries.size()
	bevel(Vector2(320,180),300,162,10,STEEL)
	bevel(Vector2(320,180),299,161,10,NIGHT)
	caption("REGISTRO DE DÍAS",157,32,IVORY,2)
	if count==0:
		caption("BITO AÑADIRÁ EL PRIMER INFORME AL CERRAR EL DÍA.",320,173,MINT)
	else:
		caption("MÁS RECIENTE PRIMERO",512,37,MINT)
	for row in range(mini(LOG_ROWS,count-log_offset)):
		var day := count-log_offset-row
		var entry: Dictionary = journal.entries[day-1]
		var y := 64+74*row
		var tint := GLOW if entry.done else FIRE
		box(43,y,554,1,EDGE)
		box(43,y+9,3,55,tint)
		log_line("DÍA %02d" % day,56,y+9,tint)
		log_line(entry.title,133,y+9,IVORY)
		var result := "COMPLETADO  +"+Colony.format_bytes(entry.reward) if entry.done else "PENDIENTE"
		caption(result,531,y+9,tint)
		log_line(entry.totals,56,y+25,MINT)
		log_line(entry.works,56,y+39,MINT)
		if entry.note: log_line("BITO    "+entry.note.replace("\n"," "),56,y+54,IVORY)
	if log_offset>0: page_button(LOG_UP,"SUBIR")
	if log_offset+LOG_ROWS<count: page_button(LOG_DOWN,"BAJAR")
	page_button(LOG_BACK,"VOLVER A PAUSA",true)

func page_button(rect: Rect2, label: String, primary := false) -> void:
	var p := rect.get_center()
	var hover := rect.has_point(board_pointer())
	var w := int(rect.size.x*.5)
	bevel(p,w,16,5,IVORY if hover else COPPER if primary else STEEL)
	bevel(p,w-1,15,5,Color("61361e") if primary else DEEP)
	caption(label,p.x,p.y-5,FIRE if primary else IVORY)

func draw_journal() -> void:
	var evening := journal.phase==Journal.Phase.EVENING
	var day := journal.entries.size() if evening else journal.number()
	draw_polygon(PackedVector2Array([Vector2(0,180),Vector2(640,180),Vector2(640,360),Vector2(0,360)]),
		PackedColorArray([Color(NIGHT,0),Color(NIGHT,0),NIGHT,NIGHT]))
	box(0,221,640,139,Color(NIGHT,.80))
	box(0,0,640,45,Color(NIGHT,.78))
	log_line("BITO    "+("AL CERRAR MI CUADERNO" if evening else "AL DESPERTAR"),36,18,MINT)
	caption("HERTZ %02d" % day,567,18,FIRE)
	draw_bito()
	var remaining := bito.letters
	for i in bito.lines.size():
		var line: String = bito.lines[i]
		var size := 2 if line.length()<=39 else 1
		var visible_part := line.left(maxi(0,remaining))
		caption(visible_part,110+floori(visible_part.length()*(6*size+1)*.5),230+i*26,IVORY if i==0 else FIRE,size)
		remaining -= line.length()+1
	var button := "MOSTRAR TODO"
	if bito.complete:
		button = "SEGUIR"
		if bito.last:
			var detail: String
			if evening:
				var entry: Dictionary = journal.entries.back()
				var result := "+"+Colony.format_bytes(entry.reward) if entry.done else "PENDIENTE"
				detail = (entry.title if entry.note else entry.works)+"     "+result
			else:
				detail = journal.hint(state)+"     +"+Colony.format_bytes(Journal.REWARD)
			caption(detail,360,288,MINT)
			button = "CONTINUAR" if evening else "OBSERVAR" if day==1 else "COMENZAR"
	page_button(NEXT_DAY,button,true)
	caption("V   VOZ ACTIVA" if bito.audible else "V   SIN VOZ",522,322,MINT)

func draw_bito() -> void:
	var t := bito.elapsed
	var curious := bito.gesture==Bito.Gesture.WONDER
	var eager := bito.gesture==Bito.Gesture.EAGER
	var soft := bito.gesture==Bito.Gesture.SOFT
	var talking := t-bito.syllable<.085
	var bounce := roundf(3*absf(sin(t*6))) if eager and not bito.complete else 0.0
	var tilt := -.13 if curious else .12 if soft else 0.0
	draw_set_transform(Vector2(57,285-3*bounce),tilt,Vector2(3,3))
	var phase := t*3
	hatchling(phase,0,0,0,false)
	var head := Vector2(1,-5+roundf(sin(phase)))
	var eye_y := head.y+(-1 if curious else 1 if soft else 0)
	bevel(head+Vector2(2,0),7,5,3,Color("092238"))
	for x in [0,6]:
		var blink := fmod(t,3.2)<.11 or soft
		var h := 1 if blink else 5 if curious else 3
		box(head.x+x-1,eye_y-h+1,2,h,IVORY)
		if eager: box(head.x+x-2,eye_y-4,3,1,FIRE)
	box(head.x+1,head.y+2,4 if talking else 3,2 if talking else 1,FIRE if talking else GLOW)
	# Levanta el lápiz al preguntar y vuelve a la página al tomar notas.
	box(2,4,13,10,COPPER)
	box(4,4,11,9,IVORY)
	for y in [6,8,10]: box(6,y,6,1,STEEL)
	var tip := Vector2(14,5) if curious or eager else Vector2(8+roundf(sin(t*8)*3),9)
	var end := tip+Vector2(2,-13) if curious or eager else tip+Vector2(7,-8)
	draw_line(tip,end,FIRE,2)
	box(end.x-1,end.y-1,2,2,COPPER)
	draw_set_transform(Vector2.ZERO)

func action_frame(i: int) -> Color:
	var rect := slot(i)
	var p := rect.get_center()
	var w := int(rect.size.x/2)
	var h := int(rect.size.y/2)
	var enabled := state.can(i)
	var accent := enabled and i==suggested() and not state.received_at and not planning
	var edge := FIRE if accent else STEEL if enabled else EDGE
	var fill := Color("61361e") if accent else DEEP if enabled else NIGHT
	bevel(p+Vector2(0,2),w,h,6,COPPER if accent else EDGE)
	bevel(p,w,h,6,IVORY if selected==i else edge)
	bevel(p,w-1,h-1,6,fill.lightened(.1) if selected==i else fill)
	return FIRE if accent else IVORY if enabled else STEEL

func draw_population() -> void:
	var titles := ["CREAR G0","FORMAR G1","FORMAR G2"]
	var costs := [Colony.format_bytes(Colony.BIRTH_COST),"2 G0","4 G1 LIBRES"]
	if state.total_orbs<Colony.FIRST_DELIVERIES:
		costs[0] = "%d DE %d ORBES" % [state.total_orbs,Colony.FIRST_DELIVERIES]
	for i in range(3):
		var p := slot(i).get_center()
		var tint := action_frame(i)
		organism(p+Vector2(-42,0),i,time*1.6)
		caption(titles[i],p.x+21,p.y-14,tint)
		caption(costs[i],p.x+21,p.y+4,MINT if state.can(i) else STEEL)
	for x in [43,597]:
		box(x-26,302,52,1,EDGE)
	caption("GENEZI",43,286,MINT)
	caption("FUSIÓN",597,286,MINT)

func tool_bounds() -> Rect2:
	if planning: return PANEL
	return Rect2(0,43,122,81)

func draw_tools() -> void:
	var end := tool_bounds().end.y
	box(0,43,122,end-43,Color(NIGHT,.93))
	box(121,43,1,end-43,EDGE)
	caption("MÓDULOS",61,53,FIRE)
	var p := slot(A.BUILD).get_center()
	var tint := action_frame(A.BUILD)
	caption("ABRIR RED",p.x,p.y-13,tint)
	caption("VER NODOS" if state.can(A.BUILD) else "REQUIERE G1",p.x,p.y+4,MINT if state.can(A.BUILD) else STEEL)

func occupied() -> bool:
	return state.buildings.has(lot) or state.jobs.has(lot)

func select_free() -> void:
	for i in range(Colony.LOTS.size()):
		if not occupied(): return
		lot = (lot+1)%Colony.LOTS.size()

func card(i: int) -> Rect2:
	return Rect2(5,198,112,46) if i==3 else Rect2(9 if i==0 else 17,70+i*39,108 if i==0 else 100,35)

func lot_at(point: Vector2) -> int:
	for i in range(Colony.LOTS.size()):
		if Walkers.distance_on_ground(point-site_position(i))<=35: return i
	for i in state.buildings:
		if Rect2(site_position(i)-Vector2(19,33),Vector2(38,33)).has_point(point): return i
	return -1

func plan_input(event: InputEvent, confirm: bool) -> void:
	var click: bool = event is InputEventMouseButton and event.pressed
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_4:
		planning = false
		removing = false
		return
	if event.is_action_pressed("ui_cancel") or (click and event.button_index==MOUSE_BUTTON_RIGHT):
		if removing: removing = false
		else: planning = false
		return
	if click and event.button_index==MOUSE_BUTTON_LEFT:
		var p := board_pointer()
		if CLOSE.has_point(p):
			planning = false
			removing = false
			return
		var hit := -1 if PANEL.has_point(p) else lot_at(p)
		if hit>=0:
			lot = hit
			removing = false
			return
		for i in range(3):
			if card(i).has_point(p):
				blueprint = i
				removing = false
				select_free()
				return
		confirm = card(3).has_point(p)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		blueprint = posmod(blueprint+(1 if event.is_action_pressed("ui_down") else -1),3)
		removing = false
		select_free()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		lot = posmod(lot+(1 if event.is_action_pressed("ui_right") else -1),Colony.LOTS.size())
		removing = false
	if not confirm: return
	if occupied():
		if state.supports_branches(lot): return
		if not removing:
			removing = true
			return
		state.remove(lot)
		swarm.expanded = state.powered
		starts.erase(lot)
		removing = false
	elif state.build(lot,blueprint):
		starts[lot] = {"time":time,"origin":refiner_position(mini(7,state.available[1]))}
		planning = false

func draw_lots() -> void:
	var kind: int = state.buildings.get(lot,blueprint)
	if state.jobs.has(lot): kind = state.jobs[lot].kind
	var center := site_position(lot)
	for i in range(Colony.LOTS.size()):
		var p := site_position(i)
		var taken := state.buildings.has(i) or state.jobs.has(i)
		var near: bool = state.duration(i,kind)<Colony.DURATION[kind]
		var tint := GLOW if near else STEEL
		if not taken and i!=lot:
			plate(p,34,5,2,tint,NIGHT)
			plate(p-Vector2(0,1),31,5,1,DEEP,NIGHT)
			caption("+",p.x,p.y-6,tint)
		elif near:
			box(p.x-9,p.y+10,18,2,GLOW)
	if not occupied():
		layer_at(center.y,station.bind(center,kind))
	draw_polyline(ellipse_arc(center,Vector2(33,16),0,TAU),FIRE,2)

func draw_plan() -> void:
	box(0,43,122,206,Color(NIGHT,.97))
	box(121,43,1,206,COPPER)
	caption("MÓDULOS",49,52,FIRE)
	bevel(CLOSE.get_center(),10,9,3,EDGE)
	caption("X",108,52,IVORY)
	box(7,105,1,61,STEEL)
	for i in [1,2]: box(7,87+i*39,10,1,STEEL)
	var kind: int = state.buildings.get(lot,blueprint)
	if state.jobs.has(lot): kind = state.jobs[lot].kind
	var effect: String = ["HABILITA LA BALIZA Y EL ARCHIVO","1 G1 MANTIENE LA CÚPULA AMPLIADA","3 ENTREGAS DE G0 Y UN G2 PARA LEER"][kind]
	if state.duration(lot,kind)<Colony.DURATION[kind]: effect += "   AHORRAS 6 S"
	var reason := state.obstacle(lot,kind)
	if reason=="FALTA UN G1 LIBRE": reason = "FALTA UN G1"
	if reason=="REQUIERE COMPILADOR": reason = "SIN COMPILADOR"
	var label := "INSTALAR"
	var detail := "USAR 1 G1" if reason=="" else reason
	if occupied():
		var working := state.jobs.has(lot)
		label = "CANCELAR" if working else "DESINSTALAR"
		if working: effect = "EN PROCESO   %d S" % state.jobs[lot].left
		if removing: label = "CONFIRMAR"
		detail = "+" + Colony.format_bytes(Colony.COST[kind] if working else int(Colony.COST[kind]/2))
		if state.supports_branches(lot):
			label = "EN USO"
			detail = "TIENE RAMAS"
	caption("NODO %d   %s   %s" % [lot+1,Colony.NAMES[kind],effect],320,257,IVORY)
	for i in range(4):
		var p := card(i).get_center()
		var active := i==blueprint and not occupied()
		var ready := i==3 and not state.supports_branches(lot) and (occupied() or reason=="")
		var tint := FIRE if ready or active else STEEL
		var w := int(card(i).size.x/2)
		var h := int(card(i).size.y/2)
		var hover := card(i).has_point(board_pointer())
		bevel(p,w,h,5,IVORY if hover else tint)
		bevel(p,w-1,h-1,5,Color("61361e") if ready else DEEP if active else NIGHT)
		if i<3:
			caption(Colony.NAMES[i],p.x,p.y-12,IVORY if active else tint)
			var info := "%s   %d S" % [Colony.format_bytes(Colony.COST[i]),state.duration(lot,i)]
			if state.built(i): info = "INSTALADO"
			elif state.pending(i): info = "EN PROCESO"
			elif i!=Kind.WORKSHOP and not state.built(Kind.WORKSHOP): info = "BLOQUEADO"
			caption(info,p.x,p.y+2,STEEL if info=="BLOQUEADO" else MINT)
		else:
			caption(label,p.x,p.y-14,tint)
			caption(detail,p.x,p.y+4,IVORY)
