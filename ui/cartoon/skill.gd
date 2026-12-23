extends BaseButton
const S = preload("skin.gd")
signal requested(id:String)
var key:String
var remaining := 0.
var total := 1.
var locked := false
var rage := 1.
var ultimate := false
var blocked := false
var counter:Label
var glow:Panel
var cover:Control

func configure(id:String,is_locked:=false,is_ultimate:=false) -> void:
	key = id
	ultimate = is_ultimate or id in ["wrath","whirlwind"]
	locked = is_locked
	for c in get_children():
		c.free()
	var r := Rect2(Vector2.ZERO,size)
	var hue := Color("ff9030") if ultimate else S.GOLD
	glow = S.panel(self,r,S.INK,hue,18,3,11)
	var t := glow.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	t.tween_property(glow,"modulate:a",.48,.8)
	t.tween_property(glow,"modulate:a",1.,.8)
	S.panel(self,r.grow(-3),Color("502338") if ultimate else S.PANEL,S.INK)
	S.pic(self,id,r.grow(-7))
	cover = S.put(self,Control.new(),r)
	cover.draw.connect(_shade)
	S.rim(self,r,hue)
	counter = S.label(self,"",r,27)
	update_state(0,1,1,false)

func _init() -> void:
	custom_minimum_size = Vector2(56,56)
	pressed.connect(func(): requested.emit(key))
	button_down.connect(S.press.bind(self))

func set_locked(value:bool) -> void:
	locked = value
	update_state(remaining,total,rage,blocked)

func update_state(left:float,duration:float,fraction:float,unavailable:bool) -> void:
	remaining = maxf(left,0)
	total = maxf(.001,duration)
	rage = clampf(fraction,0,1)
	blocked = unavailable
	disabled = locked or remaining>0 or blocked or (ultimate and rage<1)
	glow.visible = not disabled
	counter.text = str(ceili(remaining)) if remaining>0 and not locked else ""
	cover.queue_redraw()

func _shade() -> void:
	var r := Rect2(Vector2.ZERO,size).grow(-4)
	if locked or blocked or remaining>=total:
		cover.draw_style_box(S.box(Color("08071aaa"),Color.TRANSPARENT,13,0),r)
	elif remaining>0:
		var pts := PackedVector2Array([size*.5])
		for i in 65:
			var d := Vector2.UP.rotated(TAU*remaining/total*i/64)
			pts.append(size*.5+d*r.size*.5/maxf(absf(d.x),absf(d.y)))
		cover.draw_colored_polygon(pts,Color("08071acb"))
	if locked:
		cover.draw_texture_rect(S.art("lock"),r.grow(-size.x*.16),false)
	elif ultimate:
		cover.draw_rect(Rect2(10,size.y-17,size.x-20,8),S.INK)
		cover.draw_rect(Rect2(10,size.y-17,(size.x-20)*rage,8),S.RED)
