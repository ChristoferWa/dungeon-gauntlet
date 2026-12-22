extends RefCounted

const BONE := "e2c99e"
const DARK := "211626"
const FLESH := "922e46"
const EYE := "ff482600"
const SOUL := "50ffbd00"
const PLATE := "464055"
const O := Vector3.ZERO

static func skull(m,kind: String) -> void:
	var king := kind == "Bone King"
	var hexer := kind == "Grave Hexer"
	if hexer:
		m.loft("48265f",O,[[-.32,.42,.33],[.12,.39,.39],[.37,.24,.25,0,-.08],[.57,.026,.026,0,-.33]])
		for k in [-1,1]:
			m.loft("46265a",O,[[-.73,.198,.175,k*.482],[-.364,.247,.257,k*.485],[-.191,.046,.048,k*.403]])
			m.gem(SOUL,Vector3(k*.48,-.465,.25),.061,.132,.034)
		m.loft(DARK,Vector3(0,0,.19),[[-.28,.26,.22],[.06,.31,.26],[.29,.038,.045]])
	else:
		m.loft(BONE,O,[[-.21,.183,.21,0,.094],[-.06,.312,.27,0,.052],[.16,.33,.31],[.29,.196,.2]])
		m.loft(DARK,Vector3(0,-.186,.226),[[-.094,.171,.12],[.054,.226,.143]])
		for i in range(-2,3):
			m.link(BONE,Vector3(.069*i,-.107,.354-abs(i)*.016),Vector3(.077*i,-.26+abs(i%2)*.06,.372-abs(i)*.016),.043,.022)
	for s in [-1,1]:
		var z := .45 if hexer else .307
		m.gem(DARK,Vector3(.141*s,.04,z),.14,.136,.054)
		m.link(SOUL if hexer or king else EYE,Vector3(.058*s,.014,z+.056),Vector3(.218*s,.087,z+.031),.041,.02)
		if not hexer:
			m.link(BONE,Vector3(.018*s,.075,.36),Vector3(.322*s,.193,.18),.063,.044)
	if kind == "Bonecrawler":
		for k in [-1,1]:
			m.link(BONE,Vector3(.22*k,-.079,.23),Vector3(.27*k,-.376,.397),.074)
			m.link("ae9374",Vector3(.211*k,.186,-.04),Vector3(.373*k,.32,-.32),.112)
	if kind == "Crypt Guard" or king:
		var col := "ebad47" if king else PLATE
		m.loft(col,O,[[.13,.37,.38],[.22,.354,.36],[.35,.17,.19]])
		for i in 8:
			var p := Vector3(sin(i*PI/4),0,cos(i*PI/4))
			if king:
				m.link(col,p*.286+Vector3.UP*.19,p*.39+Vector3.UP*(.74 if i%2==0 else .5),.111)
		if not king:
			for s in [-1,1]:
				m.link(PLATE,Vector3(.28*s,.12,0),Vector3(.39*s,-.32,0),.125,.06)

static func torso(m,kind: String) -> void:
	if kind == "Broodmother":
		m.loft("472353",O,[[-.37,.37,.49,0,-.28],[-.05,.73,.96,0,-.28],[.39,.65,.79,0,-.47],[.64,.24,.36,0,-.58]],10)
		for s in [-1,1]:
			for i in 3:
				m.link("c6548b",Vector3(.42*s,.24,-i*.34),Vector3(.65*s,.84-i*.06,-i*.39),.148)
				m.gem(SOUL,Vector3(.31*s,.51,-i*.27-.25),.112,.105,.15)
	elif kind == "Flesh Hound":
		m.loft(FLESH,O,[[-.32,.24,.58],[.07,.445,.83],[.42,.25,.53,0,.2]])
		for i in 6:
			m.link(BONE,Vector3(0,.255,.53-i*.18),Vector3(0,.85-i*.086,.24-i*.18),.13)
		m.link(FLESH,Vector3(0,.11,-.62),Vector3(0,.66,-1.23),.146)
	else:
		m.loft(BONE,O,[[-.55,.29,.15],[-.44,.34,.18],[-.37,.16,.128]])
		for side in [-1,1]:
			m.link(BONE,Vector3(0,.19,0),Vector3(side*.53,.123,0),.074,.095)
			m.gem(BONE,Vector3(side*.52,.126,0),.137,.151,.142)
		m.link(BONE,Vector3(0,-.43,0),Vector3(0,.36,0),.082,.106)
		for i in 4:
			for s in [-1,1]:
				var elbow := Vector3(s*(.29+i*.034),-.27+i*.125,.023)
				m.link(BONE,Vector3(0,elbow.y+.09,0),elbow,.068,.054)
				m.link(BONE,elbow,Vector3(.05*s,elbow.y-.057,.271),.052,.024)
		if kind == "Grave Hexer" or kind == "Bone King":
			m.loft("52245d",O,[[-1.11,.61,.52,0,-.13],[-.69,.418,.32],[-.25,.285,.23]])
			for s in [-1,1]:
				m.link("c89757",Vector3(0,-.26,.237),Vector3(.22*s,-1.11,.362),.034,.052)

static func maw(m,spider: bool) -> void:
	var col := "261c38" if spider else FLESH
	m.loft(col,O,[[-.28,.26,.29],[-.03,.42,.41],[.26,.37,.31],[.4,.155,.14]])
	m.loft(DARK,Vector3(0,-.136,.264),[[-.224,.23,.234],[.08,.353,.296]])
	for s in [-1,1]:
		for i in range(3 if spider else 1):
			m.gem(SOUL if spider else EYE,Vector3(s*(.107+i*.097),.081+i*.063,.397-i*.065),.075,.079,.061)
		for i in 3:
			var p := Vector3(s*(.12+i*.081),-.045,.529-i*.053)
			m.link(BONE,p,p+Vector3(-s*.04,-.156-i*.071,.04),.073)
		if spider:
			m.link("bc6092",Vector3(s*.31,0,.16),Vector3(s*.46,-.32,.51),.112,.071)
			m.link(BONE,Vector3(s*.46,-.32,.51),Vector3(s*.25,-.46,.63),.081)
		else:
			m.link(FLESH,Vector3(.23*s,.21,0),Vector3(.49*s,.59,-.34),.141)
			m.link(BONE,Vector3(.07*s,.147,.38),Vector3(.45*s,.27,.11),.073,.04)
