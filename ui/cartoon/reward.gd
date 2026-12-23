extends BaseButton
const S = preload("skin.gd")
signal selected(id:String)
var key:String
var rank:int
var sparkle := 0.

func _init() -> void:
	custom_minimum_size = Vector2(140,310)
	set_process(false)

func configure(offer:Dictionary) -> void:
	key = offer.id
	rank = S.TIERS.find(offer.rarity.capitalize()) if offer.rarity is String else int(offer.rarity)
	rank = clampi(rank,0,4)
	var stat:String = offer.get("stat","")
	if offer.has("value"):
		stat = "+%d" % offer.value + ("%" if key in ["armor","cooldown"] else "")
	var hue:Color = S.HUES[rank]
	var r := Rect2(Vector2.ZERO,size)
	S.panel(self,r,S.INK.lerp(hue,.13),hue,18,3,4+rank*2)
	S.rim(self,r,hue)
	S.label(self,S.TIERS[rank].to_upper(),Rect2(4,12,size.x-8,20),15,hue)
	var icon := S.pic(self,offer.get("art",key),Rect2(10,38,size.x-20,121))
	S.label(self,offer.name,Rect2(9,161,size.x-18,54),21)
	S.label(self,stat,Rect2(6,217,size.x-12,44),33,hue)
	S.label(self,offer.get("effect",key.capitalize()),Rect2(11,mini(264,size.y-65),size.x-22,53),14,S.WHITE,true)
	pressed.connect(func():
		disabled = true
		var t := create_tween().set_trans(Tween.TRANS_BACK)
		t.tween_property(self,"position:y",position.y-18,.19)
		t.tween_callback(selected.emit.bind(key)))
	button_down.connect(S.press.bind(self))
	set_process(rank==4)
	if rank==4:
		var t := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		t.tween_property(icon,"position:y",30.,1.)
		t.tween_property(icon,"position:y",38.,1.)
		var stars := Control.new()
		S.put(self,stars,r)
		stars.draw.connect(_stars.bind(stars))

func _process(dt:float) -> void:
	sparkle += dt
	get_child(-1).queue_redraw()

func _stars(c:Control) -> void:
	for i in 12:
		var a := i*2.39+sparkle*.34
		var pos := Vector2(size.x/2,104)+Vector2(cos(a)*62,sin(a)*69)
		var d := 2.+2.*sin(sparkle*4.+i)
		c.draw_line(pos-Vector2.RIGHT*d,pos+Vector2.RIGHT*d,S.GOLD,1.5)
		c.draw_line(pos-Vector2.DOWN*d*1.6,pos+Vector2.DOWN*d*1.6,S.WHITE,1.5)
