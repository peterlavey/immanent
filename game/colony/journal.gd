extends RefCounted

const Colony = preload("res://game/colony/colony.gd")
const K = Colony.Kind
const STEPS := 120
const REWARD := 10
enum Phase { MORNING, ACTIVE, EVENING }
enum Goal { FIRST_ORBS, WORKSHOP, BRANCH, FRAGMENT, ARCHIVE, READ, ORBS }
const TITLES := [
	"LAS CINCO PRIMERAS ENTREGAS",
	"ACTIVAR EL COMPILADOR", "INSTALAR LA BALIZA O EL ARCHIVO",
	"TRAER EL FRAGMENTO VIOLETA", "CALIBRAR EL ARCHIVO",
	"LEER EL RECUERDO", "ENTREGAR TRES ORBES"
]
const OPENING := [
	["ME LLAMO BITO, CREADOR.", "ME TOCÓ ESCRIBIR LA PRIMERA PÁGINA."],
	["ESCRIBÍ QUE AFUERA NO HABÍA NADA.", "CREADOR, ¿VE ESA LUZ ÁMBAR?"],
	["VOY A MINAR LOS DATOS DE CADA ORBE.", "QUIZÁ ENCUENTRE UNA PISTA."]
]
const MORNINGS := [
	["VUELVO A MIRAR HACIA EL BORDE.", "¿DE DÓNDE VENDRÁ EL PRÓXIMO ORBE?"],
	["BUSQUÉ EN LOS ORBES. ME FALTA ALGO.", "¿Y SI ESTÁ EN ESA LUZ VIOLETA?"],
	["¿LLEVAMOS NUESTRA LUZ HASTA LA SUYA?", "¿O APRENDEMOS PRIMERO A LEERLA?"],
	["HE MARCADO SU SITIO EN MI CUADERNO.", "¿PODRÁ UN G0 TRAER ESA LUZ A CASA?"],
	["TENGO EL FRAGMENTO DELANTE.", "NO SÉ LEER LO QUE GUARDA."],
	["ALGO SE REPITE EN EL FRAGMENTO.", "¿QUERRÁ DECIR ALGO?"],
	["DEJÉ ESPACIO PARA OTRA RESPUESTA.", "MIENTRAS TANTO, CUENTO LOS ORBES."]
]

var phase := Phase.MORNING
var goal := Goal.FIRST_ORBS
var entries: Array[Dictionary] = []
var reward := 0
var initial_data := 0
var had_fragment := false
var had_memory := false

func number() -> int:
	return entries.size()+1

func choose(c: Colony) -> Goal:
	if c.total_orbs<Colony.FIRST_DELIVERIES: return Goal.FIRST_ORBS
	if c.received_at: return Goal.ORBS
	if not c.built(K.WORKSHOP): return Goal.WORKSHOP
	if not c.fragment:
		if not c.built(K.BEACON) and not c.built(K.ARCHIVE): return Goal.BRANCH
		return Goal.FRAGMENT
	if c.samples<Colony.SAMPLES: return Goal.ARCHIVE
	return Goal.READ

func achieved(c: Colony) -> bool:
	match goal:
		Goal.FIRST_ORBS: return c.total_orbs>=Colony.FIRST_DELIVERIES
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
		return "ALGUIEN NOS LLAMABA.\nDIJE HOLA BAJITO. POR SI AÚN ESCUCHA."
	if c.fragment and not had_fragment:
		return "EL G0 VOLVIÓ CON EL FRAGMENTO.\nYA PUEDO DIBUJARLO DE CERCA."
	if Colony.NAMES[K.ARCHIVE] in c.daily_builds and c.built(K.ARCHIVE):
		if c.samples==Colony.SAMPLES:
			return "TRES ORBES BASTARON.\nAHORA EL ARCHIVO DISTINGUE LA SEÑAL."
		return "HOY ABRIMOS EL ARCHIVO.\nYA GUARDAMOS %d DE LAS %d MUESTRAS." % [c.samples,Colony.SAMPLES]
	if Colony.NAMES[K.BEACON] in c.daily_builds and c.powered:
		return "EL G1 SE QUEDÓ EN LA BALIZA.\nDESDE ALLÍ NOS ALUMBRA EL CAMINO."
	if goal==Goal.FIRST_ORBS and c.daily_orbs:
		if c.daily_fusions==1 and not c.available[0]:
			return "EMPECÉ A DIBUJARLOS CUANDO ERAN DOS.\nAL LEVANTAR LA VISTA, ERAN UNO."
		if c.total_orbs==c.daily_orbs: return "TACHÉ LA PALABRA NADA.\nEN SU LUGAR DIBUJÉ EL PRIMER ORBE."
	if Colony.NAMES[K.WORKSHOP] in c.daily_builds and c.built(K.WORKSHOP):
		return "EL G1 TERMINÓ EL COMPILADOR.\nYA SÉ CÓMO LLEVAR LA LUZ MÁS LEJOS."
	if not c.jobs.is_empty():
		return "EL G1 SIGUE TRABAJANDO.\nDEJO LA PÁGINA A MEDIAS, COMO ÉL."
	return ""

func dialogue(c: Colony) -> Array:
	if phase==Phase.EVENING:
		var entry: Dictionary = entries.back()
		return [Array(entry.note.split("\n"))] if entry.note else [[entry.title,entry.totals]]
	if number()==1: return OPENING
	if number()==2 and goal==Goal.BRANCH:
		return [["MINÉ LOS DATOS DE LOS ORBES.", "AÚN NO SÉ DE DÓNDE VIENEN."], morning(c)]
	return [morning(c)]

func morning(c: Colony) -> Array:
	if goal==Goal.FIRST_ORBS and number()==1: return OPENING[0]
	if goal==Goal.FRAGMENT and c.powered:
		return ["LA LUZ YA LLEGA HASTA EL FRAGMENTO.", "¿QUIÉN IRÁ A BUSCARLO?"]
	if goal==Goal.ARCHIVE and c.built(K.ARCHIVE):
		return ["EL ARCHIVO NECESITA TRES MUESTRAS.", "LLEVO LA CUENTA EN EL MARGEN. VAN %d." % c.samples]
	if goal==Goal.WORKSHOP and c.pending(K.WORKSHOP):
		return ["EL G1 SIGUE DONDE LO DEJAMOS.", "LE QUEDAN UNOS BITS POR UNIR."]
	return MORNINGS[goal]

func hint(c: Colony) -> String:
	match goal:
		Goal.FIRST_ORBS: return "SIGA AL G0 EN SUS CINCO PRIMERAS ENTREGAS"
		Goal.WORKSHOP:
			if c.pending(K.WORKSHOP): return "COMPILADOR EN PROCESO"
			if c.available[1]: return "INSTALE EL COMPILADOR CON EL G1"
			if c.available[0]==0: return "CREE DOS G0 Y FUSIÓNELOS PARA INSTALAR EL COMPILADOR"
			if c.available[0]==1: return "CREE OTRO G0 Y FUSIONE LA PAREJA PARA INSTALAR EL COMPILADOR"
			return "FUSIONE DOS G0 PARA QUE EL G1 INSTALE EL COMPILADOR"
		Goal.FRAGMENT:
			if not c.powered: return "AMPLÍE LA CÚPULA CON LA BALIZA PARA TRAER EL FRAGMENTO"
		Goal.ARCHIVE: return "CALIBRE EL ARCHIVO CON TRES ENTREGAS DE ORBES"
		Goal.READ:
			if not c.available[2]: return "FUSIONE CUATRO G1 PARA QUE EL G2 LEA EL RECUERDO"
	return TITLES[goal]
