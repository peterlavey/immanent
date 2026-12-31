extends AudioStreamPlayer

# Cuatro interpretaciones de la misma frase, con un único reloj de audio.
const QUIET = preload("res://game/colony/eco.wav")
const GROOVE = preload("res://game/colony/despertar.wav")
const ORBIT = preload("res://game/godhead/orbita.wav")
const VIGIL = preload("res://game/human/vigilia.wav")
var outside := 0.0
var human := 0.0
var void_depth := 0.0
var night := AudioStreamPlayer.new()
var dawn := AudioStreamPlayer.new()
var sleeping := false
var night_gain := 0.0
var theme_gain := 1.0
var dawn_left := 0.0
var mix := AudioStreamSynchronized.new()
var intensity := 0.0
var awakened := false
var muted := false
var inside := false
var gain := 0.0

func _ready() -> void:
	night.stream = preload("res://game/colony/reposo.wav")
	dawn.stream = preload("res://game/colony/alba.wav")
	add_child(night)
	add_child(dawn)
	mix.stream_count = 4
	mix.set_sync_stream(0,QUIET)
	mix.set_sync_stream(1,GROOVE)
	mix.set_sync_stream(2,ORBIT)
	mix.set_sync_stream(3,VIGIL)
	stream = mix
	_update_mix()

func enter() -> void:
	inside = true
	if not playing:
		play()
	stream_paused = false
	night.stream_paused = false
	dawn.stream_paused = false

func rest() -> void:
	sleeping = true
	dawn_left = 0
	dawn.stop()
	night.play()

func sunrise() -> void:
	sleeping = false
	dawn_left = dawn.stream.get_length()
	dawn.play()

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
	dawn_left = maxf(0,dawn_left-delta)
	night_gain = move_toward(night_gain,1.0 if sleeping else 0.0,delta*(1.2 if sleeping else 2.5))
	if not sleeping and night_gain==0 and night.playing: night.stop()
	# El reloj de los cuatro arreglos sigue corriendo bajo la bitácora.
	var theme_target := 0.0 if sleeping else 1.0-smoothstep(0,2.5,dawn_left)
	theme_gain = move_toward(theme_gain,theme_target,delta*1.6)
	var audible := inside and not muted
	gain = move_toward(gain,1.0 if audible else 0.0,delta*(1.0 if audible else 3.0))
	_update_mix()
	if not inside and gain == 0.0:
		stream_paused = true
		night.stream_paused = true
		dawn.stream_paused = true

func _update_mix() -> void:
	var blend := smoothstep(0,1,intensity)
	mix.set_sync_stream_volume(0,linear_to_db(maxf(.00001,(1.0-blend)*(1.-outside))))
	mix.set_sync_stream_volume(1,linear_to_db(maxf(.00001,blend*(1.-outside))))
	mix.set_sync_stream_volume(2,linear_to_db(maxf(.00001,outside*(1.-human))))
	mix.set_sync_stream_volume(3,linear_to_db(maxf(.00001,human)))
	volume_db = 4.0 + linear_to_db(maxf(.00001,gain*theme_gain))-19.*void_depth
	night.volume_db = -13.0 + linear_to_db(maxf(.00001,gain*night_gain))
	dawn.volume_db = -7.0 + linear_to_db(maxf(.00001,gain))
