extends "res://game/intro/mundos.gd"

const STEEL := Color("597e90")
const DEEP := Color("182e3c")
const EDGE := Color("304f60")
const IVORY := Color("f5f2d9")
const COPPER := Color("ea9055")
const FIRE := Color("ffda92")
const CORE := Vector2(320,137)

func box(x: float, y: float, w: float, h: float, tint: Color) -> void:
	draw_rect(Rect2(roundf(x),roundf(y),w,h),tint)

func bevel(p: Vector2, w: int, h: int, cut: int, tint: Color) -> void:
	var points := PackedVector2Array()
	for v in [Vector2(-w+cut,-h),Vector2(w-cut,-h),Vector2(w,-h+cut),
			Vector2(w,h-cut),Vector2(w-cut,h),Vector2(-w+cut,h),
			Vector2(-w,h-cut),Vector2(-w,-h+cut)]:
		points.append(p+v)
	draw_colored_polygon(points,tint)

func socket(p: Vector2, radius: int) -> void:
	for i in range(6):
		var r := radius - i*3
		bevel(p+Vector2(0,6-i),r,r,roundi(r*.58),[DEEP,STEEL,EDGE,NIGHT,EDGE,DEEP][i])
	for i in range(8):
		var dir := Vector2.RIGHT.rotated(i*PI/4)
		var pt := p + (dir*(radius-6)).round()
		box(pt.x-3,pt.y-3,6,6,NIGHT)
		box(pt.x-2,pt.y-2,4,3,MINT if i%2 else STEEL)

func terrain() -> void:
	draw_rect(Rect2(0,0,640,360),NIGHT)
	halo(CORE,260,EDGE,.46)
	for side in [-1,1]:
		for i in range(26):
			var a := Vector2(320+side*(42+i*59%298),137+(1 if i%2 else -1)*(40+i*23%67))
			var b := a+Vector2(side*26,-26 if i%2==0 else 26)
			var tint := DEEP if i%3 else Color("223c48")
			draw_polyline(PackedVector2Array([a,b,b+Vector2(side*100,0)]),tint,2)
			box(a.x-3,a.y-3,6,6,tint)
			box(a.x-1,a.y-1,2,2,STEEL)
	dust(180,2,MINT)

func branch(side: int, broken: bool, alert: bool) -> void:
	draw_set_transform(CORE,0,Vector2(side,1))
	for y in [-10,0,10]:
		var path := PackedVector2Array([Vector2(40,y),Vector2(84,y),Vector2(105,21+y),
			Vector2(146,21+y),Vector2(167,y),Vector2(207,y)])
		for width in [9,6,3]:
			var tint := NIGHT if width==9 else EDGE if width==6 else STEEL
			if width==3 and alert: tint = COPPER
			draw_polyline(path,tint,width)
		if not broken:
			var phase := fposmod(time*.45+y*.036,1.0)*5
			var p := path[int(phase)].lerp(path[int(phase)+1],fmod(phase,1.0))
			box(p.x-3,p.y-1,7,3,FIRE if alert else IVORY)
	if broken:
		box(115,4,22,35,NIGHT)
		for i in range(11):
			var t := fposmod(time+i*.382,1.0)
			box(126+cos(i*13)*t*17,23-t*42,2,3,COPPER if i%2 else FIRE)
		halo(Vector2(126,21),47,COPPER,.4)
	draw_set_transform(Vector2.ZERO)
	var p := CORE+Vector2(230*side,0)
	socket(p,39)
	if side<0:
		for i in range(5):
			var q := p+Vector2(0,13-i*7)
			bevel(q,17,8,6,NIGHT)
			bevel(q-Vector2(0,2),16,6,5,STEEL if i<4 else MINT)
			box(q.x-10,q.y,12,2,IVORY if int(time*3)%5==i else DEEP)
	else:
		for i in [-1,1,0]:
			var q := p+Vector2(i*12,14)
			var tip := q+Vector2(i*7,-38+abs(i)*13)
			var mid := q.lerp(tip,.66)+Vector2(7,0)
			var pts := PackedVector2Array([q-Vector2(7,0),tip-Vector2(6,-9),tip,mid,q+Vector2(7,0)])
			draw_colored_polygon(pts,DEEP if broken else STEEL)
			draw_colored_polygon(PackedVector2Array([q,tip,mid,q+Vector2(7,0)]),EDGE if broken else MINT)
			draw_line(tip,mid,COPPER if alert else IVORY,2)

func organism(p: Vector2, kind: int, phase: float, working := false) -> void:
	var light := FIRE if working else IVORY
	var body := COPPER if working else STEEL
	draw_set_transform(p.round())
	if kind==0:
		for s in [-1,1]:
			draw_line(Vector2(0,4),Vector2(s*6,9+s*roundf(sin(phase))),MINT)
		box(-1,0,2,7,MINT)
		bevel(Vector2(0,-4),5,5,3,body)
		box(-2,-7,4,4,light)
	elif kind==1:
		for s in [-1,1]:
			var q := Vector2(s*5,s*2)
			var r: int = 6+s*roundi(sin(phase)*1.4)
			bevel(q,r+2,r+2,4,NIGHT)
			bevel(q,r,r,3,body)
			box(q.x-2,q.y-3,4,5,light)
			box(q.x+s*8,q.y+3,2,3,body)
	else:
		for i in range(24):
			var q := Vector2.RIGHT.rotated(phase*.25+i*.49)*(2+i*.42)
			box(q.x-2,q.y-2,4,4,light if i%4==0 else MINT)
	draw_set_transform(Vector2.ZERO)

func reactor(counts: Array, working: bool, received: bool) -> void:
	socket(CORE,54)
	var beat := pow(maxf(0,sin(time*3.2)),6)
	var tint := FIRE if received else MINT
	halo(CORE,92+beat*8,tint,.32)
	for i in range(7,0,-1):
		var r := i*4+roundi(beat*4)
		bevel(CORE,r,r,roundi(r*.55),tint.lerp(Color.WHITE,1-i/7.0))
	for k in range(3):
		var n := mini(counts[k],8)
		for i in range(n):
			var a := i*TAU/n + time*(.19 if k==1 else -.11) + k*.8
			organism(CORE+Vector2(cos(a)*(85+k*6),sin(a)*(59+k*5)),k,time*4+i)
	if working:
		organism(Vector2(446,142),1,time*7,true)
