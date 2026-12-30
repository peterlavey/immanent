extends Node

func _ready() -> void:
	if not OS.is_debug_build(): return
	var intro = load("res://game/intro/intro.tscn").instantiate()
	add_child(intro)
	intro.set_process(false)
	intro.speaker.stop()
	intro.score.stop()
	intro.preview = true
	var reel := Image.create(1280,1080,false,Image.FORMAT_RGB8)
	for i in range(10):
		intro.world = mini(i,2)
		intro.page = 0 if i<3 else (2 if i==3 else 1)
		intro.card = maxi(0,i-4)
		intro.elapsed = 0.8 if i<4 else 3.9
		intro.time = 2.3
		intro.queue_redraw()
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		if i>=4:
			frame.resize(640,360,Image.INTERPOLATE_LANCZOS)
			frame.convert(Image.FORMAT_RGB8)
			reel.blit_rect(frame,Rect2i(0,0,640,360),Vector2i((i-4)%2*640,(i-4)/2*360))
			continue
		frame.save_png("res://docs/"+["genezi","godhead","humanos","elian"][i]+".png")
	reel.save_png("res://docs/secuencia.png")
	if "--motion" in OS.get_cmdline_user_args():
		var out := OS.get_environment("TMPDIR").path_join("inmanent-motion")
		DirAccess.make_dir_recursive_absolute(out)
		intro.world = 2
		for i in range(312):
			intro.page = 1
			intro.card = i/52
			intro.elapsed = (i%52)/8.0
			intro.time = i/8.0
			intro.queue_redraw()
			await RenderingServer.frame_post_draw
			var shot := get_viewport().get_texture().get_image()
			shot.resize(640,360,Image.INTERPOLATE_BILINEAR)
			shot.save_png(out.path_join("%03d.png" % i))
		print(out)
	intro.queue_free()
	await get_tree().process_frame
	get_tree().quit()
