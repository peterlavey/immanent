extends RefCounted

signal picked_up

const CENTER := Vector2(320,160)
const RADIUS := 178.0
const PROJECTION := Vector2(1,.46)
const EXTENSION := 80.0
const FRAGMENT := Vector2(542,160)
const SAFE_RADIUS := RADIUS-12

static func distance_on_ground(offset: Vector2) -> float:
	return (offset/PROJECTION).length()

class Orb:
	var special := false
	var origin: Vector2
	var destination: Vector2
	var ground: Vector2
	var bend: float
	var duration: float
	var age := 0.0
	var phase: float
	var height := 20.0
	var trail := PackedVector2Array()
	var sample := 0.0
	var entered := false
	var entry := Vector2.ZERO
	var ripple := 0.0

	func drift(dt: float) -> void:
		age += dt
		var t := minf(1,age/duration)
		var ease := t*(2-t)
		ground = origin.lerp(destination,ease)
		ground.y += bend*sin(t*PI)
		ground += Vector2(sin(phase+age*1.7)*4,cos(phase+age*2)*3)
		height = lerpf(32,13,ease)+sin(phase+age*3)*4+sin(t*PI)*8
		sample -= dt
		if sample<=0:
			sample += .065
			trail.append(ground-Vector2(0,height))
			if trail.size()>6: trail.remove_at(0)

const MAX_VISIBLE := 8
const UNLOAD_TIME := .55

enum Task { SEEK, CARRY, UNLOAD }

class Walker:
	var floor_pos := Vector2(320,188)
	var velocity := Vector2.ZERO
	var height := 0.0
	var lift := 0.0
	var squash := 0.0
	var facing := 1
	var phase := 0.0
	var port := Vector2.ZERO
	var retreat := 0.0
	var blink := 0.0
	var stride := 0.0
	var side := 1
	var target: Orb
	var task := Task.SEEK
	var elapsed := 0.0
	var speed := 82.0
	var carrying_fragment := false
	var deliveries := 0

var orbs: Array[Orb] = []
var next_arrival := 0.0
var bodies: Array[Walker] = []
var rng := RandomNumberGenerator.new()
var edge_flash := 0.0
var pointer := Vector2(-100,-100)
var attention := 0.0

var expanded := false
var recovered := false

func scale_x() -> float:
	return 1.0+EXTENSION/RADIUS if expanded else 1.0

func boundary_vector(offset: Vector2) -> Vector2:
	return offset/Vector2(scale_x(),PROJECTION.y)

func limit(offset: Vector2, radius: float) -> Vector2:
	return boundary_vector(offset).limit_length(radius)*Vector2(scale_x(),PROJECTION.y)

func carrier() -> Walker:
	for w in bodies:
		if w.carrying_fragment: return w
	return null

func sync_fragment() -> void:
	var target: Orb
	for o in orbs:
		if o.special: target = o
	if not expanded or recovered:
		if target:
			for w in bodies:
				if w.target==target: w.target=null
			orbs.erase(target)
	elif not target and not carrier():
		target = Orb.new()
		target.special = true
		target.ground = FRAGMENT
		target.height = 12
		target.entered = true
		orbs.push_front(target)

func point_at(point: Vector2) -> void:
	pointer = point
	attention = .8

func spawn_orb(side: int, first := false) -> void:
	var o := Orb.new()
	o.origin = Vector2(CENTER.x+side*342,rng.randf_range(112,226))
	var angle := rng.randf_range(-.82,.88)
	o.destination = CENTER+Vector2(side*cos(angle),sin(angle))*PROJECTION*rng.randf_range(110,150)
	o.phase = rng.randf_range(0,TAU)
	o.bend = rng.randf_range(-30,30)
	o.duration = rng.randf_range(4.6,6.1)
	if first:
		o.origin = Vector2(54,175) if side<0 else Vector2(607,201)
		o.destination = Vector2(195,177) if side<0 else Vector2(445,145)
		o.phase = side*1.3
		o.bend = -23 if side<0 else 15
		o.duration = 2.8 if side<0 else 3.4
	o.drift(0)
	orbs.append(o)

func assign_targets() -> void:
	for o in orbs:
		if not o.entered: continue
		var nearest: Walker
		var best := INF
		for w in bodies:
			if w.target==o:
				nearest = null
				break
			if w.task!=Task.SEEK or w.target or w.retreat>0: continue
			var distance := distance_on_ground(o.ground-w.floor_pos)
			if distance<best:
				best = distance
				nearest = w
		if nearest: nearest.target = o

func update_orbs(dt: float) -> void:
	sync_fragment()
	next_arrival -= dt
	if orbs.size()<bodies.size() and next_arrival<=0:
		spawn_orb(-1 if rng.randf()<.5 else 1)
		next_arrival = rng.randf_range(.35,.9)
	for o in orbs:
		if o.special: continue
		o.drift(dt)
		o.ripple = maxf(0,o.ripple-dt)
		var planar := boundary_vector(o.ground-CENTER).length()
		if not o.entered and planar*planar+o.height*o.height<=RADIUS*RADIUS:
			o.entered = true
			o.entry = o.ground-Vector2(0,o.height)
			o.ripple = .48
	assign_targets()

func sync(count: int, initial := false) -> void:
	while bodies.size() > count:
		bodies.pop_back()
	while bodies.size() < mini(MAX_VISIBLE,count):
		var w := Walker.new()
		w.side = 1 if bodies.size()%2 else -1
		w.facing = w.side
		var lane := bodies.size()/2
		var y: float = [196,169,221,142][lane]
		if w.side>0: y = 364-y
		w.port = Vector2(CENTER.x+w.side*(61+lane%2*10),y)
		w.phase = rng.randf_range(0,TAU)
		w.speed = 88 if w.side<0 else 73
		if initial:
			w.floor_pos = w.port
		else:
			w.velocity = Vector2(w.side*rng.randf_range(95,158),rng.randf_range(22,50))
			w.lift = rng.randf_range(145,180)
		if initial: spawn_orb(w.side,true)
		bodies.append(w)

func tap(point: Vector2) -> bool:
	var jumped := false
	for w in bodies:
		var offset := w.floor_pos - Vector2(0,w.height+12) - point
		if offset.length() < 52 and w.task != Task.UNLOAD:
			jumped = true
			w.lift = 155
			w.velocity.x += 95 * signf(offset.x)
	return jumped

func advance(delta: float, count: int) -> int:
	var delivered := 0
	var left := delta
	while left > .000001:
		var dt := minf(left,1.0/120)
		left -= dt
		attention = maxf(0,attention-dt)
		edge_flash = maxf(0,edge_flash-dt)
		update_orbs(dt)
		for i in range(bodies.size()):
			var w := bodies[i]
			if move(w,dt):
				# Cada figura representa también a los G0 de su turno fuera de pantalla.
				delivered += 1 + (count-1-i)/MAX_VISIBLE
			for j in range(i):
				collide(w,bodies[j])
		for w in bodies:
			var offset := boundary_vector(w.floor_pos-CENTER)
			if offset.length()>SAFE_RADIUS:
				w.floor_pos = CENTER+limit(w.floor_pos-CENTER,SAFE_RADIUS)
				w.velocity = (CENTER-w.floor_pos).normalized()*34
				w.retreat = 1.4
				edge_flash = 1.4
	return delivered

func move(w: Walker, dt: float) -> bool:
	w.retreat = maxf(0,w.retreat-dt)
	w.phase += dt*4
	w.blink -= dt
	if w.blink < 0: w.blink = rng.randf_range(1.6,4.3)
	w.squash = move_toward(w.squash,0,dt*7)
	if w.task == Task.UNLOAD:
		w.elapsed += dt
		if w.elapsed < UNLOAD_TIME: return false
		if not w.carrying_fragment: w.deliveries += 1
		w.speed = rng.randf_range(72,92)
		w.task = Task.SEEK
		w.elapsed = 0
		if w.carrying_fragment:
			recovered = true
			w.carrying_fragment = false
			return false
		return true
	var look := pointer-w.floor_pos
	if w.height == 0 and w.lift == 0:
		var goal := w.port
		if w.target:
			goal = CENTER+limit(w.target.ground-CENTER,SAFE_RADIUS-5)
		var aim := goal-w.floor_pos
		if aim.length()<6:
			if w.target and w.floor_pos.distance_to(w.target.ground)<8 and w.target.height<21:
				w.carrying_fragment = w.target.special
				orbs.erase(w.target)
				w.target = null
				w.task = Task.CARRY
				picked_up.emit()
				w.squash = .7
				w.facing = -w.side
				w.velocity *= .15
				return false
			if w.task==Task.CARRY:
				w.task = Task.UNLOAD
				w.floor_pos = w.port
				w.velocity = Vector2.ZERO
				w.facing = -w.side
				return false
		# Al cambiar de lado, rodear la base del núcleo por delante.
		if (goal.x-CENTER.x)*(w.floor_pos.x-CENTER.x)<0 and absf(w.floor_pos.x-CENTER.x)>=44 and w.floor_pos.y<198:
			aim = Vector2(CENTER.x+signf(w.floor_pos.x-CENTER.x)*44,204)-w.floor_pos
		elif absf(w.floor_pos.x-CENTER.x)<48 and absf(goal.x-CENTER.x)>54 and w.floor_pos.y>180:
			aim = Vector2(CENTER.x+signf(goal.x-CENTER.x)*56,204)-w.floor_pos
		if w.retreat>0:
			aim = w.port-w.floor_pos
		elif attention>0 and look.length()<85:
			aim = look if look.length()>24 else Vector2.ZERO
		if absf(aim.x)>3: w.facing = int(signf(aim.x))
		w.velocity = w.velocity.move_toward((aim*7).limit_length(w.speed),dt*495)
		w.stride += w.velocity.length()*dt*.27
	else:
		w.lift -= 470*dt
		w.height += w.lift*dt
		if w.height <= 0:
			w.height = 0
			w.squash = minf(1,-w.lift/140)
			w.lift = -w.lift*.29 if w.lift < -65 else 0
			w.velocity *= .62
	w.floor_pos += w.velocity*dt
	return false

func collide(a: Walker, b: Walker) -> void:
	if a.task==Task.UNLOAD or b.task==Task.UNLOAD: return
	var gap := a.floor_pos-b.floor_pos
	var dist := gap.length()
	if dist >= 24 or absf(a.height-b.height)>19: return
	var normal := gap/dist if dist>.01 else Vector2.RIGHT
	var correction := normal*(24-dist)*.5
	a.floor_pos += correction
	b.floor_pos -= correction
	var speed := (b.velocity-a.velocity).dot(normal)
	if speed <= 0: return
	a.velocity += normal*speed*.83
	b.velocity -= normal*speed*.83
	if speed>40 and a.height==0:
		a.lift = 64
