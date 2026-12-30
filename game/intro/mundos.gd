extends Node2D

const MARK = preload("res://game/intro/inmanent.png")
const VOID = preload("res://game/intro/reinicio.png")
const CREW = preload("res://game/intro/puente.png")
const HAND = preload("res://game/intro/tripulacion.png")
const FACETS = preload("res://game/intro/contornos.json")
const MINT = Color("a2c3ce")
const NIGHT = Color("050709")
const HUMAN_STROKES = [
	[0,0,0,16], [0,16,0,0,14,16,14,0], [0,16,0,0,9,12,18,0,18,16],
	[0,16,8,0,16,16], [0,16,0,0,14,16,14,0], [12,0,0,0,0,16,12,16],
	[0,16,0,0,14,16,14,0], [0,0,16,0]]
const OFFSETS = [0,11,36,65,92,117,140,165]
var time := 0.0

func halo(p: Vector2, radius: float, tint: Color, power: float) -> void:
	for i in range(16,0,-1):
		draw_circle(p, radius*i/16.0,Color(tint,power*(17-i)/136.0))

func dust(amount: int, speed: float, tint: Color) -> void:
	for i in range(amount):
		var z := 0.2 + (i%7)*0.22
		var x := fposmod(i*173.67 - time*speed*z,644.0)-2
		var y := fposmod(i*i*17.713 + sin(time*z+i)*4,360.0)
		draw_rect(Rect2(floor(x),floor(y),ceil(z),ceil(z)), Color(tint,(0.25+0.16*sin(i+time))*z))

func genezi(title: bool, awake: bool) -> void:
	draw_rect(Rect2(0,0,640,360),NIGHT)
	halo(Vector2(320,139),250,Color("314955"),0.62)
	dust(310,3.0,MINT)
	# Nested circuit boards move at different depths.
	for layer in range(3):
		for i in range(22):
			var side := 1 if i%2 else -1
			var x := 320 + side*(84+fposmod(i*37+time*(3+layer*5),306))
			var y := 180 + (1 if i%4<2 else -1)*(56+layer*39+i%7*8)
			var origin := Vector2(floor(x),floor(y))
			var elbow := origin+Vector2(27*side,-25)
			var end := elbow+Vector2(79*side,0)
			var color := [Color("111d24"),Color("26333a"),Color("494b48")][layer] as Color
			draw_polyline(PackedVector2Array([origin,elbow,end]),color,1+layer)
			draw_rect(Rect2(origin-Vector2.ONE*3,Vector2.ONE*7),color)
			draw_rect(Rect2(origin-Vector2.ONE,Vector2.ONE*3),MINT)
			draw_rect(Rect2(elbow.lerp(end,fposmod(time*0.38+i*0.17,1.0)),Vector2(4,2)),Color("c07c4f"))
	var center := Vector2(320,135 if title else 147)
	var pulse := pow(maxf(0,sin(time*3.2)),6)
	halo(center,108+12*pulse,MINT,0.23)
	for n in range(3):
		var radius := 50+n*19+3*pulse
		for i in range(12):
			var angle := i*PI/6+time*(0.08 if n%2 else -0.11)
			draw_arc(center,radius,angle,angle+0.38,5,Color(MINT,0.5-n*0.13),2)
	for i in range(9):
		var a := i*TAU/9+time*0.11
		var pos := center+Vector2(cos(a)*139,sin(a)*95)
		draw_set_transform(pos.floor(),a-PI/2)
		draw_rect(Rect2(-4,-4,9,8),MINT)
		draw_rect(Rect2(-2,-2,5,4),NIGHT)
		draw_line(Vector2(0,4),Vector2(0,10),MINT,2)
		for side in [-1,1]:
			draw_line(Vector2(0,8),Vector2(side*5,13),MINT,1)
	draw_set_transform(Vector2.ZERO)
	if not title:
		for i in range(7,0,-1):
			draw_circle(center,(4+pulse)*i,MINT.lerp(Color.WHITE,1.0-i/7.0) if awake else Color("335977"))
		draw_circle(center,7,Color.WHITE)
	else:
		draw_texture(MARK,Vector2(74,110))

func godhead(title: bool) -> void:
	draw_rect(Rect2(0,0,640,360),NIGHT)
	halo(Vector2(320,133),238,Color("49535a"),.61)
	dust(140,1.5,Color("c4b69f"))
	# Obsidian ribs converge on a suspended orrery.
	for side in [-1,1]:
		for i in range(5):
			var x: float = 320+side*(174+i*40+sin(time*.27)*3)
			var y := 196+i*24
			var base := Vector2(x,y)
			var top := Vector2(x,53-i*41)
			var edge := Vector2(-side*14,-5)
			var cap := Vector2(-side*24,-68)
			draw_colored_polygon(PackedVector2Array([top+cap,top,base,base+edge,top+edge]),Color("293139"))
			draw_colored_polygon(PackedVector2Array([top+cap,top+edge,base+edge,base+edge*2,top+edge*2]),Color("101419"))
			draw_line(top+edge,base+edge,Color("867359"))
			draw_line(base,Vector2(320+side*84,189),Color("303941"))
			draw_line(base+edge,Vector2(x+side*125,375),Color("3b4245"),2)
	for j in range(3):
		var angle := j*PI/3+time*.058
		for i in range(16):
			var a := i*TAU/16
			var quad := PackedVector2Array()
			for v in [Vector2(a,1),Vector2(a+.38,1),Vector2(a+.38,.94),Vector2(a,.94)]:
				quad.append(Vector2(cos(v.x)*109,sin(v.x)*49).rotated(angle)*v.y+Vector2(320,134))
			var tint := Color("af7544") if j==1 else Color("859ca6")
			draw_colored_polygon(quad,tint.darkened(.45+.38*sin(a+angle)))
	if not title: return
	var pen := 0.0
	for i in range(8):
		var letter: Array = FACETS.data[i]
		var pts := PackedVector2Array()
		for v in letter[1]:
			var x: float = (pen+v[0])*3.27-231
			pts.append(Vector2(320+x,112+v[1]*3.28+absf(x)*.035+sin(time*.5+i*.38)*1.7))
		var depth := Vector2((320-pts[0].x)*.047,12+sin(time*.5)*2)
		var face := Color("d6cbb4").lerp(Color("8197a4"),.45+.4*sin(time*.54+i*.68))
		for k in range(pts.size()):
			var a := pts[k]
			var b := pts[(k+1)%pts.size()]
			draw_colored_polygon(PackedVector2Array([a,b,b+depth,a+depth]),Color("76462e") if a.y==b.y else Color("303941"))
		var colors := PackedColorArray()
		for v in pts:
			colors.append(face.darkened(clampf((v.y-115)*.007,0,.42)))
		draw_polygon(pts,colors)
		pts.append(pts[0])
		draw_polyline(pts,Color("eadbc1"),1.15,true)
		pen+=letter[0]+4

func insignia(stage: int) -> void:
	var ink := Color("cc8050")
	var y := 199 if stage!=1 else 204
	for side in [-1,1]:
		var x: float = 320+side*19
		draw_line(Vector2(x,y),Vector2(x+side*60,y),Color("504438"),1)
		draw_rect(Rect2(x+side*61-1,y-1,3,3),ink.darkened(.3))
	for i in range(3):
		var pos := Vector2(308,y-6+i*5)
		draw_rect(Rect2(pos-Vector2.ONE,Vector2(26,5)),Color("0b0a09"))
		draw_rect(Rect2(pos,Vector2(24,3)),ink.darkened(.12*i))
		if stage==1:
			draw_line(pos+Vector2(0,3),pos+Vector2(23,3),Color("633321"),1)
		elif stage==2:
			draw_line(pos,pos+Vector2(24,0),Color("ecc295"),.6,true)
			halo(pos+Vector2(12+11*sin(time*.7-i*.35),1),6,ink,.5)

func human_logo() -> void:
	for i in range(8):
		var strokes: Array = HUMAN_STROKES[i]
		var pts := PackedVector2Array()
		for k in range(0,strokes.size(),2):
			pts.append(Vector2(OFFSETS[i]+strokes[k],strokes[k+1])*2.84+Vector2(63,126))
		metal(pts)
		if i==5: metal(PackedVector2Array([pts[1]+Vector2(0,22),pts[1]+Vector2(27,22)]))
		if i==7: metal(PackedVector2Array([pts[0]+Vector2(22.72,0),pts[0]+Vector2(22.72,45.44)]))

func metal(pts: PackedVector2Array) -> void:
	var shine := pow(maxf(0,cos(pts[0].x*.011-time*1.3)),6)
	draw_polyline(pts,Color("030404"),7.0,false)
	draw_polyline(pts,Color("677884"),5.0,false)
	draw_polyline(pts,Color("e8e0cd").lerp(Color("ffc497"),shine),2.8,false)

func cosmos(title: bool, progress: float) -> void:
	var zoom := 1.03+progress*.27
	var size := Vector2(640,360)*zoom
	var center := Vector2(320+4*sin(time*.21),139)
	draw_texture_rect(VOID,Rect2(center-size*Vector2(.5,.41),size),false)
	for i in range(110):
		var z := fposmod(i*.113-time*(.002+.0005*(i%4)),1.0)
		var a := i*2.39996+time*(1.0-z)*.018
		var p := center+Vector2(cos(a),sin(a)*.53).rotated(.14)*(103+410*z*z)*zoom
		draw_line(p,p+Vector2(-sin(a),cos(a)*.5)*(1-z)*5,Color(.67,.77,.79,sin(z*PI)*.36),.7,true)
	if title:
		draw_rect(Rect2(0,0,640,360),Color(0,0,0,.18))
		human_logo()

# Fingertip and plate use separate planes. Coordinates refer to the source frame.
const GLOVE = [Vector2(852,813),Vector2(852,773),Vector2(876,730),
	Vector2(926,651),Vector2(940,609),Vector2(1006,546),Vector2(1031,501),
	Vector2(1098,453),Vector2(1160,448),Vector2(1221,470),Vector2(1289,527),
	Vector2(1351,518),Vector2(1401,537),Vector2(1443,577),Vector2(1510,586),
	Vector2(1549,613),Vector2(1578,662),Vector2(1622,681),Vector2(1672,747),
	Vector2(1672,941),Vector2(1170,878),Vector2(1174,801),Vector2(1114,765),
	Vector2(1110,706),Vector2(1066,799),Vector2(1026,838),Vector2(977,860),
	Vector2(913,860),Vector2(879,848)]

func bridge(approach: float, press: float) -> void:
	var zoom := 1.008+approach*.006
	var origin := Vector2(320,16)*(1-zoom)+Vector2(sin(time*.32)*.8,cos(time*.35)*.6)
	draw_texture_rect(CREW,Rect2(origin,Vector2(640,360)*zoom),false)
	# A single waning reflection crosses all three helmets.
	var light := .12+.055*sin(time*.78)
	for p in [Vector2(86,124),Vector2(318,10),Vector2(558,121)]:
		halo(origin+p*zoom,27 if p.x==318 else 11,Color("9bc3d1"),light)
	dust(18,.7,ICE_DUST)
	var uv := PackedVector2Array()
	var points := PackedVector2Array()
	var pivot := Vector2(625,227)
	var depth := .978+.022*approach+.12*press
	for v in GLOVE:
		var texel: Vector2 = v/Vector2(1672,941)
		uv.append(texel)
		var projected := pivot+(texel*Vector2(640,360)-pivot)*depth+Vector2(-7-2*approach-4*press,-15+approach+16*press+sin(time*.86)*.75)
		if v.x>=1672: projected.x=645
		if v.y>=878: projected.y=366
		points.append(projected)
	var shades := PackedColorArray()
	for v in GLOVE:
		shades.append(Color.BLACK if v.y>=878 else Color.WHITE)
	draw_polygon(points,shades,uv,HAND)
	halo(Vector2(320,342),82,Color("99c6d8"),.15+.55*press)

const ICE_DUST = Color("94a4a9")
