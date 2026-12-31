extends "res://game/intro/mundos.gd"

const STEEL := Color("597e90")
const DEEP := Color("182e3c")
const EDGE := Color("304f60")
const IVORY := Color("f5f2d9")
const COPPER := Color("ea9055")
const FIRE := Color("ffda92")
const GLOW := Color("67efda")
const Walkers = preload("res://game/colony/walkers.gd")
const CORE := Walkers.CENTER
var swarm := Walkers.new()
const Colony = preload("res://game/colony/colony.gd")
const Kind = Colony.Kind

func box(x: float, y: float, w: float, h: float, tint: Color) -> void:
	draw_rect(Rect2(roundf(x),roundf(y),w,h),tint)

func outline(p: Vector2, w: int, h: int, cut: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for v in [Vector2(-w+cut,-h),Vector2(w-cut,-h),Vector2(w,-h+cut),
			Vector2(w,h-cut),Vector2(w-cut,h),Vector2(-w+cut,h),
			Vector2(-w,h-cut),Vector2(-w,-h+cut)]:
		points.append(p+v)
	return points

func bevel(p: Vector2, w: int, h: int, cut: int, tint: Color) -> void:
	draw_colored_polygon(outline(p,w,h,cut),tint)

# El tablero continúa fuera del campo. Las mismas coordenadas de celda
# conservan su relieve si se amplía el área visible.
func tile(p: Vector2, h: int, tint: Color) -> void:
	var a := p+Vector2(-31,0)
	var b := p+Vector2(0,15)
	var c := p+Vector2(31,0)
	var drop := Vector2(0,h)
	if h>0:
		draw_colored_polygon(PackedVector2Array([a,b,b+drop,a+drop]),tint.darkened(.48))
		draw_colored_polygon(PackedVector2Array([b,c,c+drop,b+drop]),tint.darkened(.7))
	draw_colored_polygon(PackedVector2Array([a,p-Vector2(0,15),c,b]),tint)
	draw_polyline(PackedVector2Array([a,b,c]),tint.lightened(.055),1)

func terrain() -> void:
	box(0,0,640,360,Color("060f1a"))
	for row in range(-10,10):
		for col in range(-6,6):
			var p := Walkers.CENTER+Vector2(col*64+posmod(row,2)*32,row*16)
			var n := posmod(row*73+col*47+row*col*19,101)
			var exterior := Walkers.distance_on_ground(p-Walkers.CENTER)>202
			var h := 0
			var tint := Color("102736").lerp(Color("193c48"),n*.004)
			if exterior:
				if n%9==0: continue
				h = 5+int((sin(p.x*.029+p.y*.06)+1)*7)
				tint = Color("10202e").lerp(Color("294359"),n*.007)
			p.y -= h
			tile(p,h+4,tint)
			if n%4==0:
				var a := p+Vector2(-16,0)
				draw_polyline(PackedVector2Array([a,p-Vector2(0,8),p+Vector2(12,-2)]),Color(STEEL,.34),1)
				box(a.x-1,a.y-1,3,3,EDGE)
			if exterior and n%5==0:
				for i in range(4):
					var q := p+Vector2(i*6-9,i*3-4)
					draw_line(q,q+Vector2(7,-3),STEEL,2)
					box(q.x-1,q.y,2,2,GLOW if i==n%4 else EDGE)
	# Pistas interrumpidas que apuntan a regiones vecinas.
	for side in [-1,1]:
		var start := Walkers.CENTER+Vector2(side*132,-50)
		for i in range(3):
			var a := start+Vector2(i*7*side,i*3)
			var b := a+Vector2(64*side,-32)
			var c := b+Vector2(52*side,26)
			var path := PackedVector2Array([a,b,c,c+Vector2(108*side,-54)])
			draw_polyline(path,DEEP,5)
			draw_polyline(path,Color(STEEL,.55),2)
			box(b.x-2,b.y-2,4,4,STEEL)
		var pad := Vector2(320+side*261,side*51+155)
		for i in range(3):
			tile(pad-Vector2(0,i*5),6,[DEEP,EDGE,Color("213746")][i])
		for i in range(3):
			var q := pad+Vector2(i*7-7,-13+i*3)
			draw_line(q,q+Vector2(10,-5),NIGHT,4)
			draw_line(q,q+Vector2(10,-5),COPPER if i==1 else STEEL,1)
	# Anillo fragmentado sobre una cavidad y un puente de contactos al este.
	var pit := Vector2(31,225)
	draw_colored_polygon(ellipse_arc(pit,Vector2(58,27),0,TAU),NIGHT)
	for i in range(9):
		if i in [1,5]: continue
		var a := TAU*i/9
		for j in range(3):
			var arc := ellipse_arc(pit-Vector2(0,j*4),Vector2(55,26),a,a+.61)
			draw_polyline(arc,[DEEP,EDGE,STEEL][j],6)
		var light := pit+Vector2.from_angle(a)*Vector2(55,26)-Vector2(0,9)
		box(light.x,light.y,4,2,COPPER if i==7 else MINT)
	for i in range(10):
		var p := Vector2(548+i*11,115-i*5)
		var q := p+Vector2(20,10)
		draw_line(p+Vector2(0,5),q+Vector2(0,5),NIGHT,9)
		draw_line(p,q,EDGE if i%3 else STEEL,7)
		draw_line(p,q,DEEP,3)
		box(p.x-2,p.y-2,4,3,GLOW if int(time*3)%10==i else STEEL)
	halo(Walkers.CENTER,206,Color("146071"),.34)

func ellipse_arc(p: Vector2, radius: Vector2, a: float, b: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := clampi(ceili(absf(b-a)*maxf(absf(radius.x),radius.y)/6),8,96)
	for i in range(steps+1):
		var q := (p+Vector2.from_angle(lerpf(a,b,float(i)/steps))*radius).round()
		if points.is_empty() or q!=points[-1]: points.append(q)
	return points

func support() -> void:
	var center := Walkers.CENTER
	var footprint := Walkers.PROJECTION*Walkers.RADIUS
	footprint.x *= swarm.scale_x()
	var tint := FIRE if swarm.edge_flash>0 else GLOW
	var top := Vector2(footprint.x,111)
	var rim := ellipse_arc(center,top,PI,TAU)
	var front := ellipse_arc(center,footprint,0,PI)
	var surface := rim.duplicate()
	surface.append_array(front)
	draw_colored_polygon(surface,Color(tint,.055))
	draw_polyline(rim,Color(tint,.58),1)
	draw_polyline(ellipse_arc(center,footprint,PI,TAU),Color(tint,.28),1)
	for i in range(1,6):
		draw_polyline(ellipse_arc(center,top-Vector2.ONE*i,PI,TAU),Color(tint,.14/i),2)
	# Reflejos curvos en la superficie de la cúpula.
	draw_polyline(ellipse_arc(center,top-Vector2(6,5),3.54,4.23),Color(IVORY,.48),2)
	draw_polyline(ellipse_arc(center,top-Vector2(11,10),3.84,4.14),Color(GLOW,.34),2)
	draw_polyline(ellipse_arc(center,top-Vector2(5,4),5.38,5.72),Color(GLOW,.45),2)
	for side in [-1,1]:
		var arc := ellipse_arc(center,Vector2(125*side,111),-PI*.45,0)
		draw_polyline(arc,Color(tint,.13),1)
	draw_polyline(front,Color(NIGHT,.55),4)
	draw_polyline(front,Color(tint,.84),2)
	for i in range(16):
		var q := center+Vector2.from_angle(i*TAU/16)*footprint
		box(q.x-2,q.y-1,4,2,tint)

# Proyección 2:1 de las caras superiores. La altura solo desplaza el eje Y.
const U := Vector2(1,.5)
const V := Vector2(-1,.5)

func plate(p: Vector2, r: float, cut: float, depth: float, top: Color, wall: Color) -> void:
	var half := (r-cut)*.5
	var rim := PackedVector2Array([
		p+Vector2(-r+cut,-cut*.5),p+Vector2(-cut,-half),
		p+Vector2(cut,-half),p+Vector2(r-cut,-cut*.5),
		p+Vector2(r-cut,cut*.5),p+Vector2(cut,half),
		p+Vector2(-cut,half),p+Vector2(-r+cut,cut*.5)])
	var drop := Vector2(0,depth)
	if depth>0:
		for i in range(3,8):
			var a := rim[i]
			var b := rim[(i+1)%8]
			var shade := wall.darkened(.42 if i==4 else .16 if i!=6 else 0.0)
			draw_colored_polygon(PackedVector2Array([a,b,b+drop,a+drop]),shade)
	draw_colored_polygon(rim,top)
	if depth>=3:
		draw_polyline(rim.slice(4,8),top.lightened(.19),1)

func module_base(p: Vector2, size: float) -> void:
	plate(p+Vector2(3,5),size+4,8,0,Color(NIGHT,.68),NIGHT)
	plate(p-Vector2(0,3),size,8,8,STEEL,DEEP)
	plate(p-Vector2(0,4),size-4,8,1,EDGE,NIGHT)
	plate(p-Vector2(0,5),size-10,6,2,NIGHT,DEEP)

var lens_flash_until := 0.0

func station(p: Vector2, kind: int, progress := 1.0) -> void:
	module_base(p,34)
	var active := progress >= 1.0
	var tint := GLOW if active else COPPER
	var layers := floori(progress*4)
	match kind:
		Kind.EXOSCOPE:
			if layers:
				plate(p-Vector2(0,10),15,4,4,COPPER,EDGE)
				box(p.x-4,p.y-22,8,12,STEEL)
			if layers>=2:
				var lens := p-Vector2(0,25)
				bevel(lens,18,16,9,COPPER)
				bevel(lens,16,14,8,NIGHT)
				bevel(lens,12,11,6,EDGE)
				if active:
					var flash := time<lens_flash_until
					halo(lens,28 if flash else 16,GLOW,.65 if flash else .25)
					bevel(lens,10,9,5,IVORY if flash else GLOW)
					bevel(lens,6,6,3,FIRE if flash else DEEP)
					box(lens.x-5,lens.y-6,4,3,IVORY)
		Kind.ARCHIVE:
			for i in range(layers):
				var q := p-Vector2(0,10+i*6)
				plate(q,24,4,5,MINT if i==3 else STEEL,EDGE)
				draw_line(q+Vector2(-16,5),q+Vector2(-8,9),tint if int(time*3)%4==i else NIGHT,2)
			if active:
				plate(p-Vector2(0,30),14,3,2,DEEP,NIGHT)
				plate(p-Vector2(0,32),8,2,2,IVORY,STEEL)
		Kind.WORKSHOP:
			for i in range(layers):
				var q := p+U*(i-1.5)*9-Vector2(0,13+(3-i)*3)
				var face := PackedVector2Array([q-U*3-V*12,q+U*3-V*12,q+U*3+V*12,q-U*3+V*12])
				var drop := Vector2(0,8+(3-i)*3)
				draw_colored_polygon(PackedVector2Array([face[1],face[2],face[2]+drop,face[1]+drop]),DEEP)
				draw_colored_polygon(PackedVector2Array([face[2],face[3],face[3]+drop,face[2]+drop]),EDGE)
				draw_colored_polygon(face,FIRE if i==int(time*3)%4 else COPPER)
				for j in range(3):
					var pin := face[1]+V*(4+j*8)
					draw_line(pin+Vector2(0,2),pin+drop,NIGHT,3)
					box(pin.x-1,pin.y+3,2,3,tint)
		Kind.ROUTER:
			for i in range(layers):
				plate(p-Vector2(0,10+i*6),20-i*4,3,6,STEEL,EDGE)
			if active:
				var tip := p-Vector2(0,36+sin(time*3)*2)
				halo(tip,23,GLOW,.45)
				bevel(tip,5,6,4,IVORY)
				draw_polyline(ellipse_arc(tip,Vector2(15,6),0,TAU),GLOW,1)

func conduit(path: PackedVector2Array, tint: Color) -> void:
	draw_polyline(path,NIGHT,5)
	draw_polyline(path,tint.darkened(.5),3)
	var crest := PackedVector2Array()
	for p in path: crest.append(p-Vector2(0,1))
	draw_polyline(crest,tint,1.5)

func site_position(site: int) -> Vector2:
	return CORE + [Vector2(-128,-32),Vector2(128,-32),Vector2(-64,64),Vector2.ZERO,Vector2(64,64)][site]

func network(model: Colony) -> void:
	for site in Colony.SITES:
		if not model.built(site): continue
		var p := site_position(site)
		conduit(PackedVector2Array([CORE,p]),STEEL)
		var pulse := p.lerp(CORE,fposmod(time*.65+site*.27,1))
		box(pulse.x-2,pulse.y-1,4,2,GLOW)
		if site in [Kind.ROUTER,Kind.ARCHIVE]:
			var origin := site_position(Kind.WORKSHOP)
			conduit(PackedVector2Array([origin,p]),GLOW)

# La profundidad se mide en el suelo. El vuelo y el salto solo cambian el dibujo.
var depth_queue: Array[Dictionary] = []

func layer_at(y: float, paint: Callable) -> void:
	depth_queue.append({"y":y,"order":depth_queue.size(),"paint":paint})

func paint_layers() -> void:
	depth_queue.sort_custom(func(a,b): return a.order<b.order if a.y==b.y else a.y<b.y)
	for item in depth_queue:
		item.paint.call()
	depth_queue.clear()

func construction(model: Colony, fraction: float, starts: Dictionary) -> void:
	for site in model.jobs:
		var job: Dictionary = model.jobs[site]
		var p := site_position(site)
		var progress: float = minf(1.0,(job.total-job.left+fraction*model.build_speed(site))/job.total)
		var start: Dictionary = starts[site]
		var travel := smoothstep(0,.8,time-start.time)
		var target := p+Vector2(24*signf(p.x-CORE.x),-15+sin(time*6)*3)
		var worker: Vector2 = start.origin.lerp(target,travel)
		worker.y -= sin(travel*PI)*32
		layer_at(p.y,draw_worksite.bind(p,job.kind,progress,worker,travel>=1))
		if travelling: queue_traveller(worker,1,true)
		else: layer_at(lerpf(start.origin.y+15,p.y,travel),organism.bind(worker,1,time*7,true))
		if job.has("helper"):
			var helper := p+Vector2(-24*signf(p.x-CORE.x),-15+sin(time*6+PI)*3)
			if travelling: queue_traveller(helper,1,true)
			else: layer_at(p.y,organism.bind(helper,1,time*7+PI,true))

func draw_worksite(p: Vector2, kind: int, progress: float, worker: Vector2, arrived: bool) -> void:
	if arrived:
		station(p,kind,progress)
		if travelling: return
		var tip := p-Vector2(0,8+progress*20)
		draw_line(worker,tip,FIRE,1)
		for i in range(5):
			var t := fposmod(time*2+i*.37,1)
			var spark := tip+Vector2(cos(i*13)*t*12,-t*14)
			box(spark.x,spark.y,2,2,FIRE)
	box(p.x-21,p.y+13,42,5,NIGHT)
	box(p.x-20,p.y+14,floorf(40*progress),3,FIRE)

func organism(p: Vector2, kind: int, phase: float, working := false, scared := false, zoom := 1.0) -> void:
	var light := FIRE if working else IVORY
	var body := COPPER if working else STEEL
	draw_set_transform(p.round(),0,Vector2.ONE*zoom)
	if kind==0:
		hatchling(phase,0,0,0,false)
	elif kind==1:
		for s in [-1,1]:
			var q := Vector2(s*6,s*roundf(sin(phase*.7)*2))
			var r: int = 6+s*roundi(sin(phase)*1.4)
			bevel(q,r+2,r+2,4,NIGHT)
			bevel(q,r,r,3,body)
			bevel(q-Vector2(0,1),r-1,r-1,3,FIRE if working else MINT)
			box(q.x-3,q.y-5,4,1,light)
			bevel(q+Vector2(0,1),4,4,2,DEEP)
			if scared:
				bevel(q,4,4,2,IVORY)
				box(q.x-1,q.y-1,2,3,NIGHT)
			else:
				box(q.x-1,q.y,2,1 if cos(phase*.52)>.985 else 4,light)
			box(q.x+s*8-1,q.y+roundf(sin(phase*2)*3),2,4,body)
	else:
		for i in range(24):
			var q := Vector2.RIGHT.rotated(phase*.25+i*.49)*(2+i*.42)
			box(q.x-2,q.y-2,4,4,light if i%4==0 else MINT)
	draw_set_transform(Vector2.ZERO)

func hatchling(phase: float, stride: float, height: float, squash: float, blink: bool, scared := false) -> void:
	var rise := roundf(minf(height*.32,3))
	var head := Vector2(1,-5+roundf(sin(phase)+squash*4)-rise)
	for side in [-1,1]:
		for leg in range(2):
			var step: float = sin(stride+leg*PI)*side
			var knee := Vector2(side*(5+leg*4),1+leg+roundf(step*2))
			var foot := Vector2(side*(6+leg*5)+roundf(step*2),10-rise-maxf(0,roundf(step*3)))
			var path := PackedVector2Array([Vector2(0,3),knee,foot])
			draw_polyline(path,NIGHT,4)
			draw_polyline(path,STEEL if not leg else GLOW,2)
			box(foot.x-2,foot.y,4,2,IVORY)
	box(-2,head.y,5,5-head.y,STEEL)
	box(-4,1,9,3,GLOW)
	var tip := head+Vector2(-4+roundf(sin(phase)*2),-12+squash*3)
	draw_line(head,tip,MINT,2)
	box(tip.x-2,tip.y-2,4,4,FIRE)
	var width := 9+roundi(squash*2)
	bevel(head,width+2,10,5,NIGHT)
	bevel(head,width,8,4,Color("27878c"))
	bevel(head-Vector2(0,2),width,6,4,GLOW)
	box(head.x-5,head.y-7,8,2,IVORY)
	bevel(head+Vector2(2,0),7,5,3,Color("092238"))
	if scared:
		for x in [0,6]:
			bevel(head+Vector2(x,-1),3,4,1,IVORY)
			box(head.x+x,head.y-2,2,3,NIGHT)
		box(head.x+1,head.y+3,4,3,NIGHT)
		box(head.x+2,head.y+4,2,1,COPPER)
		return
	for x in [0,6]:
		box(head.x+x-1,head.y-(0 if blink else 3),2,1 if blink else 5,IVORY)
	box(head.x+2,head.y+2,2,1,GLOW)

func draw_port(w: Walkers.Walker) -> void:
	var p := w.port
	var delta := p-CORE
	# Descomponer el recorrido en los dos ejes de la placa.
	var bend := CORE+Vector2(w.side,.5)*(absf(delta.x)*.5+delta.y)
	var path := PackedVector2Array([p,bend,CORE])
	var unloading := w.task==Walkers.Task.UNLOAD
	conduit(path,COPPER if unloading else STEEL)
	plate(p,18,4,3,EDGE,NIGHT)
	plate(p-Vector2(0,1),15,3,1,STEEL,DEEP)
	for i in range(4):
		var contact := p+U*(i*3-4.5)-Vector2(0,1)
		draw_line(contact-V*4,contact+V*4,FIRE if unloading else DEEP,2)
	if unloading:
		var progress := w.elapsed/Walkers.UNLOAD_TIME
		var start := p.distance_to(bend)
		var length := start+bend.distance_to(CORE)
		for i in range(3):
			var d := clampf((progress-.18-i*.05)/.7,0,1)*length
			var q := p.move_toward(bend,d) if d<start else bend.move_toward(CORE,d-start)
			box(q.x-2,q.y-2,4,2,IVORY if i==0 else FIRE)

func orb(pos: Vector2, radius: int) -> void:
	var p := pos.round()
	halo(p,19,COPPER,.46)
	bevel(p,radius+1,radius+1,3,NIGHT)
	bevel(p,radius,radius,3,COPPER)
	bevel(p-Vector2(0,1),radius-1,radius-1,2,FIRE)
	box(p.x-2,p.y-3,3,2,IVORY)
	box(p.x+1,p.y,2,2,COPPER)

func crystal(p: Vector2) -> void:
	var violet := Color("d2a5ff")
	halo(p,26,violet,.55)
	for i in range(-8,9):
		var width := 1+floori((8-absi(i))*.65)
		box(p.x-width,p.y+i,width,1,IVORY)
		box(p.x,p.y+i,width,1,violet if i<0 else Color("9959de"))

func queue_swarm() -> void:
	if not swarm.recovered and not swarm.carrier():
		layer_at(Walkers.FRAGMENT.y,crystal.bind(Walkers.FRAGMENT-Vector2(0,12+sin(time*3)*2)))
	for o in swarm.orbs:
		if not o.special: layer_at(o.ground.y,draw_orb.bind(o))
	for w in swarm.bodies:
		if travelling: queue_traveller(w.floor_pos-Vector2(0,11+w.height),0,false,w)
		else: layer_at(w.floor_pos.y,draw_walker.bind(w))

func draw_orb(o: Walkers.Orb) -> void:
	if o.ripple>0:
		var r := 4+32*(.48-o.ripple)
		draw_polyline(ellipse_arc(o.entry,Vector2(r*.45,r),0,TAU),Color(GLOW,o.ripple*1.6),1)
	var shadow := 7-roundi(o.height*.09)
	bevel(o.ground.round(),shadow,2,1,Color(NIGHT,.52))
	for i in range(o.trail.size()):
		var p := o.trail[i]
		box(p.x-1,p.y-1,2,2,Color(FIRE,.09*(i+1)))
	orb(o.ground-Vector2(0,o.height),6)

func draw_walker(w: Walkers.Walker) -> void:
	var radius := 12-roundi(w.height*.17)
	bevel(w.floor_pos.round(),radius,4,3,Color(NIGHT,.6))
	var pos: Vector2 = (w.floor_pos-Vector2(0,11+w.height)).round()
	draw_set_transform(pos,0,Vector2(w.facing,1))
	var contact := .6 if w.task==Walkers.Task.UNLOAD else 0.0
	hatchling(w.phase,w.stride,w.height,maxf(w.squash,contact),w.blink<.12)
	draw_set_transform(Vector2.ZERO)
	if w.carrying_fragment:
		crystal(pos+Vector2(-w.facing*10,-8))
	elif w.task==Walkers.Task.CARRY:
		orb(pos+Vector2(-w.facing*10,-6),5)
	elif w.task==Walkers.Task.UNLOAD and w.elapsed<.17:
		orb((pos+Vector2(w.side*10,-6)).lerp(w.port,w.elapsed/.17),5)

func refiner_position(i: int) -> Vector2:
	var side := 1 if i%2 else -1
	var phase := time*(1.6+i*.12)+i*4
	return Vector2(320+side*(53+i/2*22+sin(phase)*5),99+(i/2%2)*25+cos(phase*1.4)*8)

func reactor(received: bool) -> void:
	var tint := FIRE if received else GLOW
	var beat := pow(1-fmod(time,1),4)
	module_base(CORE,60)
	var lid := CORE-Vector2(0,40)
	halo(lid,84,tint,.24+beat*.12)
	# Chasis, junta de alimentación y cubierta de cerámica.
	plate(CORE-Vector2(0,12),53,9,8,STEEL,EDGE)
	plate(CORE-Vector2(0,15),49,9,3,tint,tint.darkened(.24))
	plate(CORE-Vector2(0,32),50,8,17,EDGE,Color("254756"))
	for side in [-1,1]:
		for i in range(7):
			var dx := 12+i*4
			var p := CORE+Vector2(dx*side,(50-dx)*.5-31)
			box(p.x-1,p.y,3,13,NIGHT)
			box(p.x-1,p.y+1,2,4+i%3*2,STEEL)
			box(p.x-1,p.y+10,2,2,tint if i==int(time*6)%7 else EDGE)
		var clasp := CORE+Vector2(side*43,-26)
		plate(clasp,11,3,18,STEEL,DEEP)
		plate(clasp-Vector2(0,2),8,2,3,MINT,EDGE)
		box(clasp.x-2,clasp.y+5,4,6,COPPER)
	plate(lid+Vector2(0,4),49,9,4,DEEP,NIGHT)
	plate(lid,54,10,4,STEEL,EDGE)
	plate(lid-Vector2(0,2),49,9,2,NIGHT,DEEP)
	var cover := lid-Vector2(0,5)
	plate(cover,46,8,3,Color("a9c8cc"),STEEL)
	# Tres ventanas en el aislante, alineadas con las pistas de la placa.
	for i in range(3):
		var center := cover+U*(i-1)*10
		var span := 16 if i==1 else 12
		var a := center-V*span
		var b := center+V*span
		draw_line(a+Vector2(0,1),b+Vector2(0,1),IVORY,6)
		draw_line(a,b,DEEP,6)
		draw_line(a+V,b-V,tint.darkened(.57),3)
		var pulse := smoothstep(0,1,fposmod(time-i*.08,1))
		var lead := lerpf(-span-9,span+9,pulse)
		var start := maxf(-span+1,lead-9)
		var end := minf(span-1,lead+9)
		if start<end:
			draw_line(center+V*start,center+V*end,tint,3)
	for side in [-1,1]:
		var contact: Vector2 = cover+U*side*20
		draw_line(contact-V*7,contact+V*7,STEEL,3)
		draw_line(contact-V*4,contact+V*4,IVORY,1)

	if travelling:
		var opening := 1.0-smoothstep(.80,1.0,nightfall)
		bevel(DOOR,11,9,3,Color(COPPER,nightfall))
		bevel(DOOR,10,8,3,NIGHT)
		box(DOOR.x-7,DOOR.y-6,14,12,Color(FIRE,opening))
		box(DOOR.x-6,DOOR.y-1,12,2,Color(GLOW,nightfall))

func resident_position(kind: int, i: int) -> Vector2:
	if kind==1: return refiner_position(i)
	var side := 1 if i%2 else -1
	var phase := time*(1.6+i*.12)+i*4
	return Vector2(320+side*(43+i/2*25),71+sin(phase)*4)

func residents(counts: Array) -> void:
	for k in [1,2]:
		for i in range(mini(counts[k],8)):
			if not travelling and forming(k,i): continue
			var phase := time*(1.6+i*.12)+i*4
			var p := resident_position(k,i)
			var ground_y := 114.0+(i/2%2)*25 if k==1 else 86.0
			if travelling: queue_traveller(p,k)
			else: layer_at(ground_y,draw_resident.bind(p,k,phase*2))

func draw_resident(p: Vector2, kind: int, phase: float) -> void:
	halo(p,24,MINT,.25)
	organism(p,kind,phase)

# La simulación ya consumió a los participantes. Solo guardamos su última posición en el mapa.
class Fusion:
	var start: float
	var kind: int
	var slot: int
	var center: Vector2
	var origins: Array[Vector2] = []

const IMPACT := 1.15
const SETTLE := .65
var fusions: Array[Fusion] = []

func begin_fusion(kind: int, counts: Array) -> void:
	var f := Fusion.new()
	f.start = time
	f.kind = kind
	f.slot = counts[kind]
	f.center = CORE if kind==1 else CORE-Vector2(0,46)
	for other in fusions:
		if other.center==f.center:
			f.center.x += 86 if f.center.x<=CORE.x else -172
	var n := 1<<kind
	for i in range(counts[kind-1]-n,counts[kind-1]):
		var index := i%Walkers.MAX_VISIBLE
		if kind==1:
			var w := swarm.bodies[index]
			f.origins.append(w.floor_pos-Vector2(0,11+w.height))
		else:
			f.origins.append(refiner_position(index))
	fusions.append(f)

func prune_fusions(counts: Array) -> void:
	for i in range(fusions.size()-1,-1,-1):
		var f := fusions[i]
		if time-f.start>=IMPACT+SETTLE or f.slot>=counts[f.kind]:
			fusions.remove_at(i)

func forming(kind: int, index: int) -> bool:
	for f in fusions:
		if f.kind==kind and f.slot==index: return true
	return false

func draw_fusions() -> void:
	for f in fusions:
		var age := time-f.start
		if age<IMPACT:
			for i in range(f.origins.size()):
				draw_struggle(f,i,age)
		else:
			draw_burst(f,age-IMPACT)

func draw_struggle(f: Fusion, i: int, age: float) -> void:
	var origin := f.origins[i]
	var side := signf(origin.x-f.origins[i^1].x)
	if side==0: side = 1 if i%2 else -1
	var lane := 0 if f.kind==1 else (-22 if i<2 else 22)
	var phase := age*36+i*2
	# Un tirón corto, dos intentos de huida y una aceleración brusca.
	var pull := .28*smoothstep(0,.19,age)+.27*smoothstep(.39,.59,age)
	var kick := smoothstep(.16,.33,age)-smoothstep(.34,.53,age)
	kick += .72*(smoothstep(.56,.71,age)-smoothstep(.74,.94,age))
	var snap := pow(clampf((age-.76)/(IMPACT-.76),0,1),3)
	var stance := f.center+Vector2(side*48,lane)
	var p := origin.lerp(stance,smoothstep(0,.86,age))
	p += (f.center-origin)*pull*(1-smoothstep(.2,.86,age))
	p += Vector2(side*(kick*20+sin(phase)*2),-kick*9+cos(phase*1.4)*2)
	p = p.clamp(Vector2(138,72),Vector2(615,230)).lerp(f.center,snap).round()
	var away := (p-f.center).normalized()
	for j in range(5):
		var step := fposmod(age*3.6+j*.21,1)
		var q := p+away*(16+step*25)+away.orthogonal()*(j-2)*5
		draw_line(q.round(),(q+away*(3+snap*15)).round(),Color(MINT,1-step),2)
	if f.kind==1:
		draw_set_transform(p,0,Vector2(side,1))
		hatchling(phase*.65,phase,0,0,false,true)
		draw_set_transform(Vector2.ZERO)
	else:
		organism(p,1,phase*.55,false,true)
	if age>.1 and age<.68:
		var mark := p+Vector2(side*12,-22-roundf(kick*4))
		if f.kind==2: mark = p+Vector2(side*24,-10-roundf(kick*3))
		bevel(mark,4,9,2,NIGHT)
		box(mark.x-2,mark.y-7,4,9,FIRE)
		box(mark.x-2,mark.y+4,4,3,IVORY)

func draw_burst(f: Fusion, elapsed: float) -> void:
	var p := f.center
	var t := elapsed/SETTLE
	var wave := 1-pow(1-t,4)
	var tint := GLOW if f.kind==1 else Color("d2a5ff")
	halo(p,68,tint,1.4*(1-t))
	if t<.55:
		var radius := 6+46*wave
		draw_polyline(ellipse_arc(p,Vector2.ONE*radius,0,TAU),Color(IVORY,1-t/.55),3 if t<.2 else 1)
	for i in range(36):
		var dir := Vector2.RIGHT.rotated(i*2.4)
		var distance := 18+(i*31)%57
		var q := p+dir*wave*distance+Vector2.DOWN*32*t*t
		var color := IVORY if i%3==0 else tint if i%3==1 else FIRE
		draw_line(q.round(),(q+dir*(1+15*(1-wave))).round(),Color(color,1-t*t),3 if i%4 else 5)
	if elapsed<.12:
		var r := 1-elapsed/.12
		bevel(p,roundi(22*r)+2,roundi(22*r)+2,2,IVORY)
		for axis in [Vector2.RIGHT,Vector2.UP]:
			draw_line(p-axis*54*r,p+axis*54*r,IVORY,4)
	if elapsed>.08:
		var travel := smoothstep(.21,SETTLE,elapsed)
		var dest := resident_position(f.kind,f.slot%Walkers.MAX_VISIBLE)
		var pos := p.lerp(dest,travel)-Vector2(0,16*sin(PI*travel))
		draw_resident(pos,f.kind,2*(time*(1.6+f.slot*.12)+f.slot*4))

# La vuelta al núcleo es solo visual. Se conservan los destinos, las cargas y los turnos.
const REST_DURATION := 2.4
const DOOR := CORE + Vector2(0,14)
var rest_time := 0.0
var nightfall := 0.0
var travelling := false
var returning := false
var traveller := 0

func begin_rest_frame(evening: bool, morning: bool) -> void:
	traveller = 0
	returning = evening
	travelling = evening or (morning and rest_time<REST_DURATION)
	nightfall = 0.0
	if travelling:
		nightfall = smoothstep(0,REST_DURATION,rest_time)
		if morning: nightfall = 1.0-nightfall

func queue_traveller(p: Vector2, kind: int, working := false, walker: Walkers.Walker = null) -> void:
	var delay := fmod(traveller*.19,.94)
	traveller += 1
	var t := smoothstep(delay,delay+1.4,rest_time)
	var outside := 1.0-t if returning else t
	if outside<=0: return
	var ground := DOOR.lerp(p,outside)
	if p.y<CORE.y:
		ground.x += signf(p.x-CORE.x)*sin(outside*PI)*48
	var height := sin(outside*PI)*(12 if kind else 6)
	if kind==0: height += absf(sin(outside*PI*4))*7
	var pos := ground-Vector2(0,height)
	var scale := smoothstep(0,.18,outside)
	layer_at(maxf(CORE.y+1,ground.y+12),draw_traveller.bind(pos,kind,working,scale,walker))

func draw_traveller(pos: Vector2, kind: int, working: bool, scale: float, walker: Walkers.Walker) -> void:
	if walker:
		draw_set_transform(pos.round(),0,Vector2(walker.facing,1)*scale)
		hatchling(rest_time*12,1,0,0,false)
		draw_set_transform(Vector2.ZERO)
		if scale>.6:
			if walker.carrying_fragment: crystal(pos-Vector2(10,8))
			elif walker.task==Walkers.Task.CARRY: orb(pos-Vector2(10,6),5)
	else:
		organism(pos,kind,rest_time*6,working,false,scale)

func draw_sleep_lights() -> void:
	if not travelling: return
	var shade := Color("090e2e",.66*nightfall)
	box(0,0,640,360,shade)
	var breath := .5+.5*sin(rest_time*2)
	halo(CORE-Vector2(0,37),90,FIRE,nightfall*(.25+.17*breath))
	for side in [-1,1]:
		for i in 5:
			var lamp := CORE+Vector2(side*(12+i*4),-4-i*2)
			box(lamp.x,lamp.y,2,4,Color(FIRE,nightfall*(.5+.5*breath)))
	for i in 45:
		var p := Vector2(22+(i*137)%596,52+(i*i*13+i*7)%151)
		var pulse := .5+.5*sin(i*4+rest_time*1.6)
		box(p.x,p.y,2,2,Color(IVORY,pulse*nightfall*.8))
		if pulse>.94: box(p.x-1,p.y+1,4,1,Color(GLOW,nightfall*.7))
