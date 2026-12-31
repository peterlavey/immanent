extends RefCounted

const Colony = preload("res://game/colony/colony.gd")
const K = Colony.Kind
const SECONDS_PER_CYCLE := 120
const FIRST_DUSK := SECONDS_PER_CYCLE-5
const REWARD := 10
enum Phase { MORNING, ACTIVE, LESSON, ARRIVAL, DISCOVERY, WELCOME, DUSK, EVENING }
enum Goal { FIRST_ORBS, WORKSHOP, BRANCH, FRAGMENT, ARCHIVE, READ, ORBS }
const TITLES := [
	"LAS CINCO PRIMERAS ENTREGAS",
	"ACTIVAR EL COMPILADOR", "INSTALAR EL ROUTER O EL ARCHIVO",
	"TRAER EL FRAGMENTO VIOLETA", "CALIBRAR EL ARCHIVO",
	"LEER EL RECUERDO", "ENTREGAR TRES CRISTALES"
]
const OPENING := [
	["ME LLAMO BITO, CREADOR.", "¿VE ESE G0 JUNTO AL NÚCLEO? SOY YO."],
	["CREADOR, ¿VE ESE CRISTAL ÁMBAR?", "VIENE DE MÁS ALLÁ DE LA CÚPULA."],
	["VOY A MINAR LOS DATOS QUE GUARDA.", "QUIZÁ ME DIGAN QUÉ HAY AHÍ FUERA."]
]
const DUSK := [
	["CREADOR, ESTÁ POR TERMINAR", "EL PRIMER CICLO DEL PROCESADOR."],
	["UN CICLO ES UN DÍA PARA NOSOTROS.", "¿YA PASÓ UN DÍA ENTERO?"],
	["DORMIMOS DENTRO DEL NÚCLEO.", "LE DEJO MI BITÁCORA ABIERTA."]
]
const FIRST_FUSION := [
	["¡CINCO CRISTALES! CREE OTRO G0.", "ASÍ VERÉ POR DOS CUERPOS A LA VEZ."],
	["SI FUSIONA DOS G0, NACERÁ UN G1.", "ÉL SABRÁ MEJORAR EL NÚCLEO."],
	["¡YA QUIERO ENSEÑARLE MI CUADERNO!", "¿QUÉ SERÁ LO PRIMERO QUE ME DIRÁ?"]
]
const ARRIVAL := [
	["¿SIEMPRE SE NACE A ESA VELOCIDAD?", "YO HABRÍA PUESTO UN FRENO."],
	["¡HOLA! SOY BITO.", "¿QUÉ TE PARECE NUESTRO NÚCLEO?"],
	["BONITO. ¿Y ESAS HOJAS EN BLANCO?", "TE HAS SALTADO MEDIA LIBRETA."],
	["SON PARA NUESTROS HERMANOS.", "¿CREES QUE ALGUNO SABRÁ LEER LA LUZ?"],
	["BUSQUEMOS A ESE HERMANO.", "PRIMERO, COMPILADOR. LUEGO, ARCHIVO."]
]
const DISCOVERY := [
	["BITO, ¿AÚN GUARDAS ESAS HOJAS?", "YA SÉ CÓMO FORMAR UN G2."],
	["¿EL HERMANO QUE SABRÁ LEER LA LUZ?", "LE GUARDÉ LA PÁGINA JUNTO A LA MÍA."],
	["HARÁN FALTA CUATRO G1 LIBRES.", "YO LE HARÉ UN LÁPIZ A SU MEDIDA."]
]
const WELCOME := [
	["HOLA, HERMANO. ESTA PÁGINA ES TUYA.", "¿QUIERES QUE TE AYUDE A ESCRIBIR?"],
	["¿CUÁNTO TIEMPO LLEVA EN BLANCO?"],
	["DESDE QUE ESTABA SOLO. MIRA,", "EL INGENIERO TE HIZO UN LÁPIZ."],
	["ENTONCES YA DICE ALGO.", "ME ESTABAN ESPERANDO."]
]
const MORNINGS := [
	["VUELVO A MIRAR HACIA EL BORDE.", "¿DE DÓNDE VENDRÁ EL PRÓXIMO CRISTAL?"],
	["BUSQUÉ EN CADA CRISTAL. FALTA ALGO.", "¿Y SI ESTÁ EN ESA LUZ VIOLETA?"],
	["¿LLEVAMOS NUESTRA LUZ HASTA LA SUYA?", "¿O APRENDEMOS PRIMERO A LEERLA?"],
	["HE MARCADO SU SITIO EN MI CUADERNO.", "¿PODRÉ TRAER ESA LUZ EN UN G0?"],
	["TENGO EL FRAGMENTO DELANTE.", "NO SÉ LEER LO QUE GUARDA."],
	["ALGO SE REPITE EN EL FRAGMENTO.", "¿QUERRÁ DECIR ALGO?"],
	["DEJÉ ESPACIO PARA OTRA RESPUESTA.", "MIENTRAS, CUENTO LOS CRISTALES."]
]

var phase := Phase.MORNING
var goal := Goal.FIRST_ORBS
var entries: Array[Dictionary] = []
var reward := 0
var initial_data := 0
var had_fragment := false
var had_memory := false
var lesson_at_dawn := false

func number() -> int:
	return entries.size()

func choose(c: Colony) -> Goal:
	if c.total_orbs<Colony.FIRST_DELIVERIES: return Goal.FIRST_ORBS
	if c.received_at: return Goal.ORBS
	if not c.built(K.WORKSHOP): return Goal.WORKSHOP
	if not c.fragment:
		if not c.built(K.ROUTER) and not c.built(K.ARCHIVE): return Goal.BRANCH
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
		Goal.ORBS: return c.cycle_orbs>=3
	return false

func confirm(c: Colony) -> void:
	if phase==Phase.DISCOVERY:
		c.unlock_g2()
		phase = Phase.ACTIVE
	elif phase in [Phase.LESSON,Phase.ARRIVAL,Phase.WELCOME,Phase.DUSK]:
		phase = Phase.ACTIVE
	elif phase==Phase.EVENING:
		goal = choose(c)
		phase = Phase.MORNING
	elif phase==Phase.MORNING:
		lesson_at_dawn = false
		reward = 0
		initial_data = c.data
		had_fragment = c.fragment
		had_memory = c.received_at>0
		c.cycle_orbs = 0
		c.cycle_fusions = 0
		c.cycle_builds.clear()
		phase = Phase.ACTIVE

func check_goal(c: Colony) -> bool:
	if phase!=Phase.ACTIVE or reward>0 or not achieved(c): return false
	reward = REWARD
	c.data += reward
	if goal==Goal.FIRST_ORBS: phase = Phase.LESSON
	return true

func close_cycle(c: Colony) -> void:
	check_goal(c)
	lesson_at_dawn = phase==Phase.LESSON
	var net := c.data-initial_data
	var change := ("-" if net<0 else "+")+Colony.format_bytes(absi(net))
	var changes: Array[String] = []
	for module in c.cycle_builds:
		var level := c.levels[Colony.NAMES.find(module)]
		changes.append(module+" "+str(level) if level else module+" -")
	var works := "  ".join(changes) if changes else "NINGUNO"
	entries.append({
		"title": TITLES[goal], "done": reward>0, "reward": reward, "note": remark(c),
		"totals": "CRISTALES  %d     FUSIONES  %d     BALANCE  %s" % [c.cycle_orbs,c.cycle_fusions,change],
		"works": "MÓDULOS    "+works
	})
	phase = Phase.EVENING

func remark(c: Colony) -> String:
	if c.received_at and not had_memory:
		return "ALGUIEN NOS LLAMABA.\nDIJE HOLA BAJITO. POR SI AÚN ESCUCHA."
	if c.fragment and not had_fragment:
		return "VOLVÍ CON EL FRAGMENTO EN MI G0.\nYA PUEDO DIBUJARLO DE CERCA."
	if Colony.NAMES[K.ARCHIVE] in c.cycle_builds and c.built(K.ARCHIVE):
		if c.samples==Colony.SAMPLES:
			return "TRES CRISTALES BASTARON.\nAHORA EL ARCHIVO DISTINGUE LA SEÑAL."
		return "ABRIMOS EL ARCHIVO EN ESTE CICLO.\nYA GUARDAMOS %d DE LAS %d MUESTRAS." % [c.samples,Colony.SAMPLES]
	if Colony.NAMES[K.ROUTER] in c.cycle_builds and c.powered:
		return "UN G1 SE QUEDÓ EN EL ROUTER.\nDESDE ALLÍ ME ALUMBRA EL CAMINO."
	if goal==Goal.FIRST_ORBS and c.cycle_orbs:
		if c.formed_g1:
			return "LE ENSEÑÉ MI CUADERNO AL G1.\nME CORRIGIÓ LA PRIMERA PÁGINA."
		if c.total_orbs==c.cycle_orbs: return "DIBUJÉ EL PRIMER CRISTAL.\n¡Y DENTRO CABÍAN CUATRO BYTES!"
	if Colony.NAMES[K.WORKSHOP] in c.cycle_builds and c.built(K.WORKSHOP):
		return "EL G1 TERMINÓ EL COMPILADOR.\nYA SÉ CÓMO LLEVAR LA LUZ MÁS LEJOS."
	if not c.jobs.is_empty():
		return "EL G1 SIGUE TRABAJANDO.\nDEJO LA PÁGINA A MEDIAS."
	return ""

func dialogue(c: Colony) -> Array:
	if phase==Phase.DUSK: return DUSK
	if phase==Phase.EVENING:
		var entry: Dictionary = entries.back()
		return [Array(entry.note.split("\n"))] if entry.note else [[entry.title,entry.totals]]
	if phase==Phase.LESSON or lesson_at_dawn: return FIRST_FUSION
	if number()==0: return OPENING
	if number()==1:
		return [["¡BUENOS DÍAS, CREADOR!", "EL NÚCLEO NOS DESPERTÓ A TODOS."], morning(c)]
	return [morning(c)]

func morning(c: Colony) -> Array:
	if goal==Goal.FIRST_ORBS and number()==0: return OPENING[0]
	if goal==Goal.FRAGMENT and c.powered:
		return ["LA LUZ YA LLEGA HASTA EL FRAGMENTO.", "PUEDO IR A BUSCARLO CON UN G0."]
	if goal==Goal.ARCHIVE and c.built(K.ARCHIVE):
		return ["EL ARCHIVO NECESITA TRES MUESTRAS.", "LLEVO LA CUENTA EN EL MARGEN. VAN %d." % c.samples]
	if goal==Goal.WORKSHOP and c.pending(K.WORKSHOP):
		return ["EL G1 SIGUE CON LA OBRA.", "DICE QUE LE FALTAN UNOS BITS."]
	return MORNINGS[goal]

func hint(c: Colony) -> String:
	match goal:
		Goal.FIRST_ORBS: return "SÍGAME EN MIS CINCO PRIMERAS ENTREGAS"
		Goal.WORKSHOP:
			if c.pending(K.WORKSHOP): return "COMPILADOR EN PROCESO"
			if c.available[1]: return "INSTALE EL COMPILADOR CON EL G1"
			if c.available[0]==0: return "CREE DOS G0 Y FUSIÓNELOS PARA INSTALAR EL COMPILADOR"
			if c.available[0]==1: return "CREE OTRO G0 Y FUSIONE LA PAREJA PARA INSTALAR EL COMPILADOR"
			return "FUSIONE DOS G0 PARA QUE EL G1 INSTALE EL COMPILADOR"
		Goal.FRAGMENT:
			if not c.powered: return "AMPLÍE LA CÚPULA CON EL ROUTER PARA TRAER EL FRAGMENTO"
		Goal.ARCHIVE: return "CALIBRE EL ARCHIVO CON TRES ENTREGAS DE CRISTALES"
		Goal.READ:
			if not c.g2_unlocked: return "INVESTIGUE EN EL ARCHIVO. REÚNA 5 PI CON LOS CRISTALES"
			if not c.available[2]: return "FUSIONE CUATRO G1 PARA QUE EL G2 LEA EL RECUERDO"
	return TITLES[goal]
