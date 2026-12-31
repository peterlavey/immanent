extends "res://game/godhead/model.gd"

var torso: Node3D
var head: Node3D
var eyes: Array[Node3D] = []
var feelers: Array[Node3D] = []
var legs: Array[Node3D] = []
var stride := 0.
var step := 0.

func shell(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 5
	var item := part(parent,mesh,at,color)
	item.scale = size
	return item

func build(accent: Color) -> void:
	var suit := Color("344565")
	var bone := Color("add3d4")
	var shadow := drum(self,Vector3(0,.012,0),.52,.52,.01,Color("090e20"),14,true)
	shadow.scale.z = .64
	torso = pivot(self,Vector3(0,.83,0))
	drum(torso,Vector3.ZERO,.24,.36,.55,suit,8)
	drum(torso,Vector3(0,.18,0),.365,.405,.14,TRIM,8)
	drum(torso,Vector3(0,.26,0),.38,.33,.065,accent,10,true)
	drum(torso,Vector3(0,.31,0),.33,.29,.06,INK)
	drum(torso,Vector3(0,.413,0),.23,.274,.23,Color("68969d"),8)
	drum(torso,Vector3(0,-.22,0),.27,.29,.1,INK,8)
	head = pivot(torso,Vector3(0,.68,0))
	shell(head,Vector3(0,.045,-.035),Vector3(.96,.406,.93),bone)
	shell(head,Vector3(0,-.065,.08),Vector3(.78,.293,.87),Color("719ca5"))
	for face in [-1,1]:
		var eye := pivot(head,Vector3(.061*face,.017,.347*face))
		eyes.append(eye)
		eye.rotation.y = .13 if face==1 else PI+.13
		eye.rotation.z = .18
		shell(eye,Vector3.ZERO,Vector3(.59,.224,.37),Color("061126"))
		shell(eye,Vector3(.085,.089,.16),Vector3(.119,.043,.04),Color("ecfff9"))
		shell(eye,Vector3(.165,.049,.15),Vector3(.04,.022,.03),LIGHT)
	for side in [-1,1]:
		var leg := pivot(self,Vector3(side*.148,.605,0))
		legs.append(leg)
		drum(leg,Vector3(0,-.242,0),.111,.128,.46,suit,7)
		drum(leg,Vector3(0,-.34,0),.124,.126,.07,accent,7)
		block(leg,Vector3(0,-.506,-.045),Vector3(.239,.18,.38),INK)
		shell(torso,Vector3(side*.34,.134,0),Vector3(.37,.192,.38),bone)
		var arm := drum(torso,Vector3(side*.402,-.096,-.08),.091,.127,.44,suit,7)
		arm.rotation.x = .40
		shell(torso,Vector3(side*.428,-.278,-.19),Vector3(.226,.13,.253),BRASS)
		for i in 2:
			var root := pivot(head,Vector3(side*(.244+i*.085),-.13,.267-i*.235))
			var length := .125 if side==1 and i==0 else .2+i*.035
			# Tres articulaciones, con un pequeño desfase en la punta.
			for j in 3:
				feelers.append(root)
				root.rotation.z = side*[.43,.23,-.46][j]
				drum(root,Vector3(0,-length*.5,0),.07-j*.029,.087-j*.026,length+.024,bone.darkened(j*.16),7)
				root = pivot(root,Vector3(0,-length,0))
	block(torso,Vector3(0,-.009,.305),Vector3(.31,.408,.18),INK)
	for i in 3:
		block(torso,Vector3(0,.077-i*.079,.402),Vector3(.205,.038,.024),accent,true)

func face_camera(viewpoint: Vector3) -> void:
	# Reservar el perfil con los dos ojos para la visita final.
	var facing := head.to_local(viewpoint).normalized().z
	eyes[0].visible = facing<0.
	eyes[1].visible = facing>=0.

func animate(clock: float, distance: float, delta := 0.) -> void:
	stride += distance*5.6
	step = sin(stride) if distance>0. else move_toward(step,0.,delta*10.)
	for i in 2:
		legs[i].rotation.x = step*(.57 if i else -.57)
		legs[i].position.y = .605+absf(step)*.042
	torso.position.y = .83+.02*sin(clock*2.6)+absf(step)*.058
	torso.rotation.z = step*.056
	head.rotation.y = .09*sin(clock*1.4)
	head.rotation.x = .115+.09*sin(clock*1.8)
	for i in feelers.size():
		var bend := i%3
		feelers[i].rotation.x = -.18+.27*sin(clock*2.67+i*.68)-.19*step-.13*bend
