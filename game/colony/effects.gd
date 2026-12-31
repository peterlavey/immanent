extends Node

const DROP = preload("res://game/colony/sfx/gota.wav")
const LINK = preload("res://game/colony/sfx/enlace.wav")
const SCALE = preload("res://game/colony/sfx/escala.wav")

var muted := false
var menu := voice(preload("res://game/colony/sfx/clic.wav"), 1.0, -12)
var births: Array[AudioStreamPlayer] = [
	voice(preload("res://game/colony/sfx/g0.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g1.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g2.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g3.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g4.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g5.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g6.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g7.wav"), 1.0, -16),
	voice(preload("res://game/colony/sfx/g8.wav"), 1.0, -16),
]
var jump := voice(DROP, 1.18, -15)
var pickup := voice(DROP, 1.5, -22)
var deposit := voice(LINK, 1.0, -18)
var fragment := voice(SCALE, .8, -12)
var install := voice(LINK, .58, -14)
var complete := voice(SCALE, 1.0, -14)

func voice(sample: AudioStream, pitch: float, gain: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = sample
	player.pitch_scale = pitch
	player.volume_db = gain
	add_child(player)
	return player

func cue(player: AudioStreamPlayer) -> void:
	# Agrupar eventos simultáneos sin cortar la cola de la muestra.
	if not muted and not player.playing:
		player.play()

func click() -> void:
	if not muted: menu.play()

func born(kind: int) -> void:
	if not muted: births[kind].play()

func stop() -> void:
	for player in get_children():
		player.stop()

func toggle() -> void:
	muted = not muted
	if muted: stop()
	else: click()
