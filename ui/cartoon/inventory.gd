extends Control
const S = preload("skin.gd")
const SLOTS := ["weapon","helmet","shoulders","chest","shield","cape"]
signal inspected(item:Dictionary)
signal relic_requested(id:String)
signal item_action(action:String,item:Dictionary)
var cells := []

static func icon(item:Dictionary) -> String:
	if item.get("id","")=="flamefang":
		return "damage"
	if item.get("legendary","") in ["bloodrage","worldbreaker","storm"]:
		return item.legendary
	if item.slot=="weapon":
		return str(item.get("family","Sword")).to_lower()
	return item.slot

func display(worn:Dictionary,bag:Array,relics:Array,gold:int) -> void:
	S.panel(self,Rect2(355,19,108,43),S.INK,S.GOLD)
	S.pic(self,"gold",Rect2(361,25,32,31))
	S.label(self,str(gold),Rect2(392,20,65,41),20,S.GOLD)
	S.pic(self,"actor0",Rect2(101,86,259,251))
	if worn.has("weapon"):
		var sword := S.pic(self,icon(worn.weapon),Rect2(297,98,142,142))
		sword.pivot_offset = Vector2(20,122)
		sword.rotation = -.55
	if worn.has("shield"):
		S.pic(self,"shield",Rect2(153,205,94,105))
	for i in SLOTS.size():
		var entry:Dictionary = worn.get(SLOTS[i],{})
		var b := S.slot(self,icon(entry) if entry else "",Rect2(27 if i<3 else 385,84+i%3*84,68,68),entry.get("rarity",-1),inspected.emit.bind(entry))
		b.disabled = entry.is_empty()
	S.panel(self,Rect2(16,337,448,75),S.INK,Color("584976"))
	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	S.put(self,scroll,Rect2(26,341,428,67))
	var row := HBoxContainer.new()
	scroll.add_child(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = SIZE_EXPAND_FILL
	for id in relics:
		var b := S.slot(row,id,Rect2(0,0,56,56),3,relic_requested.emit.bind(id))
		b.custom_minimum_size = Vector2.ONE*56
	S.label(self,"BACKPACK    %d / 24" % bag.size(),Rect2(0,415,480,34),19,S.GOLD)
	for i in 24:
		var item:Dictionary = bag[i] if i<bag.size() else {}
		var b := S.slot(self,icon(item) if item else "",Rect2(34+70*(i%6),454+65*(i/6),60,60),item.get("rarity",-1),inspected.emit.bind(item))
		b.disabled = item.is_empty()
		cells.append(b)

func compare(item:Dictionary,old:Dictionary,effects:Dictionary) -> void:
	var keys:Array = item.get("affixes",{}).keys()
	for key in old.get("affixes",{}):
		if key not in keys:
			keys.append(key)
	for i in 2:
		var x := 16+i*230
		var data := old if i==0 else item
		var rank := int(data.get("rarity",0))
		var hue:Color = S.HUES[rank]
		S.panel(self,Rect2(x,86,218,263),S.INK.lerp(hue,.15),hue,18,3,7)
		S.rim(self,Rect2(x,86,218,263),hue)
		S.label(self,"EQUIPPED" if i==0 else "NEW ITEM",Rect2(x,99,218,24),17,S.MUTED)
		if data.is_empty():
			continue
		S.pic(self,icon(data),Rect2(x+52,128,114,112))
		S.label(self,data.name,Rect2(x+10,236,198,54),21)
		S.label(self,S.TIERS[rank]+" "+data.get("family",data.slot.capitalize()),Rect2(x+6,292,206,44),16,hue)
	S.panel(self,Rect2(17,359,446,273))
	var stats := ["damage","health"]
	if item.has("speed") or old.has("speed"):
		stats.append("speed")
	var step := mini(32,196/(stats.size()+keys.size()))
	var y := 369
	for key in stats+keys:
		var affix:bool = key in keys
		var a:float = old.get("affixes",{}).get(key,0) if affix else old.get(key,0)
		var b:float = item.get("affixes",{}).get(key,0) if affix else item.get(key,0)
		var suffix := "%" if affix else ("s" if key=="speed" else "")
		var delta := snappedf(b-a,.01)
		var caption:String = "Interval" if key=="speed" else key.capitalize()
		var gain := -delta if key=="speed" else delta
		S.label(self,caption,Rect2(19,y,142,24),17,S.MUTED)
		S.label(self,str(a)+suffix+"   >   "+str(b)+suffix,Rect2(156,y,160,24),17)
		S.label(self,("+" if delta>0 else "")+str(delta)+suffix,Rect2(325,y,121,24),18,S.MINT if gain>0 else (S.RED if gain<0 else S.MUTED))
		y += step
	for data in [old,item]:
		if data.has("legendary"):
			S.label(self,("New   " if data==item else "Old   ")+effects.get(data.legendary,data.legendary),Rect2(22,y,436,30),15,S.GOLD)
			y += 30
	for i in 4:
		var action:String = ["equip","keep","sell","discard"][i]
		S.button(self,action.capitalize(),Rect2(16+i*114,649,106,55),item_action.emit.bind(action,item),i==0)
