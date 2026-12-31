extends Node3D

const BODY = preload("res://game/human/elian.glb")
const TRAIL_TIME := .24
const BREATH_PERIOD := 4.
const REST_DB := -22.
const STRIDE := 1.54
var model := BODY.instantiate() as Node3D
var chest: Node3D
var head: Node3D
var limbs: Array[Node3D] = []
var finish := ShaderMaterial.new()
var ribbons := ImmediateMesh.new()
var history: Array[Transform3D] = []
var ages: Array[float] = []
var air := AudioStreamPlayer.new()
var breath := 0.
var lungs := 0.
var effort := 0.
var pace := 0.
var phase := 0.
var lean := 0.
var glance := 0.
var blink := 0.

func setup() -> void:
	add_child(model)
	finish.shader = preload("res://game/human/elian.gdshader")
	var artwork := (model.get_node("Head") as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D
	finish.set_shader_parameter("palette",artwork.albedo_texture)
	for mesh: MeshInstance3D in model.get_children():
		mesh.material_override = finish
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chest = model.get_node("Chest")
	head = model.get_node("Head")
	head.reparent(chest,false)
	for side in ["L","R"]:
		var arm := model.get_node("Arm"+side)
		var forearm := model.get_node("Forearm"+side)
		var thigh := model.get_node("Thigh"+side)
		var boot := model.get_node("Boot"+side)
		arm.reparent(chest,false)
		forearm.reparent(arm,false)
		boot.reparent(thigh,false)
		limbs.append_array([arm,forearm,thigh,boot])
	var light := MeshInstance3D.new()
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://game/human/afterglow.gdshader")
	light.mesh = ribbons
	light.material_override = glow
	light.top_level = true
	add_child(light)
	air.stream = preload("res://game/human/aliento.wav")
	air.volume_db = REST_DB
	add_child(air)
	pose(0.)

func face_console(clock: float) -> void:
	rotation.y = 0.
	pace = 0.
	glance = 0.
	lean = 0.
	pose(clock)

func arrive(muted: bool) -> void:
	if not muted:
		air.play(breath)

func leave() -> void:
	air.stop()
	history.clear()
	ages.clear()
	ribbons.clear_surfaces()

func advance(step: Vector3, speed: float, yaw: float, pitch: float, dt: float, clock: float) -> void:
	var walking := step.length()>.00001
	var turn := atan2(-step.x,-step.z) if walking else rotation.y
	var target := angle_difference(rotation.y,turn)
	rotation.y += clampf(target*(1.-exp(-14.*dt)),-8.*dt,8.*dt)
	var look := target if walking else angle_difference(rotation.y,yaw)
	# Al mirar alrededor el cuerpo permanece en el sitio. La cabeza vuelve a
	# descansar cuando la cámara pasa por delante, sin saltar al envolver el ángulo.
	var gaze := clampf(look,-.64,.64)*(1.-smoothstep(1.2,2.66,absf(look)))
	glance = lerpf(glance,gaze,1.-exp(-9.*dt))
	lean = lerpf(lean,clampf(target,-1.,1.),1.-exp(-7.*dt))
	pace = lerpf(pace,clampf(speed,0.,1.),1.-exp(-11.*dt))
	phase = fposmod(phase+TAU*step.length()/STRIDE,TAU)
	effort = lerpf(effort,pace,1.-exp(-dt*(.72 if pace>effort else .29)))
	air.pitch_scale = 1.+.19*effort
	air.volume_db = REST_DB+effort*4.
	breath = fposmod(breath+dt*air.pitch_scale,air.stream.get_length())
	# Corregir gradualmente la diferencia entre el reloj de la mezcla y los
	# fotogramas en sesiones largas. Sin sonido la misma cadencia sigue visible.
	if air.playing:
		var duration := air.stream.get_length()
		var offset := wrapf(air.get_playback_position()-breath,-duration*.5,duration*.5)
		breath = fposmod(breath+clampf(offset,-dt*.06,dt*.06),duration)
	var t := fmod(breath,BREATH_PERIOD)
	lungs = (smoothstep(0.,1.5,t)-smoothstep(1.64,3.54,t))*(1.+.26*effort)
	blink = 1.-smoothstep(.02,.095,absf(fposmod(clock+1.23,5.13)-3.))
	pose(clock,pitch)

func pose(clock: float, pitch := 0.) -> void:
	var swing := sin(phase)*pace
	var rise := cos(phase*2.)*pace
	var sway := sin(clock*1.05)*.006
	var lift := .022*lungs
	chest.position = Vector3(.016*swing+sway,1.08+lift+.014*rise,0)
	chest.rotation = Vector3(-.072*pace+.022*lungs,.086*swing+.24*glance,-.033*swing+.05*lean+sway)
	chest.scale = Vector3(1.+.014*lungs,1.,1.+.034*lungs)
	head.position = Vector3(-.008*swing,.602-.008*lungs-.006*rise,-.024)
	head.rotation = Vector3(.052*pace-.039*lungs+.012*sin(clock*1.24)+pitch*.33,
		glance-.074*swing+.035*sin(clock*.89),-.029*lean+.017*swing)
	for i in 2:
		var s := i*2.-1.
		var arm := limbs[4*i]
		var forearm := limbs[4*i+1]
		var thigh := limbs[4*i+2]
		var boot := limbs[4*i+3]
		arm.position = Vector3(s*.200,.35+lift*.18,0)
		arm.rotation = Vector3(-.035-s*.37*swing,-s*.03,s*(.013+.08*pace+.027*lungs))
		forearm.position = Vector3(s*.024,-.314,0)
		forearm.rotation.x = .085+.29*pace+s*.15*cos(phase-.47)*pace
		thigh.position = Vector3(s*.085,.875+.012*rise,0)
		thigh.rotation.x = .01+s*.46*swing
		boot.position = Vector3(s*.015,-.445,0)
		boot.rotation.x = -.01-pace*.64*maxf(0.,s*cos(phase))
	finish.set_shader_parameter("blink",blink)
	finish.set_shader_parameter("toss",Vector2(lean*.005-.002*swing,.0025*rise))
	finish.set_shader_parameter("alarm",.66+.32*sin(clock*1.75)+.02*sin(clock*17.))

# Guardar el recorrido en espacio de la nave. El tiempo, y no la cantidad de
# fotogramas, determina la longitud de las dos estelas.
func trace_eyes(dt: float, camera: Camera3D) -> void:
	for i in ages.size(): ages[i]+=dt
	while not ages.is_empty() and ages.back()>TRAIL_TIME:
		ages.pop_back()
		history.pop_back()
	ages.push_front(0.)
	history.push_front(head.global_transform)
	ribbons.clear_surfaces()
	if history.size()<2: return
	var up := camera.basis.y
	for s in [-1.,1.]:
		var eye := Vector3(s*.041,0,-.081)
		var start := history[0]*eye
		var distance := start.distance_to(history.back()*eye)
		var strength := smoothstep(.009,.066,distance)*(1.-blink)
		if strength<.01: continue
		ribbons.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for j in ages.size():
			var t := ages[j]/TRAIL_TIME
			var point := history[j]*eye
			# La luz se abre hacia la sien al correr. El propio cráneo oculta la raíz.
			point += history[j].basis.x*s*.081*(1.-exp(-30.*start.distance_to(point)))*pace
			for side in 2:
				ribbons.surface_set_uv(Vector2(t,side))
				ribbons.surface_set_color(Color(1,1,1,strength))
				ribbons.surface_add_vertex(point+up*(side*2.-1.)*(.024-.013*t))
		ribbons.surface_end()
