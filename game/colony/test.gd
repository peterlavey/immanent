extends Node

const Colony = preload("res://game/colony/colony.gd")
const A = Colony.Action
const K = Colony.Kind
const Walkers = preload("res://game/colony/walkers.gd")

func _ready() -> void:
	if not OS.is_debug_build():
		get_tree().quit()
		return
	assert(Colony.format_bytes(0)=="0 B")
	assert(Colony.format_bytes(999)=="999 B")
	assert(Colony.format_bytes(1000)=="1 KB")
	assert(Colony.format_bytes(999999)=="999,99 KB")
	assert(Colony.format_bytes(1000000)=="1 MB")
	assert(Colony.format_bytes(1250000000)=="1,25 GB")
	var balance := Colony.new()
	balance.total_orbs = Colony.FIRST_DELIVERIES
	balance.data = 999999
	balance.collect(1)
	assert(Colony.format_bytes(balance.data)=="1 MB")
	balance.act(A.BIRTH)
	assert(balance.data==999993)
	check_walkers()
	check_first_deliveries()
	check_quiet_day()
	check_overnight()
	var scout := Walkers.new()
	scout.rng.seed = 81
	scout.sync(1,true)
	scout.advance(8,1)
	assert(not scout.recovered and not scout.carrier())
	scout.expanded = true
	for i in range(1800):
		scout.advance(1.0/60,1)
		if scout.carrier(): break
	assert(scout.carrier() and scout.carrier().floor_pos.x>Walkers.CENTER.x+Walkers.RADIUS)
	scout.sync(0)
	scout.advance(.2,0)
	assert(not scout.recovered)
	scout.sync(1)
	scout.advance(30,1)
	assert(scout.recovered)
	print("Un G0 cruza el antiguo límite. Se puede recuperar el fragmento tras una fusión")
	var idle := Colony.new()
	idle.available[0] = 2
	var workers := Walkers.new()
	workers.rng.seed = 42
	workers.sync(2,true)
	for i in range(20):
		idle.collect(workers.advance(1,2))
		idle.tick()
	print("C20 con dos G0 ",Colony.format_bytes(idle.data))
	assert(idle.data==20+Colony.ORB_DATA*(workers.bodies[0].deliveries+workers.bodies[1].deliveries) and idle.buildings.is_empty())
	var c := Colony.new()
	c.total_orbs = Colony.FIRST_DELIVERIES
	c.available[0] = 2
	c.act(A.G1)
	assert(c.rate()==4 and not c.build(0,0))
	for i in range(10): c.tick()
	assert(c.buildings.is_empty() and c.data==40)
	assert(not c.build(-1,0) and not c.build(10,0) and not c.build(0,3))
	assert(not c.build(2,K.BEACON) and not c.build(3,K.ARCHIVE))
	assert(c.build(0,K.WORKSHOP) and c.available[1]==0)
	c.remove(0)
	assert(c.data==40 and c.available[1]==1)
	c.data = 200
	c.available[1] = 4
	assert(c.build(0,K.WORKSHOP))
	for i in range(12): c.tick()
	assert(c.duration(9,K.BEACON)==14 and c.duration(3,K.BEACON)==20)
	assert(c.build(9,K.BEACON) and c.build(3,K.ARCHIVE))
	c.remove(0)
	assert(c.built(K.WORKSHOP) and not c.can(A.G2))
	c.collect(4)
	assert(c.jobs[9].left==10 and c.jobs[3].left==24)
	for i in range(24): c.tick()
	assert(c.powered and c.available[1]==3 and not c.can(A.G2))
	c.act(A.BIRTH)
	c.act(A.BIRTH)
	c.act(A.G1)
	assert(c.powered and c.can(A.G2))
	c.act(A.G2)
	c.collect(3)
	for i in range(10): c.tick()
	assert(c.received_at==0)
	c.fragment = true
	for i in range(10): c.tick()
	assert(c.received_at==60)
	print("Ramas, soporte, compilador, muestras y lectura OK")
	var intro = preload("res://game/intro/intro.tscn").instantiate()
	add_child(intro)
	intro.world = 0
	intro.show_page(intro.Page.SIGNAL)
	assert(not intro.colony)
	intro.demo = false
	intro.preview = true
	intro.show_page(intro.Page.SIGNAL)
	assert(not intro.colony)
	intro.preview = false
	intro.show_page(intro.Page.TITLE)
	var seen := Discoveries.genezi_intro_seen
	Discoveries.genezi_intro_seen = true
	intro.elapsed = 1.0
	press(intro,KEY_ENTER)
	Discoveries.genezi_intro_seen = seen
	var play = intro.colony
	play.set_process(false)
	if "--bito" in OS.get_cmdline_user_args():
		for page in play.bito.pages.size():
			for frame in range(240):
				play._process(1.0/30)
				await get_tree().process_frame
				if play.bito.complete: break
			for frame in range(36):
				play._process(1.0/30)
				await get_tree().process_frame
			press(play,KEY_ENTER)
		for frame in range(130):
			play._process(1.0/30)
			await get_tree().process_frame
		intro.queue_free()
		await get_tree().process_frame
		get_tree().quit()
		return
	for frame in range(18): play._process(1.0/60)
	var seen_letters: int = play.bito.letters
	assert(seen_letters>0 and not play.bito.complete and play.bito.syllable>0)
	assert(play.bito.stream!=null and play.bito.vowels.size()==5)
	press(play,KEY_V)
	assert(not play.bito.audible)
	press(play,KEY_V)
	press(play,KEY_ESCAPE)
	play._process(3)
	assert(play.bito.letters==seen_letters)
	press(play,KEY_DOWN)
	press(play,KEY_DOWN)
	press(play,KEY_ENTER)
	press(play,KEY_DOWN)
	assert(play.log_open and play.log_offset==0 and play.journal.entries.is_empty())
	press(play,KEY_ESCAPE)
	press(play,KEY_ESCAPE)
	assert(not play.paused and play.journal.phase==play.Journal.Phase.MORNING)
	press(play,KEY_ENTER)
	assert(play.bito.page==0 and play.bito.complete)
	press(play,KEY_ENTER)
	play._process(60)
	assert(play.bito.page==1 and play.bito.complete and play.bito.gesture==play.Bito.Gesture.WONDER)
	press(play,KEY_ENTER)
	play._process(60)
	assert(play.bito.last and play.bito.text.contains("MINAR") and play.bito.gesture==play.Bito.Gesture.EAGER)
	press(play,KEY_2)
	assert(play.state.cycle==0 and play.state.available==[1,0,0])
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"dia")
	press(play,KEY_ENTER)
	press(play,KEY_SPACE)
	press(play,KEY_RIGHT)
	play.swarm.rng.seed = 42
	assert(play.actions().is_empty() and play.selected==-1)
	assert(play.guidance().contains("ESPERA"))
	assert(play.swarm.bodies.size()==1)
	assert(play.swarm.orbs.size()==1)
	for o in play.swarm.orbs:
		assert(Walkers.distance_on_ground(o.ground-Walkers.CENTER)>Walkers.RADIUS)
	for w in play.swarm.bodies: assert(w.target==null)
	assert(play.area(A.G1)==Rect2() and play.area(A.G2)==Rect2())
	press(play,KEY_5)
	assert(not play.planning)
	play._process(.45)
	if "--crt" in OS.get_cmdline_user_args():
		await snapshot(play,"crt")
		press(play,KEY_ESCAPE)
		press(play,KEY_UP)
		press(play,KEY_UP)
		await snapshot(play,"crt-pausa")
		press(play,KEY_ESCAPE)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/colonia.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert(play.state.cycle==0)
	play._process(2.35)
	assert(play.state.data==2 and play.guidance().contains("VUELVE"))
	for w in play.swarm.bodies: assert(w.task==Walkers.Task.CARRY)
	var position_before: Vector2 = play.swarm.bodies[0].floor_pos
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(5)
	assert(play.swarm.bodies[0].floor_pos==position_before and play.state.data==2)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(.45)
	assert(play.swarm.bodies[0].task==Walkers.Task.UNLOAD and play.state.data==3)
	play._process(1.25)
	assert(play.guidance().contains("4 B"))
	assert(play.state.data==8 and play.state.daily_orbs==1 and play.actions().is_empty())
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(5)
	assert(play.state.cycle==4 and is_equal_approx(play.fraction,.5))
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert(play.state.data==8)
	play._process(1.5)
	assert(play.state.data==10 and play.journal.reward==0)
	press(play,KEY_1)
	press(play,KEY_2)
	assert(play.state.available==[1,0,0] and play.guidance().contains("1 DE 5"))
	while play.state.total_orbs<Colony.FIRST_DELIVERIES and play.state.cycle<60:
		assert(play.actions().is_empty() and play.journal.reward==0)
		play._process(1)
	var opening: int = play.state.cycle
	print("Quinta entrega C",opening," saldo ",play.state.data)
	assert(play.state.total_orbs==5 and play.state.data==opening+20+play.Journal.REWARD)
	assert(play.reward_until>play.time and play.suggested()==A.BIRTH)
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"objetivo")
	press(play,KEY_ENTER)
	assert(play.state.available==[2,0,0] and play.suggested()==A.BIRTH)
	assert(play.area(A.G1).get_center().x==320)
	assert(play.actions()==[A.BIRTH,A.G1])
	press(play,KEY_RIGHT)
	assert(play.selected==A.BIRTH)
	press(play,KEY_RIGHT)
	var confirm := InputEventJoypadButton.new()
	confirm.button_index = JOY_BUTTON_A
	confirm.pressed = true
	play._unhandled_input(confirm)
	assert(play.forming(1,0) and play.fusions[0].origins.size()==2)
	assert(play.swarm.bodies.is_empty())
	assert(play.actions()==[A.BIRTH,A.BUILD] and play.state.buildings.is_empty())
	press(play,KEY_4)
	press(play,KEY_RIGHT)
	press(play,KEY_DOWN)
	assert(play.planning and play.blueprint==K.BEACON and play.lot==9)
	press(play,KEY_ENTER)
	assert(play.planning and play.state.jobs.is_empty())
	press(play,KEY_ESCAPE)
	assert(play.visible and not play.planning)
	play._process(8)
	assert(play.fusions.is_empty())
	assert(play.state.cycle==opening+8 and play.suggested()==A.BUILD)
	assert(play.music.playing and not play.music.awakened)
	press(play,KEY_4)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/construccion.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	press(play,KEY_ENTER)
	assert(play.state.jobs[9].left==12 and not play.planning)
	press(play,KEY_ESCAPE)
	assert(play.paused and play.crt.visible)
	press(play,KEY_UP)
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	assert(play.paused and not play.crt.visible)
	press(play,KEY_ESCAPE)
	assert(not play.paused and not play.crt.visible)
	press(play,KEY_ESCAPE)
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"pausa")
	press(play,KEY_1)
	play._process(30)
	assert(play.state.cycle==opening+8 and play.state.jobs[9].left==12 and not play.state.available[0])
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	play._process(30)
	assert(play.state.cycle==opening+8 and not play.visible)
	intro.demo = false
	intro.show_page(intro.Page.SIGNAL)
	assert(intro.colony==play and play.visible and play.state.cycle==opening+8)
	assert(not play.crt.visible)
	press(play,KEY_ESCAPE)
	press(play,KEY_UP)
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	assert(play.paused and play.crt.visible and play.state.cycle==opening+8)
	press(play,KEY_ESCAPE)
	play._process(3)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/obra.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(9)
	assert(play.state.built(K.WORKSHOP) and play.journal.reward==10)
	play._process(119.75-play.state.cycle)
	assert(play.state.cycle==119 and play.journal.entries.is_empty())
	play._process(.25)
	assert(play.journal.entries[0].totals.contains("ORBES  5"))
	assert(play.journal.entries[0].reward==10 and play.state.data==452-3*opening)
	assert(play.state.cycle==120 and play.journal.entries[0].done)
	assert(play.journal.entries[0].totals.contains("FUSIONES  1"))
	assert(play.journal.entries[0].works.contains("COMPILADOR"))
	assert(play.journal.entries[0].note.contains("ERAN UNO"))
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"bitacora")
	resume_day(play)
	assert(play.journal.morning(play.state)[0].contains("NUESTRA LUZ"))
	play._process(3)
	for i in range(Colony.LOTS.size()):
		assert(play.lot_at(play.site_position(i))==i)
	assert(play.state.buildings[9]==K.WORKSHOP)
	press(play,KEY_4)
	press(play,KEY_ENTER)
	assert(play.state.jobs[0].left==14)
	play.swarm.rng.seed = 31
	press(play,KEY_1)
	press(play,KEY_1)
	play._process(.23)
	var first = play.swarm.bodies[0]
	assert(first.height>10)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var height: float = first.height
	play._process(1)
	assert(first.height==height)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(14)
	assert(play.state.powered and play.swarm.expanded and play.suggested()!=A.G1)
	play._process(3)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/baliza.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(107)
	assert(play.state.cycle==240)
	resume_day(play)
	play._process(97.23)
	assert(play.state.fragment and not play.state.received_at)
	press(play,KEY_5)
	assert(play.state.powered and play.state.available[1]==0 and play.swarm.expanded)
	assert(play.suggested()==A.G1)
	press(play,KEY_2)
	press(play,KEY_1)
	press(play,KEY_1)
	assert(play.state.powered and play.state.available==[2,1,0])
	press(play,KEY_4)
	press(play,KEY_ENTER)
	assert(play.state.pending(K.ARCHIVE))
	play._process(45)
	assert(play.state.cycle==360)
	resume_day(play)
	play._process(112.23)
	assert(play.state.samples==3)
	for i in range(3):
		if i>0:
			press(play,KEY_1)
			press(play,KEY_1)
		press(play,KEY_2)
	assert(play.state.available==[0,4,0])
	assert(play.suggested()==A.G2)
	press(play,KEY_ENTER)
	assert(play.fusions.size()==1 and play.forming(2,0))
	assert(play.fusions[0].origins.size()==4)
	play._process(1.25)
	assert(play.forming(2,0))
	play._process(8.75)
	assert(play.state.cycle==480 and play.journal.entries.size()==4)
	for entry in play.journal.entries:
		assert(entry.note.length()<=68)
		assert(entry.note.split("\n").size()==2)
	assert(play.journal.entries[3].done and play.journal.entries[3].note.contains("HOLA"))
	press(play,KEY_LEFT)
	press(play,KEY_RIGHT)
	assert(play.journal.phase==play.Journal.Phase.EVENING)
	press(play,KEY_ESCAPE)
	press(play,KEY_DOWN)
	press(play,KEY_DOWN)
	press(play,KEY_ENTER)
	assert(play.log_open and play.log_offset==0)
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"registro")
	press(play,KEY_DOWN)
	press(play,KEY_DOWN)
	assert(play.log_offset==1 and play.journal.entries[0].works.contains("COMPILADOR"))
	press(play,KEY_UP)
	assert(play.log_offset==0)
	play._process(50)
	press(play,KEY_ENTER)
	assert(not play.log_open and play.paused and play.state.cycle==480)
	press(play,KEY_ESCAPE)
	assert(not play.paused and play.journal.phase==play.Journal.Phase.EVENING)
	resume_day(play)
	play._process(2.23)
	print("Cuatro Hertz, pausa, historial y recuerdo al cierre OK")
	assert(play.fusions.is_empty())
	assert(play.state.received_at==480 and play.music.awakened)
	assert(play.state.powered and play.swarm.expanded and play.state.available[1]==0)
	print("Recuerdo sin inyectar recursos C",play.state.received_at)
	play.music._process(3.6)
	assert(play.music.intensity==1 and play.music.mix.get_sync_stream_volume(0)<-70)
	assert(play.music.QUIET.loop_mode==1 and play.music.GROOVE.loop_mode==1)
	assert(play.music.QUIET.get_length()==40 and play.music.GROOVE.get_length()==40)
	press(play,KEY_M)
	assert(not play.music.muted)
	press(play,KEY_ESCAPE)
	press(play,KEY_DOWN)
	press(play,KEY_ENTER)
	assert(play.music.muted and play.paused)
	press(play,KEY_ESCAPE)
	play._process(1)
	assert(play.music.muted and play.state.cycle==483)
	press(play,KEY_4)
	press(play,KEY_LEFT)
	press(play,KEY_LEFT)
	assert(play.lot==0)
	press(play,KEY_ENTER)
	assert(play.removing and play.state.buildings.has(0))
	press(play,KEY_ESCAPE)
	assert(not play.removing and play.planning)
	press(play,KEY_ENTER)
	press(play,KEY_ENTER)
	assert(not play.state.buildings.has(0) and play.state.received_at==480)
	assert(not play.state.powered and play.state.available[1]==1)
	print("Guía, cambio musical, silencio y desmontaje OK")
	var chosen: int = play.blueprint
	var birth_slot: Rect2 = play.area(A.BIRTH)
	assert(not birth_slot.intersects(play.card(3)))
	for key in [KEY_1,KEY_1,KEY_2]:
		press(play,key)
		assert(play.planning and play.lot==0 and play.blueprint==chosen)
	assert(play.state.available==[0,2,1])
	press(play,KEY_4)
	assert(not play.planning and play.area(A.BIRTH)==birth_slot)
	print("Creación y fusión con plano abierto, obra y nodo conservados OK")
	if "--depth" in OS.get_cmdline_user_args():
		await check_depth(play)
	intro.speaker.stop()
	intro.queue_free()
	await get_tree().create_timer(.65).timeout
	print("OK")
	get_tree().quit()

func press(target: Node, key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	target._unhandled_input(event)

func check_walkers() -> void:
	var swarm := Walkers.new()
	swarm.rng.seed = 42
	swarm.sync(2,true)
	var a := swarm.bodies[0]
	var b := swarm.bodies[1]
	# El que nació a la derecha está ahora más cerca del orbe izquierdo.
	a.floor_pos = Vector2(230,196)
	b.floor_pos = Vector2(192,158)
	swarm.update_orbs(1.4)
	assert(b.target==swarm.orbs[0] and a.target==null)
	swarm.update_orbs(.9)
	assert(a.target==swarm.orbs[1] and a.target!=b.target)
	swarm.sync(1)
	assert(swarm.orbs.size()==2)
	a.target = null
	swarm.assign_targets()
	assert(a.target==swarm.orbs[0])
	print("Reparto por cercanía y reasignación OK")
	swarm.sync(2)
	b = swarm.bodies[1]
	for w in [a,b]:
		w.floor_pos = Vector2(320+w.side*154,160)
		w.velocity = Vector2.ZERO
		w.lift = 0
		w.height = 0
		swarm.point_at(w.floor_pos+Vector2(w.side*52,0))
		swarm.advance(.5,2)
		assert(w.retreat>0 and swarm.edge_flash>0)
		swarm.advance(1.5,2)
		assert(w.retreat==0 and swarm.edge_flash==0)
	print("Retorno al límite OK")
	a.floor_pos = Vector2(310,205)
	b.floor_pos = Vector2(330,205)
	a.task = Walkers.Task.SEEK
	b.task = Walkers.Task.SEEK
	a.velocity = Vector2(35,0)
	b.velocity = -a.velocity
	swarm.collide(a,b)
	assert(a.velocity.x<0 and b.velocity.x>0)
	assert(a.floor_pos.distance_to(b.floor_pos)>=24)
	swarm.sync(1)
	for i in range(90): swarm.advance(1.0/60,1)
	a.lift = 0
	a.height = 0
	a.task = Walkers.Task.CARRY
	swarm.tap(a.floor_pos)
	swarm.advance(.2,1)
	assert(a.height>15)
	var landed := false
	for i in range(60):
		swarm.advance(1.0/60,1)
		if a.squash>0:
			landed = true
			break
	assert(landed and a.lift>0)
	var crowd := Walkers.new()
	crowd.rng.seed = 42
	crowd.sync(2,true)
	crowd.sync(30)
	assert(crowd.bodies.size()==8)
	var total := 0
	for i in range(3600):
		total += crowd.advance(1.0/60,30)
		for w in crowd.bodies:
			assert(w.height>=0 and Walkers.distance_on_ground(w.floor_pos-Walkers.CENTER)<=Walkers.SAFE_RADIUS+.001)
	var expected := 0
	for i in range(8):
		assert(crowd.bodies[i].deliveries>0)
		expected += crowd.bodies[i].deliveries*(4 if i<6 else 3)
	assert(total==expected)
	print("Choque, salto, rebote, descargas y límites OK")

func check_depth(play: Node2D) -> void:
	# Nodo inferior izquierda, con el G0 detrás y delante del mismo compilador.
	play.planning = false
	play.state = Colony.new()
	play.state.total_orbs = Colony.FIRST_DELIVERIES
	play.state.buildings[6] = K.WORKSHOP
	play.swarm = Walkers.new()
	play.swarm.sync(1)
	var w: Walkers.Walker = play.swarm.bodies[0]
	w.height = 0
	var base: Vector2 = play.site_position(6)
	var pair := Image.create(400,180,false,Image.FORMAT_RGB8)
	for i in range(2):
		w.floor_pos = base+Vector2(3,-28 if i==0 else 9)
		play.queue_redraw()
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		var scale := Vector2(frame.get_size())/Vector2(640,360)
		var crop := frame.get_region(Rect2i((base-Vector2(50,68))*scale,Vector2(100,90)*scale))
		crop.convert(Image.FORMAT_RGB8)
		crop.resize(200,180,Image.INTERPOLATE_NEAREST)
		pair.blit_rect(crop,Rect2i(0,0,200,180),Vector2i(i*200,0))
	assert(pair.save_png("res://docs/profundidad.png")==OK)

func resume_day(play: Node) -> void:
	var cycle: int = play.state.cycle
	var balance: int = play.state.data
	press(play,KEY_1)
	play._process(50)
	assert(play.state.cycle==cycle and play.state.data==balance)
	press(play,KEY_ENTER)
	while play.journal.phase==play.Journal.Phase.MORNING:
		play._process(50)
		assert(play.state.cycle==cycle and play.state.data==balance)
		press(play,KEY_ENTER)

func snapshot(play: Node, filename: String) -> void:
	if play.journal.phase!=play.Journal.Phase.ACTIVE and not play.paused:
		play._process(6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/"+filename+".png")
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)

func check_quiet_day() -> void:
	var journal := preload("res://game/colony/journal.gd").new()
	var c := Colony.new()
	var solo := Walkers.new()
	solo.rng.seed = 42
	solo.sync(1,true)
	assert(journal.dialogue(c)[1][1].contains("ÁMBAR"))
	journal.confirm(c)
	for i in range(journal.STEPS):
		c.collect(solo.advance(1,1))
		c.tick()
		journal.check_goal(c)
	journal.close_day(c)
	assert(journal.entries[0].note.contains("PRIMER ORBE") and journal.reward==10)
	journal.confirm(c)
	assert(journal.morning(c)[1].contains("VIOLETA") and journal.hint(c).contains("CREE OTRO"))
	print("Primer día sin intervenir, orbes ",c.total_orbs," y nota del primer orbe OK")

func check_first_deliveries() -> void:
	var journal := preload("res://game/colony/journal.gd").new()
	var c := Colony.new()
	journal.confirm(c)
	c.collect(4)
	journal.close_day(c)
	assert(not journal.entries[0].done and not c.can(A.BIRTH))
	journal.confirm(c)
	assert(journal.goal==journal.Goal.FIRST_ORBS)
	journal.confirm(c)
	c.collect(1)
	assert(journal.check_goal(c) and c.can(A.BIRTH))
	journal.close_day(c)
	journal.confirm(c)
	assert(journal.goal==journal.Goal.WORKSHOP and journal.hint(c).contains("CREE OTRO"))
	journal.confirm(c)
	assert(c.can(A.BIRTH) and c.daily_orbs==0)
	c.act(A.BIRTH)
	c.act(A.BIRTH)
	c.act(A.G1)
	assert(c.available==[1,1,0])
	print("Entregas acumuladas, nacimiento y fusión con un recolector libre OK")

func check_overnight() -> void:
	var journal := preload("res://game/colony/journal.gd").new()
	var c := Colony.new()
	c.total_orbs = Colony.FIRST_DELIVERIES
	c.available[0] = 2
	journal.goal = journal.choose(c)
	journal.confirm(c)
	c.act(A.G1)
	for i in range(journal.STEPS-1): c.tick()
	assert(c.build(0,K.WORKSHOP))
	c.tick()
	journal.close_day(c)
	assert(journal.entries[0].reward==0)
	assert(not journal.entries[0].done and c.jobs[0].left==11)
	journal.confirm(c)
	assert(journal.hint(c).contains("EN PROCESO"))
	journal.confirm(c)
	for i in range(journal.STEPS): c.tick()
	journal.close_day(c)
	assert(journal.entries[1].done and c.daily_fusions==0 and c.built(K.WORKSHOP))
	assert(not journal.entries[0].done and journal.entries[0].works.contains("NINGUNO"))
	journal.confirm(c)
	journal.confirm(c)
	c.collect(2)
	assert(journal.remark(c).is_empty())
	c.received_at = c.cycle
	journal.close_day(c)
	for day in range(2):
		journal.confirm(c)
		journal.confirm(c)
		c.collect(3)
		var before := c.data
		assert(journal.check_goal(c))
		assert(not journal.check_goal(c))
		journal.close_day(c)
		assert(c.data==before+10 and journal.entries.back().reward==10)
	print("Recompensa única por día OK")
	print("Compilador pendiente al cierre y terminado al día siguiente OK")
