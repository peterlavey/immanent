extends "res://game/colony/board.gd"

signal leave
const A = Colony.Action
const FONT = preload("res://game/intro/letras.png")
const LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-¿?!ÁÉÍÓÚÑ"
const KEYS = [KEY_1, KEY_2, KEY_3]
const Journal = preload("res://game/colony/journal.gd")
var journal := Journal.new()
const Bito = preload("res://game/colony/bito.gd")
var bito := Bito.new()
var portrait := preload("res://game/colony/bito_portrait.gd").new()
var engineer_portrait := preload("res://game/colony/engineer_portrait.gd").new()
var arrival_at := -1.0
var state := Colony.new()
var dusk_seen := false
const CYCLE_TITLE_DURATION := 2.4
const TITLE_FADE := 0.45
var cycle_title_time := 0.0
var fraction := 0.0
var focused := true
var selected := -1
var reward_until := 0.0
var last_delivery := -1.0
var last_amount := 0
const Effects = preload("res://game/colony/effects.gd")
var effects: Effects
var music := preload("res://game/colony/music.gd").new()
const Passage = preload("res://game/godhead/passage.gd")
var passage := Passage.new()

const SCREEN_SIZE := Vector2(640,360)
const CURVATURE := Vector2(.014,.024)
var crt := ColorRect.new()
var paused := false
var pause_choice := 0
var log_open := false
var log_offset := 0
var planning := false
var blueprint := Kind.WORKSHOP
var starts := {}
var removing := false

func _init(audio: Effects) -> void:
	effects = audio

func _ready() -> void:
	add_child(music)
	swarm.picked_up.connect(effects.cue.bind(effects.pickup))
	leave.connect(effects.stop)
	add_child(bito)
	var filter := ShaderMaterial.new()
	filter.shader = preload("res://game/colony/crt.gdshader")
	filter.set_shader_parameter("resolution",SCREEN_SIZE)
	filter.set_shader_parameter("curvature",CURVATURE)
	crt.material = filter
	crt.size = SCREEN_SIZE
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crt)
	add_child(passage)
	swarm.sync(state.available[0],true)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
		passage.suspend(true)
		effects.stop()
		bito.stop()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focused = true
		passage.suspend(false)

func _process(delta: float) -> void:
	if paused or not focused or not is_visible_in_tree():
		return
	if passage.world != Passage.World.GENEZI:
		passage.advance(delta)
		music.outside = passage.lab_mix()
		music.human = passage.human_mix()
		music.void_depth = passage.void_depth()
		return
	if cycle_title_time>=0:
		cycle_title_time += delta
		if cycle_title_time>=CYCLE_TITLE_DURATION:
			cycle_title_time = -1.0
			if journal.phase==Journal.Phase.EVENING:
				journal.confirm(state)
				music.sunrise()
			else:
				music.enter()
			rest_time = 0.0
			bito.begin(journal.dialogue(state))
			bito.next_letter = 1.6
		queue_redraw()
		return
	if journal.phase!=Journal.Phase.ACTIVE:
		if journal.phase in [Journal.Phase.EVENING,Journal.Phase.MORNING]:
			rest_time += delta
		bito.advance(delta)
		queue_redraw()
		return
	swarm.sync(state.available[0])
	if arrival_at>=0: delta = minf(delta,maxf(0,arrival_at-time))
	while delta>0 and not state.discovery_pending():
		var step := minf(delta,1.0-fraction)
		delta -= step
		var previous := time
		time += step
		for fusion in fusions:
			var impact := fusion.start + IMPACT
			if previous < impact and time >= impact:
				effects.born(fusion.kind)
		swarm.expanded = state.powered
		var orbs := swarm.advance(step,state.available[0])
		if swarm.recovered and not state.fragment: effects.cue(effects.fragment)
		state.fragment = swarm.recovered
		if orbs>0:
			state.collect(orbs)
			effects.cue(effects.deposit)
			last_delivery = time
			last_amount = orbs*state.crystal_value()
		fraction += step
		if fraction<1:
			check_goal()
			break
		fraction = 0
		var heard := state.received_at > 0
		state.tick(arrival_at<0)
		check_goal()
		swarm.expanded = state.powered
		if not state.can(selected): selected = -1
		for site in starts.keys():
			if not state.jobs.has(site):
				starts.erase(site)
				effects.cue(effects.complete)
				if blueprint==site: removing = false
		if not heard and state.received_at:
			effects.stop()
			get_parent().speaker.play()
			music.awaken()
		if journal.phase==Journal.Phase.LESSON and state.elapsed_seconds%Journal.SECONDS_PER_CYCLE!=0: break
		if state.elapsed_seconds==Journal.FIRST_DUSK and not dusk_seen: break
		if state.elapsed_seconds%Journal.SECONDS_PER_CYCLE==0:
			close_cycle()
			break
	prune_fusions(state.available)
	if journal.phase==Journal.Phase.ACTIVE and not dusk_seen and state.elapsed_seconds==Journal.FIRST_DUSK:
		show_dusk()
	elif journal.phase==Journal.Phase.ACTIVE and arrival_at>=0 and time>=arrival_at:
		arrival_at = -1.0
		selected = -1
		if state.available[2]:
			journal.phase = Journal.Phase.WELCOME
			bito.begin(Journal.WELCOME,[],[1,3])
		else:
			journal.phase = Journal.Phase.ARRIVAL
			bito.begin(Journal.ARRIVAL,[0,2,4])
	elif journal.phase==Journal.Phase.ACTIVE and state.discovery_pending():
		selected = -1
		journal.phase = Journal.Phase.DISCOVERY
		bito.begin(Journal.DISCOVERY,[0,2])
	queue_redraw()

func close_cycle() -> void:
	journal.close_cycle(state)
	planning = false
	rest_time = 0.0
	music.rest()
	bito.begin(journal.dialogue(state),[],[],true)
	if not journal.entries.back().note: bito.confirm()
	selected = -1
	removing = false

func show_dusk() -> void:
	dusk_seen = true
	journal.phase = Journal.Phase.DUSK
	selected = -1
	bito.begin(journal.dialogue(state))

func check_goal() -> void:
	if journal.check_goal(state):
		reward_until = time+3.0
		if journal.phase==Journal.Phase.LESSON:
			bito.begin(journal.dialogue(state))

func actions() -> Array[int]:
	var shown: Array[int] = []
	for i in range(KEYS.size()):
		if state.can(i): shown.append(i)
	return shown

func population_slots() -> int:
	if state.g2_unlocked: return 3
	return 2 if state.total_orbs>=Colony.FIRST_DELIVERIES else 1

func slot(i: int) -> Rect2:
	var count := population_slots()
	if i>=count: return Rect2()
	return Rect2(245+158*i-79*(count-1),278,150,48)

func area(i: int) -> Rect2:
	if planning or not state.can(i): return Rect2()
	return slot(i)

func board_pointer(point := get_local_mouse_position()) -> Vector2:
	if not crt.visible: return point
	var p := point * 2.0 / SCREEN_SIZE - Vector2.ONE
	var cross_axis := Vector2(p.y,p.x)
	var source := p * (Vector2.ONE * 1.006 + CURVATURE * cross_axis * cross_axis)
	return (source + Vector2.ONE) * .5 * SCREEN_SIZE

func over_scope(point: Vector2) -> bool:
	return state.built(Kind.EXOSCOPE) and Rect2(site_position(Kind.EXOSCOPE)-Vector2(28,42),Vector2(56,54)).has_point(point)

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if passage.world != Passage.World.GENEZI:
		var interact: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_E
		if event is InputEventJoypadButton:
			interact = event.pressed and event.button_index==JOY_BUTTON_A
		if focused and interact:
			passage.interact(effects.muted)
		get_viewport().set_input_as_handled()
		return
	var index := -1
	var confirm: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ENTER
	if event is InputEventJoypadButton:
		confirm = event.pressed and event.button_index==JOY_BUTTON_A
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var pointer := board_pointer(make_input_local(event).position) if event is InputEventMouse else board_pointer()
	var start: bool = event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	var back := event.is_action_pressed("ui_cancel")
	var in_plan := planning and journal.phase==Journal.Phase.ACTIVE
	if paused or start or (back and not in_plan) or (click and cycle_title_time<0 and PAUSE_ICON.has_point(pointer)):
		if log_open:
			log_input(event,back or start or confirm,click,pointer)
		elif not paused or start or back:
			paused = not paused
			if paused:
				bito.stop()
				effects.stop()
			effects.click()
			pause_choice = 0
		else:
			pause_input(event,confirm,click,pointer)
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if cycle_title_time>=0:
		get_viewport().set_input_as_handled()
		return
	if journal.phase!=Journal.Phase.ACTIVE:
		if (click and VOICE.has_point(pointer)) or (event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_V):
			effects.click()
			bito.audible = not bito.audible
			bito.stop()
		elif confirm or (click and NEXT_CYCLE.has_point(pointer)):
			effects.click()
			if bito.confirm():
				if journal.phase in [Journal.Phase.MORNING,Journal.Phase.EVENING]: reward_until = 0.0
				if journal.phase==Journal.Phase.EVENING:
					cycle_title_time = 0.0
				else:
					journal.confirm(state)
					if journal.phase==Journal.Phase.ACTIVE and state.elapsed_seconds==Journal.FIRST_DUSK and not dusk_seen:
						show_dusk()
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	var toggle: bool = (event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_TAB) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_Y)
	if toggle:
		effects.click()
		planning = not planning
		selected = -1
		removing = false
		swarm.point_at(Vector2.ZERO)
		if planning:
			blueprint = Kind.CORE
			for kind in [Kind.WORKSHOP,Kind.ROUTER,Kind.ARCHIVE]:
				if not state.built(kind) and (kind==Kind.WORKSHOP or not state.pending(kind)):
					blueprint = kind
					break
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if planning and not (event is InputEventKey and event.keycode in KEYS):
		selected = -1
		plan_input(event,confirm,pointer)
		prune_fusions(state.available)
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var point := pointer
		selected = -1
		if point.y>43 and point.y<249:
			swarm.point_at(point)
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				if over_scope(point):
					lens_flash_until = time+.35
					effects.stop()
					effects.click()
					swarm.point_at(Vector2.ZERO)
					passage.depart(site_position(Kind.EXOSCOPE)-Vector2(0,25),effects.muted)
				elif swarm.tap(point): effects.cue(effects.jump)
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
		effects.click()
		removing = false
		if (index==A.G1 and not state.formed_g1) or (index==A.G2 and not state.available[2]):
			arrival_at = time+IMPACT+SETTLE
			reward_until = 0.0
		if index in [A.G1,A.G2]: begin_fusion(index,state.available)
		state.act(index)
		if index==A.BIRTH: effects.born(0)
		check_goal()
		swarm.expanded = state.powered
		swarm.sync(state.available[0])
		selected = -1
	prune_fusions(state.available)
	get_viewport().set_input_as_handled()
	queue_redraw()

func caption(s: String, x: int, y: int, tint: Color, size := 1, spacing := 1) -> void:
	var stride := 6*size+spacing
	x -= floori(s.length()*stride*.5)
	for c in s:
		var idx := LETTERS.find(c)
		if c=="¡":
			box(x+2*size,y+size,size,size,tint)
			box(x+2*size,y+3*size,size,5*size,tint)
		if c==":":
			for dy in [3,6]: box(x+2*size,y+dy*size,size,size,tint)
		if c=="%":
			box(x,y+size,2*size,2*size,tint)
			box(x+4*size,y+6*size,2*size,2*size,tint)
			for i in 6: box(x+i*size,y+(7-i)*size,size,size,tint)
		if c=="+":
			box(x,y+4*size,5*size,size,tint)
			box(x+2*size,y+2*size,size,5*size,tint)
		if idx>=0:
			draw_texture_rect_region(FONT,Rect2(x,y,6*size,10*size),Rect2(idx*6,0,6,10),tint)
		x += stride

func suggested() -> int:
	if not state.formed_g1 and state.can(A.G1): return A.G1
	if not state.formed_g1: return A.BIRTH if state.can(A.BIRTH) else -1
	if needs_collector(): return A.BIRTH if state.can(A.BIRTH) else -1
	if state.can(A.G2) and state.built(Kind.ARCHIVE) and state.fragment: return A.G2
	var collecting := (state.powered and not state.fragment) or (researching())
	if state.can(A.G1) and not swarm.carrier() and (not collecting or state.available[0]>2): return A.G1
	if state.can(A.BIRTH): return A.BIRTH
	return -1

func researching() -> bool:
	return state.built(Kind.ARCHIVE) and (not state.g2_unlocked or state.samples<Colony.SAMPLES)

func needs_collector() -> bool:
	return not state.available[0] and (state.powered and not state.fragment or researching())

func guidance() -> String:
	if arrival_at>=0 and state.available[2]: return "BITO, ABRE EL CUADERNO. YA VIENE."
	if arrival_at>=0: return "¡CREADOR! ¿POR QUÉ VOY TAN RÁPIDO?"
	if state.total_orbs<Colony.FIRST_DELIVERIES:
		var progress := "ENTREGAS  %d DE %d     " % [state.total_orbs,Colony.FIRST_DELIVERIES]
		var walker := swarm.bodies[0]
		if state.total_orbs>0 and time-last_delivery<1.3: return progress+"DESCARGUÉ LOS DATOS DEL CRISTAL. EL NÚCLEO RECIBIÓ 4 B."
		if walker.task==Walkers.Task.UNLOAD: return progress+"AL DESCARGAR EN MI PUERTO APORTO 4 B."
		if walker.task==Walkers.Task.CARRY: return progress+"YA VUELVO CON EL CRISTAL ÁMBAR."
		if walker.target: return progress+"¡UN CRISTAL DE DATOS! VOY A BUSCARLO."
		return progress+"ESPERO A QUE EL CRISTAL CRUCE LA CÚPULA."
	if not state.formed_g1:
		if state.available[0]==1: return "CREE OTRO G0 POR 10 B. DESPUÉS PODRÁ FUSIONAR LOS DOS G0 PARA QUE NAZCA UN G1."
		if state.available[0]==2: return "FUSIONE MIS DOS G0 EN UN G1. SI CREA UN TERCERO, SEGUIRÉ RECOGIENDO CRISTALES."
		return "FUSIONE DOS G0. EL G1 PODRÁ INSTALAR EL COMPILADOR."
	if state.received_at: return "RECUERDO RECUPERADO. ALGUIEN NOS LLAMABA DESDE EL OTRO LADO."
	if not state.built(Kind.WORKSHOP):
		if state.pending(Kind.WORKSHOP):
			if state.jobs[Kind.WORKSHOP].has("helper"): return "DOS G1 CONSTRUYEN EL COMPILADOR. CONSERVA UN G0 PARA TRAER EL FRAGMENTO."
			if state.available[1]: return "PULSA TAB Y ASIGNA OTRO G1 AL COMPILADOR PARA CONSTRUIR AL DOBLE DE VELOCIDAD."
			return "FORMA OTRO G1 Y ASÍGNALO AL COMPILADOR CON TAB PARA ACELERAR LA OBRA."
		if not state.available[1]: return "FUSIONE DOS G0. EL NUEVO G1 PODRÁ CONSTRUIR."
		return "SIGO AQUÍ, CREADOR. PULSE TAB PARA INSTALAR EL COMPILADOR."
	if researching() and not state.g2_unlocked:
		var task := "CONSERVA UN G0" if state.available[0] else "CREA UN G0"
		return "INVESTIGACIÓN   %d DE %d PI. %s. CADA CRISTAL APORTA %d PI." % [state.research,Colony.G2_RESEARCH,task,state.research_points()]
	if needs_collector(): return "CREA UN G0 PARA RECOGER EL FRAGMENTO." if not state.fragment and state.powered else "CREA UN G0 PARA ENTREGAR MUESTRAS AL ARCHIVO."
	if not state.fragment:
		if swarm.carrier(): return "EL G0 TRAE EL FRAGMENTO. ESPERA A QUE DESCARGUE ANTES DE FUSIONARLO."
		if state.powered: return "EL G1 AMPLÍA LA CÚPULA. UN G0 RECOGERÁ EL FRAGMENTO VIOLETA."
		if not state.pending(Kind.ROUTER):
			return "INSTALA EL ROUTER PARA ALCANZAR EL FRAGMENTO." if state.available[1] else "FORMA UN G1 PARA INSTALAR EL ROUTER."
	if not state.jobs.is_empty():
		var job: Dictionary = state.jobs.values().front()
		return "%s EN CONSTRUCCIÓN." % Colony.NAMES[job.kind]
	if not state.built(Kind.ARCHIVE):
		if state.available[1]: return "INSTALA EL ARCHIVO PARA ANALIZAR EL FRAGMENTO."
		return "UN G1 MANTIENE EL ROUTER. FORMA OTRO PARA INSTALAR EL ARCHIVO." if state.powered else "FORMA UN G1 PARA INSTALAR EL ARCHIVO."
	if state.samples<Colony.SAMPLES: return "CALIBRA EL ARCHIVO CON ENTREGAS DE G0. MUESTRAS   %d DE 3" % state.samples
	if not state.g2_unlocked: return "INVESTIGACIÓN COMPLETA. BITO TIENE ALGO QUE CONTAR."
	if not state.available[2]: return "FORMA UN G2 PARA INTERPRETAR EL FRAGMENTO. G1 LIBRES   %d DE 4" % mini(4,state.available[1])
	return "ARCHIVO LISTO. SEÑAL EN %d S" % (Colony.SIGNAL_PERIOD-state.elapsed_seconds%Colony.SIGNAL_PERIOD)

func draw_cycle_title() -> void:
	box(0,0,640,360,Color("030610"))
	var opacity := smoothstep(TITLE_FADE,.85,cycle_title_time)*(1.0-smoothstep(1.85,2.28,cycle_title_time))
	var number := "%02d" % journal.number()
	caption("CICLO",320,131,Color(MINT,opacity),2,5)
	caption(number,320,161,Color(IVORY,opacity),5,3)
	var span := roundi(52*opacity)
	for side in [-1,1]:
		var x: int = 320+side*(27+number.length()*16)
		box(x-span if side<0 else x,184,span,1,Color(STEEL,opacity))
		bevel(Vector2(x,184),3,3,2,Color(FIRE,opacity))

func _draw() -> void:
	if cycle_title_time>=TITLE_FADE or (cycle_title_time>=0 and journal.phase==Journal.Phase.MORNING):
		draw_cycle_title()
		if paused: draw_pause()
		return
	begin_rest_frame(journal.phase==Journal.Phase.EVENING,journal.phase==Journal.Phase.MORNING)
	terrain()
	support()
	network(state)
	for w in swarm.bodies: draw_port(w)
	if journal.phase==Journal.Phase.ACTIVE and not planning:
		var label := "SOPORTE AMPLIADO" if state.powered else "LÍMITE DE SOPORTE VITAL"
		var x := 262 if state.built(Kind.EXOSCOPE) or state.pending(Kind.EXOSCOPE) else 320
		if state.built(Kind.ARCHIVE) or state.pending(Kind.ARCHIVE): x = 92
		bevel(Vector2(x,235),88,8,4,NIGHT)
		caption(label,x,230,FIRE if swarm.edge_flash>0 else GLOW)
	layer_at(CORE.y,reactor.bind(state.received_at>0))
	for site in Colony.SITES:
		if not state.built(site): continue
		var p := site_position(site)
		layer_at(p.y,station.bind(p,site))
	construction(state,fraction,starts)
	residents(state.available)
	if state.powered:
		var router := site_position(Kind.ROUTER)
		var operator_pos := router+Vector2(-24*signf(router.x-CORE.x),-15+sin(time*5)*2)
		if travelling: queue_traveller(operator_pos,1,true)
		else: layer_at(router.y,organism.bind(operator_pos,1,time*7,true))
	queue_swarm()
	paint_layers()
	if travelling: draw_sleep_lights()
	else: draw_fusions()
	if journal.phase!=Journal.Phase.ACTIVE:
		draw_journal()
		if cycle_title_time>=0:
			box(0,0,640,360,Color("030610",smoothstep(0,TITLE_FADE,cycle_title_time)))
		elif journal.phase==Journal.Phase.MORNING and rest_time<TITLE_FADE:
			box(0,0,640,360,Color("030610",1.0-smoothstep(0,TITLE_FADE,rest_time)))
		if paused or cycle_title_time<0: draw_pause()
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
		if state.formed_g1: caption("TAB   MEJORAS",320,338,STEEL)
		draw_population()
		if not paused and passage.world==Passage.World.GENEZI and over_scope(board_pointer()):
			var lens := site_position(Kind.EXOSCOPE)-Vector2(0,25)
			var label := lens+Vector2(74,0)
			draw_line(lens+Vector2(18,0),label,GLOW)
			bevel(label,47,10,3,GLOW)
			bevel(label,46,9,3,DEEP)
			caption("EXOSCOPIO",label.x,label.y-5,IVORY)
	var left := Journal.SECONDS_PER_CYCLE-state.elapsed_seconds%Journal.SECONDS_PER_CYCLE
	box(495,43,145,21,NIGHT)
	caption("CICLO %02d  %d:%02d" % [journal.number(),floori(left/60.0),left%60],567,48,FIRE if left<=5 else IVORY)
	box(495,62,145*(left-fraction)/Journal.SECONDS_PER_CYCLE,2,FIRE if left<=5 else GLOW)
	if time<reward_until and not planning:
		bevel(Vector2(320,61),156,18,5,GLOW)
		bevel(Vector2(320,61),154,16,4,NIGHT)
		var message: String = ["CINCO CRISTALES","COMPILADOR ACTIVO","NUEVO MÓDULO","FRAGMENTO A SALVO","ARCHIVO LISTO","OÍMOS UNA VOZ","TRES ENTREGAS"][journal.goal]
		caption(message,272,56,GLOW)
		caption("+"+Colony.format_bytes(journal.reward),414,51,IVORY,2)
	draw_pause()

const PAUSE_ICON := Rect2(604,326,36,34)

enum Pause { RESUME, MUSIC, LOG, EFFECTS, CRT, TITLE }

func pause_rect(i: int) -> Rect2:
	return Rect2(220,84+37*i,200,32)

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
	if pause_choice not in [Pause.EFFECTS,Pause.TITLE]: effects.click()
	match pause_choice:
		Pause.RESUME: paused = false
		Pause.MUSIC: music.toggle()
		Pause.EFFECTS: effects.toggle()
		Pause.LOG:
			log_open = true
			log_offset = 0
		Pause.CRT: crt.visible = not crt.visible
		Pause.TITLE:
			paused = false
			selected = -1
			leave.emit()
			effects.click()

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
	var labels := ["CONTINUAR","ACTIVAR MÚSICA" if music.muted else "SILENCIAR MÚSICA","REGISTRO DE CICLOS",
		"ACTIVAR EFECTOS" if effects.muted else "SILENCIAR EFECTOS",
		"DESACTIVAR CRT" if crt.visible else "ACTIVAR CRT","VOLVER A PORTADA"]
	for i in range(labels.size()):
		page_button(pause_rect(i),labels[i],i==pause_choice)

const VOICE := Rect2(455,310,134,34)
const NEXT_CYCLE := Rect2(220,311,200,32)
const LOG_ROWS := 3
const LOG_UP := Rect2(50,294,135,32)
const LOG_DOWN := Rect2(455,294,135,32)
const LOG_BACK := Rect2(225,294,190,32)

func log_input(event: InputEvent, close: bool, click: bool, pointer: Vector2) -> void:
	if close or (click and LOG_BACK.has_point(pointer)):
		effects.click()
		log_open = false
		return
	var previous := log_offset
	var wheel := 0
	if event is InputEventMouseButton and event.pressed:
		wheel = event.button_index
	if event.is_action_pressed("ui_up") or wheel==MOUSE_BUTTON_WHEEL_UP or (click and LOG_UP.has_point(pointer)):
		log_offset = maxi(0,log_offset-1)
	elif event.is_action_pressed("ui_down") or wheel==MOUSE_BUTTON_WHEEL_DOWN or (click and LOG_DOWN.has_point(pointer)):
		if log_offset+LOG_ROWS<journal.entries.size(): log_offset += 1
	if previous!=log_offset and wheel not in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]: effects.click()

func log_line(label: String, x: int, y: int, tint: Color) -> void:
	caption(label,x+floori(label.length()*3.5),y,tint)

func draw_log() -> void:
	var count := journal.entries.size()
	bevel(Vector2(320,180),300,162,10,STEEL)
	bevel(Vector2(320,180),299,161,10,NIGHT)
	caption("REGISTRO DE CICLOS",172,32,IVORY,2)
	if count==0:
		caption("BITO AÑADIRÁ EL PRIMER INFORME AL CERRAR EL CICLO.",320,173,MINT)
	else:
		caption("MÁS RECIENTE PRIMERO",512,37,MINT)
	for row in range(mini(LOG_ROWS,count-log_offset)):
		var cycle_number := count-1-log_offset-row
		var entry: Dictionary = journal.entries[cycle_number]
		var y := 64+74*row
		var tint := GLOW if entry.done else FIRE
		box(43,y,554,1,EDGE)
		box(43,y+9,3,55,tint)
		log_line("CICLO %02d" % cycle_number,56,y+9,tint)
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
	var cycle_number := journal.number()-1 if evening else journal.number()
	draw_polygon(PackedVector2Array([Vector2(0,180),Vector2(640,180),Vector2(640,360),Vector2(0,360)]),
		PackedColorArray([Color(NIGHT,0),Color(NIGHT,0),NIGHT,NIGHT]))
	box(0,221,640,139,Color(NIGHT,.80))
	box(0,0,640,45,Color(NIGHT,.78))
	var heading := "BITÁCORA" if evening else "AL DESPERTAR"
	if journal.phase==Journal.Phase.DUSK: heading = "QUEDAN %d SEGUNDOS" % (Journal.SECONDS_PER_CYCLE-state.elapsed_seconds)
	if journal.phase==Journal.Phase.LESSON: heading = "EL PRIMER G1"
	if journal.phase in [Journal.Phase.ARRIVAL,Journal.Phase.WELCOME]: heading = "BIENVENIDA"
	if journal.phase==Journal.Phase.DISCOVERY: heading = "EL PRIMER G2"
	if bito.reader:
		log_line("G2    INTÉRPRETE",36,18,MINT)
	else:
		log_line("G1    INGENIERO" if bito.engineer else "BITO    "+heading,36,18,FIRE if bito.engineer else MINT)
	var label := "FIN DEL CICLO" if evening else "INICIO DEL CICLO" if journal.phase==Journal.Phase.MORNING else "CICLO"
	caption("%s %02d" % [label,cycle_number],548,18,FIRE)
	if bito.reader: organism(Vector2(84,284),2,bito.elapsed,false,false,4.0)
	elif bito.engineer: engineer_portrait.draw(self,bito)
	else: portrait.draw(self,bito)
	var remaining := bito.letters
	for i in bito.lines.size():
		var line: String = bito.lines[i]
		var size := 2 if line.length()<=37 else 1
		var visible_part := line.left(maxi(0,remaining))
		caption(visible_part,171+visible_part.length()*3*size,230+i*26,IVORY if i==0 else FIRE,size,0)
		remaining -= line.length()+1
	var button := "MOSTRAR TODO"
	if bito.complete:
		button = "SEGUIR"
		if bito.last:
			var detail: String
			if journal.phase==Journal.Phase.DUSK:
				detail = "EL RELOJ SE DETENDRÁ MIENTRAS LEE LA BITÁCORA"
			elif journal.phase==Journal.Phase.ARRIVAL:
				detail = "EN EL ARCHIVO, CADA CRISTAL DARÁ UN PUNTO DE INVESTIGACIÓN"
			elif journal.phase==Journal.Phase.DISCOVERY:
				detail = "INVESTIGACIÓN COMPLETA. FUSIONE CUATRO G1 LIBRES PARA FORMAR UN G2"
			elif journal.phase==Journal.Phase.WELCOME:
				detail = ""
			elif journal.phase==Journal.Phase.LESSON:
				detail = "CREE OTRO G0 Y FUSIONE LA PAREJA PARA FORMAR UN G1"
			elif evening:
				var entry: Dictionary = journal.entries.back()
				var result := "+"+Colony.format_bytes(entry.reward) if entry.done else "PENDIENTE"
				detail = (entry.title if entry.note else entry.works)+"     "+result
			else:
				detail = journal.hint(state)+"     +"+Colony.format_bytes(Journal.REWARD)
			caption(detail,394,288,MINT,1,0)
			button = "CONTINUAR"
			if evening: button = "DESPERTAR"
			elif journal.phase==Journal.Phase.MORNING: button = "OBSERVAR" if cycle_number==0 else "COMENZAR"
	page_button(NEXT_CYCLE,button,true)
	caption("V   VOZ ACTIVA" if bito.audible else "V   SIN VOZ",522,322,MINT)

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
		costs[0] = "%d DE %d" % [state.total_orbs,Colony.FIRST_DELIVERIES]
	for i in population_slots():
		var p := slot(i).get_center()
		var tint := action_frame(i)
		organism(p+Vector2(-42,0),i,time*1.6)
		caption(titles[i],p.x+21,p.y-14,tint)
		caption(costs[i],p.x+21,p.y+4,MINT if state.can(i) else STEEL)
	if not state.formed_g1: return
	for x in [43,597]:
		box(x-26,302,52,1,EDGE)
	caption("GENEZI",43,286,MINT)
	caption("FUSIÓN",597,286,MINT)

const TREE := [Vector2(182,199),Vector2(305,139),Vector2(305,259),Vector2(64,139),Vector2(64,259)]
const BUY := Rect2(390,246,224,32)
const REMOVE := Rect2(390,285,224,26)

func card(kind: int) -> Rect2:
	return Rect2(TREE[kind]-Vector2(51,53),Vector2(102,106))

func plan_input(event: InputEvent, confirm: bool, p: Vector2) -> void:
	var click: bool = event is InputEventMouseButton and event.pressed
	if event.is_action_pressed("ui_cancel") or (click and event.button_index==MOUSE_BUTTON_RIGHT):
		effects.click()
		if removing: removing = false
		else: planning = false
		return
	var discard: bool = (event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_X) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_X)
	var choice := blueprint
	if click and event.button_index==MOUSE_BUTTON_LEFT:
		for kind in TREE.size():
			if card(kind).has_point(p): choice = kind
		confirm = BUY.has_point(p)
		discard = REMOVE.has_point(p)
	elif event.is_action_pressed("ui_left"):
		choice = Kind.CORE if blueprint in [Kind.CORE,Kind.WORKSHOP,Kind.EXOSCOPE] else Kind.WORKSHOP
	elif event.is_action_pressed("ui_right"):
		if blueprint in [Kind.CORE,Kind.EXOSCOPE]: choice = Kind.WORKSHOP
		elif blueprint==Kind.WORKSHOP: choice = Kind.ROUTER
	elif event.is_action_pressed("ui_up"): choice = Kind.CORE if blueprint==Kind.EXOSCOPE else Kind.ROUTER
	elif event.is_action_pressed("ui_down"): choice = Kind.EXOSCOPE if blueprint in [Kind.CORE,Kind.EXOSCOPE] else Kind.ARCHIVE
	if choice!=blueprint:
		effects.click()
		blueprint = choice
		removing = false
	if discard and state.can_remove(blueprint):
		effects.click()
		removing = not removing
	elif confirm and removing:
		state.remove(blueprint)
		effects.cue(effects.install)
		swarm.expanded = state.powered
		starts.erase(blueprint)
		removing = false
	elif confirm and state.pending(blueprint):
		if state.assist(blueprint):
			effects.click()
			planning = false
	elif confirm and state.improve(blueprint):
		effects.click()
		effects.cue(effects.install)
		if state.pending(blueprint):
			starts[blueprint] = {"time":time,"origin":refiner_position(mini(7,state.available[1]))}
			planning = false

func draw_plan() -> void:
	box(0,43,640,317,NIGHT)
	caption("ÁRBOL DE MEJORAS",120,54,FIRE,2,1)
	box(368,78,1,236,EDGE)
	conduit(PackedVector2Array([TREE[Kind.EXOSCOPE],TREE[Kind.CORE],Vector2(123,139),Vector2(123,199),TREE[Kind.WORKSHOP]]),GLOW)
	for kind in [Kind.ROUTER,Kind.ARCHIVE]:
		conduit(PackedVector2Array([TREE[Kind.WORKSHOP],Vector2(244,199),Vector2(244,TREE[kind].y),TREE[kind]]),GLOW if state.built(Kind.WORKSHOP) else STEEL)
	for kind in TREE.size():
		var p: Vector2 = TREE[kind]
		var active := kind==blueprint
		var tint := FIRE if active else (GLOW if state.built(kind) else STEEL)
		bevel(p,51,53,6,tint)
		bevel(p,49,51,5,DEEP if active else NIGHT)
		if kind==Kind.CORE:
			draw_set_transform(p-Vector2(0,3)-CORE*.55,0,Vector2.ONE*.55)
			reactor(false)
			draw_set_transform(Vector2.ZERO)
		else:
			station(p+Vector2(0,3) if kind==Kind.ROUTER else p,kind)
		caption(Colony.NAMES[kind],p.x,p.y+18,IVORY if active else MINT)
		if state.pending(kind):
			caption("EN OBRA",p.x,p.y+33,FIRE)
			continue
		if kind==Kind.EXOSCOPE:
			caption("INSTALADO" if state.built(kind) else "SIN INSTALAR",p.x,p.y+33,tint)
			continue
		for i in Colony.max_level(kind):
			box(p.x-29+i*21,p.y+36,16,3,tint if i<state.levels[kind] else EDGE)
	var k := blueprint
	var level: int = state.levels[k]
	var reason := state.obstacle(k)
	var info: String = ["PERMITE CREAR ROUTER Y ARCHIVO","AMPLÍA LA CÚPULA DE SOPORTE VITAL","CALIBRA EL ARCHIVO CON 3 CRISTALES","GENERA DATOS DE FORMA CONTINUA","CAMBIO DE PERSPECTIVA"][k]
	var status := "NIVEL %d DE %d" % [level,Colony.max_level(k)] if level else ("EN OBRA" if state.pending(k) else "SIN INSTALAR")
	caption(Colony.NAMES[k],502,79,IVORY,2)
	caption(status,502,105,FIRE)
	caption(info,502,129,MINT)
	box(390,149,224,1,EDGE)
	var value := Colony.effect(k,maxi(1,level))
	var next := Colony.effect(k,level+1)
	var upgrading := level>0 and level<Colony.max_level(k)
	var amount := "DE %d A %d" % [value,next] if upgrading else str(value)
	match k:
		Kind.WORKSHOP:
			caption("LOS G1 CONSTRUYEN",502,161,IVORY)
			caption("UN %d%% MÁS RÁPIDO" % value,502,179,GLOW)
			if upgrading: caption("CON LA MEJORA, UN %d%% MÁS RÁPIDO" % next,502,207,FIRE)
		Kind.ROUTER:
			caption("DATOS POR CRISTAL ENTREGADO",502,165,IVORY)
			caption(amount+" B",502,187,GLOW)
		Kind.ARCHIVE:
			caption("PUNTOS DE INVESTIGACIÓN",502,162,IVORY)
			caption("POR CRISTAL ENTREGADO",502,178,IVORY)
			caption(amount+" PI",502,199,GLOW)
		Kind.EXOSCOPE:
			caption("LA COLONIA QUEDA EN PAUSA",502,165,IVORY)
			caption("HAZ CLIC EN LA LENTE" if level else "CONSTRUCCIÓN EN 1 S",502,187,GLOW)
		Kind.CORE:
			caption("PRODUCCIÓN DEL NÚCLEO",502,165,IVORY)
			caption(amount+" B POR SEGUNDO",502,187,GLOW)
	var detail := ""
	if not level and not state.pending(k): detail = "SE NECESITA UN G1 PARA CONSTRUIR"
	if k==Kind.ROUTER: detail = "UN G1 SE QUEDA EN EL ROUTER"
	if state.pending(k):
		detail = "2 G1 CONSTRUYENDO" if state.jobs[k].has("helper") else "OTRO G1 DUPLICA LA VELOCIDAD"
	if removing: detail = "RECUPERAS "+Colony.format_bytes(state.refund(k))
	caption(detail,502,222,FIRE if removing else MINT)
	var action := "MEJORAR" if level else "INSTALAR"
	if not state.pending(k) and level<Colony.max_level(k): action += "   "+Colony.format_bytes(state.price(k))
	if reason:
		action = reason
		if not state.pending(k) and level<Colony.max_level(k):
			action = Colony.format_bytes(state.price(k))+"   "+reason
	if state.pending(k):
		if state.jobs[k].has("helper"): reason = "EQUIPO COMPLETO"
		elif not state.available[1]: reason = "FALTA UN G1 LIBRE"
		else: reason = ""
		action = reason if reason else "ASIGNAR OTRO G1"
	if removing: action = "CONFIRMAR"
	draw_rect(BUY,GLOW if not reason or removing else EDGE)
	caption(action,502,257,NIGHT if not reason or removing else IVORY)
	if state.can_remove(k):
		draw_rect(REMOVE,EDGE,false)
		caption("VOLVER" if removing else ("X  CANCELAR OBRA" if state.pending(k) else "X  DESMONTAR"),502,293,COPPER)
	elif k==Kind.WORKSHOP and level: caption("RETIRA PRIMERO LAS RAMAS",502,293,STEEL)
	box(0,324,640,1,EDGE)
	caption("FLECHAS  ELEGIR        ENTER  CONFIRMAR        TAB  CERRAR",320,337,MINT)
