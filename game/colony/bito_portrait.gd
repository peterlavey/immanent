extends RefCounted

# Retrato de 80 × 96 píxeles. Las coordenadas se mantienen enteras al animar.
const Bito = preload("res://game/colony/bito.gd")
const INK := Color("050d1d")
const DEEP := Color("10243b")
const BLUE := Color("21516a")
const TEAL := Color("16727b")
const JADE := Color("22b2a4")
const MINT := Color("67efd2")
const ICE := Color("c4ffeb")
const PAPER := Color("fff2c9")
const GOLD := Color("ffcd66")
const ORANGE := Color("f48a3c")
const RUST := Color("a3452b")
const LEATHER := Color("592b2b")
var canvas: CanvasItem

func rect(x: int, y: int, w: int, h: int, color: Color) -> void:
	canvas.draw_rect(Rect2(x,y,w,h),color)

func plate(x: int, y: int, w: int, h: int, cut: int, color: Color) -> void:
	for i in cut:
		rect(x+cut-i,y+i,w-2*(cut-i),1,color)
		rect(x+cut-i,y+h-1-i,w-2*(cut-i),1,color)
	rect(x,y+cut,w,h-2*cut,color)

func draw(target: CanvasItem, voice: Bito) -> void:
	canvas = target
	var t := voice.elapsed
	var eager := voice.gesture==Bito.Gesture.EAGER
	var curious := voice.gesture==Bito.Gesture.WONDER
	var soft := voice.gesture==Bito.Gesture.SOFT
	var jump := roundi(3*absf(sin(t*6))) if eager and not voice.complete else 0
	canvas.draw_set_transform(Vector2(4,154-2*jump),0,Vector2(2,2))
	# Hombros y cuello articulado.
	plate(6,59,61,34,10,INK)
	plate(9,60,54,30,9,TEAL)
	plate(10,62,26,24,7,JADE)
	plate(12,64,21,18,6,MINT)
	plate(14,66,17,15,5,TEAL)
	rect(18,68,4,8,DEEP)
	rect(19,69,2,4,GOLD)
	plate(21,55,38,17,5,INK)
	plate(23,56,34,14,4,RUST)
	rect(26,62,28,4,ORANGE)
	rect(31,66,18,2,GOLD)
	for j in 5: rect(15+j*2,70-j*2,6,2,ORANGE if j<3 else RUST)
	var y := roundi(sin(t*2.8))+(3 if soft else -2 if curious else 0)
	canvas.draw_set_transform(Vector2(4+(4 if curious else 0),154+2*(y-jump)),0,Vector2(2,2))
	antenna(roundi(sin(t*3)*2),eager or curious)
	helmet()
	face(voice.gesture,t-voice.syllable<.085,fmod(t,3.4)<.095)
	canvas.draw_set_transform(Vector2(4,154-2*jump),0,Vector2(2,2))
	notebook()
	pencil(t,curious or eager)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas = null

func antenna(sway: int, alert: bool) -> void:
	var x := 12+sway
	var y := 3 if alert else 4
	for i in 11:
		var dx := roundi(lerpf(x,23,i/10.0))
		rect(dx-2,y+4+i,5,3,INK)
		rect(dx-1,y+4+i,2,2,MINT)
	plate(x-6,y-2,13,13,4,INK)
	plate(x-4,y,9,9,2,ORANGE)
	rect(x-3,y+1,7,5,GOLD)
	rect(x-2,y+1,4,3,PAPER)
	if alert:
		rect(x-10,y+1,3,1,GOLD)
		rect(x+9,y+1,2,1,GOLD)

func helmet() -> void:
	plate(6,15,61,47,13,INK)
	plate(8,17,57,43,12,TEAL)
	plate(9,17,55,37,11,JADE)
	plate(13,17,49,29,10,MINT)
	plate(22,17,31,6,2,ICE)
	rect(28,17,16,2,PAPER)
	rect(15,28,4,2,ICE)
	for i in 5:
		rect(17+i*2,26-i,3,1,ICE)
		rect(47+i,18+i,2,1,TEAL)
	# Banda inferior y tornillos del casco.
	plate(18,33,48,26,8,BLUE)
	plate(23,36,41,22,7,JADE)
	rect(32,57,22,2,MINT)
	for i in 3: rect(34+i*4,55,2,2,DEEP)
	# Visor de cristal con reflejos escalonados.
	plate(21,23,45,32,8,TEAL)
	plate(22,24,45,31,8,INK)
	plate(24,26,41,27,7,BLUE)
	plate(25,27,40,25,7,DEEP)
	plate(27,30,36,20,5,INK)
	for i in 6:
		rect(27+i,33-i,4,1,BLUE)
		rect(35+i,32-i,2,1,BLUE)
	rect(34,26,15,1,ICE)
	rect(52,26,4,1,MINT)
	rect(54,50,4,1,TEAL)
	# Receptor lateral de cobre con un pequeño piloto.
	plate(4,32,19,23,5,INK)
	plate(6,34,15,19,4,BLUE)
	plate(7,35,13,15,3,JADE)
	plate(8,36,12,13,3,DEEP)
	plate(10,38,8,9,2,RUST)
	rect(11,39,6,6,ORANGE)
	rect(12,39,4,3,GOLD)
	rect(13,39,2,2,PAPER)
	rect(9,50,7,1,TEAL)

func face(mood: int, speaking: bool, blink: bool) -> void:
	var wonder := mood==Bito.Gesture.WONDER
	var soft := mood==Bito.Gesture.SOFT
	for x in [36,54]:
		if blink or soft:
			rect(x-2,40,6,2,MINT)
			if soft: rect(x-3,39,2,2,ICE)
		elif mood==Bito.Gesture.EAGER:
			rect(x-3,37,2,4,ICE)
			rect(x-2,35,5,3,PAPER)
			rect(x+2,37,2,4,ICE)
		else:
			var h := 11 if wonder else 8
			var y := 43-h
			plate(x-3,y,7,h,2,MINT)
			rect(x-2,y+1,5,h-3,PAPER)
			rect(x-1,y,3,2,Color.WHITE)
		for i in 2: rect(x-4+3*i,44,2,1,ORANGE if speaking else TEAL)
	if speaking:
		plate(43,43,6,5,1,GOLD)
		rect(44,44,4,2,RUST)
	elif wonder:
		rect(45,44,3,3,GOLD)
	elif soft:
		rect(44,45,5,1,MINT)
	else:
		rect(43,45,6,1,MINT)
		rect(42,44,1,1,MINT)
		rect(49,44,1,1,MINT)

func notebook() -> void:
	# Lomo de cuero, canto de las hojas, cinta y sello del núcleo.
	plate(22,67,39,28,3,INK)
	plate(24,67,35,25,2,RUST)
	rect(26,66,31,5,Color("c09661"))
	rect(27,65,29,4,PAPER)
	rect(28,67,26,1,Color("d9be95"))
	rect(24,70,34,23,LEATHER)
	rect(29,71,28,21,RUST)
	rect(30,72,26,19,ORANGE)
	rect(31,73,24,17,LEATHER)
	for y in [72,77,82,87]: rect(23,y,5,2,GOLD)
	plate(37,76,12,11,3,GOLD)
	plate(39,78,8,7,2,LEATHER)
	rect(42,79,2,5,GOLD)
	rect(40,81,6,1,GOLD)
	rect(50,69,4,10,MINT)
	rect(51,78,2,2,LEATHER)
	plate(13,76,16,15,4,INK)
	plate(15,77,12,12,3,JADE)
	for y in [78,82,86]:
		rect(19,y,9,3,TEAL)
		rect(20,y,7,2,ICE)

func pencil(t: float, lifted: bool) -> void:
	var y := 42 if lifted else 49+roundi(sin(t*7)*2)
	for i in 40:
		var x := 64+roundi((32-i)*(.26 if lifted else .35))
		rect(x-4,y+i,9,2,INK)
		if i<6:
			rect(x-2,y+i,5,1,ORANGE if i<4 else ICE)
		elif i<34:
			rect(x-3,y+i,6,1,ORANGE)
			rect(x-2,y+i,3,1,GOLD)
			rect(x-2,y+i,1,1,PAPER)
		elif i<38:
			rect(x-1,y+i,3,1,PAPER)
		else:
			rect(x,y+i,1,1,BLUE)
	var grip := 63 if lifted else 73
	plate(57,grip,15,16,4,INK)
	plate(59,grip+2,11,12,3,TEAL)
	for i in 3:
		rect(59,grip+2+i*4,8,3,MINT)
		rect(60,grip+2+i*4,6,1,ICE)
