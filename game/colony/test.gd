extends Node

const Colony = preload("res://game/colony/colony.gd")
const A = Colony.Action

func _ready() -> void:
	if not OS.is_debug_build():
		get_tree().quit()
		return
	for auto in [false,true]:
		var c := Colony.new()
		if auto: c.act(A.RESERVE)
		for i in range(4): c.tick()
		assert(c.data==76 and c.offline)
		if not auto: c.act(A.REPAIR)
		c.act(A.G2)
		assert(c.available==[0,3,0] and c.rate()==11)
		for i in range(6): c.tick()
		assert(c.available==[0,4,0] and c.data==142 and not c.offline)
		c.act(A.G2)
		assert(c.available==[0,0,1] and c.rate()==22)
		for i in range(10): c.tick()
		assert(c.received_at==20)
		print("Auto ",auto," C20 ",c.data," D")
	var early := Colony.new()
	early.act(A.G2)
	for i in range(4): early.tick()
	early.act(A.RESERVE)
	early.act(A.RESERVE)
	for i in range(2): early.act(A.BIRTH)
	early.act(A.G1)
	assert(early.remaining==0 and early.available==[0,1,1])
	early.act(A.REPAIR)
	for i in range(6): early.tick()
	assert(early.received_at==10 and early.data==170 and early.available==[0,1,1])
	print("C10 ",early.data," D")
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
	press(play,KEY_SPACE)
	press(play,KEY_RIGHT)
	assert(play.state.cycle==0)
	play._process(3.5)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	play._process(5)
	assert(play.state.cycle==3 and play.fraction==.5)
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	play._process(1.5)
	assert(play.state.cycle==5 and play.suggested()==A.REPAIR)
	assert(play.music.playing and not play.music.awakened)
	press(play,KEY_4)
	assert(play.state.remaining==6)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/colonia.png")
	play._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	press(play,KEY_ESCAPE)
	play._process(30)
	assert(play.state.cycle==5 and not play.visible)
	intro.demo = false
	intro.show_page(intro.Page.SIGNAL)
	assert(intro.colony==play and play.visible and play.state.cycle==5)
	for key in [KEY_1,KEY_1,KEY_2,KEY_3]:
		assert(play.suggested()==play.KEYS.find(key))
		press(play,key)
	assert(not play.music.awakened and play.state.available==[0,0,1])
	play._process(6)
	assert(play.state.remaining==0 and play.state.received_at==0)
	play._process(9)
	assert(play.state.received_at==20 and play.music.awakened)
	play.music._process(3.6)
	assert(play.music.intensity==1 and play.music.mix.get_sync_stream_volume(0)<-70)
	assert(play.music.QUIET.loop_mode==1 and play.music.GROOVE.loop_mode==1)
	assert(play.music.QUIET.get_length()==40 and play.music.GROOVE.get_length()==40)
	press(play,KEY_M)
	play._process(1)
	assert(play.music.muted and play.state.cycle==21)
	print("Guía, cambio musical y silencio OK")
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
