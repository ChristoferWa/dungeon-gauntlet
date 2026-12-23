extends Control
## Shop listing, rest actions and reward selection share the same data contract.
const S = preload("style.gd")
const Card = preload("reward_card.gd")
signal chosen(id: String)

func configure(kind: String,title: String,options: Array) -> void:
	for child in get_children():
		child.free()
	var rewards := kind in ["treasure","boss"]
	S.backdrop(self,{"boss":"res_boss","treasure":"res_cave"}.get(kind,kind),.43 if rewards else 1.0)
	var band := Panel.new()
	add_child(band)
	band.size = Vector2(480,105)
	band.add_theme_stylebox_override("panel",S.box(Color("080810c9"),Color("856744")))
	S.label(self,kind.to_upper(),Rect2(0,15,480,22),13,S.GOLD)
	S.label(self,title,Rect2(0,38,480,48),27,S.IVORY,true)
	if rewards:
		var step := 152
		for i in options.size():
			var card := Card.new()
			add_child(card)
			card.size = Vector2(144,304)
			card.position = Vector2(240-options.size()*step*.5+i*step+4,262)
			card.configure(options[i])
			card.selected.connect(chosen.emit)
		var seal := TextureRect.new()
		add_child(seal)
		seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		seal.size = Vector2(106,106)
		seal.position = Vector2(187,130)
		seal.texture = S.art(kind)
	else:
		var step := 134
		for i in options.size():
			var option: Dictionary = options[i]
			var x := 240-options.size()*step*.5+i*step+6
			var b := S.button(self,"",Rect2(x,528,122,158),chosen.emit.bind(option.id))
			b.disabled = option.get("disabled",false)
			var art := TextureRect.new()
			b.add_child(art)
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.texture = S.art(option.art)
			art.position = Vector2(12,9)
			art.size = Vector2(98,98)
			art.mouse_filter = MOUSE_FILTER_IGNORE
			S.label(b,option.name,Rect2(0,108,122,24),14)
			S.label(b,option.get("detail",""),Rect2(0,131,122,22),13,S.GOLD)
