extends RefCounted

# Primer enlace. La producción se liquida antes de los eventos de cada ciclo.
const BREAK_AT := 4
const REPAIR_TIME := 6
const SIGNAL_PERIOD := 10
enum Action { BIRTH, G1, G2, REPAIR, RESERVE }

var cycle := 0
var data := 0
var available := [0, 4, 0]
var offline := false
var remaining := 0
var reserve := -1
var received_at := 0

func rate() -> int:
	return 1 + 1 + (0 if offline else 5) + available[0] + 3 * available[1] + 15 * available[2]

func can(action: int) -> bool:
	match action:
		Action.BIRTH: return data >= 10
		Action.G1, Action.G2: return available[action - 1] >= (1 << action)
		Action.REPAIR: return offline and remaining == 0 and available[1] > 0
		Action.RESERVE: return true
	return false

func act(action: int) -> void:
	if not can(action):
		return
	match action:
		Action.BIRTH:
			data -= 10
			available[0] += 1
		Action.G1, Action.G2:
			available[action - 1] -= 1 << action
			available[action] += 1
		Action.REPAIR: _assign()
		Action.RESERVE: reserve = (reserve + 2) % 6 - 1

	_automate()

func _assign() -> void:
	available[1] -= 1
	remaining = REPAIR_TIME

func _automate() -> void:
	if reserve >= 0 and available[1] > reserve and can(Action.REPAIR):
		_assign()

func tick() -> void:
	cycle += 1
	data += rate()
	if cycle == BREAK_AT:
		offline = true
	if remaining > 0:
		remaining -= 1
		if remaining == 0:
			offline = false
			available[1] += 1
	_automate()
	if cycle % SIGNAL_PERIOD == 0 and not offline and available[2] > 0 and not received_at:
		received_at = cycle
