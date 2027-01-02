extends Node3D

const Deck = preload("res://game/godhead/deck.gd")
const Keeper = preload("res://game/godhead/keeper.gd")
const SCREEN := Vector3(0,2.68,0)
const GLASS := Vector2(4.48,2.52)
const FOV := 42.0
const SPEED := 2.8
var camera := Camera3D.new()
var player := Keeper.new()
var watcher := Keeper.new()
var deck := Deck.new()
var monitor := StandardMaterial3D.new()
var clock := 0.0

func _ready() -> void:
	camera.fov = FOV
	add_child(camera)
	add_child(deck)
	monitor.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	monitor.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	deck.build(SCREEN,GLASS,monitor)
	add_child(player)
	player.build()
	player.position = Vector3(1.22,0,2.85)
	player.rotation.y = .77
	add_child(watcher)
	watcher.build(true)
	watcher.position = Vector3(-3.39,0,1.15)
	watcher.rotation.y = .86
	watcher.animate(2.,0.)
	player.animate(0.,0.)
	frame(0.)

func near_console() -> bool:
	return absf(player.position.x)<=2.08 and player.position.z<=2.35

func near_nadir() -> bool:
	return player.position.x>=2.75 and player.position.z<=3.33

func nadir_uv() -> Vector2:
	return camera.unproject_position(Deck.NADIR)/get_viewport().get_visible_rect().size

func walk(direction: Vector2, delta: float) -> void:
	clock += delta
	var step := direction.normalized()*minf(delta,.1)*SPEED
	var pos := player.position
	pos.x = clampf(pos.x+step.x,-4.15,4.15)
	pos.z = clampf(pos.z+step.y,1.42,5.15)
	var away := pos-watcher.position
	if away.length()<1.03: pos = watcher.position+away.normalized()*1.03
	var travel := pos-player.position
	if travel.length_squared()>.000001:
		player.rotation.y = lerp_angle(player.rotation.y,atan2(travel.x,travel.z),1.-exp(-delta*14.))
	player.position = pos
	player.animate(clock,travel.length(),delta)
	watcher.animate(clock+2.,0.)
	deck.animate(clock)
	# El aliado se resguarda tras el labio mineral durante el barrido.
	watcher.rotation.y = lerp_angle(watcher.rotation.y,-1.22 if deck.alert else .86,1.-exp(-delta*3.))
	watcher.body.position.y -= .34*smoothstep(.0,1.,-watcher.rotation.y)
	frame(1.)

func frame(amount: float) -> void:
	# A distancia cero el cristal cubre el encuadre píxel por píxel.
	var close := SCREEN+Vector3.BACK*(GLASS.y*.5/tan(deg_to_rad(FOV)*.5))
	var pos := player.position
	var retreat := maxf(0.,pos.z-2.85)
	var end := Vector3(pos.x*.48,2.95,9.85+retreat*1.03)
	var target := Vector3(pos.x*.26,1.69-retreat*.32,0)
	var arc := sin(PI*amount)
	camera.position = close.lerp(end,amount)+Vector3(.83,.43,0)*arc
	camera.look_at(SCREEN.lerp(target,amount))
	camera.rotate_object_local(Vector3.BACK,-.075*arc)
	deck.floor_mat.set_shader_parameter("hero",Vector2(pos.x,pos.z))
	deck.floor_mat.set_shader_parameter("ally",Vector2(watcher.position.x,watcher.position.z))
	var paused := smoothstep(.56,.78,amount)
	deck.pause_lamp.visible = paused>0.
	deck.pause_lamp.scale = Vector3.ONE*maxf(.01,paused)
