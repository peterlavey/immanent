extends AudioStreamPlayer

# Dos interpretaciones de la misma frase, con un único reloj de audio.
const QUIET = preload("res://game/colony/eco.wav")
const GROOVE = preload("res://game/colony/despertar.wav")
var mix := AudioStreamSynchronized.new()
var intensity := 0.0
var awakened := false
var muted := false
var inside := false
var gain := 0.0

func _ready() -> void:
	mix.stream_count = 2
	mix.set_sync_stream(0,QUIET)
	mix.set_sync_stream(1,GROOVE)
	stream = mix
	_update_mix()

func enter() -> void:
	inside = true
	if not playing:
		play()
	stream_paused = false

func depart() -> void:
	inside = false

func awaken() -> void:
	awakened = true

func toggle() -> void:
	muted = not muted

func _process(delta: float) -> void:
	if stream_paused: return
	if inside and awakened:
		intensity = move_toward(intensity,1.0,delta/3.5)
	var audible := inside and not muted
	gain = move_toward(gain,1.0 if audible else 0.0,delta*(1.0 if audible else 3.0))
	_update_mix()
	if not inside and gain == 0.0:
		stream_paused = true

func _update_mix() -> void:
	var blend := smoothstep(0,1,intensity)
	mix.set_sync_stream_volume(0,linear_to_db(maxf(.00001,1.0-blend)))
	mix.set_sync_stream_volume(1,linear_to_db(maxf(.00001,blend)))
	volume_db = 4.0 + linear_to_db(maxf(.00001,gain))
