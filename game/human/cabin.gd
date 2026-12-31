extends "res://game/human/geometry.gd"

const M = Finish
const SCREEN := Vector3(0,1.19,-.72)
const HALF_HEIGHT := .45

func build() -> ImageTexture:
	box(Vector3(0,-.125,0),Vector3(12,.25,17),M.DECK)
	box(Vector3(0,6.03,2),Vector3(12,.33,12.6),M.IRON)
	box(Vector3(0,.44,-5.32),Vector3(12,.88,.49),M.HULL)
	box(Vector3(0,.89,-5.18),Vector3(12,.067,.32),M.IRON)
	box(Vector3(0,.95,-5.22),Vector3(12,.015,.06),M.STRIP)
	for side in [-1.,1.]:
		_hull(side)
		_crew(side)
		_instruments(side)
	_airlock()
	_terminal()
	return bake()

func _hull(s: float) -> void:
	box(Vector3(s*5.13,2.92,0),Vector3(.34,6.2,16),M.IRON)
	box(Vector3(s*4.82,.79,0),Vector3(.56,1.58,16),M.HULL)
	for z in [-4.71,-2.62,-.53,1.56,3.65,5.74]:
		box(Vector3(s*4.69,2.94,z),Vector3(.63,5.92,.53),M.HULL)
		box(Vector3(s*4.362,2.43,z),Vector3(.05,2.93,.25),M.IRON)
		box(Vector3(s*4.31,2.65,z),Vector3(.05,1.63,.044),M.ALARM)
		box(Vector3(s*3.79,4.73,z),Vector3(.53,3.51,.56),M.IRON,Vector3(0,0,s*.69))
		box(Vector3(s*3.62,4.57,z+.21),Vector3(.045,2.18,.095),M.STRIP,Vector3(0,0,s*.69))
		for h in [1.25,3.81]:
			box(Vector3(s*4.51,h,z),Vector3(.44,.27,.59),M.COPPER)
	for h in [1.7,1.91,2.11,3.44,3.59,3.74]:
		pipe(Vector3(s*4.76,h,-5.),Vector3(s*4.76,h,6.),.069,M.COPPER if h==1.91 else M.IRON)
	for j in range(7):
		var x := s*(1.52+j*.46)
		box(Vector3(x,5.85,.57),Vector3(.418,.182,9.74),M.HULL)
	for x in [2.46,3.02,3.21]:
		box(Vector3(s*x,5.67,1.64),Vector3(.107,.49,11.31),M.STRIP if x==2.46 else M.COPPER)
	# Dos montantes inclinados y el arco del ventanal.
	for x in [3.19,3.42,4.61]:
		box(Vector3(s*x,3.32,-4.91),Vector3(.16,5.61,.28),M.IRON,Vector3(0,0,-s*.19))
		if x==3.19:
			box(Vector3(s*x,3.32,-4.747),Vector3(.022,5.61,.037),M.DIAL,Vector3(0,0,-s*.19))
		for y in [1.4,3.94]:
			box(Vector3(s*(x+(y-3.32)*.19),y,-4.91),Vector3(.264,.29,.413),M.HULL,Vector3(0,0,-s*.19))
	for i in 5:
		var angle := .093*(i+.5)
		var arc := Vector3(s*9.2*sin(angle),5.94-9.2*(1.-cos(angle)),-4.81)
		box(arc,Vector3(.86,.28,.47),M.HULL,Vector3(0,0,-s*angle))
		box(arc+Vector3(0,-.145,.15),Vector3(.79,.028,.061),M.STRIP,Vector3(0,0,-s*angle))

func _terminal() -> void:
	box(SCREEN-Vector3(0,0,.17),Vector3(1.864,1.14,.29),M.IRON)
	box(SCREEN-Vector3(0,0,.062),Vector3(1.76,1.025,.12),M.HULL)
	box(SCREEN-Vector3(0,0,.04),Vector3(1.6,HALF_HEIGHT*2,.08),M.DISPLAY)
	box(Vector3(0,.343,-.63),Vector3(1.42,.686,.58),M.HULL)
	box(Vector3(0,.216,-.322),Vector3(1.23,.35,.058),M.IRON)
	for j in 8:
		box(Vector3(0,.102+j*.029,-.289),Vector3(1.12,.015,.042),M.HULL)
	box(Vector3(0,.571,-.36),Vector3(2.07,.092,1.07),M.IRON)
	box(Vector3(0,.628,-.262),Vector3(1.87,.037,.514),M.KEYS)
	box(Vector3(0,.563,.188),Vector3(1.99,.019,.026),M.STRIP)
	for i in 3:
		box(SCREEN+Vector3(0,.526+.016*i,-.016),Vector3(.188,.008,.027),M.DIAL)
	for s in [-1.,1.]:
		box(SCREEN+Vector3(.903*s,0,.004),Vector3(.08,1.088,.093),M.CERAMIC)
		box(SCREEN+Vector3(.903*s,0,.054),Vector3(.014,.847,.013),M.STRIP)
		for i in 4:
			var x: float = s*(.54+.087*i)
			pipe(Vector3(x,.62,-.5),Vector3(s*(.85+.114*i),.04,-.89),.033,M.COPPER if i==2 else M.IRON)
		box(Vector3(.812*s,.091,-.43),Vector3(.24,.18,1.24),M.IRON)
		box(Vector3(.812*s,.188,-.43),Vector3(.046,.019,1.16),M.DIAL)
		box(Vector3(.809*s,.11,.195),Vector3(.065,.037,.03),M.ALARM)
	pipe(Vector3(0,.64,-.195),Vector3(0,.708,-.195),.193,M.HULL)
	pipe(Vector3(0,.709,-.195),Vector3(0,.727,-.195),.154,M.BUTTON)

func _crew(s: float) -> void:
	var p := Vector3(2.35*s,0,.014)
	pipe(p,p+Vector3.UP*.49,.327,M.IRON)
	pipe(p,p+Vector3.UP*.086,.584,M.HULL)
	pipe(p+Vector3.UP*.087,p+Vector3.UP*.101,.531,M.STRIP)
	pipe(p+Vector3.UP*.102,p+Vector3.UP*.159,.54,M.IRON)
	box(p+Vector3(0,.5,0),Vector3(.985,.212,1.07),M.SEAT)
	box(p+Vector3(0,.974,.451),Vector3(.91,1.156,.18),M.SEAT,Vector3(.124,0,0))
	box(p+Vector3(0,.971,.554),Vector3(.73,.881,.109),M.IRON,Vector3(.124,0,0))
	for sign_y in [-1.,1.]:
		box(p+Vector3(.346*sign_y,.996,.641),Vector3(.012,.192,.032),M.STRIP,Vector3(.124,0,0))
		box(p+Vector3(.326*sign_y,1.,.619),Vector3(.032,.883,.034),M.COPPER,Vector3(.124,0,0))
		for y in [.69,1.26]:
			box(p+Vector3(.287*sign_y,y,.621+(y-1.)*.124),Vector3(.064,.112,.047),M.CERAMIC)
	pipe(p+Vector3(-.35,1.485,.58),p+Vector3(.35,1.485,.58),.049,M.IRON)
	for i in 8:
		box(p+Vector3(0,.732+i*.035,.596+i*.0045),Vector3(.438,.018,.046),M.HULL)
	for i in 3:
		box(p+Vector3(0,1.28-i*.063,.662),Vector3(.31,.021,.018),M.DIAL)
	# Siluetas desde la espalda. La corona de la singularidad se refleja en las escafandras.
	oval(p+Vector3(0,1.188,0),Vector3(.463,.667,.31),M.SEAT)
	for j in [-1.,1.]:
		oval(p+Vector3(.43*j,1.415,0),Vector3(.229,.237,.235),M.IRON)
		pipe(p+Vector3(.488*j,1.36,0),p+Vector3(.52*j,1.012,-.198),.142,M.SEAT)
		pipe(p+Vector3(.456*j,.574,.432),p+Vector3(.456*j,1.39,.577),.042,M.COPPER)
		box(p+Vector3(.48*j,.887,.207),Vector3(.153,.16,.825),M.IRON)
		box(p+Vector3(.48*j,.904,.628),Vector3(.066,.021,.018),M.ALARM)
		for k in 4:
			var a := p+Vector3(.481*j,1.35-.054*k,-.043-.034*k)
			pipe(a,a+Vector3(0,-.041,-.026),.165,M.IRON if k!=1 else M.COPPER)
		pipe(p+Vector3(.369*j,1.64,.018),p+Vector3(.36*j,1.92,.03),.054,M.IRON)
		pipe(p+Vector3(.303*j,1.925,.013),p+Vector3(.429*j,1.925,.013),.096,M.CERAMIC)
	for i in 4:
		var base := p+Vector3.UP*(1.573+i*.051)
		pipe(base,base+Vector3.UP*.047,.402-i*.021,M.COPPER if i==1 else M.IRON)
	oval(p+Vector3(0,2.,-.021),Vector3(.342,.352,.353),M.HELMET)
	for i in 3:
		var h := 1.93+.044*i
		pipe(p+Vector3(.32*s,h,0),p+Vector3(.365*s,h,0),.016,M.DIAL)

func _instruments(s: float) -> void:
	var here := Vector3(3.14*s,0,-1.21)
	var turn := Vector3(0,-s*.391,0)
	box(here+Vector3(0,.52,0),Vector3(2.81,1.04,.83),M.HULL,turn)
	box(here+Vector3(0,1.04,0),Vector3(3.21,.154,1.15),M.IRON,turn)
	box(here+Vector3(0,1.125,0),Vector3(2.95,.034,1.03),M.KEYS,turn)
	for i in [-1,0,1]:
		var base := here+Basis.from_euler(turn)*Vector3(.996*i,1.54,-.321)
		var tilt := turn+Vector3(-.248,0,0)
		box(base,Vector3(.98,.785,.146),M.IRON,tilt)
		box(base+Basis.from_euler(tilt)*Vector3(0,0,.081),Vector3(.873,.657,.022),M.RADAR if i==0 else M.TELEMETRY,tilt)
	for i in 4:
		var at := Vector3(s*(1.24+i*.94),.381,-3.61)
		box(at,Vector3(.93,.762,1.18),M.IRON)
		box(at+Vector3(0,.342,.60),Vector3(.843,.026,.029),M.ALARM)
	for i in 4:
		var rail := Vector3(s*(1.37+.21*i),.008,2.)
		box(rail,Vector3(.032,.024,6.87),M.STRIP if i==0 else M.IRON)

# El giro completo alrededor de Elian permite ver la parte de popa.
func _airlock() -> void:
	box(Vector3(0,3,7.98),Vector3(10,6,.27),M.HULL)
	for s in [-1.,1.]:
		box(Vector3(s*.78,1.68,7.75),Vector3(1.53,3.36,.26),M.IRON)
		box(Vector3(s*.048,1.68,7.6),Vector3(.039,3.36,.05),M.COPPER)
		box(Vector3(s*1.66,1.5,7.46),Vector3(.47,3.,.62),M.HULL)
		box(Vector3(s*1.49,1.46,7.14),Vector3(.052,2.92,.031),M.STRIP)
		box(Vector3(s*1.22,3.39,7.46),Vector3(.47,1.47,.62),M.HULL,Vector3(0,0,s*.83))
		box(Vector3(s*2.38,1.48,7.65),Vector3(.71,1.36,.31),M.IRON)
		box(Vector3(s*2.38,1.68,7.48),Vector3(.56,.81,.04),M.TELEMETRY)
		for i in 4:
			box(Vector3(s*(2.17+i*.67),2.99,7.57),Vector3(.33,5.96,.44),M.HULL)
			box(Vector3(s*(2.17+i*.67),.38,7.32),Vector3(.23,.033,.09),M.ALARM)
		for y in [1.43,1.59,1.75]:
			box(Vector3(s*.62,y,7.59),Vector3(.35,.032,.038),M.DIAL)
	box(Vector3(0,3.84,7.35),Vector3(1.79,.5,.57),M.IRON)
	box(Vector3(0,3.66,7.05),Vector3(1.11,.051,.047),M.STRIP)
