extends Node

const Colony = preload("res://game/colony/colony.gd")
const A = Colony.Action
const K = Colony.Kind
const Walkers = preload("res://game/colony/walkers.gd")
var visits := 0
var human_visits := 0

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
	var scope := Colony.new()
	assert(scope.built(K.EXOSCOPE) and scope.data==0 and scope.jobs.is_empty())
	assert(scope.available==[1,0,0] and scope.cycle_builds.is_empty())
	scope.remove(K.EXOSCOPE)
	scope.collectors = 2
	scope.act(A.G1)
	assert(scope.price(K.EXOSCOPE)==0 and scope.improve(K.EXOSCOPE))
	assert(scope.pending(K.EXOSCOPE) and scope.free_g1.is_empty())
	scope.tick()
	assert(scope.built(K.EXOSCOPE) and scope.free_g1==[1] and scope.data==1)
	assert(not scope.improve(K.EXOSCOPE))
	scope.remove(K.EXOSCOPE)
	assert(scope.data==1 and not scope.built(K.EXOSCOPE))
	print("Exoscopio gratuito en un paso, G1 libre y desmontaje OK")
	var crew := Colony.new()
	crew.collectors = 6
	crew.data = 100
	for i in 3: crew.act(A.G1)
	assert(crew.improve(K.WORKSHOP) and crew.assist(K.WORKSHOP))
	assert(not crew.assist(K.WORKSHOP) and crew.rate()==4)
	crew.remove(K.WORKSHOP)
	assert(crew.data==100 and crew.free_g1==[1,2,3])
	assert(crew.improve(K.WORKSHOP) and crew.assist(K.WORKSHOP))
	for i in 11: crew.tick()
	assert(crew.pending(K.WORKSHOP))
	crew.tick()
	assert(crew.built(K.WORKSHOP) and crew.free_g1==[1,2,3])
	assert(crew.improve(K.ROUTER))
	for i in 8: crew.tick()
	assert(crew.assist(K.ROUTER))
	for i in 9: crew.tick()
	assert(crew.powered and crew.free_g1==[1,2] and crew.assigned_g1[K.ROUTER]==3)
	print("Dos G1, cancelación, refuerzo a mitad de obra y operario del router OK")
	var tree := Colony.new()
	tree.data = 1000
	assert(not tree.improve(K.CORE))
	tree.collectors = 4
	tree.act(A.G1)
	tree.act(A.G1)
	assert(tree.improve(K.CORE) and tree.rate()==9 and tree.data==970)
	assert(tree.improve(K.WORKSHOP) and not tree.improve(K.WORKSHOP))
	for i in 24: tree.tick()
	assert(tree.improve(K.WORKSHOP))
	assert(tree.improve(K.ROUTER) and tree.improve(K.ARCHIVE))
	tree.collect(1)
	assert(tree.jobs[K.ROUTER].left==32 and tree.jobs[K.ARCHIVE].left==36)
	for i in 21: tree.tick()
	assert(tree.jobs[K.ROUTER].left==0.5 and tree.jobs[K.ARCHIVE].left==4.5)
	tree.tick()
	assert(tree.powered and tree.pending(K.ARCHIVE))
	for i in 2: tree.tick()
	assert(tree.built(K.ARCHIVE))
	assert(tree.improve(K.ARCHIVE) and tree.improve(K.ROUTER))
	var before := tree.data
	tree.collect(1)
	assert(tree.research==2 and tree.samples==1 and tree.data==before+5)
	for kind in [K.WORKSHOP,K.ROUTER,K.ARCHIVE,K.CORE]:
		assert(tree.improve(kind) and not tree.improve(kind))
	assert(tree.build_speed(K.ARCHIVE)==1.75)
	tree.remove(K.CORE)
	assert(tree.levels[K.CORE]==3 and tree.rate()==8)
	before = tree.data
	tree.remove(K.ROUTER)
	assert(tree.data==before+102 and tree.crystal_value()==4 and tree.free_g1.size()==2)
	print("Tres niveles, costes, efectos y reembolso OK")
	check_walkers()
	check_first_deliveries()
	check_quiet_cycle()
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
	idle.collectors = 2
	var workers := Walkers.new()
	workers.rng.seed = 42
	workers.sync(2,true)
	for i in range(20):
		idle.collect(workers.advance(1,2))
		idle.tick()
	print("20 s con dos G0 ",Colony.format_bytes(idle.data))
	assert(idle.data==20+Colony.ORB_DATA*(workers.bodies[0].deliveries+workers.bodies[1].deliveries) and idle.levels==[0,0,0,1,1])
	var c := Colony.new()
	c.total_orbs = Colony.FIRST_DELIVERIES
	c.collectors = 2
	c.act(A.G1)
	assert(c.rate()==4 and not c.improve(0))
	for i in range(10): c.tick()
	assert(c.levels==[0,0,0,1,1] and c.data==40)
	assert(not c.improve(-1) and not c.improve(10))
	assert(not c.improve(K.ROUTER) and not c.improve(K.ARCHIVE))
	assert(c.improve(K.WORKSHOP) and c.available[1]==0)
	c.remove(0)
	assert(c.data==40 and c.available[1]==1)
	c.data = 200
	c.collectors = 6
	for i in 3: c.act(A.G1)
	assert(c.free_g1==[1,2,3,4])
	assert(c.improve(K.WORKSHOP))
	for i in range(24): c.tick()
	assert(c.free_g1==[1,2,3,4] and c.assigned_g1.is_empty())
	assert(c.obstacle(K.ROUTER)=="")
	assert(c.improve(K.ROUTER) and c.improve(K.ARCHIVE))
	c.remove(0)
	assert(c.built(K.WORKSHOP) and not c.can(A.G2))
	c.collect(4)
	assert(c.jobs[K.ROUTER].left==32 and c.jobs[K.ARCHIVE].left==36)
	for i in 26: c.tick()
	assert(c.powered and c.jobs[K.ARCHIVE].left==3.5)
	for i in 6: c.tick()
	assert(c.powered and c.available[1]==3 and not c.can(A.G2))
	c.act(A.BIRTH)
	c.act(A.BIRTH)
	c.act(A.G1)
	assert(c.research==0 and not c.can(A.G2))
	c.collect(4)
	c.unlock_g2()
	c.act(A.G2)
	assert(c.available==[0,4,0] and c.samples==3 and c.research==4)
	c.collect(2)
	assert(not c.can(A.G2))
	c.unlock_g2()
	assert(c.powered and c.can(A.G2))
	c.act(A.G2)
	assert(c.free_g2==[6] and c.assigned_g1[K.ROUTER]==4 and c.free_g1.is_empty())
	c.collect(3)
	for i in range(10): c.tick()
	assert(c.received_at==0)
	c.fragment = true
	for i in range(10): c.tick()
	assert(c.received_at==80)
	c.remove(K.ARCHIVE)
	assert(c.samples==0 and c.research==5 and c.g2_unlocked)
	c.remove(K.ROUTER)
	assert(c.free_g1==[4] and c.assigned_g1.is_empty())
	c.collectors = 6
	for i in 3: c.act(A.G1)
	c.act(A.G2)
	assert(c.free_g2==[6,10])
	print("Identidades independientes de G1 y G2, incluida la vuelta del router OK")
	print("Ramas, soporte, compilador, muestras y lectura OK")
	var intro = preload("res://game/intro/intro.tscn").instantiate()
	add_child(intro)
	for i in 3: intro._process(intro.SHOT_SECONDS)
	intro._process(1.)
	assert(intro.card==3 and intro.abyss.playing)
	press(intro,KEY_ENTER)
	assert(not intro.abyss.playing and intro.page==intro.Page.TITLE)
	intro.world = 0
	intro.show_page(intro.Page.SIGNAL)
	assert(not intro.colony)
	intro.demo = false
	intro.preview = true
	intro.show_page(intro.Page.SIGNAL)
	assert(not intro.colony)
	intro.preview = false
	intro.show_page(intro.Page.TITLE)
	intro.elapsed = 1.0
	press(intro,KEY_ENTER)
	assert(intro.page==intro.Page.STORY and intro.card==0 and not intro.colony)
	intro._process(intro.SHOT_SECONDS)
	assert(intro.card==1 and intro.CARDS[intro.world][1][0].contains("NÚCLEO"))
	intro._process(intro.SHOT_SECONDS)
	assert(intro.page==intro.Page.READY and intro.genezi_intro_seen)
	intro.elapsed = 1.0
	press(intro,KEY_ENTER)
	intro._process(1.35)
	var play = intro.colony
	play.set_process(false)
	assert(play.cycle_title_time==0 and play.journal.number()==0)
	play._process(1.2)
	press(play,KEY_ENTER)
	assert(play.bito.pages.is_empty() and is_equal_approx(play.cycle_title_time,1.2))
	if "--opening" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/ciclo-00.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(play.CYCLE_TITLE_DURATION-1.2)
	assert(play.journal.phase==play.Journal.Phase.MORNING and play.journal.number()==0)
	assert(play.music.playing and not play.music.dawn.playing and play.music.dawn_left==0)
	assert(play.bito.pages.size()==3 and play.bito.letters==0)
	assert(play.state.elapsed_seconds==0 and play.state.data==0)
	var reopened = preload("res://game/intro/intro.tscn").instantiate()
	add_child(reopened)
	press(reopened,KEY_ESCAPE)
	reopened.elapsed = 1.0
	press(reopened,KEY_ENTER)
	assert(reopened.page==reopened.Page.STORY and reopened.world==Discoveries.World.GENEZI)
	press(reopened,KEY_ESCAPE)
	assert(reopened.page==reopened.Page.READY and reopened.genezi_intro_seen)
	reopened.free()
	print("Introducción Genezi, ciclo 00 sin Alba y salto tras reabrir OK")
	if "--bito" in OS.get_cmdline_user_args():
		await record_dialogue(play)
		await record_frames(play,130)
		assert(play.state.total_orbs==1)
		if "--tutorial" in OS.get_cmdline_user_args():
			while play.journal.phase==play.Journal.Phase.ACTIVE and play.state.elapsed_seconds<100:
				await record_frames(play,1)
			assert(play.journal.phase==play.Journal.Phase.LESSON)
			await record_dialogue(play)
			await record_frames(play,95)
			press(play,KEY_ENTER)
			await record_frames(play,85)
			press(play,KEY_ENTER)
			await record_arrival(play)
			assert(play.state.available==[0,1,0])
		intro.queue_free()
		await get_tree().process_frame
		get_tree().quit()
		return
	play._process(1.6)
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
	for i in range(3): press(play,KEY_DOWN)
	press(play,KEY_ENTER)
	assert(play.effects.muted and not play.music.muted and play.bito.audible)
	play.effects.click()
	play.effects.born(0)
	assert(not play.effects.menu.playing and not play.effects.births[0].playing)
	play.effects.cue(play.effects.deposit)
	assert(not play.effects.deposit.playing)
	press(play,KEY_ENTER)
	assert(not play.effects.muted and play.effects.menu.playing)
	press(play,KEY_ESCAPE)
	press(play,KEY_ESCAPE)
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
	assert(play.state.elapsed_seconds==0 and play.state.available==[1,0,0])
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"dia")
	press(play,KEY_ENTER)
	press(play,KEY_SPACE)
	press(play,KEY_RIGHT)
	play.swarm.rng.seed = 42
	assert(play.actions().is_empty() and play.selected==-1)
	assert(play.guidance().contains("ESPERO"))
	assert(play.swarm.bodies.size()==1)
	assert(play.swarm.orbs.size()==1)
	for o in play.swarm.orbs:
		assert(Walkers.distance_on_ground(o.ground-Walkers.CENTER)>Walkers.RADIUS)
	for w in play.swarm.bodies: assert(w.target==null)
	assert(play.slot(A.G1)==Rect2() and play.slot(A.G2)==Rect2())
	press(play,KEY_4)
	assert(not play.planning)
	var tab := InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.pressed = true
	get_viewport().push_input(tab)
	assert(play.planning)
	get_viewport().push_input(tab)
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
	assert(play.state.elapsed_seconds==0)
	var tap := InputEventMouseButton.new()
	tap.position = play.get_global_transform_with_canvas() * (play.site_position(K.EXOSCOPE)-Vector2(0,25))
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	# Evitar que las pruebas escriban en el archivo de descubrimientos.
	var highest := Discoveries.highest
	Discoveries.highest = Discoveries.World.HUMAN
	play.passage.arrived.connect(func(): visits+=1)
	play.passage.boarded.connect(func(): human_visits+=1)
	if "--passage" in OS.get_cmdline_user_args() or "--nadir" in OS.get_cmdline_user_args():
		if "--nadir" in OS.get_cmdline_user_args():
			await record_nadir(play,tap)
		else:
			await record_passage(play,tap)
		Discoveries.highest = highest
		intro.queue_free()
		# Dejar que el mezclador libere las voces antes de cerrar la grabación.
		for i in 12: await get_tree().process_frame
		get_tree().quit()
		return
	play._unhandled_input(tap)
	assert(play.lens_flash_until>play.time and play.state.available[1]==0 and play.state.data==0)
	await check_passage(play,tap)
	tap.pressed = false
	play._unhandled_input(tap)
	print("Clic en el Exoscopio inicial sin G1 ni bytes OK")
	play._process(1.55)
	assert(play.guidance().contains("CRISTAL DE DATOS"))
	play._process(.8)
	assert(play.effects.pickup.playing and not play.effects.deposit.playing)
	assert(play.state.data==2 and play.guidance().contains("VUELVO"))
	for w in play.swarm.bodies: assert(w.task==Walkers.Task.CARRY)
	var position_before: Vector2 = play.swarm.bodies[0].floor_pos
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(5)
	assert(play.swarm.bodies[0].floor_pos==position_before and play.state.data==2)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(.45)
	assert(play.swarm.bodies[0].task==Walkers.Task.UNLOAD and play.state.data==3)
	play._process(1.25)
	assert(play.effects.deposit.playing)
	assert(play.guidance().contains("4 B"))
	assert(play.state.data==8 and play.state.cycle_orbs==1 and play.actions().is_empty())
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(5)
	assert(play.state.elapsed_seconds==4 and is_equal_approx(play.fraction,.5))
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert(play.state.data==8)
	play._process(1.5)
	assert(play.state.data==10 and play.journal.reward==0)
	press(play,KEY_1)
	press(play,KEY_2)
	assert(not play.effects.menu.playing and not play.effects.births[0].playing)
	assert(play.state.available==[1,0,0] and play.guidance().contains("1 DE 5"))
	while play.state.total_orbs<Colony.FIRST_DELIVERIES and play.state.elapsed_seconds<60:
		assert(play.actions().is_empty() and play.journal.reward==0)
		play._process(1)
	var opening: int = play.state.elapsed_seconds
	print("Quinta entrega a los ",opening," s, saldo ",play.state.data)
	assert(play.state.total_orbs==5 and play.state.data==opening+20+play.Journal.REWARD)
	assert(play.journal.phase==play.Journal.Phase.LESSON)
	press(play,KEY_1)
	press(play,KEY_2)
	assert(play.state.available==[1,0,0])
	for page in play.Journal.FIRST_FUSION.size():
		play._process(20)
		assert(play.bito.page==page and play.bito.complete)
		assert(play.state.elapsed_seconds==opening and play.state.data==opening+30)
		if page==1 and "--days" in OS.get_cmdline_user_args(): await snapshot(play,"consciencia")
		press(play,KEY_ENTER)
	assert(play.journal.phase==play.Journal.Phase.ACTIVE and play.state.cycle_orbs==5)
	assert(play.reward_until>play.time and play.suggested()==A.BIRTH)
	assert(play.slot(A.G1)!=Rect2() and play.slot(A.G2)==Rect2())
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"objetivo")
	press(play,KEY_ENTER)
	assert(play.effects.menu.playing and play.effects.births[0].playing)
	assert(play.state.available==[2,0,0] and play.suggested()==A.G1)
	assert(play.area(A.G1)==play.slot(A.G1))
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
	assert(play.slot(A.G2)==Rect2() and play.guidance().contains("RÁPIDO"))
	assert(play.actions()==[A.BIRTH] and play.state.levels==[0,0,0,1,1])
	if "--arrival" in OS.get_cmdline_user_args():
		await record_arrival(play)
		intro.queue_free()
		await get_tree().process_frame
		get_tree().quit()
		return
	play._process(.4)
	if "--days" in OS.get_cmdline_user_args(): await snapshot(play,"susto")
	assert(play.journal.phase==play.Journal.Phase.ACTIVE)
	assert(not play.effects.births[1].playing)
	play._process(1.6)
	assert(play.effects.births[1].playing)
	assert(play.journal.phase==play.Journal.Phase.ARRIVAL and play.bito.engineer)
	var birth_time: float = play.time
	for page in 5:
		assert(play.bito.engineer==(page%2==0))
		for i in 24: play._process(1.0/60)
		assert(play.bito.syllable>0 and (play.bito.pitch_scale<.85)==play.bito.engineer)
		play._process(6)
		assert(play.time==birth_time and play.bito.complete)
		if page==0 and "--days" in OS.get_cmdline_user_args(): await snapshot(play,"ingeniero")
		press(play,KEY_ENTER)
	assert(play.journal.phase==play.Journal.Phase.ACTIVE and play.state.cycle_fusions==1)
	assert(play.guidance().contains("SIGO AQUÍ"))
	press(play,KEY_TAB)
	press(play,KEY_LEFT)
	press(play,KEY_DOWN)
	assert(play.blueprint==K.EXOSCOPE)
	press(play,KEY_RIGHT)
	press(play,KEY_RIGHT)
	assert(play.planning and play.blueprint==K.ROUTER)
	press(play,KEY_ENTER)
	assert(play.planning and play.state.jobs.is_empty())
	press(play,KEY_ESCAPE)
	assert(play.visible and not play.planning)
	play._process(opening+8-play.time)
	assert(play.fusions.is_empty())
	assert(play.state.elapsed_seconds==opening+8 and play.guidance().contains("TAB"))
	assert(play.music.playing and not play.music.awakened)
	press(play,KEY_TAB)
	press(play,KEY_ENTER)
	assert(play.effects.install.playing)
	assert(play.state.jobs[K.WORKSHOP].left==24 and not play.planning)
	press(play,KEY_TAB)
	assert(play.blueprint==K.WORKSHOP)
	press(play,KEY_X)
	assert(play.removing)
	press(play,KEY_TAB)
	assert(not play.planning and not play.removing and play.state.pending(K.WORKSHOP))
	press(play,KEY_ESCAPE)
	assert(play.paused and play.crt.visible)
	press(play,KEY_UP)
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	assert(play.paused and not play.crt.visible)
	press(play,KEY_ESCAPE)
	assert(not play.paused and not play.crt.visible)
	play.effects.toggle()
	tap.pressed = true
	play._unhandled_input(tap)
	await check_passage(play,tap)
	assert(play.state.jobs[K.WORKSHOP].left==24 and not play.crt.visible)
	play.effects.toggle()
	press(play,KEY_ESCAPE)
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"pausa")
	press(play,KEY_1)
	play._process(30)
	assert(play.state.elapsed_seconds==opening+8 and play.state.jobs[K.WORKSHOP].left==24 and not play.state.available[0])
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	play._process(30)
	assert(play.state.elapsed_seconds==opening+8 and not play.visible)
	assert(intro.world==Discoveries.World.HUMAN and visits==2 and human_visits==2)
	Discoveries.highest = highest
	intro.elapsed = 1.0
	press(intro,KEY_ENTER)
	assert(play.cycle_title_time<0)
	assert(intro.colony==play and play.visible and play.state.elapsed_seconds==opening+8)
	assert(not play.crt.visible)
	press(play,KEY_ESCAPE)
	press(play,KEY_UP)
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	assert(play.paused and play.crt.visible and play.state.elapsed_seconds==opening+8)
	press(play,KEY_ESCAPE)
	play._process(3)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/obra.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(21)
	assert(play.effects.complete.playing)
	assert(play.state.built(K.WORKSHOP) and play.journal.reward==10)
	if "--cycle" in OS.get_cmdline_user_args():
		for i in 3: press(play,KEY_1)
		play._process(play.Journal.FIRST_DUSK-1-play.state.elapsed_seconds)
		await record_frames(play,34)
		assert(play.journal.phase==play.Journal.Phase.DUSK)
		await record_dialogue(play)
		await record_frames(play,30*(play.Journal.SECONDS_PER_CYCLE-play.Journal.FIRST_DUSK)+1)
		assert(play.journal.phase==play.Journal.Phase.EVENING)
		await record_frames(play,210)
		press(play,KEY_ENTER)
		assert(play.cycle_title_time==0 and play.journal.number()==1)
		await record_frames(play,73)
		assert(play.journal.phase==play.Journal.Phase.MORNING)
		await record_dialogue(play)
		await record_frames(play,91)
		assert(play.state.elapsed_seconds==123)
		print("Despedida, noche y despertar OK")
		intro.queue_free()
		await get_tree().process_frame
		get_tree().quit()
		return
	play._process(114.75-play.state.elapsed_seconds)
	assert(play.journal.phase==play.Journal.Phase.ACTIVE)
	play._process(.25)
	assert(play.state.elapsed_seconds==115 and play.journal.phase==play.Journal.Phase.DUSK)
	assert(play.bito.text.contains("PROCESADOR"))
	var at_dusk: int = play.state.data
	for page in 3:
		play._process(8)
		assert(play.state.data==at_dusk and play.state.elapsed_seconds==115)
		press(play,KEY_ENTER)
	assert(play.journal.phase==play.Journal.Phase.ACTIVE)
	play._process(4.75)
	assert(play.state.elapsed_seconds==119 and play.journal.entries.is_empty())
	play._process(.25)
	assert(play.journal.entries[0].totals.contains("CRISTALES  5"))
	assert(play.journal.entries[0].reward==10 and play.state.data==416-3*opening)
	assert(play.state.elapsed_seconds==120 and play.journal.entries[0].done)
	assert(play.journal.entries[0].totals.contains("FUSIONES  1"))
	assert(play.journal.entries[0].works.contains("COMPILADOR"))
	assert(play.journal.entries[0].note.contains("LE ENSEÑÉ MI CUADERNO AL G1"))
	assert(play.music.night.playing and play.music.night.stream.loop_mode==1)
	play.music._process(1)
	assert(play.music.theme_gain==0 and play.music.night_gain==1)
	play.music.toggle()
	play.music._process(1)
	assert(play.music.night.volume_db < -70 and play.music.dawn.volume_db < -70)
	play.music.toggle()
	play.music._process(1)
	assert(play.music.night.volume_db > -20 and play.bito.resting)
	play._process(.75)
	press(play,KEY_ESCAPE)
	play._process(4)
	assert(play.rest_time==.75)
	press(play,KEY_ESCAPE)
	if "--days" in OS.get_cmdline_user_args():
		await snapshot(play,"bitacora")
	resume_cycle(play)
	assert(play.journal.number()==1)
	assert(play.journal.morning(play.state)[0].contains("NUESTRA LUZ"))
	assert(play.music.dawn.playing and not play.music.sleeping and not play.bito.resting)
	assert(play.music.dawn.stream.get_length()==5 and play.music.dawn.stream.loop_mode==0)
	play.music._process(1)
	assert(not play.music.night.playing and play.music.theme_gain==0)
	play.music._process(4)
	assert(play.music.theme_gain==1 and play.music.playing)
	print("Aviso a los 115 s, descanso, pausa y vuelta del tema OK")
	play._process(3)
	assert(play.state.built(K.WORKSHOP))
	press(play,KEY_TAB)
	press(play,KEY_LEFT)
	assert(play.blueprint==K.WORKSHOP and play.area(A.BIRTH)==Rect2())
	if "--tree" in OS.get_cmdline_user_args() or "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/mejoras.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	press(play,KEY_RIGHT)
	press(play,KEY_ENTER)
	assert(play.state.jobs[K.ROUTER].left==32)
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
	play._process(26)
	assert(play.state.powered and play.swarm.expanded and play.suggested()!=A.G1)
	play._process(3)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/router.png")
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(107)
	assert(play.state.elapsed_seconds==240)
	resume_cycle(play)
	play._process(97.23)
	assert(play.state.fragment and not play.state.received_at)
	press(play,KEY_5)
	assert(play.state.powered and play.state.available[1]==0 and play.swarm.expanded)
	assert(play.suggested()==A.G1)
	press(play,KEY_2)
	press(play,KEY_1)
	press(play,KEY_1)
	assert(play.state.powered and play.state.available==[2,1,0])
	press(play,KEY_TAB)
	press(play,KEY_ENTER)
	assert(play.state.pending(K.ARCHIVE))
	play._process(45)
	assert(play.state.elapsed_seconds==360)
	resume_cycle(play)
	play._process(112.23)
	assert(play.state.samples==3 and play.state.research==5)
	assert(play.journal.phase==play.Journal.Phase.DISCOVERY and play.slot(A.G2)==Rect2())
	print("Investigación completa en el ciclo ",play.journal.number()," a los ",play.state.elapsed_seconds," s")
	for page in 3:
		play._process(8)
		press(play,KEY_ENTER)
	assert(play.slot(A.G2)!=Rect2())
	play._process(472.23-play.time)
	play.effects.stop()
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
	assert(play.effects.births[2].playing and not play.effects.births[1].playing)
	play._process(1)
	assert(play.journal.phase==play.Journal.Phase.WELCOME)
	var first_g2_time: float = play.time
	for page in 4:
		assert(play.bito.reader==(page in [1,3]))
		play._process(8)
		assert(play.time==first_g2_time)
		await get_tree().process_frame
		play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		press(play,KEY_ENTER)
	play._process(8.75)
	assert(play.state.elapsed_seconds==480 and play.journal.entries.size()==4)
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
	assert(not play.log_open and play.paused and play.state.elapsed_seconds==480)
	press(play,KEY_ESCAPE)
	assert(not play.paused and play.journal.phase==play.Journal.Phase.EVENING)
	resume_cycle(play)
	play._process(2.23)
	print("Cuatro ciclos, pausa, historial y recuerdo al cierre OK")
	assert(play.fusions.is_empty())
	assert(play.state.received_at==480 and play.music.awakened)
	assert(play.state.powered and play.swarm.expanded and play.state.available[1]==0)
	print("Recuerdo sin inyectar recursos a los ",play.state.received_at," s")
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
	assert(play.music.muted and play.state.elapsed_seconds==483)
	press(play,KEY_TAB)
	press(play,KEY_UP)
	assert(play.blueprint==K.ROUTER)
	press(play,KEY_X)
	assert(play.removing and play.state.powered)
	press(play,KEY_ESCAPE)
	assert(not play.removing and play.planning)
	press(play,KEY_X)
	press(play,KEY_ENTER)
	assert(not play.state.powered and play.state.received_at==480)
	assert(not play.state.powered and play.state.available[1]==1)
	print("Guía, cambio musical, silencio y desmontaje OK")
	var chosen: int = play.blueprint
	var birth_slot: Rect2 = play.slot(A.BIRTH)
	assert(play.area(A.BIRTH)==Rect2())
	for key in [KEY_1,KEY_1,KEY_2]:
		press(play,key)
		assert(play.planning and play.blueprint==chosen)
	assert(play.state.available==[0,2,1])
	press(play,KEY_TAB)
	assert(not play.planning and play.area(A.BIRTH)==birth_slot)
	print("Creación y fusión con árbol abierto y selección conservada OK")
	press(play,KEY_TAB)
	press(play,KEY_LEFT)
	press(play,KEY_LEFT)
	var rate: int = play.state.rate()
	press(play,KEY_ENTER)
	assert(play.planning and play.state.rate()==rate+2)
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	assert(play.state.pending(K.ROUTER) and not play.planning)
	var paid: int = play.state.data
	press(play,KEY_TAB)
	press(play,KEY_UP)
	press(play,KEY_ENTER)
	assert(not play.planning and play.state.available[1]==0 and play.state.data==paid)
	play._process(1)
	assert(play.state.jobs[K.ROUTER].left==29.5)
	press(play,KEY_TAB)
	press(play,KEY_UP)
	press(play,KEY_X)
	press(play,KEY_ENTER)
	assert(play.state.available[1]==2 and play.state.data==paid+rate-4+Colony.COST[K.ROUTER])
	press(play,KEY_TAB)
	print("Asignar otro G1 desde el árbol, avance doble y cancelación OK")
	if "--depth" in OS.get_cmdline_user_args():
		await check_depth(play)
	press(play,KEY_TAB)
	press(play,KEY_LEFT)
	press(play,KEY_LEFT)
	press(play,KEY_DOWN)
	assert(play.blueprint==K.EXOSCOPE)
	press(play,KEY_X)
	press(play,KEY_ENTER)
	assert(not play.state.built(K.EXOSCOPE))
	press(play,KEY_TAB)
	play._unhandled_input(tap)
	assert(play.passage.world==play.passage.World.GENEZI)
	press(play,KEY_TAB)
	press(play,KEY_LEFT)
	press(play,KEY_LEFT)
	press(play,KEY_DOWN)
	press(play,KEY_ENTER)
	assert(play.state.pending(K.EXOSCOPE) and not play.planning)
	play._process(1)
	assert(play.state.built(K.EXOSCOPE))
	print("Reinstalación del Exoscopio desde el árbol OK")
	# Simular la quinta entrega justo antes del cierre de la simulación.
	play.state = Colony.new()
	play.state.elapsed_seconds = 120
	play.state.levels[K.WORKSHOP] = 1
	play.state.levels[K.ARCHIVE] = 1
	play.state.collect(4)
	play.state.remove(K.ARCHIVE)
	play.state.collect(1)
	assert(play.state.research==4 and play.state.samples==0)
	play.state.levels[K.ARCHIVE] = 1
	play.state.collect(1)
	play.close_cycle()
	resume_cycle(play)
	play._process(1)
	assert(play.journal.phase==play.Journal.Phase.DISCOVERY and play.state.elapsed_seconds==120)
	print("Investigación conservada tras desmontaje y diálogo al amanecer OK")
	intro.speaker.stop()
	intro.queue_free()
	await get_tree().create_timer(.65).timeout
	print("OK")
	get_tree().quit()

func check_passage(play: Node, tap: InputEventMouseButton) -> void:
	var trip = play.passage
	var previous := visits
	var position_before: Vector2 = play.swarm.bodies[0].floor_pos if play.swarm.bodies else Vector2.ZERO
	var before := [play.time,play.fraction,play.state.data,play.state.elapsed_seconds,play.state.total_orbs]
	assert(trip.world==trip.World.OUTWARD)
	if not trip.visible: await RenderingServer.frame_post_draw
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert(trip.crossing.playing!=play.effects.muted)
	play._process(trip.SECONDS*.5)
	assert(play.music.outside>.4 and play.music.outside<.6)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(45.)
	assert(trip.progress==.5 and visits==previous)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	press(play,KEY_E)
	play._process(trip.SECONDS*.5)
	assert(trip.world==trip.World.LAB and play.music.outside==1.)
	assert(trip.room_tone.playing!=play.effects.muted)
	assert(trip.room_tone.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and not trip.abyss.playing)
	for voice in [trip.shell,trip.companion]:
		assert(voice.stream.loop_mode==AudioStreamWAV.LOOP_DISABLED and voice.stream.get_length()>2.)
		assert(not voice.playing)
	trip._move_lab(Vector2.RIGHT,.05)
	assert(trip.shell.playing!=play.effects.muted)
	if not play.effects.muted:
		var end_time: float = trip.lab.clock+trip.shell.stream.get_length()/trip.shell.pitch_scale
		assert(is_equal_approx(trip.next_call,end_time+1.))
	trip.shell.stop()
	trip._move_lab(Vector2.RIGHT,.05)
	assert(not trip.shell.playing)
	trip._move_lab(Vector2.ZERO,.5)
	trip._move_lab(Vector2.LEFT,.1)
	assert(not trip.shell.playing)
	trip._move_lab(Vector2.ZERO,2.)
	trip._move_lab(Vector2.RIGHT,.05)
	assert(not trip.shell.playing)
	trip._move_lab(Vector2.ZERO,10.5-fmod(trip.lab.clock,7.))
	assert(not trip.lab.deck.alert)
	trip._move_lab(Vector2.ZERO,4.)
	assert(trip.lab.deck.alert and trip.companion.playing!=play.effects.muted)
	trip.companion.stop()
	trip._move_lab(Vector2.ZERO,.1)
	assert(not trip.companion.playing)
	assert(visits==previous+1 and play.music.ORBIT.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	assert(play.music.playing and play.music.ORBIT.get_length()==play.music.QUIET.get_length())
	check_nadir(play,tap)
	for i in 10: trip.lab.walk(Vector2.DOWN,.1)
	assert(not trip.lab.near_console())
	press(play,KEY_E)
	press(play,KEY_TAB)
	press(play,KEY_1)
	press(play,KEY_ESCAPE)
	play._unhandled_input(tap)
	play._process(180.)
	assert(trip.world==trip.World.LAB and not play.paused and not play.planning)
	for i in 20: trip.lab.walk(Vector2.UP,.1)
	assert(trip.lab.near_console())
	play._unhandled_input(tap)
	assert(trip.world==trip.World.LAB)
	var lab_time: float = trip.lab.clock
	press(play,KEY_E)
	assert(trip.world==trip.World.INWARD and trip.crossing.playing!=play.effects.muted)
	play._process(trip.SECONDS)
	assert(trip.world==trip.World.GENEZI and not trip.visible and play.music.outside==0.)
	assert(not trip.room_tone.playing and not trip.abyss.playing)
	assert(before==[play.time,play.fraction,play.state.data,play.state.elapsed_seconds,play.state.total_orbs])
	if play.swarm.bodies: assert(play.swarm.bodies[0].floor_pos==position_before)
	assert(trip.lab.clock==lab_time)
	print("Ida y vuelta, controles, foco y reloj suspendido en ",play.time," s OK")

func check_nadir(play: Node,tap: InputEventMouseButton) -> void:
	var trip=play.passage
	var before:=human_visits
	for i in 13: trip._move_lab(Vector2.RIGHT,.1)
	assert(trip.shell.playing!=play.effects.muted)
	assert(trip.lab.near_nadir() and not trip.lab.near_console())
	var lab_at: Vector3=trip.lab.player.position
	var lab_time: float=trip.lab.clock
	press(play,KEY_E)
	assert(trip.world==trip.World.TO_SHIP and trip.crossing.playing!=play.effects.muted)
	check_screen_zoom(trip.ship,false)
	play._process(trip.ABYSS_SECONDS*.375)
	if not play.effects.muted:
		assert(trip.shell.playing and trip.shell.volume_db < -10.)
	play._process(trip.ABYSS_SECONDS*.125)
	assert(not trip.shell.playing and not trip.companion.playing)
	assert(not trip.room_tone.playing and not trip.abyss.playing)
	assert(is_equal_approx(play.music.human,.5) and play.music.void_depth>.95)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(120.)
	assert(trip.progress==.5 and human_visits==before)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	press(play,KEY_E)
	play._process(trip.ABYSS_SECONDS*.5)
	assert(trip.world==trip.World.SHIP and human_visits==before+1)
	assert(play.music.human==1. and play.music.outside==1. and play.music.playing)
	assert(play.music.VIGIL.loop_mode==AudioStreamWAV.LOOP_FORWARD and play.music.VIGIL.get_length()==40.)
	assert(trip.abyss.playing!=play.effects.muted and not trip.room_tone.playing)
	assert(trip.abyss.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	check_elian(play)
	for i in 30: trip.ship.walk(Vector2.DOWN,.1)
	press(play,KEY_E)
	play._unhandled_input(tap)
	play._process(180.)
	assert(not trip.ship.near_console() and trip.world==trip.World.SHIP)
	for i in 30: trip.ship.walk(Vector2.UP,.1)
	assert(trip.ship.near_console())
	var ship_time: float=trip.ship.clock
	if play.effects.muted:
		var button := InputEventJoypadButton.new()
		button.button_index = JOY_BUTTON_A
		button.pressed = true
		play._unhandled_input(button)
	else:
		press(play,KEY_E)
	assert(not trip.ship.elian.air.playing and trip.ship.elian.history.is_empty())
	assert(trip.world==trip.World.TO_LAB and trip.crossing.playing!=play.effects.muted)
	var player_position: Vector3=trip.ship.position_on_deck
	for x in [-1.28,1.28]:
		for z in [1.47,2.62]:
			trip.ship.position_on_deck=Vector3(x,1.68,z)
			check_screen_zoom(trip.ship,true)
	trip.ship.position_on_deck=player_position
	check_screen_zoom(trip.ship,true)
	play._process(trip.ABYSS_SECONDS)
	assert(trip.world==trip.World.LAB and play.music.outside==1. and play.music.human==0.)
	assert(trip.ship.clock==ship_time and not trip.ship.visible)
	assert(lab_at==trip.lab.player.position and lab_time==trip.lab.clock)
	for i in 14: trip.lab.walk(Vector2.LEFT,.1)
	print("Nadir, vacío, tripulación, regreso al laboratorio y relojes suspendidos OK")

func physical_key(code: Key, down: bool) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func check_elian(play: Node) -> void:
	var ship = play.passage.ship
	var actor = ship.elian
	var pos: Vector3 = ship.position_on_deck
	assert(actor.visible and actor.air.playing!=play.effects.muted)
	assert(actor.air.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	assert(ship.camera.position.z>pos.z and ship.camera.position.x>pos.x)
	assert(ship.stick(Vector2(.08,.04))==Vector2.ZERO)
	assert(is_equal_approx(ship.stick(Vector2(.585,0)).length(),.5))
	assert(ship.stick(Vector2.ONE).is_equal_approx(Vector2.ONE.normalized()))
	var low := INF
	var high := -INF
	for i in 242:
		play._process(1./60.)
		low = minf(low,actor.chest.position.y)
		high = maxf(high,actor.chest.position.y)
	assert(high-low>.019 and ship.position_on_deck==pos)
	var facing: float = play.passage.abyss.volume_db
	physical_key(KEY_RIGHT,true)
	for i in 39: play._process(1./60.)
	physical_key(KEY_RIGHT,false)
	for i in 24: play._process(1./60.)
	assert(ship.position_on_deck==pos and absf(ship.yaw+PI*.5)<.04)
	assert(play.effects.muted or play.passage.abyss.volume_db<facing-9.)
	physical_key(KEY_W,true)
	physical_key(KEY_UP,true)
	for i in 21: play._process(1./60.)
	assert(ship.position_on_deck.x>pos.x+.5 and absf(ship.position_on_deck.z-pos.z)<.05)
	assert(ship.pitch>.4 and actor.pace>.8 and actor.ribbons.get_surface_count()==2)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var before := [ship.clock,ship.position_on_deck,actor.phase,actor.breath,ship.camera.transform]
	play._process(120.)
	assert(before==[ship.clock,ship.position_on_deck,actor.phase,actor.breath,ship.camera.transform])
	assert(play.effects.muted or play.passage.abyss.stream_paused)
	assert(play.effects.muted or actor.air.stream_paused)
	physical_key(KEY_W,false)
	physical_key(KEY_UP,false)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	for i in 60: play._process(1./60.)
	assert(actor.ribbons.get_surface_count()==0 and actor.pace<.001)
	assert(not actor.air.stream_paused)
	# Inyectar los cuatro ejes de un dispositivo virtual y soltarlos al acabar.
	var device: Array[int] = [12]
	var previous: Vector3 = ship.position_on_deck
	var angle: float = ship.yaw
	for pressed in [true,false]:
		for i in 4:
			var axis := InputEventJoypadMotion.new()
			axis.device = device[0]
			axis.axis = i as JoyAxis
			axis.axis_value = [.38,-.49,.75,.6][i] if pressed else 0.
			Input.parse_input_event(axis)
		Input.flush_buffered_events()
		for i in 20: ship.control(Vector2.ZERO,1./60.,device)
		if pressed:
			assert(ship.pad and ship.yaw<angle-.3 and ship.pitch<.47)
			assert(ship.position_on_deck.distance_to(previous)>.25)
			assert(ship.velocity.length()<ship.SPEED*.65)
		else: assert(ship.velocity.is_zero_approx())
	# En el extremo de la cubierta la órbita y el cabeceo quedan dentro de la nave.
	ship.position_on_deck=Vector3(2.94,1.68,1.47)
	for i in 180:
		ship.walk(Vector2.ZERO,1./60.,Vector2(-1.,.55))
		assert(ship.camera.position.z>=.879 and ship.camera.position.x<4.3)
		var head: Vector3 = ship.camera.transform.affine_inverse()*actor.head.global_position
		assert(head.z<-.35 and head.x<-.09)
		assert(ship.camera.basis.is_equal_approx(ship.tracer.get_shader_parameter("basis")))
	assert(is_equal_approx(ship.pitch,-.86))
	ship.open(Vector2.ZERO,true,play.effects.muted)
	ship.frame(.8,true)
	assert(ship.camera.basis.z.z>.98)
	ship.position_on_deck=pos
	ship.open(Vector2.ZERO,false,play.effects.muted)
	ship.elian.arrive(play.effects.muted)
	print("Elian, respiración, movimiento relativo, giro simultáneo, estelas y foco OK")

func check_screen_zoom(ship: Node, back: bool) -> void:
	# Proyectar las cuatro esquinas desde la cámara que recibe el trazador.
	# El cristal llena la imagen durante el pulso y permanece a la vista en el viaje.
	var last_width := 3.
	for step in 181:
		var e := step/180.
		ship.frame(e,back)
		var eye: Vector3=ship.tracer.get_shader_parameter("camera")
		var basis: Basis=ship.tracer.get_shader_parameter("basis")
		var aperture: float=ship.tracer.get_shader_parameter("aperture")
		var width := 0.
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
			var offset := Vector3(.8*corner.x,ship.Cabin.HALF_HEIGHT*corner.y,0)
			var point: Vector3=basis.inverse()*(ship.Cabin.SCREEN+offset-eye)
			assert(point.z<0.)
			var projected := Vector2(point.x*9./16.,point.y)/(-point.z*aperture)
			if e<=ship.ZOOM_START: assert(projected.is_equal_approx(corner))
			assert(abs(projected.x)<1.001 and abs(projected.y)<1.001)
			width+=corner.x*projected.x*.5
		if e>ship.ZOOM_START: assert(width<last_width)
		last_width=width
	ship.frame(1. if back else 0.,back)

func hold_key(play: Node, code: Key, frames: int) -> void:
	physical_key(code,true)
	await record_frames(play,frames)
	physical_key(code,false)
	await record_frames(play,6)

func record_nadir(play: Node,tap: InputEventMouseButton) -> void:
	await record_frames(play,50)
	var before: float=play.time
	play._unhandled_input(tap)
	await RenderingServer.frame_post_draw
	await record_frames(play,173)
	await hold_key(play,KEY_D,24)
	await record_frames(play,27)
	assert(play.passage.lab.near_nadir())
	press(play,KEY_E)
	await record_frames(play,246)
	assert(play.passage.world==play.passage.World.SHIP)
	if "--elian" in OS.get_cmdline_user_args():
		await record_frames(play,66)
		await hold_key(play,KEY_D,27)
		await record_frames(play,18)
		await hold_key(play,KEY_A,27)
		await record_frames(play,28)
		await hold_key(play,KEY_RIGHT,24)
		await record_frames(play,71)
		await hold_key(play,KEY_RIGHT,53)
		await record_frames(play,16)
		physical_key(KEY_W,true)
		await hold_key(play,KEY_DOWN,5)
		await hold_key(play,KEY_UP,5)
		await record_frames(play,24)
		physical_key(KEY_W,false)
	else:
		await hold_key(play,KEY_A,22)
		await hold_key(play,KEY_D,29)
		await hold_key(play,KEY_W,43)
	await record_frames(play,27)
	assert(play.passage.ship.near_console())
	press(play,KEY_E)
	await record_frames(play,202)
	assert(play.passage.world==play.passage.World.LAB)
	await hold_key(play,KEY_A,34)
	await hold_key(play,KEY_W,12)
	press(play,KEY_E)
	assert(play.time==before and play.passage.world==play.passage.World.INWARD)
	await record_frames(play,211)
	assert(play.time>before+1.9)
	print("Tres escalas y regreso OK")

func record_passage(play: Node, tap: InputEventMouseButton) -> void:
	await record_frames(play,60)
	var before: float = play.time
	play._unhandled_input(tap)
	await RenderingServer.frame_post_draw
	await record_frames(play,185)
	assert(play.passage.world==play.passage.World.LAB)
	if "--refuge" in OS.get_cmdline_user_args():
		assert(play.passage.lab.deck.alert)
		await snapshot(play,"refugio")
		await hold_key(play,KEY_D,26)
		assert(play.passage.lab.near_nadir())
		await snapshot(play,"refugio-nadir")
		await hold_key(play,KEY_S,25)
		assert(not play.passage.lab.deck.alert)
		await snapshot(play,"refugio-atras")
		await hold_key(play,KEY_A,26)
		await hold_key(play,KEY_W,25)
	for pair in [[KEY_A,20],[KEY_S,15],[KEY_D,10],[KEY_W,29]]:
		await hold_key(play,pair[0],pair[1])
	assert(play.passage.lab.near_console())
	await record_frames(play,32)
	press(play,KEY_E)
	await record_frames(play,144)
	assert(play.time==before)
	await record_frames(play,78)
	assert(play.time>before+2.)
	print("Viaje grabado OK")

func record_arrival(play: Node) -> void:
	await record_frames(play,56)
	assert(play.journal.phase==play.Journal.Phase.ARRIVAL)
	await record_dialogue(play)
	assert(play.journal.phase==play.Journal.Phase.ACTIVE)
	await record_frames(play,60)
	print("Diálogo del ingeniero y regreso a la colonia OK")

func record_frames(play: Node, count: int) -> void:
	for frame in count:
		play.focused = true
		play._process(1.0/30)
		await get_tree().process_frame

func record_dialogue(play: Node) -> void:
	for page in play.bito.pages.size():
		while not play.bito.complete: await record_frames(play,1)
		await record_frames(play,36)
		press(play,KEY_ENTER)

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
	# El que nació a la derecha está ahora más cerca del cristal izquierdo.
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
	# Posición automática, con el G0 detrás y delante del mismo compilador.
	play.planning = false
	play.state = Colony.new()
	play.state.total_orbs = Colony.FIRST_DELIVERIES
	play.state.levels[K.WORKSHOP] = 1
	play.swarm = Walkers.new()
	play.swarm.sync(1)
	var w: Walkers.Walker = play.swarm.bodies[0]
	w.height = 0
	var base: Vector2 = play.site_position(K.WORKSHOP)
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

func resume_cycle(play: Node) -> void:
	var elapsed_seconds: int = play.state.elapsed_seconds
	var balance: int = play.state.data
	press(play,KEY_1)
	play._process(50)
	assert(play.state.elapsed_seconds==elapsed_seconds and play.state.data==balance)
	press(play,KEY_ENTER)
	assert(play.cycle_title_time==0)
	var next: int = play.journal.number()
	play._process(1.2)
	press(play,KEY_ENTER)
	press(play,KEY_ESCAPE)
	play._process(4)
	assert(play.paused and is_equal_approx(play.cycle_title_time,1.2))
	press(play,KEY_ESCAPE)
	assert(play.music.sleeping and play.journal.phase==play.Journal.Phase.EVENING)
	play._process(play.CYCLE_TITLE_DURATION-1.2)
	assert(play.journal.phase==play.Journal.Phase.MORNING and play.journal.number()==next)
	assert(play.state.elapsed_seconds==elapsed_seconds and play.state.data==balance)
	assert(play.bito.letters==0 and not play.music.sleeping)
	assert(next>0 and play.music.dawn.playing and play.music.dawn_left==5)
	while play.journal.phase==play.Journal.Phase.MORNING:
		play._process(50)
		assert(play.state.elapsed_seconds==elapsed_seconds and play.state.data==balance)
		press(play,KEY_ENTER)

func snapshot(play: Node, filename: String) -> void:
	if play.journal.phase!=play.Journal.Phase.ACTIVE and not play.paused:
		play._process(6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/"+filename+".png")
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)

func check_quiet_cycle() -> void:
	var journal := preload("res://game/colony/journal.gd").new()
	var c := Colony.new()
	var solo := Walkers.new()
	solo.rng.seed = 42
	solo.sync(1,true)
	assert(journal.dialogue(c)[1][0].contains("CRISTAL ÁMBAR"))
	journal.confirm(c)
	for i in range(journal.SECONDS_PER_CYCLE):
		c.collect(solo.advance(1,1))
		c.tick()
		journal.check_goal(c)
		if journal.phase==journal.Phase.LESSON: journal.confirm(c)
	journal.close_cycle(c)
	assert(journal.entries[0].note.contains("PRIMER CRISTAL") and journal.reward==10)
	journal.confirm(c)
	assert(journal.morning(c)[1].contains("VIOLETA") and journal.hint(c).contains("CREE OTRO"))
	print("Primer ciclo sin intervenir, cristales ",c.total_orbs," y nota del primer cristal OK")

func check_first_deliveries() -> void:
	var journal := preload("res://game/colony/journal.gd").new()
	var c := Colony.new()
	journal.confirm(c)
	c.collect(4)
	journal.close_cycle(c)
	assert(not journal.entries[0].done and not c.can(A.BIRTH))
	journal.confirm(c)
	assert(journal.goal==journal.Goal.FIRST_ORBS)
	journal.confirm(c)
	c.collect(1)
	assert(journal.check_goal(c) and c.can(A.BIRTH))
	journal.close_cycle(c)
	journal.confirm(c)
	assert(journal.goal==journal.Goal.WORKSHOP and journal.hint(c).contains("CREE OTRO"))
	assert(journal.dialogue(c)==journal.FIRST_FUSION)
	journal.confirm(c)
	assert(c.can(A.BIRTH) and c.cycle_orbs==0)
	c.act(A.BIRTH)
	c.act(A.BIRTH)
	c.act(A.G1)
	assert(c.available==[1,1,0])
	print("Entregas acumuladas, nacimiento y fusión con un recolector libre OK")

func check_overnight() -> void:
	var journal := preload("res://game/colony/journal.gd").new()
	var c := Colony.new()
	c.total_orbs = Colony.FIRST_DELIVERIES
	c.collectors = 2
	journal.goal = journal.choose(c)
	journal.confirm(c)
	c.act(A.G1)
	for i in range(journal.SECONDS_PER_CYCLE-1): c.tick()
	assert(c.improve(K.WORKSHOP))
	c.tick()
	journal.close_cycle(c)
	assert(journal.entries[0].reward==0)
	assert(not journal.entries[0].done and c.jobs[0].left==23)
	journal.confirm(c)
	assert(journal.hint(c).contains("EN PROCESO"))
	journal.confirm(c)
	for i in range(journal.SECONDS_PER_CYCLE): c.tick()
	journal.close_cycle(c)
	assert(journal.entries[1].done and c.cycle_fusions==0 and c.built(K.WORKSHOP))
	assert(not journal.entries[0].done and journal.entries[0].works.contains("NINGUNO"))
	journal.confirm(c)
	journal.confirm(c)
	c.collect(2)
	assert(journal.remark(c).is_empty())
	c.received_at = c.elapsed_seconds
	journal.close_cycle(c)
	for cycle_number in range(2):
		journal.confirm(c)
		journal.confirm(c)
		c.collect(3)
		var before := c.data
		assert(journal.check_goal(c))
		assert(not journal.check_goal(c))
		journal.close_cycle(c)
		assert(c.data==before+10 and journal.entries.back().reward==10)
	print("Recompensa única por ciclo OK")
	print("Compilador pendiente al cierre y terminado al ciclo siguiente OK")
