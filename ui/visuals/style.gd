extends RefCounted

const DISPLAY = preload("../../assets/power/Cinzel.ttf")
const Forge = preload("../../equipment/forge.gd")
const IVORY := Color("fff1cf")
const GOLD := Color("efc77a")
const INK := Color("10101a")
const MUTED := Color("c2b9b1")
const ABILITIES := ["block","pummel","cleave","execute","slam","wrath","whirlwind","blood_strike","thunder_clap"]
const ALIASES := {"shield_block":"block","shield_slam":"slam","attack_damage":"damage","maximum_health":"health",
	"attack_speed":"speed","critical_chance":"critical","cooldown_reduction":"cooldown","rage_generation":"rage",
	"eclipse":"bloodrage","sword":"dawn","axe":"cleaver","polearm":"spear","weapon":"dawn",
	"crest":"helmet","barbute":"helmet","horns":"regalia","mantle":"shoulders","spikes":"shoulders","wings":"shoulders",
	"cuirass":"chest","obsidian":"chest","kite":"shield","ward":"shield","crimson":"cape","violet":"cape"}
static var textures := {}

static func art(id: String) -> Texture2D:
	if id=="res_cave":
		return preload("../../environments/cave.png")
	if id=="res_boss":
		return preload("../../environments/crypt.png")
	id = id.trim_suffix("_improvement")
	var key: String = ALIASES.get(id,id)
	if not textures.has(key):
		var path := "res://assets/power/"+key+".webp"
		textures[key] = load(path) if ResourceLoader.exists(path) else load("res://assets/power/mystery.webp")
	return textures[key]

static func color(tier: String) -> Color:
	return Color(Forge.COLORS[maxi(0,Forge.TIERS.find(tier))])

static func label(parent: Node,text: String,r: Rect2,points: int,tint := IVORY,display := false) -> Label:
	var node := Label.new()
	parent.add_child(node)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = r.position
	node.size = r.size
	node.text = text
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",points)
	node.add_theme_color_override("font_color",tint)
	node.add_theme_color_override("font_outline_color",Color("130e12e0"))
	node.add_theme_constant_override("outline_size",3)
	if display:
		node.add_theme_font_override("font",DISPLAY)
	return node

static func backdrop(parent: Control,id: String,shade := .5) -> void:
	var bg := TextureRect.new()
	parent.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = art(id)
	bg.modulate = Color(shade,shade,shade)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func box(fill: Color,border: Color,width := 1,radius := 5,glow := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = border
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	b.shadow_size = glow
	b.shadow_color = Color(border,.32)
	return b

static func button(parent: Node,title: String,r: Rect2,callback: Callable) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.position = r.position
	b.size = r.size
	b.text = title
	b.add_theme_stylebox_override("normal",box(Color("1d1922f5"),Color("aa8052")))
	b.add_theme_stylebox_override("hover",box(Color("3a2a27"),GOLD,2,5,4))
	b.add_theme_stylebox_override("pressed",box(Color("473226"),GOLD))
	b.add_theme_color_override("font_color",IVORY)
	b.add_theme_font_size_override("font_size",15)
	b.pressed.connect(callback)
	return b

static func gem(c: CanvasItem,p: Vector2,r: float,hue: Color) -> void:
	var a := p+Vector2.UP*r
	var b := p+Vector2.RIGHT*r*.74
	var d := p+Vector2.DOWN*r
	var e := p+Vector2.LEFT*r*.74
	c.draw_colored_polygon(PackedVector2Array([a,b,d,e]),hue.darkened(.37))
	c.draw_colored_polygon(PackedVector2Array([a,b,p,e]),hue.lightened(.32))
	c.draw_polyline(PackedVector2Array([a,b,d,e,a]),IVORY,.9,true)

# Frames are drawn independently of art, including the setting and corner inlays.
static func frame(c: CanvasItem,r: Rect2,hue: Color,rank: int) -> void:
	var base := hue.darkened(.6)
	c.draw_rect(r,base,false,5)
	c.draw_rect(r.grow(-1),hue,false,1.5)
	c.draw_rect(r.grow(-4),hue.lightened(.41),false,.8)
	var length := minf(13+rank*3,r.size.x*.24)
	for i in 4:
		var x := 1 if i%2==0 else -1
		var y := 1 if i<2 else -1
		var p := Vector2(r.position.x if x==1 else r.end.x,r.position.y if y==1 else r.end.y)
		var a := Vector2(x,0)
		var b := Vector2(0,y)
		c.draw_colored_polygon(PackedVector2Array([p,p+a*length,p+(a+b)*length*.43,p+b*length]),base)
		c.draw_polyline(PackedVector2Array([p+a*length,p,p+b*length]),hue.lightened(.41),2,true)
		c.draw_line(p+a*length,p+b*length,hue,1.4,true)
		if rank>=2:
			gem(c,p+(a+b)*length*.26,length*.22,hue)
		if rank==4:
			c.draw_polyline(PackedVector2Array([p+a*length*1.6,p+(a+b)*length*.61,p+b*length*1.6]),GOLD,1.7,true)

static func press(control: Control) -> void:
	control.pivot_offset = control.size/2
	var t := control.create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(control,"scale",Vector2.ONE*.936,.066)
	t.tween_property(control,"scale",Vector2.ONE,.125)
