extends Control
const S = preload("style.gd")
var art: Texture2D
var hue: Color
var rank: int
var panel: StyleBoxFlat

func configure(item: Dictionary,equipped: Dictionary = {}) -> void:
	for child in get_children():
		child.free()
	var tier: String = item.rarity
	rank = S.Forge.TIERS.find(tier)
	hue = S.color(tier)
	art = item.get("texture",S.art(item.get("art",item.id)))
	panel = S.box(Color("13121cfb"),hue,2,8,7)
	var w := size.x
	S.label(self,tier.to_upper()+"   /   "+item.type.to_upper(),Rect2(12,178,w-24,24),13,hue)
	S.label(self,item.name,Rect2(6,202,w-12,39),23,S.IVORY,true)
	var y := 252
	for key in item.stats:
		var line: String = key+"    "+str(item.stats[key])
		if equipped.get("stats",{}).has(key):
			var diff: float = item.stats[key]-equipped.stats[key]
			line += "   (%+.1f)" % diff
		S.label(self,line,Rect2(12,y,w-24,26),18)
		y += 28
	for key in ["affixes","bonuses","legendary"]:
		if item.get(key,[]).is_empty():
			continue
		y += 8
		var lines: Array = [item[key]] if key=="legendary" else item[key]
		for text in lines:
			var line := S.label(self,text,Rect2(22,y,w-44,22),15,{"affixes":Color("9ad4ff"),"bonuses":Color("8cf0c3"),"legendary":S.GOLD}[key])
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			y += maxi(24,line.get_line_count()*24+3)
	if not equipped.is_empty():
		S.label(self,"Compared with "+equipped.name,Rect2(12,y+15,w-24,24),13,S.MUTED)
		y += 38
	custom_minimum_size = Vector2(304,y+24)
	size.y = y+24
	queue_redraw()

func _draw() -> void:
	if not art:
		return
	var rect := Rect2(Vector2.ONE*3,size-Vector2.ONE*6)
	draw_style_box(panel,rect)
	draw_texture_rect(art,Rect2(size.x/2-78,15,156,156),false)
	S.frame(self,Rect2(size.x/2-78,15,156,156),hue,rank)
	S.frame(self,rect,hue,rank)
