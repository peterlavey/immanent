extends "res://game/godhead/model.gd"

var pause_lamp: Node3D
var meters: Array[MeshInstance3D] = []
const NADIR := Vector3(3.75,2.85,.04)
var gimbals: Array[Node3D] = []

func build(center: Vector3, size: Vector2, monitor: Material) -> void:
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://game/godhead/orbit.gdshader")
	panel(self,Vector3(0,2.5,-7),Vector2(40,22),sky)
	var deck := ShaderMaterial.new()
	deck.shader = preload("res://game/godhead/deck.gdshader")
	panel(self,Vector3(0,0,2),Vector2(24,18),deck).rotation.x = -PI*.5
	block(self,Vector3(0,.53,-3),Vector3(22,1.07,1),INK)
	block(self,Vector3(0,1.09,-3),Vector3(22,.12,1.2),STEEL)
	block(self,Vector3(0,1.13,-2.36),Vector3(22,.06,.1),LIGHT,true)
	for side in [-1,1]:
		_window(side)
		_console(side)
	_terminal(center,size,monitor)
	_nadir()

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
	animate(0.)

func _window(side: int) -> void:
	for x in [2.04,6.74,9.61]:
		var pillar := pivot(self,Vector3(side*x,0,-2.86))
		block(pillar,Vector3(0,3.6,0),Vector3(.42,8,.6),INK)
		block(pillar,Vector3(0,3.6,.3),Vector3(.23,8,.11),STEEL)
		block(pillar,Vector3(0,3.6,.36),Vector3(.072,8,.09),BRASS)
		for i in 3:
			block(pillar,Vector3(0,3.92+i*.23,.404),Vector3(.17,.11,.024),AMBER,true)
	var post := pivot(self,Vector3(side*6.89,0,-.6))
	post.rotation.z = -.19*side
	block(post,Vector3(0,3,0),Vector3(.81,7,1.3),STEEL)
	block(post,Vector3(0,3,.71),Vector3(.52,7,.22),INK)
	block(post,Vector3(0,3,.82),Vector3(.09,6,.05),LIGHT,true)
	var arch := pivot(self,Vector3(side*6.78,5.32,-.9))
	arch.rotation.z = -side*.68
	block(arch,Vector3.ZERO,Vector3(4.3,.36,.52),INK)
	block(arch,Vector3(0,-.18,.12),Vector3(3.27,.09,.26),BRASS)
	for i in 3:
		block(self,Vector3(side*(4.5+i*.28),.28,-1.74),Vector3(.14,.55,2.52),BRASS)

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
	block(self,Vector3(0,.46,-.26),Vector3(4.44,.93,1.7),INK)
	block(self,Vector3(0,.79,-.13),Vector3(4.69,.17,1.75),BRASS)
	block(self,Vector3(0,.94,-.09),Vector3(4.85,.24,1.96),STEEL)
	block(self,Vector3(0,.956,.904),Vector3(4.53,.056,.05),LIGHT,true)
	for side in [-1,1]:
		for j in 5:
			block(self,Vector3(side*(1.05+j*.24),.44,.596),Vector3(.115,.4,.129),STEEL)
		var keys := pivot(self,Vector3(side*1.24,1.084,.48))
		keys.rotation.x = .17
		block(keys,Vector3.ZERO,Vector3(1.65,.079,.59),INK)
		for i in 9:
			block(keys,Vector3((i-4)*.158,.065,0),Vector3(.115,.048,.32),AMBER if i%4==0 else TRIM,i%4==0)
	drum(self,Vector3(0,1.07,.54),.281,.228,.12,INK)
	drum(self,Vector3(0,1.16,.54),.174,.166,.08,AMBER,12,true)

func _console(side: int) -> void:
	var desk := pivot(self,Vector3(4.58*side,0,-.37))
	desk.rotation.y = -side*.51
	block(desk,Vector3(0,.57,0),Vector3(3.12,1.12,1.07),STEEL)
	block(desk,Vector3(0,.56,.56),Vector3(2.92,.9,.16),INK)
	for i in 8:
		var x := (i-3.5)*.31
		block(desk,Vector3(x,.48,.673),Vector3(.179,.59,.074),STEEL)
		block(desk,Vector3(x,.6,.72),Vector3(.094,.048,.036),AMBER if i%3 else LIGHT,true)
	var bank := pivot(desk,Vector3(0,1.48,-.035))
	bank.rotation.x = -.46
	block(bank,Vector3.ZERO,Vector3(3.39,1.08,.39),TRIM)
	block(bank,Vector3(0,0,.19),Vector3(3.22,.97,.096),INK)
	for j in 2:
		var x := j*1.56-.78
		block(bank,Vector3(x,.094,.25),Vector3(1.44,.59,.031),Color("102d43"),true)
		for i in 12:
			var bar := block(bank,Vector3(x+(i-5.5)*.105,.094,.29),Vector3(.059,.42,.024),LIGHT if j==0 else AMBER,true)
			meters.append(bar)
		for i in 5:
			block(bank,Vector3(x+(i-2)*.285,-.338,.282),Vector3(.18,.073,.106),TRIM if i else BRASS)
	animate(0.)

func animate(clock: float) -> void:
	for i in gimbals.size():
		gimbals[i].rotation = Vector3(PI*.5+i*.64,.39*sin(clock*.84+i),clock*(i+1)*.34)
	for i in meters.size():
		var h := .52+.24*sin(i*.9+clock*3.3)+.19*cos(i*1.73-clock*2.)
		meters[i].scale.y = h
		meters[i].position.y = -.14+.21*h
