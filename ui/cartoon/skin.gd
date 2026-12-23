extends RefCounted

const FONT = preload("art/LilitaOne-Regular.ttf")
const INK := Color("100f26")
const PANEL := Color("282544")
const GOLD := Color("ffd16a")
const WHITE := Color("fff3dc")
const MUTED := Color("bcc3eb")
const MINT := Color("68f6b2")
const RED := Color("ff6369")
const TIERS := ["Common","Uncommon","Rare","Epic","Legendary"]
const HUES := [Color("bdc8db"),Color("47e799"),Color("53baff"),Color("cc80ff"),Color("ffb12a")]
const GEAR := ["sword","axe","polearm","helmet","shoulders","chest","shield","cape","bloodstone","hourglass","fortune","dragon_eye","iron_heart","execution_seal","warding_rune","broken_crown"]
const NODES := ["combat","elite","boss","treasure","shop","campfire","event","open","ember_core","war_banner","phoenix_feather","ancient_fang","lock","bloodrage","worldbreaker","storm"]
const PLACES := ["merchant","rest","cover","valley"]
const FACES := [Rect2(0,0,580,570),Rect2(665,0,589,570),Rect2(0,585,627,669),Rect2(632,585,622,669)]
static var cache := {}

static func art(id:String) -> Texture2D:
	if preload("res://equipment/designs.gd").catalog().has(id):
		return preload("warrior.gd").icon(id)
	if cache.has(id):
		return cache[id]
	var t := AtlasTexture.new()
	t.filter_clip = true
	if id in GEAR or id in NODES:
		var i := GEAR.find(id) if id in GEAR else NODES.find(id)
		t.atlas = preload("art/gear.webp") if id in GEAR else preload("art/nodes.webp")
		var cuts := [0,254,507,752,1024] if id in NODES else [0,254,510,764,1024]
		var y:int = i/4
		t.region = Rect2(256*(i%4)+1,cuts[y]+1,254,cuts[y+1]-cuts[y]-2)
	elif id in PLACES:
		var i := PLACES.find(id)
		t.atlas = preload("art/places.webp")
		t.region = Rect2(627*(i%2)+3,627*(i/2)+3,621,621)
	elif id in ["actor4","actor5"]:
		t.atlas = preload("art/beasts.webp")
		t.region = Rect2(2,50,506,436) if id=="actor4" else Rect2(515,19,507,482)
	elif id.begins_with("actor") or id=="portrait":
		t.atlas = preload("art/party.webp")
		t.region = Rect2(243,28,270,270) if id=="portrait" else FACES[int(id[-1])]
	else:
		cache[id] = load("res://ui/cartoon/art/"+id+".webp")
		return cache[id]
	cache[id] = t
	return t

static func put(parent:Node,c:Control,r:Rect2):
	parent.add_child(c)
	c.position = r.position
	c.size = r.size
	if not c is BaseButton and not c is ScrollContainer:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func pic(p,id:String,r:Rect2,stretch:=false) -> TextureRect:
	var c := TextureRect.new()
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.stretch_mode = TextureRect.STRETCH_SCALE if stretch else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c.texture = art(id)
	return put(p,c,r)

static func label(p,s:String,r:Rect2,px:=20,color:=WHITE,body:=false) -> Label:
	var c := Label.new()
	if not body:
		c.add_theme_font_override("font",FONT)
	c.add_theme_font_size_override("font_size",px)
	c.add_theme_color_override("font_color",color)
	c.add_theme_color_override("font_outline_color",INK)
	c.add_theme_constant_override("outline_size",2 if body else 5)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.size = r.size
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.text = s
	return put(p,c,r)

static func box(fill:Color,edge:Color,radius:=14,width:=2,shadow:=0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = edge
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	b.shadow_size = shadow
	b.shadow_color = Color(edge,.42)
	return b

static func panel(p,r:Rect2,fill:=PANEL,edge:=Color("615c86"),radius:=14,width:=2,shadow:=0) -> Panel:
	var c := Panel.new()
	c.add_theme_stylebox_override("panel",box(fill,edge,radius,width,shadow))
	return put(p,c,r)

# A cached, stretchable enamel bevel. Rounded corners stay fixed on tall cards.
static func rim(p,r:Rect2,tint:Color) -> NinePatchRect:
	if not cache.has("rim"):
		var img := Image.create(48,48,false,Image.FORMAT_RGBA8)
		for y in 48:
			for x in 48:
				var u := clampi(x,17,30)
				var v := clampi(y,17,30)
				var d := Vector2(x-u,y-v).length()
				var c := Color.TRANSPARENT
				if d<17 and d>9:
					c = Color("191330") if d>15 or d<10 else (Color.WHITE if d>13 else Color("b497a6"))
					if y>27 and d<=15:
						c = c.darkened(.29)
				img.set_pixel(x,y,c)
		cache.rim = ImageTexture.create_from_image(img)
	var n := NinePatchRect.new()
	n.texture = cache.rim
	n.modulate = tint
	for side in 4:
		n.set_patch_margin(side,18)
	return put(p,n,r)

static func press(c:Control) -> void:
	c.pivot_offset = c.size*.5
	var t := c.create_tween()
	t.tween_property(c,"scale",Vector2.ONE*.91,.06)
	t.tween_property(c,"scale",Vector2.ONE,.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

static func button(p,s:String,r:Rect2,cb:Callable,accent:=false,px:=19) -> Button:
	var b := Button.new()
	b.flat = false
	b.add_theme_font_override("font",FONT)
	b.add_theme_font_size_override("font_size",px)
	b.add_theme_constant_override("outline_size",4)
	b.add_theme_color_override("font_outline_color",Color("512635") if accent else INK)
	var fill := Color("ec8020") if accent else Color("38345b")
	var edge := GOLD if accent else Color("766f9f")
	for state in ["normal","hover","pressed","disabled"]:
		var style := box(fill.lightened(.14) if state=="hover" else fill,edge,15,2)
		style.border_width_bottom = 5
		style.border_color = edge
		b.add_theme_stylebox_override(state,style)
	b.text = s
	if cb.is_valid():
		b.pressed.connect(cb)
	b.button_down.connect(press.bind(b))
	return put(p,b,r)

static func slot(p,id:String,r:Rect2,tier:int,cb:Callable) -> Button:
	var b := button(p,"",r,cb)
	var hue:Color = HUES[tier] if tier>=0 else Color("514e70")
	var style := box(INK.lerp(hue,.17),hue,12,3,5 if tier==4 else 0)
	b.add_theme_stylebox_override("disabled",style)
	b.add_theme_stylebox_override("normal",style)
	if id!="":
		pic(b,id,Rect2(Vector2.ONE*5,r.size-Vector2.ONE*10))
	return b
