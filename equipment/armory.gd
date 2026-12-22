extends RefCounted

const ITEMS := {
	"weapon":["dawn","cleaver","eclipse"],
	"helmet":["crest","barbute","horns"],
	"shoulders":["mantle","spikes","wings"],
	"chest":["cuirass","obsidian"],
	"shield":["kite","ward"],
	"cape":["crimson","violet"]
}
const GOLD := "ffb94e"
const BLUE := "476495"
const DARK := "211e39"
const RUNE := "32ffdc00"
const RUST := "985647"
const SILVER := "c7d7f0"
const O := Vector3.ZERO

static func build(m,slot: String,id: String,s := 1) -> void:
	var magic := id in ["eclipse","horns","wings","obsidian","ward","violet"]
	var metal := "493569" if magic else BLUE
	var trim := "b99ddd" if magic else GOLD
	match slot:
		"weapon":
			m.link("573039",Vector3(0,-.32,0),Vector3(0,.35,0),.056,.056)
			m.gem(trim,Vector3(0,-.32,0),.095,.13,.09)
			if id == "cleaver":
				m.link(RUST,O,Vector3(0,1.22,0),.06,.08)
				for k in [-1,1]:
					m.loft(RUST,O,[[.52,.01,.01,k*.41],[.76,.18,.07,k*.26],[1,.25,.085,k*.21],[1.27,.01,.01,k*.39]],6)
					m.loft(SILVER,O,[[.52,.01,.01,k*.41],[.85,.055,.05,k*.435],[1,.05,.05,k*.45],[1.27,.01,.01,k*.39]],4)
				m.gem(GOLD,Vector3(0,.94,0),.17,.23,.15)
			else:
				for k in [-1,1]:
					m.link(trim,Vector3(0,.21,0),Vector3(.34*k,.32,0),.09,.025)
				m.loft(metal if magic else SILVER,O,[[.22,.11,.07],[.44,.22 if magic else .15,.07],[1.13,.14,.05],[1.46,.002,.002]],4)
				m.gem(trim,Vector3(0,.24,0),.15,.18,.1)
				for k in [-1,1]:
					m.gem(RUNE,Vector3(0,.25,.1*k),.06,.095,.028)
					if magic:
						for j in 4:
							var center := Vector3(0,.49+j*.165,.066*k)
							m.link(RUNE,center+Vector3(-.052,-.057,0),center+Vector3(.052,.057,0),.021,.021)
							m.link(RUNE,center+Vector3(-.052,.057,0),center+Vector3(.052,-.057,0),.021,.021)
							m.link("ad82ef",Vector3(0,.48,0),Vector3(.26*k,.7,0),.095)
		"helmet":
			if id == "barbute":
				metal = RUST
			m.loft(metal,O,[[-.27,.265,.27,0,.035],[.09,.315,.325],[.25,.25,.25],[.34,.04,.05]],10)
			m.loft(trim,O,[[.067,.33,.346],[.12,.32,.334]],10)
			m.loft(DARK,O,[[-.035,.316,.34],[.064,.327,.35]],10)
			m.gem(RUNE,Vector3(0,.022,.343),.24,.039,.037)
			m.gem(trim,Vector3(0,.18,.275),.071,.19,.075)
			for k in [-1,1]:
				m.link(trim,Vector3(k*.066,.01,.34),Vector3(k*.045,-.265,.305),.034,.022)
				if id == "horns":
					m.loft("b299c7",O,[[.08,.12,.105,k*.24],[.24,.095,.08,k*.43],[.42,.054,.045,k*.46],[.59,.001,.001,k*.36]],6)
				elif id == "barbute":
					m.link(RUST,Vector3(.22*k,0,0),Vector3(.36*k,-.39,.06),.136,.045)
			if id == "crest":
				m.loft("bc1e39",O,[[.24,.06,.12],[.45,.09,.24,0,-.1],[.55,.05,.21,0,-.24]],6)
				m.link("82172e",Vector3(0,.44,-.29),Vector3(0,.09,-.72),.14)
			elif magic:
				m.gem(RUNE,Vector3(0,-.1,.343),.024,.14,.02)
		"shoulders":
			for i in range(3 if id == "mantle" else 2):
				var p := Vector3(s*(.055-i*.025),-.18+i*.122,0)
				m.loft(trim,p,[[0,.351,.353],[.046,.36,.36]])
				m.loft(RUST if id == "spikes" else metal,p,[[.045,.361,.36],[.16,.295,.3,-s*.035],[.25,.14,.155,-s*.09]])
			if id == "mantle":
				for j in range(-1,2):
					m.gem(trim,Vector3(j*.137,.134,.34-abs(j)*.04),.026,.036,.027)
			if id != "mantle":
				for i in 3:
					var root := Vector3(s*(.04+i*.117),.135-i*.06,0)
					m.link(trim,root,root+Vector3(s*(.12+i*.07),.36-i*.055,-.14),.106)
				if magic:
					m.gem(RUNE,Vector3(0,.04,.327),.078,.14,.04)
		"chest":
			m.loft(metal,O,[[-.36,.29,.221],[-.13,.39,.29],[.13,.52,.34],[.27,.415,.245]])
			for k in [-1,1]:
				m.link(trim,Vector3(0,-.12,.3),Vector3(k*.39,.17,.18),.04,.066)
			for k in [-1,1]:
				for j in 3:
					m.link(trim,Vector3(.13*k,.036-j*.047,.32),Vector3(k*(.284-.034*j),.072-j*.057,.266),.022,.008)
			m.gem(trim,Vector3(0,.034,.34),.14,.21,.076)
			m.gem(RUNE if magic else "9a233b",Vector3(0,.045,.404),.065,.119,.034)
		"shield":
			for i in 2:
				var f := 1.0-i*.16
				m.loft(trim if i==0 else metal,Vector3(0,0,i*.05),[[-.67*f,.01,.025],[-.28*f,.33*f,.08],[.38*f,.44*f,.106],[.57*f,.04,.04]],6)
			for k in [-1,1]:
				for j in 3:
					m.link(trim,Vector3(k*.066,.104-j*.08,.178),Vector3(k*(.282-j*.048),.303-j*.116,.11),.04,.012)
				m.gem(trim,Vector3(.313*k,.31,.112),.031,.041,.045)
			m.gem(trim,Vector3(0,.03,.17),.16,.36,.056)
			m.gem(RUNE if magic else "a62732",Vector3(0,.06,.22),.09,.15,.035)
		"cape":
			for i in range(-3,4):
				var col := ["67152b","a41b37","ce3741"] if not magic else ["301e51","60337c","89418e"]
				m.loft(col[abs(i)%3],O,[[-1.42+.083*(i%2),.132,.04,i*.176,-.49],[-.88,.15,.066,i*.16,-.33],[-.25,.118,.053,i*.121,-.09],[0,.087,.05,i*.103,0]],4)
