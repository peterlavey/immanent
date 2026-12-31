extends RefCounted

const BYTE_UNITS := ["B","KB","MB","GB","TB","PB","EB"]
const BIRTH_COST := 10
const FIRST_DELIVERIES := 5
const ORB_DATA := 4
const SIGNAL_PERIOD := 10
enum Action { BIRTH, G1, G2 }
enum Kind { WORKSHOP, ROUTER, ARCHIVE, CORE, EXOSCOPE }
const SITES := [Kind.WORKSHOP,Kind.ROUTER,Kind.ARCHIVE,Kind.EXOSCOPE]
const NAMES := ["COMPILADOR","ROUTER","ARCHIVO","NÚCLEO","EXOSCOPIO"]
const COST := [12,24,30,0,0]
const DURATION := [24,32,36,0,1]
const SAMPLES := 3
const G2_RESEARCH := 5
const MAX_LEVEL := 3
const UPGRADE_COST := [40,60,50,30,0]
var levels: Array[int] = [0,0,0,1,1]

var total_orbs := 0
# Los G0 son cuerpos de Bito. Cada fusión crea una identidad individual.
var collectors := 1
var next_identity := 1
var free_g1: Array[int] = []
var free_g2: Array[int] = []
var assigned_g1 := {}
var formed_g1: bool:
	get: return next_identity>1
var cycle_orbs := 0
var cycle_fusions := 0
var cycle_builds: Array[String] = []
var elapsed_seconds := 0
var data := 0 # Bytes enteros
var available: Array[int]:
	get: return [collectors,free_g1.size(),free_g2.size()]
var received_at := 0
var jobs := {}

var powered: bool:
	get: return built(Kind.ROUTER)
var fragment := false
var samples := 0
var research := 0
var g2_unlocked := false

func discovery_pending() -> bool:
	return not g2_unlocked and research==G2_RESEARCH

func unlock_g2() -> void:
	if research==G2_RESEARCH: g2_unlocked = true

# Truncar solo la presentación para no anticipar el siguiente umbral.
static func format_bytes(amount: int) -> String:
	if amount < 1000: return "%d B" % amount
	var unit := 1
	var divisor := 1000
	while unit < BYTE_UNITS.size()-1 and amount >= divisor*1000:
		divisor *= 1000
		unit += 1
	@warning_ignore("integer_division")
	var hundredths := amount / (divisor / 100)
	@warning_ignore("integer_division")
	var value := str(hundredths / 100)
	if hundredths % 100:
		value += (",%02d" % (hundredths % 100)).trim_suffix("0")
	return value + " " + BYTE_UNITS[unit]

func built(kind: int) -> bool:
	return levels[kind]>0

func pending(kind: int) -> bool:
	return jobs.has(kind)

static func effect(kind: int, level: int) -> int:
	match kind:
		Kind.WORKSHOP: return 25*level
		Kind.ROUTER: return ORB_DATA + maxi(0,level-1)
		Kind.CORE: return 1 + 2*(level-1)
	return level

func crystal_value() -> int:
	return effect(Kind.ROUTER,levels[Kind.ROUTER])

func research_points() -> int:
	return levels[Kind.ARCHIVE]

func rate() -> int:
	return effect(Kind.CORE,levels[Kind.CORE]) + 3 * available[1] + 15 * available[2]

func collect(orbs: int) -> void:
	total_orbs += orbs
	cycle_orbs += orbs
	data += orbs*crystal_value()
	if built(Kind.ARCHIVE):
		samples = mini(SAMPLES,samples+orbs)
		research = mini(G2_RESEARCH,research+orbs*research_points())

func build_speed(kind: int) -> float:
	var speed := 1.0 + effect(Kind.WORKSHOP,levels[Kind.WORKSHOP])/100.0
	return speed * (2 if pending(kind) and jobs[kind].has("helper") else 1)

func assist(kind: int) -> bool:
	if not pending(kind) or jobs[kind].has("helper") or free_g1.is_empty(): return false
	jobs[kind].helper = free_g1.pop_back()
	return true

func finish_job(kind: int) -> void:
	if jobs[kind].has("helper"): free_g1.append(jobs[kind].helper)
	jobs.erase(kind)

func can(action: int) -> bool:
	match action:
		Action.BIRTH: return total_orbs >= FIRST_DELIVERIES and data >= BIRTH_COST
		Action.G1: return collectors >= (1 << action)
		Action.G2: return g2_unlocked and free_g1.size() >= (1 << action)
	return false

func act(action: int) -> void:
	if not can(action): return
	match action:
		Action.BIRTH:
			data -= BIRTH_COST
			collectors += 1
		Action.G1, Action.G2:
			if action==Action.G1:
				collectors -= 1 << action
				free_g1.append(next_identity)
			else:
				free_g1.resize(free_g1.size() - (1 << action))
				free_g2.append(next_identity)
			next_identity += 1
			cycle_fusions += 1

static func max_level(kind: int) -> int:
	return 1 if kind==Kind.EXOSCOPE else MAX_LEVEL

func price(kind: int) -> int:
	return UPGRADE_COST[kind]*levels[kind] if built(kind) else COST[kind]

func obstacle(kind: int) -> String:
	if kind<0 or kind>=levels.size(): return "TIPO DESCONOCIDO"
	if pending(kind): return "EN PROCESO"
	if levels[kind]>=max_level(kind): return "NIVEL MÁXIMO"
	if kind in [Kind.ROUTER,Kind.ARCHIVE] and not built(Kind.WORKSHOP): return "REQUIERE COMPILADOR"
	if not formed_g1: return "FORMA TU PRIMER G1"
	if not built(kind) and free_g1.is_empty(): return "FALTA UN G1 LIBRE"
	if data < price(kind): return "FALTAN " + format_bytes(price(kind)-data)
	return ""

func improve(kind: int) -> bool:
	if obstacle(kind) != "": return false
	data -= price(kind)
	if built(kind):
		levels[kind] += 1
		record_build(kind)
	else:
		assigned_g1[kind] = free_g1.pop_back()
		jobs[kind] = {"kind":kind,"left":DURATION[kind],"total":DURATION[kind]}
	return true

func record_build(kind: int) -> void:
	if NAMES[kind] not in cycle_builds: cycle_builds.append(NAMES[kind])

func can_remove(kind: int) -> bool:
	if pending(kind): return true
	if kind==Kind.CORE or not built(kind): return false
	return kind!=Kind.WORKSHOP or (not powered and not built(Kind.ARCHIVE) and not pending(Kind.ROUTER) and not pending(Kind.ARCHIVE))

func refund(kind: int) -> int:
	if pending(kind): return COST[kind]
	var spent: int = COST[kind]
	for level in range(1,levels[kind]): spent += UPGRADE_COST[kind]*level
	return int(spent/2)

func release_g1(kind: int) -> void:
	free_g1.append(assigned_g1[kind])
	assigned_g1.erase(kind)

func remove(kind: int) -> void:
	if not can_remove(kind): return
	data += refund(kind)
	if pending(kind): finish_job(kind)
	if assigned_g1.has(kind): release_g1(kind)
	if kind==Kind.ARCHIVE: samples = 0
	levels[kind] = 0

func tick(reader_ready := true) -> void:
	elapsed_seconds += 1
	data += rate()
	for kind in jobs.keys():
		var job: Dictionary = jobs[kind]
		job.left -= build_speed(kind)
		if job.left <= 0:
			levels[kind] = 1
			record_build(kind)
			finish_job(kind)
			if job.kind!=Kind.ROUTER: release_g1(kind)
	if reader_ready and elapsed_seconds % SIGNAL_PERIOD == 0 and fragment and samples==SAMPLES and built(Kind.ARCHIVE) and available[2] > 0 and not received_at:
		received_at = elapsed_seconds
