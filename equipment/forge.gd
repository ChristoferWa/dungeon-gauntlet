extends RefCounted

const IDS := ["dawn","cleaver","eclipse","flamefang","bloodrage","worldbreaker","deathbringer","spear","eye_of_the_storm","glaive"]
const TIERS := ["common","uncommon","rare","epic","legendary"]
const COLORS := ["bcc2cc","5bef81","53aeff","cc78ff","ffac38"]
const STEEL := "c7d7f0"
const GOLD := "d6a354"
const IRON := "464055"
const SHAFT := "442c2d"

static func family(id: String) -> String:
	if id in ["spear","eye_of_the_storm","glaive"]:
		return "polearm"
	if id in ["cleaver","worldbreaker","deathbringer"]:
		return "axe"
	return "sword"

static func edge(id: String) -> Array[Vector3]:
	match family(id):
		"polearm":
			return [Vector3(0,1.03,0),Vector3(.158 if id!="spear" else 0,1.78,0)]
		"axe":
			var w := .39 if id=="cleaver" else .505
			return [Vector3(w,.53,0),Vector3(w,1.27,0)]
	return [Vector3(0,.27,0),Vector3(0,1.46,0)]

# Each row sets height and the left/right cutting contours. Two raised
# ridges join narrow steel bevels on both faces of the blade.
static func blade(m,rows: Array,metal: String,side := 1) -> void:
	m.metal = .86
	m.smooth = false
	for face in [-1,1]:
		var last: Array[Vector3] = []
		for row in rows:
			var band: Array[Vector3] = []
			for t in [0.0,.13,.5,.87,1.0]:
				var z := .0 if t==0 or t==1 else (.059 if t==.5 else .026)
				band.append(Vector3(lerpf(row[1],row[2],t)*side,row[0],z*face))
			if not last.is_empty():
				for i in 4:
					var rim := i==0 or i==3
					var color := Color("fbffff" if rim else metal)
					m.surface_id = 1 if rim or metal=="6684a3" else 0
					if side*face==1:
						m.face(last[i],band[i],band[i+1],color)
						m.face(last[i],band[i+1],last[i+1],color)
					else:
						m.face(last[i],band[i+1],band[i],color)
						m.face(last[i],last[i+1],band[i+1],color)
			last = band

static func build(m,id: String,tier: int) -> void:
	var type := family(id)
	var trim := GOLD if tier>=2 else STEEL
	var inlay: String = COLORS[tier]
	if tier==4:
		inlay = {"bloodrage":"fa2048","deathbringer":"c05bff","eye_of_the_storm":"47ceff","glaive":"61ff91"}.get(id,"ff7621")
	var rune := inlay+("18" if tier>1 else "ff")
	var base := -.49 if type=="polearm" else -.292
	var top := 1.24 if type=="polearm" else (1.13 if type=="axe" else .276)
	var core := IRON if tier>=3 else "6684a3"
	m.link(SHAFT,Vector3.UP*base,Vector3.UP*top,.042,.049,10)
	for i in 9:
		var y := -.204+i*.049
		m.loft("573039",Vector3.UP*y,[[0,.049,.049],[.032,.053,.053],[.043,.044,.044]],8)
	for y in [base,.216,top-.054]:
		m.loft(trim,Vector3.UP*y,[[0,.051,.051],[.018,.067,.067],[.052,.066,.066],[.063,.051,.051]],10)
	m.gem(trim,Vector3.UP*base,.08,.113,.079)
	var gem_y := .266
	match type:
		"sword":
			var profile := [[.25,-.076,.076],[.36,-.112,.112],[.47,-.091,.091],[1.24,-.064,.064],[1.46,0,0]]
			if id=="flamefang":
				profile = [[.25,-.062,.062],[.42,-.141,.163],[.53,-.075,.114],[.674,-.124,.068],[.76,-.07,.102],[.921,-.052,.143],[1.12,-.073,.115],[1.33,.011,.106],[1.46,.0,.0]]
			elif id=="bloodrage":
				profile = [[.25,-.065,.065],[.458,-.19,.19],[.48,-.104,.104],[.741,-.129,.129],[1.06,-.101,.101],[1.18,-.171,.171],[1.183,-.112,.112],[1.46,0,0]]
			elif id=="eclipse":
				profile = [[.25,-.09,.09],[.39,-.147,.147],[.72,-.083,.083],[1.14,-.143,.143],[1.46,0,0]]
			blade(m,profile,core)
			for k in [-1,1]:
				var mid := Vector3(.218*k,.262,0)
				m.link(trim,Vector3.UP*.261,mid,.066,.038)
				m.link(trim,mid,Vector3(.322*k,.19 if id=="bloodrage" else .365,0),.044)
				if tier>=2:
					m.link(trim,Vector3.UP*.302,Vector3(.196*k,.478,0),.053)
		"axe":
			gem_y = .928
			for k in [-1,1]:
				if id=="deathbringer" and k==-1:
					m.link(IRON,Vector3.UP*.91,Vector3(-.338,1.16,0),.117)
					continue
				var w := .39 if id=="cleaver" else .505
				var notch := .214 if id=="worldbreaker" else .315
				blade(m,[[.53,w,w],[.678,notch,w+.05],[.79,.084,w+.073],[.85,0,w+.08],[1.019,0,w+.075],[1.092,.194,w+.054],[1.187,.315,w+.03],[1.27,w,w]],core,k)
				m.link(trim,Vector3.UP*.931,Vector3(k*.313,.908,0),.074,.039)
				if id=="worldbreaker":
					for j in 3:
						m.link(rune,Vector3(k*.26,.91,.068),Vector3(k*.499,.748+j*.166,.046),.014,.005)
			m.link(trim,Vector3.UP*1.07,Vector3.UP*1.329,.078)
		"polearm":
			gem_y = 1.126
			if id=="spear":
				blade(m,[[1.1,0,0],[1.28,-.132,.132],[1.41,-.119,.119],[1.78,0,0]],core)
				for k in [-1,1]:
					m.link(trim,Vector3.UP*1.128,Vector3(k*.211,1.34,0),.048)
			elif id=="eye_of_the_storm":
				for k in [-1,1]:
					blade(m,[[1.05,0,0],[1.22,0,.172],[1.34,.107,.232],[1.43,.134,.217],[1.78,.158,.158]],core,k)
				m.gem(rune,Vector3.UP*1.38,.078,.115,.076)
			else:
				blade(m,[[1.04,-.048,.026],[1.2,-.08,.14],[1.29,-.149,.209],[1.42,.022,.265],[1.594,.144,.271],[1.78,.158,.158]],core)
				m.link(trim,Vector3.UP*1.102,Vector3(-.214,1.21,0),.071)
	m.gem(trim,Vector3.UP*gem_y,.137,.164,.094)
	for f in [-1,1]:
		m.gem(rune,Vector3(0,gem_y,.094*f),.067,.084,.023)
		if tier>=2:
			var count := tier+1
			for j in count:
				var p := Vector3(0,.501+j*.134,.061*f)
				if type=="axe":
					p = Vector3(.163+j*.049,.946,.066*f)
				if type=="polearm":
					p = Vector3(0,.52+j*.111,.049*f)
				m.gem(rune,p,.023,.048,.009)
		if tier>=3:
			m.link(trim,Vector3.UP*gem_y,Vector3(.159*f,gem_y+.197,0),.046)
