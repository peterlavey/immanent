extends "res://game/godhead/model.gd"

const BODY = preload("res://game/godhead/oru.glb")
var body: Node3D
var drift := 0.
var ally := false

func build(companion := false) -> void:
	ally = companion
	body = BODY.instantiate()
	add_child(body)
	body.scale = Vector3(.85,.74,.73) if ally else Vector3(.93,.9,.85)
	for piece: MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		for i in piece.mesh.get_surface_count():
			var source: StandardMaterial3D = piece.mesh.surface_get_material(i)
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://game/godhead/shell.gdshader")
			mat.set_shader_parameter("paint",source.albedo_color)
			mat.set_shader_parameter("pattern",source.albedo_texture)
			mat.set_shader_parameter("ally",ally)
			mat.set_shader_parameter("tissue","Tissue" in piece.name)
			piece.set_surface_override_material(i,mat)

func animate(clock: float, distance: float, delta := 0.) -> void:
	drift = move_toward(drift,1. if distance>.0001 else 0.,delta*4.)
	body.position.y = (1.08 if ally else 1.21)+.072*sin(clock*2.35)+drift*.095
	body.rotation = Vector3(.095*sin(clock*1.85)-drift*.19,.13*sin(clock*1.26),.055*cos(clock*1.75))
