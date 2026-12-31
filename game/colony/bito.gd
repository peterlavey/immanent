extends AudioStreamPlayer

# El texto, la boca y la voz comparten el mismo reloj de diálogo.
enum Gesture { WRITE, WONDER, EAGER, SOFT }
const RATE := 22050
const VOWELS := "AEIOUÁÉÍÓÚ"
var vowels: Array[AudioStreamWAV] = []
var pages: Array = []
var engineer_pages: Array[int] = []
var reader_pages: Array[int] = []
var reader: bool:
	get: return page in reader_pages
var engineer: bool:
	get: return page in engineer_pages
var page := 0
var letters := 0
var elapsed := 0.0
var next_letter := 0.0
var syllable := -1.0
var audible := true
var resting := false
var lines: Array
var text := ""
var gesture := Gesture.WRITE
var complete: bool:
	get: return letters>=text.length()
var last: bool:
	get: return page==pages.size()-1

func _ready() -> void:
	# Dos resonancias por vocal, con un pequeño deslizamiento de tono.
	for formants in [Vector2(860,1370),Vector2(530,2040),Vector2(330,2480),Vector2(540,970),Vector2(370,800)]:
		vowels.append(vowel(formants))

func vowel(formants: Vector2) -> AudioStreamWAV:
	var data := PackedByteArray()
	var count := roundi(RATE*.115)
	data.resize(count*2)
	var phase := 0.0
	for i in count:
		var t := float(i)/count
		phase += TAU*222.0*(.88+.19*sin(t*PI)+.08*t)/RATE
		var sample := .28*sin(phase)
		for n in range(2,14):
			var freq := 222.0*n
			var low := exp(-pow((freq-formants.x)/210.0,2))
			var high := exp(-pow((freq-formants.y)/260.0,2))
			sample += sin(phase*n)*(.28*low+.12*high)
		var envelope := smoothstep(0,.18,t)*(1.0-smoothstep(.45,1,t))
		data.encode_s16(i*2,roundi(clampf(sample,-1,1)*envelope*28000))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = data
	return clip

func begin(dialogue: Array, spoken_by_g1: Array[int] = [], spoken_by_g2: Array[int] = [], bedtime := false) -> void:
	resting = bedtime
	engineer_pages = spoken_by_g1
	reader_pages = spoken_by_g2
	pages = dialogue
	page = 0
	start_page()

func start_page() -> void:
	stop()
	lines = pages[page]
	text = "\n".join(lines)
	letters = 0
	elapsed = 0
	next_letter = .12
	syllable = -1
	gesture = Gesture.SOFT if resting else Gesture.WRITE

func advance(delta: float) -> void:
	elapsed += delta
	while not complete and elapsed>=next_letter:
		var letter := text[letters]
		letters += 1
		if letter=="\n":
			next_letter += .28
			continue
		if letter in ".,?!":
			next_letter += .16 if letter=="," else .27
			continue
		var line: String = lines[0 if letters<=lines[0].length() else 1]
		if resting or "DIJE HOLA" in line or "LLAMABA" in line:
			gesture = Gesture.SOFT
		elif "¿" in line or "CRISTAL ÁMBAR" in text:
			gesture = Gesture.WONDER
		elif "MINAR" in text or "PISTA" in line or "!" in line or "SEÑAL" in line:
			gesture = Gesture.EAGER
		else:
			gesture = Gesture.WRITE
		next_letter += .055 if reader else .028 if engineer else .045 if gesture==Gesture.SOFT else .032
		var index := VOWELS.find(letter)
		if index<0 or elapsed-syllable<(.15 if engineer else .102) or elapsed-next_letter>.05: continue
		syllable = elapsed
		if not audible: continue
		stream = vowels[index%5]
		var lift := .17 if gesture==Gesture.WONDER else .09 if gesture==Gesture.EAGER else 0.0
		pitch_scale = .94+lift+.09*sin(letters*1.7)-(.14 if gesture==Gesture.SOFT else 0.0)
		if engineer: pitch_scale = .73+.045*sin(letters*1.2)+lift*.4
		if reader: pitch_scale = .84+.035*cos(letters*.4)
		volume_db = -19 if reader or gesture==Gesture.SOFT else -13
		play()

# Solo la última confirmación entrega el control a la colonia.
func confirm() -> bool:
	stop()
	syllable = -1
	if not complete:
		letters = text.length()
	elif not last:
		page += 1
		start_page()
	else:
		return true
	return false
