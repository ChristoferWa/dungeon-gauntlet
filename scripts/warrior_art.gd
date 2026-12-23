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

func _initialize():
	var atlas := Image.create(1536,2304,false,Image.FORMAT_RGBA8)
	var parts := ["base","helmet","shoulders","chest","cape","shield","sword","axe","polearm"]
	for i in parts.size():
		for rank in range(-1,5):
			if i==0 and rank>=0 or i in [1,2,3,4] and rank<0 or i>=5 and rank>2 and not (i==5 and rank==4):
				continue
			var tile := Image.new()
			if tile.load_svg_from_string(sheet(parts[i],rank),256./480.)!=OK:
				quit(1)
				return
			atlas.blit_rect(tile,Rect2i(0,0,256,256),Vector2i((rank+1)*256,i*256))
	quit(atlas.save_png("res://ui/cartoon/art/warrior.png"))

static func sheet(part:String,rank:int) -> String:
	var svg := '<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="480" height="480" viewBox="0 0 160 160"><defs>'
	svg += gradient("blue","9abaff","355bd3","171648")
	svg += gradient("hide","f8ae59","a9502b","482032")
	svg += gradient("gold","fffcc7","ffbb30","a34012")
	svg += gradient("iron","ffffff","9bb5d6","36355e")
	svg += gradient("ruby","ff9061","ec233e","5a0e37")
	svg += "</defs>"+drawing(part,rank)+"</svg>"
	return svg

static func drawing(part:String, rank:int) -> String:
	var art := ""
	var metal := IRON if rank<2 else BLUE
	var trim := LEATHER if rank<1 else (IRON if rank<2 else GOLD)
	var gem := "#6bfff9" if rank==4 else RUBY
	match part:
		"base":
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
		"cape":
			art += shape("M84 63C42 58 44 104 5 95Q2 125 29 123L4 145Q57 145 86 103Z",RUBY)
			art += shape("M10 100Q36 112 59 85Q36 121 10 100",trim,1)
			if rank>=2: art += shape("M79 61Q20 21 2 80Q28 68 41 83Z",RUBY)
			if rank>=3: art += shape("M9 75L45 62L34 70L56 61L42 77Z",GOLD,1)
			if rank==4: art += shape("M4 88L23 80L16 90Z M8 127L24 123L16 130Z",gem,1)
		"helmet":
			if rank>=2: art += shape("M86 17Q76 -13 21 21Q39 15 38 31Q59 7 80 28Z",RUBY)
			art += shape("M55 60Q39 5 92 5Q134 3 134 44L125 39L110 48L78 39L86 69Z",metal)
			art += shape("M55 46Q78 25 109 43L132 33L134 43L110 49L77 41L85 65L77 67L67 41Z",trim,2)
			art += shape("M65 30Q72 10 99 12L84 17Z","#e4faff",0)
			if rank>=1: art += shape("M83 7Q109 8 113 42L103 39Q99 16 83 7",trim,2)
			if rank>=2: art += shape("M81 56L109 64L128 54L120 71L106 77L85 69Z",metal,2)
			if rank>=3: art += shape("M72 54Q40 52 28 13L67 36L50 12L78 37Z",GOLD,2)
			if rank==4: art += shape("M99 31L106 10L119 29L110 43Z M43 32L67 42L70 48Z",gem,2)
		"shoulders":
			if rank>=2: art += shape("M39 78L23 48L49 59L51 39L67 65Z M117 70L140 51L134 78Z",trim)
			art += shape("M110 68Q125 57 138 77L118 85Z M30 84Q39 44 74 66L79 83L58 93Z",metal)
			art += shape("M30 79Q55 67 77 79L80 90Q60 79 31 88Z",trim,2)
			if rank>=1: art += shape("M42 71L52 61L65 67Z",trim,1)
			if rank>=3: art += shape("M39 81L54 66L69 80L55 96Z",GOLD,2)
			if rank==4: art += shape("M47 80L55 71L61 80L54 89Z M30 56L43 65L39 72Z",gem,1)
		"chest":
			art += shape("M63 68L94 78L115 69L119 89L109 100L73 97Z M71 99L109 100L120 116L94 110L82 122L64 111Z",metal)
			art += shape("M66 70L94 81L116 72L114 79L95 88L70 79Z",trim,2)
			if rank>=1: art += shape("M71 95L107 96L110 101L70 101Z",trim,1)
			if rank>=2: art += shape("M85 86L96 74L105 86L95 99Z",GOLD,2)
			if rank>=3: art += shape("M90 86L96 79L100 86L95 93Z",gem,1)
			if rank==4: art += shape("M79 105L86 110L92 104L85 118Z M102 104L110 105L114 111Z",gem,1)
		"shield":
			if rank<1:
				art += shape("M11 80A69 69 0 1 0 149 80A69 69 0 1 0 11 80",IRON,8)
				art += shape("M23 80A57 57 0 1 0 137 80A57 57 0 1 0 23 80M56 29V131M102 29V131",LEATHER,5)
				art += shape("M64 80A16 16 0 1 0 96 80A16 16 0 1 0 64 80",IRON,5)
				if rank==0: art += shape("M19 54L130 54L136 65H19Z M19 94H136L130 105H24Z",IRON,4)
			else:
				art += shape("M8 32L80 6L152 32Q148 121 80 155Q12 120 8 32Z",trim,7)
				art += shape("M23 42L80 21L137 42Q130 109 80 137Q30 108 23 42Z",BLUE,4)
				if rank==4: art += shape("M0 10L45 37L80 2L114 37L160 10L139 80L80 153L21 80Z",GOLD,5)
				if rank>=2: art += shape("M80 34L92 65L130 51L97 86L80 125L65 86L30 51L68 65Z",GOLD,4)
				if rank==4: art += shape("M80 16L98 67L138 44L80 130L22 44L62 67Z",gem,6)
		"sword","axe","polearm":
			art += shape("M4 141L99 44L112 57L17 156Z",LEATHER,5)
			if part=="sword":
				art += shape("M37 99L123 13L156 4L147 38L62 124Z",IRON,5)
				art += shape("M50 110L150 11L141 36L60 118Z","#62769e",0)
				art += shape("M14 78L49 101L82 142L69 149L9 92Z",trim,5)
			elif part=="axe":
				art += shape("M49 32Q84 47 122 14L145 37Q116 79 135 114Q83 112 49 32Z",IRON,5)
				art += shape("M68 45L122 24L133 39L114 86Z",metal,4)
			else:
				art += shape("M80 58L154 6L107 83L107 61Z",IRON,5)
			if rank==0: art += shape("M36 116L44 107L54 116L45 126Z",IRON,3)
			if rank>=1: art += shape("M30 104L45 99L60 116L54 132Z",GOLD,4)
			if rank>=2: art += shape("M88 61L126 32L98 72Z",BLUE,3)
	return art
