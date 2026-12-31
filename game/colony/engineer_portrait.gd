extends "res://game/colony/bito_portrait.gd"

# Dos lóbulos con lentes independientes y un calibrador plegable.
const SLATE := Color("49627c")
const SILVER := Color("91aabe")
const WHITE := Color("edf9f6")

func draw(target: CanvasItem, voice: Bito) -> void:
	canvas = target
	var t := voice.elapsed
	var surprised := voice.page==0
	var speaking := t-voice.syllable<.10
	canvas.draw_set_transform(Vector2(4,154),0,Vector2(2,2))
	plate(6,60,68,34,10,INK)
	plate(8,62,64,30,9,SLATE)
	plate(12,64,56,28,8,DEEP)
	plate(21,61,38,18,5,INK)
	plate(23,62,34,14,4,RUST)
	rect(24,66,32,4,ORANGE)
	rect(26,66,28,1,GOLD)
	for i in 3:
		rect(35,78+i*4,13,2,SLATE)
		rect(36,78+i*4,4,1,MINT)
	for x in [9,56]:
		plate(x,68,16,19,4,INK)
		plate(x+2,69,12,15,3,ORANGE)
		plate(x+3,70,10,12,3,GOLD)
		plate(x+4,72,8,9,2,SLATE)
		rect(x+6,74,4,4,DEEP)
	# El puente se ilumina al hablar.
	plate(30,41,21,23,3,INK)
	rect(34,48,12,12,SLATE)
	for i in 4:
		var h := 2+roundi(4*absf(sin(t*31+i))) if speaking else 2
		rect(35+3*i,59-h,2,h,GOLD if speaking else MINT)
	var offset := roundi(sin(t*3)*1.5)
	lens(21,38+offset,surprised,t,false)
	lens(58,37-offset,surprised,t,true)
	# Escala grabada en cobre y mordazas de acero.
	var lift := roundi(sin(t*4)) if surprised else -4
	rect(20,59+lift,6,35,INK)
	rect(21,59+lift,4,34,ORANGE)
	for i in 8: rect(21,61+lift+i*4,2,1,LEATHER)
	for y in [58+lift,69+lift]:
		rect(18,y,15,4,INK)
		rect(19,y,13,2,SILVER)
		rect(28,y,4,1,WHITE)
	plate(12,76,19,16,4,INK)
	plate(14,78,15,12,3,SLATE)
	for y in [79,83,87]:
		rect(19,y,10,3,BLUE)
		rect(19,y,9,2,SILVER)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas = null

func lens(x: int, y: int, startled: bool, t: float, right: bool) -> void:
	plate(x-20,y-21,40,43,10,INK)
	plate(x-18,y-19,36,39,9,SLATE)
	plate(x-17,y-19,34,31,8,SILVER)
	plate(x-13,y-19,26,7,3,WHITE)
	rect(x-9,y-15,18,4,SLATE)
	for i in 4: rect(x-7+i*4,y-15,2,3,DEEP)
	plate(x-16,y-11,33,28,6,DEEP)
	plate(x-14,y-10,29,25,6,ORANGE if right else TEAL)
	plate(x-12,y-8,25,21,5,INK)
	var blink := fmod(t,3.1)<.10
	var h := 1 if blink else 12 if startled else 7
	var cx := x+3
	if right:
		plate(x-9,y-6,19,17,5,BLUE)
		plate(x-7,y-4,15,13,4,DEEP)
	plate(cx-4,y+3-floori(h*.5),8,h,0 if blink else 2,GOLD if right else MINT)
	if not blink:
		rect(cx-3,y+3-floori(h*.5),5,2,WHITE)
		if startled: rect(cx-1,y+2,3,5,DEEP)
	if not startled:
		for j in 5: rect(x-7+3*j,y-5+(j if right else 4-j),4,2,SILVER)
	for j in 3: rect(x-10+j*2,y-3-j*2,2,2,SLATE)
	rect(x-6,y+17,12,1,WHITE)
