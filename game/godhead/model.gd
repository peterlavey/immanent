extends Node3D

const INK := Color("0d1328")
const STEEL := Color("415873")
const TRIM := Color("93a7b4")
const BRASS := Color("c47242")
const LIGHT := Color("8afff3")
const AMBER := Color("ffb253")
var paints := {}

func part(parent: Node3D, mesh: PrimitiveMesh, at: Vector3, color: Color, lit := false) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = at
	var key := Color(color,1.0 if lit else 0.0)
	if not paints.has(key):
		var surface := ShaderMaterial.new()
		surface.shader = preload("res://game/godhead/metal.gdshader")
		surface.set_shader_parameter("paint",color)
		surface.set_shader_parameter("emission",key.a)
		paints[key] = surface
	item.material_override = paints[key]
	parent.add_child(item)
	return item

func block(parent: Node3D, at: Vector3, size: Vector3, color: Color, lit := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(parent,mesh,at,color,lit)

func drum(parent: Node3D, at: Vector3, bottom: float, top: float, height: float, color: Color, sides := 10, lit := false) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return part(parent,mesh,at,color,lit)

func panel(parent: Node3D, at: Vector3, size: Vector2, surface: Material) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = size
	var face := part(parent,mesh,at,INK)
	face.material_override = surface
	return face

func pivot(parent: Node3D, at: Vector3) -> Node3D:
	var anchor := Node3D.new()
	anchor.position = at
	parent.add_child(anchor)
	return anchor
