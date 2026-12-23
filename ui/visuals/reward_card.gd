extends BaseButton
const S = preload("style.gd")
signal selected(id: String)
var data := {}
var hue := Color.WHITE
var rank := 0
var art: Texture2D
var panel: StyleBoxFlat

func _init() -> void:
	custom_minimum_size = Vector2(142,300)
	button_down.connect(S.press.bind(self))
	pressed.connect(_select)

func configure(info: Dictionary) -> void:
	data = info.duplicate()
	for child in get_children():
		child.free()
	var tier: String = data.get("rarity","common")
	rank = S.Forge.TIERS.find(tier)
	hue = S.color(tier)
	art = data.get("texture",S.art(data.get("art",data.id)))
	panel = S.box(Color("14131d"),hue,2,6,3+rank*2)
	S.label(self,tier.to_upper(),Rect2(0,147,size.x,20),11,hue)
	var name_label := S.label(self,data.name,Rect2(6,168,size.x-12,37),15,S.IVORY,true)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	S.label(self,str(data.stat),Rect2(4,204,size.x-8,43),28,hue)
	var effect := S.label(self,data.effect,Rect2(10,246,size.x-20,44),13)
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	queue_redraw()

func _draw() -> void:
	if not art:
		return
	var r := Rect2(Vector2.ONE*3,size-Vector2.ONE*6)
	draw_style_box(panel,r)
	draw_texture_rect(art,Rect2(5,5,size.x-10,139),false)
	draw_line(Vector2(4,144),Vector2(size.x-4,144),hue,2)
	S.frame(self,r,hue,rank)
	S.gem(self,Vector2(size.x*.5,143),7+rank,hue)
	if is_hovered() and not disabled:
		draw_rect(r,Color(hue,.08))

func _select() -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self,"position:y",position.y-9,.09)
	t.tween_property(self,"position:y",position.y,.12)
	selected.emit(data.id)
