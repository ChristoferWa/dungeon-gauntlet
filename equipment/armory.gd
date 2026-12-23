extends RefCounted

const ITEMS := {
	"weapon":["dawn","cleaver","eclipse"],
	"helmet":["crest","barbute","horns"],
	"shoulders":["mantle","spikes","wings"],
	"chest":["cuirass","obsidian"],
	"shield":["kite","ward"],
	"cape":["crimson","violet"]
}
const GOLD := "d6a354"
const BLUE := "395377"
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
				m.loft(metal if magic else SILVER,O,[[.22,.077,.044],[.33,.16 if magic else .114,.057],[.5,.117 if magic else .089,.051],[1.181,.081,.037],[1.46,.001,.002]],8)
				for side in [-1,1]:
					m.loft("6684a3",O,[[.28,.032,.006,0,.055*side],[.446,.022,.006,0,.054*side],[1.15,.009,.005,0,.04*side],[1.32,.002,.002,0,.02*side]],4)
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
				metal = "985647"
			m.loft(metal,O,[[-.202,.157,.165,0,.026],[-.148,.183,.192],[.046,.204,.211],[.112,.189,.199],[.178,.151,.167],[.212,.09,.116],[.224,.028,.052]],16)
			m.loft(trim,O,[[.036,.208,.22],[.046,.216,.224],[.068,.208,.219],[.079,.194,.207]],16)
			for k in [-1,1]:
				var cheek := Vector3(.142*k,-.05,.092)
				m.loft(metal,cheek,[[-.176,.04,.05,-.042*k,.037],[-.078,.069,.101],[.069,.066,.094]],10)
				m.link(trim,Vector3(.158*k,.061,.159),Vector3(.077*k,-.215,.191),.02,.011)
				m.link("100f1a",Vector3(0,.004,.217),Vector3(.175*k,.03,.127),.046,.026)
				m.link(RUNE,Vector3(.019*k,.003,.258),Vector3(.148*k,.024,.195),.013,.008)
				for j in 3:
					var v := Vector3(k*(.042+j*.025),-.139,.197-j*.005)
					m.link("121528",v,v+Vector3(k*.009,.069,.009),.007,.009)
				if id=="horns":
					m.loft("b299c7",O,[[.026,.082,.086,k*.144],[.112,.067,.069,k*.25],[.226,.042,.044,k*.305],[.339,.02,.021,k*.29],[.416,.002,.003,k*.245]],10)
				elif id=="barbute":
					m.loft(RUST,O,[[-.277,.026,.057,k*.204],[-.109,.071,.149,k*.181],[.072,.043,.083,k*.169]],10)
			m.loft(trim,Vector3(0,0,.217),[[-.194,.01,.011],[.032,.024,.042],[.083,.049,.036],[.22,.012,.02,0,-.124]],6)
			if id=="crest":
				# Swept, layered horsehair plume
				for j in 5:
					var p := Vector3(.021*(j-2),.198,.014)
					m.loft("ae1930" if j%2 else "77172c",p,[[.01,.028,.057],[.071,.029,.121,0,-.044],[.139,.027,.114,0,-.137],[.163,.015,.059,0,-.163]],8)
					m.loft("8f182b",p,[[-.119-j*.018,.006,.014,.028,-.492],[.026,.025,.054,0,-.404],[.119,.031,.087,0,-.289],[.158,.02,.06,0,-.193]],8)
		"shoulders":
			for i in 3:
				var p := Vector3(s*(.055-i*.028),-.139+i*.108,0)
				var w := .195+i*.021
				m.loft(trim,p,[[0,w,.231],[.014,w+.013,.245],[.033,w,.24]],12)
				m.loft(RUST if id=="spikes" else metal,p,[[.026,w,.239],[.068,w-.017,.221],[.123,w-.067,.184,-s*.032],[.158,.104,.119,-s*.071],[.172,.055,.073,-s*.085]],12)
			for j in [-1,0,1]:
				m.link(trim,Vector3(.102*j,.153,.177),Vector3(.102*j,.153,.224-abs(j)*.025),.017,.014)
			if id!="mantle":
				for j in 3:
					var root := Vector3(s*(.015+j*.086),.198-j*.049,0)
					m.loft(trim,root,[[0,.071,.074],[.109,.052,.045,.086*s,-.023],[.263-j*.045,.003,.004,(.13+j*.051)*s,-.108]],8)
				if magic:
					m.gem(RUNE,Vector3(0,.146,.22),.048,.09,.021)
		"chest":
			for j in 3:
				var w := .236+j*.023
				m.loft(metal,Vector3(0,-.305+j*.078,0),[[0,w,.205],[.022,w+.008,.216],[.102,w-.008,.193]],14)
			m.loft(metal,O,[[-.172,.221,.209],[-.097,.286,.232],[.029,.351,.261],[.133,.37,.242],[.207,.307,.19],[.224,.25,.17]],16)
			for k in [-1,1]:
				for j in 3:
					m.link(trim,Vector3(.053*k,.013-j*.048,.261-j*.01),Vector3(k*(.302-j*.048),.171-j*.079,.148+j*.024),.023,.008)
			m.gem(trim,Vector3(0,.024,.267),.087,.148,.037)
			m.gem(RUNE if magic else "9a233b",Vector3(0,.036,.298),.043,.088,.022)
		"shield":
			for i in 3:
				var f := 1.0-i*.073
				m.loft([trim,DARK,metal][i],Vector3(0,0,i*.022),[[-.542*f,.009,.019],[-.387*f,.157*f,.071],[-.121*f,.293*f,.118],[.209*f,.328*f,.117],[.342*f,.271*f,.096],[.442*f,.054,.041]],12)
			for k in [-1,1]:
				for j in 3:
					m.link(trim,Vector3(k*.046,.083-j*.074,.17),Vector3(k*(.237-j*.039),.255-j*.108,.134),.031,.008)
				for j in 4:
					m.gem(trim,Vector3(k*(.254-.009*j),.206-j*.121,.097),.017,.021,.022)
			m.gem(trim,Vector3(0,0,.188),.103,.294,.037)
			m.gem(RUNE if magic else "a62732",Vector3(0,.046,.218),.056,.127,.024)
		"cape":
			preload("../characters/mantle.gd").weave(m,magic)
