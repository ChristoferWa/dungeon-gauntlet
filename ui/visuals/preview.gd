extends Control
const S = preload("style.gd")
const Bar = preload("loadout.gd")
const Equipment = preload("equipment_card.gd")
const Route = preload("dungeon_map.gd")
const Event = preload("encounter.gd")
const PAGES := ["reward","abilities","gear","map","shop","camp","treasure","boss","armory","wrath","whirlwind","inventory","upgrades"]
const PICKS := [
	{"id":"damage","name":"Keen Edge","rarity":"rare","stat":"+12%","effect":"Attack damage"},
	{"id":"health","name":"Iron Heart","rarity":"epic","stat":"+35","effect":"Maximum health"},
	{"id":"speed","name":"Windstep","rarity":"legendary","stat":"+18%","effect":"Attack speed"}]
var page := 0
var content: Control
var message: Label
var model
var effects
var weapon_index := 3
var tier := 4

func _ready() -> void:
	show_page(PAGES[0])

func show_page(id: String) -> void:
	if content:
		content.free()
	if is_instance_valid(model):
		model.free()
	page = PAGES.find(id)
	content = Control.new()
	add_child(content)
	content.size = Vector2(480,800)
	message = S.label(content,"",Rect2(0,693,480,31),15,S.GOLD)
	message.z_index = 4
	match id:
		"abilities": _abilities()
		"gear": _equipment()
		"map": _map()
		"reward","shop","camp","treasure","boss": _encounter(id)
		"inventory","upgrades": _gallery(id)
		_: _armory(id)
	S.button(content,"‹   Back",Rect2(14,737,108,49),_step.bind(-1))
	S.label(content,"%02d     /     %02d" % [page+1,PAGES.size()],Rect2(124,736,232,49),15,S.GOLD)
	S.button(content,"Next   ›",Rect2(358,737,108,49),_step.bind(1))

func _step(dir: int) -> void:
	show_page.call_deferred(PAGES[posmod(page+dir,PAGES.size())])

func _mark(id: String) -> void:
	message.text = id.capitalize()+" selected"

func _heading(kicker: String,title: String) -> void:
	S.label(content,kicker,Rect2(0,29,480,24),13,S.GOLD)
	S.label(content,title,Rect2(0,58,480,48),28,S.IVORY,true)

func _abilities() -> void:
	S.backdrop(content,"res_cave",.32)
	_heading("WARRIOR","Ability loadout")
	var bar := Bar.new()
	content.add_child(bar)
	bar.position = Vector2(12,143)
	bar.size = Vector2(456,94)
	bar.requested.connect(_mark)
	bar.set_loadout([{"id":"block"},{"id":"pummel"}],84)
	S.label(content,"ABILITY GALLERY",Rect2(0,251,480,30),13,S.GOLD)
	for i in S.ABILITIES.size():
		var id: String = S.ABILITIES[i]
		var b := Bar.Icon.new()
		content.add_child(b)
		b.position = Vector2(66+134*(i%3),297+126*(i/3))
		b.size = Vector2.ONE*80
		b.configure(id,id=="thunder_clap")
		b.requested.connect(_mark)
		if id=="cleave":
			b.update_state(4,7,0,false)
		if b.ultimate:
			b.update_state(0,1,.72,true)
		var title: String = {"block":"Shield Block","slam":"Shield Slam"}.get(id,id.capitalize())
		S.label(content,title,Rect2(b.position+Vector2(-24,81),Vector2(128,26)),14)

func _equipment() -> void:
	S.backdrop(content,"res_boss",.39)
	_heading("THE ARMORY","Compare equipment")
	var card := Equipment.new()
	content.add_child(card)
	card.position = Vector2(62,137)
	card.size.x = 356
	card.configure({"id":"worldbreaker","name":"Worldbreaker","type":"Axe","rarity":"legendary",
		"stats":{"Damage":84,"Speed":1.2},"affixes":["+16% critical chance","+8% lifesteal"],
		"bonuses":["Cleave  •  +1 target"],"legendary":"Heavy blows split the ground in a trail of molten stone."},
		{"name":"Iron Cleaver","stats":{"Damage":63,"Speed":1.4}})

func _map() -> void:
	S.backdrop(content,"route",.73)
	_heading("THE SUNKEN ROAD","Choose your path")
	var route := Route.new()
	content.add_child(route)
	route.position = Vector2(0,111)
	route.size = Vector2(480,568)
	route.destination_requested.connect(_mark)
	var entries := []
	var rows := [["entrance",230,847,"visited"],["combat",152,738,"visited"],["mystery",312,738,"unavailable"],
		["campfire",239,625,"current"],["elite",95,497,"available"],["treasure",237,480,"available"],
		["shop",378,498,"available"],["combat",152,348,"unavailable"],["campfire",326,338,"unavailable"],
		["elite",235,204,"unavailable"],["boss",235,66,"unavailable"]]
	for i in rows.size():
		var row: Array = rows[i]
		entries.append({"id":str(i),"kind":row[0],"at":Vector2(row[1],row[2]),"state":row[3]})
	route.set_graph(entries,[["0","1"],["0","2"],["1","3"],["2","3"],["3","4"],["3","5"],["3","6"],
		["4","7"],["5","7"],["5","8"],["6","8"],["7","9"],["8","9"],["9","10"]],324)

func _encounter(id: String) -> void:
	var scene := Event.new()
	content.add_child(scene)
	scene.size = size
	scene.chosen.connect(_mark)
	match id:
		"reward":
			scene.configure("treasure","Choose an upgrade",PICKS)
		"shop":
			scene.configure(id,"The Ember Forge",[{"id":"axe","art":"cleaver","name":"Cleaver","detail":"90 gold"},
				{"id":"helm","art":"helmet","name":"Greathelm","detail":"75 gold"},{"id":"spear","art":"spear","name":"Lance","detail":"85 gold"}])
		"camp":
			scene.configure(id,"A quiet refuge",[{"id":"rest","art":"health","name":"Rest","detail":"Recover health"},
				{"id":"temper","art":"damage","name":"Temper","detail":"Improve gear"}])
		"treasure":
			scene.configure(id,"Forgotten spoils",[{"id":"shield","name":"Lion Guard","rarity":"rare","stat":"+28","effect":"Armor"},
				{"id":"flamefang","name":"Flamefang","rarity":"legendary","stat":"+52","effect":"Weapon damage"}])
		"boss":
			scene.configure(id,"Choose one ultimate",[{"id":"wrath","name":"Wrath","rarity":"legendary","stat":"Aura","effect":"Enrage your warrior"},
				{"id":"whirlwind","name":"Whirlwind","rarity":"epic","stat":"Spin","effect":"Sweep nearby foes"}])

func _armory(id: String) -> void:
	model = Node3D.new()
	add_child(model)
	var hero := preload("../../character_actor.gd").new()
	model.add_child(hero)
	hero.setup("Warrior")
	hero.rotation.y = .32
	var shade := preload("../../environments/radial.gd").new(Color("090513da"),2.6)
	model.add_child(shade)
	var item: String = S.Forge.IDS[weapon_index]
	var rank: String = S.Forge.TIERS[tier]
	hero.equip_visual("weapon",item,rank)
	var camera := Camera3D.new()
	model.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.1 if id=="armory" else 7.8
	camera.position = Vector3(0,4 if id=="armory" else 6,9)
	camera.look_at(Vector3(0,1.15,0))
	var bg := Sprite3D.new()
	camera.add_child(bg)
	bg.texture = S.art("res_boss")
	bg.position.z = -18
	bg.pixel_size = camera.size/bg.texture.get_height()
	bg.modulate = Color(.43,.39,.5)
	for data in [[Vector3(-42,-32,0),"ffdfb6",1.24],[Vector3(-28,144,0),"74ddff",2.5]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = data[0]
		light.light_color = Color(data[1])
		light.light_energy = data[2]
		model.add_child(light)
	_heading(rank.to_upper()+"    /    "+S.Forge.family(item).to_upper(),item.capitalize() if id=="armory" else id.capitalize())
	effects = preload("../../characters/ultimates.gd").new()
	hero.add_child(effects)
	if id!="armory":
		effects.impact.connect(func(n): message.text = "Pulse %d" % n)
		_toggle(id)
		if id=="wrath":
			hero.create_tween().tween_interval(.28).finished.connect(hero.attack)
	S.button(content,"Weapon",Rect2(20,630,138,52),_change.bind(true))
	S.button(content,"Rarity",Rect2(171,630,138,52),_change.bind(false))
	if id=="armory":
		S.button(content,"Attack",Rect2(322,630,138,52),hero.attack)
	else:
		S.button(content,"Toggle",Rect2(322,630,138,52),_toggle.bind(id))

func _toggle(id: String) -> void:
	if effects.active!="":
		effects.stop()
	elif id=="wrath":
		effects.start_wrath()
	else:
		effects.start_whirlwind()

func _change(weapon: bool) -> void:
	if weapon:
		weapon_index = (weapon_index+1)%S.Forge.IDS.size()
	else:
		tier = (tier+1)%S.Forge.TIERS.size()
	show_page.call_deferred(PAGES[page])

func _gallery(id: String) -> void:
	S.backdrop(content,"res_boss",.27)
	_heading("ILLUSTRATIONS",id.capitalize())
	var keys := ["damage","health","armor","speed","critical","cooldown","lifesteal","rage",
		"cleave","block","pummel","execute","wrath","whirlwind"]
	if id=="inventory":
		keys = S.Forge.IDS+["helmet","shoulders","chest","shield","cape"]
	for i in keys.size():
		var icon := Bar.Icon.new()
		content.add_child(icon)
		icon.position = Vector2(30+112*(i%4),128+141*(i/4))
		icon.size = Vector2.ONE*84
		icon.configure(keys[i])
		icon.ultimate = false
		icon.requested.connect(_mark)
		var caption := S.label(content,str(keys[i]).capitalize(),Rect2(icon.position+Vector2(-12,87),Vector2(108,43)),12)
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
