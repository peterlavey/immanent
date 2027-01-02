extends "res://game/godhead/model.gd"

var pause_lamp: Node3D
var sky := ShaderMaterial.new()
var floor_mat := ShaderMaterial.new()
var scales: Array[MeshInstance3D] = []
var alert := false
var cover: Array[Node3D] = []
const NADIR := Vector3(3.75,2.85,.04)
var gimbals: Array[Node3D] = []

func build(center: Vector3, size: Vector2, monitor: Material) -> void:
	sky.shader = preload("res://game/godhead/orbit.gdshader")
	panel(self,Vector3(0,2.5,-7),Vector2(40,22),sky)
	floor_mat.shader = preload("res://game/godhead/deck.gdshader")
	panel(self,Vector3(0,0,2),Vector2(24,18),floor_mat).rotation.x = -PI*.5
	for side in [-1,1]:
		_refuge(side)
	_terminal(center,size,monitor)
	_nadir()
	animate(0.)

# Arcos de mineral con sección poligonal, anidados como moldes de coraza.
func _rim(at: Vector3, size: Vector3, tilt: float, width: float, color: Color, lit := false) -> void:
	var hoop := TorusMesh.new()
	hoop.rings = 22
	hoop.ring_segments = 7
	hoop.inner_radius = 1.-width
	hoop.outer_radius = 1.+width
	var root := pivot(self,at)
	root.rotation.z = tilt
	var lip := part(root,hoop,Vector3.ZERO,color,lit)
	lip.rotation.x = PI*.5
	lip.scale = Vector3(size.x,size.z,size.y)

func _refuge(side: int) -> void:
	for j in 4:
		var at := Vector3(side*(7.85+j*.63),2.48+j*.38,-1.8-j*.83)
		var size := Vector3(2.22+j*.31,3.96,2.4)
		_rim(at,size,-side*.54,.23,Color("673f52") if j%2 else Color("473655"))
		_rim(at+Vector3.BACK*.36,size*.82,-side*.54,.024,Color("ffad58"),true)
	for j in 3:
		var size := Vector3(2.46-j*.27,1.19-j*.11,1.9)
		var at := Vector3(side*(4.88+j*.34),.12-j*.14,-.48+j*.27)
		_rim(at,size,side*.35,.32,Color("593853") if j%2 else Color("87544d"))
		_rim(at+Vector3.BACK*.56,size,side*.35,.032,AMBER,true)
	# Placas de nácar vistas desde la cara mate del escondite.
	if side<0:
		for j in 6:
			var hinge := pivot(self,Vector3(-5.6+j*.45,2.83+.24*j,-1.64))
			cover.append(hinge)
			var leaf := SphereMesh.new()
			leaf.radial_segments = 5
			leaf.rings = 3
			part(hinge,leaf,Vector3.ZERO,Color("694569")).scale = Vector3(.82,1.32,.14)
			part(hinge,leaf,Vector3(0,0,.06),Color("ff9253"),true).scale = Vector3(.06,1.09,.03)
	for j in 2:
		for i in 13:
			var t := i/12.
			var gem := PrismMesh.new()
			gem.size = Vector3(.25,.54,.09)
			var at := Vector3(side*(2.+6.*t),4.86-2.45*t+j*.59+.41*sin(t*4.),-4.+t)
			var shard := part(self,gem,at,Color("ffded8") if j else Color("87ece4"))
			shard.rotation.z = -side*.66
			scales.append(shard)

func _nadir() -> void:
	var device := pivot(self,NADIR)
	block(device,Vector3(0,-.76,-.28),Vector3(.29,.54,.46),STEEL)
	block(device,Vector3(0,-.83,.01),Vector3(.083,.29,.046),Color("ff563a"),true)
	var core := SphereMesh.new()
	core.radial_segments = 16
	core.rings = 8
	part(device,core,Vector3.ZERO,Color("060413"),true).scale = Vector3(.84,.42,.84)
	for i in 3:
		var ring := TorusMesh.new()
		ring.rings = 24
		ring.ring_segments = 5
		ring.inner_radius = .443+i*.072
		ring.outer_radius = ring.inner_radius+.046
		var joint := pivot(device,Vector3.ZERO)
		gimbals.append(joint)
		part(joint,ring,Vector3.ZERO,[Color("fff6e1"),Color("ff5146"),BRASS][i],i<2)
	for side in [-1,1]:
		block(device,Vector3(side*.68,0,0),Vector3(.12,.39,.34),STEEL)
		block(device,Vector3(side*.68,0,.182),Vector3(.069,.218,.03),Color("ff563a"),true)

	_rim(NADIR+Vector3.FORWARD*.29,Vector3(.88,1.08,1.),-.26,.16,Color("6e385e"))
	_rim(NADIR+Vector3.FORWARD*.23,Vector3(.84,1.04,1.),-.26,.025,Color("ff765e"),true)

func _terminal(center: Vector3, size: Vector2, monitor: Material) -> void:
	var frame := pivot(self,center)
	block(frame,Vector3(0,0,-.59),Vector3(5.14,3.11,.96),STEEL)
	block(frame,Vector3(0,0,-.172),Vector3(4.92,2.96,.23),TRIM)
	block(frame,Vector3(0,0,-.074),Vector3(4.77,2.79,.13),INK)
	panel(frame,Vector3.ZERO,size,monitor)
	for side in [-1,1]:
		block(frame,Vector3(2.56*side,0,-.33),Vector3(.31,2.72,.86),INK)
		block(frame,Vector3(2.58*side,.12,.112),Vector3(.18,2.25,.12),BRASS)
		block(frame,Vector3(2.58*side,.24,.174),Vector3(.063,1.65,.047),AMBER,true)
		for y in [-1,1]:
			var clip := block(frame,Vector3(2.447*side,1.32*y,.066),Vector3(.62,.28,.37),STEEL)
			clip.rotation.z = -side*y*.76
		for i in 7:
			block(frame,Vector3(side*(.79+i*.153),1.472,-.02),Vector3(.076,.091,.19),INK)
		for j in 3:
			block(frame,Vector3(side*(1.75+j*.149),-1.463,.0),Vector3(.096,.05,.15),LIGHT if j==2 else INK,true)
	# Las tres marcas de la portada sobre la carcasa.
	for i in 3:
		block(frame,Vector3(0,1.438+i*.068,.01),Vector3(.48,.037,.09),AMBER,true)
	pause_lamp = pivot(frame,Vector3(0,-.93,.022))
	block(pause_lamp,Vector3.ZERO,Vector3(1.54,.402,.022),Color("0e101e"),true)
	for i in 2:
		block(pause_lamp,Vector3(-.56+.125*i,0,.022),Vector3(.081,.24,.02),AMBER,true)
	var label := Label3D.new()
	label.text = "PAUSA"
	label.font_size = 56
	label.outline_size = 0
	label.pixel_size = .00545
	label.modulate = Color("ffe8af")
	label.position = Vector3(.17,0,.02)
	pause_lamp.add_child(label)
	for i in 3:
		var radius := Vector3(2.68-i*.18,.91-i*.18,2.9)
		_rim(Vector3(0,.21,-.22+i*.19),radius,0.,.34,Color("384261"))
		_rim(Vector3(0,.21,.72+i*.14),radius,0.,.025,LIGHT,true)
	for side in [-1,1]:
		_rim(Vector3(side*2.38,2.58,-.49),Vector3(.54,1.79,1.3),-side*.15,.31,Color("995943"))
		_rim(Vector3(side*2.38,2.58,-.09),Vector3(.54,1.79,1.3),-side*.15,.027,AMBER,true)

func animate(clock: float) -> void:
	for i in gimbals.size():
		gimbals[i].rotation = Vector3(PI*.5+i*.64,.39*sin(clock*.84+i),clock*(i+1)*.34)
	sky.set_shader_parameter("clock",clock)
	floor_mat.set_shader_parameter("clock",clock)
	var phase := fmod(clock,7.)
	alert = phase<2.8
	for i in cover.size():
		var t := phase-i*.08
		var shut := smoothstep(0.,.55,t)-smoothstep(2.36,3.21,t)
		cover[i].rotation = Vector3(.26,1.5-shut*1.36,-.58)
	for i in scales.size():
		var wave := exp(-5.*pow(phase-(i%13)*.14-.47,2.))
		scales[i].rotation.y = .93+.36*sin(i*.47+clock)-wave*1.53
		scales[i].scale.y = 1.+.47*wave
