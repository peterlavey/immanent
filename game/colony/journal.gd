extends RefCounted

const Colony = preload("res://game/colony/colony.gd")
const K = Colony.Kind
const STEPS := 120
const REWARD := 10
enum Phase { MORNING, ACTIVE, EVENING }
enum Goal { WORKSHOP, BRANCH, FRAGMENT, ARCHIVE, READ, ORBS }
const TITLES := [
	"ACTIVAR EL COMPILADOR", "INSTALAR LA BALIZA O EL ARCHIVO",
	"TRAER EL FRAGMENTO VIOLETA", "CALIBRAR EL ARCHIVO",
	"LEER EL RECUERDO", "ENTREGAR TRES ORBES"
]
const HINTS := [
	"AL FUSIONARSE, DOS G0 FORMAN UN G1 CAPAZ DE PROGRAMAR UN NODO.",
	"LA BALIZA EXTIENDE LA CÚPULA. EL ARCHIVO NOS AYUDA A LEER DATOS.",
	"UN G1 SOSTIENE LA BALIZA PARA QUE UN G0 PUEDA LLEGAR AL VIOLETA.",
	"CON TRES ORBES DE LOS G0, EL ARCHIVO APRENDE A DISTINGUIR LA SEÑAL.",
	"CUATRO G1 FUSIONADOS FORMAN UN G2. ÉL SÍ ENTIENDE LA SEÑAL.",
	"CADA ORBE QUE TRAE UN G0 ALIMENTA EL NÚCLEO CON CUATRO BYTES."
]

var phase := Phase.MORNING
var goal := Goal.WORKSHOP
var entries: Array[Dictionary] = []
var reward := 0
var initial_data := 0
var had_fragment := false
var had_memory := false

func number() -> int:
	return entries.size()+1

func choose(c: Colony) -> Goal:
	if c.received_at: return Goal.ORBS
	if not c.built(K.WORKSHOP): return Goal.WORKSHOP
	if not c.fragment:
		if not c.built(K.BEACON) and not c.built(K.ARCHIVE): return Goal.BRANCH
		return Goal.FRAGMENT
	if c.samples<Colony.SAMPLES: return Goal.ARCHIVE
	return Goal.READ

func achieved(c: Colony) -> bool:
	match goal:
		Goal.WORKSHOP: return c.built(K.WORKSHOP)
		Goal.BRANCH: return c.powered or c.built(K.ARCHIVE) or c.fragment
		Goal.FRAGMENT: return c.fragment
		Goal.ARCHIVE: return c.samples==Colony.SAMPLES
		Goal.READ: return c.received_at>0
		Goal.ORBS: return c.daily_orbs>=3
	return false

func confirm(c: Colony) -> void:
	if phase==Phase.EVENING:
		goal = choose(c)
		phase = Phase.MORNING
	elif phase==Phase.MORNING:
		reward = 0
		initial_data = c.data
		had_fragment = c.fragment
		had_memory = c.received_at>0
		c.daily_orbs = 0
		c.daily_fusions = 0
		c.daily_builds.clear()
		phase = Phase.ACTIVE

func check_goal(c: Colony) -> bool:
	if phase!=Phase.ACTIVE or reward>0 or not achieved(c): return false
	reward = REWARD
	c.data += reward
	return true

func close_day(c: Colony) -> void:
	check_goal(c)
	var net := c.data-initial_data
	var change := ("-" if net<0 else "+")+Colony.format_bytes(absi(net))
	var works := "   ".join(c.daily_builds) if c.daily_builds else "NINGUNO"
	entries.append({
		"title": TITLES[goal], "done": reward>0, "reward": reward, "note": remark(c),
		"totals": "ORBES  %d     FUSIONES  %d     BALANCE  %s" % [c.daily_orbs,c.daily_fusions,change],
		"works": "MÓDULOS ACTIVADOS    "+works
	})
	phase = Phase.EVENING

func remark(c: Colony) -> String:
	if c.received_at and not had_memory:
		return "ALGUIEN NOS LLAMABA. DIJE HOLA MUY BAJITO. POR SI AÚN ESCUCHA."
	if c.fragment and not had_fragment:
		return "EL G0 VOLVIÓ CON EL FRAGMENTO. HE REGISTRADO SU LLEGADA."
	if not c.jobs.is_empty():
		var job: Dictionary = c.jobs.values().front()
		return "SIGUE EN CURSO LA INSTALACIÓN DEL MÓDULO %s." % Colony.NAMES[job.kind]
	if Colony.NAMES[K.ARCHIVE] in c.daily_builds and c.built(K.ARCHIVE):
		return "HE VERIFICADO LAS MUESTRAS DEL ARCHIVO. TENEMOS %d DE %d." % [c.samples,Colony.SAMPLES]
	if Colony.NAMES[K.BEACON] in c.daily_builds and c.powered:
		return "LA CÚPULA YA CUBRE EL FRAGMENTO. UN G0 PODRÁ TRAERLO."
	if Colony.NAMES[K.WORKSHOP] in c.daily_builds and c.built(K.WORKSHOP):
		return "HE REVISADO EL COMPILADOR. YA PODEMOS PROGRAMAR LA BALIZA."
	return ""

func hint(c: Colony) -> String:
	if goal==Goal.WORKSHOP:
		if c.pending(K.WORKSHOP): return "EL COMPILADOR SIGUE EN PROCESO. NUESTRO G1 ESTÁ UNIENDO LOS BITS."
		if c.available[1]: return "NUESTRO G1 YA PUEDE INSTALAR EL COMPILADOR EN UN NODO LIBRE."
	if goal==Goal.READ and c.available[2]: return "EL G2 YA ESTÁ ESCUCHANDO. LA PRÓXIMA SEÑAL TRAE UN RECUERDO."
	return HINTS[goal]

func greeting() -> String:
	if number()==1: return "CREADOR, SOY BITO. AL FINAL DE CADA DÍA LE ENTREGARÉ MI INFORME."
	return ""
