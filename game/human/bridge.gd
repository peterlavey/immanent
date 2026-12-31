extends TextureRect

const Cabin = preload("res://game/human/cabin.gd")
const ANGLE := 56.
const SHOULDER := Vector3(.288,0,.765)
const TURN_RATE := Vector2(2.45,1.58)
const EYE_HEIGHT := 1.68
const SPEED := 2.05
# Nadir solo deforma el laboratorio cuando el cristal llena todo el encuadre.
const ZOOM_START := .24
var position_on_deck := Vector3(-.52,EYE_HEIGHT,5.)
var clock := 0.
var film := SubViewport.new()
var tracer := ShaderMaterial.new()
var effect := ShaderMaterial.new()
var hint := Label.new()
var hint_time := 0.
var camera := Camera3D.new()
var elian := preload("res://game/human/elian.gd").new()
var yaw := 0.
var pitch := 0.
var angular_speed := Vector2.ZERO
var velocity := Vector3.ZERO
var pad := false
var muted := false

func setup(lab: Texture2D) -> void:
	size = Vector2(640,360)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	film.own_world_3d = true
	film.gui_disable_input = true
	film.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(film)
	tracer.shader = preload("res://game/human/bridge.gdshader")
	tracer.set_shader_parameter("geometry",Cabin.new().build())
	tracer.set_shader_parameter("lab",lab)
	tracer.set_shader_parameter("aperture",tan(deg_to_rad(ANGLE)*.5))
	var noise := Image.create(256,256,false,Image.FORMAT_R8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 13571
	for y in 256:
		for x in 256: noise.set_pixel(x,y,Color(rng.randf(),0,0))
	noise.generate_mipmaps()
	var noise_map := ImageTexture.create_from_image(noise)
	tracer.set_shader_parameter("dust",noise_map)
	# El trazador dibuja el decorado detrás de la malla articulada. Ambos pasan
	# por la misma óptica y el mismo postprocesado, también durante Nadir.
	var backdrop := CanvasLayer.new()
	backdrop.layer = -1
	film.add_child(backdrop)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CANVAS
	environment.background_canvas_max_layer = -1
	film.find_world_3d().environment = environment
	camera.fov = ANGLE
	camera.near = .025
	film.add_child(camera)
	film.add_child(elian)
	elian.setup()
	elian.position = position_on_deck-Vector3.UP*EYE_HEIGHT
	var surface := ColorRect.new()
	surface.material = tracer
	backdrop.add_child(surface)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture = film.get_texture()
	effect.shader = preload("res://game/human/abyss.gdshader")
	effect.set_shader_parameter("view",texture)
	effect.set_shader_parameter("lab",lab)
	effect.set_shader_parameter("zoom_start",ZOOM_START)
	material = effect
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",10)
	hint.add_theme_constant_override("outline_size",4)
	hint.add_theme_color_override("font_outline_color",Color("030709cc"))
	hint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hint.position = Vector2(0,325)
	hint.size = Vector2(640,22)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	_resize()
	get_viewport().size_changed.connect(_resize)

func _resize() -> void:
	# La altura física incluye la escala de alta densidad de la pantalla.
	var height := clampi(roundi(get_viewport().get_texture().get_size().y),1080,1152)
	film.size = Vector2i(roundi(height*16./9.),height)

func open(portal: Vector2, back := false, silent := false) -> void:
	hint_time = 0.
	muted = silent
	velocity = Vector3.ZERO
	angular_speed = Vector2.ZERO
	if back:
		elian.leave()
	else:
		yaw = 0.
		pitch = 0.
		elian.face_console(clock)
	hint.hide()
	effect.set_shader_parameter("portal",portal)
	film.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show()

func close() -> void:
	hide()
	film.render_target_update_mode = SubViewport.UPDATE_DISABLED

func near_console() -> bool:
	return position_on_deck.z<=2.62 and absf(position_on_deck.x)<=1.28

func control(direction: Vector2, delta: float, devices: Array[int] = Input.get_connected_joypads()) -> void:
	var look := Vector2(
		int(Input.is_physical_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_LEFT)),
		int(Input.is_physical_key_pressed(KEY_DOWN))-int(Input.is_physical_key_pressed(KEY_UP)))
	for device in devices:
		var move := stick(Vector2(Input.get_joy_axis(device,JOY_AXIS_LEFT_X),Input.get_joy_axis(device,JOY_AXIS_LEFT_Y)))
		var aim := stick(Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y)))
		if move!=Vector2.ZERO or aim!=Vector2.ZERO:
			if not pad: hint_time = 0.
			pad = true
			walk(direction+move,delta,look+aim*aim.length())
			return
	if pad and (direction!=Vector2.ZERO or look!=Vector2.ZERO):
		hint_time = 0.
		pad = false
	walk(direction,delta,look)

static func stick(value: Vector2) -> Vector2:
	const DEAD_ZONE := .17
	var length := value.length()
	return value.normalized()*clampf((length-DEAD_ZONE)/(1.-DEAD_ZONE),0.,1.)

func walk(direction: Vector2, delta: float, look := Vector2.ZERO) -> void:
	var dt := minf(.1,delta)
	if dt<=0.: return
	angular_speed = angular_speed.lerp(look.limit_length()*TURN_RATE,1.-exp(-17.*dt))
	yaw = wrapf(yaw-angular_speed.x*dt,-PI,PI)
	pitch = clampf(pitch-angular_speed.y*dt,-.86,.63)
	var move := direction.limit_length()
	var target := Vector3(move.x,0,move.y).rotated(Vector3.UP,yaw)*SPEED
	velocity = velocity.move_toward(target,dt*(17. if move==Vector2.ZERO else 13.))
	var previous := position_on_deck
	position_on_deck.x=clampf(previous.x+velocity.x*dt,-2.94,2.94)
	position_on_deck.z=clampf(previous.z+velocity.z*dt,1.47,5.77)
	var step := position_on_deck-previous
	velocity = step/dt
	clock+=delta
	elian.position = position_on_deck-Vector3.UP*EYE_HEIGHT
	elian.advance(step,velocity.length()/SPEED,yaw,pitch,dt,clock)
	frame(1.,false)
	elian.trace_eyes(dt,camera)
	hint_time += delta
	var close := near_console()
	hint.text = "W A S D    CAMINAR       ·       FLECHAS    CÁMARA"
	if pad: hint.text = "STICK IZQUIERDO    CAMINAR       ·       STICK DERECHO    CÁMARA"
	if close: hint.text = ("✕ / A" if pad else "E")+"     VOLVER AL LABORATORIO"
	hint.modulate = Color("ffe0c4") if close else Color("c2d6e9",1.-smoothstep(3.2,4.2,hint_time))
	hint.show()

func frame(extent: float, back: bool) -> void:
	# Si se activa la consola mirando hacia otro lado, dedicar la primera parte
	# del regreso a reencuadrarla, antes de acercarse al cristal.
	var align := .17*smoothstep(.01,1.7,absf(yaw)+absf(pitch)) if back else 0.
	var orbit := smoothstep(1.-align,1.,extent) if align>0. else 1.
	var zoom := smoothstep(ZOOM_START,1.-align,extent)
	var near_z := Cabin.HALF_HEIGHT/tan(deg_to_rad(ANGLE)*.5)
	var pivot := position_on_deck+Vector3(.005*sin(elian.phase)*elian.pace,
		-.071+.0035*elian.lungs+.004*cos(2.*elian.phase)*elian.pace,0.)
	var orbit_axes := Basis.from_euler(Vector3(pitch,yaw,0)*orbit)
	var arm := orbit_axes*SHOULDER
	# El respaldo de las butacas termina en z = 0,68. Recoger el brazo antes
	# de rozarlo al orbitar entre la tripulación y la primera fila.
	if arm.z<0.: arm *= minf(1.,(pivot.z-.88)/-arm.z)
	var end := pivot+arm
	var eye := end
	var axes := orbit_axes
	var travel := 1.
	if zoom<1.:
		var ratio := (end.z-Cabin.SCREEN.z)/near_z
		travel = (pow(ratio,zoom)-1.)/(ratio-1.)
		eye = (Cabin.SCREEN+Vector3.BACK*near_z).lerp(end,travel)
		# Pasar por el lado derecho del traje al salir de la consola.
		var approach := smoothstep(Cabin.SCREEN.z+near_z,position_on_deck.z-.18,eye.z)
		eye.x = end.x*approach
		eye += Vector3(.20,.085,0)*sin(PI*travel)
		axes = Basis.looking_at(Cabin.SCREEN-eye).slerp(orbit_axes,sqrt(travel))
		axes = axes.rotated(-axes.z,.048*sin(PI*travel))
	camera.transform = Transform3D(axes,eye)
	elian.visible = extent>ZOOM_START
	tracer.set_shader_parameter("camera",eye)
	tracer.set_shader_parameter("basis",axes)
	tracer.set_shader_parameter("seconds",clock)
	tracer.set_shader_parameter("exposure",travel)
	effect.set_shader_parameter("extent",extent)
	effect.set_shader_parameter("clock",clock)
	effect.set_shader_parameter("back",back)
