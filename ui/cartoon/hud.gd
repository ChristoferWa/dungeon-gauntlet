extends Control
const S = preload("skin.gd")
signal command(action:String)
var loadout := preload("loadout.gd").new()
var hp:ProgressBar
var fury:ProgressBar
var gold:Label
var place:Label
var health_number:Label
var rage_number:Label
var enemies := []
var animation:Tween

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	S.panel(self,Rect2(10,12,460,100),Color("171630f5"),Color("665881"),23,3)
	S.panel(self,Rect2(17,21,80,80),Color("4a4188"),S.GOLD,40,3)
	S.pic(self,"portrait",Rect2(17,16,80,82))
	place = S.label(self,"",Rect2(99,16,229,24),17,S.GOLD)
	hp = meter(Rect2(106,45,215,27),Color("e8445a"))
	fury = meter(Rect2(106,77,215,19),Color("ff942d"))
	health_number = S.label(self,"",Rect2(106,44,215,28),18)
	rage_number = S.label(self,"",Rect2(106,75,215,22),14)
	S.pic(self,"gold",Rect2(341,16,34,32))
	gold = S.label(self,"",Rect2(374,15,77,32),21,S.GOLD)
	var pack := S.button(self,"",Rect2(338,50,53,50),command.emit.bind("inventory"))
	S.pic(pack,"shop",Rect2(6,4,40,40))
	var pause := S.button(self,"",Rect2(398,50,53,50),command.emit.bind("pause"))
	for x in [16,28]:
		S.panel(pause,Rect2(x,12,8,23),S.WHITE,S.WHITE,3)
	S.put(self,loadout,Rect2(9,603,462,92))
	loadout.requested.connect(command.emit)

func meter(r:Rect2,hue:Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.step = .01
	bar.add_theme_stylebox_override("background",S.box(S.INK,S.INK,12))
	bar.add_theme_stylebox_override("fill",S.box(hue,hue.lightened(.23),12,2))
	return S.put(self,bar,r)

func set_hero(data:Dictionary,instant:=false) -> void:
	place.text = "ACT %d    /    ENCOUNTER %d" % [data.act,data.encounter]
	gold.text = str(data.gold)
	hp.max_value = data.maximum
	if animation:
		animation.kill()
	animation = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	animation.tween_property(hp,"value",data.hp,0 if instant else .28)
	animation.tween_property(fury,"value",data.rage,0 if instant else .28)
	health_number.text = "%d / %d" % [data.hp,data.maximum]
	rage_number.text = "%d RAGE" % data.rage

func add_enemy(at:Vector2) -> void:
	var r := Rect2(at,Vector2(146,34))
	var tag := S.label(self,"",r,18)
	var bar := meter(Rect2(at+Vector2(5,34),Vector2(136,13)),S.RED)
	var warning := S.panel(self,Rect2(at+Vector2(0,51),Vector2(146,31)),S.INK,S.GOLD,10)
	var text := S.label(warning,"",Rect2(0,0,146,31),17)
	enemies.append({"tag":tag,"bar":bar,"warning":warning,"text":text})

func update_enemy(i:int,title:String,ratio:float,seconds:float,counter:String) -> void:
	var e:Dictionary = enemies[i]
	e.tag.text = title
	e.bar.value = ratio*100.
	e.warning.visible = seconds>=0.
	e.text.text = "%s   %.1fs" % [counter.to_upper(),maxf(seconds,0)]
	e.text.add_theme_color_override("font_color",S.GOLD if counter=="block" else Color("75eaff"))
	e.warning.modulate = Color.WHITE if seconds>1. else Color(1,.75+.25*cos(seconds*18),.75)

func add_target(at:Vector2, feet:Vector3, select:Callable) -> void:
	add_enemy(at)
	var e:Dictionary = enemies.back()
	e.buttons = []
	for rect in [Rect2(at,Vector2(146,82)),Rect2(feet.x-feet.z*.5,feet.y-feet.z,feet.z,feet.z)]:
		var b := BaseButton.new()
		S.put(self,b,rect)
		b.pressed.connect(select)
		e.buttons.append(b)
	e.bar.mouse_filter = MOUSE_FILTER_IGNORE

func clear_targets() -> void:
	for e in enemies:
		for node in [e.tag,e.bar,e.warning]+e.buttons:
			node.queue_free()
	enemies.clear()

func refresh_target(i:int, foe:Dictionary, selected:bool, enabled:bool, imminent:bool) -> void:
	var e:Dictionary = enemies[i]
	var alive:bool = enabled and foe.hp>0
	for node in [e.tag,e.bar,e.warning]+e.buttons:
		node.visible = alive
	if alive:
		e.tag.add_theme_color_override("font_color",S.GOLD if selected else S.WHITE)
		var counter := "interrupt" if foe.magic else "block"
		if not imminent and foe.magic:
			counter = "casting"
		e.text.add_theme_font_size_override("font_size",17 if imminent else 15)
		update_enemy(i,foe.name,foe.hp/foe.max,foe.timer,counter)
