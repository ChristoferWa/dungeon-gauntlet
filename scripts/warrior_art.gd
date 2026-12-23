extends SceneTree
# Original vector layers. The torso sheets share a 160-unit square and foot line.
# The separate weapon sheet runs diagonally from the hand toward the top right.

const BLUE = "url(#blue)"
const LEATHER = "url(#hide)"
const GOLD = "url(#gold)"
const IRON = "url(#iron)"
const RUBY = "url(#ruby)"
const DARK = "#18132c"

static func shape(path:String, paint:String, line:float = 3.) -> String:
	return '<path d="%s" fill="%s" stroke="#18132c" stroke-width="%s" stroke-linejoin="round"/>' % [path,paint,line]

static func gradient(id:String, light:String, mid:String, shade:String) -> String:
	return '<linearGradient id="%s" x1="0%%" y1="0%%" x2="35%%" y2="100%%"><stop stop-color="#%s"/><stop offset=".44" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient>' % [id,light,mid,shade]

const Designs = preload("res://equipment/designs.gd")
const VIOLET = "url(#violet)"
const ICE = "url(#ice)"
const JADE = "url(#jade)"
const BONE = "url(#bone)"
const BLACK = "url(#black)"
const FIRE = "url(#fire)"
const WHITE = "#fffbe2"
const TILE = 224

func _initialize():
	var atlas := Image.create(9*TILE,9*TILE,false,Image.FORMAT_RGBA8)
	var paths := []
	for id in Designs.catalog():
		var entry:Dictionary = Designs.catalog()[id]
		var key:String = id.trim_prefix(entry.group+"_")
		match entry.group:
			"sword","axe","polearm": paths.append(weapon(entry.group,key,entry.rarity))
			"shield": paths.append(shield(key,entry.rarity))
			"helmet": paths.append(helmet(key,entry.rarity))
			"shoulders": paths.append(shoulder(key,entry.rarity))
			"chest": paths.append(chest(key,entry.rarity))
			"cape": paths.append(cape(key))
	# Far shoulder follows the same style, projected onto the opposite socket.
	for i in range(44,52):
		paths.append('<g transform="translate(152 19) scale(-0.56 0.72)">'+paths[i]+'</g>')
	paths.append(body())
	paths.append(shape("M80 0Q91 69 160 80Q91 91 80 160Q69 91 0 80Q69 69 80 0",WHITE,0))
	paths.append(shape("M80 8L128 80L80 152L32 80ZM80 42L54 80L80 118L106 80Z",WHITE,0))
	for i in paths.size():
		var tile := Image.new()
		if paths[i]=="" or tile.load_svg_from_string(sheet(paths[i]),TILE/480.)!=OK or tile.get_used_rect().size.x<5:
			push_error("Missing design "+str(i))
			quit(1)
			return
		atlas.blit_rect(tile,Rect2i(0,0,TILE,TILE),Vector2i(i%9,i/9)*TILE)
	quit(atlas.save_png("res://ui/cartoon/art/warrior.png"))

static func sheet(paths:String) -> String:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="480" height="480" viewBox="0 0 160 160"><defs>'
	svg += gradient("blue","9abaff","355bd3","171648")
	svg += gradient("hide","f8ae59","a9502b","482032")
	svg += gradient("gold","fffcc7","ffbb30","a34012")
	svg += gradient("iron","ffffff","9bb5d6","36355e")
	svg += gradient("ruby","ff9061","ec233e","5a0e37")
	svg += gradient("violet","ffbaff","9b49e8","291046")
	svg += gradient("ice","ffffff","42faff","095cc7")
	svg += gradient("jade","fbffc0","47d589","0b3547")
	svg += gradient("bone","fffde1","eee0b0","8d5959")
	svg += gradient("black","928ba8","38314d","100c26")
	svg += gradient("fire","fffbbc","ff8a0f","c21413")
	return svg+"</defs>"+paths+"</svg>"

static func body() -> String:
	var art := ""
	# Planted boots, bent knees, quilted tunic and the familiar dark visor.
	art += shape("M60 100L106 101L131 122L124 147L107 145L107 128L87 120L63 134L49 149L30 141L48 117Z",BLUE)
	art += shape("M31 130L57 139L49 153L16 157Q13 148 28 144Z M104 134L129 130L132 143Q149 144 149 155L105 155Z",LEATHER)
	art += shape("M25 146L47 149L20 152Z M117 146L134 145L143 150Z","#ffcf7e",0)
	art += shape("M106 68Q124 66 128 86L140 79L151 97Q116 117 105 93Z",BLUE)
	art += shape("M126 85L143 76Q158 76 156 91L148 102L134 101Z",LEATHER)
	art += shape("M51 111L64 68Q82 55 112 69L107 95L117 111L92 108L83 123L71 111Z",BLUE)
	art += shape("M63 68L75 64L108 96L100 102Z M55 94L108 94L110 103L53 104Z",LEATHER)
	art += shape("M82 94H96V104H82Z",GOLD,2)
	art += shape("M70 67Q48 56 39 85L46 104L61 102L58 88L72 82Z",LEATHER)
	art += shape("M46 81Q49 68 64 71L57 75Z","#ffbd75",0)
	art += shape("M58 62Q43 7 94 9Q132 8 130 49L119 72L86 77Z",LEATHER)
	art += shape("M62 43Q60 8 103 15Q78 16 62 43Z","#ffca78",0)
	art += shape("M76 44Q98 25 128 41L124 60L113 72L87 68Z",DARK)
	art += shape("M84 43L105 51Q93 61 84 43M115 51L125 43Q122 55 115 51","#fffde8",0)
	art += shape("M62 57Q83 68 121 65L111 79L78 74L58 65Z",RUBY,2)
	return art

static func gem(x:int,y:int,size:int,paint:String) -> String:
	return '<g transform="translate(%d %d) scale(%s)">' % [x,y,size/10.] + shape("M0 -12L10 0L0 12L-10 0Z",paint,2)+shape("M0 -9L-6 0H0Z",WHITE,0)+"</g>"

static func crest(x:int,y:int,paint:String) -> String:
	return '<g transform="translate(%d %d)">' % [x,y]+shape("M-24 -10Q-9 -9 0 2Q9 -9 24 -10L16 2L20 1L11 9L0 14L-11 9L-20 1L-16 2Z",GOLD,2)+gem(0,0,9,paint)+"</g>"

static func skull(x:int,y:int,size:float) -> String:
	return '<g transform="translate(%d %d) scale(%s)">' % [x,y,size]+shape("M-14 3Q-24 -18 0 -18Q24 -18 14 3L9 6L7 15H-7L-9 6Z",BONE,2)+shape("M-12 -7L-2 -2Q-10 6 -12 -7M12 -7L2 -2Q10 6 12 -7M0 0L3 6H-3Z",DARK,1)+"</g>"

# Local grip at (0,0), blade along negative Y, then orient for the shared hand pivot.
static func weapon(group:String,key:String,rank:int) -> String:
	var art := '<g transform="translate(18 142) rotate(45)">'
	var rim := LEATHER if rank==0 else (IRON if rank==1 else GOLD)
	var core:String = {"emberblade":FIRE,"soulreaver":VIOLET,"bloodrage":RUBY,"dragonfang":JADE,"infernal":FIRE,"worldbreaker":FIRE,"storm":ICE,"frostbite":ICE,"dawnbringer":GOLD}.get(key,ICE)
	var length := 35 if group=="sword" else 141
	art += shape("M-6 15V-%dH6V15Z" % length,LEATHER if rank<2 else BLACK,4)
	art += shape("M-8 9H8V16L0 20L-8 16Z",rim,3)
	if group!="sword":
		art += shape("M-4 -24V-120L-1 -118V-24Z",GOLD if rank>1 else "#f7b672",0)
		art += shape("M-9 -32H9V-23H-9ZM-9 -100H9V-92H-9Z",rim,3)
	if group=="sword":
		match key:
			"worn_iron": art += shape("M-11 -24V-116L0 -135L11 -117V-81L6 -76L11 -72V-24Z",IRON,4)
			"longsword": art += shape("M-8 -25L-6 -132L0 -162L7 -131L9 -25Z",IRON,4)
			"knight": art += shape("M-14 -26L-18 -46L-13 -50V-129L0 -155L13 -129V-50L18 -46L14 -26Z",IRON,4)
			"crescent": art += shape("M-11 -24Q-43 -91 0 -164Q-10 -98 17 -49L10 -22Z",IRON,4)+shape("M-7 -39Q-31 -81 -7 -134Q-18 -82 4 -46Z",JADE,1)
			"runic": art += shape("M-18 -21L-20 -123L0 -164L20 -123L18 -21Z",IRON,4)+shape("M0 -150L12 -121V-36H-12V-121Z",BLUE,2)
			"frostbite": art += shape("M-10 -21L-25 -64L-15 -59L-23 -106L-11 -97L0 -172L14 -115L10 -70L24 -88L11 -21Z",ICE,4)+shape("M0 -157L6 -106L-6 -61Z",WHITE,0)
			"emberblade": art += shape("M-14 -24C-44 -99 9 -92 0 -170Q23 -142 11 -99L27 -116Q9 -76 19 -28Z",RUBY,4)+shape("M-10 -36Q-24 -68 6 -137Q-2 -86 10 -54L0 -31Z",FIRE,2)
			"soulreaver": art += shape("M-15 -24Q-50 -125 1 -175L-3 -124L13 -138L5 -82L22 -93L12 -24Z",BLACK,4)+shape("M-10 -53Q-29 -98 -7 -143L-9 -97L5 -106Z",VIOLET,1)+skull(0,-50,.85)
			"dawnbringer": art += shape("M-12 -21L-23 -92L-12 -90L0 -176L12 -90L23 -92L12 -21Z",GOLD,4)+shape("M0 -156L12 -68L0 -38L-12 -68Z",WHITE,1)+crest(0,-55,ICE)
			"bloodrage": art += shape("M-18 -22L-30 -77L-21 -69L-24 -127L0 -178L24 -127L21 -69L30 -77L18 -22Z",BLACK,4)+shape("M0 -162L16 -121L10 -55L0 -36L-10 -55L-16 -121Z",RUBY,2)
		if rank<2 and key!="crescent":
			art += shape("M0 -125L6 -106V-40L0 -26Z","#46507e",0)
		if rank==0: art += shape("M-23 -31H23V-20H-23Z",rim,4)
		elif rank==1: art += shape("M-30 -43L0 -31L30 -43L24 -21H-24Z",rim,4)
		else: art += shape("M-34 -58L-11 -38L0 -43L11 -38L34 -58L27 -33L34 -34L17 -19L0 -14L-17 -19L-34 -34L-27 -33Z",GOLD,3)+gem(0,-29,12,core)
		if key in ["runic","bloodrage"]:
			for y in [-115,-91,-67]: art += gem(0,y,6,WHITE if rank==4 else ICE)
	if group=="axe":
		match key:
			"hatchet": art += shape("M-14 -141L30 -144L51 -121L36 -98L19 -116H-14Z",IRON,4)+shape("M7 -137L28 -139L42 -125L34 -115L18 -124H7Z",LEATHER,1)
			"battleaxe": art += shape("M-23 -130L39 -154Q68 -120 39 -79L21 -108L-23 -114Z",IRON,4)+shape("M-8 -127L33 -144Q51 -121 36 -99L19 -116L-8 -118Z",BLACK,2)
			"twins": art += shape("M-42 -154Q0 -112 42 -154Q70 -121 44 -82Q0 -129 -44 -82Q-70 -121 -42 -154Z",IRON,4)+shape("M-35 -137L0 -122L35 -137V-104L0 -116L-35 -104Z",JADE,2)
			"executioner": art += shape("M-28 -132L-14 -146L29 -149L54 -117L40 -54L19 -78L19 -104L-10 -115Z",IRON,4)+shape("M-8 -137L25 -141L40 -116L34 -83L24 -109L-8 -122Z",BLACK,2)
			"frostcleaver": art += shape("M-39 -131L-12 -148L14 -138L28 -157L54 -112L42 -61L32 -94L18 -78L10 -111L-11 -104Z",ICE,4)+shape("M-23 -129L3 -139L35 -110L20 -115L37 -89L0 -112Z",BLUE,2)
			"skullsplitter": art += shape("M-35 -97Q-46 -148 -1 -151L30 -153L54 -105L27 -72L18 -103L-1 -116Z",BONE,4)+shape("M-30 -114L-16 -143L26 -141L40 -105L27 -92L11 -115Z",BLACK,2)+skull(0,-129,1.1)
			"infernal": art += shape("M-46 -144Q-11 -107 0 -171L17 -140L31 -155Q80 -115 27 -54L26 -93L10 -84L5 -111L-41 -96L-23 -120Z",RUBY,4)+shape("M11 -133L31 -144Q59 -114 35 -77L38 -108L24 -98L30 -119Z",FIRE,2)
			"worldbreaker": art += shape("M0 -174L16 -144L38 -150L59 -106L35 -60L27 -88L0 -104L-27 -88L-35 -60L-59 -106L-38 -150L-16 -144Z",BLACK,5)+shape("M-38 -143L-50 -105L-36 -80L-34 -106L-18 -111L-37 -115L-30 -127ZM38 -143L50 -105L36 -80L34 -106L18 -111L37 -115L30 -127Z",FIRE,2)+crest(0,-123,FIRE)
		if key!="skullsplitter": art += gem(0,-123,13 if rank>1 else 8,core if rank>1 else rim)
	if group=="polearm":
		match key:
			"wood": art += shape("M-10 -124L0 -171L11 -139L5 -122Z",BONE,4)
			"pike": art += shape("M0 -184L10 -131L0 -112L-10 -131Z",IRON,4)
			"halberd": art += shape("M0 -180L12 -144L30 -151Q54 -114 22 -83L21 -112L-29 -128L-10 -142Z",IRON,4)+shape("M4 -138L24 -141L30 -116L4 -125Z",BLUE,2)
			"glaive": art += shape("M-10 -105Q-42 -149 5 -180Q-7 -140 26 -108L10 -112L2 -92Z",IRON,4)+shape("M-5 -114Q-24 -137 -4 -166Q-13 -142 10 -111Z",JADE,1)
			"partisan": art += shape("M0 -181L15 -139L11 -119L34 -142L25 -103L0 -89L-25 -103L-34 -142L-11 -119L-15 -139Z",GOLD,4)+shape("M0 -171L8 -137L0 -106L-8 -137Z",IRON,2)
			"soulpiercer": art += shape("M0 -180L8 -125L29 -159L19 -105L0 -89L-19 -105L-29 -159L-8 -125Z",BLACK,4)+gem(0,-119,12,VIOLET)
			"dragonfang": art += shape("M-9 -93Q-49 -140 0 -180L-5 -148L18 -157L9 -126L36 -142L20 -101Z",JADE,4)+shape("M-13 -109Q-31 -136 -6 -165Q-22 -127 1 -116Z",BONE,1)+crest(0,-105,RUBY)
			"storm": art += shape("M0 -183L17 -151L9 -141L33 -145L22 -108L0 -87L-22 -108L-33 -145L-9 -141L-17 -151Z",BLUE,4)+shape("M0 -172L8 -151L-1 -147L3 -135L-11 -151Z",WHITE,1)+crest(0,-110,ICE)+gem(0,-128,15,ICE)
		art += shape("M-11 -116H11V-106H-11Z",rim,3)
		if rank>=2: art += shape("M-6 -100Q-32 -86 -23 -54L-10 -74L-4 -66Z",RUBY if rank==2 else core,3)
	return art+"</g>"

static func shield(key:String,rank:int) -> String:
	var art := ""
	match key:
		"buckler","round":
			art = shape("M9 80A71 71 0 1 0 151 80A71 71 0 1 0 9 80Z",LEATHER if rank==0 else IRON,7)
			art += shape("M22 80A58 58 0 1 0 138 80A58 58 0 1 0 22 80ZM54 29V131M101 27V133",LEATHER,4)
			if rank==1:
				art += shape("M69 13H91V147H69ZM13 69H147V91H13Z",IRON,4)
				for v in [32,128]: art += gem(v,80,7,BLACK)+gem(80,v,7,BLACK)
			art += shape("M59 80A21 21 0 1 0 101 80A21 21 0 1 0 59 80Z",IRON,5)
		"planks":
			art = shape("M23 27L58 17L61 25L97 12L138 24L130 121L83 149L27 121ZM61 25L65 137M97 12L96 137",LEATHER,6)
			art += shape("M18 37L140 31V50L19 55ZM22 98L136 94L135 113L24 118Z",IRON,5)
		"kite":
			art = shape("M15 34L80 8L145 34Q140 120 80 153Q20 120 15 34Z",IRON,7)
			art += shape("M30 43L80 22L131 43Q125 103 80 134Q35 103 30 43Z",JADE,4)
			art += shape("M80 27L95 59L124 48L89 85L80 128L70 85L36 48L65 59Z",IRON,4)
		"tower":
			art = shape("M28 10H132L142 30V132L121 151H39L18 132V30Z",IRON,7)
			art += shape("M34 22H126V123L109 139H51L34 123Z",BLUE,4)
			art += shape("M70 18H90V49H130V68H90L80 137L70 68H30V49H70Z",GOLD,4)+gem(80,60,15,RUBY)
		"lion":
			art = shape("M7 25Q45 35 80 6Q115 35 153 25L132 112L80 154L28 112Z",GOLD,6)
			art += shape("M22 40Q60 41 80 22Q100 41 138 40L118 107L80 139L42 107Z",BLUE,4)
			art += shape("M39 52L67 58L80 38L93 58L121 52L108 77L122 91L101 90L80 122L59 90L38 91L52 77Z",GOLD,4)+shape("M54 68L75 76L66 82ZM106 68L85 76L94 82ZM68 87H92L80 103Z",DARK,1)
		"bone":
			art = shape("M8 10L47 33L80 15L113 33L152 10L131 91L143 97L80 154L17 97L29 91Z",BONE,7)+shape("M25 35L80 49L135 35L117 95L80 132L43 95Z",BLACK,4)
			art += skull(80,73,2.4)+gem(80,42,12,JADE)
		"runic":
			art = shape("M80 5L140 32L151 84L80 155L9 84L20 32Z",IRON,7)+shape("M80 18L128 39L138 81L80 139L22 81L32 39Z",VIOLET,4)
			art += shape("M80 23L107 69L128 53L111 89L80 131L49 89L32 53L53 69Z",BLACK,4)+gem(80,77,26,ICE)+gem(40,49,8,ICE)+gem(120,49,8,ICE)
		"dragonhide":
			art = shape("M3 43L49 24L80 6L111 24L157 43L137 60L151 70L122 96L129 108L80 155L31 108L38 96L9 70L23 60Z",GOLD,6)
			for y in [80,55,30]:
				art += '<g transform="translate(0 %d)">'%y+shape("M21 7L80 -14L139 7L80 58Z",JADE,5)+"</g>"
			art += gem(80,61,23,FIRE)
		"reprisal":
			art = shape("M80 4L109 30L153 14L146 58L132 76L150 69L132 107L80 156L28 107L10 69L28 76L14 58L7 14L51 30Z",GOLD,6)
			art += shape("M80 16L137 41L117 99L80 137L43 99L23 41Z",BLACK,4)+shape("M80 20L95 61L139 33L111 80L136 77L96 99L80 144L64 99L24 77L49 80L21 33L65 61Z",GOLD,3)+gem(80,77,24,FIRE)
			art += gem(40,57,7,ICE)+gem(120,57,7,ICE)
	return art

static func helmet(key:String,rank:int) -> String:
	# Leave the eyes at y=43..55 unobstructed.
	var art := ""
	match key:
		"hood":
			art = shape("M49 66L48 39Q48 6 96 4L115 9L135 40Q88 18 76 48L78 77Z",LEATHER)
			art += shape("M55 54Q61 10 108 12Q76 18 74 34Z",BONE,1)
		"iron":
			art = shape("M50 46Q49 4 91 5Q130 4 135 38L102 34Z",IRON)
			art += shape("M46 40L100 29L137 33V40L101 36L46 48Z",BLACK,2)
		"open":
			art = shape("M51 53Q37 5 93 6Q123 5 135 39L104 33L80 38L73 68L54 64Z",BLACK)
			art += shape("M49 32Q84 7 132 28L138 40L100 34L73 42L62 62Z",IRON,2)+gem(65,40,7,JADE)
		"knight":
			art = shape("M52 56Q40 7 96 6Q136 8 135 42L108 38L79 42L90 71Z",IRON)
			art += shape("M75 5L91 4L111 41L99 39Z",BLACK,2)+shape("M77 50L108 60L131 49L126 68L107 78L79 68ZM91 59V69M101 62V72M114 61V71M121 59V68",IRON,2)
		"horns","wings","skull","spellbreaker":
			var paint := BLUE if rank==2 else BLACK
			art = shape("M50 53Q41 4 94 6Q133 4 136 43L115 38L109 46L78 38L88 71Z",paint)
			art += shape("M52 42Q78 22 108 40L131 29L139 43L123 39L109 48L79 41L84 64L65 51Z",GOLD,2)
			art += shape("M65 26Q71 9 102 11L82 17Z",WHITE,0)
			match key:
				"horns":
					art += shape("M53 45Q14 39 29 3Q36 24 61 24L74 43ZM116 16Q138 23 146 5Q154 30 129 34Z",BONE)
					art += gem(63,36,9,RUBY)
				"wings":
					art += shape("M79 55Q36 51 24 8L50 26L44 4L76 30Z",IRON)+shape("M39 27L69 43L56 22L75 38L74 53Z",GOLD,1)+gem(105,28,10,ICE)
				"skull":
					art += shape("M43 40L26 19L51 23L44 2L83 23L73 53Z",VIOLET)+shape("M77 46L107 61L130 49L124 72L91 73L89 64ZM100 64V73M110 64V73M119 62V72",BONE,2)+skull(93,24,1.05)
				"spellbreaker":
					art += shape("M66 54L24 36L46 34L23 9L62 23L69 2L94 19L108 2L122 22L145 8L133 38L110 42L75 32Z",GOLD)
					art += shape("M43 20L70 30L68 45L53 35L63 36Z",BLUE,2)+gem(107,25,14,ICE)+gem(75,22,7,VIOLET)
					art += shape("M81 54L109 64L129 53L121 71L108 79L89 72Z",BLUE,2)+gem(108,69,6,ICE)
	return art

static func shoulder(key:String,rank:int) -> String:
	var art := ""
	match key:
		"hide": art = shape("M32 79Q49 52 68 67L71 85L42 91Z",LEATHER)+shape("M39 76L54 66L47 75Z",BONE,0)
		"iron": art = shape("M31 84L36 66L59 57L77 71L69 88Z",IRON)+shape("M36 78L71 80L68 90L31 87Z",BLACK,2)
		"steel": art = shape("M26 87Q30 49 59 56Q75 57 78 85Z",IRON)+shape("M25 83Q52 72 80 82V92Q54 83 27 93Z",JADE,2)
		"layered","royal":
			for i in 3:
				art += '<g transform="translate(%d %d)">'%[i*3,-i*9]+shape("M23 93Q34 61 66 77L74 95L48 89Z",BLUE if rank==3 else IRON,2.5)+"</g>"
			if rank==3: art += crest(51,72,RUBY)+gem(51,56,7,ICE)
		"spikes": art = shape("M24 80L12 53L37 62L34 42L53 60L65 41L72 71Z",IRON)+shape("M22 89Q31 44 70 63L82 87L53 79Z",BLUE)+shape("M23 82L55 72L78 80L81 88L55 81L20 92Z",GOLD,2)
		"bone": art = shape("M17 79L29 56L67 53L81 83L64 94L55 79L44 98L36 77L20 94Z",BONE)+skull(50,72,1.23)
		"rage":
			art = shape("M12 89L21 67L4 53L35 55L24 30L54 49L62 32L74 63L85 83L61 86L42 102L41 85Z",GOLD)
			art += shape("M13 57L44 62L33 41L65 62L75 81L49 75L21 85L32 69Z",RUBY,2)+shape("M28 80L43 65L65 69L53 82L39 78Z",BLACK,2)+gem(46,70,8,FIRE)
	return art

static func chest(key:String,rank:int) -> String:
	var art := ""
	match key:
		"vest": art = shape("M61 66L79 67L95 84L106 70L115 75L108 96L62 96Z",LEATHER)+shape("M92 83V95M101 83V95",DARK,2)
		"reinforced": art = shape("M61 65L98 77L114 68L119 87L110 102L65 101Z",LEATHER)+shape("M72 66L85 71L106 99L96 101ZM66 91H111V99H66Z",IRON,2)
		"mail":
			art = shape("M56 69L98 75L114 67L120 85L109 92L116 114L83 119L50 109Z",BLACK)
			for i in 5: art += '<g transform="translate(0 %d)">'%(i*7)+shape("M70 78Q75 87 80 78Q85 87 90 78Q95 87 100 78Q105 87 110 78","none",3).replace("#18132c","#c5cfee")+"</g>"
		"iron": art = shape("M59 65L93 76L116 66L121 88L110 101L73 97Z",IRON)+shape("M78 80L97 87L114 77L99 98Z",BLACK,2)
		"knight","royal","runic","celestial":
			var paint:String = {"knight":IRON,"royal":BLUE,"runic":BLACK,"celestial":VIOLET}[key]
			art = shape("M59 66L95 75L119 65L123 88L109 98L124 118L100 112L88 128L75 109L54 120L65 96Z",paint)
			art += shape("M64 93L94 99L110 92L114 99L94 106L63 100Z",GOLD,2)
			match key:
				"knight": art += shape("M72 70L95 82L115 71L108 88L95 98Z",BLUE,2)+gem(94,87,7,GOLD)
				"royal": art += crest(95,83,RUBY)+shape("M78 104L92 109L102 104L89 124Z",GOLD,2)
				"runic": art += shape("M71 69L95 85L118 69L108 91L94 98L74 90Z",VIOLET,2)+gem(96,84,11,ICE)+gem(89,112,7,VIOLET)
				"celestial": art += shape("M61 62L94 77L127 61L120 79L108 88L119 89L94 103L61 83L79 84Z",GOLD)+gem(96,85,13,ICE)+shape("M64 103L87 111L116 102L88 130Z",GOLD,2)+gem(88,114,6,WHITE)
	return art

static func cape(key:String) -> String:
	match key:
		"torn": return shape("M82 61Q26 65 6 114L27 108L12 134L39 124L34 139L78 103Z",LEATHER)+shape("M13 106L51 80L29 101Z",BONE,0)
		"cloth": return shape("M88 60Q36 54 4 84L16 94Q31 124 6 143Q61 131 88 78Z",RUBY)+shape("M9 83Q27 65 48 69L26 76Z","#ff9f70",0)
		"battle": return shape("M86 63Q44 41 4 63Q26 76 10 111L5 140L63 118Z",JADE)+shape("M7 65L44 57L36 66L14 73ZM5 125L42 114L37 129L5 141Z",IRON,2)
		"royal": return shape("M86 59Q60 25 8 46L22 69L3 83Q28 105 3 151Q61 145 79 86Z",RUBY)+shape("M8 46L40 42L22 53L27 69L7 83L23 107L15 135L47 120L5 150L14 108L3 83L22 67Z",GOLD,2)+gem(28,66,8,GOLD)
		"shadow": return shape("M85 65Q62 19 5 30L30 52L4 55Q26 81 3 100L23 92Q28 120 3 144Q42 145 84 78Z",VIOLET)+shape("M14 37L55 49L28 55L41 68L16 83L24 65L12 58L36 52Z",BLACK,2)+gem(23,60,7,ICE)
	return shape("M87 59C54 24 38 40 4 7Q5 40 27 53L4 45L16 72L3 100L30 88Q27 124 3 152Q72 127 89 83Z",BLUE)+shape("M6 17L47 44L31 48L52 60L19 69L11 51L35 58ZM8 145L18 122L32 119Z",ICE,2)+gem(23,52,10,ICE)+gem(11,83,6,GOLD)
