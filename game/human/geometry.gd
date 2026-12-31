extends RefCounted

# Volúmenes analíticos del puente. El sombreador recorre la misma jerarquía
# para la visibilidad, los reflejos y las sombras.
# Mismo orden que los materiales de bridge.gdshader.
enum Finish { HULL, IRON, CERAMIC, COPPER, DECK, SEAT, HELMET, STRIP, ALARM, DIAL, DISPLAY, KEYS, RADAR, TELEMETRY, BUTTON }
enum Shape { BOX, OVAL, CYLINDER }

class Part:
	var bounds: AABB
	var center: Vector3
	var radius: Vector3
	var rotation: Quaternion
	var shape: Shape
	var finish: Finish

var parts: Array[Part] = []
var tree: Image
var next := 0

func add(at: Vector3, radius: Vector3, finish: Finish, shape: Shape, rotation: Quaternion) -> void:
	var part := Part.new()
	part.center = at
	part.rotation = rotation
	part.radius = radius
	part.finish = finish
	part.shape = shape
	part.bounds = Transform3D(Basis(rotation),at)*AABB(-radius,2.*radius)
	parts.append(part)

func box(at: Vector3, size: Vector3, finish: Finish, angles := Vector3.ZERO) -> void:
	add(at,size*.5,finish,Shape.BOX,Basis.from_euler(angles).get_rotation_quaternion())

func oval(at: Vector3, radius: Vector3, finish: Finish) -> void:
	add(at,radius,finish,Shape.OVAL,Quaternion.IDENTITY)

func pipe(a: Vector3, b: Vector3, radius: float, finish: Finish) -> void:
	var segment := b-a
	add((a+b)*.5,Vector3(radius,segment.length()*.5,radius),finish,Shape.CYLINDER,Quaternion(Vector3.UP,segment.normalized()))

func _write(index: int, column: int, value: Vector3, w: float) -> void:
	tree.set_pixel(column,index,Color(value.x,value.y,value.z,w))

# Orden en profundidad. Al fallar una caja se salta todo su subárbol.
func _partition(group: Array[Part]) -> void:
	var index := next
	next += 1
	var bounds := group[0].bounds
	for item in group:
		bounds = bounds.merge(item.bounds)
	if group.size()==1:
		var part := group[0]
		_write(index,2,part.center,part.finish)
		_write(index,3,part.radius,part.shape)
		var q := part.rotation
		tree.set_pixel(4,index,Color(q.x,q.y,q.z,q.w))
	else:
		var axis := bounds.get_longest_axis_index()
		group.sort_custom(func(a: Part,b: Part): return a.center[axis]<b.center[axis])
		var mid := group.size()/2
		_partition(group.slice(0,mid))
		_partition(group.slice(mid))
	_write(index,0,bounds.position,next)
	_write(index,1,bounds.end,1. if group.size()==1 else 0.)

func bake() -> ImageTexture:
	tree = Image.create(5,parts.size()*2-1,false,Image.FORMAT_RGBAF)
	_partition(parts)
	return ImageTexture.create_from_image(tree)
