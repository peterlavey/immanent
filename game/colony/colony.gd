extends RefCounted

const BYTE_UNITS := ["B","KB","MB","GB","TB","PB","EB"]
const BIRTH_COST := 10
const FIRST_DELIVERIES := 5
const ORB_DATA := 4
const SIGNAL_PERIOD := 10
enum Action { BIRTH, G1, G2, BUILD }
enum Kind { WORKSHOP, BEACON, ARCHIVE }
const NAMES := ["COMPILADOR","BALIZA","ARCHIVO"]
const COST := [12,24,30]
const DURATION := [12,20,24]
const SAMPLES := 3
const LOTS := [
	Vector2(-64,-64),Vector2(64,-64),Vector2(128,-32),Vector2(160,0),
	Vector2(128,32),Vector2(64,64),Vector2(-64,64),Vector2(-128,32),
	Vector2(-160,0),Vector2(-128,-32)
]

var total_orbs := 0
var daily_orbs := 0
var daily_fusions := 0
var daily_builds: Array[String] = []
var cycle := 0
var data := 0 # Bytes enteros
var available := [1, 0, 0]
var received_at := 0
var buildings := {}
var jobs := {}

var powered: bool:
	get: return built(Kind.BEACON)
var fragment := false
var samples := 0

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
	return kind in buildings.values()

func pending(kind: int) -> bool:
	for job in jobs.values():
		if job.kind==kind: return true
	return false

func duration(site: int, kind: int) -> int:
	if kind!=Kind.WORKSHOP and built(Kind.WORKSHOP):
		if posmod(site-buildings.find_key(Kind.WORKSHOP),LOTS.size()) in [1,LOTS.size()-1]:
			return DURATION[kind]-6
	return DURATION[kind]

func rate() -> int:
	return 1 + 3 * available[1] + 15 * available[2]

func collect(orbs: int) -> void:
	total_orbs += orbs
	daily_orbs += orbs
	data += orbs*ORB_DATA
	if built(Kind.ARCHIVE): samples = mini(SAMPLES,samples+orbs)
	if built(Kind.WORKSHOP) and not jobs.is_empty():
		var job: Dictionary = jobs.values().front()
		job.left = maxi(1,job.left-orbs)

func can(action: int) -> bool:
	match action:
		Action.BIRTH: return total_orbs >= FIRST_DELIVERIES and data >= BIRTH_COST
		Action.G1, Action.G2: return available[action - 1] >= (1 << action)
		Action.BUILD: return available[1] > 0 or not buildings.is_empty() or not jobs.is_empty()
	return false

func act(action: int) -> void:
	if not can(action): return
	match action:
		Action.BIRTH:
			data -= BIRTH_COST
			available[0] += 1
		Action.G1, Action.G2:
			available[action - 1] -= 1 << action
			available[action] += 1
			daily_fusions += 1

func obstacle(site: int, kind: int) -> String:
	if site < 0 or site >= LOTS.size() or kind < 0 or kind >= COST.size(): return "FUERA DE NODO"
	if buildings.has(site) or jobs.has(site): return "NODO OCUPADO"
	if kind!=Kind.WORKSHOP and not built(Kind.WORKSHOP): return "REQUIERE COMPILADOR"
	if built(kind): return "YA INSTALADO"
	if pending(kind): return "EN PROCESO"
	if available[1] < 1: return "FALTA UN G1 LIBRE"
	if data < COST[kind]: return "FALTAN " + format_bytes(COST[kind]-data)
	return ""

func build(site: int, kind: int) -> bool:
	if obstacle(site,kind) != "": return false
	data -= COST[kind]
	available[1] -= 1
	var work := duration(site,kind)
	jobs[site] = {"kind":kind,"left":work,"total":work}
	return true

func supports_branches(site: int) -> bool:
	return buildings.get(site)==Kind.WORKSHOP and (buildings.size()>1 or not jobs.is_empty())

func remove(site: int) -> void:
	if supports_branches(site): return
	if buildings.get(site)==Kind.BEACON: available[1] += 1
	if buildings.get(site)==Kind.ARCHIVE: samples = 0
	if jobs.has(site):
		data += COST[jobs[site].kind]
		available[1] += 1
		jobs.erase(site)
	elif buildings.has(site):
		data += int(COST[buildings[site]]/2)
		buildings.erase(site)

func tick() -> void:
	cycle += 1
	data += rate()
	for site in jobs.keys():
		var job: Dictionary = jobs[site]
		job.left -= 1
		if job.left == 0:
			daily_builds.append(NAMES[job.kind])
			buildings[site] = job.kind
			jobs.erase(site)
			if job.kind!=Kind.BEACON: available[1] += 1
	if cycle % SIGNAL_PERIOD == 0 and fragment and samples==SAMPLES and built(Kind.ARCHIVE) and available[2] > 0 and not received_at:
		received_at = cycle
