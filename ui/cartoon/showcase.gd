extends Control
const S = preload("skin.gd")
const D = preload("demo.gd")
const Skill = preload("skill.gd")
const Stage = preload("stage.gd")
const Inv = preload("inventory.gd")
const Relics = preload("../../progression/relics.gd")
const PAGES := ["menu","combat","abilities","upgrades","inventory","comparison","map","merchant","campfire","treasure","relics","ultimate","victory","summary","characters","toon"]
@export var initial := "menu"
var page := ""
var screen:Control
var toast:Label
var stage
var hud
var route
var inventory
var graph := preload("../../progression/dungeon_map.gd").new()
var chosen:Dictionary = D.NEW
var unit := 0
var weapon := 0
var elapsed := 0.
var gallery_timer:Tween
var paused := false
var cooldowns := {}
var sample := {"hp":186,"maximum":240,"rage":68,"act":1,"encounter":4,"gold":342}

func _ready() -> void:
	graph.generate(1,1827)
	for id in [1,4,7]:
		graph.enter(id)
	show_page(initial)

func go(id:String) -> void:
	show_page.call_deferred(id)

func show_page(id:String) -> void:
	if screen:
		screen.free()
	stage = null
	hud = null
	inventory = null
	route = null
	paused = false
	elapsed = 0.
	cooldowns.clear()
	page = id
	screen = Control.new()
	S.put(self,screen,Rect2(0,0,480,800))
	var bg := S.pic(screen,"hall",Rect2(0,0,480,800),true)
	bg.modulate = Color.WHITE if id in ["combat","characters","toon"] else Color(.36,.35,.55)
	bg.visible = id not in ["combat","characters","toon"]
	match id:
		"menu": menu()
		"combat": combat()
		"abilities": gallery()
		"upgrades","ultimate": rewards()
		"inventory","comparison": bag()
		"map": draw_map()
		"merchant","campfire": stopover()
		"treasure": chest()
		"relics": relics()
		"victory","summary": end_screen()
		"characters","toon": characters()
	toast = S.label(screen,"",Rect2(16,702,448,32),18,S.GOLD)
	toast.z_index = 8
	S.panel(screen,Rect2(-8,735,496,78),Color("121126f7"),Color("443d67"))
	var i := PAGES.find(id)
	S.button(screen,"Back",Rect2(13,744,95,48),go.bind(PAGES[posmod(i-1,PAGES.size())]))
	S.button(screen,"Next",Rect2(372,744,95,48),go.bind(PAGES[(i+1)%PAGES.size()]),true)
	S.label(screen,"%02d   /   %02d     %s" % [i+1,PAGES.size(),page.capitalize()],Rect2(111,742,258,49),17,S.MUTED)

func note(text:String) -> void:
	toast.text = text

func heading(kicker:String,title:String) -> void:
	S.label(screen,kicker,Rect2(14,24,452,27),18,S.GOLD)
	S.label(screen,title,Rect2(9,53,462,56),41)

func menu() -> void:
	S.pic(screen,"cover",Rect2(0,0,480,480))
	S.panel(screen,Rect2(-10,450,500,310),Color("191730"),S.INK,35,4)
	S.label(screen,"DUNGEON",Rect2(0,373,480,83),75)
	S.label(screen,"GAUNTLET",Rect2(0,439,480,83),79,S.GOLD)
	S.label(screen,"P A T H S    &    P O W E R",Rect2(0,527,480,26),17,S.MUTED)
	S.button(screen,"Enter dungeon",Rect2(83,584,314,68),go.bind("combat"),true,29)
	S.button(screen,"View heroes",Rect2(126,665,228,48),go.bind("characters"))

func new_stage() -> void:
	stage = Stage.new()
	screen.add_child(stage)
	stage.arena()

func combat() -> void:
	new_stage()
	stage.fighter(0,118,495,177)
	stage.fighter(1,351,481,147)
	stage.fighter(3,274,310,95)
	hud = preload("hud.gd").new()
	screen.add_child(hud)
	hud.size = size
	hud.set_hero(sample,true)
	hud.add_enemy(Vector2(325,260))
	hud.add_enemy(Vector2(154,114))
	hud.loadout.set_loadout([{"id":"block"},{"id":"pummel"}],90)
	hud.command.connect(command)
	S.label(screen,"Shield Block",Rect2(141,692,98,33),16)
	S.label(screen,"Pummel",Rect2(242,692,100,33),16)

func command(action:String) -> void:
	match action:
		"inventory": go("inventory")
		"pause":
			paused = true
			stage.process_mode = PROCESS_MODE_DISABLED
			var modal := Panel.new()
			modal.add_theme_stylebox_override("panel",S.box(Color("100c24ee"),S.INK))
			screen.add_child(modal)
			modal.size = Vector2(480,734)
			S.label(modal,"Paused",Rect2(0,241,480,70),49)
			S.button(modal,"Resume",Rect2(107,340,266,62),func():
				paused = false
				stage.process_mode = PROCESS_MODE_INHERIT
				modal.queue_free(),true)
			S.button(modal,"Main menu",Rect2(107,420,266,57),go.bind("menu"))
		_:
			cooldowns[action] = 4.
			stage.animate(0,"attack" if action=="pummel" else "block")
			sample.hp = 153 if sample.hp==186 else 186
			hud.set_hero(sample)

func _process(dt:float) -> void:
	if paused:
		return
	elapsed += dt
	if hud:
		hud.update_enemy(0,"Rattlejack",.59,3.8-fmod(elapsed,3.8),"block")
		hud.update_enemy(1,"Gravecaller",.84,2.4-fmod(elapsed,2.4),"interrupt")
		for id in cooldowns.keys():
			cooldowns[id] = maxf(0.,cooldowns[id]-dt)
			hud.loadout.slots[id].update_state(cooldowns[id],4,1,false)
			if cooldowns[id]<=0:
				cooldowns.erase(id)

func gallery() -> void:
	heading("WARRIOR","Ability book")
	for i in 9:
		var b := Skill.new()
		var x := 36+147*(i%3)
		var y := 137+168*(i/3)
		S.put(screen,b,Rect2(x,y,114,114))
		b.configure(D.IDS[i])
		b.requested.connect(note)
		S.label(screen,D.NAMES[i],Rect2(x-16,y+118,146,34),19)
	S.button(screen,"Try cooldowns & locks",Rect2(76,646,328,52),demo_states,true)

func demo_states() -> void:
	for child in screen.get_children():
		if child is Skill:
			if child.key=="thunder_clap":
				child.set_locked(not child.locked)
			elif child.ultimate:
				child.update_state(0,1,.56 if child.rage==1 else 1.,false)
			elif child.key=="cleave":
				if gallery_timer:
					gallery_timer.kill()
				gallery_timer = child.create_tween()
				gallery_timer.tween_method(func(left): child.update_state(left,5,1,false),5.,0.,5.)

func rewards() -> void:
	var boss := page=="ultimate"
	heading("FIRST BOSS DEFEATED" if boss else "ENCOUNTER CLEARED","Choose your ultimate" if boss else "Choose an upgrade")
	S.pic(screen,"broken_crown" if boss else "open",Rect2(161,120,158,148))
	var offers:Array = D.OFFERS
	if boss:
		offers = [{"id":"wrath","name":"Wrath","stat":"Aura","effect":"Unleash your fury","rarity":4},{"id":"whirlwind","name":"Whirlwind","stat":"Spin","effect":"Strike nearby enemies","rarity":3}]
	var w := 144 if not boss else 179
	var start := (480-(w+9)*offers.size()+9)/2.
	for i in offers.size():
		var card := preload("reward.gd").new()
		S.put(screen,card,Rect2(start+i*(w+9),286,w,334))
		card.configure(offers[i])
		card.selected.connect(func(key): note(key.capitalize()+" selected"))
		card.pressed.connect(func():
			for c in screen.get_children():
				if c is BaseButton and c.has_signal("selected"):
					c.disabled = true
					if c!=card:
						c.modulate = Color("88829e"))
	S.label(screen,"Choose one for this run" if boss else "Tap a card to claim it",Rect2(0,650,480,38),21,S.MUTED)

func bag() -> void:
	var comparing := page=="comparison"
	S.label(screen,"Compare gear" if comparing else "Inventory",Rect2(12,13,456 if comparing else 275,56),38)
	inventory = Inv.new()
	S.put(screen,inventory,Rect2(0,0,480,720))
	if comparing:
		inventory.compare(chosen,D.WORN.get(chosen.slot,{}),D.EFFECTS)
		inventory.item_action.connect(func(action,item): note(action.capitalize()+"   "+item.name))
	else:
		inventory.display(D.WORN,D.backpack(),["fortune","dragon_eye","iron_heart","bloodstone","ember_core","war_banner"],sample.gold)
		inventory.inspected.connect(func(item):
			chosen = item
			go("comparison"))
		inventory.relic_requested.connect(func(id):
			var data := Relics.find_relic(id)
			var modal := S.button(screen,"",Rect2(32,421,416,239),Callable())
			modal.pressed.connect(modal.queue_free)
			S.pic(modal,id,Rect2(166,12,84,85))
			S.label(modal,data.name,Rect2(12,104,392,38),24,S.GOLD)
			S.label(modal,data.description,Rect2(20,143,376,66),16,S.WHITE,true)
			S.label(modal,"Tap to close",Rect2(0,206,416,24),15,S.MUTED))

func draw_map() -> void:
	S.pic(screen,"valley",Rect2(0,0,480,740),true).modulate = Color(.68,.7,.84)
	heading("ACT "+str(graph.act),"The Sunken Pass")
	route = preload("map.gd").new()
	S.put(screen,route,Rect2(9,112,462,565))
	route.display(graph.snapshot())
	route.destination_requested.connect(func(id):
		if graph.enter(id):
			go("map"))
	S.label(screen,"Follow a golden path",Rect2(0,679,480,37),20,S.GOLD)

func stopover() -> void:
	var shop := page=="merchant"
	S.pic(screen,"merchant" if shop else "rest",Rect2(0,0,480,480))
	S.panel(screen,Rect2(9,414,462,311),S.PANEL,Color("746189"),22)
	S.label(screen,"Bram’s Bazaar" if shop else "Crystal Hollow",Rect2(0,379,480,61),42)
	S.label(screen,"342 gold   •   Tap an item to inspect" if shop else "A moment to catch your breath",Rect2(0,444,480,30),18,S.GOLD)
	if shop:
		var stock := D.backpack()
		for i in 3:
			var item:Dictionary = stock[i]
			var x := 37+i*144
			S.slot(screen,Inv.icon(item),Rect2(x,486,117,117),item.rarity,func():
				chosen = item
				go("comparison"))
			S.label(screen,item.name,Rect2(x-8,605,133,44),17)
			S.button(screen,str([225,85,90][i])+" gold",Rect2(x-1,653,119,51),note.bind("Selected "+item.name),true)
	else:
		for i in 2:
			var x := 60+207*i
			S.pic(screen,["heal","damage"][i],Rect2(x+16,482,124,124))
			var option:String = ["Rest","Train"][i]
			S.button(screen,option,Rect2(x,622,155,60),note.bind(option+" selected"),i==0)

func chest() -> void:
	heading("TREASURE","Lost hoard")
	var art := S.pic(screen,"treasure",Rect2(78,201,324,324))
	var b := S.button(screen,"Open chest",Rect2(105,585,270,66),Callable(),true,26)
	b.pressed.connect(func():
		if art.texture==S.art("open"):
			go("relics")
			return
		S.press(art)
		art.texture = S.art("open")
		b.text = "View relics"
		for i in 13:
			var coin := S.pic(screen,"gold",Rect2(222,336,38,38))
			var t := coin.create_tween()
			t.tween_property(coin,"position",Vector2(222+sin(i*2.4)*187,120+i*17),.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_property(coin,"position:y",590.,.52)
			t.parallel().tween_property(coin,"modulate:a",0.,.52)
			t.tween_callback(coin.queue_free))

func relics() -> void:
	heading("ANCIENT MAGIC","Choose a relic")
	for i in 3:
		var data:Dictionary = Relics.CATALOG[[3,10,6][i]]
		var hue:Color = S.HUES[data.rarity]
		var b := S.button(screen,"",Rect2(21,143+184*i,438,158),note.bind(data.name+" selected"))
		b.add_theme_stylebox_override("normal",S.box(S.PANEL,hue,23,3,7))
		S.pic(b,data.id,Rect2(12,16,125,125))
		S.label(b,data.name,Rect2(138,15,279,43),25,hue)
		S.label(b,data.description,Rect2(146,56,266,89),16,S.WHITE,true)

func end_screen() -> void:
	var win := page=="victory"
	heading("ACT I    /    THE SUNKEN PASS","Boss defeated!" if win else "Run over")
	S.pic(screen,"broken_crown" if win else "boss",Rect2(105,130,270,236))
	S.panel(screen,Rect2(54,377,372,181))
	for i in 3:
		S.label(screen,["Encounters","Gold earned","Relics found"][i],Rect2(69,388+i*52,203,48),22,S.MUTED)
		S.label(screen,["10","342","6"][i],Rect2(275,388+i*52,131,48),29,S.GOLD)
	S.button(screen,"Choose ultimate" if win else "Main menu",Rect2(81,600,318,63),go.bind("ultimate" if win else "menu"),true,25)

func characters() -> void:
	new_stage()
	var toon := page=="toon"
	if toon:
		stage.toon()
	else:
		stage.fighter(unit,221 if unit==0 else 253,524,260 if unit==0 else 251)
		if unit==0:
			stage.equip(["sword","axe","polearm"][weapon])
	heading("3D   /   TOON SHADER" if toon else "ILLUSTRATED   /   LAYERED","Knight study" if toon else D.CAST[unit])
	if not toon:
		for i in 4:
			S.slot(screen,"actor"+str(i),Rect2(68+89*i,116,76,76),4 if unit==i else 0,select_unit.bind(i))
		if unit==0:
			S.button(screen,"Switch weapon",Rect2(135,554,210,49),swap,true)
		else:
			S.label(screen,["","Skeleton warrior","Armored undead","Undead spellcaster"][unit],Rect2(0,554,480,49),22,S.GOLD)
	for i in 5:
		var action:String = ["idle","attack","hit","cast","die"][i]
		S.button(screen,action.capitalize(),Rect2(10+93*i,631,88,54),play.bind(action),false,18)

func swap() -> void:
	weapon = (weapon+1)%3
	stage.equip(["sword","axe","polearm"][weapon])

func select_unit(index:int) -> void:
	unit = index
	go("characters")

func play(action:String) -> void:
	stage.animate(0,action)
