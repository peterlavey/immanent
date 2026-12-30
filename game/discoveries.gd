extends Node

enum World { GENEZI, GODHEAD, HUMAN }
const FILE := "user://descubrimientos.cfg"
var highest := World.GENEZI
var genezi_intro_seen := false
var config := ConfigFile.new()

func _ready() -> void:
	if config.load(FILE) == OK:
		genezi_intro_seen = bool(config.get_value("historia", "intro_genezi", false))
		highest = clampi(int(config.get_value("historia", "mundo", 0)), 0, World.HUMAN) as World

# Called by the campaign on first contact, never by the arcade demo.
func discover(world: World) -> void:
	if world <= highest or world > World.HUMAN:
		return
	highest = world
	_save()

func finish_genezi_intro() -> void:
	if genezi_intro_seen:
		return
	genezi_intro_seen = true
	_save()

func _save() -> void:
	config.set_value("historia", "intro_genezi", genezi_intro_seen)
	config.set_value("historia", "mundo", highest)
	if config.save(FILE) != OK:
		push_warning("No se pudo guardar el descubrimiento.")
