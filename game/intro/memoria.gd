extends "res://game/intro/mundos.gd"

const ATLAS = preload("res://game/intro/memoria.png")
func memory(index: int, t: float) -> void:
	var progress := smoothstep(0,6.5,t)
	if index==3:
		cosmos(false,progress*.06)
		return
	var frame := index if index<3 else 3
	var zoom := 1.0+progress*.012
	var offset := Vector2(320,142)*(1.0-zoom)
	if index==1:
		zoom=1.025
		offset=Vector2(-7*progress,-3)
	var half := ATLAS.get_size()*.5
	var source := Rect2(Vector2(frame%2,frame/2)*half+Vector2(3,3),half-Vector2(6,6))
	draw_set_transform(offset,0,Vector2.ONE*zoom)
	draw_texture_rect_region(ATLAS,Rect2(0,0,640,360),source)
	match index:
		0: regeneration(t)
		1: orbit(t)
		2: network(t)
		4: genesis(t)
	draw_set_transform(Vector2.ZERO)

func regeneration(t: float) -> void:
	for i in range(10):
		var x := 438+sin(i*35.7)*16+sin(t*.45+i)*2
		var y := 226-fposmod(i*41+t*(2+i%5*.6),230)
		draw_rect(Rect2(floor(x),floor(y),2,2),Color("b2ced9"))
	var scan := 175-92*smoothstep(.6,6.4,t)
	var light := sin(PI*smoothstep(.6,5.4,t))
	draw_rect(Rect2(491,scan-5,88,12),Color(.4,.8,1,.09*light))
	draw_rect(Rect2(491,scan,88,1),Color(.72,.9,1,.6*light))
	halo(Vector2(547,scan),30,ICE_DUST,.6*light)

func orbit(t: float) -> void:
	for i in range(3):
		var pos := Vector2(65+i*51+t*3,145-i*9+t*.3).round()
		draw_rect(Rect2(pos,Vector2(5,2)),Color("131922"))
		draw_rect(Rect2(pos,Vector2(2,1)),Color("ffce98"))
	for i in range(5):
		var x := 23.0+i*192-t*2.7
		draw_rect(Rect2(x,238,18,132),NIGHT)
		draw_rect(Rect2(x,238,18,2),Color("89775f"))
	draw_rect(Rect2(0,255,640,4),NIGHT)

func network(t: float) -> void:
	var nodes := [Vector2(542,38),Vector2(591,116),Vector2(512,166),Vector2(489,97),
		Vector2(473,220),Vector2(265,201),Vector2(254,85),Vector2(310,185),Vector2(343,119)]
	var loss := smoothstep(1,6,t)
	# The links remain faintly visible after a colony stops transmitting.
	draw_rect(Rect2(184,21,419,205),Color(0,0,0,.55*loss))
	for i in range(nodes.size()):
		var p: Vector2 = nodes[i]
		var life := 1.0-smoothstep(0,.6,t-1.05-i*.52)
		halo(p,14,ICE_DUST,life*.68)
		draw_rect(Rect2(p-Vector2.ONE*2,Vector2.ONE*4),Color(1,1,1,life))
		draw_rect(Rect2(p-Vector2.ONE*7,Vector2.ONE*14),Color(0,0,0,1.0-life))

func genesis(t: float) -> void:
	var center := Vector2(320,142)
	for i in range(3):
		var theta := t*(.105 if i%2 else -.075)+i*TAU/3
		var p := center+Vector2.from_angle(theta)*68
		draw_arc(center,68,theta-.4,theta,18,Color("deb17b"),1)
		draw_rect(Rect2(p.round(),Vector2.ONE*3),Color.WHITE)
	var pulse := pow(maxf(0,sin(t*1.35)),5)
	halo(center,52+pulse*9,ICE_DUST,.23+pulse*.2)
	draw_circle(center,4+pulse,Color.WHITE)
